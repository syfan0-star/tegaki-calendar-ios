# 1.6 の契約（繰り返しの予定）

> **版**: 第 1 版（2026-12-18 08 時台 JST。下書き（第 0 版）に S0 の見直し（コードの事実・本人の目・段取りと CI の 3 つの見方、50 件）の直しを入れた版。直しごとの扱いは `FIX-LOG.md`（scratchpad の r16。S0 で手元の控えへ写す）。r16 に `docs/R1_6_CONTRACT.md` として入れる時、リードは頭のこの行と §13 の最後の行の日時を同じに替えてよい）。
>
> **本人が読む所**: **§0 だけ**です。確かめ表（§9）は、TestFlight のビルドが届いた時に番号を書いて改めてお渡しします。
>
> **この文書の決まり**: 元は `docs/R1_5.md` の L43（:3175。2026-12-06 の本人の依頼の ③ と、その既定）、`docs/R1_5_1.md` の L52（:816。1.6 ＝ 繰り返しの予定）、`docs/R1_5_1_CONTRACT.md`（1.5.1 の契約。形・段・揺れの決まり・道具の写し方をここへ写す）、`docs/R1_5_1.md`（1.5.1 の記録。とくに V3 の数え方 :2294-2359、L75 :3430-3448、V5 の宣言 :3449-3898、V5 の読み :3900-3960、本人の表の読み :4102-4134）。節の形は 1.5.1 の契約に合わせる。1.5.1 の契約の行は `C151:n`、1.5.1 の記録の行は `R151:n` と書く。
>
> **材料と行番号**: 行番号は、断りが無ければ main **6e5cc15** の木（1.5.1 として 2026-12-18 に公開。コードは 1.5.1 の確かめた commit 28130cf と同じ）。パスは repo の根からの相対。印は【事実】（読んで確かめた）・【推定】（読んだ物からの見込み）・【未確認】（§12.1 に並べた）。Apple ほかの資料は §12.2 の記号（[D]・[H]・[S]・[R]・[M]・[3]）で引く。決めどころの番号は **0m-n**（§11。既定と理由つき）。変異の番号は **RQn**（§5.7。今の docs・tools・Tests・Sources・.github に `RQ<数>` は 0 件【事実: grep】）。

---

## 0. まとめ（本人向け）

### 0.1 1.6 ですること

**今（1.5.1 まで）**

- てがきカレンダーでは、繰り返しの予定を作れません。iPhone の「カレンダー」のアプリなどで作った繰り返しの予定は出ますし、1 回ずつ直したり消したりもできますが、「毎週」などの繰り返しの決まりは見えず、変えられません。

**1.6 では**

1. 予定を作る画面と直す画面に「**繰り返し**」の行を足します。選べるのは「しない・毎日・毎週・2 週ごと・毎月・毎年」の 6 つです。
2. 繰り返しを選ぶと、その下に「**終わり**」の行が出ます。「なし（ずっと続く）」「日付（その日まで）」「回数（何回で終わるか）」から選びます。
3. 作った繰り返しの予定は、iPhone の「カレンダー」のアプリでも繰り返しの予定として出ます（同じ所に書くためです。呼び名は、「2 週ごと」が「隔週」になるなど、少し違う事があります）。
4. 繰り返しの予定を開くと、今の繰り返しがその行に出ます。

場面ごとの動き:

| 場面 | 1.6 の動き |
| --- | --- |
| 新しい予定に繰り返しを付けて保存する | そのまま繰り返しの予定ができます。何も聞きません。 |
| 繰り返しでない予定に、あとから繰り返しを付ける | 何も聞かずに、その予定の日から繰り返しが始まります。 |
| 繰り返しの予定で、題や時刻などだけを直す（繰り返しの行は変えない） | 今までどおり「この回だけ」か「以降すべて」を聞きます。 |
| 繰り返しの予定で、繰り返しの選びや終わりを変える | 「以降すべて」か「キャンセル」だけを聞きます（「この回だけ」は出ません。画面の下の説明も、その時はそう替わります）。開いた回とその後の回が新しい繰り返しになり、前の回は今のまま残ります（繰り返しの決まりを 1 回だけ変える事はできないためです）。 |
| 途中の回で「終わり」を「回数」にする | 回数は、開いた回から数えます（前の回は数に入りません）。 |
| 繰り返しの予定を「しない」に変える | 同じく「以降すべて」か「キャンセル」だけを聞きます（「以降すべて」は赤い字です）。開いた回は 1 回だけの予定として残り、その後の回は無くなります。前の回は残ります。無くなった回は、てがきカレンダーでは元に戻せません。 |
| 指で動かした回や、「この回だけ」で直した回を開く | その回では、繰り返しの行は見せるだけで、変えられません。ほかの回を開いて変えてください。 |
| 終日の予定 | 繰り返せます。ただし予定の長さが繰り返しの間より長いと（例: 2 日間の予定を「毎日」）、保存の前に「予定が長すぎて、この繰り返しにできません」と出て、保存しません。 |
| 書き込めないカレンダーの予定（祝日など）、見るだけの画面 | 繰り返しの行は見せるだけです。 |
| ほかのアプリで作った、この 6 つで表せない繰り返し（例: 平日だけ、毎月第 2 火曜） | 「カスタム」と出ます。中身はここでは直せません。ほかの所（題など）を直して保存しても、その繰り返しはそのまま残ります。6 つのどれか（か「しない」）を選んで「以降すべて」を押した時だけ、置き換わります（お尋ねの 2）。置き換えた後、元の細かい繰り返しは、てがきカレンダーでは戻せません。 |
| 招待された予定、ほかの人を招いた予定 | 繰り返しの行は見せるだけです（変えると相手に知らせが届く事があるためです）。 |

この表の動き（とくに「前の回は今のまま残る」）は、作る前の試しで確かめます。試しで違う動きが出た時は、文だけを直して出す事はしません。作りを替え（例: 繰り返しを変えられるのを最初の回だけにする）、確認ページで改めてお知らせし、お尋ねします。

ほか:

- 指で動かす・長さを変える・複製・削除は、今までどおりです（繰り返しの予定を指で動かすのは「この回だけ」、複製は 1 回だけの予定）。
- TestFlight 版の「記録」に、繰り返しを書いた時の行を足します（「毎週」などの種類と「以降すべて」などの選びだけで、予定の題・日付・カレンダーの名前は書きません）。確かめの多くを、記録からこちらで読みます。

### 0.2 変わらないもの

- 手書きのデータ、手書きの同期のしくみ、保存の形は、1 字も変えません。
- 予定は今と同じく、iPhone の「カレンダー」と同じ所に書きます。てがきカレンダーが別に予定をしまう事はありません。
- App Store の写真は変えません（予定を作る画面・直す画面は写っていないためです）。説明の文も変えず、「新機能」の文だけ書きます。
- 利用規約とプライバシーポリシーは変えない見込みです（プライバシーポリシーの、予定を選んだカレンダーに保存する事と、編集した予定を反映する事の説明の中に入るためです。文の係が改めて読みます）。

### 0.3 お尋ね（2 つ。12 月 19 日までにお答えが無ければ既定で進めます。その後でも替えられますが、遅れます）

**お尋ね 1: 繰り返しを選ぶ画面**

- **既定: てがきカレンダーの画面に行を足す**（上の 0.1 のとおり）。手書きから予定を作る時の絵や「この手書きを消す」も、今のまま使えます。言葉も見た目もアプリにそろい、回数で終わる選びもあります。
- ほかの道: Apple が用意した予定の画面（「カレンダー」のアプリに似た画面）を出す。細かい繰り返し（「カスタム」で平日だけなど）を作れる代わりに、手書きの絵と「この手書きを消す」が無くなり、回数で終わる選びは無い見込みで、記録にどう保存したかが残りません。作り直しが大きく、1.6 は遅れます。

**お尋ね 2: ほかのアプリで作った「カスタム」の繰り返しを、てがきカレンダーで置き換えてよいか**

- **既定: 置き換えてよい**。「カスタム」のままなら残ります。6 つのどれか（か「しない」）を選び、「以降すべて」を押した時だけ、開いた回から後が置き換わります。置き換えた後、元の細かい繰り返しは、てがきカレンダーでは戻せません（「しない」を選ぶと、その回の後の回は無くなります）。
- ほかの道: 「カスタム」の予定では、繰り返しの行を見せるだけにする（置き換えは「カレンダー」のアプリでしていただく）。うっかり置き換える心配は無くなります。

### 0.4 いただく言葉（字のまま）

1. 「**この内容で入れてよい**」— TestFlight の 1.6 と確認ページを見ていただいた後。
2. 「**1.6 を審査に提出して良い**」
3. 「**1.6 を公開して良い**」
4. 「**まとめて良い**」— 公開の後、1.6 の作業を本流にまとめる時。

1.5.1 と同じく、4 つを一度にいただいても構いません。年齢区分に新しい問いが出た時と、試しで 0.1 の動きが替わった時（0.1 の表の下）だけ、その答えも伺います。

### 0.5 確かめ表

- **9 行**です（§9）。前の 4 行は iPad、後の 5 行は iPhone で行います。それぞれの端末の最後の行は、その端末の「記録」を送る行です。
- どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません。どの端末で、どのカレンダー（試しの「てがきテスト」）に、何を押し、どうなれば合格かを、行ごとに書きます。見比べは同じ端末の中だけです（もう 1 台に届くのを待つ行はありません）。
- 準備と、終わった後の片付けは、表の前と後に書きます（確認ページにも出します）。迷った行は「?」と書いていただければ、こちらで記録から読みます。
- 記録や自動の確かめで分かる事は表に入れず、こちらで読みます。
- 確かめは iCloud のカレンダーで行います。ほかの種類のカレンダーでも同じ形で書きますが、届き方や細かい出方（31 日の「毎月」など）はカレンダーにより違う事があります。

### 0.6 日程の目安（外の締め切りはありません。進められる所は前倒しします）

- 12 月 18〜19 日: 契約の見直し、出し方の道具の用意、先に試し（予定の繰り返しを書いた時のふるまいを、試しの端末で確かめる）。
- 12 月 20〜23 日ごろ: 作り、自動のテスト。
- 12 月 24 日ごろ: 通しの確かめ（自動のテストを全部）。
- 12 月 25〜26 日ごろ: TestFlight の 1.6 と確認ページ・確かめ表をお渡し。
- お言葉の後に審査へ。公開は審査の通過の後です（年末年始は審査が遅れる見込みです）。
- 週の使用量が 95% に届いたら止め、使える日に続けます。

---

## 1. 土台・決定・範囲

### 1.1 土台

- 木: main 6e5cc15（`Merge r151: 1.5.1 asks iOS to fetch events and fixes handwriting left undrawn on open (released 2026-12-18, build 37)`）【事実: git log】。`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.5.1 の V5 の 28130cf と同じ【事実: `git diff --stat 28130cf 6e5cc15 -- Sources TegakiKit Tests tools .github project.yml` が空】。
- main 6e5cc15 が取り込んだ r151 の commit は 8b067b8（`git merge-base 6e5cc15 origin/r151`）【事実】。その後の docs の 2 commit（origin/r151 の dcdd10c「1.5.1 submission time is 01:11 JST」・3c6fcd2「1.5.1 release day 2026-12-18」。どちらも `[skip ci]` の docs だけ）は 6e5cc15 に無い【事実: 手元の remote-tracking の ref】。リードが main の CI（run 50171174902）の後に、`[skip ci]` の docs のまとめで main へ入れ、r16 はその main から作る（0m-2）。
- 版: `project.yml:23` `MARKETING_VERSION: "1.5.1"` → D0 で `"1.6"`。`project.yml:24` `CURRENT_PROJECT_VERSION: "1"` はそのまま（ビルド番号は testflight.yml が付ける）。ビルドは **38 以上**（1.5.1 は 37）。
- 下限: `project.yml:21` `IPHONEOS_DEPLOYMENT_TARGET: "17.0"`【事実】。だから TN3132（iOS 16 SDK 以後の span の動き）と TN3153（iOS 17 の EventKitUI）が全部の対象 OS に当たる [D]。
- CI: Xcode 27.2（`.github/workflows/ja-baseline.yml:171`・:187 が `/Applications/Xcode_27.2*.app` を選ぶ）・iOS 27.2 のシミュレータ（C151:947 の D0 の関門 8）【事実】。
- 枝: `r16`（0m-2 の docs のまとめの後の main から作る。最初の push の決まりは §6.2）。役の枝 `r16-w-<役>`、まとめ `r16-w-all`、D0 の試し `r16-w-d0`、速い道 `r16-quick`・`r16-q-*`、変異 `r16-q-m1`、試しの通しの run `r16-alt-*`（使う時だけ）、Duo `r16-duo*`（1.6 は使わず dispatch）（§6.1）。

### 1.2 依頼と決定

- 本人の依頼（2026-12-06 の ③）: 繰り返しの予定を作れるように（`docs/R1_5.md:3160-3201` の節）。
- **L43**（`docs/R1_5.md:3175`）: 1.5.1 の次の版（1.6）。既定は (A) てがきの作成・編集画面に「繰り返し」の行（しない・毎日・毎週・2 週ごと・毎月・毎年、終わりは なし・日付・回数。EKRecurrenceRule）。(B) Apple 標準の EKEventEditViewController は本人が選べば替える。
- **L52**（`docs/R1_5_1.md:816`）: 1.6 ＝ 繰り返しの予定（EventKit）。1.5 の §11.1 の残し ＝ 1.7。ほかのサービスと直につなぐ件は番号なし・保留。M7_PLAN 第 10 版は 1.6 の契約の作業が書く（`docs/R1_5_1.md:827` 付近【推定】）。
- 計画は進められるだけ前倒しする（これまでの本人の方針）。本人の言葉が要る所は前倒ししても要る。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 版 1.6、M7_PLAN 第 10 版、1.5.1 の docs の 2 commit の取り込み、凍結の表 `TESTS_1_5_1`、CI の配線、J-4 の基準の行 | 0m-2・0m-3・0m-20・0m-30 | C | S0・D0 |
| 2 | 繰り返しの値の型と純粋な規則（形の読み・規則の組み立て・問いの決め・長さの確かめ・書く前の守り）。新しいファイル `Sources/TegakiCalendar/Calendar/EventRepeat.swift` | 0m-4・0m-7〜0m-13 | Y | D1 |
| 3 | EventKit への書き込み。`apply` は 1 字も替えず、その後に規則だけを書く段を足す。`update` の失敗で巻き戻す。書く前の守り（鍵・食い違い） | 0m-6 | Y | D1 |
| 4 | シートを開く時に今の規則と鍵（変えてよいか）を読む（`openEdit`）。開いた時の記録の行 | 0m-5・0m-10 | S | D1 |
| 5 | シートの「繰り返し」「終わり」の行、問いの出し分け、注記の出し分け、「カスタム」・招待・読み取り専用・切り離された回の見せ方 | 0m-7〜0m-12・0m-21 | S | D1 |
| 6 | 記録の行 `event repeat …` | 0m-14 | Z | D1 |
| 7 | 写真モードの引数 `--screenshot-repeat` と新しい写真の段 | 0m-16 | U | D1 |
| 8 | 新しい単体テスト・UI テスト | 0m-17・0m-18、§5.4・§5.5 | Y・S・Z・U | D1 |
| 9 | P0（EventKit のふるまいの試し。D1 のまとめの前。手元だけ） | 0m-15・0m-32・0m-33、§3.13・§3.14 | X | P0 |
| 10 | 文（10 言語のキー、新機能の文、SUPPORT、審査メモ） | 0m-11・0m-27、§7 | X・R | D2 |
| 11 | 出し方の道具 asc16 | 0m-25、§8.4 | A | T0・T0' |
| 12 | 本人の確かめ表 9 行と確認ページ | 0m-23・0m-34、§9 | リード | D3 |

### 1.4 範囲外

- 紙の上の繰り返しの印（帯・箱に印は出さない。今も無い: `TegakiKit/Sources/Layout/LayoutEvent.swift:13-19` の欄は id・title・allDay・start・end・colorHex・calendarId だけ【事実】）。0m-22。
- 「カスタム」の中身を作る・直す（平日だけ、第 n 曜日、n 日ごと、複数の曜日など）。
- 通知（アラーム）・時間帯の選び・出席者の編集。
- 指で動かす・長さを変える・複製・取り消しの繰り返しの扱い（今のまま。指は「この回だけ」`Sources/TegakiCalendar/Views/EventDragController.swift:21-22`、複製は規則を写さない `Sources/TegakiCalendar/Calendar/EventKitService.swift:383-394`）。
- 削除の流れ（今のまま。「この回だけ」「以降すべて」。`Sources/TegakiCalendar/Views/EventEditorSheet.swift:408-418`）。
- 招待の予定の題・時刻の編集の扱い（今のまま。シートは招待を見ない【事実: `openEdit` は `isEditable` だけで決める `Sources/TegakiCalendar/Views/CalendarRootScreen.swift:2489-2514`】）。
- 1.5 の §11.1 の残し（1.7）、ほかのサービスと直につなぐ件（保留）、写真と文字の札。
- 0k-59 の残りの欠け（L75 の (3)、`docs/R1_5_1.md:3430-3448`）。別の項目のまま。V の写真の読みには L75 の (4) の形と、V5 の閉じた一覧・緩めを持ち越す（§5.6・§8.1、0m-29・0m-31）。
- 利用規約・プライバシーポリシーの改定（§7.5 で確かめるだけ）。
- App Store の写真の撮り直し、店の説明文の替え（0m-27）。

### 1.5 前の版から送られたもの

| 事 | 1.6 での扱い | 役 | 段 |
| --- | --- | --- | --- |
| 1.5.1 の docs の 2 commit（dcdd10c・3c6fcd2）が main に無い | main の CI の後、リードが `[skip ci]` の docs のまとめで main へ入れ、r16 はその main から作る（0m-2） | リード | S0 |
| `docs/M7_PLAN.md:534` が古い 1.6 の行のまま（:535 の 1.7 以降、:536 と :681 の写真と文字の札も） | M7_PLAN 第 10 版で書き直す（0m-3） | C | S0 |
| 1.5.1 の新しいテスト 9 ファイルが凍結されていない（`tools/span/` に `TESTS_1_5_1` が無い【事実: ls】） | 凍結に足す（0m-20） | C | D0 |
| 0k-59 の残りの欠け | 範囲外。V の写真の読みは L75 の (4) と V5 の閉じた一覧（0m-29・0m-31） | リード | V |
| 1.5.1 の本人の表が 21 行で、合否が分からなかった（`docs/R1_5_1.md:4102-4134`） | §9 を 9 行に、端末ごとにまとめ、行ごとに完結。任された時の読みも前もって決める（0m-23） | リード | S0 |
| 1.5.1 の試しの予定が、準備で作ったつもりのカレンダーと別の種類のカレンダーに入った（記録の `kind` で分かった。`docs/R1_5_1.md:4110`） | 準備で、置き場を「ICLOUD」の見出しで見る手順・抜け道と、2 台の「予定の登録先」を「てがきテスト」にする手順。記録の `kind=icloud` の確かめ（§9） | リード | D3 |
| 1.5.1 の表の行 1 の頃の記録が残るか分からなかった（記録はメモリの中だけ、予定の行は 200 行まで: `Sources/TegakiCalendar/Sync/SyncTimeLog.swift:8`・:10・:34） | 端末ごとの行の直後に、その端末の記録を送る行。準備に「終わらせない」（§9） | リード | D3 |
| 提出の時刻を、道具の run の始まりの行から読み違えた（dcdd10c で直した） | submit16 が SUBMITTED の行に時刻を出す（§8.4） | A | T0 |
| `release151 check` が fetch していなかった（`docs/R1_5_1.md:4153` 付近） | D5 の手順で check の前に fetch（§8.4） | A・リード | D5 |
| EU の製造物責任の記録を D4 の直前に書いた（`docs/R1_5_1.md:4054-4100`） | D3 の段に前倒し（0m-26） | リード | D3 |
| 1.5.1 の道具の表の行の数（`TABLE_ROWS`）が契約より遅れた（`docs/R1_5_1.md:4018-4045`） | 表の見出し・列・行の数を契約・道具・試験で同じ commit で決める（§6.5・§8.4、0m-34） | A・リード | T0・D3 |
| `Sources/TegakiCalendar/Calendar/EventKitService.swift:276` の注「`create`, `update`, `delete` and `apply` above are 1.4.4's, word for word.」 | `create`・`update` が 1.6 で替わる事を注に書き直す。`apply`・`delete` は替えない（0m-6） | Y | D1 |
| 1.5.1 の V5 の成果物（保ち 7 日: `.github/workflows/build.yml` の `retention-days: 7` 14 か所【事実】） | S0' で 12/23 までに控えをそろえる。V5 のログ・成果物の多くは 12/17 に控えへ写してある（R151:3906） | リード | S0' |

---

## 2. 構成とファイル所有

役の字は §8.3。**新**は新しいファイル、**替**は替えるファイル。

```
Sources/TegakiCalendar/
  Calendar/
    EventRepeat.swift           新 Y  値の型（RepeatFrequency・RepeatEnd・RepeatChoice・RepeatShown・RepeatLock・RepeatNow・RepeatEdit・RepeatAsk）
                                      と純粋な規則（形の読み classify、規則の組み立て makeRule、問いの決め ask、長さの確かめ check、
                                      書く前の守り writeProblem、注記の選び note）
    EventRepeatLog.swift        新 Z  記録の行（`event repeat …`）の字の形と、書く門
    EventDraft.swift            替 Y  EventDraft に既定値つきの 2 項目（repeatNow・repeatEdit）。init は替えない。
                                      EventWriteError に case repeatChanged（キー event.error.repeatChanged）
    EventKitService.swift       替 Y  create・update に `Self.applyRepeat(...)` を 1 行ずつ（apply の後）、update の失敗で rollback、
                                      update の書く前の守り（writeProblem）、記録を書かない repeatNow(eventId:) を足す。
                                      apply・delete・isRecurring・指の書き込みは替えない。:276 の注
    EventStoreModel.swift       替 S  repeatNow(eventId:) を足す（service の物を読み、`event repeat open` を 1 行書く。
                                      写真モードは見本と引数から）。create・update・delete の本体は替えない
  Views/
    EventRepeatSection.swift    新 S  シートの「繰り返し」「終わり」の節（SwiftUI の Section）と注記
    EventEditorSheet.swift      替 S  dateSection の後に EventRepeatSection、問いの出し分け（save）、新しい問いの kind、
                                      今の注記 event.recurringNote の出し分け（:184-190）、作成の時の写真モードの引数の読み（init）
    EventEditorForm.swift       替 S  フォームに repeat の状態、draft(calendarId:) で repeatEdit を渡す、EventFormError に 2 つの case
    RecurrenceScopeDialog.swift 替 S  RecurrenceScopeKind に `.rule`・`.ruleOff`（「以降すべて」「キャンセル」だけ。`.ruleOff` の
                                      「以降すべて」は .destructive）
    CalendarRootScreen.swift    替 S  openEdit で draft.repeatNow を入れる 1〜2 行だけ。openCreate・handleSubmit は 1 字も替えない
  Support/
    ScreenshotMode.swift        替 U  `--screenshot-repeat <create-weekly|edit-custom|end-before>` の読み（Sheet の 11 個は替えない）
tools/l10n/source/app-S.json    替 X  新しいキー（§7.1）の ja・where・comment
tools/l10n/translations/*.json  替 X  9 言語の訳（§7.1）
Sources/TegakiCalendar/Resources/Localizable.xcstrings
                                作られる物（`python3 -I tools/l10n/build.py` が上の 2 つから作る。直に書かない。--check で見る）
Tests/TegakiCalendarTests/      新 Y・Z・S・U  §5.4 の 8 ファイル
Tests/TegakiCalendarUITests/    新 U  RepeatSheetUITests.swift（§5.5）
tools/span/TESTS_1_5_1.sha256   新 C  §5.1
tools/l10n/ja-baseline-ref-1.6.txt 新 C  J-4 の基準の commit（28130cf の全 sha。§6.3）
.github/workflows/build.yml     替 C・U  r16 の配線（§6.1 の表の全部の所）、凍結の段、速い道の組、写真の段「Repeat sheet shots (1.6)」（D1）
.github/workflows/duo.yml       替 C  'r16-duo*'
.github/workflows/ja-baseline.yml 替 C  :137 の FILE を 1.6 の物に、:130-131 の後に 1.6 の注
docs/R1_6.md                    新 リード  記録（P0 の結果、宣言、読み、L-n）
docs/R1_6_CONTRACT.md           新 リード  この契約
docs/M7_PLAN.md                 替 C  第 10 版
docs/ci/BUILD_YML_NOTES.md      替 C  N207 から
docs/SUPPORT.md・docs/SUPPORT.en.md・docs/store/…  替 X  §7
```

**変えないもの**（替えたら止めて契約を先に直す）:

- 手書きと同期のコード（`DATA_1_1` の 20 行、`TegakiKit/Tests/Compat10/FROZEN.sha256` の 11 行の対象）。`Sources/TegakiCalendar/Sync/` の全部（ただし `SyncTimeLog.swift` は読むだけで、行の部屋の決まり :307・:315-318 に新しい行が入る）。
- `TegakiKit` の全部（0m-19。KitChecks・Kit の数をそのままにする）。
- `EventDetail`（`Sources/TegakiCalendar/Calendar/EventStoreModel.swift:7-25`、**13 項目**: id・title・allDay・start・end・calendarId・calendarTitle・colorHex・location・notes・url・isRecurring・isEditable【事実】）。
- `EventEditorMode`・`EventEditorResult`（`Sources/TegakiCalendar/Views/EventEditorSheet.swift:6-19`）、`EventEditorRequest`（`Sources/TegakiCalendar/Views/CalendarRootScreen.swift:9-22`）の case と関連値。
- `EventStoreModel.update`・`delete` の本体（`EventStoreModel.swift:265`・:275。字の並びを `Tests/TegakiCalendarTests/EventSheetCheckTests.swift:64-104` が読む）。`EventStoreModel.create`（:258）も替えない。`EventStoreModel.isRecurring`（:353-355。写真モードはいつも false）も替えない。
- `openCreate` の本体（`CalendarRootScreen.swift:2462-2487`。終わりの字を `Tests/TegakiCalendarTests/EventFetchWiringTests.swift:135-137` が `hasSuffix` で読む）と `handleSubmit` の 3 つの書き込みの行（`CalendarRootScreen.swift:2531`・:2543-2545・:2558-2560。`EventFetchWiringTests.swift:116-146` が字で読む）。
- `EventWrites`（`Sources/TegakiCalendar/Calendar/EventFetchPacer.swift:381-421`。`run` を `Tests/TegakiCalendarTests/EventFetchLogTests.swift:230-241` が呼んで、出た行を見る）。
- `EventFetchLog.WriteOp`（7 個、`Sources/TegakiCalendar/Calendar/EventFetchLog.swift:37`）・`SourceKind`（7 個）・`writeLine`（`EventFetchLog.swift:427`、`event write <op> kind=<kind>`。`EventFetchLogTests.swift:212-224`）。
- `ScreenshotMode.Sheet`（11 個、`Sources/TegakiCalendar/Support/ScreenshotMode.swift:131-137`。`Tests/TegakiCalendarTests/ScreenshotModeTests.swift:302-303`）、見本の月（26 件）と `DemoEventBook`（どれも繰り返さない）。
- `GatedAction`（19 個。`Tests/TegakiCalendarTests/CalendarRootScreenTests.swift:72-80`）。繰り返しは今の `.createEvent`・`.editEvent` の門の中。
- `EventFacts`（`Sources/TegakiCalendar/Calendar/EventMoveRules.swift:8-42`）・`copyFields`・指の書き込み（`EventKitService.swift:314-345` ほか）。
- 今の注記のキー `event.recurringNote` の字（10 言語。出す時の条件だけを替える。0m-21）。
- 単体テストのホストのシミュレータにカレンダーの許可を与えない（0m-18）。

**画面の字で守られた所**（UI テストが字で探す物。替えない）: 「保存」「キャンセル」（`Tests/TegakiCalendarUITests/EraserAndBelowDayUITests.swift:69-70`、`DuoLayoutUITests.swift:183-186`、`EventDragUITests.swift:178`）、作成のシートの日時の字（`EventDragUITests.swift:2522-2536` の `sheetShows` が `H:mm` か「H時mm分」を探す。新しい行には時刻の字を出さない: 終わりの「日付」は日だけ）、「予定を追加」「予定を編集」の題。

### 2.1 接点（Swift の形。名前は D1 で Y が替えてよいが、形と既定値は替えない）

```swift
// Calendar/EventRepeat.swift（新）
enum RepeatFrequency: String, CaseIterable, Equatable { case daily, weekly, biweekly, monthly, yearly }
enum RepeatEnd: Equatable { case never; case until(DayKey); case count(Int) }   // count は 2...999
struct RepeatChoice: Equatable { var frequency: RepeatFrequency?; var end: RepeatEnd }  // frequency nil ＝「しない」
enum RepeatShown: Equatable { case none; case simple(RepeatChoice); case custom }
enum RepeatLock: String, Equatable { case open, readOnly, invitation, attendees, detached }   // 案 F（§3.14）の時だけ notFirst を足す
struct RepeatNow: Equatable { var shown: RepeatShown = .none; var lock: RepeatLock = .open }
enum RepeatEdit: Equatable { case keep; case set(RepeatChoice) }  // set(frequency: nil) ＝「しない」にする
enum RepeatAsk: Equatable { case nothing, thisOrFuture, futureOnly }

enum EventRepeat {
    static func classify(_ rules: [EKRecurrenceRule]?, start: Date, isDetached: Bool, calendar: Calendar) -> RepeatShown
    static func makeRule(_ choice: RepeatChoice, start: Date, calendar: Calendar) -> EKRecurrenceRule?   // frequency nil → nil
    static func ask(recurring: Bool, edit: RepeatEdit) -> RepeatAsk
    static func normalized(_ edit: RepeatEdit, shown: RepeatShown) -> RepeatEdit   // 今と同じ選び → .keep
    static func check(_ choice: RepeatChoice, start: Date, end: Date, allDay: Bool, calendar: Calendar) -> EventFormError?
    // 書く前の守り（§3.5）: 読み直した予定が繰り返し（recurringNow）なのに .set を .thisEvent で書く時、または鍵が .open で
    // ないのに .set の時は .repeatChanged。ほかは nil
    static func writeProblem(edit: RepeatEdit, span: EventSpan, recurringNow: Bool, lock: RepeatLock) -> EventWriteError?
    // 注記の選び（§3.7）: 今の注記・event.repeat.note.future・ほかの注記のどれを出すか
    static func note(recurringEdit: Bool, now: RepeatNow, edit: RepeatEdit) -> [String]   // キーの並び
}

// Calendar/EventRepeatLog.swift（新）
enum EventRepeatLog {
    static func opened(_ now: RepeatNow)                                       // `event repeat open …`。EventStoreModel.repeatNow だけが呼ぶ
    static func saved(_ op: EventWrites.Sheet, was: RepeatShown, edit: RepeatEdit, span: EventSpan)   // create・edit
    static func failed(_ code: String)                                         // EKErrorCode の数・lock・stale・other
}

// Calendar/EventDraft.swift（替。最後に既定値つきで足す。init は替えない）
var repeatNow: RepeatNow = RepeatNow()
var repeatEdit: RepeatEdit = .keep
// EventWriteError に: case repeatChanged   // L.text("event.error.repeatChanged")

// Calendar/EventKitService.swift（替）
static func applyRepeat(_ edit: RepeatEdit, to event: EKEvent)           // .keep では何も触らない
func repeatNow(eventId: String) -> RepeatNow                               // fetched の物から。無ければ RepeatNow()。記録を書かない

// Calendar/EventStoreModel.swift（替）
func repeatNow(eventId: String) -> RepeatNow                               // service の物（写真モードは見本 .none か引数）を読み、
                                                                           // EventRepeatLog.opened を 1 回呼ぶ。openEdit だけが呼ぶ

// Views/RecurrenceScopeDialog.swift（替）
enum RecurrenceScopeKind { case save, delete, rule, ruleOff }               // rule・ruleOff は「以降すべて」「キャンセル」だけ。
                                                                           // 「以降すべて」の role は delete と ruleOff で .destructive

// Support/ScreenshotMode.swift（替）
enum RepeatShot: String, CaseIterable { case createWeekly = "create-weekly", editCustom = "edit-custom", endBefore = "end-before" }
```

---

## 3. しくみ

### 3.1 流れ

1. **開く**: `openEdit(eventId:)`（`CalendarRootScreen.swift:2489-2514`）が今の形で `EventDraft(detail:)` を作った後に、`draft.repeatNow = model.repeatNow(eventId: eventId)` を入れる（足す行はここだけ）。`model.repeatNow` は `service.repeatNow(eventId:)` で、`fetched[eventId]` の `recurrenceRules`・`startDate`・`isDetached`・`organizer`・`attendees`・`calendar.allowsContentModifications` を読み、`event repeat open …` を 1 行書く（§3.11）。作成（`openCreate`）は `RepeatNow()`（しない・open）のまま（`openCreate` は替えない）。
2. **シート**: `EventRepeatSection` が `repeatNow` を見せ、選びを `EventEditorForm` の repeat の状態に持つ。保存で `form.draft(calendarId:)` が `repeatEdit` を入れる（今と同じ選びなら `.keep`。`EventRepeat.normalized`）。
3. **問い**: `EventRepeat.ask(recurring: isRecurringEdit, edit:)` で出し分ける（§3.6）。答えの span は今の `EventEditorResult.save(_:span:eraseInk:)` で返す。
4. **書く**: `handleSubmit` は 1 字も替えない。`model.update(eventId:with:span:)`／`model.create(_:)` → `service.update`／`service.create` → `apply`（替えない）→ 書く前の守り（update だけ。§3.5）→ **`applyRepeat`（新）** → `store.save`。
5. **記録**: `service.create`・`update` の中で、保存が通れば `event repeat create|edit …`、投げるか守りで止めれば `event repeat fail …`（§3.11）。その後、同じ書き込みの `reload()` から `events load write …`、`EventWrites.run` から今の `event write <op> kind=<kind>` が出る（替えない）。

### 3.2 値の型（§2.1）

- 「しない」は `RepeatChoice(frequency: nil, end: .never)`。
- `RepeatShown.simple` は 6 つで表せる規則。`.custom` は表せない規則、または切り離された回で規則が読めない時。
- `RepeatLock` は、行を変えてよいか（`.open`）と、だめなわけ（§3.9）。
- `RepeatEdit.keep` は「規則に触らない」。新しい予定では「規則を付けない」と同じ（新しい `EKEvent` に規則は無い）。

### 3.3 形の読み（`EventRepeat.classify`）

6 つの形と見なす条件（**全部**を満たす時だけ `.simple`。ほかは `.custom`）:

1. 規則がちょうど 1 つ（`recurrenceRules?.count == 1`）。EventKit が規則を 1 つしか扱わない [D] EKCalendarItem.recurrenceRules。0 個（nil か空）なら、切り離された回でなければ `.none`。
2. 頻度と間隔: daily・1 → 毎日、weekly・1 → 毎週、weekly・2 → 2 週ごと、monthly・1 → 毎月、yearly・1 → 毎年。
3. 細かい欄: `daysOfTheWeek` は nil か「始まりの曜日 1 つ（weekNumber 0）」（weekly の時だけ）。`daysOfTheMonth` は nil か「始まりの日 1 つ」（monthly・yearly）。`monthsOfTheYear` は nil か「始まりの月 1 つ」（yearly）。`weeksOfTheYear`・`daysOfTheYear`・`setPositions` は nil か空。始まりはその回でなく系列の始まりを使えないので、開いた回の `startDate` の曜日・日・月で比べる【推定: 系列の回は同じ曜日・日・月に出るので同じ答えになる。P0-7・P0-17 で確かめる】。
4. 終わり: `recurrenceEnd` が nil → なし。`endDate` あり → 日付（端末の暦の DayKey）。`occurrenceCount > 0` → 回数（2〜999 の外なら `.custom`）。
5. `firstDayOfTheWeek`: **0 と 2 を同じに扱う**（どちらも形を変えない）。SDK のヘッダは、間隔が 2 以上の毎週では Calendar の仕組みが 2（月曜）を入れ、ほかは 0 になると書く【事実: iPhoneOS SDK の `EventKit.framework/Headers/EKRecurrenceRule.h:111-119`（:116）】。だから、てがきが作った「2 週ごと」は読み戻すと 2 になる見込みで、それを「カスタム」にしない。ほかの値（1・3〜7。ほかのアプリやサーバが入れた物）の時だけ、曜日が 1 つの 2 週ごとでも `.custom` にするかを P0-7・P0-17 の結果で決める（既定は `.simple` のまま。曜日が始まりの曜日 1 つなら、週の始まりで回の週は替わらない【推定: [R] の WKST の意味。notes の platform §2.1】）。

読み戻しの形（例: 「毎週」で保存すると `daysOfTheWeek` が始まりの曜日 1 つで返る【推定: `EKRecurrenceRule.h` の「簡単な形の規則でも配列に 1 つ入る」の注】）は P0-7 で確かめ、違えば**見た形だけ**を足す。ほかのアプリが作った規則の形は P0-17 で見る。

### 3.4 規則の組み立て（`EventRepeat.makeRule`）

- `EKRecurrenceRule(recurrenceWith: <頻度>, interval: <1 か 2>, end: <終わり>)` だけを使う（細かい欄は渡さない。EventKit は始まりから曜日・日・月を取る [D] Creating a recurring event）。
- 終わり: なし → `nil`。日付 → `EKRecurrenceEnd(end:)` に**その日の端末の暦での 23:59:59**（その日を含む。RFC 5545 の UNTIL もその時刻を含む [R]）【推定: P0-8 で、時刻つき・終日とも最後の日の回が残り、読み戻しが同じ DayKey になる事を見る】。回数 → `EKRecurrenceEnd(occurrenceCount: n)`。
- 守り: 間隔は 1 か 2 だけ、回数は 2〜999 だけ、日付は nil にならない（`count 0`・nil の日付は EventKit が例外を投げる [H] `EKRecurrenceEnd.h`【推定】）。どの入力でも組み立てで例外を出さない事をテスト `EventRepeatRuleTests` で見る。

### 3.5 書き込み（`EventKitService.applyRepeat` と create・update）

- `apply`（`EventKitService.swift:251-272`）は **1 字も替えない**。規則・時間帯・通知に触れないまま（0m-6）。
- `create`（:186-202）: `try Self.apply(draft, to: event, calendar: calendar)` の次の行に `Self.applyRepeat(draft.repeatEdit, to: event)`。保存は今の `store.save(event, span: .thisEvent, commit: true)`（:195）のまま【推定: 新しい予定に規則を付けて `.thisEvent` で保存すると系列ができる。P0-1】。
- `update`（:206-217）: `try Self.apply(draft, to: event, calendar: nil)` の次に、**書く前の守り**と `Self.applyRepeat(draft.repeatEdit, to: event)`。保存は `store.save(event, span: span.ekSpan, commit: true)` のまま。**保存が投げたら `event.rollback()` してから `EventWriteError.failed` を投げる**（新。書きかけの規則・題を `fetched` の物に残さない。今の `update` は巻き戻さない【事実: :211-216】。指の書き込みは既に巻き戻す :336-341）。
- **書く前の守り**（`EventRepeat.writeProblem`。`update` の中、`applyRepeat` の前）: `update` が読む `fetched[eventId]` は、O6（`EventSheetCheck.swift:24`）が店から読み直した物【事実: `EventKitService.swift:308-312` の `facts(eventId:)` が `fetched[eventId]` を替える】。その予定について:
  - 鍵（`service.repeatNow(eventId:)` の `lock`。**記録を書かない方**。`event repeat open` は書かない）が `.open` でないのに `.set` が来たら、書かずに止めて `EventWriteError.repeatChanged` を投げ、`event repeat fail code=lock` を書く（シートが行を無効にするので、ふつうは `.keep` しか来ない）。
  - 予定が今は繰り返し（`hasRecurrenceRules || isDetached`）なのに、`.set` を `.thisEvent` で書こうとしたら（シートを開いた時は繰り返しでなく、開いている間にほかの端末で繰り返しになった時。`CalendarRootScreen.swift:2495` の `recurring` は開いた時の値【事実】）、書かずに止めて `EventWriteError.repeatChanged` を投げ、`event repeat fail code=stale` を書く。P0-4 の道（規則を変えて `.thisEvent`）に入らないため。
  - 出す字は新しいキー `event.error.repeatChanged`（§7.1）。シートの下に今の誤りと同じ形で出て、シートは開いたまま（`handleSubmit` が投げを返す今の道）。
- `applyRepeat`: `.keep` → 何もしない。`.set(frequency: nil)` → `event.recurrenceRules = nil`。`.set(choice)` → `event.recurrenceRules = [makeRule(choice, start: event.startDate)]`（置き換え。`addRecurrenceRule` は使わない。規則は不変の型なので、変える時は置き換える [D]）。
- `delete`（:220-230）・`isRecurring`（:233-236）・`isEditable`（:239-241）・`copyFields`・指の書き込みは替えない。
- O6 はそのまま効く: `readAgainBeforeWrite` が `fetched[eventId]` を店から読み直した物に替えた後に `apply`・守り・`applyRepeat` が当たる。`.keep` なら、ほかの所で変わった規則を上書きしない。
- P0 で前の回が替わる・消える・重なる形が出た時は、§3.14 の作り（案 S・案 F）に替える。字だけの直しはしない（0m-32）。

### 3.6 問いの出し分け（`EventRepeat.ask`。シートの `save()` `EventEditorSheet.swift:385-406` が使う）

| 開き方 | 繰り返しの行 | 問い | span | 予定に起きる事【推定。P0 で確かめる】 |
| --- | --- | --- | --- | --- |
| 作成 | しない | 無し | nil（`create` は `.thisEvent`） | 1 回の予定（今と同じ） |
| 作成 | 6 つのどれか | 無し | nil（同上） | 系列ができる（P0-1） |
| 編集・繰り返しでない | 替えない | 無し | nil → `.thisEvent`（今と同じ） | 今と同じ |
| 編集・繰り返しでない | 6 つのどれか | 無し | nil → `.thisEvent` | その予定から系列が始まる（P0-2。`.futureEvents` が要ると分かったら、シートが `.futureEvents` を渡す。`handleSubmit` は `span ?? .thisEvent` なので替えずに済む） |
| 編集・繰り返し | 替えない（今と同じ選びに戻した時も） | 「この回だけ」「以降すべて」「キャンセル」（今の `.save`） | 選んだ物 | 今と同じ |
| 編集・繰り返し | ほかの選び・終わりを替えた | 「以降すべて」「キャンセル」だけ（新しい `.rule`） | `.futureEvents` | 最初の回なら系列の全部が新しい規則（P0-6）。途中の回なら、系列はその回の前で終わり、その回から新しい系列（前の回は前の規則のまま）（P0-3・P0-14・P0-15）。違えば §3.14 |
| 編集・繰り返し | 「しない」 | 「以降すべて」（**赤い字**、`.destructive`）「キャンセル」だけ（新しい `.ruleOff`） | `.futureEvents` | 途中の回なら、前の回は残り、その回は 1 回の予定、後の回は無くなる。最初の回なら系列が 1 回の予定になる（P0-5）。違えば §3.14 |
| 編集・「カスタム」 | 「カスタム」のまま | 「この回だけ」「以降すべて」「キャンセル」 | 選んだ物 | 規則は触らない（`.keep`） |
| 編集・「カスタム」 | 6 つか「しない」 | `.rule`／`.ruleOff` | `.futureEvents` | 上の 2 行と同じ（お尋ね 2 の既定。0m-9。P0-16） |
| 読み取り専用・招待・出席者あり・切り離された回 | 変えられない（無効） | 今と同じ（読み取り専用は保存なし） | 今と同じ | 規則は触らない |
| 削除 | — | 今と同じ（`EventEditorSheet.swift:408-418`） | 今と同じ | 今と同じ |

- 規則を変えた時に「この回だけ」を出さないわけ: EventKit で 1 回だけ別の規則は持てない。`.thisEvent` で規則を変えた時のふるまいは書かれていない [D] EKSpan（P0-4 で記録だけ取る。1.6 は使わない。§3.5 の守りでも止める）。0m-8。
- `.ruleOff` の「以降すべて」を赤い字（`.destructive`）にするわけ: 後の回を消す書き込みで、シートの保存には取り消しが無い。今の `RecurrenceScopeDialog.swift:14` が `.destructive` にするのは削除だけ【事実】なので、`role` の式を `kind == .delete || kind == .ruleOff` にする（`EventRepeatWiringTests` が字で見る。RQ19）。
- 新しい問いの字（§7.1）: 題は今の `recurrence.title`「繰り返しの予定です」、文は `recurrence.message.rule`「繰り返しを変えると、この回とその後の回が新しい繰り返しになります。前の回は今のままです。」／`recurrence.message.ruleOff`「繰り返しをやめると、この回の後の回は無くなります。前の回は今のままです。」、ボタンは今の `recurrence.futureEvents`「以降すべて」と `event.cancel`。P0-14 で後ろの切り離された回が置き換わると分かったら、`.rule` の文に一文を足す（§3.13 の P0-14 の行）。
- 問いの間に開いた予定がほかの所で消えたら、今の O6 の「予定が見つかりません…」になる（替えない）。ほかの所で繰り返しが変わったら §3.5 の守り。

### 3.7 シートの行（`EventRepeatSection`）

- 置き場: `sheetContent`（`EventEditorSheet.swift:161-249`）の `dateSection` の次、`calendarSection` の前（Apple の「カレンダー」のアプリと同じく、日時の下）。iPad・iPhone とも同じ。`userInterfaceIdiom` は使わない（idiom の lint の数を替えない）。
- 「繰り返し」: `Picker`（メニューの形）。並びは しない・毎日・毎週・2 週ごと・毎月・毎年。今の規則が「カスタム」の時だけ、いちばん上に「カスタム」を足す（選ぶと `.keep` に戻る）。
- 「終わり」: 繰り返しが 6 つのどれかの時だけ出る。`Picker`（なし・日付・回数）。
  - 日付: `DatePicker`（日だけ）。既定は始まりの日の 1 か月後（同じ日が無い月はその月の最後の日）。0m-12。範囲（`in:`）で前の日を選べなくはしない（保存の時に §3.8 の 2 で断る。単体テストで見る）。
  - 回数: `Stepper` と「N 回」の字（`L.plural("event.repeat.end.times", count: n, DateText.number(n, L.language))`。§7.1）。2〜999、既定 10。0m-12。
  - 「カスタム」の時は「終わり」を出さない。
- 注記（`.footnote`・`.secondary`。今の `event.recurringNote` と同じ見た目。どれを出すかは `EventRepeat.note`）:
  - 「カスタム」: 「ほかのアプリで作った繰り返しです。ここでは中身を変えられません。ほかの選びにすると、この回から後が置き換わります。」（お尋ね 2 でほかの道を選んだ時は後ろの文を外す）
  - 招待・出席者あり: 「招待のある予定の繰り返しは、ここでは変えられません。」
  - 切り離された回: 「この回は 1 回だけ変えてあるため、繰り返しはここでは変えられません。ほかの回を開いてください。」
  - 繰り返しの予定で回数を選んだ時: 「回数は、この回から数えます。」
- **今の注記の出し分け**（0m-21）: 今の `event.recurringNote`「繰り返しの予定です。保存・削除のときに「この回だけ」か「以降すべて」を選びます」（:184-190。`isRecurringEdit` なら今はいつも出る【事実】）は、繰り返しの行・終わりを**替えていない間**（`normalized` が `.keep`）だけ出す。替えている間は、代わりに新しい注記 `event.repeat.note.future`「繰り返しを変えた時は、保存のときに「以降すべて」だけを選べます。」を出す（同じ所・同じ見た目）。今の注記の字は 10 言語とも替えない。
- 無効: `fieldsDisabled`（`EventEditorSheet.swift:122`。読み取り専用か保存中）か `repeatNow.lock != .open`。
- 選びを替えても、終日・開始・終了は替えない（長さの確かめは保存の時。§3.8）。

### 3.8 保存の前の確かめ（`EventEditorForm.draft` → `EventRepeat.check`）

順は、今の確かめ（題・日時。`EventEditorForm.swift:93-114`）の後:

1. **長すぎ**（`EventFormError.repeatTooLong`、新しいキー `event.error.repeatTooLong`「予定が長すぎて、この繰り返しにできません。」）: 終日は日数、時刻つきは終了−開始が、間より長い時。間は 毎日 1 日・毎週 7 日・2 週ごと 14 日・毎月 28 日・毎年 365 日（短い側に取る）。EventKit も `EKErrorDurationGreaterThanRecurrence` で断る [H] `EKError.h`【推定: 終日の `endDate` は最後の日の 23:59:59（`EventKitService.swift:262-268`）なので 1 日の終日は「毎日」で通る。P0-12】。
2. **終わりの日が始まりより前**（`EventFormError.repeatEndBeforeStart`、`event.error.repeatEndBeforeStart`「終わりの日は、始まりの日と同じかその後にしてください。」）。
3. 回数は `Stepper` の範囲で 2〜999 の外にならない（確かめの誤りは作らない）。
- 誤りは「繰り返し」の節の下に赤い字（`dateError` と同じ形）。保存しない。
- EventKit の側の断り（カレンダーごとの制限の文など [S]）は、今のとおり `EventWriteError.failed(localizedDescription)` でシートの下に出る（`Sources/TegakiCalendar/Calendar/EventDraft.swift:60-82`）。

### 3.9 鍵（`RepeatLock`。`service.repeatNow` が決める）

| 鍵 | 条件（上から先に当たった物） | 行 |
| --- | --- | --- |
| `.readOnly` | `calendar.allowsContentModifications == false`（シートは `.readOnly` で開く） | 見せるだけ |
| `.invitation` | `organizer` があり `isCurrentUser` でない（`EventKitService.swift:409-414` と同じ読み） | 見せるだけ |
| `.attendees` | 出席者が 1 人以上（`EventKitService.swift:424` と同じ読み） | 見せるだけ |
| `.detached` | `isDetached`（指などで 1 回だけ変えた回） | 見せるだけ（規則が読めれば 6 つで、読めなければ「カスタム」で見せる。P0-11） |
| `.open` | ほか | 変えられる |

- わけ: 招待の繰り返しは出席者の側で変えても意味が無く、EventKit にも「“繰り返し”フィールドは変更できません。」の字がある [S]。出席者のある予定で規則を変えると、サーバによっては相手に知らせが届く【推定】。切り離された回から「以降すべて」で規則を変えると、その回の変化も後の全部に及ぶ [D] TN3132。0m-10。
- 案 F（§3.14）を取った時だけ、`.notFirst`（系列の最初の回でない。見せるだけ）を `.detached` の次に足す。

### 3.10 保存の後

- `handleSubmit`・知らせ（「予定を登録しました」「予定を更新しました」）・`reload()` は今のまま。
- 途中の回で系列が分かれた時、後ろの回の `calendarItemIdentifier` が替わりうる【未確認: P0-3】。id は `calendarItemIdentifier@<回の秒>`（`EventKitService.swift:499-505`）。シートは閉じた後で、取り消しの枠は `editorAnswered` が書き込みの前に捨てる（`CalendarRootScreen.swift:2520`）ので、古い id を指す物は残らない【推定】。
- 規則を付けると回が一度に増える（例: 毎日・なし）。年のページは終日だけを読む（`EventStoreModel.swift:172` の `allDayOnly: kind == .year`【事実】）。重さは今の「カレンダー」のアプリで作った繰り返しと同じ【推定】。

### 3.11 記録の行（`EventRepeatLog`。TestFlight と審査の版で、live の時だけ）

- 門: `EventFetchLog` と同じ（`EventFetchPacer.isLive` かつ `SyncTimeLog.isEnabled`。`EventFetchLog.swift:29`）。写真モード・XCTest・App Store の版では書かない。
- 書く口: `SyncTimeLog.noteEvent(_:)`（`Sources/TegakiCalendar/Sync/SyncTimeLog.swift:63`）。行は `event` で始まるので予定の部屋（200 行、`SyncTimeLog.swift:34`・:307・:315-318）に入る。
- 形（ASCII だけ。題・id・`@`・日付・カレンダーの名前を書かない。`EventFetchLog.swift:12-13` の決まりと同じ）:
  - `event repeat open shown=<shape> lock=<open|readonly|invite|guests|detached>`（既にある予定のシートを開いた時。**書くのは `EventStoreModel.repeatNow(eventId:)` の 1 か所だけ**。`openEdit` だけが呼ぶので、開くたびに 1 行。`service.update` の守りは記録を書かない `service.repeatNow` を使う）
  - `event repeat <create|edit> was=<shape> set=<keep|shape> span=<this|future>`（保存が通った時。`create` の `was` は `none`）
  - `event repeat fail code=<EKErrorCode の数|lock|stale|other>`（`create`・`update` が投げた時と、§3.5 の守りで止めた時）
  - `<shape>` ＝ `none`・`daily`・`weekly`・`weekly2`・`monthly`・`yearly`・`custom` に、6 つの時だけ `-never`・`-until`・`-count<n>` を付ける（例 `weekly-count3`）。日付の値は書かない。
- **並び**（読みの決まり）: 1 つの書き込みは、`event repeat <create|edit> …` → 同じ書き込みの `events load write n=… …` → `event write <op> kind=<kind>` の **3 行**で出る。わけ: `EventWrites.run` は `expectLoad(.write)` → 書き込み（`model.create`／`update` の中の `service` の保存と `reload()`）→ `log.wrote` の順（`EventFetchPacer.swift:413-422`）で、`reload()` は `defer` で `revision` を進め（`EventStoreModel.swift:138-139`）、その `sink`（`EventFetchLog.swift:146-149`）が 3 秒以内の tag の `events load write` の行をその場で書く（`EventFetchLog.swift:326-330`。同じ形の行は `Tests/TegakiCalendarTests/EventFetchLogTests.swift:206`）【事実】。
- 例: `event repeat edit was=weekly-until set=weekly2-until span=future` → `events load write n=12 +0 -0`（数は開いていたページしだい）→ `event write edit kind=icloud`。
- `WriteOp`・`writeLine` には足さない（凍結の形。§2）。

### 3.12 写真モード

- 書き込みは今のとおり何もしない（`EventStoreModel.swift:258-260`・:265-267）。`model.repeatNow` は見本（どれも繰り返さない）で `RepeatNow()`。
- 新しい引数 `--screenshot-repeat <create-weekly|edit-custom|end-before>`（`ScreenshotMode.swift:231-236` の `--screenshot-settings-section` と同じ形で、`Sheet` の 11 個に足さない）:
  - `create-weekly`: 作成のシートの初めの選びを 毎週・回数 10 にする。**読む所は `EventEditorSheet` の init**（mode が `.create` の時に `ScreenshotMode.current` を読む。`HolidaySettingsSection.swift:13` と同じ読み方）。`openCreate` は替えない（`EventFetchWiringTests.swift:135-137` が終わりの字を読む）。
  - `end-before`: 作成のシートの初めの選びを 毎週・終わり 日付 ＝ 始まりの日の前の日にする（UI テスト 2 だけが使う。写真は撮らない）。読む所は `create-weekly` と同じ。
  - `edit-custom`: 編集のシート（`demo-3`、`ScreenshotMode.swift:782`）の `repeatNow` を `.custom`・`.open` にする（`model.repeatNow` の写真モードの枝。見本の本は替えない）。
- **edit-custom は見せ方を見る写真だけ**: 写真モードの `isRecurring` はいつも false（`EventStoreModel.swift:353-355`【事実】）なので、そのシートは「カスタム」と出ても繰り返しの編集でない（今の注記も保存の問いも出ない）。保存の問いは単体（`EventRepeatAskTests`）と P0・§9 の行 8 で見る。
- 引数の無い写真（J-4 の 11 枚、Duo、店の写真）は、行が「しない」で出るだけ（§6.3）。

### 3.13 P0（EventKit の試し。D1 のまとめの前。手元だけ）

- 場: リードの手元の**使い捨ての**シミュレータ（iOS 27.2 か手元の新しい物。カレンダーの許可を与え、ローカルのカレンダーだけ）で、手元の作業の木（`r16-w-p0`。push しない）の試しのテスト `RepeatProbeTests`（取り込まない）を回す。前例: 1.5.1 の 12/14〜16 の手元の測り（`docs/R1_5_1.md:3430-3448`）。**CI の代わり道は使わない**（0m-33）。手元で回せない時は止めて、契約を直してから CI に段を足す（その時は速い道の名前 `r16-q-p0` で、許可を与える段はその枝だけ。単体のホスト（`build.yml:522` の `-destination` の台）には与えない。0m-18）。
- 結果は `docs/R1_6.md` の P0 の節に、予定の題・id を書かない形で写す。iCloud・Exchange・ほかの CalDAV のふるまいは、ここでは見られない（§12.1。iCloud は §9 で本人の端末で見る）。

| # | 試し | 見込み | 違った時（前もって決める） |
| --- | --- | --- | --- |
| P0-1 | 新しい予定に毎週・回数 3 を付け `.thisEvent` で保存 | 3 回の系列 | `create` が規則のある時だけ `.futureEvents` で保存する（`create` の 1 行。0m-6 の中） |
| P0-2 | 繰り返しでない予定に毎月を付け `.thisEvent` で保存 | その日からの系列 | シートがその時 `.futureEvents` を渡す（§3.6） |
| P0-3 | 毎週の 3 回目で 2 週ごとにして `.futureEvents` | 1・2 回目は前のまま、3 回目から 2 週ごと。後ろの `calendarItemIdentifier` を記録 | 前の回が替わる・消える・重なるなら §3.14（案 S → 案 F）。字だけの直しはしない |
| P0-4 | 同じく `.thisEvent` | 無視か誤り | 記録だけ（1.6 は使わない。§3.5 の守り） |
| P0-5 | 毎日の 4 回目で `recurrenceRules = nil`・`.futureEvents` | 1〜3 回目は残り、4 回目は 1 回、5 回目から無い | 前の回が替わる・消えるなら §3.14 |
| P0-6 | 最初の回で毎日→毎週・`.futureEvents` | 系列の全部が毎週 | 違えば止める（案 F も成り立たないので、契約を直して本人に伺う） |
| P0-7 | 6 つ×終わり 3 つを保存して読み戻し `classify` | 全部が同じ選びに戻る。2 週ごとの読み戻しは `firstDayOfTheWeek` ＝ 2（`EKRecurrenceRule.h:116`）、ほかは 0 | 見た形だけを `classify` に足す（§3.3） |
| P0-8 | 日付の終わり（時刻つき・終日）の読み戻しと、最後の日の回 | 最後の日の回が残り、同じ DayKey に戻る | 組み立ての時刻を直す（その日の 0:00 か次の日の 0:00−1 秒）。テストの値もそれに合わせる |
| P0-9 | 1/31 の毎月、2/29 の毎年（ローカル） | 31 日の無い月・平年は出ない（[R] §3.3.10 の考え） | アプリは何もしない。SUPPORT の一文の字を合わせる（§7.4） |
| P0-10 | 新しい `EKEvent` の `timeZone`（時刻つき・終日） | 時刻つきは端末の時間帯、終日は nil | 記録だけ（1.0 からの今のふるまい） |
| P0-11 | 切り離された回の `recurrenceRules` | 系列の規則か nil | どちらでも `.detached`。見せ方だけ（§3.9） |
| P0-12 | 2 日の終日を毎日、7 日の終日を毎週 | 前は誤り（`EKErrorDurationGreaterThanRecurrence`）、後は通る | アプリの間の日数を合わせる（§3.8） |
| P0-13 | 回数 5 の系列の 3 回目で題だけ替え `.futureEvents`（今のふるまい） | 分かれた後の回数の扱いを記録 | 記録だけ（SUPPORT の一文の材料） |
| P0-14 | 毎日・終わりなしの 6 回目を、時刻を 1 時間動かし題も替えて `.thisEvent` で保存（切り離された回）。その後 3 回目で 2 週ごとにして `.futureEvents`。もう 1 つの同じ系列で、3 回目で「しない」（`nil`）・`.futureEvents` | 1・2 回目は前のまま。6 回目の時刻・題・有無を記録（残る・消える・新しい規則に合わせて替わる、のどれか） | 前の回が替わるなら §3.14。6 回目が消えるか中身を失うなら、`.rule`・`.ruleOff` の文に「この回の後で 1 回だけ変えた回も、新しい繰り返しに合わせて置き換わります（「しない」なら無くなります）」を足し、確認ページで本人に伺う（新しいお尋ね。既定はその文で出す）。6 回目が残るなら、SUPPORT に一文 |
| P0-15 | 毎日・回数 10 の 4 回目で毎週（回数 10 のまま）にして `.futureEvents` | 1〜3 回目だけが前の系列に残り、前の系列が 4 回目より後に回を作らない。4 回目から毎週 10 回 | 前の系列が 4 回目より後に回を作る（新しい系列と重なる）か、1〜3 回目が替わるなら §3.14 |
| P0-16 | 2 日ごと（daily・interval 2。「カスタム」）の系列の 3 回目で毎週にして `.futureEvents`。もう 1 つの同じ系列で、3 回目で「しない」・`.futureEvents` | 1・2 回目は 2 日ごとのまま残り、3 回目から毎週（「しない」なら 3 回目だけ残り後は無い） | 前の回が替わる・消えるなら §3.14。お尋ね 2 の既定の文（§0.3）が合っているかもここで見る |
| P0-17 | シミュレータの「カレンダー」のアプリで、毎日・毎週・隔週・毎月・毎年と、終わり（なし・日付・あれば回数）の予定を作り、試しのテストで読んで `classify` | てがきの 6 つと同じ選びになる（余計な欄・`firstDayOfTheWeek` で「カスタム」にならない） | 見た形だけを `classify` に足す（§3.3）。字（「カスタム」の押す所・回数の終わりの字）は §9 の行 8 と確認ページへ |
| P0-3S・P0-5S | （P0-3・P0-5・P0-14・P0-15・P0-16 のどれかが §3.14 に当たった時だけ）案 S の 2 つの書き込みで同じ試し | 前の回が今のまま、開いた回から新しい規則、間の回が消えない・重ならない | 案 S も崩れたら案 F（§3.14） |

- P0 のどれかが「止める」か §3.14 に当たったら、D1 のまとめ（`r16-w-all` → `r16`）の前に契約を直す（版を上げる。§8.5）。

### 3.14 前の回が替わる時の作り（P0 で決める。前もって書く。0m-32）

- **決まり**: P0-3・P0-5・P0-14・P0-15・P0-16 のどれかで、開いた回より前の回が替わる・消える、または前の系列が開いた回より後に回を作る（新しい系列と重なる）形が出たら、**問いの字だけを直して出す事はしない**（途中の回から規則を変える・やめると過去の回まで置き換わるふるまいを、字だけで出す事になるため。シートの保存には取り消しも無い）。次の順で作りを替え、契約を直してから D1 のまとめに進む。
- **案 S（系列を手で分ける。§0.1 の約束をそのまま守る）**: 途中の回 k で規則を変える・やめる時、1 つの保存の代わりに次の 2 つを `commit: false` で書き、最後に `store.commit()`。どちらかが投げたら `store.reset()` で書きかけを捨て【推定: `EKEventStore.reset()` は commit していない変更を捨てる。P0-3S で見る】、`EventWriteError.failed` を投げる。
  1. 系列の元の予定（`store.calendarItem(withIdentifier:)` で読む、最初の回）の規則を、同じ頻度・間隔で終わりを「k の前の日」（日付の終わり。§3.4 と同じ 23:59:59）にした規則に置き換え、`.futureEvents` で保存。
  2. k の中身（題・時刻・場所・メモ・URL・カレンダー。`apply` と同じ欄）を写した新しい予定を作り、新しい規則（「しない」なら規則なし）を付けて保存。
  - k より後の切り離された回の行方は P0-14 と同じく見る。k から後の回の id は新しい予定の物に替わる（§3.10 と同じく、シートは閉じた後）。
  - 記録は `event repeat edit … span=future split=1`（`split` は案 S の時だけ）。テスト・変異（RQ）を足す。
- **案 F（最初の回でだけ変えられる）**: 案 S も P0-3S・P0-5S で崩れたら。途中の回では繰り返しの行を見せるだけにする（鍵 `.notFirst`、注記 `event.repeat.note.notFirst`「繰り返しは、最初の回を開いて変えてください。」。k ＝ 25）。最初の回の `.futureEvents` は系列の全部を替える（P0-6）。
  - §0.1 の表の 2 行（「繰り返しの選びや終わりを変える」「『しない』に変える」）の約束が替わるので、確認ページで本人に**新しいお尋ね**として伺う（既定: 案 F で出す。ほかの道: 1.6 では既にある繰り返しの予定の規則は変えず、作る時と、繰り返しでない予定に付ける時だけにする）。「この内容で入れてよい」はその答えを含めていただく。
- どちらを取っても、§0.1・§3.6・§5.4〜§5.7・§7・§9 と V の宣言を同じ版で直す（§13 の版を上げる）。

---

## 4. データ互換

| # | 物 | 1.6 で | 守り |
| --- | --- | --- | --- |
| K-1 | 手書きのデータ（`Persistence/InkPageStore.swift`・`Sync/InkPageRecord.swift`・Ink の 8 ファイルほか） | 替えない | `DATA_1_1` 20 行・Compat10 `FROZEN.sha256` 11 行が今のまま OK |
| K-2 | 同期のしくみ（`Sources/TegakiCalendar/Sync/`） | 替えない | 同期の繰り返し 5,600（13 クラス）が今と同じ |
| K-3 | 保存の形（ファイル・CloudKit のレコード・UserDefaults の鍵） | 足さない（最後に選んだ繰り返しも覚えない） | 新しい鍵 0 を D1 の見直しで grep |
| K-4 | EventKit に書く物 | 規則は、シートで選んだ時だけ、鍵が `.open` の予定にだけ書く。`.keep` では触らない。読み直した予定が繰り返しなのに `.thisEvent` で規則を書かない | §5.4 の `EventRepeatApplyTests`・`EventRepeatAskTests`（`writeProblem`）・`EventRepeatWiringTests` |
| K-5 | 1.5.1 以前の端末との行き来 | 1.6 で作った系列は、1.5.1 では今の繰り返しの予定として出て、題などは「この回だけ／以降すべて」で直せる | 1.5.1 のコードは規則を書かないので壊さない【推定】 |
| K-6 | ほかのアプリとの行き来 | 規則は標準の `EKRecurrenceRule` 1 つ。「カスタム」は `.keep` で残る | §9 の行 8、P0-17 |
| K-7 | 記録の部屋 | 予定の部屋（200 行）に新しい行が入る。部屋の大きさは替えない | `EventRepeatLogTests` |
| K-8 | compat-v1.0 | 替えない | 131 が今と同じ |

---

## 5. テスト

### 5.1 凍結（1 字も直さない。落ちたらコードを直す。直せなければ止めて契約を先に直す。C151:556-559）

| 表 | 行 | build.yml の段 |
| --- | --- | --- |
| `tools/span/TESTS_1_2_3.sha256` | 8 | :290 付近 |
| `TESTS_1_3` | 29 | :296 付近 |
| `TESTS_1_4_1` | 16 | :302 |
| `TESTS_1_4_2` | 15 | :308 |
| `TESTS_1_4_3` | 19 | :314 |
| `TESTS_1_4_4` | 7 | :320 |
| `TESTS_1_4_5` | 12 | :326 |
| `TESTS_1_5` | 17 | :332 |
| `FIXTURES_1_3`・`FIXTURES_1_4_3` | 37・9 | :338・:354 付近 |
| Compat10 `FROZEN.sha256` | 11 | :233 付近 |
| `DATA_1_1` | 20 | :284 |
| **今の合計** | **200（12 段）**【事実: `wc -l` の合計】 | |
| **新** `TESTS_1_5_1`（D0。0m-20） | 9 | 「1.5.1 tests frozen (1.6)」を 1.5 の段（:332-335）の後に |
| **1.6 の合計** | **209（13 段）**【推定: 9 ファイルを 1 行ずつ】 | |

- `TESTS_1_5_1` の 9 ファイル（`Tests/TegakiCalendarTests/`）: `EventFetchLogTests`・`EventFetchPacerTests`・`EventFetchWiringTests`・`EventReloadDuringFingerTests`・`EventSheetCheckTests`・`InkFirstDrawingTests`・`InkTraceLimitTests`・`SettingsSyncNoteTests`・`SyncTimeLogRoomsTests`（`git diff --name-status 5b15f0f 6e5cc15 -- Tests` の新しいファイル。D0 で C が同じ命令で確かめる）。
- `DATA_1_1` は作り直さない（`InkCanvasView.swift` ほか手書きのコードを替えない）。

### 5.2 凍結のテストが 1.6 の形を縛る所と、避け方

| # | 縛り（出典） | 1.6 の形 |
| --- | --- | --- |
| F-1 | `EventDetail` を 13 ラベルで作り `model.detail` と `==`（`EventStoreModelSpanTests.swift:44-75`、`TESTS_1_3`） | `EventDetail` に足さない。規則は `openEdit` で `draft.repeatNow` に別に入れる |
| F-2 | `EventDraft(range:calendarId:)`・`EventDraft(allDay:start:end:calendarId:)`（`EventDragControllerTests.swift:1436`、`EventStoreModelMoveTests.swift:205`、`TESTS_1_5`） | 既定値つきの項目を足すだけ。init は替えない。既定どうしは `==` |
| F-3 | `EventEditorRequest(mode:draft:calendars:snapshot:inkIds:pageId:)`、`EventEditorMode`・`EventEditorResult` の case（`EventDragControllerTests.swift:1434-1459`） | 替えない。規則は `EventDraft` の中で運ぶ |
| F-4 | `ScreenshotMode.Sheet` 11 個（`ScreenshotModeTests.swift:302-303`、`TESTS_1_2_3`） | 別の引数 `--screenshot-repeat`（§3.12） |
| F-5 | 見本の月 26 件・`DemoEventBook` は繰り返さない（`DemoEventBookTests.swift:233-240` ほか） | 見本を替えない |
| F-6 | `GatedAction` 19（`CalendarRootScreenTests.swift:72-80`） | 門を足さない |
| F-7 | 複製は規則を写さない（`EventKitServiceMoveTests.swift:63-90`） | `copyFields` を替えない |
| F-8 | 指は `.thisEvent`（`EventMoveRulesTests`・`EventDragControllerTests`・`AllDayBandMenuTests`） | 替えない |
| F-9 | 単体のホストに許可が無い前提の飛ばし 2（`EventKitServiceMoveTests.swift:206` ほか） | 許可を与えない。本物の EventKit は P0 だけ |
| F-10 | （新しく凍結）`handleSubmit` の 3 行と `EventWrites.sheet(` 3 回、`openCreate` の終わりの字（`EventFetchWiringTests.swift:116-146`） | `handleSubmit`・`openCreate` を替えない。span はシートが決める。作成の写真モードの引数はシートの init で読む |
| F-11 | （新しく凍結）`EventStoreModel.update`・`delete` の字の並び（`EventSheetCheckTests.swift:64-104`） | 替えない。規則は `draft` の中で `service.update` へ |
| F-12 | （新しく凍結）`WriteOp` 7・`writeLine` の形（`EventFetchLogTests.swift:212-224`）、`EventWrites.run` を呼んで出た行（:230-241） | 新しい行は別のファイル・別の字（`event repeat`）。`EventWrites` を替えない |
| F-13 | `EventFacts` の memberwise init（`DemoEventBookTests.swift:237-240`） | 足さない |

- `TESTS_1_5` に、作成・編集のシートの字の並びを読むテストは無い【事実: grep。`EventEditorSheet.swift`・`EventEditorForm.swift`・`RecurrenceScopeDialog.swift`・`openEdit` を字で読むテストは 0 件】。

### 5.3 守り（凍結でないが、1.6 で替えない数と字）

- J-4 の写真のうち宣言の所の外（§6.3）、店の写真（§7.6）。
- 「保存」「キャンセル」「予定を追加」「予定を編集」の字。
- `EventKitService.apply` の本体（`EventRepeatWiringTests` が字で 1.5.1 と同じ事を見る。0m-6）。

### 5.4 新しい単体テスト（新しいファイル。凍結でない。前の版のテストのファイルは替えない）

| 役 | ファイル | テスト（少なくとも） | 捕まえる変異 |
| --- | --- | --- | --- |
| Y | `EventRepeatRuleTests.swift` | 6 つ×終わり 3 つを `makeRule` → 保存しない `EKEvent(eventStore:)` に入れて `classify` で同じ選びに戻る（許可なしで動く前例: `EventKitServiceMoveTests.swift:63-67`）。2 週ごとは interval 2。日付はその日の 23:59:59。回数は 2〜999。どの入力でも例外が出ない。「しない」は nil | RQ1・RQ2・RQ3 |
| Y | `EventRepeatClassifyTests.swift` | 規則 2 つ・interval 3・曜日 2 つ・`setPositions`・`daysOfTheYear`・回数 1000 は `.custom`。規則なし＋切り離し は `.custom`。曜日が始まりの曜日 1 つなら毎週。`firstDayOfTheWeek` 0 と 2 の 2 週ごとは同じ `.simple` | RQ4・RQ5 |
| Y | `EventRepeatApplyTests.swift` | `applyRepeat(.keep)` は前からある規則（カスタムも）を 1 つも替えない。`.set` は `[rule]` に置き換える。`.set(しない)` は nil。`apply` だけでは規則が替わらない | RQ6・RQ7 |
| S | `EventRepeatAskTests.swift` | §3.6 の表の全部の行（`ask`・`normalized`）。今と同じ選びは `.keep`。カスタムのままは `.keep`。`writeProblem` の 4 つの形（繰り返しなのに `.set`＋`.thisEvent` → `.repeatChanged`、鍵が `.open` でなく `.set` → `.repeatChanged`、`.keep` はいつも nil、繰り返しで `.set`＋`.futureEvents`・`.open` は nil） | RQ8・RQ9・RQ10・RQ18 |
| S | `EventRepeatFormTests.swift` | 長すぎ（終日 2 日×毎日は誤り、7 日×毎週は通る、時刻つき 25 時間×毎日は誤り）、終わりの日が前は誤り、既定（終わり なし・日付 1 か月後・回数 10）、`draft(calendarId:)` が `repeatEdit` を渡す。今の確かめが先。`note` の選び（替えていない間は今の注記、替えている間は `event.repeat.note.future`） | RQ11・RQ12 |
| Z | `EventRepeatLogTests.swift` | 行の形、ASCII だけ、`@`・題・id・日付が無い、`SyncTimeLog.isEventLine` が真、門が閉じていれば書かない、`event write` の行の形は替わらない。`EventWrites.run` の中の書き込みが `event repeat edit …` を書くと、出る並びは `event repeat edit …` → `event write edit …`（間の `events load write` はモデルの `reload` の物なので、ここでは出ない） | RQ13・RQ14 |
| S | `EventRepeatWiringTests.swift` | 字で読む: `openEdit` に `model.repeatNow(eventId:` が 1 回、`EventRepeatLog.opened(` は `EventStoreModel.swift` に 1 回・`EventKitService.swift` に 0 回、`create`・`update` に `applyRepeat(` が 1 回ずつで `apply(` の後、`update` に `writeProblem(` が `applyRepeat(` の前、`apply` の本体が 1.5.1 の字と同じ、`update` の失敗の枝に `rollback()`、`handleSubmit`・`openCreate` に `repeat` の字が 0、`RecurrenceScopeDialog.swift` の `.destructive` の式に `.ruleOff` | RQ15・RQ16・RQ19・RQ20 |
| U | （`ScreenshotModeTests` は替えず）`EventRepeatShotsTests.swift` | `--screenshot-repeat` の 3 つの値の読み、知らない値と引数なしは nil（`RepeatNow()`） | RQ17 |

- 合わせて N_u 本（D1 で数え、V の宣言で書く）。全部のクラスを速い道の組（`build.yml:505-507` の `CLASSES=` の正規表現）に名前で足す（D0 の c2。まだ無いクラスは走らないので D0 の数は替わらない。C151 の §5.4 と同じ扱い）。
- §3.14 の案 S・案 F を取った時は、その形のテストと RQ を足す（契約の版を上げる）。

### 5.5 UI テスト（iPhone の UI のジョブ。写真モード。0k-41 のやり直し 1 回の中）

- `RepeatSheetUITests.swift`（新、3 本。凍結でない）。メニューの `Picker` と `DatePicker` は動かさない（今の UI テストは `DatePicker`・`pickers`・`steppers` を一度も動かしていない【事実: `Tests/TegakiCalendarUITests` に `datePickers`・`DatePicker`・`pickerWheels` は 0 件】。新しく揺れやすい操作を V に入れない）。選びは引数で入れ、見るのは字と「保存」「キャンセル」だけ:
  1. `--screenshot-sheet create --screenshot-repeat create-weekly`: 「繰り返し」「毎週」「終わり」「回数」「10 回」の字がある → 「保存」でシートが閉じる（写真モードなので書かない）。
  2. `--screenshot-sheet create --screenshot-repeat end-before`: 「保存」→ 赤い字（`event.error.repeatEndBeforeStart`）が出る → 閉じない → 「キャンセル」で閉じる。
  3. `--screenshot-sheet edit --screenshot-repeat edit-custom`: 「カスタム」と注記が出て、「終わり」の行が無い（見せ方だけ。§3.12）。
- メニューの選び・`Stepper`・`DatePicker` の働きは、`EventEditorForm` の単体テストと §9 の本人の行で見る。
- UI の数は 117（飛ばし 42）＋3 ＝ **120（飛ばし 42）**【推定】。
- 写真モードでは書かないので、EventKit に入った結果は UI テストで見ない（P0・§9・記録で見る）。

### 5.6 そのまま通す数（V の宣言の式。1.5.1 の V5 run 49923131224 が元。`docs/R1_5_1.md:3925-3960`）

- **V の宣言は、V5 の宣言（R151:3449-3898、sha256 `f8488eb3…`）の閉じた一覧を項目ごとに写し、1.6 の数だけを替える**（止め A〜F・T2・T3・T4・L73 の must 1、名で決めた組、残りのケースの数え方、緩め (5)(6)(7)。0m-31）。写さない項目は、宣言の中に名前とわけを書く。下の表は、その数の元。

| 項目 | 1.5.1 の V5 | 1.6 の宣言 |
| --- | --- | --- |
| 単体 | 1,447（飛ばし 2、131 クラス）、落ち 0 | 1,447＋N_u（飛ばし 2、131＋8 クラス） |
| 速い道 | 1,040（100 クラス） | 1,040＋N_u（108 クラス）【推定: §5.4 の 8 クラスを全部足す】 |
| 同期の繰り返し | 5,600（13 クラス）、段は 30 分まで | 同じ |
| KitChecks・Kit | 43,134（閾値 43,084）・369 | 同じ（0m-19） |
| 凍結 | 200（12 段） | **209（13 段）** |
| lint | L-1 165・L-2 551・L-6 4,788・idiom 95 ファイル 0 件 | L-1 165＋3（Swift の新しいファイル）・L-2 551＋k・L-6 4,788＋9k（k ＝ 24 の見込み。§7.1。複数形の組の数え方は D2 の前に lint で確かめ、宣言に数で書く）・idiom 95＋3 ファイル 0 件 |
| build.yml | 315,182 B（警告 0・error 0） | 330,000 以下（警告 0・error 0） |
| UI（iPhone） | 117（飛ばし 42、名前で） | 120（飛ばし 42） |
| iPhone の予定の指 | 12（10 passed・2 skipped） | 同じ |
| iPad 13 の予定の指 | 12（11 passed・1 skipped・0 failed、attempt 2 で通った物 0） | 同じ |
| iPad 13 のパレット | 6（飛ばし 1） | 同じ |
| `EventShotsUITests` | 4 passed、2 台とも「Executed 2 tests, with 0 failures」、写真 10 | 同じ |
| `LanguageUITests`（L39） | passed、memo の紙の 11 行が placed=true・footnote-shown=true、段の中の撮り直し 0、`LanguageUITests.swift:545`・「Failed to get matching snapshot」0 | 同じ |
| 背の高い年 | 4 台とも「pk=31 ink=31 settled, pk=31 ink=31 after the photo」、30 秒の写真がそろう | 同じ |
| 関門 2 | 3 本（BT:10222・11297・11607 の形） | 同じ |
| アイランド（0k-56） | 「island check:」5・「island count:」5、n はどれも 0、撮り直しの行なし | 同じ |
| pk・ink | 出る所は全部等しく、「?」0 | 同じ |
| 0k-42 の押しの長さ | 日曜の最初の押し iPhone 2,316 ms 以上・iPad 2,140 ms 以上、`:892`・`:365` は 0 | 同じ |
| compat | 131 | 同じ |
| 写真 | J-4 77、blank 43、memo 16＋PDF 1、span-app 64＋PDF 1、palette 33、language 60、l10n 80、XCUI 17、span-my 46＋PDF 1、fixed-rows 8＋PDF 1、event shots 10 | 同じ＋**repeat 12**（§6.1。J-4 の 2 枚と版の字は宣言の所） |
| 関門 3 | 等倍 36、状態の行 71、paperArea 14、見出しの部屋 UI 8／Blank 10、帯 22 | 同じ |
| 手書きの写真の欠け | 残りのケース 0（415 枚）・Duo 0（428 枚） | L75 の (4) の形（残りのケース 1 つまで、その撮り直しがそろう時だけ。0m-29） |
| Duo | DuoLayoutUITests 5（4＋飛ばし 1）、写真 16 | 同じ。`outer-portrait-month-sheet-create.png` は宣言の所 |

- 宣言は V の run の前に `docs/R1_6.md` へ docs だけの commit（`[skip ci]`）で入れ、結果を見てから替えない（C151 の決まり、`docs/R1_5_1.md:3450` 以下の形）。V の commit 自身の説明には skip の印を書かない。

### 5.7 変異（`r16-q-m1`。取り込まない。D1c）

- 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。**落ちたテストが表とちょうど同じなら ○**。`m1-expected.tsv` には**変異の枝で走る単体テストだけ**を書く（`r16-q-m1` は Build and test（単体の全部のクラス。`build.yml:502-503`）＋ compat で、UI テストは走らない: UI のジョブの if は `r16-q-` を外し、m1 の例外が無い（`build.yml:1440`）。単体の段は `-skip-testing:TegakiCalendarUITests`（`build.yml:524`））。
- **表を書く前の手順（C151 §5.7 の (1)〜(4) と同じ。手元で回すのは必須）**: (1) 下の表の「落ちるはずの物」を `grep -rn` で洗い出して足す。(2) 手元の Mac Catalyst（1.5 と同じ道。`docs/R1_5.md:333`）で変異を 1 つずつ回し、**表に書いたのに落ちないテストは外し、落ちたのに表に無いテストは足す**（どちらも `docs/R1_6.md` にわけを書く）。(3) 「落ちうる」を表に残したまま run しない。(4) 落ちるはずのテストが手元で 1 つも落ちない変異は、テストを足すか変異の場所を直す（リードが決める）。
- UI テストの側（RQ12 の UI テスト 2、RQ17 の UI テスト 3）は `m1-expected.tsv` に入れない。手元のシミュレータで 1 つずつ確かめられた時だけ、その記録を `docs/R1_6.md` に書く（必須でない。捕まえるのは単体の側）。
- 全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは表の頭に書いて受け入れる（C151 §5.7）。

| 変異 | 中身 | 落ちるはずの物（少なくとも。`m1-expected.tsv` は単体だけ） |
| --- | --- | --- |
| RQ0（凍結の守り） | `handleSubmit` の `span ?? .thisEvent` を `span ?? .futureEvents` に | 凍結の `EventFetchWiringTests.testSheetWritesGoThroughEventWrites`（`EventFetchWiringTests.swift:116`） |
| RQ1 | 2 週ごとの interval を 1 に | `EventRepeatRuleTests` |
| RQ2 | 日付の終わりをその日の 0:00 に | `EventRepeatRuleTests` |
| RQ3 | 回数の下限を 0 に | `EventRepeatRuleTests`・`EventRepeatFormTests` |
| RQ4 | 規則 2 つを 1 つ目で読む | `EventRepeatClassifyTests` |
| RQ5 | 曜日 2 つの毎週を「毎週」と読む | `EventRepeatClassifyTests` |
| RQ6 | `.keep` で規則を nil に | `EventRepeatApplyTests` |
| RQ7 | `addRecurrenceRule` で足す（置き換えない） | `EventRepeatApplyTests` |
| RQ8 | 規則を変えた時も「この回だけ」を出す | `EventRepeatAskTests` |
| RQ9 | 繰り返しでない予定に付ける時も問う | `EventRepeatAskTests` |
| RQ10 | `normalized` を抜く（今と同じ選びで `.rule`） | `EventRepeatAskTests` |
| RQ11 | 長すぎの確かめを抜く | `EventRepeatFormTests` |
| RQ12 | 終わりの日の確かめを抜く | `EventRepeatFormTests`（UI テスト 2 は手元の記録だけ） |
| RQ13 | 行に日付を書く | `EventRepeatLogTests` |
| RQ14 | 門を見ずに書く | `EventRepeatLogTests` |
| RQ15 | `apply` の中で規則を書く | `EventRepeatWiringTests` |
| RQ16 | `update` の rollback を抜く | `EventRepeatWiringTests` |
| RQ17 | `edit-custom` を読まない | `EventRepeatShotsTests`（UI テスト 3 は手元の記録だけ） |
| RQ18 | `writeProblem` がいつも nil | `EventRepeatAskTests` |
| RQ19 | `.ruleOff` の「以降すべて」を `.destructive` にしない | `EventRepeatWiringTests` |
| RQ20 | `service.update` の守りが `EventRepeatLog.opened` を書く（記録を書く方の関数を呼ぶ） | `EventRepeatWiringTests` |

---

## 6. CI

### 6.1 配線（D0。c1〜c4 の形は C151 §6.1 と同じ）

**枝の表**（D0 で C が `eval_ifs.rb` の形（scratchpad の道具。`docs/R1_5_1.md:84`）で build.yml・duo.yml の `if:` を枝の名前ごとに全部評価し、`docs/R1_6.md` に書く。C151:773）:

| 枝 | build.yml | 備考 |
| --- | --- | --- |
| `r16` | 8 ジョブ全部（通しの run） | D0・D1・V |
| `r16-quick`・`r16-q-<名>`・`r16-w-<名>` | Build and test だけ（速い道） | 作り・D0 の試し `r16-w-d0` |
| `r16-q-m1` | Build and test（単体の全部のクラス。`build.yml:502-503`）＋ compat | 変異（D1c） |
| `r16-alt-<名>` | 8 ジョブ全部（**通しの run と数える**。§6.2 の「2 つ同時に走らせない」に入る） | 使う時だけ（1.6 は既定で使わない。P0 の代わり道にもしない） |
| `r16-duo<n>` | 起きない（`branches-ignore`）。duo.yml だけ | 1.6 は dispatch を使う（§6.4） |
| `r160` など | 8 ジョブ全部 | 使わない |
| `r15-*`・`r151-*` | `r16-` の項に当たらない（逆も） | — |

**配線（c2）**（行番号は 6e5cc15 の物。痩せをしないので、そのまま字で探せる）:

| 場所 | 足す字 |
| --- | --- |
| 頭の注（`build.yml:3-4`） | 枝の名前の行を 1.6 の物に（`r16`・`r16-quick`・`r16-q-`・`r16-w-`・`r16-q-m1` の compat・`r16-duo*`） |
| `branches-ignore`（:28-29 の `'r151-duo*'` の後） | `# N207` と `- 'r16-duo*'` |
| QUICK（:49） | `\|\| github.ref_name == 'r16-quick' \|\| startsWith(github.ref_name, 'r16-q-') \|\| startsWith(github.ref_name, 'r16-w-')` |
| MUTATIONS（:52。ジョブの if でなく、変異の枝を決める式） | `\|\| github.ref_name == 'r16-q-m1'` |
| :503 の echo | 変異の節の指しに `, docs/R1_6_CONTRACT.md §5.7` |
| 速い道の組（:505-507 の `CLASSES=` の正規表現の `^(…)$` の並び） | §5.4 の 8 クラスを名前で |
| 6 つのジョブの `if:`（:1440 UI・:2190 l10n-shots・:2764 blank-paper・:3217 span-shots-app・:4014 span-shots-my・:4623 fixed-rows-shots） | QUICK と同じ 3 つの項を `!( … )` の中に |
| compat の `if:`（:1818） | `\|\| github.ref_name == 'r16-quick' \|\| (startsWith(github.ref_name, 'r16-q-') && github.ref_name != 'r16-q-m1') \|\| startsWith(github.ref_name, 'r16-w-')` |
| 言葉の写真（span-shots-app の段。:3885 の名前・:3887 の if・:3980 の echo） | if に `\|\| github.ref_name == 'r16'`、名前と echo は「…, r15, r151 and r16 only」（足さないと V の run で language 60 が撮られない） |
| 凍結の段（:332-335「1.5 tests frozen (1.5.1)」の後） | 「1.5.1 tests frozen (1.6)」（`shasum -a 256 -c tools/span/TESTS_1_5_1.sha256`） |
| `duo.yml`（:51-53 の `'r151-duo*'` の後） | 1.6 の注と `- 'r16-duo*'` |
| `ja-baseline.yml:137` | `FILE=tools/l10n/ja-baseline-ref-1.6.txt`（中身 28130cf の全 sha）。:130-131 の 1.5.1 の注の後に 1.6 の注（1.3〜1.5.1 のファイルは記録として残す） |
| 写真の段「Repeat sheet shots (1.6)」（**D1** で足す。l10n-shots のジョブの中、上限 175 分 :2194） | 段の `if: ${{ !cancelled() && github.ref_name == 'r16' }}`（ジョブの if は上のとおり。速い道・変異・alt では撮らない） |

- 1 版の配線の大きさは約 1 KB（r151 の断片 26 個で 1,025 B【推定: 下調べの数え。D0 で `wc -c` の差で測る】）。注は `docs/ci/BUILD_YML_NOTES.md` の **N207** から（今の最後は N206【事実: `grep '^## N' docs/ci/BUILD_YML_NOTES.md` の最後】）。
- 新しい写真の段: ja・en・de の 3 言語 × iPhone（l10n のジョブの今の台）・iPad 13 × `create-weekly`・`edit-custom` ＝ **12 枚**。名前 `<lang>/<台>-portrait-sheet-repeat-<variant>.png`。手書きの見本は写らない（シートの写真は手書きを確かめるだけで撮り直さない。`build.yml:1033-1036` の 1.4 D0b の扱いと同じ）。かかる時間は約 8 分【推定】。0m-16。
- **commit の順（`r16`、0m-2 の後の main から）**: S0 の契約（`[skip ci]`）→ c1 なし（痩せはしない。build.yml は 315,182 B）→ c2 配線 → c3 凍結の表と段 → c4 `project.yml:23` の `MARKETING_VERSION: "1.6"` と `ja-baseline-ref-1.6.txt`。c2〜c4 は `r16-w-d0` の速い道で見た後、`r16` へ一度に push する（＝ D0 の通しの run。§8.1）。

### 6.2 順番の決まり（そのまま守る）

- **通しの run を 2 つ同時に走らせない**。`rerun --failed` の間も通しの run と数え、その間に変異・Duo・ほかの通しの run・`r16-alt-*` の run を起こさない（`docs/R1_5_1.md:2337`、C151:791-795）。push・dispatch の前に、毎回 in_progress・queued・waiting の run を見る。macOS のジョブは同時に 5 まで。速い道（1 ジョブ）は、走っている macOS のジョブ＋1 が 5 以下の時だけ。
- build.yml は `concurrency` が ref ごとで `cancel-in-progress: true`（`build.yml:32-34`）: 同じ枝への新しい push は前の run を取り消す。通しの run の途中に `r16` へ push しない。
- **大きさ**: build.yml は 330,000 B 以下（契約の数）。段「Workflow file sizes」は 470,000 B で警告、490,000 B で error（`build.yml:5`・:61）。GitHub は 500 KB を超えるワークフローを走らせない。push の前に `wc -c` で測る。長い bash は `tools/ci/` へ。
- **skip の印**: CI を走らせるつもりの push の頭の commit の説明のどこにも `[skip ci]` などの印を書かない（引用でも run が起きない）。docs だけの commit にだけ使う。
- **c2 より前の push**（C151:786 と同じ）: 配線（c2）が入る前に `r16*` の名前の枝を push すると、どれも QUICK に当たらず（`build.yml:8-29`・:49 に r16 は無い【事実】）、1.5.1 のコードの 8 ジョブの通しの run が起きる。だから **c2 が入った commit より前に `r16*` の名前で push する物は、頭の commit の説明に `[skip ci]` を付ける**。`r16` を初めて作る push も同じ（**main の頭だけを `r16` として push しない**。S0 の契約の commit（`[skip ci]`）を頭にして push する）。D0 の作業の枝（`r16-w-d0`）は、push する commit の build.yml に c2 が入っている事（`grep -c "r16-w-" .github/workflows/build.yml` が 0 でない）を確かめてから push する。
- **実行機が付かない取り消し**（「The job was not acquired by Runner」で steps が空。§8.1 の (J)）は、数えずに回し直し、記録に書く（GitHub の attempt・ジョブの id・字）。§8.1 の attempt 5 までで縛る。
- D1 は役の枝を `r16-w-all` に `--no-ff` で集め、速い道が全部緑の後、`r16` へ **1 回だけ** push（D1 の通しの run）。D1c（変異・Duo）は D1 の通しの run が終わってから起こす。
- 新しい枝の名前（変異 `r16-q-m1` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚。**基準は 1.5.1 の V5 の J-4 の写し**（S0' で控えた物。1.5.1 も前の版の V の写しと比べた: C151:799、R151:3012）。比べ方は今の決まり（`shift_pair --max-strong 0`、iPad は y 20–47 を除く）。
- V の run の `env.txt` の Xcode・ランタイムの行が V5 の物と違う時（実行機の像が替わった時）は、V5 の写しとは比べず、**V の run と同じ UTC の日に** `ja-baseline.yml` を `r16` で dispatch して 28130cf の写真を撮り直し（`tools/l10n/ja-baseline-ref-1.6.txt`。§6.1 の配線で `ja-baseline.yml:137` が読む）、それと比べる（`ja-baseline.yml:56-62` の「Run it on the same UTC day …」の決まり。1.4 の §3.5 の前例）。2 つの `env.txt` が同じ時だけ合否を決める。
- **宣言の所**:
  - `ipad13-portrait-sheet-info.png` の版の字（「1.5.1 (1)」→「1.6 (1)」）。
  - `ipad13-portrait-sheet-create.png` と `ipad13-portrait-sheet-edit.png` の、日付の節の下の端から下の全部（「繰り返し しない」の節が入り、下の節が下がる）。y の値は **D1 の通しの run（`r16`）の J-4 の写真**で測り、V の宣言に数で書く（速い道は J-4 を撮らない: `build.yml:768` の段「Resolve the simulator UDID」が `env.QUICK != 'true'` の時だけで、:962-963 の写真の段はその成功の時だけ、:1363 の上げも `env.QUICK != 'true'`【事実】）。
- ほかの 74 枚は 1 px も替わらない見込み（シートが写らない）。
- `EventDragUITests` の XCUI の添付（「— the create sheet」:580・:1094、「— the sheet of 開く」:704）は見た目が替わるが、比べる物でない【推定】。

### 6.4 Duo

- D1c と V で、`r16` の commit に duo.yml を `workflow_dispatch`（job=shots。C151 §6.4・0k-30 と同じ。新しい枝の push は使わない）。DuoLayoutUITests 5（4＋飛ばし 1）、写真 16。前の Duo（1.5.1 の 49955802596）と強い差 0（決め 8 のガラスの縁を除く）。**宣言の所**: `outer-portrait-month-sheet-create.png`（`duo.yml:921-923` の `for SHEET in settings paywall create`）の日付の節の下。`DuoLayoutUITests.testSheetsFitOnDuo`（:176-224）は「保存」「キャンセル」が上のバーにあるので当たらない【推定】。
- **V ○ はこの Duo を含む**。

### 6.5 確認ページの材料と承認の commit の守り

- TestFlight 1.6: タグ `r16-v-<確かめた commit>` から testflight.yml を dispatch。ビルド 38 以上（37 以下は道具が拒む）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら V をやり直し（宣言から）、新しいタグと新しいビルド**（C151:809-814）。
- 確認ページ（Artifact、公開しない）: `confirm16/build_page16.py`（`BUILD_MIN = 38`、`ROWS = 9`）。中身: §0 の要約、§9 の準備・表・終わったら、新機能の文（16 か国）、SUPPORT の差、審査メモ、新しい写真 12 枚（§6.1）、「カスタム」を作る押す所の字（§12.1 の 10）。§3.14 の案や P0-14 の文を取った時は、その新しいお尋ね。
- **承認の commit の守り**（C151:813 の 3 つと同じ形）: 承認の commit は
  1. タグ `r16-v-<確かめた commit>` の子孫。
  2. その木の契約が §9 の表（見出しは 1.5.1 と同じ 5 列 `TABLE_HEAD`、行 1〜9。道具の `TABLE_ROWS = 9`）と契約の版（頭の版の行 `> **版**: 第 N 版（YYYY-MM-DD…` が §13 の最後の行 `| 第 N 版 | YYYY-MM-DD …` と同じ）を持ち、**V の木の契約より版が古くなく、版が同じなら §9 が V の木と 1 字も違わず、版の日が今日より後でない**（道具の `contract_vs_v_problems`。手元の asc151 の `base151.py:362-373`）。**V の後に §9 を替える時は版を上げる**（ビルドの番号を書く・「カスタム」の字を書くなど。§13）。
  3. 確かめた commit との差が docs だけ（`git diff r16-v-<commit> <承認の commit> -- Sources TegakiKit Tests tools .github project.yml` が空）。
- 1.5.1 の承認（afd80bc）と、V より前の commit は拒む。表の見出し・列の数・行の数は契約・`base16`・`confirm16`・道具の試験で**同じ commit で一度に**決める（0m-23・0m-34。1.5.1 では道具が遅れた `docs/R1_5_1.md:4018-4045`）。

### 6.6 控え（S0'）

- 1.5.1 の V5（run 49923131224）と Duo（49955802596）の成果物は、保ち 7 日なので **12/24 の朝ごろ**に API から消える【推定: `retention-days: 7` と V5 の終わり 12/17 10:05 JST】。
- V5 のジョブのログ・成果物・比べの物は、12/17 13:00 JST に手元の控えの場所の 2026-12-17 の日付のフォルダへ `v5-read/`（4.2 GB）として写してある（R151:3906、L103）【事実: 記録】。S0' では、その中の zip を一覧にし、J-4・l10n・blank・memo・palette・span-app・span-my・language・fixed-rows・XCUI・event-shots と Duo の zip のうち**無い物だけ**を **12/23 まで**に API から取る。全部の zip で `unzip -t` と `shasum -a 256 -c` が OK。

---

## 7. 文字・訳・App Store

**この節の文は全部「要本人承認」の下書き**。本人に見せる前に、R が逆翻訳で読み、リードが直す。10 言語（ja・en・de・es・fr・it・ko・pt-BR・zh-Hans・zh-Hant。`Localizable.xcstrings` の今の言語【事実】）。キーと ja は `tools/l10n/source/app-S.json`、訳は `tools/l10n/translations/<言語>.json`（X）に書き、`python3 -I tools/l10n/build.py` で `Localizable.xcstrings` を作る（xcstrings を直に書くと `--check` で落ちる。`tools/l10n/build.py:1-30`）。語は `docs/i18n/GLOSSARY.md` §11 に足す。今のアプリのキーは 486（xcstrings）、元の表のキーは 551（app-S 244・app-U 205・app-P 39・kit-K 61・kit-H 2）【事実: 数えた】。

### 7.1 アプリの文（新しいキー。k ＝ 24 の見込み）

| キー | ja | en |
| --- | --- | --- |
| `event.repeat` | 繰り返し | Repeat |
| `event.repeat.never` | しない | Never |
| `event.repeat.daily` | 毎日 | Every Day |
| `event.repeat.weekly` | 毎週 | Every Week |
| `event.repeat.biweekly` | 2 週ごと | Every 2 Weeks |
| `event.repeat.monthly` | 毎月 | Every Month |
| `event.repeat.yearly` | 毎年 | Every Year |
| `event.repeat.custom` | カスタム | Custom |
| `event.repeat.end` | 終わり | End Repeat |
| `event.repeat.end.never` | なし | Never |
| `event.repeat.end.date` | 日付 | On Date |
| `event.repeat.end.count` | 回数 | After |
| `event.repeat.end.times.one` | %@ 回 | %@ time |
| `event.repeat.end.times.other` | %@ 回 | %@ times |
| `event.repeat.note.custom` | ほかのアプリで作った繰り返しです。ここでは中身を変えられません。ほかの選びにすると、この回から後が置き換わります。 | This repeat was set up in another app and can't be edited here. Choosing another option replaces it from this event on. |
| `event.repeat.note.locked` | 招待のある予定の繰り返しは、ここでは変えられません。 | The repeat of an event with invitees can't be changed here. |
| `event.repeat.note.detached` | この回は 1 回だけ変えてあるため、繰り返しはここでは変えられません。ほかの回を開いてください。 | This event was changed on its own, so its repeat can't be changed here. Open another event of the series. |
| `event.repeat.note.count` | 回数は、この回から数えます。 | The count starts from this event. |
| `event.repeat.note.future` | 繰り返しを変えた時は、保存のときに「以降すべて」だけを選べます。 | When you change the repeat, saving offers only “This and Future Events”. |
| `event.error.repeatTooLong` | 予定が長すぎて、この繰り返しにできません。 | The event is too long to repeat this often. |
| `event.error.repeatEndBeforeStart` | 終わりの日は、始まりの日と同じかその後にしてください。 | The end date must be on or after the start date. |
| `event.error.repeatChanged` | この予定の繰り返しは、ほかの所で変わりました。閉じてから開き直してください。 | This event's repeat was changed elsewhere. Close it and open it again. |
| `recurrence.message.rule` | 繰り返しを変えると、この回とその後の回が新しい繰り返しになります。前の回は今のままです。 | Changing the repeat applies to this and future events. Earlier events stay as they are. |
| `recurrence.message.ruleOff` | 繰り返しをやめると、この回の後の回は無くなります。前の回は今のままです。 | Stopping the repeat removes the events after this one. Earlier events stay as they are. |

- 言葉の決め（0m-11）: 「2 週ごと」は L43 のまま（システムの字は「隔週」[S]）。en はシステムの字（Every 2 Weeks・End Repeat・On Date）に合わせる。「終わり」はシステムの「繰り返しの終了」より短い。`event.repeat.note.future` の「以降すべて」は `recurrence.futureEvents` と同じ字（en は “This and Future Events”。今の `event.recurringNote` の en と同じ引き方）。
- **回数の字は複数形の組**: このアプリの文は `%@`（と `%n$@`）だけを埋める（`Sources/TegakiCalendar/Support/L10n.swift:47-57`、`TegakiKit/Sources/DayKit/KitStrings.generated.swift:96-104` の `fill` は % の後の `@` か `数字$@` だけを読む）。lint も `%@` と `%1$@`〜`%9$@` のほかの形を拒む（`tools/l10n/lint.py:32` の L-5）。だから `%lld` は使わず、`.one`／`.other` の 2 キーを `L.plural` で選び、数は `DateText.number(n, L.language)` で渡す（今の xcstrings に `%lld`・`%d` は 0 件、`.one`／`.other` の組は 15【事実: 数えた】）。**全部の言語で `.one`・`.other` の組**にする（L-4: 組で来て、ja・ko・zh-Hans・zh-Hant は同じ字。`tools/l10n/lint.py:28-31`）。回数は 2 以上なので `.one` は出ないが、組の決まりのために置く。
- k は元の表の 1 行ずつ（`.one`・`.other` を 2 つと数える）で 24。L-2・L-6 の数え方は D2 の前に lint で確かめ、宣言に数で書く（§5.6）。§3.14 の案 F を取れば `event.repeat.note.notFirst` で 25。P0-14 で `.rule`・`.ruleOff` の文を足せば、その 2 キーの字が替わる（数は同じ）。
- 今のキー（`recurrence.title`「繰り返しの予定です」、`recurrence.thisEvent`「この回だけ」、`recurrence.futureEvents`「以降すべて」、`event.recurringNote`）の字は替えない（0m-21。`event.recurringNote` は出す条件だけ替える）。
- 字の長さ: de の長い字が iPhone の `Picker` の行で切れないかを、新しい写真の段の de の 4 枚で見る（§6.1）。

### 7.2 新機能の文（要本人承認）

- 置き場は 1.5.1 と同じ（C151 §7.2）: ja は `docs/store/ja/whatsnew.txt`、ほかは `source-ja/whatsnew.txt` から 11 の訳、en-GB・en-AU・en-CA は en-US の写し、fr-CA は fr-FR の写し。ja 以外の最後の行は AI の訳の断り。道具 `whatsnew16` が点の数・アプリの語・Emoji=Yes の字を見る。
- 決まり: 秒や回数を書かない。ほかのサービスの名前を書かない。Emoji=Yes の字（☁ ⚙ ↶ ™ ® © はその例）を使わない。アプリの語（「繰り返し」「以降すべて」「カスタム」）は、その言語のアプリの訳と同じ字。**最後の点は K-8 の 1.6 の形**（`docs/M7_PLAN.md:110`: 各版の新機能の文に「iPad と iPhone の両方を新しい版に」の 1 行）。
- §3.14 の案 F を取った時は 2 つ目の点を替える（版を上げる）。

**ja（4 点）**:

> ・予定に繰り返しを付けられるようになりました。予定を作る画面と直す画面の「繰り返し」で、毎日・毎週・2 週ごと・毎月・毎年を選べます。終わりは、なし・日付・回数から選べます。
> ・繰り返しの予定を開くと、今の繰り返しが出ます。繰り返しを変えると、開いた回とその後の回が新しい繰り返しになり、前の回はそのままです（このときは「以降すべて」だけを選べます）。
> ・ほかのアプリで作った細かい繰り返しは「カスタム」と出て、題などを直してもそのまま残ります。
> ・iPad と iPhone の両方をこの版にすると、どちらの端末でも繰り返しを付けたり変えたりできます。手書きのデータは変わりません。

**en-US（4 点）**:

> • Events can now repeat. In the event editor, Repeat offers Every Day, Every Week, Every 2 Weeks, Every Month and Every Year, and End Repeat offers Never, On Date or a number of times.
> • A repeating event shows its repeat when you open it. Changing the repeat applies to the event you opened and the ones after it, and earlier events stay as they are (only “This and Future Events” is offered then).
> • A detailed repeat made in another app shows as “Custom” and is kept when you edit the title or other details.
> • Update both your iPad and your iPhone to this version so you can add or change repeats on both. Your handwriting data does not change.

（行頭の記号は今の en-US の whatsnew の形「•」に合わせる。アプリは「the app」と呼ぶ。ラベルの Repeat・End Repeat・Custom・This and Future Events は `Localizable.xcstrings` の en と同じ字にする。）

### 7.3 審査メモ（要本人承認）

- 4,000 バイトまで（L-9 は UTF-8 のバイトを最後の改行を除いて数える）。今の 1.5.1 のメモは `wc -c` 3,495【事実】。**3〜5 行目（What is new in 1.5.1）を下の 3〜5 行目に替え、13 行目の「calendar kinds and counts」を「calendar kinds and counts, repeat kinds and the this-or-future choice」に（記録に `event repeat` の行が入るため。道具の `NOTE_EDITS`）、27 行目の日本語の要約を替える**。ほかの段は 1 バイトも替えない。下の形で `wc -c` 3,786・L-9 3,785【事実: 今の `docs/store/review-note.txt` に当てて数えた。D2 で W が組み直して数え直す】。"What is new in 1.6" は 1 回、"What is new in 1.5.1" は無い事（道具の `NOTE_OLDS`）。

```text
What is new in 1.6
1. The event editor has a Repeat row (Never, Every Day, Every Week, Every 2 Weeks, Every Month, Every Year) and, once a repeat is chosen, an End Repeat row (Never, On Date, or a number of times). Saving writes one standard EventKit recurrence rule into the chosen calendar; the app stores nothing of its own. Changing the repeat of a repeating event offers only "This and Future Events"; earlier events stay as they are. A repeat made in another app that these choices cannot express shows as "Custom" and is kept unless another choice is saved.
2. To check: tap "+ Event", choose Every Week, then End Repeat with 3 times, and save; the event appears on three weeks in this app and in the Calendar app.
```

日本語の要約（27 行目）:

> 繰り返しの予定を作れるようにした（しない・毎日・毎週・2 週ごと・毎月・毎年、終わりはなし・日付・回数。EventKit の標準の規則 1 つ）。繰り返しを変える時は「以降すべて」だけ。表せない繰り返しは「カスタム」で残す。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。

- 要約の最後の「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は今の 27 行目と同じ字（道具が見る）。引用のラベル（"This and Future Events"・"Custom"）はアプリの en の字（道具の `NOTE_TERMS`）。

### 7.4 SUPPORT（`docs/SUPPORT.md`・`docs/SUPPORT.en.md`。:94-104 の予定の節の後に 1.6 の節）

- 繰り返しの選び方、終わりの選び方、繰り返しを変えた時は「以降すべて」だけである事、途中の回の回数はその回から数える事、「カスタム」、招待のある予定、指で動かした回では変えられない事、長すぎの断り、31 日の「毎月」と 2 月 29 日の「毎年」（31 日の無い月・平年には出ない事がある。カレンダーにより違う事がある [R] [M]。P0-9 の結果で字を合わせる）。P0-14 の結果（後ろの 1 回だけ変えた回の行方）も一文。
- **K-8 の 1.6 の一文**を「iPad と iPhone で版が違うと？」（`docs/SUPPORT.md:281` の節）に足す: 「1.6 で付けた繰り返しは、前の版の端末でも繰り返しの予定として出ます（前の版では、繰り返しを付けたり変えたりはできません）。」（en も同じ意味）。
- 「最終更新」の行は公開の日にリードが直す（§8.4 の D5）。
- Web の SUPPORT は D5 の `release16 web` の 1 回だけで push（C151 §8.4）。

### 7.5 規約・プライバシーポリシー

- 替えない見込み: プライバシーポリシーの「何に使うか」（`docs/PRIVACY.md:37-42`）の「あなたが長押しや「＋予定」で作った予定を、あなたが選んだカレンダーに保存するため」「あなたが編集・削除した予定を反映するため」に、繰り返しの規則を書く事も入る【推定】。D2 で R が読み、入らなければ止めて本人に伺う（本人の言葉が要る）。0m-27。

### 7.6 App Store の写真・説明

- 店の写真（store-shots.yml、16 か国×端末）にシートは無い（00-span・01-week・02-month・03-day・04-year だけ【事実: `store-shots.yml:515-520`・:1040-1045】）。見本の月も替えないので、**撮り直しは要らない**。本人の言葉も要らない。`photos16` は公開中の写真とバイトまで同じ事を見る（1.5.1 と同じ形）。
- 説明文は替えない（0m-27）。

---

## 8. 段取り・出し方

### 8.1 段

| 段 | 中身 | 関門 |
| --- | --- | --- |
| S0 | 契約の見直し（リード）。0m-2 の main へのまとめ、M7_PLAN 第 10 版、V5 の数の写し（§5.6）。下調べの 4 つのメモと `FIX-LOG.md` を手元の控えの場所の日付のフォルダへ写す（§12.2） | 見直しの直しが入った版（§13）。控えに写した事が `docs/R1_6.md` にある |
| S0' | V5 と Duo の成果物の控え（§6.6） | `unzip -t`・`shasum -c` が全部 OK。**12/23 まで** |
| T0・T0' | asc151 → asc16 の写しと結び直し（§8.4）。1.5.1 は公開済みなので一度に | `test/run_all16.sh` が緑。偽の Connect の試験で 1.5.1 の版・appInfo・提出と、ビルド 37 以下に書き込まない。Web のファイルが 2 つ（SUPPORT）だけ |
| P0 | EventKit の試し（§3.13。手元だけ） | 17 の試し（と要る時の P0-3S・P0-5S）の結果が `docs/R1_6.md` にあり、「止める」・§3.14 に当たる物が無いか、契約を直した |
| D0 | c2〜c4（§6.1）。`r16-w-d0`（速い道）→ `r16` の push ＝ **D0 の通しの run** | 下の D0 の関門 1〜14 |
| D1 | 作り。役の枝 → `r16-w-all`（`--no-ff`）→ 速い道が全部緑 → `r16` へ 1 回だけ push ＝ D1 の通しの run。写真の段「Repeat sheet shots (1.6)」もここで足す | 通しの run が緑（下の揺れの決まりで）。凍結 209、新しいテストが §5.4 の 8 クラス。J-4 の create・edit の y を測った |
| D1c | 変異（`r16-q-m1`、§5.7 の手順 (1)〜(4) で表を決めてから）と Duo（`r16` の D1 の commit に duo.yml を dispatch、job=shots） | 表とちょうど同じ。Duo の強い差 0（宣言の所を除く） |
| D2 | 文（§7）。訳・逆翻訳・SUPPORT・審査メモ・新機能の文 | 審査メモ ≤ 4,000 B、店の文に Emoji=Yes の字 0、16 か国、L-2・L-6 の数 |
| V | **宣言（§5.6 の数と §6.3・§6.4 の宣言の所）を run の前に `docs/R1_6.md` へ commit** → 通しの run → 緑の後に同じ commit で Duo（dispatch）→ タグ `r16-v-<commit>` | 宣言どおり。Duo も強い差 0 |
| D3 | TestFlight（ビルド 38 以上）、EU の記録（0m-26）、**§9 の字の通し**（下）、確認ページ、承認の commit、本人の確かめ表（§9） | 表が全部 ○（任された時は §9 の表の下の決まり） |
| D4 | 審査へ提出（§8.4 の 4a〜4d） | D4 の関門 1〜8 |
| D5 | 公開と後片付け（§8.4 の 5） | 日本の店で配信中・公開日の記録・Web の文がある・repo の SUPPORT の「最終更新」 |

- **§9 の字の通し**（D3 の確認ページの前。OV-1 の手当て）: リードが、TestFlight と同じコード（タグ `r16-v-…`）のビルドを手元のシミュレータ（iPad 13 と iPhone）に入れ、ローカルの試しのカレンダーで、§9 の準備と行 1〜9 を**表の字のとおりに**1 回通す（押す所の名前・出る字・合格の形）。字と画面が違えば §9 を直し（版を上げる）、通した事と時刻を `docs/R1_6.md` に書く。「カスタム」の押す所の字（行 8）もここで読む（§12.1 の 10）。

**D0 の関門**（C151:940-950 の形）:

1. `project.yml:23` が `"1.6"`。
2. `r16-w-d0` の速い道が緑で、数は V5 の速い道と同じ（新しいクラスはまだ無い）。速い道で速い道の組だけが走る。
3. D0 の通しの run の 8 ジョブが緑（揺れの決まりの範囲で）。
4. 段の一覧が V5 と、足した凍結の段 1 つ（「1.5.1 tests frozen (1.6)」）のほか同じ。span-shots-app の段の一覧に「Language photos (…, r15, r151 and r16 only)」があり、language 60 が撮れた。
5. 凍結 209 行・13 段が OK・FAILED 0（`TESTS_1_5_1` の 9 行は 6e5cc15 の 9 ファイルの sha256）。
6. 数が V5 と同じ（単体 1,447・同期の繰り返し 5,600・KitChecks 43,134・Kit 369・L-1 165・L-2 551・L-6 4,788・UI 117・compat 131・関門 3）。
7. J-4 は宣言の所（版の字）のほか強い差 0。
8. `env.txt` が Xcode 27.2（27B52）・XcodeGen 2.46.0・iOS 27.2 で V5 と同じ。替わっていたら記録し、写真の合否は同じ UTC の日・同じ版の組でだけ決める（§6.3）。
9. 段「Workflow file sizes」の警告 0・error 0、build.yml ≤ 330,000。
10. r16 の配線（§6.1 の配線の表の全部の所）。`r151` の配線は残す。`eval_ifs.rb` の形で build.yml・duo.yml の `if:` を枝の名前（`r16`・`r16-quick`・`r16-q-x`・`r16-q-m1`・`r16-w-x`・`r16-alt-x`・`r16-duo1`・`r160`・`r151`・`r15-q-x`）ごとに評価した表が `docs/R1_6.md` にあり、§6.1 の枝の表と同じ。
11. `ja-baseline.yml:137` の `FILE` が `tools/l10n/ja-baseline-ref-1.6.txt` で、中身が 28130cf の全 sha（1 行）。
12. 速い道の正規表現が §5.4 の 8 クラスの名前に当たる（Python で当てる）。
13. M7_PLAN 第 10 版（§1.5）。dcdd10c・3c6fcd2 が `r16` の祖先。
14. D0 の push の頭の commit の説明に skip の印が無い。それより前の `r16*` の push は全部 `[skip ci]` の頭だった（§6.2）。duo.yml が `r16` の commit への dispatch で起きる事は D1c の Duo で確かめる（C151 の D0 の関門 10 と同じ形）。

**揺れの決まり**（1.5.1 の契約 §8.1（C151:953-962）と、1.5.1 の V3 の数え方（`docs/R1_5_1.md:2294-2359`）を、この契約の本文に最初から入れる。V ごとの宣言に写し直さない。0m-24）:

- **数えない止まり**は閉じた 2 つだけ（R151:2311-2325 の字）:
  - **(J)** ジョブに実行機が付かない: 注記が「The job was not acquired by Runner」で始まり、ジョブの steps が空（そのために skipped になった後のジョブも含む）。数えずに回し直し、記録する。
  - **(S)** UI テストの段（台）がテストを 1 本も始めずに終わった: (a) `TegakiCalendarUITests` の段で、(b) 実行役の起こしの行に「Failed to install or launch the test runner」「The test runner crashed while preparing to run tests」「Mach error -308」のどれかがあり、(c) その台のテストの行（「Test Case '-[」「Test Suite '」1 以上の「Executed N tests」・`.swift:<行>: error:`）が 0。上限で止まった台は (S) にしない。
- それ以外の実行機の止まり（接続切れ、broker・シャットダウンの合図の取り消し、段の途中の取り消し、シミュレータが起きない、3 つの字の無い xcodebuild 65、上限越え）は**数える**。
- **数える回し直しは run の全部で 2 回まで**（attempt 1 と合わせて 3）。GitHub の attempt は run の全部で **5 まで**（R151:2333-2334）。
- 同じ台で、名の出た落ちの無い止まりが同じジョブの続けた 2 つの走りで出たら、回し続けずに止めて読む（R151:2343-2350）。
- **同じテストが続けて 2 回、同じ形（同じファイル・同じ行・同じ失敗の字）で落ちたら本当の落ち**（C151:954）。「続けて」は、そのテストが走った回だけを並べて数える（R151:2358）。
- 実行機の型の 5 つの字（「Failed to terminate」「Timed out while evaluating UI query」「background assertion」「Timed out while launching」「the canvas never settled」）は揺れと読む（C151:955）。ただし同じテストが同じ形で続けて落ちた時は、5 つの字でも本当の落ち（除く 3）。
- **厳しく読む新しいテスト**（C151:956 の形。名前で挙げる）: §5.4 の 8 クラス（`EventRepeatRuleTests`・`EventRepeatClassifyTests`・`EventRepeatApplyTests`・`EventRepeatAskTests`・`EventRepeatFormTests`・`EventRepeatLogTests`・`EventRepeatWiringTests`・`EventRepeatShotsTests`）は、純粋な関数・字の読み・保存しない `EKEvent` だけで、時計もシミュレータの画面も使わない。XCTAssert の値が違う落ちは **1 回でも本当の落ち**。`RepeatSheetUITests` は UI テストなので、下の 0k-41 の一般の決まりで読む（厳しくしない）。
- 写真の抜けは `rerun --job` で埋めてよい。
- **UI テストの 1 回のやり直し（0k-41）**: ジョブ「UI tests (iPhone)」と Blank の段「Palette UI tests on the 13-inch iPad」は、落ちたテストをその場で 1 回だけやり直す（C151:958-959）。やり直しで通ったテストは、次の 3 つを除いて通ったと数え、名前と落ちた回の行を記録に書く:
  - **除く 1（0i-27）**: `EventDragUITests`・`EventShotsUITests` の落ちた回が XCTAssert の値の違い（`pk`・`ink`・`events.state` の値など）で、5 つの字でない時は、やり直しで通っても本当の落ち（C151:960）。iPad の段「Event drag UI on an iPad (1.5)」と段「Event shots (1.5)」はやり直しをしないので、その値の落ちはどの attempt でも当たる（R151:2356）。
  - **除く 2**: 落ちた後のやり直しで飛ばした（XCTSkip）テストは通ったと数えない（C151:961）。
  - **除く 3（続けて 2 回）**: 同じ attempt の中の 2 回（元とやり直し）が同じ形で落ちたら本当の落ち。同じテストが 2 つの run（か attempt）で続けてやり直しに頼り、それぞれの前の落ちが同じ形なら、ジョブが緑でも本当の落ち（C151:962）。
- 0k-42（`EventDragUITests:892` の押しの長さ）と、その見張りの行はそのまま。
- **宣言を結果を見てから緩めない**（`docs/R1_5_1.md:1870`）。足すなら次の宣言に、その run の前に書く。
- 止めの決まりがはっきりしない時は、厳しい側（数える・止める）を取る。
- 手書きの写真の欠けは L75 の (4)（`docs/R1_5_1.md:3430-3448`）: 遅れの手書きは記録、続く欠けは残りのケース。V の全部で 1 つだけ、その撮り直しがそろう時に限り受け入れる。2 つ目か撮り直しの欠けで止め。V5 の宣言の閉じた一覧・名で決めた組・緩め (5)(6)(7) を写す（0m-31）。0k-52・0k-56・0k-57・0k-58 の写真の決まりはそのまま（`tools/ci/sim-quiet.sh` は替えない）。
- 回し直しの形: ジョブが赤なら `gh run rerun --failed`、写真の抜けだけなら `gh run rerun --job <ジョブ>`。回し直しの前に、その attempt の全部のジョブが終わり、ほかの run が in_progress・queued でない事を見る。
- **同じコードの通しの run は 2 回まで**（L55・L56）: **V の宣言の後**の、V と同じコード（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml`）の通しの run は、V と、V が ○ にならなかった時の V' の 1 回だけ（3 回目にしない。コードか CI を替えて新しい宣言から）。**D0 と D1 の通しの run は数えない**（宣言の前の run。R151:2340-2344 も、数える範囲を V2・V3 と Duo に限った）。「続けて」の並びに入る run は、V・V の Duo・V'・V' の Duo だけ（0m-35）。

### 8.2 commit と push

- 役の枝は `r16` の上に作り、worktree は手元の作業の場所（`osp` の下）に置く（scratchpad は毎日 0 時に消えるので使わない）。
- 記録・宣言の材料・成果物の控えは、手元の控えの場所の日付のフォルダへすぐ写す。
- 長い Workflow の前に週の使用量を見る（90% で一言、95% で止める）。
- 変異・新しい試しの枝の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をいただく。Duo は dispatch なので枝の push を使わない（§6.4）。
- c2 より前の push の決まり（§6.2）。

### 8.3 役

| 字 | 役 | 1.6 の受け持ち |
| --- | --- | --- |
| C | CI・配線・版・凍結 | §6.1、§5.1、M7_PLAN、ja-baseline.yml |
| Y | EventKit の側（値・規則・書き込み） | `EventRepeat.swift`・`EventKitService.swift`・`EventDraft.swift`、§5.4 の Y |
| S | シート・画面 | `EventRepeatSection.swift`・`EventEditorSheet.swift`・`EventEditorForm.swift`・`RecurrenceScopeDialog.swift`・`openEdit`・`EventStoreModel.repeatNow` |
| Z | 記録 | `EventRepeatLog.swift`、`EventRepeatLogTests` |
| U | 写真モード・UI テスト・写真の段 | `ScreenshotMode.swift`、`RepeatSheetUITests`、`EventRepeatShotsTests`、§6.1 の写真の段 |
| X | P0、訳 | §3.13、§7 |
| R | 見直し（コード・文・逆翻訳） | 各段の見直し |
| A | 出し方の道具 | asc16 |
| W | Web | SUPPORT の Web の節（D5 で push） |
| リード | 決め・記録・本人とのやりとり | §9・§11・`docs/R1_6.md` |

### 8.4 出し方の順と道具

**道具の写し**（T0。前の版の道具は前の版の D5 まで 1 バイトも替えない。1.5.1 は 12/18 に公開済みなので今から写せる）: `asc151` → `asc16`（`base16`・`ver16`・`enter16`・`submit16`・`release16`・`whatsnew16`・`photos16`・`read_build16`・`web16_support`・`asc`・`jwt`・`age16.json`・`emoji-data-16.0.txt`・`test/`）。`confirm16`・`d4watch16`・`d3-16`・`d3env16.sh` も同じ形で作る。1.5.1 の記録（`ids151.json` ほか）・`retired/`・控えは写さない。

- **法の文の道を外す書き直し**（機械的な写しでない）: `legal151.py` は写さない。ただし手元の asc151 の `release151.py:113` は `import legal151 as LG` で、1 回の web の run が 4 つのファイル（SUPPORT 2・プライバシーポリシー 2）を替える前提で組まれている（`release151.py:10-24`）。`base151.py` の `FIX_DOC`（:130）と `page_meta`（:487-528）の法の文の確かめ、試験（`test_legal151`・`test_t0b151` ほか）も同じ。だから T0 で、`release16`・`base16`・`page_meta`・`test/` から legal の道を外し、**`WEB_FILES` を SUPPORT の 2 つにする**。試験で、web の run が替えるファイルが 4 → 2 になり、利用規約・プライバシーポリシーの 4 ページはバイトまで替わらない（`LEGAL_PAGE_SHA256` で見る）事を確かめる。

**結び直し**（`base16.py`）:

| 名前 | 1.6 |
| --- | --- |
| `VS, PREV` | `'1.6', '1.5.1'` |
| `MIN_BUILD`・`PREV_BUILD` | 38・37 |
| 拒む古いビルド | 37（c907e464-2296-4ddc-a2e2-073af9edc7ee）〜31 以下。番号と id の両方で |
| 書かない前の版の id（足す） | 1.5.1 の版 de3477f0-6c32-401e-af84-329968a6ebb0、appInfo c6070906-7694-4d43-946e-ebf4c63ebe71、提出 57f8960f-c161-428c-9d3c-d45ad2f450d3。1.5 以前の id も残す。1.5.1 の 16 言語の版のローカライズ・審査の詳細の id は T0' の GET で読んで足す【未確認】 |
| `R151`・`R151_R` | 0m-2 の後の main の頭（6e5cc15 の子）・**3c6fcd2**（`R15_R` と同じ意味: main が取り込んだ r の枝の commit。0m-2 の後は `git merge-base origin/main origin/r151` ＝ 3c6fcd2 の見込み。T0 で道具の使い方に合わせて確かめる） |
| `WEB_LIVE151` | 88d92f7 |
| `APPROVED151`（拒む承認の commit） | afd80bc |
| `V151_COMMIT`（`OLD_COMMITS` に足す） | 28130cf |
| `IOS_BRANCH`・`V_TAG_PREFIX`・`CONTRACT` | `'r16'`・`'r16-v-'`・`'docs/R1_6_CONTRACT.md'` |
| `OWNER_ENTER`・`OWNER_SUBMIT`・`OWNER_RELEASE` | 「この内容で入れてよい」・「1.6 を審査に提出して良い」・「1.6 を公開して良い」 |
| `TABLE_HEAD` | 1.5.1 と同じ `'\| # \| 端末 \| すること（1 文目は始まりの形） \| こうなれば合格 \| 長くて \|'`（5 列。0m-34） |
| `TABLE_ROWS`・`ROWS`・試験の数 | 9（契約と同じ commit で決める） |
| `contract_vs_v_problems` | 写す（§6.5 の守り 2。版が古くない・版が同じなら §9 が同じ・版の日が今日より後でない） |
| `LEGAL_PAGE_SHA256` | 88d92f7 の 4 ページの sha256 に結び直す（替わらない事を見るだけ）。`FIX_DOC` は無し（法の文を替えない） |
| `WEB_FILES`（release16） | SUPPORT の 2 つ（`app/support.html`・`app/en/support.html`） |
| `WEB_TREE` | `web16`（新しい独立 clone。`shared_git_dir_problems` で web151c も拒む） |
| `WEB_BASE`（web16_support） | 88d92f7 |
| `AGE` | `age16.json`（32 鍵、今のまま） |
| `WEB_LATEST` | `'23:00'`（今のまま） |

**whatsnew16 の結び直し**（§7.2・§7.3 の字に合わせる。手元の asc151 の `whatsnew151.py:119`・:134・:136・:585-591 の形）:

| 名前 | 1.6 |
| --- | --- |
| `POINTS` | 4（最後の点は K-8 の 1.6 の形） |
| `APP_TERMS` | `('event.repeat', 'recurrence.futureEvents', 'event.repeat.custom')`（D2 で新機能の文の字に合わせて決める） |
| `NOTE_EDITS` | `(('calendar kinds and counts', 'calendar kinds and counts, repeat kinds and the this-or-future choice'),)`（13 行目） |
| `NOTE_TERMS` | `('recurrence.futureEvents', 'event.repeat.custom')` |
| `NOTE_OLDS` | "What is new in 1.5.1" ほか前の版の物 |
| 契約の読み | `**ja（4 点）**:`・`**en-US（4 点）**:` の点、§7.3 の ```text の塊 1 つ、「日本語の要約（27 行目）:」の行 |

- `submit16` は SUBMITTED の行と POST・PATCH の行に時刻を出す。記録の提出の時刻は「PATCH submitted が 200 で、読み直しが WAITING_FOR_REVIEW になった時刻」。`====` の行は「run の始まり」とだけ呼ぶ。
- 道具の頭の注・記録に手元のパスを repo の文書へ写さない。

**順**:

1. T0・T0'（上）。
2. D3: testflight.yml（タグ `r16-v-…`）→ `read_build16`（VALID）→ EU の記録（0m-26）→ §9 の字の通し（§8.1）→ 承認の commit → `confirm16/build_page16.py` → 本人の表と言葉。
3. D4:
   - 4a `ver16 ready`（作れるかだけを読む）
   - 4b `ver16 create --build N`（「1.6 を審査に提出して良い」が要る）
   - 4c `enter16 plan → apply → verify`（新機能の文・審査メモ・ビルドを入れ、全部読み直す。**「この内容で入れてよい」と承認の commit（§6.5 の守り）が要る**。道具の `OWNER_ENTER`）
   - 4d `submit16 check → submit`（「1.6 を審査に提出して良い」）→ 見張り `d4watch16`（15 分ごと、GET だけ）
4. D5: iOS の読み場所で `git fetch` → `release16 check` → `release16 web`（Web の SUPPORT 2 つを早送りで push）→ `release16 release`（「1.6 を公開して良い」）→ repo の `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の「最終更新」を公開日に直す（リード。次の `r16` を main へまとめる commit の中で。今は `docs/SUPPORT.md:7`「最終更新：2026年12月18日」）→ `r16` を main へ `--no-ff`（「まとめて良い」）→ main の CI → 日本の店 → 手元の 2 フォルダを ff → 記録。

**D4 の関門**:

1. V ○（タグ `r16-v-…`）と Duo ○。
2. ビルドが VALID で 38 以上、タグの commit から作った物。
3. T0' の偽の試験が緑。
4. 本人の表が全部 ○（§9）。本人が表を任せた時は、§9 の表の下の「任された時」の決まりで読む（審査への提出は先にしてよい。公開は短い 1 行が ○ になってから）。
5. 「この内容で入れてよい」と「1.6 を審査に提出して良い」を字のままいただいた（§3.14・P0-14 の新しいお尋ねがあれば、その答えも）。
6. EU の製造物責任の記録（D3 で書いた物）。繰り返しで「知っている限り」に足す事: 規則を変えた予定は、iCloud でない CalDAV などで届くまでに遅れがありうる。31 日・2 月 29 日の出方がカレンダーにより違いうる。P0-14 の結果。
7. 年齢区分の 32 鍵の外の問いが無い（あれば本人の答え）。
8. 審査メモ ≤ 4,000 B、店の文に拒まれる字 0、16 か国そろう。

### 8.5 落ちた時

- P0 で「止める」か §3.14 に当たった: 契約を直してから（版を上げる）D1 のまとめ。字だけの直しはしない（0m-32）。
- 凍結が落ちた: コードを直す。直せなければ止めて契約を直す。
- V の後に D3 で不具合: コードを直し、V を宣言からやり直し、新しいビルド。§9 の確かめ直しは、直した所の行だけでなく、**全部の行**（9 行なので全部をやり直す方が読みやすい）。
- §9 の字の通し（§8.1）で表の字と画面が違った: §9 を直し、版を上げる（コードを替えなければ V はそのまま）。
- 審査で断られた: 記録に字のまま写し、リードが決める。コードを替えたら V から。

### 8.6 まとめ

- D5 で `r16` を main へ `--no-ff`。main の CI の揺れは今の決まりで読む（1.4.2・1.4.5 の前例）。

---

## 9. 本人の確かめ表（TestFlight 1.6）

**対象の版: 1.6（TestFlight のビルド 38 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。下の準備と「終わったら」の字は、確認ページにも同じ字で書きます。（この段落は確認ページに出しません。）

**上から順に**試して、行ごとに ○・×・? を付けてください。行 1〜4 は iPad（iPad Pro 13）、行 5〜9 は iPhone（iPhone 18 Pro Max）です。どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません（行 4 と 9 は、その端末の記録を送る行です）。見比べるのは、その行の端末の中だけです。迷った行は「?」で構いません（Claude が記録から読みます）。

**準備**:

- iPad と iPhone に、TestFlight で 1.6 を入れてください。2 台とも、てがきカレンダーの 設定 › 情報 で「1.6（番号）」と出る事を見てください。
- **試しのカレンダーを作ってください**: iPhone の「カレンダー」のアプリで、下の「カレンダー」→「カレンダーを追加」→「カレンダーを追加」で、名前を「**てがきテスト**」、置き場を **iCloud** にして作ります（だれとも共有しないでください）。作った後、カレンダーの一覧で「てがきテスト」が **「ICLOUD」の見出しの下**にある事を見てください。無ければ消して作り直してください。**2 回作っても「ICLOUD」の下に出なければ、ここで止めて Claude に知らせてください**（端末で iCloud のカレンダーが切ってあると、この見出しは出ません）。
- iPad の「カレンダー」のアプリでも、「てがきテスト」が「ICLOUD」の見出しの下に出るまで待ってください（数分かかる事があります）。
- **2 台とも**、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を「**てがきテスト**」にしてください（終わったら元に戻します）。これで、作る画面のカレンダーが初めから「てがきテスト」になります。
- 試しの日は全部 **2027 年**です。作る画面の「開始」（終日の時は「開始日」）の日付を押して、日を選んでください。
- **iPad は行 1〜4、iPhone は行 5〜9 の間、てがきカレンダーを上へはらって終わらせないでください**（記録はアプリの中にだけあり、終わらせると消えます。「カレンダー」のアプリへ切り替えるのは構いません）。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | iPad | てがきカレンダーを開いている（どのページでもよい）。上の「＋予定」を押す。「タイトル」に「くりかえし1」と入れる。「終日」がオンならオフにする。「開始」を 2027 年 6 月 7 日（月）10:00 にする（「終了」は 11:00 になります）。「カレンダー」が「てがきテスト」である事を見る。「繰り返し」を「毎週」にし、出てきた「終わり」を「回数」にして「3 回」にする。「保存」を押す。てがきカレンダーの月のページで 2027 年 6 月を開く（上の「月」と「›」で）。続けて iPad の「カレンダー」のアプリで 2027 年 6 月を開く | 保存の時に何も聞かれない。2 つのアプリとも、6 月 7 日・14 日・21 日に「くりかえし1」があり、28 日には無い | — |
| 2 | iPad | てがきカレンダーを開いている。「＋予定」を押し、「タイトル」に「くりかえし2」、「終日」はオフ、「開始」を 2027 年 8 月 4 日（水）14:00（「終了」は 15:00）、「カレンダー」は「てがきテスト」、「繰り返し」は「しない」のまま「保存」。月のページで 2027 年 8 月を開き、8 月 4 日の「くりかえし2」を指で押して開く。「繰り返し」を「毎月」、「終わり」を「回数」で「3 回」にして「保存」 | 2 回目の「保存」で何も聞かれない（「この回だけ」も「以降すべて」も出ない）。てがきカレンダーの月のページで、8 月 4 日・9 月 4 日・10 月 4 日に「くりかえし2」があり、11 月 4 日には無い | — |
| 3 | iPad | てがきカレンダーを開いている。「＋予定」を押し、「タイトル」に「くりかえし3」、「終日」はオフ、「開始」を 2027 年 9 月 6 日（月）15:00（「終了」は 16:00）、「カレンダー」は「てがきテスト」、「繰り返し」を「毎週」、「終わり」を「日付」にして 2027 年 10 月 31 日にし、「保存」。月のページで 2027 年 9 月を開き、9 月 20 日の「くりかえし3」を指で押して開く。「繰り返し」を「2 週ごと」にして「保存」。聞かれたら「以降すべて」を押す | 聞かれるのは「以降すべて」と「キャンセル」だけ（「この回だけ」は無い）。てがきカレンダーの月のページで、9 月 6 日・13 日・20 日と 10 月 4 日・18 日に「くりかえし3」があり、9 月 27 日と 10 月 11 日・25 日には無い | — |
| 4 | iPad | 行 1〜3 を終えた iPad で、てがきカレンダーを開いている（上へはらって終わらせていない）。設定 › 情報 の「バージョン」を長押し →「記録」→〔コピー〕で写し、メッセージかメモで Claude へ送る。送った時刻（時・分）を書き添える | 送れたら ○（Claude が記録から、行 1〜3 で何が書かれたかを読みます） | — |
| 5 | iPhone | てがきカレンダーを開いている（どのページでもよい）。上の「＋」（iPad では「＋予定」）を押す。「タイトル」に「くりかえし5」と入れる。「終日」をオンにして、「開始日」を 2027 年 7 月 5 日（月）にする（「終了日」も同じ日になります）。「カレンダー」が「てがきテスト」である事を見る。「繰り返し」を「毎日」、「終わり」を「日付」にして 2027 年 7 月 9 日にする。「保存」を押す。てがきカレンダーの月のページで 2027 年 7 月を開く。続けて iPhone の「カレンダー」のアプリで 2027 年 7 月を開く | 保存の時に何も聞かれない。2 つのアプリとも、7 月 5 日から 9 日までの 5 日に終日の「くりかえし5」があり、7 月 10 日には無い | — |
| 6 | iPhone | てがきカレンダーを開いている。上の「＋」を押し、「タイトル」に「くりかえし6」、「終日」はオフ、「開始」を 2027 年 12 月 6 日（月）8:00（「終了」は 9:00）、「カレンダー」は「てがきテスト」、「繰り返し」を「毎日」、「終わり」を「回数」で「10 回」にして「保存」。月のページで 2027 年 12 月を開き、12 月 6 日（最初の回）の「くりかえし6」を指で押して開く。「繰り返し」を「毎週」にして「保存」。聞かれたら「以降すべて」を押す | 聞かれるのは「以降すべて」と「キャンセル」だけ。てがきカレンダーの月のページで、12 月 6 日・13 日・20 日・27 日に「くりかえし6」があり、12 月 7 日から 12 日までには無い | — |
| 7 | iPhone | てがきカレンダーを開いている。上の「＋」を押し、「タイトル」に「くりかえし7」、「終日」をオンにして「開始日」を 2027 年 10 月 4 日（月）、「カレンダー」は「てがきテスト」、「繰り返し」を「毎日」、「終わり」は「なし」のまま「保存」。月のページで 2027 年 10 月を開き、10 月 7 日（木）の「くりかえし7」を指で押して開く。「繰り返し」を「しない」にして「保存」。聞かれたら「以降すべて」を押す | 聞かれるのは「以降すべて」と「キャンセル」だけで、「以降すべて」は赤い字。てがきカレンダーの月のページで、10 月 4 日・5 日・6 日・7 日に「くりかえし7」があり、10 月 8 日から後（10 月の終わりまで）には無い | — |
| 8 | iPhone | iPhone の「カレンダー」のアプリを開いている。2027 年 11 月 1 日（月）9:00〜10:00 に「くりかえし8」を「てがきテスト」に作り、「繰り返し」を「カスタム」で 2 日ごとにする（押す所の字は確認ページに書きます）。てがきカレンダーに切り替え、月のページで 2027 年 11 月を開き、11 月 3 日の「くりかえし8」を指で押して開く。「繰り返し」の行と「終わり」の行を見る。「繰り返し」の行は触らずに、「タイトル」を「くりかえし8b」に変えて「保存」。聞かれたら「以降すべて」を押す | 開いた時、「繰り返し」の行に「カスタム」と出て、「終わり」の行は無い。保存の後、てがきカレンダーの月のページで、11 月 1 日は「くりかえし8」、11 月 3 日と 5 日は「くりかえし8b」で、11 月 2 日・4 日・6 日には無い（2 日ごとのまま） | — |
| 9 | iPhone | 行 5〜8 を終えた iPhone で、てがきカレンダーを開いている（上へはらって終わらせていない）。設定 › 情報 の「バージョン」を長押し →「記録」→〔コピー〕で写し、メッセージかメモで Claude へ送る。送った時刻（時・分）を書き添える | 送れたら ○（Claude が記録から、行 5〜8 で何が書かれたかを読みます） | — |

**終わったら**（確認ページにも出します）:

- **後片付け**: iPhone の「カレンダー」のアプリで、下の「カレンダー」→「てがきテスト」の ⓘ →「カレンダーを削除」。中の試しの予定もいっしょに消え、iPad からも消えます（行 6 と 7 の予定は終わりの無い・長い繰り返しなので、消し忘れないでください）。
- **2 台とも**、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を、前のカレンダーに戻してください。
- **結果の送り方**: 行ごとに ○・×・? を書いて送ってください。× の行は、その画面の写真と時刻（時・分）を添えてください。迷った行は「?」で構いません（Claude が記録から読みます）。行 4 と 9 の記録を送れなかった時は、そう書いてください。

**表の下（確認ページに出さない。リードの読み）**:

- **記録で見る事**（行 4・9）: 版の行が 1.6（番号）。どの書き込みも `event repeat …` → 同じ書き込みの `events load write n=… …` → `event write <op> kind=icloud` の 3 行の並び（§3.11）。行ごとの `event repeat` の行:
  - 行 1: `event repeat create was=none set=weekly-count3 span=this`。
  - 行 2: `create was=none set=none span=this`、`open shown=none lock=open`、`edit was=none set=monthly-count3 span=this`。
  - 行 3: `create … set=weekly-until span=this`、`open shown=weekly-until lock=open`、`edit was=weekly-until set=weekly2-until span=future`。
  - 行 5: `create was=none set=daily-until span=this`。
  - 行 6: `create … set=daily-count10`、`open shown=daily-count10 lock=open`、`edit was=daily-count10 set=weekly-count10 span=future`。
  - 行 7: `create … set=daily-never`、`open shown=daily-never lock=open`、`edit was=daily-never set=none span=future`。
  - 行 8: `open shown=custom lock=open`、`edit was=custom set=keep span=future`。
  - `event repeat fail` が 0、行に題・`@`・id・日付が無い。（P0-1・P0-2 で span が替わったら、その時の契約の版で読みを直す。）
- **`kind` が `icloud` でない書き込み**は、その行の結果を iCloud の確かめと数えない。リードが記録に書き、本人に短く頼み直す行（行 1 か 5）を決める（1.5.1 の置き場の取り違えの手当て）。
- **自動の確かめと記録で見る物**（表に入れない）: 「この回だけ」の編集、招待・読み取り専用・切り離された回の鍵、長すぎの断り、終わりの日の誤り、書く前の守り（`stale`・`lock`）、問いの出し分け（`EventRepeatAskTests`）、`.ruleOff` の赤い字（`EventRepeatWiringTests`。本人の行 7 でも見る）。「カスタム」の置き換え（6 つか「しない」を選んで「以降すべて」）は、P0-16 と単体テスト（`EventRepeatAskTests`・`EventRepeatApplyTests`）で見る（本物の EventKit は P0 だけ。0m-18）。
- 「カレンダー」のアプリの「カスタム」を作る押す所の字（行 8）は、§8.1 の「§9 の字の通し」でリードが手元のシミュレータで読み、確認ページに字のまま書く【未確認】。
- **本人が表を任された時**（1.5.1 の「判別不能です。そちらで判断してください」、`docs/R1_5_1.md:4106-4134` の形。P-S9）:
  - 記録で ○ にしてよい行: 行 4・9（届いた事）。行 1・2・3・5・6・7・8 は、上の `event repeat` の行と `kind=icloud` が全部そろい、`fail` が 0 の時に「記録の上で ○」とする（規則が書けた事と span は読める。回の出方は記録から読めない）。記録に行の跡が無い行は「まだ」とし、本人に短く頼む（行 3 を先に）。
  - **本人に短く見ていただく 1 行**（記録から読めない所）: 「iPad の『カレンダー』のアプリで 2027 年 9 月と 10 月を開き、『くりかえし3』が 9 月 6 日・13 日・20 日と 10 月 4 日・18 日にあり、9 月 27 日と 10 月 11 日・25 日に無い」（途中の回の変更が iCloud で正しく分かれたか。いちばん危ない形）。
  - 審査への提出は先にしてよい。**公開は、この 1 行が ○ になってから**（公開は手動）。× なら公開を止め、記録と写真を読んでリードが決める（コードを直すなら V から）。
- 記録は repo に入れない（scratchpad と手元の控え）。

---

## 10. 危険

| 危険 | 見込み | 減らし方 |
| --- | --- | --- |
| 途中の回の「以降すべて」で、EventKit が系列を思った形で分けない（前の回が替わる・消える・重なる） | 中【推定】 | P0-3・P0-5・P0-14・P0-15・P0-16。当たれば字だけの直しをせず、§3.14 の案 S → 案 F（案 F は本人に伺う） |
| 後ろの 1 回だけ変えた回が、規則を変えた時に消える・中身を失う | 中【未確認】 | P0-14。当たれば `.rule`・`.ruleOff` の文に一文を足し、本人に伺う |
| ほかのアプリで作った規則を、題だけ直した時に壊す | 低 | `.keep` で規則に触らない（§3.5）。`EventRepeatApplyTests`・RQ6・§9 の行 8 |
| 「カスタム」を置き換えて、細かい繰り返しを失う | 中（本人の選び） | 注記で置き換えを言う。「以降すべて」でだけ置き換え。お尋ね 2 に「戻せない」を書いた。P0-16 |
| 開いている間にほかの端末で繰り返しになった予定に、`.thisEvent` で規則を書く | 低 | §3.5 の書く前の守り（`stale`）。RQ18 |
| 招待の予定の規則を変えて、相手に知らせが届く | 低 | 鍵 `.invitation`・`.attendees`（§3.9） |
| カレンダーごとの制限で保存が断られる | 低〜中 | EventKit の字がそのまま出る（`EventWriteError.failed`）。記録に `event repeat fail code=…` |
| 端末の保存は通り、後でサーバとの同期で断られる | 低【未確認】 | アプリには返らない見込み。SUPPORT に一文、EU の記録の「知っている限り」 |
| 31 日の毎月・2 月 29 日の毎年の出方がカレンダーで違う | 中 | 何もしない（標準どおり）。SUPPORT の一文（§7.4） |
| ほかのアプリやサーバが作った 6 つの形が「カスタム」と読まれる | 低〜中 | P0-17、`firstDayOfTheWeek` 0 と 2 を同じに（§3.3） |
| 系列が分かれた後、古い id を指す物が残る | 低【推定】 | シートは閉じた後。取り消しの枠は書く前に捨てる（§3.10） |
| 毎日・終わりなしで年のページの終日が増え、重くなる | 低 | 今の「カレンダー」のアプリで作った繰り返しと同じ。表示は替えない |
| 凍結のテストとぶつかる | 低 | §5.2 の避け方（`openCreate` も替えない）。D1 の見直しで凍結 209 が OK |
| 写真の差が宣言の外に出る | 低 | 行は 2 枚＋Duo 1 枚の宣言の所だけ。y は D1 の通しの run の J-4 で測る |
| 配線の抜けで、V の run に段が足りない（言葉の写真など） | 低 | §6.1 の配線の表の全部の所、D0 の通しの run と関門 4・10 |
| CI の揺れで V が何回も要る | 中（1.5.1 は V5 まで） | §8.1 の決まりを最初から本文に。同じコードは 2 回まで |
| 新しい UI テストが揺れて V を落とす | 低〜中 | 選びは引数で入れ、`Picker`・`DatePicker` を動かさない（§5.5）。0k-41 のやり直し |
| 本人の表の手順が崩れ、合否が分からない | 中 | 9 行・端末ごとにまとめ・行ごとに完結・日付の入れ方を書く・「予定の登録先」を「てがきテスト」に・リードが表の字のとおりに先に通す・「?」でよい・任された時の読み |
| 記録が消えて読めない（アプリが終わる・200 行を超える） | 中 | 端末ごとの行の直後に記録を送る行。準備に「終わらせない」 |
| 週の使用量で止まる | 中 | 90% で一言、95% で止める。控えは手元の控えの場所 |
| V5 の成果物が消えて J-4 の基準が無くなる | 低 | 12/17 の控え（R151:3906）と S0' を 12/23 まで（§6.6）。像が替われば ja-baseline.yml で撮り直す（§6.3） |
| 年末年始の審査の遅れ | 中【推定】 | 外の締め切りは無いので待つ |

---

## 11. 決めどころ（0m-n）

| # | 決めどころ | 既定 | 理由 |
| --- | --- | --- | --- |
| 0m-1 | 画面の形 | (A) てがきの作成・編集画面に行を足す（お尋ね 1） | L43 の既定。手書きの絵・「この手書きを消す」・記録・回数の終わりを保てる。(B) EKEventEditViewController は、iOS 17 から外のプロセスで動き許可が要らない代わりに、デリゲートには取り消し・保存・削除の 3 つしか届かず（span も id も来ない）[H] [D]、「繰り返しの終了」は「しない・指定日」だけの見込み [S]、手書きの絵と「この手書きを消す」が無く、記録は 3 つの結果だけ。本人が (B) を選んだら契約を書き直す |
| 0m-2 | 1.5.1 の docs の 2 commit | main の CI（run 50171174902）が終わった後、リードが origin/r151 を main へ `--no-ff` でまとめる（docs だけ、件名の頭に `[skip ci]`）。r16 はその main から作る | 公開の repo の main に、提出の時刻の誤り（00:59）を長く残さない。r16 で別の取り込みが要らない（第 1 版の既定「r16 で取り込み、main へは D5」をリードが替えた） |
| 0m-3 | M7_PLAN | 第 10 版を S0 で: 1.6 ＝ 繰り返し、1.7 ＝ 1.5 の残し、ほかのサービスと直につなぐ件 ＝ 番号なし・保留、写真と文字の札 ＝ 番号は後 | L52 の約束（`docs/R1_5_1.md:816`） |
| 0m-4 | 値の運び方 | `EventDraft` に既定値つきの `repeatNow`・`repeatEdit`。`EventDetail` などは替えない | 凍結の形（§5.2 の F-1〜F-3・F-10・F-11）を 1 つも替えずに済む |
| 0m-5 | 開く時の読み | `openEdit` で `model.repeatNow(eventId:)` を `draft.repeatNow` に。開いた時の記録の行はこの model の関数の 1 か所だけ | `openEdit` を字で読むテストは無い。`EventDetail` を替えない。書く時の守りが余計な `open` の行を書かない |
| 0m-6 | 書き込み | `apply` は 1 字も替えず、`applyRepeat` を `create`・`update` の `apply` の後に。`.keep` では触らない。`update` の失敗で `rollback()`。`update` に書く前の守り（`writeProblem`）。`:276` の注を直す | ほかで変わった規則・表せない規則を上書きしない。書きかけを残さない。開いた後に繰り返しになった予定に `.thisEvent` で規則を書かない |
| 0m-7 | 問いの出し分け | §3.6 の表 | 繰り返しでない予定に付ける・作る時は聞く意味が無い。題だけの時は今と同じ |
| 0m-8 | 規則を変えた時の span | 「以降すべて」だけ（`.futureEvents`）。「しない」の「以降すべて」は赤い字 | 1 回だけ別の規則は持てない。`.thisEvent` のふるまいは書かれていない [D]。後の回を消す書き込みは削除と同じ見た目に |
| 0m-9 | 「カスタム」 | 「カスタム」と出し `.keep`。6 つか「しない」を選び「以降すべて」で置き換え（お尋ね 2） | 依頼の決まり（残す・選んだ時だけ置き換える）。ほかの道は見せるだけ |
| 0m-10 | 鍵 | 読み取り専用・招待・出席者あり・切り離された回は見せるだけ | 招待は意味が無く [S]、出席者に知らせが飛びうる【推定】、切り離された回は変化が後に及ぶ [D] TN3132 |
| 0m-11 | 言葉 | 「2 週ごと」（L43）、「終わり」「なし・日付・回数」。en はシステムの字。回数は `.one`／`.other` の組で `%@` | L43 の字。ja は短く、en は Apple にそろえる。アプリは `%@` だけを埋める（§7.1）。確認ページで本人が見る |
| 0m-12 | 終わりの既定と範囲 | 回数 2〜999・既定 10。日付は始まりの 1 か月後、その日を含む（23:59:59）。DatePicker の範囲で前の日を消さない（保存で断る） | 1 回は繰り返しでない。999 は Apple のカレンダーで見る上限に合わせた【推定】。その日を含むのは RFC の UNTIL と同じ |
| 0m-13 | 長すぎの確かめ | 保存の前にアプリが断る（毎月 28 日・毎年 365 日で短い側） | EventKit の断りの字より先に分かりやすく出せる。P0-12 で合わせる |
| 0m-14 | 記録 | `event repeat open`・`create`・`edit`・`fail` の行（§3.11）。`WriteOp` は替えない。読みは 3 行の並び | 凍結の形を守り、本人の表を減らす |
| 0m-15 | P0 | D1 のまとめの前に、手元の使い捨てのシミュレータで 17 の試し（と要る時の P0-3S・P0-5S）。違った時の動きを前もって決める | 書かれていない EventKit のふるまい（§12.1）を、作る前に確かめる |
| 0m-16 | 写真 | J-4 2 枚＋版の字・Duo 1 枚を宣言。新しい段 12 枚（ja・en・de × iPhone・iPad 13 × 2）を D1 で足す。店の写真は替えない | 行を CI の写真で見られ、確認ページに出せる。de の長さを見る所が今は無い。段は引数の入るコードと同時に |
| 0m-17 | UI テスト | 写真モードで 3 本（iPhone の UI のジョブ）。選びは引数で入れ、`Picker`・`DatePicker` を動かさない。0k-41 の中 | 写真モードは書かないので、シートの部品と字まで。新しい揺れやすい操作を V に入れない |
| 0m-18 | 本物の EventKit のテスト | 単体のホストに許可を与えない（飛ばし 2 のまま）。本物は P0 だけ | 凍結のテストの前提（F-9） |
| 0m-19 | TegakiKit | 替えない | Kit の数・閾値をそのままにし、宣言を軽くする |
| 0m-20 | 凍結 | `TESTS_1_5_1`（9 ファイル）を足し 209・13 段。`DATA_1_1` は作り直さない | 前例（1.5.1 は 1.4.5・1.5 のテストを凍結）。手書きのコードを替えない |
| 0m-21 | 今の注記 `event.recurringNote` | 字は替えない。繰り返しの行・終わりを替えている間は隠し、代わりに `event.repeat.note.future` を出す | 規則を変えた時の問いには「この回だけ」が出ないので、同じシートの注記と問いが食い違わないように。題だけの時は今の注記が正しい |
| 0m-22 | 紙の上の印 | 出さない（範囲外） | L43 に無い。`LayoutEvent` と見本の写真を替えない |
| 0m-23 | 本人の表 | 9 行（iPad 4・iPhone 5）、端末ごとにまとめ、端末ごとの最後に記録を送る行、行ごとに完結（日付・時刻の入れ方まで）、iCloud の「てがきテスト」、2 台の「予定の登録先」を「てがきテスト」に、見比べは同じ端末だけ、「?」でよい、任された時の読み、リードが表の字のとおりに先に通す | 1.5.1 の 21 行の読めなさと置き場の取り違え（`docs/R1_5_1.md:4102-4134`）。記録はメモリだけで消えうる |
| 0m-24 | 揺れの決まり | C151 §8.1 の字（5 つの字・除く 1〜3）と V3 の数え方（(J)・(S)・数える回し直し 2・attempt 5）を契約の本文に（§8.1）。厳しく読む新しいテストを名前で | 1.5.1 で V ごとに宣言が育ち重くなった。範囲の無い厳しさは 0k-41 のやり直しを無意味にする |
| 0m-25 | 道具 | asc151 を写して結び直す（§8.4）。legal の道を外し Web のファイルを SUPPORT の 2 つに。submit16 は時刻を出す、D5 は fetch から | 1.5.1 の読み違えと止まり。1.6 は法の文を替えない |
| 0m-26 | EU の記録 | D3 の段で、確認ページの前に | 1.5.1 で D4 の直前に気づいた |
| 0m-27 | 店の説明文・規約・プライバシー | 替えない（新機能の文・SUPPORT・審査メモだけ）。プライバシーに入らないと R が読んだら止めて本人に伺う | 今の字に入る見込み（`docs/PRIVACY.md:37-42`） |
| 0m-28 | V5 の成果物 | 12/17 の控え（R151:3906）を一覧にし、無い物だけを S0' で 12/23 までに取る | 保ち 7 日 |
| 0m-29 | 0k-59 の残り | 範囲外。V の写真の読みは L75 の (4) | 1.6 は繰り返しの予定。残りは別の項目 |
| 0m-30 | 版の番号 | `MARKETING_VERSION "1.6"`、ビルド 38 以上 | 1.5.1 はビルド 37 |
| 0m-31 | V5 の宣言の閉じた一覧と緩め | V の宣言に項目ごとに写す（止め A〜F・T2〜T4・L73 の must 1・名で決めた組・残りのケースの数え方・緩め (5)(6)(7)）。新しい緩めは足さない。写さない項目は名前とわけを書く | 手書きのコードと写真の段は 1.5.1 と同じなので、同じ揺れが出る。落とすと V が落ちやすく、足すと宣言が緩む |
| 0m-32 | 前の回が替わる時 | 字だけの直しはしない。案 S（手で分ける）→ 案 F（最初の回だけ。本人に伺う）の順（§3.14） | 過去の回の置き換えを、取り消しの無い保存で出さない。§0.1 の約束を守る |
| 0m-33 | P0 の場 | 手元だけ。CI の代わり道は使わない（要る時は契約を直し、`r16-q-p0` の速い道の名前で段を足す） | `r16-alt-*` は通しの run になる（§6.1）。単体のホストには許可を与えない |
| 0m-34 | 表の見出しと列 | 1.5.1 と同じ 5 列の見出し（「長くて」の列は「—」）。`TABLE_ROWS = 9` を契約・道具・試験で同じ commit で | 道具（`contract_table_problems`）が 5 列の見出しを字で見る。見出しを替えると道具の書き直しが要る |
| 0m-35 | 同じコードの通しの run の数え方 | V の宣言の後の V と V' だけを数える。D0・D1 の通しの run は数えない | D1 を数えると V が 1 回しか回せない。1.5.1 の数える範囲（R151:2340-2344）と同じ |

---

## 12. 確かめていないことと出典

### 12.1 未確認（どこで確かめるか）

1. 規則を変えて `.thisEvent` で保存した時のふるまい（P0-4。1.6 は使わない。§3.5 の守りで止める）。
2. 途中の回で規則を変え `.futureEvents` した時の分かれ方・後ろの `calendarItemIdentifier`・切り離された回（例外）の行方・回数の残り（P0-3・P0-13・P0-14・P0-15）。
3. 「しない」を途中の回で `.futureEvents` した時の結果（P0-5・P0-14）。
4. 6 つの規則を保存して読み戻した時の `daysOfTheWeek`・`daysOfTheMonth`・`monthsOfTheYear`・`firstDayOfTheWeek`（P0-7。2 週ごとは 2 の見込み: `EKRecurrenceRule.h:116`）。
5. `EKRecurrenceEnd(end:)` の時刻と最後の日の回、読み戻し（P0-8）。未来の始まりで UNTIL が消える報告（Apple Developer Forums、macOS 15.4.1、返事 0）が iOS 27 で起きるか。
6. 1/31 の毎月・2/29 の毎年の展開（ローカルは P0-9。iCloud・Exchange・ほかの CalDAV は見られない）。
7. 新しい `EKEvent` の既定の `timeZone`（P0-10）。
8. 切り離された回の `recurrenceRules`（P0-11）。
9. 長すぎの断りの境（P0-12）。
10. iOS 27 の「カレンダー」のアプリの「カスタム」と回数の終わりの字・並び（§8.1 の「§9 の字の通し」でリードが手元のシミュレータで読む）と、そのアプリが作る 6 つの形と終わりを `classify` が同じ選びに読むか（P0-17。違えば §3.3 の「見た形だけを足す」）。
11. サーバが規則を受けない時の見え方（端末の保存は通るか）。
12. （P0 の CI の代わり道を使う時だけ。0m-33 で既定は使わない）CI の別のシミュレータに `simctl privacy grant calendar` が iOS 27.2 で効くか。
13. `event.repeat.end.times` の組（`.one`・`.other`）での L-2・L-6 の数え方（D2 の前に lint で。§7.1）。
14. 1.5.1 の 16 言語の版のローカライズ・審査の詳細の id（T0' の GET）。
15. 12/17 の控えの `v5-read/` に、§6.6 の一覧の zip がどれだけあるか（S0'。R151:3906 で控えた事は分かっている）。
16. 年末年始の審査の遅れ（推定のまま）。
17. 出席者のある予定で規則を変えた時、相手に知らせが届くか（鍵で避けるので確かめない）。
18. 案 S の 2 つの書き込み（`commit: false` と `store.commit()`・`store.reset()`）のふるまい（§3.14 に当たった時だけ。P0-3S・P0-5S）。
19. 本物の端末の iCloud での、途中の回の変更の分かれ方（§9 の行 3。P0 はローカルだけ）。

### 12.2 出典

- コード・テスト・CI・docs: main 6e5cc15 の木（各所に file:line）。下調べの 4 つのメモ（予定の道・テストと CI・段取り・プラットフォーム。scratchpad の r16/notes。repo に入れない）は、**S0 で手元の控えの場所の日付のフォルダへ写し、写した事を `docs/R1_6.md` に書く**（scratchpad は毎日 0:00 に消える）。第 1 版では、下調べだけを元にしていた【事実】を、読み直して file:line か git の命令で書き直した。下調べの数えだけの物は【推定: 下調べの数え】と書いた。
- 手元の asc151（`base151.py`・`whatsnew151.py`・`release151.py`。repo に無い道具。行番号は手元の物）。
- [H] Xcode の iPhoneOS SDK の `EventKit.framework/Headers`・`EventKitUI.framework/Headers`（EKRecurrenceRule.h・EKRecurrenceEnd.h・EKEventStore.h・EKEvent.h・EKError.h・EKEventEditViewController.h）。読んだのは手元の Xcode の iPhoneOS 27.3 の SDK（CI は 27.2）。
- [S] iOS シミュレータのランタイムの EventKit・EventKitUI・CalendarUIKit・CalendarFoundation の ja・en の Localizable.strings（読んだだけ）。
- [D] Apple Developer Documentation: EKRecurrenceRule（https://developer.apple.com/documentation/eventkit/ekrecurrencerule）、EKRecurrenceEnd（https://developer.apple.com/documentation/eventkit/ekrecurrenceend）、Creating a recurring event（https://developer.apple.com/documentation/eventkit/creating-a-recurring-event）、EKCalendarItem.recurrenceRules（https://developer.apple.com/documentation/eventkit/ekcalendaritem/recurrencerules）、EKCalendarItem.timeZone（https://developer.apple.com/documentation/eventkit/ekcalendaritem/timezone）、EKEvent.isDetached（https://developer.apple.com/documentation/eventkit/ekevent/isdetached）、EKSpan（https://developer.apple.com/documentation/eventkit/ekspan）、EKEventStore.save(_:span:commit:)（https://developer.apple.com/documentation/eventkit/ekeventstore/save(_:span:commit:)）、Accessing the event store（https://developer.apple.com/documentation/eventkit/accessing-the-event-store）、TN3132（https://developer.apple.com/documentation/technotes/tn3132-changes-eventkit-and-eventkitui-in-ios16）、TN3153（https://developer.apple.com/documentation/technotes/tn3153-adopting-api-changes-for-eventkit-in-ios-macos-and-watchos）、EKEventEditViewController（https://developer.apple.com/documentation/eventkitui/ekeventeditviewcontroller）。
- [R] RFC 5545 §3.3.10（https://www.rfc-editor.org/rfc/rfc5545#section-3.3.10）。
- [M] Microsoft Graph recurrencePattern・recurrenceRange（https://learn.microsoft.com/en-us/graph/api/resources/recurrencepattern、https://learn.microsoft.com/en-us/graph/api/resources/recurrencerange）、Exchange CDO RecurrencePattern.DayOfMonth。
- [3] 第三者の記事（2020 年。iPhone・iPad の「繰り返しの終了」は「しない・指定日」だけ、と書く。iOS 27 では未確認）。
- Apple Developer Forums「EKRecurrenceRule until date ignored or lost」（https://developer.apple.com/forums/thread/789739）。

---

## 13. 記録

| 版 | 日時 | だれ | 替えたこと |
| --- | --- | --- | --- |
| 下書き（第 0 版） | 2026-12-18 08 時台 JST | 契約の下書きの役 | 初めの形。L43 の (A) を既定に、§0〜§13。お尋ね 2 つ、決めどころ 0m-1〜0m-30、確かめ表 8 行 |
| 第 1 版 | 2026-12-18 08 時台 JST | 見直しの直しの役（リードの S0 の見直しの 3 つの見方、50 件） | 配線の表を全部の所に（言葉の写真・ja-baseline.yml・compat の m1・MUTATIONS）、枝の表（alt は通しの run、m1 は Build and test＋compat）、P0 は手元だけ。記録の 3 行の並びと `open` の 1 か所。前の回が替わる時の作り（§3.14、案 S・案 F、字だけの直しをしない）、P0-14〜P0-17。`.ruleOff` の赤い字、注記の出し分け、回数の複数形の組と `%@`、元の表のファイル、書く前の守り（`stale`・`lock`、キー `event.error.repeatChanged`）、`firstDayOfTheWeek` 0 と 2、UI テストは引数で（`end-before`）、写真モードの読む所。§0 の弱め・制限・戻せない事・お尋ねの期日。§9 を 9 行に（端末ごと、日付と時刻の入れ方、同じ端末だけで見比べ、「予定の登録先」、ICLOUD の抜け道、終わったら、「?」、任された時）。D0 の通しの run と関門 14、c2 より前の push、表の見出し（5 列）と版の行の守り、§7.2・§7.3 を道具の形に（K-8・NOTE_EDITS・27 行目）、SUPPORT の K-8、道具の legal の道外し、揺れの決まり（C151 の字・厳しく読むテストの名前）、§5.6 の行（関門 2・アイランドほか）と V5 の閉じた一覧（0m-31）、同じコードの数え方（0m-35）。決めどころ 0m-31〜0m-35。行番号・数の直し |
| 第 1 版の S0 の直し | 2026-12-18 09 時台 JST | リード | 0m-2 を「main の CI の後にリードが `origin/r151` を main へ `--no-ff` でまとめ（docs だけ、件名の頭に `[skip ci]`）、`r16` はその main から作る」に替えた（関係の 103・107・150・659・667・805・897 行）。わけ: 公開の main に誤った提出時刻（00:59）を残さない。まとめは main d970275（`docs/R1_6.md` の S0） |
