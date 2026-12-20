# 1.6.1 の契約（予定の画面の日にちと時刻を、純正の「カレンダー」の形に）

> **版**: 第 1 版（2026-12-20、1.6 を審査に出している間に前倒しで書いた版。本人の 12/20 の依頼と、お尋ね 1 の答え「そろえる」を入れた）
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§9 の確かめ表は、TestFlight のビルドが届いた時に、番号を書いて改めてお渡しします（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.6.1 の作業はこの文書に従います。元は、本人の 2026-12-20 の依頼（§1.2。字のまま）、リードの決め L42（版は 1.6.1）、本人へのお尋ね 2 つの答え（§0.3）、下調べの 4 つのメモ（scratchpad の `r161/`: シミュレータで純正の「カレンダー」とてがき 1.6 を押し比べたメモと写真、コードの読み、Web の読み、設計のメモ。repo には写真を入れない。記録 `docs/R1_6_1.md` の L3）。[M7_PLAN.md](M7_PLAN.md) の §1.3（K-1〜K-11）と §4（版の表）。1.6 の契約 [R1_6_CONTRACT.md](R1_6_CONTRACT.md)（以下 C16）の決まりのうち、この文書が書き替えない物（CI の順番・揺れの読み方・承認の commit の守り・道具の形）は、そのまま 1.6.1 にも当てはめます。食い違ったら、この文書が先です。
>
> **材料と行番号**: 行番号は枝 `r161` の頭 5231309 の物（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.6 の確かめた commit da70603 と 1 バイトも同じ。`git diff --stat da70603 5231309 -- Sources TegakiKit Tests tools .github project.yml` が空【事実】）。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。印: 【事実】はコードか記録で確かめた事、【観察】は下調べでシミュレータ（iOS 27.2）を押して見た事、【推定】は事実から考えた事、【未確認】は確かめられなかった事（§12.1 にどこで確かめるかを書く）、【見込み】は数の前もっての見積り（D1 で数えて V の宣言に書き直す）。決めどころの番号は **0n-n**（§11。1.6 の 0m-、1.5.1 の 0k- とは別）。変異の番号は **RD-n**（§5.7）。手元の試しの番号は **DP-n**（§3.12）。

---

## 0. まとめ（本人向け）

### 0.1 1.6.1 ですること

- 予定を作る画面・直す画面の「開始」「終了」の行を、**純正の「カレンダー」と同じ形**にします。
- 「開始」と「終了」の行に、**日にちのボタン**（2026/12/20 のような所）と**時刻のボタン**（13:00 のような所）が並びます。2 つの行で、ボタンの位置がそろいます。
- 日にちのボタンを押すと、**その行のすぐ下に月の暦**が開きます。下の行は押し下げられるだけで、隠れません。日を選んでも暦は開いたままで、「終了」も同じ長さのまま付いて動くのが見えます。
- 時刻のボタンを押すと、同じ所に**時刻の輪**（時と分を回して選ぶ所）が開きます。分は **5 分ずつ**動きます（純正と同じ）。
- 開くのは**いつも 1 つだけ**です。ほかのボタンを押せば 1 回で切り替わり、**同じボタンをもう一度押すと閉じます**。閉じるために外を押す手間はなくなります。
- 終わりを始まりより前にすると、「終了」の日にちと時刻に**取り消し線**が付きます。今のように黙って直すことはしません。そのまま「保存」を押すと、今と同じ赤い字「終了は開始より後にしてください」が出て、保存しません（お尋ね 2 の答え）。「開始」を前に動かせば線は消えます。
- 「終日」のスイッチは、いちばん上から**「終了」の下**に移ります。終日の時も、行の名前は「開始」「終了」のままです（今は「開始日」「終了日」に替わります）。
- 暦の**週の始まり**を、アプリの設定（設定 › 週の始まり）に合わせます。今は暦だけ日曜始まりで、月のページ（月曜始まり）とそろっていません。
- 1.6 で入った**繰り返しの「終わり」の日付**も、同じく「押すと下に暦が開く」形にそろえます（お尋ね 1 の答え）。開くのは、ここも含めていつも 1 つだけです。
- ほかのアプリで作った 9:07 のような予定は、時刻の輪を回さなければ 9:07 のまま残ります。
- iPad も同じ使い方です。予定の画面は今と同じく真ん中のカードで、暦と時刻の輪はカードの中の押した行のすぐ下に開き、開いた所が見えるようにカードの中が送られます。

### 0.2 変わらないもの

- 「開始」を動かすと「終了」が長さを保って付いて来ること（今も純正と同じです）。
- 予定を作る時の開き方と最初の時刻（「＋予定」、長押し、枠を描く、投げなわの「予定にする」）。
- タイトルの手書き、「繰り返し」の行の選び方と言葉（「2 週ごと」など）、保存の時の「この回だけ／以降すべて」、カレンダー、場所、メモ。
- iPad の予定の画面の形（真ん中のカード）。純正は「＋」から出る小さな枠ですが、手書きのタイトル欄を広く使えるので今のままにします。
- 「時間帯」の行は付けません（このアプリは端末の時間帯だけを使うためです）。
- キャンセルの時の確かめ（純正は「破棄しますか」と聞きますが、今回のご依頼の外なので今のままです。ご希望があれば別の版で合わせます）。
- 予定の保存のしかた、手書きのデータ、同期、ほかの端末やアプリとの行き来には触れません。新しく覚える設定もありません。
- アプリの画面の字は増えません（今ある「開始」「終了」「終日」などをそのまま使います）。

### 0.3 お尋ねの答え（2 つとも決まりました）

1. 繰り返しの「終わり」の日付も、開始・終了と同じ「押すと下に暦が開く」形にするか → **そろえる**（本人 2026-12-20「1.揃える。」）。
2. 終わりを始まりより前にしたまま「保存」を押した時 → お返事は無く、**おすすめのまま**にします: 「保存」は押せるままで、押すと今と同じ赤い字でお知らせし、保存しません（純正も、線が付いた間も保存のボタンは押せるままでした）。
- この 2 つは、ほかの答えに替えることもできます（作りと確かめ表の一部のやり直しになり、数日遅れます。§8.5）。

### 0.4 いただく言葉（字のまま）

1. 「**この内容で入れてよい**」— TestFlight の 1.6.1 と確認ページを見ていただいた後。
2. 「**1.6.1 を審査に提出して良い**」
3. 「**1.6.1 を公開して良い**」
4. 「**まとめて良い**」— 公開の後、1.6.1 の作業を本流にまとめる時。

1.6 と同じく、4 つを一度にいただいても構いません。**審査に出すのは 1.6 が公開された後**です（1 つのアプリで審査に出せる版は 1 つずつのため）。ほかに伺うのは、年齢区分に新しい問いが出た時だけです。

### 0.5 確かめ表

- **10 行**です（§9）。前の 5 行は iPad、後の 5 行は iPhone で行います。
- どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません。保存する行は、1.6 の時と同じ試しのカレンダー「てがきテスト」に保存します。
- 押し方と、どうなれば合格かを行ごとに書きます。迷った行は「?」と書いていただければ、こちらで読みます。
- 自動の確かめで分かる事（言葉ごとの見え方、字の大きさを最大にした時など）は表に入れず、こちらで見ます。

### 0.6 日程の目安（外の締め切りはありません。進められる所は前倒しします）

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/20 | この約束（第 1 版）と記録 | このまとめを読む（お尋ねは済み） |
| 12/21〜12/22 | 自動の確かめの準備（版の番号・1.6 のテストの守り・比べる元の写真） | なし |
| 12/22〜12/25 | 作り・テスト・写真 | なし |
| 12/24〜12/26 | 新機能の文（16 の言葉）・サポートページ（日本語・英語）・審査メモ | なし |
| 12/26〜12/28 ごろ | TestFlight 1.6.1（ビルド 39 以上）と確認ページ | 確かめ表（§9）、「この内容で入れてよい」 |
| 1.6 が公開され、確かめ表が全部 ○ になった後 | 審査に提出（手動公開） | 「1.6.1 を審査に提出して良い」 |
| 審査が通った後 | 公開 → 本流にまとめる | 「1.6.1 を公開して良い」「まとめて良い」 |

- 自動の確かめは 1 回に 2 時間半〜3 時間かかり、1 日に回せるのは数回です。直しが要れば、日が 1 日ほどずれます。
- 年末年始（12/19〜1/4）は審査が遅れることがあります（確かな話ではありません）。1.6 の審査が長引けば、1.6.1 の提出もその分後になります。
- 1.6 が審査で戻された時は、1.6 の直しを先にします（§8.5）。
- 週の使用量が 95% に届いたら止め、使える日に続けます。

---

## 1. 土台・決定・範囲

### 1.1 土台

- 枝 **`r161`** は `r16` の頭 **5231309** から作った（2026-12-20。手元の作業の木。push はまだ）。5231309 は 1.6 の確かめた commit **da70603**（タグ `r16-v-da70603`、TestFlight ビルド 38）の上に docs だけを足した物【事実: §頭の注】。
- 1.6 は 2026-12-20 11:32 JST に審査へ提出し、審査待ち（提出 5b23abed-84b5-43b3-91c5-be4d86fbd1f9、手動公開。`docs/R1_6.md` の D4）【事実】。本人の「1.6 を公開して良い」「まとめて良い」はいただき済み。
- **1.6 との順番**（0n-2）:
  1. 1.6 の D5 で、リードが `r16` を main へ `--no-ff` でまとめる（C16 §8.6）。
  2. その後で、`r161` に新しい main を **`--no-ff` の merge で**取り込む（rebase はしない。履歴を書き替えない。force push しない）。docs のぶつかり（この契約・`docs/R1_6.md`・`docs/M7_PLAN.md`・`docs/SUPPORT*.md`）はリードが解いて記録する。
  3. 取り込んだ後、`git diff <確かめた commit> HEAD -- Sources TegakiKit Tests tools .github project.yml` が空なら V と確かめ表はそのまま。空でなければ §8.5 の表のとおり。
  4. 1.6.1 を審査に出すのは、**1.6 が READY_FOR_SALE になり、main にまとまり、`r161` がその main を取り込んだ後**だけ（R1_4_1_CONTRACT §1.2 と同じ決まり）。
- 1.6 のコードが替わった時（1.6 が審査で戻されて直した時）は、`r161` に新しい `r16` を merge で入れ、基準（J-4 の写し・`TESTS_1_6` の blob・1.6 の V の数）を 1.6 の新しい確かめた commit とその run に替えて、D0 の関門からやり直す（§8.5）。

### 1.2 依頼と決定

- 本人の依頼（2026-12-20 12 時台、字のまま）: 「予定を作成する時に、日にち、時間を一度に変更できる仕様にして欲しいです。仕様のモデルとしては、アップル純正カレンダーに準じて欲しいです。そっちの方が統一感がありますし、ユーザーも操作に迷いません。」
- 読み（下調べの見比べ【観察】）: 純正の「カレンダー」も、1 回押して日にちと時刻を 1 つの枠に同時に出すことはしない。「開始」「終了」のそれぞれに日にちと時刻のボタンがあり、押した物の編集が**その行のすぐ下に**開き、下の行を押し下げる。開くのは 1 つだけで、ほかのボタンは 1 回で切り替わり、閉じる手間が要らない。これが「一度に変えられる」感じの元。だから 1.6.1 は、**今の浮いた枠（compact の `DatePicker`）を、純正の「下に開く・1 つだけ」の形に替え**、同じカードで見えた周りの細部（5 分の輪、黙って直さず線、行の順、終日の行の名前、ボタンのそろい）も純正に合わせる。
- 版（リードの決め L42。0n-1）: 1.6 のすぐ後の小さな版 **1.6.1**（1.4 の後の 1.4.1 と同じ形）。1.7 は 1.5 の残しのまま。理由: 予定の画面の日付のカードだけに触れる（K-1〜K-11 は替わらない、新しいキー 0）。1.7 は重く（手書きのデータ・互換のテスト）、依頼が遅れる。「次回の修正依頼」は次の版と読める。1.7 は 1.6.1 のシートの上に作れる。
- お尋ねの答え（`docs/R1_6_1.md` の L4）: 1 は**そろえる**（本人 2026-12-20「1.揃える。」）。2 は答えが無く**既定**（保存は押せるまま、押すと今の赤い字で保存しない）。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 「開始」「終了」の行を、日にちのボタン＋時刻のボタンに。押すとその行の下に開く・1 つだけ・同じボタンで閉じる | 0n-3 | Y | D1 |
| 2 | 日にちは `.graphical` の日付だけの `DatePicker`、時刻は別の輪（`UIDatePicker` の `.wheels`、5 分） | 0n-3・0n-5 | Y | D1 |
| 3 | 終わりが始まりより前の時、黙って直さず「終了」の 2 つのボタンに線。保存で今の赤い字 | 0n-4・0n-12 | F・Y | D1 |
| 4 | 行の順を「開始・終了・終日」に。終日の時も行の名前は「開始」「終了」 | 0n-6 | Y | D1 |
| 5 | 2 つの行のボタンの幅をそろえる。開いている間もボタンの色を替えない | 0n-7・0n-8 | Y | D1 |
| 6 | 暦の週の始まりをアプリの設定に | 0n-9 | Y | D1 |
| 7 | 繰り返しの「終わり」の日付も同じ形・同じ「1 つだけ」に | 0n-11 | Y | D1 |
| 8 | 形の部品（純粋な関数）: `setStartDay`・`setStartTime`・`setEndDay`・`setEndTime`・`endIsBeforeStart`、`setEnd` の直しを外す | 0n-4・0n-19 | F | D1 |
| 9 | 写真モードの新しい引数 `--screenshot-date` | 0n-15 | S | D1 |
| 10 | 単体テスト・UI テスト・変異 | §5 | F・U・C | D1・D1c |
| 11 | CI の配線・`TESTS_1_6`・新しい写真の段・iPad の UI の段 | §6 | C | D0・D1 |
| 12 | 新機能の文（16 の言葉）・審査メモ・SUPPORT（日英） | §7 | A・X・W | D2 |
| 13 | 確認ページ・確かめ表・提出・公開 | §8・§9 | リード | D3〜D5 |

### 1.4 範囲外（1.6.1 ではしない）

- iPad の入れ物（純正は「＋」からの小さな吹き出し、てがきは真ん中のカード。`usesFormSheet` に触れない）。
- 「時間帯」の行（予定ごとの時間帯を持たない。形は端末の時間帯で動く）。
- 繰り返しのメニューの言葉（「2 週ごと」と純正の「隔週」、「カスタム」）と、1.6 の繰り返しの決まり全部。
- キャンセルの時の「破棄しますか」の問い（別の小さな項目にできる。本人のご希望があれば）。
- 新しい予定の最初の時刻（純正は次の正時から 1 時間。てがきは週・日で 9:00〜10:00、月・年で終日、長押しは 15 分に寄せる。`openCreate` は凍結の字。F-10）。
- 場所・メモ・カレンダーの節、通知（純正の「通知」「オプション」）。
- 終日をオフに戻した時に、純正で一度だけ見えた「終了の輪がひとりでに開く」動き（たまたまに見えるので写さない。0n-10）。
- Web 版（`event-dialog.js` の `moveEnd` は今の直しのまま。Web とアプリを結ぶテストは無い【事実】）。

### 1.5 1.6 から送られたもの

- **1.6 のテストの凍結**: 1.6 の新しいテスト 10 ファイル（§5.1）を `tools/span/TESTS_1_6.sha256` で凍結する（D0。各版が前の版のテストを凍結した形）。
- **比べる元の写真**: 1.6 の V の run 50455455557 の J-4（77 枚）、繰り返しの写真 12 枚、XCUI の添付、Duo の run 50481632574（16 枚）。保ちは 7 日なので、消える前に控える（§6.7 の S0'）。
- **出し方の道具**: 手元の `asc16`・`confirm16`・`d4watch16` を写して 1.6.1 の物を作る（T0。**1.6 の D5 の後**。§8.4）。
- **1.6 の D5 の後片付け**（`r16` を main へ、Web の SUPPORT、日本の店）は 1.6 の契約のとおり。1.6.1 はそれを待ってから main を取り込む（§1.1）。

---

## 2. 構成とファイル所有

| 役 | ファイル | すること |
| --- | --- | --- |
| Y | `Views/EventDateRows.swift`（新しい） | `EventDateField`・`EventDatePill`・`EventDateRow`・`EventTimeWheel`（§2.1）。200 行ほど【見込み】 |
| Y | `Views/EventEditorSheet.swift` | `dateSection`（:331-352）を新しい行に。日付の Binding（:394-426 の `startBinding`・`endBinding`）を 4 つに。`@State openField`、`ScrollViewReader`、閉じる `.onChange`、`init` で週の始まりと写真モードの `dateShot` を読む。**`save()`（:430〜）・2 つの `.recurrenceScopeDialog`（:270・:275）・「保存」の `.disabled(isBusy)`（:262）・`usesFormSheet` は 1 字も替えない** |
| Y | `Views/EventRepeatSection.swift` | :48 の `DatePicker`（「終わり」の日付）をボタン＋下に開く暦に。`open: Binding<EventDateField?>` を足す（1.6 の §2.1 の接点はこの契約が替える） |
| Y | `Persistence/WeekStartChoice.swift` | 暦に渡す `Calendar` を作る関数を 1 つ足す（§3.5。lint L-14 のため、`firstWeekday` を書くのはこのファイルだけ） |
| F | `Views/EventEditorForm.swift` | `setStartDay`・`setStartTime(minute:)`・`setEndDay`・`setEndTime(minute:)`・`endIsBeforeStart`。`setEnd` の直しを外す。注を直す（§2.1・§3.3） |
| S | `Support/ScreenshotMode.swift` | `--screenshot-date`（`DateShot`、`dateShot(_:)`）。作る画面の `init` だけが読む。**`Sheet` の 11 の場合は替えない**（F-4） |
| F・U | `Tests/TegakiCalendarTests/EventEditorFormTests.swift`（凍結でない） | `testSetEndCorrections` を書き直し、新しいテストを足す（§5.4） |
| F・U | `Tests/TegakiCalendarTests/EventDateRowsTests.swift`・`DateShotTests.swift`・`EventDateWiringTests.swift`（新しい） | §5.4 |
| U | `Tests/TegakiCalendarUITests/DateRowsUITests.swift`（新しい） | §5.5 |
| C | `.github/workflows/build.yml`・`duo.yml`・`ja-baseline.yml`、`tools/ci/date-shots.sh`・`tools/ci/date-rows-ipad.sh`（新しい）、`tools/span/TESTS_1_6.sha256`、`tools/l10n/ja-baseline-ref-1.6.1.txt`、`project.yml:23`、`docs/ci/BUILD_YML_NOTES.md`（N217 から）、`tools/shots/ink_ref_xcui.tsv`（測り直し） | §6 |
| A・X・W | `docs/store/*/whatsnew.txt`（16）、`docs/store/review-note.txt`、`docs/i18n/REVIEW.md`、`docs/SUPPORT.md`・`docs/SUPPORT.en.md` | §7 |
| リード | `docs/R1_6_1.md`・この契約・`docs/M7_PLAN.md`、確認ページ、Connect、本人への知らせ | — |

**替えないファイル**（触れたら見直しで戻す）: `Views/CalendarRootScreen.swift`（F-10。`openCreate`・`handleSubmit` の字、`.sheet(item: $editor, …)`）、`Calendar/*`、`EventKitService`（`apply` の本体は 1.5.1 の `applyBody151` のまま）、`Sync/*`、手書きのデータのファイル全部、`TegakiKit` 全部、`tools/l10n/source/*.json`（新しいキー 0）、凍結のテスト全部。

### 2.1 接点（Swift の形。名前は D1 で Y が替えてよいが、形と意味は替えない）

```swift
// Views/EventDateRows.swift
/// 日付の行の下に開いている 1 つ（nil = 何も開いていない）。どこにも保存しない（画面の状態だけ）。
enum EventDateField: Hashable { case startDay, startTime, endDay, endTime, repeatEnd }

/// 日にちか時刻を見せる灰色の丸いボタン。templates は同じ種類のボタンの字（自分と、もう一方の行の物）。
/// 見えないまま並べて、いちばん広い字の幅にそろえる（読み上げの木には入れない）。
struct EventDatePill: View {
    var text: String          // 見せる字（例 "2026/12/20"、"17:00"）
    var templates: [String]   // 幅を決める字
    var spokenTitle: String   // 「開始」「終了」、終日は「開始日」「終了日」、繰り返しは「日付」（今あるキー）
    var isOpen: Bool
    var isStruck: Bool
    var struckNote: String?   // 線の時の読み上げ（今ある赤い字のキー）
    var identifier: String    // "event.date.start.day" など（ASCII、訳さない）
    var action: () -> Void
}
// 読み上げのラベル = spokenTitle + " " + text（見える字を必ず含める。「から」を含めない。§5.2 の 1）。
// 値 = 線の時だけ struckNote。開いている時は .isSelected。.buttonStyle(.borderless)（1 行に 2 つのボタン）。

/// 「開始」か「終了」の 1 行。左に名前、右にボタン。入らない時は 2 段（ViewThatFits）。
struct EventDateRow: View { var title: String; var day: EventDatePill; var time: EventDatePill? }

/// 時刻の輪: UIDatePicker（.time・.wheels・minuteInterval 5）。値を書くのは .valueChanged の時だけ。
struct EventTimeWheel: UIViewRepresentable {
    static let minuteInterval = 5
    @Binding var date: Date
    var calendar: Calendar
    /// updateUIView で setDate するかどうか（差が 60 秒以上の時だけ。回している途中と戦わない）。
    static func needsSet(shown: Date, model: Date) -> Bool
}

// Persistence/WeekStartChoice.swift（L-14 のため、firstWeekday を書くのはここだけ）
/// 予定の画面の暦に渡す Calendar: base の firstWeekday を週の始まりの設定に（.monday → 2、.sunday → 1）。
static func pickerCalendar(_ base: Calendar, weekStart: WeekStart) -> Calendar

// Views/EventEditorForm.swift（純粋。全部単体テストできる）
mutating func setStartDay(_ day: DayKey)      // 開始の分と長さを保って日を動かす（終日は日数を保つ）
mutating func setStartTime(minute: Int)       // 開始の日のまま分を動かし、長さを保つ（時刻つきだけ）
mutating func setEndDay(_ day: DayKey)        // 終了の日（終日は最後の日を含む形）。終了の分は保つ。直さない
mutating func setEndTime(minute: Int)         // 終了の日のまま分。直さない
var endIsBeforeStart: Bool                    // allDay ? endDay < startDay : end <= start
// setStart(_:) は名前も意味も替えない（EventRepeatFormTests が呼ぶ。1.6.1 で凍結）。
// setEnd(_:) は名前を残し、直しを外す（「選んだとおりに置く」）。init と setAllDay の直しは残す。

// Views/EventRepeatSection.swift
// init に open: Binding<EventDateField?> を 1 つ足す。「日付」は EventDatePill(.repeatEnd) と、開いた時の暦。
// scopeNote・rowNotes・scopeNoteKeys（EventRepeatFormTests が読む static）は替えない。

// Support/ScreenshotMode.swift
enum DateShot: String, CaseIterable { case timed, startDay = "start-day", startTime = "start-time",
    endDay = "end-day", endTime = "end-time", endBefore = "end-before", repeatEnd = "repeat-end" }
// --screenshot-date <値>。無い時・知らない値は nil（今の写真とテストは 1 枚も替わらない）。作る画面の init だけが読む。
```

---

## 3. しくみ

### 3.1 ふるまいの表（純正の「カレンダー」・今・1.6.1 の後）

純正の列は下調べのシミュレータ（iOS 27.2、日本語）で押して見た物【観察】。見ていない所は【未確認】と書き、§12.1 に回す。

| # | 項目 | 純正の「カレンダー」 | てがき 1.6（今） | てがき 1.6.1（後） |
| --- | --- | --- | --- | --- |
| 1 | 入れ物 | iPhone は高い sheet。iPad は「＋」からの吹き出し（幅 約 346 pt） | iPhone は `.large` の sheet。iPad は真ん中のカード（約 535×608 pt） | **替えない**（手書きのタイトル欄を広く使うため。0n-10） |
| 2 | 行の順 | 開始・終了・終日・繰り返しが 1 つのカード | 終日・開始・終了。繰り返しは別のカード | **開始・終了・終日**。繰り返しは別のカードのまま |
| 3 | ボタン | 各行の右に日にち＋時刻。2 つの行で同じ x | compact のボタンが右寄せ。「9:00」と「10:00」で日にちのボタンがずれる | 日にち＋時刻。**種類ごとに幅をそろえ**、2 つの行でそろう |
| 4 | ボタンの字 | 「2026/12/20」「13:00」 | 「2026/12/20」「9:00」 | 今の compact と同じ字（言葉ごとの日付の短い形・時刻の短い形）。D0 で ja・en・de を見比べる（DP-4） |
| 5 | 開いている時のボタン | 字の色は替わらない | 字が青くなる | 純正どおり**替えない**。読み上げには `.isSelected` |
| 6 | 日にちを押す | 行のすぐ下に月の暦。下の行は押し下げ | 浮いた枠の暦が「終了」の行を隠す | **行の下に** `.graphical` の日付だけの暦 |
| 7 | 暦の週の始まり | 月曜（何の設定に従うかは【未確認】） | 日曜（`Calendar` の既定の `firstWeekday` 1）。月のページは月曜 | **アプリの週の始まりの設定**（暦だけ） |
| 8 | 日を選ぶ | ボタンがすぐ替わり、暦は**開いたまま**。終了の日も長さを保って付いて来る | 開いたまま。終了は付いて来るが枠の下で見えない | 開いたまま。終了が付いて来るのが見える |
| 9 | 時刻を押す | 行の下に時と分の輪。**5 分ずつ**。「時間帯」の行もある | 浮いた枠の輪。1 分ずつ。時間帯なし | **行の下に輪・5 分ずつ**。時間帯の行は付けない（0n-10） |
| 10 | 開始を動かす | 終了が長さを保って付いて来る | 同じ（`setStart`） | 同じ（`setStart` を替えない） |
| 11 | 1 つだけ・切り替え | 1 つだけ。ほかのボタン（同じ行でも別の行でも）は 1 回で切り替え。同じボタンで閉じる | 浮いた枠 1 つ。隠れた「終了」の行を押すと閉じるだけ | **純正の決まり**（§3.2） |
| 12 | ほかの閉じ方 | 「開始」の名前を押しても何も起きない。タイトルを押すとキーボードが出て、暦は**開いたまま**。ボタンを押すとキーボードは閉じる | 外を押す（その 1 回は飲まれる） | 純正の決まり。ほかに: 終日オン（時刻の輪だけ閉じる）、見るだけ・保存中になった時、保存・キャンセル・削除 |
| 13 | 終わりが始まりより前 | 終了の日にちと時刻に**同時に線**。言葉は出ない。✓ は押せるまま（押した後は【未確認】） | 形の中で黙って開始＋1 時間に直す（`setEnd`）。印は無い。ボタンには直す前の字が残って見えた | **直さない**。線がある間、終了の 2 つのボタンに線。言葉は出さない。「保存」は押せるままで、押すと今の赤い字で保存しない（0n-12） |
| 14 | 終わり＝始まり（時刻つき） | 【未確認】 | ＋1 時間に直す | 線（今の保存は `end <= start` を拒むので、線 ⇔ 保存を拒む） |
| 15 | 線の間に開始を動かす | 【未確認】 | （線が無い） | `setStart` の決まり（壊れた長さは開始＋1 時間）で線が消える |
| 16 | 終日オン | 時刻のボタンが消え、名前は開始/終了のまま、開いた輪は閉じ、線は消えた | 時刻のボタンが消え、名前が開始日/終了日に | 純正どおり名前は**開始/終了**。開いた時刻の輪は閉じ、開いた暦はそのまま。線は `endIsBeforeStart`（終日は日で比べる） |
| 17 | 終日オフ | 時刻が戻る（一度、終了の輪がひとりでに開いた） | 覚えた分を開始の日に。終了 ≤ 開始なら＋1 時間 | 今の `setAllDay` の決まり。**ひとりでに開かない**（0n-10） |
| 18 | 繰り返しの「終わり」の日付 | 【未確認】（純正の繰り返しの終わりは開いていない） | compact の浮いた枠（`EventRepeatSection.swift:48`） | **ボタン＋下に開く暦**、同じ「1 つだけ」（0n-11）。始まりより前の日は今のまま保存の時の赤い字（線は付けない） |
| 19 | 繰り返しのメニュー | しない/毎日/毎週/隔週/毎月/毎年/カスタム | しない/毎日/毎週/2 週ごと/毎月/毎年（カスタムは表せない時だけ） | 替えない（1.6 の言葉。`RepeatSheetUITests` が読む） |
| 20 | 変えた後のキャンセル | 「この新規予定を破棄してもよろしいですか?」 | すぐ閉じる | 替えない（範囲外） |
| 21 | 新しい予定の最初の時刻 | 次の正時から 1 時間 | 9:00〜10:00（週・日）、終日（月・年）、長押しは 15 分に寄せる | 替えない（F-10） |
| 22 | 輪で時刻を数字で打つ | 【未確認】 | システムの輪 | システムの `UIDatePicker` の輪のまま。本人の iPad（27.3）で見る（§9 の行 5。R5） |
| 23 | 見るだけ・保存中 | — | 日付の部品が使えない（`fieldsDisabled`） | ボタンは使えない（字は読める）。開いていた物は `fieldsDisabled` が true になった時に閉じる。1.6 の鍵は繰り返しの行だけのまま |
| 24 | 5 分の外の分（ほかのアプリの 9:07） | 【未確認】 | 出て、そのまま残る | ボタンは 9:07。値は輪の `.valueChanged` の時だけ替わるので、輪を開いただけでは丸めない（§3.4） |

### 3.2 「1 つだけ」の決まり（0n-3）

- シートに `@State private var openField: EventDateField?` を 1 つ。`Form` を `ScrollViewReader` で包む。
- ボタンを押す: まず `titleFocused = false`（キーボードを閉じる）。次に `openField = (openField == f) ? nil : f`。動きは `reduceMotion` なら無し、そうでなければ `.snappy`。
- `.onChange(of: openField)`: 開いた物へ `proxy.scrollTo(openField, anchor: nil)`（いちばん少ない送り。iPad のカードの決まった高さと、iPhone の横で、開いた所が見えるように）。
- `.onChange(of: form.allDay)`: 時刻の輪（`.startTime`・`.endTime`）が開いていれば閉じる。暦は閉じない。
- `.onChange(of: fieldsDisabled)`: true になったら閉じる。
- タイトルに触れても閉じない（純正どおり）。
- 開いた物の下の行: `dateSection` の中で、開いた行のすぐ後に編集の行を 1 つ入れる。編集の行は `.id(EventDateField.<場合>)` と `.accessibilityIdentifier("event.date.picker.<場合>")`（UI テストが読む）。
- 繰り返しの「終わり」の日付（`.repeatEnd`）も同じ `openField` を使う（`EventRepeatSection` に Binding で渡す）。だから日付の行の物が開いている時に「終わり」の日付を押すと、そちらへ切り替わる。

### 3.3 形の部品（`EventEditorForm`。0n-4・0n-19）

- 形は今どおり、日（`DayKey`）と分で持つ（`startDay`・`startMinute`・`endDay`・`endMinute`。終日は最後の日を含む形）【事実: :117〜】。
- `setStartDay(day)` = `setStart(allDay ? day.startOfDay : date(day, minute: startMinute))`。`setStartTime(minute:)` = `setStart(date(startDay, minute: minute))`。どちらも `setStart` の「長さを保つ」をそのまま使う。
- `setEndDay(day)`・`setEndTime(minute:)` は、その部分だけを置く。**直さない**。だから「時刻を先に、日を後に」でも「日を先に、時刻を後に」でも同じ結果になる（今は 12/20 22:00〜23:00 を「翌 1:00」にする時、押す順で結果が違う【事実: コードの読み】。新しい形はこの弱さを無くす。§5.4 のテスト）。
- `setEnd(_:)` は名前を残し、直しを外す（`:313` の `endDay = last < startDay ? startDay : last` と `if end <= start` の＋1 時間を消す）。型の注（「終わりが始まりより後でなければ直す」）と、Web 版の `moveEnd` と違うことの注を直す。
- `init`・`setAllDay`・`draft()`・繰り返しの関数は替えない。開いた予定の終わりが始まり以前なら、今どおり `init` が直す。`draft()` の確かめ（`endBeforeStart`・`endDayBeforeStart`）が保存の守りのまま。
- `endIsBeforeStart` = `allDay ? endDay < startDay : end <= start`。終日で同じ日は線を付けない。

### 3.4 時刻の輪（`EventTimeWheel`。0n-5）

- SwiftUI の `DatePicker` には `minuteInterval` が無いので、`UIDatePicker` を `UIViewRepresentable` で包む: `.datePickerMode = .time`、`.preferredDatePickerStyle = .wheels`、`.minuteInterval = 5`、`.valueChanged` に target。
- `updateUIView`: `calendar`・`timeZone`・`locale`（環境の）・`isEnabled`（環境の）を置く。`needsSet(shown:model:)` が true（差が 60 秒以上）の時だけ `setDate(_:animated: false)`。
- **値を書くのは `.valueChanged` の時だけ**（コーディネータの 1 か所）。だから 9:07 の予定で輪を開いても 9:07 のまま。回すと 5 分の目に寄る（システムのふるまい）。
- 時刻つきの日付の暦と時刻を 1 つの `.graphical` に入れない（条件で入れた時に時刻の所が切れる不具合が報告されている【事実: Web の読み、FB13699023】）。

### 3.5 暦と週の始まり（0n-9。lint L-14）

- 暦: `DatePicker("", selection:, displayedComponents: [.date]).datePickerStyle(.graphical).labelsHidden().environment(\.calendar, pickerCalendar)`。終了の暦に `in:` の幅を付けない（純正と同じく、線の形に行けるように）。
- `pickerCalendar` は、シートの `init` で 1 回、`WeekStartChoice.pickerCalendar(form.calendar, weekStart: WeekStartChoice.current)` で作る。
- **lint L-14**（`tools/l10n/lint.py`）は、アプリのコードで `Persistence/WeekStartChoice.swift` の外に `firstWeekday` か `firstDayOfWeek` の字があると落とす【事実】。下調べの設計のメモは「L-14 は地域の話で当たらない」と書いたが誤り。だから `firstWeekday` を書く関数は `WeekStartChoice.swift` に置く。シートと新しいファイルには `firstWeekday` の字を書かない（`WeekStart.firstWeekday`（Kit の `DayKey.weekday` の 1/0）とも混ぜない: `Calendar.firstWeekday` は 1 = 日曜、2 = 月曜）。
- `CalendarRootScreen` は替えない（F-10）。週の始まりは今ある `weekStart.setting` を `WeekStartChoice.current` で読むだけ（新しい保存の名前は無い）。
- `.graphical` が `calendar.firstWeekday` に従うかは【未確認】（R6）。D0 の DP-1 で確かめ、従わなければ `UICalendarView`（iOS 16 から。暦に従う）を同じ形で包む（契約の版を上げる）。

### 3.6 線と保存（0n-4・0n-12）

- 線: 終了の日にちと時刻の 2 つのボタンに `.strikethrough(form.endIsBeforeStart)`。読み上げの値は今ある赤い字（時刻つき `event.error.endBeforeStart`、終日 `event.error.endDayBeforeStart`）。
- 線の間、言葉は出さない。「保存」は押せるまま（`.disabled(isBusy)` を替えない）。押すと今の `save()` → `draft()` の道で `dateError` が赤い字で出て、保存しない。**`save()` は 1 字も替えない**。
- 日付の Binding の setter は、今どおり `dateError = nil; repeatError = nil` をする。

### 3.7 終日と行の名前（0n-6）

- 行の名前は終日でも `event.start`「開始」・`event.end`「終了」。
- `event.startDay`「開始日」・`event.endDay`「終了日」は、終日の日にちのボタンの読み上げの名前として使い続ける（lint L-8 は使わないキーを落とす。L-3 は 1.1 の行「開始日」「終了日」がどれかのキーの「was」であることを見る【事実】）。
- 「終日」の `Toggle` は終了の行（と開いた編集の行）の下へ。

### 3.8 繰り返しの「終わり」の日付（0n-11。お尋ね 1 の答え）

- 「終わり」が「日付」の時、「日付」の行に `EventDatePill(.repeatEnd)`（読み上げの名前 `event.repeat.end.date`「日付」、識別 `event.date.repeat.end`）。押すとその行の下に同じ暦（同じ `pickerCalendar`）が開く。
- 始まりより前の日の確かめは 1.6 のまま保存の時（`event.error.repeatEndBeforeStart`。`RepeatSheetUITests` の 2 が読む）。線は付けない（純正で見ていないので、1.6 の形を残す。0n-11）。
- 「終わり」の行（メニュー）と「回数」の `Stepper`、「カスタム」の時に「終わり」の行が無いことは替えない（`RepeatSheetUITests` の 1・3 が読む）。

### 3.9 写真モード（0n-15）

- `--screenshot-date <値>` は、作る画面の `init` だけが読む（1.6 の `--screenshot-repeat` と同じ形）。値が無ければ何もしない（今の写真とテストは 1 枚も替わらない）。
- 見本の作る画面は終日なので、`timed`・`start-*`・`end-*`・`end-before` は `setAllDay(false)` で時刻つきにしてから最初の `openField` を置く。`end-before` は `setEndTime(minute: startMinute - 60)`（線の形）。`repeat-end` は繰り返しを「毎週」・終わりを「日付」にして `.repeatEnd` を開く。
- `Sheet` の場合（11）には足さない（F-4）。

### 3.10 見るだけ・保存中

- `fieldsDisabled`（見るだけか保存中）の間、ボタンは使えない（字は読める）。開いていた物は閉じる。1.6 の鍵（繰り返しの行だけを見るだけにする）は替えない。

### 3.11 読み上げ・字の大きさ・狭い幅

- ボタンの読み上げのラベルは「名前＋見える字」（例「開始 17:00」）。値は線の時だけ今の赤い字。開いている物は `.isSelected`。見えない幅の字は読み上げの木に入れない。
- 字の大きさ: `ViewThatFits` で 2 段に落ちる。ボタンは `fixedSize`。暦と輪はシステムが大きくする。
- 狭い幅（Duo の外の画面、Slide Over、Stage Manager、de・fr）: 2 段の行。Duo の写真は目で読む（§6.4）。
- Reduce Motion: 開け閉めの動きを付けない。

### 3.12 手元の試し（DP。D0 の中。手元だけ。CI を使わない）

手元ではアプリを組めない（XcodeGen が無い。C16 §8.1 の「ビルドの出どころ」）ので、1.6 の P0 と同じく `swiftc` の単独の試しのアプリを使い捨てのシミュレータ（iOS 27.2）で動かす。見込みを回す前に書き、結果は `docs/R1_6_1.md` に写す。

| # | 確かめる事 | 合格 | 落ちた時 |
| --- | --- | --- | --- |
| DP-1 | `.graphical` の日付の暦が `calendar.firstWeekday` 2 で月曜始まり、1 で日曜始まりになる | 2 つとも見た目でそうなる | `UICalendarView` を包む形に替え、契約の版を上げる（R6） |
| DP-2 | `UIDatePicker`（`.wheels`・`minuteInterval = 5`）に 9:07 を置くと、`.valueChanged` が来ず、`date` が 9:07 のまま | 9:07 のまま | `needsSet` と書く所を直し、§3.4 を直す |
| DP-3 | `Form` の行に条件で入れた `.graphical` の暦が、入れた時・6 週の月に替わった時に切れない・跳ねない | 切れない | 暦の行に決まった `minHeight`（R2） |
| DP-4 | ボタンの字の形（`Date.FormatStyle` の日付 `.abbreviated`・時刻 `.shortened`）が、今の compact の `DatePicker` の字と ja・en・de で同じ | 同じ | 形を選び直し、§3.1 の 4 を直す |
| DP-5 | 1 つの `Form` の行の 2 つの `Button`（`.borderless`）が、押した方だけ動く | 押した方だけ | 行の作りを替える（R3） |

---

## 4. データ互換

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3。1.6.1 は予定の画面の見た目と、形の部品の入れ方だけを替える。

| 規則 | 1.6.1 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前は無い |
| K-2 同じ id の線を付け替えない | 手書きのコードに触れない |
| K-3 1 つのページに 2 枚のキャンバスで書かない | キャンバスに触れない |
| K-4 マスの意味を変えない | 変えない |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。InkModel のファイルは 1 バイトも替えない |
| K-6 伸びる紙の一覧は固定部分 | 変えない（`ZoomPolicy` に触れない） |
| K-7 互換テストは古い版の本物のコードで | compat の相手をそのまま走らせる（131 が今と同じ。§5.6） |
| K-8 古い端末での見え方を新機能の文に | 新しい欄も保存の形も無いので、新機能の文に K-8 の句は入れない（1.4.1 と同じ。0n-22） |
| K-9 線の予算 | 変えない |
| K-10 名前の文字 | 新しいページ id・マス名・線の id は無い |
| K-11 週の始まりとページ | 変えない。週の始まりの設定を読むだけ（暦の見た目に使う）。ページ・線・書き出しに入れない |

- **保存の名前**: 新しい UserDefaults の鍵・CloudKit の欄・ファイルは **0**。`openField` は画面の状態だけ。週の始まりは今ある `weekStart.setting` を `WeekStartChoice.current` で読む。**データの移し替えは無い**。
- **EventKit に書く物**: 替えない。保存する値（`draft()` が作る `start`・`end`・終日の終わりの次の日の 0:00）の作り方は今のまま。`EventKitService` と `apply` の本体（`applyBody151`）に触れない。
- **ほかの版・ほかのアプリとの行き来**: 予定のデータの形が同じなので替わらない。替わるのは、5 分の輪を回した時に分が 5 分の目に寄ることだけ（回さなければ今の分のまま。§3.4）。
- **記録の部屋**: 新しい行は無い（記録の部屋の大きさも替えない）。
- **キー**: 新しい訳のキーは 0。識別 `event.date.*` は保存せず、訳さない。

---

## 5. テスト

### 5.1 凍結（1 字も直さない。落ちたらコードを直す。直せなければ止めて契約を先に直す）

- 今の凍結（C16 §5.1）: `tools/span/TESTS_1_2_3`〜`TESTS_1_5_1`（9 つ、132 行）、`FIXTURES_1_3`（37）・`FIXTURES_1_4_3`（9）、Compat10 `FROZEN.sha256`（11）、`DATA_1_1`（20）＝ **209 行・13 段**【事実: `docs/R1_6.md` の D0】。
- 1.6.1 で足す: **`tools/span/TESTS_1_6.sha256`**（10 行）。1.6 の新しいテストの 10 ファイル: `Tests/TegakiCalendarTests/` の `EventRepeatApplyTests`・`EventRepeatAskTests`・`EventRepeatClassifyTests`・`EventRepeatFormTests`・`EventRepeatLogTests`・`EventRepeatRuleTests`・`EventRepeatShotsTests`・`EventRepeatSplitTests`・`EventRepeatWiringTests`（`.swift`）と `Tests/TegakiCalendarUITests/RepeatSheetUITests.swift`【事実: `git diff --name-status 6e5cc15 da70603 -- Tests`】。blob は da70603 の物。段「1.6 tests frozen (1.6.1)」を「1.5.1 tests frozen (1.6)」の後に足す。
- → **219 行・14 段**（D0 から）。

### 5.2 凍結のテストが 1.6.1 の形を縛る所と、避け方

| # | 縛り | 避け方 |
| --- | --- | --- |
| 1 | `EventDragUITests.sheetShows`（`TESTS_1_5` :15 の凍結、:2522-2536、:581-582・:1095-1096・:1955 から呼ぶ）は、作る・直す画面で、**ラベル**に `%d:%02d`（例「17:00」）か「H時mm分」を含み、「から」を含まない物を 3 秒探す【事実】 | 時刻のボタンの読み上げのラベルに見える字を必ず入れる（「開始 17:00」）。時刻を値だけに移さない。変異 RD-5 が守りを示す |
| 2 | F-4: `ScreenshotMode.Sheet` は 11 の場合（C16 §5.2） | 新しい写真の状態は `--screenshot-date` で渡す。`Sheet` に足さない |
| 3 | F-10: `CalendarRootScreen` の `openCreate`・`handleSubmit` の字 | `CalendarRootScreen.swift` を 1 字も替えない。週の始まりはシートの中で `WeekStartChoice.current` から |
| 4 | `EventRepeatWiringTests`（1.6.1 で凍結）は、シートの `save()` の塊と 2 つの `.recurrenceScopeDialog` の行の字を読む | `save()` と 2 つの行を 1 字も替えない（Q2 の既定はこれで足りる） |
| 5 | `EventRepeatFormTests`（凍結）は `setStart(_:)`・`defaultEndDay`・`EventRepeatSection.scopeNote`・`rowNotes` を呼ぶ | 名前と意味を替えない |
| 6 | `RepeatSheetUITests`（凍結）は「繰り返し」「毎週」「終わり」「回数」「10 回」、`end-before` の赤い字、「カスタム」の時に `label == 終わり OR BEGINSWITH 終わり,` が 0 を読む | 「終わり」の行と言葉を替えない。「日付」のボタンのラベルは「日付 …」（「終わり」で始めない） |
| 7 | `EventFetchWiringTests`（凍結）は `.sheet(item: $editor, …) { request in editorSheet(request) }` を読む | `CalendarRootScreen` に触れない |
| 8 | `ScreenshotModeTests`（凍結、`TESTS_1_2_3`）は引数の読み方を見る | 1.6 の `--screenshot-repeat` と同じ形で足す（1.6 で通った形） |
| 9 | `EraserAndBelowDayUITests`・`EventShotsUITests`・`DuoLayoutUITests` は「保存」「キャンセル」を押す | 上のバーのボタンは替えない |
| 10 | lint L-14（§3.5） | `firstWeekday` は `WeekStartChoice.swift` だけ |

### 5.3 守り（凍結でないが、1.6.1 で替えない数と字）

- 訳のキーの数（L-2 577・L-6 5,022）と `tools/l10n/source/*.json` の中身。
- `EventEditorSheetTests`（`readOnlyFootnote` など）が今のまま通る。
- 1.6 の写真（J-4 の 74 枚・Duo の 15 枚）が宣言の所の外で 1 px も替わらない（§6.3・§6.4）。

### 5.4 新しい単体テスト・書き直す単体テスト（凍結でない）

`EventEditorFormTests`（どの `TESTS_*` にも無い【事実】。今 9 本）:
- `testSetEndCorrections`（:142-160）を `testSetEndKeepsAnEarlierEnd` に書き直す: 終わりは置いたまま、`endIsBeforeStart` が true（時刻つきの `<` と `==`、終日の `<`）。終日の同じ日は false。
- 足す: `testSetStartDayKeepsMinuteAndDuration`（時刻つき、終日 3 日 9〜11 日 → `draft` で 12 日 0:00 の終わり）、`testSetStartTimeKeepsDayAndDuration`（日をまたぐ: 22:00〜23:00 を 23:30 に → 翌 0:30）、`testEndDayAndTimeInEitherOrder`（12/20 22:00〜23:00 を「翌 1:00」に: 時刻→日でも日→時刻でも 12/21 1:00）、`testAllDayWithAStruckEnd`（終日オンで日で比べる、オフで `setAllDay` の＋1 時間）、`testStartMoveClearsAStruckEnd`、`testDraftRefusesAStruckEnd`（今の 2 つの誤りと字）。

新しいクラス（3）:
- `EventDateRowsTests`: `EventTimeWheel.minuteInterval == 5`。`needsSet` は 59 秒で false、60 秒で true。`WeekStartChoice.pickerCalendar` が `.monday` で `firstWeekday` 2、`.sunday` で 1（元の暦の時間帯と識別は替えない）。ボタンのラベルが見える字を含み「から」を含まない。2 つの行の同じ種類のボタンが同じ templates を持つ。
- `DateShotTests`: 引数の読み（7 つの値・無い時・知らない値は nil）と、それぞれが形に何をするか（画面なし）。
- `EventDateWiringTests`（コードの字を読む。`EventRepeatWiringTests` の形）: `dateSection` に compact の `DatePicker(…[.date, .hourAndMinute])` が無い。シートの `save()` と「保存」の `.disabled(isBusy)` が 5231309 の字と同じ（Q2 の既定）。`CalendarRootScreen.swift` に `openField` が無い。`EventTimeWheel` の値を書く所が `.valueChanged` のコーディネータの 1 か所だけ。シートと `EventDateRows.swift` に `firstWeekday` の字が無い。

- 速い道の組（`build.yml:518` の `CLASSES=` の正規表現）に `EventEditorFormTests`・`EventDateRowsTests`・`DateShotTests`・`EventDateWiringTests` の 4 つを名前で足す（109 → 113 クラス）。
- 単体のクラスは 140 → 143。テストの数は 1,554 → 1,575 前後【見込み。D1 で数える】。

### 5.5 UI テスト（`DateRowsUITests`。iPhone と iPad）

- 写真モードで `--screenshot-sheet create --screenshot-date timed`（と `end-before`・`repeat-end`）で起こす。**ボタンを押す・ラベルと値を読む・「保存」「キャンセル」を押すだけ**。輪を回さない、暦の日を選ばない（1.6 の決まり: V に新しい揺れる触り方を入れない。0n-16）。
- 1: 開始の日にちのボタン → 識別 `event.date.picker.startDay` がある。開始の時刻のボタン → 暦が無くなり輪がある（1 つだけ）。終了の日にち → 切り替わる。同じボタンをもう一度 → 何も開いていない。
- 2: タイトルを押しても開いた物が閉じない（純正どおり。RD-7 の守り）。
- 3: 終日オン → 時刻のボタンが無い、名前は「開始」「終了」、開いていた輪が閉じる。
- 4: `end-before` → 終了のボタンの値が赤い字の文。「保存」→ 赤い字が出て、シートが残る。「キャンセル」で閉じる。
- 5: `repeat-end` → 「日付」のボタンで暦が開き、日付の行の物が閉じる（0n-11）。
- iPhone: ジョブ「UI tests (iPhone)」の段（:1733）が `-only-testing:TegakiCalendarUITests` を全部走らせるので、自動で入る（今のやり直し 1 回の中）【事実】。
- iPad: 新しい段「Date rows UI on an iPad (1.6.1)」（fixed-rows-shots のジョブ、`steps.required.outputs.ipad13`、1.5 の段「Event drag UI on an iPad (1.5)」:5217 の形）。中身は `tools/ci/date-rows-ipad.sh` に置き、段は短く（§6.2 の大きさ）。

### 5.6 そのまま通す数（V の宣言の式。1.6 の V の run 50455455557 と Duo 50481632574 が元。`docs/R1_6.md` の「V の宣言（1.6）」）

| 数 | 1.6 の V | 1.6.1 で |
| --- | --- | --- |
| 単体（飛ばし・クラス） | 1,554（2・140） | 1,554 ＋ 新しい本数（2・143）【見込み 1,575】 |
| 速い道 | 1,147（109 クラス） | ＋ §5.4 の分（113 クラス） |
| 同期の繰り返し | 5,600 | 同じ |
| KitChecks（閾値） | 43,134（43,084） | 同じ |
| Kit のテスト | 369 | 同じ |
| 凍結 | 209（13 段） | **219（14 段）** |
| lint L-1・L-2・L-6・idiom | 168・577・5,022・98 ファイル | L-1 と idiom は新しいファイルで 1 ずつ増える見込み（169・99）【見込み。D0 の速い道で測る】。L-2・L-6 は同じ |
| lint L-4（複数形の組） | 19 | 同じ |
| build.yml の大きさ | 322,658 B | **330,000 B 以下**（§6.2） |
| UI tests (iPhone)（飛ばし） | 120（42） | 120 ＋ `DateRowsUITests` の本数（42）【見込み 125】 |
| iPhone の指で予定・iPad 13 の指で予定 | 12・12 | 同じ |
| パレット・EventShots | 6・4 | 同じ |
| compat | 131 | 同じ |
| Duo | 5 ＋ 写真 16 | 同じ（宣言の所を除き強い差 0） |
| J-4 | 77 | 77（宣言の所の外は強い差 0。§6.3） |
| 繰り返しの写真 | 12 | 12（日付のカードの宣言の所） |
| 新しい写真 | — | **26**（§6.5） |
| iPad の日付の行の UI | — | `DateRowsUITests` の本数【見込み 5】 |

### 5.7 変異（`r161-q-m1`。取り込まない。D1c）

1.6 と同じ手順（C16 §5.7）: 先に速い道の `r161-q-m1-<組>` で回して表を決め、最後に `r161-q-m1`（単体の全部のクラス＋compat）で 1 回。UI の変異は、変異の枝で iPhone の UI のジョブが走らないので、`DateRowsUITests` を手元か速い道の外で見る形を D0 で決める（§12.1）。

| # | 変異 | 落ちるべきテスト |
| --- | --- | --- |
| RD-1 | `setEnd`（か `setEndDay`・`setEndTime`）に今の直し（＋1 時間・開始の日）を戻す | `EventEditorFormTests.testEndDayAndTimeInEitherOrder`・`testSetEndKeepsAnEarlierEnd` |
| RD-2 | 線を外す（`.strikethrough(false)`・値を空に） | `DateRowsUITests` の 4（値の確かめ） |
| RD-3 | 2 つ開けるようにする（`openField` を 2 つに） | `DateRowsUITests` の 1 |
| RD-4 | `minuteInterval = 1` | `EventDateRowsTests`（5 分） |
| RD-5 | 時刻を読み上げの値だけに移す（ラベルを名前だけに） | 凍結の `EventDragUITests`（`sheetShows`）・`EventDateRowsTests`（ラベル） |
| RD-6 | 週の始まりを無視する（`pickerCalendar` が base のまま） | `EventDateRowsTests`（`firstWeekday`） |
| RD-7 | タイトルに触れたら閉じる | `DateRowsUITests` の 2 |
| RD-8 | 繰り返しの「終わり」の日付が別の状態を持つ（1 つだけでない） | `DateRowsUITests` の 5 |
| RD-9 | `save()` に線の時の早い戻り（赤い字を出さない）を足す | `EventDateWiringTests`（`save()` の字）・`DateRowsUITests` の 4 |

- 落ちたテストが表と**ちょうど同じ**なら ○。多くても少なくても、止めて読む（リードが決める）。

---

## 6. CI

### 6.1 配線（D0。形は C16 §6.1 と同じ）

**枝の表**（D0 で C が build.yml・duo.yml の `if:` を枝の名前ごとに全部評価し、`docs/R1_6_1.md` に書く）:

| 枝 | build.yml | 備考 |
| --- | --- | --- |
| `r161` | 8 ジョブ全部（通しの run） | D0・D1・V |
| `r161-quick`・`r161-q-<名>`・`r161-w-<名>` | Build and test だけ（速い道） | 作り・D0 の試し `r161-w-d0` |
| `r161-q-m1` | Build and test（単体の全部のクラス）＋ compat | 変異（D1c） |
| `r161-q-m1-<組の字>` | Build and test だけ（速い道） | 変異の表を決める前の回し |
| `r161-alt-<名>` | 8 ジョブ全部（**通しの run と数える**） | 既定で使わない |
| `r161-duo<n>` | 起きない（`branches-ignore`）。duo.yml だけ | Duo は dispatch を使う（§6.4） |
| `r16`・`r16-*` | `r161-` の項に当たらない（`'r161-…'` は `'r16-…'` に当たらない。`github.ref_name == 'r16'` もちょうどの名前）【事実】 | — |

**配線（c2）**（行番号は 5231309 の物。字で探せる）:

| 場所 | 足す・替える字 |
| --- | --- |
| 頭の注（`build.yml:3-4`） | 枝の名前の行を 1.6.1 の物に |
| `branches-ignore`（`'r16-duo*'` の後） | `# N217` と `- 'r161-duo*'` |
| QUICK | `\|\| github.ref_name == 'r161-quick' \|\| startsWith(github.ref_name, 'r161-q-') \|\| startsWith(github.ref_name, 'r161-w-')` |
| MUTATIONS | `\|\| github.ref_name == 'r161-q-m1'` |
| :514 の echo | 変異の節の指しに `, docs/R1_6_1_CONTRACT.md §5.7` |
| 速い道の組（:518 の `CLASSES=`） | §5.4 の 4 クラス |
| 6 つのジョブの `if:`（ui-tests :1478・l10n-shots・blank-paper :2887・span-shots-app :3340・span-shots-my :4137・fixed-rows-shots :4746 の各ジョブ） | QUICK と同じ 3 つの項を `!( … )` の中に |
| compat の `if:` | `\|\| github.ref_name == 'r161-quick' \|\| (startsWith(github.ref_name, 'r161-q-') && github.ref_name != 'r161-q-m1') \|\| startsWith(github.ref_name, 'r161-w-')` |
| 言葉の写真（:4011-4013 の段の名前と `if`） | `\|\| github.ref_name == 'r161'`、名前の並びに `r161` |
| 段「Repeat sheet shots (1.6)」（:2751）と「Upload the repeat sheet shots (1.6)」（:2820）の `if` | `github.ref_name == 'r16' \|\| github.ref_name == 'r161'`（足さないと、宣言の 12 枚が撮られず比べられない） |
| 段「Zip the simulator app (1.6)」（:738）と「Upload simulator app (1.6)」（:754） | `if` を `r161` に、段の名前・zip の名前・成果物の名前を 1.6.1 に（`tegaki-sim-app-1.6.1`）。`r161` の build.yml だけを替えるので、`r16` の物は替わらない |
| 凍結の段（「1.5.1 tests frozen (1.6)」:342 の後） | 「1.6 tests frozen (1.6.1)」（`shasum -a 256 -c tools/span/TESTS_1_6.sha256`） |
| `duo.yml`（:55-57 の `'r16-duo*'` の後） | 1.6.1 の注と `- 'r161-duo*'` |
| `ja-baseline.yml:139` | `FILE=tools/l10n/ja-baseline-ref-1.6.1.txt`（中身は da70603 の全 sha）。前のファイルは記録として残す |
| `project.yml:23` | `MARKETING_VERSION: "1.6.1"`（`CURRENT_PROJECT_VERSION` :24 は替えない） |

**D1 で足す段**:
- 「Date rows shots (1.6.1)」と「Upload the date rows shots (1.6.1)」（l10n-shots のジョブ、「Repeat sheet shots (1.6)」の後、`if: … github.ref_name == 'r161'`）。中身は `tools/ci/date-shots.sh`（1.6 の繰り返しの写真の段の形: 手書きの見本の確かめ `ink_retake.sh`、`sim-quiet.sh`、ライト、時刻 9:41）。
- 「Date rows UI on an iPad (1.6.1)」（fixed-rows-shots のジョブ。§5.5）。中身は `tools/ci/date-rows-ipad.sh`。
- l10n-shots のジョブの上限（:2238 の 215 分）は、D1 の通しの run で段の時間を測ってから、要るだけ上げる（20 分まで。注を N に書く）。

- 注は `docs/ci/BUILD_YML_NOTES.md` の **N217** から（今の最後は N216【事実】）。
- **commit の順（`r161`）**: S0 の契約（`[skip ci]`。この commit）→ c2〜c4（配線・凍結の表と段・版の番号と `ja-baseline-ref-1.6.1.txt`）を 1 つの commit にして `r161-w-d0` の速い道で見た後、`r161` へ一度に push（＝ D0 の通しの run）。

### 6.2 順番の決まり（そのまま守る）

- **通しの run を 2 つ同時に走らせない**。`rerun --failed` の間も通しの run と数え、その間に変異・Duo・ほかの通しの run・`r161-alt-*` を起こさない。1.6 の審査が戻されて `r16` の run が要る時も、1.6 の run が先。main への 1.6 のまとめの run（1.6 の D5）が走っている間も、`r161` の通しの run・変異・Duo を起こさない。
- **macOS のジョブは同時に 5 まで**。速い道（1 ジョブ）は、走っている macOS のジョブ＋1 が 5 以下の時だけ。
- **push・dispatch の前に毎回** `gh run list` で in_progress・queued・waiting を見る。
- build.yml は `concurrency` が ref ごとで `cancel-in-progress: true`: 通しの run の途中に `r161` へ push しない。記録の commit は `[skip ci]` を付けても、通しの run の間は push しない（終わってから）。
- **大きさ**: build.yml は **330,000 B 以下**（契約の数。今 322,658 B、残り約 7.3 KB【事実】）。1 版の配線は約 1 KB。1.6 の繰り返しの写真の段は約 4.6 KB あり、同じ形で写すと上を越えるので、新しい段の中身は `tools/ci/*.sh` に置く。push の前に `wc -c` で測る。GitHub は 500 KB を超えるワークフローを走らせない（段「Workflow file sizes」は 470,000 B で警告、490,000 B で error）。
- **skip の印**: CI を走らせるつもりの push の頭の commit の説明のどこにも `[skip ci]` などの印を書かない（引用でも run が起きない）。docs だけの commit にだけ使う（件名の頭に `[skip ci] docs:`）。
- **c2 より前の push**: 配線（c2）が入る前に `r161*` の名前で push すると、どれも QUICK に当たらず 8 ジョブの通しの run が起きる。だから c2 より前に `r161*` で push する物は、頭の commit の説明に `[skip ci]` を付ける。`r161` を初めて作る push は、この契約の commit（`[skip ci]`）を頭にする。
- 新しい枝の名前（`r161` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚。**基準は 1.6 の V の run 50455455557 の J-4 の写し**（S0' で控えた物）。比べ方は今の決まり（`shift_pair --max-strong 0`、iPad は y 20–47 を除く）。V の run の `env.txt` が 1.6 の V と違う時は、V の run と同じ UTC の日に `ja-baseline.yml` を `r161` で dispatch して da70603 の写真を撮り直し、それと比べる（C16 §6.3 と同じ）。
- **宣言の所**:
  - `ipad13-portrait-sheet-info.png` の版の字（「1.6 (1)」→「1.6.1 (1)」）。
  - `ipad13-portrait-sheet-create.png`・`ipad13-portrait-sheet-edit.png` の、日付の節の上の端から下の全部（終日の行が下へ動き、ボタンの形が替わり、節の高さが替わると下の節が動く）。y の値は D1 の通しの run の J-4 で測り、V の宣言に数で書く。
- ほかの 74 枚は 1 px も替わらない見込み（シートが写らない）。
- XCUI の添付（`EventDragUITests` の「— the create sheet」:580・:1094、「— the sheet of 開く」:704）は見た目が替わるが、比べる物でない【推定】。
- **B3 の 2 枚**（`EraserAndBelowDayUITests`・`EraserAndBelowDaySpanRerunUITests` の「B3 preselected above 2400 — after 予定にする」）と、その手書きの参照の行 `tools/shots/ink_ref_xcui.tsv` の **:73・:85**（da70603 の行。C16 の :64・:76 は 409567d の時の行）: 0〜36 行のマスに終日・開始・終了が入るので、行の順の替わりでこの行が替わる【推定】。D1 で測り直し、わけの行を添えて替える（1.6 と同じ）。宣言の所に入れる。

### 6.4 Duo

- D1c と V で、`r161` の commit に duo.yml を `workflow_dispatch`（job=shots。新しい枝の push は使わない）。DuoLayoutUITests 5（4＋飛ばし 1）、写真 16。1.6 の Duo（50481632574）と強い差 0（決め 8 のガラスの縁を除く）。
- **宣言の所**: `outer-portrait-month-sheet-create.png` の日付の節の上の端から下（狭いので 2 段の行になることがある）。目で読む（§3.11）。
- **V ○ はこの Duo を含む**（C16 §6.4 と同じ）。

### 6.5 写真（新しい物・宣言の所の物）

- **新しい写真 26 枚**（0n-17）: ja・en・de × iPad 13・iPhone × 4 つの状態（`timed` 閉じた形、`start-day` 暦が開いた形、`start-time` 輪が開いた形、`end-before` 線の形）＝ 24 枚と、ja × 2 台 × `repeat-end`（「終わり」の日付の暦）＝ 2 枚。名前 `<lang>/<台>-portrait-sheet-date-<状態>.png`。D1 で初めの基準を作り、リードが 1 回目で読む（en は日曜始まり、ja・de は月曜始まりの暦であること。写真モードの `--screenshot-week-start auto` で地域どおり）。
- **ライトだけ**（0n-28。1.6 の写真の段もライトだけで撮っている。ダークの写真を撮る契約は無い）。
- **繰り返しの写真 12 枚**（1.6 の段）: 日付のカードが替わるので宣言の所（日付の節の上の端から下）。`edit-custom` の「終わり」の行が無いのは替わらない。
- **店の写真**: 撮り直さない。`store-shots.yml` に `--screenshot-sheet` は無く、店の写真に予定の画面は写らない【事実】。

### 6.6 確認ページの材料と承認の commit の守り

- TestFlight 1.6.1: タグ `r161-v-<確かめた commit>` から testflight.yml を dispatch。**ビルド 39 以上**（38 以下は道具が拒む。0n-20）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら V をやり直し（宣言から）、新しいタグと新しいビルド**。
- 確認ページ（Artifact、公開しない）: `confirm161/build_page161.py`（`BUILD_MIN = 39`、`ROWS = 10`）。中身: §0 の要約、§9 の準備・表・終わったら、新機能の文（16 か国）、SUPPORT の差、審査メモ、新しい写真 26 枚と、1.6 と 1.6.1 の作る画面の並べ（J-4 の `ipad13-portrait-sheet-create.png`）。お尋ねは無い（2 つとも答え済み）。
- **承認の commit の守り**（C16 §6.5 と同じ 3 つ）:
  1. タグ `r161-v-<確かめた commit>` の子孫。
  2. その木の契約が §9 の表（見出しは 1.6 と同じ 5 列 `TABLE_HEAD`、行 1〜10。道具の `TABLE_ROWS = 10`）と契約の版（頭の版の行と §13 の最後の行が同じ）を持ち、V の木の契約より版が古くなく、版が同じなら §9 が V の木と 1 字も違わず、版の日が今日より後でない（道具の `contract_vs_v_problems`）。
  3. 確かめた commit との差が docs だけ（`git diff r161-v-<commit> <承認の commit> -- Sources TegakiKit Tests tools .github project.yml` が空）。
- 1.6 の承認（b3e3244）と、V より前の commit は拒む。表の見出し・列の数・行の数は、契約・`base161`・`confirm161`・道具の試験で同じ commit で一度に決める。

### 6.7 控え（S0'）

- 1.6 の V の run 50455455557（attempt 2 の終わり 2026-12-19 19:55 JST）と Duo 50481632574（12/19 20:26 JST ごろ）の成果物は、保ち 7 日なので **12/26 の夕方ごろ**に API から消える【推定】。**12/25 まで**に、J-4・繰り返しの写真・XCUI（B3 の 2 枚を含む）・Duo の zip を手元の控えの場所の日付のフォルダへ取る（1.6 の V の読みで取った控えがあれば、無い物だけ）。全部の zip で `unzip -t` と `shasum -a 256 -c` が OK。

---

## 7. 文字・訳・App Store

### 7.1 アプリの文（新しいキー 0。0n-13）

- 行の名前は `event.start`・`event.end`、終日の日にちのボタンの読み上げは `event.startDay`・`event.endDay`、線の読み上げは `event.error.endBeforeStart`・`event.error.endDayBeforeStart`、繰り返しの日付は `event.repeat.end.date`。どれも今あるキー。
- これらのキーの `where`（`tools/l10n/source/app-S.json`）は今の書き場所なので、`L.text(...)` を呼ぶ所は `EventEditorSheet.swift`（と `EventRepeatSection.swift`）に置き、新しい `EventDateRows.swift` には字を引数で渡す（`app-S.json` を替えない）。
- lint: L-1（日本語の字をコードに書かない）、L-3、L-8（全部のキーが使われる）、L-13・L-14（§3.5）。キーの足し引き 0。

### 7.2 新機能の文（要本人承認。16 ロケール）

- `docs/store/<ロケール>/whatsnew.txt` の 16。ja が元（A）、訳（X）、元を見ない逆翻訳と判定（R、`docs/i18n/REVIEW.md` の新しい節）。点は 2〜3 つ【見込み】: (1) 日にちと時刻を押すと、その行のすぐ下に暦と時刻の輪が開き、続けて変えられる（純正の「カレンダー」と同じ形）、(2) 終わりが始まりより前なら取り消し線で知らせる、(3) 暦の週の始まりがアプリの設定に合う。K-8 の句は入れない（0n-22）。
- Apple の名前（「アップル」など）を店の文に書くかは、今の店の文の決まりで見る（名前・サブタイトル・キーワードには書かない。新機能の文は「純正の『カレンダー』」と書く形を既定に。D2 で lint と REVIEW で見る）【未確認】。
- Emoji=Yes の字 0（Connect が拒む）。

### 7.3 審査メモ（要本人承認。`docs/store/review-note.txt`）

- 英語が主で日本語の要約、**4,000 B 以下**（今 3,899 B【事実: `wc -c`】）。3〜5 行目の「What is new in 1.6」を「What is new in 1.6.1」に替え（日付の行が下に開く・5 分の輪・線・週の始まり。データと同期は替わらない）、27 行目の日本語の要約を直す。1.6 の繰り返しの説明は短くして残す（審査の人が繰り返しの予定を開いた時のため）。

### 7.4 SUPPORT（`docs/SUPPORT.md`・`docs/SUPPORT.en.md`）

- 新しい `###` の節を 1 つ（「予定の日にちと時刻を変えるには？」と英語の対）: 押すと下に開く・1 つだけ・同じボタンで閉じる・5 分ずつ（ほかのアプリの 9:07 は回さなければ残る）・線と保存の赤い字・終日の行の名前と並び・週の始まり・繰り返しの「終わり」の日付も同じ。
- 「予定を繰り返すには？」（:123〜）の、日付の選び方に触れる字があれば合わせる（今の字は「日付」の行の押し方を書いていない【事実】）。
- 「最終更新」（7 行目）は公開の日に（D5）。
- Web へは公開の日に（`release161 web`）。承認は確認ページの 1 回。

### 7.5 規約・プライバシーポリシー

- 替えない（集める物・使い方が替わらない）。

### 7.6 App Store の写真・説明

- 写真は撮り直さない（§6.5）。説明・キーワード・名前・サブタイトル・宣伝の文は替えない。

---

## 8. 段取り・出し方

### 8.1 段

| 段 | 中身 | 関門 |
| --- | --- | --- |
| S0 | この契約（第 1 版）・`docs/R1_6_1.md`・`docs/M7_PLAN.md` 第 11 版（この commit。push しない） | — |
| S0' | 1.6 の V と Duo の成果物の控え（§6.7） | `unzip -t`・`shasum -c` が全部 OK。**12/25 まで** |
| DP | 手元の試し DP-1〜DP-5（§3.12） | 5 つとも合格か、落ちた物の手当てを契約に入れた（版を上げる） |
| D0 | c2〜c4（§6.1）。`r161-w-d0`（速い道）→ `r161` の push ＝ **D0 の通しの run** | 下の D0 の関門 |
| D1 | 作り。役の枝 → `r161-w-all`（`--no-ff`）→ 速い道が全部緑 → `r161` へ 1 回だけ push ＝ D1 の通しの run。写真の段と iPad の UI の段もここで足す | 通しの run が緑（揺れの決まりで）。凍結 219、新しいテストが §5.4・§5.5 のとおり。J-4 の create・edit と繰り返しの写真 12 の y、B3 の参照を測った。新しい写真 26 をリードが読んだ |
| D1c | 変異（§5.7）と Duo（dispatch）。同じ時に、リードが **D1 の後の手元の通し**（下） | 変異が表とちょうど同じ。Duo の強い差 0（宣言の所を除く）。手元の通しが全部 ○ |
| D2 | 文（§7）。訳・逆翻訳・SUPPORT・審査メモ・新機能の文 | 審査メモ ≤ 4,000 B、店の文に Emoji=Yes の字 0、16 か国、REVIEW の × 0 |
| V | **宣言（§5.6 の数と §6.3〜§6.5 の宣言の所）を run の前に `docs/R1_6_1.md` へ commit** → 通しの run → 緑の後に同じ commit で Duo（dispatch）→ タグ `r161-v-<commit>` | 宣言どおり。Duo も強い差 0 |
| D3 | TestFlight（ビルド 39 以上）、EU の記録、§9 の字の通し（V の zip を手元のシミュレータで）、確認ページ、承認の commit、本人の確かめ表（§9） | 表が全部 ○ |
| T0・T0' | 道具の写し（§8.4）。**1.6 の D5 の後**（1.6 の道具は 1.6 の D5 まで 1 バイトも替えない） | `test/run_all161.sh` が緑。偽の Connect の試験で 1.6 の版・appInfo・提出と、ビルド 38 以下に書き込まない。Web のファイルが 2 つ（SUPPORT）だけ |
| D4 | 1.6 が READY_FOR_SALE・main にまとまった後、main を `r161` へ merge → 審査へ提出（§8.4 の 4a〜4d） | D4 の関門 1〜9 |
| D5 | 公開と後片付け（§8.4 の 5） | 日本の店で配信中・公開日の記録・Web の文・repo の SUPPORT の「最終更新」 |

**D0 の関門**（全部そろって D1 へ）:
1. 全部のジョブが緑で、数が §5.6 の 1.6 の V と同じ（凍結は 219・14 段、lint L-1・idiom は D0 の木では 1.6 と同じ。版の字だけが違う）。
2. J-4: 強い差は `ipad13-portrait-sheet-info.png` の版の字だけ。
3. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が da70603 と同じ（`git diff da70603 -- Sources TegakiKit/Sources Tests` が空）。
4. `env.txt` の Xcode・ランタイムを書く。iOS 27.3 のランタイムがあれば記録する（R15）。
5. 速い道（`r161-quick`・`r161-q-*`・`r161-w-*`）で速い道の組だけが走る（1 回）。
6. 枝の表（§6.1）を `docs/R1_6_1.md` に書いた。
7. build.yml ≤ 330,000 B（`wc -c`）。
8. D0 の読み物: `project.yml` が `Sources` をフォルダで拾う（新しいファイルの足しで一覧を直さない）【未確認】。テストと道具に `WeekStartChoice.swift` の字を読む物が無い（grep。今は無い【事実】）。
9. DP-1〜DP-5 の結果が記録にある。

**揺れの読み方**（C16 §8.1 と同じ）: 落ちた段は attempt の終わりに `gh run rerun --failed`。実行機が付かない取り消し（(J)）は数えずに回し直して記録。数える回し直しは 2 回まで、attempt は 5 まで。同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す。V の宣言は run の前に commit し、結果を見てから緩めない。V の宣言の後の同じコードの通しの run は 2 回まで。

**D1 の後の手元の通し**（D1 の通しの run の zip を手元のシミュレータ（iPad 13 と iPhone、iOS 27.2）に `--no-icloud` で入れる。C16 §8.1 の形）:
1. 「カレンダー」のアプリ（か試しのアプリ）で 9:07〜10:07 の予定を作り、てがきで開いて輪を開いて閉じる → 「保存」→ 9:07 のまま（§3.1 の 24）。
2. 週の始まりを日曜にして暦が日曜始まり、月曜に戻して月曜始まり。
3. 字の大きさを最大・iPhone の横・iPad の Slide Over で、2 段の行になり、開いた所が見える。
4. 読み上げ（Accessibility Inspector）で「開始 17:00」、線の時の値、`.isSelected`。
5. 繰り返しの予定（毎週）の 2 回目の開始の日を替えて保存 → 1.6 と同じ「この回だけ／以降すべて」。
- どれかが × なら V に進まず、止めて読む（コードを替えるなら契約の版を上げ、D1 の形で直す）。

### 8.2 commit と push

- docs だけの commit は件名の頭に `[skip ci] docs:`、件名は ASCII の英語、最後に `Co-Authored-By` の行。
- 作る役の枝は `r161-w-<名前>`（速い道）。作る役は push しない。リードがまとめの枝へ取り込んでから上げる。
- force push・履歴の書き替え・枝やタグの削除はしない。`r16` とほかの版の枝には触れない。
- 作業の木は手元の作業の場所（scratchpad の外）。消えたら `git worktree repair`。

### 8.3 役

| 役 | 仕事 |
| --- | --- |
| C | CI・版・J-4 の基準・配線・凍結の表・写真の段・iPad の UI の段・B3 の参照の測り直し |
| Y | 新しい行の部品・シート・繰り返しの行・週の始まりの関数 |
| F | 形の部品・その単体テスト |
| S | 写真モードの引数・`DateShotTests` |
| U | `DateRowsUITests` |
| A・X・R・W | 新機能の文・審査メモ／訳／逆翻訳／SUPPORT |
| リード | 順番・確かめ・記録・手元の試しと通し・確認ページ・Connect・本人への知らせ・W1 の 1 行ずつの見直し |

- 枝の順: F が先（形の部品）。Y・S は F の commit の上。U は Y・S の上。まとめの枝で速い道が全部緑になってから `r161` へ。

### 8.4 出し方の順と道具

**道具の写し（T0。今はしない。1.6 の D5 の後）**: `asc16` → `asc161`（`base161`・`ver161`・`enter161`・`submit161`・`release161`・`whatsnew161`・`read_build161`・`web161_support`・`asc`・`jwt`・`age161.json`・`emoji-data-16.0.txt`・`test/`。写真の入れ替えは無いので `photos161` は作らない）。`confirm16` → `confirm161`、`d4watch16` → `d4watch161`、`d3-16`・`d3env16.sh` → `d3-161`・`d3env161.sh` も同じ形で作る。**1.6 の道具と 1.6 の審査の見張り（`d4watch16`）は、1.6 の D5 を記録するまで 1 字も替えない・名前も替えない**。

**結び直し**（`base161.py`。1.6 の D5 の後に決まる値は T0 で読んで入れる）:

| 名前 | 1.6.1 |
| --- | --- |
| `VS, PREV` | `'1.6.1', '1.6'` |
| `MIN_BUILD`・`PREV_BUILD` | 39・38 |
| 拒む古いビルド | 38 以下（38 の id は T0' の GET で読む）。番号と id の両方で |
| 書かない前の版の id（足す） | 1.6 の版 b7f50bf3-8aa8-44ab-9635-ee8ef0c6dd59、appInfo 1ce674bf-8308-4064-bb1a-80c55ea0af45、提出 5b23abed-84b5-43b3-91c5-be4d86fbd1f9【事実: `docs/R1_6.md` の D4】。1.5.1 以前の id も残す |
| `R16`・`R16_R` | 1.6 の D5 の後の main と、その 2 つ目の親（T0 で読む） |
| `WEB_LIVE16` | 1.6 の D5 の後の Web main（T0 で読む） |
| `APPROVED16`（拒む承認の commit） | b3e3244 |
| `V16_COMMIT`（`OLD_COMMITS` に足す） | da70603 |
| `IOS_BRANCH`・`V_TAG_PREFIX`・`CONTRACT` | `'r161'`・`'r161-v-'`・`'docs/R1_6_1_CONTRACT.md'` |
| `OWNER_ENTER`・`OWNER_SUBMIT`・`OWNER_RELEASE` | 「この内容で入れてよい」・「1.6.1 を審査に提出して良い」・「1.6.1 を公開して良い」 |
| `TABLE_HEAD` | 1.6 と同じ `'\| # \| 端末 \| すること（1 文目は始まりの形） \| こうなれば合格 \| 長くて \|'`（5 列） |
| `TABLE_ROWS`・`ROWS`・試験の数 | 10（契約と同じ commit で決める） |
| `contract_vs_v_problems` | 写す（§6.6 の守り 2） |
| `WEB_FILES`（release161） | SUPPORT の 2 つ（`app/support.html`・`app/en/support.html`） |
| `WEB_TREE` | `web161`（新しい独立 clone） |
| `AGE` | `age161.json`（今の鍵のまま） |

**whatsnew161 の結び直し**: `POINTS` は §7.2 の点の数、`APP_TERMS` は新機能の文が使うアプリの字（`event.start`・`event.end`・`event.allDay` など。D2 で決める）、`NOTE_OLDS` に "What is new in 1.6" を足す。

**順**:
1. T0・T0'（上）。1.6 の D5 の後。
2. D3: testflight.yml（タグ `r161-v-…`）→ `read_build161`（VALID）→ EU の記録 → §9 の字の通し → 承認の commit → `confirm161/build_page161.py` → 本人の表と言葉。
3. D4:
   - 4o 1.6 が READY_FOR_SALE で main にまとまったことを確かめ、main を `r161` へ `--no-ff` で merge（§1.1）。`git diff <確かめた commit> HEAD -- Sources TegakiKit Tests tools .github project.yml` が空を確かめる。
   - 4a `ver161 ready`（作れるかだけを読む）
   - 4b `ver161 create --build N`（「1.6.1 を審査に提出して良い」が要る）
   - 4c `enter161 plan → apply → verify`（「この内容で入れてよい」と承認の commit が要る）
   - 4d `submit161 check → submit`（「1.6.1 を審査に提出して良い」）→ 見張り `d4watch161`（15 分ごと、GET だけ）
4. D5: iOS の読み場所で `git fetch` → `release161 check` → `release161 web`（Web の SUPPORT 2 つ）→ `release161 release`（「1.6.1 を公開して良い」）→ repo の SUPPORT の「最終更新」を公開日に → `r161` を main へ `--no-ff`（「まとめて良い」）→ main の CI → 日本の店 → 本人の手元の 2 つのフォルダを `pull --ff-only` → 記録。

**D4 の関門**:
1. V ○（タグ `r161-v-…`）と Duo ○。
2. ビルドが VALID で 39 以上、タグの commit から作った物。
3. T0' の偽の試験が緑。
4. 本人の表が全部 ○（§9）。
5. 「この内容で入れてよい」と「1.6.1 を審査に提出して良い」を字のままいただいた。
6. **1.6 が READY_FOR_SALE**、main に `r16` がまとまり、`r161` がその main を取り込んだ。確かめた commit とのコードの差が空。
7. EU の製造物責任の記録（D3 で書いた物）。
8. 年齢区分の鍵の外の問いが無い（あれば本人の答え）。
9. 審査メモ ≤ 4,000 B、店の文に拒まれる字 0、16 か国そろう。

**本人の言葉の受け方**: 本人の言葉は、そのまま・時刻つきで `docs/R1_6_1.md` に写す。時刻は書く前に時計を読む。言葉はチャットの本人の発言からだけ取る。公開は、本人の確かめと言葉の後だけ。**本人が自分の端末で確かめていない版は出さない**。審査で戻されてアプリを直したときは、前にもらった公開の言葉は使わない。

### 8.5 落ちた時・既定と違う形を選んだ時

| 起きたこと | すること |
| --- | --- |
| DP で落ちた | §3.12 の手当てを契約に入れ、版を上げてから D1 |
| 凍結が落ちた | コードを直す。直せなければ止めて契約を直す |
| 1.6 が審査で戻された | 1.6 の直しを先にする（1.6 の契約の決まり）。1.6 のコードが替わったら、`r161` に新しい `r16` を merge で入れ、基準（J-4 の写し・`TESTS_1_6` の blob・§5.6 の数）を 1.6 の新しい確かめた commit とその run に替え、D0 の関門からやり直す。V の後なら V をやり直し、新しいビルドで確かめ表を全部やり直していただく。日程を本人に知らせる |
| V の後に main が 1.6 のまとめだけで動いた（コードの差が空。普通の道） | 止めない。main を `r161` へ `--no-ff` で入れ、docs のぶつかりはリードが解いて記録する |
| V の後に main のコードが da70603 から替わった | 提出しない。基準を替え、D0 の関門からやり直す |
| D3 で不具合 | コードを直し、V を宣言からやり直し、新しいビルド。確かめ表は全部やり直す（10 行） |
| §9 の字の通しで表の字と画面が違った | §9 を直し、版を上げる（コードを替えなければ V はそのまま） |
| お尋ね 1 を「今のまま」に替えたい | `EventRepeatSection` の変更を外す（Y の 1 commit）。§3.8・RD-8・`DateRowsUITests` の 5・写真 2 枚を外し、版を上げる。確かめ表の行 4・10 をやり直す |
| お尋ね 2 を「保存を押せなくする」に替えたい | 「保存」に `.disabled(isBusy \|\| form.endIsBeforeStart)` を足す（`EventDateWiringTests` と RD-9 を替える）。版を上げ、確かめ表の行 2・7 をやり直す |
| 審査で断られた | 字のまま記録に写し、リードが決める。コードを替えたら V から |
| 公開の後に重い不具合 | 前の版に戻せない。直した版をできるだけ早く（1.6.2） |

### 8.6 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| D0（配線・`TESTS_1_6`・J-4 の基準・DP） | 0.05〜0.1 | 1.6 の D0 の実績 |
| 作り（新しいファイル・シート・形・繰り返しの行・写真モード・輪の包み） | 0.2〜0.3 | 変える行は数百行 |
| 単体テスト（§5.4） | 0.1〜0.15 | — |
| UI テスト（§5.5）と凍結のテストが通ること | 0.1〜0.15 | — |
| 変異・Duo・写真（§6） | 0.1〜0.15 | 1.6 の実績 |
| 文（新機能の文 16・審査メモ・SUPPORT）・確認ページ・確かめ表 | 0.15〜0.2 | 1.4.4・1.6 の実績 |
| **合計** | **0.7〜1.05** | 1 里程 ≈ 1.5 週（`M7_PLAN.md:5`）。作業は 1〜1.5 週、その後に審査。日程は CI と本人の確かめと 1.6 の審査が律速 |

---

## 9. 本人の確かめ表（TestFlight 1.6.1）

**対象の版: 1.6.1（TestFlight のビルド 39 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。下の準備と「終わったら」の字は、確認ページにも同じ字で書きます。（この段落は確認ページに出しません。）

**上から順に**試して、行ごとに ○・×・? を付けてください。行 1〜5 は iPad（iPad Pro 13）、行 6〜10 は iPhone（iPhone 18 Pro Max）です。どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません。× のときは画面の写真を送ってください。

**準備**:

- iPad と iPhone に、TestFlight で 1.6.1 を入れてください。2 台とも、てがきカレンダーの 設定 › 情報 の「バージョン」に「1.6.1 (番号)」と出る事を見てください。
- 1.6 の時の試しのカレンダー「**てがきテスト**」を使います。無ければ、1.6 の時と同じ形で iPhone の「カレンダー」のアプリで作ってください（確認ページに押し方を書きます）。
- **2 台とも**、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を「**てがきテスト**」にしてください（今の名を覚えておいてください。終わったら元に戻します）。
- 試しの日は **2027 年**です。
- てがきカレンダーの 設定 › 週の始まり は、今のまま（変えずに）で構いません。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | iPad | てがきカレンダーを開いている（どのページでもよい）。上の「＋予定」を押し、「タイトル」に「ひにち1」と入れる。「終日」がオンならオフにする。「開始」の行の日にちのボタンを押す。暦の「›」で 2027 年 3 月にし、8 日を押す。続けて「開始」の行の時刻のボタンを押し、輪を回して 10:00 にする。「開始」の時刻のボタンをもう一度押す。「保存」を押す。月のページで 2027 年 3 月を開く（上の「月」と「›」で） | 日にちのボタンを押すと、その行のすぐ下に月の暦が開き、「終了」の行は下に押し下げられて見えている。暦のいちばん左の列は、月のページと同じ曜日（設定が自動か月曜なら「月」）。8 日を押しても暦は開いたままで、「終了」の日にちも 3 月 8 日に替わる。時刻のボタンを押すと、暦が閉じて同じ所に時と分の輪が開き、分は 5 分ずつ（00・05・10…）。開始を 10:00 にすると「終了」が 11:00 に替わる。同じボタンをもう一度押すと輪が閉じる。月のページの 3 月 8 日に「ひにち1」があり、押して開くと 10:00〜11:00 | — |
| 2 | iPad | てがきカレンダーを開いている。上の「＋予定」を押し、「タイトル」に「ひにち2」、「終日」がオンならオフにし、「開始」を 2027 年 3 月 9 日 14:00 にする（「終了」は 15:00）。「終了」の行の時刻のボタンを押し、輪を 13:00 にする。「保存」を押す。続けて「開始」の行の時刻のボタンを押し、輪を 12:00 にする。「保存」を押す。月のページで 2027 年 3 月を開く | 終了を 13:00 にすると、「終了」の日にちと時刻の 2 つのボタンに取り消し線が付く（言葉は出ない）。1 回目の「保存」で、日付の行の下に赤い字「終了は開始より後にしてください」が出て、画面は閉じない。開始を 12:00 にすると線が消え、「終了」は 13:00 のまま。2 回目の「保存」で閉じ、月のページの 3 月 9 日に「ひにち2」があり、押して開くと 12:00〜13:00 | — |
| 3 | iPad | てがきカレンダーを開いている。上の「＋予定」を押し、「タイトル」に「ひにち3」、「終日」がオンならオフにする。「終了」の行の時刻のボタンを押して輪を開いたまま、「終日」をオンにする。「開始」の行の日にちのボタンを押し、2027 年 3 月 10 日にする。「終了」の行の日にちのボタンを押し、3 月 12 日にする。「保存」を押す。月のページで 2027 年 3 月を開く | 上から「開始」「終了」「終日」の順に並んでいる。「終日」をオンにすると、時刻のボタンが消えて開いていた輪も閉じ、行の名前は「開始」「終了」のまま。暦は 1 つずつ開き、終了の日にちのボタンを押すと開始の暦が閉じて終了の暦に替わる。月のページの 3 月 10 日〜12 日に終日の予定「ひにち3」が出る | — |
| 4 | iPad | てがきカレンダーを開いている。上の「＋予定」を押し、「タイトル」に「ひにち4」、「終日」がオンならオフにし、「開始」を 2027 年 4 月 5 日（月）9:00 にする。「繰り返し」を「毎週」、「終わり」を「日付」にする。出てきた「日付」の行のボタンを押し、暦で 2027 年 4 月 26 日にする。「開始」の行の日にちのボタンを押す。「保存」を押す。月のページで 2027 年 4 月を開き、4 月 12 日の「ひにち4」を指で押して開き、「開始」の日にちを 4 月 13 日にして「保存」を押す。出た問いで「この回だけ」を選ぶ | 「日付」のボタンを押すと、その行のすぐ下に暦が開く（浮いた枠ではない）。「開始」の日にちのボタンを押すと、「終わり」の暦が閉じて開始の暦が開く（開くのは 1 つだけ）。月のページの 4 月 5・12・19・26 日に「ひにち4」が出る。12 日の回を動かした保存で、1.6 と同じ「この回だけ／以降すべて」の問いが出て、「この回だけ」で 12 日の回だけが 13 日へ動く（5・19・26 日はそのまま） | — |
| 5 | iPad | てがきカレンダーを開いている。上の「＋予定」を押し、「終日」がオンならオフにする。「開始」の行の時刻のボタンを押して輪を開く。輪の真ん中の時刻を指で 1 回押し、出てきた数字の入れ方で「1430」と入れる（入れ方が出なければ、輪を回して 14:30 にする）。「キャンセル」を押す | 開始が 14:30 になる（数字でも輪でもよい）。輪の上に細い帯だけが出て数字が入らない時は「?」と、どう見えたかを書き添えてください。「キャンセル」で何も保存されない | — |
| 6 | iPhone | てがきカレンダーを開いている（どのページでもよい）。行 1 と同じ事を、タイトル「ひにち6」、2027 年 3 月 15 日 10:00 で行う | 行 1 と同じ（日付は 3 月 15 日）。暦と輪は押した行のすぐ下に開き、「終了」の行が隠れない | — |
| 7 | iPhone | てがきカレンダーを開いている。行 2 と同じ事を、タイトル「ひにち7」、2027 年 3 月 16 日で行う | 行 2 と同じ（日付は 3 月 16 日） | — |
| 8 | iPhone | てがきカレンダーを開いている。上の「＋予定」を押し、「タイトル」に「ひにち8」、「終日」をオンにする。「開始」の行の日にちのボタンを押し、2027 年 3 月 17 日にする。「保存」を押す。月のページで 2027 年 3 月を開く | 「開始」「終了」「終日」の順で、終日の時も名前は「開始」「終了」。暦のいちばん左の列が、月のページと同じ曜日。月のページの 3 月 17 日に終日の予定「ひにち8」が出る | — |
| 9 | iPhone | iPhone を横にして、てがきカレンダーを開いている。上の「＋予定」を押し、「終日」がオンならオフにする。「終了」の行の時刻のボタンを押す。「キャンセル」を押す。iPhone を縦に戻す | 横でも、開いた輪が見える所まで画面が送られ、輪を回せる。「キャンセル」で閉じ、何も保存されない | — |
| 10 | iPhone | てがきカレンダーを開いている。上の「＋予定」を押し、「タイトル」に「ひにち10」、「終日」がオンならオフにし、「開始」を 2027 年 5 月 3 日（月）9:00 にする。「繰り返し」を「毎週」、「終わり」を「日付」にし、「日付」の行のボタンを押して暦で 5 月 17 日にする。「保存」を押す。月のページで 2027 年 5 月を開く | 「日付」のボタンで、その行のすぐ下に暦が開く。月のページの 5 月 3・10・17 日に「ひにち10」が出て、24 日には無い | — |

**終わったら**:

- 2 台とも、「予定の登録先」を元に戻してください。
- 試しの予定（「ひにち」で始まる物）は、そのままで構いません。消してよい時は一言いただければ、こちらで消し方をお伝えします（1.6 の時と同じ）。

**表の下**（確認ページに出さない）: 行 5 は iPadOS 27.3 のシステムの輪の不具合（細い帯だけが出る。Web の読みでは 27 で一部直った）に当たるかを見る行で、「?」でも、輪を回して選べれば提出を止めない（てがきの作りでなくシステムの輪のため）。× は「輪も回せない」時だけ。

---

## 10. 危険

| # | 危険 | 見込み | 減らし方 |
| --- | --- | --- | --- |
| R1 | 凍結の `EventDragUITests` が時刻をラベルで探す | 中 | 見える字をラベルに（「開始 17:00」）。「から」を入れない。RD-5 |
| R2 | `.graphical` の暦を `Form` の行に入れた時、切れる・跳ねる（6 週の月に替わる時も） | 中 | 日付だけの暦と別の輪（FB13699023 を避ける）。DP-3、D1 の写真、本人の 27.3 の端末（行 1・6）。手当ては暦の行の決まった `minHeight` |
| R3 | 1 行の 2 つのボタンが両方動く | 低 | `.borderless`。行そのものは押せない（純正も名前を押しても何も起きない）。DP-5 |
| R4 | `minuteInterval` と 5 分の外の分 | 低 | 値は `.valueChanged` の時だけ書く。DP-2、手元の通しの 1 |
| R5 | iPad の輪の数字の入れ方の不具合（FB22517457、27 で一部直った） | 中 | システムの部品で、今の浮いた枠の輪と同じ。行 5。回せばどちらでも選べる |
| R6 | `.graphical` が `calendar.firstWeekday` に従わない | 低〜中 | 今の浮いた枠は日曜（既定の 1）、純正は月曜を同じシミュレータで見た。DP-1。手当ては `UICalendarView` |
| R7 | 時間帯・夏時間・終日の終わり（次の日の 0:00） | 低 | 形の値（`start`・`end`・`endPickerDate`・`draft`）は替えない。単体テスト（終日 3 日、日をまたぐ） |
| R8 | 1.6 の繰り返しとの絡み | 低 | 規則は今どおり保存の時に開始から作る。問いの出し分けは `repeatEdit` だけを読む（替えない）。線の間は日付の誤りが先。行 4、手元の通しの 5 |
| R9 | 黙って直さなくなる、ふるまいの替わり | 低 | 線がその場で知らせ、「保存」で赤い字（Q2）。行 2・7 |
| R10 | キーボードと手書き入力（Scribble） | 低 | ボタンを押すとまずタイトルの focus を外す。タイトルの手書きは替わらない。タイトルに触れても開いた物は閉じない（純正） |
| R11 | 読み上げ | 低 | 線も読む（値＝今の赤い字）。開いた物に `.isSelected`。Reduce Motion |
| R12 | 狭い幅（Duo の外・Slide Over・大きい字・de・fr） | 中 | `ViewThatFits` の 2 段。Duo の写真を目で、手元の通しの 3 |
| R13 | lint のキー（L-8・L-3）と L-14 | 中 | キーの足し引き 0（§3.7）。`firstWeekday` は `WeekStartChoice.swift` だけ（§3.5）。下調べの設計のメモの読み違いを契約で直した |
| R14 | 写真の替わり・B3 の参照 | 中 | 宣言の所と、わけを添えた測り直し（§6.3） |
| R15 | シミュレータは 27.2、本人の端末は 27.3 | 中 | 【未確認】の所と R2・R5 は本人の行。Xcode に 27.3 のランタイムがあれば、D0 で純正の見比べを 27.3 でやり直す |
| R16 | 1.6 の審査中・年末年始の審査の遅れ | 中 | `r16` の上で今から作り、1.6 の公開の後に main を merge で取り込む（rebase しない）。1.6 が戻されたら、その直しを merge。提出は 1.6 の公開の後 |
| R17 | 1.7（主催者の判定・月の長押しの終日）が同じシートに触れる | 低 | 1.6.1 を先に出す。1.7 の基準の写真は 1.6.1 の物になる |
| R18 | 手元のデバッグのビルドがシミュレータでアイコンを押すと落ちる（`CKContainer` の作り） | 低 | 手元の通しは `--no-icloud` で起こす（1.6 と同じ）。CI には当たらない |
| R19 | build.yml の大きさ（330,000 B） | 中 | 新しい段の中身を `tools/ci/*.sh` に（§6.2）。push の前に測る |
| R20 | 1.6 の V の成果物が消える前に控えられない | 低 | S0' を 12/25 まで（§6.7）。消えたら `ja-baseline.yml` で da70603 の写真を同じ日に撮り直して比べる |

---

## 11. 決めどころ（0n-n）

| # | 決めどころ | 既定 | 理由 |
| --- | --- | --- | --- |
| 0n-1 | 版 | 1.6.1（1.6 のすぐ後の小さな版） | リードの決め L42（§1.2） |
| 0n-2 | 枝と 1.6 との順 | `r161` ← `r16` 5231309。1.6 の D5 の後に main を `--no-ff` の merge で取り込む。提出は 1.6 が READY_FOR_SALE の後 | 履歴を書き替えない。1 つのアプリで審査に出せる版は 1 つずつ |
| 0n-3 | 下に開く・1 つだけ | `@State openField` 1 つ。日付は `.graphical` の日付だけ、時刻は別の輪 | 純正【観察】。時刻つきの `.graphical` を条件で入れると切れる（FB13699023） |
| 0n-4 | 終わりが始まりより前 | 黙って直さず線。`setEnd` の直しを外す。`init`・`setAllDay` の直しは残す | 純正【観察】。押す順で結果が違う弱さを無くす |
| 0n-5 | 時刻の輪 | `UIDatePicker` の `.wheels`・5 分。値は `.valueChanged` だけ | 純正【観察】。SwiftUI に `minuteInterval` が無い。5 分の外の分を残す |
| 0n-6 | 行の順・名前 | 開始・終了・終日。終日も名前は開始/終了。`event.startDay`・`event.endDay` は読み上げに残す | 純正【観察】。lint L-8・L-3 |
| 0n-7 | ボタンのそろい | 種類ごとに見えない字で幅をそろえる | 純正【観察】 |
| 0n-8 | 開いている時の色 | 替えない（`.isSelected` で読み上げ） | 純正【観察】（写真の拡大で黒のまま） |
| 0n-9 | 暦の週の始まり | アプリの設定。`Calendar` を作る関数は `WeekStartChoice.swift` に | 月のページとそろえる。lint L-14 |
| 0n-10 | 純正から写さない物 | iPad の吹き出し・時間帯の行・終日オフで輪がひとりでに開く動き・繰り返しの言葉・破棄の問い・次の正時の既定 | 依頼の外か、アプリの作り（手書きのタイトル・端末の時間帯）に合わない |
| 0n-11 | 繰り返しの「終わり」の日付 | 同じボタン＋下に開く暦、同じ `openField`。始まりより前の日は 1.6 のまま保存の時の赤い字（線なし） | **本人の答え「そろえる」（2026-12-20）**。線は純正で見ていない |
| 0n-12 | 線のまま「保存」 | 押せるまま、押すと今の赤い字、保存しない（`save()` を替えない） | お尋ね 2 の答えが無く既定。純正の ✓ も押せるまま【観察】 |
| 0n-13 | アプリの字 | 新しいキー 0。`L.text` はシートと繰り返しの行のファイルで呼び、新しいファイルには引数で | キーの `where` を替えない |
| 0n-14 | 凍結 | `TESTS_1_6`（10 行）を D0 で。219 行・14 段 | 各版が前の版のテストを凍結した形 |
| 0n-15 | 写真モード | `--screenshot-date`（7 つの値）。`Sheet` に足さない | F-4。1.6 の `--screenshot-repeat` と同じ形 |
| 0n-16 | UI テストの触り方 | ボタンを押す・読む・保存/キャンセルだけ。輪を回さない、暦の日を選ばない | V に新しい揺れる触り方を入れない（1.6 の 0m-17 の形） |
| 0n-17 | 新しい写真 | 26 枚（ja・en・de × 2 台 × 4 つ、ja × 2 台 × repeat-end） | 確認ページと次の版の基準。en は日曜始まりの暦を見せる |
| 0n-18 | iPad の UI | fixed-rows-shots に段を 1 つ（中身は `tools/ci/`） | iPhone のジョブは自動で入るが、iPad は段が要る |
| 0n-19 | `setEnd` | 名前を残し、直しを外す | 呼ぶのはシートの Binding と凍結でない `EventEditorFormTests` だけ【事実】 |
| 0n-20 | ビルドの番号 | 39 以上 | 38 は 1.6 |
| 0n-21 | 店の写真 | 撮り直さない | 店の写真に予定の画面は無い【事実】 |
| 0n-22 | 新機能の文の K-8 の句 | 入れない | 新しい欄・保存の形が無い（1.4.1 と同じ） |
| 0n-23 | SUPPORT | 新しい `###` の節 1 つ（日英） | 使い方の替わりを書く場所 |
| 0n-24 | 審査メモ | 「What is new in 1.6.1」に替え、1.6 の繰り返しは短く残す | 4,000 B の中で |
| 0n-25 | 確かめ表 | 10 行（iPad 5・iPhone 5）、見出しは 1.6 と同じ 5 列、記録を送る行は無い（新しい記録の行が無い） | 道具の `TABLE_ROWS = 10` |
| 0n-26 | 道具の写し | T0 は 1.6 の D5 の後。1.6 の道具と見張りは替えない | 前の版の道具は前の版の D5 まで 1 バイトも替えない |
| 0n-27 | Duo | D1c と V で dispatch。V ○ は Duo を含む | 1.6 の契約と同じ |
| 0n-28 | ダークの写真 | 撮らない（ライトだけ） | どの版の契約もライトだけで撮る |
| 0n-29 | 変異 | RD-1〜RD-9（表とちょうど同じで ○） | §5.7 |

---

## 12. 確かめていないことと出典

### 12.1 未確認（どこで確かめるか）

| # | 確かめていない事 | どこで |
| --- | --- | --- |
| 1 | 純正の「カレンダー」の **27.3** での形（下調べは 27.2。Web の読みでは 27.3 は移り方だけが替わった） | D0（27.3 のランタイムがあれば）・本人の端末 |
| 2 | 線のまま純正の ✓ を押した時に何が起きるか | 写さない（Q2 の既定で足りる） |
| 3 | 純正で、終わり＝始まり、線の間に開始を動かす、繰り返しの終わりの暦、1 桁の時の字、輪の数字の入れ方、読み上げの言葉 | 1.6.1 は §3.1 の決まりで作る。本人の行 5 |
| 4 | 純正の暦の週の始まりが何の設定に従うか | 写さない（てがきはアプリの設定） |
| 5 | `.graphical` が `calendar.firstWeekday` に従うか（R6） | DP-1 |
| 6 | ボタンの字の形が言葉ごとに今の compact と同じか | DP-4 |
| 7 | `project.yml` が新しいファイルをフォルダで拾うか | D0 の関門 8 |
| 8 | 変異の枝で UI の変異（RD-2・RD-3・RD-7・RD-8）をどこで落とすか（変異の枝では UI のジョブが走らない） | D0 で C が決める（手元のシミュレータで V の前の zip を使うか、`r161-alt-*` を 1 回使うか。alt は通しの run と数える） |
| 9 | 1.6 の審査が通る日と、1.6 の D5 の後の main の commit | 1.6 の見張り |
| 10 | 新機能の文で「純正の『カレンダー』」をどう書くか（Apple の名前の扱い） | D2（lint と REVIEW） |
| 11 | l10n-shots のジョブの時間（新しい写真の段の分） | D1 の通しの run |
| 12 | iPad の下調べの写真（終日・繰り返し・線）は撮っていない（iPhone で見た。てがきのコードは同じ） | D1 の写真 |
| 13 | 下調べのメモでは、iPad の月のページの「予定を追加」は終日オンで開いたとあるが、残した写真は終日オフ 9:00〜10:00（写す前に切り替えた見込み）。最初の形は範囲外なので作りは替わらない | — |

### 12.2 出典

- 本人の依頼とお尋ねの答え: `docs/R1_6_1.md` の L1・L4。
- 下調べ（scratchpad の `r161/`。repo には写さない）: シミュレータの押し比べのメモと写真 18 枚（iPhone 11・iPad 7）、設計のメモ、コードの読み、Web の読み（HIG の Pickers「その場で、欄の下に」、FB13699023、FB22517457、27.3 の「カレンダー」の替わり）、本人へのお尋ねの文。手元の控えの場所の日付のフォルダにも写す（S0）。
- コード: 5231309（＝ da70603 のコード）の `Views/EventEditorSheet.swift`・`Views/EventEditorForm.swift`・`Views/EventRepeatSection.swift`・`Persistence/WeekStartChoice.swift`・`Support/ScreenshotMode.swift`・`tools/l10n/lint.py`（L-14）・`Tests/TegakiCalendarUITests/EventDragUITests.swift:2517-2536`・`RepeatSheetUITests.swift`・`.github/workflows/*.yml`。
- 1.6 の数: `docs/R1_6.md` の「V の宣言（1.6）」・D0・D4。

---

## 13. 記録

| 版 | 日時 | だれ | 替えたこと |
| --- | --- | --- | --- |
| 第 1 版 | 2026-12-20 12 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r161` の作業の木、手元だけ。push しない） | 初めの形。本人の依頼・L42・お尋ねの答え（1 そろえる、2 既定）と下調べの 4 つのメモから §0〜§13。決めどころ 0n-1〜0n-29、変異 RD-1〜RD-9、手元の試し DP-1〜DP-5、確かめ表 10 行。下調べの設計のメモの「L-14 は当たらない」を直した（§3.5） |
