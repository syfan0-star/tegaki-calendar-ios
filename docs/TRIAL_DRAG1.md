# 試し `r151-alt-drag1`（取り込まない枝）: 0k-42 の直しの試し

- 書いた時: 2026-12-10 15 時台 JST（push の前。時計は `TZ=Asia/Tokyo date` で読んだ）。見込みの直しは 16 時台（push の前、試しの結果はまだ無い。下の「見込みの直し」）。この枝は `r151` に取り込まない。
- 元: 記録 `docs/R1_5_1.md` の節「通しの run 48450056105 の attempt 1」（決め L50）と、その中の「試し `r151-alt-drag1` の見込み」。契約 `docs/R1_5_1_CONTRACT.md` の 0k-42。
- 1.5 の形: `r15-alt-ui11`（L37）と `r15-alt-lang1`（L39）。`docs/R1_5.md` の「試し `r15-alt-ui11`」と「試し `r15-alt-lang1`」。

## 枝の形

- `r151-w-drag892` 565e320（記録と契約 f5bc14b、見直しの直し 134459d、直し 565e320。565e320 は 0811b15 と同じ差を載せ直した物）の上に、試しだけの commit が 2 つ: この文書（`[skip ci]`）と、その上の試しの継ぎ目と build.yml（skip の印なし。枝の頭）。
- `.github/workflows/build.yml` は頭と ui-tests のジョブだけ（41,136 バイト。GitHub の 500,000 バイトよりずっと小さい）。ジョブの名前は「Drag probe (iPhone 17, r151-alt-drag1)」。ビルドまでの段（Xcode 27.2 の選び・Required simulators・XcodeGen・UI テストのビルド・The simulators used are the table's）は本物のまま。その後は「Drag probe, the parts」「Drag probe, the expectations」、成果物の upload、取り消しの時の診断だけ。ほかのジョブと段（凍結の段も）は走らない。
- この枝では `EventDragUITests.swift` が `tools/span/TESTS_1_5.sha256` の行と合わない（試しの継ぎ目のため）。凍結の段は切った build.yml に無いので、この試しでは数えない。
- push で起きるのは build.yml だけ（duo.yml は `r151-duo*`、ja-baseline.yml と store-shots.yml はそれぞれの枝、testflight.yml は dispatch だけ）。ジョブの `if:` が外すのは `r151-quick`・`r151-q-*`・`r151-w-*` などだけなので、`r151-alt-drag1` で走る。

## 試しだけの継ぎ目（この枝の頭の commit にだけある）

- アプリ（`Sources/TegakiCalendar/Ink/EventPress.swift` の `EventPressRecognizer.use(duration:)` と `probed(_:)`）: 写真モード（`ScreenshotMode.isActive`）の時だけ起動の引数を読む。写真モードでなければ、引数を読む前に duration をそのまま返す（使う人のアプリと単体テストのホストでは何も替わらない）。
  - `--probe-press-late <ms>`（1〜10,000）: 押しの時間に ms を足す（0.7 秒 → 0.7 + ms/1000 秒）。指の押し下げが押しの認識器に ms 遅れて届いた形。
  - `--probe-press-off`: 押しの時間を 1 時間にする（押しが始まらない。指が 10 pt 動くか離れると認識器は失敗する）。
  - 値が新しくなるたびに 1 回、NSLog で「event press probe (r151-alt-drag1): late 350 ms: the press 1.050 s (the app's 0.700 s)」（off は「off, the press never begins: the press 3600.000 s (the app's 0.700 s)」）。継ぎ目が黙って効かないと見分けられないので、アプリの出力でこの行を数える（`r15-alt-ui11` の見直しの should と同じ考え）。
- テスト（`Tests/TegakiCalendarUITests/EventDragUITests.swift`）: :892 より前に行を 1 つも足さず、:880・:887・:888 の 3 行をその場で替えた（:892 の XCTFail は同じ行のまま）。足した物はテストの後（`lateTouchRoom` の後）に置いた。
  - :880 起動の引数に `Self.dragProbeArguments` を足す。環境の `DRAG_PROBE`（build.yml の `TEST_RUNNER_DRAG_PROBE`）が `late<ms>` なら `--probe-press-late <ms>`、`off` なら `--probe-press-off`、無い・空ならなにも足さない。
  - :887 `defer` で、テストの終わり（通っても落ちても）に 1 行「Sunday first (one page): probe DRAG_PROBE <値>, HOLD <old|new>; at the end pk <n> ink <n>; the trace after the mark: <trace>」を書く。:892 で落ちた回はテストが trace の行を書かないので、落ちた回の trace はこの行で読む。
  - :888 環境の `HOLD`（`TEST_RUNNER_HOLD`）が `old` なら `rig.hold`（1.0 秒）で押す。ほかは直しのとおり `rig.hold + lateTouchRoom`（1.6 秒）。
  - ファイルの頭の注の「no environment variable is read」は、この枝では当たらない（継ぎ目の注に書いた）。

## 回し方（build.yml）

- ジョブの env の `DRAG_PARTS` の 6 行を、上から順に回す。1 行が 1 つの部で、名前・`DRAG_PROBE`（`-` はなし）・`HOLD`（`old`、`-` は新しい押す時間）・回数・やり直し（`retry` か `-`）・見込み（`pass` か `fail`）。
- 部ごとに `xcodebuild test-without-building`（`-only-testing:TegakiCalendarUITests/EventDragUITests/testOnASundayFirstWeekTheSampleMovesToTheNextColumn`、iPhone 17、`-test-iterations <回数>`。`-retry-tests-on-failure` は off だけ）。落ちた部の後も次の部へ進む（xcodebuild の終わりの値は `drag-<部>.status` に書く）。
- シミュレーターは最初の起動の後 120 秒待つ（この段の前に起動する段が無い。`r15-alt-lang1` の見直しの should）。段は 60 分、ジョブは 105 分。見積り: 25 回 × 25〜40 秒と xcodebuild の起動 6 回で約 20〜30 分、止まりが何回か出て約 40 分。ジョブ全体は約 40〜60 分（記録の見積りのとおり）。
- 成果物 `ui-tests`: `drag-<部>.log`（全部をつないだ `ui-tests.log` も）、`drag-<部>.status`、`drag-<部>-app-output.txt`、`attachments-<部>/`（「— not moved」の写真など）。

## 見込みの表（記録 `docs/R1_5_1.md` の「試し `r151-alt-drag1` の見込み」の表をそのまま写した。push の前に書き、push の前に直した）

| 部 | 回し方 | 見込み |
| --- | --- | --- |
| asis（直したテスト） | `-test-iterations 10` | 10/10 通る。trace はどれも EP・EM があり EPx が無い。Df→EP は止まりの無い回の全部で 650〜850 ms（止まりの出た回は読むだけ）。Df→Uf は約 2,616 ms（±100。ログに止まりが出た回は除く） |
| late500 ＋ `HOLD=old` | 3 回 | 3/3 が **:892 で落ちる**（CI の形: 本が動かない、pk・ink 2 → 3、trace に `Df … B … Uf E C+1…` があり EP・EPx・EM が無い）。落ちの仕組みを決まって作る（押しは 1.200 秒で、指が 10 pt を出る約 1.067 秒より約 133 ms 遅い） |
| late350 ＋ 新しい押す時間 | 5 回 | 5/5 通る（EP は Df の約 1,050 ms 後。止まりの無い回の全部で 1,000〜1,200 ms） |
| late600 ＋ 新しい押す時間 | 3 回 | 3/3 通る（0.6 秒の余り） |
| late1200 ＋ 新しい押す時間 | 2 回 | 2/2 が **:892 で落ちる**（押す時間の中で始まれない押しは今も捕まる。押しは 1.900 秒で、指が 10 pt を出る約 1.667 秒より約 233 ms 遅い） |
| off | `-retry-tests-on-failure -test-iterations 2` | 2 回とも :892 で FAILED。`retried-tests.sh` は「1 failed」（やり直しは壊れた押しを救わない） |

- 全部 ○ でなければ止めて直す。取り込まない（記録のとおり）。部の名前は build.yml では asis・late500old・late350・late600・late1200・off。

## 読み方

- 段「Drag probe, the expectations (r151-alt-drag1 only)」のログの最後の行が答え。「== drag probe (r151-alt-drag1): PASS (55 expectations: 26 record, 29 guard)」なら全部 ○。そうでなければ「FAIL (k of 55 expectations)」で、落ちた行は「FAIL  <部> [record|guard]: …」。同じ表がジョブの summary にも出る。1 つでも FAIL ならこの段が落ち、ジョブは赤になる。
- 行の種類:
  - **record**（26）: 上の表の見込みそのもの。
  - **guard**（29）: その部が狙いどおりに回った印（始まった回数、起動の引数、押した時間、アプリの「event press probe」の行、表に数の無い部の trace と EP の時刻）。guard が落ちたら、表の見込みを読む前に試しの作りを疑う。
  - **read**（数えない）: 止まりの出た回の Df→EP と Df→Uf、late の部の Df→Uf、late1200 と off の線の形と pk・ink。
- 部ごとに、xcodebuild の終わりの値・始まった回数・通り・落ち・error の行の数（そのうち :892）を出し、回ごとに 押した時間・かかった時間・操作の長さ・止まりの印・Df→EP・Df→Uf・B−Df・pk/ink（settled → 終わり）・trace・error の行を出す。止まりの印は「the app answered a look quickly after N s」の行、「SLOW」、起動から settled まで 20 秒より長い（NSLog の時刻）のどれか。
- 段「Drag probe, the parts」のログにも、部ごとの見出し「== drag-<部> (…): xcodebuild <値>, <秒> s」と、テストの行・XCTest の結果の行・error の行がそのまま出る。
- 数えは「Drag probe, the expectations」の Python が `drag-<部>.log` から行う（テストの行は行頭の `event-drag UI: ` の物だけで、NSLog の写しは時刻だけに使う）。ログが無い部は 0 と数える。

### 部ごと

1. **asis**（直したテストのまま、10 回）: record は 通り 10・落ち 0、xcodebuild 0、error の行 0、trace は 10 回とも EP と EM があり EPx が無い、Df→EP が止まりの無い回の全部で 650〜850 ms、Df→Uf が止まりの無い回の全部で 2,516〜2,716 ms。guard は 始まり 10、起動の引数に probe なし、押した時間 1.60 s、アプリの出力があって probe の行が 0。
2. **late500old**（late500 ＋ `HOLD=old`、3 回）: record は 通り 0・落ち 3、xcodebuild が 0 でない、error の行が 3 本とも `EventDragUITests.swift:892`（ほかに 0）、trace に EP・EPx・EM が無い（3 回とも）、Df・B・Uf・E と C+1 がある（3 回とも）、pk/ink が settled 2/2 → 終わり 3/3（3 回とも）。guard は 始まり 3、`--probe-press-late 500`、押した時間 1.00 s、アプリの行「late 500 ms: the press 1.200 s」が 3 以上。
3. **late350**（新しい押す時間、5 回）: record は 通り 5・落ち 0、xcodebuild 0、error 0、Df→EP が止まりの無い回の全部で 1,000〜1,200 ms（表の「約 1,050 ms」を、asis の幅 650〜850 に 350 を足して読む）。guard は 始まり・引数・1.60 s・アプリの行（1.050 s）・trace の EP と EM。
4. **late600**（3 回）: record は 通り 3・落ち 0、xcodebuild 0、error 0。guard は 始まり・引数・1.60 s・アプリの行（1.300 s）・trace の EP と EM・Df→EP が止まりの無い回の全部で 1,250〜1,450 ms（継ぎ目が効いた印。表に数は無い。late350 の幅と重ならない）。
5. **late1200**（2 回）: record は 通り 0・落ち 2、xcodebuild が 0 でない、error の行が 2 本とも :892。guard は 始まり・引数・1.60 s・アプリの行（1.900 s）・trace に EP・EPx・EM が無い（押しが始まらなかった印。始まってから別のわけで落ちたのではない）。線の形と pk/ink は read。
6. **off**（`-retry-tests-on-failure -test-iterations 2`）: record は 通り 0・落ち 2（2 回とも）、xcodebuild が 0 でない、error の行が 2 本とも :892、`tools/ci/retried-tests.sh` の一覧が「1 by name, 0 passed only on the retry, 1 failed」。guard は 始まり 2、`--probe-press-off`、1.60 s、アプリの行（off）、trace に EP・EPx・EM が無い。

## 見込みの直し（2026-12-10 16 時台 JST、リードの決め。push の前で、試しの結果はまだ無い）

- 作り手の計算（15 時台、この節の前の版の「見込みへの注意」）と見直しの must 1・should 1・should 2 を受けて、リードが記録の表を直し、この文書の表と `DRAG_PARTS` と読む段を一緒に替えた（記録 `docs/R1_5_1.md` の「見込みの直し」）。結果を見る前の直しなので、1.5 の「宣言を結果を見てから緩めない」には当たらない。
- 計算: 押しの認識器（`UILongPressGestureRecognizer`）は、押しが始まる前に指が `EventPress.allowableMovement`（10 pt）より動くと失敗する。XCUI の操作は `hold` の間止まり、その後 150 pt/s で動く（合成された操作の記録で、動き出しは 1.000 秒）。だから指が 10 pt を出るのは `hold` の約 0.067 秒後で、押しが始まるのは「0.7 + late < hold + 0.067」の時（届きの揺れは除く。通った回の Df→EP は 681〜757 ms）。証拠（scratchpad の `repeat892/evidence.md` §2.1）にも、記録の直し（D0 の 3 回目の「27 ms の余り」は 10 pt の遊びを落としていた）にも、同じ 0.067 秒がある。
- 替えた物:
  - late350 ＋ `HOLD=old` → **late500 ＋ `HOLD=old`**（部 late500old）: 前は押しが 1.050 秒、指が出るのが約 1.067 秒で、通る側に 17 ms だった（「3/3 が落ちる」は × になる見込みが高かった）。今は押しが 1.200 秒で、落ちる側に約 133 ms。D1 の直しの run の 3 回目（約 0.40 秒の遅れ）は 0.367 秒を 33 ms 越えたので落ちた、と同じ計算で合う。
  - late1000 → **late1200**（新しい押す時間）: 前は押しが 1.700 秒、指が出るのが約 1.667 秒で、余りが 33 ms だった。今は押しが 1.900 秒で、約 233 ms。
  - Df→EP の幅: 前は asis 680〜760、late350 1,030〜1,110、late600 1,280〜1,360 ms で、これまでの 21 回の 681〜757 ms と余りが 1〜3 ms だった。今は 650〜850 ms に late を足した幅（late350 1,000〜1,200、late600 1,250〜1,450）で、止まりの出た回は読むだけ（Df→Uf と同じ。V の iteration 1 では認識器が 0.16 秒以上遅れた）。読む段の Python は、この幅と止まりの無い回だけを数える形にし、止まりの出た回の Df→EP を read の行に足した。
- 残る余り: late350 と late600 ＋ 新しい押す時間は 617 ms と 367 ms の余りで通る側。新しい押す時間が吸える遅れは約 0.967 秒（記録の「余り 0.9 秒」に 10 pt の遊びの 0.067 秒を足した値）。late600 は、3 回目の大きさ（約 0.40 秒）の遅れがその回に当たると落ちうる（直さない。× なら止めて直す）。

## 手元の確かめ（2026-12-10 15 時台 JST。見込みの直しの後の確かめは 16 時台、この節の最後）

- 型: `tools/typecheck/typecheck.sh` の素と `TYPECHECK_DEFINES=DEBUG` で「typecheck: all OK」（アプリ 警告 0、UI テスト 28 ファイル 警告 0）。加えて本物の SDK で（Xcode 27.2 27B52、iOS Simulator 27.2、`arm64-apple-ios17.0-simulator`、Swift 5）: TegakiKit の 5 つの module を作り、アプリの 107 ファイルを手を加えずに `swiftc -typecheck`（素と `-DDEBUG`）でエラー 0・警告 0、UI テストの 28 ファイルを本物の XCTest で エラー 0・警告 0。名前に 1 字足した写し（`isActiveX`、`dragProbeOldHoldX`）はどちらも落ちた（この確かめが効く印）。
- テストの行: :891 までに替わったのは :880・:887・:888 だけで、:892 の行は直しの枝と同じ。
- build.yml: Ruby の YAML で読め、ジョブは ui-tests だけ、run の 9 つが `bash -n` を通る。読む段の Python は手元の写しとバイトまで同じ。
- 段の空回し（xcodebuild・xcrun・sleep を作り物に替え、`bash --noprofile --norc -eo pipefail`）: 「Drag probe, the parts」は 6 つの部を順に回して 0 で終わり、off にだけ `-retry-tests-on-failure -test-iterations 2`、ほかは `-test-iterations <回数>` を渡した。見込みどおりの作り物では「Drag probe, the expectations」が 55 PASS で 0、late350old が通る作り物（直しの前の部の名前と表で）では record の FAIL 6 で 1。形の崩れた `DRAG_PARTS` の行は「::error::」を出して回さない。
- 読む段の作り物のログ（直しの前の幅で）: asis の Df→EP に 678 が 1 回で FAIL 1、止まりの無い回の Df→Uf 2,300 で FAIL 1（止まりの出た回なら PASS）、late350 のアプリの行が無いと guard の FAIL 1、late1000 で EP が始まると guard の FAIL 1、asis か off のログが無いと FAIL 7。本物の CI のログ（run 48450056105 の ui-tests の 2 回）も読めた（押した時間・止まり・trace・:892 の行）。
- 見込みの直しの後（16 時台、scratchpad の `drag1rev/check.sh`）: build.yml（41,136 バイト）は Ruby の YAML で読め、ジョブは ui-tests だけ、run の 9 つが `bash -n` を通る。段の空回し: 「Drag probe, the parts」は 6 つの部（asis・late500old・late350・late600・late1200・off）を順に回して 0 で終わり、off にだけ `-retry-tests-on-failure` を渡した。「Drag probe, the expectations」は見込みどおりの作り物で 55 PASS（record 26・guard 29）で 0、late500old が通る作り物では record の FAIL 6 で 1。作り物のログ: asis の止まりの無い回の Df→EP が 640 か 860 ms なら FAIL 1、655・845 ms は PASS、止まりの出た回の 900 ms は PASS。late350 の止まりの無い回の 1,210 ms で FAIL 1、止まりの出た回の 1,250 ms は PASS。late600 の 1,240 ms で guard の FAIL 1。late1200 で EP が始まると guard の FAIL 1、アプリの行が late1000 の物でも guard の FAIL 1。asis か off のログが無いと FAIL 7、late350 のアプリの行が無いと guard の FAIL 1、止まりの無い回の Df→Uf 2,300 で FAIL 1（止まりの出た回なら PASS）。本物の CI のログ（run 48450056105 の ui-tests の 2 回）も読めた。Swift の継ぎ目は替えていない（型の確かめは上の 15 時台のまま）。
