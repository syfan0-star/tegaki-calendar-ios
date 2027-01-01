# build.yml notes (N1-N175)

The YAML comments of `.github/workflows/build.yml` (history, reasons, numbers), moved here in 1.5.1's D0 (docs/R1_5_1_CONTRACT.md §6.1, the first stage of the diet: the workflow does the same as before). In build.yml a line `# N<k>` stands where note N<k> was, at the same indentation; N1 was the head of the file. Each heading names the job, the step the note is in (when it is inside one), the next step and the lines of build.yml at 6ab5fd8; the fence holds the original lines byte for byte, indentation included. Comments inside `run:` scripts stayed in build.yml. New notes go here from N176; build.yml gets only their `# N<k>` lines.

## N1 · top level (before `name`) · next step - (no job) · build.yml:1-140 at 6ab5fd8

```text
# Builds and tests the pure Swift package (TegakiKit) on macOS, then builds the app for the
# iOS Simulator and runs the app's unit tests on a 13-inch iPad simulator. Afterwards it launches
# the app in its screenshot mode on four simulators (docs/M4B_CONTRACT.md §6: the 13-inch iPad
# with 4 pages + 6 sheets, then an iPhone, an iPad mini and an 11-inch iPad with 4 pages each,
# booted one at a time; the iPhone also shoots the week with a Sunday 「今日」 and tries the 4 pages
# in landscape; since M4c (docs/M4C_CONTRACT.md §6) the 13-inch iPad also shoots the month, week and
# year zoomed in to twice their overview and the iPhone the week at three times, plus the week of
# 6/1, and the app logs are grepped for the canvas's `zoom:` lines; since M5 (docs/M5_CONTRACT.md §7.5,
# §7.7) a seventh sheet "paywall" and three read-only shots ("--screenshot-readonly": the 13-inch month
# with the 「閲覧専用」 badge and the toast, the 11-inch day page with the symbol-only badge, the iPhone
# week with the notice row), and the logs are grepped for the store's `store:` lines; since M6
# (docs/M6_CONTRACT.md §4.2, §7.4) an eighth sheet "export" (the export sheet in its choose state), the
# iPhone's paywall sheet, five shots on a 6.9-inch iPhone (iPhone 17 Pro Max) and a "Store listing set"
# step that converts the App Store shots into JPEGs under store/<device>/) and uploads the
# screenshots (artifact "screenshots", kept 7 days: up to 55 images + 5 logs + store/ + fixtures/) so the
# app can be looked at without Xcode. The screenshot steps never fail the job. Since 1.0.1 (docs/R1_0_1.md §5.1)
# a UI test (YearTapUITests) runs on an iPhone after the screenshots and does fail the job; its log
# and screenshots go to shots/ui-tests/ (since 1.3's wave C2 in the job ui-tests, below). Since 1.1
# (docs/M7A_CONTRACT.md §7.4, §7.5) the 13-inch iPad
# also shoots the folded toolbar (bottom left and bottom right), the eraser chosen from the toolbar, the
# grown month memo, the day's free memo below 24:00 and a ninth sheet "info" (the settings' stroke
# counts), and the iPhone the folded toolbar (portrait and landscape), the grown month memo and the
# free memo; `swift test` is followed by the check of the frozen 1.0 copy (Compat10, FROZEN.sha256);
# the unit tests write the page JSON of a missing or changed ledger-* / screenshot-* fixture into
# shots/fixtures/; and a second job, compat-v1.0, runs the 1.1 fixtures on the real 1.0 (commit
# a21e469: its TegakiKit and its app's ledger and sync engine) next to the frozen copy (K-7). Since 1.1.1
# (docs/R1_1_1.md) a third job, blank-paper, runs BlankPaperShotsUITests: the paper with no events and
# no handwriting on four devices (artifact "blank-paper", kept 7 days; that test skips itself in the UI
# test step of the first job). In the first job 1.1.1 adds two photos of the one-time pinch hint and
# HeaderAndPaperUITests, and the grown memo's photos scroll to the stroke (the paper ends far below it).
# The UI test step also runs EraserAndBelowDayUITests (since the end of 1.1, 8 tests), and "The unit tests'
# repro lines" prints the canvas tests' `repro:` lines. Since 1.2 (docs/M7B_CONTRACT.md §7.5) the macOS part
# also runs the localization lint and checks the frozen data code (DATA_1_1.sha256), "Localized bundle check"
# looks into the built app, the unit tests and every photo of the first job are in Japanese whatever the
# simulator's language is (-testLanguage ja, JA_ARGS; the photos are compared with those of
# .github/workflows/ja-baseline.yml, J-4), the UI test step also runs LanguageUITests and WeekStartUITests,
# compat-v1.0 also runs tools/weekstart-compat on the real 1.0 and the real 1.1.1, and a fourth job,
# l10n-shots, takes the other nine languages, the Sunday pages and the doubled texts (artifact
# "l10n-screenshots", kept 7 days; never fails on a photo). store-shots.yml takes the App Store's photos.
# Since 1.2.2 (docs/R1_2_2.md §6.3) the macOS part also checks that only Views/AgeRangeAsker.swift imports
# DeclaredAgeRange ("Age range isolation"), and the built app loads it weakly ("Weak link of DeclaredAgeRange").
# Since 1.3 (docs/M7C_CONTRACT.md §6.4, §10.6) the macOS part also checks that 1.2.3's tests of the one-page path
# are the bytes of 43fe366 (tools/span/TESTS_1_2_3.sha256), and KitChecks reads the compat-span fixtures; at S6 the
# frozen data code's table was made again from the submission commit (20 files, "Data code frozen (re-based in 1.3)").
# A push to the branch r13-quick, or to a branch r13-q-<track> (S5's parallel tracks, docs/M7C.md S5) (§10.6 速い確かめの
# 道) runs the first job only, without its photos, UI tests and repeated sync engine tests, and of the app's unit
# tests only the Span ones (QUICK below).
# 1.3's wave C2 (docs/M7C.md, wave C1's lead decision 7): the UI tests on an iPhone are a job of their own, ui-tests
# ("UI tests (iPhone)"), so the first job stays well inside its limit.
# The pinch hint's two photos of the first job are taken once more when they were written after the hint's 20 s (lead
# decision 6).
# A sixth job, span-shots-app ("span-shots (1.3 app)", docs/M7C_CONTRACT.md §10.5 (2)), photographs the joined pages
# of the normal app: bands, the pairs before and after a shift with their gate, the old versions' margins with their
# controls, the neighbour ink's PDF, and on r13 and r13-s5c* ten languages of the guide, 設定 › ページ and N-8. S6
# (docs/M7C_CONTRACT.md §11.1 4) took out the prototype: its job span-shots (1.3 prototype), the check that project.yml
# has no SPAN_PROTOTYPE and the test of the prototype's gate (the tag r13-proto-1 keeps them); the self-test of
# tools/shots/shift_pair.swift that ran in that job is span-shots-app's now.
# 1.4 (docs/M7D_CONTRACT.md §3, D0: only the Xcode changes): every job but compat-v1.0 runs on the image `xcode-27` with
# Xcode 27.2, chosen by what `xcodebuild -version` says (a release build; none fails the job, §3.1); compat-v1.0 stays on
# macos-26 with Xcode 26.6 (§3.9). Each job that boots a simulator first checks that the simulators of its table are there
# (§3.2: the 6.9-inch iPhone is now the iPhone 18 Pro Max, the iPad mini (A17 Pro) stays on iOS 27.0) and afterwards that
# the devices it took are the table's; a missing one fails the job instead of a warning. XcodeGen is 2.46.0 from its
# release zip, pinned by sha256 (tools/ci/install-xcodegen.sh, §3.3 4), in every job. env.txt also has the Xcode's path,
# the runner image, the runtimes, XcodeGen and Python (§3.3 3). The macOS part checks 1.3's tests and fixtures against the
# bytes of 955fe67 (tools/span/TESTS_1_3.sha256, FIXTURES_1_3.sha256, §5.5). The quick lane takes r14-quick and r14-q-*
# too (§3.10); on r14-q-m1, the branch of the app's mutations (§5.3 6, §6), it runs every unit test class and compat-v1.0
# runs too (MUTATIONS). The iPhone Duo is photographed by .github/workflows/duo.yml, never here (§3.10, 0d-45).
# 1.4's D1 (docs/M7D_CONTRACT.md §3.10): KitChecks' threshold for its two new sections ("duo (1.4)", "window & finger
# (1.4)"), the idiom watch (tools/duo/idiom_check.py, §4.1), the check that project.yml has no DUO_HINGE, D1's new unit test
# classes in the quick lane, and in compat-v1.0 the real 1.3 (955fe67) as a partner (§5.3) and a missing Xcode 26.6 failing
# the job (§3.9).
# 1.4.1's D0 (docs/R1_4_1_CONTRACT.md, CI only): the branch names of 1.4 are kept and 1.4.1's are added the same way —
# the quick lane r141-quick and r141-q-* (QUICK), the app's mutations on r141-q-m1 (MUTATIONS), the language photos on
# r141, and the branches r141-duo* left to duo.yml. J-4's reference for 1.4.1 is tools/l10n/ja-baseline-ref-1.4.1.txt
# (2fb8fb1, TestFlight 1.4 build 28).
# 1.4.2's D0 (docs/R1_4_2_CONTRACT.md §6.5, §9.1 D0, 0f-27, 0f-28; CI only): the names of 1.4 and 1.4.1 are kept and
# 1.4.2's are added the same way — the quick lane r142-quick and r142-q-* and, new in 1.4.2, the work branches r142-w-*
# (QUICK: a work branch pushed for its own check runs the quick lane only and never a full run; in 1.4.1 a push of an
# r141-w-* branch started a full run that took the runners of another, docs/R1_4_1.md, P1), the app's mutations on
# r142-q-m1 (MUTATIONS; compat-v1.0 runs there too), the language photos on r142, and the branches r142-duo* left to
# duo.yml. The quick lane also names 1.4.2's new unit test classes (§6.1), and the 16 test files 1.4.1 added are frozen at
# the bytes of fbd1f7a in tools/span/TESTS_1_4_1.sha256 (§5.5). J-4's reference for 1.4.2 is
# tools/l10n/ja-baseline-ref-1.4.2.txt (fbd1f7a, 1.4.1's build 31).
# 1.4.3's D0 (docs/R1_4_3_CONTRACT.md §12.1, §12.2, §8.5, §14.1 D0, 0g-29, 0g-40, 0g-41; CI only): the names of 1.4,
# 1.4.1 and 1.4.2 are kept and 1.4.3's are added the same way — the quick lane r143-quick, r143-q-* and the work
# branches r143-w-* (QUICK and the jobs' if:), the app's mutations on r143-q-m1 (MUTATIONS; compat-v1.0 runs there too),
# the language photos on r143, and the branches r143-duo* left to duo.yml. The quick lane also names 1.4.3's new unit
# test classes (§11.2), and the 15 test files 1.4.2 added are frozen at the bytes of 57ffd0f in
# tools/span/TESTS_1_4_2.sha256 (§8.5). J-4's reference for 1.4.3 is tools/l10n/ja-baseline-ref-1.4.3.txt (57ffd0f,
# 1.4.2's build 32).
# 1.4.3's D1b (docs/R1_4_3_CONTRACT.md §11.3, §12.1, §12.4): the UI test step also runs SpanMonthYearUITests (`span-my UI:`;
# its step 55 min and its job 70), and a seventh job, span-shots-my, photographs the joined months (24 photos and a PDF on
# four devices, artifact "span-shots-my", kept 7 days; outside J-4 and ja-baseline.yml). It `needs` compat-v1.0, so it
# takes a runner only after the six others had theirs (macOS runs 5 jobs at once). D1y (§11.3, §12.1, §12.4) adds the
# years: SpanMonthYearUITests' year (its step 60 min and its job 75), span-shots-my's 22 photos of the joined year (46 in
# all, the PDF still the month's one; its photos' step 140 min and its job 160), and the unit tests' `span weight:` lines
# (SpanWeightLogTests, §3.10) in the summary of the step after them.
# 1.4.4's D0 (docs/R1_4_4_CONTRACT.md §6.1, §6.2, §5.3, §8.1 D0, 0h-1, 0h-14, 0h-19, 0h-30; CI only): the names of 1.4,
# 1.4.1, 1.4.2 and 1.4.3 are kept and 1.4.4's are added the same way — the quick lane r144-quick, r144-q-* and the work
# branches r144-w-* (QUICK and the jobs' if:), the app's mutations on r144-q-m1 (MUTATIONS; compat-v1.0 runs there too),
# the language photos on r144, and the branches r144-duo* left to duo.yml. The quick lane also names 1.4.4's new unit
# test classes (§5.4, §6.1), and the 15 test files 1.4.3 added that 1.4.4 does not rewrite are frozen at the bytes of
# ebf8e8b in tools/span/TESTS_1_4_3.sha256 (§5.3). J-4's reference for 1.4.4 is tools/l10n/ja-baseline-ref-1.4.4.txt
# (ebf8e8b, 1.4.3's build 33).
# 1.4.4's D1 (docs/R1_4_4_CONTRACT.md §5.4, §5.5, §6.1, §6.5, 0h-17): the UI test step also runs FixedRowsUITests
# (`fixed-rows UI:`; its step 65 min and its job 80), the unit tests' `fixed rows weight:` lines (SpanSessionFixedRowsTests,
# a reference) go into the summary of a step of their own, and an eighth job, fixed-rows-shots, photographs handwriting
# past a cell's bottom on the month and the year (`--screenshot-overflow`: 8 photos on the 13-inch iPad and the 6.9-inch
# iPhone and the month's PDF, artifact "fixed-rows-shots", kept 7 days; outside J-4 and ja-baseline.yml). It `needs`
# compat-v1.0, as span-shots-my does.
# 1.4.5's D0 (docs/R1_4_5_CONTRACT.md §6.1, §6.3, §8.1 D0, 0j-1, 0j-20, 0j-40; CI only; cut from main 5583b0e, 1.4.4 as
# released): the names of 1.4 to 1.4.4 are kept and 1.4.5's are added the same way — the quick lane r145-quick, r145-q-*
# and the work branches r145-w-* (QUICK and the jobs' if:), the app's mutations on r145-q-m1 (MUTATIONS; compat-v1.0 runs
# there too), the language photos on r145, and the branches r145-duo* left to duo.yml. The quick lane also names 1.4.5's
# new unit test classes (§5.4) and the three frozen sync engine classes its first list did not meet (SyncEngineTests,
# SyncEngineEraseFetchTests, SyncEngineZoneAccountTests); the repeated sync engine tests also name 1.4.5's classes over
# the live engine (§6.1), and the UI tests' grep the `sync tap UI:` lines (§5.5). No new job, no new frozen table (§5.3,
# 0j-22). J-4's reference for 1.4.5 is tools/l10n/ja-baseline-ref-1.4.5.txt (b12b648, 1.4.4's verified commit, build 34).
# 1.5's D0 (docs/R1_5_CONTRACT.md §6.1, §6.2, §5.3, §1.1, §8.1 D0, 0i-1, 0i-25, 0i-26, 0i-28; CI only): the names of 1.4
# to 1.4.4 are kept and 1.5's are added the same way — the quick lane r15-quick, r15-q-* and the work branches r15-w-*
# (QUICK and the jobs' if:), the app's mutations on r15-q-m1 (MUTATIONS; compat-v1.0 runs there too), the language photos
# on r15, and the branches r15-duo* left to duo.yml. Each name is written == 'r15', == 'r15-quick', == 'r15-q-m1',
# startsWith(…, 'r15-q-') or startsWith(…, 'r15-w-'), never startsWith(…, 'r15'), which a later r150 would meet.
# r15-alt-* (never merged, §5.8, §8.1 S0'') is not a quick lane: its own build.yml takes the other jobs out. The quick
# lane also names 1.5's new unit test classes (§5.5, §6.1), the 7 test files 1.4.4 added are frozen at the bytes of
# b12b648 in tools/span/TESTS_1_4_4.sha256 (§5.3), and J-4's reference for 1.5 is tools/l10n/ja-baseline-ref-1.5.txt
# (b12b648, 1.4.4's build 34). The steps that came within 10 min of their limits in 1.4.4's V (run 46435922519) get 15
# min or more over their longest finished attempt, the UI tests' step and job and fixed-rows-shots' job get the room
# 1.5's new tests are expected to take, and the Localized XCUI step takes its photos once more after a new boot when the
# simulator failed, as span-shots-my does (§6.1; the numbers in docs/R1_5.md, D0).
# 1.5's D1 (docs/R1_5_CONTRACT.md §2, §5.4, §5.6, §6.1, §6.5, 0i-24, 0i-26; C's part): KitChecks' threshold is 43084 (the
# count 43134 with the section "event drag (1.5)", minus 50), the UI test step's grep shows EventDragUITests'
# `event-drag UI:` lines (the iPhone 17, 「指でも書く」 on), and fixed-rows-shots gets, after its own photos, PDF and upload,
# the steps "Event drag UI on an iPad (1.5)" (EventDragUITests on the 13-inch iPad, 「指でも書く」 off; it fails the job when
# a test fails, artifact "event-drag-ipad") and "Event shots (1.5)" (EventShotsUITests with `--screenshot-drag`: 10 photos
# on the 13-inch iPad and the 6.9-inch iPhone, artifact "event-shots", kept 7 days; outside J-4 and ja-baseline.yml), their
# counts, uploads and summary; the job 120 → 190 min (the numbers at the job and in docs/R1_5.md, D1).
# Nothing here touches iCloud: the Simulator build is unsigned (the entitlements are not embedded)
# and the test host / screenshot mode use the in-memory fake database.
# Public repository → GitHub-hosted macOS runners are free.
```

## N2 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:145-146 at 6ab5fd8

```text
    # The two branches only exist to start ja-baseline.yml and store-shots.yml with the commit of m7b
    # (docs/M7B_CONTRACT.md §7.5, 0-40); the same CI on them would only take the runners.
```

## N3 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:150-152 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.10, 0d-45): the branches r14-duo* start .github/workflows/duo.yml (the iPhone Duo's
      # jobs; r14-duo-m1 holds the UI mutations, §6); this workflow's six jobs on them as well would pass the five macOS
      # jobs that run at once.
```

## N4 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:154-154 at 6ab5fd8

```text
      # 1.4.1 (docs/R1_4_1_CONTRACT.md, D0): the same for r141-duo*.
```

## N5 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:156-156 at 6ab5fd8

```text
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.5, D0): the same for r142-duo*.
```

## N6 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:158-158 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §12.1, D0): the same for r143-duo*.
```

## N7 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:160-160 at 6ab5fd8

```text
      # 1.4.4 (docs/R1_4_4_CONTRACT.md §6.1, D0): the same for r144-duo*.
```

## N8 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:162-162 at 6ab5fd8

```text
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §6.1, D0): the same for r145-duo*.
```

## N9 · top level (before `on.push.branches-ignore`) · next step - (no job) · build.yml:164-164 at 6ab5fd8

```text
      # 1.5 (docs/R1_5_CONTRACT.md §6.1, D0): the same for r15-duo*.
```

## N10 · job build-and-test · next step "Checkout" · build.yml:175-175 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N11 · job build-and-test · next step "Checkout" · build.yml:177-206 at 6ab5fd8

> 0k-51 (L53, 2026-12-10; docs/R1_5_1_CONTRACT.md 0k-51, docs/R1_5_1.md L53): 160 → 200. Since 12/09 21:45Z every Build and test job has run on the image 20261207.0423.1, and those three are the three longest since 11/01: 138.7 and 147.1 min, and V1 (run 48500259686) cut by this limit at 160.9 with its photos at the 11-inch iPad (J-4 70 of 77) and two steps not run; the old image's longest was 121.4. The sync step took 20.7 min there (its limit is 30 now, N46), and the watch step N190 can add 3. At V1's pace with both used to their ends the job is about 180 min (an estimate); 200 keeps about 20 over it. A stalled step still stops at its own limit.

```text
    # 1.1: 75 → 90 (1.0.1's run took 56 min; 1.1 adds Compat10Tests, more unit tests and 10 shots, and a
    # simulator boot alone has taken 4 min). 1.1 fix, the lead's review: kept at 90. The last runs took
    # 52 min (run 41195642254) and 56 min (1.0.1), their UI test step about 4 min (estimated: the boot,
    # the 60 s wait, YearTapUITests' 97 s); the 8 new UI tests make that step about 7 min, its own limit
    # of 25 min adds at most 21 min to those runs (≈ 77 min), and the new unit tests well under a minute.
    # 1.2 (docs/M7B_CONTRACT.md §7.5): 90 → 110. The UI test step may now take 40 min (below). The longest
    # run so far is 1.1.1's 67.9 min with a UI test step of 11.9 (run 41922318959; e7b4d2f took 57.6, run
    # 41264726309): 67.9 − 11.9 + 3 (the lint, the data check, the bundle check, 2 more sheets, the new unit
    # tests) + 2 (the 13-inch iPad's wait) + 40 = 101, and 9 min for a slow boot (one alone has taken 4 min).
    # A job cut by this limit does not reach "Upload screenshots", so J-4's photos and the UI tests' log would
    # be lost with it. 1.2.3 (docs/R1_2_3.md §4): 110 → 120 for the repeated sync engine tests (a step of at
    # most 9 min: 101 + 9 = 110, and the slow boot's margin kept).
    # 1.3 (docs/M7C.md, wave C1's lead decision 7): 120 → 90. The UI tests and their build are the job ui-tests now
    # (below). Without them the runs of 11/14 took 79.7 − 15.4 − 1.4 = 62.9 min (run 43584152837), 82.0 − 17.3 − 1.4 =
    # 63.3 (43570477701) and at most about 93.1 − 19.4 − 2 = 72 (43552123427, the slowest runner): 90 keeps 18 min over
    # the slowest, as the old limit kept about that over the old steps.
    # 1.4 (docs/M7D_CONTRACT.md §3.3 9): 90 → 110 for D0. 1.3's last run (44474759145) took 72.2 min, and a simulator's
    # first boot on the new image takes minutes ([S4]); D0 measures it, and D1 brings the limit back if there is room.
    # 1.4 D0b (docs/M7D_CONTRACT.md §3.3 9, §3.8; docs/M7D.md, D0b): 110 → 160. D0 (run 44632524223, image
    # 20261119.0378.1) was cut by 110 in the photos of the other devices, the iPad mini's 8th photo, and the iPad Air
    # 11-inch not begun. Measured there (1.3's 44474759145 in brackets): up to the unit tests 6.4 min (5.6), the unit
    # tests 25.2 (10.5; 15.0 of it from "Testing started" to the test host, the 13-inch's first boot inside xcodebuild
    # with a 120 s lockdown time-out, 3.1 in 1.3), "Boot the simulator" 5.2 (2.9), the 13-inch's photos, sheets and log
    # 16.6 (10.3), each other device 17.5–20.4 (8.0–12.1; its `simctl boot` alone 4.7–10.6, 0.6–0.8). At that pace the
    # job is 6.4 + 25.2 + 9.4 (the repeated sync tests, skipped in D0 after the red unit tests: 5.7 in 1.3, its boot
    # slower) + 5.7 + 16.6 + 75 (the four devices) + 2.7 (the store set, the upload, the check) ≈ 141 min; 160 keeps
    # about 19 over it, as 1.3's 90 kept 18 over its slowest. The photos' handwriting retakes (§3.5 (f),
    # tools/shots/ink_retake.sh) can add about 9.5 more at that pace when many photos are short (180 s a step and the
    # takes under way, the pinch hints' second takes), which leaves about 9.5. D1 brings it back when the runs measure
    # less (§3.3 9).
```

## N12 · job build-and-test · next step "Checkout" · build.yml:212-230 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §10.6 速い確かめの道): "true" on a push to the branch r13-quick or to a branch
      # r13-q-<track> (S5's parallel tracks; concurrency is per ref, so the tracks do not stop each other), "false"
      # anywhere else. Then this job builds and runs KitChecks, the Kit's tests (CompatSpanTests among them) and the checks
      # of the macOS part (seconds), and of the app's unit tests only the Span ones ("Run unit tests on the
      # simulator"); the repeated sync engine tests, the photos and the UI tests are skipped (`env.QUICK`), and the
      # other jobs do not run (their `if:` leaves out r13-quick and r13-q-*). S5 runs there; r13 and main run
      # everything.
      # 1.4 (docs/M7D_CONTRACT.md §3.10): also on r14-quick and r14-q-<name> (D1's lane, and r14-q-m1 for the app's
      # mutations, §6); r13's names stay.
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.5, 0f-27): also on r142-quick, r142-q-<name> and the work branches r142-w-<name>
      # (a role's branch, pushed for its own check: the quick lane only, never a full run); the older names stay.
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §12.1, 0g-40): r143-quick, r143-q-<name> and the work branches r143-w-<name> the
      # same way; the older names stay.
      # 1.4.4 (docs/R1_4_4_CONTRACT.md §6.1, 0h-30): r144-quick, r144-q-<name> and the work branches r144-w-<name> the
      # same way; the older names stay.
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §6.1, 0j-20): r145-quick, r145-q-<name> and the work branches r145-w-<name> the
      # same way; the older names stay.
      # 1.5 (docs/R1_5_CONTRACT.md §6.1, 0i-26): r15-quick, r15-q-<name> and the work branches r15-w-<name> the same way
      # (by their prefixes with the hyphen, never 'r15' alone); the older names stay.
```

## N13 · job build-and-test · next step "Checkout" · build.yml:232-240 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.10, §5.3 6, §6): "true" on r14-q-m1 only, the quick branch that holds all the app's
      # mutations at once. They are caught by unit test classes that are not Span ones (WindowClassTests, PencilPhoneTests,
      # CappedOverviewWideTests, DuoFoldTests, …) and by compat-v1.0 (Real13LedgerTests), so there "Run unit tests on the
      # simulator" runs every class and compat-v1.0 runs; the photos, the repeated sync engine tests and the other jobs stay
      # off, as on every quick branch. 1.4.2 (docs/R1_4_2_CONTRACT.md §6.4, §6.5): r142-q-m1 the same way.
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §11.5, §12.1): r143-q-m1 the same way.
      # 1.4.4 (docs/R1_4_4_CONTRACT.md §5.7, §6.1): r144-q-m1 the same way.
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §5.7, §6.1): r145-q-m1 the same way.
      # 1.5 (docs/R1_5_CONTRACT.md §5.8, §6.1): r15-q-m1 the same way.
```

## N14 · job build-and-test · next step "Checkout" · build.yml:242-245 at 6ab5fd8

```text
      # J-4 (docs/M7B_CONTRACT.md §1.3, §7.5, 0-25): every screenshot launch ends with these, as in
      # ja-baseline.yml (the runner's simulator is English; without them the app would be in English since
      # 1.2 and the kanji would fall back to PingFang SC). Expanded unquoted on purpose: four words, none
      # with a space.
```

## N15 · job build-and-test · next step "Workflow file sizes (1.5)" · build.yml:252-253 at 6ab5fd8

```text
      # 1.5 (the lead's decisions L19 and L21 of 12/5; docs/R1_5.md): GitHub refuses a workflow file over 500 KB and runs
      # nothing of it (run 47426069558). Each file's size: a warning over 470,000 bytes, an error (the step fails) over 490,000.
```

## N16 · job build-and-test · next step "Select Xcode 27.2" · build.yml:266-272 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N17 · job build-and-test · next step "Required simulators (1.4)" · build.yml:316-326 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N18 · job build-and-test · in step "Required simulators (1.4)" · next step "Build TegakiKit (macOS)" · build.yml:330-330 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N19 · job build-and-test · next step "Build TegakiKit (macOS)" · build.yml:393-395 at 6ab5fd8

```text
      # The pure modules (TegakiKit: DayKit / Holidays / Layout / InkModel) build and test on macOS
      # itself, before anything touches the Simulator. KitChecks is the same check set that runs on
      # the owner's Mac without Xcode (docs/M2_CONTRACT.md §8); `swift test` runs the XCTest targets.
```

## N20 · job build-and-test · next step "Run KitChecks (macOS)" · build.yml:402-440 at 6ab5fd8

```text
      # The count is checked as a number (docs/M4B_CONTRACT.md §7.1, M4B-9; docs/M4C_CONTRACT.md §6,
      # M4C-10; docs/M5_CONTRACT.md §7.4, M5-25; docs/M6_CONTRACT.md §7.1, M6-18; docs/M7A_CONTRACT.md
      # §7.1): 1.1 counts 24446 (1.0.1's 23446 + 578 for the "growing paper", "date taps" and "stroke
      # budget (1.1)" sections + 278 for "compat with 1.0 (K-7)" on K's fixtures + 144 for the 8
      # fixtures of the ledger and the screenshot mode); 1.1.1 (docs/R1_1_1.md) counts 24929 (+ 244 for
      # the loops over the taller paper + 239 for the changed checks and the section "opening zoom and
      # top-aligned paper (1.1.1)"); 1.2 (docs/M7B_CONTRACT.md §7.1, §10.8; the split is in docs/M7B.md, K2)
      # counts 29470 (+ 4541 for the sections "languages", "kit strings", "date text", "holidays", "holiday
      # geometry" and "week start"); 1.2.1 (docs/R1_2_1.md §2.7) counts 29504 (+ 34 for the section "review
      # prompt (1.2.1)"); 1.2.2 (docs/R1_2_2.md §6.1) counts 29982 (+ 478 for the section "age range (1.2.2)"),
      # and 1.2.3 keeps it; 1.3 (docs/M7C_CONTRACT.md §10.1; the split is in docs/M7C.md) counts 36968 (+ 819
      # for the section "span (1.3)": the joined pages' names, plan, window table, bottom floors and layout,
      # + 6167 for "span ink (1.3)": the save guard, the composer and its page deltas (the safety net tried
      # without each of the random edits' deltas in turn), and the 13 compat-span fixtures of
      # TegakiKit/Tests/Fixtures/compat-span read byte for byte and through the frozen 1.0 copy); with the week
      # memo (§5; docs/M7C.md, 週のメモ) 1.3 counts 38060 (+ 1021 for the section "week memo (1.3)": 1.2.3's week
      # without the memo, the memo's shape, cells, events, growth, overview, floors, window and names; + 71 in "span
      # ink (1.3)" for fixture 4's three files, so 16 compat-span files in all); with the iPhone's landscape overview
      # cap (§3.6, P-B6 イ; docs/M7C.md) 1.3 counts 40020 (+ 1960 for "overview cap (1.3)": the rule, the capped
      # window table, the zoom limits, the all-day lanes, the paper area's own orientation, the iPads and cappedBounds).
      # 1.4 (docs/M7D_CONTRACT.md §4.6, §6; D1) counts 40794 (+ 345 for "duo (1.4)": the Duo's paper areas, measured or
      # estimated, on the iPhone's plan with and without the cap, their V, R, largest window and lowest zoom, the all-day
      # band at 35 %, the 1.3-against-1.4 rows at the border; + 429 for "window & finger (1.4)": WindowClass (isWide,
      # openingKind, usesFormSheet, capsOverview, Opening) and FingerDefault (origin, every row of §4.8's table, the
      # rollback, the order, touches)); each of the two also prints "<n> checks in this section", a line that is not a check.
      # With the outer screen measured (D1d, §4.2: duo-shots run 44696154794) 1.4 counts 40826: "duo (1.4)" has 377 (+ 32:
      # 4 measured outer rows of 10 checks for the 8 estimated ones, − 40, and the 9 measure lines as CI printed them, 8
      # checks each, + 72; the inner screen's rows stay estimates, path 3).
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §11.1, §8.3; D1a) counts 42380 (+ 1397 for "span month & year (1.4.3)": the
      # month's and the year's floors, the three month forms, the caps, the floor policy and scrollDelta across a shift;
      # + 157 for "compat-span-143 (1.4.3)": the fixtures 8-13 the Kit's joined path writes). The lead raised the
      # threshold with this count (docs/R1_4_3.md, D1a), as 1.3 and 1.4 did; D1b and D1y read it again.
      # 1.4.3's China 2027 (docs/R1_4_3.md; 8df825b) adds 9 checks to "holidays", 42389, which 1.4.3's V and 1.4.4 kept with
      # the threshold as it was. 1.5 (docs/R1_5_CONTRACT.md §5.4, §5.7; docs/R1_5.md, D1a) counts 43134 (+ 745 for the
      # section "event drag (1.5)", EventDragChecks.swift: moved, resized, draft, liftable, day and minute, target with and
      # without keepingPage, autoScrollSpeed, the finger's slop and the DST days; it also prints "745 checks in this section",
      # a line that is not a check). The lead raised the threshold with this count where D1 merges K (docs/R1_5.md, D1a, the
      # lead's decision 1), as 1.4.3 did; a tree without K (D0, 42389) is below it.
      # The threshold is that number minus 50, so anything below 43084 means a section or a fixture went missing.
```

## N21 · job build-and-test · next step "The compat-span fixtures the Kit writes (after a failed KitChecks)" · build.yml:450-457 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §4.2, §6.3): KitChecks compares the committed compat-span fixtures with what
      # the Kit's joined path writes and fails when one is missing or differs. Then, as the unit tests do for
      # compat11 (TEGAKI_FIXTURE_OUT, below), the files the Kit writes here go into shots/fixtures/compat-span
      # (uploaded with the screenshots) for the lead to read; the committed ones are made again on a Mac with
      # `swift run --package-path TegakiKit KitChecks --write-compat-span-fixtures`. Only after a red step,
      # only when a compat-span check failed; never fails the job itself. 1.4.3: the pattern ends in ':' or ' '
      # ("compat-span:", "compat-span 4:", "compat-span 1.0:"), so a failed compat-span-143 check (the next step's) does
      # not run this one.
```

## N22 · job build-and-test · next step "The compat-span-143 fixtures the Kit writes (after a failed KitChecks)" · build.yml:470-473 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the same for the compat-span-143 fixtures (the month and the year joined
      # sideways, KitChecks' section "compat-span-143 (1.4.3)"): after a red step, when one of its checks failed, the files the
      # Kit writes go into shots/fixtures/compat-span-143 for the lead to read; made again on a Mac with
      # `swift run --package-path TegakiKit KitChecks --write-compat-span-143-fixtures`. Never fails the job itself.
```

## N23 · job build-and-test · next step "Frozen 1.0 copy" · build.yml:491-494 at 6ab5fd8

```text
      # 1.1 (docs/M7A_CONTRACT.md §1.4, §7.4, K-7): the frozen copy of 1.0's InkModel (TegakiKit/Tests/
      # Compat10, made from commit a21e469) is never edited; FROZEN.sha256 lists its 11 files (not
      # Checks/), so every line is found in that directory. The compat-v1.0 job below checks the copy
      # against the real 1.0.
```

## N24 · job build-and-test · next step "Localization lint" · build.yml:500-502 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md §2.7): the 14 rules on the languages (no Japanese outside the keys, every
      # key in ten languages, the generated files are what the sources give, the week start reaches every
      # call, the store's texts). L-12 only warns. No git, no writes.
```

## N25 · job build-and-test · next step "Age range isolation" · build.yml:508-511 at 6ab5fd8

```text
      # 1.2.2 (docs/R1_2_2.md §6.3): Apple's DeclaredAgeRange (iOS 26) is imported by one file only
      # (Views/AgeRangeAsker.swift, behind #available), the entitlements file asks for it (read with
      # PlistBuddy: `plutil -extract` reads every '.' of the key as a separator, §4), and the mark of the
      # check build (AGE_FORCE, §6.4; testflight.yml's input `age_force`) never gets into project.yml.
```

## N26 · job build-and-test · next step "The hinge tests' mark (1.4)" · build.yml:533-535 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.10, §4.9, §6): the mark of the hinge's UI tests (DUO_HINGE: DuoHingeUITests is compiled
      # only with it) is given by duo.yml's job duo-hinge alone, on its xcodebuild line; it never gets into project.yml, so
      # no other build (this one, TestFlight's) compiles those tests. The same shape as the AGE_FORCE check above.
```

## N27 · job build-and-test · next step "The idiom watch (1.4)" · build.yml:545-551 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §4.1, 0d-19): the layout goes by the window's size and the iPhone Duo is told by the
      # Pencil's touch and the hinge, never by the kind of device. tools/duo/idiom_check.py reads the code of every Swift file
      # of Sources/TegakiCalendar but the 20 frozen ones (tools/l10n/lint-skip.txt) and fails on a line that reads the idiom,
      # the interface orientation or the device's orientation without a row in tools/duo/idiom-allow.txt (the list is
      # exactly the code's: a row that covers no line fails too), and on any UIScreen.main or model name (utsname,
      # hw.machine, UIDevice.current.model, "iPhone1…9), which never go on the list. Its self-test first (made-up files it
      # must pass and fail). No git, no writes.
```

## N28 · job build-and-test · next step "Data code frozen (re-based in 1.4.1, 1.4.3 and 1.5)" · build.yml:558-574 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md §1.1 D14, §1.5, 0-47): the files of the handwriting's data are frozen. Until 1.3
      # the table held 18 files at the bytes of 1.1.1, except Sync/SyncEngine.swift, whose line was 1.2.3's
      # (docs/R1_2_3.md §3.10) and then that of the H4 and G4 fixes (docs/M7B.md).
      # 1.3 (docs/M7C_CONTRACT.md §6.4, D9): while 1.3 was made, the four files it may change (Ink/InkLedger.swift,
      # Ink/InkCanvasView.swift, Ink/InkOverlayView.swift, Sync/SyncEngine.swift) got their row rewritten in the commit
      # that changed them (step 2). At the submission (S6, steps 4–5) the table was made again from that commit's own
      # tree, paths from the repository's top, sorted, no comment lines: the 18 files at 1.3's bytes (InkLedger.swift,
      # InkCanvasView.swift and SyncEngine.swift differ from 43fe366, the 15 others are its bytes) and the two InkModel
      # files 1.3 added, SpanGuard.swift and SpanComposer.swift: 20 rows, and tools/l10n/lint-skip.txt lists the same 20
      # (frozen for 1.4, so the lint does not read them). The base commit is in docs/M7C.md. A change to one of the 20
      # before 1.3 is submitted makes the table again in its last commit, and the lint is run on it by hand first, with
      # the changed files taken out of lint-skip.txt for that run only (L-7, L-8, L-13 and L-14 would not read their new
      # code otherwise; review S6-RM-5); from 1.4 the version that touches the handwriting's data takes the real 1.3
      # (the base commit) as a compatibility partner too (§6.4). The file keeps its name (D9: this step reads it by name).
      # 1.5 (docs/R1_5_CONTRACT.md §4.5 step 6, R4): row 1 (Ink/InkCanvasView.swift) re-based by Z in the D1b commits that
      # changed that file, each with its row (the value at d06097c: cbb0c4b34454…; the table is the truth); only the name
      # changes here, the shasum line stays.
      # 1.7 (the wide erase; the way of docs/R1_4_1_CONTRACT.md §5.4): rows 1 (Ink/InkCanvasView.swift) and 2
      # (Ink/InkLedger.swift) re-based in the commits that changed them; every changed line is in docs/R1_7.md.
      # Only the name changes here, the shasum line stays; 20 rows as before.
```

## N29 · job build-and-test · next step "The tests of 1.2.3 unchanged (1.3)" · build.yml:580-584 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §6.4, D9): the 8 test files of 1.2.3 that guard the one-page path (6 of the
      # app's unit tests, PaperGrowthTests and Compat10FixtureTests) are the bytes of commit 43fe366, so the new
      # path never passes by rewriting the old tests; new tests go into new files (§10.2). One exception, the lead's
      # (11/15): SyncEngineTests.swift, whose two expected call lists test16 and test23 G4 changed (M4_CONTRACT §8.2
      # 16, 23: the account is confirmed before a zone recovery and before 「全て消す」); nothing else in it.
```

## N30 · job build-and-test · next step "1.3's tests unchanged (TESTS_1_3)" · build.yml:590-595 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §5.5, 0d-17): the test files that 1.2.4 and 1.3 added to guard the data, the sync, the
      # ledger, the canvas, the joined pages, the screenshot mode, the guide's cards and the settings, the older tests of what
      # 1.4 touches (PaperView, SpanPlan, the screenshot mode, the cards' record), the compat-span tests and four sections of
      # KitChecks are the bytes of 955fe67 (1.3, build 26), so a test that fails with the new SDK is not passed by rewriting
      # it (§5.5 (a)(b) say when a row may change: in its own commit, with the run and the reason in docs/M7D.md). 29 rows,
      # each made from 955fe67's blob with §5.5's printf line, not from a tree; 1.2.3's 8 files stay in TESTS_1_2_3.
```

## N31 · job build-and-test · next step "1.4.1 tests frozen (1.4.2)" · build.yml:601-607 at 6ab5fd8

```text
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §5.5, 0f-28): the 16 test files that 1.4.1 added and 1.4.2 has no reason to rewrite
      # (13 unit tests: the header, the hand, 等倍, the toolbar's edge, grip and 「動かす」, the screenshot mode's hand and
      # palette; 3 UI tests: HeaderRoomUITests, PaletteMoveUITests, ZoomResetUITests) are the bytes of fbd1f7a (1.4.1 as
      # released, build 31), so 1.4.2's work on ToolbarView, ToolbarLogic and CalendarRootScreen never passes by weakening
      # them: a test of the table that fails is answered in the code, and a test found wrong stops the work for the lead's
      # decision (§5.5). Left out: PaletteShotsUITests (1.4.2 adds its photos) and the files 1.4.1 rewrote. 16 rows, each made
      # from fbd1f7a's blob with M7D_CONTRACT §5.5's printf line, sorted; TESTS_1_3, TESTS_1_2_3 and FIXTURES_1_3 stay.
```

## N32 · job build-and-test · next step "1.4.2 tests frozen (1.4.3)" · build.yml:613-620 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.5, 0g-29): the 15 test files that 1.4.2 added (11 unit tests: the pen colours'
      # slots, panel, rim and round trip, the memo paper's style, drawing and redrawing, the screen's wiring of the colour
      # panel, the screenshot mode's colours and memo paper; 4 UI tests: ColorPanelPadUITests, ColorPanelUITests,
      # MemoPaperShotsUITests, MemoPaperUITests) are the bytes of 57ffd0f (1.4.2 as released, build 32), so 1.4.3's work on
      # the month's paper (memo.minY, from which MonthPaper draws its lines and dots) and the screen never passes by
      # weakening them: a test of the table that fails is answered in the code, and a test found wrong stops the work for
      # the lead's decision. None is left out (1.4.3 adds no photo row to any of them). 15 rows, each made from 57ffd0f's
      # blob with M7D_CONTRACT §5.5's printf line, sorted; TESTS_1_4_1, TESTS_1_3, TESTS_1_2_3 and FIXTURES_1_3 stay.
```

## N33 · job build-and-test · next step "1.4.3 tests frozen (1.4.4)" · build.yml:626-637 at 6ab5fd8

```text
      # 1.4.4 (docs/R1_4_4_CONTRACT.md §5.3, 0h-14): the test files that 1.4.3 added and 1.4.4 does not rewrite (9 unit
      # tests: the year's all-day events, the month's paper lines, the screen's paths, the screenshot mode, the guide's
      # cards, the joined kinds, the weight log, the sticky headers and the zoom reset of the month and the year; 2 UI
      # tests: SpanMonthYearShotsUITests and SpanMonthYearUITests, which does not lean on handwriting growing a row,
      # §5.5; the Kit's SpanMonthYearChecks, CompatSpan143Checks, CompatSpan143Tests and CompatSpan143Fixtures) are the
      # bytes of ebf8e8b (1.4.3's verified commit, build 33), so 1.4.4's work on the month's and the year's rows
      # (FixedRows) and the month's PDF never passes by weakening them: a test of the table that fails is answered in
      # the code, and a test found wrong stops the work for the lead's decision. Left out until they are rewritten
      # (§5.2): SpanSessionMonthYearTests, InkCanvasMonthYearTests, PDFMonthYearTests and PaperSpanMonthYearTests, whose
      # rows C adds from the merged tree's blobs in one commit after W1s, W1z and W1p (19 rows now: the 4 rows added after r144-w-all's quick lane went green). 15 rows were made
      # from ebf8e8b's blob with M7D_CONTRACT §5.5's printf line, sorted; TESTS_1_4_2, TESTS_1_4_1, TESTS_1_3,
      # TESTS_1_2_3, FIXTURES_1_3 and FIXTURES_1_4_3 stay.
```

## N34 · job build-and-test · next step "1.4.4 tests frozen (1.5)" · build.yml:643-650 at 6ab5fd8

```text
      # 1.5 (docs/R1_5_CONTRACT.md §5.3, 0i-25): the 7 test files that 1.4.4 added (5 unit tests: FixedRowsTests,
      # InkCanvasFixedRowsTests, PDFFixedRowsTests, ScreenshotModeOverflowTests and SpanSessionFixedRowsTests; 2 UI tests:
      # FixedRowsUITests and FixedRowsShotsUITests, to which 1.5 adds no photo: its events' photos are a new file,
      # EventShotsUITests, §6.5) are the bytes of b12b648 (1.4.4's verified commit, build 34), so 1.5's work on the canvas,
      # the events and the screen never passes by weakening them: a test of the table that fails is answered in the code,
      # and a test found wrong stops the work for the lead's decision (1.5 makes no exception (d), §5.1). The 4 files 1.4.4
      # rewrote are rows of TESTS_1_4_3 already. 7 rows, each made from b12b648's blob with M7D_CONTRACT §5.5's printf
      # line, sorted; TESTS_1_4_3, TESTS_1_4_2, TESTS_1_4_1, TESTS_1_3, TESTS_1_2_3, FIXTURES_1_3 and FIXTURES_1_4_3 stay.
```

## N35 · job build-and-test · next step "1.3's fixtures unchanged (FIXTURES_1_3)" · build.yml:656-661 at 6ab5fd8

```text
      # 1.4 (§5.5): every file of the folders compat11, compat-span (with its MANIFEST) and CompatFixtures and the two
      # EXPECTED_MIN are the bytes of 955fe67 (37 rows; until 1.4 only Compat10's FROZEN.sha256, DATA_1_1 and TESTS_1_2_3
      # were checked by hash, and the JSON could be written again from TEGAKI_FIXTURE_OUT). The three folders also hold
      # exactly the table's files: 1.4 makes no new fixture (§5.1), so a file added or taken away fails as well. A folder's
      # files are git's, tracked or untracked but not ignored (compat11's large y-2026.* are made again on every run and
      # ignored by its .gitignore, which is one of the rows).
```

## N36 · job build-and-test · next step "1.4.3's fixtures unchanged (FIXTURES_1_4_3)" · build.yml:677-682 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the new folder compat-span-143 (fixtures 8–13: the month and the year joined
      # sideways, made by `KitChecks --write-compat-span-143-fixtures` through the Kit's joined path) is frozen the same way:
      # every file of it with its MANIFEST, 9 rows, sorted, and the folder holds exactly the table's files, so a file added or
      # taken away fails as well. FIXTURES_1_3 and its three folders stay byte for byte (the step above). A fixture made again
      # on purpose rewrites its row here and its hash in TegakiKit/Tests/CompatSpan143Tests in the same commit, with the reason
      # in docs/R1_4_3.md.
```

## N37 · job build-and-test · next step "Install XcodeGen" · build.yml:697-699 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N38 · job build-and-test · next step "The project's known regions" · build.yml:711-713 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md §2.2): what XcodeGen made of the String Catalogs. Its version was not
      # pinned (brew has no old versions), so docs/M7B.md records this; "Localized bundle check" is the guard.
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4): pinned at 2.46.0 ("Install XcodeGen").
```

## N39 · job build-and-test · next step "Weak link of DeclaredAgeRange" · build.yml:734-737 at 6ab5fd8

```text
      # 1.2.2 (docs/R1_2_2.md §6.3, §3.8): every binary of the built app that loads DeclaredAgeRange loads it
      # weakly (LC_LOAD_WEAK_DYLIB), so iOS / iPadOS 17–18, which do not have it, still launch the app. A Debug
      # build may keep the app's code in TegakiCalendar.debug.dylib, so both are looked at. A strong load
      # fails the job; no binary loading it is only a warning. testflight.yml checks the Release archive.
```

## N40 · job build-and-test · next step "Localized bundle check" · build.yml:766-771 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md §2.2, §7.5, 0-4, 0-5): the built app has the ten languages (a `.lproj` that
      # is missing or named a little differently gives its users English without a word), the holidays and
      # their licence, not the alias UK.json and no right-to-left language, the privacy manifest's reasons
      # (CA92.1 UserDefaults; 35F9.1 system boot time, the frozen InkCanvasView needs it), and Xcode did not
      # add keys to the catalogs (SWIFT_EMIT_LOC_STRINGS is NO). If the catalogs give no `.lproj`, 0-4 says
      # what to do (build.py --format strings); if HolidayData is missing, §2.2 (Resources/HolidayData).
```

## N41 · job build-and-test · next step "Pick a simulator (13-inch iPad preferred)" · build.yml:806-810 at 6ab5fd8

```text
      # The primary simulator (unit tests, 4 pages, 6 sheets): the first name, in sorted order, that
      # starts with "iPad Pro 13-inch", else "iPad Air 13-inch", else any iPad, else any iPhone
      # (docs/M4B_CONTRACT.md §6.1: the runner has no "iPad Pro 13-inch (M4)", so the choice is by
      # prefix and deterministic). Until 1.3 the literal "iPhone 17" was the last resort (the step never failed);
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the name chosen must be the table's "iPad Pro 13-inch (M5)", or the step fails.
```

## N42 · job build-and-test · next step "Run unit tests on the simulator" · build.yml:840-924 at 6ab5fd8

```text
      # The iPhone UI test (1.0.1) has its own step, on an iPhone (since 1.3's wave C2 in the job ui-tests).
      # 1.1 (docs/M7A_CONTRACT.md §7.4, 0-23): InkLedgerTests.testLedgerWritesTheCompatShapes (ledger-*.json) and ScreenshotModeTests.
      # testDemoPagesMatchCompatFixtures (screenshot-*.json) compare the page JSON they make with the
      # committed fixture in TegakiKit/Tests/Fixtures/compat11 and, when it is missing or differs, write
      # theirs into TEGAKI_FIXTURE_OUT and fail (xcodebuild hands a TEST_RUNNER_-prefixed variable to the
      # test runner without the prefix). shots/fixtures goes up with the screenshots; the lead reads the
      # files and commits them. 1.1 fix (the lead's review): the output is also kept in
      # $RUNNER_TEMP/unit-tests.log (not uploaded) for the next step. 1.2 (docs/M7B_CONTRACT.md 0-25): the
      # unit tests are in Japanese whatever the simulator's language is (their old expectations are Japanese).
      # 1.3 (docs/M7C_CONTRACT.md §10.6): on r13-quick (QUICK) only the Span classes of Tests/TegakiCalendarTests
      # that exist so far (`*SpanTests`, `SpanSessionTests`, `ScreenEraseTests`, `OnePageSession…Tests`, found by
      # their `class` lines, `@MainActor final class …:` on one line too; S5 adds them), each with -only-testing;
      # none yet → the step says so and ends. S5 wave A's decision 10 (docs/M7C.md): SettingsPageSectionTests (設定 ›
      # ページ and the guide, §10.2 U) too; wave C's ScreenPathsSpanTests, ScreenPathsCanvasSpanTests and
      # ScreenshotModeSpanTests are found by the `SpanTests` ending.
      # 1.4 (docs/M7D_CONTRACT.md §3.2): on the table's 13-inch iPad by its UDID ("Required simulators"), iOS 27.2: by its
      # name alone xcodebuild may take the same name on iOS 27.0. The photo steps below find it booted. On r14-q-m1
      # (MUTATIONS, §6) every class runs, as off the quick lane: the mutations there are caught by classes of every kind.
      # 1.4 D1 (§3.10, §6): the quick lane (r14-quick, r14-q-*) also runs D1's new classes, each by its whole name:
      # WindowClassTests, PencilPhoneTests, CappedOverviewWideTests, OnePageRevealTests, SnapshotScaleTests and DuoFoldTests
      # (role S) and PaperViewScaleTests (role P); a class not written yet is not found and not run. D1b: MeasureLineFileTests.
      # D1d: PageHeaderRoomTests (the header's tight row on the Duo's outer screen; pure, no layout).
      # 1.4.1 (docs/R1_4_1_CONTRACT.md §6.1, §6.6, 0e-23): the quick lane (r141-quick, r141-q-*) also runs 1.4.1's new classes,
      # each by its whole name: HeaderOrderTests, HandSettingTests, ScreenshotModeHandPaletteTests and HeaderGlyphTests (the
      # header and the hand; PageHeaderRoomTests, rewritten, stays), InkCanvasZoomResetTests, InkCanvasSpanZoomResetTests and
      # InkCanvasWidthCentreTests (等倍 and 0d-44), ToolbarPlacementTests and PaletteGripTests (the toolbar, D1b); a class not
      # written yet is not found and not run. D2: HeaderTitleTests (the short title on an iPhone's wide row, §3.4). The rework
      # (§16.5, §16.6, §16.8): ZoomResetTargetTests (等倍's target of each kind, role Z) and ZoomFitWiringTests (the screen's
      # 等倍 of the week and the day: ScreenPaths' `fit:`, `--screenshot-zoom fit`, the two canvases' wires, role S). The
      # second rework (§17.4): PaletteMoveButtonTests (the 「動かす」 button: where it shows, tap or drag, the choices, VoiceOver).
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.1, §6.5, 0f-27): the quick lane (r142-quick, r142-q-*, r142-w-*) also runs 1.4.2's
      # new classes, each by its whole name: PenSlotsTests, ColorPanelLogicTests, ColorPanelWatchTests, SwatchRimTests,
      # ColorPanelFitTests and InkColorRoundTripTests (the pen colours, role T), ColorPanelWiringTests and
      # ScreenshotModeColorMemoTests (the screen, role S), MemoPaperStyleTests, MemoPaperDrawTests and MemoPaperRedrawTests
      # (the memo paper, role M). D0 names them before they are written; a class not written yet is not found and not run.
      # The classes 1.4.2 only adds to (ToolbarLogicTests, AppSettingsTests, SettingsScreenTests, §6.2) run off the quick
      # lane and on r142-q-m1.
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §11.2, §12.1, 0g-40): the quick lane (r143-quick, r143-q-*, r143-w-*) also runs
      # 1.4.3's new classes, each by its whole name: SpanKindsTests, ScreenPathsMonthYearTests, SpanSessionMonthYearTests,
      # EventStoreModelYearTests, ZoomResetMonthYearTests, SpanGuideMonthYearTests, ScreenshotModeMonthYearTests and
      # SpanWeightLogTests (role S; SpanWeightLogTests with Z), PaperSpanMonthYearTests, MonthPaperLineTests,
      # StickyHeaderMonthYearTests and PDFMonthYearTests (role P), InkCanvasMonthYearTests (role Z). D0 names them before
      # they are written; a class not written yet is not found and not run. The tests R0 rewrites (§8.5) are in the lane
      # already (ScreenPathsSpanTests and SettingsPageSectionTests by their endings, ZoomResetTargetTests,
      # ZoomFitWiringTests and InkCanvasZoomResetTests by name); AppSettingsTests runs off the quick lane and on r143-q-m1.
      # 1.4.4 (docs/R1_4_4_CONTRACT.md §5.4, §6.1, 0h-30): the quick lane (r144-quick, r144-q-*, r144-w-*) also runs
      # 1.4.4's new classes, each by its whole name: FixedRowsTests, SpanSessionFixedRowsTests and
      # ScreenshotModeOverflowTests (role S), InkCanvasFixedRowsTests (role Z), PDFFixedRowsTests (role P). D0 names
      # them before they are written, so the role branches cut from r144 run them in their quick lane (§5.2's order); a
      # class not written yet is not found and not run. The four 1.4.3 classes 1.4.4 rewrites (§5.2:
      # SpanSessionMonthYearTests, InkCanvasMonthYearTests, PDFMonthYearTests, PaperSpanMonthYearTests) are in the lane
      # already by name.
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §5.4, §6.1, 0j-20, 0j-40): the quick lane (r145-quick, r145-q-*, r145-w-*) also runs
      # 1.4.5's new classes, each by its whole name: LeaveSenderTests, ScreenLeaveOrderTests, ForegroundPacerTests,
      # NetworkWatchTests and SyncTimeLogTests (role Y), ManualSyncTests, EventRefreshTests and SyncWiringTests (role S),
      # and the three frozen sync engine classes the first list does not meet by its endings: SyncEngineTests,
      # SyncEngineEraseFetchTests and SyncEngineZoneAccountTests (TESTS_1_2_3, TESTS_1_3; the other four frozen classes
      # 1.4.5 leans on, SyncEngineSpanTests, SpanSessionTests, ScreenEraseTests and ScreenPathsSpanTests, are met by the
      # first list's endings). D0 names the new ones before they are written, so the role branches cut from r145 run them
      # in their quick lane; a class not written yet is not found and not run. 1.4.5 D1 (role C; the contract's 第 4 版
      # §5.4, §6.1): SyncTimeLogEngineTests (T5 alone, its own class since the 第 4 版, role Y) by its whole name too, and
      # CloudKitDatabaseMapTests (not frozen; 1.4.5 adds R1, ServerWait from map's .retryLater, role Y), so the role
      # branches run R1 in their quick lane; unlike 1.4.2's and 1.4.3's classes only added to, which run off it.
      # 1.5 (docs/R1_5_CONTRACT.md §5.5, §6.1, 0i-26): the quick lane (r15-quick, r15-q-*, r15-w-*) also runs 1.5's new
      # classes, each by its whole name: EventKitServiceMoveTests, EventMoveRulesTests, EventStoreModelMoveTests and
      # DemoEventBookTests (role E), EventPressTests and InkCanvasEventPressTests (role Z), EventDragControllerTests,
      # ToastActionTests, ScreenPathsEventTests and AllDayBandMenuTests (role S) and EventAccessibilityTests (role V). D0
      # names them before they are written, so the role branches cut from r15 run them in their quick lane; a class not
      # written yet is not found and not run. D0 also named StickyHeaderKoZhTests (role S); D1 took it out with the class
      # (docs/R1_5.md D1b, the lead's decision 5: the ko and zh month labels go to 1.5.1).
      # 1.5 D0's review (docs/R1_5.md, D0): also ScreenshotModeStoreMemoTests, the unit test class of the work branch
      # r15-w-memoshots (the store's week and day photos with the free memo, §6.6), by its whole name, so that branch's
      # quick lane runs it once r15 is merged into it; it is not on r15 yet, so the lane still finds the same 66 classes.
      # 1.4 D0c (docs/M7D_CONTRACT.md §3.8; docs/M7D.md, D0c): xcodebuild boots the 13-inch iPad here itself again, as
      # until D0. D0b booted it with simctl in the background from the job's start (a step "Boot the 13-inch iPad in the
      # background" and a wait here, both removed in D0c). That boot took 129 s, but the macOS steps beside it ran 3 to 19
      # times slower (run 44676125566, image 20261104.0337.1: `swift --version` 318 s and the first `swift build` 498 s,
      # against 3–5 s and 32–54 s in the five runs without it on the two macOS 27 images; KitChecks, the Kit's tests and
      # the iOS build 3.0–4.7 times), so this step began 29.5 min into the job (4.7 in D0's attempt 2, same image). It saved
      # xcodebuild's boot here (1.1 min from "Testing started" to the test host, against 4.9 in D0's attempt 2 and 9.7 and
      # 11.9 in two quick lanes on that image), 1.7 min after the tests and the repeated sync tests' second boot (about 2
      # to 3): up to the photos' boot about 10 min lost against D0's attempt 2, although that run's tests also lost 6 min
      # to a stall and a restart (3 to 19 over the boots and the tests seen). With it on the quick lane, `swift --version`
      # had not ended 8.4 min into its step when the job was cancelled (run 44690586694, image 20261119.0378.1), and the
      # Kit's build took 12.0 min (run 44696154799).
```

## N43 · job build-and-test · next step "The unit tests' repro lines" · build.yml:960-964 at 6ab5fd8

```text
      # 1.1 fix (docs/M7A.md ずれ 46・47; the lead's review): the lines the canvas tests print for the
      # run's reader — `repro:` (U1 / U2: the touches UIKit and PencilKit saw, and why a test skipped;
      # A17 / B8: the touch types iOS's PencilKit gives) — and XCTest's "expected failure" lines, pulled
      # out of the unit tests' log, each once (a test prints a line and NSLogs it). Prints nothing when
      # there are none; runs after a red unit test step too, and never fails the job.
```

## N44 · job build-and-test · next step "The joined years' weight (span weight, 1.4.3 D1y)" · build.yml:975-981 at 6ab5fd8

```text
      # 1.4.3 D1y (docs/R1_4_3_CONTRACT.md §3.10, 0g-3): SpanWeightLogTests' `span weight:` lines out of the unit tests' log,
      # each once, here and in the job's summary, for the lead to read: the joined years' window of 7 pages (the 13-inch
      # iPad turned) with 1,064, 7,000 and 19,600 strokes (compose and shift, then relayout; the 19,600's shift the median of
      # three), the week's window of 19,600 beside it (`ref=week`, the runner's weight) and the months' window of 5,080.
      # 0g-3's "heavy" is the year's median shift over 1,000 ms in two runs while the week's reference is not over it
      # (§3.10), the lead's reading. Not a gate: nothing reads the milliseconds, a missing line is only counted (9
      # expected), and the step never fails the job. On the quick lanes too (the class is in their list above).
```

## N45 · job build-and-test · next step "The fixed rows' weight (fixed rows weight, 1.4.4 D1)" · build.yml:1003-1009 at 6ab5fd8

```text
      # 1.4.4 D1 (docs/R1_4_4_CONTRACT.md §3.3, §5.4 row S, 0h-12): SpanSessionFixedRowsTests' `fixed rows weight:` lines
      # (one relayoutPages() of a light window of months and of years after the owner's 「土」 written across a cell's
      # bottom: the canvas's call that 1.4.4 now makes at every such line, which gives the same rows) out of the unit
      # tests' log, each once, here and in the job's summary. A reference only (§5.4): 1.4.4's weight is read from the
      # `span weight:` relayout lines of the step above against V's (§3.3: over twice V's, the lead writes why; over it in
      # two runs in a row, stop). Nothing reads the milliseconds, a missing line is only counted (2 expected: kind=month
      # and kind=year), and the step never fails the job. On the quick lanes too (the class is in their list above).
```

## N46 · job build-and-test · next step "Sync engine tests, repeated (1.2.3)" · build.yml:1031-1094 at 6ab5fd8

> 0k-51 (L53, 2026-12-10): `id: syncrepeat` (N190 reads its outcome) and timeout-minutes 20 → 30. The run block is not changed by one character (docs/R1_5_1_CONTRACT.md §6.1: it reads its own text). In V1 (run 48500259686) the step hit its 20 minutes; stopped by the runner, it printed neither its tail nor its per-class lines, so a hang and slowness could not be told apart. On the image 20261207.0423.1 the phase before the first test grew from 123–256 s (14 runs on 20261123.0387.2) to 415 and 576 s while the suite's own wall stayed at 292–310 s, and the step took 799 s, 885 s and at least 1,240 s (V1), against at most 727 s on the old image. 30 keeps a slow runner's step whole; a stall still stops at 30, and N190 then prints what the log holds.

```text
      # 1.2.3 (docs/R1_2_3.md §4): the sync engine's tests again, 20 times in a row, stopping at the first
      # failure (two of them were flaky in 1.2.2's CI, runs 42531490670 and 42438495112; TestSleeper and
      # waitUntilIdle now fix the order). The build of the step above is reused (test-without-building); the
      # 20,500-stroke test is left out (about 5 s each). Estimated 3–6 min (one pass of the 60 other tests is a
      # few seconds; the rest is xcodebuild and the simulator), limited to 9. The whole output is kept in
      # $RUNNER_TEMP/sync-repeat.log (not uploaded) and its last 80 lines are printed.
      # 1.3 (docs/M7C_CONTRACT.md §7, §10.6): SyncEngineSpanTests (pagesOpened and onRemoteDelete, M4_CONTRACT §8.2
      # 54–59) are repeated with them, since the H4 fix SyncEngineEraseFetchTests (60–62), and in S5 SpanSessionTests and
      # ScreenEraseTests (§10.2, role S: the sessions over the live engine). Their two -only-testing lines and the line
      # just above the step are the ones S's work branch added (a15a08e), so the branches merge without a conflict; on a
      # branch without those test files the two lines find no test. The limit stays 9, from the measured time (§10.6:
      # measure it with them; the contract's estimate was 15): with them (S's work branch, run 43315186882) the step took
      # 3.8 min, ScreenEraseTests 220 passes in 8.0 s, SpanSessionTests 580 in 23.8 s, SyncEngineTests 1,200 in 23.1 s.
      # Before them: on r13 before 1.3's tests 2.3–4.7 min (runs 43060727400 to 43149906124), its 1,200 passes 18–39 s;
      # with SyncEngineSpanTests (run 43163415023) 5.5 min, its 1,320 passes 44 s (57 s on the clock): SyncEngineTests
      # 1,200 in 36.5 s, SyncEngineSpanTests 120 in 7.4 s; runs 43176186917 to 43251126239 (SyncEngineEraseFetchTests in
      # the last) 2.5–4.6 min. The rest is xcodebuild and the simulator. After the tail, the time of each class over its
      # passes is printed: the measure for the next limit. Each class's count is compared with the passes
      # expected (the iterations × the tests seen starting or passing): an app log line written into the middle
      # of a "Test Case" line hides that pass from the sed (seen in the unit test step of run 43176186917:
      # [TextTransform] from PencilKit, [Client] XPC), so a class that falls short gets a warning and its time is
      # short by those passes. The step's result does not depend on it.
      # S5 (§10.6): SpanSessionTests and ScreenEraseTests (the sessions over the live engine) are repeated with them.
      # S5 wave C (§10.6; the lead's decision C3-m2): the screen's pure tests ScreenPathsSpanTests (the screen's call
      # sites in Span/ScreenPaths.swift over the live engine, no UIKit or PencilKit) join them; the screen tests with
      # the real canvas are another class, ScreenPathsCanvasSpanTests, which is not listed here: it runs once with
      # the unit tests (and on the quick lane, by its `SpanTests` ending) and is not repeated. Until wave C's screen
      # branch adds the class, the line finds no test and the check at the end of the step warns (its file and its
      # class line are not in Tests/TegakiCalendarTests), so the step passes. The limit stays 9 min until the first
      # run of the build-and-test job with the class prints its per-class time (the measure for the next limit).
      # G4: SyncEngineZoneAccountTests (a zone gone, a record gone or a change token expired, and 「全て消す」,
      # confirm the account first) are repeated with them.
      # 1.4 (docs/M7D_CONTRACT.md §3.2): on the unit tests' simulator, by its UDID.
      # 1.4 D0b (docs/M7D_CONTRACT.md §3.3 9, §3.8; docs/M7D.md, D0b): 9 → 14. In 1.3's run (44474759145) the step took
      # 5.7 min with a boot of the 13-inch in it: xcodebuild leaves the iPad shut down after its tests ("Boot the
      # simulator" after this step found it off and took 2.9 min; in D0, right after the unit tests, its `simctl boot`
      # alone took 4.4). D0 skipped this step (the unit tests were red); at D0's pace, a 5.2 min boot and (5.7 − 2.9) ×
      # 1.5 of tests, it is about 9.4 min, over 9. 14 keeps about half again, as 9 did over 1.3's 5.7. Measured again in
      # D0b; D1 brings it back with the job's limit. 1.4 D0c: in D0b's run (44676125566) the iPad, booted in the
      # background with simctl, was still running after the unit tests, and this step took 3.9 min with no boot (its 4,000
      # tests 185 s). D0c leaves the boot to xcodebuild again (the unit test step says why), so this step boots the iPad
      # again, as in 1.3 and in the estimate above.
      # 1.4.3 D1y (docs/R1_4_3.md, the D1y full run 46168395751; contract §12.1): the step took 8.85 min there (D1b's second
      # run 9.97, V 9.28), about 5 short of 14, and it has no continue-on-error, so a cut fails the run: 14 → 20 (the job's
      # 160 still keeps more than 10 over its 101.6 min with 6 more). Only the ceiling changes.
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §6.1, 0j-20; D0): 1.4.5's classes over the live engine and the fake database are
      # repeated with them: LeaveSenderTests, ScreenLeaveOrderTests, ForegroundPacerTests, NetworkWatchTests (role Y) and
      # ManualSyncTests (role S). D0 names them before they are written: until D1's branches add them each line finds no
      # test, and the check at the end of the step warns (no <class>.swift and no class line in Tests/TegakiCalendarTests),
      # so the step passes. SyncTimeLogTests' T5 alone (its one test over the live engine, by the method's name) is D1's
      # (role C): the name is the owner's, and the check at the end reads whole-class lines only, so D1 also makes it read
      # that line. D1's C declares the tests added and the minutes before D1's full run; the limit (20) changes only then.
      # 1.4.5 D1 (role C; the contract's 第 4 版 §5.4, §6.1): T5 is now a class of its own, SyncTimeLogEngineTests (role
      # Y), so it is listed by its whole name as the others are. The check at the end reads class/method lines as well
      # (-only-testing:TegakiCalendarTests/<class>/<method>): such a test must have run when Tests/TegakiCalendarTests
      # has its class and its method, and it is a warning when it has not. ManualSyncTests stays whole (C10 with it).
      # The classes as written (D1 after c0ef7f5 and the review's low fixes, counted with grep; docs/R1_4_5.md, 「D1 の見直し
      # （low）の直し」, which corrects the declaration's 77) have 80 methods: LeaveSenderTests 27, ScreenLeaveOrderTests 5,
      # ForegroundPacerTests 25 (P1-P10, P12-P16, A1-A4, H1-H5 and test 117), NetworkWatchTests 12, ManualSyncTests 10,
      # SyncTimeLogEngineTests 1; the seven classes before them 200 (201, less the one -skip-testing). So 4,000 + 20 x 80 =
      # 5,600 tests, and the 13 "per class:" lines read N passes of N with N = 20 x those counts (the check compares each
      # class's passes with 20 x the tests it saw start; no total is written in it). About 1 more minute at 1.4.4's pace
      # (4.7 at the slowest pace per test seen), on 5.4 to 10.0 min in 1.4.2 to 1.4.4: at most about 14.7 of 20, so more
      # than 5 are left and the limit stays.
```

## N47 · job build-and-test · next step "Shut down the 13-inch iPad before the photos (1.4 D0b)" · build.yml:1188-1195 at 6ab5fd8

```text
      # 1.4 D0b (docs/M7D_CONTRACT.md §3.5, §3.8; docs/M7D.md, D0b): until D0 xcodebuild booted the 13-inch iPad for the
      # unit tests and the repeated sync tests and shut it down after each ("Boot the simulator" found it off: 2.9 min in
      # 1.3's run 44474759145, 4.4 in D0's 44632524223), so the J-4 photos were taken on a fresh boot, as ja-baseline.yml's
      # are. In D0b the iPad was booted in the background with simctl, and xcodebuild left it running (run 44676125566:
      # "Booted" here, "Shutdown" 4 s later). 1.4 D0c: that boot is gone and xcodebuild boots and shuts down the iPad
      # again, so this step normally finds it shut down. It stays, so that the photo steps (the same as ja-baseline.yml's)
      # begin with the iPad off whatever ran before them (a sync step stopped by its limit, say).
      # Never fails the job; "Unable to shutdown device in current state: Shutdown" only means xcodebuild had done it.
```

## N48 · job build-and-test · next step "Build the sheets' screen check in the background (1.3)" · build.yml:1207-1213 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §10.5; docs/M7C.md, S3's J-4): the 11 sheets' wait (the 13-inch step below) runs
      # tools/shots/screen_ready.swift, and the job's first swiftc for macOS spends almost 2 min on the SDK's modules
      # (1.9 of that step's 4.6 min in run 43325447350, which built the tool in the step; 2.3 min with the fixed 9 s,
      # run 43315186882). So it is built here, in the background, while the simulator boots and the 13-inch's first photos
      # are taken (about 10 min; until 1.3's wave C2 the UI tests' build came first, about 5 min more); the sheets step
      # waits for it, or builds it itself when this build is missing or failed.
      # Never fails the job. ja-baseline.yml has no such step: its sheets step, the same lines, builds the tool.
```

## N49 · job build-and-test · next step "Build the handwriting check in the background (1.4 D0b)" · build.yml:1228-1233 at 6ab5fd8

```text
      # 1.4 D0b (docs/M7D_CONTRACT.md §3.5 (f); docs/M7D.md, D0b): tools/shots/ink_check.swift, the photo steps' handwriting
      # check, is built here, in the background while the simulator boots, so that its swiftc (in ja-baseline.yml the job's
      # first for macOS, almost 2 min on the SDK's modules) does not run beside the 13-inch photos' 120 s wait and first
      # photos in one workflow and not in the other (J-4: the same conditions). `ink_build` (tools/shots/ink_retake.sh)
      # waits for it and builds the tool itself when this build is missing or failed. The same step in build.yml and
      # ja-baseline.yml, read from the pushed commit. Never fails the job.
```

## N50 · job build-and-test · next step "Resolve the simulator UDID" · build.yml:1247-1278 at 6ab5fd8

```text
      # ---- Screenshots of the running app (best effort; never fails the job) ----
      # 1.2 (docs/M7B_CONTRACT.md §1.3 J-4, §7.5, 0-25): every launch of these steps ends with $JA_ARGS and
      # the steps write shots/env.txt. The steps from "Pick a simulator" to "Store listing set" must stay
      # the same as .github/workflows/ja-baseline.yml (the reference of J-4; only the two sheets of 1.2 and
      # the step's name differ): when one of the two changes, change the other one too. 1.3 (docs/M7C_CONTRACT.md
      # §10.5): ja-baseline.yml now holds these steps as 43fe366 has them (all 11 sheets) and shoots 43fe366; a
      # change here changes 1.3's photos against that reference, and only the changes docs/M7C.md lists may.
      # 1.4 (docs/M7D_CONTRACT.md §3.5): ja-baseline.yml holds these steps again, as 955fe67 has them, with only 1.4's
      # changes of the runner and the Xcode, the devices' list, the required devices' checks, the env.txt lines and
      # XcodeGen, in the same words as here, and shoots 955fe67 (tools/l10n/ja-baseline-ref-1.4.txt) with Xcode 27.2;
      # only the photo docs/M7D.md lists beforehand may differ (ipad13-portrait-sheet-info.png, its version).
      # The app is launched with "--screenshot-mode" (Sources/TegakiCalendar/Support/ScreenshotMode.swift):
      # no onboarding, no EventKit, deterministic demo events for 2026-10 and a few preloaded ink
      # strokes. Since M3a it is launched once per page ("--screenshot-page month|week|day|year",
      # docs/M3A_CONTRACT.md §9), terminated between launches; since M3b four more times on the month
      # page with "--screenshot-sheet create|edit|lasso|settings" (docs/M3B_CONTRACT.md §5, §7), which
      # opens the create / edit sheet, the lasso selection with its menu, or the settings screen half a
      # second after the canvas appeared; since M4 two more sheets, "sync" (the settings screen with the
      # demo sync engine: 「同期済み」 and 「最後に同期」) and "import" (the finished web import,
      # docs/M4_CONTRACT.md §6.6); since M5 a seventh, "paywall" (the subscription sheet of
      # docs/M5_CONTRACT.md §4.1 over the month page), and "--screenshot-readonly" (the demo store starts
      # unsubscribed: the 「閲覧専用」 badge in the header, the toast of §3.3 for 20 s, docs/M5_CONTRACT.md
      # §7.5); since M6 an eighth sheet, "export" (the export sheet of docs/M6_CONTRACT.md §3.2 in its
      # choose state — two actions with a one-line note each — over the month page, 0-6).
      # In screenshot mode the sync engine is an inert demo over an in-memory fake and the store
      # is an inert demo client (no StoreKit, no UserDefaults), so nothing here needs an iCloud account
      # or App Store Connect. simctl cannot tap or rotate the device; since
      # M4b (docs/M4B_CONTRACT.md §6.4) only the iPhone turns with "--screenshot-landscape" (the app
      # asks the window scene for landscape; iPadOS ignores that request for an app that supports
      # multitasking, so the iPad shots are portrait only).
      # The steps run even when the unit tests failed (the app was still built); the upload always runs.
      # 1.3: on r13-quick (QUICK, §10.6) none of them runs (the steps after this one wait for its success).
```

## N51 · job build-and-test · next step "Screenshots (13-inch iPad, portrait, 4 pages + 3 zoomed + read-only + 5 of 1.1 + the hint)" · build.yml:1345-1366 at 6ab5fd8

```text
      # File names since M4b: ipad13-portrait-<page>.png (docs/M4B_CONTRACT.md §6.2; M4 and earlier
      # wrote ipad-portrait-<page>.png, the mapping is in docs/M4B.md). Since M4c the 4 pages open at
      # the overview (the whole page fits the paper area, docs/M4C_CONTRACT.md D1) and three more shots
      # open the month, the week and the year at twice the overview with a paper point (lu) at the top
      # left ("--screenshot-zoom 2 --screenshot-offset x,y", §2.4: the photo shares the canvas's zoom
      # path with a pinch; the year's offset is clamped to the paper's right edge on purpose). Since M5
      # one more: the month page in read-only mode (docs/M5_CONTRACT.md §7.5: the orange 「閲覧専用」 badge
      # left of 「＋予定」 (1024 pt ≥ 980, so with its text), the 20 s toast, undo/redo greyed). Since 1.1
      # (docs/M7A_CONTRACT.md §7.4, §8 6) five more: the toolbar folded into the dock button at the
      # bottom left and at the bottom right ("--screenshot-toolbar collapsed|collapsed-right"), the eraser
      # chosen from the toolbar (its hint ends in 「（消すとペンに戻ります）」; the 「しまう」 button at the
      # right end), and the grown month memo and the day's free memo below 24:00 ("--screenshot-grown")
      # scrolled to their strokes ("--screenshot-offset 0,1700" and "0,2300": 1.1.1 opens the two areas
      # to 6,000 lu, so the end of the paper is blank; the red wave is at y ≈ 2,063, the black at ≈ 2,700).
      # 1.1.1 (docs/R1_1_1.md): the one-time pinch hint ("--screenshot-pinch-hint", 20 s).
      # 1.3 (docs/M7C.md, wave C1's lead decision 6): screenshot mode shows the hint's toast from half a second after the
      # canvas appeared for 20 s. In run 43570477701 a slow simulator wrote this photo 56 s after its launch (the launch
      # 12 s late, `simctl io` 32 s), after the toast, and J-4 saw it missing. So the hint's photo is kept when it was written
      # at most 20 s after its launch (the canvas appears a few seconds after the launch, so the toast is still up then;
      # here the last loop, `hint_shot` in the step of the other devices) and taken once more otherwise; a second late one stays, with a warning. A photo taken in time is the same as
      # before (same arguments and waits; the app's toast is not changed, J-4). ja-baseline.yml kept its one take until
      # 1.4, whose copy of these steps (955fe67's) takes the hint the same way.
```

## N52 · job build-and-test · next step "Screenshots (13-inch iPad, portrait, 11 sheets on the month page)" · build.yml:1495-1521 at 6ab5fd8

```text
      # Since 1.1 (docs/M7A_CONTRACT.md §7.3) a ninth sheet, "info": the settings scrolled to 「情報」 with
      # the demo stroke counts (「いちばん線の多いページ」 and 「今年の年のページ」). Since 1.2 (docs/M7B_CONTRACT.md
      # §7.4, §10.7, §7.6) a tenth, "holidays" (the picker of the holidays), and an eleventh, "week-start" (the
      # settings with the question of switching the week start). ja-baseline.yml does not shoot these two.
      # (1.3: it does, its reference being 43fe366.)
      # 1.3 (docs/M7C_CONTRACT.md §10.5; docs/M7C.md, S3's J-4 and its hand-off to S5): the photo of a sheet is no
      # longer only the frame of a fixed 9 s after the launch. In run 43149906124 that frame of `--screenshot-sheet
      # holidays` held the settings still sliding in, not yet at their place (the picker opens from them 0.4 s after
      # they appear). The frame of 9 s is still taken, and kept once tools/shots/screen_ready.swift finds the screen
      # ready: still (at most 1 pixel in 2,000 differs strongly from a frame taken at 8 s), and unlike the screens shown
      # before it — the month page without a sheet (ipad13-portrait-month.png, the step above) for every sheet, and the
      # settings (ipad13-portrait-sheet-settings.png, taken before them in this loop) for the four opened from them
      # (sync, info, holidays, week-start). Otherwise the next frame, a second later, is compared with that one, up to
      # 30 s after the launch and at least twice (in run 43310108102 one frame took 25 s: the simulator was slow); then
      # the last frame stays, with a warning. Every comparison is one line. So no photo is taken earlier than before, and a
      # screen that has settled is photographed as before (each sheet of the runs 43136565762 and 43149906124 and of the
      # reference run 43158921131 differs from that month page by at least 47,648 pixels, the four from those settings by
      # at least 44,318; the same screen of two runs by 0). The same lines in ja-baseline.yml (J-4). If the tool does not
      # compile, every sheet is the frame of 9 s, with a warning.
      # 1.3's review of the week memo (docs/M7C.md, the lead's decision 1 of the week memo's integration): in run
      # 44296486095 the frame of 9 s of `--screenshot-sheet holidays` held the settings, still, a few pixels from their
      # place, the picker not yet open, and was kept (32,648 pixels from the settings' photo). The tool now counts only
      # the pixels with no like pixel within 3 pixels (that frame: 1,220, not unlike; a settled sheet: at least 23,816 from
      # the settings, 37,015 from the month page), so such a frame is not kept and the step waits for the expected screen
      # (the loop below, unchanged). The frame of 9 s stays the first one taken, so no photo is earlier than before. The
      # tool is read from the commit a run is on, so ja-baseline.yml (which runs on r13) waits the same way once this
      # change is on r13.
```

## N53 · job build-and-test · next step "Collect the app log and crash reports (13-inch iPad)" · build.yml:1604-1606 at 6ab5fd8

```text
      # The 13-inch log is collected before the other devices boot (its 25 shots since 1.2 took 8.9 min in
      # CI-0; with the 2 min wait added after CI-0 that is about 11, so a 14 min window; each extra device
      # writes its own shots/<id>-log.txt below).
```

## N54 · job build-and-test · next step "The app's l10n lines (13-inch iPad)" · build.yml:1637-1639 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md §5.3, §2.5): the language, the locale and the holidays the screen chose,
      # how long the holidays took to load (`l10n: holidays loaded <ms> ms`; about 50 ms is the aim) and
      # any key the app did not find (`l10n: missing <key>`). Shown only; the lead copies them to docs/M7B.md.
```

## N55 · job build-and-test · next step "Screenshots (iPhone, 6.9-inch iPhone, iPad mini, 11-inch iPad; portrait, 4 pages each)" · build.yml:1647-1671 at 6ab5fd8

```text
      # The four other device classes (docs/M4B_CONTRACT.md §6.3), booted one at a time and shut
      # down afterwards: iphone (iPhone 17, 402 pt), iphone69 (iPhone 17 Pro Max, 440 pt, until 1.3; since M6,
      # docs/M6_CONTRACT.md 0-15 / M6-2: the 6.9-inch App Store shots, 1320×2868; 1.4, docs/M7D_CONTRACT.md §3.2: the
      # iPhone 18 Pro Max, the image xcode-27 having no iPhone 17 Pro Max — the prefix fallbacks are iPhone 18 Pro Max,
      # iPhone 17 Pro Max in that order, and a device other than the table's fails the job at "The simulators used are the
      # table's"; whether its pixels are one of the accepted 6.9-inch sizes is not known yet, the store step below warns if
      # not), ipadmini (iPad mini (A17 Pro), 744 pt; iOS 27.0, the only runtime that has it) and
      # ipad11 (iPad Pro 11-inch (M5), 834 pt), 4 portrait pages each as <id>-portrait-<page>.png.
      # Since M6 the iPhone and the 6.9-inch iPhone also shoot the paywall sheet over the month page
      # (docs/M6_CONTRACT.md §4.2: store/iphone/05-paywall.jpg and store/iphone69/05-paywall.jpg).
      # Since M5 (docs/M5_CONTRACT.md §7.5) the 11-inch iPad also shoots the day page in read-only mode
      # (the longest title next to the symbol-only badge: 834 < 980, M5-32) and the iPhone the week in
      # read-only mode (no badge in the two-row header; the notice row 「閲覧専用です。…」 + 「購読する」).
      # The iPhone also shoots the week of 2026-06 (6/7 is a Sunday: the paper starts at the right
      # edge, M4B-3; since M4c the overview shows the whole week, and the same week is shot again as
      # -week-jun for the "6/1" heading of the narrow column, M4C-28), the week at three times its
      # overview ("--screenshot-zoom 3 --screenshot-offset 300,700", docs/M4C_CONTRACT.md §6) and
      # tries the 4 pages in landscape ("--screenshot-landscape", §6.4; the file is still written when
      # the request was ignored, the header then stays two rows). Every shot is best effort; a
      # failed boot only skips that device (1.4: a missing simulator fails the job, at "The simulators used are the
      # table's", §3.2). The 13-inch simulator is shut down
      # first to leave the runner's memory to the next one. Since M6 (docs/M6.md §5.1) every device
      # waits 40 s after its boot with the app in front before the first shot and shoots its four pages
      # again at the end: a freshly booted iOS 26 simulator posts a system banner once, 15–35 s after
      # the boot, and two runs caught it on an App Store source (see the step body).
```

## N56 · job build-and-test · next step "Store listing set (JPEG, App Store sizes)" · build.yml:1881-1891 at 6ab5fd8

```text
      # M6 (docs/M6_CONTRACT.md §4.1, §4.2, §7.4): the App Store listing set. The shots of §4.2 are
      # converted to JPEG (no alpha: `simctl io screenshot` PNGs are usually opaque but that is not
      # guaranteed, and Apple rejects alpha) under shots/store/<device>/NN-<name>.jpg, and each file's
      # pixel size is compared with Apple's accepted portrait sizes for that device class (help page
      # "Screenshot specifications", read 2026-10-17): iPad 13-inch 2064×2752 or 2048×2732, iPhone
      # Dynamic Island (medium) 1206×2622 or 1179×2556, iPhone Dynamic Island (large) 1320×2868 /
      # 1290×2796 / 1260×2736, iPad 11-inch 1668×2420 / 1668×2388 / 1640×2360 / 1488×2266. A size
      # outside its set is a ::warning (a run that fell back to "iPad Air 13-inch" gives 2048×2732 and
      # passes; one that fell back to "iPhone 17 Pro" for iphone69 gives 1206×2622 and warns). The
      # numbers are the provisional listing order (§4.2 — the lead may reorder at §8-5). Always runs,
      # never fails the job; a missing source only skips that one file.
```

## N57 · job build-and-test · next step "The app logs' reach (1.4 D0b)" · build.yml:1941-1948 at 6ab5fd8

```text
      # 1.4 D0b (docs/M7D_CONTRACT.md §3.5, §3.8; docs/M7D.md, D0b): the reach of the app logs the photo steps took with
      # `log show` (shots/app-log.txt of the 13-inch, shots/<id>-log.txt of the other devices). On the iOS 27 simulators
      # `log show` gives the app's NSLog lines as "<compose failure …>" (D0, run 44632524223: no `toolbar: paperArea=`
      # line in any of them, 18–52 in 1.3's run 44474759145), and those steps only show what they find. The check is a
      # step of its own, after "Store listing set", so the photo steps stay word for word those of ja-baseline.yml (J-4,
      # §3.5) and how they launch the app does not change. Warns only (tools/ci/log-reach.sh). ja-baseline.yml has the
      # same step (the script from $GITHUB_WORKSPACE, the pushed commit: ja-baseline.yml's steps run in the reference
      # commit's tree).
```

## N58 · job build-and-test · next step "The simulators used are the table's (1.4)" · build.yml:1970-1975 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N59 · job build-and-test · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:2018-2023 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N60 · job ui-tests · next step "Checkout" · build.yml:2036-2063 at 6ab5fd8

```text
  # 1.3 (docs/M7C.md, wave C1's lead decision 7; the wave C plan §4.4, §7.6): the UI tests on an iPhone, out of the first
  # job since wave C2. Without the joined pages' UI tests their step took 15.4 and 17.3 min (runs 43584152837 and
  # 43570477701); SpanUITests and SpanRerunUITests (about 6 tests and 9 re-runs) were expected to bring it to 23–26 min,
  # past the 22 min at which the plan gives them a job of their own, and to 100 min or more for the first job (79.7 and
  # 82.0 in those runs, 93.1 in run 43552123427). The three steps are the first job's as they were (the build of 1.0.1 in a
  # DerivedData of its own, the tests with `test-without-building`, the attachments); no other step of the first job used
  # the build's outputs or its DerivedData. The tests pass their own language and arguments. The log and the screenshots
  # are the artifact "ui-tests" (shots/ui-tests, kept 7 days; before 1.3's wave C2 they were in "screenshots"). Not on
  # r13-quick and r13-q-* (§10.6: the quick lane has no UI test). No `needs`. The limit: checkout and the project about
  # 1.5 min, the build 2–6 (1.4 in run 43570477701, where the first job's build had warmed the modules; a cold one about 5),
  # the boot with its 60 s wait 2–4, the tests 13–22 and the step's own 40 at most: 60.
  # 1.4.3 D1b (docs/R1_4_3_CONTRACT.md §11.3, §12.1; open question 8 of D1b's plan): 60 → 70 with the step's 45 → 55 below
  # (SpanMonthYearUITests' month adds about 6 min); the other steps take 8–12, so 70 keeps 10 or more over a step of 44–48.
  # 1.4.3 D1y (§11.3, §12.1): 70 → 75 with the step's 55 → 60 below. D1b's two runs measured the job at 44.1 and 47.8 min
  # (runs 46119423355 and 46129477127, its step 41.3 and 43.5, the other steps 2.8 and 4.3); the year's two tests and the
  # year-tap probe's settling add about 2–3 (the step's comment), so the job is about 47–51 and 75 keeps 10 or more over
  # the step's 60 with the other steps.
  # 1.4.4 D1 (docs/R1_4_4_CONTRACT.md §5.5, §6.1): 75 → 80 with the step's 60 → 65 below (FixedRowsUITests adds about 2–5
  # min). V's run 46262872069 measured the job at 48.3 min (attempt 1, its step 44.82), so the job is about 51–54, and 80
  # keeps 10 or more over the step's 65 with the other steps (3–4).
  # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, 0i-26): 80 → 85 with the step's 65 → 70 below, ahead of D1's EventDragUITests on
  # the iPhone 17 (about 12 tests, about 10 min more [estimate, §6.1]), so that V needs no change of .github for a limit.
  # 1.4.4's V (run 46435922519, attempt 1) took the job 34.8 min; about 45 with the new tests, and 85 keeps 10 or more over
  # the step's 70 with the other steps (3–4).
  # 1.5 D1 (§6.1: a step whose margin falls under 10 min is raised): 85 → 105 with the step's 70 → 90 below. D0's run
  # 46812937551 took the step 43.25 min and the job 45.8 on today's slow runners, and the control run 46833132357 took
  # EventDragUITests 794.5 s on the iPhone: the step about 55–65, so 70 would keep 5–15 (under 10 at the slow end), and 105
  # keeps 10 or more over the step's 90 with the other steps (3–4).
```

## N61 · job ui-tests · next step "Checkout" · build.yml:2067-2067 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N62 · job ui-tests · next step "Select Xcode 27.2" · build.yml:2079-2085 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N63 · job ui-tests · next step "Required simulators (1.4)" · build.yml:2129-2139 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N64 · job ui-tests · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:2143-2143 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N65 · job ui-tests · next step "Install XcodeGen" · build.yml:2202-2204 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N66 · job ui-tests · next step "Build the UI tests for an iPhone (1.0.1)" · build.yml:2215-2222 at 6ab5fd8

```text
      # 1.0.1 (docs/R1_0_1.md §5.1): the iPhone UI test is built first and run afterwards ("UI tests on an
      # iPhone" below, `test-without-building`). Built early because a build late in a job can fail on the
      # runner: run 41168800617's late build re-ran CopySwiftLibs, whose Metal toolchain mount
      # (/var/run/com.apple.security.cryptexd/mnt/…MetalToolchain…) was gone by then. Its own derived data (in the
      # first job, so the app the screenshot steps installed stayed the one built there). The iPhone: iPhone 17
      # (fallbacks: any "iPhone 17…", then any iPhone), the booted simulator's runtime first. 1.4 (docs/M7D_CONTRACT.md
      # §3.2): its line goes into shots/ui-tests/env.txt, and a device other than the table's iPhone 17 on iOS 27.2 fails
      # the job at the next step, before the tests.
```

## N67 · job ui-tests · next step "The simulators used are the table's (1.4)" · build.yml:2298-2303 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N68 · job ui-tests · next step "UI tests on an iPhone (the year page's tap, 1.0.1)" · build.yml:2346-2418 at 6ab5fd8

```text
      # 1.0.1 (docs/R1_0_1.md §5.1): the UI test of the fix on the iPhone picked and built above
      # (`test-without-building`: nothing is compiled this late). YearTapUITests launches the app in
      # screenshot mode on the year page and taps the middle of 3/16 with a real (simulated finger) tap
      # or double tap — 「指でも書く」 on and off, portrait and landscape — and expects the day page. It
      # fails the job when a test fails (until 1.3 it ran after the first job's screenshots, so their
      # devices started as before; now its own job). The log and the screenshots the test keeps (before /
      # after each tap) go to shots/ui-tests/ (the artifact "ui-tests"). 1.1 fix (docs/M7A.md ずれ 46・47):
      # EraserAndBelowDayUITests (8 tests: the toolbar's eraser goes back to the pen, nothing below 24:00
      # becomes an event) runs here too; its steps are the `eraser-memo UI:` lines. The lead's review: the
      # step stops after 25 minutes (normally about 7: the boot, the 60 s wait, YearTapUITests 97 s in
      # run 41164839330 and about 3–4 min for the 8; an overloaded simulator stretches every wait of the
      # tests, each of which is bounded). 1.1.1 (docs/R1_1_1.md): HeaderAndPaperUITests (3 tests, about a
      # minute: where 「今日」 sits and that it works, an empty page at the top of the real paper area);
      # its steps are the `header-paper UI:` lines. 1.2 (docs/M7B_CONTRACT.md §7.3, §10.8): LanguageUITests
      # (3.8 min in CI-0 for 29 launches of about 8 s, now 30; which language iOS chooses and, in German, that the purchase
      # sheet reaches its links, its steps are the `l10n UI:` lines) and WeekStartUITests (the `week-start UI:` lines) run here too; the xcodebuild of the
      # step took 10.2 min in CI-0 (1.1.1's whole step took 11.9 in run 41922318959) and the step stops after 40. The tests pass their own language in their launch arguments.
      # 1.3 (docs/M7C_CONTRACT.md §10.3, §10.6): the joined pages' UI tests (SpanUITests, and the old UI tests again with
      # the joined pages on in SpanRerunUITests) mark their steps `span UI:`; the grep shows them once they exist.
      # SpanShotsUITests (the photos of the span-shots-app job) skips itself here, as BlankPaperShotsUITests does.
      # 1.4 (docs/M7D_CONTRACT.md §3.10, §6): so does DuoLayoutUITests (it runs on the iPhone Duo in duo.yml's duo-shots,
      # with TEGAKI_DEVICE=duo), so the UI tests of the gates (43 in 1.3) are counted without the skipped ones;
      # DuoHingeUITests is not even compiled here (only duo-hinge passes DUO_HINGE).
      # 1.4.1 (docs/R1_4_1_CONTRACT.md §3.5, §6.1, §6.2, §6.6, §16.2, §16.6, 0e-6, 0e-23): HeaderAndPaperUITests is rewritten
      # for 1.4.1's header (the rework's order: 「‹ 今日 ›」 and 等倍 at the writing hand's end, the date at the other, both
      # hands, its `header-paper UI:` lines), ZoomResetUITests (等倍: a week or a day one page across, a year as it opens,
      # `zoom-reset UI:`) runs here, and HeaderRoomUITests measures the iPhone 17's header (its first row in portrait and its
      # wide row in landscape; logs only, the `header room:` lines, read by the lead for D1a's gate; blank-paper measures the
      # four other devices). D1b (§4.3, §6.1): PaletteMoveUITests' iPhone test (`palette UI:`: asked for the left edge, the
      # iPhone keeps 1.4's bar at the bottom with no grip); its iPad test skips itself here (blank-paper runs it).
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.1, §6.5): ColorPanelUITests (the pen colour panel on the iPhone's bottom bar, one launch,
      # its steps the `color-panel UI:` lines) runs here; ColorPanelPadUITests skips itself here (blank-paper's iPad step runs it).
      # The step 40 → 45 min: it took 35:24–36:18 in run #4, D0 and D1a, and ColorPanelUITests adds 1–3 min (the job's 60 stays).
      # D2 (D1b's decision (m)): LanguageUITests' testLocalizedShotsOfTheMemoPaperAndTheColourPanel takes l10n-shots' XCUI
      # photos there and skips itself here (one more skipped test, no time).
      # 1.4.3 D1b (docs/R1_4_3_CONTRACT.md §11.3, §12.1): SpanMonthYearUITests (the joined month: one finger's slide and the
      # title once, ‹ ›, a memo line across the boundary, the setting off and on, 等倍 in portrait read when turned; its steps
      # the `span-my UI:` lines, the year's part D1y's) runs here; SpanMonthYearShotsUITests (span-shots-my's photos and
      # r143-alt's samples) skips itself here. The step 45 → 55 min (open question 8 of D1b's plan): main's run 46040646988
      # met the 45 twice (its tests 36–38 min) and the three tests add about 6 (5 launches, two turns, the settings sheet
      # twice), so 55 keeps about 10 over 44.
      # 1.4.3 D1y (§11.3, §12.1; open question 7 of D1y's plan): SpanMonthYearUITests' year (two tests, four launches: one
      # finger's slide and the title once, a line across 2025|2026 and 「前の年」; 等倍 in portrait read when turned) and
      # YearTapUITests reading the canvas's probe (`--screenshot-probe`, 0g-52: its taps wait for the probe to settle,
      # about 1 s a test, and the joined path's day window). The step 55 → 60: in D1b's runs it took 41.3 and 43.5 min
      # (runs 46119423355 and 46129477127, the tests 33.6 and 36.5 of them; the month's three tests 3.3 and 4.3, its
      # slide-and-line test and its 等倍 test 35–64 s each), and the year adds about 2–3 [estimate: the year's two tests as
      # long as those two, its line waiting up to 20 s more for the year's rows; the year-tap tests about 15 s in all], so
      # about 44–47 and 60 keeps 13.
      # 1.4.4 D1 (docs/R1_4_4_CONTRACT.md §5.5, §6.1): FixedRowsUITests (a finger's line across a cell's bottom line on the
      # month and the year, on the one page's path and the joined one, then 1 s: the probe's paper height and span.state's
      # rows as before the line; its steps the `fixed-rows UI:` lines) runs here; FixedRowsShotsUITests (the photos of the
      # job fixed-rows-shots) skips itself here. The step 60 → 65: V's run (46262872069, attempt 1) took it 44.82 min (a
      # slow run: 1.4.3's run 46249451623 32.72), and the new tests add about 2–5 [estimate: four cases (month and year, one
      # page and joined), each a launch, a line and a read of the probe, as long as SpanMonthYearUITests' slide-and-line
      # test, 35–64 s; the tests are U's], so about 47–50 and 65 keeps 15 or more (60 would keep 10–13, under 10 as soon
      # as U's tests take longer than the estimate).
      # 1.4.5 (docs/R1_4_5_CONTRACT.md §5.5, §6.1; D0): SyncTapUITests (☁ shows the 「同期済み」 toast within 3 s and no
      # settings sheet, ⚙ opens the sheet; in the screenshot mode the engine does not run; its steps the `sync tap UI:`
      # lines) runs here with the others (the step runs every UI test class); D0 adds its lines to the grep below before
      # U writes the test, and the grep finds none until then. The step's limit changes only with U's test (D1).
      # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, 0i-26): the step 65 → 70 ahead of D1's EventDragUITests (U's: a finger's drag,
      # the menu, the handles, 取り消す and ↶, 「ここに予定を作る」, `--screenshot-event-writes`; its steps the
      # `event-drag UI:` lines, which D1's C adds to the grep below with the tests): about 10 min more [estimate, §6.1] on
      # 1.4.4's V (the job 34.8 min, attempt 1), so about 41–45 for the step and 70 keeps 25 or more.
      # 1.5 D1 (docs/R1_5_CONTRACT.md §5.6, §6.1; C's part): EventDragUITests runs here on the iPhone 17 with 「指でも書く」 on
      # and its `event-drag UI:` lines are in the grep below. The device's idiom picks the setting and the cases (U's
      # EventDragUITests reads no environment variable): on this iPhone 「指でも書く」 on and the iPhone's cases; the iPad's
      # cases skip themselves (fixed-rows-shots' "Event drag UI on an iPad (1.5)" runs them). EventShotsUITests (the photos
      # of that job's "Event shots (1.5)") skips itself without TEGAKI_EVENT_SHOT_OUT, as FixedRowsShotsUITests does. The
      # step's 70 and the job's 85 were D0's (above).
      # 1.5 D1 (§6.1, the job's comment): the step 70 → 90 and the job 85 → 105. D0's run 46812937551 took this step 43.25 min
      # (the job 45.8) and the control run 46833132357 took EventDragUITests 794.5 s here, so about 55–65 and 90 keeps 25 or more.
```

## N69 · job ui-tests · next step "EventDragUITests' second presses (1.5 D1'')" · build.yml:2444-2457 at 6ab5fd8

```text
      # 1.5 D1'' (docs/R1_5.md, 「帯と月のテストの直し」 and its review; r15-w-ui after runs 47202719093 and 47239628051, and
      # the lead's decisions of 12/4): EventDragUITests' second presses on this iPhone (the band's and create here's "the
      # press came as a tap (…), attempt 2", the month's, the menu test's and the read-only test's "the menu went before the
      # tap (…), attempt 2", the copy's "…; pressing the copy (…), attempt 2", "attempt 2 (…) showed …", and a RESULT
      # "(attempt 2)") out of the UI tests' log, each once, here and in the job's summary, so a test that passed on its
      # second press is seen without opening the log. A "the press came as a tap (…), attempt 2" line of the same test (the
      # band's with the band's, create here's with create here's) in two runs, on any device or path and even when attempt
      # 2 passed, is a real failure (§8.1: the same line of the same file, in the same words), counted from the runs of a
      # tree that presses again. The late lines ("the menu went before the tap", of the month, the menu test and the
      # read-only test: only when the menu can have lived its 10 s, 9.5 s or more) are not counted across runs, as the
      # month's. 12/5 (run 47354360173, docs/R1_5.md): create here's "the tap came late (Df N ms after EM, …), attempt 2",
      # a first tap of 「ここに予定を作る」 that fell on the paper 5 s or more after the press's end on the app's clock (the
      # button's life), is one more late line: the regex below takes it as it is (it ends in ", attempt 2"), and it is not
      # counted across runs, as the menus' late lines (the lead's decision of 12/5). Also after a failure; never fails the job.
```

## N70 · job ui-tests · next step "Export the UI test's screenshots" · build.yml:2479-2479 at 6ab5fd8

```text
      # The screenshots YearTapUITests kept (best effort, also after a failure).
```

## N71 · job ui-tests · next step "The UI tests' photos' handwriting (a warning only, 1.4 D1d)" · build.yml:2496-2503 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, "UI テストの 2 回目の写真"): the handwriting of these photos, a warning only. Attempt 2 of run
      # 44676125566 (image 20261119.0378.1) lost handwriting in 17 of its photos (PencilKit tiles not drawn: the 13 of
      # docs/M7D.md and 4 more this check finds; it also counts "slide — after", whose paper stopped about 80 pt short), and
      # every test that took them passed. tools/shots/xcui_ink.py names each photo by its test and its attachment's name
      # (manifest.json; the files are named by UUIDs) and checks it with tools/shots/ink_check.swift against its line in
      # tools/shots/ink_ref_xcui.tsv (complete photos of the image 20261104.0337.1 [1.6, ee187a2 (docs/R1_6_CONTRACT.md
      # §6.3, fix (3); docs/R1_6.md, L12 (b), L18): its two B3 lines "after 予定にする" were made again from 1.6 D1's photos,
      # run 50262142559, image 20261216.0451.1, as the file's head says]): a summary line with the counts, a
      # warning for the photos with less ink, and shots/ui-tests/ink-xcui.tsv (one row a photo) in the artifact. Never fails
      # the job (continue-on-error, and every path exits 0). About 2 min: the job's first swiftc, then 0.1 s a photo.
```

## N72 · job ui-tests · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:2534-2539 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N73 · job compat-v1-0 · next step "Checkout" · build.yml:2552-2588 at 6ab5fd8

```text
  # 1.1 (docs/M7A_CONTRACT.md §1.4, §7.4, §8 2; K-7 of docs/M7_PLAN.md §1.3): the compatibility checks
  # on the REAL 1.0. A 1.0 / 1.0.1 device and a 1.1 device share one iCloud, so the 1.1 fixtures
  # (TegakiKit/Tests/Fixtures/compat11: K's pages, the ledger's and the screenshot mode's) are read by
  # the code of commit a21e4692109e504701b507ad9c695181fdecddfd (1.0, checked out at v10 by SHA — there
  # is no tag, M7A-8): ② the frozen copy (TegakiKit/Tests/Compat10) is checked against the files and
  # line ranges it was made from, and against what tools/compat10/freeze.py makes from them; ③ K's
  # large fixtures are made again and the committed digests.json must come out byte for byte; ④⑤
  # tools/compat10/run.sh runs Compat10Checks on 1.0's real TegakiKit (RunReal) and on the frozen copy
  # (RunFrozen) — the same N, 0 failed, N ≥ tools/compat10/EXPECTED_MIN; ⑥ 1.0's app ledger and sync
  # engine run tools/compat10/AppTests/Real10LedgerTests.swift on the simulator (only that class).
  # Runs next to the build job (no `needs`). The job id has no dot (GitHub allows only letters, digits,
  # `-` and `_`); its name is the contract's "compat-v1.0".
  # 1.3 (docs/M7C_CONTRACT.md §6.3, §10.4): the compat-span fixtures (TegakiKit/Tests/Fixtures/compat-span, what
  # the joined pages write) are read by the real old versions too: the files of shape "monday" in its MANIFEST
  # are copied into the compat11 folder (so ④⑤ and ⑥ read them; tools/compat10 is not touched) and checked to
  # be there; tools/span-compat's Probe reads every file (Monday and Sunday) on the real 1.0 (v10), <1.1.1> (v11)
  # and 1.2.3 (v123: commit 43fe366, taken out with `git archive`); and 1.2.3's app runs
  # tools/span-compat/AppTests/Real123LedgerTests.swift (its ledger and sync engine) on every file. Fixture 4 (the
  # week memo, §5.2) came with the week memo stage: two Monday files (w-2026-12-14 with a grid line written across
  # 24:00, a grid stroke centred below it and memo strokes; w-2026-12-21 with a memo stroke from the week before) and
  # one Sunday file (w-2026-12-20), their counts in tools/span-compat's Version.swift and in Real123LedgerTests.
  # The limit (§10.4: 45 → 65 min for the 1.2.3 Kit and app, back to 45 when the measured times leave room; docs/M7C.md,
  # S1 の残り, decision 7): 45 again. With 1.3's steps the job took 8.8–16.7 min in the 14 runs of 11/11–12 that ran
  # them to the end (runs 43065300839 to 43237335436; the median 13.7), its two app test steps 2.9–7.2 (1.0's) and
  # 3.2–6.8 (1.2.3's), the other steps at most 1.6 each. The slowest time of every step added up is 18.8 min, and with
  # two boots 4 min slower (as seen in the other jobs) about 27. 45 is the limit of the job before 1.3 (8 min then).
  # 1.4 (docs/M7D_CONTRACT.md §5.3, §3.9): the real 1.3 (955fe67, build 26) is a partner too: its TegakiKit at v13
  # for tools/span-compat (v13's versionExtraChecks also runs 1.3's SpanGuard.checkForSave over every file) and its
  # whole tree at v13app for tools/span-compat/AppTests/Real13LedgerTests.swift (the one-page path, the sync and the
  # joined path on every compat-span file). The limit 45 → 65 min for 1.3's Kit and app (§5.3 4): the measured
  # times go into docs/M7D.md, and back to 45 when they leave room.
  # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the new folder compat-span-143 (fixtures 8–13, the month and the year joined
  # sideways) is read by the same partners, which are not added to or changed (1.4.3 touches no data code but the canvas's
  # paper, §8.4): its Monday files go into the compat11 folder too (RunReal, RunFrozen, Real10LedgerTests; the real 1.0's
  # count must rise by 17 per file), tools/span-compat's Probe reads it on the real 1.0, <1.1.1>, 1.2.3 and 1.3 (a run of
  # its own, so compat-span's numbers stay 274/274/278/310), and the 1.2.3 and 1.3 apps' ledger tests read it
  # (TEGAKI_COMPAT_SPAN_143_FIXTURES). EXPECTED_MIN (225, 599) is not touched.
```

## N74 · job compat-v1-0 · next step "Checkout" · build.yml:2591-2598 at 6ab5fd8

```text
    # 1.3 (docs/M7C_CONTRACT.md §10.6): not on r13-quick (the fast path runs the first job only). 1.4 (docs/M7D_CONTRACT.md
    # §3.10): nor on r14-quick and r14-q-*, but on r14-q-m1 (§5.3 6, §6: the mutation of Real13LedgerTests must fail here).
    # 1.4.1 and 1.4.2 (docs/R1_4_2_CONTRACT.md §6.5) the same way: not on r141-quick, r141-q-*, r142-quick, r142-q-* and
    # r142-w-*, but on the mutation branches r141-q-m1 and r142-q-m1. 1.4.3 (docs/R1_4_3_CONTRACT.md §12.1) the same way:
    # not on r143-quick, r143-q-* and r143-w-*, but on r143-q-m1. 1.4.4 (docs/R1_4_4_CONTRACT.md §6.1) the same way:
    # not on r144-quick, r144-q-* and r144-w-*, but on r144-q-m1. 1.4.5 (docs/R1_4_5_CONTRACT.md §6.1) the same way: not on
    # r145-quick, r145-q-* and r145-w-*, but on r145-q-m1. 1.5 (docs/R1_5_CONTRACT.md §6.1) the same way: not on
    # r15-quick, r15-q-* and r15-w-*, but on r15-q-m1.
```

## N75 · job compat-v1-0 · next step "Checkout" · build.yml:2600-2602 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.9, 0d-2): stays on macos-26 and Xcode 26.6 (the old versions with the Xcode they were
    # made with); only XcodeGen is pinned as in the other jobs. Since D1 1.3 (955fe67) is a partner too (§5.3), and a missing
    # Xcode 26.6 fails the job ("Select Xcode", §3.9).
```

## N76 · job compat-v1-0 · next step "Check out 1.0 (a21e469) at v10" · build.yml:2614-2614 at 6ab5fd8

```text
      # Must be the repository root's v10: tools/compat10/Package.swift uses ../../v10/TegakiKit.
```

## N77 · job compat-v1-0 · next step "Select Xcode" · build.yml:2621-2624 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.9): Xcode 26.6, the Xcode the old versions were made and shipped with. Until 1.4 this
      # step chose it only when it was there and otherwise went on with the image's default Xcode, unseen; now a macos-26
      # image without it (or with something else under its name: what `xcodebuild -version` says decides, not the path,
      # §3.1) fails the job, and then it is decided whether compat-v1.0 moves to xcode-27 (docs/M7D.md).
```

## N78 · job compat-v1-0 · next step "The frozen copy against 1.0" · build.yml:2648-2650 at 6ab5fd8

```text
      # ② ORIGIN.sha256 (18 whole files of 1.0), ORIGIN.ranges (28 line ranges copied in part or
      # transcribed by LedgerV10 / LayoutFactsV10), FROZEN.sha256 (11 files), and the copy made again
      # from v10 by freeze.py must equal the committed one byte for byte.
```

## N79 · job compat-v1-0 · next step "The fixtures (K's large ones made again)" · build.yml:2658-2660 at 6ab5fd8

```text
      # ③ K's large fixtures (y-2026.*, not committed) are made again next to a copy of the committed
      # ones; the committed files (K's pages, digests.json, and the ledger's / screenshot mode's once
      # committed) must come out unchanged.
```

## N80 · job compat-v1-0 · next step "The compat-span fixtures of the Monday shape into the compat11 folder (1.3)" · build.yml:2672-2676 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §6.3, §10.4): the compat-span files of shape "monday" (MANIFEST: "<file>
      # <fixture> <monday|sunday>" after the "#" lines) go into the same folder, so RunReal, RunFrozen and
      # Real10LedgerTests read them with K's (Compat10Checks reads every *.json of the folder). The Sunday-start
      # week stays out: Real10LedgerTests lays every w- page out as a Monday week; tools/span-compat reads it.
      # Fails unless every Monday row is in the folder byte for byte and no Sunday row is.
```

## N81 · job compat-v1-0 · next step "The compat-span-143 fixtures of the Monday shape into the compat11 folder (1.4.3)" · build.yml:2706-2708 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the compat-span-143 files of shape "monday" go into the same folder the
      # same way (fixture 11, the Sunday-start month, stays out, as compat-span's Sunday weeks do; tools/span-compat and
      # CompatSpan143Tests read it). A name already in the folder (compat11's or compat-span's) fails: nothing is overwritten.
```

## N82 · job compat-v1-0 · next step "The checks on the real 1.0 and on the frozen copy" · build.yml:2741-2742 at 6ab5fd8

```text
      # ④⑤ The copies into tools/compat10 (ignored by git), RunReal and RunFrozen, the comparison. Since 1.3 the
      # folder holds the Monday compat-span files too; the output is also kept in $RUNNER_TEMP/compat10-run.log.
```

## N83 · job compat-v1-0 · next step "The real 1.0 read the compat-span fixtures (1.3)" · build.yml:2748-2752 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §6.3, §10.4): the real 1.0 read the Monday compat-span files: run.sh's `real N=`
      # is at least tools/compat-span/EXPECTED_MIN, 599 = 1.2.3's 361 + the 14 Monday files × 17 checks (565 with the
      # 12 files before fixture 4, run 43065300839; 599 measured in run 44260458163 with fixture 4's two Monday files;
      # RunFrozen gave the same). tools/compat10/EXPECTED_MIN (225) is not touched. A Monday fixture added later raises
      # the number: count again from the next run's `real N=`.
```

## N84 · job compat-v1-0 · next step "The real 1.0 read the compat-span-143 fixtures (1.4.3)" · build.yml:2768-2771 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the real 1.0 read the compat-span-143 files of the Monday shape too: run.sh's
      # `real N=` is at least tools/compat-span/EXPECTED_MIN + 17 per such file of compat-span-143/MANIFEST (Compat10Checks runs 17
      # checks on a page; 599 + 7 × 17 = 718 with D1a's 7 Monday files; measured on a Mac with the committed files: 750 = 1.4.2's
      # 631 + 7 × 17, RunFrozen the same). The number is computed here, so no EXPECTED_MIN file changes.
```

## N85 · job compat-v1-0 · next step "Read the <1.1.1> commit" · build.yml:2789-2793 at 6ab5fd8

```text
      # 1.2 (docs/M7B_CONTRACT.md K-11, §7.5, §10.8): the REAL old versions read what 1.2 writes (a week
      # page that starts on a Sunday, a month page written in the Sunday order) and neither lose nor move
      # anything: tools/weekstart-compat on 1.0 (v10 above) and on the commit in
      # tools/l10n/ja-baseline-ref.txt (<1.1.1> of §1.5). tools/compat10 is not touched. A failure prints FAIL
      # lines and exits 1 (tools/weekstart-compat/README.md).
```

## N86 · job compat-v1-0 · next step "Take out 1.2.3 (43fe366) at v123 and v123app" · build.yml:2820-2822 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §6.3, §10.4): 1.2.3, the version on sale when 1.3 starts, taken out of git (the
      # checkout above is only one commit deep, so its commit is fetched first): its TegakiKit at v123 for
      # tools/span-compat, and its whole tree at v123app for its app's ledger test below.
```

## N87 · job compat-v1-0 · next step "Take out 1.3 (955fe67) at v13 and v13app" · build.yml:2834-2835 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §5.3 1): 1.3, the version on sale when 1.4 starts (build 26), taken out the same way:
      # its TegakiKit at v13 for tools/span-compat, and its whole tree at v13app for its app's ledger test below.
```

## N88 · job compat-v1-0 · next step "The compat-span fixtures on the real 1.0, <1.1.1>, 1.2.3 and 1.3 (span-compat)" · build.yml:2847-2850 at 6ab5fd8

```text
      # 1.3 (§6.3): every compat-span file (Monday and Sunday) on the real 1.0, <1.1.1>, 1.2.3 and (since 1.4) 1.3
      # Kits: what each reads and writes back, what its layout draws and its lasso reaches, its migration, merge, erase
      # and own edit, the app export's round trip; on 1.3 also its SpanGuard.checkForSave and checkForTransfer
      # (tools/span-compat/README.md). All four run; any FAIL fails the step.
```

## N89 · job compat-v1-0 · next step "The compat-span-143 fixtures on the real 1.0, <1.1.1>, 1.2.3 and 1.3 (span-compat, 1.4.3)" · build.yml:2860-2866 at 6ab5fd8

```text
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): every compat-span-143 file (Monday and Sunday) on the same four real Kits
      # (run.sh's fourth argument; the Probe takes Version.swift's `expectedDrawn143` for that folder): what each reads and
      # writes back, draws and lassoes, its migration, merge, erase and own edit, the export's round trip, on 1.3 also its
      # SpanGuard; for this folder only, every drawn stroke lies inside its cell from top to bottom on that version's own
      # layout (fixtures 12 and 13: the old row grows from the page's own ink and holds the line written where 1.4.3
      # lengthened it), and a month of shape sunday holds memo strokes only. Measured on a Mac with the committed files:
      # v10 150, v11 150, v123 150, v13 166 checks, 0 failed (compat-span's run above stays 274/274/278/310).
```

## N90 · job compat-v1-0 · next step "Install XcodeGen" · build.yml:2876-2879 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job, this one on macos-26 too (until 1.3 `brew install xcodegen`, whose version was the image's formula; the old
      # trees' project.yml are generated with it below). The script fails unless `xcodegen --version` then says 2.46.0;
      # the job's later steps find it first in PATH.
```

## N91 · job compat-v1-0 · next step "1.0's ledger and sync on the fixtures (Real10LedgerTests)" · build.yml:2885-2886 at 6ab5fd8

```text
      # ⑥ 1.0's app (v10, its own project.yml) with Real10LedgerTests.swift added to its unit tests, on
      # the same 13-inch iPad the build job picks; only that class runs.
```

## N92 · job compat-v1-0 · next step "1.2.3's ledger and sync on the compat-span fixtures (Real123LedgerTests)" · build.yml:2926-2930 at 6ab5fd8

```text
      # 1.3 (docs/M7C_CONTRACT.md §6.3, §10.4): 1.2.3's app (v123app, its own project.yml) with
      # tools/span-compat/AppTests/Real123LedgerTests.swift added to its unit tests, on the same simulator; only
      # that class runs, on every compat-span file (TEGAKI_COMPAT_SPAN_FIXTURES: the folder of this checkout).
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3): and on every compat-span-143 file (TEGAKI_COMPAT_SPAN_143_FIXTURES; the test
      # fails when it is not set).
```

## N93 · job compat-v1-0 · next step "1.3's ledger and sync on the compat-span fixtures (Real13LedgerTests)" · build.yml:2971-2975 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §5.3 3): 1.3's app (v13app, its own project.yml) with
      # tools/span-compat/AppTests/Real13LedgerTests.swift added to its unit tests, on the same simulator; only that
      # class runs, on every compat-span file (TEGAKI_COMPAT_SPAN_FIXTURES: the folder of this checkout).
      # 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3): and on every compat-span-143 file (TEGAKI_COMPAT_SPAN_143_FIXTURES; the test
      # fails when it is not set). Still its 5 tests.
```

## N94 · job l10n-shots · next step "Checkout" · build.yml:3018-3066 at 6ab5fd8

```text
  # 1.2 (docs/M7B_CONTRACT.md §7.5, §7.6, §4.4, §4.5, §10.7, §8 8): the other nine languages, seen by the
  # lead and the owner without being able to read them. Next to the other jobs (no `needs`). No test here;
  # a photo that fails is only a warning, so this job fails only when the app does not build (1.4, docs/M7D_CONTRACT.md
  # §3.2: or when a simulator of its table is missing or another was taken, "Required simulators"). 80 photos in
  # shots/l10n (artifact "l10n-screenshots", kept 7 days; 63 until 1.4.1), each language with its region's holidays and week
  # start (en_US, zh_*, ko_KR, es_MX and pt_BR start on a Sunday, fr_FR, de_DE and it_IT on a Monday):
  #   <language>/ipad13-portrait-{month,day}.png, iphone-portrait-{week,year}.png     36
  #   {en,de}/ipad13-portrait-sheet-{settings,holidays,paywall,week-start}.png         8
  #   {de,fr}/{ipad13,iphone}-portrait-tool-eraser.png (the toolbar's two lines)       4
  #   {fr,de}/iphone-portrait-sheet-lasso.png (the three words of the menu)            2
  #   de/iphone-portrait-sheet-paywall.png (the longest real language)                 1
  #   en/ipad13-portrait-week.png, en/iphone-portrait-month.png (Sunday first)         2
  #   ja-sunday/{ipad13,iphone}-portrait-{month,week}.png (Japanese, Sunday first)     4
  #   pseudo/{ipad13,iphone}-portrait-{month,sheet-settings,sheet-paywall}.png         6
  # and, 1.4.2 (docs/R1_4_2_CONTRACT.md §6.2, §7.3; docs/R1_4_2.md, D1b's decision (m), taken in D2), by XCUI on the
  # iPhone 17 (LanguageUITests' testLocalizedShotsOfTheMemoPaperAndTheColourPanel, the step "Localized XCUI shots"):
  #   {ja,<language>,pseudo}/iphone-portrait-sheet-settings-memo-paper.png (the row)  11
  #   {de,fr,pseudo}/iphone-portrait-sheet-memo-paper-choices.png (its own screen)     3
  #   {de,fr,pseudo}/iphone-portrait-week-color-panel.png (from the lit dot)           3
  # (ja/ is new: Japanese in Japan, as the other languages with its region's holidays and week start).
  # pseudo/ is `-NSDoubleLocalizedStrings YES`: every text from the Bundle twice, longer than any language.
  # That and `-NSShowNonLocalizedStrings YES` only reach the app's own words (Localizable): the Kit's table
  # (titles, plan texts, +n, holiday marks) neither doubles nor logs. Its lengths are for PaperFitTests and
  # L-12, its gaps for L-2 and KitStringsTests.
  # The limit: a build and XcodeGen 3 min, two boots 3.5 each (run 41922318959), the two waits 4 min, 63
  # photos of 11–15 s at most 16: about 30 min. It stays at 75 because the job's last step is the upload.
  # 1.4.2: run 45625473748 took 39 min (the shots step 36: the boots 10.5 and 5.8 min, a photo 13–22 s). The XCUI photos
  # add about 10: the UI tests' build (72 s in the ui-tests job of that run; 3 at most), the iPhone booted a second time
  # (no first boot's banner: 30 s of wait, about 1.5 min), xcodebuild's start (about 1 min), 14 launches of about 15 s
  # (LanguageUITests' launches took about 8 s in CI-0; the drags, the waits for a frame read twice and the 1 s before each
  # photo, about 4–5 min) and the log (under 1 min): about 50. The XCUI step stops after 20 minutes.
  # So the job's limit is 75 → 100, the sum of its steps' limits and the rest, as blank-paper's: the steps before the shots
  # (the build and XcodeGen, about 3; the build took 2:05 in that run), the UI tests' build 15, the shots 55, the XCUI step 20,
  # the words' count and the upload about 1: 94 at worst, 6 to spare. At 75, a slow runner whose shots ran near their 55
  # would have stopped the job inside the XCUI step, a cancelled (red) job where until 1.4.1 it was only a warning.
  # 1.4.3 (docs/R1_4_3.md, the D1a run's section, the lead's decision): the XCUI step 20 → 30 and the job 100 → 110. The
  # step's xcodebuild (its build, the boot and LanguageUITests' 17 photos) took 19 min and more: LanguageUITests ended
  # 57 s (V, run 45721608435) and 38 s (D0, 46066812567) before the 20 minutes, and in D1a's run 46102639450 the limit
  # stopped it before its last 5 photos (75 of 80). 104 at worst with the 30, 6 to spare.
  # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, 0i-26; docs/R1_5.md, D0): both photo steps came within 10 min of their limits in
  # 1.4.4's V (run 46435922519), so each gets 15 or more over its longest finished attempt: the shots 55 → 70 (52.05 in
  # attempt 6, whose 13-inch iPad took 10.3 min to the app's first launch; 38.5 in attempt 7) and the XCUI step 30 → 60
  # (21.07 in attempt 1, 19.82 in attempt 7: 15 over is 37, but the step may now take its photos once more after a new
  # boot, its comment below). Its worst, counted as span-shots-app's watchdog stop is (its four devices' comment): the
  # boot and the 30 s wait 1.5, xcodebuild about 19 with a stall at its end, the watchdog's 10 of silence and 1 to end
  # xcodebuild, the shutdown, the boot again (5 on a slow image) and the 30 s wait about 6, the second run 19 and the log
  # 1: about 58 (50 in D0's commit counted the second run but not the watchdog: D0's review). The job 110 → 155:
  # 3 + 15 + 70 + 60 + 1 = 149 at worst, 6 to spare. The job took 69.9 (attempt 1), 69.1 (attempt 6) and 63.35 min
  # (attempt 7).
```

## N95 · job l10n-shots · next step "Checkout" · build.yml:3069-3070 at 6ab5fd8

```text
    # 1.3's work branches (r13-w-*) skip the two photo jobs so the macOS runners stay free for the jobs the
    # work needs; r13 and main run everything (docs/M7C.md, S1 の残り). Nor on r13-quick (§10.6).
```

## N96 · job l10n-shots · next step "Checkout" · build.yml:3072-3072 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N97 · job l10n-shots · next step "Checkout" · build.yml:3079-3079 at 6ab5fd8

```text
      # The Sunday photos' Japanese (see the first job).
```

## N98 · job l10n-shots · next step "Select Xcode 27.2" · build.yml:3086-3092 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N99 · job l10n-shots · next step "Required simulators (1.4)" · build.yml:3136-3146 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N100 · job l10n-shots · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:3150-3150 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N101 · job l10n-shots · next step "Install XcodeGen" · build.yml:3210-3212 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N102 · job l10n-shots · next step "Build the UI tests for the iPhone 17 (1.4.2)" · build.yml:3236-3240 at 6ab5fd8

```text
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.2, §7.3; D1b's decision (m)): the UI tests for the table's iPhone 17, built early
      # (the ui-tests job's "Build the UI tests for an iPhone" says why) in their own derived data, so the app the shots
      # step installs stays the one built above. A failure here loses only the XCUI photos (the step after the shots
      # does not run; "The words the app did not find" warns of the count): the job still fails only when the app does
      # not build.
```

## N103 · job l10n-shots · next step "Shots (13-inch iPad and iPhone 17)" · build.yml:3258-3260 at 6ab5fd8

```text
      # One device at a time, the 13-inch iPad first. The language and the region are launch arguments
      # (the app's own argument domain; nothing changes on the simulator). A first boot's system banner
      # comes 85–105 s after the boot (docs/M7B.md, C1), hence the 120 s with the app in front.
```

## N104 · job l10n-shots · next step "Localized XCUI shots (iPhone 17, 1.4.2)" · build.yml:3446-3470 at 6ab5fd8

```text
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §6.2, §7.3; docs/R1_4_2.md, D1b's decision (m), taken in D2): the photos only XCUI can
      # take, on the iPhone 17 booted again (the shots step shut it down): 設定 ›「メモ欄の紙」 with its footnote, the sheet
      # dragged to the row (no new `--screenshot-settings-section`), in the ten languages and the pseudo language; in de, fr
      # and the pseudo language the row's own screen (罫線・ドット方眼・無地) and the colour panel opened by a tap on the lit
      # dot (`toolbar.swatch.<n>`, `toolbar.colorPanel`). Screenshot mode: nothing is chosen or stored. LanguageUITests'
      # testLocalizedShotsOfTheMemoPaperAndTheColourPanel writes them into shots/l10n (TEST_RUNNER_TEGAKI_L10N_SHOT_OUT) and
      # checks their words against the string catalogue (TEST_RUNNER_TEGAKI_L10N_SHOT_STRINGS); it skips itself in the
      # ui-tests job. xcodebuild's output is shots/l10n/l10n-xcui-log.txt (its `l10n UI:` lines are shown here); the app's
      # log of these launches goes into the pseudo/l10n-log.txt the next step counts (`l10n: missing`). A failed test, or
      # fewer than 17 photos, is a warning only (as every photo of this job); the step stops at its own limit (the job's
      # comment: 20 in 1.4.2, 30 in 1.4.3, 60 in 1.5).
      # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, §8.1, 0i-26, 0i-27): span-shots-my's guard against the simulator's failures
      # (FLAKE-1, D0b). In 1.4.4's V this step stopped once at "Failed to get matching snapshot: Timed out while evaluating
      # UI query" (LanguageUITests.swift:528) and the job was run twice more for it (docs/R1_4_4.md, V's answer). Now
      # xcodebuild runs beside span-shots-my's watchdog (no output for 600 s ends it); when the test failed and the
      # watchdog ended it, or its log has one of span-shots-my's simulator texts or one of the two others of the kind in
      # the contract's §8.1 ("Timed out while evaluating UI query", "Failed to terminate"), the iPhone 17 is shut down and
      # booted again and the test runs once more (its log l10n-xcui-log-again.txt), writing the same 17 photos under the
      # same names. Any other failure stands, as does a second one (a warning, as before). The photos' count (80) and names
      # do not change, and a run without such a failure writes no new file. The step 30 → 60 (the job's comment).
      # 1.5 D0's review (docs/R1_5.md, D0): xcodebuild's status no longer ends the step (`wait … || STATUS=$?`), so the
      # lines after it (the count of the XCUI photos, `log show`, the shutdown) run after a failure too. Until 1.5 the
      # runner's `bash -e` ended the step at the failed xcodebuild (exit 65 in 1.4.4's V, docs/R1_4_4.md), which showed it
      # as a failed step; the step's last line keeps that sign: it ends with the status of the last run (the second one
      # when it ran), and continue-on-error keeps the job green as before.
```

## N105 · job l10n-shots · next step "The words the app did not find" · build.yml:3574-3580 at 6ab5fd8

```text
      # docs/M7B_CONTRACT.md §7.5, §8 4: 0 is the expected number of both kinds of lines.
      # 1.3 (docs/M7C.md, wave D's text decision 9): each grep that can match nothing is `{ grep … || true; }`. The
      # runner's shell is `bash -e` and the step sets pipefail, so a grep with no line (the 0 expected, or no
      # `l10n: holidays loaded`) made its assignment exit 1 and the step stopped before the summary table (run
      # 42687634949 on main). The table is now written whatever the counts; the step still never fails the job.
      # 1.3 (docs/M7C.md, wave C1's lead decision 7): also when the shots step never ran (a build that failed): the log's
      # folder is made here first, so the empty log is written and the table says 0 photos.
```

## N106 · job l10n-shots · next step "The simulators used are the table's (1.4)" · build.yml:3626-3631 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N107 · job l10n-shots · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:3674-3679 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N108 · job blank-paper · next step "Checkout" · build.yml:3692-3727 at 6ab5fd8

> 0k-51 (L53, 2026-12-10): the job 175 → 200 (its timeout-minutes, under `# N109`) and "Shots on four devices" 95 → 120 (N115). In V1 (run 48500259686, image 20261207.0423.1) the step took 91.2 of its 95 min and the job 139.7 (98 on the old image in run 48450056105). The job is now 120 + 35 + 40 + the rest (2.9–3.2 min) ≈ 198. An ordinary run is not longer.

```text
  # 1.1.1 (docs/R1_1_1.md): the paper with no events and no handwriting on the owner's four kinds of
  # device, portrait and landscape, toolbar out and folded, to compare before and after the fix. Its
  # own job so the other shots and the 90-minute job do not change. Best effort: never fails the run (1.4,
  # docs/M7D_CONTRACT.md §3.2: the job itself turns red when a simulator of its table is missing or another was taken;
  # the run does not, `continue-on-error` being the job's).
  # The limits, from run 41264726309: a build took 0.9 min (8 is allowed for), a device 5.8–9.6 min
  # (its boot 1.9–3.2, the 60 s wait, xcodebuild up to the first test 1.1, 10 or 13 shots of 11–15 s, and
  # at most 1 for a slow first test), so 24–36 min for the four. The shots stop after 46 min, which
  # leaves the upload inside the 55. 36 was too short: run 80 (fix-1-1-1) was stopped while booting the
  # last device, the owner's iPad Air 11-inch, and took 33 of the 43 photos.
  # 1.4 D0b (docs/M7D_CONTRACT.md §3.3 9, §3.8; docs/M7D.md, D0b): the same in D0 (run 44632524223, image
  # 20261104.0337.1): the step hit its 46 min 3.6 min after choosing the iPad Air 11-inch, with 33 of the 43 photos, and
  # the job stayed green. The devices took 11.5 (iPhone 18 Pro Max), 18.1 (13-inch) and 13.2 min (mini) against 1.3's
  # 11.9, 8.9 and 8.8 (run 44474759145); the 11-inch's 9.3 at 1.5–2 times is 14–19, so the four take about 42.8 + 19 ≈
  # 62 min. The shots stop after 70 (8 over it) and the job after 80 (the rest took 6.1 in D0, the upload 2.9 of it).
  # 1.4.1 (docs/R1_4_1_CONTRACT.md §6.6, §9.1 D1b, 0e-23): the iPad's UI test lane is a step of this job after the shots,
  # "Palette UI tests on the 13-inch iPad (1.4.1)" (20 min at most, about 7 expected), with its own upload (palette-ui, about
  # 1 min): the job 80 → 100 (70 + 20 + the rest's 6.1 + 1 for the new upload ≈ 97). Gate 1 of D1b reads that step's
  # result, whatever this job's continue-on-error.
  # 1.4.2 (docs/R1_4_2_CONTRACT.md §4.7, §7.3, 0f-30; the step decided in D1a): the memo paper's photos are a step of this job
  # after the palette UI tests, "Memo paper shots (1.4.2)" (25 min at most: two boots of 2–4 min, 1 min for each banner, 8
  # launches of about 15 s on each device, and the month's PDF from MemoPaperDrawTests, about 3), with its own upload
  # (memo-paper-shots): the job 100 → 125 (D0's run 45311803365 took 77 min: the shots 64, the palette UI tests 10.5; + 25 + 1
  # ≈ 103, with the same slack for a slow runner as before). Photos only: it never fails the job (the lead looks at them).
  # 1.4.2 D1b (docs/R1_4_2_CONTRACT.md §6.1, §6.5): the iPad's palette step also runs ColorPanelPadUITests (two tests, five launches
  # of about 30 s: the pen colour panel beside the bars and the peeks), "(1.4.1, 1.4.2)": the step 20 → 25 and the job 125 → 130.
  # 1.4.3 D1b (docs/R1_4_3.md, the second full run 46129477127; contract §12.1): on a slow runner the same code's
  # "Shots on four devices" was cut at 70 (46119423355: about 72 needed; 43.4 in 46129477127's attempt 2) and "Memo paper
  # shots (1.4.2)" at 25 (about 26–27 needed; 16.8), losing a summary line and memo-month-dots.png: the steps 70 → 80 and
  # 25 → 30, the job 130 → 140 (80 + 25 + 30 + the rest, 2.9–3.2 min measured). An ordinary run is not longer.
  # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, 0i-26; docs/R1_5.md, D0): the steps that came within 10 min of their limits in
  # 1.4.4's V (run 46435922519) get 15 or more over their longest finished attempt: "Shots on four devices" 80 → 95
  # (78.97 in attempt 1, 1.03 to spare, with the iPhone's 13 photos lost to a launch that timed out; 67.48 in attempt 4),
  # "Palette UI tests on the 13-inch iPad" 25 → 35 (15.32 in attempt 1; 13.13 in attempt 4) and "Memo paper shots" 30 → 40
  # (22.43 in attempt 1; 22.08 in attempt 4); the job 140 → 175 (95 + 35 + 40 + the rest, 2.9–3.2 min). The job took 120.7
  # (attempt 1) and 106.0 min (attempt 4). An ordinary run is not longer.
```

## N109 · job blank-paper · next step "Checkout" · build.yml:3731-3731 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N110 · job blank-paper · next step "Select Xcode 27.2" · build.yml:3744-3750 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N111 · job blank-paper · next step "Required simulators (1.4)" · build.yml:3794-3804 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N112 · job blank-paper · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:3808-3808 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N113 · job blank-paper · next step "Install XcodeGen" · build.yml:3870-3872 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N114 · job blank-paper · next step "Build the UI tests" · build.yml:3883-3885 at 6ab5fd8

```text
      # Built once, before anything boots: the products run on all four devices (one platform, one
      # architecture; TARGETED_DEVICE_FAMILY is 1,2). 1.4 (docs/M7D_CONTRACT.md §3.2): the destination is the table's
      # 13-inch iPad by its UDID ("Required simulators"), like the other steps, no longer by its name.
```

## N115 · job blank-paper · next step "Shots on four devices" · build.yml:3899-3910 at 6ab5fd8

> 0k-51 (L53, 2026-12-10): this step's timeout-minutes 95 → 120; the reasons are in N108's 0k-51 line.

```text
      # One device at a time, the iPhone and the 13-inch iPad first: if the limit stops the step, the
      # photos of the two questions still open are already taken (Upload always runs). The test writes
      # <id>-<portrait|landscape>-<expanded|collapsed>-<page>.png (4 × 8, the iPhone's week 4, the year that
      # grew 4, the iPads' month after 「ツールバーをいつも出す」 3: 43) and one `blank UI:` line for each,
      # shown here once (a test prints a line and NSLogs it). ipad11 is the
      # owner's iPad Air 11-inch (820 × 1180); the first job's ipad11 photos stay the iPad Pro 11-inch.
      # If no PNG arrived, the attachments are taken out of the result bundle instead.
      # 1.4.1 (docs/R1_4_1_CONTRACT.md §3.5, §6.1, §6.6, 0e-6, 0e-23): the same xcodebuild also runs HeaderRoomUITests on each
      # device (one launch: the iPads' wide row in portrait, the iPhone's first row in portrait and its wide row in landscape),
      # whose `header room:` lines (the header's frames and the title's room, logs only) are shown here once each; the lead
      # reads D1a's gate from them (the ja day title's room ≥ 115 pt on ipadmini, ipad11 = the Air 11 and ipad13 in portrait).
      # It writes no photo, so the 43 do not change; about half a minute a device.
```

## N116 · job blank-paper · next step "Palette UI tests on the 13-inch iPad (1.4.1, 1.4.2)" · build.yml:4010-4030 at 6ab5fd8

```text
      # 1.4.1 (docs/R1_4_1_CONTRACT.md §4.3–§4.11, §6.1, §6.6, §9.1 D1b, 0e-23): the iPad's UI test lane, which no run had
      # before (ui-tests is an iPhone's). On the table's 13-inch iPad ("Required simulators"; booted again after the photos,
      # 60 s for its banner), PaletteMoveUITests alone with TEST_RUNNER_TEGAKI_PALETTE_UI=1 (it skips itself everywhere
      # else): the open toolbar's grip dragged with a finger to the right, the top, the left and the bottom edge, ↶ after a
      # move, the paper area changed once per drop, 「ペン」's top − 16 the canvas's bottom on the bottom edge. Its
      # `palette UI:` lines and the app's `toolbar: paperArea=` / `toolbar: palette=` lines (out of the result bundle,
      # tools/ci/xcresult-app-output.sh) are shown here; the log, the app's output and the test's screenshots go to the
      # artifact palette-ui (not blank-paper's, whose 43 photos do not change). Unlike the photos this step fails when the
      # test fails or did not run on the iPad (skipped, missing): gate 1 of D1b reads this step's result, whatever the job's
      # continue-on-error. The limit: the boot 2–4 min, 1 for the banner, about 1 to the first test, the test about 2 (one
      # launch, one stroke, ↶, four drags each waited for at most 10 s and 1.5 s more): 20.
      # 1.4.1's second rework (docs/R1_4_1_CONTRACT.md §17.4, §17.5): the same class also has testTheMoveButtonMovesTheBar (the
      # 「動かす」 button before 「しまう」: three taps with a choice of edges and one drag, about 1.5 min more, inside the 20), and
      # the step passes only when both tests passed on the iPad.
      # 1.4.1's third rework (docs/R1_4_1_CONTRACT.md §18.3, §18.5): and testThePeekedBarHasTheMoveButton (the folded bar peeked
      # from the round button has 「動かす」 and no grip; 「右へ移す」 opens it on the right to stay; 「しまう」 folds it to the
      # bottom right corner: one launch, about 1 min more, inside the 20); the step passes only when all three passed.
      # 1.4.2 D1b (docs/R1_4_2_CONTRACT.md §3.8, §6.1, §6.5): and ColorPanelPadUITests (TEST_RUNNER_TEGAKI_PALETTE_UI=1 too): the pen
      # colour panel opens beside the upright bars, under the top bar and from the peeks at the bottom and on the left, and a colour
      # chosen there leaves the peek; its steps are the `color-panel UI:` lines. The step passes only when the three tests of
      # PaletteMoveUITests and the two of ColorPanelPadUITests passed (gate 1 of D1b reads it); 20 → 25 min.
```

## N117 · job blank-paper · next step "Memo paper shots (1.4.2)" · build.yml:4077-4086 at 6ab5fd8

```text
      # 1.4.2 (docs/R1_4_2_CONTRACT.md §4.7, §7.3, 0f-30): the memo paper's photos, in the artifact memo-paper-shots (not
      # blank-paper's 43, not J-4's screenshots: neither changes). On the table's 6.9-inch iPhone and 13-inch iPad ("Required
      # simulators"; booted again after the steps above, 60 s for the banner), MemoPaperShotsUITests alone with
      # TEST_RUNNER_TEGAKI_MEMO_SHOT_OUT and TEST_RUNNER_TEGAKI_MEMO_SHOT_DEVICE (it skips itself everywhere else): for
      # 「ドット方眼」 and 「無地」 (`--screenshot-memo-paper dots|plain`) the month's memo area, the day's right column and free
      # memo, the joined weeks' memo and the joined days' boundary, 2 × 2 × 4 = 16 photos
      # (<device>-<dots|plain>-<photo>.png), each with one `memo-paper shots:` line. Then, on the 13-inch iPad, the unit test
      # MemoPaperDrawTests.testPDFFollowsThePattern writes the month's PDF with dots (memo-month-dots.pdf, the 17th; `sips`
      # makes a PNG of it) and its `memo dots:` lines (the PDF's bytes of the three patterns). Photos only: the step never
      # fails the job (continue-on-error); a count other than 16 + 1 is a warning, and the lead looks at the photos.
```

## N118 · job blank-paper · next step "Upload the palette UI tests' log (1.4.1)" · build.yml:4155-4155 at 6ab5fd8

```text
      # 1.4.1 (§6.6): the palette UI tests' log, the app's output and the test's screenshots (kept 7 days).
```

## N119 · job blank-paper · next step "Upload the memo paper shots (1.4.2)" · build.yml:4165-4165 at 6ab5fd8

```text
      # 1.4.2 (§7.3): the memo paper's 16 photos, the month's PDF with dots and its PNG, and the two devices' logs (kept 7 days).
```

## N120 · job blank-paper · next step "The simulators used are the table's (1.4)" · build.yml:4175-4180 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N121 · job blank-paper · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:4223-4228 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N122 · job span-shots-app · next step "Checkout" · build.yml:4241-4243 at 6ab5fd8

```text
  # span-shots-app (1.3 app; docs/M7C_CONTRACT.md §10.5 (2)): the joined pages photographed from the normal app on four
  # devices, and the gates of the shift pairs and the old versions' margins. The job's whole comment (its photos, gates and
  # limits, 1.3 to 1.5) is at the head of tools/ci/span-photos.sh (1.5, the lead's decisions L19–L20 of 12/5).
```

## N123 · job span-shots-app · next step "Checkout" · build.yml:4247-4247 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N124 · job span-shots-app · next step "Select Xcode 27.2" · build.yml:4260-4266 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N125 · job span-shots-app · in step "Select Xcode 27.2" · next step "Required simulators (1.4)" · build.yml:4268-4268 at 6ab5fd8

```text
        # 1.4: 5 → 10 for -runFirstLaunch.
```

## N126 · job span-shots-app · next step "Required simulators (1.4)" · build.yml:4312-4322 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N127 · job span-shots-app · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:4327-4327 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N128 · job span-shots-app · next step "Install XcodeGen" · build.yml:4389-4391 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N129 · job span-shots-app · next step "Build the app and its tests (Debug, for testing)" · build.yml:4404-4405 at 6ab5fd8

```text
      # Built for testing once, before anything boots: the products run on all four devices (one platform; the generic
      # destination builds every simulator architecture).
```

## N130 · job span-shots-app · next step "Shots on four devices (SpanShotsUITests)" · build.yml:4421-4424 at 6ab5fd8

```text
      # One device at a time (blank-paper's way): boot, 60 s for the system banner of a freshly booted simulator (docs/M6.md
      # §5.1; the margins and the pairs, which a banner would spoil, come after the bands), SpanShotsUITests' four tests
      # (testLanguages has its own step), the app's log. The step fails when a device is missing or its tests fail, after
      # the other devices have had their turn.
```

## N131 · job span-shots-app · next step "The simulators used are the table's (1.4)" · build.yml:4653-4658 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N132 · job span-shots-app · next step "The neighbour ink's PDF (ScreenPathsSpanTests)" · build.yml:4702-4703 at 6ab5fd8

```text
      # The neighbour ink's PDF (§3.11): the unit test writes the PDF of a joined week whose crossing stroke belongs to the
      # page before (TEGAKI_SPAN_SHOT_OUT), on the iPhone booted above; `sips` makes a PNG of its page (2,400 px).
```

## N133 · job span-shots-app · next step "The shift pairs and the old versions' margins (gates)" · build.yml:4734-4737 at 6ab5fd8

```text
      # The gates (see the job's comment). The tools are built here (a job's first swiftc for macOS spends about 2 min on the
      # SDK's modules). The pairs and the margins come from the test's lines; their counts are checked against the plan's
      # (4 pairs, 30 margin photos), so a test that took fewer fails here too, and so are the week memo's photos (4: the
      # iPad Air 11-inch and the iPhone 17, single and band; PLAN_W §7.3).
```

## N134 · job span-shots-app · next step "The span shots' handwriting (a warning only, 1.4 D1d)" · build.yml:4860-4863 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, "D1 の残りに足す"): the handwriting of the photos above (shots/span-app, not its lang/ folder),
      # a warning only, as in ui-tests: tools/shots/xcui_ink.py and tools/shots/ink_check.swift against the
      # "span-shots-app/" lines of tools/shots/ink_ref_xcui.tsv (run 44676125566 attempt 1, image 20261104.0337.1), with
      # shots/span-app/ink-xcui.tsv in the artifact. Never fails the job. After the gates' three swiftc, this one is short.
```

## N135 · job span-shots-app · next step "Upload the span shots of the app" · build.yml:4885-4885 at 6ab5fd8

```text
      # overwrite: a re-run of this job (gh run rerun --failed) replaces the photos of the attempt before.
```

## N136 · job span-shots-app · in step "Upload the span shots of the app" · next step "Upload the palette photos (1.4.1)" · build.yml:4892-4892 at 6ab5fd8

```text
          # 1.4.1 (§7.4): the palette photos are an artifact of their own (palette-shots, below).
```

## N137 · job span-shots-app · next step "Upload the palette photos (1.4.1)" · build.yml:4900-4901 at 6ab5fd8

```text
      # 1.4.1 (docs/R1_4_1_CONTRACT.md §7.4, 0e-24): PaletteShotsUITests' photos and lines (kept 7 days; outside J-4 and
      # ja-baseline.yml, §7.1). The lead compares them by eye and shows them on the confirmation page.
```

## N138 · job span-shots-app · next step "Language photos (iPhone 17; r13, r13-s5c*, r14, r141, r142, r143, r144, r145 and r15 only)" · build.yml:4913-4922 at 6ab5fd8

```text
      # C3-m1: on r13 and the integration branches only. The languages of l10n-shots and Japanese, each with its region's
      # holidays and week start; the N-8 text from the string catalogue (TEGAKI_SPAN_SHOT_STRINGS). Fails when the test fails.
      # 1.4 (docs/M7D_CONTRACT.md §3.6): on r14 too, so D0's run on r14 has the artifact span-shots-app-languages that the
      # map of the SDK's differences compares with run 44474759145's. 1.4.1 and 1.4.2 (docs/R1_4_2_CONTRACT.md §6.5): on r141
      # and r142 too. 1.4.3 (docs/R1_4_3_CONTRACT.md §12.1): on r143 too. 1.4.4 (docs/R1_4_4_CONTRACT.md §6.1): on r144
      # too. 1.4.5 (docs/R1_4_5_CONTRACT.md §6.1): on r145 too. 1.5 (docs/R1_5_CONTRACT.md §6.1): on r15 too.
      # 1.4.3 D1y (docs/R1_4_3.md, the D1y full run 46168395751's attempt 2; contract §12.1): the step took 20.63 min
      # (testLanguages 1,146.9 s; D1b's second run 15.47, V 19.07), 4.4 short of 25, and it has no continue-on-error, so a
      # cut fails the run: 25 → 35. The job's 135 still keeps more than 10 (108.9 min there, 10 more is 118.9). Only the
      # ceiling changes.
```

## N139 · job span-shots-app · next step "Summary" · build.yml:4975-4976 at 6ab5fd8

```text
      # The job's summary (GITHUB_STEP_SUMMARY): the margins' lines as a table, the pairs, the photos per language and the
      # missing keys. Writes what there is; never fails.
```

## N140 · job span-shots-app · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:5032-5037 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N141 · job span-shots-my · next step "Checkout" · build.yml:5050-5123 at 6ab5fd8

```text
  # 1.4.3 D1b (docs/R1_4_3_CONTRACT.md §12.1, §12.3, §12.4, §6.5, 0g-31, 0g-40): a seventh job, span-shots-my ("span-shots-my
  # (1.4.3 months)", the name kept with the years), photographs the joined months and, since D1y, the joined years of the
  # normal app, outside J-4 and ja-baseline.yml (§12.2). SpanMonthYearShotsUITests' ten tests of this job (testMonthBands,
  # testMonthFit, testMonthShiftPair, testMonthOldVersion, testMonthGuides, testMonthDots, and D1y's testYearBands,
  # testYearFit, testYearOldVersion, testYearGuides; its testMonthForms and testMonthZoom are the sample branch r143-alt's,
  # §12.5, and do not run here) on the four devices of "Required simulators" by their UDIDs (iphone69 is the
  # iPhone 18 Pro Max), one at a time: booted, light, the status bar at 9:41, 60 s for the banner (docs/M6.md §5.1), the tests
  # with span-shots-app's photo watcher (a turned screen is `simctl io screenshot`, the protocol the tests hold:
  # SpanMonthYearShotsUITests.simulatorPhoto) and its watchdog, and one more run after a new boot when the simulator failed.
  # 46 photos. The month's 24, all in the month 2026-10 of the plain demo (`--screenshot-span on`; §12.4's 26 less the three
  # "before 等倍", which are the turned overviews): portrait the overview and the focus month's left boundary in the middle
  # with the crossing sample (`--screenshot-offset-x -0.5 --screenshot-span-crossing all`) on the four devices (8); turned
  # the overview (3) and 等倍 (`--screenshot-zoom fit`, 3) on the 13-inch iPad, the iPad Air 11-inch and the 6.9-inch
  # iPhone; the iPad Air 11-inch's pair before and after a shift (`--screenshot-span-shift`, 2); the old versions' one page
  # (`--screenshot-single-page --screenshot-span-crossing all`) of the 6.9-inch iPhone and the 13-inch iPad (2); the guide's
  # month card for one finger in ja, de, fr and the doubled pseudo-language, and ja's for two fingers (「指でも書く」 on, an
  # iPhone's default; review CI-1), on the 6.9-inch iPhone (5); the memo paper's dots
  # at the boundary on the 13-inch iPad (`--screenshot-memo-paper dots`, 1). The year's 22 (D1y; §12.4, §5.3, §5.4), all on
  # the year page of 2026 (`--screenshot-page year`) of the same demo: portrait the overview and 2026's left boundary in the
  # middle with the crossing sample (the 20th's two lines from 2025's December into 2026) on the four devices (8); turned
  # the overview on the 13-inch iPad, the iPad Air 11-inch and the 6.9-inch iPhone (3; the iPhone's is the cap of 3 years,
  # P-B6 イ, opened two rows above today's row); 等倍 portrait on the four devices (4; the iPhone's open = fit) and turned on
  # the same three (3); the old versions' one page of the 6.9-inch iPhone and the 13-inch iPad (2); the guide's year card in
  # ja for one finger and for two on the 6.9-inch iPhone (2). Before the bands of each orientation the one page's month, and
  # the one page's year, at the same place (`--screenshot-span off`) is launched without a photo (7 launches each; 59
  # launches in all, the month's 30 and the year's 29), and each band's line `span-my paper:` sets its canvas frame beside
  # that one page's (gate 3, §12.3: the same paper area; a difference fails the test and this job's gate step; 22 lines, 11
  # a kind). Then the joined month's PDF (PDFMonthYearTests, the memo strokes coming into a month from its neighbours:
  # `span-my-pdf-month.pdf`, and its PNG by `sips`) on the iPhone booted last; no PDF of a year (§12.4 has none).
  # Into the artifact span-shots-my (7 days): the photos, photos.txt (each name expected with its pixel size or "missing",
  # any other PNG, and the line "span-shots-my: N photos (46 expected) and M PDFs (1 expected)"), lines.txt (the tests'
  # `span-my shots:` lines: the window, the canvas's frame, the probe's zoom, ox, oy, the paper's top in lu, one page across
  # in pt, span.state and the probe; `span cap:` the window's pages and top; `span-my one page:` and `span-my paper:`;
  # `span-my shift pair:`), shift-pair.txt (tools/shots/shift_pair.swift without the rows above the canvas: the status bar,
  # the heading and the sticky month row with its label, open question 17; shift_subpixel when it finds strong pixels),
  # paper-area.txt (each device's `toolbar: paperArea=` values of the app's output, for gate 3's sets), env.txt (the commit,
  # Xcode, the image, the runtimes and the four devices) and each device's test log and app output. The photos are the
  # lead's to look at (§12.4, §14.1 D1b, D1y): the photos' step is continue-on-error (a warning), the shift pair and the
  # counts are warnings; only a joined month or year whose paper area is not the one page's (`same=no`) fails the job
  # (§12.3: stop).
  # Not on the quick lanes (the same `if:` as span-shots-app). No new data or test is frozen here.
  # The run's length and the limits (two rules of §12.1). macOS runs 5 jobs at once and the run had 6: with a seventh
  # queued at once two would wait, and one of the long ones waiting (Build and test 100, Blank paper 97, span-shots-app
  # 108 min in V's run 45721608435) would make the run about 40 min longer. So this job `needs` compat-v1.0: it is queued
  # only after the six have had their runners. compat-v1.0 is the shortest (17–25 min in 1.4.2's runs) and the one that
  # waited in 3 of 1.4.2's 4 runs with every job (45721608435, 45311803365, 45625473748; span-shots-app in 45562716942):
  # then it starts when the UI tests end (37–48 min, about 6 more with SpanMonthYearUITests) and this job about 60 min into
  # the run; otherwise this job takes the next free runner, at about 40 [estimate: a free runner goes to the job queued
  # first]. compat-v1.0 rarely fails (its simulator steps are two app test classes); when it does, this job is skipped and
  # `gh run rerun --failed` runs it after compat-v1.0. A needs on ui-tests would run these photos again with every rerun
  # of a flaky UI test. D1y: in 1.4.3's runs since (D1a's 46102639450, D1b's 46119423355 and 46129477127) the UI tests
  # waited instead and took compat-v1.0's runner at its end (15–22 min), so this job takes the next free runner: Localized
  # shots' at 52 in both D1b runs (the UI tests' at 54 in D1a's; in V's this job would have started at 62, in D0's
  # 46066812567 at 45). In both D1b runs a runner freed by a cancel started it sooner (at 20 and 48).
  # The job's time. D1b's runs measured the month alone (46119423355 and 46129477127's attempt 1): the job 72.8 and 58.9
  # min, its photos' step 68.4 and 53.8 (the four first boots with the banner 40.5 and 31.1 of it, 4.5–12.6 min each, the
  # iPad mini on iOS 27.0 and the iPad Air 11-inch the longest; the tests 17.1 and 13.7, 34 and 27 s a launch; xcodebuild's
  # start, the app output and the shutdowns 9–11), the setup and the build 2.7–3.4, the PDF 0.7–2.1, the gates and the
  # upload under 1. D1y's 29 launches are the month's kinds of test on the same devices (no boot and no xcodebuild more):
  # about 13–19 more [estimate: each year test as long as the month's of its kind on its device in those runs, 13–16, and
  # up to a fifth more for the year's pages]. So the photos' step is about 67–88 min and the job about 72–93. One device's
  # one more run adds about 22–39 (10 of silence, 1 to end xcodebuild, 5–13 to boot again with the banner, 1.5–3 for
  # xcodebuild's start, its month's and year's tests 4–11.5, the 6.9-inch iPhone's the longest). The photos' step stops at
  # 140 (110 until D1y; its part 67–88, 89–127 with one more run) and the job at 160 (140 until D1y; ≥ 25 over the slowest
  # with one more run, 134, and ≥ 10 after a step stopped at 140 with the build before it and the PDF, the gates and the
  # upload after it). The run: this job starts at about 45–62 (above; 53 the middle) and ends at about 118–155 min against
  # V's 105–108 [estimate], 10–50 longer, about 28–31 at the middle (the month alone about 11–14). At the middle that is
  # §12.1's edge of 30, so the levers stay the lead's, by a run's measure (open question 6 of D1y's plan, in this order):
  # (a) the four portrait one page's years' probe launches (about 2 min; gate 3 then sets those photos'
  # `toolbar: paperArea=` beside blank-paper's one page's year of the same run; the three turned stay), (b) the 6.9-inch
  # iPhone's portrait year at 等倍 (open = fit there, its overview's look; under 1 min), (c) the year's ja two-finger card
  # (under 1 min); then D1b's for the month: its one page's probe launches (7, about 4 min) and the guides' de and fr (2
  # launches). About 8 min together: the four first boots (31–41 min of the step) and the wait for a runner are the larger
  # parts. Each lever takes photos or launches out of SpanMonthYearShotsUITests and this job's counts together.
```

## N142 · job span-shots-my · next step "Checkout" · build.yml:5128-5128 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N143 · job span-shots-my · next step "Select Xcode 27.2" · build.yml:5141-5147 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N144 · job span-shots-my · in step "Select Xcode 27.2" · next step "Required simulators (1.4)" · build.yml:5149-5149 at 6ab5fd8

```text
        # 1.4: 5 → 10 for -runFirstLaunch.
```

## N145 · job span-shots-my · next step "Required simulators (1.4)" · build.yml:5193-5203 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N146 · job span-shots-my · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:5208-5208 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N147 · job span-shots-my · next step "Install XcodeGen" · build.yml:5270-5272 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N148 · job span-shots-my · next step "Build the app and its tests (Debug, for testing)" · build.yml:5285-5286 at 6ab5fd8

```text
      # Built for testing once, before anything boots: the products run on all four devices (one platform; the generic
      # destination builds every simulator architecture), the PDF's unit test too.
```

## N149 · job span-shots-my · next step "The joined months' photos on four devices (SpanMonthYearShotsUITests)" · build.yml:5302-5309 at 6ab5fd8

```text
      # One device at a time by the UDID "Required simulators" found (see the job's comment). A device's line in env.txt
      # ("<id>: <name> | <runtime> (<build>)", for "The simulators used are the table's"), its photos, its tests' log
      # (<id>-tests.log; -again after one more run), its app output out of the result bundles (<id>-app-output.txt; NSLog's
      # lines, `log show` cannot compose them on iOS 27), the app's `toolbar: paperArea=` values (paper-area-<id>.txt) and a
      # crash report if any. The iPhone 18 Pro Max goes last and stays booted for the PDF. Photos only: a failed test is a
      # warning (continue-on-error); the counts and the paper areas are read by the step after the PDF. D1y: the year's four
      # tests in the same xcodebuild of each device, after the month's (one boot and one test run a device, as before); the
      # step 110 → 140 (the job's comment: about 67–88, 89–127 with one more run).
```

## N150 · job span-shots-my · next step "The simulators used are the table's (1.4)" · build.yml:5454-5459 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N151 · job span-shots-my · next step "The joined month's PDF (PDFMonthYearTests)" · build.yml:5503-5506 at 6ab5fd8

```text
      # The joined month's PDF (§4.7, §12.4): PDFMonthYearTests writes the PDF of a joined November whose neighbours' memo
      # strokes come into it (TEGAKI_SPAN_MY_SHOT_OUT, `span-my-pdf-month.pdf`), on the iPhone 18 Pro Max booted last; `sips`
      # makes a PNG of its page (2,400 px). A warning when it is not there (the lead looks at it; the unit test itself runs
      # in Build and test).
```

## N152 · job span-shots-my · next step "The joined months' counts, shift pair and paper areas" · build.yml:5539-5546 at 6ab5fd8

```text
      # The counts, the shift pair and the paper areas (see the job's comment). The photos expected are built per kind: the
      # kinds are the same as SpanKinds.joined (Sources/TegakiCalendar/Span/SpanKinds.swift) less the week and the day, whose
      # photos are span-shots-app's: the month and, since D1y, the year (§12.4: 24 + 22 = 46 photos, PHOTOS; each kind's 11
      # bands set beside its one page, BANDS). The fallback of §14.1 (the year not joined) takes `year` out of the list below,
      # PHOTOS back to 24 and the year's four tests out of the photos' step's `-only-testing`. A missing or extra photo, a
      # turned photo not wider than tall, the shift pair's strong pixels and a missing paper line are warnings; a joined month
      # or year whose canvas is not the one page's at the same place (`span-my paper:` … `same=no`) fails the step and the job
      # (gate 3, §12.3: stop and look).
```

## N153 · job span-shots-my · next step "Upload the photos of the joined months" · build.yml:5686-5686 at 6ab5fd8

```text
      # overwrite: a re-run of this job (gh run rerun --failed) replaces the photos of the attempt before.
```

## N154 · job span-shots-my · next step "Summary" · build.yml:5698-5698 at 6ab5fd8

```text
      # The job's summary (GITHUB_STEP_SUMMARY): the counts, the shift pair and the paper areas. Writes what there is; never fails.
```

## N155 · job span-shots-my · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:5721-5726 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N156 · job fixed-rows-shots · next step "Checkout" · build.yml:5739-5809 at 6ab5fd8

```text
  # 1.4.4 D1 (docs/R1_4_4_CONTRACT.md §6.1, §6.4, §6.5, §5.5, 0h-17): the photos of handwriting past a cell's bottom on 1.4.4's
  # month and year (FixedRows: a month's grid and a year's cells hand their engines no handwriting depth, so no row grows),
  # in a job of their own, the eighth. §6.1 leaves a job of its own or a step of a job to C: a job of its own keeps the
  # steps and counts of span-shots-my and blank-paper as they are, runs beside them, and is the one job the throwaway
  # branch r144-alt runs (§6.5: the photos "before", 1.4.3's look with FixedRows.inkBottoms handing every depth through).
  # Screenshot mode with `--screenshot-overflow` (Support/ScreenshotMode.swift, S: the focus month's demo page adds 「土」
  # written across the line between the 8th and the 15th and a line from the last week's row into the memo, the focus
  # year's a word in the 7th whose lower part crosses into the 8th), portrait, on the table's 13-inch iPad (ipad13) and
  # 6.9-inch iPhone (iphone69): the month's one page (`--screenshot-span off`), the joined months at the boundary of the
  # sample's month and its neighbour (`--screenshot-span on`), the year's one page and the joined years at theirs, 4 a
  # device, 8 photos (the D1 review's should 1: the joined photo shows the neighbour, §6.5 and the record); then the month's
  # PDF with a stroke from the last week's row into the memo (§3.9, question 5), 1 PDF (§6.5's 8 and 1, the lines
  # "N expected" below). Into the artifact fixed-rows-shots (7 days; outside J-4, ja-baseline.yml and the store's photos,
  # §6.2): the photos, the PDF and its PNG by `sips`, photos.txt (each name expected with its pixel size or "missing", any
  # other PNG, and the lines "fixed-rows-shots: N photos (8 expected) and M PDFs (1 expected)" and "fixed-rows shots lines:
  # …"), lines.txt (the tests' `fixed-rows shots:` lines), env.txt (the commit, Xcode, the image, the runtimes and the two
  # devices) and each device's test log and app output.
  # What the tests and this job share (C's names, which U's FixedRowsShotsUITests and P's PDFFixedRowsTests follow):
  # - The photos' tests run when TEGAKI_FIXED_ROWS_SHOT_OUT (the folder) and TEGAKI_FIXED_ROWS_SHOT_DEVICE (ipad13 or
  #   iphone69) are given (xcodebuild hands TEST_RUNNER_TEGAKI_… to the test runner without the prefix) and skip themselves
  #   anywhere else, so the UI test job counts them as skipped. The job runs the class whole
  #   (-only-testing:TegakiCalendarUITests/FixedRowsShotsUITests): the tests' names and steps are U's.
  # - The photos: <device>-portrait-<month|year>-overflow-<one-page|joined>.png in the folder (one-page: `--screenshot-span
  #   off` at its opening; joined: `--screenshot-span on` at the overview's zoom with the neighbour beside the sample, the
  #   month at `--screenshot-offset-x -0.4`, the year at `0.5`). The D1 review set these names to U's (C first wrote
  #   one|overview; docs/R1_4_4.md, the D1 review's fixes).
  # - Each photo's line starts `fixed-rows shots:` and carries ok=yes or ok=no (U's reading of the rows that did not grow);
  #   it is printed and appended to <folder>/lines/<device>.txt (the test log's lines are read when there is no such file).
  #   ok=no is a warning, never a failure (§6.5: the lead looks at the photos; on r144-alt, 1.4.3's look, ok=no is expected).
  # - The PDF: a test of PDFFixedRowsTests writes fixed-rows-pdf-month.pdf into TEGAKI_FIXED_ROWS_SHOT_OUT when it is given
  #   (as PDFMonthYearTests writes span-my-pdf-month.pdf), and nothing anywhere else; the job runs the class whole on the
  #   iPhone booted last.
  # Photos only, the lead's to look at (§6.5: the 「土」 not split, no row grown, the line into the memo in the PDF): the
  # photos' and the PDF's steps are continue-on-error (a warning), the counts and ok=no are warnings; the job fails only
  # when it cannot set up (Xcode, the table's simulators, the build). Not on the quick lanes (span-shots-my's `if:`).
  # Nothing here is frozen.
  # The run's length and the limits (§6.1: the run at most 30 min longer than 1.4.3's V, 108.72 min in its attempt 1;
  # every job 10 min or more under its limit). It `needs` compat-v1.0 as span-shots-my does, so it is queued only after
  # the six jobs without a `needs` had their runners (macOS runs 5 jobs at once), beside span-shots-my: one of the two
  # takes compat-v1.0's runner (24.6 min into V's attempt 1, 30.9 into 1.4.3's run 46249451623) and the other the next
  # free one, the UI tests' (48.3 and 35.2 in those runs). V's run ended with Build and test (108.7, attempt 1) and
  # span-shots (1.3 app) (111.4, attempt 2), and span-shots-my took 36.1 min (attempt 2; 62.3 in 46249451623), so in
  # either order both end by about the end of V's run [estimate: span-shots-my from about 48 to about 84–111 when it
  # waits]. A needs on
  # ui-tests would order them but run these photos again with every rerun of a flaky UI test. The job's time [estimate,
  # from span-shots-my in V's attempt 2: the setup and the build 1.9 min; the 13-inch iPad's boot with the banner 314 s
  # and the 6.9-inch iPhone's 210 s (4.5–12.6 min a device in 1.4.3's D1b runs); about 14 s a launch; its PDF 24 s]: 4
  # photos a device in about 4–8 launches (each with its one page's launch if U sets them so), a device about 6–10 min
  # (16 at the slowest boot), the photos' step about 11–32 min and the job about 15–39. One device's one more run adds
  # about 20–32 (10 of silence, 1 to end xcodebuild, 5–13 to boot again with the banner, 1.5–3 for xcodebuild's start,
  # its tests 2–4). The photos' step stops at 75 (11 over 64, the slowest with one more run) and the job at 95 (≥ 10
  # after a step stopped at 75 with the build before it and the PDF, the counts and the upload after it).
  # r144-alt (§6.5; never merged, no "q-" or "w-" in its name) runs this job alone: its build.yml takes the other jobs out,
  # and this job's `needs` with them (a job whose needed job is skipped is skipped too).
  # 1.5 D0 (docs/R1_5_CONTRACT.md §6.1, 0i-26): the job 95 → 120 before D1 adds its two steps for 1.5 (C's, with U's
  # tests): "Event drag UI on an iPad (1.5)" (EventDragUITests on the 13-inch iPad this job has booted already, about
  # 15–20 min) and "Event shots (1.5)" (EventShotsUITests with `--screenshot-drag`, 10 photos, about 10–15) [estimates,
  # §6.1], so that V needs no change of .github for the job's limit. 1.4.4's V took the job 33.4 min, about 60–70 with
  # them. D1's C gives the two steps their own limits and checks that 120 keeps 10 or more over them and the rest.
  # 1.5 D1 (docs/R1_5_CONTRACT.md §5.6, §6.1, §6.5; C's part, with U's tests): the two steps come after this job's own
  # steps, which stay as they were (their photos, PDF, counts, upload and summary first, so fixed-rows-shots' artifact is
  # what it was and is uploaded as early), then "Event drag UI on an iPad (1.5)", "Event shots (1.5)", the event photos'
  # counts, the uploads event-drag-ipad and event-shots, and their summary. The limits (§6.1: a step's length + 15 or more,
  # the job 10 or more over the sum), from 1.4.4's V (run 46435922519, attempt 1; this job 33.35 min: the setup 0.3, the
  # build 3.57, its photos' step 28.08 with the 13-inch iPad's first test 7.9 min into it and the 6.9-inch iPhone's 10.3
  # after the iPad's last, the PDF 1.08, the rest 0.3; blank-paper's palette UI step 15.32 with the iPad's first test 9.0
  # min into it and its tests 49–106 s each): the iPad's step about 17–29 → 45, the photos' step about 13–20 and 46 at the
  # slowest with one more run of a device → 50 (the numbers at each step). The sum: 75 + 45 + 50 for the three long steps
  # and 10 for the others (1.4.4's room for the build, the PDF, the counts and the uploads; 5 in V with the new counts,
  # uploads and summary), 180, so the job 120 → 190. The job itself is expected at about 64–83 min (33.4 + 17–29 + 13–20
  # + 1) [estimate], so it may now end after span-shots-my (§6.1: V measures it and docs/R1_5.md records it).
```

## N157 · job fixed-rows-shots · next step "Checkout" · build.yml:5814-5814 at 6ab5fd8

```text
    # 1.4 (docs/M7D_CONTRACT.md §3.1, §3.3 1, 0d-2): the image with Xcode 27 (macos-26 and macos-15 do not get it).
```

## N158 · job fixed-rows-shots · next step "Select Xcode 27.2" · build.yml:5827-5833 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.1, 0d-1): Xcode 27.2, chosen by what each candidate says it is, never by its path.
      # Every /Applications/Xcode_27.2*.app is read with `xcodebuild -version` (DEVELOPER_DIR set to it); one whose version is
      # 27.2 or 27.2.x and whose build ends in a digit is a release (a beta's build ends in a lower-case letter, as 27.3
      # beta's 27C5020n; the rolling-out image 20261119 gives that beta aliases named like a release, §3.1), and the newest
      # release is selected. None fails the job: until 1.3 this step chose Xcode 26.6 only when it was there and otherwise
      # went on with the image's default Xcode, unseen. Then `sudo xcodebuild -runFirstLaunch` (harmless when it has run).
      # The same lines in every job on xcode-27 (build.yml, ja-baseline.yml, store-shots.yml, testflight.yml, duo.yml).
```

## N159 · job fixed-rows-shots · in step "Select Xcode 27.2" · next step "Required simulators (1.4)" · build.yml:5835-5835 at 6ab5fd8

```text
        # 1.4: 5 → 10 for -runFirstLaunch.
```

## N160 · job fixed-rows-shots · next step "Required simulators (1.4)" · build.yml:5879-5889 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2, 0d-3): the simulators of the table that this job uses must be on the runner, each
      # under its exact name on its runtime (iOS 27.2; the iPad mini (A17 Pro) is on iOS 27.0 only; the iPhone Duo on the
      # Duo's iOS 27.2 runtime). One that is missing fails the job here: until 1.3 a missing device was a warning ("No
      # simulator for …; skipping") and the job stayed green, so all the 6.9-inch photos could be gone unseen. Each one's
      # UDID is an output of this step (steps.required.outputs.<id>); the table and the runtime (name and build) each one
      # resolved to go to $RUNNER_TEMP for "The simulators used are the table's" after the photos, and the UDIDs to
      # $RUNNER_TEMP/required-simulators-udids.txt, which the pickers of the later steps take first (so they boot the very
      # devices checked here). When the name is on two runtimes of that version (iOS 27.2 has two sets, the usual devices'
      # and the iPhone Duo's, §3.1), every other device is taken from the runtime with no iPhone Duo and the iPhone Duo from
      # the runtime of iPhone Duos only; a warning only when nothing tells the runtimes apart. The same lines in every job
      # that boots a simulator; only the table differs.
```

## N161 · job fixed-rows-shots · in step "Required simulators (1.4)" · next step "Install XcodeGen" · build.yml:5894-5894 at 6ab5fd8

```text
          # <id>|<exact name>|<runtime version> (docs/M7D_CONTRACT.md §3.2)
```

## N162 · job fixed-rows-shots · next step "Install XcodeGen" · build.yml:5954-5956 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.3 4, 0d-28): XcodeGen 2.46.0 from its release zip, pinned by sha256, the same in every
      # job (until 1.3 `brew install xcodegen`, whose version was the image's formula). The script fails unless
      # `xcodegen --version` then says 2.46.0; the job's later steps find it first in PATH.
```

## N163 · job fixed-rows-shots · next step "Build the app and its tests (Debug, for testing)" · build.yml:5969-5970 at 6ab5fd8

```text
      # Built for testing once, before anything boots: the products run on both devices (one platform; the generic
      # destination builds every simulator architecture), the PDF's unit test too.
```

## N164 · job fixed-rows-shots · next step "The photos of handwriting past a cell's bottom on two devices (FixedRowsShotsUITests)" · build.yml:5986-5993 at 6ab5fd8

```text
      # One device at a time by the UDID "Required simulators" found (see the job's comment), the 13-inch iPad first. A
      # device's line in env.txt ("<id>: <name> | <runtime> (<build>)", for "The simulators used are the table's"), its
      # photos, its tests' log (<id>-tests.log; -again after one more run), its app output out of the result bundles
      # (<id>-app-output.txt; NSLog's lines, `log show` cannot compose them on iOS 27) and a crash report if any. Portrait
      # only, so the photos are the app's screenshots (XCUIScreenshot) and no request of span-shots-my's turned photos is
      # answered here. The iPhone 18 Pro Max goes last and stays booted for the PDF. Photos only: a failed test is a warning
      # (continue-on-error); the counts and the lines are read by the step after the PDF. The simulator's failures and the
      # watchdog are span-shots-my's (docs/M7C.md FLAKE-1, docs/M7D.md D0b): the device's photos once more after a new boot.
```

## N165 · job fixed-rows-shots · next step "The simulators used are the table's (1.4)" · build.yml:6110-6115 at 6ab5fd8

```text
      # 1.4 (docs/M7D_CONTRACT.md §3.2): the devices this job took are the table's ("Required simulators"): each line
      # "<id>: <name> | <runtime> (<build>)" of its env.txt has the table's name, on the runtime (name and build) that
      # "Required simulators" found for it, and every device of the table has a line (none means it was not found, and its
      # photos or tests are missing). A prefix fallback that landed on another device, or another runtime taken instead of
      # the table's (a newer one, or the iPhone Duo's iOS 27.2), fails the job here. The same lines in every job that boots
      # a simulator; only ENV_TXT differs.
```

## N166 · job fixed-rows-shots · next step "The month's PDF past the last week (PDFFixedRowsTests)" · build.yml:6159-6162 at 6ab5fd8

```text
      # The month's PDF (§3.9, §6.5, question 5): PDFFixedRowsTests writes the PDF of a month whose last week's stroke runs
      # into the memo (TEGAKI_FIXED_ROWS_SHOT_OUT, `fixed-rows-pdf-month.pdf`), on the iPhone 18 Pro Max booted last; `sips`
      # makes a PNG of its page (2,400 px). The class runs whole (its tests are P's; one of them writes the file). A warning
      # when it is not there (the lead looks at it; the unit tests themselves run in Build and test).
```

## N167 · job fixed-rows-shots · next step "The counts and the lines of the photos past a cell's bottom" · build.yml:6198-6201 at 6ab5fd8

```text
      # The counts and the lines (see the job's comment): the 8 photos expected (§6.5: each device's month and year, one
      # page and joined, portrait) and the PDF, then the tests' `fixed-rows shots:` lines, one a photo with ok=yes or ok=no.
      # Warnings only (§6.5: nothing here fails the job; the lead looks at the photos): a missing or extra photo, a photo not
      # taller than wide, a missing PDF, a line count other than 8, and each ok=no.
```

## N168 · job fixed-rows-shots · next step "Upload the photos past a cell's bottom" · build.yml:6285-6285 at 6ab5fd8

```text
      # overwrite: a re-run of this job (gh run rerun --failed) replaces the photos of the attempt before.
```

## N169 · job fixed-rows-shots · next step "Summary" · build.yml:6297-6297 at 6ab5fd8

```text
      # The job's summary (GITHUB_STEP_SUMMARY): the counts and the lines. Writes what there is; never fails.
```

## N170 · job fixed-rows-shots · next step "Event drag UI on an iPad (1.5)" · build.yml:6316-6335 at 6ab5fd8

```text
      # 1.5 D1 (docs/R1_5_CONTRACT.md §5.6, §6.1, 0i-26; C's part): EventDragUITests on the table's 13-inch iPad, the iPad's lane
      # of moving an event with a finger. ui-tests runs the class on the iPhone 17 with 「指でも書く」 on; the iPad's cases
      # (「指でも書く」 off, a long press on an empty spot opening the new event's sheet at its time, an event carried into the
      # next week that peeks at the right of the joined weeks) can only be seen on an iPad (§6.1). Every simulator is shut
      # down first (the 6.9-inch iPhone of the PDF, if a step before left it booted), then the iPad is booted again (60 s for
      # its banner); it stays booted for "Event shots (1.5)". What the tests and this step share: the class runs whole
      # (-only-testing:TegakiCalendarUITests/EventDragUITests) and no environment variable is passed; the device's idiom picks
      # the setting and the cases (U's EventDragUITests, `makeRig()`). On this iPad the tests launch the app with 「指でも書く」
      # off (-allowFingerDrawing NO, -allowFingerDrawingChosen YES) and run their iPad cases, and the iPhone's own cases skip
      # themselves; on ui-tests' iPhone 17 they launch it with 「指でも書く」 on and the iPad cases skip themselves.
      # Its `event-drag UI:` lines are shown here; the log, the app's output (tools/ci/xcresult-app-output.sh),
      # the tests' screenshots, a crash report if any and result.txt ("event-drag UI (13-inch iPad): N passed, K skipped, F
      # failed (xcodebuild S)…") go to the artifact event-drag-ipad. Like blank-paper's palette UI step, and unlike the
      # photos, this step fails, and the job with it, when a test failed, when xcodebuild ended with a status other than 0, or
      # when no test of EventDragUITests passed on the iPad (all skipped, or the class missing). No second run after a new
      # boot (the UI tests' own step has none either; a simulator's failure here is a `gh run rerun --job`).
      # The limit (§6.1: the length + 15): every simulator off and the iPad's boot to its first test 8–10 min (7.9 and 9.0 in
      # 1.4.4's V, the job's comment), its cases about 10 [estimate, §6.1] of 50–110 s each (the palette UI tests' 49–106 s
      # on this iPad: a launch and a few drags each) with the iPhone's cases skipped, the attachments and the logs 1: about
      # 17–29, so 45.
```

## N171 · job fixed-rows-shots · next step "Event shots (1.5)" · build.yml:6397-6425 at 6ab5fd8

```text
      # 1.5 D1 (docs/R1_5_CONTRACT.md §6.5, §5.6, §6.1, 0i-24; C's part): the photos of moving an event with a finger, in the
      # artifact event-shots (7 days; outside J-4, ja-baseline.yml, the store's photos and fixed-rows-shots' artifact, whose 8
      # photos and PDF do not change: §6.2, §6.4). Screenshot mode with `--screenshot-drag <state>` (Support/ScreenshotMode
      # .swift, E's DragShot: the page opens in that state, since XCUITest's press cannot stop half way, 0i-24), portrait, on
      # the 13-inch iPad (ipad13, still booted after "Event drag UI on an iPad (1.5)"; booted again if it is not) and then the
      # 6.9-inch iPhone (iphone69): the week's event lifted (the floating box, the time label and the cover of its place),
      # selected (the handles and the menu 「開く」「複製」「削除」) and moved (「予定を移動しました」 with 「取り消す」) on both, the
      # iPad's draft of a long press on an empty spot and the month's menu on the iPad, 「ここに予定を作る」 and the day's event
      # lifted on the iPhone: 5 a device, 10 photos (§6.5's 10; the line "N expected" of the step after). Each device is shut
      # down after its photos. Into the artifact: the photos, photos.txt and lines.txt (the step after), env.txt (the commit,
      # Xcode, the image, the runtimes and the two devices) and each device's test log and app output.
      # What the tests and this job share (C's names, which U's EventShotsUITests follows):
      # - The tests run when TEGAKI_EVENT_SHOT_OUT (the folder) and TEGAKI_EVENT_SHOT_DEVICE (ipad13 or iphone69) are given
      #   (TEST_RUNNER_…, as for fixed-rows) and skip themselves anywhere else, so the UI test job counts them as skipped. The
      #   job runs the class whole (-only-testing:TegakiCalendarUITests/EventShotsUITests): the tests' names and steps are U's.
      # - The photos: <device>-portrait-event-<state>.png in the folder, <state> the value of `--screenshot-drag`: ipad13's
      #   lifted, selected, undo, create and month-menu; iphone69's lifted, selected, undo, create-here and day-lifted.
      # - Each photo's line starts `event shots:` and carries ok=yes, ok=no or ok=eye (U's reading: yes, the menu, the toast
      #   or the button that shows the state is there; no, one is missing; eye, the state is drawn only, ipad13's lifted and
      #   create and iphone69's lifted and day-lifted, hidden from VoiceOver, so the lead looks by eye); it is printed and
      #   appended to <folder>/lines/<device>.txt (the test log's lines are read when there is no such file). ok=no is a
      #   warning, never a failure (§6.5: the lead looks at the photos).
      # Photos only: continue-on-error, a failed test is a warning, as in the photos' step of FixedRowsShotsUITests above, whose
      # watchdog and one more run after a new boot on the simulator's failures this step keeps (docs/M7C.md FLAKE-1,
      # docs/M7D.md D0b). The limit (§6.1: the length + 15): xcodebuild's start on the booted iPad about 1 min, its 5 photos 2–4
      # (a launch and a photo each, 25–45 s as FixedRowsShotsUITests' launches in 1.4.4's V), the iPad off and the iPhone's
      # boot to its first test 8–10.5 (10.3 in V's photos' step above) and its 5 photos 2–4, the logs 0.5: about 13–20, so 35
      # at least; one more run of a device adds about 22–26 (10 of silence, 1 to end xcodebuild, 8–10 to boot again, 1 to
      # start, its photos 2–4), 46 at the slowest, so 50.
```

## N172 · job fixed-rows-shots · next step "The counts and the lines of the event photos (1.5)" · build.yml:6539-6544 at 6ab5fd8

```text
      # The counts and the lines of the event photos (see "Event shots (1.5)"; the style of the counts of the photos past a
      # cell's bottom, without a PDF): the 10 photos expected (§6.5), then the tests' `event shots:` lines, one a photo with
      # ok=yes, ok=no or ok=eye (eye: drawn only, the lead looks by eye; 4 of the 10). Warnings only (§6.5: nothing here fails
      # the job; the lead looks at the photos): a missing or extra photo, a photo not taller than wide, a line count other
      # than 10, and each ok=no. photos.txt ends with the lines "event-shots: N photos (10 expected)" and "event shots
      # lines: N with ok= (10 expected, one a photo), ok=no K, ok=eye E (drawn only: the lead looks)".
```

## N173 · job fixed-rows-shots · next step "Upload the event drag UI tests' log on the iPad (1.5)" · build.yml:6619-6619 at 6ab5fd8

```text
      # overwrite: a re-run of this job (gh run rerun --failed) replaces the files of the attempt before.
```

## N174 · job fixed-rows-shots · next step "Summary of the event steps (1.5)" · build.yml:6642-6643 at 6ab5fd8

```text
      # The event steps' summary (GITHUB_STEP_SUMMARY): the iPad's result, the counts and the lines, and how EventDragUITests'
      # second presses are read across runs (1.5, the lead's decisions of 12/4). Writes what there is; never fails.
```

## N175 · job fixed-rows-shots · next step "Diagnostics of a cancelled job (1.4 D1d)" · build.yml:6665-6670 at 6ab5fd8

```text
      # 1.4 D1d (docs/M7D.md, 実行機の打ち切り): only when this job is cancelled (by hand, by its time limit, or by the runner's
      # side with nothing but "The operation was canceled.", four times on xcode-27 on 11/20), tools/ci/cancel-diag.sh prints
      # the load, the memory, the 15 busiest processes and, from the runner's own _diag folder, only its lines about a
      # cancel, a shutdown, a lost connection, a time-out or a signal (200 at most; the folder is never uploaded or printed
      # whole, nothing is written to disk: the repository is public). Not on success or failure; never fails the job. The
      # same lines at the end of every job on xcode-27 of build.yml and duo.yml.
```

## N176 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.5.1 D0 c2

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §6.1, D0, 0k-30): the same for r151-duo* (duo.yml runs them).
```

## N177 · job build-and-test · next step "Checkout" · new in 1.5.1 D0 c2

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §6.1, 0k-4): r151-quick, r151-q-<name> and the work branches r151-w-<name> the same
      # way (QUICK and the if: of ui-tests, l10n-shots, blank-paper, span-shots-app, span-shots-my and fixed-rows-shots; by
      # their prefixes with the hyphen, never 'r151' alone, so r15-q-* and r151-q-* do not meet each other); the older names
      # stay.
```

## N178 · job build-and-test · next step "Checkout" · new in 1.5.1 D0 c2

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.7, §6.1): r151-q-m1 the same way.
```

## N179 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.5.1 D0 c2

> L51 (2026-12-10): TermsNoticeTests left the list below with its class (docs/R1_5_1_CONTRACT.md 4th edition, 0k-43); the quick lane names eight classes.

> 0k-59 (2026-12-16, after L74): InkFirstDrawingTests (the fix's own unit tests, not frozen) joined the list below as the ninth class, so the quick lane of r151-w-* runs them too (docs/R1_5_1_CONTRACT.md §5.4, §5.6, §6.1).

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.4, §6.1, 0k-4): the quick lane (r151-quick, r151-q-*, r151-w-*) also runs 1.5.1's
      # new classes, each by its whole name: EventFetchPacerTests, EventFetchLogTests and SyncTimeLogRoomsTests (role Y),
      # EventFetchWiringTests, EventReloadDuringFingerTests and SettingsSyncNoteTests (role U),
      # EventSheetCheckTests (role S) and InkTraceLimitTests (role Z). D0 names them before they are written, so the role
      # branches cut from r151 run them in their quick lane; a class not written yet is not found and not run. The line of
      # the mutation branch names the contract's §5.7 too.
```

## N180 · job compat-v1-0 · next step "Checkout" · new in 1.5.1 D0 c2

```text
    # 1.5.1 (docs/R1_5_1_CONTRACT.md §6.1) the same way: not on r151-quick, r151-q-* and r151-w-*, but on r151-q-m1.
```

## N181 · job span-shots-app · next step "Language photos (iPhone 17; r13, r13-s5c*, r14, r141, r142, r143, r144, r145, r15 and r151 only)" · new in 1.5.1 D0 c2

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §6.1): on r151 too (the step's if:, name and summary heading).
```

## N182 · job build-and-test · next step "1.4.5 tests frozen (1.5.1)" · new in 1.5.1 D0 c3

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.1, §6.1, 0k-28): the 12 test files that 1.4.5 added or rewrote (git diff
      # --name-status b12b648 9788e79 -- Tests TegakiKit: 10 unit test files, CloudKitDatabaseMapTests (rewritten),
      # EventRefreshTests, ForegroundPacerTests, LeaveSenderTests, ManualSyncTests, NetworkWatchTests,
      # ScreenLeaveOrderTests, SyncTimeLogEngineTests, SyncTimeLogTests and SyncWiringTests; their stand-ins,
      # SyncStandIns; 1 UI test, SyncTapUITests) are the bytes of 9788e79 (1.4.5's verified commit, tag r145-v-9788e79,
      # build 35; f253227 on main holds the same bytes), so 1.5.1's work on asking iOS for the events, the cloud button,
      # 「今すぐ同期」 and the sync log never passes by weakening them: a test of the table that fails is answered in the
      # code, and a test found wrong stops the work and the contract is changed (1.5.1 makes no exception, §5.1). 12 rows,
      # each made from 9788e79's blob with M7D_CONTRACT §5.5's printf line, sorted; the same bytes are in 5b15f0f and in
      # D0's tree.
```

## N183 · job build-and-test · next step "1.5 tests frozen (1.5.1)" · new in 1.5.1 D0 c3

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.1, §6.1, 0k-28): the test files that 1.5 added or rewrote and the Kit's check
      # it added (git diff --name-status b12b648 5b15f0f -- Tests gives 28 files; the 12 of TESTS_1_4_5 are left out, 16
      # stay: 12 unit tests, AllDayBandMenuTests, DemoEventBookTests, EventAccessibilityTests, EventDragControllerTests,
      # EventKitServiceMoveTests, EventMoveRulesTests, EventPressTests, EventStoreModelMoveTests, InkCanvasEventPressTests,
      # ScreenPathsEventTests, ScreenshotModeStoreMemoTests and ToastActionTests; 4 UI tests, EraserAndBelowDayUITests and
      # LanguageUITests (rewritten; LanguageUITests after L39's fix), EventDragUITests and EventShotsUITests; and
      # TegakiKit/Sources/KitChecks/EventDragChecks.swift, as TESTS_1_4_3 holds KitChecks files; KitChecks' main.swift
      # changes with every version and is not a row) are the bytes of 5b15f0f (1.5's verified commit, tag r15-v-5b15f0f,
      # build 36), so 1.5.1 never passes by weakening the events' drag, press and move tests, the event photos or the
      # language photos: a test of the table that fails is answered in the code, and a test found wrong stops the work and
      # the contract is changed (§5.1). 17 rows, each made from 5b15f0f's blob with M7D_CONTRACT §5.5's printf line,
      # sorted; TESTS_1_4_5, TESTS_1_4_4, TESTS_1_4_3, TESTS_1_4_2, TESTS_1_4_1, TESTS_1_3, TESTS_1_2_3, FIXTURES_1_3 and
      # FIXTURES_1_4_3 stay (200 rows with Compat10's FROZEN.sha256 and DATA_1_1, in 12 steps).
```

## N184 · job ui-tests · next step "UI tests on an iPhone (the year page's tap, 1.0.1)" · new in 1.5.1 D1 (C) · 使わない（L51）

> 使わない（L51）: 2026-12-10, the notice of the revised terms was taken out of 1.5.1 (docs/R1_5_1_CONTRACT.md 4th edition, 0k-43). build.yml has no `# N184`, no `-skip-testing:…TermsNoticeShotsUITests` and no `terms notice UI:` head any more; the UI count is 117 (42 skipped) again. The entry is kept so that the numbering stays.

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.5, §5.6, 0k-29): TermsNoticeUITests (role U, 3 tests) runs here with the rest of
      # the target and prints `terms notice UI:` lines, which the grep after the tests shows with the other heads. The
      # class of the notice's photos, TermsNoticeShotsUITests (role C; l10n-shots' step "Terms notice shots (1.5.1)" runs
      # it), is left out with -skip-testing: it would skip itself here, but a skipped test is still counted ("Executed N
      # tests, with M tests skipped"), and §5.6 declares 120 (42 skipped) = 1.5's 117 (42 skipped) + U's 3.
```

## N185 · job l10n-shots · next step "Terms notice shots (1.5.1)" · new in 1.5.1 D1 (C) · 使わない（L51）

> 使わない（L51）: 2026-12-10, the notice of the revised terms was taken out of 1.5.1 (docs/R1_5_1_CONTRACT.md 4th edition, 0k-43). build.yml has no `# N185` and neither the step "Terms notice shots (1.5.1)" nor "Upload the terms notice shots (1.5.1)"; tools/ci/terms-notice-shots.sh is deleted; no notice photos. The entry is kept so that the numbering stays.

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §5.5, §5.6, §6.4, 0k-29): the 40 photos of the notice of the revised terms for the
      # lead's eyes (the row's text not cut (L49), the sheet's words and the date on the right of 設定 › 情報's row not cut;
      # de, fr and pt-BR the widest), outside J-4 and outside shots/l10n (whose 80 photos the step "The words the app did not
      # find" counts): the ten languages of the job's photos × the 13-inch iPad's month page with the row (simctl), the
      # iPhone 17's month page with the row, its sheet (「内容を見る」 tapped) and 設定 › 情報 with the row (XCUI,
      # TermsNoticeShotsUITests on build/L10nUITestData), every launch with --screenshot-mode, --screenshot-notice and
      # -termsNotice20270215Seen NO. The job's pseudo language (pseudo/, English with every text doubled) is not among
      # them: it would make 44 and change V's declaration (§5.6), so the widths seen are de's, fr's and pt-BR's. The step
      # is tools/ci/terms-notice-shots.sh (its head says how); its line is "terms notice shots: <n> photos (40 expected)"
      # and it fails when n is not 40 or the XCUI test failed (continue-on-error, as the job's other photo steps: the job
      # stays green). After "Upload the shots", so the 80 are kept whatever this step does; the photos are the artifact
      # terms-notice-shots.
      # About 20-25 min: the XCUI test launches the app 20 times (two per language) at 34-46 s a launch, as
      # LanguageUITests' 14 launches of its photos took (473 s in D0's run, 648 s in V3's), 11-15 min; the 13-inch
      # iPad's boot, install, first launch's 60 s and ten photos 4-5; the iPhone's boot, 30 s and xcodebuild's start
      # 2-4. 60 at most, as "Localized XCUI shots", because the script takes the iPhone's photos once more after a new
      # boot when a simulator's failure (its list; §8.1's among them) or the watchdog stopped the first run. Counted as
      # N94 counts that step: the iPad 5-8 (its boot 1-5), the iPhone's boot and the 30 s wait 1.5, xcodebuild about 16
      # with a stall at its end, the watchdog's 5 of silence and 1 to end xcodebuild, the shutdown, the boot again (5 on
      # a slow image) and the 30 s wait about 6, the second run 16 and the count 0.5: about 51-54. At 30 (C's first
      # commit) a first run that failed late left no time for the second, and the runner would have stopped the step
      # before its line and its summary.
```

## N186 · job l10n-shots · next step "Checkout" · new in 1.5.1 D1 (C) · 使わない（L51）

> 使わない（L51）: 2026-12-10, the notice of the revised terms was taken out of 1.5.1 (docs/R1_5_1_CONTRACT.md 4th edition, 0k-43). build.yml has no `# N186`; the job's timeout-minutes is 155 again (1.5's value; the sum of the steps' caps without the notice step, as N94 counts it). The entry is kept so that the numbering stays.

```text
    # 1.5.1 (docs/R1_5_1_CONTRACT.md §6.4, 0k-29; D1, C): the job 155 -> 215, so its cap stays the sum of its steps' caps
    # at worst, as N94 counts it: the build and XcodeGen about 3, the UI tests' build 15, the shots 70, the XCUI step 60,
    # the words' count and the upload about 1, and the step "Terms notice shots (1.5.1)" 60 (N185): 209, 6 to spare.
    # Under 155 a slow runner whose photo steps ran near their caps would have the job cancelled (red) inside that step,
    # which is continue-on-error so that it never turns the job red. The job took 61.62 min in 1.5's V3; with the step
    # about 80-90.
```

## N187 · job ui-tests · next step "UI tests on an iPhone (the year page's tap, 1.0.1)" · new in 1.5.1 (the D1 fix run's third attempt)

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §8.1, 0k-41): -retry-tests-on-failure -test-iterations 2 runs a failed test once
      # more at once. Checked on Xcode 27.2 (27B52) with a small macOS package (not the simulator's UI tests) before the
      # first CI run: a test that fails and then passes ends xcodebuild with "** TEST EXECUTE SUCCEEDED **" and status 0;
      # failing both runs gives "** TEST EXECUTE FAILED **" and 65; failing and then throwing XCTSkip also gives 0 (so N188
      # names that case too). When the run is red for another reason, xcodebuild's "Failing tests:" list also names the tests
      # that passed or skipped on the retry: read N188's list, not that one. Each run opens with "Test Case '-[...]'
      # started (Iteration n of 2)."; the result lines have no suffix; the first run's "failed" and "error:" lines stay;
      # "Executed N tests" counts both runs. Why: the D1 fix run 48343112833 lost the job three times to three different
      # tests (EventDragUITests:2024 and EraserAndBelowDayUITests:791 "Failed to get matching snapshot: Timed out",
      # EventDragUITests:892 a drag that came after a stall of about 115 s of the "ink-canvas" query, "(retry 1)" and
      # "(retry 2)" 31 s apart). The study of 26 UI job logs (docs/R1_5_1.md, the D1 fix run's section) found these XCUI
      # query stalls on 1.5's unchanged code too (r151's D0, 55a6eb9), clustered by date, not by code: about one episode a
      # run, soon after an app launch, which a single query cannot outlast (two retries, about 90 s). About one test case
      # in a hundred failed, and the job was red on its first attempt in 10 of 13 runs of the 1.4.5 and 1.5 days and in
      # 3 of 3 of 1.5.1's. The retry relaunches the app (each test's own launch), after the stall. A real failure fails
      # both runs and the job stays red. The tests are counted by name for §5.6 (120, 42 skipped).
```

## N188 · job ui-tests · next step "UI tests that passed only on the retry (1.5.1)" · new in 1.5.1 (the D1 fix run's third attempt)

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §8.1, 0k-41): tools/ci/retried-tests.sh reads ui-tests.log by test name: the
      # "Test Case '-[...]' passed|failed|skipped (" lines, the "started" lines and the "<file>:<line>: error: -[...] : <text>"
      # lines. It names each test whose last run passed after a failure, each test skipped on the retry after a failure
      # (not a pass, §8.1), and each test whose "started" and result lines do not pair up (only when the log has "started"
      # lines), each test that started and left no result line (a crash restarts the runner and is not retried; counted as
      # failed), and each retried EventDragUITests or EventShotsUITests test whose failed run is a value and not one of
      # 1.5's five runner strings ("not a pass" by 0i-27), with the error lines of the failed run (file, line and text,
      # cut at 300 characters and 6 lines a test: compare the shapes in the artifact's ui-tests.log): a
      # "::warning::" line each, the line "retried tests: UI tests (iPhone): <n> tests by name, <s> skipped, <r> passed only
      # on the retry, <k> skipped on the retry after a failure, <f> failed" and the list in the step summary. It only
      # reports (exit 0, continue-on-error). The lead writes the names and lines in docs/R1_5_1.md. Two known effects of a
      # retry on the steps after it, both warnings or notes only: tools/shots/xcui_ink.py keys a retried test's photos of
      # the failed run with the plain name and those of the retry with "#2" (shown as having no reference line), and the
      # step "EventDragUITests' second presses" can list a retried test's "attempt 2" lines twice.
      # 0k-42: when the app crashed, XCTest writes the error line with "<unknown>:0" in place of "<file>:<line>"
      # ("<unknown>:0: error: -[...] : <bundle id> crashed"); the script takes that line too, so a crashed run's line is listed.
```

## N189 · job blank-paper · next step "Palette UI tests on the 13-inch iPad (1.4.1, 1.4.2)" · new in 1.5.1 (the D1 fix run's third attempt)

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md §8.1, 0k-41): the same one retry (N187) for PaletteMoveUITests and ColorPanelPadUITests,
      # and the same list (N188) right after xcodebuild on palette-ui-log.txt, with the label "Palette UI tests (13-inch
      # iPad)"; §5.6's 6 (1 skipped) is read from its "tests by name" line. In the D1 fix run's third attempt
      # PaletteMoveUITests.testTheGripMovesTheBarToEveryEdge:95 missed a finger's stroke ("ink 2 -> 2"); the same test
      # failed on 1.5's code in runs 47005343720 (e1bfc07) and 47452998732 (4543f51, "the canvas never settled"). The
      # step's own check, that each of the five tests has a "passed" line, is unchanged: a test that passed on the retry
      # has one; one skipped on the retry after a failure has none, so the step fails there, as it should.
```

## N190 · job build-and-test · next step "Sync engine tests, what their log holds when they did not pass (1.5.1)" · new in 1.5.1 (0k-51, L53)

```text
      # 1.5.1 (docs/R1_5_1_CONTRACT.md 0k-51; docs/R1_5_1.md L53): the step above writes all of xcodebuild's output to
      # $RUNNER_TEMP/sync-repeat.log and prints its tail only when xcodebuild exits, and nothing uploads the file. In V1 (run
      # 48500259686) the step hit its limit, the runner stopped it, and nothing told a hang from slowness or named a test.
      # This step runs only when that step did not pass (outcome failure: a value failure or its limit; cancelled: a job or
      # run cancel while it ran; always() lets it run then), never on the fast path or when the step was skipped. It only
      # prints (continue-on-error, 3 minutes): the time and the outcome; the file's size, lines and last write; its last
      # 120 lines (400 characters each); the counts of passed, failed and started test cases; xcodebuild's first timed line;
      # the first "Test Suite ... started at" line (the time of the first test case) and the first test case; the last test
      # case that started with no passed, failed or skipped line ("open: ...", or "none (...)"); and the lockdown, "failed
      # to bless" and "timed out after 120" lines (the last 20). A missing file is one line. No GNU timeout (not on macOS).
      # The runner's shell is bash -e, so every command that can fail is guarded (|| true, || echo), and LC_ALL=C keeps cut
      # and awk from stopping on a broken UTF-8 byte (an xcodebuild killed mid-write; the review's S1 in L53). Read (L53): an
      # open test case names the test for §8.1's rules; none, or a stop between test cases, is a runner-side stall with no
      # test named (rerun --failed, attempt 3 at most; two in a row in one run: stop and read).
      # Tried before the push under /bin/bash -e, in the C and en_US.UTF-8 locales, on fake logs made from job 148823673962's
      # lines (run 48450056105): stopped in a test, finished, missing, before the first test, empty, NUL bytes, a broken UTF-8
      # byte in the middle, a cut last character, and good Japanese; each ended 0 and printed every part (a missing file: its
      # one line). Without LC_ALL=C, the two broken ones ended 1 right after the tail in the UTF-8 locale.
```

## N191 · job span-shots-app · four places: above the job's timeout-minutes; in step "Shots on four devices (SpanShotsUITests)" above its timeout-minutes, after `span_photo_setup` and before the device's photo count · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4 (0k-52, L56, L57)

```text
      # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52; docs/R1_5_1.md L56, L57): the palette photos' handwriting is
      # checked on each device right after its photos, and one short photo is taken again inside this step
      # (tools/ci/ink-photos.sh, sourced; its head says how). Why: in V3's attempt 1 (run 48689199149) the 13-inch iPad's
      # ipad13-portrait-month-top showed none of its three strokes (5,009 strongly differing pixels against 1.5's V3)
      # while the probe's lines said pk=3;ink=3: the strokes were in the canvas and not drawn yet when the photo was taken
      # (the first launch after the simulator's boot). [Corrected after L74 (contract 0k-59): "not drawn yet" was a guess.
      # Measured on 2026-12-14, this shape (strokes all there, whole PencilKit tiles empty) is ink that is never drawn,
      # not late, and V3's photo was very likely the same app fault (not shown for that photo itself): `attach` set the
      # drawing before the canvas had its size and first zoom. 0k-59 fixes the order in the app; the retake below stays a
      # check and does not show the ink is only late.]
      # With span-shots-my's short photo (N195) it needed three counted
      # reruns, one more than V3's declaration allowed, so V3 was not V with no real failure (L56); L57 took this design.
      # XCUITest photos cannot be taken again after their test, so the check runs in the device loop, before the device is
      # shut down. `inkp_setup palette 120`, after span_photo_setup: the step's start (its time, a few seconds after the
      # step really starts; the 10-minute margin below covers that), the retake budget (600 s for the whole step, every
      # device) and the background builds of tools/shots/ink_check.swift and tools/shots/shift_pair.swift into
      # $RUNNER_TEMP/inkp/bin-palette (the first check waits 300 s at most; without ink_check this step checks and retakes
      # nothing, as before, with one warning; without shift_pair no retake is used). `inkp_palette`, after the device's
      # dark photos and before its photo count: palette/<id>-*.png checked against tools/shots/ink_ref_xcui_151.tsv
      # (N193), one line each in palette/ink-retake/ink-steps.txt, and the late photos of N192 beside them. Exactly one
      # short photo on the device: that photo's launch alone once more, one xcodebuild of testPalettePhotos with
      # TEST_RUNNER_TEGAKI_PALETTE_ONLY=<name> (testDarkPalettePhotos for a -dark- photo, dark again for it and light by a
      # trap, which on a cancel also stops that xcodebuild, its hard limit and the watchdog; the appearance read back
      # after it), its own result bundle (build/span-app-<id>-ink-light|dark.xcresult) and log, the photo watcher, the
      # step's watchdog and a hard limit of 300 s (TERM, KILL 30 s later). The retake takes the photo's place only when
      # all hold: xcodebuild ended 0 and was not stopped; the photo is there with take 1's size; its "palette shot:" line
      # is take 1's byte for byte; shift_pair finds no strong pixel outside ink_check's box of the short tiles widened by
      # 48 px (the iPads without the rows 20-47); the retake is complete, or short by fewer pixels (a warning, "stayed
      # short"). ink_check's and shift_pair's exit statuses are read through files, not pipes (right without pipefail
      # too). Take 1 then moves to palette/ink-retake/<name>.first-png; a retake photo not used stays as
      # palette/ink-retake/<id>/<name>.retake-png; the retake's lines, log and app output are in palette/ink-retake/<id>/
      # and palette/ink-retake/; one line per short photo in palette/ink-retake/ink-retakes.txt. No such name ends in .png
      # directly in palette/, so no count, gate, check or upload count reads it, and palette/lines-<id>.txt and
      # <id>-app-output.txt do not change (the 33 photos, the 33 lines and gate 3 read as before). Not taken again (a
      # warning each, take 1 stays): two or more short photos on the device (stop form C of the V4 declaration), three or
      # more in the step at take 1 or as retake photos not used, the photo's own unused retake included (stop form B: this
      # step of this job run alone; the whole run's B, over both jobs and every attempt, is the reader's sum of the
      # Summaries' "Stop form B" lines, N194, N197), a photo whose line is missing, not once, or ok=no, a device that
      # already had one more xcodebuild (-again or the margins' re-take: one more on a device at most), a photo ink_check
      # cannot read, and when the budget or the step's time (its start + the retake's hard limit > 120 - 10 min) would be
      # passed. The stop forms A-F are warnings that name the declaration's form; ipad11 has no palette photo. Stop form D
      # also comes from a retake stopped before it wrote the photo's line (hard limit, watchdog): "the retake has no line
      # for it" with xcodebuild's status; the status, hard-limit and watchdog lines tell it from a data or screen
      # difference. A "palette only:" line in the photos' own lines (the variable leaked into a real take), a named test
      # failure in the retake's log and a move that cannot be done or undone are errors and fail the step (FAILED=1, as
      # span_margins_retake's errors; take 1 not put back changes the photo count: stop form F too). It never fails the
      # job for a short photo, retaken or not (as tools/shots/ink_retake.sh and xcui_ink.py): the photos' pass or fail
      # stays the lead's strong-pixel reading (docs/R1_5_1.md). The job 155 -> 165 and the step 110 -> 120: in V3's
      # attempt 1 the job took 125.65 min (81%) and the step 95.05 (86%) on a slow runner (the second longest span-shots
      # job of 21 runs); 95.05 + the budget 10 + the late photos about 1 + 1 = about 107, and the step's own guard stops
      # retakes 10 min before 120; after the step 1.5's runs spent at most 31.4 (the language photos with it) and the
      # steps before it about 8: 120 + 31.4 + 8 = about 159. Only the ceilings change: a step or a job that reaches its
      # limit is still a counted failure.
```

## N192 · job span-shots-app · in step "Shots on four devices (SpanShotsUITests)", in `run_shots` above its xcodebuild · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4 (0k-52, L56, L57)

```text
              # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52): TEST_RUNNER_TEGAKI_PALETTE_LATE=4 for the device's own run and
              # its -again: PaletteShotsUITests' portrait photos with no scrolledToo, no panel and no move take one more photo
              # 4 s later in the same launch, after the photo and its line (palette/late/<name>.late-png and
              # palette/late/lines-<id>.txt, "palette late: device=… name=… photo=… wait=4"), so the photo, its line and the
              # next launch do not change. inkp_palette (N191) checks them: take 1 short and its late photo complete says the
              # handwriting came late in the same launch (recorded); both short is stop form E of the V4 declaration (read by
              # eye whether the strokes are there). A retake that tells late from never was not possible before: the retake is
              # a new launch (tools/shots/ink_retake.sh: "Whether such tiles come late or never is not known"). After
              # -again, a late photo older than the run once more's log (<id>-tests.log, made new when it began) is the
              # first run's (span_again_set_aside does not move late/) and is not read (a "late-first" line). About 14
              # photos × 4.5 s, about 1 min a run. Only run_shots passes it: not the dark run and not N191's retakes. Never
              # counted, never uploaded as a PNG, never fails anything.
              # [After L75 (4), for V5: take 1 and its late photo both short (stop form E) is what L75 (4) calls a
              # lasting miss; V5 reads it by L75 (4) (a residual case R-n, read first; N205), and V5's declaration says
              # how the stop forms A-F read together with it.]
```

## N193 · job span-shots-app · in step "The span shots' handwriting (a warning only, 1.4 D1d)" · next step "Upload the span shots of the app" · new in 1.5.1 V4 (0k-52, L56, L57)

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52): the palette photos' handwriting too, after the photo step's own
          # retakes (N191): tools/shots/xcui_ink.py check --ref tools/shots/ink_ref_xcui_151.tsv --prefix palette-shots/
          # --folder shots/span-app/palette --out shots/span-app/palette/ink-xcui.tsv (the 33 photos directly in that folder;
          # .first-png, .retake-png and late/ are not read), the line "XCUITest handwriting, palette-shots: 33 photos, …". It
          # runs when shots/span-app or shots/span-app/palette has a photo, so the palette is checked when span-app has none,
          # and span-app's check (tools/shots/ink_ref_xcui.tsv, unchanged) follows as before. tools/shots/ink_ref_xcui_151.tsv:
          # 80 lines (palette-shots/ 33, span-shots-my/ 47) made with `xcui_ink.py ref` from 1.5's V3 photos (run 47526969816,
          # image 20261123.0387.2), its head naming the run, the image and the commands. A warning only (continue-on-error,
          # exit 0): never fails the job; the photos' pass or fail stays the lead's strong-pixel reading.
```

## N194 · job span-shots-app · in step "Summary" · next step "Diagnostics of a cancelled job (1.4 D1d)" · new in 1.5.1 V4 (0k-52)

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52): tools/ci/ink-photos.sh sourced (functions only), and after the
          # palette photos' count `inkp_summary shots/span-app/palette palette`: "Handwriting retakes (palette): N (complete,
          # stayed short, not taken, not used); stop forms: …; photos checked at take 1: …, short …; retake photos short
          # and not used: …", the line "Stop form B (3 or more short over the whole run): this job run's step has …" with
          # those two numbers (the step's own stop-B line counts that step alone; the whole run's B is the reader's sum of
          # both jobs' Summaries of every attempt), every line of palette/ink-retake/ink-retakes.txt and the stop,
          # xcodebuild, failure, retake-short, late-first and short late photo lines of ink-steps.txt (no ink-steps.txt:
          # one line that says so). Writes what there is; never fails.
```

## N195 · job span-shots-my · two places in step "The joined months' photos on four devices (SpanMonthYearShotsUITests)": after `span_photo_setup` and after the device's lines are shown · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4 (0k-52, L56, L57)

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52; docs/R1_5_1.md L56, L57): the joined months' handwriting is checked
          # on each device right after its photos, and one short photo is taken again inside this step (tools/ci/ink-photos.sh;
          # `inkp_setup my 140` after span_photo_setup, `inkp_my` after the device's lines are shown and before its app
          # output and paper areas). Why: in V3's attempt 1 (run 48689199149) ipad13-portrait-month-overview's yellow marker
          # stopped at x 400 px, on the edge of one 512-lu PencilKit tile (2,142 strongly differing pixels against 1.5's V3),
          # while its lines said pk=15;ink=15; with N191's photo it took V3 past its counted reruns (L56). The photo's test
          # alone (SpanMonthYearShotsUITests is frozen, so the name gives the test: the month's bands, fit, old version,
          # guides or dots, the year's bands, fit, old version or guides), its own result bundle
          # (build/span-my-<id>-ink.xcresult) and log, the photo watcher, the step's watchdog and a hard limit of twice
          # 60 s + that test's first run on the device (its "passed (N seconds)" line; 240 s when there is none). The same
          # conditions as N191's, the lines compared being the name's "span-my shots:", "span cap:" and "span-my paper:"
          # lines without " attempt=<n>" and ";trace=" to the line's end (times that differ in every run). Not for the
          # shift pair's two photos (ipad11-portrait-month-shift-before|after: one taken again alone would split the pair),
          # a name with no known test, a device that ran -again or whose last xcodebuild did not end 0, lines that are
          # missing, not once, or say ok=no or same=no, and the same budget (600 s), step guard (inkp_setup's time + hard
          # limit > 140 - 10 min) and stop forms B and C (B counted in this step alone, short retake photos not used
          # included: testMonthBands' other photos and the photo's own unused retake; the whole run's B is the reader's).
          # The retake's lines and app output stay in shots/span-my/ink-retake/ and never go into lines/<id>.txt or
          # paper-area-<id>.txt (the step after the PDF counts the 22 paper lines and gate 3 from those), take 1 as
          # ink-retake/<name>.first-png, unused retake photos (testMonthBands takes three on the 13-inch iPad) as
          # ink-retake/<id>/<name>.retake-png. A named failure in the retake's log is a warning and FAILED=1 (this step is
          # continue-on-error, so the job stays green: the lead counts it, and the Summary shows it, N197). A photo that stays
          # short never fails anything. The limits do not change: V3's step took 61.72 of 140 min, the job 67.33 of 160; one
          # retake of the 13-inch iPad's testMonthBands is about 210 s.
```

## N196 · job span-shots-my · next step "The joined months' handwriting (a warning only, 1.5.1)" · new in 1.5.1 V4 (0k-52, L56, L57)

```text
      # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52): the joined months' handwriting as span-shots-app's "The span shots'
      # handwriting" checks its photos, after the photo step's own retakes (N195): tools/shots/xcui_ink.py check --ref
      # tools/shots/ink_ref_xcui_151.tsv --prefix span-shots-my/ --folder shots/span-my --out shots/span-my/ink-xcui.tsv
      # (the 46 photos and the PDF's PNG directly in that folder: 47; ink-retake/ is not read), the line "XCUITest
      # handwriting, span-shots-my: 47 photos, …". ink_check is built here, as in that step (a warning and no check when
      # it does not compile). After the PDF's PNG and the counts and gates, before the upload, so ink-xcui.tsv is in the
      # artifact. A warning only (continue-on-error, 6 minutes, exit 0): never fails the job; the photos' pass or fail
      # stays the lead's strong-pixel reading.
```

## N197 · job span-shots-my · in step "Summary" · next step "Diagnostics of a cancelled job (1.4 D1d)" · new in 1.5.1 V4 (0k-52)

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52): tools/ci/ink-photos.sh sourced (functions only), and after the
          # paper areas' line `inkp_summary shots/span-my span-my`, as in span-shots-app's Summary (N194, its "Stop form
          # B" line too: the reader adds the two jobs' numbers of every attempt for the whole run). The retakes'
          # xcodebuild status and named failures are always among its lines: the photo step is continue-on-error, so the
          # job's colour does not show them. Writes what there is; never fails.
```

## N198 · job ui-tests · in step "UI tests that passed only on the retry (1.5.1)" · next step "EventDragUITests' second presses (1.5 D1'')" · new in 1.5.1 V4 (0k-52 C2, L56, L57)

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52 C2; docs/R1_5_1.md L56, L57): before tools/ci/retried-tests.sh,
          # tools/ci/picker-wait.py reads ui-tests.log and prints, for each run (iteration) of
          # ColorPanelUITests.testThePanelOnTheBottomBar, from XCTest's own "t = N.NNs" times: the seconds from the tap on
          # 「その他の色…」 to the start of the 10 s window, from the tap to the system's colour picker seen (or "not seen by"
          # the last poll before the photo), and the margin left (the window ends at tap + start + 10 s). Why: in V3's attempt
          # 1 (run 48689199149) the test failed at :118 ("4: the system's colour picker"): the window starts after the panel's
          # close check and ends 11-15 s after the tap, and in 33 runs the picker came 3.8-19.5 s after the tap (median 8.0);
          # six runs past 12.4 s passed only because their window started late. The line is read for every V4 :118 (the
          # declaration reads :118 strictly: one more in any attempt is a real failure) and for C1's trial (N199). Read only:
          # `|| true`, and retried-tests.sh stays the last command, so the step ends with its status as before
          # (continue-on-error, 3 minutes).
```

## N199 · job ui-tests · in step "UI tests on an iPhone (the year page's tap, 1.0.1)", after the 60 s wait · next step "UI tests that passed only on the retry (1.5.1)" · new in 1.5.1 V4 (0k-52 C1, L56, L57) · 使わない（V4 の試し）

> 使わない（V4 の試し）: 2026-12-11, the trial r151-alt-ink1 (run 48765792811) did not show all four conditions (condition (1) did not hold: the warm-up printed 'launched' (pid 7141) but ColorPickerUIService was not in launchctl list before the tests; (2)-(4) held: iteration 1 passed, seen 11.1 s after the tap (under 12.4 s), no other failure), so C1 is taken out of V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52: "1 つでも欠けたら V4 から外す（C2 は残す）"; docs/R1_5_1.md, the V4 declaration's C1 line). build.yml has no `# N199`, no `colour picker warm-up:` lines and no `launchctl list` check any more: the step "UI tests on an iPhone (the year page's tap, 1.0.1)" is again as at 5fa6c7d. N198 (C2) stays. The entry is kept so that the numbering stays.

```text
          # 1.5.1 V4 (docs/R1_5_1_CONTRACT.md §8.1, 0k-52 C1; docs/R1_5_1.md L56, L57): after the 60 s, the system's colour
          # picker service (com.apple.UIKit.ColorPickerUIService, a hidden app of the iOS 27.2 image) is launched once:
          # `xcrun simctl launch` in the background, killed when it has not ended after 15 s (no GNU timeout on macOS), its
          # output in $RUNNER_TEMP/picker-warm-up.txt; the line "colour picker warm-up: launched | not launched (<the first
          # 200 bytes of that output>)" ("launched" when the launch ended 0), and, right before xcodebuild, whether
          # ColorPickerUIService is in the simulator's `launchctl list`. Every command that can fail is guarded (the step
          # runs `set -euo pipefail`). Why: in V3's attempt 1 (run 48689199149) ColorPanelUITests.testThePanelOnTheBottomBar
          # failed at :118 ("4: the system's colour picker"; N198): the picker's process came after the test's 10 s window,
          # and one already started may come sooner. It changes the frozen test's surroundings only, not the app and not the
          # test, and :118 is read as strictly as before (one more :118 in any V4 attempt is a real failure, with N198's
          # seconds and these lines in the record). Whether the hidden app starts and stays up is not known. Kept for V4
          # only when the trial r151-alt-ink1 shows all four: "launched" and the process in the list before xcodebuild, the
          # test passing on its first run, N198's line with the picker seen in less than 12.4 s, and no other new named
          # failure in the trial's UI job; else the lead takes these lines out (N198 stays) and the V4 declaration says
          # which. About 15 s more for the step (90 minutes; 69.65 in V3).
```

## N200 · job span-shots-app · four places in step "Shots on four devices (SpanShotsUITests)": after `STARTED` before the device's boot, in `run_shots` above N192, before the boot of the run once more, and after the run once more · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4' (0k-53, L58-L60) · 使わない（試し 2 で ×、L62）

> 使わない（試し 2 で ×、L62）: 2026-12-12, the trial 2 r151-alt-ink1 07ce0d8 (run 48841004900; the iPhone only; three jobs with the guard and one control without it) did not show the guard to be enough (its expectations TQ4 and TQ6 were not met): guard-3 waited 226.7 s and ended quiet at T0+870.8 s, and then testBands failed at SpanShotsUITests.swift:191 in band 7 ("iphone-landscape-day-boundary: the canvas never settled"; launched at T0+17.48 min, as a burst of poster extensions began); guard-2's band 1 still had a first query of 12.4 s (16.3 s from idle) after its guard ended quiet; the control failed at :494 ("Timed out while evaluating UI query") in band 2. A wait anchored to the boot cannot cover a burst whose time floats, so the guard is not used, and N201 turns the bursts off instead (docs/R1_5_1_CONTRACT.md §8.1 and §11, 0k-53 and 0k-54; docs/R1_5_1.md, L62 and L63). build.yml has no `# N200`, no `BOOTED_AT`, no `TEST_RUNNER_TEGAKI_PALETTE_QUIET` and no `palette quiet:` grep any more, and Tests/TegakiCalendarUITests/PaletteShotsUITests.swift is again as at 069fc39 (sha256 0415529f…): the step is as at 069fc39 apart from N201's two places. The entry is kept so that the numbering stays.

```text
            # 1.5.1 V4' (docs/R1_5_1_CONTRACT.md §8.1, 0k-53; docs/R1_5_1.md L58-L60): the iPhone's quiet guard before its
            # bands. BOOTED_AT is the time right before the device's `simctl boot` (STARTED's) and again right before the
            # boot of the run once more, when the device is shut down and booted again (WEDGED or the watchdog), so it is
            # always the boot of the run that uses it. run_shots passes TEST_RUNNER_TEGAKI_PALETTE_QUIET="<BOOTED_AT +
            # 870>,300,30" for the iPhone's own run and its -again (empty for the iPads; not the dark run, not N191's
            # retakes, which build their own variables). In the iPhone's last launch (iphone-portrait-week-pen-slots), after
            # its photo and its line and before the app is closed, PaletteShotsUITests reads the canvas as SpanShotsUITests'
            # settled() reads it (exists, value, frame), every 0.5 s, each read timed, until the floor (boot + 870 s, 14.5
            # min) has passed and every read of the last 30 s took less than 5 s, or 300 s after it began (the reads, the
            # cap and the 30 s on the uptime clock, the floor on the wall clock); then testBands begins. No new launch (a
            # launch inside the stall can fail "Timed out while launching", one of SIMULATOR's strings), no photo, no
            # XCTFail, no new test; the 7 photos, their lines and the late photos do not change. A read that errors, not
            # only one that is slow, is still testPalettePhotos' failure (WEDGED's strings: the run once more, with no
            # retake after it; any other: a named failure of PaletteShotsUITests), and a read that never returns is stopped
            # by the 600 s watchdog, not by the cap; band 1's reads met the same before, but the guard reads for minutes
            # near the stall's end. One line, printed only (not in palette/lines-iphone.txt): "palette quiet: device=iphone
            # floor=T0+870.0s start=T0+…s end=T0+…s waited=…s reads=… slow=… max=…s median=…s ended=quiet|cap|passed" (T0 =
            # BOOTED_AT; passed: the floor had passed when it began and its first 30 s had no slow read; a value that is not
            # three finite numbers with floor > 870, cap > 0 and quiet >= 0: "palette quiet: off device=… value=…" and no
            # wait; no line when pen-slots' canvas never came, reason=no-canvas). After the run (and the run once more, if
            # any) this step prints it (grep -H: "iphone-tests.log:", and "iphone-tests-first.log:" after a run once more),
            # so it is read without the artifacts. Why: in the trial r151-alt-ink1 (run 48765792811) span-shots failed twice
            # in a row, attempts 1 and 2, with SpanShotsUITests.swift:191 "iphone-portrait-week-boundary: the canvas never
            # settled" (the frozen test and the app unchanged; a1 had one query unanswered for 31 s, a2 three of 16.7-27.3
            # s). The simulator's accessibility stalls 10-13.5 min after each boot: in 14 of 15 device runs (the iPad mini,
            # the iPad Air 11-inch and the iPhone; runs before V4 too) the first query of 14.5 s or more came between
            # T0+10.08 and T0+12.79 min, and the last one of a2 ended at about T0+13.5. Since 1.5.1's runs the iPhone's band
            # 1 starts at T0+10.75..14.57 min (the boot -> runner time grew from 4.2-5.4 to 7.8-9.9 min): V3 passed narrowly
            # (band 1 50.6 s), the trial's a1 and a2 failed. The floor is the cluster's tail + 0.2 min. The 5 s: the
            # iPhone's reads of the canvas in 13 runs' tests logs (exists to the next query) took median 1.11 s, p90 2.73 s
            # and p95 4.41 s outside T0+9..14.5 min (302 reads) and median 1.91 s and p90 5.50 s inside (131); 5 s or more:
            # 3.3 % outside, 2.9 % after T0+14.5, 13.7 % inside. 5 s is half the stall's 10 s, and settled() passes with two
            # agreeing reads in its 30 s. The first choice, 2.5 s (about p90 outside), counted 15 % of the reads after the
            # floor slow, so a 30 s window was seldom clean: the guard's rule run on the measured reads ended at the cap in
            # 31-81 % (5 s: 0-7 %) and moved band 1 to T0+15.8..18.2 (median), toward the milder stalls at T0+17..21. A cap
            # is time only (the floor has passed by then); the logged reads were mostly within 40 s of a launch, the guard's
            # may differ. The cost: the iPhone's run waits about (14.5 min - its start) + 0-1 min (it ends at the first read
            # after the floor, or 30 s after the last slow read), median 0.5-4.3 min from 1.5.1's band-1 starts, at most 300
            # s + the read in progress; the run once more waits again. The step (120 min; V3 95.05) and the iPhone's retakes
            # (N191: none when the step's time so far + 300 s > 110 min) have that much less room. A guard that begins more
            # than 300 s before the floor (a runner as fast as 1.5's, band 1 at T0+5.9..7.3) ends at the cap before the
            # floor (end < T0+870 s in its line), and band 1 may then start inside the stall. The iPad Air 11-inch has no
            # guard (L60 (3)): its bands start at T0+6.9..13.5 with no palette before them, a guard there would cost up to
            # 7.6 min in a step whose retakes stop at 110 min, and its :191 (one in about 9 of 1.5.1's runs, 0ca244e's band
            # 3) is older than V4 and accepted. :191 is read as strictly as before (docs/R1_5_1_CONTRACT.md §8.1: the same
            # form twice in a row is a real failure).
```

## N201 · job span-shots-app · two places in step "Shots on four devices (SpanShotsUITests)": right after the device's `bootstatus`, and right after the `bootstatus` of the boot before the run once more · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4'' (0k-54, L62, L63)

> Changed in part by N204 (1.5.1 V5, 0k-57): the order of the calls (`bootout` first), the limits, the places, `launchctl print` (gone) and the form of the line are N204's now. What is stopped, and why, still holds.

```text
            # 1.5.1 V4'' (docs/R1_5_1_CONTRACT.md §8.1, 0k-54; docs/R1_5_1.md L62, L63): right after each device's boot, and
            # again right after the boot before the run once more (when WEDGED or the watchdog shut the device down), the
            # simulator's chronod and PosterBoard are turned off inside it. tools/ci/sim-quiet.sh, in the simulator's
            # user/foreground launchd domain (the one they live in; for system/ launchctl only warns): `launchctl disable`
            # and `launchctl bootout` for com.apple.chronod and com.apple.PosterBoard, then `launchctl print` (113: no such
            # service). It runs as its own process (bash, not sourced), stops each call after 60 s, starts no call after 150
            # s in all and always exits 0, so it never stops the step; it costs 15-60 s per boot (17-31 s locally), 1-3 min
            # for the four devices (at most about 3.5 min for one boot). One line per boot: "sim quiet: <id> chronod=off|on
            # PosterBoard=off|on (disable rc a/b, bootout rc c/d, print rc e/f, print tries g/h)" (<id>-again after the
            # reboot; off: the last print's rc is not 0, and only 113 means the service is gone, another rc such as 149 means
            # simctl got no answer; 113 also comes for a label that was never in the domain, so "off" is read with the
            # bootout's rc: 0/0 on a first boot, non-zero (3/3 locally) after the reboot; a print that gives 0 after the
            # bootout is made again every 2 s for up to 40 s, g and h are the prints made: chronod's print gives 0 until
            # launchd kills it at its SIGTERM timeout, 13.6-22.3 s after the start locally, which leaves one chronod-*.ips
            # crash report on the host each time, an effect of the bootout and not a fault; a call stopped after 60 s gives
            # rc 124, the calls after it and any call after 150 s are not made and give "-", and the line says on). The
            # disable stays when the same device boots again, so after the reboot its bootout gives a non-zero rc and its
            # print 113. The iPhone stays booted for the next steps with both off (the neighbour ink's PDF and, on r151, the
            # language photos). Why: after each boot iOS 27.2 (24B8117) runs two one-time bursts inside the simulator,
            # chronod's widget extensions and PosterBoard's poster extensions. In the trial 2 (r151-alt-ink1 07ce0d8, run
            # 48841004900; the iPhone only, 4 jobs) a widget burst (chronod, WidgetRenderer and 18-25 widget extensions of
            # 150-390 MB) came at T0+10.9..15.9 min and a poster burst (up to 11 poster extensions at once, about 350 MB
            # each, 3.8 GB) once per boot at a floating time, T0+6.45..17.45 min. XCUI's queries stalled as they began (the
            # stalls and the bursts' onsets coincide; the host's own 5 s sampler paused up to 93 s too; a stall of the whole
            # VM is one reading of that, not shown): the control (V4 as declared) failed at SpanShotsUITests.swift:494 "Timed
            # out while evaluating UI query" in band 2, and N200's guard (not used) waited until T0+14.5 min and still met
            # the poster burst in band 7 (:191). A wait cannot cover a burst whose time floats. On a Mac with the same
            # runtime (Stage 0, a throw-away iPhone 17, not the runner): a first boot brought 20-24 poster extensions (2.1
            # GB) at +1 min and 21 widget extensions at +3 and +11 min (5.1 GB of extensions in all); a second boot of the
            # same device brought the poster burst again, larger (38-45, 7.0 GB), so a warm-up boot does not help; with
            # chronod off no widget extension came; killing the poster extensions from the host every second never converged
            # (993 kills in 12 min: PosterBoard started about one a second, the device at 70-130 % CPU); with chronod and
            # PosterBoard both disabled and booted out, 12 min had no chronod, no PosterBoard, no widget extension and no new
            # poster extension, the device at 1 % CPU (median); Settings launched twice, `simctl io screenshot` worked, and
            # the home screen showed its wallpaper and icons (its widgets as empty boxes). Only this step: the frozen bands
            # failed from the stalls in this step (SpanShotsUITests :191, :224, :494: the trial 1 twice, the trial 2's
            # guard-3 and control, 0ca244e's iPad Air 11-inch), and the trial 3 measures it here (the iPhone and the iPad Air
            # 11-inch). Other steps that boot simulators also had failures from runner stalls (the UI tests' EventDragUITests
            # :892, a late touch after a 115 s stall, 0k-42; V1's fixed rows iPad EventDragUITests :365, a late tap after a
            # stall, 0k-50; and a 31 s stall in span-shots-my in the trial 1, a watch); they were the same kind of stall, not
            # yet tied to the bursts then, and each was handled by its own fix (green in V3's attempt 1 and in the trial 1).
            # Nor is V3's UI tests' ColorPanelUITests :118 / :149 or SpanUITests :90 shown to be free of a stall. Turning the
            # services off there is untested (several of those steps take `simctl io screenshot` photos read with strong 0),
            # so it is not done there. Not shown before V4: stalls with neither burst (in the trial 2 guard-1's 15.7 s query
            # at T0+12.93 and the control's first 22.7 s had neither family in the top 12 of the sampler, and the host's
            # crash reporting came with the stalls); the other steps that boot simulators (UI tests, span-shots-my, fixed
            # rows, J-4, l10n, blank paper) stay exposed to the bursts, the UI tests' V3 strict watch included
            # (ColorPanelUITests :118 / :149, SpanUITests :90: one hit of the same form is a real failure); extensions
            # started before the bootout outlive it, and one poster extension starts without PosterBoard (1 locally; on a
            # throw-away iPad mini 12 poster extensions were alive at bootstatus and 1 after the bootout); the iPad mini (iOS
            # 27.0 in the table) and the iPad Pro 13-inch with the services off (locally an iPad mini on iOS 27.2 gave the
            # same domain and effect); the gates step and the four devices in order; the 1-3 min on the 110-min retake
            # cutoff; the language photos on r151 on the quieted iPhone. The landscape photos are `simctl io screenshot`s of
            # the whole screen, so what SpringBoard draws over the app is in them (the trial 3 reads the photos with strong
            # 0).
```

## N202 · job span-shots-app · two places in step "Shots on four devices (SpanShotsUITests)": right after each `# N201` (the device's boot, and the boot before the run once more) · next step "The simulators used are the table's (1.4)" · new in 1.5.1 V4''' (0k-55, L65, L66)

> Changed in part by N204 (1.5.1 V5, 0k-57): the limits (read from the clock), the places and the form of the line are N204's now. The settle, and why, still holds.

```text
            # 1.5.1 V4''' (docs/R1_5_1_CONTRACT.md §8.1, 0k-55; docs/R1_5_1.md L65, L66): tools/ci/sim-quiet.sh (N201) now
            # waits, after its prints, until the device's chronod, PosterBoard and widget extensions are gone (the
            # settle). Every 2 s it reads the host's `ps` (stopped after 20 s) for the device's process tree (every
            # descendant of the launchd_sim whose command line holds the udid) and counts them; poster extensions are
            # counted, not waited for. It ends at the first sample with the tree found and the three at 0, after 90 s
            # (SETTLE), or 240 s from its start (TOTAL); it kills nothing, and it never settles after a call it stopped
            # (the simulator is taken as not answering). Its one line ends with "settled <n> s: chronod <c> PosterBoard <p>
            # widget <w> poster <x>, samples <s> (no tree <t>)", "not settled after <n> s: …" or "settle skipped: <why>". It
            # still always exits 0 and is called the same way (`bash`, `|| true`). Why: in the trial 3 (r151-alt-ink1
            # 6a4403d, run 48899791947) the two quieted iPhones' 23 and 26 widget extensions were still alive 13-54 s after
            # the "sim quiet:" line (gone by 24-59 s), at 0-2 % CPU, before the runner started (its Q2 x): launchd had killed
            # chronod at its SIGTERM timeout 8.6-14.5 s before the line, and the extensions ended only about when the host
            # wrote chronod's crash report (25 and 56 s after the line; locally 21 s after the kill); on the iPad Air
            # 11-inch, where chronod left no report, they ended with chronod. Waiting reaches the state the trial reached by
            # itself, only before the line; a host kill of the extensions, or of chronod before its timeout, would be a path
            # not seen on CI (not taken). The trial's other readings (recorded, not used to adopt Q: L65): the three quieted
            # arms had no stall of 15 s or more in the measured window (longest 6.09, 6.63, 5.03 s), the control (no Q) had
            # 3 (50.0, 50.8 and 80.1 s in band 2, during a poster burst) and failed at SpanShotsUITests.swift:477; the one
            # photo change of the quieted arms was the Dynamic Island (N203). Checked locally: 18 logic cases with a fake
            # xcrun and ps (each one line, the step goes on) and a throw-away iPhone 17 (settled 1 s and 0 s). The cost: 0-90
            # s a boot, expected 0-60 s on a first boot (about 59 and 24 s on the trial's two iPhones, 0 on the iPad Air
            # 11-inch) and about 0 after a reboot (the disable holds, no extension starts); one run is at most about 262 s
            # (TOTAL + 2 + 20), was 210. The step (120 min) and the iPhone's retakes (N191: none when the step's time so far
            # + 300 s > 110 min) have that much less room. Not shown: a ReportCrash on the runner slower than 90 s after
            # the prints ("not settled after 90 s", the extensions still there); the settle on CI (first in the trial 4).
```

## N203 · jobs build-and-test, l10n-shots, span-shots-app, span-shots-my · build-and-test: step "Screenshots (iPhone, 6.9-inch iPhone, iPad mini, 11-inch iPad; portrait, 4 pages each)" after `ink_build` (the same lines in ja-baseline.yml), and the new step "Upload the island photos of the iPhones (1.5.1)" after "Upload screenshots"; l10n-shots: step "Shots (13-inch iPad and iPhone 17)" after `ink_build`, and step "The words the app did not find" above `PHOTOS`; span-shots-app: step "Shots on four devices (SpanShotsUITests)" after `inkp_setup`, before `run_shots ""` and before the device's photo count; span-shots-my: step "The joined months' photos on four devices (SpanMonthYearShotsUITests)" after `inkp_setup`, before `run_photos ""` and before the device's photo count · new in 1.5.1 V4''' (0k-56, L65, L66)

```text
          # 1.5.1 V4''' (docs/R1_5_1_CONTRACT.md §8.1, 0k-56; docs/R1_5_1.md L65, L66): an iPhone photo that these steps
          # take with `simctl io screenshot` and that has the Dynamic Island in it is taken once more after 3 s.
          # tools/ci/island.sh (sourced; its head says how) builds tools/ci/island_check.swift once a job into
          # $RUNNER_TEMP in the background (island_setup), turns the check on for an iPhone only (island_device <id>:
          # ids iphone*, so the iPhone 17 and the iPhone 18 Pro Max; never an iPad) and ends each checked device with
          # "island count: <id> <n>" (island_count). The sites: tools/ci/span-photos.sh's watch_photos (the turned
          # photos of span-shots-app, span-shots-my and the palette's retake: its second photo is taken by its own
          # guarded simctl, under the same 75 s limit from the request, so a photo that does not come, a size that
          # cannot be read or a turn that fails is answered "failed" as for its first photo; no second photo when 13 s
          # or less of the 75 are left), J-4's and l10n's `shoot` right after their own simctl photo (island_shot; a
          # second photo that is not written leaves the first, with "::warning::screenshot failed (…)"), and
          # tools/shots/ink_retake.sh's takes 2 and 3 (island_shot, when the step sourced island.sh). The photo taken
          # again is kept, island or not: no comparison and no gate changes, and an island that stays fails as before.
          # The first photo is kept as <name>.island-first.png in the step's island folder with one line per such photo,
          # in the log and in <id>.txt of that folder: "island: <id> <photo>: first=island retake=<island|clear|failed>
          # after 3 s" (retake=failed: the second photo was not written or island_check could not read it, or, in
          # watch_photos, 13 s or less of the 75 were left and none was taken, which the photo's answer says; a photo
          # island_check cannot read: "island: <id> <photo>: not checked (island_check ended with <status>)", not
          # counted). The island folder is island/ of the step's photo folder for span-shots-app, span-shots-my and
          # l10n-shots (in their artifacts; their counts read the top folder, and l10n's PHOTOS leaves island/ out), and
          # shots-island/ for J-4, outside shots/: J-4's `screenshots` and ja-baseline's photos are compared with
          # tools/l10n/compare_shots.swift, which walks the subfolders and fails on a photo on one side only, so J-4's
          # island photos go to their own artifacts (screenshots-island here, ja-baseline-island-<sha> in
          # ja-baseline.yml). Readers of these artifacts (V, the language comparisons) leave island/ and every
          # *.island-first.png out of their comparisons and counts (l10n's listing at the end of "Shots", `find "$OUT"
          # -name '*.png'`, shows them; island/<id>.txt is there even when it is empty). With the checker not built, or
          # not an iPhone, every photo is taken exactly as before. iPads are not checked. tools/ci/island_check.swift:
          # the photo is 1206x2622 (iPhone 17) or 1320x2868 (the 6.9-inch iPhone), either way up; the island's box, 42
          # px from the top edge (portrait) or from the left or right edge (landscape), 110 px deep and 376 px long on
          # the iPhone 17 (284 px on the 6.9-inch), has at least 36,000 black pixels (27,000 on the 6.9-inch, about the
          # same share of its box) and at most 20 % of a 6-px ring around it black; exit 0 no island, 3 the island, 1 or
          # 2 not read. Why: SpringBoard draws its island over the app, and a simctl capture leaves it out unless
          # SpringBoard is late at that moment; then the photo has a black pill, 38,540 px on the iPhone 17 (the same
          # pixels on the runner and locally) and 28,420 px on the 6.9-inch iPhone (measured on a throw-away iPhone 18
          # Pro Max with its SpringBoard stopped; the runner's photo below has 28,416). The trial 3 (r151-alt-ink1
          # 6a4403d, run 48899791947) stopped on one: the palette iphone-landscape-week-hand-left of a quieted iPhone
          # (strong 39,447, box y 414-1205 x 0-152; all 506 other copies of that photo lack it), the lead's stop L65.
          # Seen with nothing else changed, without Q: 1.5 V3's span-app iphone-landscape-week-boundary (12/5), 1.5.1
          # V1's l10n pt-BR iphone-portrait-week (12/10) and at least 7 more in the kept artifacts (l10n es, fr and
          # zh-Hans iphone-portrait-week, a J-4 read-only photo, a Duo photo, a span-app margin), and on the 6.9-inch
          # iPhone 1.5's span-shots-my iphone69-landscape-month-fit (docs/R1_5.md: its strong 29,143 px; found to be the
          # island in the review of 12/12), several at a device's first launch in a language or its first landscape
          # launch (the trial's: its slowest launch, 21.4 s). Locally (throw-away iPhone 17s on iOS 27.2 24B8117) the
          # island came at an app's launch or end and at an appearance switch (for less than 1.5 s), whenever
          # SpringBoard was stopped (SIGSTOP; gone 0.3-0.5 s after SIGCONT) and when two simctl captures ran at once;
          # never in an XCUIScreen capture. So the cause is a capture artifact of simctl, not the app and not Q (L66
          # (1)); 3 s is twice the longest local transition. The checker: yes on the 3 known iPhone 17 island photos and
          # on 6 of the 6.9-inch iPhone (5 local ones taken with its SpringBoard stopped, and the runner's one), no on
          # 431 iPhone photos of V3's artifacts (285 + 35 iPhone 17, 91 + 20 iPhone 18 Pro Max) and on 1,639 kept
          # 6.9-inch photos; it first had the iPhone 17's box for the 6.9-inch too and read no 6.9-inch island (fixed
          # after the review). The watcher on throw-away iPhone 17s, its SpringBoard stopped (SIGSTOP) around a request:
          # 3.5 s, 1 first photo of 4 with the island, taken again clear; 10 s, both with it, the second kept
          # (retake=island); the step went on. Again after the review of 12/12, the amended tools on a throw-away iPhone
          # 17 and a throw-away iPhone 18 Pro Max, one at a time, the watcher as span-shots-app and span-shots-my run
          # it: SpringBoard stopped for 2.5 s (the request 0.8 s in) or 3.5 s gave the island in 11 of 12 first photos
          # (6 of 6 and 5 of 6), each taken again clear; 10 s, both photos with it on both devices (retake=island,
          # kept); J-4's shoot on the Pro Max (set -euo pipefail): 2 short stops island then clear, 1 long island then
          # island; "island count: iphone 7", "iphone69 6" and "iphone69 3"; every step went on. The checker before that
          # fix read those 9 Pro Max first photos "no". The cost: 3 s and one photo per island (none otherwise; the
          # check itself is well under a second), the swiftc in the background (an iPhone waits for it at most 300 s;
          # every iPhone here comes after a boot). Not shown: what makes SpringBoard late on the runner, and whether
          # sim-quiet changes how often (rate ratio 0.23-260, L66); the retake on the 6.9-inch iPhone on the runner (its
          # box is measured on 6 photos; the trial 4 has no 6.9-inch device); island_check has no time limit of its own
          # (a photo takes well under a second; a hang would hold up the watcher, whose test then waits its 90 s, or the
          # step); the photos XCTest takes itself (XCUIScreen; the frozen tests' photos) and the simctl photos of
          # store-shots.yml and duo.yml, not checked; a SpringBoard late for more than about 4 s keeps the island in the
          # photo taken again; the QUICK path takes no photo (the trial 4 first runs this on CI).
```

## N204 · jobs ui-tests, l10n-shots, blank-paper, span-shots-my, fixed-rows-shots · eleven new lines `bash tools/ci/sim-quiet.sh … || true    # N204`, each right after a device's `bootstatus`: ui-tests in the step that runs the UI tests; l10n-shots in "Shots (13-inch iPad and iPhone 17)" and twice in "Localized XCUI shots (iPhone 17, 1.4.2)" (the boot, and the boot before its retake); blank-paper in "Shots on four devices" and in its palette and memo steps; span-shots-my and fixed-rows-shots in `boot_device`; fixed-rows-shots also in "Event drag UI on an iPad (1.5)" and in the event shots' `boot_device` (a new boot only) · and span-shots-app's two calls (N201, N202) with a third argument · new in 1.5.1 V5 (0k-57, L72, L73)

```text
          # 1.5.1 V5 (docs/R1_5_1_CONTRACT.md §8.1, 0k-57; docs/R1_5_1.md L72, L73): tools/ci/sim-quiet.sh (N201, N202)
          # is written again with limits read from the clock, and it runs at every simulator boot that XCUI tests use,
          # not only span-shots-app's.
          # Why: V4 (run 49171932272, 23b4902) was not accepted (L72). (1) In attempt 2 the l10n job's XCUI step, whose
          # boot was not quieted, failed once at LanguageUITests.swift:545 "Timed out while evaluating UI query" (322 s)
          # and passed after a new boot. In V3 and V4 queries of 14.5 s or more came on boots without the script in
          # ui-tests, span-shots-my, blank-paper and l10n, all between T0+6 and T0+22 min. (2) On two of
          # span-shots-app's four devices the script did not finish: it counted its limits in 0.2 s sleeps, and a sleep
          # took 0.8 s or more on the loaded host. One "60 s" call (`disable` of chronod, which does nothing for the
          # present boot) ran about 235 s on the iPad mini and used up the 150 s for all calls, so nothing was stopped
          # there; on the iPhone PosterBoard and 16 poster extensions stayed.
          # What changed in the script: every limit is a difference of $SECONDS (one launchctl call 300 s, 120 s of
          # settling after the last call, the third argument in all, 600 s without it, one `ps` 20 s; a run ends at its
          # total + 20 s at the latest); chronod and PosterBoard side by side; `bootout` first (it stops the burst now),
          # then `disable` (it holds at the next boot); a stopped call cancels nothing; no `launchctl print` (the host's
          # `ps` shows whether the service is gone). As before it runs as its own process, always exits 0, kills nothing
          # but its own calls and prints one line: "sim quiet: <id> chronod=<off|on|?> PosterBoard=<off|on|?> (bootout
          # rc a/b, disable rc c/d, call s e+f/g+h, <settled|not settled> after <n> s: chronod <c> PosterBoard <p>
          # widget <w> poster <x>, samples <s> (no tree <t>))". a, c and e+f are chronod's, b, d and g+h PosterBoard's
          # (the bootout's and the disable's seconds); rc 124 a call that was stopped, "-" one not made; n counts from
          # the script's start.
          # Names and totals in the order of the steps: ui-tests iphone (600); l10n ipad13 and iphone (420), iphone-xcui
          # and iphone-xcui-again (240); blank-paper iphone69, ipad13, ipadmini, ipad11 (600), ipad13-palette (240), two
          # <id>-memo (240); span-shots-app its four devices (420) and <id>-again (240); span-shots-my its four devices
          # (600); fixed-rows its two devices (600), ipad13-drag (240), <id>-event (240, only when the device was not
          # booted). 240 is for boots after the first, where the disable holds, and 420 where the step is tight. A run
          # without a retake has 23 lines: ui-tests 1, l10n 3, blank-paper 7, span-shots-app 4, span-shots-my 4,
          # fixed-rows 4.
          # Reading: a record, not a gate. Quieted means off/off, `settled`, and bootout rc 0/0 on a device's first boot
          # or 3/3 on a later one (no such service: the disable held). A disable with rc 124 leaves this boot quiet and
          # the next one not. A bootout with rc 36 (still in progress) is printed as `on` even when the last sample counts
          # 0: read the counts then (not seen so far). Not quieted, as before: build-and-test and ja-baseline.yml (no
          # XCUI, the same lines in both), duo.yml, store-shots.yml. The app, its data and EventKit's daemon are not
          # touched; no test looks at widgets, the wallpaper or notifications.
          # Checked: with a fake xcrun and ps, 1 s for 20 s, 8 cases (normal, about 50 s a call as on V4's iPhone, a
          # first call of about 235 s as on its iPad mini, the same for both services, nothing answers, a reboot, a `ps`
          # that hangs, the total reached between bootout and disable): one line each, exit 0, the step goes on, no file
          # left. On new simulators of this Mac's iOS 27.2 runtime, deleted afterwards: an iPhone 17, an iPad mini (A17
          # Pro), an iPhone 18 Pro Max, and an iPhone 17 beside 16 busy loops (a host load of 60-200): off/off, bootout
          # 0/0, disable 0/0, settled after 12, 24, 15 and 20 s, and no chronod or PosterBoard 60 s later; after a
          # reboot bootout 3/3, settled after 8-14 s. `simctl ui` and `status_bar override` worked afterwards. With the
          # two calls held about 110 s apart neither service came back in between (every sample 0), so `bootout` stays
          # first. Measured again after the review on a new iPhone 17 (116 s) and a new iPad mini (A17 Pro) (122 s): 66
          # samples, all 0, and both still gone after the disable and a reboot.
          # Cost: 15-79 s a first boot in the trials with N202's script (a later boot a few seconds); the total + 20 s
          # at worst (N206 has the steps' sums). Not shown: the script on a loaded runner (the case that broke N202's
          # cannot be made there); the iPad mini on iOS 27.0 and the iPhone 18 Pro Max quieted on CI (first in the trial
          # 6, r151-alt-ink1); stalls that have another cause than the two bursts.
```

## N205 · jobs l10n-shots and blank-paper · l10n-shots: step "Shots (13-inch iPad and iPhone 17)", `INK_KEEP` before ink_retake.sh is sourced and `WAIT` in `shoot`; blank-paper: no line of build.yml, only Tests/TegakiCalendarUITests/BlankPaperShotsUITests.swift · new in 1.5.1 V5 (0k-58, L72, L73)

```text
          # 1.5.1 V5 (docs/R1_5_1_CONTRACT.md §8.1, 0k-58; docs/R1_5_1.md L72, L73): two photos without (part of) the
          # sample handwriting. V4's attempt 1 (run 49171932272) lacked all ink in blank-paper's
          # iphone69-portrait-expanded-tall-year and the red memo dot in l10n's en/ipad13-portrait-sheet-holidays.
          # Neither step looked at the ink. Of the photo sets kept since 1.4.4 the tall year was short in 2 of 64
          # (both 1.5.1's), the holidays sheet in 6 of 46 (en 4, de 2); 3 of those 6 had not reached the holidays list
          # 9 s after the launch.
          # Late or never (measured on 2026-12-14 on this Mac's throw-away simulators, iOS 27.2, V4's app code): the
          # holidays sheet's dot is late (1 launch of 9 short at 4 s, complete at 9 s). The tall year's ink is not late:
          # 156 of 505 launches on an iPhone 18 Pro Max were short, none became complete by waiting, and all 16 that were
          # followed for 60 s or more stayed short. Whole PencilKit tiles stay empty (one of the shapes, 3,643 px, is V4's
          # iphone69 miss), while the probe says pk=31 ink=31. On the 13-inch iPad plain week, month and day pages did the
          # same (5, 2 and 2 of 9 launches each, still short at 31 s). A pinch, another page and back, another view and
          # back, or folding the toolbar brought the ink back; waiting, the home screen and a new stroke did not. Cause, by
          # experiment in a scratch copy: the app's `attach` sets the drawing before the canvas has its size and zoom
          # (InkCanvasView.swift, so since its first version); with the drawing set on the main queue's next turn after the
          # first zoom 0 of 70 were short, against 26 of 70 in turn with it. That is the app's side: this change does not
          # touch it, and the lead decides about it before the trial 6 or V5 is pushed. Not measured: a real device, iOS
          # 27.0. The local rates swing widely and say nothing about CI's.
          # [After L74 (2026-12-14 17:06 JST): the lead decided to fix the app inside 1.5.1 before any trial, V or
          # TestFlight; trial 6 and V5 as built (1e7bdd2, 036e346) are not pushed. The fix is contract 0k-59: one
          # main-actor turn after the first zoom the drawing goes on again, the empty drawing first, in one synchronous
          # step. Compared on 2026-12-16 (40 launches per shape and arm, photos at 6 and 31 s): as it was 34 of 80 short,
          # fixed 1 of 80, the first drawing only after the zoom (L74 next 1's own form, arm A) 4 of 80, the same drawing
          # again 30 of 80. No arm reached 0; the fix was chosen as the lowest count (A against it: p = 0.36 on the tall
          # year, not a real difference at this size). A 1,622 px miss of the bottom tile was seen in every arm (as it was
          # 3, A 4, fixed 1, B 3 of 40). Whether the tall-year photo counts at 1 s again, and whether that residual shape
          # stops a run, are still the lead's decisions (L74, next 4).]
          # [After L75 (2026-12-16 21:48 JST): the fix (0k-59, 529523f) goes into 1.5.1, and it is not complete: misses
          # with an unknown cause remain after it (arm C 1 of 40, the 1,622 px tile of the tall year; one launch of the
          # iPad month, 592 px; one first stroke not visible, 1 of 8). The data stays (pk = ink), and a pinch or a page
          # change brings the ink back as before. The residual goes to a later version as its own item. The tall-year
          # photo still counts at 30 s (L75 (5)): with the fix the redraw comes up to about 0.6 s after attach, so 1 s
          # would count late ink as missing; the photos at 1 s and 5 s stay records, and this is not a new loosening.
          # V5's reading of a miss is L75 (4), below the reading of L73.]
          # The tall year (BlankPaperShotsUITests, not frozen): the photo that counts is taken 30 s after the canvas has
          # settled, not 1 s. On the way photos at 1 s (the old moment) and 5 s go to shots/blank/early/<name>.at-1s-png
          # and .at-5s-png; the names do not end in .png, so no count, upload count or comparison reads them. After the
          # photo the probe is read again: "blank UI: <name> photo <s> s after the canvas settled, early photos at <a>,
          # <b> s; pk=<n> ink=<n> settled, pk=<n> ink=<n> after the photo" (the seconds are when the capture had
          # returned; pk the strokes PencilKit holds, ink the page's; 31 and 31 expected, one a row of January). The
          # other 39 photos, the 43 in all and their other `blank UI:` lines do not change. The wait does not cure a miss;
          # with the early photos it tells ink that is late from ink that never comes (the test as it stands, run once on
          # this Mac, caught one: 1,622 px short at 1.2, 5.2 and 30.2 s). No retake: ink that is missing after 30 s is not
          # repaired by CI.
          # The holidays sheet (en and de, 13-inch iPad): `shoot` waits 15 s instead of 9 s for *-sheet-holidays.png
          # (J-4 takes the same screen at 14-17 s: 0 of 25 short). INK_KEEP: when a photo of this step is short,
          # ink_retake.sh keeps take 1 as shots/l10n/ink-retake/<folder>/<name>.first-png and photographs the same
          # launch once more 10 s later as .late-png, then takes it again as before. It tells late from not drawn;
          # nothing in the job reads the two. J-4 and ja-baseline.yml do not set INK_KEEP, so nothing changes there.
          # The reference lines (tools/shots/ink_ref.tsv; its notes say how): 15 lines of the two iPads lost stale
          # toolbar tiles, which had made complete photos short and had used up the 13-inch iPad's three retakes before
          # the sheets; 8 sheets have a line now (settings, holidays and paywall in en and de; settings and paywall in
          # pseudo: the memo's dot, 192 px). 58 of the l10n photos have a line, 45 of J-4's.
          # Reading (decided in L73 before the run; the declaration in docs/R1_5_1.md has it): a short l10n sheet stays
          # a counted fail, as in V4, also when the step's own retake is complete, and en's holidays sheet, one of V4's two
          # short names, is a stop to be read first (T2); a tall year short at 30 s is a stop, read at once, with no rerun
          # of the job; pk or ink other than 31, `?` (not read) too, is a failure of a value; a tall year short
          # at 5 s and complete at 30 s passes and is reported as a finding about the app, because a user could see the
          # page without its ink for that long. A retake inside a step (J-4, l10n, palette, span-shots-my) starts the app
          # again, so it can hide ink that never comes: every one is written into V5's record as a case of it.
          # [After L75 (4) and (7), for V5; it replaces L74's "after the fix a lasting miss is a stop", which assumed a
          # complete fix: late ink (short in an early photo, complete in the counted photo) is a record, not a case. A
          # lasting miss (short in the counted photo and in the late photo) is a residual case R-n and is read first.
          # ONE residual case in the whole V5 is accepted only if the step's own retake of that photo is complete; it is
          # written as "explained by L75 (3)". A second case anywhere in V5, or a retake that is short too, is a stop:
          # V5 not accepted. `?` (not read) stays a failure of a value and a stop. en's holidays sheet, T2 against L31,
          # is the 0k-58 default: stop and read first; take 1 in the L31 form (Settings' root, the picker not reached)
          # is a counted fail under V4's L31 text (one counted rerun; a second L31 is explained); a sheet that is shown
          # with only the ink or the red dot missing stays a stop, and (4) applies to its ink. V5's declaration writes
          # these in its own words and numbers.]
          # Checked: `shoot` and ink_retake.sh as they stand in this tree with fakes (complete at 15 s and at 9 s, short
          # then complete with a complete and with a short late photo, short three times, no INK_KEEP: 6 cases as
          # designed); ink_check with the new lines on the kept photos (the notes in ink_ref.tsv); the test file
          # type-checked against the iOS simulator SDK, built and run once on this Mac (iPhone 18 Pro Max, iOS 27.2). Not
          # shown: how often CI's runners meet the app's miss (2 of 64 tall-year photos so far). Cost: about 30 s a
          # device, 12 s for the two sheets.
```

## N206 · jobs l10n-shots, blank-paper, span-shots-app · above each job's `timeout-minutes` and above that of its photo step ("Shots (13-inch iPad and iPhone 17)", "Shots on four devices", "Shots on four devices (SpanShotsUITests)") · new in 1.5.1 V5 (0k-57, L73)

```text
    # 1.5.1 V5 (docs/R1_5_1_CONTRACT.md §8.1, 0k-57; docs/R1_5_1.md L73): limits raised for N204's calls and N205's
    # waits, so that a slow runner whose calls also reach their totals does not cut a step (a cut step loses its photos,
    # a counted fail). The slowest step times seen, read from 11 runs, plus the new waits plus every call at its total +
    # 20 s: blank-paper's photos 94.0 + 2 + 41 = 137 min (limit 120 -> 150, job 200 -> 240: 140 + 56 = 196); l10n's
    # photos 53.7 + 15 = 69 (70 -> 90, job 155 -> 175); span-shots-app's photos 97.2 + 29 = 126 (120 -> 140, job 165 ->
    # 185). `inkp_setup palette 120` is now `inkp_setup palette 140`: its argument is the step's limit (N191), so a
    # palette photo can be taken again until 130 min less the retake's hard limit, not 110 (a loosening that L73 does not
    # name: contract 0k-58 (5)). Within their limits at the
    # same sum, unchanged: UI 86 of 90, palette UI 25 of 35, memo 36 of 40, span-shots-my 123 of 140, fixed-rows 56 of
    # 75, event drag 23 of 45, event shots 34 of 50.
    # [L75 (6): `inkp_setup palette 140` is taken. It is a stall guard matched to the raised step limit, not a quality
    # check; V5's declaration names it as loosening (5).]
```

## N207 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §6.1, §6.4, D0): the same for r16-duo* (duo.yml runs them; 1.6 dispatches duo.yml on
      # r16's commit instead of pushing a branch).
```

## N208 · job build-and-test · next step "Checkout" · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §6.1): r16-quick, r16-q-<name> and the work branches r16-w-<name> (D0's r16-w-d0,
      # D1's role branches and r16-w-all) the same way (QUICK and the if: of ui-tests, l10n-shots, blank-paper,
      # span-shots-app, span-shots-my and fixed-rows-shots; by their prefixes with the hyphen, never 'r16' alone, so
      # r160 and r16-alt-<name> run all 8 jobs, and r15-*, r151-* and r16-* do not meet each other); the older names stay.
      # The mutation branches r16-q-m1-<group>(<n>) of §5.7 (2) are quick-lane branches too (MUTATIONS is r16-q-m1 alone).
```

## N209 · job build-and-test · next step "Checkout" · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §5.7, §6.1): r16-q-m1 the same way (exactly that name; r16-q-m1-<group> is not a
      # mutation branch: it runs the quick lane's classes only).
```

## N210 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §5.4, §6.1): the quick lane (r16-quick, r16-q-*, r16-w-*) also runs 1.6's new
      # classes, each by its whole name: EventRepeatRuleTests, EventRepeatClassifyTests, EventRepeatApplyTests and
      # EventRepeatSplitTests (role Y), EventRepeatAskTests, EventRepeatFormTests and EventRepeatWiringTests (role S),
      # EventRepeatLogTests (role Z) and EventRepeatShotsTests (role U). D0 names them before they are written, so the
      # role branches cut from r16 run them in their quick lane; a class not written yet is not found and not run (D0's
      # quick lane finds the same classes as 1.5.1's). The line of the mutation branch names the contract's §5.7 too.
```

## N211 · job compat-v1-0 · next step "Checkout" · new in 1.6 D0 c2

```text
    # 1.6 (docs/R1_6_CONTRACT.md §6.1) the same way: not on r16-quick, r16-q-* (r16-q-m1-<group> included) and r16-w-*,
    # but on r16-q-m1.
```

## N212 · job span-shots-app · next step "Language photos (iPhone 17; r13, r13-s5c*, r14, r141, r142, r143, r144, r145, r15, r151 and r16 only)" · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §6.1): on r16 too (the step's if:, name and summary heading), so that D0's, D1's
      # and V's full runs take language 60.
```

## N213 · job build-and-test · next step "1.5.1 tests frozen (1.6)" · new in 1.6 D0 c3

```text
      # 1.6 (docs/R1_6_CONTRACT.md §5.1, §6.1, 0m-20): the 9 unit test files that 1.5.1 added (git diff --name-status
      # 5b15f0f 6e5cc15 -- Tests gives 9 added files and 3 modified UI tests; the 9: EventFetchLogTests,
      # EventFetchPacerTests, EventFetchWiringTests, EventReloadDuringFingerTests, EventSheetCheckTests,
      # InkFirstDrawingTests, InkTraceLimitTests, SettingsSyncNoteTests and SyncTimeLogRoomsTests) are the bytes of
      # 6e5cc15 (1.5.1 as released, build 37; its Tests are those of 28130cf, 1.5.1's verified commit, tag
      # r151-v-28130cf), so 1.6's repeating events never pass by weakening the event fetch, the sheet's read-again, the
      # write log or the first drawing of the ink: a test of the table that fails is answered in the code, and a test
      # found wrong stops the work and the contract is changed first (§5.1). 9 rows, each made from 6e5cc15's blob
      # with M7D_CONTRACT §5.5's printf line, sorted; the older tables stay (209 rows with Compat10's FROZEN.sha256
      # and DATA_1_1, in 13 steps). The 3 modified UI tests (BlankPaperShotsUITests, EventDragUITests and
      # PaletteShotsUITests) are not rows: EventDragUITests is TESTS_1_5's row (re-based in 1.5.1), the other two
      # are photo tests, not frozen before either.
```

## N214 · job build-and-test · next step "Zip the simulator app (1.6)" and "Upload simulator app (1.6)" · new in 1.6 D0 c2

```text
      # 1.6 (docs/R1_6_CONTRACT.md §6.1, §8.1, 0m-60, docs/R1_6.md L2): on r16 only (not the quick lane, the
      # mutation branches nor r16-alt-*), the iphonesimulator TegakiCalendar.app that the unit tests built (the same
      # find as "Weak link of DeclaredAgeRange" and "Install the app on the simulator") is zipped with ditto -c -k
      # --keepParent and uploaded as the artifact tegaki-sim-app-1.6, kept 3 days (a public repo; a simulator-only
      # Debug build of the public source). The zip's sha256 is the step's ::notice:: line; the lead downloads the
      # artifact into a new empty folder on the day Build and test is green, checks shasum -a 256 against that line,
      # and installs it on a local throwaway simulator (the local run after D1 and §9's run of the words). Two steps,
      # since a run step cannot upload an artifact: the zip and its sha256, then the upload when the zip was made
      # (the contract's one step "Upload simulator app (1.6)"; the contract names both since its D0 amendment,
      # §13 "第 2 版の直し（1）"). The app may hold the unit test bundle under PlugIns, as the test host does; it is
      # not the TestFlight build (Release) but the same code.
      # Where and how they fail (the same amendment): they stand after "Sync engine tests, repeated (1.2.3)" and
      # its log step, not right after the unit tests, and both have continue-on-error: true and timeout-minutes: 10,
      # so an upload or ditto that fails or hangs neither turns Build and test red (a counted rerun at V, §8.1) nor
      # skips the sync repeat (if: env.QUICK != 'true', so success() is implied), whose 5,600 is gate 6's count.
      # Gate 4 reads their outcome and the artifact list, not the job's colour; a zip not uploaded is the
      # contract's "not got: stop the local run and record it" (§8.1). With continue-on-error a failed zip step's
      # outcome is failure (its conclusion success), so the upload's steps.simapp.outcome == 'success' still keeps
      # it from running without a zip. The app is still the unit tests' build: the sync repeat is
      # test-without-building and the background builds of the photo checks write under $RUNNER_TEMP.
      # ditto -c -k stores extended attributes (com.apple.provenance and the like) as AppleDouble "._" entries in
      # the zip; unpack it with ditto -x -k into a new empty folder, not unzip, which would leave the "._" files
      # inside TegakiCalendar.app.
```

## N215 · job l10n-shots · next step "Repeat sheet shots (1.6)" and "Upload the repeat sheet shots (1.6)" · new in 1.6 D1

```text
      # 1.6 (docs/R1_6_CONTRACT.md §6.1, §5.6, 0m-16): on r16 only (not the quick lane, the mutation branches nor
      # r16-alt-*), the event sheet's rows 「繰り返し」 and 「終わり」 in ja, en and de on the job's two devices (ipad13 and
      # iphone, the UDIDs of "Required simulators", the table's iPad Pro 13-inch (M5) and iPhone 17), with the
      # screenshot argument --screenshot-repeat (ScreenshotMode.RepeatShot): create-weekly (the create sheet at 毎週 and
      # 回数 10) and edit-custom (the edit sheet's demo-3 read as a repeat made in another app: 「カスタム」, its note, no
      # row 「終わり」). end-before is RepeatSheetUITests' only (no photo). 12 photos, shots/repeat/<lang>/<id>-portrait-
      # sheet-repeat-<variant>.png, uploaded as their own artifact repeat-sheet-screenshots (7 days) by the second step,
      # since a run step cannot upload: shots/l10n, its artifact l10n-screenshots and the count of "The words the app
      # did not find" stay 1.5.1's (l10n 80; §5.6 "repeat 12" is counted apart), and tools/ci/island.sh is not sourced
      # (the "island check:" and "island count:" lines stay 5 and 5). After "Upload the shots", so a failure or a hang
      # here loses no l10n photo; both steps have continue-on-error: true, the photo step timeout-minutes: 30 (about
      # 8-12 min: per device a boot, sim-quiet.sh with 120 s, the install, a 45 s first launch, then 6 launches of
      # 12 s) and the upload 10, and the job's limit has room for both (175 -> 215 min, N216; continue-on-error does
      # not keep a job's own limit from cancelling it), so they never turn the job red. Each device is booted again
      # (the photo step and the XCUI step shut them down), quieted (one more "sim quiet: <id>-repeat" line per device,
      # N204), set light with
      # the 9:41 status bar, and given the app of build/DerivedData again, as in "Shots (13-inch iPad and iPhone 17)".
      # The handwriting of each photo is checked with tools/shots/ink_retake.sh's ink_read into shots/repeat/ink.txt
      # and never taken again, as build-and-test's 11 sheets (1.4 D0b); tools/shots/ink_ref.tsv has no line for these
      # names, so each line says so. A count other than 12 is a warning; the Summary has the count and ink.txt's lines.
```

## N216 · jobs ui-tests and l10n-shots · above the ui-tests job's `timeout-minutes` (after `# N61` and `runs-on`), above that of its step "UI tests on an iPhone (the year page's tap, 1.0.1)" (after `# N68`, `# N187` and the step's name), and above the l10n-shots job's `timeout-minutes` (after `# N206`) · new in 1.6 D1 (the D1 review)

```text
    # 1.6 D1 (docs/R1_6_CONTRACT.md §5.5, §6.1; the D1 review): the limits counted again for 1.6's new work, the way N206
    # counted them (a job's own limit cancels the job, a red job and in V a counted fail; continue-on-error does not
    # keep it off). UI: RepeatSheetUITests adds 3 cold launches, typically 1-2 min in all, about 9 min with every wait at
    # its limit (30 s for 「保存」, 60 s until the app answers, 15 s until the sheet closes, the looks again), about 18 if
    # each also takes its one retry (-retry-tests-on-failure, 0k-41): N206's 86 of 90 plus 18 is 104, so the step
    # 90 -> 105 and the job 105 -> 120 (the same 15 over the step). l10n-shots: N206's 175 covered the steps up to
    # "Upload the shots"; the two steps after it (N215) bring their own limits, 30 for the repeat sheet shots and 10 for
    # their upload, so the job 175 -> 215: a hang in either is cut by its own limit and the job goes on. Both jobs stay
    # below blank-paper's 240, so the full run's longest job is the same.
```

## N217 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1, §6.4, D0): the same for r161-duo* (duo.yml runs them; 1.6.1 dispatches
      # duo.yml on r161's commit instead of pushing a branch).
```

## N218 · job build-and-test · next step "Checkout" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1): r161-quick, r161-q-<name> and the work branches r161-w-<name> (D0's
      # r161-w-d0, D1's role branches and r161-w-all) the same way (QUICK and the if: of ui-tests, l10n-shots,
      # blank-paper, span-shots-app, span-shots-my and fixed-rows-shots; by their prefixes with the hyphen, never 'r161'
      # alone, so r161-alt-<name> runs all 8 jobs, and 'r16-...' does not meet r161-* nor 'r161-...' r16-*: the
      # character after 'r16' is a hyphen in one and '1' in the other); the older names stay, r16's too. The mutation
      # branches r161-q-m1-<group> of §5.7 are quick-lane branches too (MUTATIONS is r161-q-m1 alone).
```

## N219 · job build-and-test · next step "Checkout" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §5.7, §6.1): r161-q-m1 the same way (exactly that name; r161-q-m1-<group> is not
      # a mutation branch: it runs the quick lane's classes only).
```

## N220 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §5.4, §6.1): the quick lane (r161-quick, r161-q-*, r161-w-*) also runs four
      # classes, each by its whole name: EventEditorFormTests (written before 1.6.1, in no quick lane until now; 9
      # tests at D0, rewritten and grown by role F at D1), and 1.6.1's new EventDateRowsTests (roles F and Y),
      # DateShotTests (role S) and EventDateWiringTests (role Y). D0 names them before the new three are written, so
      # the role branches cut from r161 run them in their quick lane; a class not written yet is not found and not
      # run (D0's quick lane finds 1.6's 109 classes and EventEditorFormTests: 110). The line of the mutation branch
      # names the contract's §5.7 too.
```

## N221 · job compat-v1-0 · next step "Checkout" · new in 1.6.1 D0 c2

```text
    # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1) the same way: not on r161-quick, r161-q-* (r161-q-m1-<group> included) and
    # r161-w-*, but on r161-q-m1.
```

## N222 · job span-shots-app · next step "Language photos (iPhone 17; r13, r13-s5c*, r14, r141, r142, r143, r144, r145, r15, r151, r16 and r161 only)" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1, gate 4 of §8.1): on r161 too (the step's if:, name and summary heading),
      # so that D0's, D1's and V's full runs take language 60, as 1.6's V did.
```

## N223 · job build-and-test · next step "1.6 tests frozen (1.6.1)" · new in 1.6.1 D0 c3

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §5.1, §6.1): the 10 test files that 1.6 added (git diff --name-status 6e5cc15
      # da70603 -- Tests gives 10 added files and nothing else: EventRepeatApplyTests, EventRepeatAskTests,
      # EventRepeatClassifyTests, EventRepeatFormTests, EventRepeatLogTests, EventRepeatRuleTests,
      # EventRepeatShotsTests, EventRepeatSplitTests and EventRepeatWiringTests of TegakiCalendarTests, and
      # RepeatSheetUITests of TegakiCalendarUITests) are the bytes of da70603 (1.6's verified commit, tag
      # r16-v-da70603, build 38), so 1.6.1's date rows never pass by weakening 1.6's repeating events: a test of the
      # table that fails is answered in the code, and a test found wrong stops the work and the contract is changed
      # first (§5.1). 10 rows, each made from da70603's blob with M7D_CONTRACT §5.5's printf line, sorted; the older
      # tables stay (219 rows with Compat10's FROZEN.sha256 and DATA_1_1, in 14 steps).
```

## N224 · job build-and-test · next step "Zip the simulator app (1.6.1)" and "Upload simulator app (1.6.1)" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1, gate 4 of §8.1): N214's two steps, renamed for 1.6.1: on r161 only (not
      # the quick lane, the mutation branches nor r161-alt-*), the zip TegakiCalendar-sim-1.6.1.zip, the notice's
      # title and the artifact tegaki-sim-app-1.6.1 (kept 3 days). Only r161's build.yml changes: r16's own
      # build.yml keeps "Zip the simulator app (1.6)" on r16, so a run of r16 (should 1.6 come back from review)
      # still uploads tegaki-sim-app-1.6. Everything else of N214 holds as written (the place after the sync repeat
      # and its log step, continue-on-error, timeout-minutes 10, the upload only when the zip step succeeded, ditto
      # -x -k into a new empty folder to unpack). Gate 4 reads their outcome, the ::notice:: line and the artifact
      # list, not the job's colour.
```

## N225 · job l10n-shots · next step "Repeat sheet shots (1.6)" and "Upload the repeat sheet shots (1.6)" · new in 1.6.1 D0 c2

```text
      # 1.6.1 (docs/R1_6_1_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N215's two steps run on r161 too (the if: of
      # both is r16 or r161; names, photos, artifact repeat-sheet-screenshots and limits unchanged), so that 1.6.1's
      # full runs take the 12 repeat sheet photos whose date card is a declared area of V; without it they are not
      # taken and cannot be compared. Not on the quick lane, the mutation branches nor r161-alt-*.
```

## N226 · job l10n-shots · next step "Date rows shots (1.6.1)" and "Upload the date rows shots (1.6.1)" · new in 1.6.1 D1

```text
      # 1.6.1 D1 (docs/R1_6_1_CONTRACT.md §6.1, §6.5, 0n-15, 0n-17, 0n-28): on r161 only (not the quick lane, the
      # mutation branches nor r161-alt-*), the create sheet's date rows opened by the screenshot argument
      # --screenshot-date (ScreenshotMode.DateShot) on the job's two devices (ipad13 and iphone, the UDIDs of "Required
      # simulators", the table's iPad Pro 13-inch (M5) and iPhone 17): ja, en and de x timed, start-day, start-time and
      # end-before (24), ja x repeat-end (2) and pseudo (-AppleLanguages (en) -NSDoubleLocalizedStrings YES) x timed
      # (2): 28 photos, shots/date/<lang>/<id>-portrait-sheet-date-<state>.png, uploaded as their own artifact
      # date-rows-screenshots (7 days) by the second step, since a run step cannot upload. Light only. ja is the job's
      # JA_ARGS (screenshot mode's Monday), en and de their region with --screenshot-week-start auto (en_US Sunday,
      # de_DE Monday), as N215's repeat shots. The bash is tools/ci/date-shots.sh (its head says the rest): the step
      # holds only the call, as §6.2 keeps build.yml at 330,000 bytes or less (1.6's repeat step, about 4.6 KB in the
      # file, would not fit). It is N215's form: after "Upload the repeat sheet shots (1.6)", so a failure or a hang
      # here loses no l10n or repeat photo; shots/l10n (l10n 80), shots/repeat (repeat 12), the l10n-screenshots
      # artifact and build-and-test's J-4 photos (77) are not touched, and tools/ci/island.sh is not sourced (the
      # "island check:" and "island count:" lines stay 5 and 5). Each device is booted again, quieted (one more "sim
      # quiet: <id>-date" line per device, N204), set light with the 9:41 status bar and given the app of
      # build/DerivedData again; a 45 s first launch, then one launch of 12 s per photo. The handwriting of each photo
      # is checked with tools/shots/ink_retake.sh's ink_read into shots/date/ink.txt and never taken again (no line of
      # tools/shots/ink_ref.tsv names them). shots/date/photos.txt has a line per expected photo (ok or missing), one
      # per other photo (not expected) and the count line "date-rows-shots: <n> of 28 photos"; the app's crash reports
      # of the step go to shots/date/crash/. A count other than 28 is a warning; the Summary has the count, ink.txt's
      # lines, what to look at by eye (§6.5) and the declared areas of the run's other sheet photos (§6.3-§6.5; their
      # y is measured from the full run's photos for V's declaration). Both steps have continue-on-error: true, the
      # photo step timeout-minutes: 45 (§6.1; about 15-20 min: per device a boot, sim-quiet.sh with 120 s, the
      # install, 45 s, then 14 launches of about 16 s) and the upload 10, so they never turn the job red; a hang in
      # either is cut by its own limit. The job's limit stays 215 (§6.1: 1.6's V took 78 and 64 min, and with about
      # 25 more the room is far over 60 min; D1's full run measures it, and only room under 60 min raises it, with a
      # note). By the sum of the steps' limits (N216's way) the job's worst case is now 215 + 55.
```

## N227 · job fixed-rows-shots · next step "Date rows UI on an iPad (1.6.1)" and "Upload the date rows UI tests' log on the iPad (1.6.1)" · new in 1.6.1 D1

```text
      # 1.6.1 D1 (docs/R1_6_1_CONTRACT.md §5.5, §6.1, 0n-16, 0n-18): on r161 only (the class is 1.6.1's; not the quick
      # lane, the mutation branches nor r161-alt-*), DateRowsUITests on the 13-inch iPad (the UDID of "Required
      # simulators"' ipad13), in the form of N170's "Event drag UI on an iPad (1.5)": the iPad alone, a new boot,
      # quieted (one more "sim quiet: ipad13-date" line, N204), light, the 9:41 status bar, the banner's 60 s, then
      # xcodebuild test-without-building of build/FixedRowsData (the job's build-for-testing) with
      # -only-testing:TegakiCalendarUITests/DateRowsUITests, no retry, its result bundle build/date-rows-ipad.xcresult.
      # On the iPhone the class runs in ui-tests with every UI test class (its one retry), so no step is added there;
      # that job's step "UI tests on an iPhone (the year page's tap, 1.0.1)" only gets "date-rows UI:" in its grep of
      # the log, as 1.6 gave it "repeat-sheet UI:", and this step shows the same lines once each (if the tests write
      # such lines).
      # The bash is tools/ci/date-rows-ipad.sh (its head says the rest; §6.2's size). It fails the step, and so the
      # job, when a test failed, xcodebuild did not end with 0 or no test passed, as N170's; its line "date-rows UI
      # (13-inch iPad): <p> passed, <s> skipped, <f> failed (xcodebuild <status>), <n> s with the boot" is
      # shots/date-rows-ipad/result.txt and the step's Summary. After "Summary of the event steps (1.5)", so 1.5's steps
      # run and read as before; if: !cancelled(), so it runs when an event step failed. timeout-minutes: 30 (§6.1;
      # about 6-10 min: the boot, sim-quiet.sh with 240 s, 60 s, 5 tests). The second step uploads
      # shots/date-rows-ipad (the log, the app's output from the result bundle, the tests' screenshots, crash reports
      # and result.txt) as the artifact date-rows-ipad (7 days), if: always() on r161 as N173's upload (a cancelled job
      # keeps its log), continue-on-error: true, timeout-minutes: 10. The job's limit stays 190 (§6.1: 1.6's V took
      # 44 min; D1's full run measures it).
```

## N228 · job span-shots-app · step "Shots on four devices (SpanShotsUITests)": sim_env's list (after `# N228` before `sim_env()`), after `FAILED=0` (`SPAN_GUARD_LINES`, `sg_ready`, `sg_over`), the device lookup's list (after `# N228` before `FOUND=`), the device's boot (after `# N201` and `# N202`: `sg_ready "$ID" 420 first` in place of the boot, bootstatus, sim-quiet, light and status bar lines), `run_shots` (the limit beside xcodebuild, and its file in the line after `# A run the watchdog stopped …`), after `run_shots ""` and after the run once more (`sg_over`), the boot before the run once more (`sg_ready "$ID-again" 240 again` in place of its shutdown, boot, bootstatus, sim-quiet, light and status bar lines), the dark photos' appearance dark and light, `log show` and the device's last shutdown; step "Summary" after `span_retakes_summary` · next step "The simulators used are the table's (1.4)" · new in 1.6.1 D1 (docs/R1_6_1.md L13; the review of 2897143 applied in the next commit)

```text
          # 1.6.1 D1 (docs/R1_6_1.md L13): tools/ci/span-guard.sh (its head says the rest), so that one simulator that stops
          # answering cannot hold this step to its 140 min. Why: D1's run 50630134970, attempts 1 and 2 (D0's run
          # 50596796261 most likely alike: span-shots failed in both attempts, 2 h 33 min and 3 h 10 min; its logs were not
          # read): the iPad Air 11-inch passed (19 photos, 1,099 s with the boot), then the iPad mini (A17 Pro) on iOS 27.0
          # (24A434) gave "sim quiet: ipadmini chronod=? PosterBoard=? (bootout rc 124/124, disable rc 124/124, call s
          # 300+119/300+121, not settled after 436 s: … samples 16 (no tree 10))" and the log had nothing more until the
          # step's 140 min; the iPad Pro 13-inch and the iPhone 17 were never taken, and the gates failed on the missing
          # photos. The next calls were `xcrun simctl ui … appearance light` and `xcrun simctl status_bar … override`, with
          # no limit (attempt 2's artifact has env.txt's ipadmini line and no ipadmini-tests.log: its xcodebuild never
          # started). 1.6's V passed this step in 58-82 min with the same runner image (macos27 20261216.0451.1) and
          # runtimes, and the step and its tools have not changed since da70603. So: the simulator on the hosted runner,
          # not the app.
          # The sign is the time light and the status bar take, not sim-quiet's line (the review of 2897143): the "?" form
          # with bootout rc 124 came 6 times in the saved logs, 3 times on a device that answered (the next line 107-146 s
          # later, with the two calls and the 60 s for the banner: 1.5.1 V5's blank-paper ipad13, 50425963739's
          # span-shots-my ipadmini, 1.6's V span-shots-my ipadmini), twice before a silence in those calls that ended
          # (1,366 s: 1.6 D0's span-shots-my ipadmini; 3,388 s: 50425963739's blank-paper ipadmini; both with the 60 s,
          # their tests then passed) and once before D1's. Light and the status bar together took at most 86 s on a device
          # that answered and 1,300 s or more in a silence; 240 s each lies between.
          # What: (1) `sg_ready` (`span-guard.sh ready`, its own process) does the device's boot as the lines it replaces
          # did (boot, bootstatus, sim-quiet with the same totals 420 and 240 and the same "sim quiet:" line, light, the 9:41
          # status bar; the 60 s for the banner stay here), every simctl call bounded by the clock (TERM, KILL 2 s later):
          # boot and bootstatus 900 s on the first boot (the job's first boot took about 490 s in D1), 600 s on any other;
          # sim-quiet its total + 120 s; light and the status bar 240 s each; shutdown 120 s, erase 180 s, the list 60 s,
          # create 120 s. The device does not answer when the boot fails or runs past its limit, sim-quiet runs past its
          # limit, or light or the status bar runs past 240 s (the calls that held the step); sim-quiet's line is printed as
          # before and not read. Then the reset: shutdown, erase, and the boot again on the same device (sim-quiet 240,
          # "<id>-reset"); when it still does not answer (or its shutdown or erase runs past its limit), a fresh device:
          # `simctl create` with the same name, device type and runtime as the table's device (read from `simctl list -j
          # devices`), booted the same way (sim-quiet 240, "<id>-fresh"), and its UDID is used from then on (the tests, the
          # dark photos, the retakes, the iPhone's output for the next steps). A device given up is shut down in the
          # background, not waited for (stopped after 120 s), unless a shutdown of it already ran past its limit: the
          # table's device before the fresh one is made, the fresh one when it fails too, so no given-up device stays booted
          # beside the next ones. sg_ready writes the fresh device's line into env.txt with sim_env, so "The simulators used
          # are the table's (1.4)", unchanged, reads it as one more line of that id and checks its name, runtime and build
          # against the table like the first (a fresh device of the same type and runtime passes; any other would fail
          # it). The boot before the run once more uses the same guard ("again": its shutdown first, bounded). A budget
          # bounds all of it (first boot 2100 s, the run once more's boot 1500 s): when no device answers within it, the
          # step's own error ("did not boot", "did not boot again"), FAILED=1 and the next device. (2) `span-guard.sh
          # limit` beside each run_shots: a test run (the four SpanShotsUITests and PaletteShotsUITests) still running
          # after 1800 s is stopped (TERM, KILL 30 s later) and its line written into <id>-limit.txt or
          # <id>-limit-again.txt; `sg_over` then marks the device failed (`::error::`, FAILED=1), shuts it down (bounded)
          # and goes on with the next device (no run once more, no margins' re-take, no dark photos on it). 1800 s: the
          # longest xcodebuild seen in this step took about 1,030 s (1.5.1 V5's ipad13, "Executed 6 tests" in 874 s), and
          # ipad13's time from the quiet line to the end of its tests ranged 692-1,091 s in 5 green runs (a factor of 1.6),
          # so the limit is 1.75 times the slowest seen; a silent run is stopped long before by the watchdog (600 s), and
          # no run that prints without end has been seen. (3) `span-guard.sh run <label> <s> <simctl words>` bounds this
          # step's other simctl calls that can wait on a device or on CoreSimulator: the device lookup's list and sim_env's
          # list (60 s; a list that does not answer leaves FOUND empty, "No simulator for <id>", or no env.txt line, which
          # the table's check then fails), the dark photos' appearance dark and light (240 s; photos only, a warning as
          # before) and `log show` (300 s; it took 6-33 s in 5 green runs; when stopped its line goes into <id>-log.txt
          # with the call's output, and into span-guard.txt). (4) The device's last shutdown is bounded too (`span-guard.sh
          # off`, 120 s).
          # Time: a device's time with the boot in 5 green runs was at most ipad11 1,232 s, ipadmini 1,387 s, ipad13 1,734 s
          # and iphone 1,189 s (1.6's V 1,048-1,531 s), plus about 30 s each for the logs after it. One stalled device at
          # its very worst (the budget 2,100 s, the 60 s, a run cut at 1,830 s and the shutdown 120 s: about 68.5 min) with
          # the other three at their slowest ends at about 139 min when it is the iPad mini (about 133 min for the iPad Pro
          # 13-inch): inside 140 by little. A margins' re-take, a run once more on another device or a second stalled
          # device on top of that can pass 140. D1's own path (about 525 s to the quiet line, light stopped at 240 s, then
          # the reset or a fresh device) needs about 1,350-1,700 s of the budget, and its tests then run as usual.
          # Lines: every branch away from the plain path prints one line that starts with "span guard: " (reset, ready after
          # the reset, fresh, replaced <old> with <new>, failed, test limit, shutdown did not end, simctl <word> did not end)
          # and appends it to shots/span-app/span-guard.txt (written only then; uploaded with the artifact span-shots-app); a
          # run in which every simulator answers has 0, its log and artifact as before. The Summary has their count and the
          # lines.
          # Unchanged: the device table and runtimes, the photo names, every gate and count, the tests and the app,
          # tools/ci/sim-quiet.sh, the watchdog (600 s without output), the run once more (still one, still only for
          # SIMULATOR and WEDGED), the step's and the job's limits; the other jobs that boot simulators (span-shots-my and
          # blank-paper have the same unbounded light and status bar calls) and tools/ci/ink-photos.sh (shared with them)
          # are not changed here. An erased or fresh device has no launchctl disable yet, so its sim-quiet line reads as a
          # first boot's (bootout rc 0/0). Not covered: the handwriting's dark retake in tools/ci/ink-photos.sh (its
          # appearance calls, inkp_light; only when a palette photo is short) and `simctl list runtimes` at the head of
          # env.txt.
          # Checked before the push (no simulator of the Mac used; fake xcrun, simctl and sim-quiet first in PATH):
          # /bin/bash 3.2 `bash -n`, the five workflows' YAML and all 149 run blocks of build.yml (`bash -n`); the guard's
          # `ready` in 25 cases with the shutdowns counted (normal; D1's "?" line on a device that answers, which now does
          # nothing and calls light and the status bar; that line with light stopped once (reset) and twice (fresh);
          # sim-quiet's other "?" and benign forms; the status bar, bootstatus and sim-quiet that do not return; bootstatus
          # failing; the reset's and the run once more's shutdown that do not return, which are not sent again; create
          # failing or writing no UDID; a device not in the list; the budget used up; a fresh device whose boot or light
          # does not return, let go as well; slow calls inside their limits; the real sim-quiet.sh with a launchctl that does
          # not answer); `run` in 7 cases (output kept, a call stopped with its line, a failing call's status and stderr,
          # usage, the lookup's pipeline with a list that does not answer: FOUND empty); and this step's run block 9 times
          # (60 s and the run limits shortened: every device answers; the iPad mini replaced; the iPad Pro 13-inch's run
          # stopped by the limit; the iPad Air 11-inch's run once more after kAXErrorIPC; the iPad mini with no device that
          # answers; the iPhone replaced, its output the fresh UDID; D1's line on a device that answers, 0 lines; the iPad
          # Pro 13-inch's appearance dark that does not return; the iPad Air 11-inch's `log show` that does not return),
          # each env.txt then read by "The simulators used are the table's (1.4)" (all passed), no process left. Not shown:
          # the guard on the runner.
```

## N260 · jobs build-and-test, blank-paper, span-shots-my · steps "Screenshots (iPhone, 6.9-inch iPhone, iPad mini, 11-inch iPad; portrait, 4 pages each)" and "Shots on four devices" (before `# device-id |`: the source and `dg_setup`; the loop's body is a function `j4_device` / `blank_device`, its lines not indented again; `dg_device` at the loop's end) and "The joined months' photos on four devices (SpanMonthYearShotsUITests)" (after `boot_device`: `guarded_boot`) · `-collect-test-diagnostics never` in "Shots on four devices" and "Memo paper shots (1.4.2)" · new in 1.6.1 after attempt 1 of V's run 51254629905 (N230-N251 are the 1.7 line's)

```text
          # tools/ci/device-guard.sh (its head says how it works): one device that stops answering must not eat a whole job.
          # Why: in the 86 readable job logs of 11 full runs (1.6 D0 to 1.6.1's second V) the iPad mini (A17 Pro) on iOS 27.0
          # stalled in 15 of 42 turns, no other device by itself: "Shots on four devices" (blank-paper) 7 of 13, the J-4
          # step of build-and-test 5 of 11, span-shots-app 2 of 8 (N228 guards it since 1.6.1's D1), span-shots-my 1 of 10.
          # In V's attempt 1 the mini's app launch gave XCTest no answer for 3,847 s, then came 604 s of failure
          # diagnostics and 1,274 s of attachment export, the step's 150 min were used up and the iPad Air 11-inch was
          # never taken: one counted rerun.
          # Two kinds of silence, so two rules:
          #   - before xcodebuild, and in the J-4 step, the silences of these three steps ended alone (506 to 3,765 s, 11 of
          #     11; one in span-shots-app did not in 6,756 s): only a long limit on the whole turn, no short limit on a call.
          #     A quick reboot on a starved runner did not help (51001338929: given up after 965 s, the shutdown and `simctl
          #     list` did not answer either, and the two devices after it were lost too);
          #   - inside xcodebuild none of the 3 turns with a silence came back whole (over 1,498 s, 1,604 s, 3,847 s): the
          #     turn is cut when its log has not grown for 600 s, the other photo steps' watchdog's number. The longest
          #     silence of xcodebuild's log in the 47 turns of blank-paper that passed: 186 s, the next 105 s.
          # The limits (first turn / retry), and the slowest turn that was not stalled:
          #   Shots on four devices (step 150 min): 3,600 / 1,800 s; slowest 1,395 s. 3,600 + the cut 30 + the shutdown 120 +
          #     1,800 + 30 + 120 + 3,141 (the slowest sum of the three others in one run) = 8,841 of 9,000 s. The look at the
          #     simulator's state after the shutdown adds a few seconds, 130 s at most (8,971).
          #   J-4 (no step limit, job 200 min, the step starts at most 53 min in): 3,600 / 1,500 s; slowest 1,026 s. 3,600 +
          #     150 + 1,500 + 150 + 2,793 = 8,193 s, about 137 min: 190 of 200 min with the step's latest start (192 with the
          #     look at the state).
          #   span-shots-my, the boot only (its tests have the watchdog and one run more; step 140 min): 2,400 / 1,200 s;
          #     slowest 893 s, the stalled one 2,064 s.
          # They hold for one stalled device a step. A second one can still reach the step's or the job's limit, as before.
          # A retry starts only from a simulator that `simctl list` calls "Shutdown". The tests' runner is a process of the
          # simulator (it writes the photos into the folder itself), not of xcodebuild's group: after a shutdown that failed
          # or did not end it could write on, among the retry's photos. Then the device is given up.
          # In all 3 silences inside xcodebuild a test was running (BlankPaperShotsUITests testShots): the cut line says so
          # ("tests: 1 started, 0 ended, running ..."), because a reader has to tell a stalled boot from a stalled test.
          # What the limits would have done to the 13 turns that stalled in these three steps: blank-paper 3 cut by the 600 s
          # (50262142559, 50365660968, 51254629905), 2 by the limit (50425963739 at 3,600 of 4,734 s and 50714382836 at
          # 3,600 of 3,672 s; both had ended alone, so there the retry is the price), 2 untouched; J-4 1 cut (50630134970,
          # 4,147 s; it too had ended alone), 4 untouched; span-shots-my untouched.
          # What stays: the device tables, the photo names and counts, the checks after the steps, the tests, sim-quiet (its
          # retry line is "<id>-again"), the steps' and jobs' limits, ja-baseline.yml (its J-4 steps take the same photos
          # with the same launches; the guard is not part of a photo). A device whose test failed or crashed is never taken
          # again by the guard. A device given up loses its line in env.txt, so "The simulators used are the table's" fails
          # the job, as an untaken device always did (blank-paper is green after a failed test, so nothing else would show it).
          # -collect-test-diagnostics never: xcodebuild (man page) then collects no sysdiagnose or log archive after a failed
          # test, up to 600 s each; a passing test never did. Only where nobody reads them: blank-paper's result bundles are
          # not uploaded. Not in the palette step nor in the span, fixed-rows and event steps, whose bundles
          # tools/ci/xcresult-app-output.sh reads.
          # Also bounded: the attachment export of a device without a photo (300 s), the last `simctl shutdown` of each
          # device (120 s, span-guard.sh's `off`). A turn runs in a subshell, so the J-4 step hands INK_SPENT and
          # ISLAND_WARNED on (DG_KEEP), and waits for ink_retake.sh's own swiftc before the loop when there is one.
          # Not covered: the 13-inch iPad's steps, l10n-shots, ui-tests, fixed-rows-shots, the palette and memo steps (no
          # stall seen there, no iPad mini), the stall's cause, and whether a retry on the runner answers.
          # Checked (no simulator, no xcodebuild: fake xcrun, simctl, xcodebuild, swiftc, sips and sim-quiet first in PATH,
          # /bin/bash 3.2, the steps' own run blocks with short limits; 37 cases, twice: by the writer (29) and by the
          # reviewer with a simctl that keeps each device's state): the three steps healthy, the old block against the new
          # one: every file under shots/ the same bytes, the same simctl calls in the same order, the log the same but for
          # process ids and times; blank-paper: silent and back, silent then the retry passes, silent for good, a call before
          # xcodebuild that hangs, a failed test (one run, the old block's files), a failed test or a crash and then silence
          # (one run, given up), the retry over its limit, the retry failing a test (kept, not taken a third time), the
          # export stuck, the shutdown stuck at the end (as before) and at the cut (given up), a shutdown that fails while
          # the tests' runner writes on (given up; the first version mixed the photos of two launches here, with the job's
          # check green), the list that does not answer after the shutdown (given up), a process that ignores TERM, a retry
          # that does not boot, a device that does not boot (as before), the last device; J-4: a hang in the middle of the
          # photos (all 4, and the iPhone's 18, from the second boot), a device given up, a shutdown that fails at the cut
          # (given up) or is stuck at the end; span-shots-my: one hang, a hang for good, a shutdown that fails, no boot; INT to each of the three steps (also
          # inside the export) and TERM to blank-paper's (also with a process that ignores it): nothing left running. The
          # real "Required simulators" and "The simulators used are the table's" on the env.txt files of 29 of these cases:
          # green after a healthy turn and after a retry, red for every device given up. The cut line and the look for a
          # failed test were read on the logs of the 3 real silences up to their silence.
          # Bash can print "child setpgid (<pid> to <pid>): Operation not permitted" when a turn starts (7 of 4,000 starts
          # here; the process group was right each time): no sign of anything.
          # Not shown: the guard on the runner, and -collect-test-diagnostics on Xcode 27.2.
```

## N229 · job span-shots-app · step "Shots on four devices (SpanShotsUITests)": before `# N191` and `inkp_palette` (`inkp_app`); step "Summary": after `inkp_summary shots/span-app/palette palette` (`inkp_summary shots/span-app span-app`) · next step "The simulators used are the table's (1.4)" · new in 1.6.1 after the V stop of run 51001338929 (branch r161-w-retake; not yet in a declaration)

```text
            # 1.6.1, after V's attempt 1 (run 51001338929, r161 eff7c01) stopped on one photo: the iPad Air 11-inch's
            # ipad11-portrait-week-boundary, the first photo of testBands and the first app launch of that device's
            # xcodebuild, showed none of its 12 strokes (ink_check: 6,641 px short in 66 tiles, box 0,480-1391,2063)
            # while its probe said pk=12;ink=12; the next photo (week-overview, another launch) was complete. span-app's
            # own photos had no retake of their own (docs/R1_5_1.md, the closed list of the V5 declaration: "自分の撮り直し
            # 無し"), so one residual case stopped V. Now `inkp_app` (tools/ci/ink-photos.sh, its head) checks the device's
            # own photos in shots/span-app right after its dark photos and before its palette photos, in the same step and
            # with the palette's setup (`inkp_setup palette 140`): <id>-*.png against tools/shots/ink_ref_xcui.tsv (the key
            # span-shots-app/<file>, the reference of the warning-only step N193 already reads), one line each in
            # shots/span-app/ink-retake/ink-steps.txt. A turned photo whose line says photo=xcui is not read (one "skip"
            # line). Exactly one short photo on the device: its test alone once more (testBands for the bands,
            # testWeekMemo for the week memo, testOldVersionMargins for the margins; a shift pair photo is never taken
            # again), one xcodebuild with TEST_RUNNER_TEGAKI_SPAN_SHOT_OUT in $RUNNER_TEMP/inkp/span-app-own/<id> (the
            # step's own photos and lines are not touched), the photo watcher for the turned photos, its own result
            # bundle build/span-app-<id>-ink-app.xcresult and log shots/span-app/ink-retake/<id>-tests.log, the step's
            # watchdog and a hard limit of twice (60 + the test's passed seconds in the device's log + 1). Its other
            # photos are checked ("take 2") and a short one counts for stop form B; only the short photo can take take
            # 1's place, under the palette's conditions word for word (status 0, the same size, the photo's lines the
            # same, shift_pair's strong pixels only inside the short tiles' box widened by 48 px, complete or fewer
            # pixels short). The lines compared: the photo's "span-shots UI: <name> " line without ";trace=…" (the
            # probe's own event times), the iPhone's "span cap: … kind=<name> " lines without " waited=…s", or the
            # margin's "span margin shot: … file=<name>.png " line as it is. Not taken again when the device already ran
            # once more (-again), its margins were taken again (RETAKE_WHY), its xcodebuild did not end 0, two or more
            # of its photos are short (stop form C), or the device already had a handwriting retake in this step: one
            # more xcodebuild on a device at most, so a device whose own photo was taken again has its palette photo not
            # taken again. Under the 1.6.1 V declaration a span-app short photo stops V anyway, so nothing changes there;
            # once a declaration makes span-app an accepting group, a palette photo short at take 1 on that device is "not
            # taken", which the V5 rules read as a counted failure even when its late photo is complete (otherwise a
            # record): the strict side, the same as after -again or the margins' re-take (review of 7beda24).
            # Stop form A: ipad11-portrait-week-boundary short at take 1 (the photo that stopped 1.6.1's V; as 0k-52
            # made V3's photos stop-A photos): a warning and a "stop A" line, read even if its retake is complete. On the
            # iPad Air 11-inch that photo is the first app launch since the boot (the palette photos are not taken there);
            # the retake runs later in the device's life, so a complete retake says nothing of a first launch.
            # span-app keeps its own count for stop form B and its own 600 s budget (`inkp_app` swaps them), so the
            # palette's stops and budget are as before; the step's limit check (10 min before 140) is shared. Take 1 of
            # a used retake moves to shots/span-app/ink-retake/<name>.first-png and the retake's photos stay there as
            # <id>/<name>.retake-png (uploaded with span-shots-app; nothing counts or compares that folder). The Summary
            # adds "Handwriting retakes (span-app): …" with the same lines as the palette's (N194). The notice of a used
            # complete retake says "a residual case of unknown kind, read on take 1" (not the palette's "handwriting
            # late": a retake is another launch); the reader counts take 1 (ink-retake/<name>.first-png, not one of the
            # set-aside photos in first/ or retake/) and reads ink-retake/ink-retakes.txt, ink-steps.txt and that line.
            # Not changed: SpanShotsUITests.swift (frozen in tools/span/TESTS_1_3.sha256), the photo counts and gates,
            # the warning-only check N193 (it reads the photos in place, so after a used retake its "XCUITest handwriting,
            # span-shots-app" line counts the retake and no longer shows take 1's short), span-shots-my.
            # Whether span-app is an accepting group (a residual case allowed when its own retake is complete) is the
            # declaration's, written before the run that uses this; until then a short span-app photo stops V as before.
            # Checked before any push (local only, no simulator): /bin/bash 3.2 `bash -n` of the file and of all 149 run
            # blocks of build.yml, the five workflows' YAML, the parsed build.yml against eff7c01 (two run blocks
            # changed), the 14 frozen tables (219 OK); dry runs with a fake xcodebuild on attempt 1's artifact
            # span-shots-app (the R-1 case with a complete retake → used, take 2 kept; the retake short again → take 1
            # kept, a retake-short line; other lines → stop D, not used; a margin → testOldVersionMargins; a shift
            # photo, -again, the margins taken again, status 65, two short, the device already taken → not taken; a
            # turned photo=xcui → skip), and the palette and span-my steps on 1.6's V artifacts with the old and the new
            # file (the same output and ink-steps.txt; with inkp_app before each palette call 63 span-app photos complete,
            # no xcodebuild). After the review: the same dry runs again with the stop-A line and the notice (only those
            # lines changed; the complete, stayed-short and lines-differ cases also under bash -e), palette and span-my
            # the same as with eff7c01's file.
```

## N230 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, §6.4, D0): the same for r17-duo* (duo.yml runs them; 1.7 dispatches duo.yml
      # on r17's commit instead of pushing a branch).
```

## N231 · job build-and-test · next step "Checkout" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1): r17-quick, r17-q-<name> and the work branches r17-w-<name> (D0's r17-w-d0,
      # D1's role branches and r17-w-all) the same way (QUICK and the if: of ui-tests, l10n-shots, blank-paper,
      # span-shots-app, span-shots-my and fixed-rows-shots; by their prefixes with the hyphen, never 'r17' alone, so
      # r17-alt-<name> and r17-plan run all 8 jobs; 'r17-' meets none of the r1x names before it, nor 'r161-...' the
      # r17 terms); the older names stay, r161's too. The mutation branches r17-q-m1-<group> of §5.7 are quick-lane
      # branches too (MUTATIONS is r17-q-m1 alone). r17-plan is never pushed (§6.1's table).
```

## N232 · job build-and-test · next step "Checkout" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §5.7, §6.1): r17-q-m1 the same way (exactly that name; r17-q-m1-<group> is not a
      # mutation branch: it runs the quick lane's classes only).
```

## N233 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §5.4, §6.1): the quick lane (r17-quick, r17-q-*, r17-w-*) also runs the 18 new
      # unit test classes of 1.7, each by its whole name: ItemUpdatedAtTests, ItemSpanTests, ItemHitTests,
      # PaperItemDragControllerTests, ItemHandlesTests, PaperItemsDrawTests, MediaRulesTests, MediaSyncTests,
      # MediaStoreTests, MediaCloudWiringTests, PhotoImportTests, PDFImportTests, MediaExportTests,
      # ItemAccessibilityTests, ItemGateTests, ItemWiringTests, ItemShotTests and MediaSettingsTests (ItemSpanTests
      # is met by the 'SpanTests$' ending already; named all the same). D0 names them before they are written, so the
      # role branches cut from r17 run them in their quick lane; a class not written yet is not found and not run
      # (D0's quick lane finds 1.6.1's classes only). The Kit's new tests (PaperItemTests, PaperItemsTests,
      # DayContentsTests) run with the Kit's own tests, not here. The line of the mutation branch names the
      # contract's §5.7 too.
```

## N234 · job compat-v1-0 · next step "Checkout" · new in 1.7 D0 c2

```text
    # 1.7 (docs/R1_7_CONTRACT.md §6.1) the same way: not on r17-quick, r17-q-* (r17-q-m1-<group> included) and
    # r17-w-*, but on r17-q-m1.
```

## N235 · job span-shots-app · next step "Language photos (iPhone 17; r13, r13-s5c*, r14, r141, r142, r143, r144, r145, r15, r151, r16, r161 and r17 only)" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, gate 4 of §8.1): on r17 too (the step's if:, name and summary heading), so
      # that D0's, D1's and V's full runs take language 60, as 1.6.1's did.
```

## N236 · job build-and-test · next step "Zip the simulator app (1.7)" and "Upload simulator app (1.7)" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, gate 4 of §8.1): N214's two steps (N224's for 1.6.1), renamed for 1.7: on r17
      # only (not the quick lane, the mutation branches, r17-alt-* nor r17-plan), the zip TegakiCalendar-sim-1.7.zip,
      # the notice's title and the artifact tegaki-sim-app-1.7 (kept 3 days). Only r17's build.yml changes: r161's
      # own build.yml keeps "Zip the simulator app (1.6.1)" on r161, so a run of r161 (should 1.6.1 come back from
      # review) still uploads tegaki-sim-app-1.6.1. Everything else of N214 holds as written. Gate 4 reads their
      # outcome, the ::notice:: line and the artifact list, not the job's colour.
```

## N237 · job l10n-shots · next step "Repeat sheet shots (1.6)" and "Upload the repeat sheet shots (1.6)" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N215's two steps run on r17 too (the if: of both is
      # r16, r161 or r17; names, photos, artifact repeat-sheet-screenshots and limits unchanged), so that 1.7's full
      # runs take the 12 repeat sheet photos that must not change (strong difference 0). Not on the quick lane, the
      # mutation branches, r17-alt-* nor r17-plan.
```

## N238 · job l10n-shots · next step "Date rows shots (1.6.1)" and "Upload the date rows shots (1.6.1)" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N226's two steps run on r17 too (the if: of both is
      # r161 or r17; names, tools/ci/date-shots.sh, artifact date-rows-screenshots and limits unchanged), so that
      # 1.7's full runs take the 28 date rows photos that must not change (strong difference 0). Not on the quick
      # lane, the mutation branches, r17-alt-* nor r17-plan.
```

## N239 · job fixed-rows-shots · next step "Date rows UI on an iPad (1.6.1)" and "Upload the date rows UI tests' log on the iPad (1.6.1)" · new in 1.7 D0 c2

```text
      # 1.7 (docs/R1_7_CONTRACT.md §6.1, §5.6, gate 4 of §8.1): N227's two steps run on r17 too (the if: of the step
      # is !cancelled() and r161 or r17, of its log's upload always() and r161 or r17; names, tools/ci/date-rows-ipad.sh,
      # artifact date-rows-ipad and limits unchanged), so that 1.7's full runs pass the iPad's 5 date rows UI tests
      # (§5.6) and keep their log as 1.6.1's did. Not on the quick lane, the mutation branches, r17-alt-* nor
      # r17-plan.
```

## N240 · job build-and-test · next step "1.6.1 tests frozen (1.7)" · new in 1.7 D0 c3

```text
      # 1.7 (docs/R1_7_CONTRACT.md §5.1, §6.1): the 4 test files that 1.6.1 added and the one it rewrote (git diff
      # --name-status 14e51da d4c85e8 -- Tests gives these 5 and nothing else: DateShotTests, EventDateRowsTests and
      # EventDateWiringTests added and EventEditorFormTests changed in TegakiCalendarTests, DateRowsUITests added in
      # TegakiCalendarUITests) are the bytes of 1.6.1's tests, so 1.7's items never pass by weakening 1.6.1's date
      # rows: a test of the table that fails is answered in the code, and a test found wrong stops the work and the
      # contract is changed first (§5.1). 5 rows, each made from the blob with M7D_CONTRACT §5.5's printf line,
      # sorted; made at D0 from the blobs of d4c85e8, the late jump correction on 1.6.1's verified commit ece2f8e (the
      # contract's §1.5 and 0q-113: two of the 5 change with it, before 1.7's code), and checked with shasum -c
      # on the D0 tree (docs/R1_7.md, D0). The
      # older tables stay (224 rows with Compat10's FROZEN.sha256 and DATA_1_1, in 15 steps).
```

## N261 · job span-shots-app · two jobs by a matrix (`strategy` after `# N261`): the iPad mini alone, the other three devices together · its name, `REQUIRED`, the photo step's `env` (the guard's limits), the device loop (after `# N261`), the gates' numbers, the handwriting step's reference tables, two artifact names, the Summary · new in 1.7 (branch r17-w-split)

```text
      # One definition, two jobs: "span-shots (1.3 app)" takes the iPad Air 11-inch, the iPad Pro 13-inch and the iPhone
      # 17 (then the PDF and the languages, on the iPhone); "span-shots (1.3 app, iPad mini)" takes the iPad mini (A17
      # Pro) on iOS 27.0 alone. A device is in the job whose `required` table names it; the steps' text is the same for
      # both.
      # Why: the job was the least stable of the eight. From 12/17 to 12/23 9 of its 18 machines ended without a green
      # job (1,292 of 2,237 min): 4 lost the machine (76 to 178 min in), 3 ran into the step's limit of 140 min (two of
      # them then into the job's), 2 failed in the step (the jobs 110 and 139 min). All 9 in "Shots on four devices",
      # none in the PDF, the gates or the languages. The three whose log can be read, and by docs/R1_6_1.md's record
      # 50630134970's second attempt, stopped in the iPad mini's turn, about 22 % of the step's time; in two of them
      # (50677518462, 51001338929) the devices after it were lost too. GitHub keeps no log of the others.
      # What it gives: a mini that stalls no longer costs the three other devices' photos; a rerun for it is one device
      # (about 22 to 40 min expected, instead of 88 to 190); a lost machine says by the job's name which part it was in;
      # the mini is the first simulator on its machine. As the first one the 11-inch and 13-inch iPads had settled
      # (sim-quiet: chronod and PosterBoard off) in 12 of 12 and 30 of 32 boots, as the second or later in 10 of 21 and
      # 7 of 22. That the same holds for the mini on iOS 27.0 is not shown: it was never the first.
      # What it does not give: fewer counted reruns by itself (a stall of the mini still fails its job and still
      # counts), and no rule of docs/R1_7_CONTRACT.md §8.1 changes. One more machine a run: about 5 min more of machine
      # time and one more chance to get none.
      # Wall time of a run at five macOS jobs at a time, the jobs' times of three green runs, every order of the jobs
      # (min / median / max, min): 50714382836 124/134/138, now 123/134/160; 51158536473 132/139/155, now 132/149/161;
      # 50455455557 139/148/155, now 139/148/169.
      # Looked at and not taken: the languages (14 to 24 min, never failed) or the palette in a job of their own (the
      # mini's stall stays with the other devices); two and two devices (a stall still takes one other device along);
      # fewer simulators alive at once and freeing the finished one (the loop does both already).
      # The same as before: every photo's name and value lines; the limits (step 140 min, job 185 min; one device's
      # guard, N228, in the job of three devices); "Required simulators" and "The simulators used are the table's" are
      # still the other jobs' text, now with this job's own devices.
      # The guard's limits in the mini's job (N228; three matrix values, in the env of "Shots on four devices" alone; the
      # lead's decisions before D0): SG_SET 3600 s for light and for the status bar, each; SG_QUIET_MORE 1800 s for
      # sim-quiet past its own total (2,220 s in all on the first boot); SG_BUDGET_FIRST 5400 s for all of the device's
      # first boot. The other job has 240, 120 and 2100, the script's own defaults, which an empty value gives too. N228
      # set them short because the other devices wait behind a silent one; nothing waits behind the mini here. Before
      # xcodebuild the silences of the three other photo steps ended alone, after 506 to 3,765 s (N260), and in this job
      # the reset and the fresh device did not help the two times the guard stepped in (given up after 1,201 and 965 s: the
      # shutdown and `simctl list` did not answer either). The values cover both: light stopped at 240 s (50677518462), and
      # sim-quiet stopped at 540 s just as its own line came, after 546 s (51001338929). The boot is cut at 900 s and every
      # other call at its limit, as before (the boot in the mini's job at 1,800 s since N263).
      # The reserve (tools/ci/span-guard.sh, SG_RESERVE 900 s): a longer wait goes only as far as 900 s of the budget stay
      # for the reset, or the fresh device, after it, and never below the normal limit (240 s; sim-quiet's total + 120).
      # Without it sim-quiet's 2,000 s and then a silent light used up the budget and the reset was not made; and with
      # the 1,800 s for sim-quiet a reset with less than 1,830 s left would have had no sim-quiet at all ("not made"), where
      # the normal limits pass. Why 900: a reset that answers needs its shutdown and erase (seconds), a boot (72 to 343 s in
      # 12 of the mini's 13 as the second or later on its machine), sim-quiet's 240 and at most 86 s for the two calls;
      # and 900 leaves light its 3,600 s, or nearly: 3,580 after a first boot of 490 s and 430 s of sim-quiet (the iPad Air
      # 11-inch's first boots on a machine took 168 to 601 s, median 450). The reset waits by the same rule: longer only
      # while more than the reserve is left. The fresh device is the last one, so it waits as long as the budget lasts (the
      # last review: with the reserve kept there too, a fresh device that was only slow was cut and the job red with up to
      # 900 s unused). After a light that came back late a silent status bar has its 240 s out of the reserve; the 660 s
      # left then still held a reset with a boot of 340 s (stubs). The reserve is for one try: when the first boot has used
      # its long waits and the reset does not answer either, too little may be left for a fresh device.
      # The boot before the one more run (SG_BUDGET_AGAIN, 1500 s as before) has the normal limits at most, whatever the
      # job sets (SG_SET_AGAIN 240, SG_QUIET_MORE_AGAIN 120, in the script), its reset and fresh device too: with 3,600 s
      # a silent light used up the 1500 s and the reset was not reached there.
      # Who reads the three: `span-guard.sh ready` alone, called by this step alone. `run`, `limit`, `off` and `summary`
      # take their limits as arguments or from SG_SHUT (the dark photos' two calls: 240 s written in the line);
      # tools/ci/device-guard.sh calls `run` and `off` only, in other jobs; tools/ci/ink-photos.sh (the retakes),
      # tools/ci/span-photos.sh and tools/ci/sim-quiet.sh read no SG_ name.
      # Time, inside the step's 140 min and so the job's 185 (the steps before it took 2 to 5 min in the saved runs): the
      # whole budget, the 60 s, a test run cut at its limit and the shutdown, 5,400 + 60 + 1,830 + 120 s, are 124 min; the
      # whole budget, a silent run and a usual one more run about 120 min. Only the whole budget with a late silence and a
      # one more run that needs its whole time too comes to more (about 163 min): the step's limit then ends a device that
      # was red anyway. A mini that boots and then never answers takes about 47 to 90 min instead of about 20 (47 when its
      # shutdown is silent too), and is given up as before; one that never boots 18 to 35 min, as before
      # (33 to 80 since N263; with every call between the boots at its limit 43 before and 88 now).
      # Per job now: the numbers the gates want (pairs 4 + 0, margins 22 + 8, week memos 4 + 0; bands 17 + 4 and palette
      # photos 28 + 5 in the Summary, 21 and 33 together); a number missing in the matrix is empty, so the gate is red;
      # a device in neither table is red by the margins; the handwriting check's reference lines (only this job's
      # devices, or a job would call the other's photos missing and itself blind); env.txt, span-margin.txt,
      # shift-pairs.txt, ink-xcui.tsv and ink-steps.txt; the 600 s of retakes and the step's own stop form B
      # (tools/ci/ink-photos.sh). The whole run's count of short photos is the reader's: now from three Summaries.
      # A device whose palette photos are all missing: with the other devices beside it the handwriting check listed its
      # reference lines as "with no photo"; the mini alone then has no palette photo at all and nothing to list, so that
      # branch is a warning now (the review; no gate counted these photos before or now, the Summary does).
      # Artifacts: two jobs cannot write one name (`overwrite: true` would delete the other job's), so the mini's are
      # span-shots-app-mini (12 photos) and palette-shots-mini (5). span-shots-app has 52 (64 before, with the PDF),
      # palette-shots 28 (33), span-shots-app-languages 60 as before. The job's own files (env.txt, span-margin.txt,
      # shift-pairs.txt, ink-xcui.tsv, ink-retake/ink-steps.txt, span-guard.txt) have the same names in both: a folder
      # each. New reference lines (xcui_ink.py ref) come from both, the prefix (span-shots-app/, palette-shots/) the same.
      # `gh run rerun --failed` takes the red one of the two alone: the green one keeps the photos and the log of its own
      # attempt, and a photo to be taken again in it needs a rerun of its own (`--job`), one attempt more.
      # Checked here (no simulator, no xcodebuild: fake xcrun, simctl, xcodebuild and sim-quiet first in PATH, the real
      # gate tools, /bin/bash 3.2, the photos and lines of the green run 51158536473): the old job against the two new
      # ones, 18 cases. Healthy: 136 files a device writes, the same names and bytes, the lines of the job's own files
      # the same lines, all three jobs green. Red in the old job and in just the right new one: a missing margin photo,
      # a control that is not 0, a missing or a different shift pair, a missing week memo, a failed test, a failed PDF
      # or language run, a device that does not answer, does not boot, is not on the machine or is on another iOS; a
      # gate tool that does not compile: red in both. Green in all: a silent xcodebuild with its one more run, a photo
      # short of handwriting (a warning). When the mini is not on the machine the old job took no photo at all; now the
      # other three devices' are there. Seven breaks of the matrix (a device or a number left out, the loop's line
      # gone): red.
      # The review ran the 18 and 16 more on the corrected file: red and green as in the old job, and red in the right one
      # (both when both fail), but for one case, where the split is stricter: a margin photo too few on the mini and one
      # too many on the 13-inch iPad were 30 together and green; now 7 and 23, both red. Two photos short of handwriting
      # on the mini and two on the 13-inch iPad: the old step wrote a "stop B" line at 4, each new one has 2 and writes
      # none, so stop form B between the two is the reader's sum alone.
      # The guard's limits were checked the same way (span-guard.sh itself, one second for 60 or for 30). Green, no line:
      # sim-quiet that ends after 700 or 2,000 s; light silent for 2,400 or 3,500 s; light for 2,100 s and the status bar
      # for 1,800 s. Green after one reset: light silent for 3,765 s (cut at 3,600); sim-quiet silent on the first boot (cut
      # at 2,220); sim-quiet for 2,000 s, or a boot of 860 s and sim-quiet for 2,150, and then a silent light; light for
      # 3,300 s and then a silent status bar; in the boot before the one more run a silent light, status bar or sim-quiet.
      # Green with the fresh device: the first boot and then the shutdown or the erase silent, also when the fresh one's
      # light takes 1,366 s or its sim-quiet 480 s (red before the last review). Red: a mini that boots and never answers,
      # after 47 to 90 min, and in the boot before the one more run inside its 1500 s. The 13-inch iPad in the other job:
      # cut at 240 and 540 s as before. The 34 cases above again: the same reds and greens.
      # The last review ran the script with a clock of its own (the made-up seconds are added, nothing waits) on 2,100
      # devices with random times for every call, many of them silent. With the normal limits (the other job), and in the
      # boot before the one more run with the mini's three values, every call, limit, line and verdict was that of the
      # script before the longer limits, 2,100 of 2,100. On the mini's first boot the longer limits got 1,685 ready, the
      # normal limits and 2100 s 1,018; 13 of these 1,018 were not ready with the longer ones: in 12 the reset failed too,
      # in one it needed 1,190 s.
      # Not shown without a run: the two jobs on GitHub's machines, whether the mini stalls less when it is alone, its
      # first boot there within N228's 900 s, and the name GitHub shows for the job on a branch that skips it.
```

## N262 · jobs build-and-test, blank-paper, span-shots-app, span-shots-my, and ja-baseline.yml · in step "Required simulators (1.4)": the line `ipadmini|iPad mini (A17 Pro)|27.0` of the table → `27.2`, and before `xcrun simctl list -j` a new line `bash tools/ci/make-simulator.sh "$RUNNER_TEMP/required-simulators.txt" ipadmini    # N262` · 2026-12-24 (docs/M7D_CONTRACT.md §3.2)

```text
          # The iPad mini (A17 Pro) moves from iOS 27.0 to iOS 27.2, the system of every other device of the photos. Why:
          # it was the only one on 27.0, and on the runner image 20261216.0451 that runtime is mounted another way and its
          # simulators hang (actions/runner-images issues 15374 and 15553, the fix 15580 not merged on 2026-12-24). In our
          # logs 12 of 39 turns of the mini took 30 min or more on that image, 0 of 199 before; no other device got slower.
          # The image has no ready-made iPad mini (A17 Pro) on 27.2, only an iPad mini (A20 Pro). So the step makes it:
          # tools/ci/make-simulator.sh, `simctl create` with the same name, device type and the runtime of the table
          # (120 s, one retry), nothing when it is there. The model, its 744 x 1133 pt and its pixels stay, so the photos
          # keep their names and sizes. The system in them is 27.2's: photos of the mini are compared only with photos of it on
          # 27.2 (docs/M7D_CONTRACT.md §3.5). The mini's lines of tools/shots/ink_ref*.tsv come from 27.0; whether every
          # one of them still fits is seen in the first run (the check asks for lost handwriting, not for equal pixels).
          # The line stands in the jobs whose table can hold the mini. In span-shots-app of 1.7 (N261) both jobs have it;
          # without an ipadmini line in the table the script does nothing and prints nothing.
          # What reads the device afterwards needs no change: the pickers take the UDID the step resolved (its table first),
          # "The simulators used are the table's" compares the name, runtime and build with it, span-guard.sh makes its fresh
          # device with the mini's own name, type and runtime. The mini on 27.0 stays on the image, unused.
          # First boot: the image's ready-made devices were never booted either (bootstatus writes "Waiting on Data
          # Migration" at their first boots, 9-30 s of it in runs 51158536473 and 51254629905), so a device just made is the
          # same case: SG_BOOT1 900 s (span-guard.sh; a job's first boot on 27.2 took 282 s in run 51158536473, about 490 s
          # in 1.6.1's D1), the turn limits of device-guard.sh and sim-quiet's totals stay as they are.
          # Checked here with a stand-in simctl and the step as written in all five jobs: made; there already; two of the
          # name; one not available; no runtime 27.2, or not available, or under another identifier (27.2.1); no such device
          # type; create that fails or hangs once or twice, that hangs but made it, that says 0 and made nothing; list that
          # hangs, fails or writes no JSON once and twice. Not run on GitHub's machines yet: the first run that uses it shows
          # it in the step's log, "make simulator: ipadmini ... made: <udid>".
```

## N263 · job span-shots-app · the matrix (new value `sg_boot_more`) and the `env` of step "Shots on four devices (SpanShotsUITests)" (after `# N263`: `SG_BOOT_MORE`) · and tools/ci/span-guard.sh: longer boots, one line a boot · new in 1.7 D1

```text
      # The iPad mini's own job (N261) makes its device new (N262) and boots it as the first simulator of that runner. In
      # D0's run 51603011194 that boot took about 588 s of the guard's 900 (N228); a reset or a fresh device had 600. The
      # job's longer waits (N261) are for sim-quiet, light and the status bar and did not cover the boot: on a runner 1.55
      # times slower the first boot would have been cut at 900 s with nothing wrong in it. That alone is not a red job: a
      # later boot on the same runner is mostly much faster (the mini as the second or later: 72 to 343 s in 12 of 13,
      # N261), so the reset would mostly have got it ready, with two "span guard: " lines. Red, after 36 min, only if
      # the boots after the reset and of the fresh device had been as slow as the first (600 s each).
      # SG_BOOT_MORE: seconds more for every boot of the job's first `ready`: 900 in the mini's job, so 1,800 s for its
      # first boot and 1,500 s for the boot after a reset or of a fresh device; 0 (the script's default, an empty value
      # too) in the other job. So a runner up to 3 times slower than D0's gets its mini ready without a reset.
      # Which jobs: only this one has a device just made as its first. In the other job the iPad Air 11-inch comes first, of
      # the runner's image but never booted either: 168 to 601 s (N261) of the same 900, so no more room than the mini had;
      # its budget is 2,100 s because two devices wait behind it, so it stays as it was. In build-and-test, blank-paper,
      # span-shots-my and ja-baseline.yml the mini boots third or later (73 s in ja-baseline's run 51590469578), and there
      # no boot has a limit of its own: the device's turn has one (N260; in ja-baseline.yml only the step and the job).
      # The rules of N261 hold for the boot too: longer only as far as SG_RESERVE (900 s) of the budget stays for what
      # comes after it, never below 900 / 600 s; the fresh device, the last one, up to all that is left. So after a light
      # that was silent for its 3,600 s the reset's boot still has 600 s. The boot before the one more run ("again") has
      # 600 s as before, whatever the job sets: that device has booted on this runner already.
      # Time: the budget of the first `ready` stays 5,400 s, so no sum of N261 moves: all of the budget, the 60 s, a test
      # run cut at its limit and the shutdown, 5,400 + 60 + 1,830 + 120 = 7,410 s, are 124 of the step's 140 min (127 with
      # the step's own two or three `simctl list` around it at their limit, 60 s each); with the steps around it (5 min
      # before and 1 after in D0's run) 130 (133) of the job's 185, and 146 when the step's own limit ends it. Three boots cut, with every call between them at its limit: 1,800 + 120 + 180 + 1,500 + 60 + 120 + 1,500
      # = 5,280 s. So a mini that never boots is given up after 33 to 88 min (18 to 43 before); nothing waits behind it in
      # its job.
      # The line: every boot the guard makes, in both jobs, prints "boot: <label> took <n> s (limit <m> s)", with
      # ", stopped" or ", bootstatus ended with <status>" after it when it failed; <label> is the device's id, with
      # -again, -reset or -fresh. It is in the job's log alone, not in span-guard.txt, so "span guard: " lines stay 0 when
      # every simulator answered. Before, the time was a subtraction from the "sim quiet:" line.
      # A value that is no whole number of seconds (or has more than five digits) counts as 0 and prints one "span guard:"
      # line; a too large one (99999) gives the first boot 4,500 s, the budget less the reserve.
      # Checked here (no simulator; the stand-ins of N261: a clock of its own for the script, and the step as written with
      # one second for 60). 900 devices with random times for every call, many of them silent: with 0, with an empty
      # value, and in the boot before the one more run with 900, every call, limit, line and verdict was that of the
      # script before, 900 of 900 each; the mini's first boot with 900 got 806 ready, before 775. 9 of these 775 were not
      # ready any more: in each of them the reset failed too, and the longer first try had used what the fresh device
      # needed. 9,363 boots gave 9,363 lines. The step: boots of 588, 1,200 and 1,700 s green with no "span guard: " line;
      # a boot that never ends cut at 1,800 s, then green after a reset that boots in 588 or 1,200 s, or with a fresh
      # device; the iPad Air 11-inch in the other job cut at 900 s as before; the cases of N261 as before.
      # Not shown without a run: how long the mini boots on the next runner.
```

## N265 · job build-and-test · next step "Run unit tests on the simulator" (after `# N265`) · new in 1.7 (the wide erase)

```text
      # 1.7 (the wide erase): the quick lane also names EraserWayTests, InkLedgerWayTests and InkCanvasEraserWayTests,
      # each by its whole name (InkLedgerSpanTests and InkCanvasSpanTests, which hold the old rule, are met by "SpanTests"
      # already; InkLedgerTests, the one page's, runs in the full lane as before). The lane finds 141 classes, 138 before.
      # WideEraseUITests (4 tests: day, week, month, year) runs in the iPhone's UI test step with every UI test class; that
      # step's grep of its log (N249) also takes "wide-erase UI:". With the name of the step under N28, build.yml is
      # 334,117 -> 334,207 B.
```

## N241 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §5.4, §6.1; the contract's fifth edition): the quick lane also names the 6 app
      # unit test classes of 1.7 that D0's 18 (N233) did not: ExportBuilderItemsTests, MediaStoreImageSourceTests,
      # PasteMenuTests, ItemPreviewTests and ItemViewWiringTests (G's, §5.4's fifth edition) and LabelSheetTests (the
      # label sheet's, found in the tests as written; not in §5.4's list), each by its whole name. So the 24 test
      # classes that 1.7 adds to Tests/TegakiCalendarTests all run in the quick lane: on the integrated tree the
      # lane finds 137 classes, 1.6.1's 113 and 1.7's 24, of the app's 167 (143 before 1.7). Every class 1.6.1's
      # lane found is still found; no other class name is met.
      # 1.7 (the contract's ninth edition, §5.4): the lane also names PaperEventsOnItemsTests, by its whole name
      # (the tests of the events drawn over the items, written after the lines above).
```

## N266 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.7 D1 (the calendar of an event changed in its sheet)

```text
      # 1.7 D1 (the owner's request of 2026-12-25; docs/R1_7_CONTRACT.md §5.4): the quick lane also names
      # EventCalendarMoveTests, by its whole name (the pattern does not meet it otherwise). It is the one app unit test
      # class this change adds: the lane finds 142 classes of the app's 172 (141 of 171 before it). Every class the lane
      # found is still found; no other class name is met. The UI test class it adds, EventCalendarUITests, runs on the
      # iPhone in the job ui-tests with every UI test class; there is no step of its own on an iPad.
      # build.yml: 334,207 -> 334,243 B.
```

## N267 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.7 D1 (a repeating event changed between timed and all-day; the undo of a moved occurrence; the alarms of a copy)

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §5.4): the quick lane also names EventDayTurnTests, EventMovedOccurrenceTests and
      # 1.6.2's EventAlarmCopyTests, by their whole names (the pattern does not meet them otherwise). They are the three
      # app unit test classes this change adds: the lane finds 145 classes of the app's 175 (142 of 172 before it).
      # Every class the lane found is still found; no other class name is met. There is no new UI test class.
      # build.yml: 334,243 -> 334,320 B.
      # On the tree before N270 the numbers are 146 of 176: WindowFeedSpanTests came in after the lines above, and the
      # lane meets it by its name ("SpanTests"), with no change of build.yml.
```

## N270 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.7 after D1 (the mends of pictures and drawing)

```text
      # 1.7 after D1 (docs/R1_7_CONTRACT.md §5.4): the quick lane also names ItemInkStillTests, PictureWorkTests,
      # PaperItemFrameTests, PaperItemsOpeningTests and MediaScanItemsTests, by their whole names (the pattern does not
      # meet them otherwise). They are the five app unit test classes this change adds (30 tests, about 12 s together on a
      # local simulator): the lane finds 151 classes of the app's 181 (146 of 176 before it). Every class the lane found
      # is still found; no other class name is met. There is no new UI test class.
      # build.yml: 334,333 -> 334,444 B.
```

## N242 · job build-and-test · next step "Test TegakiKit (macOS)" (new step "The compat-span-17 fixtures the Kit writes (after a failed KitChecks)") · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §4.2): N21's and N22's way for the compat-span-17 fixtures (the 8 pages with
      # 1.7's items and MANIFEST, TegakiKit/Tests/Fixtures/compat-span-17): only after a failure (if: failure(),
      # continue-on-error: true), and only when kitchecks.log has a line "FAIL: compat-span-17" (N21's grep
      # 'compat-span[: ]' does not meet it), KitChecks writes the fixtures as it makes them
      # (--write-compat-span-17 shots/fixtures/compat-span-17) for the artifact screenshots, to read the difference
      # with the committed ones. The bash is tools/ci/compat-17.sh after-kitchecks (§6.2's size); it always ends 0.
```

## N243 · job build-and-test · next step "1.7 fixtures frozen (1.7)" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §4.2, §5.1, §6.1): the last of the frozen steps. tools/span/FIXTURES_1_7.sha256
      # (9 rows: compat-span-17's MANIFEST and its 8 fixtures, the bytes role K made on r17-w-kit, the same on the
      # integrated tree; LC_ALL=C order of the paths) is checked with shasum -a 256 -c, and
      # tools/ci/compat-17.sh folder sees that the folder holds those files and no other (git ls-files, as N36's
      # step for FIXTURES_1_4_3). The fixtures come with the Kit's branch: on role C's branch alone this step
      # fails, so that branch is not pushed by itself. So the
      # compat checks of every version read the fixtures that were frozen: a fixture found wrong stops the work and
      # the contract is changed first, with the table made again before (§4.2, §5.1). The frozen tables are now 233
      # rows in 16 steps with Compat10's FROZEN.sha256 and DATA_1_1 (224 in 15 before).
```

## N244 · job compat-v1-0 · next step "The compat-span-17 fixtures written by the Kit, checked and of the Monday shape into the compat11 folder (1.7)" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §4.2, §6.1 (a) and (b), 0q-35, 0q-75): before the real 1.0 runs (N82).
      # (a) The committed fixtures are checked with tools/span/FIXTURES_1_7.sha256, KitChecks writes them again
      # (--write-compat-span-17 into $RUNNER_TEMP/compat-span-17-written, after N79 built it) and the written files
      # are the table's bytes and only the table's files; every read of this job then reads the committed folder.
      # (b) The rows of shape monday of its MANIFEST (6; fixtures 2 and 4 are of shape sunday and stay out) are
      # copied into $RUNNER_TEMP/compat11 in N81's form (no name may already be there), so the real 1.0
      # (tools/compat10/run.sh, N82) reads them, its real N 17 x 6 = 102 higher (N246 checks it), and so does
      # Real10LedgerTests, which reads every page of the folder as for compat-span and compat-span-143 (its file is
      # not changed). The bash is tools/ci/compat-17.sh fixtures (§6.2's size).
```

## N245 · job compat-v1-0 · two places: steps "1.2.3's ledger and sync on the compat-span fixtures (Real123LedgerTests)" and "1.3's ledger and sync on the compat-span fixtures (Real13LedgerTests)", a new line `TEST_RUNNER_TEGAKI_COMPAT_SPAN_17_FIXTURES=…` after `TEST_RUNNER_TEGAKI_COMPAT_SPAN_FIXTURES=…` · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §4.2, §6.1): Real123LedgerTests and Real13LedgerTests also read compat-span-17
      # (TEGAKI_COMPAT_SPAN_17_FIXTURES, the committed folder, as compat-span-143 since 1.4.3). Role K made both
      # tests fail without the variable (XCTFail), so it is set in the same steps, no new step. Their test counts
      # are unchanged (Real13LedgerTests still 5, the line "Executed 5 tests, with 0 failures" stays); their first
      # run is D1's full run.
```

## N246 · job compat-v1-0 · next step "The compat-span-17 fixtures on the real 1.0, <1.1.1>, 1.2.3 and 1.3 (span-compat and real N, 1.7)" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §4.2, §5.6, §6.1 (c), 0q-75): after N89, so every old TegakiKit is taken out.
      # The real 1.0 ran at least tools/compat-span/EXPECTED_MIN + 17 x (the Monday rows of compat-span-143 and of
      # compat-span-17) checks (N82's log; N84 only counts compat-span-143's), and tools/span-compat/run.sh reads
      # compat-span-17 with v10, v11, v123 and v13 (each one's real TegakiKit, as N88 and N89). Each Probe's last
      # line ("span-compat 1.2.3 (43fe366): 142 checks, 0 failed": the version as released) goes to the log and
      # the Summary beside role K's local count (v10 140, v11 140, v123 142, v13 158), for D1's full run to read;
      # another count with 0 failed is a warning, a failure or no count line fails the step. Rehearsed on the
      # integrated tree (role C, no simulator): real N 852, 750 without compat-span-17 (+102), the four counts
      # K's. The bash is tools/ci/compat-17.sh read (§6.2's size).
```

## N247 · job l10n-shots · next step "Item shots (1.7)" and "Upload the item shots (1.7)" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §3.15, §6.1, §6.5, 0q-31, 0q-42): on r17 only (not the quick lane, the mutation
      # branches, r17-alt-* nor r17-plan; r161 and its branches never), the photos, the PDF and the text labels of
      # screenshot mode's --screenshot-items <set> (drawn in code at launch: nobody's photo, nothing from a file)
      # on the job's two devices (ipad13 and iphone, the UDIDs of "Required simulators"): ja, en and de x month,
      # week, day, selected, label-sheet and pdf-pages (36), ja x missing and settings (4; settings with
      # --screenshot-sheet sync so that 「写真と PDF」 under 「同期」 is in view, the fifth edition's form, unconfirmed
      # before these photos) and pseudo (-AppleLanguages (en) -NSDoubleLocalizedStrings YES) x label-sheet (2): 42
      # photos, shots/items/<lang>/<id>-portrait-items-<set>.png, all on February 2028 (--screenshot-month 2028-02,
      # the page of each set's kind), uploaded as their own artifact item-screenshots (7 days) by the second step.
      # Light only. ja is the job's JA_ARGS, en and de their region with --screenshot-week-start auto, as N226.
      # The bash is tools/ci/item-shots.sh (its head says the rest; `bash tools/ci/item-shots.sh --dry-run` lists
      # the 42 names and their launch arguments without a simulator): the step holds only the call (§6.2's size).
      # It is N226's form: after "Upload the date rows shots (1.6.1)", so a failure or a hang here loses no l10n,
      # repeat or date rows photo; shots/l10n, shots/repeat, shots/date and build-and-test's J-4 photos are not
      # touched. Each device is booted again, quieted (one more "sim quiet: <id>-items" line per device, N204),
      # set light with the 9:41 status bar and given the app of build/DerivedData again; a 45 s first launch, then
      # one launch of 15 s per photo (3 s more than the date rows: the set's bodies are drawn and stored at launch).
      # The handwriting of each photo is checked with ink_read into shots/items/ink.txt and never taken again.
      # shots/items/photos.txt has a line per expected photo (ok or missing), one per other photo (not expected)
      # and the count line "item-shots: <n> of 42 photos"; the app's crash reports go to shots/items/crash/. A count
      # other than 42 is a warning; the Summary has the count, ink.txt's lines and what to look at by eye (§6.5: the
      # lead's first reading makes the first baseline). Both steps have continue-on-error: true, the photo step
      # timeout-minutes: 50 (§6.1; about 20-26 min: per device a boot, sim-quiet.sh with 120 s, the install, 45 s,
      # then 21 launches of about 19 s) and the upload 10, so they never turn the job red. The job's limit stays
      # 215 (§6.1: D1's full run measures it; only room under 60 min raises it, with a note). By the sum of the
      # steps' limits (N216's way) the job's worst case is now 215 + 115.
```

## N248 · job fixed-rows-shots · next step "Items UI on an iPad (1.7)" and "Upload the items UI tests' log on the iPad (1.7)" · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §5.5, §5.6, §6.1): on r17 only (the class is 1.7's; not the quick lane, the
      # mutation branches, r17-alt-* nor r17-plan; r161 and its branches never), ItemsUITests on the 13-inch iPad
      # (the UDID of "Required simulators"' ipad13), in the form of N227's "Date rows UI on an iPad (1.6.1)": the
      # iPad alone, a new boot, quieted (one more "sim quiet: ipad13-items" line, N204), light, the 9:41 status bar,
      # the banner's 60 s, then xcodebuild test-without-building of build/FixedRowsData (the job's
      # build-for-testing, which builds every UI test class) with -only-testing:TegakiCalendarUITests/ItemsUITests,
      # no retry (§5.5: a failure is answered in the test), its result bundle build/items-ipad.xcresult. On the
      # iPhone the class runs in ui-tests with every UI test class, so no step is added there.
      # The bash is tools/ci/items-ipad.sh (date-rows-ipad.sh with the class, the folder and the words changed; §6.2's
      # size). It fails the step, and so the job, when a test failed, xcodebuild did not end with 0 or no test passed
      # (the class not there, or every case skipped), as N227's; its line "items UI (13-inch iPad): <p> passed, <s>
      # skipped, <f> failed (xcodebuild <status>), <n> s with the boot" is shots/items-ipad/result.txt and the
      # step's Summary (§5.6's estimate: 7 on the iPad since the label sheet's test, 6 before it; V declares the
      # number). After "Upload the date rows UI tests' log on the iPad (1.6.1)", so the steps of 1.5 and 1.6.1 run
      # and read as before; if: !cancelled(), so it runs when an earlier step failed. timeout-minutes: 30 (§6.1;
      # about 9-11 min: the boot, sim-quiet.sh with 240 s, 60 s, 7 tests; the 7th took 37 s on a local iPad). The
      # second step uploads shots/items-ipad (the log, the app's output from the result bundle, the tests'
      # screenshots, crash reports and result.txt) as the artifact items-ipad (7 days), if: always() on r17 as
      # N227's upload (a cancelled job keeps its log), continue-on-error: true, timeout-minutes: 10. The job's limit
      # stays 190 (§6.1: D1's full run measures it).
```

## N249 · job ui-tests · step "UI tests on an iPhone (the year page's tap, 1.0.1)": its grep of the log (after `# N249`) · new in 1.7 D1

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §5.5, §6.4): ItemsUITests runs here with every UI test class (N248's head), so the
      # step's grep of the log also takes "items UI:" (ItemsUITests' step lines; it takes DuoItemsUITests' "duo items UI:"
      # too, though both of that class skip on the iPhone 17), as 1.6.1 gave it "date-rows UI:" (N227). One line, no
      # other change.
```

## N250 · job build-and-test · two places: steps "Run KitChecks (macOS)" and "Test TegakiKit (macOS)", a new line `continue-on-error: ${{ startsWith(github.ref_name, 'r17-q-m1') }}` after `- name:` · new in 1.7 D1 (D1c's mutation branches)

```text
      # 1.7 D1 (docs/R1_7_CONTRACT.md §5.7, §6.1; the lead's decision 1 after the D1c preparation, wiring c2): on the
      # mutation branches only (names that start with 'r17-q-m1': r17-q-m1 and r17-q-m1-<group> of §5.7), a red
      # KitChecks or swift test no longer stops the job. All 10 rows of group a and RI-1 of group e turn a Kit step
      # red, and the steps after the Kit ("Build for the iOS Simulator", "Run unit tests on the simulator", and
      # "Test TegakiKit (macOS)" itself after a red KitChecks) have the default success(), so without this
      # r17-q-m1-a, r17-q-m1-e and r17-q-m1 would run no app unit test. On those branches the two steps end green
      # (and so does the job when only the Kit failed): the Kit side is read from the log (KitChecks' "FAIL:" lines
      # and swift test's failed test names), and the local per-row Kit measurements are the authority for the Kit
      # (group a's tree cannot show the union: RI-3 stops the Kit test bundle at PaperItemTests.swift:340, RI-3 and
      # RI-6 stop KitChecks at PaperItemChecks.swift:258). The three steps "... (after a failed KitChecks)" (N21,
      # N22, N242, if: failure()) do not run there after a red KitChecks; the mutation branches need no fixtures.
      # Every other name gives false, so r17, r17-quick, r17-q-<name>, r17-w-<name>, r17-alt-<name> and r17-plan keep
      # both steps as before (a red Kit step fails the job and the steps after it do not run); r161's and main's own
      # build.yml are not touched. Evaluated locally (eval_ifs with continue-on-error, 22 names): only the names
      # starting with r17-q-m1 give true, and no if:, env value or trigger of any job or step changes.
```

## N268 · job build-and-test · next step "Run KitChecks (macOS)" (after `# N250`): the threshold in its line "KitChecks count: …" and in its `test … -ge` · new in 1.7 after D1

```text
      # 1.7 after D1 (docs/R1_7_CONTRACT.md §5.6; docs/R1_7.md, the section on D1): the threshold goes from 43084 (N20's
      # last lines: 1.5's count 43134 minus 50) to 43456. 1.7's Kit part (the paper items, PaperItemChecks.swift and
      # CompatSpan17Fixtures.swift) adds one section of 372 checks, so the count is 43506: counted on a Mac and in D1's
      # full run (build.yml 51867898238, 7b73a271). 43506 minus 50, as before: anything below it means a section or a
      # fixture went missing. D1 itself ran with the old number, so its green did not say that the new section was there;
      # its log does ("372 checks in this section"). Two places in the step, the same number in both; no tool and no
      # other workflow holds it. A tree without 1.7's Kit part (43134) is below it.
      # build.yml: + 13 B (the line `# N268`; the two numbers are as long as before).
```

## N269 · job compat-v1-0 · a new last step "Repeating events on the calendar store of iOS 26 (1.7)", after "1.3's ledger and sync on the compat-span fixtures (Real13LedgerTests)" · new in 1.7 before V

```text
      # 1.7 before V (docs/R1_7_CONTRACT.md §10 R31, §12.1 52): 1.7 reads a repeating event before it commits it
      # (EventDayTurn, EventCalendarMove), and what it reads there was measured on iOS 27.2 and 27.3 only. The app runs from
      # iOS 17 on. No CI job could tell: the app's unit tests run on iOS 27.2 alone (the image xcode-27 has 27.0, 27.1 and
      # 27.2), and their host has no calendar access, so a fake writer stands in for the store.
      # tools/ci/old-ios-events.sh builds a small app of its own with this job's Xcode 26.6 (the whole app needs the SDK of
      # iOS 27) from the app's files that write events, runs 44 scenes in Tokyo, New York and London with calendar access
      # on the iPad this job has used already (iOS 26.5), and compares the list with tools/ci/old-ios-events/ios27.txt, the
      # same list made on a Mac on iOS 27.2 and 27.3. The list goes to the log and, where it differs, to the Summary.
      # Not a gate: continue-on-error, so the job stays green and span-shots-my and fixed-rows-shots, which need it, run.
      # A difference is read by the lead (docs/R1_7_CONTRACT.md §12.1 52). Not covered: iOS 17 (on no image), 18 (macos-15).
      # Time: the job took 20 of its 65 minutes in the last two full runs; the step has 15 (on a Mac the script took 39 to
      # 110 s, two runs on 27.2 and two on 27.3, all with the same 135 lines). No new job.
      # build.yml: 334,444 -> 334,632 B.
```

## N300 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, §6.4): the same for r18-duo* (duo.yml runs them; 1.8 dispatches duo.yml on
      # r18's commit at D1c and V instead of pushing a branch).
```

## N301 · job build-and-test · next step "Checkout" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1): r18-quick, r18-q-<name> and the work branches r18-w-<name> (r18-w-d0, the role
      # branches and r18-w-all) the same way (QUICK and the if: of ui-tests, l10n-shots, blank-paper, span-shots-app,
      # span-shots-my and fixed-rows-shots; by their prefixes with the hyphen, never 'r18' alone, so r18-alt-<name> and
      # r18-plan run every job; no r1x term before it meets an 'r18-' name, nor an r18 term an 'r17-' or 'r161-' one);
      # the older names stay. The mutation branches r18-q-m1-<group> of §5.7 are quick-lane branches too (MUTATIONS is
      # r18-q-m1 alone). r18-plan is never pushed by itself (§6.1's table).
```

## N302 · job build-and-test · next step "Checkout" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.7, §6.1): r18-q-m1 the same way (exactly that name; r18-q-m1-<group> is not a
      # mutation branch here: it runs the quick lane's classes only).
```

## N303 · job build-and-test · two places: steps "Run KitChecks (macOS)" and "Test TegakiKit (macOS)", their `continue-on-error` `|| startsWith(github.ref_name, 'r18-q-m1')` · new in 1.8 D0 (D1c's mutation branches)

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.7): N250's continue-on-error on r18-q-m1 and r18-q-m1-<group> too: a Kit mutation
      # (KitChecks or a Kit test red) must not stop the job before the app's classes of the same group are read. Every
      # other name, r18 among them, still stops there. Not in §6.1's table (reported to the lead).
```

## N304 · job build-and-test · next step "1.7 tests frozen (1.8)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.1, §6.1): the test files that 1.7 added (git diff --name-status <1.6.1's verified
      # commit> <1.7's> -- Tests TegakiKit/Tests TegakiKit/Sources/KitChecks, without TegakiKit/Tests/Fixtures, which
      # FIXTURES_1_7 holds, and without KitChecks/main.swift, which every version adds a section to) are the bytes of
      # 1.7's tests, so 1.8's relief never passes by weakening 1.7's items: a test of the table that fails is answered in
      # the code, and a test found wrong stops the work and the contract is changed first (§5.1). Each row is made from
      # the blob with M7D_CONTRACT §5.5's printf line, LC_ALL=C order of the paths, by a tool, never by hand. A file 1.7
      # changed that is a row of an older table is not put here: that table's row is made again (the tool names it).
      # The older tables stay.
      # Until 1.7's V the table is provisional: it is of 1.7's code before its last fixes. In S0 it is made again from 1.7's
      # verified commit, and with it the older tables' rows, tools/l10n/ja-baseline-ref-1.8.txt and KitChecks' threshold
      # (N278). The two rows of TESTS_1_6_1 that 1.7 changed (EventDateRowsTests, EventDateWiringTests) are made again in
      # 1.7's own D0, never here: the tool stops when 1.7's commit has no TESTS_1_6_1.sha256.
```

## N305 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.4, §6.1): the quick lane (r18-quick, r18-q-*, r18-w-*) also runs the app's new unit
      # test classes of 1.8, each by its whole name.
      # Named before every one of them is on the branch: a class not there yet is not found and not run. The
      # Kit's new classes run with the Kit's own tests, not here. The line of the mutation branch names the contract's §5.7
      # too. The 57 names:
      # AllDayInkCanvasTests, BandBarSpokenTests, BandBarsPlaceTests, BandInkFrameTests, BandInkPDFTests,
      # BandInkPathsTests, BandInkSessionTests, BandInkWiringTests, BandRestoreBookTests, BandRestorePathsTests,
      # BandRestoreTests, CardChromeTests, CardHeadingsTests, CardHostedFormTests, CardInDarkTests, CardInkPageTests,
      # CardItemsTests, CardLookTests, CardMarginCanvasTests, CardOtherPagesTests, CardPlaceTests,
      # CardScrollViewTests, DayAccessibilityTests, DayCardModelTests, EventCardFactsTests, EventCardKeysTests,
      # EventCardModelTests, FlipCardHostTests, FlipCardTreeTests, FlipPrebuildTests, HeaderSwipeUpTests,
      # MapPlaceWordsTests, PencilRecencyTests, ReliefBounceTests, ReliefCardGlueTests, ReliefDayIndexTests,
      # ReliefDefaultPixelsDeskTests, ReliefDefaultPixelsTests, ReliefHeadingTests, ReliefHeldFlipTests,
      # ReliefHitTests, ReliefLiftTests, ReliefPaperTests, ReliefScenarioTests, ReliefSettingsTests, ReliefShotsTests,
      # ReliefSinkTests, ReliefTapTests, ReliefTipTests, ReliefWiringTests, ReliefWordsTests, ScreenUndoCanvasTests,
      # ScreenUndoLineTests, SlabTurnTests, SurfaceUndoOrderTests, WritingHoldTests and YearSummaryTests.
```

## N306 · job build-and-test · next step "Zip the simulator app (1.8)" and "Upload simulator app (1.8)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, gate 4 of §8.1): N236's two steps, renamed for 1.8: on r18 only (not the quick
      # lane, the mutation branches, r18-alt-* nor r18-plan), the zip TegakiCalendar-sim-1.8.zip, the notice's title and
      # the artifact tegaki-sim-app-1.8 (kept 3 days). Only r18's build.yml changes: r17's own build.yml keeps "Zip the
      # simulator app (1.7)" on r17, so a run of r17 (should 1.7 come back from review) still uploads its zip.
```

## N307 · job compat-v1-0 · next step "Checkout" · new in 1.8 D0

```text
    # 1.8 (docs/R1_8_CONTRACT.md §6.1) the same way: not on r18-quick, r18-q-* (r18-q-m1-<group> included) and r18-w-*, but
    # on r18-q-m1.
```

## N308 · job l10n-shots · next step "Repeat sheet shots (1.6)" and "Upload the repeat sheet shots (1.6)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N237's two steps run on r18 too (names, photos, artifact
      # and limits unchanged): the 12 repeat sheet photos must not change (no --screenshot-relief: 1.7's drawing). Not on
      # the quick lane, the mutation branches, r18-alt-* nor r18-plan.
```

## N309 · job l10n-shots · next step "Date rows shots (1.6.1)" and "Upload the date rows shots (1.6.1)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N238's two steps run on r18 too: the 28 date rows photos
      # must not change. Not on the quick lane, the mutation branches, r18-alt-* nor r18-plan.
```

## N310 · job fixed-rows-shots · next step "Date rows UI on an iPad (1.6.1)" and "Upload the date rows UI tests' log on the iPad (1.6.1)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.6, §6.1): N239's two steps run on r18 too, so that 1.8's full runs pass the iPad's 5
      # date rows UI tests and keep their log as 1.7's did (§5.6's column of 1.7's V; §6.1's table does not name these two
      # steps, which was reported to the lead). Not on the quick lane, the mutation branches, r18-alt-* nor r18-plan.
```

## N311 · job l10n-shots · next step "Item shots (1.7)" and "Upload the item shots (1.7)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, §6.5, gate 4 of §8.1): N247's two steps run on r18 too (tools/ci/item-shots.sh, the
      # artifact item-screenshots and the limits unchanged): 1.7's 42 photos must not change. Not on the quick lane, the
      # mutation branches, r18-alt-* nor r18-plan.
```

## N312 · job fixed-rows-shots · next step "Items UI on an iPad (1.7)" and "Upload the items UI tests' log on the iPad (1.7)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §5.6, §6.1): N248's two steps run on r18 too, so that 1.8's full runs pass 1.7's items UI
      # tests on the iPad and keep their log (§5.6's column of 1.7's V; §6.1's table does not name these two steps, which
      # was reported to the lead). Not on the quick lane, the mutation branches, r18-alt-* nor r18-plan.
```

## N313 · job span-shots-app · next step "Language photos (iPhone 17; …, r161, r17 and r18 only)" · new in 1.8 D0

```text
      # 1.8 (docs/R1_8_CONTRACT.md §6.1, gate 4 of §8.1): on r18 too (the step's if:, name and summary heading), so that
      # D0's, D1's and V's full runs take language 60, as 1.7's did.
```

## N314 · job build-and-test · next step "1.8 fixtures frozen (1.8)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.1, §5.4, §6.1): the last of the frozen steps, N243's form.
      # tools/span/FIXTURES_1_8.sha256 (5 rows: compat-relief's MANIFEST and its 4 pages, one of each id 1.8 adds) is
      # checked with shasum -a 256 -c, and tools/ci/compat-18.sh folder sees that the folder holds those files and no
      # other. The fixtures come with the Kit's part: on a branch without it this step fails, so such a branch is not
      # pushed by itself. A fixture found wrong stops the work and the contract is changed first.
```

## N315 · job build-and-test · next step "Test TegakiKit (macOS)" (new step "The compat-relief fixtures the Kit writes (after a failed KitChecks)") · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.4): N242's way for the compat-relief fixtures: only after a failure, and only when
      # kitchecks.log has a line "FAIL: compat-relief", KitChecks writes them as it makes them (--write-compat-relief
      # shots/fixtures/compat-relief) for the artifact screenshots. tools/ci/compat-18.sh after-kitchecks always ends 0.
```

## N316 · job build-and-test · next step "Run KitChecks (macOS)" (its threshold) · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.6): the threshold is the number of checks of the tree of 1.8 on 1.7's code minus
      # 50, as before: 136037 counted on a Mac, so 135987 (43456 before; every combination of the relief's tables is a
      # check). D1's full run counts it again.
```

## N317 · job ui-tests · step "UI tests on an iPhone (the year page's tap, 1.0.1)": its grep of the log · new in 1.8 D1

```text
          # 1.8 D1 (docs/R1_8_CONTRACT.md §5.5): the lines "relief UI: ..." of ReliefCardUITests and BandInkUITests too. The
          # classes themselves need no step: the job runs every UI test class on the iPhone.
```

## N318 · job compat-v1-0 · next step "The compat-relief fixtures written by the Kit, checked and into the compat11 folder (1.8)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §4 K-7, §5.4, §6.1): N244's form, before the real 1.0 runs (N82). (a) The committed
      # fixtures are checked with tools/span/FIXTURES_1_8.sha256 and KitChecks writes them again (--write-compat-relief
      # into $RUNNER_TEMP/compat-relief-written): the table's bytes, and only the table's files. (b) Its 4 rows, all of
      # shape monday, are copied into $RUNNER_TEMP/compat11, so the real 1.0 and Real10LedgerTests carry them: 1.0 opens
      # none and loses none; its real N is 17 x 4 = 68 higher.
```

## N319 · job compat-v1-0 · next step "The compat-relief fixtures on the real 1.0, <1.1.1>, 1.2.3 and 1.3 (span-compat and real N, 1.8)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.4, §5.6, §6.1): N246's form, after it. The real 1.0 ran at least
      # tools/compat-span/EXPECTED_MIN + 17 x (the Monday rows of compat-span-143, compat-span-17 and compat-relief) checks,
      # and tools/span-compat/run.sh reads compat-relief with v10, v11, v123 and v13 (each one's real TegakiKit): counted
      # on a Mac v10 66, v11 70, v123 70, v13 78 (tools/span-compat/README.md); another count with 0 failed is a warning,
      # a failure or no count line fails the step.
```

## N320 · job compat-v1-0 · steps "1.2.3's ledger and sync on the compat-span fixtures (Real123LedgerTests)" and "1.3's ledger and sync on the compat-span fixtures (Real13LedgerTests)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.4, §6.1): both read compat-relief too (TEGAKI_COMPAT_RELIEF_FIXTURES, the committed
      # folder; without the variable the tests fail), each with 2 new tests: 1.2.3 and 1.3 open none of the pages, and
      # their sync carries them unchanged. So Real13LedgerTests runs 7 tests (5 before), which its last line asks for.
```

## N321 · job l10n-shots · next step "Relief shots (1.8)" and "Upload the relief shots (1.8)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §3.14, §6.1, §6.5, 0r-38, 0r-40): on r18 only (not the quick lane, the mutation
      # branches, r18-alt-* nor r18-plan), the 29 photos of screenshot mode's --screenshot-relief on on the job's two
      # devices, shots/relief/<lang>/<id>-portrait-relief-<place>.png, their own artifact relief-screenshots (7 days). The
      # bash is tools/ci/relief-shots.sh (its head says the rest; `bash tools/ci/relief-shots.sh --dry-run` lists the names
      # and the launches without a simulator); the step holds only the call (§6.2's size). N247's form, after "Upload the
      # item shots (1.7)", so a failure or a hang here loses no other photo of the job. Three photos of the iPad are in the
      # dark appearance. New against N247: each device's turn has the device guard (N260; 1,500 s, one retry from a new
      # boot of 900 s; device-guard.txt is in the artifact) and ink_retake reads the handwriting (no line of
      # tools/shots/ink_ref.tsv names these photos before the lead's first reading, so nothing is taken again until then).
      # photos.txt has a line per expected photo and "relief-shots: <n> of 29 photos"; a count other than 29 is a warning.
      # Both steps have continue-on-error: true, the photo step timeout-minutes: 60 (§6.1) and the upload 10. Expected
      # 18-32 min (two devices of a boot, sim-quiet.sh's 120 s, the install, 45 s and 13 or 16 launches of about 20 s);
      # the job's limit stays 215: D1's full run measures it, and only room under 60 min raises it, with a note (§6.1).
      # The iPad mini's job (N261) gets nothing new.
```

## N322 · job fixed-rows-shots · next step "Relief UI on an iPad (1.8)" and "Upload the relief UI tests' log on the iPad (1.8)" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.5, §5.6, §6.1): on r18 only, ReliefCardUITests on the 13-inch iPad, N248's form:
      # the iPad alone, a new boot, quieted, light, 9:41, the banner's 60 s, then test-without-building of
      # build/FixedRowsData with that class only and no retry of a test. 5 pass (its finger-writing test is the iPhone's
      # and skips itself; BandInkUITests is the iPhone's too). The bash is tools/ci/relief-ui-ipad.sh (§6.2's size): it
      # fails the step, and so the job, when a test failed, xcodebuild did not end with 0 or no test passed; its line
      # "relief UI (13-inch iPad): <p> passed, <s> skipped, <f> failed (xcodebuild <status>), <n> s with the boot" is
      # shots/relief-ipad/result.txt and the step's Summary. New against N248: the device guard (N260; 900 s, one retry
      # of 840 s from a new boot when the iPad stood still and no test had failed). timeout-minutes: 40 (§6.1; 6-14 min
      # expected); the job's limit stays 190. After the items UI's upload, so the older steps run and read as before.
```

## N323 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.4, §6.1): the quick lane also runs the test classes that came with the relief on
      # 1.7's code and with its shadow: ReliefEventsOnItemsTests, ReliefDrawnTests, ReliefShadeTests.
```

## N324 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §5.4, §18.11): the quick lane also runs the test classes of part F:
      # CardWayBackTests (F1), HeaderSyncPlaceTests (F5), InkStaysTests (F6), and of S0: HiddenCalendarTests. InkStaysUITests needs no step: the job
      # ui-tests runs every UI test class on the iPhone, and its lines begin with "relief UI:" (N316).
```

## N325 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.8 D1

```text
      # 1.8 D1 (docs/R1_8_CONTRACT.md §3.2, §3.12): the quick lane also runs the test classes of the last mends of 1.8: StrokePairTests, and
      # the three that came after N324 and were not in the list: HeadingHeightTests, ItemPressAfterPencilTests, ReliefWindowLeakTests. The
      # full run names no class: it runs them all.
```

## N400 · top level (before `on.push.branches-ignore`) · next step - (no job) · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3; docs/R1_8_CONTRACT.md §6.1, whose table 1.9 follows with r19 for r18): the same
      # for r19-duo* (duo.yml runs them; 1.9 dispatches duo.yml on r19's commit instead of pushing a branch).
```

## N401 · job build-and-test · next step "Checkout" · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3): r19-quick, r19-q-<name> and the work branches r19-w-<name> the same way (QUICK and
      # the if: of ui-tests, l10n-shots, blank-paper, span-shots-app, span-shots-my and fixed-rows-shots; by their prefixes
      # with the hyphen, never 'r19' alone, so r19-alt-<name> and r19-v run every job; no older term meets an 'r19-' name,
      # nor an r19 term an 'r18-' one: evaluated for 39 branch names). The mutation branches r19-q-m1-<group> are quick-lane
      # branches too (MUTATIONS is r19-q-m1 alone). r19-v is the name of the local branch and is never pushed as such.
```

## N402 · job build-and-test · next step "Checkout" · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3): r19-q-m1 the same way (exactly that name; r19-q-m1-<group> is not a mutation
      # branch here: it runs the quick lane's classes only).
```

## N403 · job build-and-test · two places: steps "Run KitChecks (macOS)" and "Test TegakiKit (macOS)", their `continue-on-error` `|| startsWith(github.ref_name, 'r19-q-m1')` · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3): N250's and N303's continue-on-error on r19-q-m1 and r19-q-m1-<group> too. Every
      # other name, r19 among them, still stops there.
```

## N404 · job build-and-test · next step "Zip the simulator app (1.9)" and "Upload simulator app (1.9)" · new in 1.9 D0

```text
      # 1.9: N306's two steps, renamed for 1.9: on r19 only (not the quick lane, the mutation branches nor r19-alt-*), the
      # zip TegakiCalendar-sim-1.9.zip, the notice's title and the artifact tegaki-sim-app-1.9 (kept 3 days). r18's own
      # build.yml keeps "Zip the simulator app (1.8)" on r18, should 1.8 come back from review.
```

## N405 · job compat-v1-0 · next step "Checkout" · new in 1.9 D0

```text
    # 1.9 the same way: not on r19-quick, r19-q-* (r19-q-m1-<group> included) and r19-w-*, but on r19-q-m1.
```

## N406 · jobs l10n-shots, span-shots-app and fixed-rows-shots · the steps of 1.6 to 1.8 that run on named branches only (above "Repeat sheet shots (1.6)"), 15 `if:`, each `|| github.ref_name == 'r19'` · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3): one note for them all: the photo steps "Repeat sheet shots (1.6)", "Date rows
      # shots (1.6.1)", "Item shots (1.7)" and "Relief shots (1.8)" (N308, N309, N311, N321), "Language photos" (N313) and
      # the iPad's "Date rows UI", "Items UI" and "Relief UI" (N310, N312, N322), each with its upload, run on r19 too, with
      # the same names, photos, artifacts and limits. Without them 1.9's full run could not be compared with 1.8's V. Not on
      # the quick lane, the mutation branches nor r19-alt-*.
```

## N407 · job build-and-test · next step "Run unit tests on the simulator" · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.1, §5.3): the quick lane (r19-quick, r19-q-*, r19-w-*) also runs the app's new unit
      # test classes of 1.9 and the two older ones that 1.9 changes and the lane did not name (PaywallSheetTests,
      # SettingsScreenTests). CardSlowMapTests stands in an older file (CardPlaceTests.swift); its name came with the maps, at
      # the third join. The full run names no class: it runs them all. The 27 names:
      # CardPlaceRuleTests, CardSlowMapTests, EarlyMarksLayerTests, EarlyMarksTests, InkCanvasLayoutAgainTests, InkTwiceTests,
      # LateStrokeTests, MonthLettersTests, NarrowBandTests, NarrowHeadingTests, NoticeRowTests, NowDotTests,
      # PaywallSheetTests, PaywallTableTests, ReadOnlyCanvasTests, ReadOnlyReaderTests, ScreenshotModeWholeYearTests,
      # SettingsScreenTests, StartHourCanvasTests, StartHourChoiceTests, StartHourOpeningTests, StartHourPathsTests,
      # StartHourSettingsTests, StartHourWiringTests, StrokeClipboardTests, TouchMarkTests and WebInkWidthTests.
```

## N408 · job build-and-test · next step "Run KitChecks (macOS)" (its threshold) · new in 1.9 D0

```text
      # 1.9: the threshold is the number of checks of 1.9's tree minus 50, as before (N316): 136079 counted on a Mac,
      # so 136029 (135987 before; the new ones are holidays: Hong Kong, Macau, Taiwan and Korea).
```

## N409 · job blank-paper · next step "Paper menu and start hour UI on an iPad (1.9)" and "Upload the paper menu and start hour UI tests' log on the iPad (1.9)" · new in 1.9 D0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §5.3): on r19 only, PaperMenuUITests and StartHourUITests on the 13-inch iPad, N322's
      # form (tools/ci/menu-hour-ipad.sh): the iPad alone, a new boot, quieted, light, 9:41, the banner's 60 s, then
      # test-without-building of the job's build/BlankData with these two classes and no retry of a test. 10 pass, 5 and 5.
      # PaperMenuUITests runs nowhere else (an iPad's; in ui-tests it skips itself); StartHourUITests on the iPhone too.
      # In this job because it is the iPad job with the most time to spare: 76 of its 240 min in 1.8's V (run
      # 52838074527), 90 at the most; fixed-rows-shots had 87 of 190, span-shots-app 99 of 185, span-shots-my 78 of 160.
      # Cost: the 10 tests take 506 s on a Mac, 2.1 to 2.35 times that on the runner by 1.8's iPad steps, so 18 to 20
      # min, with the boot 22 to 28. The guard (N260) cuts at 2,400 s and takes it once more from a new boot in 2,100;
      # timeout-minutes: 80, so the job stays under its 240 even then (90 + 80). The job has continue-on-error: a red step
      # here does not turn the run red, so whoever reads a run reads this job's own result (as for N116's tests).
```

## N410 · job ui-tests · above its `timeout-minutes` and that of "UI tests on an iPhone (the year page's tap, 1.0.1)" · new in 1.9 D0

```text
    # 1.9 (docs/R1_9_CONTRACT.md §5.3): the UI job's limits counted again, N216's way. StartHourUITests adds 5 tests (280 s
    # on a Mac, about 10 to 11 min on the runner; PaperMenuUITests skips itself on an iPhone): 1.8's runs took 77 min in
    # this step in V and 87 at the most, so 1.9's take 88 to 98 of the old 105, and one retried minute-long test would come
    # near it. So the step 105 -> 120 and the job 120 -> 135 (the same 15 over the step; the job takes 5 min besides).
    # l10n-shots keeps its 215: 1.9 adds no photo step (120 min in V, 130 at the most).
```

## N411 · job ui-tests · above its `timeout-minutes` (and for that of "UI tests on an iPhone (the year page's tap, 1.0.1)") · new in 1.9, after the trial

```text
      # 1.9's trial (run 53055442847, 2027-01-01): this job's limits counted again, and a second try that cannot get
      # lost.
      # Time: the step took 104.5 of its 120 min on one machine and 57.6 on the next, the same code (the tests 92.3
      # and 53.0 min; the boot, the quieting and the banner 9.5 and 3.7). 1.8's runs: 77.3. A machine 15 % slower than
      # the slower one would have been cut, and a cut counts. So the step 120 -> 170 (1.6 times the slowest so far)
      # and the job 135 -> 185 (the same 15 over the step). The full run gets no longer: with five macOS machines at
      # once its last job ends after about 200 min, and this one starts in the first minute. Not taken: a job of its
      # own for some classes (a build and a boot more, 6 to 13 min of a machine, and by the same reckoning the run
      # ends no earlier); StartHourUITests on the iPad alone (12.6 min at the most, and the phone's screen would be
      # tested nowhere); quicker tests (the slow ones of StartHourUITests do not wait, they work, and every look at
      # the screen took about twice as long on the slower machine).
      # Second try: the trial's one failure (EventCalendarUITests, an assertion) got no "Iteration 2 of 2". Its class
      # overrides tearDown as `async` and the test has continueAfterFailure = false. Then XCTest stops the test not by
      # an exception but by the end of the runner's process (XCTestCore's own words: "Preparing to exit process to
      # interrupt test", "overridesAsyncSetUpOrTearDown"; seen again with a bundle of four tests on a Mac: with a
      # plain tearDown the next test runs, with an async one the process is gone). xcodebuild starts a new runner at
      # the NEXT test, the try that is due never comes, and the job is red after one failure. In this job
      # EventCalendarUITests is the only class of that form (frozen, TESTS_1_7); PaperMenuUITests and
      # ItemsJoinedUITests have it too and run on the iPad, where nothing is retried. A new UI test class: a plain
      # tearDown or addTeardownBlock.
      # So the step calls tools/ci/ui-tests.sh: the same xcodebuild line as before, and when that ends red, each test
      # that failed once and was not tried again, or whose runner went away while it ran, runs once more by name, in a
      # run of its own (at most 480 s and 300 s a test, inside the step's time). Green only when each of them passes
      # there. Red stay: a test that failed twice; a second try that failed, was skipped or left no result; no time
      # for it; a run that cannot be believed (it did not get to its end, there is no result bundle or no list of
      # failures, the list names one that the log does not have or names a test more often than it has error lines
      # there, xcodebuild says "Testing failed:", or it ended with another status than 65). The list has a line for
      # each error line, not for each failed try: HeaderAndPaperUITests failed once with two errors on 2026-12-09 and
      # stands there twice. In the kept red logs of UI tests (35 runs of xcodebuild) no test stands there more often
      # than that, but for one job's log that leaves the error lines out, and none says "Testing failed:". The log of
      # the one more try goes behind the first in ui-tests.log, so N188's list names the test as passed only on the
      # retry; its photos are in attachments-again. A crash is a warning of its own there, and its report is in the
      # artifact. Tried with stand-ins for xcodebuild and xcresulttool, never yet with a real bundle.
```

## N412 · job build-and-test · next step "1.8 tests frozen (1.9)" · new in 1.9 S0

```text
      # 1.9 (docs/R1_9_CONTRACT.md §4): the test files that 1.8 added (git diff --name-status <1.7's verified commit>
      # <1.8's> -- Tests TegakiKit/Tests TegakiKit/Sources/KitChecks, without the fixtures and KitChecks/main.swift) are the
      # bytes of 1.8's tests; those that 1.9 changed, each with its reason in the contract's §4, are 1.9's. N304's form.
```
