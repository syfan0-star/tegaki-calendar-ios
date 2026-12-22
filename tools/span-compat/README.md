# tools/span-compat — 古い版の本物で compat-span の見本を読む

1.3 は、ページをまたいで書いた線（紙の外の点を持つ線）・ページをまたぐ移動・週のメモ・日曜始まりの週の帯・写真と文字の札の形の知らない道具の項目を保存する（`docs/M7C_CONTRACT.md` の §4.2、§6.3）。その見本 `TegakiKit/Tests/Fixtures/compat-span/` を、**古い版の本物の TegakiKit とアプリ**が読んでも、消さない・切らない・動かさない・変えないことを確かめる（K-7）。`tools/compat10` と `tools/weekstart-compat` は変えず、ここに別に置く。

1.4 から、**本物の 1.3（955fe67、ビルド 26）**も相手に入る（`docs/M7D_CONTRACT.md` の §5.3）。1.3 はデータのコード（`InkLedger`・`InkCanvasView`・`SyncEngine`）を作り直したので、1.1.1 の凍結の表とは別に、1.3 そのものが今の見本を読んで何も変えないことを確かめておく。

1.4.3 から、**2 つ目の見本のフォルダ `TegakiKit/Tests/Fixtures/compat-span-143/`**（月と年を横につないだときに書く形。見本 8〜13、`docs/R1_4_3_CONTRACT.md` の §8.3・0g-30）も、同じ 4 つの版で読む。相手は足さない・変えない。フォルダごとに 1 回ずつ走らせ（`run.sh` の 4 つ目の引数）、Probe はフォルダの名前で期待の表を選ぶ（`compat-span` は `expectedDrawn`、`compat-span-143` は `expectedDrawn143`）。だから compat-span の数（274・274・278・310）は 1.4.2 までと同じまま。

1.7 から、**3 つ目の見本のフォルダ `TegakiKit/Tests/Fixtures/compat-span-17/`**（1.7 の項目（写真・PDF・文字の札）を貼ったページの見本 1〜8、`docs/R1_7_CONTRACT.md` の §4.2・0q-35）も、同じ 4 つの版で読む。相手は足さない・確かめも足さない（今の確かめが、知らない道具の項目と墓標を全部残し、書き戻しが同じバイトで、描く線の数が期待どおりであることを見る）。Probe はフォルダの名前で `expectedDrawn17` を選ぶ（線だけを数える。項目は描く線に数えない）。compat-span・compat-span-143 の数は変わらない。

1.8 から、**4 つ目の見本のフォルダ `TegakiKit/Tests/Fixtures/compat-relief/`**（1.8 が足す 4 つのページ id（週の終日の欄 `wa-`・日の終日の欄 `da-`・日のカードの余白 `dc-`・予定のカードの余白 `ec-`）のページを 1 つずつ、`docs/R1_8_CONTRACT.md` の §4・§5.4）も、同じ 4 つの版で読む。4 つの版はどれもこの id のページを持たない（ナビゲーションが作るのは `d-`・`w-`・`m1-`・`y-` だけ）ので、開かず・描かず、同期・書き出し・取り込みで運ぶだけ（F2）。Probe はフォルダの名前で `expectedDrawnRelief`（全部の行が「開かない」）を選ぶ。ほかの 3 つのフォルダの数は変わらない。

| ファイル | 役目 |
| --- | --- |
| `Probe/Common.swift`・`Probe/main.swift` | 4 つの版で同じ確かめ。4 つの版のどれにもある API だけを使う。`main.swift` は最後に、版ごとの確かめの口 `versionExtraChecks(pages:)` を 1 回呼ぶ。1.4.3 から、読むフォルダの名前で期待の表（`expectedDrawn`・`expectedDrawn143`、1.7 から `expectedDrawn17`）を選ぶ。compat-span-143 と compat-span-17 の月のページは形 `monday` か、メモの線だけの `sunday`（日曜始まりの窓で書いた月。id とメモ欄は週の始まりで変わらないが、4 つの版は月を月曜始まりで並べるので、日のマスの線は別の所に読まれる）。compat-span の月は `monday` のまま。compat-span-143 では、描く線がその版のマスに上から下まで収まることも見る。1.8 から compat-relief（`expectedDrawnRelief`。行は全部 `monday`、ページは「その版に無い id・開かない」） |
| `v10/Version.swift` | 1.0（a21e469）のレイアウトの作り方と、各見本で描く線の数。`versionExtraChecks` は何もしない |
| `v11/Version.swift` | `<1.1.1>`（`tools/l10n/ja-baseline-ref.txt` の commit、9cbc3c9）の同じもの。`versionExtraChecks` は 1.8 から、compat-relief のページ（その版の形でない id）を本物の `PageNavigation.parse` に通す（下） |
| `v123/Version.swift` | 1.2.3（43fe366）の同じもの。日曜の `w-` は日曜始まりで開く（K-11）。`versionExtraChecks` は v11 と同じ（下） |
| `v13/Version.swift` | 1.3（955fe67）の同じもの。1.3 の画面と同じに、週はメモ付き（`WeekLayoutInput(..., freeMemo: true)`。省くと 1.2.3 の週になる）、週と日の最後のマスに窓の床（`extraFloor`、`SpanAlign`）を渡す。日曜の `w-` は日曜始まり。`versionExtraChecks` は全部の見本を 1.3 の `SpanGuard` に通す（下） |
| `run.sh` | 版の TegakiKit を指す Swift のパッケージを作業フォルダに作り、`Probe` を組み立てて走らせる。4 つ目の引数で読むフォルダ（`compat-span`（省いたとき）・`compat-span-143`・`compat-span-17`・`compat-relief`）を選ぶ |
| `AppTests/Real123LedgerTests.swift` | 1.2.3 のアプリの台帳と同期のエンジンで、全部の見本を読む XCTest（`tools/compat10/AppTests/Real10LedgerTests.swift` と同じ形）。1.4.3 から compat-span-143 も読む（`TEGAKI_COMPAT_SPAN_143_FIXTURES`。無いと落ちる）。1.7 から compat-span-17 も読む（`TEGAKI_COMPAT_SPAN_17_FIXTURES`。無いと落ちる）。1.8 から compat-relief も読む（`TEGAKI_COMPAT_RELIEF_FIXTURES`。開かないので別のテスト 2 つ: 開かない・同期で運んで送り返さない） |
| `AppTests/Real13LedgerTests.swift` | 1.3 のアプリで、全部の見本を読む XCTest（`Real123LedgerTests.swift` の形）。1 ページの道（1.3 の画面のレイアウト `CalendarRootScreen.makePaper` と `InkLedger(page:layout:)`、保存の口 `PageSlot.persist`）、同期（live の `SyncEngine` の取り込みと 1.3 の窓の取り寄せ `pagesOpened`、保存し直し）、横の道（週と日の見本のまわりの `SpanSession` の窓。月曜始まりと日曜始まり、iPad 11 の縦と iPhone の横）。1.4.3 から compat-span-143 も読む（`TEGAKI_COMPAT_SPAN_143_FIXTURES`。月と年だけなので 1 ページの道と同期だけを通る）。1.7 から compat-span-17 も読む（`TEGAKI_COMPAT_SPAN_17_FIXTURES`。週と日の見本は横の道も通る）。1.8 から compat-relief も読む（`TEGAKI_COMPAT_RELIEF_FIXTURES`。開かない・1.3 の保存の口 `PageSlot.persist` は `.refused`（1.3 は上書きできない）・同期で運んで送り返さない） |

## Probe が確かめること（見本のファイルごと）

- `MANIFEST` とフォルダの `*.json` が両方向で同じ。月曜と日曜の行がある（compat-relief は月曜の行だけ）。全部の行に、その版の期待（描く線の数、または「開かない」）が `Version.swift` にある。
- 読める・ページ id がファイル名のとおり・書き戻すバイトが同じ・JSON と圧縮した形の往復が同じ。
- ファイルの項目（線と知らない道具の項目）と墓標が全部残り、どの線も書かれたまま（マス・点。切らない・動かさない）。
- その版のレイアウト（予定なし・そのページの線の下端・東京）で、描く線（`InkLedger.drawing()` と同じ: 点があり、マスがレイアウトにある生きた線）の数が期待どおり。投げなわの候補が描く線と同じ。描く線は紙の上の範囲を持つ。開かないページ（1.0・<1.1.1> の日曜始まりの週。その日の週は `w-2026-11-02`）は「開かない」と期待どおり。compat-relief のページ（その版に無い id）は、レイアウトを作らず「開かない」と期待どおり（描く線 0）。その版の端末の線との merge の代わりに、別の 1.8 の端末がそのページのマスに書いた線が同期で届いた形で merge する。
- 開いても何も動かない（帯の移し替え）・自分との merge で変わらない・その版が描く線を全部消しても、ほかの項目は 1 バイトも変わらない・その版の端末が自分のマスに書いた線と両方向で merge しても、ほかの項目と墓標は変わらない。
- 全部のページの書き出し → 取り込みで全部がそのまま入り（飛ばし 0）、書き出し直すと同じバイト。
- （compat-span-143 だけ）その版のレイアウトで、描く線がそのマスの中に上から下まで収まる。見本 12・13 では、1.4.3 が伸ばした行に書いた線を、古い版の行がそのページの手書きの下端 ＋ 12 まで伸びて収める（K-4、B_DESIGN §3.1）。x は見ない（見本 8・10 は横にはみ出す形）。
- 版ごとの確かめ（`versionExtraChecks(pages:)`、下）。

最後の行が `span-compat <版>: N checks, 0 failed` で、終了の状態が 0 なら合格。失敗は `FAIL` の行に出て、終了の状態は 1。手元で走らせた数（2026-11-20、`run.sh`）: v10 274・v11 274・v123 278・v13 310。compat-span-143（1.4.3 の D1a、`run.sh … compat-span-143`、11/28 07:07 に測り直し）: v10 150・v11 150・v123 150・v13 166（8 ファイル × 18 ＋ MANIFEST と書き出しの 6、v13 は SpanGuard の 8 × 2 を足す）。compat-span の数は変わらない。compat-span-17（1.7 の K、`run.sh … compat-span-17`、2026-12-22 に手元で測った）: v10 140・v11 140・v123 142・v13 158（8 ファイル × 17（開かない日曜の週は 15）＋ MANIFEST と書き出しの 6、v13 は SpanGuard の 8 × 2 を足す）。compat-span・compat-span-143 の数は変わらない。compat-relief（1.8 の D1a の G、`run.sh … compat-relief`、2026-12-22 に手元で測り、v11・v123 は 2026-12-23 に見直しの直しで測り直した）: v10 66・v11 70・v123 70・v13 78（4 ファイル × 15 ＋ MANIFEST と書き出しの 6、v11・v123 は本物の `PageNavigation.parse` の 4 を、v13 は SpanGuard と 1.3 の `PageNavigation.parse` の 4 × 3 を足す）。ほかの 3 つのフォルダの数は変わらない。

### 版ごとの確かめ `versionExtraChecks(pages:)`

`run.sh` は `Common.swift`・`main.swift`・`Version.swift` を 1 つのパッケージにまとめる。上から順に動くコードは `main.swift` にしか書けないので、ある版にだけある確かめは、`main.swift` が見本を全部読んだ後に 1 回呼ぶ `versionExtraChecks(pages:)`（読めた見本のページ全部）に書く。どの `Version.swift` にもこの関数が要る（無いと組み立てが落ちる）。確かめの無い版（v10。1.8 までの v11・v123 も）は何もしない同じ名前の関数を持つ。

- **v11・v123**（1.8 から）: その版の形でない id のページ（compat-relief の 4 つ。Probe は自分の `pageRef` で「開かない」と決める）を、その版の本物の `PageNavigation.parse` にも通し、ページを読まないことを見る。ほかの 3 つのフォルダにはそういうページが無いので、数は変わらない。そういうページがあれば最後に行 `PageNavigation of <版>: 4 pages not of its forms, 0 read` を出す（読んだページは `FAIL` の行にも出る）。1.0（v10）は `PageNavigation.parse` を持たないので見ない。

- **v13**: 全部の見本のページを 1.3 の `SpanGuard.checkForSave`（`PageSlot.persist` が両方の道で保存の前に通す）に通し、`.ok`（直した項目が 0、ページ id も 1.3 の書く形）であること。1.3 の端末がその見本を保存し直しても何も落とさない。あわせて `SpanGuard.checkForTransfer`（書き出し・取り込み・PDF のページ）も通ること。見本に窓の名前（`<pageId>|…`・`span~…`）が混じると落ちる。最後に `SpanGuard of 1.3 (955fe67): 16 pages …, 0 repaired or refused` の行を出す。1.8 から、compat-relief のページ（1.3 の書く形でない id）は逆に `.refused` であること（1.3 はそのページの画面を持たず保存しない。保存の口が断るので上書きもできない）、`checkForTransfer` を通ること、1.3 の `PageNavigation.parse` が読まないことを見て、行の末尾に `, 4 not of its write form (refused as expected)` を足す。

## 走らせ方

古い版の TegakiKit を取り出し、`run.sh` に渡す。作業フォルダはリポジトリの外（省くと一時フォルダ）。

```sh
# <dir> はリポジトリの外の空のフォルダ
mkdir -p <dir>/v10 <dir>/v11 <dir>/v123 <dir>/v13
git archive a21e4692109e504701b507ad9c695181fdecddfd TegakiKit | tar -x -C <dir>/v10
git archive "$(tr -d '[:space:]' < tools/l10n/ja-baseline-ref.txt)" TegakiKit | tar -x -C <dir>/v11
git archive 43fe36666a2120e8a23adf4fc76244151a395e6f TegakiKit | tar -x -C <dir>/v123
git archive 955fe678ec9f999ac45fac1b372f246e43c02f95 TegakiKit | tar -x -C <dir>/v13
tools/span-compat/run.sh v10 <dir>/v10/TegakiKit <dir>/work
tools/span-compat/run.sh v11 <dir>/v11/TegakiKit <dir>/work
tools/span-compat/run.sh v123 <dir>/v123/TegakiKit <dir>/work
tools/span-compat/run.sh v13 <dir>/v13/TegakiKit <dir>/work
# 1.4.3: 2 つ目のフォルダ（4 つ目の引数）
tools/span-compat/run.sh v10 <dir>/v10/TegakiKit <dir>/work compat-span-143
tools/span-compat/run.sh v11 <dir>/v11/TegakiKit <dir>/work compat-span-143
tools/span-compat/run.sh v123 <dir>/v123/TegakiKit <dir>/work compat-span-143
tools/span-compat/run.sh v13 <dir>/v13/TegakiKit <dir>/work compat-span-143
# 1.7: 3 つ目のフォルダ
tools/span-compat/run.sh v10 <dir>/v10/TegakiKit <dir>/work compat-span-17
tools/span-compat/run.sh v11 <dir>/v11/TegakiKit <dir>/work compat-span-17
tools/span-compat/run.sh v123 <dir>/v123/TegakiKit <dir>/work compat-span-17
tools/span-compat/run.sh v13 <dir>/v13/TegakiKit <dir>/work compat-span-17
# 1.8: 4 つ目のフォルダ
tools/span-compat/run.sh v10 <dir>/v10/TegakiKit <dir>/work compat-relief
tools/span-compat/run.sh v11 <dir>/v11/TegakiKit <dir>/work compat-relief
tools/span-compat/run.sh v123 <dir>/v123/TegakiKit <dir>/work compat-relief
tools/span-compat/run.sh v13 <dir>/v13/TegakiKit <dir>/work compat-relief
```

Xcode は要らない（Probe は Kit だけを使う。この Mac の Command Line Tools の `swift build` で通る）。組み立てた Probe は見本のフォルダを引数に取るので、変異の確かめ（`docs/M7D_CONTRACT.md` §5.3 の 6）は、見本のフォルダをリポジトリの外に写し、写しの 1 つを変えて `<dir>/work/span-compat-v13/.build/debug/Probe <写したフォルダ>` を走らせる（リポジトリの見本は変えない）。前置名のマス（`w-2026-12-14|grid`）の線を 1 本足すと v13 の `SpanGuard` の 2 つの確かめが落ち、線を 1 本消すと描く数の確かめが落ちる。

CI は `compat-v1.0` のジョブで、既にある `v10`・`v11` の checkout と、`git archive` で取り出した `v123`（43fe366）・`v13`（955fe67）に対して同じことをする。同じジョブで、43fe366 の木全体（`v123app`）のアプリの単体テストに `AppTests/Real123LedgerTests.swift` を、955fe67 の木全体（`v13app`）のアプリの単体テストに `AppTests/Real13LedgerTests.swift` を足し、そのクラスだけをシミュレータで走らせる（見本のフォルダは `TEST_RUNNER_TEGAKI_COMPAT_SPAN_FIXTURES`）。このジョブは `macos-26`（Xcode 26.6）のまま（`docs/M7D_CONTRACT.md` §3.9）。

アプリのテスト（`Real123LedgerTests`・`Real13LedgerTests`）はシミュレータが要るので手元では走らない。手元では型の確かめだけをする: その版の木全体を `git archive <SHA> | tar -x -C <dir>/v13app` で空のフォルダに出し、テストのファイルを `<dir>/v13app/Tests/TegakiCalendarTests/` に写して、`(cd <dir>/v13app && TYPECHECK_DEFINES=DEBUG tools/typecheck/typecheck.sh <dir>/tc13)`（その版の `tools/typecheck/typecheck.sh`。Mac Catalyst の型の確かめ）。

## 見本を足すとき

見本を `MANIFEST` に足すと、Probe（4 つの `Version.swift` の `expectedDrawn`）・`Real123LedgerTests`（`drawnBy123`）・`Real13LedgerTests`（`drawnBy13`。v13 の `expectedDrawn` と同じ数）・`TegakiKit/Tests/CompatSpanTests` が、その行の期待が無いことで落ちる。見本のファイルから数を書き出して、それぞれに 1 行足す（版のレイアウトにあるマスの、点のある生きた線の数。1.3 は週にメモの `extra` があるので、週のメモの線も数える）。月曜の形なら、CI が compat11 の一時フォルダにも写すので、`tools/compat-span/EXPECTED_MIN` も数え直す（1 ファイル 17 件）。

見本は v13 の `versionExtraChecks` で 1.3 の `SpanGuard.checkForSave` も通る。窓の中だけの名前（`<pageId>|…`・`span~…`）を持つ見本は 1.3 が保存し直すときに直す（＝変える）ので、足してはいけない（足すと v13 の Probe と `Real13LedgerTests` が落ちる）。版ごとの確かめを足したときは、その確かめが新しい見本にも当たることを、手元の `run.sh` で見る。

1.3 の数え方（v13・`drawnBy13`、2026-11-20 に見本のファイルから数えた）: 日は `grid` と `extra`、週は `grid` と週のメモの `extra`、月は日のマスと `memo`、年は日のマスにある、点のある生きた線（墓標の線と知らない道具の項目は数えない）。1.2.3 と違うのは週のメモの 3 つだけ: `w-2026-12-14` は 4（`grid` 2・`extra` 2。1.2.3 は 2）、`w-2026-12-21` は 1（1.2.3 は 0）、`w-2026-12-20` は 1（1.2.3 は 0）。

## 版を足すとき

1. `v<版>/Version.swift` を作る: `versionName`・`versionFolder`、全部の `MANIFEST` の行の `expectedDrawn`、その版の画面と同じ `versionLayout`、`versionExtraChecks(pages:)`（その版だけの確かめが無ければ、何もしない関数）。使う API はその版の TegakiKit にある物だけ（`Common.swift`・`main.swift` の API も、その版にあること）。
2. `run.sh` の注（版と commit）と `case` に版を足す。
3. `.github/workflows/build.yml` の `compat-v1-0`: その版の取り出し（`git fetch --depth=1 origin <SHA>` → `git archive`）と、`for V in …` に版を足す。アプリのテストがあれば、その木全体に写して走らせる段を足す。
4. この README の表・走らせ方・数を直す。手元の `run.sh` で、新しい版と前からの版が全部 0 failed になることを見る。

週のメモの見本（fixture 4、§5.2）は 3 つ足した: 月曜の `w-2026-12-14.week-memo.json`（メモの線 2 本と、24 時をまたいで書いた `grid` の線・中心まで 24 時の下にある `grid` の線（取り込みか手で直したファイルの形。手で書いた JSON））、月曜の `w-2026-12-21.week-memo-neighbor.json`（左の週から入るメモの線）、日曜の `w-2026-12-20.week-memo-sunday.json`（日曜の形の週のメモ）。1.2.3 までの週には `extra` のマスが無いので、メモの線は描かれず残る（`grid` の 2 本は描かれる）。1.0・<1.1.1> は日曜の週を開かない。`EXPECTED_MIN` は月曜の 2 ファイルの分（2 × 17）を足した。

## compat-span-143（1.4.3）

`TegakiKit/Tests/Fixtures/compat-span-143/` は、月と年を横につないだ窓が書く形の見本（`docs/R1_4_3_CONTRACT.md` の §8.3・0g-30）。作り手は `swift run --package-path TegakiKit KitChecks --write-compat-span-143-fixtures`（`TegakiKit/Tests/CompatSpan143Fixtures`、compat-span と同じ Kit の横の道）、凍結の表は `tools/span/FIXTURES_1_4_3.sha256`、今のコードと 1.0 の凍結の写しの読み手は `TegakiKit/Tests/CompatSpan143Tests` と KitChecks の節「compat-span-143 (1.4.3)」。見本を足すときは、4 つの `Version.swift` の `expectedDrawn143`、`Real123LedgerTests`・`Real13LedgerTests` の数、`CompatSpan143Tests` の表と SHA-256、KitChecks の表、`FIXTURES_1_4_3.sha256` を同じ commit で直す。月曜の形のファイルは CI が compat11 の一時フォルダにも写す（名前が compat11・compat-span と重なると落ちる）ので、本物の 1.0 の数（`real N=`）が 1 ファイル 17 件増える（`build.yml` の段「The real 1.0 read the compat-span-143 fixtures (1.4.3)」が `EXPECTED_MIN` ＋ 17 × 月曜の行の数 を見る。`EXPECTED_MIN` のファイルは変えない）。

| 見本 | ファイル（形） | 示すこと |
| --- | --- | --- |
| 8 | `m1-2026-11.memo-left.json`（monday） | 月のメモの線が右のページから左へはみ出す（`memo`、x −160〜260） |
| 9 | `m1-2026-10.move-source.json`・`m1-2026-11.move-destination.json`（monday） | 重なる日 2026-11-01 の投げなわの移動。元に墓標、行き先に新しい id、2 つのページに同じ名前のマス（K-2） |
| 10 | `y-2027.date-column.json`・`y-2026.december-right.json`（monday） | 2027 年の日付の列に中心がある線は `y-2027` の 1 月（01-20、x −128〜70）。12 月から右へ出る線は `y-2026` の 12-10（紙の x 1,200〜1,520） |
| 11 | `m1-2026-11.memo-sunday.json`（sunday） | 日曜始まりの窓のメモの線（12 月へはみ出す）。月の id とメモ欄は週の始まりで変わらない（K-11） |
| 12 | `y-2026.row-floor.json`（monday） | 年の行のそろえで伸びた所（06-15、マスの上から 350 lu）。古い版では行が手書き ＋ 12 まで伸びて見える |
| 13 | `m1-2026-11.last-row.json`（monday） | 月のアで伸びた最後の行（2026-12-03、マスの上から 600 lu）。古い版では行が手書き ＋ 12 まで伸びて見える |

## compat-span-17（1.7）

`TegakiKit/Tests/Fixtures/compat-span-17/` は、1.7 の項目（写真・PDF・文字の札）を貼ったページの見本（`docs/R1_7_CONTRACT.md` の §4.2・0q-35）。項目はページの JSON の `strokes` の中の知らない道具（`photo`・`pdf`・`text`）の項目なので、4 つの版はどれも描かず・消さず・書き戻す。作り手は `swift run --package-path TegakiKit KitChecks --write-compat-span-17 [<フォルダ>]`（`TegakiKit/Sources/KitChecks/CompatSpan17Fixtures.swift`。1.7 の `PaperItems.place` と `PaperItemEdit` で貼る・動かす・消す）、今のコードと 1.0 の凍結の写しの読み手は KitChecks の節「paper items (1.7)」と `TegakiKit/Tests/InkModelTests/PaperItemTests.swift`。凍結の表 `tools/span/FIXTURES_1_7.sha256`（9 行）は D1 で足す。見本を足すときは、4 つの `Version.swift` の `expectedDrawn17`、`Real123LedgerTests`・`Real13LedgerTests` の数（と日曜の形の名前の並び）、KitChecks と `PaperItemTests` の表を同じ commit で直す。番号は契約の表の 1〜8（compat-span・compat-span-143 の番号とは別）。

| 見本 | ファイル（形） | 示すこと |
| --- | --- | --- |
| 1 | `m1-2028-02.items.json`（monday） | 全部の鍵の写真（`day`・`iw`・`ih`・`ib`）、PDF（`doc`・`db`・`page`・`pages`・`name`）、札 3 つ（色 3 つ・大きさ 3 段、改行と日本語の字）、線 2 本（2028-02-10 と `memo`） |
| 2 | `m1-2028-02.sunday-memo.json`（sunday） | 日曜始まりで書いた月。`memo` の札（`day` なし）と、日曜の表の右下のマス 2028-03-11 にページの右端までの写真。月の id とメモ欄は週の始まりで変わらず、日のマスの場所が変わる（月曜の表では 2028-03-11 は最後の行の 6 列目）。項目は日のマスについて行く |
| 3 | `w-2028-02-07.items.json`（monday） | `grid` の写真（2028-02-07）、週のメモ `extra` の札（`day` なし）、予定の時刻（水曜 10:00〜11:00 の予定の箱）の上の写真（2028-02-09） |
| 4 | `w-2028-02-06.items-sunday.json`（sunday） | 同じ形の日曜始まりの週（K-11）。1.0・<1.1.1> は開かない |
| 5 | `d-2028-02-14.items.json`（monday） | `grid` と `extra` の写真・PDF・札（全部 `day` は 2028-02-14）、線 3 本（`grid` 2・`extra` 1。1.0 は `extra` が無いので 2 本を描く） |
| 6 | `d-2028-02-15.moved.json`（monday） | 動かした写し（元の id に墓標、写しの新しい id が生きている。K-2）と、消した札の墓標 |
| 7 | `d-2028-02-16.cap.json`（monday） | 30 個の項目（1 ページの上限）と線 1 本 |
| 8 | `m1-2028-03.future.json`（monday） | 後の版の鍵 `"x-future": 1` を持つ写真、知らない色の名 `"mint"` の札、段の外の大きさ 40 の札（1.7 は黄色・大で描き、JSON は替えない） |

## compat-relief（1.8）

`TegakiKit/Tests/Fixtures/compat-relief/` は、1.8 が足す 4 つのページ id のページの見本（`docs/R1_8_CONTRACT.md` の §4 K-7・§5.4）。どれも線と 1.7 の項目を 1 つ持ち、週の終日の欄は墓標も持つ。4 つの版はこの id のページを持たないので、開かず・描かず、同期・書き出し・取り込みで 1 バイトも替えずに運ぶ。1.3 の保存の口（`SpanGuard.checkForSave`）はこの id を断る（1.3 は上書きできない）。作り手は `swift run --package-path TegakiKit KitChecks --write-compat-relief [<フォルダ>]`（`--out <フォルダ>` も読む。`TegakiKit/Sources/KitChecks/CompatRelief18Fixtures.swift`）、今のコードと 1.0 の凍結の写しの読み手は KitChecks の節「compat-relief (1.8)」（`CompatRelief18Checks.swift`）と Kit のテスト `TegakiKit/Tests/CompatRelief18Tests/`。凍結の表 `tools/span/FIXTURES_1_8.sha256`（5 行）は D1 で足す。見本を足すときは、4 つの `Version.swift` の `expectedDrawnRelief`、`Real123LedgerTests`・`Real13LedgerTests` の `reliefFiles`、KitChecks と `CompatRelief18Tests` の表を同じ commit で直す。番号はこのフォルダの 1〜4（ほかのフォルダの番号とは別）。

| 見本 | ファイル（形） | 示すこと |
| --- | --- | --- |
| 1 | `wa-2027-03-01.band.json`（monday） | 月曜 2027-03-01 から始まる週の終日の欄。列 3 つ（`band:2027-03-01`・`band:2027-03-03`・`band:2027-03-05`）の線、消した線の墓標、`band:2027-03-05` の札 |
| 2 | `da-2027-03-02.band.json`（monday） | 2027-03-02 の日の終日の欄。`band` の線 2 本と写真 |
| 3 | `dc-2027-03-02.note.json`（monday） | 2027-03-02 の日のカードの余白。`note` の線 2 本と PDF |
| 4 | `ec-5385a18d531e690c00d8aa77fabbc1e7.note.json`（monday） | 予定のカードの余白（16 進 32 字の id。日付を持たない）。`note:2027-03-02` の線 2 本と札 |
