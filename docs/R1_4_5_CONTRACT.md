# 1.4.5 実装契約（手書きの同期を速くする）

> **第 4 版（2026-12-03 10:08 JST）**: リード（直し: 作る役）。第 3 版を、見直し round 3（15 件: 中 3・低 12）とリードの決め N1〜N3（0j-48〜0j-50）で直しました。変更の一覧は §13、1 件ずつの扱いは scratchpad の `wf145/review/round3-dispositions.md`。
>
> **第 3 版（2026-12-03 09:27 JST）**: リード（直し: 作る役）。第 2 版を、見直し round 2（33 件: 中 5・低 28）とリードの決め M1〜M5（0j-43〜0j-47）で直しました。変更の一覧は §13、1 件ずつの扱いは scratchpad の `wf145/review/round2-dispositions.md`。
>
> **第 2 版（2026-12-03 08:29 JST）**: リード（直し: 作る役）。第 1 版（2026-12-03 07:4x JST。ファイルの時刻 07:46、下書き: 作る役）を、見直し（データの守り・iOS と CloudKit・抜けの 3 つの目、46 件: 高 2・中 20・低 24）とリードの決め L1〜L7（0j-25〜0j-31）で直しました。変更の一覧は §13、1 件ずつの扱いは scratchpad の `wf145/review/round1-dispositions.md`。
>
> 本人の 2026-12-03 の言葉「同期方法の改善は、前倒しした方が良いかもしれません」と、2026-12-01 のお客さまのレビューを受けて、1.5（枝 `r15`、D1 の段）と並べて作る小さな版の約束です。
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§0.4 の問いは 1 つです（答えが無ければ既定で進めます）。§9 の確かめ表は、TestFlight のビルドが届いたときに Claude が番号を書いて改めて渡します（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.4.5 の作業はこの文書に従います。元は、`r15` の `docs/REVIEWS.md` §1（レビュー・読み・決めたこと。main にはまだ無い）、`r15` の `docs/M7_PLAN.md:531`（「同期の版」の行）、5 つの地図（scratchpad の `wf145/maps/` の `writer.md`（送る道）・`receiver.md`（受け取る道）・`ui.md`（画面・予定・文）・`safety.md`（守り・テスト・凍結）・`process.md`（進め方））、[R1_2_3.md](R1_2_3.md) §1.3（裏で使える時間を受け入れた弱点、:53-56）、[R1_4_4_CONTRACT.md](R1_4_4_CONTRACT.md)（節の形・CI・出し方の前例）です。**食い違う所はこの文書が優先**です。結果と前もっての宣言は `docs/R1_4_5.md` に書きます（§13 は契約の版の記録だけ）。
>
> **材料と行番号**: 行番号は枝 `r145` の 5583b0e（= origin/main = 公開中の 1.4.4）。`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.4.4 の確かめた commit b12b648 と 1 バイトも同じ（`git diff --stat b12b648 HEAD -- Sources TegakiKit Tests tools .github project.yml` が 0 行【事実】）。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。`r15` は scratchpad の `r15`（3bb4a9d。第 4 版の時点では e1bfc07 まで進んでいる、§8.6）。印: 【事実】はコードか記録で確かめた事（行は `/usr/bin/grep -n` か `sed -n` で読んだ）、【推定】は事実から考えた事、【未確認】は確かめられなかった事（実機・Apple の資料で見ていない事を含む）。決定の番号は **0j-1〜0j-50**（§11。1.5 の 0i-n の次の字。0j-25〜0j-42 は第 2 版で、0j-43〜0j-47 は第 3 版で、0j-48〜0j-50 は第 4 版で足した）。

---

## 0. まとめ（本人向け）

### 0.1 1.4.5 ですること

12/1 のレビュー「同期しても反映されるまでかなり時間がかかる」と、12/3 のお言葉「同期方法の改善は、前倒しした方が良いかもしれません」のとおりに、**手書きの同期を速くする**小さな版です。1.5（指で予定）の前に出します。

**今（1.4.4 まで）**
- 書いた端末は、最後の線から **約 3〜4.5 秒** 待ってから iCloud へ送ります。その前にホーム画面へ戻ったりアプリを閉じたりすると、送るのが止まり、**その端末で次にアプリを開くまで、もう 1 台に届かない**ことがあります（書いた線は消えません）。
- 開いたままの端末は、**自分からは取りに行きません**。頼りは iCloud からの知らせ（届かないこともあります）、アプリの切り替え、設定の「今すぐ同期」だけです。
- 回線が切れると、15 秒から倍々に、最大 5 分おきに試します。回線が戻ったことにはすぐ気づきません。
- 画面の上の ☁ を押すと、設定が開きます。設定の「今すぐ同期」は手書きだけで、予定は読み直しません。

**1.4.5 では**
- 書いた端末は、**アプリを離れた時（ホーム画面・ほかのアプリ・アプリの切り替え画面）に待たずに送り始め**、iOS が許す間（ふつう数十秒まで。iOS が決めます）送り続けます。送る前に、いつもどおり iCloud の新しい分を先に受け取ります。
- 開いている端末は、**30 秒ごと（携帯回線では 60 秒ごと）に iCloud を見に行きます**。アプリに戻った時は、すぐと、5 秒後と、15 秒後にも見に行きます（相手がまだ送り終えていない時のため）。低電力モード・低データモードの時と、Mac で使う時は、30 秒ごとには見に行きません。
- 回線が切れて同期できずに待っていた時は、回線が戻ってから **2 秒ほどで同期**します（開いていただけで同期を待っていなかった時は、次に見に行く時（30 秒以内）に取ります）。
- **☁ を押すと、すぐに同期**します（iCloud まで届くと「同期済み」と出ます）。設定は、☁ のすぐ隣の ⚙ から開きます（問い 1）。iCloud から「少し待って」と言われている間は、☁ を押しても「同期中…」と出るだけで（「同期済み」とは出ません）、待ちの時間が過ぎてから同期します。
- ☁ と、設定の「今すぐ同期」では、**カレンダーの予定も** iOS に取りに行かせてから読み直します（実際に取りに行くかは iOS が決めます）。設定の「今すぐ同期」の同期そのものは、今までと同じです。
- 確かめのために、**TestFlight の版だけ**、同期にかかった秒数を端末の中に記録します。外へは送りません。設定 › 情報 で「バージョン」を長押しして出る「記録」で見られます。
- 目安: 2 台とも開いていて Wi-Fi なら、書いてから相手に出るまで **長くても 40 秒ほど**（iCloud の知らせが届けば数秒〜十数秒）【推定: 送る側 3〜4.5 秒 ＋ 見に行く間 30 秒 ＋ 取る時間。本物の秒数は確かめ表で見ます】。

### 0.2 変わらないこと

- 書いた線の保存の形・iCloud の記録の形・書き出しの形は変えません。**今までの手書きは 1 本も変わりません**。2 台の線を合わせる決まり（消した線は消えたまま）も変えません。
- アカウントの守り（別の Apple アカウントの iCloud へ送らない・混ぜない）は 1.2.3・1.2.4 のまま使い、新しい送り方もすべてそれを通します。1.4.4 からある弱い所（iPad で「設定」を横に並べて切り替えた時・Mac で使う時の短い間）も同じで、新しくは閉じません（§0.6）。
- ほかの端末の「全て消す」は、これまでどおり全部の端末に当たります。1.4.5 の離れる時の送りは、先に iCloud を見てから送るので、消した手書きが iCloud に戻ることは 1.4.4 より起きにくくなります（その時にこの端末で書いたばかりの線も、いっしょに消えます。1.4.4 と同じ決まりです）。ただし、開いたまま書き続けている間の送り（書いてから約 3〜4.5 秒後）と、離れる前にもう始まっていた送りは、今までどおり先に iCloud を見ないので、ほかの端末で消した直後のページを、まれに古い線ごと iCloud に戻すことがあります（1.4.4 からあることで、1.4.5 は 30 秒ごとに見に行くので、その間が短くなります。§10）。
- 画面の見た目（☁ の形と字、設定の画面）、週・日・月・年のページ、横につなげる設定、等倍、利き手、ツールバー、ペンの色は、そのままです。データは集めません。広告もありません。値段も同じです。iOS 17 以上で使えるのも同じです。
- 1.5（指で予定）は入っていません。1.5 は 1.4.5 の後に出します。
- **iOS が決めることは変えられません**: iCloud からの知らせが届くかどうか、裏で動ける秒数、アプリの切り替え画面でアプリを上へ払って終わらせた時（その瞬間にアプリは止まります）。

### 0.3 版の番号・順番・目安の日

- 版の番号は **1.4.5** です。1.4.4 の次、**1.5 の前**の小さな版です。1.5 の番号は変えません（1.5.1 から後も同じ）。
- 1.4.5 は今の公開中の 1.4.4 から作ります。**1.4.5 を先に審査に出して公開し、1.5 はその後に審査に出します**（1 つのアプリで審査に出せる版は 1 つずつと見ているためです。また App Store は、前に出した版より小さい番号を受け付けないと見ているので、1.5 が先に通ると 1.4.5 は出せなくなります）。
- **お渡しする 1.5 の TestFlight には、必ず 1.4.5 の中身を入れます**（1.4.5 の自動の確かめが済んだ中身を、1.5 の枝に先に入れます。ここは本人の言葉は要りません）。1.4.5 の中身が入っていない 1.5 は、TestFlight に上げません。1.4.5 の公開の後に、公開の記録だけをもう一度 1.5 の枝に入れます。
- そのため、**1.5 の TestFlight・確認ページ・確かめ表は 12/10 ごろから**にずれます（1.5 の約束の日付は、1.5 の約束の方で書き直してお知らせします）。
- 年末の前（12/18 めど）に 1.4.5 と 1.5 の両方を出すことをねらいます。12/18 までに出せなかった版は、年末年始（12/19〜1/4）は審査に出さず、1/5 から出します。

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/3 | この約束（第 3 版）と記録の骨組み。自動の確かめの準備 | このまとめを読む。問い 1 に答える（答えが無ければ既定） |
| 12/3〜12/5 | 作る（新しい部品とテスト）・見直し | なし |
| 12/4〜12/6 | 新機能の文（16 の言葉）・サポートページ（日本語・英語）・審査メモ | なし |
| 12/6 | 1.4.5 の最後の自動の確かめ。済んだ中身を 1.5 の枝にも入れる | なし |
| 12/6〜12/7 | TestFlight 1.4.5（ビルド 35 の見込み）と確認ページ | 確かめ表（§9。2 台を使います）、「この内容で入れてよい」 |
| 12/7〜12/8 | 1.4.5 を審査に提出（手動公開） | 「1.4.5を審査に提出して良い」 |
| 12/8〜12/9 | 審査が通ったら公開 → 本流にまとめ → 公開の記録を 1.5 の枝に入れる | 「1.4.5を公開して良い」「まとめて良い」 |
| 12/8〜12/9 | 1.4.5 の中身が入った 1.5 の、最後の自動の確かめ | なし |
| 12/10 ごろから | TestFlight 1.5（ビルド 36 以上）と 1.5 の確認ページ（1.5 の約束のとおり） | 1.5 の確かめ表と言葉 |
| 12/10 | 1.4.5 の TestFlight がまだ渡せていなければ、お知らせします | — |
| 12/18 | 年末の前の最後の提出日の目安（12/19〜1/4 は審査が遅れることがある。確かな話ではありません） | — |

- 自動の確かめは 1 回に 1 時間半〜2 時間かかり、1.5 の確かめと同時には走らせません。1.4.5 の TestFlight を渡すまでは、1.4.5 を先に回します。直しが要れば、日が 1 日ほどずれます。進められる所は前倒しします。
- **1.5 の TestFlight は、1.4.5 の確かめ表が終わるまで配りません**（2 つの版が同じ時期に届いて迷わないように）。

### 0.4 本人にお願いすること（言葉と操作の一覧。ほかの節はここを指します）

- **問い 1 つ**（「既定で」の一言で構いません。12/6 の最後の自動の確かめの前までにお答えが無ければ、既定で作ります）:
  1. 画面の上の ☁ を押した時、**A すぐに同期する**（終わると「同期済み」。設定は隣の ⚙ から）と、B 今のまま設定を開く、のどちらにしますか。**既定: A**（レビューの「時間がかかる」に、受け取る側ですぐ効く手当てになるため。⚙ はどの画面でも ☁ のすぐ隣にあります）。iCloud にサインインしていない時と、別の iCloud アカウントの時は、A でも今までどおり設定が開きます（理由と手当てが設定にあるため）。
- **確認ページ 1 回（12/6〜12/7 ごろ）**: 新機能の文（16 の言葉）、サポートページの変わる所（日本語・英語）、審査メモ、「書いてから相手に届くまで」の段ごとの見込みの秒数（自動の確かめは本物の iCloud を使わないので、本物の秒数は確かめ表と端末の記録で見ます）、端末の「記録」の見本を 1 つのページで見せます。「**この内容で入れてよい**」の言葉をください。アプリの画面の字（設定や案内の文）は変わりません。
- **TestFlight 1.4.5 の確かめ表**（§9）。**同じ Apple アカウントの 2 台（iPad Pro 13 と iPhone）で行います。本人の端末でしか確かめられません**（自動の確かめは本物の iCloud に触れないため）。iPhone Duo の行は「—」で構いません。古い版を残しておく端末は要りません（4 台とも 1.4.5 にして構いません）。
- **言葉**: 「**この内容で入れてよい**」「**1.4.5を審査に提出して良い**」「**1.4.5を公開して良い**」「**まとめて良い**」（公開した 1.4.5 を本流にまとめ、公開の記録を 1.5 の枝にも入れること。1.4.5 の中身そのものは、自動の確かめが済んだ時に先に 1.5 の枝へ入れます。こちらは本流ではないので、お言葉は要りません）。前もってまとめてもらっても構いません（1.4.4 と同じ）。**本人がご自分の端末で確かめていない版は出しません。** 審査で戻されてアプリを直したときは、前にもらった公開の言葉は使いません。
- **年齢区分の新しい問いが App Store Connect に出たときだけ、お聞きします**（答えは本人の言葉でいただきます）。

### 0.5 本人が決めなくてよいこと

- 作り方（今の同期の仕組みはそのまま使い、新しい部品を足すだけ）、見に行く間隔（Wi-Fi 30 秒・携帯回線 60 秒）、低電力モードと Mac では 30 秒ごとには見に行かないこと、テスト、訳の手順、提出の道具。どれも既定で決め、理由を §11 に書きました。
- 1.5 との順番（1.4.5 が先。1.5 の TestFlight は 1.4.5 の中身を入れて 12/10 ごろから。1.5 は 1.4.5 の公開の後に提出）。
- 時間の記録を TestFlight の版だけにすること（App Store の版では何も記録しません）。
- 前にお答えいただいたことは、そのとおりです。もう一度お聞きすることはありません。
- **言っていただければ替えられること**（問いにはしません）: 見に行く間隔（たとえば 15 秒）、アプリに戻るたびに予定も iOS に取りに行かせること、☁ の長押しで設定を開くこと。**同期の直しを 1.5 に入れて一緒に出すこと**（そのときは 1.4.5 を出さず、1.5 の確かめ表と文をやり直すので、同期の直しが届くのも 1.5 が出るのも遅くなります）。

### 0.6 知っておいてほしいこと

- **電池と通信**: 開いている間の見に行く 1 回は、iCloud への小さな問い合わせ 1 つと、端末の中の同期の控えの書き直し 1 回です。画面が自動で消えれば見に行くのも止まるので、1 日中続くのは、iPad の自動ロックを「なし」にして壁のカレンダーのように開きっぱなしにした時だけです（そのときは Wi-Fi で 1 日約 2,880 回【計算: 86,400 ÷ 30】）。**低電力モード・低データモード・本体が熱い時は、見に行きません**（iCloud の知らせ・アプリへの戻り・☁ では今までどおり同期します）。電池の減りが気になったら言ってください。間隔を延ばせます。
- **アプリの切り替え画面で上へ払って終わらせると**、その瞬間にアプリは止まります。送り終える前だと、その端末で次に開くまで届きません（線は消えません）。終わらせた端末には、次に開くまで iCloud からの知らせも届きません。ホーム画面に戻るだけなら、1.4.5 は iOS が許す間、送り続けます。
- **Mac で使う時と、iPad で「設定」を横に並べて（Split View・Slide Over）Apple アカウントを切り替えた時**: 切り替えの知らせが届くまでの短い間は、1.4.4 と同じく、別のアカウントの分を見分けにくいことがあります（めったに起きません）。1.4.5 は開いている間に見に行く回数が増えるので、その短い間に見に行く回数も 1.4.4 より増えます。そのため Mac では 30 秒ごとには見に行きません。Apple アカウントを切り替える時は、てがきカレンダーを閉じてからにすると確かです（念のためのお願いです。サポートページには書いていません）。
- **Google の予定**は、iOS の「設定」の「データの取得方法」で決まる間隔で端末に届きます（今までどおり）。1.4.5 の ☁ と「今すぐ同期」は iOS に取りに行くよう頼みますが、取りに行くかは iOS が決めます。
- **古い版（1.4.4 まで）の端末では**、今までどおり、書いてすぐ閉じると次に開くまで届かないことがあり、開いたままでは取りに行きません。iPad と iPhone の両方を 1.4.5 にしてください。データの形は同じなので、古い版と混ぜても線は失われません。
- 「記録」の秒数は、iCloud の時計とこの端末の時計の差を含みます（数秒ずれることがあります）。
- **設定を開いている間も** 30 秒ごとに見に行くので、そのたびに設定の同期の行が 1 秒ほど「同期中…」になり、その間は「今すぐ同期」が押せないことがあります（画面の上の ☁ は、ならして「保存済み」のままです）。

---

## 1. 土台・決定・範囲

### 1.1 土台のコード

- 枝 `r145` は **main 5583b0e（公開中の 1.4.4）から切る**（0j-1）。1.4.4 と違い、前の版の枝から前倒しで切るのではないので、**「main を r145 に入れる」段は無い**（R1_4_4_CONTRACT §1.1・0h-39 の形は使わない）。
- 基準のビルドは **b12b648（ビルド 34、1.4.4 の審査に出したビルド）**、基準の通しの run は **46435922519**（b12b648）【事実: `docs/R1_4_4.md:437`・:514】、同じコードの Duo の run は **46492587976**【事実: 同 :460】、TestFlight のビルド 34 の run は 46492510193【事実: 同 :461】（変異の run は 46492502575、同 :459。process の地図 §0）。
- 版は `MARKETING_VERSION "1.4.5"`（今は `project.yml:23` で "1.4.4"【事実】）。配る先は iOS 17.0 のまま（`project.yml:21`）、`TARGETED_DEVICE_FAMILY "1,2"`（`project.yml:22`）も変えない。`UIBackgroundModes` は `remote-notification` だけのまま（`project.yml:96-97`【事実】。`beginBackgroundTask` に新しい裏の仕組みの宣言は要らない【推定】、§12.1）。
- ビルドの番号は testflight.yml の run 番号（`CURRENT_PROJECT_VERSION="${{ github.run_number }}"`、`testflight.yml:295`【事実】）。最後の run は #34（`r144-v-b12b648`）で、1.5 はまだ TestFlight に上げていない【事実: process の地図 §5（`gh run list` を読んだ）】。だから 1.4.5 が先に上げれば **35**。落ちた run も番号を使うので、字は「**35 以上**」と書く。1.5 の契約は「ビルド 35 以上」（`r15` の `docs/R1_5_CONTRACT.md:80`【事実】）なので、1.5 が 36 以上になっても字は合う。
- この Mac には Xcode もシミュレータも無い（Command Line Tools だけ）。TegakiKit は `swift build` と KitChecks、アプリは `tools/typecheck/typecheck.sh`（`TYPECHECK_DEFINES=DEBUG` で `#if DEBUG` も見る）まで。**iOS の本当のビルド・単体テスト・UI テストは GitHub Actions の CI だけ**。作る人は commit の前に typecheck を DEBUG あり・なしの 2 回通す。Xcode 27.2（27B52）・XcodeGen 2.46.0 は 1.4.4 と同じで、道具は替えない。

### 1.2 本人の依頼と決定

**お客さまのレビュー（2026-12-01 10:32 JST、日本、★4。公開されている字のまま。`r15` の `docs/REVIEWS.md:7-11`【事実】）**: 題「とても使いやすい・・・けど」。「同期しても反映されるまでかなり時間がかかるので改善希望」「写真やPDFなどのデータをアップできるとすごく良い」「課金をするか悩み中です」。返信は 12/3 01:27 JST に送った（本人「この内容で返信してよい」の後。同 :25-28）。

**本人の言葉（2026-12-03、そのまま）**: 「同期方法の改善は、前倒しした方が良いかもしれません。」（時刻はリードがチャットの記録から埋める【未確認】。1.4.4 の前例どおり、出どころの無い時刻は書かない）

**リードの決定（2026-12-03）**: 同期の改善を **1.4.5 として 1.5 の前に出す**。**main（1.4.4）から作り**、1.5（枝 `r15`、D1 の段）と**並べて作る**。これは `r15` の `docs/REVIEWS.md` の「決めたこと」の 1（「1.5 の次の小さな版」、:32）と 3（SUPPORT.md:72 の直しは 1.5 の D2 で、:34）を替える（§7.4・§7.5、0j-25・0j-19）。

**リードの決定（第 2 版、2026-12-03。見直しの L1〜L7）**: (L1) 1.4.5 を先に審査に出して公開する。本人に渡す 1.5 のビルドには必ず 1.4.5 のコードを入れる: **1.4.5 の確かめた commit（タグ `r145-v-<sha>`）を 1.5 の V の前に `r15` へ `--no-ff` で入れ**（main ではないので本人の言葉は要らない）、1.4.5 の公開の後に main をもう一度 `r15` へ入れる（違うのは公開の記録だけ）。1.4.5 のコードの無い 1.5 のビルドは TestFlight に上げない（0j-25、§8.6）。(L2) 前面の後の追いかけは門 3 をかけない（0j-26）。(L3) 離れる送りは `.active` から離れる時だけ（0j-27）。(L4) 新しいきっかけは、どれもサーバの待てを破らない（0j-28）。(L5) 凍結のファイルは既定で 1 バイトも変えず、残る穴を正直に書く。Mac では定期の取得をしない（0j-29）。(L6) 離れる送りは `syncNow()`（pull が先）（0j-30）。(L7) 新しい部品は待てる `settle()` か `Task` を返す（0j-31）。
- 順の根拠: 「1 つのアプリで審査に出せる版は 1 つずつ」【推定: `r15` の `docs/R1_5_CONTRACT.md:69`・`docs/R1_4_4_CONTRACT.md:48` も【推定】。§12.1 の 10】。「App Store は前に出した版より小さい番号を受け付けない」【推定: `docs/M7B_CONTRACT.md:1086` の字。Apple の資料では見ていない】。だから 1.5 が先に通ると 1.4.5 は出せなくなる。

**この契約での読み方**:
- 「かなり時間がかかる」の主な原因は、書いてすぐ閉じた時の送り残しと、開いている端末が取りに行かないことの組み合わせと読む【推定: `r15` の `docs/REVIEWS.md:13-23` の読み。実機ではまだ測っていない】。レビューの「同期」が手書きか予定かは分からないので、予定の読み直しも入れる（M7_PLAN の行のとおり）。
- 1.2.3 で受け入れた弱点「`beginBackgroundTask` を使っていない。裏で動けるのは数秒」（`docs/R1_2_3.md:53-56`【事実】）を、この版で取り消す。

**前からの決まり（R1_4_4_CONTRACT §1.2 と同じ）**:
- 進め方: 「予定に拘らず進める」（11/13）、「どんどん進めて」（11/20）、進められる物は前倒し（11/8）、「計画に囚われることはありません。／どんどん進めていきましょう。」（11/29 18:54）。途中で許可を取らず、既定で決めて記録し、最後にまとめて報告する。
- 本人の言葉が要るのは、確認ページ・提出・公開・main へまとめる の 4 つと、本人が選ぶこと（§0.4 の問い 1）と、実機の確かめだけ。
- **本人が自分の端末で確かめていない版は出さない**。Duo の行は「—」。
- Web 版は変えない（ほかの Pages は出さない約束）。公開の日に出すのは SUPPORT の 2 ページだけ。
- 本人の端末: iPad Pro 13・iPad Air 11・iPad mini・iPhone（18 Pro Max）。Duo は持っていない。今の版は App Store の 1.4.4 か TestFlight の 1.4.4【未確認】。1.4.5 では古い版を残す行を作らない（0j-17）ので、自動アップデートのお願いは無い。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 版 1.4.5、CI の枝の配線（`r145*`）、J-4 の基準を b12b648 に、新しいテストのクラスを速い道の組と同期の繰り返しの段に | 0j-1・0j-20 | C | D0（クラスの名前は前倒しで）・D1 |
| 2 | (a) 画面を離れる時に待たずに送り、iOS の時間をもらう（`LeaveSender`、新しいファイル） | 0j-4・0j-5・0j-6・0j-27・0j-28・0j-30・0j-31・0j-43・0j-46 | Y | D1 |
| 3 | (b) 開いている間の軽い定期の取得と、前面に戻った後の追いかけ（`ForegroundPacer`・`PowerState`、新しいファイル）、☁ のちらつきをならす | 0j-7・0j-8・0j-9・0j-12・0j-26・0j-28・0j-29・0j-46 | Y（画面の 1 行は S） | D1 |
| 4 | (c) 回線が戻ったらすぐ取る（`NetworkWatch`、新しいファイル。`NWPathMonitor`。2 秒待って始めるのはペーサー） | 0j-10・0j-28 | Y | D1 |
| 5 | (d) ☁ のタップで今すぐ同期、(e)「今すぐ同期」で予定も読み直す（`ManualSync`・`EventRefresh`、新しいファイル。画面と設定の数行） | 0j-11・0j-13・0j-14・0j-28・0j-47 | S | D1 |
| 6 | (f) 端末の中だけの時間の記録（`SyncTimeLog`、新しいファイル。`CloudKitDatabase.swift` の口、「記録」のシートに足す） | 0j-15 | Y（シートの 1 行は S） | D1 |
| 6b | サーバの待ての記録（`ServerWait`、新しいファイル。`CloudKitDatabase.map` の `.retryLater` の枝で書く）。新しいきっかけは全部これを見る | 0j-28 | Y | D1 |
| 7 | 新しいテスト（単体・UI）、変異 `r145-q-m1`、Duo | 0j-21・0j-22・0j-43 | Y・S・U・C | D1・D1c |
| 8 | 新機能の文（16 ロケール、`docs/store/locales.json` の ja の `whatsnewSource`）・審査メモ・宣伝文の取り込み（afc66fc の `promo.txt`）・SUPPORT（日英）・文書 | 0j-18・0j-19・0j-23・0j-45 | A・X・R・W・リード | D2 |
| 9 | 道具の写し（`asc144`・`confirm144`・`web144`・`d4watch144` を写して `*145`。元は 1.4.4 の記録として 1 字も変えない） | 0j-23 | リード | T0 |

### 1.4 範囲外（1.4.5 ではしない）

- **保存の形**: 線・ページ・`state.json`（`SyncState` の鍵 11 個、`TegakiKit/Sources/KitChecks/main.swift:2637` が言い切る【事実】）・書き出し `tegaki-app-export` v1 を変えない（K-5）。時間の記録は保存の形の外（§3.6）。
- **merge と墓標**: `InkPage.merge`・墓標・台帳（`DATA_1_1` の 12〜20 行目の InkModel ほか）に触れない。
- **CloudKit の形**: 新しい記録の型・ゾーン・購読を作らない。`InkPageRecord.swift`（`DATA_1_1` の 10 行目）を 1 バイトも変えない。`CloudKitDatabase.swift` の要求の作り（`savePolicy`・`qualityOfService`・`desiredKeys`）も変えない（足すのは時間の記録の口（§3.6）と、`map` の `.retryLater` の枝の `ServerWait.note` の 1 行（戻り値は同じ、§3.2）だけ）。
- **アカウントの守り**: 1.2.3・1.2.4 の G1〜G4・M1〜M3・H4 を変えない。保つだけ（新しい送り・取得は全部 `syncNow()` を通す、§2.1）。
- **同期の時間の決まり**: `SyncBackoff` の値（待ち 1.5 秒・15〜300 秒・取り直しの間 30 秒・知らせの予算 20 秒。`TegakiKit/Sources/InkModel/SyncBackoff.swift:8`・:10・:12・:16・:18【事実】）を変えない。TegakiKit の全部を変えない。
- **凍結の表**: 既定は 1 行も変えない（§4.4・0j-3）。
- **アプリの画面の字**（新しいキー 0。§7.1・0j-14）、店の写真の撮り直し（0j-23）、Web 版。
- **裏の仕組みの足し**: `BGTaskScheduler`・`UIBackgroundModes` の `fetch`/`processing`・`isLongLived` の送り（writer の地図 §5.5）。
- **今からある弱点で、凍結の中の直しになる物**（記録だけ、0j-24）: merge に失敗した記録を変更トークンが飛び越す（`SyncEngine.swift:751`）、購読を一度作ると作り直さない（:691-699）、`state.json` の書き込みに失敗した後の強制終了で送ったことのあるページが次の起動で積まれない（:163-167 の注と :227 の食い違い）【事実（読み）: receiver の地図 §1.4・R9、writer の地図 §2】。第 2 版で 2 つ足す: (4) 全消去より前に積まれ、端末の分の消去の後に始まった 1 周は、iCloud の分を `needsAccountCheck` だけで消す（全消去の仕事は必ず確かめから :369-371 だが、1 周の方は :477-478 で :532-541 の判断だけ）【事実（読み）】。1.4.5 は `.synced` で 1 周を積むきっかけを足すので、知らせの遅れた切り替えと重なる機会が少し増える【推定】。(5) 知らせの遅れた切り替え（Split View・Slide Over・Mac）で、印の出ない道（同じ日付のページ・一度も送っていないページ）は確かめ無しの前面の pull と push が通る（`docs/R1_2_4.md:10`、`docs/R1_2_3.md:314-315`）。1.4.5 は前面の取得の回数を増やすので、その間の回数も増える（0j-29、§10）。第 3 版で 1 つ足す: (6) 書いた後の待ちの送り（`run(.pushOnly)`、:1141-1157 → :1179-1182）は pull をしないので、ほかの端末の「全て消す」の後に、古い system fields → `recordNotFound` → G4 の確かめ（同じアカウント）→ 作り直し（:919-933）で、消したページを古い線ごと iCloud に戻しうる。前面で書き続けた時と、離れる前にもう積まれていた待ちの送り（直列の列で離れる 1 周より先に走る、`enqueue` :1185-1198）に残る【事実（読み）】。1.4.5 は離れる送りをこの形にせず（L13）、定期の取得でほかの端末の消去を受け取るまでの間が 30 秒以内に縮むので、1.4.4 より起きにくい【推定】。
- 1.5（指で予定）、**写真と PDF の取り込み（1.6、`r15` の `docs/REVIEWS.md` の決めたこと 2）**、1.6 から後の物。

### 1.5 1.4.4 から送られたもの

| 残り（元） | 1.4.5 で | 役 | 確かめ |
| --- | --- | --- | --- |
| `StoreKitSessionTests.testExpiringMakesItReadOnly` の揺れの見張り（R1_4_4_CONTRACT §1.5） | 同じ形で 2 回続けて落ちたら本当の落ちとして直す。それまで記録だけ | リード | 単体テスト |
| main の CI の Blank paper shots の揺れ（`docs/R1_4_4.md:579-584`） | 見張り。1.4.5 はこのジョブを変えない | C・リード | CI |
| 確認ページの道具の試験で、記録に V の節があると試験の V の節と重なって止まった（`docs/R1_4_4.md:539`） | `confirm145` で、記録に V の節があるときは試験の V の節を足さない形に直す（T0） | リード | 道具の試験 |
| CI の通しの長さ（写真のジョブの並べ方の見直し、`docs/R1_4_4.md:512`） | 1.5 へ渡した物（`r15` の `docs/R1_5_CONTRACT.md:198`）。1.4.5 は写真のジョブを足さないので見直さない | — | — |
| 決め 7・8・9（弱い差・ガラスの縁・状態バーの帯） | そのまま使う | リード | J-4・Duo |
| 1.4.3 から送った文の 3 件（pt-BR 等） | 1.5 が扱い済み（`r15` の `docs/i18n/REVIEW.md:4040` の §22）。1.4.5 はアプリの文に触れないので扱わない | — | — |
| CRA の見直しと、EU で 2026-12-09 より後に出す版の新しい製造物責任指令（`docs/R1_4_4_CONTRACT.md:171`、R1_4_3_CONTRACT §1.5。データの破損も損害になり、規約で制限できない、`docs/R1_4_3.md:204`） | 1.4.5 の公開の目安（12/8〜12/9）は 12/9 に重なる。1.4.3 の結論の根拠（「保存の形・同期・書き出しを変えない」、`docs/R1_4_3.md:206`）は、同期の時を変える 1.4.5 にはそのまま使えない【推定】。S0 でリードが `docs/R1_4_3.md:202-208` を読み直し、`docs/R1_4_5.md` に EU の節を書く（中身: 保存の形は変えないが、送る時と取る時を変える。守りは凍結の同期のテスト・同期の繰り返し・互換 131・関門 2 で示す）【未確認: 専門家には聞いていない】 | リード | **D4 の関門**（`r15` の `docs/R1_5_CONTRACT.md:201` の形にそろえる。0j-42）: S0 の読み直しで要るとした事が済んでいる |

---

## 2. 構成とファイル所有

1 つのファイルの持ち主は 1 つの役。commit は `git add <ファイル名>` で、持ち主のファイルだけを入れる。役の表は §8.3。**1.4.5 は役 Y（同期）を作る**（1.4.4 は作らなかった。前例は 1.3 の役 Y で、`SyncEngine` の口と新しいテストのファイルを持った）。ただし **Y も `Sync/SyncEngine.swift`（`DATA_1_1` の 11 行目）と `Sync/InkPageRecord.swift`（10 行目）を 1 バイトも変えない**（0j-3）。役 K（Kit）・L（台帳）は作らない: TegakiKit と、保存・merge・墓標・台帳の行に触れる直しが要ると分かったら止めて、契約を直す。

```
project.yml                                          C  MARKETING_VERSION "1.4.5"（だけ）
.github/workflows/build.yml                          C  r145 の配線（§6.1）、速い道の組（:841）に新しいクラスと凍結の同期のテスト 3 クラス、
                                                        同期の繰り返しの段（:994-1000）に新しいクラス、ui-tests の grep（:2284）に新しい UI テストのログの頭
.github/workflows/ja-baseline.yml                    C  基準のファイルを 1.4.5 に（FILE=）
.github/workflows/duo.yml                            C  枝 r145-duo*
tools/l10n/ja-baseline-ref-1.4.5.txt                 C  新しい。b12b64846220f0f90087751c81a0c31201373e9b の 1 行
Sources/TegakiCalendar/Sync/LeaveSender.swift        Y  新しい。(a) 画面を離れる時の送りと iOS の時間（§3.1）
Sources/TegakiCalendar/Sync/ForegroundPacer.swift    Y  新しい。(b) 定期の取得・前面の後の追いかけ・☁ のちらつきをならす（§3.2・§3.3）
Sources/TegakiCalendar/Sync/PowerState.swift         Y  新しい（ForegroundPacer.swift の中に置いてもよい）。電力の門の材料（§2.1、0j-46）
Sources/TegakiCalendar/Sync/NetworkWatch.swift       Y  新しい。(c) NWPathMonitor の包み（§3.3。2 秒待って 1 周を始めるのはペーサー）
Sources/TegakiCalendar/Sync/SyncTimeLog.swift        Y  新しい。(f) 端末の中だけの時間の記録（§3.6）
Sources/TegakiCalendar/Sync/ServerWait.swift         Y  新しい。サーバの待ての終わりの時刻（鍵付きの static、保存しない。§3.2・0j-28）
Sources/TegakiCalendar/Sync/CloudKitDatabase.swift   Y  足しだけ（戻り値と throw は 1.4.4 と同じ。§3.6）: map（:293-）の .retryLater の枝で
                                                        ServerWait に書く、ChangeBatch（:474-）に記録ごとの modificationDate と changeTag、
                                                        save（:212-249）と fetchChanges（:113-170）の await の後（main）で時間の記録
                                                        （材料を SyncTimeLog の純粋な関数に渡すだけ。namesOnly の取得は pull の行にしない）。
                                                        要求の作り（savePolicy・QoS・desiredKeys）は変えない
Sources/TegakiCalendar/Support/AppDelegate.swift     Y  :28 の後に 2 行（SyncTimeLog.enable(InkTrace.isAvailable)、ペーサーを始める）、
                                                        :32-38 に記録のきっかけ 1 行
Sources/TegakiCalendar/Sync/ManualSync.swift         S  新しい。(d)(e) ☁ のタップの決めと、☁ と「今すぐ同期」の 1 つの道（§3.4・§3.5）
Sources/TegakiCalendar/Calendar/EventRefresh.swift   S  新しい。(e) extension EventStoreModel の refreshFromSources()（§3.5）
Sources/TegakiCalendar/Views/CalendarRootScreen.swift  S  :1094（☁ の状態）・:1095（☁ のタップ）・:1189（今すぐ同期）の 3 行、scenePhaseChanged の 2 行
                                                        （:1743-1744 の G3 の注の後に 1 行・:1766 の前に 1 行）、appear() の :1582 の後に 1 行（起動の時の印）、新しい関数 2 つ（:3161-3163 の saveNow の後）、
                                                        LeaveSender の持ち方（:257 の paletteRoom の後に @State private var leaveSender、init の :563 で
                                                        ScreenPaths を 1 つ作って _paths と saveFirst に渡す。:553 の _paletteRoom の形。0j-49）
Sources/TegakiCalendar/Views/SettingsScreen.swift    S  onSyncNow を async に（:32）、syncNow()（:589-598）の回る印を終わるまで、
                                                        「記録」のシート（:336）の字に SyncTimeLog を足す
Tests/TegakiCalendarTests/（新しい）                 Y・S  §5.4（S は SyncWiringTests を含む）
Tests/TegakiCalendarTests/CloudKitDatabaseMapTests.swift  Y  凍結でない。ServerWait の 1 本（R1）を足すだけ
Tests/TegakiCalendarUITests/SyncTapUITests.swift     U  新しい。§5.5
docs/store/*/whatsnew.txt・review-note.txt・README.md の表の行・PROPOSALS_1_4_5.md・*/promo.txt（afc66fc の字）・
  locales.json（ja の whatsnewSource を 1.4.5 に）     A（訳は X、逆翻訳は R）。宣伝文の取り込みも A の D2（§7.2。T0 ではない）
docs/i18n/REVIEW.md（§24）・docs/i18n/back/store-1_4_5*.md  R
docs/SUPPORT.md・SUPPORT.en.md                       W  §7.4
docs/R1_4_5.md・docs/M7_PLAN.md・docs/REVIEWS.md・docs/DESIGN.md・README.md  リード  記録・§7.5
```

- **変えないもの**: `Sync/SyncEngine.swift`・`Sync/InkPageRecord.swift`・`Ink/InkTrace.swift`（`DATA_1_1` の 11・10・7 行目）と、凍結の表の全部の行（`tools/compat10/DATA_1_1.sha256` 20・`TegakiKit/Tests/Compat10/FROZEN.sha256` 11・`tools/span/TESTS_1_2_3` 8・`TESTS_1_3` 29・`TESTS_1_4_1` 16・`TESTS_1_4_2` 15・`TESTS_1_4_3` 19・`FIXTURES_1_3` 37・`FIXTURES_1_4_3` 9。合わせて **164 行**【事実: safety の地図 §0（r145 で `shasum -a 256 -c` が全部 OK）、`docs/R1_4_4.md:443` の「凍結 164 OK」】）。TegakiKit の全部（`SyncBackoff`・`SyncState`・KitChecks）。`Span/ScreenPaths.swift`・`Span/OnePageSession.swift`・`Span/SpanSession.swift`（r15 も ScreenPaths を替えている）。`Views/PageHeaderView.swift`・`Views/HeaderOrder.swift`・`Sync/SyncStatus.swift`（☁ の形・字・並び）。`Calendar/EventStoreModel.swift`・`EventKitService.swift`（r15 が大きく替えている。足すのは新しいファイルの extension だけ）。`tools/l10n/` のアプリの文と `Localizable.xcstrings`。`TestSleeper.swift`（凍結の 7 クラスが使う）。`store-shots.yml`・`testflight.yml`。
- **画面の字で守られた所**（凍結のテストがソースの字を読む）を崩さない: `.onChange(of: scenePhase) { scenePhaseChanged() }` はちょうど 1 つ、`scenePhaseChanged()` の本体に色の板の語を入れない（`Tests/TegakiCalendarTests/ColorPanelWiringTests.swift:93-111`【事実】、TESTS_1_4_2）。別の `.onChange(of: scenePhase)` を足さない（保存より先に送りが走りうる【推定】）。S は D1 の前に、`CalendarRootScreen.swift`・`SettingsScreen.swift`・`AppDelegate.swift`・`CloudKitDatabase.swift` の字を読むテストを `grep -rln` で全部挙げ直し、決まりを `docs/R1_4_5.md` に書く。今は **16 ファイル**【事実: `grep -rln` と `tools/span/TESTS_*.sha256` の照合（第 2 版）】: **凍結 11** = `ScreenEraseTests`・`SpanGuideSeenSpanTests`・`ScreenPathsSpanTests`（`CalendarRootScreen.swift` を読む :1900・:2005）・`WeekMemoSpanTests`・`SettingsPageSectionTests`（設定の Form の 1 段目の並びと body を読む :90・:108・:130-137・:228）・`ScreenshotModeSpanTests`（`SettingsScreen.swift` を読む :79-84）（以上 TESTS_1_3）、`HeaderTitleTests`・`ZoomFitWiringTests`・`PaletteMoveButtonTests`（TESTS_1_4_1）、`ColorPanelWiringTests`（TESTS_1_4_2）、`ScreenPathsMonthYearTests`（TESTS_1_4_3）。**凍結でない 5** = `OnePageRevealTests`・`PageHeaderRoomTests`・`PencilPhoneTests`（`CalendarRootScreen.swift` の code only を読む :717-727）・`SettingsScreenTests`・`SnapshotScaleTests`。1.4.5 が替える字（`onSyncTap`・`onSyncNow`・`InkTraceSheet`）を固定したテストは 0【事実: grep】。**`SettingsPageSectionTests` が設定の Form の節の並びを読むので、設定の同期の節に行や節を足さない**（§3.5 の決まりと同じ）。
- **r15 とのぶつかりを小さくする決まり**（§8.6）: `r15` が替えたファイル（`CalendarRootScreen.swift`・`build.yml` ほか）には、行の中の替えと、`r15` の塊から離れた所への足しだけを置く。`r15` が触れていないファイル（`Sync/` の凍結でない 4 つ、`Support/AppDelegate.swift`、`Views/SettingsScreen.swift`、新しいファイル）に置ける物はそちらへ【事実: `r15` の `git diff --stat 5583b0e HEAD` に `Sync/`・`AppDelegate.swift`・`SettingsScreen.swift`・`PageHeaderView.swift` は無い。`CalendarRootScreen.swift` の塊は :342・:1142・:1177・:1243・:1742・:1822 ほかで、:1094-1095・:1189・:1745-1771 には無い】。

### 2.1 接点（宣言。形の細部は持ち主が決めて記録してよい。守る事は注に書いた）

```swift
// Sync/LeaveSender.swift（役 Y、新しい）
/// 1.4.5（docs/R1_4_5_CONTRACT.md §3.1、0j-4〜0j-6・0j-27・0j-28・0j-30・0j-31）: 画面が .active から .inactive / .background に
/// 移った時（戻る途中の .inactive では動かない）、送る物があれば待たずに往復 1 周（SyncEngine.syncNow()。pull が先）を始め、
/// 終わるまで iOS の時間を持つ。エンジンの関門（G1〜G4・H4）は syncNow() の中でそのまま通る。サーバの待ての間は始めない。
/// CloudDatabase を直接呼ばない。エンジンの sleep を使わない。
/// 画面は @State で 1 つだけ持つ（第 4 版、0j-49）: View の struct に let で持つと、SwiftUI が View を作り直すたびに新しい LeaveSender に
/// なり、cameBack() の「前面にいた」の印と持っている時間の id が消えて、離れる送りが黙って動かなくなる（CI のどのテストも見つけない）
@MainActor final class LeaveSender {
    struct BackgroundTime {                      // 本物は UIApplication.beginBackgroundTask / endBackgroundTask。テストは立て役
        var begin: (_ name: String, _ onExpire: @escaping @MainActor () -> Void) -> Int?   // nil = もらえなかった（.invalid）。
                                                 // onExpire は begin から戻る前に呼ばれてもよい（§3.1 の期限のハンドラ）
        var end: (Int) -> Void
        var remaining: () -> TimeInterval?        // backgroundTimeRemaining（裏に入った時に 1 回だけ記録に書く）
    }
    init(sync: SyncEngine, engineLive: Bool, saveFirst: @escaping @MainActor () -> Void, time: BackgroundTime,
         serverWait: @escaping () -> Date? = ServerWait.notBefore, clock: @escaping () -> Date = Date.init)
                                       // engineLive（0j-46）: エンジンが本当に動くか（門 A）。SyncEngine の inactive・started は
                                       // private（SyncEngine.swift:94-95、凍結）で読めないので、作る側が渡す。アプリは
                                       // SyncEngine.usesCloudKit（:44-46。写真モード・XCTest のホスト・--no-icloud で偽。shared の
                                       // 分かれ :19-30 と同じ事実）を渡す。既定の値は置かない（テストは毎回はっきり渡す）
    @discardableResult
    func sceneLeft(background: Bool) -> Task<Void, Never>?   // paths.sceneLeft(…) の後に呼ぶ。始めた Task を返す（テストが待つ）
    func cameBack()                    // .active: 持っている時間を返し、「前面にいた」の印を立てる
    func settle() async                // 自分の Task が全部終わるまで待つ（テストは settle → engine.waitUntilIdle の順）
}

// Sync/ServerWait.swift（役 Y、新しい）
/// 1.4.5（0j-28）: CloudKit の「待て」（requestRateLimited・zoneBusy・serviceUnavailable・accountTemporarilyUnavailable）
/// の終わりの時刻。CloudKitDatabase.map の .retryLater の枝が書く（ヒントの秒、無ければ SyncBackoff.minimum の 15 秒）。
/// 鍵を掛けた static、メモリだけ（保存しない）。どのスレッドからでも呼べる
enum ServerWait {
    static func note(after seconds: TimeInterval?, now: Date = Date())   // 終わりの時刻は、今の値と新しい値の遅い方（縮めない。
                                       // map は失敗のたびに呼ばれるので、120 秒のヒントの後のヒント無し（15 秒）で短くしない。第 4 版、R1・MR2）
    static func notBefore() -> Date?   // まだ待つ時だけ値。過ぎていれば nil
    static func resetForTests()        // 書くテスト（R1・C9）だけが setUp と tearDown で呼ぶ（第 4 版）
}

// Sync/ForegroundPacer.swift（役 Y、新しい）
/// 1.4.5（§3.2・§3.3、0j-7〜0j-10・0j-12・0j-26・0j-28・0j-29）: 前面の間だけ、門（.synced・前面・回線・電力・サーバの待て）を
/// 通った時に syncNow() を 1 回。時計は自分の物（差し替えられる）。エンジンの sleep / pause に乗せない（TestSleeper.advance() が
/// 全部を起こすため）。Mac（isiOSAppOnMac）では定期の取得の時計を作らない（追いかけは作る）。
@MainActor final class ForegroundPacer {
    static let shared: ForegroundPacer          // engineLive: SyncEngine.usesCloudKit、power: .live、network: NetworkWatch。
                                                // AppDelegate が SyncEngine.usesCloudKit の時だけ start()
    struct Timing { var wifi: TimeInterval = 30; var cellular: TimeInterval = 60
                    var slack: TimeInterval = 2                    // 門 3 の余り（§3.2）
                    var followUps: [TimeInterval] = [5, 15]; var followUpSpacing: TimeInterval = 3   // 0j-26
                    var networkSettle: TimeInterval = 2            // 回線の戻りの 2 秒（§3.3。待つのはペーサー）
                    var idleAfter: TimeInterval? = nil; var idleInterval: TimeInterval = 120 }  // 既定は使わない（§8.5）
                                                // 第 3 版: 自分の間合い（失敗の後は倍）と longest を外した（§3.2、0j-7）
    init(sync: SyncEngine, engineLive: Bool, network: NetworkWatching, power: PowerState, clock: @escaping () -> Date,
         sleep: @escaping (TimeInterval) async -> Void, timing: Timing = Timing(),
         isMac: Bool = ProcessInfo.processInfo.isiOSAppOnMac, serverWait: @escaping () -> Date? = ServerWait.notBefore)
                                 // engineLive は LeaveSender と同じ（門 6、0j-46）。偽なら時計も追いかけも回線の受け手も作らない
    func start(center: NotificationCenter = .default)
                                 // center の UIApplication.didBecomeActiveNotification / willResignActiveNotification を受けて
                                 // becameActive() / resignedActive() を呼ぶ。network.start() と network.onChange もここで。
                                 // 2 回目は何もしない。テスト（同期の繰り返しの段を含む）は自分の NotificationCenter() を渡して post する
    func becameActive()          // 前面に来た（時計を動かし、+5・+15 秒の追いかけを積む）。知らせの受け手。テストが直に呼んでもよい
    func resignedActive()        // 前面を離れた（時計を止め、まだの追いかけを捨てる）
    var roundRunning: Bool { get }   // ペーサー（定期・追いかけ・回線）が始めた 1 周の間だけ真（☁ のタップの分け、0j-11）
    func header(for snapshot: SyncSnapshot) -> HeaderSync   // ☁ のちらつきをならす（0j-12）: ペーサーの 1 周で .syncing かつ
                                                            // dirtyCount == 0 の時だけ .synced の見出し。ほかは snapshot.status.header
    func settle() async          // 自分の Task（時計・追いかけ・回線の戻りの 1 周）が今の 1 周を終えるまで待つ
}

// Sync/PowerState.swift（役 Y、新しい。ForegroundPacer.swift の中に置いてもよい）
/// 1.4.5（§3.2 の門 5、0j-46）: 電力の門の材料。刻みのたびに読む（知らせは受けない。止まった時は間隔だけ眠って読み直す）
struct PowerState {
    var lowPowerMode: () -> Bool     // 本物は ProcessInfo.processInfo.isLowPowerModeEnabled
    var hot: () -> Bool              // 本物は ProcessInfo.processInfo.thermalState >= .serious
    static let live: PowerState      // 上の 2 つの本物。テストは PowerStandIn が作る値を渡す
}
// 低データモードは NetworkState.constrained で見る（PowerState には置かない）

// Sync/NetworkWatch.swift（役 Y、新しい。知らせを渡すだけ。2 秒待って 1 周を始めるのはペーサー、§3.3）
struct NetworkState: Equatable { var reachable: Bool; var expensive: Bool; var constrained: Bool
    /// 純粋（N11 が見る。第 4 版）: .satisfied と .requiresConnection（satisfiable）を reachable、.unsatisfied はつながらない
    static func from(status: NWPath.Status, expensive: Bool, constrained: Bool) -> NetworkState }
@MainActor protocol NetworkWatching: AnyObject {
    var onChange: ((NetworkState) -> Void)? { get set }
    var current: NetworkState? { get }   // 最初の知らせの前は nil（「分からない」。門 4 は開ける）
    func start()                         // 何度呼んでも monitor は 1 つ。cancel しない（0j-10）
}
/// NWPathMonitor の口を写した物（第 4 版）。本物は NWPathMonitor を包む小さな型（名前は持ち主）。テストは PathMonitorStandIn
/// （NWPathMonitor の代わりで、NetworkWatching の代わりではない）: 作った数・start・cancel を数え、cancel の後の start では知らせない
/// （取り消した monitor は start し直せないと見る、0j-10）。知らせはテストの main の上で出す
protocol PathMonitoring: AnyObject {
    var onPath: ((_ status: NWPath.Status, _ expensive: Bool, _ constrained: Bool) -> Void)? { get set }
    func start(queue: DispatchQueue)
    func cancel()
}
final class NetworkWatch: NetworkWatching {   // monitor をプロセスの間 1 つ、専用の DispatchQueue。知らせは NetworkState.from で写し、main actor へ移す
    init(makeMonitor: @escaping () -> PathMonitoring = { 本物の包み },
         toMain: @escaping (@escaping @MainActor () -> Void) -> Void = { job in DispatchQueue.main.async { MainActor.assumeIsolated(job) } })
                                              // テスト（ForegroundPacerTests・NetworkWatchTests）は PathMonitorStandIn と、main の上でそのまま呼ぶ
                                              // toMain を渡し、知らせの後はペーサーの settle() を待つ。N10・MN6 は作った数と cancel の数を見る（第 4 版）
}

// Sync/ManualSync.swift（役 S、新しい）
enum SyncTapAction: Equatable { case syncNow, openSettings, ignore, showStatus }
enum ManualSync {
    /// ☁ のタップ（0j-11・0j-28）: .localOnly・.accountMismatch → 設定。サーバの待ての間 → showStatus（waitingToast() のトーストだけ。
    /// 状態が .synced でも「同期済み」は出さない）。手で始めた同期が走っている、またはペーサーでない .syncing → 何もしない。
    /// ほか（ペーサーの 1 周の .syncing を含む）→ 今すぐ同期
    static func tapAction(status: SyncStatus, running: Bool, pacerRound: Bool, serverWaiting: Bool) -> SyncTapAction
    /// showStatus のトースト: 状態を見ずに、いつも (L.text("sync.status.syncing")（「同期中…」）, isError: false)。ServerWait は
    /// どの操作の .retryLater でも書かれ（ページの取得や ensureZone の失敗はエンジンが黙って捨て、状態は .synced のまま。
    /// SyncEngine.swift:862・:1321-1322・:681-700）、状態の字だと何も同期していないのに「同期済み」と出うるため（第 3 版）
    static func waitingToast() -> (text: String, isError: Bool)
    /// ☁ と設定の「今すぐ同期」の 1 つの道: 画面の全ページを保存 → 予定を iOS に頼んで読み直す → await syncNow()。終わった後の状態と、iCloud に届いたか（reached）を返す（第 4 版）。
    /// サーバの待ての門は run の中に置かない（0j-47）: ☁ の道では、待ての間は tapAction が showStatus を返すので run を呼ばない。
    /// 設定の「今すぐ同期」は 1.4.4 からあるきっかけで、同期の部分は 1.4.4 のまま（新しい門をかけない。エンジンの決まりのまま、
    /// syncNow は待っている再試行を消す、:252-253）。新しく足すのは保存と予定の読み直しだけ。待ての間も run を呼ぶ。
    /// limit 秒（既定 20）を過ぎたら待つのをやめて nil（往復は続く）。打ち切りは SyncEngine.handleRemoteNotification（:281-308）と
    /// 同じ形で作る: continuation 1 つと、syncNow() を待つ Task・limit を sleep で眠る Task の 2 つで、先に終わった方だけが resume する。
    /// withTaskGroup は使わない（syncNow() は取り消しに応じないので、group は syncNow が終わるまで戻らず、打ち切りが黙って効かない）。
    /// syncNow を待つ Task は打ち切りの後も続くが、中の 1 周はエンジンが数える（waitUntilIdle が待つ）。眠る Task は先に resume した後に取り消す
    struct Outcome: Equatable { var status: SyncStatus; var reached: Bool }
    static func run(save: () -> Void, events: () -> Void, sync: SyncEngine, engineLive: Bool, limit: TimeInterval,
                    sleep: @escaping (TimeInterval) async -> Void) async -> Outcome?
                                 // sleep: 本物は Task.sleep。テストは立て役（C4 は本物の 20 秒を待たない）
                                 // reached（第 4 版）: syncNow の後の snapshot.lastSyncAt が前より進んだ（pull・push の終わりで進む、:752・:898）。
                                 // iCloud に届かなかった 1 周（確かめの .temporarilyUnavailable は状態を替えずに止まる :626-629、epoch で止まった
                                 // 1 周 :476・:480・:504 → :517）は、状態が前の .synced のままで進まない。engineLive が偽（写真モード）なら真
    /// 終わった後のトースト（新しいキー 0）: .synced で reached → L.text("sync.status.synced")（「同期済み」）、.synced で reached が偽 →
    /// L.text("sync.status.syncing")（「同期中…」。次の 1 周か再試行が積まれている。第 4 版）、.pending・.syncing・.offline・.error →
    /// status.settingsText（.pending と .syncing は「同期中…」、.error は isError）、nil か .localOnly・.accountMismatch → 出さない。
    /// .syncing は、syncNow が戻った時に pushAgain の送り（:510-514）がもう走っている時に来る
    static func toast(after outcome: Outcome?) -> (text: String, isError: Bool)?
}

// Calendar/EventRefresh.swift（役 S、新しい）
extension EventStoreModel {
    /// 1.4.5（0j-13）: 許可があり（status.canRead、EventKitService.swift:25）写真モードでない（ScreenshotMode.isActive）時だけ、
    /// service.store.refreshSourcesIfNecessary()（EventKitService.swift:31 の store）→ reload()（EventStoreModel.swift:127）。
    /// 記録に `events refresh` と、その後に最初に届いた EKEventStoreChanged の `events changed +Ns`（NotificationCenter を 1 回だけ聞く）。
    /// 聞く観察者は 1 つだけ（static に持ち、新しい refresh で置き換える）で、60 秒で外す（iOS が取りに行かなかった時に残り続けず、
    /// 後の無関係な変化で +3600s のような行が出ない。☁ を押すたびに増えない。第 3 版）
    func refreshFromSources()
}

// Sync/SyncTimeLog.swift（役 Y、新しい）
/// 1.4.5（0j-15）: 同期の秒数を端末の中だけに。TestFlight と審査の版だけ（InkTrace.isAvailable を起動時に main で 1 回読み、
/// 鍵付きの値に写す。InkTrace.swift:40-42。InkTrace は @MainActor、:13）。メモリだけ・最後の 100 行・字は ASCII。
/// ページの id・中身・日付・systemUptime は書かない（時刻は最初の行からの経過、Date で測る）。
/// state.json・UserDefaults・ファイル・CloudKit に書かない。鍵を掛け、どのスレッドから呼ばれてもよい形にする
enum SyncTimeLog {
    enum Trigger: String { case launch, active, follow, poll, network, tap, push, leave }
    static func enable(_ available: Bool)            // AppDelegate が起動時に main で InkTrace.isAvailable を渡す
    static func note(_ token: String)
    static func setTrigger(_ trigger: Trigger)
    static func rememberSent(changeTag: String)       // save の戻りの tag（このプロセスの間だけ、最後の 200）
    static func sentTags() -> Set<String>             // 覚えた tag（CloudKitDatabase が pullLine に渡す材料）
    /// 純粋な関数（T3・T4・T6 が見る。第 3 版で echo の見分けもここに置いた）: 記録ごとの (changeTag, modificationDate) と、
    /// 覚えた tag と、今を受け、sent に入る tag は echo と数えて n と age に入れない。namesOnly（全消去の一覧、SyncEngine.swift:985・:990）
    /// なら nil（pull の行にしない）。CloudKitDatabase は材料を渡すだけで、見分けを持たない（CI で通らないため）
    static func pullLine(changed: [(changeTag: String?, modified: Date?)], sent: Set<String>, now: Date,
                         namesOnly: Bool, via: Trigger?) -> String?
    static var text: String          // 「記録」のシートに InkTrace.text の後で出す（SettingsScreen.swift:336）
    static func resetForTests()      // 記録を空にし enable を偽に。記録を読むテストが setUp で呼んで enable(true)、tearDown でも呼ぶ（第 4 版）
}
```

画面の配線（`Views/CalendarRootScreen.swift`、役 S。行は今の番号）:

```swift
// :1094  sync: ForegroundPacer.shared.header(for: sync.snapshot),        // 0j-12（写真モードでは snapshot.status.header と同じ）
// :1095  onSyncTap: { syncTapped() },                                     // 0j-11
// :1189  onSyncNow: { await manualSync(fromTap: false) },                 // SettingsScreen.onSyncNow を () async -> Void に
// scenePhaseChanged の .background, .inactive の枝の最後（:1743-1744 の G3 の注の後）:
//        leaveSender.sceneLeft(background: scenePhase == .background)
// .active の枝、sync.applicationDidBecomeActive()（:1766）の前:
//        leaveSender.cameBack()
// appear()（:1580-）の appeared = true（:1582）の後: 起動の時に前面なら印を立てる（.onChange は初めの値では呼ばれない）
//        if scenePhase == .active { leaveSender.cameBack() }
// 新しい関数（:3161-3163 の saveNow() の後）: syncTapped()（ManualSync.tapAction(…, serverWaiting: ServerWait.notBefore() != nil)
//   で分け、設定・何もしない・waitingToast() のトースト・manualSync(fromTap: true)）、manualSync(fromTap:)（ManualSync.run(save: saveNow,
//   events: model.refreshFromSources, sync: sync, engineLive: SyncEngine.usesCloudKit, limit: 20, sleep: 本物の Task.sleep)、☁ の時だけ toast。設定の道（fromTap: false）は
//   サーバの待てを見ない、0j-47）
// LeaveSender は engineLive: SyncEngine.usesCloudKit で作る（0j-46）
// 持ち方（第 4 版、0j-49）: :257（@State private var paletteRoom）の後に @State private var leaveSender: LeaveSender
//   init の :563 を、ScreenPaths を 1 つ作る形に替え、その後に 1 行（:553 の _paletteRoom の形）:
//        let screenPaths = ScreenPaths(sync: SyncEngine.shared, onePage: shownPage)
//        _paths = StateObject(wrappedValue: screenPaths)
//        _leaveSender = State(initialValue: LeaveSender(sync: SyncEngine.shared, engineLive: SyncEngine.usesCloudKit,
//                                                       saveFirst: { _ = screenPaths.saveCurrent() }, time: 本物の BackgroundTime))
//   struct の init の閉包は self を持てないので、saveFirst は同じ ScreenPaths を直に持つ。State と StateObject はどちらも最初の値を
//   持ち続けるので、作り直しの後も 2 つは同じ物を指す（ScreenPaths の init は値を入れるだけ、ScreenPaths.swift:318-334）
```

- 画面の配線の 6 つ（`onSyncTap` が `syncTapped` を呼ぶ、`scenePhaseChanged()` の本体の中で `leaveSender.sceneLeft` が `paths.sceneLeft` の後、`scenePhaseChanged()` の本体の中で `leaveSender.cameBack()` が `sync.applicationDidBecomeActive()` の前、`appear()` の中の `cameBack()`、`onSyncNow` が `manualSync(fromTap: false)` を呼ぶ、`@State private var leaveSender` の宣言がちょうど 1 つ（第 4 版、0j-49））は、`SyncWiringTests`（S、新しい。`ColorPanelWiringTests` と同じく `CalendarRootScreen.swift` の code only を読む）で守る（§5.4 W1、変異 MW1）。`sync.applicationDidBecomeActive()` は `appear()`（:1639）と `scenePhaseChanged()`（:1766）の 2 か所にあるので、順は関数の本体の中で見る【事実: grep】。

---

## 3. しくみ

**全部に共通の決まり**: 新しい送り・取得は、どれも `SyncEngine.syncNow()`（`Sync/SyncEngine.swift:250-255`【事実】: 待ちと再試行の時計を消し、往復 1 周 ＝ 要れば確かめ → 残りの全消去 → ゾーン → pull → push を積んで待つ）か、今の `applicationDidBecomeActive()`（:264-276）を通す。往復はすべて `run`（:460-）の関門を通る: `.cycle`（`syncNow` の道）は確かめが要る時だけ確かめ（`needsAccountCheck` :532-541、:464-467）、`confirmedForSending`（:547）は `.pushOnly`（:471）・全消去（:371）・取り込みの Meta（:419）・`saveMeta`（:967）だけ、ほかに `checkStillFresh`（:567）と epoch【事実（読み）】。だから 1.2.3・1.2.4 の守りを新しく作らないが、**守りの強さも 1.4.4 の前面の 1 周と同じ**で、前面で確かめ済みなら新しい 1 周も確かめない【事実: :464-467】。知らせの遅れた切り替え（Split View・Slide Over・Mac）で印の出ない道は 1.4.4 と同じく残り、1.4.5 はその間の前面の取得の回数を増やす（0j-29、§10）。
- 新しい部品は `CloudDatabase` を直接呼ばず、`state` を書かず（`private(set)`、:86。読むだけ）、エンジンの `sleep` を使わない。
- **サーバの待て**（0j-28）: 新しいきっかけ（離れる送り・☁・追いかけ・定期・回線の戻り）は、どれも `ServerWait.notBefore()` が今より先の間は 1 周を始めない。`syncNow()` は再試行の時計を消す（:252-253）ので、呼べばサーバの秒を破るため。**1.4.4 からあるきっかけ**（サイレントプッシュ・前面への戻り・設定の「今すぐ同期」）には門をかけない（今の振る舞いを変えない。設定の「今すぐ同期」が新しく足すのは保存と予定の読み直しだけ、0j-47）。
- **エンジンが動くか**（0j-46）: `SyncEngine` の `inactive`・`started` は `private`（:94-95、凍結）で外から読めない。新しい部品は作る側から `engineLive` を受け（アプリは `SyncEngine.usesCloudKit`、:44-46）、門 A・門 6 はそれを見る。テストは毎回はっきり渡す。
- **待てる形**（0j-31）: 新しい部品は自分の `Task` を返すか `settle()` を持ち、テストはそれを待ってから `engine.waitUntilIdle()` を呼ぶ。エンジンの決まり「New work of the engine must be counted (`enqueue` / `spawn`, never a bare `Task`)」（:438）と同じ考えで、待てない `Task` を作らない。

### 3.1 (a) 画面を離れる時に待たずに送り、iOS の時間をもらう

**今【事実】**
1. 線を書き終えると、画面の保存は 1.5 秒待つ（1 ページの道 `Span/OnePageSession.swift:25`、横の道 `Span/SpanSession.swift:235`）。保存（`SyncEngine.save`、:168-188）は印（`state.markDirty`、:177）を付け、状態が `.localOnly`・`.accountMismatch` でなければ待ちの送りを積む（:182-186）。待ちは 1.5 秒（`SyncBackoff.debounce`、`TegakiKit/Sources/InkModel/SyncBackoff.swift:8`）で、その間に次の保存が来ればもう一度眠る（`scheduleDebouncedPush`、:1141-1157）。**最後の線から送り始めるまで約 3.0〜4.5 秒**【推定: 足し算】。
2. 画面を離れる時（`scenePhaseChanged`、`Views/CalendarRootScreen.swift:1730-`）は、`.background`・`.inactive` とも `paths.sceneLeft(background:)`（:1735 → `Span/ScreenPaths.swift:382-`）が全ページを保存し（`saveCurrent`、:367）、`.background` の時だけエンジンに知らせる（`engineWentToBackground` → `sync.applicationDidEnterBackground()`、:333・:386）。`applicationDidEnterBackground()`（`SyncEngine.swift:259-262`）は裏の印（`awayFromForeground`）を立てるだけで、送りも待ちの取り消しもしない。送りは同じ待ちの後で、裏なのでアカウントの確かめ 2 つ（`accountStatus`・`userRecordName`）の後になる（凍結のテスト 45: `Tests/TegakiCalendarTests/SyncEngineTests.swift:1309-1317`）。
3. `beginBackgroundTask`・`BGTaskScheduler`・`NWPathMonitor`・`refreshSourcesIfNecessary` は Sources・TegakiKit/Sources・project.yml に 0 件（grep）。iOS は裏に回ったアプリをふつう数秒で止める【未確認: `docs/R1_2_3.md:53-56` も受け入れた弱点として書いた】。止められた分は印のまま残り、次の保存・前面への戻り・再試行・サイレントプッシュ・次の起動のどれかで送られる（線は失われない）。

**1.4.5 で**
- `scenePhaseChanged()` の `.background, .inactive` の枝の最後（`paths.sceneLeft { … }` と G3 の注の後）で `leaveSender.sceneLeft(background:)` を呼ぶ。だから順は必ず **保存 → （裏なら）裏の印 → 送り**。
- **`.active` から離れる時だけ**（0j-27）: 画面の監視は `.onChange(of: scenePhase) { scenePhaseChanged() }`（`CalendarRootScreen.swift:879`）で前の値が分からず、枝（:1730-1744）は向きを区別しない【事実】。戻る時も UIKit のシーンは background → foregroundInactive → foregroundActive と移る【推定（強）: Apple「Managing your app's life cycle」。この版の書き手は資料を読んでいない】ので、`LeaveSender` が自分で「前面にいた」の印を持つ: 作った時は偽、`cameBack()` で真、`sceneLeft` で偽にする。起動の時は、画面が出た時（`appear()`、:1580-）に `scenePhase == .active` なら `cameBack()` を呼ぶ（`.onChange` は初めの値では呼ばれないので、前面で始まった起動では `.active` の枝が走らないことがある【推定: SwiftUI の決まり】。裏の起動（サイレントプッシュ）では偽のまま、戻る時の `.active` で真になる）。**`sceneLeft` は印が真の時（`.active` から `.inactive` か `.background` へ移った 1 回目）だけ動く**。同じ離れの 2 回目（`.inactive` の後の `.background`）と、戻る途中の `.inactive`（`.background` の後）では、新しい 1 周も時間も始めない（時間を持っていればそのまま持つ。`.background` の `leave budget=` の記録だけは書く）。凍結のテストが字を読む `.onChange(of: scenePhase) { scenePhaseChanged() }` は替えない。
- **門 A**（`sceneLeft` の呼び出しの時に同期的に見る）: 上の印が真、`engineLive` が真（init で渡す印。アプリは `SyncEngine.usesCloudKit` で、写真モード・XCTest のホストの動かないエンジンと `--no-icloud` では偽。0j-46）、状態が `.localOnly`・`.accountMismatch` でない（`save()` の :182-185 と同じ決まり）、`ServerWait.notBefore()` が nil（サーバの待ての間でない、0j-28）。通らなければ何もしない（要求 0、時間ももらわない）。
- 門 A を通ったら（0j-31 の形で、始めた `Task` を返す。`settle()` はそれを待つ）:
  1. 時間を持っていなければ、`beginBackgroundTask(withName: "tegaki.sync.leave")` で 1 つだけもらう（`.inactive` でももらう。そのまま裏に回る時に効くため。Apple も裏に回る前に頼むよう書く【見直しが資料で読んだ字。§12.1 の 1】）。
  2. `Task { @MainActor }` の中で `await Task.yield()`（次の手番へ回された書き戻しを待つ。`Ink/InkCanvasView.swift:1687-1695` の `deliver`）→ `saveFirst()`（= `paths.saveCurrent()`。保存する物が無ければ何もしない）→ **門 B**: `sync.snapshot.dirtyCount > 0 || sync.state.pendingCloudErase`（送る物か、iCloud の分の全消去が残っている）。無ければすぐ時間を返して終わる（要求 0、`begin` 1・`end` 1）。最初の保存で dirty でなかった線（書き戻しが次の手番だった線）も、ここで拾える。
  3. 門 B を通ったら `await sync.syncNow()`（**pull が先、push が後**。:488-491。0j-30）→ `await sync.waitUntilIdle()`（:439-445。眠っている時計は数えない、:1211-1215 の `pause`）。全消去が残っていれば、確かめから始まる今の道（:369-371、:476-478）で時間の中で終える。
  4. 最後の呼び出しの番（`turn`）が自分なら時間を返す（`endBackgroundTask`）。
- **pull が先なので**（0j-30）: ほかの端末の「全て消す」がまだこの端末に届いていない時に、書いてすぐ離れると、送る前の pull が消去を当てる（`apply` の `deletedNames` がファイルを消し、送っていない印も外す、:776-789）。**書いたばかりの線も、その消去に従って消える**。これは 1.4.4 の前面の 1 周と同じ決まり（H1「the erase was for every device」、`Span/OnePageSession.swift:182`）。1.4.4 の裏の待ちの送り（`run(.pushOnly)`、:1141-1157 → :1179-1182）は pull をしないので、古い system fields → `recordNotFound` → G4 の確かめ → 作り直し（:919-933）で、消したページを iCloud に戻しうる（`docs/R1_2_4.md:9` の H4 と同じ形）。1.4.5 の離れる送りはこの形にしない（L13 が固定）。
- **期限のハンドラ**は main で同期的に `endBackgroundTask` だけをする（非同期の仕事をしない。持っている id を 1 つにして、二重に返さない）。**`begin` から戻る前にハンドラが来た時**（もらえなかった時に iOS がハンドラを呼ぶ、と見直しが資料で読んだ）は「期限が来た」の印だけを立て、`begin` から戻った所で、id が有効ならすぐ `end` する（K7）。エンジンの仕事は止めない（止める口は `private`）。iOS がアプリを止めた後の往復は、戻りの epoch（:272）と `checkStillFresh`（:567-575、10 秒の `awayRecheckAfter` :125）が今までどおり止める。印は残り、次の前面で送る。
- `.background` に入った時に `backgroundTimeRemaining` を 1 回だけ記録に書く（`leave budget=29.9s`。前面で始めた時間がある時だけ意味がある値）。秒数は資料に無いので、本人の端末の記録で見る（§12.1 の 1）。
- `cameBack()`（`.active` の枝、:1766 の前）: 持っている時間を返し、「前面にいた」の印を立てる。その後は今までどおり `applicationDidBecomeActive()` が 1 周を走らせる。
- **`.inactive` でも送る**（0j-5。ただし `.active` から来た時だけ、0j-27）: アプリの切り替え画面は `.inactive` のまま上へ払って終わらせられるので、`.background` だけでは「書いてすぐ切り替え画面で閉じる」に間に合わない【推定】。1.2.3 の既定 1（`docs/R1_2_3.md:299`【事実】）は「`.inactive` では裏の印を付けない。iPhone と全画面の iPad では、アカウントの切り替えに『設定』アプリを開くので `.background` を通る」で、Split View・Slide Over・Mac では通らない場合がある（同 :314-315。そのときは `.CKAccountChanged` と epoch だけが頼り）。今も `.inactive` の間に待ちの送りが 1.5〜3 秒後に走る【事実: 待ちは scenePhase を見ない】。1.4.5 はその待ちを無くすだけで、守りの形は 1.4.4 と同じ（強くも弱くもしない）。コントロールセンターや通知の画面でも、送る物がある時だけ 1 周（`fetchChanges` 1 つ ＋ 送り）が増える。
- 裏で続く 1 周の要求: 確かめ 2（`accountStatus` は端末の中の問い合わせ【推定】）＋ `fetchChanges` 1 ＋ 送るページごとに 1【事実: `run` の作り :460-523、`push` :869-】。`.inactive` で始めた 1 周の途中で `.background` になると、確かめが 10 秒より古ければ次の要求の前に止まり、確かめから始まる 1 周を積む（:567-575）【事実（読み）】。ふつう 1〜3 ページで数秒【推定】。
- 期限までに終わらなかった時: 印は残り、データは失わない。次にその端末が前面に来た時に送る（今と同じ）。
- 送りの途中で止められ、サーバには届いたが答えを受け取っていない時: 次の送りは古い system fields で `serverRecordChanged` になり、合わせてもう一度送る（:901-918、3 回まで）。merge は和なので線は失われない【事実（読み）】。余分な 1〜2 要求【推定】。

### 3.2 (b) 開いている間の軽い定期の取得

**今【事実】**
- 前面で開いたまま何もしない端末は、自分から定期的に取りに行かない。取りに行くのは、サイレントプッシュ（購読 `tegaki-zone-changes`、`Sync/CloudKitDatabase.swift:13`・:93-98 → `Support/AppDelegate.swift:32-38` → `SyncEngine.swift:281-`）、前面への戻り（:1766）、「今すぐ同期」、ページを開くこと（30 秒の取り直しの間つき、:205-209）、失敗の後の再試行、アカウントの変化だけ（receiver の地図 §1.2）。
- 前面・確かめ済み・ゾーンと購読が作成済み・送る物なしの 1 周は、CloudKit への要求が **`fetchChanges` の 1 つだけ**（`ensureZoneAndSubscription` は印が真なら何もしない :691、`push` は送る物が無ければすぐ戻る）【事実: receiver の地図 §1.3】。
- ページの記録の取得（`pageOpened`・`pagesOpened` → `fetchRecords`）は、変わっていなくても本体を毎回ダウンロードし、取り直しの間（`lastPageFetch`、:206・:1266）は `private` で外から外せない → **定期の取得には使わない**。

**1.4.5 で**（`ForegroundPacer`。既定の値は 0j-7）
- **間隔**: 回線が高くない時（Wi-Fi など、`NWPath.isExpensive == false`）**30 秒**、高い時（携帯回線・テザリング）**60 秒**。
- **門**（全部そろった時だけ `await sync.syncNow()` を 1 回）:
  1. アプリが前面（`UIApplication.didBecomeActiveNotification` の後、`willResignActiveNotification` の前）。`.inactive`・裏では時計を止める。
  2. `sync.snapshot.status == .synced`（送る物が無く、サーバの「待て」も無い）。
  3. `sync.snapshot.lastSyncAt`（pull と push の終わりで進む、:752・:898）から **間隔 − 2 秒**（`Timing.slack`）以上たった（ほかの 1 周の直後に重ねない。2 秒の余りは、刻みのずれと `lastSyncAt` の ms の丸めで 1 回飛ばさないため）。
  4. 回線がつながっている（`NetworkWatching.current` が nil（まだ分からない）の時は開ける）。
  5. 低電力モード（`ProcessInfo.isLowPowerModeEnabled`）でない、低データモード（`NWPath.isConstrained`）でない、本体の熱（`thermalState`）が `.serious` 未満。
  6. `engineLive` が真（init で渡す印、0j-46。アプリは `SyncEngine.usesCloudKit`（:44-46）を渡すので、写真モード・XCTest のホスト（エンジンが動かない時、:19-25・:58）と `--no-icloud` では偽。偽なら時計を作らない）。単体テストは全部 XCTest のホストで走り `usesCloudKit` は必ず偽になるので、門は `usesCloudKit` を直に読まない（P1 は真、P9 は偽を渡す）。
  7. **サーバの待ての間でない**（`ServerWait.notBefore()` が nil、0j-28）。
  8. **Mac でない**（`ProcessInfo.isiOSAppOnMac` が偽。Mac では定期の取得の時計を作らない。0j-29。追いかけ・離れる送り・回線の戻りは Mac でも動く）。
- **時計の刻み**（0j-7）: 決まった間隔で鳴らさない。次に起きる時刻は **max(今 ＋ 1 秒, `lastSyncAt` ＋ 間隔)**（`lastSyncAt` が無ければ 今 ＋ 間隔）。門で止まった時は間隔だけ眠る。だから自分の定期の 1 周の終わりから次の 1 周の始まりまでが、ほぼちょうど間隔になる（決まった刻みに門 3 をそのままかけると、刻みのずれで 1 回飛ばし、間隔が倍になる。P3 の下限・変異 MP9 が見る）。**D1 の見直しの注（2026-12-03 12:40）**: (1) 自分の 1 周の後、`lastSyncAt` がその 1 周の前と同じ（iCloud に届かなかった）なら、式を使わず**間隔だけ眠る**（次の項の注。P15・MP11）。(2) 次に起きる時刻は**今 ＋ 間隔を超えない**（端末の時計を戻して `lastSyncAt` が今より先の時、式どおりだと時計がその時刻 ＋ 間隔まで止まり、前面の 1 周が `lastSyncAt` を今に戻しても定期の取得が来ない。P16・MP12）。
- **自分の間合いは持たない**（第 3 版で外した。0j-7）: 第 2 版の「失敗の後は間隔を倍に」は、`.synced` 以外では門 2 がもともと閉じ、`.synced` に戻れば元の間隔に戻るので、倍の間隔で 1 周を始めることが無く、要求の数では見えなかった（見直し round 2）。失敗の間はエンジンの再試行（`SyncBackoff`）と門 2・門 7 が止める。**D1 の見直しの注（2026-12-03 12:40）**: 門 2 を閉じない失敗が 1 つある。前面でアカウントの確かめが `.temporarilyUnavailable` と答えると、エンジンは確かめの印を立てて再試行を積むだけで状態を替えず（`SyncEngine.swift:626-629`）、`.synced` も `lastSyncAt` もそのまま（C10 が固定）。裏から戻った後は確かめの印が立ち続ける（:532-534）ので、続く 1 周も確かめで同じように終わる。門 2・門 3 が開いたままなので、前の式どおりだと 1 秒の下限で毎秒 `syncNow()` → `accountStatus()` を呼び、そのたびにエンジンの再試行を消していた（Apple Account の確かめ直しを待つ間は何日も続きうる。偽の DB で 300 秒に 271 回）。だから自分の 1 周が `lastSyncAt` を動かさなかった時は間隔だけ眠る: その間の確かめは定期の取得と同じ間隔ごとに 1 回ほど（P15）。
- **混み合いの決まり（rate limit）**: CloudKit の `requestRateLimited`・`zoneBusy`・`serviceUnavailable` は `.retryLater(after:)` になり（`CloudKitDatabase.swift:338-339`【事実】）、エンジンは `.pending` にしてサーバの秒数を守る再試行を積む（`SyncEngine.swift:1056-1058`【事実】）。`syncNow()` はその再試行を消す（:252-253）。エンジンの `.pending` は「書いた後の待ち」でもある（:178-180）ので、状態だけではサーバの待てを見分けられない【事実（読み）】。だから (1) 定期の取得・追いかけ・回線の戻りは `.pending` では呼ばない（門 2）うえに、(2) **新しいきっかけは全部 `ServerWait` を見る**（門 7。0j-28）: `CloudKitDatabase.map`（:293-、凍結でない）の `.retryLater` の枝が、ヒントの秒（無ければ `SyncBackoff.minimum` の 15 秒）を足した時刻を `ServerWait` に書く（`map` の戻り値は変えない）。離れる送り（§3.1 の門 A）と ☁（§3.4）もこれを見る。サイレントプッシュ・前面への戻り・設定の「今すぐ同期」は今までどおり（iOS の知らせと 1.4.4 からある道。今の振る舞いを変えない。設定の「今すぐ同期」は待ての間も `ManualSync.run` → `syncNow()` を呼び、エンジンの決まりのまま再試行を消す。1.4.4 と同じ。0j-47、C9）。**`ServerWait` と状態はずれうる**: `map` はどの操作の `.retryLater` でも書くが、エンジンはページの取得（`fetchPage` :862・`fetchPages` :1321-1322）や `ensureZoneAndSubscription`（:681-700）の失敗を黙って捨てるので、状態は `.synced` のまま `ServerWait` だけが先の時刻になりうる。門をかけない前面への戻りの 1 周が先に成功した時も残る【事実（読み）】。その間は、ヒントの秒（無ければ 15 秒）が過ぎるまで新しいきっかけは止まり、☁ は「同期中…」のトーストだけ（§3.4。「同期済み」は出さない）。成功で `ServerWait` を消すことはしない（サーバの秒を守る方を取る。止まるのはヒントの秒の間だけ）。CI は本物のアダプタを通らない（`CloudKitDatabase.swift:7`）ので、新しい部品は `serverWait:` の閉包を受け、テストは立て役で同じ時刻を渡す。`map` が書くことは `CloudKitDatabaseMapTests` の R1 で見る。
- **費用**: 1 回 = 要求 1 つ・`state.json` の丸ごとの書き直し 1 回・`snapshot` の発行 3 回【事実: receiver の地図 §3.4。中身の無い pull でも token と `lastSyncAt` を替えて `persistState` する、:751-753・:1097-1104。atomic、`Persistence/SyncStateStore.swift:27-31`】。`state.json` の大きさはページ数に比例する（`seen` が全ページの system fields を持つ、`TegakiKit` の `SyncState`・`InkPageRecord.swift:54-56`）ので、記録に **`state 14KB` の行**（起動と前面への戻りのたびに 1 回、`SyncStateStore().fileURL` の大きさだけを読む。中身は読まない）を足し、本人の端末で測る。1 時間で最大 120 回（Wi-Fi）・60 回（携帯）。自動ロックが「なし」で 1 日開きっぱなしの時だけ約 2,880 回【計算】（自動ロックで裏に回れば止まる。`isIdleTimerDisabled` は Sources に 0 件【事実: grep】）。この桁で絞られることは無いと見る【推定。CloudKit の私用データベースの要求の上限は公開されていない【未確認】】。絞られたら門 2・門 7 で止まる。重ければ間隔か `Timing` を替える（§8.5 の電池の行）。根の画面は `sync` を `@ObservedObject` で持つ（`CalendarRootScreen.swift:165`）ので、1 回ごとに body の評価し直しが最大 3 回ある（今のサイレントプッシュの 1 周と同じ重さ【推定】）。書いている最中の引っかかりは確かめ表の行 12 で見る（線がもたつかない・跳ばない）。設定を開いている間も 1 周は回り、設定の状態の行が 1 秒ほど「同期中…」になり「今すぐ同期」が押せなくなる（`SettingsScreen.canSyncNow` は `.syncing` で偽、`SettingsScreen.swift:232-237`）。設定にはならしをかけず受け入れる（設定の節に手を入れない、§3.5。§0.6 に書いた）。
- **書いている最中**: エンジンが線を知るのは画面の保存の時（最後の変化から 1.5 秒後、`Span/OnePageSession.swift:24-25`・:115-126、`Span/SpanSession.swift:235`）で、それまでと Pencil が紙に触れている間、エンジンは `.synced` のまま【事実（読み）】。だから**書いている最中にも定期の取得は回りうる**（第 1 版の「回らない」は誤り）。守っているのはキャンバスの決まり（Pencil が触れている間は絵を替えず、離して 300 ms 後に当てる、`Ink/InkCanvasView.swift:44-47`・:263）と、保存前の線を残す `applyRemote` の merge（`Span/OnePageSession.swift:167-178`）で、今のサイレントプッシュと同じ道【事実: receiver の地図 §2】。O4（§5.4）が固定する。

### 3.3 (c) 前面になった時と、回線が戻った時

**今【事実】**
- `.active` になるたび（`.background` からも `.inactive` からも）`sync.applicationDidBecomeActive()`（`CalendarRootScreen.swift:1766`）→ `spawn { syncNow() }`（`SyncEngine.swift:275`）で 1 周。30 秒の取り直しの間はページ単位の取得だけにかかり（:205-209）、前面の 1 周にはかからない。
- 回線の見張りは無い（grep 0）。失敗は `.networkUnavailable` → `.offline` と再試行（:1045-1047）、15 秒から倍々で最大 300 秒（`SyncBackoff.swift:10`・:12、`scheduleBackoffRetry` :1118-1122）。`backoff` は `private`（:98）で、0 に戻るのは往復の成功だけ（`finishRoundTrip` :1033-1036）。
- 穴【推定】: iPad で書いてすぐ iPhone を開くと、iPhone の前面の 1 周は、書いた側の送り（約 3〜4.5 秒後）より先に終わり、その後はサイレントプッシュ頼みになる（「早すぎる前面の取得」、receiver の地図 §5）。

**1.4.5 で**
- **前面の後の追いかけ**（0j-9・0j-26）: `didBecomeActive` の **5 秒後と 15 秒後**に 1 回ずつ、§3.2 の **門 1・2・4・6・7** で `syncNow()`。**門 3（`lastSyncAt` が間隔より古い）はかけない**: 前面に戻るたびに画面の :1766 → `SyncEngine.swift:275` の 1 周が走り、変化の無い pull でも :752 が `lastSyncAt` を今に進めるので、門 3 をかけると +5 秒（約 4 秒前）も +15 秒（約 14 秒前）も止まり、追いかけはほぼ毎回走らない【事実（読み）／結果は【推定】、見直しの HIGH】。代わりに**追いかけ専用の短い間**: 直前の 1 周の終わり（`lastSyncAt`）から **3 秒以上**（`Timing.followUpSpacing`）たっていなければ、その追いかけは飛ばす（プッシュや前面の 1 周と重ね打ちしない）。門 5 の電力の決まりはかけない（2 回だけなので）。門 8（Mac）もかけない。前面になった瞬間には呼ばない（画面の :1766 が呼ぶ。知らせが scenePhase より先に来ると、裏の印が残ったままの 1 周が確かめから走り、直後の epoch で止められて無駄になる【事実（読み）: :264-273、receiver の地図 §5】）。
- **回線が戻った時**（`NetworkWatch` が知らせ、ペーサーが待って 1 周を始める。待つ Task はペーサーの物で、`settle()` が待つ。0j-10・0j-31）: `NWPathMonitor` は**プロセスの間 1 つだけ** start し、cancel しない（取り消した monitor はもう一度 start できないと見る【推定: Network の見出し `path_monitor.h:150-153` は「start した時と道が替わるたびに呼ぶ」とだけ書き、cancel の後の start には触れない（:197-208）】）。前面かどうかは知らせの受け手の門で見る。最初の知らせ（今の状態）はきっかけにしないが、**今の状態として必ず記録する**（それまでは `current` が nil で「分からない」、§3.2 の門 4 は開ける）。`.satisfied` と `.requiresConnection`（satisfiable。「a connection attempt will trigger network attachment」、`path.h:57`）を reachable とする。つながらない → つながる に替わった時（`.offline` の間に通り道の種類が替わった時も）、**2 秒待って**（Wi-Fi の参加のちらつき）、まだつながっていて、前面で、状態が **`.offline`** で、サーバの待ての間でなければ `syncNow()`。それでも 5 秒後にまだ `.offline` なら、もう 1 回だけ（1 回の戻りで 2 回まで）。`.synced` では何もしない（定期の取得が拾う）。`.pending`（サーバの待て）・`.error`・`.localOnly`・`.accountMismatch` では何もしない。裏では何もしない（アプリは止まっていて知らせが来ない【推定】。来ても受け手の門 1 で落ちる。戻れば :1766 が拾う）。
- **backoff を戻す**: `syncNow()` は待っている再試行を消し（:253）、成功すれば `finishRoundTrip()` が `backoff.reset()`（:1034）する → **成功すれば、凍結のファイルを替えずに 15 秒からに戻る**【事実（読み）】。失敗した時（つながったと出るが届かない場所など）は、回数の続きで待つ（外から戻せない）。これを直すのは作り方 E の `networkRestored()`（§4.4）で、既定ではしない（0j-10）。

### 3.4 (d) ☁ のタップで今すぐ同期

**今【事実】**: ☁ は `CalendarRootScreen.swift:1095` の `onSyncTap: { showSettings = true }` で設定を開くだけ（⚙ と同じ）。読み上げの名前は `header.sync.spoken`「同期: %@」（`Views/PageHeaderView.swift:441-442`）。並び（`Views/HeaderOrder.swift:51-60`）では、⚙ はどの行でも ☁ のすぐ隣【事実: `.sync, .settings` の並び :57・:60】。

**1.4.5 で**（`ManualSync.tapAction`。0j-11）
- `.localOnly`・`.accountMismatch` → 今までどおり設定を開く（同期できない。理由の脚注と答えのボタンが設定にある）。
- **サーバの待ての間**（`ServerWait.notBefore()` が今より先、0j-28）→ `syncNow` を呼ばず、**いつも「同期中…」**（`sync.status.syncing`、`ManualSync.waitingToast()`）のトーストだけを出す（`showStatus`）。状態の字は使わない: `ServerWait` は状態とずれうる（§3.2。状態が `.synced` のままのことがある）ので、状態の字だと何も同期していないのに「同期済み」と出うる（第 3 版）。混み合いの間に何度押しても要求は 0（C8）。同期が遅いと感じた人ほど何度も押すので、サーバの秒を破らないため。**設定の「今すぐ同期」はこの門を通らない**（1.4.4 からあるきっかけで、同期の部分は 1.4.4 のまま。0j-47、C9）。
- ☁ か「今すぐ同期」で始めた同期が走っている、またはペーサーの 1 周でない `.syncing`（プッシュ・前面の 1 周）→ 何もしない（2 度押しで設定が開かない）。
- **ペーサーの 1 周の間**（`ForegroundPacer.roundRunning`。見出しはならして「保存済み」、0j-12）→ 今すぐ同期（`syncNow()` は走っている 1 周の後の 1 周を待つ）とトースト。見出しが「保存済み」なのに押して何も起きない、を作らない（第 2 版、見直しの指摘）。
- それ以外（`.synced`・`.pending`・`.offline`・`.error`）→ 今すぐ同期（§3.5 と同じ道）。終わったら（20 秒まで待つ）トースト: **`.synced` で、その 1 周が iCloud に届いた時（`reached`: `lastSyncAt` が進んだ）だけが「同期済み」**（`sync.status.synced`）。状態が `.synced` のままでも届かなかった 1 周（確かめの `.temporarilyUnavailable`（`SyncEngine.swift:626-629`）と epoch で止まった 1 周（:517）は状態を替えない）は「同期中…」（第 4 版、C10）。`.pending`・`.syncing`・`.offline`・`.error` は `status.settingsText`（`.pending` と `.syncing` は「同期中…」。`.syncing` は `syncNow` が戻った時に `pushAgain` の送り :510-514 がもう走っている時、ほかは「オフライン」「同期に失敗しました」「iCloud の容量が足りません」など。`.error` は赤で 6 秒、`Views/ToastView.swift:19`）。往復の後の `.pending` は、まだ送っていない物があるか（`finishRoundTrip` :1033-1036）、衝突であきらめたか（:505-507）、サーバの待て（:1056-1058）、トークン切れ・衝突（:1068-1070）で、どれも「同期済み」ではない【事実】。見出しの ☁ も `.pending` を「同期中」と出す（`SyncStatus.swift:67-68`）ので、トーストと見出しが食い違わない。20 秒を過ぎたらトーストを出さない（往復は続き、☁ の印が知らせる）。新しいトーストは前のトーストを置き換える（`showToast`、:2937）。
- 走っている間の手応えは、エンジンの `.syncing` の印（記号 `arrow.triangle.2.circlepath.icloud`、広い行では「同期中」、`Sync/SyncStatus.swift:69-70`）。☁ で始めた同期は、§3.2 のならし（0j-12）をかけない。
- **変えない**: ☁ の形・字・枠の幅・読み上げの名前（凍結の `Tests/TegakiCalendarUITests/HeaderRoomUITests.swift:62` が「同期」で始まる名前で探す）。新しいボタンは足さない（凍結の `HeaderOrderTests.swift:21-28` が並びを固定）。閲覧専用（購読なし）でも ☁ の同期はできる（受け取りは「許す」側の `.receiveCloud`、`CalendarRootScreen.swift:30`・:39。新しい `GatedAction` を作らない: 凍結の `CalendarRootScreenTests.swift:77` が 19 を固定）。
- 写真モードではエンジンが動かない（`syncNow` は何もしない、:251）。状態は `.synced` のままで、`engineLive` が偽なので `reached` は真になり、トースト「同期済み」だけが出る（U が見る）。

### 3.5 (e)「今すぐ同期」で予定も読み直す

**今【事実】**: 設定の「今すぐ同期」（`Views/SettingsScreen.swift:590-598`）は `onSyncNow()` を呼び、終わりを待たずに 1 秒だけ回る印を出す。呼ぶ側は `CalendarRootScreen.swift:1189` の `Task { await sync.syncNow() }` で、画面の保存も予定もしない。予定は、EventKit の変化の知らせを 1 秒まとめて読み直し（`Calendar/EventStoreModel.swift:85-90`）、前面に戻るたびに読み直す（`CalendarRootScreen.swift:1755`）。どれも端末の中の写しを読むだけで、iOS に取りに行かせる呼び出しは 0 件。

**1.4.5 で**（☁ と同じ 1 つの道 `ManualSync.run`）
1. `saveNow()`（`CalendarRootScreen.swift:3161-3163` → `paths.saveCurrent()`）: 画面の 1.5 秒の保存待ちを待たずに、今のページ（横の道なら窓の全ページ）をエンジンへ。`syncNow()` の 1 周は pull の後に push なので、今書いた線も同じ 1 周で送る【事実（読み）: :488-491】。
2. `model.refreshFromSources()`: 許可があり写真モードでない時だけ、`EKEventStore.refreshSourcesIfNecessary()` → `reload()`。iOS が取りに行った結果は `EKEventStoreChanged` で来て、今の 1 秒まとめの読み直しが拾う。iOS は要ると判断した時だけ取りに行き、戻り値も完了の知らせも無い（「this sync only occurs if deemed necessary」、macOS SDK の `EKEventStore.h:448-457`【事実】）ので、押せばすぐ届くとは約束しない（文でも約束しない、§7）。すぐ後の `reload()` は古い写しを読むだけのことがある。**記録**: `events refresh` と、その後に最初に届いた `EKEventStoreChanged` の `events changed +3.2s`（`EventRefresh` の中で `NotificationCenter` を 1 回だけ聞く。観察者は 1 つだけで、新しい refresh で置き換え、60 秒で外す（第 3 版。iOS が取りに行かなかった時に残り続けると、後の無関係な変化で `+3600s` のような行が出て、☁ を押すたびに観察者が増えるため）。`EventStoreModel` は替えない）を書く。行 10 の △ が「iOS が取りに行かなかった」のか「遅れて届いた」のかを読めるようにする。
3. `await sync.syncNow()`。
- **設定の「今すぐ同期」の同期の部分は 1.4.4 のまま**（0j-47）: サーバの待ての門をかけない（`ManualSync.run` は `ServerWait` を読まない。待ての間も `syncNow()` を呼び、エンジンの決まりのまま再試行を消す）。1.4.4 からあるきっかけで、新しく足すのは 1. の保存と 2. の予定の読み直しだけ。待ての門は ☁ の `tapAction` にだけある（§3.4）。C9 が固定する。
- 設定の回る印は「最短 1 秒・終わるまで・20 秒まで」（`onSyncNow` を `() async -> Void` に）。設定の中ではトーストを出さない（状態の行と「最後に同期」が変わるのが手応え）。**節に新しい字を足さない**（`sheet-sync` の写真と店の写真 06-settings を変えないため）。
- 前面に戻るたびに予定を iOS に取りに行かせることはしない（M7_PLAN の行の範囲。言えば足せる、§0.5）。

### 3.6 (f) 端末の中だけの時間の記録

**今【事実】**: 同期の時間を記録する所は無い。「記録」のシート（設定 › 情報 で「バージョン」を長押し、`SettingsScreen.swift:747` → :335-336 の `InkTraceSheet(text: InkTrace.text, …)`）は、キャンバスの出来事を 64 行まで持つ `InkTrace`（`Ink/InkTrace.swift:15`、凍結の `DATA_1_1` の 7 行目）だけを出す。シートが出るのは TestFlight と審査の版だけ（`InkTrace.isAvailable`、:40-41）。

**1.4.5 で**（`SyncTimeLog`。0j-15）
- 置き場はメモリだけ、最後の 100 行。`InkTrace` の 64 行は分け合わない（キャンバスの記録と UI テストの probe を押し出さないため。`InkTrace.swift` は 1 字も変えない）。
- 書くのは TestFlight と審査の版だけ。`InkTrace.isAvailable`（`InkTrace.swift:40-42`）は `@MainActor`（:13）なので、**起動時に main で 1 回読み**、`SyncTimeLog.enable(_:)` で鍵付きの値に写す（どのスレッドからでも読める）。App Store の版では 1 行も書かない。
- 字は ASCII の短い印と秒数（例）: `leave bg=1 dirty=2`・`leave budget=29.9s`・`leave sent 2.4s (pull 0.6s push 1.4s)`・`leave expired 29.8s`・`leave no-time`・`leave skip wait`（LeaveSender。pull と push の秒は、LeaveSender の始まりから SyncTimeLog が覚えた直近の pull と push の終わりまでで出す。行 4 の △ の読みと作り方 E の判断の材料）、`push ok 0.6s`・`push err net`（`CloudKitDatabase.save`、:212-249）、`pull n=1 age=4.2s echo=1 via poll`・`pull empty x12`（`CloudKitDatabase.fetchChanges`、:113-170。`InkPage` の記録の `CKRecord.modificationDate` から今までの秒。中身の無い pull は 1 行にまとめて数える）、`state 14KB`（§3.2 の費用）、`events refresh`・`events changed +3.2s`（§3.5）、`active`・`follow +5`・`follow skip`・`net back`（ペーサー）、`push-notice`（AppDelegate）。時刻は最初の行からの経過（`Date` で測る。`systemUptime` は使わない、`InkTrace.swift:10-12` の注と同じ理由）。
- **口の置き方**（`CloudKitDatabase.swift`、CI では一度も呼ばれない（:7）ので、間違いは本人の TestFlight でしか見つからない。同期の要の 2 関数に触れるので、**足しだけで、戻り値と throw は 1.4.4 と同じ**）:
  - `recordWasChangedBlock`（:129-133）は CloudKit のキューで呼ばれる。そこでは今の `batch.changed.append` と同じ形で、`ChangeBatch`（:474-、凍結でない）に記録ごとの `modificationDate` と `recordChangeTag` を足すだけ。`SyncTimeLog`・`InkTrace` はそこで呼ばない。
  - 時間の行は `withCheckedThrowingContinuation` の閉包の外、`try await` が戻った後（`CloudKitDatabase` は `@MainActor`、:9 なので main）でまとめて 1 行に書く。throw の道は `do { … } catch { SyncTimeLog.note(…); throw error }` で**同じ error をそのまま投げ直す**。continuation の resume の数、`newToken`（:165・:169）、戻り値には手を入れない。
  - **自分の送りの戻り（echo）**: `fetchChanges` はこの端末が送った記録も変化として返す（エンジンは changeTag で飛ばす、`SyncEngine.swift:773`）。`save` の戻りの changeTag を `SyncTimeLog.rememberSent` でこのプロセスの間だけ覚え（最後の 200）、取得の中の同じ tag は `echo` と数えて `age` と `n` に入れない（T6）。**見分けは `SyncTimeLog.pullLine(changed:sent:now:namesOnly:via:)`（純粋な関数）に置き**、`CloudKitDatabase` は `ChangeBatch` の (changeTag, modificationDate) の並びと `SyncTimeLog.sentTags()` を渡すだけにする（CI で通らない所に見分けを置くと、変異 MT4 を捕まえられないため。第 3 版）。
  - **全消去の一覧は pull の行にしない**: `cloudErase` は `fetchChanges(since: nil, namesOnly: true)` を 2 回呼ぶ（`SyncEngine.swift:985`・:990）ので、`namesOnly` が真の取得は `pullLine` が nil を返し、記録に「pull n=全ページ age=古い」の誤った行を出さない（T6）。
  - リードの 1 行ずつの見直しで、**`CloudKitDatabase.swift` の差分は足しだけで、戻り値と throw が 1.4.4 と同じ**ことを必ず見る（§8.1 の D1 の関門）。
- **書かない物**: ページの id・名前・中身・日付・アカウント。`state.json`・UserDefaults・ファイル・CloudKit には書かない。外へは送らない（〔コピー〕は今の「記録」と同じく本人の手で）。
- シートの字は `InkTrace.text` の後に `--- sync ---` と `SyncTimeLog.text`（`SettingsScreen.swift:336` の 1 行）。シートの見出しやボタンの字は変えない。
- 「age」は iCloud の時計と端末の時計の差を含む【推定】。本人の確かめ（§9 の行 11）と確認ページの見本の読み方に書く。
- PrivacyInfo（`Sources/TegakiCalendar/PrivacyInfo.xcprivacy`、今は UserDefaults と起動時刻の理由）は変えない。App Privacy は「データの収集なし」のまま【推定: 外へ出さず、理由の要る API を使わない。§12.1】。

### 3.7 しないこと（理由）

| しないこと | 理由 |
| --- | --- |
| `SyncBackoff.debounce`（1.5 秒）を短くする | 凍結のテストが数で見ている（`SyncEngineTests.swift:191` の `recorded == [1.5]` ほか）。KitChecks（`main.swift:2848`）も。前面の待ちはレビューの主な原因ではない【推定】 |
| pull を飛ばす離れる送り（第 1 版の E-1 の `sendNow()`、`run(.pushOnly)` の形） | ほかの端末の「全て消す」の後に、古い system fields の送り → `recordNotFound` → 作り直しで、消したページを iCloud に戻しうる（H4、`docs/R1_2_4.md:9`、§3.1）。0j-30 |
| `save()` の待ちを裏で 0 にする | 凍結のテスト 45・49・50・51・53 は「裏の後の保存も 1.5 秒待つ」を前提に並びを見ている（safety の地図 §8.1）【推定（強）】 |
| 取り直しの間 30 秒（`pageFetchCooldown`）を替える | 定期の取得が同じ場面を拾う。替えると KitChecks（:2852）・Kit のテスト・M4-9 も替わる |
| `isLongLived` の送り・`BGTaskScheduler`・`UIBackgroundModes` の足し | 起動をまたぐ操作の拾い直しや Info.plist・審査の説明が要り、書いた直後の送りには効かない（writer の地図 §5.5） |
| ページ単位の取得（`pagesOpened`）での定期の取得 | 本体を毎回ダウンロードし、最大 15 ページ（`SyncEngine.swift:1239` の注）。ゾーンの差分の 1 周のほうが軽い |
| `UIApplication.didEnterBackgroundNotification` で送る | scenePhase との順が決まっておらず、画面の保存より先に送りが走りうる【推定】。送りは画面の `scenePhaseChanged` の 1 か所から |

---

## 4. データ互換

### 4.1 保存の形（変えない）

- 新しいページ id・マス名・線の項目・保存の形を作らない。`v` と書き出し `tegaki-app-export` v1 を上げない（K-5）。`state.json` の鍵は 11 のまま（`main.swift:2637`）。CloudKit の記録の型（`InkPage`・`Meta`）・ゾーン・購読（`tegaki-zone-changes`）を変えない。移行は無い。
- 新しい鍵（UserDefaults）も、新しいファイルも無い（時間の記録はメモリだけ）。App Privacy（データの収集なし）は変わらない。
- **古い版（1.0〜1.4.4）と混ぜても**、記録の形が同じなので、今までどおり合わさる。1.4.5 が変えるのは「いつ送るか・いつ取るか」だけ【事実（読み）: 新しい部品は `syncNow()` だけを呼ぶ】。
- **線が消える場面は 1.4.4 の決まりのまま**: 離れる送りも pull が先なので、ほかの端末の「全て消す」がまだ届いていない時に書いてすぐ離れると、その消去が先に当たり、書いたばかりの線も消える（H1 の決まり、§3.1・0j-30。L13 が固定）。1.4.4 の裏の待ちの送り（`run(.pushOnly)`）は pull をしないので、この場面で消したページを iCloud に戻しえた（H4 の形）。1.4.5 の離れる送りはそれをしない。ただし前面で書き続けた時の待ちの送りと、離れる前にもう積まれていた待ちの送りには、この形が今までどおり残る（凍結の `save()`・`scheduleDebouncedPush` を替えないため。§1.4 の (6)、§10）。

### 4.2 K-1〜K-11 とこの版での当てはめ

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3（:96-119）。

| 規則 | 1.4.5 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前を作らない |
| K-2 同じ id の線を別のマスへ付け替えない | 変えない（線に触れない） |
| K-3 1 つのページに 2 枚のキャンバスで書かない | 変えない |
| K-4 マスの意味を変えない | 変えない |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。InkModel の 9 ファイルと `InkPageRecord.swift` は 1 バイトも変えない |
| K-6 伸びる欄は一覧から外す | 変えない |
| K-7 互換テストは古い版の本物のコードで | 相手（1.0・<1.1.1>・1.2.3・1.3）はそのまま。新しい fixture は作らない（§4.3） |
| K-8 古い端末での見え方を新機能の文に | 新機能の文の最後の点に、古い版の端末では書いてすぐ閉じると次に開くまで送られないことがあることを書く（§7.2）。SUPPORT の「iPad と iPhone で版が違うと？」の行の中に 1 文（§7.4） |
| K-9 線の予算は持ち主のページで | 変えない |
| K-10 名前に `\|` と `~` を使わない | 新しい名前が無い（裏の時間の名前 `tegaki.sync.leave` は保存されない） |
| K-11 週の始まりとページ | 変えない |

### 4.3 互換の相手と fixture（変えない）

- 相手も fixture も足さない（データのコードに触れない）。compat-v1.0 の数の行 **131** 行が 1 つも変わらない（1.4.4 の V、`docs/R1_4_4.md:443`）【推定: 新しい部品は今の木の送り・取りの時だけを変える。互換の相手は取り出した古い木で走る（safety の地図 §2.4）】。

### 4.4 凍結のデータのコード（`tools/compat10/DATA_1_1.sha256`、20 行）

- **既定（0j-3）: 1.4.5 で変えてよい行は無い**。10 行目 `Sync/InkPageRecord.swift`（`8b6b4065…`）・11 行目 `Sync/SyncEngine.swift`（`c25862f0…`、今の木の `shasum -a 256` と同じ【事実】）・7 行目 `Ink/InkTrace.swift` を含めて 1 バイトも変えない。段「Data code frozen (re-based in 1.4.1 and 1.4.3)」（`build.yml:515`）の `shasum -c` で見る。
- 理由: (a)〜(f) は全部、エンジンの今の入り口（`syncNow()` :250・`waitUntilIdle()` :439・`snapshot` :68・`applicationDidBecomeActive()` :264）と凍結でないファイルで作れる【事実（読み）: 5 つの地図】。凍結のテストは新しい部品を作らないので、凍結のテストの通る道は 1.4.4 と同じ【事実（読み）: 凍結のテストがエンジンの口を直に呼ぶ（`applicationDidEnterBackground()` は SyncEngineTests に 8 か所・ZoneAccount 1・EraseFetch 1・Span 2、grep）】。
- **作り方 E（予備）**: **始める条件は 0j-3 の 1 か所だけに書く**（ほかの節はそこを指す）。条件の行が起きた時だけ、リードが決めて 11 行目を作り直す。見直しの強い直しで凍結のファイルが要る物も、既定には入れず、ここに条件つきで置く（0j-29）。
  - **許す行の全部**（5583b0e の行番号。ほかの行は 1 字も変えない）:

    | # | 場所 | 足す・替える | 中身 |
    | --- | --- | --- | --- |
    | E-1（第 2 版で替え、第 3 版で guard を替えた） | `syncNow()`（:250-255）の直後、:256 の空行の後 | 足す（6 行） | `/// 1.4.5: …` の注と `func sendNow() async { guard !inactive, started, !(retryTask != nil && snapshot.status == .pending) else { return }; cancelDebounce(); _ = await enqueueCycle().value }`。**pull が先の 1 周**（`.cycle`。0j-30: pull を飛ばす形は全消去の後に古いページを戻しうるので採らない、H4）で、`.pending` の再試行（サーバの待て `.retryLater` :1056-1058 ほか）が待っている時だけ始めない（`ServerWait` より確かなサーバの待ての守り、0j-28）。回線の backoff の再試行（`.offline`、:1045-1047）は `retryTask` が待ちの間 nil にならない（:1127-1130）が、`.offline` なので止めず、W と同じく離れる送りをする（行 9 の場面を W より悪くしない。第 3 版、見直し round 2）。使うのは `LeaveSender` だけ。裏の時間を短くする手当てではない |
    | E-2 | ファイルの末尾（:1325 の後） | 足す（extension 1 つ、10 行まで） | `func networkRestored() async { guard !inactive, started else { return }; backoff.reset(); await syncNow() }`（:1237- の 1.3 の extension と同じく、同じファイルの extension から `private` を使う） |
    | E-3（第 2 版で足した） | E-2 と同じ extension の中 | 足す（8 行まで） | `func pollNow(confirmingAccount: Bool) async { guard !inactive, started else { return }; if confirmingAccount { accountCheckRequested = true }; await syncNow() }`。ペーサーが定期の取得の N 回に 1 回（既定 10 分に 1 回）だけ `true` で呼び、知らせの遅れた切り替え（Split View・Slide Over・Mac）でも確かめる（費用は 10 分に要求 2 つ）。E-3 を入れたら Mac でも定期の取得をしてよいかを、リードが決め直す |

    `LeaveSender` は E-1 があれば `syncNow()` の代わりに `sendNow()`、`NetworkWatch` は E-2 があれば `networkRestored()`、`ForegroundPacer` は E-3 があれば `pollNow(confirmingAccount:)` を呼ぶ。`applicationDidEnterBackground()`（:259-262）・`save()`（:168-188）・`syncNow()` の中身は替えない（凍結のテストが直に呼ぶ口の振る舞いを変えない）。E のどれかを入れたら、確かめ表は**全部の行**をやり直す（§8.5）。
  - **手順**（`r15` の `docs/R1_5_CONTRACT.md:724-732` の 1〜6 と、`docs/R1_4_3_CONTRACT.md` §8.4 の形。前例は 11 行目を 1.2.3（`docs/R1_2_3.md:134-136`）・1.2.4・1.3 で作り直した）: ① 行を足す commit と同じ commit で `DATA_1_1.sha256` の **11 行目だけ**を新しい `shasum -a 256` に書き直す（1〜10・12〜20 行目は 1 字も同じ）。新しい値を記録に書く。② 手元で `tools/l10n/lint-skip.txt:21` の `Sources/TegakiCalendar/Sync/SyncEngine.swift` を一時的に外して `python3 -I tools/l10n/lint.py` が OK、元に戻す（`git diff` が空）。新しい画面の字のキーを `SyncEngine.swift` に置かない。③ `docs/R1_4_5.md` に commit・足した行の全部（実際の行番号）・その行を通るテストの名前。④ 行の見直しの前に、役の枝の速い道で凍結の段の全部（164 行）と凍結の同期のテスト 7 クラスが緑、通しの run で同期の繰り返し（§5.6）と互換の数の行 131。⑤ リードが diff を 1 行ずつ見て「リードの決定」を記録。⑥ **段の名前（`build.yml:515`）は替えない**（`r15` が同じ行を「(re-based in 1.4.1, 1.4.3 and 1.5)」に替えた【事実: `r15` の build.yml の hunk -515】ので、替えると取り込みでぶつかる。注の行を 1 つ足すだけ。名前は `r15` へ入れる時に「1.4.5 も」と足す）。
  - E にしても、safety の地図の「13 か所」の読み（凍結のテストが `applicationDidEnterBackground()` を呼ぶ時に送る物が無い）には頼らない（E は `applicationDidEnterBackground()` を替えない）。変異の枝の MG（§5.7）も 11 行目を作り直す形のまま。`r15` へ入れる時は、`r15` の 1 行目（1.5 の値）と 1.4.5 の 11 行目が 10 行離れていて、git は自動でまとめる見込み【推定】。まとめた後に `shasum -a 256 -c` で 20 行とも OK を確かめる。
- `InkPageRecord.swift`（10 行目）は、E でも替えない（保存の形、K-5）。

### 4.5 保存のバイト（関門 2）

- `InkLedgerTests.testLedgerWritesTheCompatShapes`・`ScreenshotModeTests.testDemoPagesMatchCompatFixtures`・`SpanSessionTests.testSpanSessionWritesTheCompatSpanShapes` が、作り直さずに今の fixture と 1 バイトも同じ（R1_4_4_CONTRACT §4.5 と同じ 3 つ）。D0・D1・V の通しの run で見る。違えば止める。

---

## 5. テスト

新しいテストは新しいファイル。エンジンを動かすテストは今の形（偽の iCloud `InMemoryCloudDatabase`、`TestSleeper`、`now` の変数を `clock:` に渡す。`SyncEngine(store:stateStore:database:clock:sleep:)`）。**新しい部品の時計・回線・電力・裏の時間は、それぞれの立て役を渡す**（`TickerStandIn`（ペーサーの `clock:`・`sleep:`）・`PathMonitorStandIn`（`NWPathMonitor` の代わり。`NetworkWatch(makeMonitor:)` に渡す、§2.1）・`PowerStandIn`・`BackgroundTimeStandIn`）。**`TickerStandIn` の決まり**（第 4 版）: `advance` は眠りを 1 つずつ、始まった順に起こし、起こした `Task` が main actor に戻ってペーサーの数え（`settle()` が待つ物）に入るまで返らない（`TestSleeper` の着いた合図と同じ、`TestSleeper.swift:21-49`・`docs/R1_2_3.md` §4）。`settle()` はその数えで待つ。ペーサーの前面・裏の知らせは、テストが作った `NotificationCenter()` を `start(center:)` に渡して post する（同期の繰り返しの段でも同じ）。`engineLive` は毎回はっきり渡す（偽を渡すのは L11・P9 だけ。0j-46）。新しい部品はエンジンの `sleep` を使わないので、`TestSleeper.advance()`（止まっている sleep を全部起こす、`Tests/TegakiCalendarTests/TestSleeper.swift:39-49`）の数え（`sleeper.recorded`）を動かさない。`TestSleeper` の注意（2 本以上の sleep を止めたまま偽物の DB を pause して `advance()` しない、`advance()` を 2 つのタスクから同時に呼ばない。`docs/R1_2_3.md:162`）を守る。**待ち方の決まり（0j-31）**: `engine.waitUntilIdle()` は数えた仕事だけを待ち、数えない 1.5 秒の待ち（`pause`、:1211-1215）は待たない。`sceneLeft` の直後は `LeaveSender` の `Task` が `Task.yield()` で止まっていて `syncNow()` をまだ積んでいないので、そのまま `waitUntilIdle()` を呼ぶとすぐ返る【推定】。だから新しい部品を動かしたテストは、**その部品の `Task`（`sceneLeft` の戻り値）か `settle()` を await してから `engine.waitUntilIdle()`** を呼ぶ（ペーサーの時計・追いかけ・回線の戻りの 1 周はペーサーの `settle()`、`ManualSync.run` は返った値）。新しい部品のサーバの待ては `serverWait:` の立て役で渡す。`ServerWait` の static を書くのは R1 と C9 だけ（C9 は `run` が static を読まないことを見るため、§5.4・0j-48）で、どちらも `setUp` と `tearDown` で `resetForTests()`。`SyncTimeLog` の記録を読むテスト（`SyncTimeLog.text` を読む物。T1・T2・T4・T5・K8・A3 など）は `setUp` で `SyncTimeLog.resetForTests()` と `enable(true)`、`tearDown` で `resetForTests()`（記録はプロセスの間 1 つで、ほかのテストの裏の送りも書くため。第 4 版）。テストの番号は M4_CONTRACT §8.2 の続きで **63 から**（54〜62 は 1.3 で使った【事実: safety の地図 §9】）。結果と run の番号を `docs/R1_4_5.md` に書く。

### 5.1 凍結のテスト（1 字も直さない。例外を作らない。0j-16）

| 表 | 行 | ファイル | 1.4.5 で見る所 |
| --- | --- | --- | --- |
| `TESTS_1_2_3` | 7 | `SyncEngineTests.swift`（61 本） | 待ち 1.5 秒（:191）、裏の後の保存（テスト 45、:1309-）、前面の戻りの費用（テスト 47）、プッシュの 20 秒（テスト 18、:488）、自分では再試行しない失敗（テスト 14、:402）、サーバの待て（テスト 15、:419）、backoff（テスト 13、:373）、文の字（`testStatusWording`、:941） |
| `TESTS_1_3` | 22・23・24 | `SyncEngineEraseFetchTests`・`SyncEngineSpanTests`・`SyncEngineZoneAccountTests` | H4・窓のページ・G4 |
| `TESTS_1_3` | 20・14・16 | `SpanSessionTests`・`ScreenEraseTests`・`ScreenPathsSpanTests` | 本物のエンジンの上の画面の道。保存 → エンジンの順（`sceneLeft`） |
| `TESTS_1_2_3` | 3 | `CalendarRootScreenTests.swift` | `GatedAction.allCases.count == 19`（:77） |
| `TESTS_1_4_1` | 3・14 | `HeaderOrderTests.swift`・`HeaderRoomUITests.swift` | 見出しの並び（:21-28）、☁ を「同期」で始まる名前で探す（:62） |
| `TESTS_1_4_2` | 4 | `ColorPanelWiringTests.swift` | `scenePhaseChanged` の字（:93-111） |

- 【事実（読み）】凍結のテストは新しい部品（`LeaveSender`・`ForegroundPacer`・`NetworkWatch`・`ManualSync`・`SyncTimeLog`）を作らないので、通る道は 1.4.4 と同じ。凍結でないが同期を読むテスト（`SyncStateStoreTests` 7・`CloudKitDatabaseMapTests` 12・`InkPageRecordTests` 9・`ExportBuilderTests` 14・`PaperFitTests`（☁ の読み上げの名前「同期: 保存済み」、`PaperFitTests.swift:494`））もそのまま通る【推定】。
- **落ちたら**: 凍結のテストが 1 つでも落ちたら、テストは直さずコードを直す。直せなければ止めて、契約を直す。

### 5.2 書き直す前の版のテスト

- **無い見込み**【推定: 1.4.5 は月・年・キャンバス・保存に触れず、`SettingsScreen(` と `PageHeaderView(` を作るテストは無い（ui の地図 §1.3・§3、grep 0）。`onSyncNow` の型の替えは呼ぶ所 1 つ（`CalendarRootScreen.swift:1189`）だけ】。速い道で落ちる前の版のテストが見つかったら、R1_4_4_CONTRACT §5.2 の決まり（名前を挙げる・消さない・確かめの数を減らさない・自分の commit・リードが 1 行ずつ見る）で扱い、契約に追記する。

### 5.3 守りの表

- **`TESTS_1_4_4` は 1.4.5 では作らない**（0j-22）: `r15` が `tools/span/TESTS_1_4_4.sha256`（7 行、b12b648 の blob）と段を作ってある【事実: process の地図 §3】。1.4.5 は `FixedRows*` に触れないので、守りの空白は無い【推定】。`r15` へ入れる時に `r15` の物がそのまま残る。
- 1.4.5 の新しいテスト（§5.4・§5.5）は、1.4.5 の中では凍結しない。**1.5 では作らず、1.5 の次の版の D0 で `TESTS_1_4_5.sha256` にする**（0j-22。1.5 の D0 は済んでいて、凍結の段の数 171 が 1.5 の関門なので、途中で行を足さない）。`r15` の記録への追記にも入れる（§8.6）。

### 5.4 新しいテスト（単体）

| 役 | ファイル（新しい） | テスト（番号は 63 から。名前は持ち主が決めて記録） | 捕まえる変異（§5.7） |
| --- | --- | --- | --- |
| Y | `LeaveSenderTests.swift` | どのテストも始めに `cameBack()`（前面にいた）を呼ぶ（L12 を除く）。`engineLive: true` で作る（L11 を除く）。`sceneLeft` の戻りの `Task` を await してから `waitUntilIdle`（0j-31）。**アカウントの確かめに頼るテスト（L1・L5・L6・L7・L10・L13・L14・L15・L16）は裏の形で書く**（0j-43）: `cameBack()` の後、送りの前に `applicationDidEnterBackground()` → `sceneLeft(background: true)`。わけ: 前面で確かめ済みのエンジンは `needsAccountCheck` が偽（`awayFromForeground` か `accountCheckRequested` の時だけ真、`SyncEngine.swift:532-541`）で、`.cycle` は確かめず（:465）、`confirmedForSending` は確かめずに真を返し（:549）、`checkStillFresh` は裏でしか止めない（:568）。`.inactive` で書くと、L6 は `userRecordName` で止まらず、L7 は確かめがもう 1 組にならず、L16 は 2 回目の送りが `"_user-b"` へ出て `count(.save) == 2` になる（直していないコードでも落ち、MG1・MG2・MG3 の的として決まらない）。`.inactive` で書くのは、確かめ無しを見る L2（と向きを見る L12・K5）だけ。L18 は `.inactive` で始めて途中で裏に回る形（第 4 版）。**送り**: L1 確かめ済みで保存 → `sleeper.recorded == [1.5]`・`save` 0 → `applicationDidEnterBackground()` → `sceneLeft(background: true)` → `waitUntilIdle` → mark の後の呼び出しが `[.accountStatus, .userRecordName, .fetchChanges, .save]`、`dirty == []`、`.synced`。続けて `advance()`（消された 1.5 秒が起きる）でも呼び出しは増えない。L2 `.inactive`（`sceneLeft(background: false)`）は確かめ無しで `[.fetchChanges, .save]`。L3 送る物が無い → 呼び出し 0・`begin` 1・`end` 1（門 B で返す）。L4 `.localOnly`・`.accountMismatch` → 0・時間 0（門 A）。L5 知らせ無しのアカウントの切り替え（`db.userName` を替える）→ 裏 → `[.accountStatus, .userRecordName]` だけ、`.accountMismatch`、印が残り記録に届かない。L6（裏）確かめの途中の切り替え（`pause(.userRecordName)` → `waitUntil { calls に .userRecordName }` → `simulateAccountChange(status: .available, userName: "_user-a")` → `accountChangesHandled == 1` を待つ → `resume`。**同じ名前**で、epoch だけが止める形。凍結のテスト 52 `SyncEngineTests.swift:1469-1495` と同じ形で、偽物の DB の `userRecordName` は止まった後の `userName` を返す（`InMemoryCloudDatabase.swift:109-112`）ので、別の名前だと epoch を外しても `.accountMismatch` で止まり的にならない）→ mark の後の呼び出しが**ちょうど `[.accountStatus, .userRecordName, .accountStatus, .userRecordName, .fetchChanges, .save]`**（`count(.fetchChanges) == 1`・`count(.save) == 1`、2 回目の確かめより前に `.fetchChanges`・`.save` が無い）、`.synced`、`dirty == []`。わけ（第 3 版で第 2 版の「`save` 0」を直した）: 1 回目の 1 周は確かめの直後の epoch（:476）で止まり、`accountChanged`（:672-678）が積んだ 1 周がもう一度確かめ、同じアカウントなので取りに行って送る。MG3（:677 の epoch を外す）では 1 回目の 1 周がそのまま取りに行って送り、積まれた 1 周がもう一度確かめて取りに行くので `[.accountStatus, .userRecordName, .fetchChanges, .save, .accountStatus, .userRecordName, .fetchChanges]`（`count(.fetchChanges) == 2`）になり、並びと `fetchChanges` の数で落ちる（`save` の数はどちらも 1 なので数では見ない）。L7（裏）3 ページで 1 件目の後に `now += 11` → `checkStillFresh` で確かめがもう 1 組、全部送れる。L8 送りの途中で前面に戻る（`pause(.save)` → `cameBack()` → `applicationDidBecomeActive()` → `resume`）→ 前面の 1 周が残りを送り、どのページも記録と同じ、`dirty == []`。L9 回線なし → `.offline`、印が残る、`sleeper.recorded.last == 15`。L10（裏）iCloud の全消去が保留（送る物は無い）→ 門 B を通る → 確かめ → 消す。L11 `engineLive: false` で、動かないエンジン（`screenshotDemo`）→ 要求 0・`begin` 0（門 A。印を偽で渡すので、送る物の無い動くエンジン（L3 の `begin` 1・`end` 1）と見分けられる。0j-46）。L12（0j-27）戻りの `.inactive`: `cameBack()` を呼ばずに（起動の後か `sceneLeft(background: true)` の後に）`sceneLeft(background: false)` → 要求 0・`begin` 0。L13（0j-30）送ってあったページをほかの端末が全消去（`db.simulateRemoteDelete`）、この端末はまだ知らずにそのページに 1 本書く → 裏 → `sceneLeft` → mark の後の呼び出しが `[.accountStatus, .userRecordName, .fetchChanges]` で `.save` 0、そのページのファイルが無い、`dirty == []`、偽物の DB にそのページの記録が無い（書いたばかりの線も消え、iCloud に戻らない。H1）。L14（F12）2 ページ、裏の送りの途中で時間が切れる（`pause(.save)` → 立て役の `expire()`）→ `db.userName = "_user-b"`・`now += 60` → `resume` → 次のページは送らない、`.accountMismatch`（凍結のテスト 50 の裏の送り版）。L15（F4、裏）離れる送りの途中で保存（`pause(.save)` → `save(month v2)` → `resume`）→ `count(.save) == 2`、記録に v1・v2（`pushAgain`、`SyncEngine.swift:510-514`）。L16（MG1 の的、裏）L15 の形（`applicationDidEnterBackground()` → `sceneLeft(background: true)`）で、`resume` の前に知らせ無しで `db.userName = "_user-b"` → 2 回目の送り（`pushAgain` の `run(.pushOnly)`）は `confirmedForSending`（:547-552）の確かめで止まる。`count(.save) == 1`、`.accountMismatch`、v2 の印が残る。**裏であることが落ちる条件**: 裏では `needsAccountCheck` が真なので `confirmedForSending` が確かめ、別の名前で止まる。`.inactive` だと前面で確かめ済みなので確かめずに真を返し（:549）、v2 が `"_user-b"` へ出て `count(.save) == 2` になる。MG1（`confirmedForSending` を外す）は裏でも確かめずに送るので、`count(.save) == 2` で落ちる（`checkStillFresh` は確かめが新しいので止めない）。L17（0j-28）`retryLater(after: 120)` の `.pending`（送る物あり、`serverWait` の立て役も 120 秒先）で `sceneLeft` → 要求 0・`begin` 0、`sleeper.recorded.last == 120` のまま。L18（第 4 版。§3.1 の `.inactive` で始めた 1 周の途中で裏に回る、実機でいちばん多い道）`.inactive`（`sceneLeft(background: false)`）で送りを始め、`pause(.fetchChanges)` → `now += 11` → `applicationDidEnterBackground()` → `sceneLeft(background: true)`（K5 の形で新しい時間は始めない）→ `resume` → 1 周目は送りの前の `checkStillFresh`（`SyncEngine.swift:889` → :567-575。`enqueueCycle()` してから止まる）で止まり、積み直した 2 周目が確かめから送る。mark の後の呼び出しが `[.fetchChanges, .accountStatus, .userRecordName, .fetchChanges, .save]`、`dirty == []`、`begin` 1・`end` 1 で、`end` は 2 周目の `.save` の後（立て役が `end` の時の呼び出しの数を覚える。2 周目は `syncNow()` が待つ 1 周の外なので、`waitUntilIdle()` まで待ってから返す）。**時間**: K1 並びが `begin → 要求 → end`、`begin` 1・`end` 1、名前 `tegaki.sync.leave`。K2 期限（`expire()`）で `end` 1、後で `resume` しても `end` は 1 のまま、送れていないページは印のまま。K3 もらえなかった（nil）→ `end` 0、送りはする。K4 失敗（回線なし・容量・別のアカウント）でも `end` 1。K5 `.inactive` → `.background` の続けての 2 回で `begin` は 1。K6 `cameBack()` で `end` 1。K7 立て役の `begin` の中で `onExpire` を呼ぶ（id を覚える前の期限）→ `end` は 1 回、送りはする。K8 `.background` で `remaining` を 1 回だけ読み、記録に `leave budget=` が 1 行（記録は `setUp` で空にする、§5）。K9（第 4 版。§3.1 の 4 の番）番の決め（`turn`）を純粋な形（名前は持ち主）に置き、1 回目の番で始めた `Task` が 2 回目の番の後に終わっても時間を返さず、返すのは最後の番だけ、を見る。あわせて本物の `LeaveSender` で、離れる（`pause(.save)`）→ `cameBack()` → また離れる → `resume` → 両方の `Task` を await → `end` は合わせて 2（1 回目の id は `cameBack()`、2 回目の id は 1 回だけ。二重の `end` なし）。わけ: どちらの `Task` も同じ `waitUntilIdle()` の後に終わるので、本物の部品の上では、どちらが返したかは main actor の順で決まり、変異の捕まえが揺れる | ML1〜ML13・MG1〜MG3 |
| Y | `ScreenLeaveOrderTests.swift`（`SessionTestBed` の形を写す。凍結の `ScreenPathsSpanTests` は直さない） | O1 窓に 1 本書いて（受け箱のまま）`paths.sceneLeft(background: true)` → `sceneLeft` の送り → `advance()` なしで `.save`、記録にその線。O2 1 ページの道でも同じ。O3 保存の閉包が送りより先に呼ばれる（呼んだ順を記録）。O4（書いている最中の取得）画面に保存前の線があり、エンジンは `.synced` → 相手の変化（`db.simulateRemoteSave`）→ `engine.syncNow()`（ペーサーと同じ入り口）→ 保存前の線が画面に残り、保存の後に送られて記録に両方の線。O5 最初の保存では dirty でない線（`saveFirst` の閉包の中で線を足して、次の手番の書き戻しを作る）も、門 B の前の `saveFirst()` で保存されて送られる | ML3・ML11 |
| Y | `ForegroundPacerTests.swift` | ペーサーの `settle()` を await してから `waitUntilIdle`（0j-31）。`engineLive: true`（P9 を除く）と `PowerStandIn` の `PowerState` で作り、`start(center:)` にテストの `NotificationCenter()` を渡し、前面・裏はそこへ `UIApplication.didBecomeActiveNotification`・`willResignActiveNotification` を post する（0j-46）。**定期**: P1（`engineLive: true` をはっきり渡す。XCTest のホストでも時計が回ることを見る）前面で時計が鳴ると `[.fetchChanges]` だけ増える。裏・`.inactive` では 0、時計は止まる。P2 直前の 1 周（`lastSyncAt` が新しい）なら 0。P3 `now` を 1 時間進めながら（各 1 周の後に `now += 1`）鳴らすと `fetchChanges` は Wi-Fi で **100 以上** 121 以下・携帯で **50 以上** 61 以下（間隔が倍にならない）。P4 `.error(.quota)`・`.error(.permission)`・`.error(.server)` で 0。P5 `.offline`（15 秒の再試行が待っている）で 0、`retryLater(after: 120)` の `.pending` で 0 かつ `sleeper.recorded.last == 120` のまま（混み合いの決まり）。P6 前面・知らせ無しの切り替え ＋ ゾーン消失 → G4 の確かめ → `.accountMismatch`、`save`・`ensureZone` 0。P7 `.localOnly`・`.accountMismatch` で 0。P8 鳴らした後も `sleeper.recorded` が増えない。P9 `engineLive: false` では時計も追いかけも作らない（前面の知らせを post して 1 時間進めても `fetchChanges` 0。アプリでは写真モード・XCTest のホスト・`--no-icloud` に当たる）。P10 低電力・低データ・熱 `.serious` で 0、戻ると再開。P11（第 3 版で外した。自分の間合いを持たないため。番号は使わない）。P12（0j-29。**今と同じ残りの穴の固定**）前面・確かめ済みで、知らせ無しで `db.userName = "_user-b"`（ゾーンと token はそのまま）→ 定期の 1 周 → 呼び出しは `[.fetchChanges]` だけ（確かめ無し）、`.synced`（1.4.4 の前面の 1 周と同じ。作り方 E-3 を入れたらこのテストを替える）。P13（0j-29）`isMac: true` → 定期の時計を作らない（1 時間で定期の `fetchChanges` 0）。追いかけは 2 回走る（A1 と同じ実機の順で見る: 先に `applicationDidBecomeActive()` → `waitUntilIdle()`。第 4 版）。P14（0j-28）`.synced` でも `serverWait` の立て役が先の時刻なら 0。P15（D1 の見直し）裏から戻った確かめが `.temporarilyUnavailable`（`.synced`・`lastSyncAt` はそのまま）→ ペーサーに `didBecomeActive` → 300 秒進めて、呼び出しは `.accountStatus` の 10 だけ（毎秒にならない）。アカウントが戻ると次の刻みで `[.accountStatus, .userRecordName, .fetchChanges]`、その次は `[.fetchChanges]`。P16（D1 の見直し）時計を 1 時間戻した（`lastSyncAt` が今より先）→ 最初に起きるのは今 ＋ 30 秒。前面の 1 周が `lastSyncAt` を今にした後、その刻みで `fetchChanges` が 1。**追いかけ**: A1（実機の順、0j-26）`sync.applicationDidBecomeActive()` → `waitUntilIdle()`（`lastSyncAt` = now）→ ペーサーに `didBecomeActive` → 5 秒進めて `settle()` → `fetchChanges` が 1 つ増える → さらに 10 秒（+15 秒）進めて `settle()` → もう 1 つ増える。0 秒には増えない。A2 `.pending`（自分が書いた後）なら追いかけは 0。A3 直前の 1 周の終わりから 3 秒未満（+4 秒にプッシュの 1 周）なら +5 秒の追いかけは飛ばし（記録に `follow skip`）、+15 秒は走る。A4 サーバの待ての間は 0。**ならし**: H1 ペーサーの 1 周の間に `.syncing`・`dirtyCount == 0` なら `header(for:)` が `.synced` の見出し（「保存済み」）。H2 ☁ で始めた同期・プッシュ・前面の 1 周では今の `status.header`。H3 `dirtyCount > 0` なら今の `status.header`。H4 写真モードでは `status.header` と同じ。H5 ペーサーの 1 周が `.offline`・`.error`・`.localOnly` で終わる → すぐその見出し（ならさない） | MP1〜MP7・MP9〜MP12・MA1・MA2・MH1〜MH3 |
| Y | `NetworkWatchTests.swift` | 回線の知らせ（`PathMonitorStandIn` を渡した本物の `NetworkWatch`、§2.1）はペーサーが受けて 2 秒待ち 1 周を始めるので、知らせの後は**ペーサーの `settle()`** を await してから `waitUntilIdle`（0j-31。`NetworkWatching` は `settle()` を持たない）。ペーサーは `engineLive: true` と `start(center:)` で作る。N1 最初の知らせ（つながっている）で 0。N2 `.offline` → つながる → 2 秒で 1 周、`.synced`。その後 `advance()` で古い 15 秒が起きても呼び出しは増えない。N3 `.synced` で 0。N4 2 秒の間に 5 回の上下で 1 周。N5 `retryLater(after: 120)` の `.pending` で 0。N6 起動の確かめが回線なしで失敗した後 → 並びの頭が `[.accountStatus, .userRecordName]`。N7 `.accountMismatch`・`.localOnly` で 0。N8 裏で 0。N9 1 回目の後もまだ `.offline` なら 5 秒後にもう 1 回、3 回目は無い。N10（0j-10）`start()` を 2 回呼んでも monitor を作るのは 1 回・cancel は 0（`PathMonitorStandIn` が作った数と cancel の数を数える）。裏 → 前面（テストの `NotificationCenter` に `willResignActiveNotification` → `didBecomeActiveNotification` を post）の後も、上下の知らせで 1 周（立て役は cancel の後の start では知らせない）。N11 最初の知らせの前は `current == nil` で、ペーサーの門 4 は開く。`.requiresConnection` は reachable（純粋な `NetworkState.from(status:expensive:constrained:)` で `.satisfied`・`.requiresConnection` が真、`.unsatisfied` が偽。第 4 版）。N12（0j-28）サーバの待ての間は 0 | MN1〜MN6 |
| S | `ManualSyncTests.swift` | `run` の後は返った値を await（0j-31）。`run` の前に `now` を進める（`lastSyncAt` は ms に丸めた `clock()` で、`reached` は前と比べるため。第 4 版）。C1 `tapAction` の表（全部の状態 × 走っている・いない × ペーサーの 1 周か・でないか × サーバの待てか・でないか。ペーサーの 1 周の `.syncing` → `.syncNow`、サーバの待て → `.showStatus`（状態が `.synced` でも `.pending` でも）、`.localOnly`・`.accountMismatch` → `.openSettings`）。C2 `run` の順が 保存 → 予定 → `syncNow`（呼んだ順と、保存したページが同じ 1 周の `save` に入ること）。C3 `toast(after:)` の表（「同期済み」は `.synced` で `reached` が真の時だけで `sync.status.synced` の今の字、`.synced` で `reached` が偽は「同期中…」（`sync.status.syncing`。第 4 版）、`.pending`・`.syncing` は `settingsText`（「同期中…」）、失敗は `settingsText`、`.error` は赤、nil で出さない）。C4 `limit` を過ぎたら nil（偽物の DB を pause。`sleep:` の立て役で limit を起こし、本物の 20 秒を待たない。nil が返った後に `resume` すると往復は終わり、`waitUntilIdle` で `.synced`）。C5 動かないエンジン（`engineLive: false`）で呼び出し 0・`.synced`・`reached` 真（写真モードのトースト「同期済み」、U と同じ）。C6 ☁ の読み上げの名前が「同期: 保存済み」のまま。C7 走っている間の 5 回のタップで往復は 2 回まで。C8（0j-28、☁ の道）`retryLater(after: 120)` の後に ☁（`serverWaiting` 真）→ `tapAction` が `.showStatus`（その道では `run` を呼ばないので要求 0、`sleeper.recorded.last == 120` のまま）、`waitingToast()` は「同期中…」（`sync.status.syncing`）。**`ServerWait` が先の時刻で状態が `.synced` の時も `.showStatus` で、トーストに「同期済み」は出さない**（第 3 版）。C9（0j-47・0j-48、設定の道）同じ `retryLater(after: 120)` の後に、**`ServerWait.note(after: 120)` もテストが書き**（偽物の DB は `map` を通らない（`InMemoryCloudDatabase.swift:193-205` の `gate` は `failNext` を投げるだけ）ので、アプリで `map` が書く「待ての間」をテストが作る。`setUp`・`tearDown` で `ServerWait.resetForTests()`）、設定の「今すぐ同期」と同じく `ManualSync.run` を直に呼ぶ → 1.4.4 と同じく `syncNow()` が走り（mark の後に `.fetchChanges` 1）、120 秒の再試行は消え（その後 `advance()` しても呼び出しは増えない）、`.synced`・`reached` 真（`run` は `ServerWait` を読まない。MC7 の下では `ServerWait.notBefore()` が値を持つので `syncNow` を呼ばず、`.fetchChanges` 0 で落ちる）。C10（第 4 版）iCloud に届かなかった 1 周: 確かめを起こすため裏の形（`applicationDidEnterBackground()`）で `db.status = .temporarilyUnavailable` → `run` → mark の後の呼び出しは `[.accountStatus]` だけ、状態は前の `.synced` のまま（`SyncEngine.swift:626-629` は `setStatus` しない）、`reached` 偽、`toast` は「同期中…」（「同期済み」を出さない） | MC1〜MC9 |
| S | `EventRefreshTests.swift` | E1 許可なし・写真モードでは iOS に頼まない（`EventRefresh` の純粋な部分に `refresh`・`reload` の閉包を渡して数える）。E2 許可ありで `refresh` 1・`reload` 1、順は `refresh` が先。E3 `EventStoreModel(defaults:screenshot:)` を呼べる（コンパイルできて作れる）ことだけを見る（凍結の `EventStoreModelSpanTests` の前提。init の字は読まない: `r15` が init に引数を足した（`git diff 5583b0e HEAD -- Calendar/EventStoreModel.swift`）ので、字を読む形は取り込み 1 の後の 1.5 の V で落ちる）。E4 `events refresh` の後、最初の `EKEventStoreChanged` で `events changed +Ns` が 1 行（2 回目の知らせでは書かない）。60 秒を過ぎた知らせでは書かない。refresh を 2 回続けても観察者は 1 つ（知らせ 1 回で行は 1 つ） | （MC2 は C2 だけ） |
| S | `SyncWiringTests.swift` | W1 `CalendarRootScreen.swift` の code only（`WeekMemoSpanTests.codeOnly` の形）で、`onSyncTap:` の閉包が `syncTapped()` を呼ぶ、`onSyncNow:` が `manualSync(fromTap: false)` を呼ぶ、`scenePhaseChanged()` の本体（`OnePageRevealTests` の `body(of:)` の形で `private func scenePhaseChanged() {` の本体を切り出す）の中で `leaveSender.sceneLeft(` が `paths.sceneLeft(` の後、同じ本体の中で `leaveSender.cameBack()` が `sync.applicationDidBecomeActive()` の前（`sync.applicationDidBecomeActive()` は `appear()` の :1639 にもあるので、ファイル全体では比べない）、`appear()` の本体の中に `scenePhase == .active` の時の `leaveSender.cameBack()`。`@State private var leaveSender` の宣言がちょうど 1 つで、ほかに `leaveSender` を宣言する `let`・`var` が無い（第 4 版、0j-49。`let` で持つと作り直しのたびに新しい部品になり、離れる送りが黙って動かなくなる）。全部の字の `.onChange(of: scenePhase) { scenePhaseChanged() }` がちょうど 1 つ（§2 の字と同じ。`.onChange(of: scenePhase)` だけの字は今のコードにもう 3 つある、`CalendarRootScreen.swift:879`・:940・:3834。凍結の `ColorPanelWiringTests.swift:110` と同じ字を見るだけで、そのテストは直さない） | MW1 |
| Y | `SyncTimeLogTests.swift`・`SyncTimeLogEngineTests.swift`（T5 だけ） | T1 `enable(false)` なら 1 行も書かない（`tearDown` の `resetForTests()` で、後のテストに `enable(false)` を残さない）。T2 100 行を超えたら古い物から消える。T3 ページの名前を渡しても字に出ない（行を作る純粋な関数で）。T4 中身の無い pull は 1 行にまとまり数が増える。T5（第 4 版で自分のクラス `SyncTimeLogEngineTests` に分けた。同期の繰り返しの段にクラスの名前で並べるため、§6.1）記録の有無で偽物の DB の呼び出しと `state.json` の鍵（11）が同じ（偽物の DB で走る。本物のアダプタの口は CI では通らないので、リードの 1 行ずつの見直しで見る、§3.6）。T6 自分の送りの戻り（`sent` に入る tag）は `pull n` と `age` に入らず `echo` と数える（純粋な `pullLine(changed:sent:now:namesOnly:via:)` で。第 3 版: 見分けを CI で通らない `CloudKitDatabase` に置かない）。`namesOnly: true`（全消去の一覧）は nil。T7 `leave sent` の行に pull と push の秒が出る（純粋な関数で） | MT1〜MT4 |
| Y | `CloudKitDatabaseMapTests.swift`（凍結でない。1 本足す） | R1（0j-28）`map(CKError(.requestRateLimited, retryAfter 120))` が今と同じ `.retryLater(after: 120)` を返し、`ServerWait.notBefore()` が約 120 秒先。ヒントの無い `.retryLater`（`.accountTemporarilyUnavailable`）は 15 秒先。ほかの error では書かない。120 秒のヒントの後にヒントの無い `.retryLater` が来ても、終わりの時刻は約 120 秒先のまま（縮めない。第 4 版）（`setUp`・`tearDown` で `resetForTests()`） | MR1・MR2 |

### 5.5 UI テスト（U）

| ファイル（新しい） | 道 | テスト |
| --- | --- | --- |
| `SyncTapUITests.swift` | ui-tests（iPhone 17、写真モード）。ログ `sync tap UI:` | ☁（名前が「同期」で始まるボタン）を押すと、3 秒以内に「同期済み」のトーストが出て、設定のシートは出ない。⚙ を押すと設定のシートが出る。写真モードではエンジンが動かないので、本物の同期は見ない（§9 で本人が見る） |

### 5.6 そのまま通す数（基準: 1.4.4 の V、run 46435922519、`docs/R1_4_4.md:443`）

- KitChecks **42,389**（閾値 42,330）、Kit のテスト **369**、単体「Executed **1135** tests, with **2** tests skipped and 0 failures」＋新しい本数、UI tests (iPhone)「Executed **101** tests, with **38** tests skipped」＋新しい本数、iPad 13 の Palette UI の段 **6**（飛ばし 1。1.4.5 は変えない）、凍結 **164** OK、同期の繰り返し **4,000** ＋ 20 × （段に足す新しいクラスの本数。D1 の前に C が数を宣言）、lint L-2 **532** keys・L-6 **4,617**（変わらない）、compat の数の行 **131**、J-4 **77** 枚【事実: `docs/R1_4_4.md:443`・:55-57】。
- 保存のバイトの関門 2（§4.5）。

### 5.7 変異（`r145-q-m1`。取り込まない。0j-21）

- 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。**場所を決めてから、落ちるテストをその場所の道で読み直して書く**（第 3 版。ML4・ML7・MC2 は下の表で形を決めた。第 4 版で MC7・MN6・MP3・ML12 の場所と形も決めた。MG1〜MG3 の的は裏の形の L16・L7・L14・L6 で、数は §5.4 の字に合わせる）。**落ちたテストが表とちょうど同じなら ○**（R1_4_4_CONTRACT §5.7 と同じ）。全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは記録して受け入れる。

| 変異 | 中身 | 落ちるはずのテスト（少なくとも） |
| --- | --- | --- |
| ML1 | `LeaveSender` が門 B（`dirtyCount`・`pendingCloudErase`）を見ない | L3 |
| ML2 | `.localOnly`・`.accountMismatch` を見ない | L4 |
| ML3 | `saveFirst()` を `syncNow()` の後に呼ぶ（門 B はその前のまま） | O3・O5（O1・O2 は `paths.sceneLeft` が先に受け箱を空けて保存し（`ScreenPaths.swift:382-388` → `saveCurrent` → `saveAll`）、門 B で dirty になっているので通る。第 4 版で直した） |
| ML4 | 送り終えても `end` しない（idle の後の `end` の 1 行を消す） | K1・K4（K6 は `cameBack()` が持っている時間を返すので落ちない。第 3 版で外した） |
| ML5 | 期限と送り終わりの両方で `end` | K2 |
| ML6 | もらえなかった（nil）のに `end` | K3 |
| ML7 | `.inactive` では送らない（`sceneLeft(background: false)` は「前面にいた」の印を下ろして何もしない。時間も送りも始めない形に決める） | L2・K5（印を下ろすので、続く `.background` も何もせず `begin` 0） |
| ML8 | 戻りの `.inactive`（`.active` から来ていない）でも送る（0j-27） | L12 |
| ML9 | サーバの待ての間も送る（0j-28） | L17 |
| ML10 | `begin` から戻る前の期限で `end` しない | K7 |
| ML11 | 門 B を `saveFirst()` の前に見る（第 1 版の順） | O5 |
| ML12 | 番（`turn`）の確かめを外す（純粋な番の決めが、どの番でも「返す」と答える形に決める。第 4 版） | K9 |
| ML13 | `waitUntilIdle()` を呼ばず、`syncNow()` の戻りで時間を返す（第 4 版） | L18 |
| MP1 | 裏・`.inactive` でも鳴る | P1 |
| MP2 | 間隔を 5 秒に | P3 |
| MP3 | 門 2 を「`.localOnly`・`.accountMismatch` でない」に緩める（`.error`・`.offline`・`.pending` でも 1 周）。門 2 は定期と追いかけが同じ 1 つの関数で見る形に決める（第 4 版） | P4・P5・A2 |
| MP4 | エンジンの `sleep` で時を刻む | P8 |
| MP5 | 直前の 1 周を見ない | P2 |
| MP6 | 写真モードでも時計を作る | P9 |
| MP7 | 電力の門を見ない | P10 |
| MP8 | （第 3 版で外した。自分の間合いを持たないため。番号は使わない） | — |
| MP9 | 決まった間隔の刻み ＋ 門 3 を余り無しで比べる（第 1 版の形） | P3（下限） |
| MP10 | Mac でも定期の時計を作る（0j-29） | P13 |
| MP11 | 自分の 1 周が `lastSyncAt` を動かさなくても式どおりに眠る（第 4 版の形。D1 の見直し） | P15 |
| MP12 | 次に起きる時刻を今 ＋ 間隔で抑えない（第 4 版の形。D1 の見直し） | P16 |
| MA1 | 追いかけをしない | A1・A3・P13 |
| MA2 | 追いかけに門 3（`lastSyncAt` が間隔より古い）をかける（0j-26） | A1・A3・P13（A3 の +15 秒と P13 の 2 回は、直前の 1 周から 28 秒たっていないので止まる。第 4 版） |
| MH1 | ☁ で始めた同期もならす | H2 |
| MH2 | 送る物があってもならす | H3 |
| MH3 | `.offline`・`.error`・`.localOnly` もならす | H5 |
| MN1 | 最初の知らせで 1 周 | N1 |
| MN2 | `.synced` でも 1 周 | N3 |
| MN3 | 上下をまとめない（2 秒待たない） | N4 |
| MN4 | `.pending`（サーバの待て）でも 1 周 | N5 |
| MN5 | `.accountMismatch`・`.localOnly` でも 1 周 | N7 |
| MN6 | 裏で cancel し、前面で同じ monitor を start し直す（`NetworkWatch` に `stop()` を足してペーサーの `resignedActive()` が呼び、`becameActive()` が `start()` をもう一度呼ぶ形に決める。第 4 版） | N10 |
| MC1 | `tapAction` がいつも `.openSettings` を返す（1.4.4 の形） | C1 |
| MC2 | 予定を読み直さない（`ManualSync.run` が `events()` を呼ばない形に決める） | C2（E2 は `EventRefresh` の純粋な部分を見るので落ちない。第 3 版で外した） |
| MC3 | 保存せずに `syncNow` | C2 |
| MC4 | `.pending` で「同期済み」を出す | C3 |
| MC5 | サーバの待ての間も ☁ で `syncNow`（0j-28） | C1・C8 |
| MC6 | ペーサーの 1 周の間の ☁ を何もしないにする | C1 |
| MC7 | `ManualSync.run` にサーバの待ての門を入れる（0j-47 の外し）。場所（第 4 版、0j-48）: `run` の頭、保存の前に `if ServerWait.notBefore() != nil { return Outcome(status: sync.snapshot.status, reached: false) }`（`syncNow` を呼ばない） | C9 |
| MC8 | `waitingToast()` を状態の字（`status.settingsText`。`.synced` なら「同期済み」）にする | C8 |
| MC9 | `toast(after:)` が `reached` を見ずに `.synced` で「同期済み」を出す（第 4 版） | C3・C10 |
| MW1 | `onSyncTap` を `showSettings = true` に戻す（画面の配線） | W1 |
| MT1 | `enable(false)` を見ない | T1 |
| MT2 | 行の数に上限が無い | T2 |
| MT3 | ページの名前を字に入れる | T3 |
| MT4 | 自分の送りの戻りを `pull n` に数える | T6 |
| MR1 | `map` の `.retryLater` の枝で `ServerWait` に書かない | R1 |
| MR2 | `ServerWait.note` が遅い方を残さず上書きする（第 4 版） | R1 |
| MG1〜MG3（1.2.3 の直しの外しの再演。**この枝だけで `DATA_1_1` の 11 行目を作り直す**、1.5 の `r15-q-m1` と同じ形） | `SyncEngine.swift` の `confirmedForSending` の関門を外す／`checkStillFresh` を外す／`accountChanged` の epoch を外す | 凍結の 1.2.3 のテスト（`docs/R1_2_3.md` §5 の表と同じ）に加えて、**MG1 は L16**（`pushAgain` の待ちの送り `run(.pushOnly)` だけが `confirmedForSending` を通る。W の離れる送りは `.cycle` で、確かめは `needsAccountCheck`（:464-467）なので、L5 は MG1 では落ちない。L16 は裏で書くので、直したコードでは確かめで止まり `count(.save) == 1`、MG1 では `count(.save) == 2`）、**MG2 は L7・L14**（どちらも裏。`checkStillFresh` は裏でしか止めない）、**MG3 は L6**（裏、同じ名前 `"_user-a"`。直したコードは `count(.fetchChanges) == 1` で 2 回目の確かめの後に `.save`、MG3 は `count(.fetchChanges) == 2` で 1 回目の確かめの直後に `.save`。第 3 版で数を直した。0j-43） |

- Kit の変異は無い（TegakiKit を変えない）。表と違うテストが落ちたら理由を書く。

---

## 6. CI

### 6.1 CI の道（0j-20）

- **枝の配線（D0、C）**: `r145` の名前を、`r144` を足したのと同じ所に足す。C は `grep -n 'r144' .github/workflows/*.yml` で全部を挙げる（今 build.yml 29 行・duo.yml 1 行【事実: `grep -c`】）。走り方を決める行には全部 `r145` を足し、説明だけの注には足さない（1.4.4 の D0 の決まり）。字は `== 'r145'`・`== 'r145-quick'`・`== 'r145-q-m1'`・`startsWith(…, 'r145-q-')`・`startsWith(…, 'r145-w-')` で書き、`startsWith(…, 'r145')` は使わない（後の名前に当たるため）。主な所: `branches-ignore` に `r145-duo*`（`build.yml:120-` の並び）、速い道 `QUICK`（:196）、`MUTATIONS`（:204）、ジョブの `if:` の速い道の字（ui-tests・compat-v1.0・l10n-shots・blank-paper・span-shots-app・span-shots-my・fixed-rows-shots）、compat-v1.0 の `if:` は `(startsWith(github.ref_name, 'r145-q-') && github.ref_name != 'r145-q-m1')` の形、言語の写真の段に `r145`、`duo.yml` に `r145-duo*`、`ja-baseline.yml` の `FILE=`。`r13`〜`r144` の名前は残す。足した所を記録する。
- **速い道の単体テストの組**（`build.yml:841` の `grep -E` の 2 つ目の並び `^(…)$`）に、§5.4 の新しいクラスを 1 つずつ名前で足す（D0 で前倒しに名前を書いてよい。無いクラスは見つからないだけ）。凍結の同期のテスト 7 クラスのうち、`SyncEngineSpanTests`・`SpanSessionTests`・`ScreenEraseTests`・`ScreenPathsSpanTests` は、:841 の 1 つ目の並び `(SpanTests|SpanSessionTests|ScreenEraseTests|…)$` に末尾で当たるので、もう速い道で走る【事実: :841 の正規表現。第 1 版の「`Sync` の字は無い」は誤り】。速い道で走らないのは `SyncEngineTests`・`SyncEngineEraseFetchTests`・`SyncEngineZoneAccountTests` の 3 つだけ。**既定: この 3 つを D0 で 2 つ目の並びに名前で足す**（別の `-only-testing` の段は作らない。0j-40）。D0 の速い道の 1 回で、3 クラスが走った行をログで確かめる。
- **同期の繰り返しの段**（「Sync engine tests, repeated (1.2.3)」、`build.yml:982-1001`、`ITERATIONS=20`（:987）、上限 20 分（:984）、速い道では走らない（:983））の `-only-testing` に、本物のエンジンを使う新しいクラス（`LeaveSenderTests`・`ScreenLeaveOrderTests`・`ForegroundPacerTests`・`NetworkWatchTests`・`ManualSyncTests`）と、`SyncTimeLogEngineTests`（T5 だけのクラス）を足す（第 3 版で `ManualSyncTests` と T5 を足した。第 4 版で T5 を自分のクラスにした: 段の終わりの見張りは `-only-testing:TegakiCalendarTests/<クラス> \` で終わる行だけを拾う（`build.yml:1033` の `sed`）ので、メソッドの名指しは見張りに入らない。C2・C4・C7・C8・C9 と T5 も偽物の DB の上の本物のエンジンで 1 周を待つので、L7 の待ち方の揺れを 20 回で見る）。段の終わりの見張り（並べたクラスがログに出なければ落とす）にも入る。1.4.3 の実測 8.85〜9.97 分【事実: safety の地図 §2.1】に足して、上限に 5 分以上の余りを残す（どの新しいテストも偽の時計と立て役で、本物の秒を待たない。C4 も `sleep:` の立て役。D1 の前に C が足す本数と見込みの分を宣言し、余りが 5 分を切る見込みなら、`ManualSyncTests` のうち C2・C4・C7〜C10 を自分のクラス（例 `ManualSyncEngineTests`）に移し、そのクラスの名前で並べる（メソッドの名指しは見張りに入らないため。第 4 版））。
- ui-tests（iPhone 17）に `SyncTapUITests`。ログの grep（:2284）に `sync tap UI:` を足す。
- **写真のジョブは足さない**。`TESTS_1_4_4` の段は作らない（§5.3）。段「Data code frozen」の名前（:515）は替えない（§4.4 の ⑥）。
- 写真を撮る枝に `q-` を付けない（`r145-q-*`・`r145-w-*` は速い道）。

### 6.2 1.5（`r15`）と並べる時の順番

- macOS のジョブは同時に 5 つまで（`build.yml:124-125` の注）。通しの run は 8 ジョブで、1 回 2 時間ほど（1.4.4 の V の attempt 1 は 120 分を超えた、`docs/R1_4_4.md:510-511`）。
- **通しの build.yml の run を `r145` と `r15` で 2 つ同時に走らせない**（Duo・変異・store-shots も重ねない）。macOS のジョブは合わせて 5 つまで。どちらを先にするかは、リードが 1 つの順の表（`docs/R1_4_5.md` の「CI の順」）で持つ。**1.4.5 の TestFlight を渡すまでは、CI の枠は 1.4.5 が先**（D0・D1・V の通しの run、`r145-q-m1`、`r145-duo*`。0j-25）。`r145` の通しの run が走っている間は、`r15` の通しの run・store-shots を起こさない。逆も同じ。速い道（Build and test だけ）は並べてよい（macOS の 5 つの中で待つ）。**1.5 の V は、1.4.5 の確かめた commit を `r15` に入れた後だけ**に走らせる（取り込みの前の 1.5 の V は走らせない。CI の枠を 1.4.5 に回し、どのみち取り込みの後にやり直しになるため。§8.6）。
- build.yml は ref ごとに `cancel-in-progress: true`（:139）。`r145` の通しの run が走っている間に `r145` へ push する記録の commit には、件名に `[skip ci]` を付ける。通しの run を起こす時は、push の頭をコードの commit にする（1.4.4 と同じ）。

### 6.3 J-4 の基準と違ってよい所

- 新しい基準 `tools/l10n/ja-baseline-ref-1.4.5.txt` = b12b648…（ビルド 34。`r15` の `ja-baseline-ref-1.5.txt` と同じ中身【事実: process の地図 §3】）。`ja-baseline.yml` の `FILE=` をこれに。前のファイルは記録として残す。
- **D0**: 違ってよい強い差は `ipad13-portrait-sheet-info.png` の版の字（「1.4.4 (1)」→「1.4.5 (1)」）だけ（1.4.3→1.4.4 の時は y 1607–1632・x 1422–1489 の 517 px【事実: `r15` の `docs/R1_5.md:185`】）。S0' で 1.4.4 の V の控えで測り直して書く。
- **D1〜V**: D0 の 1 枚（`ipad13-portrait-sheet-info.png` の版の字）の外に、違ってよい所は **無い**（基準は b12b648 なので、D0 の後のどの run でも版の字は違う。D1 の関門の「J-4 は D0 と同じ」と V の「宣言の行の外で強い差 0」はこの意味）。☁ の形・字は変えず（§3.4）、写真モードではエンジンもペーサーも動かず（§3.2 の門 6）、設定の同期の節の見た目も変えない（§3.5）。**ほかの強い差が出たら止める**。
- 合否は、同じ UTC の日に撮り、2 つの env.txt の Xcode と実行環境の版が同じ組でだけ決める。決め 7・8・9 の読み方を使う。

### 6.4 関門 3 と写真

- 関門 3（`toolbar: paperArea=` 14 行・span-shots-app の状態の行 71 本・帯 22 行・`header room:` の行・`zoom: reset` 36 行・compat の数の行 131）が、基準の run 46435922519 と同じ。
- **変わる写真は無い**（J-4 77・blank-paper 43・span-shots-my 46 と PDF 1・memo 16 と PDF 1・palette 33・span-shots-app 64 と PDF 1・言語の写真 60・l10n 80・fixed-rows 8 と PDF 1・Duo 16。iPad 13 の Palette UI の段 6（飛ばし 1）も同じ。fixed-rows と Palette UI の数は、`r15` の `docs/R1_5_CONTRACT.md:1092` が同じ基準の run から写した字）。違えば止める。
- **店の写真は撮り直さない**（0j-23）。Connect の新しい版は、公開中の 1.4.4 の今の写真を引き継ぐ。今の 1.4.4 の店の写真は 12/3 03:19 JST に写真の試し（PPO）の結果に替わった【事実: process の地図 §2 の 6.6（`ppo144.log` の最後の 5 行）】ので、`photos145.py` は「1.4.5 の写真 ＝ 公開中の 1.4.4 の今の写真」を比べる。

### 6.5 確認ページの材料（写真の「前と後」の代わり）

- CI は本物の iCloud に触れない（偽物の DB だけ）。だから確認ページは写真の代わりに、(1) 1.4.4 と 1.4.5 の「書いてから相手に届くまで」の段ごとの**見込みの**秒数の表（§0.1 と §3 の数【推定】。CI が示すのは偽の時計での呼び出しの並び（L1・A1・N2）だけで、本物の秒数は §9 と端末の記録で見る、と同じ字で書く）、(2) 「記録」の `--- sync ---` の行の見本（作り手が書いた例。実物は §9 の行 11 で本人の端末に出る）、(3) 新機能の文・SUPPORT・審査メモを出す。
- 確認ページは**非公開の Artifact 1 つ**（1.4.4 の `QZDuZwkLacA7pWwB8jiZbg` と同じ形。0j-32）。下書きは `.page.txt` で作り、作業の中で .html のファイルは書かない（書きかけの HTML は本人の画面に開く）。最初の画面の頭に対象の版とビルド番号、§9 の準備の字（「閲覧専用」と出た時の手当てを含む）を同じ字で。

### 6.6 控え（S0'）

- 1.4.4 の V の成果物は、1.5 の S0' が控え済み（`~/.local/share/tegaki-backup/2026-12-02/r15-base/`。成果物は 18 = V の run 46435922519 の 16 ＋ Duo の run 46492587976 の duo-shots 1（D1c の比べる元）＋ run 46500762923 の fixed-rows-shots 1、どれも `unzip=ok`【事実: 同じ所の `check.txt`、第 3 版で数え直した】）。いちばん早く GitHub から消えるのは **12/7 23:44 JST**（ui-tests）【事実: `r15` の `docs/R1_5.md:181`・:183（process の地図 §2 の 6.7）】。1.4.5 は新しく控えずにこれを使う。D0 の run を読む前に、控えの場所と数を `docs/R1_4_5.md` に書き、関門 3・4 をこの控えで測る。

---

## 7. 文字・訳・App Store

### 7.1 アプリの文（変えない。新しいキー 0。0j-14）

- 新しいキーを足さない。☁ の後のトーストは今の字を使う: 成功は `sync.status.synced`（「同期済み」）、失敗は `status.settingsText`（`Sync/SyncStatus.swift:83-`。「オフライン」「同期に失敗しました」など）。読み上げの hint も足さない。
- だから lint の数（L-2 532・L-6 4,617）・`Localizable.xcstrings`・`tools/l10n/` は変わらず、1.5 の文（`r15` が足した 18 キー）とぶつからない。1.5 の契約の数（`r15` の `docs/R1_5_CONTRACT.md:818` の基準）も直さなくてよい。
- 時間の記録の行（§3.6）は見せる字ではなく ASCII の印（`InkTrace` の行と同じ扱い）。lint の L の決まりに当たらないことを C が D1 で確かめて記録する【未確認】。

### 7.2 新機能の文（16 ロケール。0j-18）

**案**（D2 で訳と逆翻訳。確認ページで全部の行を見せる）:

> ・手書きの同期を速くしました。書いてすぐホーム画面に戻っても、iOS が許す間、送り続けます。開いている間も、ほかの端末で書いた手書きをときどき取りに行き（低電力モード・低データモードの時を除く）、回線が戻るとすぐに同期します。
> ・画面の上の ☁ を押すと、すぐに同期します（これまでは設定が開きました。設定は ⚙ から開きます）。☁ と、設定 › 同期 の「今すぐ同期」では、カレンダーの予定も読み直します。
> ・iPad と iPhone の両方をこの版にしてください。古い版の端末では、書いてすぐ閉じると、その端末で次にアプリを開くまで送られないことがあります（書いたものは消えません）。

- 3 つ目の点は K-8 の文。1 文目は 1.4.4 の 3 つ目の点の 1 文目と 1 バイトも同じ（1.4.4 も前の版の字をそうした、`docs/store/README.md:64`）。問い 1 で B を選ばれたら、2 つ目の点を「設定 › 同期 の「今すぐ同期」で、カレンダーの予定も読み直します。」にする。
- ja は `docs/store/ja/whatsnew.txt`、ほかは `docs/store/source-ja/whatsnew.txt` から 11 の訳（de-DE・en-US・es-ES・es-MX・fr-FR・it・ko・pt-BR・pt-PT・zh-Hans・zh-Hant）、en-GB・en-AU・en-CA は en-US の、fr-CA は fr-FR の写し（`docs/store/locales.json` の `copyOf`）。ja 以外は最後の行が AI の訳の断り（1.4.4 と同じ字）。4,000 字まで。アプリの語（「同期」「設定」「今すぐ同期」「予定」）はその言語のアプリの訳と同じ字（X が `docs/i18n/GLOSSARY.md` から写す。英語は Settings・Sync・Sync Now）。☁・⚙ の言い方（英語は “the cloud button”・“the gear button”）は X が各言語で決め、SUPPORT 英と合わせる。
- 逆翻訳は R が元を見ずに（`docs/i18n/back/store-1_4_5.md`・`store-1_4_5-en.md`）、判定は `docs/i18n/REVIEW.md` の **§24**（`r15` が §22・§23 を使った【事実: `r15` の `docs/i18n/REVIEW.md:4040`・:4357】ので、番号を重ねない。0j-23）。語を足すなら GLOSSARY は §10（`r15` が §9）。字の選びは `docs/store/PROPOSALS_1_4_5.md`、`docs/store/README.md` の新機能の文の表に 1.4.5 の行。
- **宣伝文**: 12/2 に公開中の 1.4.4 の 16 ロケールの宣伝文を `r15-w-storetext` afc66fc の字に替えてある（scratchpad の `promo-apply-1202/verify.out`）が、main の `docs/store/*/promo.txt` は古い字のまま【事実: process の地図 §6】。1.4.4 の形の道具は「公開中の宣伝文 ＝ 承認の commit の `promo.txt`」でなければ止まるので、**afc66fc の `promo.txt` 16 ロケール分を r145 にバイトまで同じに持ってくる**（0j-23。同じ替えなので `r15` へ入れてもぶつからない【推定】）。版を作った後に 16 ロケールとも読み戻し、空なら入れ直す。

### 7.3 審査メモ（`docs/store/review-note.txt`。英語が主で日本語の要約、4,000 バイトまで。0j-18）

- 今は 3,766 バイト【事実: `wc -c`】。「What is new in 1.4.4」の段（:3-6、827 バイト【事実: `sed -n 3,6p | wc -c`】）を「What is new in 1.4.5」に、日本語の要約（`--- 日本語の要約 ---`、:27 の次）の 1.4.4 の文を 1.4.5 の物に入れ替える。**ほかの段は 1 バイトも替えない**（「記録」の段（:14）は `r15` も替えたので触れない）。
- 書くこと（英語。第 2 版で 2 を短くし、審査する人向けの「To check」を 1.4.4 の形（`docs/R1_4_4_CONTRACT.md:532`）で足した。第 3 版で 2 に Mac を足し（L5・門 8）、4 を iCloud のサインインの有無で分けた（0j-45））:
  1. Handwriting is now sent as soon as the app leaves the screen (Home, another app or the app switcher). While it finishes, the app asks iOS for a short background time with UIApplication.beginBackgroundTask and ends it when the upload is done or the time runs out. No new background modes are added.
  2. While open, it checks iCloud for changes every 30 s on Wi-Fi (60 s on cellular), except in Low Power Mode, in Low Data Mode and on a Mac, and syncs a few seconds after it becomes active and when the network comes back.
  3. Tapping the cloud icon at the top now syncs at once (it used to open Settings; Settings is the gear next to it). The cloud icon and Settings > Sync > Sync Now also ask iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).
  4. To check (signed in to iCloud): tap the cloud icon at the top; a "Synced" or "Syncing…" message appears and Settings does not open. Without iCloud the cloud icon opens Settings as before, which shows why.
  5. Unchanged: data (App Privacy stays "Data Not Collected"; the sync times shown in TestFlight builds stay on the device), handwriting storage, purchases and the age rating.
- **4 を分けたわけ**（0j-45）: 審査メモの 1 行目は「No sign-in, no account creation and no demo account are needed.」（`docs/store/review-note.txt:1`）で、審査の端末は iCloud にサインインしていないことがある。そのとき ☁ は `.localOnly` で今までどおり設定を開く（§3.4、0j-11）ので、分けない字だと「書いたとおりに動かない」と読まれて戻されうる。サインインしている時のトーストは、届けば「Synced」（`sync.status.synced` の英語）、サーバの待てや送りの残りでは「Syncing…」（`sync.status.syncing` の英語）【事実: `Localizable.xcstrings` の en】。
- 日本語の要約の 1.4.5 の文（`データ・購入・年齢区分は同じ。…サインイン不要。` の前の 1 文を替える。後ろは 1 バイトも替えない）: 「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く・☁ で今すぐ同期）。」
- **バイト数**【計算: 第 3 版で上の字を今の `review-note.txt` に当てて `len(…encode('utf-8'))` で数えた。`tools/l10n/lint.py` の L-9 は末尾の改行 1 つを除いた UTF-8 のバイトで 4,000 まで（`REVIEW_NOTE_BYTES` :880、`store_text` :926、審査メモの判定 :1076-1080）。L-9 が審査メモに見るのはバイトだけ（Apple の印・price の字の決まりは名前・サブタイトル・キーワード・説明などの欄だけ）】: 新しい「What is new in 1.4.5」の段は 1,170 バイト（今の :3-6 は 827）、要約は 406 → 265 バイトで、**L-9 の数え方で 3,967 バイト**（`wc -c` で 3,968）、上限まで 33 バイト。第 2 版の要約（約 318 バイトの文）のままだと 4,143 バイトで超えるので、要約の文を上の短い字にした。**S0 で同じ字を当てて数え直し、宣言に書く**。4,000 を超えるなら日本語の要約の 1.4.5 の文をさらに短くする（英語の 1〜5 は削らない）。入れ替えた後のバイト数と `python3 -I tools/l10n/lint.py --only L-9` の結果を `docs/R1_4_5.md` に書く。英語の新しい文は元を見ずに逆翻訳する。問い 1 で B なら 3 と 4 を「Settings > Sync > Sync Now also asks iOS to refresh the calendars …」の 1 項目にする（To check は 1.4.4 の形のまま無くしてよい）。

### 7.4 SUPPORT（日本語・英語。W。公開の日に Web へ。承認は確認ページの 1 回。0j-19）

- **`docs/SUPPORT.md:72`**（「手書きが別の端末と同期しない」の 4。今の字「…ページを開き直すと取り込まれます。」は、同じページを 30 秒以内に取り直さないので効かないことがある、`SyncEngine.swift:205-209`）を、1.4.5 の後も 1.4.4 のままの人にも本当の字に替える（案。W が決める）:
  > 4. 両方の端末がインターネットにつながっていますか？ 同期には数秒〜数分かかることがあります。1.4.5 からは、アプリを開いている間も 30 秒〜1 分ごとに取りに行きます（低電力モード・低データモードのときと Mac では、30 秒〜1 分ごとには取りに行きません。☁ を押すと同期します）。すぐに取り込みたいときは、受け取る側の端末で画面の上の ☁ を押してください（設定 › 同期 の「今すぐ同期」でも同じです）。1.4.4 までの版では、設定 › 同期 の「今すぐ同期」を押すか、ほかのアプリに切り替えてから戻ってください。
  
  同じ項の 4 の後に 1 つ足す（5 以降は番号を 1 つずらす）:
  > 5. 書いた側の端末が 1.4.4 までの版のときは、書き終えてから数秒おいてアプリを閉じてください。すぐに閉じると、その端末で次にアプリを開くまで送られないことがあります（書いたものは消えません）。1.4.5 からは、書いてすぐホーム画面に戻っても、iOS・iPadOS が許す間、送り続けます。アプリの切り替え画面で上へ払って終わらせたときは、次に開いたときに送ることがあります。終わらせた端末には、次に開くまで iCloud からの知らせも届きません。

  問い 1 で B を選ばれたら、4 の「画面の上の ☁ を押してください（設定 › 同期 の「今すぐ同期」でも同じです）」を「設定 › 同期 の「今すぐ同期」を押してください」に、括弧の「☁ を押すと同期します」を「「今すぐ同期」を押すと同期します」にする。英語も同じにする。括弧の「30 秒〜1 分ごとには取りに行きません」は第 3 版の字（第 2 版の「自動では取りに行きません」は、Mac でも前面への戻り・+5／+15 秒・回線の戻りでは自動で取りに行くので言い過ぎだった）。
- **英語 `docs/SUPPORT.en.md:77`** と同じ所に同じ中身（語はアプリの訳と同じ: Settings・Sync・Sync Now・Saved）。新しい英文は元を見ずに逆翻訳する。
- **予定**（`SUPPORT.md:279` の「同期の間隔」の行の中、英 `SUPPORT.en.md` の同じ行）に 1 文: 「1.4.5 から、☁ や 設定 › 同期 の「今すぐ同期」を押すと、iOS・iPadOS に予定の取得を頼んでから読み直します（取りに行くかどうかは iOS・iPadOS が決めるので、すぐには届かないことがあります）。」
- 「**iPad と iPhone で版が違うと？**」（:224-232）は、今ある行の中に 1 文（K-8）。**段の最後に行を足さない**（`r15` が :233 の後に足しているため）。
- 既知の制限の表（:274-284）に行を足すなら、今ある行の中を替える（`r15` が :281 の後に足しているため）。
- 最終更新の日（`SUPPORT.md:7`・`SUPPORT.en.md` の同じ行）は公開の日に（リードの段）。
- REVIEWS.md の「決めたこと 3」（1.5 の D2 で :72 を直す）は、**1.4.5 へ移す**（0j-19）。`r15` の D2 からこの仕事を外すことを、`r15` の記録に書く（リード）。
- Web: 手元の枝 `r145-legal` を **Web main 71afa39（1.4.4 の公開）から切る**【事実: `docs/R1_4_4.md:570`】。公開の日に `release145.py web` で早送り（1.4.4 の形）。`r15-legal` は 1.4.5 の公開の後の Web main の上に載せ直す（1.5 の段、リード）。

### 7.5 文書（リード）

- `docs/DESIGN.md:741`（オフラインの行「回線が戻ったら送る（15 秒から 5 分まで倍々で再試行）」）と同期の節に、1.4.5 の形（画面を離れる時の送りと裏の時間、開いている間の取得、回線の戻り、☁）を書く。1.2.3 の「裏で使える時間」の受け入れ（`docs/R1_2_3.md:53-56`）をこの版で取り消したことも書く。
- `README.md`: 新しいファイル（§2）を足す。**`README.md:77`**（「設定画面｜ヘッダーの ⚙ か ☁。…」【事実】）は、問い 1 が A なら「ヘッダーの ⚙（☁ は今すぐ同期）」に直す。B なら今のまま。アプリの文と SUPPORT には ☁ で設定が開くと書いた所は無い【事実: 見直しの grep】。
- `docs/M7_PLAN.md` §4: S0 でリードが、1.4.4 の行の後に 1.4.5 の行を足し、この契約を指す。1.5 の行の時期を「1.4.5 の公開の後」に。`r15` の「同期の版」の行（`r15` の `docs/M7_PLAN.md:531`）は、下の REVIEWS.md の cherry-pick で `r145` にも入るので、S0 で `r145` の中で 1.4.5 の行に置き換える（0j-38）。
- `docs/REVIEWS.md`: `r15` の 451be8c を `r145` に cherry-pick してから（同じ中身の足し同士なので、後でぶつからない【推定】。**文書の見直しの注（2026-12-03 21:19）**: 外れた。決めたこと 1・3 を置き換えたので、REVIEWS.md は `r15` と add/add でぶつかる。解き方は §8.6 の表）、「決めたこと」の 1 と 3 を、この契約の決め（0j-25・0j-19）に書き替える。替えは小さく（その 2 行の中だけ）。451be8c は `docs/M7_PLAN.md`（3 行）・`docs/PLAN_PHOTO_TEXT.md`（2 行）・`docs/REVIEWS.md`（34 行）を替えている【事実: `git show --stat 451be8c`】ので、cherry-pick で M7_PLAN の「同期の版」の行も `r145` に入る。**S0 で cherry-pick の後、`r145` の中でその行を 1.4.5 の行に置き換え、1.5 の行の時期も「1.4.5 の公開の後」に直す**（上の M7_PLAN の箇条と同じ commit。0j-38）。だから `r15` へ入れる時の M7_PLAN のぶつかりは、`r145` の字（1.4.5 の行）を取れば解ける（§8.6）。

---

## 8. 段取り・役・出し方

### 8.1 段と目安の日（2026-12-03 時点。`docs/R1_4_5.md` に実績を書いて直す）

CI の時間の見込み: build.yml は 1 回 100〜120 分。**通しの run を 2 つ同時に走らせない**（`r15` とも。§6.2）。

| 段 | 目安 | 中身 | 関門 |
| --- | --- | --- | --- |
| S0 | 12/3 | この契約。`docs/R1_4_5.md` の骨組みと前もっての宣言（基準の数を 1.4.4 の V の run 46435922519 から写す、J-4 の違ってよい所、新しいクラスの名前、変異の表の案）。`docs/M7_PLAN.md` §4 に 1.4.5 の行。`docs/REVIEWS.md` の cherry-pick と、入ってくる M7_PLAN の行の置き換え（§7.5、0j-38）。EU の製造物責任指令の読み直し（§1.5、0j-42）。審査メモの見込みのバイト数（§7.3）。本人に §0 と問い 1 を平たく伝える。本人の 12/3 の言葉の時刻を記録から埋める | リードが契約を読む。記録がある |
| S0' | D0 の run を読む前 | §6.6 の控えを読む（新しく控えない）。いちばん早く消える日（12/7 23:44 JST）を記録 | 控えの場所と数を記録 |
| D0 | 12/3 | CI だけの commit（`r145`）: 枝の配線、J-4 の基準のファイル、`MARKETING_VERSION "1.4.5"`、新しいクラスの名前（速い道の組・同期の繰り返しの段）。`Sources`・`TegakiKit`・`Tests` は b12b648 と同じ | 下の D0 の関門 1〜8 |
| D1 | 12/3〜12/5 | Y: `LeaveSender`・`ForegroundPacer`・`NetworkWatch`・`SyncTimeLog`・`ServerWait`、`CloudKitDatabase` の口（`map` の `ServerWait`・`ChangeBatch`・await の後の記録）、`AppDelegate` の 2 行、そのテストと `CloudKitDatabaseMapTests` の R1。S: `ManualSync`・`EventRefresh`、`CalendarRootScreen` と `SettingsScreen` の行、そのテストと `SyncWiringTests`。U: `SyncTapUITests`。C: 速い道の組・同期の繰り返しの段・ui-tests の grep | **作る役の commit の後に 2 つの目（型とテスト／契約と守り）で見直し、must を 0 にしてから `r145` へ取り込む**。typecheck（DEBUG あり・なし）。役の枝（`r145-w-y`・`r145-w-s`・`r145-w-u`）の速い道が緑。**役の枝の速い道は、まとめの枝（`r145-w-all`）の速い道の全部緑で代えてよい**（1.4.4 の実績、`docs/R1_4_4.md:378`・:513。CI の枠を通しの run と `r15` に回すため。0j-34）。まとめの枝の速い道には、凍結の同期のテスト 7 クラス（§6.1 の名前の足しで全部が速い道に入る）と新しいクラスが全部入る。**リードの 1 行ずつの見直しで `CloudKitDatabase.swift` の差分が足しだけで、戻り値と throw が 1.4.4 と同じ**（§3.6）。通しの run で: 新しいテストが緑、凍結 164 OK、KitChecks 42,389、同期の繰り返し（宣言の数）、compat 131、関門 2・3、J-4 は D0 と同じ |
| D1c | 12/5 | 変異（`r145-q-m1`、§5.7）と Duo（`duo.yml` を `r145-duo1`） | 落ちたテストが表とちょうど同じ。`DuoLayoutUITests` と `shot_checks` が緑、16 枚が `r144-duo1` の写真と強い差 0（決め 8 を除く） |
| D2 | 12/4〜12/6 | 文（§7）: 新機能の文の ja と訳・逆翻訳・判定（REVIEW §24）と `docs/store/locales.json` の ja の `whatsnewSource`、審査メモ（バイト数と L-9）、SUPPORT の日英と `r145-legal`、PROPOSALS、宣伝文の取り込み（afc66fc の `promo.txt`。持ち主は A、§2）、文書 | 確認ページの材料がそろう。REVIEW の × が 0。`lint.py` の L-9 が緑 |
| T0 | 12/4〜12/6 | 道具の**写し**: `asc144` → `asc145`、`confirm144` → `confirm145`、`web144` → `web145`（GitHub の Web の repo から新しく）、`d4watch144` → `d4watch145`。**元は 1.4.4 の記録の控えとして 1 字も変えない**。guard を 1.4.5 の字（`VS, PREV = '1.4.5', '1.4.4'`、`MIN_BUILD = 35`、断るビルドに 34（id `1fe30f95-c25e-47f2-a1aa-7cd100b83aaf`）・33・32・31、書き込まない相手に 1.4.4 の版・情報・提出）と承認した commit に結ぶ。`photos145.py` は公開中の 1.4.4 の今の写真と比べる（§6.4）。`confirm145` は記録に V の節があれば試験の V の節を足さない（§1.5）。控えは `~/.local/share/tegaki-backup/<日付>/asc145`・`confirm145` | 偽の Connect の試験とオフラインの試しが失敗 0。**`asc145` が 1.4.4 の版・提出・各ロケールに書き込まないこと**を偽の試験に入れる。試験の数を記録 |
| V | 12/6（D2 の後。問い 1 の答えを入れた後。0j-33） | 通しの run 1 回。この run の commit を **「確かめた commit」** と呼び、run の番号とともに記録し、タグ `r145-v-<sha>` を付ける。同じコードの Duo の run も（V の run が終わってから）。**V が ○ になったら、そのタグを `r15` へ `--no-ff` で入れる**（0j-25、§8.6 の取り込み 1。本人の言葉は要らない） | 全部のジョブが緑（揺れの読み方どおり）、関門 2・3、J-4（宣言の行の外で強い差 0）、写真の数、Duo の run も緑。この後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を変えたら V をやり直す |
| D3 | 12/6〜12/7 | TestFlight 1.4.5（**ビルド 35 以上**。タグ `r145-v-<確かめた commit>` から testflight.yml。確かめた commit とコードの差が空。アーカイブの確かめ `iphoneos27.2`・`17.0`・`1, 2`、Connect で VALID）。**1.5 のビルドは、1.4.5 の確かめ表が終わるまで TestFlight に上げない。上げる 1.5 のビルドは、1.4.5 の確かめた commit を入れた `r15` の V の後だけ**（0j-25）。確認ページは非公開の Artifact 1 つ（§6.5）。下書きは本人・事実・文の 3 つの目で見直してから渡す。`confirm145` の偽の試験を V の後・渡す前に通す。確かめ表（§9）を番号付きで渡す | 本人の「この内容で入れてよい」。問い 1 の答えが入っている |
| D4 | 本人の言葉の後（12/7〜12/8。12/18 まで） | 本人の確かめ表が全部 ○ にそろい（Duo の行 16 は「—」、行 4・10 の「△」の扱いは §9 の注）、EU の読み直しで要るとした事が済み（§1.5、0j-42）、「1.4.5を審査に提出して良い」をもらい、確かめた commit とのコードの差が空なら、Connect に版 1.4.5 を作って提出（手動公開）。**Connect に 1.5 の版が無いことを確かめてから**（`ver145.py ready` の「ほかに開いた版が無い」）。**`submit145.py check` が READY**（ビルド VALID、16 ロケールの新機能の文、宣伝文、審査メモ、写真の引き継ぎ、年齢区分 4+・新しい問い 0、Web）。新しい問いが出たら止めて本人に聞く。見張り `d4watch145`（15 分ごと、GET だけ） | そろって、check が READY |
| D5 | 審査の後（12/8〜12/9） | 「1.4.5を公開して良い」「まとめて良い」の後に公開 → 公開の日に SUPPORT を Web へ → `r145` を main へ `--no-ff` → main の CI を見て run の番号と結果を記録 → 日本の App Store の表示を記録 → 本人の手元の main を `pull --ff-only` → **main をもう一度 `r15` へ `--no-ff`**（§8.6 の取り込み 2。違うのは公開の記録だけ）→ 1.5 の道具 `asc15`・`confirm15`・`web15` を前の版 1.4.5 に結び直して偽の試験を通し直す（1.5 の T0 のやり直し。0j-37: 1.5 の道具は「前の版 = 公開中の版」を guard に持つので、1.4.5 の公開の後でないと結べない） | 記録がある。`r15` で §8.6 の確かめ |
| 前ぶれ | 12/10 | D3 が渡せていなければ本人に知らせ、§8.5 の 2 行目を決める（既定と理由は 0j-41） | — |
| 決まり | 12/18 | 年末の前の最後の提出日の目安（1.5 も）。過ぎたら年末年始（12/19〜1/4）は出さず、1/5 から | — |

**D0 の関門**（全部そろって D1 へ。R1_4_4_CONTRACT §8.1 の関門 1〜8 を、基準のビルド b12b648 と基準の run 46435922519 に読み替えた）:
1. 全部のジョブが緑で、数が基準の run と同じ: KitChecks 42,389（閾値 42,330）、Kit のテスト 369、単体 1,135（飛ばし 2・失敗 0）、同期の繰り返し 4,000、UI tests (iPhone) 101（飛ばし 38・失敗 0）、iPad 13 の Palette UI の段 6（飛ばし 1）、compat-v1.0 の数の行 131 行、lint L-2 532・L-6 4,617、写真の数（1.4.4 の V と同じ。§6.4 の一覧で、fixed-rows-shots 8 枚と PDF 1 を含む）。凍結の段が全部緑（OK は 164）。
2. 保存のバイト（§4.5 の 3 つ）が作り直さずに同じ。
3. 関門 3（§6.4）が基準の run と同じ。
4. J-4: 強い差は `ipad13-portrait-sheet-info.png` の版の字だけ。
5. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が b12b648 と同じ（`git diff b12b648 -- Sources TegakiKit/Sources Tests` が空）。
6. env.txt が Xcode 27.2（27B52）・XcodeGen 2.46.0・iOS 27.2（24B8117）。実行環境の版を書く。
7. 速い道（`r145-quick`・`r145-q-*`・`r145-w-*`）で速い道の組だけが走る（1 回）。
8. duo.yml が `r145-duo*` で起きる（D1c の前に 1 回。合否は D1c で読む）。

**実行機の揺れの読み方**（1.4.4 の字に、1.4.4 で字から外れた 2 つを先に書いた。0j-35）: 落ちた段は `gh run rerun --failed` で回し直す。落ちたテストが attempt ごとに違い、どれも別の attempt か前の run で通っているなら揺れ。**同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す**。ただし次の 3 つが全部そろう時だけは、2 回続けて落ちても揺れと読んでよい（1.4.4 の `testOldVersionMargins`、`docs/R1_4_4.md:453`）: (i) 1.4.5 が触れていないファイルのテスト（UI の写真のテストなど）、(ii) 同じコードの前の run（基準の run 46435922519 か main の run）で通っている、(iii) 3 回目の回し直しで通る。読んだ理由を記録に書く。**同期のテスト（凍結の 7 クラスと新しいクラス）には、この例外を使わない**。打ち切り（renewjob timed out など）は数えない。回し直しを使い切ったら新しい通しの run を起こす。**V の写真の欠け**は、`.github` を替えずに、同じ run のジョブの回し直しで埋めてよい（1.4.4、`docs/R1_4_4.md:449-455`・:476-505）。新しいクラスが揺れたら、揺れと決める前に、まず待ち方（その部品の `Task` か `settle()` を待ってから `waitUntilIdle` を呼んでいるか、0j-31）と、時計の立て役の並べ方（`TestSleeper` の注意、§5）を読み直す。

- 作業の木はスクラッチパッドにあり、毎日 0:00 の掃除で古いファイルが消えうる（worktree の `.git` も消えたことがある）。こまめに commit し、リードが `r145` を GitHub に上げて控えを残す。消えたら `git worktree repair` で戻す。
- Claude の週の使える量: 90% で一言、95% で止める（本人の決まり）。進み具合を記録に残す。

### 8.2 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| D0（CI の配線・基準・版） | 0.05 | 1.4.4 の D0 の実績 |
| (a) 画面を離れる時の送りと裏の時間・そのテスト | 0.15 | 新しいファイル 1 つ ＋ 画面 2 行。テストが大半 |
| (b)(c) 定期・追いかけ・回線・ならし・そのテスト | 0.15〜0.2 | 新しいファイル 2 つ。立て役 3 つ |
| (d)(e) ☁・今すぐ同期・予定・UI テスト | 0.1 | 画面と設定の数行、新しいファイル 2 つ |
| (f) 時間の記録 | 0.05 | 新しいファイル 1 つ、口 3 か所 |
| 変異・Duo | 0.05 | 1.4.4 の実績 |
| 文（新機能の文 16 ロケール・審査メモ・SUPPORT）・確認ページ・道具 | 0.15 | 1.4.4 の実績（アプリの文と写真が無い） |
| **合計** | **0.75〜0.8** | `r15` の `docs/M7_PLAN.md:531` の見込み「約 0.7（約 1 週）」と同じ桁（第 2 版でテストと `ServerWait` の分を足した）。日程は CI（`r15` と分け合う）と本人の確かめが律速 |

- **1.5 が 12/18 までに入るかの見積もり**（0j-25 の順で）【推定】: 1.4.5 の V が ○（12/6）→ `r15` への取り込み 1 と解き（半日、12/6〜12/7）→ 1.4.5 の TestFlight を渡した後に 1.5 の V（通しの run 約 2 時間。12/8〜12/9）→ TestFlight 1.5 と確認ページ（12/10 ごろ）→ 本人の確かめ表（1〜2 日）→ 直しの TestFlight 1 回（12/11〜12/13）→ 1.4.5 の公開の後に 1.5 を提出（12/14〜12/16）→ 審査（1 日ほど）。**12/18 に入る見込みは五分**で、直しが 2 回になると越える。越えたら 1.5 は 1/5 から（1.5 の契約の決まり）。1.4.5 は 12/8〜12/9 の公開の見込みで、12/18 に十分入る。

### 8.3 役

| 役 | 仕事 | 持ち物 |
| --- | --- | --- |
| C | CI・版・J-4 の基準・道の配線・速い道の組・同期の繰り返しの段 | §2 の C の行 |
| Y | `LeaveSender`・`ForegroundPacer`・`NetworkWatch`・`SyncTimeLog`・`ServerWait`・`CloudKitDatabase` の口・`AppDelegate` の 2 行と、その単体テスト（`CloudKitDatabaseMapTests` の R1 を含む）。**`SyncEngine.swift`・`InkPageRecord.swift` は変えない** | §2 の Y の行 |
| S | `ManualSync`・`EventRefresh`・`CalendarRootScreen` と `SettingsScreen` の行と、その単体テスト（`SyncWiringTests` を含む）。字を読むテストの一覧（§2） | §2 の S の行 |
| U | `SyncTapUITests` | §2 の U の行 |
| A・X・R・W | 新機能の文・審査メモ・宣伝文の取り込み／訳／元を見ない逆翻訳／SUPPORT | `docs/store/`・`docs/i18n/`・`docs/SUPPORT*.md` |
| リード | 順番（`r15` との CI の順の表を含む）・確かめ・`docs/R1_4_5.md`・確認ページ・Connect・本人への知らせ・1 行ずつの見直し・`r15` への取り込み | — |

- 作る役の枝は `r145-w-<名前>`（速い道）。作る役は push しない。リードがまとめの枝へ取り込んでから上げる。**枝の順番**（0j-34）: Y が先（S の `ManualSync` は Y の `ForegroundPacer.roundRunning`・`header(for:)`・`SyncTimeLog`・`ServerWait` を使うので、S は Y の commit の上に切る）。U は S の上。まとめの枝で速い道が全部緑になってから `r145` へ。

### 8.4 出し方（本人の言葉が要る所。一覧は §0.4）

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | リード | §0 と問い 1 を本人へ | 問い 1 の答え（無ければ既定 A） |
| 2 | 各役・リード | D0・D1・D1c・D2・T0 を経て V（確かめた commit、タグ `r145-v-<sha>`）。CI が全部緑。V の後にタグを `r15` へ入れる（§8.6 の取り込み 1） | 不要 |
| 3 | リード | 確認ページ（§8.1 の D3） | 「**この内容で入れてよい**」 |
| 4 | リード | testflight.yml を確かめた commit から走らせ、TestFlight 1.4.5 を内部のテストに配る。確かめ表（§9）を番号付きで渡す（3 と同時でよい） | 不要 |
| 5 | 本人 | 確かめ表 | 「全部○」か × の所 |
| 6 | 本人 → リード | 提出のお願い | 「**1.4.5を審査に提出して良い**」 |
| 7 | リード | `git diff <確かめた commit> -- Sources TegakiKit Tests tools .github project.yml` が空を確かめ、Connect に 1.5 の版が無いことを確かめ、版 1.4.5 を作り、16 ロケールの新機能の文・宣伝文・審査メモ・ビルドを入れて読み戻す。手動公開で提出 | — |
| 8 | 本人 → リード | 審査に通ったら公開。同じお願いで、main へまとめてよいか | 「**1.4.5を公開して良い**」と「**まとめて良い**」 |
| 9 | リード | 公開の日に Web の SUPPORT 2 ページ、日本の App Store の表示が 1.4.5 になったことを記録。`r145` を main へ `--no-ff`、main の CI を見て run の番号と結果を書く。本人の手元の main を `pull --ff-only`。main をもう一度 `r15` へ（§8.6 の取り込み 2） | — |

- **本人の言葉の受け方**: 本人の言葉は、そのまま・時刻つきで `docs/R1_4_5.md` の「本人の言葉と選び」に写す。時刻は書く前に `date` で読む（推測で書かない）。全角の数字や空白の違いは同じ言葉と読み、道具の `--owner` には決まった形を渡す。言葉はチャットの本人の発言からだけ取る。確かめ表の答えに無い行があれば、その行だけ聞き直す（提出は進め、公開はその行の ○ の後）。
- 公開は、本人の確かめ（5）と本人の言葉（8）の後だけ。言葉は前もってもらってもよい。**本人が自分の端末で確かめていない版は出さない**。
- × が出たら、直してビルドし直し、確かめ表の触れた行と行 1 をやり直してもらう（提出の後なら審査から取り下げる）。

### 8.5 うまくいかなかったとき・本人が既定と違う形を選んだとき

| 起きたこと | すること |
| --- | --- |
| 凍結のテストが落ちた・凍結のコードに触れないと直せない | テストは直さずコードを直す。直せなければ止めて、契約を直す。本人に知らせる |
| 1.4.5 が 12/10 までに TestFlight を渡せない | 本人に知らせ、リードが (a) 1.5 を待たせる（1.4.5 を先に出す形のまま）か、(b) 1.4.5 を止めて同期の部品を 1.5 に入れる（1.5 の V・確かめ表・文のやり直し）かを決める。既定は (a) で、12/14 を過ぎても渡せなければ (b) と比べる（理由は 0j-41） |
| 作り方 E を始める条件（**条件は 0j-3 の 1 か所だけ**。ここでは指すだけ） | 作り方 E（§4.4。`DATA_1_1` の 11 行目を作り直す）を、リードが決めて契約に追記する。V と確かめ表の**全部の行**をやり直す |
| 裏の送りが iOS の時間の中で終わらない（行 3・5 の ×、記録の `leave expired`） | E は裏の時間を短くしない（E-1 も pull を先にする、0j-30）。記録の `leave sent … (pull … push …)`・`leave budget=` で、確かめ・pull・送りのどれが長いかを読み、契約を直す（0j-3） |
| 定期の取得で電池・通信が目立つ（本人の言葉）か、記録の `state` の大きさが重い | 次の順で 1 つずつ: (1) 変化の無い取得が続き、この端末で書いていない時間が 10 分続いたら間隔を 120 秒に延ばす（`Timing.idleAfter = 600`。相手の変化・自分の保存・前面への戻りで 30 秒に戻す。変化の印は `CloudKitDatabase` の pull の口から読む。既定で入れないのは、準備で 10 分以上置いた後の行 2 の 40 秒と食い違うため）。(2) 間隔を延ばす（60 秒・携帯 120 秒）。(3) 定期の取得を止めて追いかけと回線の戻りだけにする。どれも `Timing` の値の替えで、V と行 2・6・7・9 をやり直す（行 7 の追いかけの後と、行 9 の iPad の 1 分も、間隔に頼るため） |
| CloudKit に絞られた（`requestRateLimited` が記録に出る） | 門 2・門 7（`ServerWait`）で止まり、離れる送りと ☁ も待つことを記録で確かめる。続くなら間隔を延ばす。待ての間に**離れる送り**が 1 周を始めていたら、0j-3 の E-1 の条件。ほかの新しいきっかけ（定期・追いかけ・☁・回線）が始めていたら、その部品の門（`ServerWait` の読み方）を直す（E-1 は `LeaveSender` しか替えない） |
| 問い 1 で B（☁ は設定を開く） | `onSyncTap` を今のまま（`showSettings = true`）にし、`ManualSync.tapAction` は「今すぐ同期」の中だけで使う。新機能の文の 2 つ目の点と SUPPORT の字を替え、行 8 を「—」に。V をやり直す |
| 1.4.5 が審査で戻された | 直して出し直す（1.5 は待つ）。コードが替わったら V・確かめ表の触れた行をやり直す |
| 1.5 が先に仕上がった | 1.5 は 1.4.5 の公開を待つ（1 つずつの決まりと番号の決まり、§1.2）。待ちが年末を越えるなら、2 行目の (b) と比べる |
| 1.4.5 が審査を通って公開待ち（PENDING_DEVELOPER_RELEASE） | この間は Connect に 1.5 の版を作れない【推定: 1 つずつの決まり】。だから「1.4.5を公開して良い」の言葉は、提出のお願いと一緒に前もってお願いする（§0.4） |
| 1.4.5 の V をやり直した（× の直し・審査で戻された） | 新しい確かめた commit をもう一度 `r15` へ入れ、1.5 の V もやり直す（1.4.5 の今のコードの無い 1.5 は TestFlight に上げない。0j-25） |
| `r15` へ入れた後、1.5 の V が落ちた | 1.5 の契約の決まりで直す（1.4.5 の部品のテストが落ちたら、まず 1.4.5 の部品の側を疑い、1.4.6 の候補として記録） |
| 公開の後に重い不具合が見つかった | App Store では前の版に戻せない。直した版をできるだけ早く出す（版の番号は **1.4.6**。1.5 の前に出すかは、その時の 1.5 の段で決める）。流れは同じ |

**やり直してもらう確かめ表の行**: いつも行 1（版）。(a) を直したとき: 行 3・4・5・11。(b)(c) を直したとき: 行 2・6・7・9・12・13（行 12 は書いている最中の定期の取得、§3.2・§10）。(d)(e) を直したとき: 行 8・10・13（行 13 の合格は ☁ を押した時の「同期済み」で見る。第 4 版）。**作り方 E に触れたときは、全部の行**（§4.4・0j-3 と同じ字）。

### 8.6 1.4.5 を `r15` へ入れる（2 回）と、main へまとめる

- **2 回入れる**（0j-25。リードの決定 L1）:
  1. **取り込み 1（1.4.5 の V の後、1.5 の V の前）**: タグ `r145-v-<確かめた commit>` を `r15` へ `--no-ff`。main ではないので本人の言葉は要らない。1.5 の V は、この取り込みの後の `r15` の木でだけ走らせる（取り込みの前の 1.5 の V は走らせない）。**1.4.5 のコードの無い 1.5 のビルドは TestFlight に上げない**。1.4.5 の V をやり直したら、新しいタグでもう一度入れ、1.5 の V もやり直す。ぶつかりはこの取り込みで解く（下の表）。
  2. **取り込み 2（1.4.5 の公開の後）**: `r145` を main へ `--no-ff`（本人の「まとめて良い」の後）→ main の CI → main をもう一度 `r15` へ `--no-ff`。違うのは公開の記録（`docs/R1_4_5.md`・SUPPORT の最終更新の日など）だけのはず。**`git diff r145-v-<確かめた commit> main -- Sources TegakiKit Tests tools .github project.yml` が空**なら、1.5 の V はやり直さない（1.5 の契約の「V の後に `Sources`・… を変えたら V をやり直す」に当たらない）。空でなければ、1.5 の V をやり直す。
- 1.4.5 は `Sources` を替えるので、1.4.4 の時のように docs だけの取り込みではない【推定】。1.5 の V で、1.4.5 の新しいテストと同期の繰り返しの段も `r15` の木で走る。
- **ぶつかる見込みのファイル**（取り込み 1 で解く。process の地図 §9、`r15` の hunk の一覧で確かめた所を含む）:

| ファイル | ぶつかり | 解き方 |
| --- | --- | --- |
| `project.yml:23` | 必ず | "1.5" を取る |
| `.github/workflows/build.yml`（`QUICK`・`MUTATIONS` の長い 1 行、ジョブの `if:` 7 つ、言語の写真の 3 行、`branches-ignore`、注、速い道の組の正規表現 :841、ui-tests のログの grep :2284） | 15 か所以上 | 両方の名前を残す。速い道の組の正規表現（:841）は、`r15` の足したクラスと 1.4.5 の足したクラス（新しいクラスと凍結の同期のテスト 3 つ）の両方を残す。解いた後に各行に `r145` と `r15` の両方があることを `grep -c` で確かめる。同期の繰り返しの段（:982-1001）は `r15` が触れていない【事実: `r15` の hunk に無い】ので自動。**ui-tests のログの grep（:2284）は両方の頭の字を残す**（`r15` の 1.5 の UI テストの頭と、1.4.5 の `sync tap UI:`。`r15` の `git diff -U0 5583b0e HEAD` に `-2284` の hunk がある【事実】。第 4 版）。`r15` は第 4 版の時点で 3bb4a9d から e1bfc07 へ進み、build.yml に 34 行（EventDragUITests の段、:2284 の grep のすぐ後）を足している【事実: `git diff 3bb4a9d HEAD`】ので、取り込み 1 の時に、その時の `r15` の hunk を挙げ直してから解く |
| `duo.yml`・`ja-baseline.yml` | 必ず | `duo.yml` は両方残す。`ja-baseline.yml` の `FILE=` は `r15` の字を取る（1.5 の J-4 の基準を 1.4.5 の確かめた commit に替えるかは 1.5 の決め） |
| `Views/CalendarRootScreen.swift` | 見込み無し【推定】: 1.4.5 の行（:1094-1095・:1189・:1582 の後・:1743-1744 の後・:1766 の前・:3161 の後・:257 の後の持ち方の宣言・:563 の替え。:257 と :498-566 に `r15` の hunk は無い（e1bfc07 の hunk は :342 の次が :816）【事実】）は `r15` の塊（:342・:1142・:1177・:1243・:1742・:1822・:2792・:3263 ほか）から離れている（:1582 の後の 1 行は、`r15` の :1573 の後の 2 行から 9 行、:1612 の後の 2 行から 30 行離れている【事実: `r15` の `git diff -U0 5583b0e HEAD` の hunk】）。:1742 の後の `r15` の 4 行と 1.4.5 の 1 行の間には、変えない G3 の注の 2 行がある | ぶつかったら両方残す（`eventDrag.appWentToBackground()` の後に G3 の注、その後に `leaveSender.sceneLeft`） |
| `docs/store/*/whatsnew.txt`（13）・`review-note.txt`・`docs/store/README.md`・`locales.json` | 必ず | `r15`（1.5 の文）を取る。README の表は両方の行（1.5 が上）。**文書の見直しの注（2026-12-03 21:19）**: README の `ja/` の行（`docs/store/README.md:12`）は、`r15` の字だけを取ると 1.4.5 の文の説明と問い 1 の A の注が落ちるので、両方の字をまとめる |
| `docs/store/*/promo.txt` | 無し（afc66fc と同じ字） | — |
| `docs/i18n/REVIEW.md`・`GLOSSARY.md` | 末尾の足し同士 | 両方残す（1.4.5 は §24・§10） |
| `docs/SUPPORT.md`・`SUPPORT.en.md` | :7（最終更新）は必ず。:72-73 と :279 は `r15` の足し（:66 の後・:233 の後・:281 の後）と離れている | :7 は新しい日付。ほかは両方残す |
| `docs/M7_PLAN.md`・`docs/REVIEWS.md` | 「同期の版」の行と 1.5 の行、決めたこと 1・3（451be8c を cherry-pick した後に `r145` で置き換えた行） | `r145` の字（1.4.5 の行・0j-25 の字）を取る。リードが解いて記録（0j-38）。**文書の見直しの注（2026-12-03 21:19）**: M7_PLAN は 1 か所（1.4.5 の行・「同期の版」の行・1.5 の行の塊）でぶつかり、`r145` の字（`--ours`）だけを取ると、`r15` の 1.5 の行（`R1_5_CONTRACT.md` を指す字と、規模「約 2.4（契約 §8.2 では 2.8〜3.2）」）が落ちる【事実: e1bfc07 との試しのマージ】。だから M7_PLAN は、1.4.5 の行は `r145` の字、「同期の版」の行は消す、1.5 の行は `r15` の字にして時期の欄だけ `r145` の字（「1.4.5 の公開の後…」）。REVIEWS は add/add の 1 か所（決めたこと 1〜3）で、`r145` の字を取る（決めたこと 2 は両方同じ）。`docs/R1_4_5.md` の「`r15` へ入れる時の注」 |
| `tools/compat10/DATA_1_1.sha256` | 既定（作り方 W）では 1.4.5 は触れない。E にしたら 11 行目だけで、`r15` の 1 行目と離れている | まとめた後に `shasum -a 256 -c` で 20 OK |

- **入れた後の確かめ**（取り込み 1 と 2 のたび）: `git diff <1.4.5 の確かめた commit> <まとめの commit> -- Sources/TegakiCalendar/Sync` が空（1.5 は同期に触れない、`r15` の `docs/R1_5_CONTRACT.md:230`）。凍結の段が全部 OK（`r15` の 171 ＝ 164 ＋ `TESTS_1_4_4` 7）。1.4.5 の新しいテストが `r15` の木で緑（1.5 の V で見る）。解いた行の一覧を `r15` の `docs/R1_5.md` に書く。
- **`r15` の `docs/R1_5_CONTRACT.md` にリードが足す追記**（取り込み 1 の時に、`r15` の記録で。1.5 の契約の新しい版として）:
  1. **§0.3 の日付**（本人向け）: 1.5 の最後の自動の確かめ（V）は 1.4.5 の中身を入れた後の 12/8〜12/9 ごろ、TestFlight 1.5 と確認ページは **12/10 ごろから**、直しの TestFlight は 12/11〜12/13、提出は 1.4.5 の公開の後かつ 1.5 の確かめ表の後（12/14〜12/16 の見込み）。`:79-81` の 12/6〜12/7・12/7〜12/8・12/8〜12/10 の行を付け替える（:82 の 12/10 は落とし所 2 で、追記 2 で扱う）。
  2. **落とし所の日**: 1 回目（今 12/6 09:00、`:78`・:1078・0i-60）は「1.5 の V の前」の約束のまま日付を 12/8 09:00 ごろへ、2 回目（今 12/10 09:00、`:82`・:1085）は TestFlight 1.5 の確かめ表の後の 12/13 09:00 ごろへ。どちらも本人向けの字と §8.1・§8.5・0i-39・0i-60 を同じ字に。
  3. **前ぶれ**: 12/12（`:85`・:1088・:1287）を 12/14 へ。
  4. **1.5 の確かめ表に「1.4.5 のくり返し」の行**（1.4.4 の行 30、`:1245` と同じ形）: 「iPad で書いて、すぐホーム画面に戻る → iPhone に出る（1.4.5 の行 3）」「iPhone で ☁ を押す → 「同期済み」と出て、設定は開かない（1.4.5 の行 8。問い 1 で B なら「—」）」。
  5. 1.5 の提出は 1.4.5 の公開の後（`:69` の「1.4.4 の公開の後」の読み替え）。1.5 のビルド番号は 36 以上の見込み。**1.4.5 のコードの無い 1.5 のビルドは TestFlight に上げない**。
  6. SUPPORT.md:72 の直しを 1.5 の D2 から外したこと（0j-19）。1.5 の文の数（lint）は変わらないこと。
  7. CI の順: 通しの build.yml の run を `r145` と `r15` で 2 つ同時に走らせない、macOS は 5 つまで、1.4.5 の TestFlight を渡すまでは 1.4.5 が先（§6.2）。
  8. `TESTS_1_4_5` は 1.5 では作らず、1.5 の次の版の D0 で作る（0j-22）。
  9. 1.5 の道具 `asc15`・`confirm15`・`web15` は、1.4.5 の公開の後に前の版を 1.4.5 に結び直す（0j-37）。
  10. **1.5 の V の数の宣言**（第 3 版で足した）: 取り込み 1 の後は、`r15` の木に 1.4.5 の新しい単体テスト・UI テスト（`SyncTapUITests`）・同期の繰り返しの本数（20 × 段に足したテスト）と、速い道の組に足した凍結の同期のテスト 3 クラスが入る。1.5 の関門の字（`r15` の `docs/R1_5_CONTRACT.md:818`・:1092 の単体 1,135・同期の繰り返し 4,000・UI tests 101 を基準にした数）に 1.4.5 の分を足し、取り込み 1 の後、1.5 の V の前に数を宣言し直す（`r15` の `docs/R1_5.md` に、1.4.5 の V の run で数えた本数を写す）。

---

## 9. 本人の確かめ表（TestFlight 1.4.5）

**対象の版: 1.4.5（TestFlight のビルド 35 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。**上から順に**試して、○ か × を付けてください（前の行の終わりの形が、次の行の始まりになるように並べました）。× のときは、画面の写真か、何秒かかったかを送ってください。「長くて」の欄の秒は大まかで構いません（数えるか、時計を見てください）。**「長くて」の秒を過ぎたら、同じ行をもう 1 回だけ試してください。2 回とも過ぎたら ×（かかった秒を書いてください）。1 回目だけ過ぎたら ○ に秒を添えてください**（iCloud の応答が 1 回遅いだけで作り直しにならないように）。**ただし行 4 と行 10 は除きます。この 2 行は 1 回だけ試し、出なければ「△」です**（表の下の注）。

**準備**:
- **iPad Pro 13 と iPhone** に TestFlight で 1.4.5 を入れてください（iPad Air 11・iPad mini も 1.4.5 にして構いません）。2 台とも同じ Apple アカウントで iCloud にサインインし、Wi-Fi につないでください。
- 2 台とも、低電力モードはオフ（行 13 だけオンにします）。
- **2 台とも、確かめの間は 設定 › 画面表示と明るさ › 自動ロック を「なし」にしてください（終わったら元に戻してください）**。画面が自動で消えるとアプリが裏に回り、開いている間に見に行くのも、回線の戻りの見張りも止まります。そのあと画面を戻した時の同期（1.4.4 からある道）で線が出てしまい、新しい仕組みを確かめられないためです。表の中で「触らない」と書いた端末は、画面を付けたまま置いておいてください。
- TestFlight で「閲覧専用」と出たら、TestFlight の中で購読し直してください（無料）。この表は 2 台で書く行が多いので、書ける状態で試してください。
- 2 台とも、画面の上の ☁ が雲だけの印（「保存済み」）になっていることを見てください。iPad Pro 13 は、☁ の横に「保存済み」の字が出ます。
- 試しに使う月（表では「準備の月」）: **予定の少ない先の月（例: 2027 年 6 月）**。2 台とも、その月の **月のページ** を開いておきます。iPad で書く行は Apple Pencil、iPhone で書く行は指で書きます。
- **「全て消す」と Apple アカウントの切り替えはお願いしません。** iPhone Duo の行は「—」にしてください。
- （この準備の字は、確認ページの最初の画面にも同じ字で書きます。）
- 試しに書いた線は、終わった後に消しても残しても構いません（同期されます）。行 10 で作る予定は、行 10 の中で消していただきます。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | 全部 | 設定 › 情報 で「バージョン」を見る | 1.4.5（Claude が知らせた番号） | — |
| 2 | iPad で書く・iPhone で見る | iPhone は準備の月を開いたまま触らない。iPad で、準備の月のどこかの日に短い線を 1 本書き、そのまま 10 秒待つ（iPad も開いたまま） | iPhone に線が出る | 書いてから 40 秒 |
| 3 | 同じ | iPad で別の日に 1 本書き、**ペンを離してすぐ（1 秒以内）ホーム画面に戻る**。iPhone は開いたまま触らない | iPhone に出る（1.4.4 では、iPad をもう一度開くまで出ないことがありました） | 40 秒 |
| 4 | 同じ | iPad でてがきカレンダーを開き、準備の月に 1 本書いて、**すぐ**アプリの切り替え画面を出し、てがきカレンダーを上へ払って終わらせる。iPhone は開いたまま触らない。**最後に iPad でてがきカレンダーを開き、準備の月を開いておく**（次の行の始まりの形） | iPhone に出る。**1 分で出なかったら**、iPad でてがきカレンダーを開いて、iPhone に出るかを見てください。そのときは「△」と書いてください（終わらせる方が早かった。線は消えていない） | 1 分 |
| 5 | iPhone で書く・iPad で見る | iPad Pro 13 は準備の月を開いたまま触らない。iPhone で、指で 1 本書いて、すぐホーム画面に戻る | iPad に出る | 40 秒 |
| 6 | iPad | そのまま何もせずに 2 分、画面の上の ☁ の横の字を見る（iPhone はそのまま。触らなくて構いません） | 「保存済み」のまま。30 秒ごとに見に行っても、字が「同期中」にちらちら変わらない | 2 分 |
| 7 | iPhone で見る | iPhone で、ほかのアプリ（例: 設定）に切り替える。iPad で 1 本書く。**すぐ**（書いてから 2 秒以内に）iPhone をてがきカレンダーに戻す | iPhone に出る（戻った後、5 秒後と 15 秒後にもう一度見に行くため） | 戻ってから 20 秒 |
| 8 | iPhone で見る | iPad で 1 本書き、5 秒待つ。iPhone で画面の上の ☁ を押す。続けて、☁ の隣の ⚙ を押し、設定を閉じる | ☁ を押すと線が出て、「同期済み」と出る。設定は開かない。⚙ を押すと設定が開く | 押してから 5 秒 |
| 9 | iPhone | コントロールセンターで機内モードをオンにしてコントロールセンターを閉じ、**すぐ** iPhone で 1 本書く（数秒で ☁ が斜線の印「オフライン」になります）。そのままアプリを開いたまま **4 分**待つ。コントロールセンターで機内モードをオフにし、アプリはそのまま。iPad は準備の月を開いたまま触らない | iPhone の ☁ が「保存済み」の印に戻る。iPad に iPhone の線が出る | 機内モードを切ってから iPhone は 20 秒、iPad は 1 分（1.4.4 では数分かかることがありました） |
| 10 | iPhone | パソコンかほかの端末の Google カレンダー（お使いでなければ iCloud のカレンダー）で、準備の月の 1 日に予定を 1 つ足し、1 分待つ。iPhone のてがきカレンダーで、設定 › 同期 の「今すぐ同期」を押し、回る印が止まってから **10 秒** 待つ。設定を閉じて、その日を見る。**見終わったら、足した予定を消す**（iPad はこの行では使いません。開いたままで構いません） | 足した予定が出る。出なければ 1 分後にもう一度「今すぐ同期」。2 回で出なければ「△」と書き、iPhone の「カレンダー」アプリで画面を引き下げると出るかを書いてください（iOS が取りに行かなかった） | 2 分 |
| 11 | iPad と iPhone | 設定 › 情報 で「バージョン」を長押しし、「記録」を開く。下の方の `--- sync ---` から後の行を見る。〔コピー〕して送ってくださると助かります（任意） | `--- sync ---` の下に、`pull` で始まる行がある（秒数が合うかは、〔コピー〕を受け取った Claude が読みます。`leave` の行は無くても構いません: 記録は端末の中のメモリだけなので、行 4 で終わらせた iPad では、それより前の行は消えています） | — |
| 12 | iPad と iPhone | 2 台で、準備の月の同じ日のマスに、同時に 30 秒ほど書き続ける（iPad は Pencil、iPhone は指）。書き終えたら 1 分待つ | 両方に、両方の線が全部出る。書いている間に、線が消えたり跳んだりしない（線がもたつく・遅れて出ることも無い） | 1 分 |
| 13 | iPhone で見る | iPhone で低電力モードをオンにする（設定 › バッテリー、またはコントロールセンター）。**低電力モードの間は、自動ロックを「なし」にしていても、iPhone は 30 秒ほどで画面を消します**。てがきカレンダーを開いたまま、iPad で 1 本書いて 1 分待つ。待つ間は、画面が暗くなる前に（20 秒ごとくらいに）、iPhone の画面の上の年月の字（「2027年6月」のような字）に指で軽く触れてください。年月の字は、右利きの設定では上の行の左の端、左利きの設定では右の端にあります（反対の端の「‹ 今日 ›」には触れないでください。ページが替わります）。年月の字は触れても何も起きず、線も書かれません。それでも画面が消えたら、ロックを解除してそのまま続けて構いません。その後 iPhone で ☁ を押す。iPad はそのまま。**終わったら低電力モードをオフに** | ☁ を押した後に iPad の線があり、「同期済み」と出る（1 分の間に出ていてもよい: iCloud の知らせ）。**画面が消えて、ロックを解除した時に先に線が出た場合も ○** で、「解除で出た」と書き添えてください（それは 1.4.4 からある「アプリに戻った時の同期」です。この行の合格は、☁ を押した時に「同期済み」と出ることで見ます） | 押してから 5 秒 |
| 14 | どれか 1 台 | アプリを完全に閉じて開き直し（下の端から上へゆっくり指を動かして止め、てがきカレンダーの絵を上へ払う）、準備の月を開く（もう 1 台はこの行では使いません） | 今日書いた線が全部ある。「別の iCloud アカウントです」「停止中」は出ない | — |
| 15 | iPad Pro 13 | 1.4.4 のくり返し。月のページで、準備の月のまだ何も書いていない日のマスに、**Pencil で**下の線を越えて字を書き、1 秒待つ（iPhone はこの行では使いません） | 行は伸びない（1.4.4 と同じ） | — |
| 16 | iPhone Duo | — | 「—」（Duo はお持ちでないので、自動の確かめだけで見ます） | — |

- 行 4 と行 10 の「△」は、iOS が決めることの結果なので、×（直す）とは数えません。行 4・10 は 1 回だけ試してください。△ が出たら、記録（行 11 の `leave` と `events` の行）と合わせて Claude が読み、確認ページの「知っておいてほしいこと」と同じ説明で足りるかを本人にお伝えします（作り方を替えるかの条件は §11 の 0j-3 にまとめてあります）。
- 試し終わったら、**2 台とも自動ロックを元の時間に戻してください**（準備で「なし」にした分）。ほかの設定は、お好きな形のまま使って構いません。

---

## 10. 危険と減らし方

| 危険 | 減らし方 |
| --- | --- |
| 裏で送る時間を iOS がくれない・短い（`beginBackgroundTask` は保証されない） | 時間をもらえなくても、印は残り次の前面で送る（今と同じ、データは失わない）。期限で同期的に返す（K2）。記録（`leave expired` / `leave no-time` / `leave budget=` / `leave sent … (pull … push …)`）と確かめ表の行 3・4・5 で見る。終わらない時の扱いは §8.5（E は裏の時間を短くしない、0j-3） |
| 裏の送りが、切り替えたアカウントの iCloud へ行く | 新しい道は `syncNow()` だけ。裏では毎回確かめから（`needsAccountCheck`、:532-541）、10 秒より古い確かめで止まる（:567-575）、`.accountMismatch`・`.localOnly` では呼ばない（L4・L5・L6・L7・L14・L16、MG1〜MG3。確かめに頼るテストは裏の形で書く、0j-43）。確かめ表ではアカウントの切り替えをお願いしない（1.2.3・1.2.4 と同じ） |
| **残る穴（0j-29。1.4.4 からある穴で、1.4.5 は回数を増やす）**: Split View・Slide Over・Mac では、アカウントを切り替えても `.background` を通らないことがあり、`.CKAccountChanged` が遅れる間は、前面で確かめ済みの 1 周は確かめない（:464-467）。印の出る道（ゾーン消失 :485-497・トークン切れ :735-745・記録の消失 :919-933）は G4 が守るが、印の出ない道（同じ日付のページ・一度も送っていないページ）は確かめ無しの pull と push が通る（`docs/R1_2_4.md:10`）。1.4.5 は定期（30・60 秒）・追いかけ（+5・+15 秒）・回線の戻りで、その間の前面の取得を 1.4.4 より増やす。また `beginBackgroundTask` で、期限の時に送信中の要求が増える（`docs/R1_2_3.md:313`「送信中の 1 件は新しいアカウントに届きうる」）。 | 凍結のファイルは既定で替えない（0j-29）。**Mac（`isiOSAppOnMac`）では定期の取得をしない**（追いかけと離れる送りは動く。P13・MP10）。今の振る舞いを P12 で固定する（知らせ無しの切り替えで、定期の 1 周は確かめない）。§0.6 で本人に「切り替える時はてがきカレンダーを閉じてからにすると確か」と念のために書く（SUPPORT には足さない）。閉じる強い直し（N 回に 1 回確かめる `pollNow`）は作り方 E-3 に条件つきで置く（0j-3）。全消去の時に積まれている 1 周の確かめ（§1.4 の (4)）は次の同期の版の候補（0j-24） |
| 期限のハンドラで `endBackgroundTask` を呼び損ねて iOS に終わらされる | 持っている id を 1 つにし、ハンドラは同期的に end だけ。`begin` から戻る前の期限も扱う（K1〜K9、ML4〜ML6・ML10・ML12・ML13） |
| 保存より先に送って、最後の線が抜ける | 画面の `scenePhaseChanged` の 1 か所で、`paths.sceneLeft` の後に呼ぶ。`Task.yield` の後にもう一度 `saveCurrent()`、その後で送る物を見る（門 B。O1〜O3・O5、ML3・ML11）。通知（`didEnterBackgroundNotification`）では送らない |
| 定期の取得が電池・通信を使う・CloudKit に絞られる | 前面だけ、`.synced` だけ、Wi-Fi 30 秒・携帯 60 秒、低電力・低データ・熱で止める、失敗の間は門 2 で止まる（P1〜P10）。記録の `state` の大きさを本人の端末で測る（§3.2）。絞られたら `.pending` と `ServerWait` で門が閉じる（P5・P14、MP3） |
| 新しいきっかけ（離れる送り・☁・追いかけ・定期・回線）がサーバの待てを破る（`syncNow()` は再試行の時計を消す、:252-253） | どれも `ServerWait` の間は 1 周を始めない。☁ は「同期中…」のトーストだけ（状態の字は使わない。0j-28。L17・P5・P14・A4・N12・C8・R1、ML9・MC5・MC8・MR1・MR2）。設定の「今すぐ同期」は 1.4.4 のまま門をかけない（0j-47、C9）。離れる送りの拾い漏らしが記録で分かったら作り方 E-1（`.pending` の再試行を見る `sendNow`、0j-3）。ほかのきっかけの拾い漏らしはその部品の門を直す |
| 戻る途中の `.inactive` で離れる送りが走り、直後の epoch で止められて無駄になる | `.active` から離れる 1 回目だけ動く（0j-27。L12・ML8） |
| ほかの端末の「全て消す」の後に、消したページが iCloud に戻る | 離れる送りは pull が先（0j-30）。書いたばかりの線もその消去に従って消える（H1 と同じ決まり。L13）。pull を飛ばす送りは作り方 E でも採らない |
| **残る穴（1.4.4 からある。第 3 版で書いた）**: 前面で書き続けた時の待ちの送りと、離れる前にもう積まれていた待ちの送り（`run(.pushOnly)`、pull 無し）は、ほかの端末が消したページを古い system fields → `recordNotFound` → G4 の確かめ（同じアカウント）→ 作り直し（:919-933）で iCloud に戻しうる（§1.4 の (6)） | 凍結の `save()`・`scheduleDebouncedPush` は替えない（0j-3）。1.4.5 は定期の取得で、ほかの端末の消去を受け取るまでの間が 30 秒以内（携帯 60 秒）に縮み、離れる送りはこの形にしない（L13）ので、1.4.4 より起きにくい【推定】。§0.2 で本人に「まれに戻ることがある」と書く。直すなら凍結の中の直しとして次の同期の版の候補（0j-24） |
| 新しい部品の `Task` を待たずにテストが進み、20 回の繰り返しで揺れる | 新しい部品は `Task` を返すか `settle()` を持ち、テストはそれを待ってから `waitUntilIdle`（0j-31、§5）。揺れの読み方でもまず待ち方を疑う（§8.1） |
| `NWPathMonitor` を cancel した後に start し直せず、回線の見張りが黙って止まる | プロセスの間 1 つだけ start し、cancel しない（0j-10。N10・MN6） |
| 30 秒ごとの 1 周で ☁ が「同期中」にちらつく | ペーサーの 1 周の `.syncing` だけをならす（0j-12、H1〜H5）。ならしている間の ☁ は同期する（C1）。確かめ表の行 6 |
| 取得の嵐（プッシュ・前面・追いかけ・定期・回線・☁ が重なる） | まだ始まっていない 1 周は 1 つにまとまる（`enqueueCycle`、:1168-1176【事実】）。定期は直前の 1 周を見て飛ばす（P2）。回線は 2 秒待ってまとめる（N4）。☁ は走っている間は何もしない（C7） |
| 確かめの間に画面が自動で消えて裏に回り、新しい定期の取得・回線の見張りを確かめないまま、解除した時の 1.4.4 の道で ○ になる。または iPad が 1 分で出ずに偽の × になる | 準備で 2 台とも自動ロックを「なし」にし、終わったら戻す（0j-44）。「触らない」端末は画面を付けたまま。行 13 は低電力モードで iOS が自動ロックを 30 秒に固定する【推定】ので、年月の字に軽く触れてもらい、解除で先に出た時は書き添えてもらう。合格は ☁ を押した時の「同期済み」で見る |
| 書いている最中に相手の線が入る | 保存の前はエンジンが `.synced` のままなので、書いている最中にも定期の取得は回りうる（§3.2）。守りは今のサイレントプッシュと同じ道（Pencil が触れている間は当てない、`applyRemote` の merge が保存前の線を残す）。O4 と確かめ表の行 12 |
| 凍結のテストの `TestSleeper` の数えを、新しい時計が崩す | 新しい部品はエンジンの `sleep` を使わない（P8、MP4）。立て役を渡す |
| `r15` と CI が重なって両方が遅れる・走っている run を止める | 通しの run を同時にしない、順の表をリードが持つ、記録の commit に `[skip ci]`（§6.2） |
| 1.4.5 と 1.5 の TestFlight が同じ時期に届き、本人が迷う | 1.5 のビルドは 1.4.5 の確かめ表が終わるまで上げない（0j-25） |
| 1.4.5 のコードの無い 1.5 のビルドが本人の端末に入り（自動アップデートを含む）、同期の直しが消える | 本人に渡す 1.5 のビルドは、1.4.5 の確かめた commit を `r15` に入れた後の V からだけ作る（0j-25、§8.6 の取り込み 1） |
| 1.5 が 1.4.5 より先に審査に出て、1.4.5 が出せなくなる | Connect に 1.5 の版を 1.4.5 の公開まで作らない（`ver` の道具の「ほかに開いた版が無い」）。1.5 の契約に追記（§8.6） |
| `r15` へ入れる時のぶつかりで、1.4.5 の行が落ちる | §8.6 の表。入れた後に `Sync/` の diff が空・新しいテストが緑・`grep -c` を確かめる |
| 宣伝文の道具の決まりで提出の直前に止まる | afc66fc の `promo.txt` を r145 に持ってくる（T0 の偽の試験で確かめる） |
| Google の予定が「今すぐ同期」で届かない | iOS が決める（`refreshSourcesIfNecessary`）。文で約束しない（§7.2・§7.4）。確かめ表の行 10 の △ |
| 時間の記録が外へ出る・App Store の版で動く | TestFlight と審査の版だけ、メモリだけ、id や日付を書かない（T1〜T3）。〔コピー〕は本人の手だけ |
| 年末: 12/19〜1/4 は審査が遅れることがある【未確認】 | 12/18 の目安と 12/10 の前ぶれ。1.5 が 12/18 に入る見込みは五分（§8.2） |
| 作業の木が夜中の掃除で消える | こまめに commit、リードが GitHub に上げる、`worktree repair` |

---

## 11. 決めどころ（既定と理由。番号は 0j-n）

| # | 決めどころ | 既定 | 理由（参照） |
| --- | --- | --- | --- |
| 0j-1 | 版・枝・番号 | **1.4.5**（`project.yml:23`）、ビルド **35 以上**（次の testflight.yml の run）、枝 `r145` を main 5583b0e から、TestFlight はタグ `r145-v-<確かめた commit>` から。結果は `docs/R1_4_5.md` | リードの決定（12/3）。コードは b12b648 と同じ（§1.1）。1.5 の契約の「35 以上」とも合う |
| 0j-2 | 1.5 との順と、`r15` へ入れる時期 | **第 2 版で 0j-25 に替えた**（1.4.5 を先に提出・公開。Connect の 1.5 の版は 1.4.5 の公開の後に作る。1.5 のビルドは 1.4.5 の確かめ表が終わるまで TestFlight に上げない。`r15` へは 2 回入れる。REVIEWS.md の決めたこと 1 を替える） | 第 1 版の「公開の後に入れる」だけだと、12/7〜12/9 に 1.4.5 のコードを含まない 1.5 のビルドを配れてしまう（見直しの HIGH）。0j-25 |
| 0j-3 | 凍結のデータのコード | **1 行も変えない（作り方 W）**。**作り方 E を始める条件はここだけに書く**（§4.4・§8.5・§9・§10 はここを指す）: **E-1**（pull が先で、`.pending` の再試行が待っている時は始めない `sendNow()`。使うのは `LeaveSender` だけ）は、記録か本人の確かめで、サーバの待ての間に**離れる送り**が 1 周を始めたことが分かった時（`ServerWait` の拾い漏らし）。ほかの新しいきっかけ（定期・追いかけ・☁・回線）の拾い漏らしは E-1 では直らないので、その部品の門を直す。E-1 の guard は回線の backoff（`.offline`）では止めず、W と同じく離れる送りをする（第 3 版。`retryTask == nil` だけを見る第 2 版の形は、回線の backoff の待ちの間も `retryTask` が nil にならず（:1127-1130）、行 9 の場面で W より悪くなった）。**E-2**（`networkRestored()`）は、回線が戻った後の失敗で 300 秒待ちが行 9 の × か記録で目立った時。**E-3**（N 回に 1 回確かめる `pollNow`）は、知らせの遅れた切り替え（Split View・Slide Over・Mac）で別のアカウントの手書きが混ざった・送られた報告か記録が 1 件でもあった時、またはリードが公開の前に穴を閉じると決めた時。**裏の送りが iOS の時間の中で終わらない**（行 3・5 の ×、`leave expired` が続く）時は E で直さない（E-1 も pull を先にするので速くならない）。記録の `leave sent … (pull … push …)`・`leave budget=` で長い所を読み、契約を直す。E を入れたら確かめ表は全部の行をやり直す。段の名前（`build.yml:515`）は替えない | (a)〜(f) はエンジンの今の入り口で作れる（5 つの地図）。凍結のテストの通る道が 1.4.4 と同じ。`r15` へのまとめが軽い。pull を飛ばす第 1 版の E-1 は H4 の形に戻るので採らない（0j-30）。条件が節ごとに違った（見直し）ので 1 か所にした |
| 0j-4 | 送りの道 | `LeaveSender` が `syncNow()`（pull が先、0j-30）と `waitUntilIdle()` を呼ぶ。呼ぶのは画面の `scenePhaseChanged` の `.background, .inactive` の枝の最後（`paths.sceneLeft` の後、G3 の注の後）だけ。順は 門 A（`.active` から・状態・サーバの待て）→ 時間をもらう → `yield` → `saveFirst` → 門 B（`dirtyCount > 0 \|\| pendingCloudErase`）→ `syncNow`。始めた `Task` を返す（0j-31） | 保存 → 裏の印 → 送り、の順を 1 か所で決める。関門をそのまま通る。`r15` の 4 行と G3 の注を挟んで離れる。書き戻しが次の手番だった線と、残っている全消去も、時間の中で拾える（見直し） |
| 0j-5 | `.inactive` でも送るか | **送る**（`.active` から来た時だけ（0j-27）、送る物があり、状態が送れて、サーバの待ての間でない時だけ） | アプリの切り替え画面で終わらせる場面に間に合う。1.2.3 の既定 1（`docs/R1_2_3.md:299`）どおり `.inactive` では裏の印を付けず、今も待ちの送りが走る。守りの形は 1.4.4 と同じで、Split View・Slide Over・Mac の残る穴も同じ（0j-29）。増えるのは送る物がある時の 1 周だけ |
| 0j-6 | iOS の時間 | `beginBackgroundTask(withName: "tegaki.sync.leave")` を 1 つだけ。送り終える（idle）・期限・前面への戻りのどれかで 1 回だけ返す。期限のハンドラは同期的に end だけ | 1.2.3 の受け入れた弱点（`docs/R1_2_3.md:53-56`）の手当て。二重の end と呼び損ねを防ぐ |
| 0j-7 | 定期の取得の間隔と刻み | Wi-Fi など **30 秒**、携帯回線 **60 秒**。**自分の間合い（失敗の後は倍）は持たない**（第 3 版で外した。`.synced` 以外は門 2 がもともと閉じ、`.synced` に戻れば元の間隔なので、倍の間隔は要求の数に一度も出ない。失敗の間はエンジンの再試行と門 2・門 7 が止める。P11・MP8 は番号だけ残して外した）。低電力モード・低データモード・熱 `.serious` 以上では止める。**次に起きる時刻は max(今 ＋ 1 秒, `lastSyncAt` ＋ 間隔)**、門 3 は 2 秒の余りつき（D1 の見直しの注、2026-12-03 12:40: 今 ＋ 間隔を超えない。自分の 1 周が `lastSyncAt` を動かさなかった時は間隔。`.temporarilyUnavailable` の確かめは `.synced` のままで門 2 を閉じず、式どおりだと毎秒の確かめになったため。§3.2、P15・P16、MP11・MP12）。**Mac では定期の取得をしない**（0j-29）。電池の延ばし（10 分書かず変化も無ければ 120 秒）は `Timing` に置くが既定では使わない（§8.5） | 1 回は `fetchChanges` 1 つ（§3.2）。30 秒は「長くても 40 秒ほど」に収まり、取り直しの間（30 秒）と同じ数で説明しやすい。決まった刻みに門 3 をそのままかけると間隔が倍（約 60・120 秒）になる（見直し、P3 の下限・MP9）。延ばしを既定にすると、準備で置いた後の行 2 の 40 秒と食い違う |
| 0j-8 | 定期の取得の門 | 前面・`.synced`・`lastSyncAt` から間隔 − 2 秒・回線あり（分からない時は開ける）・電力（`PowerState`）・`engineLive`（写真モード・XCTest のホスト・`--no-icloud` でない。0j-46）・**サーバの待ての間でない**（0j-28）・**Mac でない**（0j-29） | `.pending` で回すと `syncNow` がサーバの待てと待ちの送りを消す（:252-253）。`.error` で回すと失敗を繰り返す（テスト 14 の決まり） |
| 0j-9 | 前面の後の追いかけ | `didBecomeActive` の **5 秒後と 15 秒後**（電力の門と Mac の門はかけない）。0 秒には呼ばない。**門 3 はかけない**（0j-26） | 書いた側の送りは約 3〜4.5 秒後（§3.1）。0 秒は画面の :1766 が呼ぶ。知らせが scenePhase より先だと無駄な確かめになる |
| 0j-10 | 回線が戻った時 | `NWPathMonitor` を**プロセスの間 1 つだけ** start し cancel しない。最初の知らせはきっかけにしないが今の状態として記録（それまでは「分からない」で門 4 は開ける）。`.requiresConnection` も reachable。2 秒待つ、`.offline` の時だけ、サーバの待ての間でない時だけ、1 回の戻りで 2 回まで、裏では何もしない。backoff は成功で戻る（凍結を替えない）。`NetworkWatch` は `makeMonitor:` で monitor を差し替えられ（テストは `NWPathMonitor` の代わりの `PathMonitorStandIn`）、写しは純粋な `NetworkState.from`（第 4 版。N10・N11・MN6） | サーバの待て（`.pending`）と容量不足（`.error`）を壊さない（テスト 15・14 の決まり）。取り消した monitor は start し直せないと見る（`path_monitor.h` は cancel の後の start に触れない。見直し）。失敗でも 15 秒に戻すのは作り方 E-2 の時だけ |
| 0j-11 | ☁ のタップ | **今すぐ同期**（問い 1 の既定 A）。`.localOnly`・`.accountMismatch` は設定。サーバの待ての間は「同期中…」（`sync.status.syncing`）のトーストだけで、状態の字は使わない（`ServerWait` は状態とずれうるので、「同期済み」と出さない。第 3 版、0j-28）。手で始めた同期かペーサーでない `.syncing` の間は何もしない。**ペーサーの 1 周の間は同期する**。終わったらトースト（新しいキー 0）: **「同期済み」は `.synced` で、その 1 周が iCloud に届いた（`lastSyncAt` が進んだ）時だけ**（第 4 版。届かなかった 1 周は「同期中…」、C10）、`.pending`・`.syncing` は「同期中…」（`settingsText`）。20 秒で待つのをやめる（打ち切りは `handleRemoteNotification` の形、§2.1） | 受け取る側ですぐ効く手当て。⚙ はどの並びでも隣（`HeaderOrder.swift:57`・:60）。凍結のテスト（並び・`GatedAction`・☁ の名前）を崩さない。往復の後の `.pending` はまだ届いていない印で、「同期済み」と出すと人がアプリを閉じたり別の端末で続けたりしうる（見直し 2 件）。ならしで「保存済み」と見える時に押して何も起きないのを避ける（見直し） |
| 0j-12 | ☁ のちらつき | **ペーサーが始めた 1 周の `.syncing` で、送る物が無い時だけ**、見出しを `.synced` の見出し（「保存済み」）にする。`.offline`・`.error`・`.localOnly`・`.accountMismatch` などはならさない。☁・プッシュ・前面の 1 周は今のまま見せる | 30 秒ごとの「同期中」は本人に「ずっと同期している」と見えうる【推定】。人が押した時の手応えは残す。ペーサーは `ObservableObject` でなく、見出しは `sync.snapshot` の変化でだけ描き直す（`CalendarRootScreen.swift:883`・:1094）ので、どの状態もならす形だと 1 周の最後の `.offline` などが「保存済み」のまま残りうる（見直し）。`.syncing` だけなら、1 周の終わりの snapshot の変化で必ず正しい見出しに戻る |
| 0j-13 | 予定 | ☁ と「今すぐ同期」で `refreshSourcesIfNecessary()` → `reload()`（許可があり写真モードでない時だけ）。前面に戻るたびにはしない。記録に `events refresh` と `events changed +Ns`（聞く観察者は 1 つで、新しい refresh で置き換え、60 秒で外す。第 3 版） | M7_PLAN の行の範囲。iOS は要る時だけ取りに行き、完了の知らせも無い（`EKEventStore.h:448-457`）。行 10 の △ の理由を記録で読むため（見直し）。言えば足せる（§0.5）。観察者を外さないと、iOS が取りに行かなかった時に残り、後の無関係な変化で誤った行が出て、☁ のたびに増える（見直し round 2） |
| 0j-14 | アプリの文 | 変えない（新しいキー 0。トーストは `sync.status.synced` と `settingsText`） | 訳・逆翻訳・l10n の写真・lint の数と、`r15` の 18 キーとのぶつかりを避ける |
| 0j-15 | 時間の記録 | `SyncTimeLog`: メモリだけ・100 行・TestFlight と審査の版だけ（`isAvailable` は起動時に main で 1 回読んで写す）・ASCII の印と秒・id や日付なし。「記録」のシートで `InkTrace` の後に出す。`InkTrace.swift`・`state.json`・UserDefaults・CloudKit に入れない。`CloudKitDatabase` の口は足しだけ（`ChangeBatch` に集め、await の後に main で書く。戻り値と throw は同じ）。自分の送りの戻りは `echo` で、見分けは `SyncTimeLog.pullLine` の純粋な関数に置き（`CloudKitDatabase` は材料を渡すだけ）、全消去の一覧（`namesOnly`）は pull の行にしない（第 3 版）。`leave` の行に pull と push の秒、`leave budget=`、`state` の大きさ、`events` の行 | 本人の確かめで秒数を見るため。凍結の `InkTrace`（64 行、UI テストの probe と共有）を押し出さない。保存の形と App Privacy を変えない。CloudKit のキューから `@MainActor` の値を読まない。口は CI で通らないので、リードの 1 行ずつの見直しで見る（見直し） |
| 0j-16 | 凍結のテスト | 1 字も直さない。例外を作らない。新しい部品はエンジンの `sleep` を使わない | 1.4.4 の 0h-13 と同じ。`TestSleeper.advance()` が全部の sleep を起こす |
| 0j-17 | 確かめ表 | 2 台（iPad Pro 13 と iPhone）。古い版を残す行は作らない（自動アップデートのお願いも無い）。アカウントの切り替えと「全て消す」はお願いしない。iOS が決める結果は「△」。**「長くて」の秒を過ぎたら同じ行をもう 1 回だけ。2 回とも過ぎたら ×、1 回目だけなら ○ に秒を添える**。行 4・10 は 1 回だけ（表の頭の決まりにも例外として書く、第 3 版）。準備に「閲覧専用」の手当て（1.4.4 と同じ字）と、自動ロックを「なし」にして終わったら戻すお願い（0j-44） | データの形が同じで、古い版との組は互換の確かめで足りる。1.4.4 の自動アップデートの手間（R1_4_4_CONTRACT §13 の第 3 版の追記）を繰り返さない。40 秒は §0.1 の上限と同じで余りが無いので、iCloud の応答が 1 回遅いだけで作り直しにしない（見直し）。2 台で書く行が多いので閲覧専用では試せない |
| 0j-18 | 新機能の文と審査メモ | 3 つの点（速くした・☁ と予定・K-8）。審査メモは「What is new in 1.4.5」の段と日本語の要約だけ替え、`beginBackgroundTask` を使うこと・裏の仕組みを足さないことを 1 文で。**審査メモの 2 には Mac を書き**（「except in Low Power Mode, in Low Data Mode and on a Mac」）、To check は iCloud のサインインの有無で分ける（0j-45）。**新機能の文には Mac を書かない**（第 3 版） | 1.4.4 の形（0h-22・0h-23）。裏で動く物を審査の人に先に伝える。審査は Mac の上でも行われうるので、メモの字と振る舞いを合わせる。新機能の文は全部の人が読む短い字で、Mac で使う人は少なく、Mac でも前面への戻り・+5／+15 秒・回線の戻りでは取りに行くので「ときどき取りに行き」は Mac でも外れない。Mac の例外は SUPPORT の 4 と審査メモに書く |
| 0j-19 | SUPPORT | `SUPPORT.md:72`（英 :77）の直しを 1.5 の D2 から 1.4.5 へ移し、書いた側の項を 1 つ足す。予定の行に 1 文。版の FAQ と既知の制限は行の中を替える（最後に足さない） | REVIEWS.md の決めたこと 3。1.4.5 が先に出る。`r15` の足しとぶつけない |
| 0j-20 | CI | `r145*` の配線、作る役の枝は速い道、新しいクラスを速い道の組と同期の繰り返しの段に。`r15` と通しの run を重ねない、macOS 5 つ。写真のジョブは足さない | 1.4.4 の形（0h-30）。同期の守りは繰り返しで見る |
| 0j-21 | 変異 | `r145-q-m1` の §5.7 の表（ML・MP・MA・MH・MN・MC・MW・MT・MR と MG1〜MG3）。MG の時だけ、この枝で 11 行目を作り直す。第 3 版: MG の的（L6・L7・L14・L16）は裏の形で書き（0j-43）、MG3 の的 L6 は並びと `fetchChanges` の数で見る。ML4 は K1・K4、ML7 は印を下ろす形で L2・K5、MC2 は C2 だけ。MP8 は外し、MC7（C9）・MC8（C8）を足した。第 4 版: ML3 は O3・O5、MA1・MA2 に A3・P13、MP3 に A2、ML12（K9）・ML13（L18）・MC9（C3・C10）・MR2（R1）を足し、MC7・MN6・MP3・ML12 の場所を決めた | 新しいテストが直しを捕まえ、新しい道も 1.2.3 の守りに頼っていることを示す（離れる送りの `.cycle` は `needsAccountCheck` と `checkStillFresh` と epoch に、その中の `pushAgain` の送りは `confirmedForSending` に頼る。第 2 版で MG1 の的を L16 に直した）。的が直していないコードでも落ちる・変異でも通る形だと、表とちょうど同じの ○ が決まらない（見直し round 2） |
| 0j-22 | 守りの表 | `TESTS_1_4_4` は作らない。1.4.5 の新しいテストは **1.5 では作らず、1.5 の次の版の D0 で `TESTS_1_4_5` に** | `r15` が `TESTS_1_4_4` を作ってある。1.4.5 は `FixedRows*` に触れない。1.5 の D0 は済んでいて、凍結の段の数 171 が 1.5 の関門なので、途中で行を足さない（第 1 版の「1.5 か次の版」を 1 つに決めた） |
| 0j-23 | 道具・店 | `asc144`・`confirm144`・`web144`・`d4watch144` を写して `*145`（元は変えない）。afc66fc の `promo.txt` を r145 へ。店の写真は撮り直さず、公開中の 1.4.4 の今の写真と比べる。REVIEW §24・GLOSSARY §10 | 1.4.4 の 0h-29 の形。12/2 の宣伝文と 12/3 の写真の替え（§6.4・§7.2）。`r15` と番号を重ねない |
| 0j-24 | 範囲外 | 写真と PDF の取り込み（1.6）、1.5 の物、`SyncBackoff` の値、保存の形・merge・墓標・記録の型、`BGTaskScheduler`。今からある弱点（変更トークンが merge の失敗を飛び越す :751、購読を作り直さない :691-699、`state.json` の書き込みの失敗の後の強制終了 :163-167・:227、**全消去より前に積まれた 1 周が iCloud の分を `needsAccountCheck` だけで消す :477-478**、**知らせの遅れた切り替えで印の出ない道**）は記録だけにし、凍結の中の直しとして次の同期の版で考える（最後の 1 つは作り方 E-3 も予備） | 小さな版で、凍結の表と保存の形に触れない。どれも今回のレビューの主な原因ではない【推定】。1.4.5 は後の 2 つと重なる機会を少し増やすので、§10 に残る穴として書いた |
| 0j-25 | 1.5 との順・`r15` への取り込み・CI の枠（L1） | 1.4.5 を先に審査に出して公開する。**本人に渡す 1.5 の TestFlight には必ず 1.4.5 のコードを入れる**: 1.4.5 の確かめた commit（タグ `r145-v-<sha>`）を **1.5 の V の前に `r15` へ `--no-ff`**（main ではないので本人の言葉は要らない）。1.4.5 の公開の後に main をもう一度 `r15` へ（違うのは公開の記録だけ。コードの差が空なら 1.5 の V はやり直さない）。1.4.5 のコードの無い 1.5 は TestFlight に上げない。1.4.5 の V をやり直したら入れ直して 1.5 の V もやり直す。1.5 の TestFlight・確認ページ・確かめ表は **12/10 ごろから**。`r15` の契約への追記は §8.6 の 10（第 3 版で 10 の「1.5 の V の数の宣言」を足した）。CI: 通しの build.yml の run を `r145` と `r15` で 2 つ同時にしない、macOS 5 つまで、**1.4.5 の TestFlight までは 1.4.5 が CI の枠を先に使う**。取り込みの前の 1.5 の V は走らせない | リードの決定 L1（見直しの completeness HIGH への答え）。公開の後だけ入れる形だと、12/7〜12/9 に 1.4.5 の同期の直しを含まない 1.5 が本人の端末に入りうる（自動アップデートを含む）。そのビルドの確かめ表も取り込みの後にやり直しになる。1 つずつの決まりと番号の決まり（§1.2）で、1.5 は 1.4.5 の公開の後にしか出せない |
| 0j-26 | 前面の後の追いかけの門（L2） | 追いかけ（+5・+15 秒）は **門 3（`lastSyncAt`）をかけない**。使うのは門 1・2・4・6・7 と、追いかけ専用の短い間（直前の 1 周の終わりから 3 秒以上）。A1 は実機の順（`applicationDidBecomeActive` → `waitUntilIdle` → +5・+15 秒でそれぞれ `fetchChanges` が 1 つ増える）、変異 MA2（門 3 を戻す） | リードの決定 L2（見直しの ios-cloudkit HIGH への答え）。前面に戻るたびの 1 周が `lastSyncAt` を今にするので、門 3 をかけると追いかけはほぼ毎回止まり、行 7（戻ってから 20 秒）が成り立たない。第 1 版の A1 は先に `applicationDidBecomeActive()` を呼ばずに通ってしまい、穴を捕まえなかった |
| 0j-27 | 離れる送りの向き（L3） | 離れる送りは **`.active` から `.inactive` か `.background` へ移った 1 回目だけ**。戻る途中（`.background` → `.inactive` → `.active`）と、同じ離れの 2 回目では動かない。`LeaveSender` が「前面にいた」の印を自分で持つ（`cameBack()` で真、`sceneLeft` で偽、作った時は偽。起動の時は画面の `appear()` で前面なら真）。L12・ML8 | リードの決定 L3。`.onChange(of: scenePhase) { scenePhaseChanged() }`（:879）は前の値が分からず、戻る時も `.inactive` を通る【推定（強）】。戻りの `.inactive` で送ると、裏の印が残ったままの確かめ 2 要求から走り、直後の `applicationDidBecomeActive()` の epoch（:270-272）で止められて無駄になり、前面の pull も遅れ、記録の `leave` の行も乱れる。凍結のテストが読む字は替えない |
| 0j-28 | サーバの待て（L4） | 新しいきっかけ（☁・離れる送り・追いかけ・定期・回線の戻り）は、**サーバの待て（`retryAfter`、エンジンの `.pending` の待ち）の間は 1 周を始めない**。`CloudKitDatabase.map` の `.retryLater` の枝が `ServerWait` に終わりの時刻を書き（ヒント、無ければ 15 秒）、新しい部品は `serverWait:` の閉包で読む。☁ はその間、「同期中…」（`sync.status.syncing`）のトーストだけで、ほかは何もしない（第 3 版: 状態の字は使わない。`ServerWait` は状態とずれ、`.synced` のままのことがあるので「同期済み」と出さない）。サイレントプッシュ・前面への戻り・設定の「今すぐ同期」は今のまま（設定の「今すぐ同期」の同期の部分は 1.4.4 のまま、0j-47） | リードの決定 L4。`syncNow()` は再試行の時計を消す（:252-253）ので、呼べばサーバの秒を破る。`.pending` は書いた後の待ちでもあり（:178-180）、状態だけでは見分けられない。Apple は待ての秒を守るよう書く（見直しが資料で読んだ字）。より確かな守り（エンジンの `retryTask` を見る）は凍結のファイルが要るので作り方 E-1 に置く |
| 0j-29 | アカウントの守りと残る穴（L5） | 凍結のファイルは既定で 1 バイトも変えない。残る穴（Split View・Slide Over・Mac でアカウントの知らせが遅れる間、前面で確かめ済みの 1 周は確かめない。その間の前面の取得は 1.4.4 より増える。期限の時に送信中の 1 件）を §10・§12.1 に正直に書く。**知らせ無しで `userName` が替わった時の今の振る舞いを P12 で固定**。**Mac（`ProcessInfo.isiOSAppOnMac`）では定期の取得をしない**（追いかけと離れる送りは Mac でも動く。P13・MP10）。強い直し（N 回に 1 回確かめる `pollNow`）は作り方 E-3 に条件つきで置く | リードの決定 L5。Mac は停止が無く、システム設定で切り替える間も窓が見えて `.inactive` のままのことがある（`docs/R1_2_3.md:315`）ので、30 秒ごとの確かめ無しの取得がいちばん重なる。iPad の Split View・Slide Over は定期の取得を止めると速さの目的が崩れるので、記録と §0.6 のお願いで受け入れる。凍結を替えないことで `r15` へのまとめと凍結のテストの道を軽く保つ |
| 0j-30 | 離れる送りと「全て消す」（L6） | 離れる送りの既定は **`syncNow()`（pull が先、push が後）**。ほかの端末の「全て消す」は先に当たり、その時に書いたばかりの線も消える（H1 の決まり）。L13 が固定する。**作り方 E-1 も pull を先にする**（pull を飛ばす送りは、消したページを戻しうるので採らない、H4） | リードの決定 L6。1.4.4 の前面の 1 周と同じ決まり（`Span/OnePageSession.swift:182`「the erase was for every device」）。1.4.4 の裏の待ちの送り（`.pushOnly`）は pull をせず、古い system fields → `recordNotFound` → 作り直しで、消したページを iCloud に戻しえた（`docs/R1_2_4.md:9` の H4 と同じ形） |
| 0j-31 | 待てる形（L7） | 新しい部品は自分の `Task` を返す（`LeaveSender.sceneLeft`）か、`async` の `settle()` を持つ（`LeaveSender.settle()`、`ForegroundPacer.settle()`（時計・追いかけ・回線の戻りの 1 周を含む）。`NetworkWatch` は知らせを渡すだけで `settle()` を持たない（第 3 版で直した）。`ManualSync.run` は `async` で返る）。テストはそれを await してから `engine.waitUntilIdle()` を呼ぶ。待てない裸の `Task` を作らない | リードの決定 L7。エンジンの決まり（`SyncEngine.swift:438`「never a bare Task」）と同じ考え。`waitUntilIdle` は数えた仕事だけを待ち（:439-445）、数えない待ち（`pause`、:1211-1215）を待たないので、`sceneLeft` の直後は `Task.yield()` で止まった `LeaveSender` を待たずに返り、20 回の繰り返しで揺れるか、たまたま通る（見直し） |
| 0j-32 | 確認ページの形 | 非公開の Artifact 1 つ。下書きは `.page.txt`、作業の中で .html を書かない。最初の画面の頭に版とビルド番号と §9 の準備の字 | 1.4.4 の形（`QZDuZwkLacA7pWwB8jiZbg`）。書きかけの HTML は本人の画面に開く（前の版で全項目を試された）。写真の前後が無い版なので、見込みの秒数・記録の見本・文を 1 つにまとめる |
| 0j-33 | V の時期 | 12/6、D2 の後で、問い 1 の答えを入れた後に 1 回 | 問い 1 の答えで `onSyncTap` と文が替わり、V の後に `Sources` を替えると V をやり直すため。文（D2）は V の木に入れる |
| 0j-34 | 役の枝の順と D1 の関門 | Y が先、S は Y の commit の上、U は S の上。役の枝の速い道は、まとめの枝の速い道の全部緑で代えてよい | S の `ManualSync` は Y の `ForegroundPacer.roundRunning`・`header(for:)`・`SyncTimeLog`・`ServerWait` を使う。代えるのは 1.4.4 の実績（`docs/R1_4_4.md:378`・:513）で、CI の枠を通しの run と `r15` に回すため。まとめの枝には同期のテストが全部入る |
| 0j-35 | 揺れの読み方の例外 | 2 回続けて同じ形で落ちても、1.4.5 が触れていないファイルのテストで、前の同じコードの run で通っていて、3 回目で通るなら揺れと読んでよい（理由を記録）。同期のテストには使わない。V の写真の欠けは同じ run のジョブの回し直しで埋めてよい | 1.4.4 で字から外れた 2 つ（`docs/R1_4_4.md:453`・:449-455）を、先に字にしておく（process の地図 :35-38）。同期のテストは揺れを隠すと守りが崩れる |
| 0j-36 | Web の枝の根 | 手元の `r145-legal` を Web main 71afa39（1.4.4 の公開）から切る。公開の日に `release145.py web` で早送り。`r15-legal` は 1.4.5 の公開の後の Web main に載せ直す | 1.4.4 の形（`docs/R1_4_4.md:570`）。Web は SUPPORT の 2 ページだけを替え、ほかの Pages を出さない約束を守る |
| 0j-37 | 1.5 の道具の結び直し | 1.4.5 の公開の後（D5）に、`asc15`・`confirm15`・`web15` の前の版を 1.4.5 に結び直して偽の試験を通し直す | 1.5 の道具は「前の版 = 公開中の版」を guard に持つので、1.4.5 が公開されるまで結べない。結ぶ前に 1.5 を出さない守りにもなる |
| 0j-38 | REVIEWS.md の cherry-pick | S0 で `r15` の 451be8c を `r145` に cherry-pick し、同じ commit で M7_PLAN の「同期の版」の行を 1.4.5 の行に、1.5 の行の時期を「1.4.5 の公開の後」に、REVIEWS.md の決めたこと 1・3 を 0j-25・0j-19 の字に替える | 451be8c は M7_PLAN・PLAN_PHOTO_TEXT・REVIEWS の 3 つを替える（`git show --stat`）ので、取り込みの時に `r15` へ入れる手順と合わせるには、`r145` の中で先に置き換えるのがいちばん小さい（見直し） |
| 0j-39 | 試作の TestFlight | 作らない（V の後の TestFlight 1 回だけ） | 1.4.4 の 0h-26 と同じ。小さな版で、本人の確かめは 1 回に収まる。ビルド番号と本人の手間を増やさない |
| 0j-40 | 速い道の組 | 凍結の同期のテストで速い道に入っていない 3 クラス（`SyncEngineTests`・`SyncEngineEraseFetchTests`・`SyncEngineZoneAccountTests`）と新しいクラスを、:841 の 2 つ目の並びに名前で足す（D0）。別の `-only-testing` の段は作らない | 7 クラスのうち 4 つは 1 つ目の並びの末尾の一致でもう走っている（見直し 2 件）。段を増やさず 1 つの正規表現で持つ方が、`r15` とのぶつかりの解き方も 1 つで済む |
| 0j-41 | 1.4.5 の TestFlight が 12/10 までに渡せない時 | 既定 (a)（1.4.5 を先に出す形のまま、1.5 を待たせる）。12/14 を過ぎても渡せなければ (b)（1.4.5 を止め、同期の部品を 1.5 に入れる）と比べる | (b) は 1.5 の V・確かめ表・文を全部やり直すので、12/10 の時点では (a) の方が早い。12/14 は、1.5 の V（約 2 時間）・TestFlight・確かめ表（1〜2 日）・提出を 12/18 までに入れる最後の日の見込み（§8.2） |
| 0j-42 | EU の製造物責任指令と CRA | 1.4.4 の行を写し、**D4 の関門**にする（`r15` の `docs/R1_5_CONTRACT.md:201` の形） | 1.4.5 は同期の時を変え、公開の目安が 12/9 に重なる。1.4.3 の「同期を変えない」根拠はそのまま使えない（見直し） |
| 0j-43 | アカウントのテストは裏の形（M1、第 3 版） | `needsAccountCheck` に頼るテスト（L1・L5・L6・L7・L10・L13・L14・L15・L16）は、`applicationDidEnterBackground()` → `sceneLeft(background: true)` の裏の形で書く。L6 は「`save` 0」ではなく、並び `[.accountStatus, .userRecordName, .accountStatus, .userRecordName, .fetchChanges, .save]`（`count(.fetchChanges) == 1`・`count(.save) == 1`）で見る。MG3 では `count(.fetchChanges) == 2` で 1 回目の確かめの直後に `.save` が来るので落ちる。MG1 は裏の L16 のまま | 前面で確かめ済みのエンジンは `needsAccountCheck` が偽（:532-541）で、`.cycle` は確かめず（:465）、`confirmedForSending` は確かめずに真（:549）、`checkStillFresh` は裏だけ（:568）。`.inactive` で書くと L6・L7・L16 が直していないコードでも落ちるか止まらず、MG1〜MG3 の的が決まらない。L6 の「`save` 0」は第 2 版で同じ名前にしたことでエンジンの動きと合わなくなっていた（epoch で止まるのは 1 回目の 1 周だけで、`accountChanged` が積んだ 1 周（:672-678）は同じアカウントを確かめて送る。凍結のテスト 52 `SyncEngineTests.swift:1469-1495` と同じ動き） |
| 0j-44 | 確かめ表の自動ロック（M2、第 3 版） | 準備で 2 台とも 設定 › 画面表示と明るさ › 自動ロック を「なし」（終わったら戻す）。「触らない」端末はその行に書く。行 13（低電力モード）は、iOS が自動ロックを 30 秒に固定する【推定】ので、待つ間に年月の字に軽く触れてもらい（場所でなく字で指す。右利きの設定では左の端、左利きの設定では右の端。第 4 版、0j-50）、画面が消えて解除で先に線が出たら「解除で出た」と書き添えて ○。行 13 の合格は ☁ を押した時の「同期済み」 | 画面が消えるとアプリは裏に回り、定期の取得も回線の見張りも止まる（§0.6）。解除した時の前面の 1 周（1.4.4 からある道）で線が出るので、新しい仕組みを確かめないまま ○ になるか、iPad が 1 分で出ずに偽の × になる（見直し round 2）。年月の字（`PageHeaderView.swift:299-313` の `titleText`）は `Text` だけで、触れても何も起きない【事実（読み）】 |
| 0j-45 | 審査メモの To check（M3、第 3 版） | 「To check (signed in to iCloud): … a "Synced" or "Syncing…" message appears and Settings does not open. Without iCloud the cloud icon opens Settings as before, which shows why.」。2 に「on a Mac」。日本語の要約の 1.4.5 の文を短くし（約 139 バイト）、L-9 の数え方で 3,967 バイト（上限 4,000）。S0 で数え直す | 審査メモの 1 行目は「サインイン不要」で、iCloud の無い審査の端末では ☁ が設定を開く（`.localOnly`）ので、分けない字だと書いたとおりに動かないと読まれ、年末の前に戻されうる。サーバの待てや送りの残りでは「Syncing…」になる。第 2 版の要約の長さのままだと 4,143 バイトで超える（第 3 版で数えた） |
| 0j-46 | エンジンが動くかの印と立て役（M4、第 3 版） | `LeaveSender` と `ForegroundPacer` は init で `engineLive: Bool` を受け、門 A と門 6 はそれを見る。アプリは `SyncEngine.usesCloudKit`（:44-46。写真モード・XCTest のホスト・`--no-icloud` で偽）を渡す。テストは毎回はっきり渡す（L11・P9 は偽、ほかは真）。`PowerState`（`lowPowerMode`・`hot` の閉包、`.live`）を宣言する。ペーサーの `start(center:)` は前面・裏の知らせを渡された `NotificationCenter` から受け、`becameActive()`・`resignedActive()` を呼ぶ | `SyncEngine` の `inactive`・`started` は `private`（:94-95、凍結）で読めず、単体テストは全部 XCTest のホストで走るので `usesCloudKit`・`isTestHost` を直に読むと P1（時計を作る）と P9（作らない）が両立せず、L11（動かないエンジン）は送る物の無い動くエンジンと見分けられない（見直し round 2 の 2 件）。`usesCloudKit` は AppDelegate が購読の登録とペーサーの start に使う今の印と同じ。`--no-icloud`（偽物の DB の上の動くエンジン。CI・テストは使わない【事実: grep】）では離れる送りも定期もしない（待ちの送りは 1.4.4 のまま）。知らせの口が本物の UIApplication だけだと、同期の繰り返しの段で立て役から入れられない |
| 0j-47 | 設定の「今すぐ同期」とサーバの待て（M5、第 3 版） | 設定の「今すぐ同期」は 1.4.4 からあるきっかけで、**同期の部分は 1.4.4 のまま**（サーバの待ての門をかけない。エンジンの決まりのまま、`syncNow()` は再試行を消す）。新しく足すのは保存と予定の読み直しだけ。`ManualSync.run` は `ServerWait` を読まず、門は ☁ の `tapAction` にだけ置く。サーバの待ての門を通るのは新しいきっかけ（☁・離れる送り・追いかけ・ペーサー・回線の戻り）だけ。C9・MC7 が固定する | §2.1 の `run` の注（「待ての間は呼ばない」）と §3.2・0j-28（「設定は今までどおり」）が食い違い、作る人がどちらにも作れた（見直し round 2 の 2 件）。0j-28 の「今の振る舞いを変えない」に合わせる。人が設定を開いて押すのはまれで、1.4.4 も同じ振る舞い |
| 0j-48 | C9 のサーバの待てと MC7 の場所（N1、第 4 版） | C9 はテストが `ServerWait.note(after: 120)` を書き（`setUp`・`tearDown` で `resetForTests()`）、`run` を直に呼んで `syncNow()` が走ることを見る。MC7 の場所は `run` の頭（保存の前に `ServerWait.notBefore()` を見て、`syncNow` を呼ばずに返す）と決め、§5.7 の表と `m1-expected.tsv` の頭に書く | CI で `ServerWait` を書くのは `CloudKitDatabase.map`（:293-）だけで、偽物の DB は `map` を通らない（`InMemoryCloudDatabase.swift:193-205`）。`run` には `serverWait:` の口が無いので、MC7 の変異が読めるのは static だけ。static を書かないと MC7 の下でも `notBefore()` が nil のままで C9 が通り、D1c が × になる（見直し round 3）。`run` に口を足す案は、待てを見ない決まり（0j-47）の部品に見ないための口を足すことになるので、リードの既定で static を書く形を取った |
| 0j-49 | `LeaveSender` の持ち方（N2、第 4 版） | 画面は `@State private var leaveSender: LeaveSender` を 1 つ持ち（:257 の `paletteRoom` の後）、init で作る: :563 を、`ScreenPaths` を 1 つ作って `_paths = StateObject(wrappedValue:)` と `saveFirst: { _ = screenPaths.saveCurrent() }` に渡す形に替える（:553 の `_paletteRoom = State(initialValue:)` の形）。W1 がその宣言がちょうど 1 つであることを見る | `CalendarRootScreen` は struct で（:162）、`let` で持つと SwiftUI が View を作り直すたびに新しい `LeaveSender` になり、`cameBack()` の「前面にいた」の印と持っている時間の id が消え、離れる送りが黙って動かなくなる。単体テストは `LeaveSender` を直に作り、UI テストは写真モード（`engineLive` が偽）で走り、W1 は呼び出しの字しか見ないので、CI では見つからない（見直し round 3）。`LeaveSender` は `ObservableObject` でないので `@StateObject` でなく `@State`。struct の init の閉包は `self` を持てないので、`saveFirst` は同じ `ScreenPaths` を直に持つ。`r15` の hunk は :257・:498-566 に無い |
| 0j-50 | 確かめ表の行 13 の触れる所（N3、第 4 版） | 年月の字を場所でなく字で指す（「2027年6月」のような字。右利きの設定では左の端、左利きの設定では右の端）。反対の端の「‹ 今日 ›」に触れないよう書く | 左利きの設定では見出しの並びが左右逆になり（`HeaderOrder.swift:64-67`。compactFirst は `[title, add, sync, settings, today]` の逆）、左の端は「‹ 今日 ›」（◀・今日・▶ のボタン、`PageHeaderView.swift:208-230`）になる。「上の左」と書くと、左利きの設定ではページが準備の月から離れ、☁ の後に iPad の線が見えず偽の × になり、行 14・15 も別の月から始まる（見直し round 3）。本人は 1.4.1 で左利きの設定を頼んでいる |

---

## 12. 確かめていないこと・出典

### 12.1 確かめていないこと【未確認】

1. **裏の時間**: `UIApplication.beginBackgroundTask(withName:expirationHandler:)` でもらえる秒数（ふつう 30 秒ほどと言われる）は資料に無い【未確認】。第 2 版: 見直し（round 1）が Apple の資料で次の字を読んだ（この版の書き手は読んでいない）: 「requests the task assertion for your app asynchronously」「If the system is unable to grant the task assertion, it calls your expiration handler」「The system calls the handler synchronously on the main thread」「If you don't call endBackgroundTask(_:) for each task before time expires, the system kills the app」、何もしなければ裏の後「five seconds」で止まる、「Don't wait until your app moves to the background」、`backgroundTimeRemaining` は裏に入って前面で始めた task がある時だけ意味がある。だから期限のハンドラが `begin` から戻る前に来うる（§3.1・K7）。新しい `UIBackgroundModes` が要らないことも資料の字からの【推定】。秒数そのものは本人の端末の `leave budget=` で見る。
2. **止められた `CKModifyRecordsOperation`**（`isLongLived` なし）が、アプリが止まった後もサーバに届くか（届けば「答えの失われた送り」が普通に起き、衝突 1 回で収まる見込み、§3.1）。
3. **戻る途中の `.inactive`**: UIKit のシーンは戻る時に background → foregroundInactive → foregroundActive と移り、SwiftUI の scenePhase も戻る途中で `.inactive` を通る【推定（強）: 見直しが Apple「Managing your app's life cycle」で読んだ。この版の書き手は読んでいない】（0j-27 の理由）。SwiftUI の `.onChange` が初めの値では呼ばれず、前面で始まった起動では `.active` の枝が走らないことがあること（`appear()` で印を立てる理由）。戻る途中の `.inactive` と `.active` が 1 回にまとめられて `.active` だけが届くこともありうる（その時は L3 の形で何もしないので害は無い）。
3b. **アプリの切り替え画面で上へ払った時**、`.inactive` のまま終わらされ、`.background` を通らないこと（§3.1 の `.inactive` でも送る理由）。
4. **`NWPathMonitor`**（Network、iOS 12 から）: 始めた直後に今の道を知らせること【事実: この Mac の CLT の macOS SDK の `path_monitor.h:150-153`「called with the current path when start is called and any time the path changes」。iOS でも同じと【推定】】、cancel の後に start し直せないこと（見出しは cancel の後の start に触れない、:197-208。DTS の説明と見直しが書く【未確認】）、機内モードの入切・Wi-Fi の切り替えでの知らせの順と回数、`isExpensive`・`isConstrained` の意味（資料「NWPathMonitor」「NWPath」）。
5. **CloudKit の混み合い**: `CKError.Code.requestRateLimited`・`zoneBusy`・`serviceUnavailable` と `CKErrorRetryAfterKey` の秒を守ること（資料「CKError.Code.requestRateLimited」の「Use the value of the CKErrorRetryAfterKey key as the number of seconds to wait before retrying this operation.」は見直しが読んだ字。0j-28 の理由）。私用データベースの 1 人あたりの要求の上限は公開されていない。30 秒に 1 回で絞られないこと。
6. **サイレントプッシュ**: 前面の端末にどれくらいで届くか・まとめられるか、購読が利用者ごとか端末ごとか、送った端末自身にも届くか（`docs/M4.md:172` は「1 時間に数回程度に絞る」と書く）。上へ払って終わらせたアプリには、次に開くまで届かないこと（見直しが資料で読んだ字「the system does not automatically launch your app if the user has force-quit it」。§0.6・SUPPORT の 5 に書いた）。
7. **`EKEventStore.refreshSourcesIfNecessary()`**: 戻り値も完了の知らせも無く、要ると判断した時だけ取りに行くこと（ui の地図が、この Mac の Command Line Tools の macOS SDK の `EKEventStore.h:448-457` で読んだ。iOS の資料「refreshSourcesIfNecessary()」はこの会話では読んでいない）。新しい許可が要らないこと。
8. **低電力モード・熱**: `ProcessInfo.isLowPowerModeEnabled`・`thermalState` と `NWPathMonitor` が、PrivacyInfo の「理由の要る API」に当たらないこと。
9. 「記録」の `age` に入る、iCloud の時計と端末の時計の差の大きさ。
10. 1.4.5 の審査中・公開待ちの間に、1.5 のビルドを TestFlight に上げられるか（1.4.5 と 1.5 のビルドが TestFlight に並べるか。前例なし）。1 つのアプリで審査に出せる版が 1 つずつであること【推定。`r15` の `docs/R1_5_CONTRACT.md:69`・`docs/R1_4_4_CONTRACT.md:48` も【推定】】。前に出した版より小さい番号を受け付けないこと（`docs/M7B_CONTRACT.md:1086` の字。Apple の資料では見ていない）。公開待ち（PENDING_DEVELOPER_RELEASE）の間に次の版を作れないこと。
11. 本人の端末の今の版（App Store の 1.4.4 か TestFlight の 1.4.4 か）と、TestFlight の自動アップデートの状態（1.4.5 では古い版を残さないので、どちらでもよい）。
12. 本人の 12/3 の言葉の時刻（リードがチャットの記録から埋める）。
13. 時間の記録の行の字が lint（`tools/l10n/lint.py` の L-2・L-8 など）に当たらないこと（C が D1 で確かめる）。
14. 凍結のテストの通る道が 1.4.4 と同じであること（§4.4・§5.1 はコードの読み。この Mac には XCTest が無い。D0・D1 の通しの run で見る）。
15. 年末の審査の遅れ（12/19〜1/4）。
16. **EU の新しい製造物責任指令**（2026-12-09 より後に出す版）が 1.4.5 にどう当たるか（版の更新が「実質的な変更」に当たるか。日本の個人の開発者に及ぶか）。専門家には聞いていない（§1.5、0j-42）。
17. **Split View・Slide Over・Mac でのアカウントの知らせの遅れ**の長さと、その間に 1.4.5 の取得が何回入るか（0j-29、§10）。実機では計っていない。
18. `ProcessInfo.isiOSAppOnMac` が、Mac の上の iPad のアプリでだけ真になること（Sources では `Views/AgeRangeAsker.swift:30` が使っている【事実】）。
19. **低電力モードの間は、自動ロックの設定にかかわらず iOS が自動ロックを 30 秒に固定すること**（見直し round 2 の【推定】。この版の書き手も資料で読んでいない。行 13・0j-44 はそれを前提に、触れ続けるか解除で出たことを書き添える形にした）。iPad の自動ロックの場所が iPhone と同じ「設定 › 画面表示と明るさ › 自動ロック」であること。
20. CKModifyRecordsOperation が、機内モードで数秒のうちに `networkUnavailable` で失敗し、☁ が「オフライン」になること（行 9 の始まりの形）。コントロールセンターを開くとアプリが `.inactive` になり、閉じると `.active` に戻って前面の 1 周（`CalendarRootScreen.swift:1766`）が走るので、書かなくても「オフライン」になりうること（第 4 版で行 9 の括弧を直した理由）【推定】。

### 12.2 出典

**5 つの地図**（2026-12-03 07:17〜07:25（ファイルの時刻。§13 と同じ）、scratchpad の `wf145/maps/`。どれも r145 5583b0e を読んだだけで、木に何も書いていない）: `writer.md`（送る道。案 A・案 B）、`receiver.md`（受け取る道。案 0・案 1、間隔の表、R1〜R12）、`ui.md`（☁・予定・設定・文・SUPPORT・新機能の文・r15 とのぶつかり）、`safety.md`（凍結の表 164 行、作り方 E と W、テストの表 F・K・P・N・C・L・O、変異の表、確かめ表の案）、`process.md`（契約の骨組み、配線の 15 項目、道具の写し、版の順、`r15` へのぶつかり）。地図どうしで違った所: 送りの作り方（writer・receiver は凍結を替えない案、safety は 11 行目を作り直す E）→ この契約は W を既定にし、E を条件つきの予備にした（0j-3）。`.inactive` で送るか（safety は送らない案 O2）→ 送る（0j-5、理由は §3.1）。アプリの文（ui は 1〜2 キーを勧めた、process は 0）→ 0（0j-14）。

**この契約の書き手がコードで読み直した行**（r145 5583b0e、2026-12-03）: `Sources/TegakiCalendar/Sync/SyncEngine.swift:19-68`・:86・:98・:117・:125・:160-188・:192-209・:245-281・:436-449・:460・:486-492・:532・:547・:567-569・:691-716・:751-752・:773・:869・:898・:901-915・:1026-1060・:1115-1238（`shasum -a 256` が `DATA_1_1.sha256:11` と同じ）、`Sync/CloudKitDatabase.swift:13`・:77・:93-98・:113-140・:212-232・:338・:386-392、`Sync/CloudDatabase.swift:16-30`、`Sync/SyncStatus.swift:35-36`・:63-72・:83、`Span/OnePageSession.swift:25`、`Span/SpanSession.swift:235`、`Span/ScreenPaths.swift:235`・:333・:367・:382-391、`Support/AppDelegate.swift:12-43`、`Views/CalendarRootScreen.swift:30`・:39・:165・:879・:1094-1095・:1189・:1633・:1728-1772・:2937・:3161-3163、`Views/SettingsScreen.swift:32`・:84-85・:232・:335-336・:573-598・:747、`Views/PageHeaderView.swift:66`・:441-442、`Views/HeaderOrder.swift:51-60`、`Views/ToastView.swift:10-20`、`Calendar/EventStoreModel.swift:31`・:58・:62・:85・:104・:127、`Calendar/EventKitService.swift:25`・:31、`Ink/InkTrace.swift:1-46`、`Ink/InkCanvasView.swift:44-47`・:263・:1687-1695（第 1 版の :1689-1697 は誤り。:1697 は「// MARK: Finger taps」）、`PrivacyInfo.xcprivacy`（理由の種類）、`TegakiKit/Sources/InkModel/SyncBackoff.swift:8-20`、`TegakiKit/Sources/KitChecks/main.swift:2637`・:2848・:2852-2853。テスト: `Tests/TegakiCalendarTests/SyncEngineTests.swift:185`・:191・:373・:402・:419・:488・:941・:1305-1318（`applicationDidEnterBackground()` の数: SyncEngineTests 8・ZoneAccount 1・EraseFetch 1・Span 2）、`HeaderOrderTests.swift:21-23`、`CalendarRootScreenTests.swift:77`、`ColorPanelWiringTests.swift:93-111`、`PaperFitTests.swift:494`、`TestSleeper.swift:39-40`、`Tests/TegakiCalendarUITests/HeaderRoomUITests.swift:62`。CI: `.github/workflows/build.yml:120-127`・:139・:196・:204・:515・:841・:982-1001・:2284（`r144` の字 29 行・`duo.yml` 1 行）、`testflight.yml:295`。表: `tools/compat10/DATA_1_1.sha256:7`・:10-11、`tools/span/TESTS_1_2_3.sha256:3`・:7、`TESTS_1_3.sha256:14`・:16・:20・:22-24、`TESTS_1_4_1.sha256:3`・:14、`TESTS_1_4_2.sha256:4`、`tools/l10n/lint-skip.txt:21`。版: `project.yml:21-23`・:96-97。文書: `docs/SUPPORT.md:7`・:72・:279、`SUPPORT.en.md:77`、`docs/store/review-note.txt`（3,766 バイト、:3-6 は 827 バイト、:27）、`docs/store/ja/whatsnew.txt`、`docs/store/README.md:64`、`docs/DESIGN.md:741`、`docs/R1_2_3.md:53-56`・:134-136・:162・:299・:310-319、`docs/M7B_CONTRACT.md:1086`、`docs/M7_PLAN.md:529-530`、`docs/R1_4_4.md:55-57`・:437・:443・:459-461（:459 は変異・:460 は Duo・:461 は TestFlight の run。基準の run は :437・:514）・:510・:512・:539・:570・:579、`docs/R1_4_4_CONTRACT.md`（全部、節の形）、`git diff --stat b12b648 HEAD -- Sources TegakiKit Tests tools .github project.yml`（0 行）。`r15`（3bb4a9d）: `docs/REVIEWS.md:5-34`、`docs/M7_PLAN.md:530-531`、`docs/R1_5_CONTRACT.md:69`・:80・:198・:228-230・:697-735・:818、`docs/R1_5.md:181-185`、`docs/i18n/REVIEW.md:3838`・:4040・:4357、`Views/CalendarRootScreen.swift:1780-1800`、`git diff -U0 5583b0e HEAD` の `CalendarRootScreen.swift` と `build.yml` の hunk の一覧、`git diff --stat 5583b0e HEAD -- Sources/TegakiCalendar/Sync …`（`ScreenPaths.swift` と `project.yml` だけ）。

**第 3 版で読み直した行**（r145 5583b0e、`/usr/bin/grep -n` と `sed -n`）: `Sync/SyncEngine.swift:15-46`（`shared`・`isTestHost`・`usesCloudKit`）・:57-63（`screenshotDemo`）・:94-95（`inactive`・`started`）・:168-187・:250-310・:460-523・:532-575・:600-678（`checkAccount`・`accountChanged`）・:681-700・:826-863・:869-933・:985・:990・:1032-1078・:1118-1236・:1283-1323、`Sync/InMemoryCloudDatabase.swift:1-215`（`pause` の後の `userRecordName` は止まった後の `userName` を返す :109-112）、`Sync/CloudKitDatabase.swift:113-129`・:292-345、`Sync/SyncStatus.swift:62-104`、`Support/AppDelegate.swift:1-45`、`Views/CalendarRootScreen.swift:879`・:940・:1082-1095・:1189・:1578-1640・:1728-1772・:3834、`Views/PageHeaderView.swift:156-158`・:299-313、`Views/HeaderOrder.swift:1-60`、`Views/SettingsScreen.swift:228-237`・:568-598、`Calendar/EventStoreModel.swift:73`、`Resources/Localizable.xcstrings`（`sync.status.synced`・`sync.status.syncing` の ja・en）。テスト: `SyncEngineTests.swift:1276-1295`（テスト 43）・:1420-1495（テスト 50〜52）、`ColorPanelWiringTests.swift:100-115`、`OnePageRevealTests.swift:21-49`、`EventStoreModelSpanTests.swift:90`・:124・:132。道具・文書: `tools/l10n/lint.py:1-60`・:876-960・:1040-1084、`docs/store/review-note.txt`（全部、3,766 バイト）・`docs/store/locales.json:5-29`、`docs/R1_2_3.md:297-319`、`docs/R1_4_4.md:443`、`docs/R1_4_4_CONTRACT.md:434`・:585、`~/.local/share/tegaki-backup/2026-12-02/r15-base/check.txt`。`r15`（3bb4a9d）: `docs/R1_5_CONTRACT.md:76-86`・:201・:230・:818・:1092・:1245、`git diff 5583b0e HEAD -- Calendar/EventStoreModel.swift`・`docs/store/locales.json`。

**第 4 版で読み直した行**（r145 2ae27bd。コードは 5583b0e と同じ（`git diff --stat 5583b0e 2ae27bd` は契約の 1 ファイルだけ）。`/usr/bin/grep -n` と `sed -n`）: `Sync/InMemoryCloudDatabase.swift:1-40`・:100-115・:185-205、`Sync/CloudKitDatabase.swift:62-279`（`map` を呼ぶ所）・:290-345、`Sync/SyncEngine.swift:245-277`・:436-446・:458-523・:532-540・:560-632・:728-756・:884-892・:940-952・:1043-1048・:1165-1200、`Sync/SyncStatus.swift:33-38`、`Span/ScreenPaths.swift:318-392`、`Views/CalendarRootScreen.swift:162-182`・:257・:498-566・:1728-1770、`Views/HeaderOrder.swift:1-68`、`Views/PageHeaderView.swift:150-160`・:205-232・:296-314、`Tests/TegakiCalendarTests/TestSleeper.swift:1-50`、`ScreenPathsSpanTests.swift:1505-1535`・:1895-1925、`.github/workflows/build.yml:980-1045`・:2282-2286。`r15`（e1bfc07）: `git diff -U0 5583b0e HEAD` の `CalendarRootScreen.swift`・`build.yml` の hunk、`git diff 3bb4a9d HEAD -- .github/workflows/build.yml`（+34・-1）。

**Apple の資料**（この版の書き手は読んでいない。§12.1 の【未確認】の元。第 2 版で、見直し（round 1）が読んだ字を §12.1 の 1・3・5・6 に引いた。Network と EventKit は、この Mac の CLT の macOS SDK の見出し `path_monitor.h:143-153`・:195-208、`path.h:55-58`、`EKEventStore.h:446-458` を第 2 版で読んだ）: UIKit「beginBackgroundTask(withName:expirationHandler:)」「endBackgroundTask(_:)」「Extending your app's background execution time」、Network「NWPathMonitor」「NWPath」（`status`・`isExpensive`・`isConstrained`）、CloudKit「CKError.Code.requestRateLimited」「CKErrorRetryAfterKey」、EventKit「refreshSourcesIfNecessary()」、Foundation「ProcessInfo.isLowPowerModeEnabled」「ProcessInfo.ThermalState」。

---

## 13. 記録

- 2026-12-04 00:57 **第 4 版への注**（リード。D3 の確認ページの見直しから: 低データモードの語と、確認ページだけの §9 の言い直し。第 5 版ではなく、第 4 版への注。版の番号は替えない。本文は書き直さない。2026-12-04 01:31 に、確認ページの 2 回目の見直し（事実の目と本人の目）から、直しの役が (1) の終わりの 1 文と (2) のいくつかの行の字を足した。決めはリードで、要らなければ戻す）
  - **(1) 低データモードの語**: この契約の「低データモード」は、Apple の日本語の画面の名前では「**省データモード**」（Low Data Mode。コードの `NWPath.isConstrained`）。Apple の日本語の記事 https://support.apple.com/ja-jp/102433 は題が「iPhoneやiPadで省データモードを使う」で、「低データモード」の字は 1 つも無い（2026-12-04 00:47 JST にリードが読んだ）。低電力モードは Apple の字と同じ（https://support.apple.com/ja-jp/101604）。だから、店の文（`docs/store/ja/whatsnew.txt`・`source-ja/whatsnew.txt`）、SUPPORT（`docs/SUPPORT.md`）と確認ページは「省データモード」と書く（`docs/store/PROPOSALS_1_4_5.md` §1.1 の (f)。名前は `docs/i18n/GLOSSARY.md` §10）。確認ページに §0・§9 の字を写す時も「省データモード」にする。この契約の本文（§0.1・§0.6・§2.1・§3.2・§5.4・§7.2・§7.4・§10・§11）は書き直さない。本文の「低データモード」「低データ」は「省データモード」「省データ」と読む。字数とバイトは同じ（どちらも 7 字。「低」と「省」は UTF-8 でどちらも 3 バイト）。訳と判定はやり直さない（`docs/i18n/REVIEW.md` §24.3）。確認ページの 1 に写す §0.1 の「低電力モード・低データモードの時と、Mac で使う時は」には、§0.6 と同じ「本体が熱い時」も足す（門 5、`ForegroundPacer.swift:205` の `power.hot()`）。
  - **(2) 確認ページだけの §9 の言い直し**: §9 は「この準備の字は、確認ページの最初の画面にも同じ字で書きます」と言うが、確認ページ（リポジトリの外にある、確認ページを作る道具の `PREP_PAGE`・`PREP_REPL`・`ROW_REPL` など）は、次の所だけ字を替える。どれも本人が迷わないための言い直しと注と小さな足しで、ページの終わりにも、言い直した所と足した所を書く。行 4・行 8 と準備の足しは、試し方も少し替わる（下のとおり）。§9 の本文は書き直さない。
    - 準備の頭に、ページの 3 行を足す。1 つ目: このページは試す 2 台ではなく、パソコンか、ほかの端末（iPad Air 11・iPad mini）で開いて、見ながら試す（試す iPad Pro 13 と iPhone でほかのアプリに切り替えると、戻った時の同期で線が出てしまい、新しい仕組みを確かめられないため）。行 10 で予定を 1 つ足すのも、その端末で（試す iPhone では足さない）。2 つ目: 全部で 45 分〜1 時間ほど。続けて試せる時に、2 台とも電池が半分以上ある時に始める（電池が 20% を下回ると、低電力モードが自動でオンになったり、オンにするかを聞く画面が出たりするため。自動でオンになるのは、Apple の https://support.apple.com/ja-jp/101604 の「適応型電力制御」が有効な時）。3 つ目: 線を書く行では、そのたびに、まだ線の無い日のマスに書く（新しい線が届いたと分かるように。行 12 は 2 台で同じ日）。
    - 準備で、2 台とも**低電力モードと省データモードをオフ**にしてもらう（この 2 つのモードの間は 30 秒ごとには見に行かないので、開いたままの端末に線が出るかを見る行が確かめられない）。低電力モードをオンにするのは行 13 だけ。ページでは、2 つのモードの場所と印も添える: 低電力モードは 設定 › バッテリー にあり、オンの間は画面の上の電池の印が黄色（Apple の 101604）。省データモードは、設定 › Wi-Fi で、つないでいる Wi-Fi の横の情報ボタン（ⓘ）を押すとある（Apple の 102433 の「Wi-Fiを使う」）。
    - 準備の言い直し 2 か所: 「2 台とも、低電力モードはオフ（行 13 だけオンにします）。」→「2 台とも、低電力モードはオフにしてください（行 13 でだけオンにします）。」（上の省データモードの字と 1 つの行にしてよい）。ページでは 1 つの行にして、2 つのモードの場所と、オフにする理由も添える（ページのこの行は、「→」の後の字そのままではない）。「そのあと画面を戻した時の同期（1.4.4 からある道）で線が出てしまい」→「そのあと画面を付けた時に、前の版からある「アプリに戻った時の同期」で線が出てしまい」。
    - 準備の中の、確認ページについての 1 行（「この準備の字は、確認ページの最初の画面にも同じ字で書きます。」）は、ページに載せない。行 1 には、ビルドの番号を添える。§9 の頭の「対象の版」の 1 文と「改めて渡します」の 1 文も載せず、ビルドの番号は 7 の見出しに書く。
    - 行 3・行 4 の端末の欄の「同じ」→「上と同じ」。
    - 行 4: iPhone は開いたまま触らずに **1 分**見る。その後（出ても出なくても）、iPad でてがきカレンダーを開く。1 分の間に出なかったら、iPad を開いた後に iPhone に出るかを見て「△」と書く。iPad を開いた後も 1 分出なければ ×。
    - 行 8: 待つのを 5 秒から **10 秒**に（送り始めは最後の線から約 3〜4.5 秒で、5 秒では際どい）。☁ を押す前に線が出ていても ○（iCloud の知らせや 30 秒ごとの取得で先に出ることがある。この行は、☁ を押した時に「同期済み」と出て、設定が開かないことで見る）。「同期済み」でなく「同期中…」と出た時は、そう書き添えてもらう。
    - 行 9: ☁ が斜線の印（「オフライン」）にならなければ、コントロールセンターで Wi-Fi もオフにしてもらう（戻す時は Wi-Fi もオンに）。「そのままアプリを開いたまま」→「アプリを開いたまま」。
    - 行 10: 「準備の月の 1 日」に「（ついたち）」を添える。
    - 行 11: 〔コピー〕した記録は、その場でこのチャットに貼ってもらう（任意。行 14 でアプリを閉じると、記録は消えるため）。`pull` の行の見分け方（`[5.5] pull empty x1` のように、[ ] の秒のすぐ後が `pull`）を添える。ページでは、この行でだけ、貼るためにほかのアプリに切り替えて構わないことと、貼ったらてがきカレンダーに戻ることも添える（準備の 1 つ目の行が、試す 2 台でほかのアプリに切り替えないようお願いしているため）。
    - 行 13: 「1.4.4 からある「アプリに戻った時の同期」」→「1.4.4 にもある「アプリに戻った時の同期」」。
    - 表の下の注: 「確認ページの「知っておいてほしいこと」と同じ説明で足りるかを本人にお伝えします（作り方を替えるかの条件は §11 の 0j-3 にまとめてあります）。」→「このページの 1 の「知っておいてほしいこと」と同じ説明で足りるかをお伝えします。」。
    - 答え方の決まり（ページの 0 と 7）: §9 の頭の決まり（「長くて」の秒を過ぎたら同じ行をもう 1 回だけ。行 4 と行 10 は 1 回だけ）は、同じ意味で言い直して並べる。足す決まりは 2 つ。「長くて」の秒の **3 倍ほど**待っても出なければ、「出ない」と書いて次の行へ進む。× が出たら、直したビルドで、直しに関わる行と行 1 だけをもう一度試してもらう（§8.4 の「確かめ表の触れた行と行 1 をやり直してもらう」のとおり。ふつうは全部の行ではない）。ページでは、言い直した決まりと × の後のことは 0 に、「3 倍ほど」は 0 と 7 の両方に書く。7 は §9 の頭の字をそのまま見せる。
- 2026-12-03 21:19 **第 4 版への注**（文書の役。§7.5 の文書の見直し（事実と、契約とマージの安全の 2 つの目）から: §8.6 の表の M7_PLAN・REVIEWS の行と、店の文書の行に解き方の注、§7.5 の REVIEWS の【推定】が外れたことの注。決めはリードで、要らなければ戻す。版の番号は替えない）
- 2026-12-03 12:40 **第 4 版への注**（作る役。D1 の見直しの 1 件（中）: 確かめが `.temporarilyUnavailable` の間、`.synced` のままの定期の時計が 1 秒ごとに `accountStatus()` を呼ぶ。偽の DB の上で 300 秒に 271 回を確かめて直した。§3.2 の「時計の刻み」と「自分の間合いは持たない」、0j-7 に注、§5.4 に P15・P16、§5.7 に MP11・MP12。版の番号は替えない）
- 2026-12-03 10:08 **第 4 版**（リード（直し: 作る役）。見直し round 3 の 15 件（`wf145/review/findings-round3.json`。中 3・低 12）を 1 件ずつコードの行で確かめ、リードの決め N1〜N3（0j-48〜0j-50）を入れた。1 件ずつの扱いは `wf145/review/round3-dispositions.md`。主な替え: C9 がテストで `ServerWait` を書き MC7 の場所を決めた、`leaveSender` は `@State` で W1 が宣言を見る、行 13 は年月を字で指す、ML3 の的は O3・O5、`NetworkWatch(makeMonitor:)` と `NetworkState.from`、L18・K9・ML12・ML13、「同期済み」は `reached` の時だけ（C10・MC9）、`ServerWait.note` は遅い方（MR2）、`SyncTimeLog.resetForTests()`、T5 は自分のクラス、`TickerStandIn` の着いた合図、§8.6 の :2284 と `r15` e1bfc07、§8.5 の行 13、行 9・行 11 の字。退けた指摘は無し。r145 の木で替えたのはこのファイルだけ。時刻は `TZ=Asia/Tokyo date` で読んだ）。
- 2026-12-03 09:27 **第 3 版**（リード（直し: 作る役）。見直し round 2 の 33 件（`wf145/review/findings-round2.json`。中 5・低 28。round 1 の扱いを見る目 11・新しい目 22）を 1 件ずつコードの行で確かめ、リードの決め M1〜M5 を入れた。1 件ずつの扱いは `wf145/review/round2-dispositions.md`。r145 の木に書いたのはこのファイルだけ。commit・push・ビルドはしていない。時刻は `TZ=Asia/Tokyo date` で読んだ）。
  - **リードの決め**: M1 → 0j-43（`needsAccountCheck` に頼るテストは裏の形。L6 は並びと `fetchChanges` の数で見て「`save` 0」を `save` 1 に直した。MG3 は `fetchChanges` 2 で落ちる。MG1 は裏の L16）。M2 → 0j-44（確かめ表の準備に自動ロック「なし」と戻すお願い、「触らない」端末を各行に、行 13 は低電力モードの 30 秒ロックの扱いと合格の道）。M3 → 0j-45（審査メモの To check を iCloud の有無で分け、2 に Mac、要約を短くして L-9 の数え方で 3,967 バイト）。M4 → 0j-46（`engineLive` を init で渡す、`PowerState` の宣言、ペーサーの `start(center:)`・`becameActive()`・`resignedActive()`）。M5 → 0j-47（設定の「今すぐ同期」の同期の部分は 1.4.4 のまま、門は ☁ の `tapAction` だけ。C9・MC7）。
  - **見直しで替えた決め**: 0j-3（E-1 は離れる送りだけの条件、guard は `.pending` の再試行だけを見る）、0j-7（自分の間合いを外した。P11・MP8 は番号だけ残す）、0j-8（門 6 は `engineLive`）、0j-11（サーバの待ての ☁ は、いつも「同期中…」。終わった後の `.syncing` も「同期中…」。打ち切りは `handleRemoteNotification` の形）、0j-13（観察者は 1 つ・60 秒）、0j-15（echo の見分けを純粋な関数に、`namesOnly` は記録しない）、0j-17（行 4・10 の例外を表の頭に、自動ロック）、0j-18（審査メモに Mac、新機能の文には書かない理由）、0j-21（的の形と ML4・ML7・MC2、MC7・MC8）、0j-25（`r15` への追記は 10）、0j-28（☁ の字・設定の道）、0j-29（引用 :315）、0j-31（`NetworkWatch` は `settle()` を持たない）。
  - **事実の直し**: `docs/R1_2_3.md` の Split View は :314・Mac は :315（§1.4・§3.1・0j-29）。`r15` の付け替える 3 行は :79-81（§8.6 の追記 1）。地図の時刻は 07:17〜07:25（§12.2）。控えの 18 の成果物の内訳（§6.6）。W1 の字は全部の `.onChange(of: scenePhase) { scenePhaseChanged() }`（ただの `.onChange(of: scenePhase)` は 3 つある）。§1.4 の `CloudKitDatabase.swift` に `ServerWait.note` の 1 行。§6.3 は「D1〜V: D0 の 1 枚の外に無い」。§5.6・D0 の関門 1・§6.4 に Palette UI 6（飛ばし 1）と fixed-rows 8・PDF 1。宣伝文の取り込みと `locales.json` は A の D2。§0.2 の「iCloud に戻ることはありません」は言い過ぎだったので、前面の待ちの送りに残る穴を §1.4 の (6)・§4.1・§10 に。§0.1 の回線の戻りは「同期できずに待っていた時」。SUPPORT の 4 の括弧は「30 秒〜1 分ごとには取りに行きません」。行 9 は機内モードの直後に書く形（書かずに開いているだけでは「オフライン」にならない）。設定のちらつきは受け入れて §0.6 に。E3 は呼べることだけを見る。
  - **退けた指摘**: 無し（33 件とも、そのままか形を替えて入れた。形を替えた物は dispositions の表に理由を書いた）。
- 2026-12-03 08:29 **第 2 版**（リード（直し: 作る役）。見直し round 1 の 46 件（`wf145/review/findings-round1.md`。データの守り 16・iOS と CloudKit 13・抜け 17）を 1 件ずつコードの行で確かめ、リードの決め L1〜L7 を入れた。1 件ずつの扱いは `wf145/review/round1-dispositions.md`。r145 の木に書いたのはこのファイルだけ。commit・push・ビルドはしていない）。
  - **リードの決め**: L1 → 0j-25（1.4.5 が先、1.5 の TestFlight には 1.4.5 のコードを入れる、`r15` へ 2 回入れる、1.5 の TestFlight は 12/10 ごろから、CI の枠は 1.4.5 の TestFlight まで 1.4.5 が先。§0.3・§6.2・§8.1・§8.2・§8.5・§8.6・§10）。L2 → 0j-26（追いかけに門 3 をかけない。A1 を実機の順に、MA2）。L3 → 0j-27（離れる送りは `.active` からの 1 回目だけ。L12・ML8）。L4 → 0j-28（新しいきっかけはサーバの待ての間は始めない。`ServerWait`、☁ は状態のトーストだけ。L17・P14・A4・N12・C8・R1）。L5 → 0j-29（凍結は既定で替えない、残る穴を §10・§12.1 に、P12 で今の振る舞いを固定、Mac では定期の取得をしない、強い直しは E-3）。L6 → 0j-30（離れる送りは pull が先、全消去は先に当たり書いたばかりの線も消える。L13。E-1 も pull を先に）。L7 → 0j-31（`sceneLeft` は `Task` を返し、部品は `settle()` を持つ。§5 の待ち方の決まり）。
  - **見直しで替えた決め**: 0j-2（0j-25 へ）、0j-3（E の条件を 1 か所に。E-1 を pull が先・`retryTask` を見る形に替え、E-3 を足した）、0j-4（門 A・門 B の順）、0j-5、0j-7（刻みを `lastSyncAt` ＋ 間隔に、門 3 に 2 秒の余り、Mac、電池の延ばしは既定で使わない）、0j-8、0j-9、0j-10（monitor は 1 つで cancel しない、`.requiresConnection`）、0j-11（「同期済み」は `.synced` だけ、ペーサーの 1 周の間は同期）、0j-12（ならすのは `.syncing` だけ）、0j-13（`events` の記録）、0j-15（口の置き方・echo・`isAvailable` の写し・`leave` の秒）、0j-17（長くての秒の決まり・閲覧専用）、0j-21（変異の族と MG1 の的）、0j-22（`TESTS_1_4_5` は 1.5 の次の版）、0j-24（弱点を 2 つ足した）。
  - **番号の無かった決めに番号を付けた**: 0j-32（確認ページの形）〜0j-41（12/10 の (a) と 12/14 の理由）。0j-42（EU の指令を D4 の関門に）。
  - **事実の直し**: 引用の行（`docs/R1_4_4.md` の run の行、`InkCanvasView.swift` の `deliver` は :1687-1695）。速い道の組には凍結の同期のテストが 4 つもう入っている（足すのは 3 つ）。字を読むテストは 16（凍結 11）。書いている最中にも定期の取得は回りうる（第 1 版の「回らない」は誤り）。§3.6 の「行 9」は行 11。第 1 版の時刻 07:07 は時計を読まずに書いた字だったので 07:4x に直した（地図の時刻 07:17〜07:25 より前だった）。
  - **本人向け（§0）**: 1.5 の TestFlight は 12/10 ごろから、1.5 にも 1.4.5 の中身を入れること、「iOS が許す間」、低電力モードと Mac、終わらせた端末には知らせも届かないこと、自動ロック「なし」の時だけ 1 日約 2,880 回、Split View・Slide Over・Mac の弱い所、「全て消す」は全部の端末に当たること、「同期済み」は届いた時だけ、出典の行を §1 へ、見込みの秒数、替えられることに「1.5 に入れる」。問いは 1 つのまま。
  - **退けた指摘**: 無し（46 件とも、そのままか形を替えて入れた）。形を替えた物は dispositions の表に理由を書いた（主に: 電池の延ばしは既定にしない、問い 2 は作らず §0.5 の替えられることに、E-1 は L6 で pull が先になり裏の時間を短くしない）。
- 2026-12-03 07:4x **第 1 版**（リード（下書き: 作る役）。リードの指示で、5 つの地図と `r15` の `docs/REVIEWS.md` §1・`docs/M7_PLAN.md:531`・R1_4_4_CONTRACT・R1_5_CONTRACT §4.5 を読み、r145 5583b0e のコードで主な行を読み直して書いた。r145 の木に書いたのはこのファイルだけ。commit・push・ビルドはしていない）。
  - **地図から確かめて書いた事**: (a)〜(f) が `SyncEngine.swift` の今の入り口（`syncNow` :250・`waitUntilIdle` :439・`snapshot` :68）と凍結でないファイルで作れること。`pause`（:1211）が眠りを数えないので、`waitUntilIdle` は再試行の眠りを待たないこと。`r15` の `CalendarRootScreen.swift` の塊が :1094-1095・:1189・:1745-1771 に無いこと。`r15` が `Sync/`・`AppDelegate.swift`・`SettingsScreen.swift` を替えていないこと。「記録」のシートが `InkTrace.swift`（凍結）の `InkTraceSheet` を `SettingsScreen.swift:336` から出していて、字を足す所が凍結の外にあること。`CloudKitDatabase.fetchChanges` の `recordWasChangedBlock`（:129）で `CKRecord` が読めること（時間の記録の口）。
  - **地図と違えた所**: §12.2 の「地図どうしで違った所」の 3 つ。加えて、時間の記録の置き場をメモリだけにした（地図はファイルかメモリ）。確かめ表を 2 台・16 行にし、iOS が決める結果を「△」にした。
- （結果は `docs/R1_4_5.md` に書く。ここは契約の版の記録だけ。）
