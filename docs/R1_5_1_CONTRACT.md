# 1.5.1 の契約（予定を取りに行かせる・記録）

> **版**: 第 6 版（2026-12-17 21 時台 JST、リード。D3 の確認ページの下書きを本人の目と事実の目で見直した後、承認の commit の前の docs だけの直し（記録 N の L105）: 本人が確認ページだけで一人で確かめるので、§9 を読み違えにくくした。行 20 の回数（2 つのページで 5 回ずつ）と年のページ。行 20・21 で欠けに気づいたら、写真が先で、つまむのは後。行 2・3 と表の下の注から内向きの印を外した。行 21 の 2027 年への行き方と、となりの日の見え方（2 台とも）。行 11 の注の字。§9 の頭の段落を、確認ページに出す段落と出さない段落に分け、やり直しの決まりを行 4〜8・15 とそろえた。準備の最後の点を出さない段落へ移し、行 4 の後の点に、行 4 をもう一度試す時の除きを足した。行 14 に iPhone の「指でも書く」はオンと、↶ の前の 2 回目の長押し（1.5 の行 26 の形。前の字はアプリと合わない）。§9 を替えたので版を上げた（§6.5 の守りの (2)）。§13）。第 5 版（2026-12-17 16 時台 JST、リード。V5 の後、D3 の承認の commit の前の docs だけの直し: §9 に行 21 を足した（L91 の (4)）。§8 の D3 の行と §8.4 の 4 に、行 20・21 が × のときの決まりを足した（L104）。行 20・21 の頭の字を本人の言葉にした（記録 N の L103 の S8）。確かめ表の行の数の字を 21 行に直した（L82 の (14)・L96）。§9 を替えたので版を上げた（§6.5 の守りの (2)）。§13）。第 4 版（2026-12-10 19 時台 JST、リード。L51: 規約の改定のお知らせを 1.5.1 から外した。L52: Google と直につなぐ件は番号なしで保留、1.6 は繰り返しの予定）。第 3 版（2026-12-09 17 時台 JST、リード。規約の確認ページの見直しに合わせた §0.4・§7.4・§7.6 の直し。§13）。第 2 版（2026-12-09 15 時台 JST、直す役。3 つの目（決まり・コード・本人と規約）の見直しの must 16 と should の直しを入れた。§13.1）。第 1 版は 2026-12-09 14:2x JST、書く役。見直しで替えた所は §13 に版ごとに書く。
>
> **本人が読む所**: **§0 だけ**です。確かめ表（§9）は、TestFlight のビルドが届いた時に番号を書いて改めてお渡しします。規約とプライバシーポリシーの改定の文は、12/9 に別の確認ページでお見せして言葉をいただきました（`docs/R1_5_1.md` の L48）が、12/10 に改定を取りやめました（L51）。今のプライバシーポリシーの小さな直し（§7.6）だけを公開の日に入れます。
>
> **この文書の決まり**: 元は `docs/GOOGLE_SYNC_STUDY.md` §3.2（版の計画）・§4.9（記録）・§8.1（規約）・§9.1（build.yml）、`docs/R1_5.md` の L40〜L47（:3160-3201）、`docs/R1_5_CONTRACT.md`（1.5 の契約。とくに §8.1 の揺れの決まり、§9 の確かめ表、§11.1 の残し、§15.10 の数）、scratchpad の `synclog15/plan-additions.txt`（記録の 14 項目）と `c16/rows40-46-and-texts-drafts.md`（12/6 の行 40〜46 と文の下書き）、コード・CI・段取り・文の 4 つの地図（Workflow wf_6866240a-ba8）。**食い違いはこの文書が勝つ**（地図どうしの食い違いを決めた所は §11 に書いた）。結果と記録は `docs/R1_5_1.md`（新しく作る）。
>
> **材料と行番号**: 行番号は、断りが無ければ `r15` の 6ab5fd8 の木（コードは 1.5 の確かめた commit 5b15f0f と同じ。§1.1）。パスは、断りが無ければ `Sources/TegakiCalendar/` からの相対。印は【事実】（読んで確かめた）・【推定】（読んだ物からの見込み）・【未確認】（§12.1 に並べた）。決めどころの番号は **0k-n**（§11。既定と理由つき）。**第 4 版で書き直した所**の行番号は、断りが無ければ `r151` の ec62ec4 の木（第 4 版の前）。第 4 版は、Google と直につなぐ版（前の版の字の「1.6」）を「Google と直につなぐ版（番号なし・保留）」と呼ぶ（L52 で 1.6 は繰り返しの予定）。書き直さなかった所と §13 の記録、本人の言葉の引用は、書いた時の字のまま。

---

## 0. まとめ（本人向け）

### 0.1 すること

**今（1.5 まで）**

- ほかの端末やほかのアプリで作ったり変えたりした予定が、てがきカレンダーに出るまで時間がかかることがあります。iPhone の「カレンダー」のアプリを開くと、すぐ出ます。
- わけ（見込み）: 予定を各カレンダー（iCloud・Google など）から端末へ取りに行くのは iOS で、いつ取りに行くかは iOS が決めます。てがきカレンダーが iOS に「取りに行って」と頼むのは、今は**雲のボタン**と、設定 › 同期 の「**今すぐ同期**」を押した時だけです。しかも、手書きを送っている途中などは、雲のボタンを押しても頼まないことがあります。

**1.5.1 では**

1. **iOS に「予定を取りに行って」と頼む時を増やします。** てがきカレンダーを開いた時、ほかのアプリから戻った時（すぐ・5 秒後・15 秒後）、開いている間は約 1 分ごと、てがきカレンダーで予定を作ったり変えたりした 2 秒後。取りに行くかどうかと、いつ届くかは、今までどおり iOS が決めます。
2. **雲のボタンと「今すぐ同期」は、押すたびに必ず予定も頼みます**（手書きの同期の様子にかかわらず）。「今すぐ同期」は、手書きの同期ができない時（iCloud を使わない設定・Apple アカウントが違う時・同期中）にも押せるようになり、その時は予定だけを頼みます。
3. **編集の画面で保存する前に、予定を読み直します。** 編集の画面を開いている間に、ほかの端末でその予定が消されたり動かされたりしていて、**その変化がこの端末に届いていれば**、古い中身で書かずに「予定が見つかりません（別の端末で削除されたかもしれません）」と出します（今ある文です）。まだ届いていない変化は、読み直しても分かりません。
4. 設定 › 同期 の下の説明に、予定がどう届くかの一文を足します。サポートページにも、予定がなかなか出ない時の案内を足します。
5. TestFlight と審査の版だけにある「記録」に、予定を取りに行かせた時、予定が届いた時、自分で予定を書いた時の行を足し、長く残すようにします（数と秒だけで、予定の題・カレンダーの名前・メールアドレスは書きません）。iOS の設定で足した Google のアカウントの予定がどう届くかを調べるために、端末のカレンダーの種類の数も書きます。
6. 利用規約とプライバシーポリシーの改定は、今はしません（Google と直につなぐ件は保留）。今のプライバシーポリシーの小さな直し（予定の使い方の 3 行と、手書きを書き出す時の PDF の断り書き）だけを、12/9 に見ていただいた字のまま、1.5.1 の公開の日に入れます。
7. **ページを開いた時に、保存した手書きの一部が描かれないまま残ることがある欠けを直します**（12/14 に見つけ、L74 で 1.5.1 の中で直すと決めました。0k-59）。欠けた所は、つまむ・ページを替えて戻ると出ていました。線のデータは失われていません（描かれていなかっただけです）。出している版（1.0〜1.5）にもある見込みです【推定】。シミュレータでは直した形で大きく減りましたが、まれに 1 か所だけ欠けて残る形は直っていません（§10）。実機では §9 の行 20 と行 21 で見ていただきます（行 21 は、年のページから日のページを開いた時に、となりの日のメモの手書きがすぐ出るかを見る行です）。この大きく減った形を 1.5.1 で出し、残る形は、後の版でそれだけの項目として、実機でも見て調べます（L75 の (3)）。

### 0.2 変わらないこと

- 手書きのデータ、手書きの同期のしくみ、料金、購入、年齢区分、店の写真。
- 開発者は何も集めません。サーバーも持ちません。**1.5.1 は Google とつながりません**（Google のコードは入りません）。
- 画面の形（設定の一文のほか）。1.5 の指の操作も同じです。

### 0.3 版・順番・目安の日

今日は 2026 年 12 月 10 日（木）。1.5 は 12/10 に公開しました。Google と直につなぐ件は保留です（本人 12/10）。1.5.1 に外の締め切りはありません。

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/10 夜〜12/11 未明 | お知らせを外す直し・全部の自動の確かめ | —（日付つきの 4 つのページは、お言葉をいただいて 12/10 19:27 に外しました。§0.4 の 2） |
| 12/11（金）朝ごろ（やり直しが要れば昼ごろ） | TestFlight 1.5.1（ビルド 37 以上）と確認ページ | 確かめ表（§9、21 行。行 2・3 は「—」）と「この内容で入れてよい」「1.5.1 を審査に提出して良い」 |
| 審査が通った日（12/12〜12/13 の見込み） | 公開。同じ日に、今のプライバシーポリシーの小さな直しとサポートページの足し | 「1.5.1 を公開して良い」「まとめて良い」 |

### 0.4 本人にお願いすること

1. 問い 1〜3 と規約の改定の文（4）は、12/9 に答えていただきました（L48）。改定を取りやめたので、もう使いません（L51）。ただし、今のプライバシーポリシーの小さな直し（§0.1 の 6）だけは、この時のお言葉で公開の日に入れます（0k-44）。
2. **日付つきの 4 つのページは外しました**（0k-45、Web main 625038a）。12/10 の未明に公開した、改定後の規約の 4 つのページ（利用規約とプライバシーポリシーの日本語・英語。どこからもつながず、どなたにもお知らせしていませんでした）は、12/10 19:2x に「4 つのページを外して良い」をいただき、19:27 に Web から外しました。19:28 に、4 つとも開くと「見つかりません」（404）になること、今の利用規約・プライバシーポリシー・サポートのページ（日本語・英語）は替わらずに出ていることを確かめました。新しいお願いはありません。
3. **確認ページと確かめ表**: TestFlight 1.5.1 が届いたら、確かめ表（21 行。2 台を並べて使います。行 2・3 は「—」）で ○ か × を付けてください。確認ページには、公開の日に入れる今のプライバシーポリシーの小さな直しも「公開の日に入れる物」として載せます。「この内容で入れてよい」の時にあわせてご覧ください（新しいお言葉は要りません。0k-44）。
4. **言葉**: 「この内容で入れてよい」「1.5.1 を審査に提出して良い」「1.5.1 を公開して良い」「まとめて良い」。
5. 年齢区分に新しい問いが出た時だけ、その問いへの答え。

### 0.5 本人が決めなくてよいこと

- 取りに行かせる時機（すぐ・5 秒・15 秒・約 1 分・書いた 2 秒後）と、止める時（低電力モード・本体が熱い時・Mac では 1 分ごとの分をしない）。
- 記録の行の形、自動の確かめの形、CI のファイルの整理（説明の字を別の文書へ移す。働きは変えない）。
- **言っていただければ替えられること**: 1 分ごとをやめる・間隔を替える／「今すぐ同期」を今のように灰色に戻す。

### 0.6 知っておいてほしいこと

- 「頼む」は頼みです。iCloud の予定はたいてい数秒〜数十秒で届く見込みですが、**Google の予定は iOS の「データの取得方法」の設定次第で、数分以上かかることがあります**。Google と直につなぐ件は保留です（番号は再開の時に決めます）。今の「15 分ごと」の設定はそのままにしてください。
- 1 分ごとの頼みは、開いて見ている間だけで、iOS は要る時だけ取りに行くので、電池への影響は小さい見込みです（測ってはいません）。
- いつか Google と直につなぐ件を再開する時は、改定の日付も文も新しくなるので、その時にあらためて読んでいただきます（0k-49）。
- 保存の前の読み直し（§0.1 の 3）は、ほかの端末の変化がこの端末に**届いていれば**効きます。届く前の変化は防げません。

---

## 1. 土台・決定・範囲

### 1.1 土台のコード

- 【事実】枝 `r151` は `r15` の 6ab5fd8 から作る（この契約の作業の場 `r151-w-contract` も 6ab5fd8）。6ab5fd8 のコードは 1.5 の確かめた commit 5b15f0f（タグ `r15-v-5b15f0f`、V3 の通しの run 47526969816、Duo 47537468834）と同じ: `git diff --stat 2bbcdfb HEAD -- Sources TegakiKit Tests tools .github project.yml Support` は空で、21f7b06..6ab5fd8 は docs だけ。
- 1.5 はビルド 36（f041918b-088b-41f3-845b-c5f814623f67、TestFlight の run 47543840864）で、12/9 12:43 JST に審査へ提出した（`docs/R1_5.md` L47 の後の D4）。Connect の 1.5 の版 8dc12a36-5283-4149-bb91-acf8974ff815、appInfo 4156b4b9-188c-4d8b-b8cb-328d5479d773、提出 4034d661-e0ac-4aab-975c-82dd04a3b812。**1.5.1 の道具はこの 3 つに書かない**（§8.4）。
- **1.5 が公開されたら**（D5 の後）、main を `r151` へ `--no-ff` で取り込む。`git diff r15-v-5b15f0f main -- Sources TegakiKit Tests tools .github project.yml` が空なら、それまでの `r151` の確かめはやり直さない（0k-2）。
- **1.5 が差し戻されたら**、`r15` の直しが先。直した新しいタグを `r151` へ取り込み、`r151` の V をやり直す。1.5 の今のコードを含まない 1.5.1 のビルドは上げない（0k-2）。

### 1.2 本人の依頼と決定

- **L41**（`docs/R1_5.md:3172`）: 1.5.1 を「予定の同期の手当て」の版にする。O1（起動・前面・+5 秒・+15 秒・てがきで書いた直後。☁ と「今すぐ同期」は手書きの同期の状態から切り離す）、O2（60 秒ごと。記録にきっかけ）、O6（保存の前の読み直し。文言は既存の `event.error.eventNotFound`）、O4（設定の一文。凍結の `SettingsPageSectionTests` と写真 06-settings・sheet-sync を替えない。10 言語。☁ は言葉で）。
- **L42**: O5（SUPPORT の案内）は 1.5.1 の Web の SUPPORT へ。**L43**: 繰り返しの予定を作るのは 1.6 から外す（GOOGLE_SYNC_STUDY §3.2 で 1.7）。**L44**: O8 はしない。O7 は後で考える。
- **L45**（:3182）: 取りに行かせる仕組み（S1〜S3）を 1.5 に入れる → **L47 で替わった**。中身（S1〜S3）は 1.5.1 へ来た。ただし S1 の「と読み直し」は採らない（0k-9）。
- **L46**（:3189）: Google と直の同期ができるまで更新を出さない → **L47**（:3194）で 1.5 だけ先に出すことになった。本人の 12/9 の言葉は「これを実施して下さい。それからGoogleと直接繋がる同期を開始します。」。**1.5.1 を 1.6 より先に出すことは、本人の字ではまだ言われていない**【未確認】。GOOGLE_SYNC_STUDY §3.2 の版の計画（1.5 → 1.5.1 → 1.6）に従って作りは進めるが、§0.4 の**問い 2** で L46 の字を引いてはっきり聞く（規約の確認ページにも同じ字で載せる）。問い 2 に別の答えが無ければ「1.5.1 を審査に提出して良い」を「はい」と受け取る。ただし、日付つきのページを Web に出すのは問い 2 の「はい」の後だけ（0k-1・0k-38）。→ 問い 2 は 12/9 に「はい」（L48、`docs/R1_5_1.md` の「本人の言葉（2026-12-09…）」）。L51 の後は、1.5.1 はほかの版との順に結ばない（0k-1）。
- **L51**（`docs/R1_5_1.md` の「L51」の節。本人 12/10 18:0x、チャット、原文のまま）: 「せっかくグーグルと直接繋ぐ作業をしてもらったのですが、想定以上に大ごとになりそうなので、この件は保留にして下さい。この程度の費用は問題ないですが、ユーチューブまで撮るつもりはありませんでした。」→ Google と直につなぐ件は保留。規約の改定は Google と直につなぐ機能のためだけの物なので、規約の改定のお知らせ（範囲 7）を 1.5.1 から外す（0k-43）。今のプライバシーポリシーの小さな直しは残す（0k-44）。
- **L52**（本人 12/10 18:3x、原文のまま）: 「Googleカレンダーと直接繋ぐ以外の、計画を進めて下さい。」→ 1.5.1 のほかの中身はこの契約のまま進める。版の番号は **1.6 ＝ 繰り返しの予定**（L43 の「1.7」から替わった）、1.5 の残しは 1.7 へ。Google と直につなぐ件は**番号なし**（再開の時に決める）。この契約は、その件を「Google と直につなぐ版（番号なし・保留）」と呼ぶ。
- この契約の範囲（ワークフローの割り当て。GOOGLE_SYNC_STUDY §3.2 の 1.5.1 の行）: (0) build.yml の痩せが最初、(1) ☁ と「今すぐ同期」、(2) 時機、(3) plan-additions.txt の全部、(4) O4・O5・O6、(5) Google の形の数、(6) EventSource の継ぎ目は**既定で入れない**、(7) 規約の改定のお知らせ（**L51 で入れない**、0k-43）、(8) InkTrace の上限（DATA_1_1 の作り直しで）。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 0 | build.yml の説明の字を `docs/ci/BUILD_YML_NOTES.md` へ移す（働きは同じ、487,803 B → 約 304,490 B）。その上に 1.5.1 の枝の配線 | 0k-3・0k-4 | C | D0 |
| 1 | ☁ は 4 つの結果のどれでもちょうど 1 回、予定を頼む。「今すぐ同期」は `syncingNow` の間のほかは押せ、手書きの同期ができない状態では予定だけを頼む | 0k-5・0k-6 | Y・U | D1 |
| 2 | 頼む時機: launch・active・follow5・follow15・poll（60 秒）・write（2 秒後）・tap・now。門とまとめ。読み直し（reload）はしない | 0k-7〜0k-10 | Y | D1 |
| 3 | 記録の 14 項目（plan-additions.txt。項目 9 の「copy at」は「log opened」に、項目 14 は受け入れの物差し） | 0k-11〜0k-13 | Y・U | D1 |
| 4a | O4: 設定 › 同期 の足しの一文（写真モードでは出さない） | 0k-16 | U・X | D1・D2 |
| 4b | O5: SUPPORT（日本語・英語、docs と Web） | 0k-17 | W | D2 |
| 4c | O6: 編集・削除の保存の前に読み直す | 0k-18 | S | D1 |
| 5 | Google の形の数（`src`・`ext google` の行。Google のコードは無し） | 0k-14 | Y | D1 |
| 6 | EventSource の継ぎ目（EventKit だけの型） | **入れない**（0k-19） | — | — |
| 7 | 規約の改定のお知らせ | **入れない（L51）**（0k-43。0k-20〜0k-25 は取りやめ） | — | — |
| 8 | `InkTrace.limit` 64 → 256（`DATA_1_1` の 7 行目を同じ commit で作り直す） | 0k-15 | Z | D1 |
| 9 | 版 1.5.1、J-4 の宣言、凍結の表を 2 つ足す（1.4.5・1.5 のテスト） | 0k-27・0k-28 | C | D0 |
| 10 | 手書きが描かれないまま残る欠けの直し: 最初の倍率の後、main actor の次の回りで線を入れ直す（`InkCanvasView.swift`。`DATA_1_1` の 1 行目を同じ commit で作り直す。L74 の後に足した） | 0k-59 | 手書きが描かれないまま残る（アプリの欠け。L74。12/16 に足し、同じ日に見直しと測りの後で直した） | **最初の倍率の後、main actor の次の回りで、線をもう 1 回入れる**（`InkCanvasView.swift` の `scheduleRedrawAfterFirstZoom`・`redrawAfterFirstZoom`）。`attach` の 1 回目（:809 の `setDrawing`）は残す。入れ方は 1 つの同期の塊で、12/16 に測った形 C のまま（2 つの代入の間で canvas を読まない。見直しの S1）: 空の絵を入れ、すぐに台帳の絵を入れ、その間は何も比べない（`isApplyingDrawing`）、台帳の対応を canvas の線に結び直し（`bind`）、最後に PencilKit の取り消しを空にする。テストのための記録（`lastFirstRedraw`）は塊の後に読み、Debug の時だけ書く（見直しの S2）。何もしない時: canvas が無い（`detach` の後）、もっと新しい最初の倍率がある（ページの替わり）、新しいページの作り直しを待っている（`resetScroll`。そのページの最初の倍率が自分の分を入れる）。ペンが下りている・落ち着きの待ち・投げ縄で動かしている・**予定を押さえている（`holdForEvent`。1.5 R4-6: 押さえの間は何も入れない。見直しの S3）**時は入れず、持ち越して、その後の `applyPending`（ペンの上がった後・押さえの終わり）の次の回りで入れる（同じ絵をもう 1 回入れるだけの `pendingDrawing` の道は使わない。B の形で治らないため）。投げ縄の動きの終わりは `applyPending` を呼ばないので、そこでの持ち越しは次の apply まで待つ（§10）。つなげたページ（1.3）も同じ道（`setWindowDrawing` は使わず、shiftProbe の印は出さない）。凍結の表は `DATA_1_1` の 1 行目だけを作り直す（§4.4。リードの受け入れが要る。L75 の (2) で受け入れた）。凍結のテストは 1 字も替えない。新しいテストは凍結でない `Tests/TegakiCalendarTests/InkFirstDrawingTests.swift`（12 本。§5.4。速い道の組にも入れた）。**手元の変異**（直しの一部を 1 つずつ戻し、新しいクラスだけを回す）: F1 今の順（入れ直さない）、F2 倍率と同じ layout の回の中で入れる、F3 空の絵を先にしない（B）、F4 ペン・落ち着き・投げ縄の門が無い、F5 世代を見ない、F6 空の絵と台帳の絵を 2 つの回りに分ける、F7 `isApplyingDrawing` が無い、F8 PencilKit の取り消しを空にしない、F9 `resetScroll` の門が無い、F10 持ち越しを入れ直さない、F11 canvas を予約の時に握る、F12 `bind` しない、F13 予定の押さえの門が無い。12 本は F1〜F7・F10・F11・F13 の 10 を捕まえる（F1 と F7 でそれぞれ 10 本が落ちる。F6 と F7 では全部の線が消された印になる。F3 は probe の `c` の数で捕まえる）。捕まえない 3 つ: F8・F12 は試しのホストでは何も替わらない（PencilKit がこの入れ方で取り消しを積まず、同じ線を返す）ので `setDrawing` と同じく残す。F9 は S3 の後は働きが同じ（`resetScroll` が update の後も残るのは apply がペン・落ち着き・押さえで止まった時だけで、そのどれでも持ち越しが先に効く）ので、守りとして残す。12 本のどれも、どれかの変異で落ちる。対照の F14（直しの最初の形 9b7ee67 の、2 つの代入の間の読み）は 12 本とも通る | **わけ（測り）**: `attach` が、紙の大きさと最初の倍率の決まる前（frame 0・倍率 1）に線を入れ、その後で `containerDidLayout` が倍率を決めても線を入れ直さない。この順だと PencilKit がタイルの単位で線を描かないまま残し、待っても出ない（12/14、iPhone 18 Pro Max の背の高い年で 505 回の起動のうち 156 回、待って出た回 0、60 秒以上追った 16 回は全部欠けたまま。13 インチ iPad の週・月・日も 9 回ずつのうち 5・2・2 回。どの回も pk=31・ink=31 で、線は失われていない）。12/14 の実験: 倍率の後に初めて入れる形（`attach` で入れず、main queue（DispatchQueue）の次の回りで入れる。L74 の次 1 の形）は 70 回のうち 0（同じ回りで今の形は 26）。倍率と同じ回りの中で入れると 113 回のうち 4、倍率の直後にもう 1 回入れると 8 回のうち 3。**12/16 の比べ**（使い捨てのシミュレータ、simctl の起動、6 秒と 31 秒の写真、背の高い年と iPad の週で 1 つの形につき 40 回ずつ）: 今の形 34/80（24/40・10/40）、**倍率の後に初めて入れる形 A（Task の形）4/80（4/40・0/40。4 つとも 1,622 画素）**、空の絵を先に入れる次の回りの形 C（この直し）1/80（1/40・0/40）、同じ絵をもう 1 回だけ入れる形 B 30/80（20/40・10/40）。**どの形も 0 にならなかった**ので、前もって決めた「0 が無ければ一番少ない物」で C を選んだ。A と C の差は数の上で言えない（背の高い年の Fisher の正確検定で p≈0.36。今の形と C は p≈1e-8、今の形と A は p≈4e-6）。12/14 の「70 回のうち 0」は A の DispatchQueue の形の数で、12/16 の A（Task の形）は 4/80。2 つの形の比べは測れていない。1,622 画素の下の端のタイルの欠けは、どの形でも残った（今の形 3・A 4・B 3・C 1、40 回ずつ。今の形と C で p≈0.62）。C の入れ直しは倍率の後 73〜248 ms で走り（iPhone 73〜144・iPad 163〜248）、contentSize・offset・倍率を 1 回も動かさなかった（C の 80 回のうち 0）。**直した木の測り（12/16 の夕方）**: この木（直しの見直しの後）と今の形（1e7bdd2）を、使い捨てのシミュレータ（iOS 27.2）の XCUITest の起動で 40 回ずつ比べた（12/16 19:16〜20:21。1 回の xcodebuild で 4 回開き、どちらの形も半分の回で先。写真は XCUITest の launch() が戻ってから 4.5 秒と 14.5 秒）: 13 インチ iPad Pro（M5）の週は今の形 4/40（4 つとも 861 画素で、14.5 秒でも欠けたまま。xcodebuild の最初の起動では 10 回のうち 2）、直し 0/40（Fisher p≈0.12）。iPhone 18 Pro Max の背の高い年は今の形 0/40・直し 0/40 で、今夜は今の形でも欠けが出ず、この組では何も言えない。直しの 80 回は全部、入れ直しがちょうど 1 回（probe の `c` が 2 つ）で、pk・ink は週 2・背の高い年 31 のまま。読めない写真 0。直しの欠けは 0/80 だが、直しの形 C は 12/16 の比べで 1,622 画素の欠けが 1/40、測る役の 9b7ee67 の測りでも月で 592 画素の欠けが 1 回あり、残る欠けは無くなっていない（§10）。 **重さ（12/16、テストのホスト、13 インチ iPad のシミュレータ、1 本 20 点の線の月）**: 入れ直しの回りは main thread で 1,000 本 約 40 ms・5,000 本 約 170 ms・15,000 本 約 510 ms で、`attach`（約 36・160・480 ms）とほぼ同じ。その 9 割余りは台帳からの絵の作り直し（`ledger.drawing()`。15,000 本で約 464 ms）で、2 つの代入は合わせて約 1 ms、`bind` は 15,000 本で約 19 ms。ページを開く main thread の仕事がほぼ倍になる。canvas の今の絵を空の絵の後に入れ直す形なら 15,000 本で約 4 ms だが、欠けを治すかを測っていないので入れていない（§10）。**出している版にもある見込み**: この順は `InkCanvasView.swift` の最初の版（83dd154、2026-10-12）からで、1.0 から 1.5 まで同じ【推定】。実機・iOS 27.0 では確かめていない。0k-52 の「アプリの欠けの証拠は無い」の読みと BUILD_YML_NOTES の N191 の「描き終わっていなかった」の読みは、この欠けだった見込み【推定】で直した |

### 1.4 範囲外

- EventSource の継ぎ目（0k-19）と、Google のコード（OAuth・Keychain・Google の源）全部 → Google と直につなぐ版（番号なし・保留。L51）。
- 繰り返しの予定を作る（L43）→ 1.6（L52）。O7・O8（L44）。
- 1.5 の §11.1 の残し（`docs/R1_5_CONTRACT.md:1373-1384`）: 月のページで指で動かす・月の空きの長押しで終日を作る、予定と一緒に手書きを動かす、取り消しの枠を手書きと組にする、主催者の判定（0i-52・0i-53）、許可の説明の文の替え、ko・zh の月の札（§14.13）→ 1.7 以降（0k-31）。ただし PRIVACY §3 の「何に使うか」（0i-34、`docs/PRIVACY.md:38-41`）は、1.5.1 の公開の日の今のプライバシーポリシーの小さな直しで入れる（§1.5・§7.6。L51 の前は改定後の P-5 の予定だった）。
- build.yml の第 2 段の痩せ（YAML の錨・重なる段を tools/ci へ・速い道のクラスの一覧をファイルへ・r13〜r145 の名前を消す）→ 次の版（番号はその契約で。0k-3）。
- 手書きの同期（`SyncEngine`・`ForegroundPacer`・`LeaveSender`・`ManualSync.run`）の働き。店の写真の撮り直し（0k-35）。

### 1.5 前の版から送られたもの

| 残り | で | 役 | 確かめ |
| --- | --- | --- | --- |
| 1.5 の §11.1 の残し | 1.7 以降（0k-31） | リード | `docs/M7_PLAN.md` に行を置く（D5） |
| PRIVACY §3 の「何に使うか」（0i-34） | 1.5.1 の公開の日の今のプライバシーポリシーの小さな直し（`SMALL_FIX_NOW.md` §1.2・§2.2。L51 の前は改定後の P-5 の予定だった） | W | §7.6 |
| EU の製造物責任の読み直し（1.4.5 の §1.5 から続く D4 の関門。新しい指令 2024/2853 の適用の始まりは 2026-12-09 の見込み【未確認】） | D4 の前に `docs/R1_5_1.md` に記録 | リード | D4 の関門 6（§8.4） |
| V3 の J-4 で初めて出た iPhone のピンチの案内の警告（`docs/R1_5.md:2973` の後の行） | 1.5.1 の V で見張る（続けば記録、写真の合否は今の決まり） | C | V の読み |
| `asc15/asc.py` の「GET が 401 なら新しい鍵で 3 回まで読み直す」（L47 の後の D4） | `asc151` へ写す（書き込みは読み直さない） | A | 道具の試し（T0'） |
| 1.5 の V3 の成果物（API で 12/12 22:4x JST ごろ消える） | S0' で控え（`r151-base/`、`unzip -t`） | C | 12/10 まで |

---

## 2. 構成とファイル所有

```
Sources/TegakiCalendar/
  Calendar/EventFetchPacer.swift     新 (Y)  頼む時機と門（EventFetchTrigger・EventSourceAsking・EventFetchPacer）、
                                            シートの書き込みの包み（enum EventWrites）、指の書き込みの包み（EventWriteWatch）
  Calendar/EventFetchLog.swift       新 (Y)  events の行（changed・load・skip・quiet・write・cals・phase）と InkTrace の印
  Calendar/EventSourceCensus.swift   新 (Y)  源の種類の数と Google の形の数（値だけの純粋な関数＋EventKit を読む 1〜2 行の包み。数だけ）
  Calendar/EventSheetCheck.swift     新 (S)  O6（requireFresh・readAgainBeforeWrite）
  Calendar/EventRefresh.swift        変 (Y)  nextTrigger（:34 の行にきっかけ）、refreshFromSources の頭に expectLoad(.refresh)、
                                            expired（:117-125）に `events quiet 60s` の 1 行、:144 の注の直し
  Calendar/EventStoreModel.swift     変 (S)  update :265・delete :274 の写真モードの門の後に readAgainBeforeWrite（2 行）
  Sync/SyncTimeLog.swift             変 (Y)  予定の部屋（200）、空の pull のまとめ、log opened、return、trimmed
  Sync/CloudKitDatabase.swift        変 (Y)  accountStatus（:51-72）の時間を SyncTimeLog.accountChecked(seconds:) へ
  Support/AppDelegate.swift          変 (Y)  :30 の後に 1 行（isLive の時だけ 2 つを start）
  Views/CalendarRootScreen.swift     変 (U)  ☁ の前の askEventsForTap、manualSync の頭の guard、appear の attach、
                                            :1822 の前の expectLoad、handleSubmit の EventWrites、:4219 の Watch、
                                            :4258 の fingerToast、:2470 の後の EC、:1540 の onCancel と :1025 の
                                            .sheet(item:onDismiss:) の sheetClosed
  Views/SettingsScreen.swift         変 (U)  :579 を .disabled(syncingNow)、:586 の足しの一文、:753 の log opened
  Ink/InkTrace.swift                 変 (Z)  :15 の 64 → 256 だけ（tools/compat10/DATA_1_1.sha256 の 7 行目を同じ commit で）
  Ink/InkCanvasView.swift            変 (L74) 0k-59（L74 の後に足した）: 最初の倍率の後の入れ直し（scheduleRedrawAfterFirstZoom・
                                            redrawAfterFirstZoom）と applyPending の持ち越しの 1 行（DATA_1_1 の 1 行目を同じ commit で）
  Resources/Localizable.xcstrings    変 (X)  新しいキー 1（sync.footer.events）× 10 言語（L51 でお知らせの 8 を外した）
Tests/TegakiCalendarTests/           新 (各役) §5.4 の 8 クラス（project.yml:148-149 がフォルダごと入れる）。0k-59 の
                                            InkFirstDrawingTests.swift（L74。凍結でない）で 9 クラス
.github/workflows/build.yml          変 (C)  説明の字を移す（# N<k> の指し）→ r151 の配線（速い道の組に §5.4 の 8 クラスを名前で。
                                            0k-59 の後は InkFirstDrawingTests を足して 9）
                                            → 凍結の段 2 つ → 版
.github/workflows/duo.yml・ja-baseline.yml  変 (C)  'r151-duo*' と ja-baseline-ref-1.5.1.txt
docs/ci/BUILD_YML_NOTES.md           新 (C)  移した説明の字（## N1〜N175。元の字のまま）
tools/span/TESTS_1_4_5.sha256        新 (C)  12 行（9788e79 / f253227 の blob）
tools/span/TESTS_1_5.sha256          新 (C)  17 行（5b15f0f の blob。§5.1 に名前で並べた。LanguageUITests と
                                            KitChecks の EventDragChecks.swift を含む）
tools/l10n/ja-baseline-ref-1.5.1.txt 新 (C)  5b15f0f8952657430087ed7fc669df2917540e10
project.yml                          変 (C)  :23 MARKETING_VERSION "1.5.1"
docs/store/…（新機能の文 16・審査メモ）・docs/SUPPORT*.md・docs/PRIVACY*.md（公開の日の小さな直し）
                                     変・新 (W・X・R)  §7
docs/R1_5_1.md                       新 (リード)  記録
```

**変えないもの**:

- `Sync/SyncEngine.swift`（DATA_1_1 の 11 行目）、`Ink/InkLedger.swift`（2 行目）ほか DATA_1_1 の 1 行目と 7 行目のほかの 18 行。TegakiKit 全部（`FROZEN.sha256` 11 行、KitChecks 43,134）。（第 4 版までは `Ink/InkCanvasView.swift`（1 行目）もここにあった。L74 の後に 0k-59 で替えた。§4.4）
- `Sync/ForegroundPacer.swift`・`Sync/LeaveSender.swift`・`Sync/ManualSync.swift`（`ManualSync.run` の順と `tapAction` の表）。手書きの同期の門と時機は 1.4.5 のまま。
- `Views/EventDragController.swift`（効果の並びを断言するテストが多い。新しい `.trace` も効果も足さない。包みは `EventWriteWatch` で画面の側に置く）。
- `Calendar/EventKitService.swift`（O6 は今ある `facts(eventId:)` :308-312 を使う）。
- `Span/SpanSession.swift`・`Span/ScreenPaths.swift`（`revision` の数え方を替えないため、読み直しを足さない。0k-9）。
- `TegakiKit/Sources/Access/LegalLinks.swift`（L51 の後、アプリは日付つきのページを持たない。0k-24 は取りやめ）。

**画面の字で守られた所**（ソースの字を読むテスト。替えると落ちる。D1 の前に役が全部読む）:

- `SyncWiringTests` W1（:23-91）: `syncTapped` の switch の 4 つの枝。switch の頭は「`serverWaiting: ServerWait.notBefore() != nil) {`」で終わる最初の字。`manualSync(` は `syncTapped` の中に 1 回、`manualSync(fromTap: true)` はファイルに 1 回。`manualSync` は `ManualSync.run(save: saveNow, events: model.refreshFromSources, sync: sync, engineLive: SyncEngine.usesCloudKit, limit: ManualSync.limit,` と `guard fromTap, let shown =` を含み、ServerWait を含まない。`scenePhaseChanged` の順、`leaveSender.` は 3 回、`.onChange(of: scenePhase) { scenePhaseChanged() }` は 1 回。→ **新しい関数 `askEventsForTap()` は `) {` で終わる switch の字も `manualSync(` も含めない**。manualSync の頭の guard は上の字の前に置き、ServerWait を含めない。
- `SyncWiringTests` W2（:95-110）: `var onSyncNow: () async -> Void` 1 回、syncNow の頭と尾の字、`onSyncNow()` 1 回、`InkTraceSheet(text: InkTrace.text + "\n--- sync ---\n" + SyncTimeLog.text, onDone: { showTrace = false })` 1 回、syncSection の `Button(` 2 つと `HStack {` 2 つ。`.disabled` と footer は読まない。→ 足しの一文は `Button(` も `HStack {` も使わない。
- `ColorPanelWiringTests` :88-111: 決まった modifier の字（`.onChange(of: scenePhase) { scenePhaseChanged() }` ほか）がそれぞれちょうど 1 回、`scenePhaseChanged()` の中に色の板の字が無い（:99-109）。→ 段の変わり目の行は UIApplication の知らせで取り、SwiftUI の `.onChange(of: scenePhase)` を足さない（数えるのは字なので、足すと同じ字が 2 回になりうる）。
- `SettingsPageSectionTests` :134-137（凍結）: 設定の節の並び。→ 新しい Section を作らない。
- `WeekMemoSpanTests` :235、`ScreenPathsSpanTests` :1513、`SnapshotScaleTests` :25: `WeekLayoutInput(`・`SpanPlan(`・`SpanSession(`・`ZoomPolicy.bounds(`・`InkSnapshot.render(` の数を数える。→ 新しいファイルにこれらの字を書かない（注にも）。DATA_1_1 は 20 行のまま。
- `EventPressTests` :571-574: `64` は注の中だけ。→ InkTrace の 256 を読むテストは別のクラス（`InkTraceLimitTests`）で、`EventPress` の字に触れない。
- `LeaveSenderTests` K8（:580）: 裏へ行った時 `leave budget=` はちょうど 1 回。→ `bg budget=` は別の字で、`leave budget` は替えない。
- `EventRefreshTests` E1（:62）・E2（:81）・E4（:132）: 許可が無い・写真モードで events の行 0、`events refresh` がちょうど 1 行、観察者 60 秒、`events changed` の行の数。→ **テストのホストでは新しい観察者を作らない**（`EventFetchPacer.isLive`・`EventFetchLog` の live が偽）。E2 は `events refresh` の行を「ちょうど 1 行」と数えるので、`nextTrigger` が nil の時の字は今と同じ `events refresh`。
- `SyncTimeLogTests` T2（:41-49）: `limit == 100`、130 行書くと `text` の行がちょうど 100 行で、最初は「 line 30」・最後は「 line 129」→ 一般の部屋の 100 は替えない（予定の部屋を別に足す。0k-12）。**一般の部屋の印 `trimmed n=K` は、残した `launch` の行がある時だけ、その直後に置く**（T2 には `launch` の行が無いので、印は出ず、行は 100 のまま。§3.7）。T4（:68）: `pullLine(..., via: .poll) == "pull empty"`、12 回で「pull empty x12」で終わる、間に別の行で「pull empty x1」→ 0k-12 のまとめの字はこれを保つ。
- **ほかに `CalendarRootScreen.swift` の字を読む単体テスト 9 つ**（`grep -rln CalendarRootScreen.swift Tests` の 14 ファイルのうち上に無い物【事実】）: `OnePageRevealTests`、`ScreenEraseTests`、`ZoomFitWiringTests`（`currentFit`・`AppSettings.setZoomFit(` の数、:252-261）、`SpanGuideSeenSpanTests`（`guide.close()` 3・`guide.dismiss()` 3、:268・:274）、`HeaderTitleTests`、`PaletteMoveButtonTests`（`PaletteMoveButtonView(` 1・`paletteMoveButtonChose(` 2 ほか、:463-477）、`PageHeaderRoomTests`、`ScreenPathsMonthYearTests`（`focusOnToday(today)` 2・`paths.todayFocus(` 1 ほか、:1339-1360）、`PencilPhoneTests`（`allowFinger: allowFingerBinding,` 2、:192）。U は D1 の前にこれらも全部読み、新しい字にこれらの数える字を書かない。**D1 の関門**: ソースの字を読むテスト（この節の全部）の数が D0 と同じで、全部緑（1.5 の D1c と同じ形）。

### 2.1 接点

```swift
// Calendar/EventFetchPacer.swift（新）
/// 1.6 の EventSource の RefreshTrigger（GOOGLE_SYNC_STUDY §4.1）と同じ語。follow5・follow15 だけ足す。
enum EventFetchTrigger: String { case launch, active, follow5, follow15, poll, write, tap, now }

@MainActor protocol EventSourceAsking: AnyObject {
    var canAskSources: Bool { get }   // status.canRead && !ScreenshotMode.isActive
    func askSources()                 // service.store.refreshSourcesIfNecessary() だけ。reload は呼ばない
}
extension EventStoreModel: EventSourceAsking { … }

@MainActor final class EventFetchPacer {
    /// 写真モードでもテストのホストでもない時だけ真。--no-icloud は見ない（予定は iCloud の手書きと別）。
    static var isLive: Bool { !ScreenshotMode.isActive && !SyncEngine.isTestHost }
    static let shared = EventFetchPacer(live: isLive, power: .live, clock: Date.init,
                                        sleep: { try? await Task.sleep(for: .seconds($0)) })
    struct Timing { var followUps: [TimeInterval] = [5, 15]; var poll: TimeInterval = 60
                    var writeDelay: TimeInterval = 2; var spacing: TimeInterval = 3 }
    init(live: Bool, power: PowerState, clock: @escaping () -> Date,
         sleep: @escaping @MainActor (TimeInterval) async -> Void, timing: Timing = Timing(),
         isMac: Bool = ProcessInfo.processInfo.isiOSAppOnMac, log: EventFetchLog? = nil)
    func start(center: NotificationCenter = .default)   // didBecomeActive・willResignActive を聞く（live の時だけ）。
                                                         // .EKEventStoreChanged は聞かない（頼み → 知らせ → 頼み の輪を作らない）
    func attach(_ target: EventSourceAsking)             // 画面の appear から。弱い参照で持ち、2 回目は相手を置き換えるだけ
                                                         // （画面が作り直された時。launch はもう済んでいれば頼まない）
    func wrote()                                         // 自分の書き込みが返った後
    func tapped(_ action: SyncTapAction, status: SyncStatus, running: Bool, ask: () -> Void)
    func manual(fromTap: Bool, status: SyncStatus, askOnly: () -> Void) -> Bool
    nonisolated static func tapAsksEvents(_ action: SyncTapAction) -> Bool   // .syncNow だけ偽（run の events() が頼む）
    func settle() async                                  // テスト用: 待ちの仕事が全部終わるまで
}

/// シートの書き込み: expectLoad(.write) → body → 返ったら `event write` の行と wrote()（作る時は InkTrace の ECs も）。
enum EventWrites {
    enum Sheet { case create, edit, delete }
    /// 源の種類は body の前に読む（作る・変える時は draft の calendarId、消す時は eventId の予定のカレンダー）。
    @MainActor static func sheet(_ op: Sheet, calendarId: String?, eventId: String?, model: EventStoreModel,
                                 _ body: () throws -> Void) throws
}

/// 指の書き込み（move・duplicate・delete・restore）: EventDragModel を包み、前に expectLoad(.write)、
/// 投げずに返った時だけ fingerWrote(calendarId:)。EventDragController は替えない（:414 の `var model` に入れるだけ）。
/// calendarId の取り方: move は `expected.calendarId`（EventFacts の欄）、duplicate は返った `written.calendarId`、
/// delete は inner.delete の**前に** `inner.sourceKind(eventId:)` で種類を読む（delete の後は fetched から消える、
/// `EventKitService.swift:229`）。
@MainActor final class EventWriteWatch: EventDragModel { init(_ inner: EventStoreModel) … }

// Calendar/EventFetchLog.swift（新）
@MainActor final class EventFetchLog {
    static let shared = EventFetchLog(live: EventFetchPacer.isLive, enabled: { SyncTimeLog.isEnabled }, clock: Date.init)
    enum LoadTrigger: String { case active, changed, refresh, write }
    enum WriteOp: String { case create, edit, move, resize, duplicate, delete, undo }
    func start(center: NotificationCenter = .default)  // .EKEventStoreChanged（前面・裏）と UIApplication の 4 つの知らせ。
                                                       // live かつ記録が有効な時だけ観察者を作る
    func attach(_ model: EventStoreModel)              // model.$revision を聞き、札がある時だけ load の行。2 回目は
                                                       // 購読を取り替える（弱い参照）
    func expectLoad(_ trigger: LoadTrigger)            // 札。3 秒で消える
    func tap(_ action: SyncTapAction, status: SyncStatus, running: Bool)
    func nowOnly(_ status: SyncStatus)                 // now events localOnly|mismatch|syncing
    func wrote(_ op: WriteOp, kind: EventSourceCensus.SourceKind)
    func fingerToast(_ notice: EventDragNotice)        // トーストの種類 → event write の行と InkTrace の印
    static func sheetClosed(_ mode: EventEditorMode?)  // ECx（作る画面を保存せず閉じた。EC の札がある時だけ 1 回。
                                                       // onDismiss からは nil で呼ぶ）
    func calendarHealth(_ model: EventStoreModel)      // cals の行（起動と戻りの後の最初の札つきの読み直しで）。
                                                       // 中身は下の純粋な health(…) に渡すだけ
    nonisolated static func health(calendarIds: [String], writableIds: Set<String>, hidden: [String],
                                   storedDefault: String?) -> String   // 値だけ。テストはこれに当てる
}

// Calendar/EventSourceCensus.swift（新）。EKSource には公開の init が無く、calendarItemExternalIdentifier・
// calendarIdentifier は読み取りだけで、テストのホストには許可が無い（店は空）。だから**数え方は値だけの純粋な関数**に置き、
// EventKit を読む包み（samples(store:)・googleExternal(events:)）は 1〜2 行の薄さにする。テストは純粋な関数に当てる。
enum EventSourceCensus {
    enum SourceKind: String { case icloud, caldavOther = "caldav-other", exchange, local, subscribed, birthdays, unknown }
    struct SourceSample { var kind: SourceKind; var titleHasAt: Bool; var subscribed: Int; var unsubscribed: Int }
    nonisolated static func kind(type: EKSourceType, title: String) -> SourceKind          // 値だけ
    nonisolated static func sample(type: EKSourceType, title: String, subscribed: Int, unsubscribed: Int) -> SourceSample
                                                                    // 題はここで @ の有無だけにし、捨てる
    nonisolated static func googleExternal(ids: [String?]) -> (google: Int, all: Int)     // 末尾 `@google.com` だけ見る
    static func samples(store: EKEventStore) -> [SourceSample]     // 包み: store.sources を sample(…) に渡すだけ
    static func googleExternal(events: [EKEvent]) -> (google: Int, all: Int)   // 包み: ids に直して渡すだけ
    nonisolated static func lines(_ samples: [SourceSample], external: (google: Int, all: Int)) -> [String]
}
extension EventStoreModel {
    func sourceKind(calendarId: String?) -> EventSourceCensus.SourceKind
    func sourceKind(eventId: String) -> EventSourceCensus.SourceKind   // 読み直しの写し（fetched）のカレンダーから
}

// Calendar/EventSheetCheck.swift（新。O6）
extension EventStoreModel {
    nonisolated static func requireFresh(_ fresh: EventFacts?) throws   // nil → EventWriteError.eventNotFound
    func readAgainBeforeWrite(eventId: String) throws { try Self.requireFresh(service.facts(eventId: eventId)) }
}

// Sync/SyncTimeLog.swift（足し）
static let eventLimit = 200                                    // 予定の部屋。一般の部屋の limit = 100 はそのまま
static func noteEvent(_ token: String)                         // note と同じ。部屋は append の中で頭の字が決める
                                                               // （events・event・src・ext・cals → 予定の部屋）。だから
                                                               // EventRefresh.run・ChangeWatch の `events …` も予定の部屋へ
static func noteLogOpened()                                    // log opened
static func accountChecked(seconds: TimeInterval)              // return acct の前半
static func markReturn()                                       // 戻りの始まり（active）
```

---

## 3. しくみ

### 3.0 共通の決まり

- **live**: `EventFetchPacer.isLive` ＝ 写真モードでない（`Support/ScreenshotMode.swift` の `isActive`）かつ XCTest のホストでない（`Sync/SyncEngine.swift:33-40` の `isTestHost`）。`--no-icloud` は見ない（予定は EventKit で、手書きの iCloud と別。0k-40）。live でない時、ペーサーと記録は**観察者も時計も作らず、行も書かない**。`tapped`・`manual` の分かれ（どの結果で頼むか）は live でも同じで、頼む閉包（`model.refreshFromSources`）は今の門（`EventRefresh.swift:33` の `canRead`・`screenshot`）をそのまま持つ。【事実】UI テストは全部 `--screenshot-mode` で起動する（`Tests/TegakiCalendarUITests` で `launchArguments` を書く 29 行のどのファイルにも `--screenshot-mode` があり、行の末が `[` の 14 か所も次の 3 行以内に `--screenshot-mode` がある）。だから UI テストでペーサーは動かない。
- **記録の行**は、`SyncTimeLog.isEnabled`（`Support/AppDelegate.swift:29` の `enable(InkTrace.isAvailable)`。TestFlight と審査の版だけ）かつ live の時だけ書く。App Store の版では行の字も作らない。行は ASCII（`SyncTimeLog.swift:247-248` が ASCII のほかを `?` にする）で、**数と相対の秒だけ**。予定やカレンダーの ID・題・源の題・メールアドレス・日付は書かない（`SyncTimeLog.swift:8-9` の決まり）。カレンダーの源は番号（`src#i`）。
- 時計と待ちは注入（`clock`・`sleep`）。テストは `SyncClockStandIn`・`PowerStandIn`（`Tests/TegakiCalendarTests/SyncStandIns.swift`）、`ParkedSleepStandIn`（`ManualSyncTests.swift:388`）を使い、本物の秒を待たない。
- `@MainActor`。知らせの閉包は `ForegroundPacer.onMain`（`Sync/ForegroundPacer.swift:371-379`）と同じ形で main へ渡す。

### 3.1 ☁（雲のボタン）は毎回ちょうど 1 回、予定を頼む（範囲 1）

**今【事実】**: `syncTapped`（`Views/CalendarRootScreen.swift:3259-3272`）は `ManualSync.tapAction`（`Sync/ManualSync.swift:36-53`）で 4 つに分かれる。`.syncNow` だけが `manualSync(fromTap: true)` → `ManualSync.run`（:87-109）の `events()`（:93、＝ `model.refreshFromSources`）で予定を頼む。`.openSettings`（`.localOnly`・`.accountMismatch`）・`.showStatus`（サーバの待て）・`.ignore`（☁ か「今すぐ同期」の同期が走っている、またはペーサーでない `.syncing`）では**頼まない**。どの結果も記録に行を書かない。

**1.5.1 で**:

- `syncTapped` の 1 行目（switch の前）に `askEventsForTap()` を置く。switch とその頭の字は 1 字も替えない（W1）。
- `askEventsForTap()` は `syncTapped` と `manualSync` より**下**に書く（W1 が「最初に」探す字に先に当たらないように）。中身: `let action = ManualSync.tapAction(status: sync.snapshot.status, running: ManualSync.isRunning, pacerRound: ForegroundPacer.shared.roundRunning, serverWaiting: ServerWait.notBefore() != nil)`（行は `)` で終え、後ろに ` {` を置かない）→ `EventFetchPacer.shared.tapped(action, status: sync.snapshot.status, running: ManualSync.isRunning, ask: model.refreshFromSources)`。この関数に `manualSync(` と switch を書かない。
- `tapped` の働き（順に）: (1) 記録が有効なら tap の行（下）。(2) `EventRefresh.nextTrigger = .tap`、poll の時計を今から数え直す（§3.3）。(3) `tapAsksEvents(action)` が真（`.openSettings`・`.showStatus`・`.ignore`）なら `ask()` を 1 回。`.syncNow` は呼ばない（`ManualSync.run` の `events()` が 1 回呼ぶ）。→ **どの結果でも、頼むのはちょうど 1 回**。3 秒のまとめ（§3.4）はかけない。
  - **例外（受け入れる）**: `askEventsForTap` と switch は `tapAction` を 2 回求める。`ServerWait.notBefore()` は時刻で答えが替わる（`Sync/ServerWait.swift:30-31`）ので、サーバの待ちがちょうど切れるその瞬間に 2 つの答えが食い違うと、頼みが 0 回か 2 回になりうる。W1 が switch の頭の字を固めているので、1 回の答えを渡す形には直せない。害は小さい（次の頼みは遅くとも 60 秒の poll）ので受け入れ、テストは時刻を止めた立て役で「ちょうど 1 回」を見る。
- `refreshFromSources`（`EventRefresh.swift:145-149`）の働き（頼む → 読み直す → 60 秒の見張り（ChangeWatch））は 1.4.5 のまま。足すのは頭の `EventFetchLog.shared.expectLoad(.refresh)` の 1 行だけ（札を立てるだけで、働きは替えない）。☁ の道の読み直しは今の働きで、0k-9（自動の頼みは読み直さない）の外。
- tap の行:

| `tapAction` の結果 | 状態 | 行 |
| --- | --- | --- |
| `.syncNow` | — | `tap sync` |
| `.ignore` | `running`（☁ か「今すぐ同期」が走っている） | `tap ignore running` |
| `.ignore` | `.syncing` でペーサーの 1 周でない | `tap ignore syncing` |
| `.showStatus` | サーバの待て | `tap status wait` |
| `.openSettings` | `.localOnly` | `tap settings localOnly` |
| `.openSettings` | `.accountMismatch` | `tap settings mismatch` |

- `EventRefresh.run`（:32-39）: 頭（門の前）で `let t = nextTrigger; nextTrigger = nil` を取り、:34 の行を `"events refresh" + (t.map { " \($0.rawValue)" } ?? "")` にする（nil なら今と同じ `events refresh`。E2）。`refreshFromSources` は `EventFetchLog.shared.expectLoad(.refresh)` を呼んでから `EventRefresh.run` を呼ぶ。:144 の注「Never on a return to the foreground」は「自動の頼みは `EventFetchPacer`（読み直さない）」に直す。

### 3.2 「今すぐ同期」は押せる時を広げ、できない状態では予定だけを頼む（範囲 1）

**今【事実】**: `SettingsScreen.canSyncNow`（`Views/SettingsScreen.swift:233-238`）は `.localOnly`・`.accountMismatch`・`.syncing` で偽で、ボタンは `.disabled(!Self.canSyncNow(status) || syncingNow)`（:579）。押せる時は `onSyncNow`（`CalendarRootScreen.swift:1213`）→ `manualSync(fromTap: false)`（:3277-3283）→ `ManualSync.run` の `events()`。

**1.5.1 で**:

- :579 を `.disabled(syncingNow)` にする（`canSyncNow` は残す。読むテストは無い【事実: `grep -rn canSyncNow Tests` 0 件】）。
- `manualSync` の頭（`let outcome =` の前）に `guard EventFetchPacer.shared.manual(fromTap: fromTap, status: sync.snapshot.status, askOnly: model.refreshFromSources) else { return }` を 1 行置く。W1 の字（`ManualSync.run(save: saveNow, events: model.refreshFromSources, …`・`guard fromTap, let shown =`）はそのまま、ServerWait は書かない。
- `manual` の働き:
  - `fromTap == true` → 何も書かず真を返す（☁ の道は `tapped` が済ませた）。
  - `fromTap == false` で状態が `.localOnly`・`.accountMismatch`・`.syncing` → 行 `now events localOnly` ／ `now events mismatch` ／ `now events syncing`、`nextTrigger = .now`、poll の時計を数え直し、`askOnly()` を 1 回、**偽**を返す（手書きの同期は始めない。スピナーは `syncNow`（:592-604）の `syncingNow` の間だけで、`onSyncNow` がすぐ返っても、今の決まりで 1 秒は出る（:597-601）。替えない）。
  - それ以外 → 行 `now sync`、`nextTrigger = .now`、poll の時計を数え直し、真（`ManualSync.run` の `events()` が 1 回頼む）。
- `.accountMismatch` の時に「今すぐ同期」を押しても、アカウントの解決のボタン（:580-582）は今のまま出る。

### 3.3 自動で頼む時機（範囲 2）

**今【事実】**: 自動で予定を頼む所は無い。`.EKEventStoreChanged` は `EventStoreModel` が 1 秒まとめて `reload()`（`Calendar/EventStoreModel.swift:96-101`）。前面に戻ると画面が `model.refreshStatus()`（`CalendarRootScreen.swift:1820`）と `model.reload()`（:1822）を呼ぶが、iOS には頼まない。

**1.5.1 で**（live の時だけ。`EventFetchPacer`）:

| きっかけ | いつ | 門 | 行 |
| --- | --- | --- | --- |
| `launch` | 最初の `didBecomeActive` と `attach` の**両方**がそろった時に 1 回（順はどちらでも） | 前面・`canAskSources` | `events refresh launch` |
| `active` | 2 回目からの `didBecomeActive` ごと、すぐ | 前面・`canAskSources`・3 秒のまとめ | `events refresh active` |
| `follow5`・`follow15` | `didBecomeActive`（launch の時は launch の頼みの時）から数えて 5 秒後と 15 秒後。すぐの `active` の頼みが 3 秒のまとめで落ちた時（`events skip active recent`）も、同じく `didBecomeActive` から数えて置く | 前面（同じ世代）・`canAskSources`・3 秒のまとめ。**電力と Mac の門はかけない** | `events refresh follow5` ／ `follow15` |
| `poll` | 最後の頼み（どのきっかけでも）から 60 秒。次の時刻は **`min(今+60, max(今+1, 最後の頼み+60))`**（端末の時計が戻っても 60 秒より先へ眠らない。手書きのペーサーの P16、`Sync/ForegroundPacer.swift:255-261`）。**門で落とした tick は 60 秒眠る**（落とした tick は最後の頼みを進めないので、そのままでは毎秒起きる。同じく P15、:248-250） | 前面・`canAskSources`・低電力モードでない・`hot()` でない（`ProcessInfo.thermalState` が `.serious` 以上でない。`Sync/PowerState.swift:12-22`）。**Mac（`isiOSAppOnMac`）では poll の時計を作らない**（手書きのペーサーの :135 と同じ） | `events refresh poll`（続くと 1 行にまとめる、§3.5） |
| `write` | 自分の書き込み（シート・指）が返った 2 秒後に 1 回（続けて書けば最後から 2 秒）。最後の頼みから 3 秒たっていなければ `最後の頼み+3` まで待つ。待ちは 1 つだけ | 前面・`canAskSources`。電力の門はかけない | `events refresh write` |
| `tap`・`now` | §3.1・§3.2 | 3 秒のまとめをかけない | `events refresh tap` ／ `now` |

- `tap`・`now` も含め、**どの頼みの後も poll の時計は 60 秒から数え直す**。
- 回線・省データの門はかけない（頼むだけで、取りに行くかは iOS が決める。【推定】`refreshSourcesIfNecessary()` はオフラインでも軽い）。手書きのペーサーは省データモードで定期の取得を止める（`Sync/ForegroundPacer.swift:202` の門 4・5）が、予定の poll は止めない。iOS が省データモードでアカウントの取得を控えるかは【未確認】（§12.1 の 17）。D3 の記録で省データモードの間の `events refresh poll` と `events changed` を見て、iOS が取りに行っていれば次の版の前に門を足すかを決める（0k-8）。
- **頼みと知らせの輪は作らない**: ペーサーは `.EKEventStoreChanged` も `revision` も聞かない（記録の `EventFetchLog` は聞くが、書くだけで頼まない）。だから 頼み → 知らせ → 読み直し → 頼み の輪は起きない。テスト `testStoreChangesNeverAsk` と変異 MQ18 で固める。ただし iOS が頼みのたびに（中身が替わらなくても）`.EKEventStoreChanged` を出すなら、60 秒の poll・戻りの 3 回・write がそのまま読み直しになる（§3.12、§12.1 の 16）。
- `willResignActive` で世代を進め、時計・追いかけ・待ちの write を全部捨てる。裏では何も頼まない。
- `canAskSources` が偽（許可が無い・写真モード）の時は頼まない。`launch`・`active`・`follow5`・`follow15`・`write` は行 `events skip <きっかけ> noread`、3 秒のまとめで落とした時は `events skip <きっかけ> recent`。`poll` は落としても行を書かない（1 分ごとに行が増えるため）。落とした `poll` の tick は 60 秒眠る（上の表）。
- `attach` より前の `didBecomeActive` では `launch` を待たせ、`attach` の時に頼む。画面が無い間（オンボーディングの前など）の 2 回目からの `active` は頼まない。
- 画面が作り直された時（裏で scene が外れて戻るなど、新しい `@StateObject` の model で `appear` がまた走る）は、`attach` が相手を置き換え（弱い参照）、記録の `$revision` の購読も取り替える。`launch` はもう済んでいれば頼まない。
- iPad のマルチタスク（Stage Manager・ほかの窓）で、見えていても `inactive` の間は poll も追いかけも止まる（`willResignActive` で世代が進む）。受け入れ、確かめ表は全画面で見る（§9 の準備、§12.1 の 18）。
- 頼む中身は `EventSourceAsking.askSources()` ＝ `service.store.refreshSourcesIfNecessary()` だけ。**`reload()` も ChangeWatch も呼ばない**（0k-9）。`events refresh <きっかけ>` の行はペーサーが自分で書く（`SyncTimeLog.noteEvent`。`EventRefresh.run` は通らない）。予定が届けば `.EKEventStoreChanged` → 1 秒まとめの `reload()`（:96-101）で画面に出る。
- 手書きのペーサー（`ForegroundPacer`、`AppDelegate.swift:30`）とは別のもので、互いを見ない。手書きの 30・60 秒の時計と予定の 60 秒の時計は別に動く。

**配線**:

- `AppDelegate.swift:30` の後に `if EventFetchPacer.isLive { EventFetchPacer.shared.start(); EventFetchLog.shared.start() }`。
- 画面の `appear`（`CalendarRootScreen.swift:1636-1788`）の :1691 の後に `EventFetchPacer.shared.attach(model); EventFetchLog.shared.attach(model)`（appear の中で 1 回）。
- `scenePhaseChanged` の `.active` の枝の :1822（`model.reload()`）の前に `EventFetchLog.shared.expectLoad(.active)`。scenePhase の見張りは足さない（ColorPanelWiringTests）。
- シートの書き込み（`handleSubmit` :2511-2551）: :2522 の `try model.create(draft)` を `try EventWrites.sheet(.create, calendarId: draft.calendarId, eventId: nil, model: model) { try model.create(draft) }`、:2534 の update を `.edit`（`calendarId: draft.calendarId, eventId: eventId`）、:2547 の delete を `.delete`（`calendarId: nil, eventId: eventId`。消す前に種類を読む）で包む。`EventWrites.sheet` は `expectLoad(.write)` → body → 投げずに返った時だけ `event write create|edit|delete kind=…` の行と `EventFetchPacer.shared.wrote()`（作る時は InkTrace の `ECs` も）。投げた時は何も書かず、そのまま投げ直す（今のエラーの出し方は替えない）。
- 指の書き込み: `eventAppear` の :4219 を `eventDrag.model = EventWriteWatch(model)` にする。`EventWriteWatch` は `move`・`duplicate`・`delete` の前に `expectLoad(.write)`、投げずに返った時だけ `fingerWrote(calendarId:)`（`wrote()` と、最後に書いた源の種類を覚える）。`facts`・`find`・`revision` はそのまま中へ渡す。投げた時は何もしない。
- 指のトースト: :4258 の `.toast(let notice, let undo)` の枝の頭に `EventFetchLog.shared.fingerToast(notice)`。トーストは書き込みが返った後だけ出る（`EventDragController.swift:902`・:1131・:1197・:1317）ので、`.moved`→`event write move`、`.resized`→`resize`、`.duplicated`→`duplicate`、`.deleted`→`delete`、`.undone`→`undo`（kind は `EventWriteWatch` が覚えた物、無ければ `unknown`）。断りのトーストは行を書かず印だけ（§3.6）。

### 3.4 まとめ（範囲 2・3）

- 3 秒のまとめ: `tap`・`now` のほかは、最後の頼みから 3 秒以内なら頼まない（`write` だけは落とさず `最後の頼み+3` まで待つ）。
- 同時に走る頼みは 1 つ、次に待つのは 1 つ（`refreshSourcesIfNecessary()` は同期の呼び出しですぐ返る【推定】ので、実際に重なるのは `write` の待ちだけ）。
- `events changed` の行は 1 秒以内に続いた知らせを 1 行にまとめ、数を `n=K` で書く（§3.5）。☁ と「今すぐ同期」の道では、1 つの知らせで `events changed` の行が 2 つ出る（ChangeWatch の `events changed +Ns` と、`EventFetchLog` の `events changed fg …`）。字の形が違うので読み分けられる（E4 が数えるのは前者の形だけ）。

### 3.5 記録の行（範囲 3・5。plan-additions.txt の 14 項目）

| # | plan-additions の項目 | 1.5.1 の行（ASCII） | いつ |
| --- | --- | --- | --- |
| 1 | 取りに行きを手書きの門から切り離す | （§3.1・§3.2 の働き） | — |
| 2 | ☁ の結果を全部 | `tap sync` ほか（§3.1 の表） | ☁ のたび |
| 3 | `.EKEventStoreChanged` を全部 | `events changed fg\|bg +R refresh +A active +W write [n=K] [after <きっかけ>]`（R・A・W は最後の頼み・最後の active・最後の自分の書き込みからの秒。無ければ `-`。`after` は最後の頼みのきっかけ） | 知らせのたび（1 秒以内はまとめる）。前面と裏の両方。`EventFetchLog` の自分の観察者で、ChangeWatch とは別（E4 が数えるのは ChangeWatch の行だけ） |
| 4 | 読み直しの結果（札は、戻り（:1822 の前）・`EventFetchLog` が知らせを聞いた時（`changed`）・`refreshFromSources`（`refresh`）・書き込みの前（`write`）が立てる） | `events load active\|changed\|refresh\|write n=N +a -r`（N は今の予定の数、+a・-r は前の読み直しとの `LayoutEvent.id` の差。ページの鍵（種類・focus・週の始まり）が前と違う時は `+a -r` を書かず `page` と書く） | `model.$revision` が進んだ時、3 秒以内の札（`expectLoad`）がある時だけ。札の無い読み直しは書かない |
| 5 | 源の種類ごとの数（題は書かない） | `src icloud=I caldav-other=C exchange=E local=L subscribed=S birthdays=B`（見えるカレンダーの数） | 起動と戻るたび。**`attach` の時・戻りの知らせの時ではなく、その後の最初の札つきの読み直し（`$revision` が進み、札 `active`・`changed`・`refresh` がある時）で書く**（attach は :1691 の後で、最初の `show(kind:focus:)` は :1707 なので、attach の時は `model.calendars` も events も空。戻りの知らせも :1822 の読み直しより先に来うる）。前と字が同じなら書かない |
| 6 | 頼みごとの行・静かな 60 秒・まとめ | `events refresh <きっかけ>`、`events skip <きっかけ> noread\|recent`、`events quiet 60s`（ChangeWatch が 60 秒で何も聞かずに外れた時。`EventRefresh.swift:117-125`。ChangeWatch は ☁ と「今すぐ同期」の道（`EventRefresh.run`）でだけ動く） | §3.3 |
| 7 | 自分の書き込みと InkTrace の印 | `event write create\|edit\|move\|resize\|duplicate\|delete\|undo kind=icloud\|caldav-other\|exchange\|local\|subscribed\|birthdays\|unknown` | 書き込みが返った後 |
| 8 | 空の pull のまとめ | `[4379.5..4425.0] pull empty x2 via poll`（同じきっかけだけをまとめ、最初と最後の時刻）。きっかけの無い時は今の字 `pull empty`、まとめると `[a..b] pull empty x12` | §3.7 |
| 9 | 2 台の間の目印 | `log opened`（「記録」を開いた時。コピーした時刻は本人の端末の時計で、表の行 17 で書き添えていただく） | 設定 › 情報 の「バージョン」の長押し（`SettingsScreen.swift:753`） |
| 10 | 上限を上げる | 予定の部屋 200、InkTrace 256、最初の `launch` の行を残す、`events trimmed n=K`・`trimmed n=K` | §3.7・§3.8 |
| 11 | 戻りの遅れを分ける | (a) `return acct 0.4s pull 1.2s`（アカウントの確かめ（`accountStatus()` と、続けて呼ぶ `userRecordName()` の時間の和。`Sync/CloudKitDatabase.swift:51-72`、`SyncEngine.swift:598-636`）と最初の pull の秒）。(b) `first page +Zs`（active から最初のキャンバスの attach まで）は **SyncTimeLog の行にしない**: attach の印 `A:<kind>` を書くのは凍結の `InkCanvasView.swift:813`（DATA_1_1 の 1 行目）なので、足す所が無い。代わりに `didBecomeActive` で InkTrace に `PA` の印を置き（§3.6）、記録の読みで「`PA` の後の最初の `A:` までの ms」を Z とする（0k-13） | (a) 戻るたびに 1 回（戻りの後 60 秒のうちに pull が来なければ書かない）。(b) 記録を読む時 |
| 12 | 段の変わり目 | `phase active\|inactive\|background\|foreground`、`bg budget=29.9s`（裏へ入った時の `backgroundTimeRemaining`。有限でなければ `max`） | UIApplication の `didBecomeActive`・`willResignActive`・`didEnterBackground`・`willEnterForeground`。`leave budget` は替えない（K8） |
| 13 | カレンダーの ID の健やかさ | `cals visible=N writable=M hidden=H hiddenStale=S defaultFallback=yes\|no`（hiddenStale は `hiddenCalendarIds` のうち今のカレンダーに無い数。defaultFallback は保存した `defaultCalendarId` が書けるカレンダーに無く、iOS の既定か最初のカレンダーへ落ちた時 yes。`Persistence/AppSettings.swift:29`・:46、`EventStoreModel.swift:238-245`） | 起動と戻るたび。5 と同じく、その後の最初の札つきの読み直しで書く（前と字が同じなら書かない） |
| 14 | 受け入れの物差し | iCloud: ☁ を押さずに数秒で `events changed` → `events load changed`。Google: 目標を置かない（`refreshSourcesIfNecessary` は頼みで、iOS が決める） | 確かめ表の行 4〜8・11 と、行 17 の記録の読み |

- 範囲 5 の Google の形の数（同じ時に、源の行の後）: `src caldav=K`（iCloud でない CalDAV の源の数）、源ごとに `src#i caldav sub=a unsub=b at=yes|no icloud=yes|no`（i は `store.sources` の CalDAV の源の並びの番号、a・b はその源の購読の／購読でないカレンダーの数、at は源の題に `@` があるか）、`ext google k/n`（今のページの予定 n のうち `calendarItemExternalIdentifier` が `@google.com` で終わる数 k）。源の題と外の ID は読んで、`@` の有無と末尾の一致だけを残してすぐ捨てる。
- 源の種類: `.calDAV` か `.mobileMe` で題が「iCloud」→ `icloud`、ほかの `.calDAV` → `caldav-other`、`.exchange`・`.local`・`.subscribed`・`.birthdays` はそのまま、ほか → `unknown`。
- 戻りの行: `markReturn()` を `didBecomeActive` で、`accountChecked(seconds:)` を `CloudKitDatabase.accountStatus()` と `userRecordName()`（`Sync/CloudKitDatabase.swift:51-72`。遅いのは `userRecordID` の方の見込み）のそれぞれの前後の差で足し、最初の pull の行が来た時に `return acct X pull Y` を 1 行。戻りの後 **60 秒**のうちに pull が来なければ書かずに捨てる（次の戻りと混ぜない）。
- 部屋の振り分けは `append` の中で頭の字が決める（§2.1 の `noteEvent`）。`[a..b] events refresh poll xN` のまとめは**予定の部屋の中で**、間に予定の部屋の別の行が入れば切る（一般の部屋の行では切らない）。`text` で 2 つの部屋を混ぜる時は時刻の順、時刻が同じなら書いた順（通し番号）。

### 3.6 InkTrace の印（範囲 3 の 7）

| 印 | いつ | 書く所 |
| --- | --- | --- |
| `EC` | 作る画面を開いた（「＋予定」・長押し・「ここに予定を作る」） | `openCreate` の :2470（`editor =`）の後 |
| `ECs` | 作る画面で保存し、書き込みが返った | `EventWrites.sheet(.create, …)` |
| `ECx` | 作る画面を保存せずに閉じた（キャンセル・下へはらう） | **2 か所の両方に置く**: :1540 の `onCancel: { EventFetchLog.sheetClosed(request.mode); editor = nil }`（「キャンセル」のボタンは `onCancel` を呼ぶ。`Views/EventEditorSheet.swift:225`。`onSubmit(.cancel)` は呼ばない）と、:1025 を `.sheet(item: $editor, onDismiss: { EventFetchLog.sheetClosed(nil) })` にした onDismiss（下へはらって閉じた時はどちらの閉包も呼ばれないので、ここで拾う）。**作る画面 1 つにつき 1 回だけ**（`EC` で札を立て、`ECs` か `ECx` で倒す。札が無ければ書かない。保存で閉じた時は `ECs` が先に倒すので書かない）。`.sheet(item:` の字を読むテストは無い【事実: `grep -rn 'sheet(item' Tests` 0 件】 |
| `ETm`・`ETr`・`ETx`・`ETd`・`ETu` | 指のトースト「移動」「時間を変えました」「複製」「削除」「元に戻しました」 | `fingerToast` |
| `ETe`・`ETc`・`ETv`・`ETf` | 「ほかの所で…変更しませんでした」「この予定は変更できません」「編集画面で変えてください」、書き込みの失敗 | `fingerToast` |
| `LOG` | 「記録」を開いた | `SettingsScreen.swift:753` |
| `PA` | `didBecomeActive`（InkTrace と同期の記録を並べるため。項目 11 の `first page` は `PA` から次の `A:` までの ms で読む） | `EventFetchLog` |

- 断りのメニューの読み方: `ETc` か `ETv` の後に `EHx` も `EC` も来ない → メニューを見て閉じた。
- 今ある印（`EL`・`EW`・`EX`・`EHx`・`EP*`・`ES*`・`A:`）は替えない。`EventDragController` に `.trace` を足さない。

### 3.7 記録の部屋（範囲 3 の 8・10）

**今【事実】**: `SyncTimeLog.limit = 100`（:22）で、超えると古い方から捨てる（:256-258）。空の pull は `pull empty` が続いた時だけ 1 行にまとめ（:249-251）、`via` を落とす（:115-117）。

**1.5.1 で**:

- 一般の部屋は 100 のまま（T2）。予定の行（`events`・`event`・`src`・`ext`・`cals` で始まる行）は **予定の部屋 200**（`eventLimit`）に入る。`text`（:82-84）は 2 つの部屋を時刻の順に混ぜて出す。
- 予定の部屋が捨てた時は、その位置に `events trimmed n=K`（K は捨てた数の合計）を 1 行（部屋の外に持つ印で、部屋の 200 には数えない）。
- 一般の部屋が捨てた時は、捨てる行が**最初の `launch` の行**（`ForegroundPacer.start` の `SyncTimeLog.trigger(.launch, note: "launch")`、`Sync/ForegroundPacer.swift:119`）なら、それを部屋の外に残す。**一般の部屋の印 `trimmed n=K` は、残した `launch` の行がある時だけ、その直後に置く**（`text` では `launch` の行・`trimmed n=K`・部屋の 100 行の順）。残した `launch` の行が無ければ、一般の部屋には印を書かない（今と同じく黙って捨てる）。わけ: 凍結の T2（`SyncTimeLogTests.swift:41-49`）は `launch` の行なしで 130 行を書き、`text` の行がちょうど 100 で最初が「 line 30」であることを見る。印を部屋の外に足せば 101 行、中に入れれば最初の行が替わって、T2 が落ちる。`testTheFirstLaunchLineStaysWhenTrimmed`（MJ8）はこの決まりの中で、`launch` の行の後に 130 行を書き、102 行（`launch`・`trimmed n=30`・100 行。K は残した `launch` の行を数えない、本当に捨てた数）を見る。
- 空の pull のまとめ: 同じ字（きっかけを含む）で `pull empty` で始まる時だけまとめ、最初と最後の時刻を `[a..b]` で出す。きっかけをまたいではまとめない。T4 の字（`pull empty`・`pull empty x12`・間に別の行で `pull empty x1`）は保つ。
- `poll` の頼みが続いた時は `[a..b] events refresh poll x12` に 1 行でまとめる（予定の部屋のほかの行が間に入れば切る。一般の部屋の行では切らない）。
- `resetForTests`（:88-90）は 2 つの部屋と残した `launch` の行を全部空にする。

### 3.8 InkTrace の上限（範囲 8）

**今【事実】**: `InkTrace.limit = 64`（`Ink/InkTrace.swift:15`）。1.5 の本人の記録で、71 秒の訪問がまるごと押し出された（plan-additions の「Buffers too small」）。`InkTrace.swift` は凍結のデータのコード（`tools/compat10/DATA_1_1.sha256` の 7 行目）で、l10n の lint から外してある（`tools/l10n/lint-skip.txt:17`）。

**1.5.1 で**: :15 の `64` を `256` にするだけ（ほかの字は 1 字も替えない）。作り直しの手順は 1.5 の §4.5 の 1〜6:

1. 同じ commit で DATA_1_1 の 7 行目を書き直す（`shasum -a 256 Sources/TegakiCalendar/Ink/InkTrace.swift`）。20 行のまま。
2. `lint-skip.txt` から :17 を一時外して `python3 -I tools/l10n/lint.py` が通ることを見て、戻す（`git diff` が空）。
3. `docs/R1_5_1.md` に、替えた行と新旧の sha256 を書く。
4. 関門（凍結 200・関門 2 の 3 本・単体）が緑。
5. リードが差分を 1 行ずつ読む。
6. build.yml の段の名前（:575 の「Data code frozen (re-based in 1.4.1, 1.4.3 and 1.5)」。痩せの後は行が変わる）を「(re-based in 1.4.1, 1.4.3, 1.5 and 1.5.1)」に替える。

- 版の頭の行（:30-34、`text`）は替えない。256 件で「記録」のシートの字は約 4 倍【推定】。コピーの字の大きさは 1.5 の 100 行の同期の記録と合わせても 64 KB を超えない見込み【推定】。

### 3.9 O4: 設定 › 同期 の一文（範囲 4）

- 新しいキー `sync.footer.events`（§7.1）。:586 の `Text(status.settingsFooter)` を `VStack(alignment: .leading, spacing: 4) { Text(status.settingsFooter); if showsEventsNote { Text(L.text("sync.footer.events")) } }` の形にする（`Button(` も `HStack {` も使わない。W2）。`showsEventsNote` は写真モードでない時だけ真（写真 06-settings・sheet-sync と J-4 を替えない）。新しい Section は作らない（`SettingsPageSectionTests`）。
- ☁ の記号は書かず「画面の上の雲のボタン」と言葉で書く。

### 3.10 O6: 保存の前の読み直し（範囲 4）

**今【事実】**: シートの更新と削除は、最後の読み直しの写し `fetched[eventId]`（`Calendar/EventKitService.swift:208`・:222）を使う。ほかの端末の変化が届いてから `reload()` までの約 1 秒（`EventStoreModel.swift:96-101`）の間に保存すると、古い写しで書く穴がある（L41 の O6、`docs/R1_5.md:3169` の批評）。

**O6 が埋めるのはこの約 1 秒だけ**【事実】: 変化が届いて読み直しが済めば、今のコードでも `fetched` は置き換わり（`EventKitService.swift:166` の `fetched = map`）、消えた予定は :208 で `eventNotFound` になる。だから確かめ表の行 10 は O6 が無くても通り、O6 の証にならない（行 10 は保存の道の通しの確かめとして残す）。まだ届いていない変化（iOS が取りに行く前）は、O6 でも分からない。また O6 は、ほかの端末での題などの変更（予定は残っている）を防がない（下書きで上書きする。今と同じ）。**O6 の確かめは字の並びの単体テスト**（`testUpdateAndDeleteReadAgainAfterTheScreenshotGuard`、§5.4）に置く。§0.1 の 3・新機能の文・審査メモは「届いていれば」の形で書く（§7.2・§7.3）。

**1.5.1 で**: `EventStoreModel.update`（:265）と `delete`（:274）の、写真モードの門の後・`EventKitService.noteWriteEntry()` の前に `try readAgainBeforeWrite(eventId: eventId)` を 1 行。`facts(eventId:)`（`EventKitService.swift:308-312`）は店から読み直し、`fetched` を新しい物に替える（ちょうど同じ ID が無ければ nil）。nil → `EventWriteError.eventNotFound`（今の字「予定が見つかりません（別の端末で削除されたかもしれません）」）。

- 許可が無い時は `facts` が nil を返すので、門を `status.canRead` の時だけにする（許可が無い時は今どおり `service` が `.noAccess` を投げる。エラーの順を替えない）。
- 指の削除（`EventDragController.swift:1196`）と複製の取り消し（:1311）も `model.delete` を通るので同じ読み直しがかかる（指の道はすでに `facts` を読んでいるので 2 回目。害は無い【推定】）。
- 動かされた予定は ID（`calendarItemIdentifier@開始`、`EventKitService.swift:499-504`）が変わるので、これも「見つかりません」になる。
- 保存の道に触れるので、確かめ表は全部の行をお願いする（§9）。

### 3.11 規約の改定のお知らせ（範囲 7）: 外した（L51）

- 1.5.1 に入れない（0k-43）。第 3 版までの設計（施行日・紙の上の行・`--screenshot-notice`・見た印・シート・設定 › 情報 の行）は、`r151` の ec62ec4 の木のこの節と、§13 と `docs/R1_5_1.md` の「L51」の節に残る。

### 3.12 しないこと

| しないこと | わけ |
| --- | --- |
| 自動の頼みで `reload()` を呼ぶ | すぐの読み直しは古い写しを読む（`EventRefresh.swift:7-9`）。読み直しのたびに `revision` が進み（`EventStoreModel.swift:139`）、窓の読み直し（`ScreenPaths.swift:1022-1027` → `SpanSession.swift:622-628` → compose で windowVersion+1）と VoiceOver の facts の読み直しが起きる。届けば `.EKEventStoreChanged` の 1 秒まとめで足りる（0k-9） |
| 裏で頼む・回線や省データの門 | 裏では iOS に任せる。頼むだけなので回線を見ない |
| 手書きのペーサー・`ManualSync.run`・SyncEngine を替える | 1.4.5 で確かめた働きを守る。凍結（DATA_1_1 の 11 行目、TESTS_1_4_5） |
| `EventDragController` に効果や `.trace` を足す | 効果の並びを断言するテスト（`EventDragControllerTests.swift:312`・:1325・:1604・:1735 ほか） |
| 記録に題・ID・メール・日付 | 記録の決まり（`SyncTimeLog.swift:8-9`）。Google の源の題はメールアドレス |
| Google の名前を店の文に書く | 審査 2.3 の見込み【未確認】。1.5.1 は Google とつながない |
| EventSource の継ぎ目 | 0k-19 |

- **前提と落とし所（読み直しの多さ）**: 上の「読み直さない」の狙いは、iOS が**中身の替わらない頼みでは `.EKEventStoreChanged` を出さない**ことを前提にしている【未確認】（§12.1 の 16）。iOS が `refreshSourcesIfNecessary()` のたびに知らせを出すなら、60 秒の poll・戻りの 3 回・write がそのまま 1 秒まとめの `reload()` になり、`revision` が進み（`EventStoreModel.swift:139`）、つないだ道では窓が組み直される（`CalendarRootScreen.swift:3651` → `Span/ScreenPaths.swift:1021-1026` → `Span/SpanSession.swift:622-628` の compose(.redecide)）。それがペンで書いている間に 60 秒ごとに起きうる。**数える**: V と D3 の記録で、`events refresh poll` の 2 秒以内の `events changed` と `events load changed … +0 -0` を数え、`docs/R1_5_1.md` に書く。**続く時の落とし所（先に決めておく。リードが決めて記録し、D3 をやり直す）**: ① 指・ペンが最後に触れてから 10 秒は poll しない、② `+0 -0` の読み直しが 3 回続いたら poll を 300 秒に延ばす（中身が替われば 60 秒に戻す）。

---

## 4. データ互換

### 4.1 保存の形（変えない）

- 新しいページ id・マス名・線の項目・保存の形を作らない。`v` と書き出し `tegaki-app-export` v1 を上げない（K-5）。CloudKit の記録の型（`InkPage`・`Meta`）・ゾーン・購読を変えない。移行は無い。
- 新しい鍵は無い（L51 でお知らせの見た印の鍵を外した）。記録（同期の記録・InkTrace）はメモリだけで、保存しない。App Privacy（データの収集なし）は変わらない。
- 予定の書き込み（EventKit）は今と同じ。O6 は書く前の読みを 1 つ足すだけ。
- **古い版（1.0〜1.5）と混ぜても**、手書きの形が同じなので今までどおり合わさる。1.5.1 が変えるのは「いつ iOS に予定を頼むか」と記録・O4・O6、それに L74 の後に足した 0k-59（ページを開いた時、最初の倍率の後に同じ手書きを canvas にもう一度入れるだけ。保存の形・台帳の中身・同期・書き戻しは替えない）だけ。

### 4.2 K-1〜K-11 とこの版での当てはめ

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3（:96-119）。

| 規則 | 1.5.1 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前を作らない |
| K-2 同じ id の線を別のマスへ付け替えない | 変えない（線に触れない） |
| K-3 1 つのページに 2 枚のキャンバスで書かない | 変えない |
| K-4 マスの意味を変えない | 変えない |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。InkModel の 9 ファイルと `InkPageRecord.swift` は 1 バイトも変えない |
| K-6 伸びる欄は一覧から外す | 変えない |
| K-7 互換テストは古い版の本物のコードで | 相手はそのまま。新しい fixture は作らない（§4.3） |
| K-8 古い端末での見え方を新機能の文に | 新機能の文の最後の点に「両方をこの版にすると、どちらの端末でも予定が出やすくなる。手書きのデータは変わらない」（§7.2）。SUPPORT の「iPad と iPhone で版が違うと？」（`docs/SUPPORT.md:282`、`docs/SUPPORT.en.md:287`）の行に 1 文（§7.4） |
| K-9 線の予算は持ち主のページで | 変えない |
| K-10 名前に `\|` と `~` を使わない | 新しい名前は UserDefaults の鍵 1 つで、どちらの字も含まない |
| K-11 週の始まりとページ | 変えない |

### 4.3 互換の相手と fixture（変えない）

- 相手も fixture も足さない。compat-v1.0 の数の行 **131** 行（26 の場合）が 1 つも変わらない（1.5 の V3、`docs/R1_5.md` の V3 の読み）【推定: 1.5.1 は互換の相手が読むデータのコードに触れない。InkTrace の 1 行は保存に関わらない】。

### 4.4 凍結のデータのコード（`tools/compat10/DATA_1_1.sha256`、20 行）

- **替えるのは 7 行目（`Sources/TegakiCalendar/Ink/InkTrace.swift`）だけ**（0k-15）。手順は §3.8 の 1〜6。ほかの 19 行（1 行目 `InkCanvasView.swift`、2 行目 `InkLedger.swift`、11 行目 `SyncEngine.swift` ほか）は 1 バイトも替えない（1 行目は 0k-59 で替えた。下の点）。段「Data code frozen」（`build.yml:575-578`。痩せの後は行が替わる）の `shasum -c` で見る。
- 7 行目を作り直すのは 1.5.1 が初めて。前例は 1 行目（`InkCanvasView.swift`）の作り直しで、1.4.1（c067210・bf3da7b・03652a8）・1.4.3（59bba09）・1.5（5bd9c20・6d9de75・d06097c・56bfe3a）【事実: `git log -- tools/compat10/DATA_1_1.sha256`】。11 行目（`SyncEngine.swift`）を替えたのは 1.2.3・1.3 まで。前例の形（同じ commit・lint・記録・リードの 1 行ずつの読み）は同じ。
- 1.5 の §4.5 の手順 5 にならい、7 行目の作り直しは**リードの決定**として `docs/R1_5_1.md` に記録し（替えた字は :15 の 1 字の数だけ、新旧の sha256、読んだ時刻）、本人には最後の報告（D5 の後）で知らせる。本人の言葉は要らない（凍結を守る形の作り直しで、保存の形に触れない）。
- **1 行目（`InkCanvasView.swift`）も作り直す（0k-59。L74 の後に足した）**: 手書きが描かれないまま残る欠けの直しは 1 行目のファイルを替えるので、直しと同じ commit で 1 行目の sha256 だけを作り直す（前例の 1.4.1・1.4.3・1.5 と同じ形。ほかの 19 行は替えない）。新旧の sha256 は直しの commit の説明に省かずに書く: 旧 `120322c4ccae8101fea4d7adfa08d4a60f7ac08c398e3baa2253c2670a97e575`（1e7bdd2）→ 新 `c632fb1f4dded5d5760f335e19146c7281172cf27050068fa0b77c1f6324e9e2`（直しの見直しの後の形。直しの最初の形 9b7ee67 は `de5a3a9d9f6f4e4843be955f3495d1f292890ad2465c324ea52b0c740cdfc576` で、使わない）。凍結の確かめは 200 行のまま OK。保存の形・台帳・凍結のテストには触れない。**この作り直しは、凍結の表を替えない決まりの例外で、リードの受け入れが要る**: リードが取り込む前に 1 行ずつ読み、受け入れを `docs/R1_5_1.md` に記録する（その節には新旧の sha256 だけを先に書いてある）。受け入れない時は、この直しは入れられない（1 行目のファイルを替えずに直す道は無い）。**リードは L75 の (2)（2026-12-16 21:48 JST）で受け入れた**（記録は `docs/R1_5_1.md` の L74 の節の「`DATA_1_1` の 1 行目の作り直し」の行と、L75 の節）。
- 変異の枝 `r151-q-m1` の MI1・MI2（§5.7）は、変異の枝の中で 7 行目をもう一度作り直す（そうしないと段「Data code frozen」が先に落ちて単体テストが走らない）。

### 4.5 保存のバイト（関門 2）

- `InkLedgerTests.testLedgerWritesTheCompatShapes`・`ScreenshotModeTests.testDemoPagesMatchCompatFixtures`・`SpanSessionTests.testSpanSessionWritesTheCompatSpanShapes` が、作り直さずに今の fixture と 1 バイトも同じ（1.5 と同じ 3 つ。V3 で 0.010・0.014・0.113 s で passed）。D0・D1・V の通しの run で見る。違えば止める。

---

## 5. テスト

新しいテストは新しいファイル（`Tests/TegakiCalendarTests/`。`project.yml:148-149` がフォルダごと入れる）。時計・待ち・電力・知らせは立て役を渡す: `TickerStandIn`・`SyncClockStandIn`・`PowerStandIn`（`SyncStandIns.swift`）、`ParkedSleepStandIn`（`ManualSyncTests.swift:388`）、`CountingNotificationCenter`（`EventRefreshTests.swift:187`）、`EventDragFakeModel`・`EventDragFakeClock`・`EventDragFixture`（`EventDragControllerTests.swift:17`・:73・:134）。EventKit の店を使うテストは `EventRefreshTests`・`EventKitServiceTests` の形（許可の無い店、偽の源）。本物の秒を待たない。

### 5.1 凍結のテスト（1 字も直さない。例外を作らない）

| 表 | 行 | 1.5.1 で見る所 |
| --- | --- | --- |
| `TESTS_1_2_3` | 8 | 同期のエンジン（`SyncEngineTests`）、`CalendarRootScreenTests` の `GatedAction.allCases.count` |
| `TESTS_1_3` | 29 | `SettingsPageSectionTests`（設定の節の並び、:134-137）、`EventStoreModelSpanTests`（`model.service`、:48）、`SpanSessionTests`（関門 2）ほか |
| `TESTS_1_4_1` | 16 | 見出しの並び、☁ の名前 |
| `TESTS_1_4_2` | 15 | `ColorPanelWiringTests`（scenePhase の見張りは 1 つ、:93・:111） |
| `TESTS_1_4_3` | 19 | `EventStoreModelYearTests` ほか |
| `TESTS_1_4_4` | 7 | 1.4.4 の月・年の枠 |
| `FIXTURES_1_3`・`FIXTURES_1_4_3` | 37・9 | 互換の fixture |
| Compat10 `FROZEN.sha256`・`DATA_1_1` | 11・20 | §4.4（7 行目だけ作り直す） |
| **`TESTS_1_4_5`（新）** | **12** | `SyncWiringTests`（W1・W2）、`ManualSyncTests`（C1・C2）、`EventRefreshTests`（E1〜E4）、`SyncTimeLogTests`（T1〜T7）、`SyncTimeLogEngineTests`（T5）、`LeaveSenderTests`（K8）、`ForegroundPacerTests` ほか。行は C が D0 で 9788e79（f253227）の blob から作る（今の木と同じ【事実: CI の地図】） |
| **`TESTS_1_5`（新）** | **17** | 名前で全部（`git diff --name-status b12b648..5b15f0f -- Tests` の 28 ファイルから `TESTS_1_4_5` の 12 を除いた 16【事実】と、1.5 が足した KitChecks の 1 つ。1.4.3 の表が KitChecks を持つのと同じ形）: 単体 12 `AllDayBandMenuTests`・`DemoEventBookTests`・`EventAccessibilityTests`・`EventDragControllerTests`（効果の並び）・`EventKitServiceMoveTests`・`EventMoveRulesTests`・`EventPressTests`（:571-574 の 64）・`EventStoreModelMoveTests`（:65-146 のモデルの口）・`InkCanvasEventPressTests`・`ScreenPathsEventTests`・`ScreenshotModeStoreMemoTests`・`ToastActionTests`、UI 4 `EraserAndBelowDayUITests`・`EventDragUITests`（0k-42・0k-50 の直しの後）・`EventShotsUITests`・`LanguageUITests`（L39 の直しの後）、Kit 1 `TegakiKit/Sources/KitChecks/EventDragChecks.swift`（`main.swift` は版ごとに替わるので入れない）。C が D0 で 5b15f0f の blob の sha256 から作る（6ab5fd8 の木と同じ【事実: `git diff 5b15f0f HEAD -- Tests TegakiKit` が空】）。`EventDragUITests` の 1 行だけは 0k-42 と 0k-50 で、直した blob の `shasum -a 256` から作り直す（行は 17、凍結は 200 のまま） |

- 凍結の OK の行は **171 → 200**、段は 10 → 12（「1.4.5 tests frozen (1.5.1)」「1.5 tests frozen (1.5.1)」を「1.4.4 tests frozen (1.5)」（`build.yml:651`）の後に置く）。
- **落ちたら**: 凍結のテストが 1 つでも落ちたら、テストは直さずコードを直す。直せなければ止めて、契約を直す。
- **0k-42 との関係**: 見出しの「1 字も直さない。例外を作らない」は、契約を直さずにテストを直さないこと。0k-42 は上の「止めて、契約を直す」の道で、契約を先に直してから `EventDragUITests` を直し、`TESTS_1_5` の 1 行を直した blob で作り直した。例外ではなく、直した後のファイルがまた 1 字も直さない凍結の物になる（OK 200 のまま）。0k-50（L53）も同じ道で、契約を先に直し（第 4 版の直し（1））、`EventDragUITests` を直して `TESTS_1_5` の同じ 1 行を作り直した（OK 200 のまま）。0k-50 の 2 つ目の形（L54）も同じ道（第 4 版の直し（3））。

### 5.2 書き直す前の版のテスト

- **無い見込み**【推定: `canSyncNow` を読むテストは 0（`grep -rn canSyncNow Tests` 0 件【事実】）。`.disabled` と footer は W2 が読まない。`EventStoreModelMoveTests` の削除（:112-119・:204）は写真モードのデモで、O6 は写真モードの門の後】。見つかったら 1.5 と同じ決まり（名前を挙げる・消さない・確かめの数を減らさない・自分の commit・リードが読む）。

### 5.3 守りの表（1.5.1 の変化が当たりうる所と、守る今のテスト）

| 当たりうる所 | 起きうること | 守るテスト |
| --- | --- | --- |
| 指で動かしている間の `.EKEventStoreChanged` の読み直し | 浮いた予定が落ちる・選びが変わる | `InkCanvasEventPressTests`（:974・:1017、holdForEvent）、新 `EventReloadDuringFingerTests` |
| 紙を待つ（awaitPaper） | 動かした後の紙が古い | `EventDragControllerTests`（:335） |
| 読み直しで消えた予定の選び（layoutChanged、`EventDragController.swift:1797-1820`） | 消えた予定のメニューが残る | 新 `EventReloadDuringFingerTests.testASelectedEventGoneFromTheLayoutIsDeselectedWithoutAWrite` |
| ペンで書いている間の読み直し | 線が途切れる | `InkCanvasViewTests`（:2623）、`InkCanvasSpanTests`（:359・:2137）、確かめ表の行 6 |
| 取り消しの枠 | 取り消しが外れる | `EventDragControllerTests`（:815・:852） |
| VoiceOver の facts | 読み上げが古い | `EventAccessibilityTests` |
| 編集の画面 | 古い写しで書く | 新 `EventSheetCheckTests`、確かめ表の行 10 |

- 新しい頼みは読み直しを呼ばないので、読み直しの数は「届いた時の 1 秒まとめ」の分だけ増える【推定】。1.4.5 までも ☁ と届いた時に同じ読み直しが走っていた。

### 5.4 新しい単体テスト

| 役 | ファイル（クラス） | テスト | 捕まえる変異 |
| --- | --- | --- | --- |
| Y | `EventFetchPacerTests`（18） | `testLaunchAsksOnceAfterActiveAndAttachInEitherOrder` | — |
| | | `testReturnAsksAtOnceThenAtFiveAndFifteen`（すぐの `active` が 3 秒のまとめで落ちた時も、追いかけは `didBecomeActive` から 5・15 秒） | MQ4 |
| | | `testBackgroundDropsTheClocksAndThePendingWrite` | MQ9 |
| | | `testPollEverySixtySecondsFromTheLastAsk` | MQ11 |
| | | `testPollNeverRunsWhileInactive` | MQ15 |
| | | `testNoPollInLowPowerHotOrOnAMac`（低電力・熱では立て役の sleep に **60 だけ**が記録され 1 が無い。Mac では poll の時計を作らない） | MQ1・MQ2・MQ16 |
| | | `testPollNeverWaitsPastSixtyWhenTheClockGoesBack`（最後の頼みが時計より先でも、次の sleep は 60 以下） | MQ17 |
| | | `testStoreChangesNeverAsk`（ペーサーの center に `.EKEventStoreChanged` を 10 回投げ、revision も進めても、頼みは 0 回） | MQ18 |
| | | `testFollowUpsAndWritesIgnoreThePowerGate` | — |
| | | `testWritesCoalesceIntoOneAskTwoSecondsLater` | MQ5 |
| | | `testAsksWithinThreeSecondsAreFolded` | MQ10 |
| | | `testTapAndNowRestartThePollClock` | MQ11 |
| | | `testNoPermissionAsksNothing` | MQ14 |
| | | `testNotLiveMakesNoObserverAndNoClock`（`EventFetchPacer.isLive` がテストのホストで偽であることも） | MQ3 |
| | | `testAsksNeverReload`（偽の相手だけでなく、本物の `EventStoreModel.askSources()`（許可の無い店）を呼んで `revision` が進まないことも見る） | MQ6 |
| | | `testTapAsksExactlyOnceForEveryOutcome`（6 つの状態 × 4 つの結果を表で） | MQ7・MQ8 |
| | | `testSettingsNowAsksOnlyEventsWhenInkCannotSync`（`manual` の働き。ボタンの灰色は見ない） | — |
| | | `testWriteWatchForwardsAndReportsOnlyWritesThatReturned` | MQ13 |
| Y | `EventFetchLogTests`（12） | `testTapLinesForEveryOutcome` | MJ1 |
| | | `testNowLines` | — |
| | | `testChangedLineCarriesTheThreeAgesAndFoldsWithinASecond` | MJ2 |
| | | `testChangedInTheBackgroundSaysBg` | MJ3 |
| | | `testLoadLineCountsAddedAndRemoved` | MJ4 |
| | | `testWriteLineForEveryKindAndOperation` | — |
| | | `testCalendarHealthAfterAGoogleToggle`（純粋な `health(calendarIds:writableIds:hidden:storedDefault:)` に、ID を替えた後の値を渡して `hiddenStale=2 defaultFallback=yes`） | MJ10 |
| | | `testGoogleShapedSourceCounts`（純粋な `kind(type:title:)`・`sample(…)`・`googleExternal(ids:)`・`lines(…)` に値を渡す） | MY2・MY3 |
| | | `testNoLineCarriesAnAtSignATitleOrAnId`（純粋な `sample(type: .calDAV, title: "someone@gmail.com", …)`・`googleExternal(ids:)`（`abc@google.com` ほか）・`health(…)`（ID の字）と、`EventFetchLog` の行を作る関数に予定の題と ID を入れて、どの行にも `@`・題・ID が無い） | MY1 |
| | | `testPhaseLinesAndBackgroundBudget` | — |
| | | `testNothingWhileTheLogIsOff`（観察者の数 `[0,0,0]`） | MJ5 |
| | | `testInkMarksForTheSheetAndTheFingerToasts` | MJ11 |
| Y | `SyncTimeLogRoomsTests`（8） | `testEventLinesHaveTheirOwnTwoHundred` | MJ7 |
| | | `testTheTextIsBothRoomsInTimeOrder` | — |
| | | `testTheFirstLaunchLineStaysWhenTrimmed` | MJ8 |
| | | `testEmptyPullsFoldOnlyWithTheSameTriggerAndShowFirstAndLast` | MJ6 |
| | | `testPollAsksFoldIntoOneLine` | — |
| | | `testReturnLineOncePerReturn` | MJ12 |
| | | `testLogOpenedLine` | MJ9 |
| | | `testResetEmptiesBothRooms` | — |
| U | `EventFetchWiringTests`（8。ソースの字を読む） | `testTapAsksBeforeTheUnchangedSwitch` | — |
| | | `testSettingsNowIsNeverGreyedForTheInkState`（:579 の字が `.disabled(syncingNow)`） | MQ12 |
| | | `testAppDelegateStartsBothOnlyWhenLive`（AppDelegate の字。`isLive` の中身は見ない） | — |
| | | `testScreenAttachesTheModelOnceInAppear` | — |
| | | `testSheetWritesGoThroughEventWrites` | — |
| | | `testFingerWritesGoThroughTheWatch` | — |
| | | `testNewFilesNeverWrite`（新しいファイルに `.save(`・`.remove(`・`commit:` が無く、`EventFetchPacer.swift` に `reload(` が無い） | MQ6 |
| | | `testOneScenePhaseWatchStays` | — |
| S | `EventSheetCheckTests`（2） | `testAGoneEventThrowsTodaysNotFound`（`requireFresh(nil)` が今の `eventNotFound` を投げる） | — |
| | | `testUpdateAndDeleteReadAgainAfterTheScreenshotGuard`（**字の並びのテスト**: `EventStoreModel.swift` の `update`・`delete` の本体で、写真モードの門 < `status.canRead` の門 < `readAgainBeforeWrite(` < `EventKitService.noteWriteEntry()` の順に 1 回ずつ。テストのホストには許可が無く O6 の門が偽なので、ふるまいのテストでは O6 の行に届かない） | MO1・MO2 |
| U | `EventReloadDuringFingerTests`（2） | `testTheSameLayoutAgainChangesNothing` | — |
| | | `testASelectedEventGoneFromTheLayoutIsDeselectedWithoutAWrite` | — |
| Z | `InkTraceLimitTests`（1） | `testTheRecordKeepsTheLast256`（300 件書いて 256 件、最初は 45 番目） | MI1・MI2 |
| U | `SettingsSyncNoteTests`（2） | SN1 `testNoNewSection`（syncSection の `Section {` は 1 つ、`Button(` 2・`HStack {` 2 のまま） | MO4 |
| | | SN2 `testHiddenInScreenshotMode` | MO3 |
| L74 | `InkFirstDrawingTests`（12。0k-59。凍結でない。捕まえる変異は手元の F1〜F13。0k-59 の行） | `testTheDrawingGoesOnAgainOneTurnAfterTheFirstZoomEmptyFirst`（倍率の layout の回の中では入れない。次の回りで、PencilKit の知らせが 2 つ（probe の `c`。空の絵、次に台帳の絵）、3 本、最初の倍率で。書き戻し・消し・取り消しの段は無い） | F1・F2・F3・F7 |
| | | `testADiffOnAnyTurnAroundTheRedrawErasesNothing`（消しゴムを持ち、12 の回りのどこで比べても消えない） | F1・F6・F7 |
| | | `testAStrokeBeforeTheRedrawIsKeptAndShown` | F1・F2・F7 |
| | | `testUndoBeforeTheRedrawIsKept` | F1・F7 |
| | | `testADetachBeforeTheRedrawSetsNothing` | F2・F11 |
| | | `testAPageChangeBeforeTheRedrawRedrawsOnlyTheNewPage` | F1・F2・F5・F7 |
| | | `testAPageChangeHeldByAnEventWaitsForItsOwnRedraw` | F1・F2・F7 |
| | | `testTheRedrawLeavesNothingOnPencilKitsUndo`（canvas を UIWindow に入れて） | F1・F7 |
| | | `testThePenDownAtTheTurnPutsTheRedrawAfterTheLift`（ペンの下と落ち着きの待ちでは入れず、待ちの終わりの次の回りで知らせ 2 つ） | F1・F2・F3・F4・F7・F10 |
| | | `testAnOutsideChangeDuringAnEventHoldPutsTheRedrawAfterTheHold`（予定の押さえの間に外から同じページが替わっても、押さえの間は canvas に何も入れない。押さえの後の次の回りで入れる。見直しの S3） | F1・F2・F7・F10・F13 |
| | | `testTheJoinedWindowIsRedrawnAfterItsFirstZoomAndLosesNothing`（つなげた週。消しゴムで 24 の回り。知らせ 2 つ、差分・届け先の無い名前・不具合 0） | F1・F2・F3・F6・F7 |
| | | `testTheJoinedWindowDetachedBeforeTheRedrawLosesNothing` | F2・F11 |

- 合わせて **53 本**（18＋12＋8＋8＋2＋2＋1＋2。L51 で `TermsNoticeTests` 6 を外した）。D1 で足したら V の宣言で数を書き直す。L74 の後、0k-59 の `InkFirstDrawingTests` 12 本を足して **65 本**（9 クラス）。
- `InkFirstDrawingTests` は 0k-59 の直しの見直し（S5）で速い道の組に 9 つ目の名前として足した（`build.yml` :507。§6.1）。`r151-w-*` の速い道でもこの 12 本が走る。
- 8 クラスは全部（第 3 版までは `TermsNoticeTests` を入れて 9）、速い道の組（`build.yml` の `CLASSES=` の正規表現、今の :935）に **D0 の c2 で名前で足す**（今の正規表現に当てると 9 クラスとも当たらない【事実: 正規表現を Python で当てた】。1.5 の §14.16 と同じく、まだ無いクラスは走らないので D0 の組の数は替わらない）。

### 5.5 UI テスト

- 今の UI テスト（iPhone 117、飛ばし 42）は写真モードなので、ペーサー・記録は動かない。数は **117**（1.5 の V3 と同じ。L51 でお知らせの UI テスト 3 本を外した）。
- J-4 の写真（77）は、版の字（`ipad13-portrait-sheet-info.png` の y 1568–1670 の「1.5 (1)」→「1.5.1 (1)」）のほかは替わらない（O4 は写真モードで出さない）。

### 5.6 そのまま通す数（V の宣言の式。1.5 の V3 の run 47526969816 が元）

| 項目 | 1.5 の V3 | 1.5.1 の宣言 |
| --- | --- | --- |
| 単体 | 1,382（飛ばし 2） | 1,382＋53 ＝ **1,435**（飛ばし 2、130 クラス）。0k-59 で 12 本・1 クラス（`InkFirstDrawingTests`）を足すので、次の V の宣言は **1,447**（飛ばし 2、131 クラス）で数え直す（手元の iPad Pro 13 インチ（M5）・iOS 27.2・ja／JP で、直しの前 1,435、直しの見直しの後 1,447、どちらも落ち 0・飛ばし 2。StoreKit の `testIneligibleAfterATrial` は試しの環境しだいで飛ばしになる。直しの最初の形（9b7ee67）は 11 本で 1,446 だった） |
| 速い道 | 975（91 クラス） | 975＋N_q（91＋k クラス）。c2 で足した名前の 8 クラスが走るので、見込みは **N_q ＝ 53・k ＝ 8（1,028・99 クラス）**（L51 の前は 1,034・100）。C が D0 で足した後の正規表現を §5.4 のクラスに当てて数え、宣言する（D1 で本数が替われば V の宣言で直す）。0k-59 の後は `InkFirstDrawingTests` を足して **N_q ＝ 65・k ＝ 9（1,040・100 クラス）**（見直しの S5。§6.1） |
| 同期の繰り返し | 5,600（13 クラス） | **5,600**（クラスを足さない。0k-32） |
| KitChecks・Kit | 43,134（閾値 43,084）・369 | 同じ |
| 凍結 | 171（10 段） | **200**（12 段） |
| lint | L-1 161・L-2 550・L-6 4,779・idiom 91 ファイル 0 件 | L-1 161＋s・**L-2 551**（1 キー）・**L-6 4,788**（＋1×9）・idiom 91＋s'（s・s' は D1 の新しい Swift ファイルの数で C が数える。L51 の後の手元の数えは L-1 165・idiom 95 ファイル） |
| UI（iPhone） | 117（飛ばし 42） | **117**（飛ばし 42。L51 の前は 120）。テストの名前で数える（0k-41 のやり直しで通ったテストは 1 本。「Executed N tests」は 2 回と数えるので使わない。段「UI tests that passed only on the retry (1.5.1)」の行「N tests by name, S skipped」で読む） |
| iPad 13 の予定の指・パレット | 12（飛ばし 1）・6（飛ばし 1） | 同じ（S0 で V3 のログから写す。地図どうしで 11＋1 と 12 の書き方が違うため）。パレットの 6 は名前で数える（0k-41 のやり直しの後。段の中の行「Palette UI tests (13-inch iPad): N tests by name, S skipped」で読む） |
| compat | 131（26 の場合） | 同じ |
| 写真 | J-4 77、blank 43、memo 16＋PDF 1、palette 33、span-app 64＋PDF 1、language 60、l10n 80、XCUI 17、fixed-rows 8＋PDF 1、event-shots 10、span-my 46＋PDF 1 | 同じ（L51 でお知らせの 40 枚を外した。段「Terms notice shots (1.5.1)」も成果物 `terms-notice-shots` も無い） |
| 関門 3 | zoom reset 36、status rows 71、paperArea 14、header room UI 8 / Blank 10、band 22（same=no 0） | 同じ |
| 大きさの段 | 警告 1（487,803）・error 0 | **警告 0**・error 0（330,000 以下の見込み。L51 の後は 307,183 B、0k-51 の後は 310,147 B。見直しの前は 310,065 B） |
| Duo | DuoLayoutUITests 5（4＋飛ばし 1）、写真 16 | 同じ |

### 5.7 変異（`r151-q-m1`。取り込まない）

- 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。**落ちたテストが表とちょうど同じなら ○**。表を書く前に、変異した関数を読むテストを `grep -rn` で洗い出して足す。作り方は 1.5 と同じ（この Mac の Mac Catalyst で、変異 1 つずつと、1 つずつ抜いた木を回す。`docs/R1_5.md:332`）【推定: 手元の Catalyst の道は今も使える】。全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは表の頭に書いて受け入れる。
- **表を書く前の手順（1.5 の §14.11 の MV3 と同じ扱い）**: (1) 下の表の「落ちるはずの物」を `grep -rn` で洗い出して足す。(2) 手元の Catalyst で変異を 1 つずつ回し、**表に書いたのに落ちないテストは外し、落ちたのに表に無いテストは足す**（どちらも `docs/R1_5_1.md` にわけを書く）。(3) 「落ちうる」と書いた所（MQ3 の E4、MO2 の凍結の `EventStoreModelMoveTests` のほかのテスト、MO4 の `SettingsPageSectionTests`）は、この手順で**落ちるか落ちないかを決めてから** `m1-expected.tsv` に書く。表に「落ちうる」を残したまま run しない。(4) 落ちるはずのテストが手元で 1 つも落ちない変異は、テストを足すか変異の場所を直す（リードが決める）。
- 頭の字（MQ・MJ・MY・MO・MX・MI）は今の docs・tools・Tests・.github に 0 件【事実: grep】。
- MI1・MI2 を入れる時は、変異の枝で DATA_1_1 の 7 行目を作り直す（§4.4）。

| 変異 | 中身 | 落ちるはずの物（少なくとも） |
| --- | --- | --- |
| MQ0（凍結の守りの確かめ） | `ManualSync.run` の `events()` を抜く | 凍結の `ManualSyncTests`（C2） |
| MQ1 | 低電力モードでも poll する | `testNoPollInLowPowerHotOrOnAMac` |
| MQ2 | Mac でも poll する | `testNoPollInLowPowerHotOrOnAMac` |
| MQ3 | `isLive` が写真モード・テストのホストでも真 | `testNotLiveMakesNoObserverAndNoClock`、`testAppDelegateStartsBothOnlyWhenLive`（D1c の手元の測りで落ちた: `EventFetchWiringTests.swift:93` が `XCTAssertFalse(EventFetchPacer.isLive)` を見ている。第 3 版までの「字を読むだけなので落ちない」は誤り）、`EventFetchLogTests.testNothingWhileTheLogIsOff`。E4 は手順 (3) の測りで変異の有り無しとも通ったので表に入れない。ただし CI のホストでは生きたペーサーと記録が起動から動くので、記録を読むテストに「events refresh <trigger>」の行が紛れて落ちることがある（時機しだい、CI だけ）。その形の落ちは MQ3 のホストの効きとして読み（`m1-expected.tsv` の頭の注）、ほかの余分な落ちは読まない |
| MQ4 | +15 秒の追いかけを抜く | `testReturnAsksAtOnceThenAtFiveAndFifteen` |
| MQ5 | 書き込みのまとめを抜く（書くたびに頼む） | `testWritesCoalesceIntoOneAskTwoSecondsLater` |
| MQ6 | 頼む時に `reload()` も呼ぶ | `testAsksNeverReload`・`testNewFilesNeverWrite` |
| MQ7 | `.syncNow` でも先に頼む（2 回） | `testTapAsksExactlyOnceForEveryOutcome` |
| MQ8 | `.openSettings` で頼まない | `testTapAsksExactlyOnceForEveryOutcome` |
| MQ9 | 裏へ行っても時計を止めない | `testBackgroundDropsTheClocksAndThePendingWrite` |
| MQ10 | 3 秒のまとめを抜く | `testAsksWithinThreeSecondsAreFolded` |
| MQ11 | tap・now が poll の時計を数え直さない | `testTapAndNowRestartThePollClock`・`testPollEverySixtySecondsFromTheLastAsk` |
| MQ12 | 「今すぐ同期」をまた `canSyncNow` で灰色に | `testSettingsNowIsNeverGreyedForTheInkState`（`testSettingsNowAsksOnlyEventsWhenInkCannotSync` は `EventFetchPacer.manual` の働きを見るので落ちない） |
| MQ13 | 投げた書き込みも `wrote()` に知らせる | `testWriteWatchForwardsAndReportsOnlyWritesThatReturned` |
| MQ14 | 許可が無くても頼む | `testNoPermissionAsksNothing` |
| MQ15 | inactive でも poll する | なし（**等価の変異**。「inactive の間は poll しない」は 3 重に守られている: 前面を離れた時の `stopClocks`（世代の確かめ）、`pollGatesOpen` の `foreground`、`ask()` の `guard foreground`。どれか 1 か所の変異では inactive の poll にならない。手順 (4) のリードの決め（2026-12-10）: テストも場所も足さず、`m1-expected.tsv` の頭の注に書く。`testPollNeverRunsWhileInactive` は MQ9 の行で落ちる） |
| MJ1 | `.showStatus` で行を書かない | `testTapLinesForEveryOutcome` |
| MJ2 | `events changed` を 1 秒でまとめない | `testChangedLineCarriesTheThreeAgesAndFoldsWithinASecond` |
| MJ3 | 裏の知らせを `fg` と書く | `testChangedInTheBackgroundSaysBg` |
| MJ4 | `+a` と `-r` を取り違える | `testLoadLineCountsAddedAndRemoved` |
| MJ5 | 記録がオフでも観察者を作る | `testNothingWhileTheLogIsOff` |
| MJ6 | 空の pull をきっかけをまたいでまとめる | `testEmptyPullsFoldOnlyWithTheSameTriggerAndShowFirstAndLast` |
| MJ7 | 予定の部屋を 100 にする | `testEventLinesHaveTheirOwnTwoHundred` |
| MJ8 | 最初の `launch` の行を残さない | `testTheFirstLaunchLineStaysWhenTrimmed` |
| MJ9 | `log opened` を書かない | `testLogOpenedLine` |
| MJ10 | `hiddenStale` を数えない（0） | `testCalendarHealthAfterAGoogleToggle` |
| MJ11 | `ECx` を書かない | `testInkMarksForTheSheetAndTheFingerToasts` |
| MJ12 | 1 回の戻りで `return` の行を 2 回 | `testReturnLineOncePerReturn` |
| MY1 | 源の題をそのまま書く | `testNoLineCarriesAnAtSignATitleOrAnId` |
| MY2 | `@google.com` で終わらない ID も数える | `testGoogleShapedSourceCounts` |
| MY3 | iCloud の CalDAV を `caldav-other` に数える | `testGoogleShapedSourceCounts` |
| MO1 | O6 の読み直しを抜く | `testUpdateAndDeleteReadAgainAfterTheScreenshotGuard`（字の並び。`testAGoneEventThrowsTodaysNotFound` は `requireFresh` だけを見るので落ちない。ふるまいのテストはホストに許可が無く O6 の門に届かない） |
| MO2 | 読み直しを写真モードの門の前に置く | `testUpdateAndDeleteReadAgainAfterTheScreenshotGuard`、凍結の `EventStoreModelMoveTests` の `testDuplicateAndDeleteChangeTheBook`（:112・:116・:119）と `testWithoutTheBookScreenshotModeDoesNothing`（:204）は**必ず落ちる**（写真モードの `status` は `.fullAccess`（`EventStoreModel.swift:89`）で門を通り、ホストの `service.facts` は nil を返して `eventNotFound`）。同じクラスのほかのテストは手順 (3) で決める |
| MO3 | O4 の一文を写真モードでも出す | `SettingsSyncNoteTests.SN2` |
| MO4 | O4 の一文を新しい Section にする | `SettingsSyncNoteTests.SN1`（凍結の `SettingsPageSectionTests` が落ちるかは手順 (3) で決める） |
| MX1 | 見た印を読まない（毎回出す） | **無効（L51）**: テストとコードごと外した（0k-47） |
| MX2 | 写真モードでも出す | **無効（L51）**: テストとコードごと外した（0k-47） |
| MX3 | 施行日の定数を 1 日ずらす | **無効（L51）**: テストとコードごと外した（0k-47） |
| MX4 | ja 以外でも日本語のページを開く | **無効（L51）**: テストとコードごと外した（0k-47） |
| MX5 | 閲覧専用では出さない（`isDue` が `readOnly` で偽を返す） | **無効（L51）**: テストとコードごと外した（0k-47） |
| MQ16 | 門で落とした poll の tick を 1 秒で眠る | `testNoPollInLowPowerHotOrOnAMac` |
| MQ17 | poll の次の時刻の上限（今+60）を外す | `testPollNeverWaitsPastSixtyWhenTheClockGoesBack` |
| MQ18 | `.EKEventStoreChanged` を聞いて頼む | `testStoreChangesNeverAsk` |
| MI1 | `InkTrace.limit` を 64 に戻す | `testTheRecordKeepsTheLast256` |
| MI2 | 新しい方を捨てる | `testTheRecordKeepsTheLast256` |

---

## 6. CI

### 6.1 道（build.yml の痩せが最初。0k-3・0k-4）

**今【事実】**（6ab5fd8）: `.github/workflows/build.yml` は **487,803 B**・6,681 行・8 ジョブ・161 段。中身は YAML の注 185,545 B（1,656 行、175 の塊。いちばん大きいのは :1-140 の 15,023 B）、run の中の注 26,301 B、run のコード 245,882 B、鍵 29,904 B。段「Workflow file sizes (1.5)」（:254）は 470,000 で警告・490,000 で error。GitHub はワークフローのファイルが 500 KB を超えると run を起こさない（12/5 の r15-alt-ui8）。痩せなしで 1.5.1 の配線だけを足すと **488,886 B**（490,000 まで 1,114 B）【事実: CI の地図の試し】。ほかのワークフロー: duo.yml 115,046・ja-baseline.yml 82,190・store-shots.yml 93,758・testflight.yml 24,097 B。

**第 1 段（1.5.1 でする。働きは 1 字も替えない）**:

- YAML の注の塊を全部（175）、`docs/ci/BUILD_YML_NOTES.md` の `## N<k>`（k は上からの番号）へ移す。各節の頭に「ジョブ・次の段の名前・`build.yml:<a>-<b> at 6ab5fd8`」、中は元の字のまま `text` の囲みに入れる。build.yml には塊ごとに `# N<k>` の 1 行を残す。
- 頭の :1-140 は 2〜5 行にする: 説明の置き場（`docs/ci/BUILD_YML_NOTES.md`）、枝の名前の形（`== 'r151'`・`startsWith(github.ref_name, 'r151-q-')`）、大きさの閾値（470,000 で警告・490,000 で error）。
- **run の中の注（26,301 B）は動かさない**。「Sync engine tests, repeated (1.2.3)」の段は自分の字を読む（:1131 あたりの `sed … "$0"`）ので、run の中は 1 字も替えない。heredoc（14、全部 `python3 -I -`）も替えない。
- 見込み: build.yml **304,490 B**（−183,313）、`BUILD_YML_NOTES.md` 185,927 B【事実: CI の地図の試し `diet_sim.py`】。
- **確かめ（C が D0 で回し、出力を `docs/R1_5_1.md` に書く）**:
  - P1: 注でない行（5,026 行）が前後で同じ（sha256 `324aae6605b5ae74…`）。
  - P2: Ruby Psych で読んだ JSON が前後で同じ。ジョブと段の組（名前・順・`if`・`needs`・`timeout-minutes`）も同じ。
  - P3: NOTES の `text` の囲みを並べ直すと、移した注とバイトまで同じ。
  - P4: build.yml ≤ 310,000、どのワークフローも ≤ 470,000。
  - P5: 差は build.yml と `BUILD_YML_NOTES.md` の 2 つだけ。
  - G1: 試しの枝 `r151-w-diet` に、痩せ（c1）・配線（c2）・凍結の表と段（c3）・版（c4）を**全部一緒に**入れて push する（速い道でも凍結の段は走るので、c3 の表の sha256 の誤りを D0 の通しの run の前に見つけられる）。**痩せだけを `r151-*` の名前で push しない**（配線の前は `r151-*` がどの表にも無く、8 ジョブの通しの run が起きる）。見る所: workflow file issue が無い・8 ジョブのうち 7 つが skipped・Build and test の段の名前と順が V3 のジョブ 145695565541 と、足した凍結の 2 段のほか同じ・凍結の段が全部緑（OK 200）・段 3 のログに `build.yml: 30xxxx bytes` が出て警告が無い・速い道の組に 9 クラスの名前がある（まだ無いクラスは走らない）。
  - G2: D0 の通しの run（`r151` の push）の段の一覧が、足した凍結の 2 段のほかは V3 と同じ。「Sync engine tests, repeated」は段 36 → 38 に動くので、道具は段を**名前で**読む。言葉の写真の段の名前に `r151` が入る。
- 痩せの後の決まり: build.yml に足してよい注は `# N<k>` の指しだけ。新しい説明は NOTES の N176 から。C は push の前に毎回 build.yml の大きさを測り、**330,000 以下**を記録する。大きさの閾値は替えない。
- **第 2 段（記録だけ。次の版で。番号はその契約で）**: (a) YAML の錨 −55,395 B（GitHub の対応は【未確認】）、(b) 重なる段を tools/ci へ（約 −60 KB）、(c) 速い道のクラスの一覧（:935、1,768 B）をファイルへ、(d) r13〜r145 の名前を消す（約 5 KB。働きが替わる）。

**配線（c2）**:

| 場所 | 足す字 |
| --- | --- |
| `branches-ignore`（:147-165 の後） | `- 'r151-duo*'` |
| QUICK（:231） | `\|\| github.ref_name == 'r151-quick' \|\| startsWith(github.ref_name, 'r151-q-') \|\| startsWith(github.ref_name, 'r151-w-')` |
| MUTATIONS（:241） | `\|\| github.ref_name == 'r151-q-m1'` |
| 速い道の組（:935 の `CLASSES=` の正規表現の `^(…)$` の並び） | §5.4 の 8 クラス（`EventFetchPacerTests`・`EventFetchLogTests`・`SyncTimeLogRoomsTests`・`EventFetchWiringTests`・`EventSheetCheckTests`・`EventReloadDuringFingerTests`・`InkTraceLimitTests`・`SettingsSyncNoteTests`）を名前で。足した後に build.yml の大きさを測る（L51 で `TermsNoticeTests` を外した）。0k-59 の `InkFirstDrawingTests` を 9 つ目に足した（12/16。`r151-w-*` の速い道でも走るように。正規表現は :507、build.yml 315,182 B） |
| ジョブの `if:`（:2066・:3071・:3730・:4246・:5127・:5813） | 同じ 3 つの項を `!( … )` の中に |
| compat の `if:`（:2599） | `\|\| github.ref_name == 'r151-quick' \|\| (startsWith(github.ref_name, 'r151-q-') && github.ref_name != 'r151-q-m1') \|\| startsWith(github.ref_name, 'r151-w-')` |
| 言葉の写真（:4923 の名前・:4925 の if・:5015 の echo） | `\|\| github.ref_name == 'r151'`、名前は「…, r15 and r151 only」 |
| :931 の echo | 変異の節の指し（前例の形: `docs/R1_5_CONTRACT.md §5.8` の後に `, docs/R1_5_1_CONTRACT.md §5.7`） |
| `duo.yml:51` | `- 'r151-duo*'` |
| `ja-baseline.yml:135` | `FILE=tools/l10n/ja-baseline-ref-1.5.1.txt`（中身 `5b15f0f8952657430087ed7fc669df2917540e10`） |

（行番号は 6ab5fd8 の物。痩せの後は C が字で探す。）

**枝の表**（C が D0 で `eval_ifs.rb` の形で `if:` を全部評価し、記録に書く）:

| 枝 | build.yml | 備考 |
| --- | --- | --- |
| `r151` | 8 ジョブ全部（通しの run） | D0・V |
| `r151-quick`・`r151-q-<名>`・`r151-w-<名>` | Build and test だけ | 作り・試し |
| `r151-q-m1` | Build and test ＋ compat | 変異 |
| `r151-alt-<名>` | 8 ジョブ全部 | 落とし所の別の道（使う時だけ） |
| `r151-duo<n>` | 起きない | Duo は duo.yml（0k-30） |
| `r1510` など | 8 ジョブ全部 | 使わない |
| `r15-q-<名>` | `r151-q-` に当たらない（逆も） | — |

**commit の順（`r151`、6ab5fd8 から）**: c1 痩せ → c2 配線 → c3 凍結の表 2 つと段 2 つ → c4 `project.yml:23` の `MARKETING_VERSION: "1.5.1"` と `ja-baseline-ref-1.5.1.txt`。c1〜c4 は `r151-w-diet` で G1 を見た後、`r151` へ一度に push する（＝ D0 の通しの run）。
- **c2 より前の push**: 配線（c2）が入る前に `r151-*` の名前の枝を push すると、8 ジョブの通しの run が起きる（この契約の作業の場 `r151-w-contract` も同じ）。**この契約と、c2 より前の記録の commit は、件名に `[skip ci]` を付けて push する**（`r151-w-contract` を push するなら頭の commit の件名に必ず付ける）。
- 痩せの後の大きさ: c2（9 クラスの名前を含む）・c3・c4 を足した後に測り、330,000 以下を記録する。

### 6.2 順番と同時に回す数

- **通しの run（build.yml の全部）は同時に 2 つ回さない。macOS のジョブは同時に 5 つまで**。通しの run の間は、変異・Duo・ほかの通しの run を起こさない。速い道（1 ジョブ）は、走っている macOS のジョブ＋1 が 5 以下の時だけ。
- 1.5 の D5 の main の通しの run の間は、`r151` の通しの run・変異・Duo を起こさない（§8.4）。
- 記録だけの commit は件名に `[skip ci]`。CI を回したい commit は、頭の commit の説明の**どこにも** `[skip ci]` などを書かない（引用でも run が起きない）。
- **D1 の取り込みの順（1.5 の 0i-38・§14.18 の形）**: `r151` は 8 ジョブの通しの run が起きる枝で、同じ ref の run は前の run を取り消す（cancel-in-progress）。だから役ごとの枝を `r151` へ 1 つずつ push しない。役の枝はまとめの枝 `r151-w-all` に `--no-ff` で集め（役ごとの速い道は省いてよい）、`r151-w-all` の速い道が全部緑になってから、`r151` へ **1 回だけ** push する（＝ D1 の通しの run）。それまでの `r151` への push（記録だけ）は `[skip ci]`。D1 の通しの run で、compat が V の前に一度走る（第 3 版まではお知らせの UI テストと写真の段も。L51 で外した）。D1c（変異・Duo）は D1 の通しの run が終わってから起こす。
- 新しい枝の名前（変異 `r151-q-m1`・Duo `r151-duo<n>` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚。V3 の J-4 の写し（`r151-base/`、§6.6）と比べ、**宣言の所の外で強い差 0**（`shift_pair --max-strong 0`、iPad は y 20–47 を除く、今の決まり）。
- **宣言**: `ipad13-portrait-sheet-info.png` の y 1568–1670（版の字「1.5 (1)」→「1.5.1 (1)」。字が長くなり右の端が動く）。ほかの写真は 1 px も替わらない見込み（O4 は写真モードで出さない）。
- V3 で初めて出た `iphone-portrait-pinch-hint.png` の警告（take 1 が 75 s）は、出ても今の決まり（2 回とも外れたら良い方を残す）で読む。2 回続けて出たら記録する。

### 6.4 関門 3 と写真

- 関門 3 の数（§5.6）は 1.5 と同じ。
- お知らせの写真の段は外した（L51。0k-29 は取りやめ）。段「Terms notice shots (1.5.1)」・出力の行・成果物 `terms-notice-shots` は無く、l10n-shots のジョブの上限は 1.5 と同じ **155 分**（V3 で 61.62／155 分）。
- Duo（0k-30）: `r151` の commit で duo.yml を `workflow_dispatch`（job=shots）。DuoLayoutUITests 5（4＋飛ばし 1）、写真 16 が V3 の Duo（47537468834）と強い差 0（決め 8 のガラスの縁を除く）。**V ○ はこの Duo を含む**（§8.1 の V の行）。

### 6.5 確認ページの材料

- TestFlight 1.5.1: タグ `r151-v-<確かめた commit>` から testflight.yml を dispatch。ビルド 37 以上（36・35・34・33・32 は道具が拒む）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら**、V をやり直し（宣言から）、新しいタグと新しいビルドを作る（§8.5）。
- 確認ページ（Artifact、公開しない）: `confirm151/build_page151.py`（`BUILD_MIN = 37`、行 1〜21（`ROWS = 21`。第 5 版で 19 から直す）。§9）で作る。O4 の一文、新機能の文（16 か国）、審査メモ、SUPPORT の差、**公開の日に入れる物**として今のプライバシーポリシーの小さな直し（`docs/legal151/SMALL_FIX_NOW.md` の字。「この内容で入れてよい」が含む物の 1 つ。0k-44）。**写真は確かめた commit と同じコードの run と Duo の物だけ**を使う。第 5 版から、ページの 7 に「確かめで見つけた事」（受け入れた物と、アプリについて見つけた事。`build_page151.FINDINGS`、確かめた commit に結ぶ `base151.V151`）、8 に確かめ表と §9 の表の下の注を出す。
- **承認の commit の守り**（1.5 の §15.12 の守りと同じ形）: 承認の commit は (1) タグ `r151-v-<確かめた commit>` の子孫、(2) その commit の木の契約が §9 の 21 行（行 1〜21。道具の `TABLE_ROWS = 21`。第 5 版で 19 から直す）と契約の版（頭の版の行が §13 の最後の版の行と同じ）を持ち、V の木の契約より版が古くなく、版が同じなら §9 が V の木と 1 字も違わず、版の日が今日より後でない（§9 を替える時は版を上げる。第 5 版はこのため。道具の `contract_vs_v_problems`）、(3) 確かめた commit との差が docs だけ（`git diff r151-v-<commit> <承認の commit> -- Sources TegakiKit Tests tools .github project.yml` が空）。`2bbcdfb`（1.5 の承認）と、V より前の commit は拒む。
- 規約の確認ページ（D2 の早い所。0k-25。**12/9 に見ていただいた。L51 の後は使わない**。以下は第 3 版の字のまま）: 改定後の利用規約・プライバシーポリシーの全文（日本語・英語）、変わる所の一覧、お知らせの字（アプリ・SUPPORT・今のページの頭の行）、施行日、**§0.4 の問い 2（L46 の字を引く）と問い 3（新しい 4 つの URL と「他の Pages を公開しない」お約束）**、今のプライバシーポリシーの小さな直し（P-5 の Google でない所の 3 点と、「手書きを書き出す」の PDF の例外（ja :3・:42・:127・:128、en :7・:46・:131・:132）。§7.6。字と行は `docs/legal151/SMALL_FIX_NOW.md` の §1.3〜§1.5・§2.3〜§2.5、Web の行は §3）。

### 6.6 控え（S0'）

- V3 の成果物は API で 12/12 22:4x JST ごろ消える。**12/10 まで**に、J-4・l10n・blank・memo・palette・span-app・span-my・language・fixed-rows・XCUI・event-shots の zip を `~/.local/share/tegaki-backup/2026-12-05/v3/`（今は event-shots と pages だけ）と `r151-base/` に控え、`unzip -t` と `shasum -a 256 -c check.txt` を記録する。Duo（47537468834）の zip は控え済み（`~/.local/share/tegaki-backup/2026-12-05/duo/`）。

---

## 7. 文字・訳・App Store

**この節の文は全部「要本人承認」の下書き**。本人に見せる前に、R が逆翻訳で読み、リードが直す。

### 7.1 アプリの文（新しいキー 1。要本人承認）

| キー | ja | en |
| --- | --- | --- |
| `sync.footer.events` | 予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。このアプリは、開いた時・開いている間・画面の上の雲のボタンを押した時に、予定を取りに行くよう iOS・iPadOS に頼みます。 | Events are the ones iOS or iPadOS has brought to this device from each calendar. The app asks iOS or iPadOS to fetch them when you open it, while it is open, and when you tap the cloud button at the top of the screen. |

- L51 でお知らせの 8 キー（`notice.terms.*` 6・`settings.info.termsNotice`・`.detail`）を外した。字は ec62ec4 の木のこの節に残る。
- ほかの 8 言語（de・es・fr・it・ko・pt-BR・zh-Hans・zh-Hant）は X が訳す（`GLOSSARY` §11 の語。「雲のボタン」は en "cloud button"、de „Wolken-Schaltfläche“、fr « bouton en forme de nuage »、ko "구름 버튼"、zh-Hans "云朵按钮"、zh-Hant "雲朵按鈕"、es "botón de la nube"、it "pulsante a forma di nuvola"、pt-BR "botão da nuvem"）。R が逆翻訳を `REVIEW` の新しい §25 に書く。

### 7.2 新機能の文（16 か国。要本人承認）

- 置き場: ja は `docs/store/ja/whatsnew.txt`、ほかは `source-ja/whatsnew.txt` から 11 の訳（de-DE・en-US・es-ES・es-MX・fr-FR・it・ko・pt-BR・pt-PT・zh-Hans・zh-Hant）、en-GB・en-AU・en-CA は en-US の写し、fr-CA は fr-FR の写し。ja 以外の最後の行は AI の訳の断り。逆翻訳は `REVIEW` §26、提案は `PROPOSALS_1_5_1.md`、`locales.json` の `whatsnewSource`。道具は `whatsnew151`（点の数・NOTE_EDITS・L-9 のバイト・**Unicode の Emoji=Yes の字を全部**拒む。☁ ⚙ ↶ ™ ® © はその例で、`Emoji` の性質の表から作り、一覧を道具に書き込まない）。
- 決まり: 秒や回数を書かない。Google の名前を書かない（審査 2.3 の見込み【未確認】）。☁（U+2601）・⚙（U+2699）・↶（U+21B6）・™・®・© を使わない（Connect が絵文字の記号を拒む。1.4.5 で 409）。「›」は前に通った。

**ja（4 点）**:

> ・ほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても出やすくなりました。てがきカレンダーを開いた時、ほかのアプリから戻った時、開いている間もときどき、てがきカレンダーで予定を作ったり変えたりした後にも、iOS・iPadOS に予定を取りに行くよう頼みます（取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます）。
> ・画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、手書きの同期の様子にかかわらず、押すたびに予定も取りに行くよう頼みます（これまでは、手書きを送っている途中などには頼まないことがありました）。
> ・予定の編集の画面で保存や削除をする前に、予定を読み直すようにしました。ほかの端末で消された予定は、その変化がこの端末に届いていれば、古い中身で書き戻しません。
> ・iPad と iPhone の両方をこの版にすると、どちらの端末でも予定が出やすくなります。手書きのデータは変わりません。

**en-US（4 点）**:

> • Events created or changed on your other devices or in other apps now show up more readily, without opening the Calendar app. The app asks iOS and iPadOS to fetch events when you open it, when you come back from another app, from time to time while it is open, and after you create or change an event in the app (iOS and iPadOS decide whether and when to fetch).
> • The cloud button at the top of the screen and “Sync Now” (Settings › Sync) now always ask for events too, whatever the handwriting sync is doing (before, they sometimes did not ask, for example while handwriting was being sent).
> • The event editor now reads the event again before it saves or deletes, so an event deleted on another device is not written back with old details, once that change has reached this device.
> • Update both your iPad and your iPhone to this version so events show up more readily on both. Your handwriting data does not change.

（L51 で 4 つ目の点（規約の改定）を 16 か国とも外した。行頭の記号は今の en-US の whatsnew の形「•」に合わせる。アプリは「the app」と呼ぶ【事実: 今の `docs/store/en-US/whatsnew.txt` は「the app」と書き、「Tegaki」とは書かない。en の名前は `name.txt` の 1 行目「Tegaki Calendar」】。ラベルの Sync・Sync Now は `Localizable.xcstrings` の en と同じ。）

### 7.3 審査メモ（要本人承認）

- 4,000 バイトまで（L-9 は UTF-8 のバイトを最後の改行を除いて数える）。今の 1.5 のメモは `wc -c` 3,999、L-9 3,998 で、ほぼ余りが無い。**1.5 の 3〜6 行目（What is new in 1.5）を下の 3〜5 行目に替え、14 行目（1.5.1 では 13 行目）の「elapsed and sync times」を「elapsed, sync and event-fetch times, calendar kinds and counts」（D2 の事実の確かめで、記録にカレンダーの種類も書くので足した）に、28 行目（1.5.1 では 27 行目）の日本語の要約を替える**。下の形で L-9 **3,494** バイト（L51 で 3 つ目の点（規約の改定のお知らせと Google の文）と要約の規約の部分を外した後に `docs/store/review-note.txt` を数えた。`wc -c` 3,495。外す前の ec62ec4 は `wc -c` 4,000・L-9 3,999）【第 1 版の数え（3,983）: 事実: 第 1 版で試しに組んで数えた 3,979 に、2 の「届いていれば」の直し（+4 バイト、`if it was deleted or moved on another device,` 45 → `if another device's deletion or move has arrived,` 49）を足した。D2 で W が組み直して数え直す】。

```text
What is new in 1.5.1
1. The app asks iOS to fetch calendar events on launch, on return to the foreground (again 5 s and 15 s later), about every 60 s while open (not in Low Power Mode or on a Mac) and 2 s after its own event edits; never in the background. The cloud button and Settings > Sync > Sync Now always ask too, whatever the handwriting sync state.
2. Before a save or delete in the event editor, the event is read again; if another device's deletion or move has arrived, "The event cannot be found" appears and nothing is written.
```

日本語の要約（27 行目）:

> 予定を iOS に取りに行かせる時を増やした（起動・戻り・開いている間・自分の書き込みの後。裏ではしない）。雲のボタンと今すぐ同期は必ず頼む。編集の保存の前に読み直す。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。

- L51 の後、審査メモに Google の名前は出ない（3 つ目の点を外した。`grep -c Google docs/store/review-note.txt` は 0）。

### 7.4 SUPPORT（docs と Web。要本人承認）

- 置き場: `docs/SUPPORT.md`・`docs/SUPPORT.en.md`（D2 で `r151` へ）、Web の `app/support.html`・`app/en/support.html`（Web の枝 `r151-legal`、公開日に `release151 web`）。「最終更新」を書き替える。
- お知らせ（「## お知らせ」の一番上の規約の改定の行）は足さない（L51。0k-43）。
- **「同期の間隔」の行**（ja :329、en :334、Web :302・en :305）の最後に足す:
  > 1.5.1 からは、アプリを開いた時、ほかのアプリから戻った時、開いている間もときどき、アプリで予定を作ったり変えたりした後にも、iOS・iPadOS に予定の取得を頼みます。画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、押したときは、手書きの同期の状態にかかわらず頼みます。
  - en: "From 1.5.1, the app asks iOS or iPadOS to fetch events when you open it, when you come back from another app, from time to time while it is open, and after you create or change an event in the app. The cloud button at the top of the screen and Sync Now (Settings › Sync) ask whenever you tap them, whatever the handwriting sync is doing."
- **新しい問い**（「予定が出ない」（ja :57、en :62）の後）「ほかの端末や Google カレンダーで変えた予定が、なかなか出ない」:
  > 1. 画面の上の雲のボタンを押して、1 分ほど待ってください。
  > 2. Google カレンダーの予定は、iOS の「データの取得方法」で届く間隔が決まります。設定 → アプリ → カレンダー → カレンダーアカウント → データの取得方法 で、Google のアカウントを「フェッチ」にし、「15 分ごと」などを選んでください（iOS 17 では 設定 → カレンダー → アカウント → データの取得方法）。「自動」だと、充電中で Wi‑Fi のときしか取得されないことがあります。
  > 3. 「カレンダー」のアプリを開き、一覧を下へ引いて更新してください。
  > 4. それでも出ないときは、icloud.com か calendar.google.com で、予定がそのカレンダーに入っているかを見てください。
  >
  > てがきカレンダーで作ったり動かしたりした予定は、すぐ端末のカレンダーに保存されます。ほかの端末に届く早さは、iCloud や Google と iOS が決めます。
  - 「予定が出ない」の 5 の最後に 1 文:「ほかの端末で変えた予定がなかなか出ないときは、下の問いも見てください。」 en は `SUPPORT.en.md:66` の語に合わせて W が作る。
- **「iPad と iPhone で版が違うと？」**（ja :282、en :287）に 1 文（K-8）:
  > 1.5.1 の予定の取りに行きは、その版にした端末で働きます。予定と手書きのデータは変わりません。
  - en: "The event fetching of 1.5.1 works on the devices you have updated. Events and handwriting data do not change."
- **O5**（設定の一文と同じ字を、「同期の間隔」の行の前の段落に）: ja「予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。…」（§7.1 の `sync.footer.events`）。

### 7.5 文書

- `docs/R1_5_1.md`（記録）、`docs/M7_PLAN.md`（1.5.1 の行・1.5 の §11.1 の残しを 1.7 以降へ）、`docs/GLOSSARY` §11、`REVIEW` §25（アプリ）・§26（店と Web）、`PROPOSALS_1_5_1.md`、`locales.json`。
- 改定後の全文（`docs/TERMS_20270215*.md`・`docs/PRIVACY_20270215*.md`）と今の `docs/TERMS*.md`・`docs/PRIVACY*.md` の頭の行は無い（L51。下書きは 1.5.1 の木から消す。控えは `r151-w-legal` 9e00cba。0k-49）。`docs/PRIVACY*.md` は公開の日に §7.6 の小さな直しだけ。

### 7.6 今のプライバシーポリシーの小さな直し（公開日に）

> 第 3 版までのこの節（規約とプライバシーポリシーの改定の文。施行日 E・日付つきのページ・今のページの頭の行・E の日の入れ替え・T-1〜T-10・P-1〜P-11・P-6 の 11 点）は、L51 で取りやめた（0k-43）。字は `r151` の ec62ec4 の木のこの節と、`r151-w-legal` 9e00cba の下書きに残る。Google と直につなぐ件を再開する時は、日付と文を作り直し、本人の言葉をもう一度いただく（0k-49）。

**決まり**:

- プライバシーポリシー §10（`docs/PRIVACY.md:81-83`）: 大きな変更は「施行前にアプリ内とサポートページで」知らせる。小さな文言の修正は「最終更新」を更新するだけ（:83）。下の直しは、この小さな直しとして入れる（当たるかの法律の判断はしていない。§12.1 の 10）。
- **公開日** ＝ 1.5.1 が日本の店で「配信中」になった日（段階的な公開はしない。§8.1 の段の T0（道具の写し）とは別の物）。
- **今のプライバシーポリシーの小さな直し（公開日に）**: §3「何に使うか」（`docs/PRIVACY.md:38-41`）は、1.5 の公開から 1.5 の働き（予定の複製・長押しや「＋予定」での作成）を書いていない（0i-34）。そこに、予定の複製、手書きからでない予定の作成、iOS・iPadOS に予定の取得を頼むこと の 3 行を足す。あわせて、「手書きを書き出す」の PDF（開いているページの予定が入り、利用者が選んだ先へ送れる）の例外を、要約・「何をしないか」・付録 B の 2 行に入れる（1.0 からの書き漏れ）。どちらも今の利用者に正しくないため（Apple 5.1.1(i) はポリシーが正しいことを求める）、公開日に今の `privacy.html`（ja・en）と `docs/PRIVACY*.md` に入れ、「最終更新」を替える。Google と直につなぐ字は無い。
  - 字は `docs/legal151/SMALL_FIX_NOW.md`。**`r151-w-legal` の 9e00cba とバイトまで同じ**でなければならない（`asc151/legal151.py` が比べる）。1 字でも替えたら、確認ページを作り直し、言葉をもう一度いただく（§8.5）。
  - 認めていただいた言葉: 本人の 12/9 の「規約の改定はこの内容でよい」（`docs/R1_5_1.md` の「本人の言葉（2026-12-09 17:5x JST…）」）。その言葉の読み方が、この直しを名指しで含む（「今のプライバシーポリシーの小さな直し（使い方の 3 行と PDF の例外）」）。改定を取りやめても、この直しに新しい言葉は要らない（0k-44）。
  - その言葉は取りやめた改定の確認ページへの物なので、TestFlight 1.5.1 の確認ページに**「公開の日に入れる物」**としてこの直しの字を載せ、「この内容で入れてよい」が含む物の 1 つに挙げる（新しい言い回しは作らない。0k-44、§6.5）。
  - `SMALL_FIX_NOW.md` の地の文は、取りやめた日付つきの下書き（改定後の全文の PDF の字）と改定の言葉を指したまま（バイトの守りのため替えない）。下書きは 1.5.1 の木から消す（0k-49）が、9e00cba に残る。
- **日付つきの 4 つのページ**（12/10 02:38 に Web main f2c5681 で公開、どこからもつながなかった）: **外した（0k-45）**。本人 12/10 19:2x の「4 つのページを外して良い」の後、4 つを消す 1 commit 625038a（木は bf8e9ba と同じ）を 19:27 に Web main へ早送りで push した（f2c5681..625038a）。19:28、Pages の build の後に、4 つの URL が 404、今の利用規約・プライバシーポリシー・SUPPORT のページ（日本語・英語）が 200 で中身が repo とバイトまで同じことを確かめた（`docs/R1_5_1.md` の「L51」の節）。
- 今のページの頭の行、SUPPORT のお知らせ、E の日の入れ替えは無い（L51）。

---

## 8. 段取り・役・出し方

### 8.1 段

| 段 | 目安 | 中身 | 関門 |
| --- | --- | --- | --- |
| S0 | 12/9 夜〜12/10 | 契約の見直し（リード）。V3 の数を写す（iPad 13 の予定の指 12（11＋飛ばし 1）の書き方を V3 のログで決める） | リードの見直しの直しが入った版 |
| S0' | 12/10 まで | V3 の成果物の控え（§6.6） | `unzip -t`・`shasum -c` が全部 OK |
| T0 | 12/10 | 道具の写し（§8.4）。`test/run_all151.sh` の偽のテストが緑。偽の Connect の試験に、名前の守りを入れる: `asc151` が 1.5 の版 8dc12a36・appInfo 4156b4b9・提出 4034d661 と、ビルド 36 以下に書き込まない（書けば止まる）。写す前の道具は、今 scratchpad にある `asc15`（`release15` を含む）・`confirm15`・`web15`・`d4watch15`（動いている間）が、写す前とバイトまで同じ（`shasum -a 256` の一覧を写す前と後で比べる） | 偽のテスト緑・名前の守りの試験が緑・古い道具の差 0 |
| T0' | 1.5 の D5 の後（1.5 の公開の後） | 道具の結び直し（1.5 の §15.9 と同じ形）: `PREV` を公開中の 1.5 に結び直し、1.5 の公開の後の値で `R15`・`WEB_LIVE15`（1.5 の Web main の commit）を埋めて、偽の試験を回し直す。結び直す前に 1.5.1 を提出しない | 偽の試験が緑（D4 の関門 3） |
| D0 | 12/10〜12/11 | c1〜c4（§6.1）。G1（`r151-w-diet`）→ `r151` の push ＝ D0 の通しの run | 下の D0 の関門 1〜10 |
| D1 | 12/10〜12/13 | 作り（Y・S・U・Z・X）。役の枝 `r151-w-<役>` をまとめの枝 `r151-w-all` に `--no-ff` で集め（役ごとの速い道は省いてよい。1.5 の §14.18）、`r151-w-all` の速い道が全部緑になってから `r151` へ **1 回だけ** push ＝ D1 の通しの run（§6.2）。U の枝（X3 が `docs/TERMS_20270215.md`・`docs/SUPPORT.md` の日付の字を読む）と**同じ時に**、W が改定後の全文の下書き（施行日の字だけでも）と SUPPORT の日付の行を `r151-w-all` に入れる（入れないと X3 で速い道が赤になる）。**済んだ段**（L51 で X3・下書き・お知らせを外した） | `r151-w-all` の速い道の緑、D1 の通しの run の緑（揺れの決まりの範囲で）、凍結 200、§2 の画面の字の守り（ソースの字を読むテストの数が D0 と同じ）、新しいテストが §5.4 の数（59。L51 の後は 53） |
| D1c | 12/12〜12/13（D1 の通しの run が終わってから） | 変異（`r151-q-m1`。§5.7 の手順 (1)〜(4) で表を決めてから）、Duo（dispatch。見込みを読む） | 変異の表とちょうど同じ、Duo 強い差 0 |
| D2 | 12/11〜12/13 | 文（訳・逆翻訳・SUPPORT・審査メモ・新機能の文）。規約の確認ページ（0k-25）は 12/9 に済んだが、L51 で取りやめた（0k-43） | L-9 ≤ 4,000、店の文に Emoji=Yes の字 0（`whatsnew151` が全部を拒む。§7.2）、16 か国 |
| V | 12/12 夜〜12/13 | **V の宣言（§5.6 の数）を run の前に `docs/R1_5_1.md` へ commit**（`[skip ci]` の記録の commit）→ `r151` の通しの run → 緑の後に、同じ commit で Duo（duo.yml を dispatch、job=shots） | 宣言どおり。**Duo も** DuoLayoutUITests 5（4＋飛ばし 1）・写真 16 が 47537468834 と強い差 0（決め 8 のガラスの縁を除く）。通しの run と Duo がそろって V ○ で、その後にタグ `r151-v-<commit>` |
| D3 | 12/13〜12/14 | TestFlight（ビルド 37 以上）、確認ページ、本人の確かめ表（§9） | 表が全部 ○（— の許される行（2・3・11・18）のほか、行 4〜8 の「△（iOS）」は §9 の決まりのとき。行 20・21 が × のときは、D4 に進まない。リードが写真と行 17 の形の記録を読み、本人に (i) まれな欠けが残るのを知ったうえで 1.5.1 を出すか、(ii) 直しを待つ（コードを直すなら V からやり直し、新しいビルド、§8.5 の行 1・20・21）かを、やさしい言葉で尋ねる。(i) を選ぶ本人の言葉があるときだけ、その行を「× を受け入れた」として数える（L75 の (3)・L104））、「この内容で入れてよい」 |
| D4 | 12/14〜12/16 | 審査へ提出（§8.4） | D4 の関門 1〜8（5・8 は L51 で外した） |
| D5 | 審査が通った日 | 公開と後片付け（§8.4） | 日本の店で 1.5.1 が配信中、**公開日**の記録、今のプライバシーポリシーの小さな直しと SUPPORT の足しが Web にある |

- 外の締め切りは無い（L51。施行日 E と 2027-01-08・01-15 の締め切りを外した）。

- この表の **T0**（道具の写し）・**T0'**（道具の結び直し）は段の名前。1.5.1 が店で配信中になった日は **公開日** と呼び、T0 とは書かない（§7.6）。

**D0 の関門**:

1. P1〜P5 が全部 ○、G1 が ○（c1〜c4 の全部で。凍結の段も緑）。
2. D0 の通しの run の 8 ジョブが緑（揺れの決まりの範囲で）。
3. 段の一覧が V3 と、足した凍結の 2 段のほか同じ（G2）。
4. 凍結 200・FAILED 0。DATA_1_1 は 7 行目もまだ元のまま（替えるのは D1）。
5. 数が V3 と同じ（単体 1,382・同期の繰り返し 5,600・KitChecks 43,134・Kit 369・L-1 161・L-2 550・L-6 4,779・UI 117・compat 131・関門 3）。
6. J-4 は宣言の所（版の字）のほか強い差 0。
7. 段「Workflow file sizes」の警告 0・error 0、build.yml ≤ 330,000。
8. env.txt が Xcode 27.2（27B52）・XcodeGen 2.46.0・iOS 27.2 で V3 と同じ。実行環境の版が替わっていたら記録し、写真の合否は同じ UTC の日・同じ版の組でだけ決める（1.5 の決まり）。
9. 速い道（`r151-quick`・`r151-q-*`・`r151-w-*`）で速い道の組だけが走る（G1 で見る）。
10. duo.yml が `r151-duo*` の push か dispatch で起きる（起きることは D1 の通しの run の後の Duo で確かめ、見込みを読む。合否は V の同じ commit の Duo で読む。1.5 の D0 の関門 8 と同じ形）。

**揺れの決まり**（1.5 の §8.1・0i-27 を受け継ぎ（0k-37）、UI の 1 回のやり直しを足す（0k-41）。`EventDragUITests:892` の 2 回目の後の読みは 0k-42）:

- 落ちたジョブは `gh run rerun --failed` で **attempt 3 まで**。取り消し・実行機の止まりは数えない。
- **同じテストが続けて 2 回、同じ形（同じファイル・同じ行・同じ失敗の字）で落ちたら本当の落ち**。
- 実行機の型の 5 つの字（「Failed to terminate」「Timed out while evaluating UI query」「background assertion」「Timed out while launching」「the canvas never settled」）は揺れと読む。
- **新しい時機のテスト（§5.4 の `EventFetchPacerTests` ほか）は厳しく読む**: XCTAssert の値が違う落ちは、1 回でも本当の落ち（立て役の時計なので揺れない）。
- 写真の抜けは `rerun --job` で埋めてよい。
- **UI テストの 1 回のやり直し（0k-41。D1 の直しの run の 3 回目の後に足した）**: ジョブ「UI tests (iPhone)」と Blank の段「Palette UI tests on the 13-inch iPad」は、xcodebuild の `-retry-tests-on-failure -test-iterations 2` で、落ちたテストをその場で 1 回だけやり直す（Xcode 27.2（27B52）の macOS の小さなパッケージで手元で確かめた。シミュレータの UI テストではない: やり直しで通れば「** TEST EXECUTE SUCCEEDED **」・終わりの値 0、2 回とも落ちれば「** TEST EXECUTE FAILED **」・65、落ちた後のやり直しで XCTSkip でも SUCCEEDED・0。ほかのわけで赤の時、xcodebuild の「Failing tests:」の一覧はやり直しで通った・飛ばしたテストも挙げるので、その一覧でなく段の一覧で読む）。段「UI tests that passed only on the retry (1.5.1)」（Blank は同じ段の中の行）がやり直したテストの名前と、落ちた回の `error:` の行（ファイル・行・字）を出す。読み方:
  - やり直しで通ったテストは、次の 3 つを除いて通ったと数える。リードは名前と落ちた回の行を記録（`docs/R1_5_1.md`）に書く。
  - **除く 1（0i-27）**: `EventDragUITests`・`EventShotsUITests` の落ちた回が XCTAssert の値の違い（`pk`・`ink`・`events.state` の値など）で、実行機の型の 5 つの文でない時は、やり直しで通っても 0i-27 のとおり本当の落ちとして扱い、原因を記録に書くまで D1・V を ○ にしない。
  - **除く 2**: 落ちた後のやり直しで飛ばした（XCTSkip）テストは通ったと数えない（段が「skipped on the retry after a failure」と出す）。原因を記録に書くまで ○ にしない。
  - **除く 3（続けて 2 回）**: 同じ attempt の中の 2 回（元とやり直し）が同じ形（同じファイル・同じ行・同じ失敗の字）で落ちたら、上の「同じテストが続けて 2 回」に当たる（ジョブは赤）。実行機の型の 5 つの文でも同じ（1.5 の §8.1 が 5 つの文を揺れと読むのは、落ちたテストが attempt ごとに違う時だけ）。また、同じテストが 2 つの run（または attempt）で続けてやり直しに頼り、それぞれのやり直しの前の落ちが同じ形なら、ジョブが緑でも本当の落ちとして直す（D1・V を ○ にしない）。
  - 数は名前で数える（§5.6。「Executed N tests」はやり直したテストを 2 回と数える）。やり直したテストの写真の手書きの警告（`xcui_ink.py`）は前の回の写真を比べるので読まない（やり直しの回の写真は「#2」の名前で「行が無い」と出る）。段「EventDragUITests' second presses」は、やり直したテストの「attempt 2」の行を 2 回ずつ出しうる（どちらの回かの印は無い）。同じジョブの元とやり直しの両方で「the press came as a tap (…), attempt 2」の行が出たら、1.5 の「2 つの run で出たら本当の落ち」（`docs/R1_5.md` の 1.5 D1'' の決まり）に当たると読む。やり直した `HeaderRoomUITests` の「header room:」の行（関門 3 の UI 8 行）は、「started (Iteration 2 of 2)」の後の行だけで読む（元の回の行は止まりで欠けた枠「-」を含みうる）。段の一覧の字は 1 行 300 字・1 本 6 行までなので、同じ形かどうかは成果物の `ui-tests.log` で比べる。
  - わけ: D1 の直しの run 48343112833 は UI のジョブを 3 回とも別のテストで落とした（`EventDragUITests:2024`・`EraserAndBelowDayUITests:791` の「Timed out」、`EventDragUITests:892` は「ink-canvas」の問いが約 115 秒止まった後の指の動き）。26 の UI のログの調べ（`docs/R1_5_1.md` の D1 の直しの run の節、Workflow wf_0f5bbd54-8dd。疑う役も否定できなかった）で、XCUI の問いの止まりは 1.5 のままのコード（D0 55a6eb9）にも同じ日に出ており、コードでなく日で固まっていた。1 run におよそ 1 回、アプリの起動のすぐ後に来る。テスト 1 本の落ちはおよそ 1%（1,337 本中 13・537 本中 5）だが、ジョブは 1 回目で 1.4.5・1.5 の頃 13 回中 10 回、1.5.1 で 3 回中 3 回赤だった。
- **`EventDragUITests:892` の 2 回目の後（0k-42。run 48450056105 の attempt 1 の後に足した）**: D1 の直しの run の 3 回目と run 48450056105 の attempt 1 で、`testOnASundayFirstWeekTheSampleMovesToTheNextColumn` が同じ形（:892、時刻を除いた行がバイトまで同じ）で落ちた。上の「続けて 2 回」と除く 3 の最後の文で本当の落ち。1.5.1 のコードは関わらず、XCUI の問いの止まりの後に指の押し下げがアプリに遅れて届き、1.0 秒の押しがアプリから見て長押しの 0.7 秒に届かず、PencilKit が線として残した（`docs/R1_5_1.md` の L50）。凍結のテストなので §5.1 の「直せなければ止めて、契約を直す」で、このテスト 1 本だけ押す時間を `Rig.hold`＋0.6 秒（iPhone 1.6 秒、iPad 1.4 秒）にした。値の確かめは 1 字も替えず、:892 の行も同じ。読み方:
  - **厳しい読み**: 直した後のこのテストが、通しの run で（試し `r151-alt-drag1` の probe の部は除く。late500old・late1200・off はわざと線の形で落ちる作りで、試しの見込みで読む。試しの asis の部が線の形で落ちたら、試しの × として止めて直す）、どの回（元でもやり直しでも、どの attempt でも）でも線になった形（:892 で歯科が動かず、pk・ink が 2 → 3、印の後の trace に Df・B・Uf・E・C+1 があり EP・EPx・EM が無い）で 1 回でも落ちたら、3 回目として本当の落ち。0k-41 のやり直しで通っても、ジョブが緑でも、D1・V を ○ にしない。緑を待って回し直さない。止めて、P2（下）かアプリの調べに進む。ほかの形の落ちは、上の決まりと 0i-27 のとおりに読む。
  - **見張り（関門の外）**: 通しの run のたびに、このテストの「the trace after the mark」の行の Df→Uf を読む。その機の操作の長さ（同じ回の「pressed … its own N s」の N）− 300 ms より短ければ（iPhone の UI のジョブは 2,616 − 300 = 2,316 ms。iPad の fixed-rows-shots は押す時間が 1.4 秒で操作の長さが違うので、その回の its own で読む）、「余りが吸った遅い指」として記録に書く（合否には入れない）。
  - **P2（3 回目の時だけ。今は作らない）**: このファイルの形（`pressForCreateHere`・`cameAsATap`）で、門のある 2 回目の押しを足す。アプリの時計で次の全部の時だけ押し直す: 印の後に EP・EPx・EPp・ED・EM が無い。Df・Uf（Df の後）・B・E・C+1 が 1 つずつ。pk と ink が 6 秒のうちに 1 つずつ増えた。Df→Uf が操作の長さ − 150 ms より短い（押し下げが遅れて届いた印）。その時は、`noFailureSince` → ↶（`enabledButton(Words.toolbarUndo)`）で pk と ink が 8 秒のうちに戻る → 本が替わらない（`stillAsBefore`）→ そこで初めて「<name>: the press was taken as a stroke (…), attempt 2」の行を出す（段「EventDragUITests' second presses」の grep に当たる）→ もう一度押す。この行が 2 つの run で出たら本当の落ち（`cameAsATap` の行と同じ数え方）。時どおりに届いた押しの落ち（アプリの欠け）はすぐ落ちる。P2 も凍結のテストを替えるので、作る時は契約の直しと `TESTS_1_5` の 1 行の作り直しがまた要る。
  - **パレットの見張り**: run 48450056105 の attempt 1 の Blank の段で、`PaletteMoveUITests.testThePeekedBarHasTheMoveButton` の 1 回目がアプリのクラッシュ（XCTest のアプリの中の問いが 60 秒の上限を越えた後の XCTest の assertion。アプリの欠けではない）で落ち、やり直しで通った。初めてなので通ったと数えた。次の run で同じテストがまたやり直しに頼り、落ちた回の行が同じ `<unknown>:0: … com.syfan0.tegakicalendar crashed` なら、除く 3 で本当の落ち。`tools/ci/retried-tests.sh` は 0k-42 でクラッシュの行（`<unknown>:0`）も出すようにした（前は `<file>.swift:<line>` の行だけで、クラッシュの行が段の一覧に出なかった）。
- **`EventDragUITests:365` と同期の段（0k-50・0k-51。V1 run 48500259686 の後に足した）**: V1 の iPad で `testReleasedInPlaceTheMenuDuplicatesAndDeletes` が :365（「let go in place, the menu 「開く」「複製」「削除」 did not come」）で落ちた。除く 1（0i-27）で本当の落ち（初めての形）。原因は、実行機の止まりで遅れたタップが紙に落ち、PencilKit の編集メニューが押す所にかぶったこと（`docs/R1_5_1.md` の「V1（48500259686）の読み」の節、L53）。凍結のテストなので §5.1 の道で、遅れたタップの後の押し直しの前に PencilKit のメニューを閉じる（0k-50）。同じ run で、同期の段は 20 分の上限で止まって中身が読めず、Build and test のジョブは上限を越えた（0k-51 で上限を上げ、観る段を足した）。読み方（V2 の宣言に前もって書く。L53）:
  - **:365 の形**: このテストの「let go in place, the menu … did not come」の XCTFail が V2 のどの回で出ても、V1 と同じ形の 2 回目で本当の落ち（0k-50 で行が動いても同じ）。0k-50 の新しい字「PencilKit's own menu stayed over the press point after a late tap; not pressed again」の落ちは、0i-27 で本当の落ち（1 回目）。late の行と 0k-50 の 2 つの行（「no PencilKit menu after …」「closed PencilKit's own menu before attempt 2 (…)」）は見張り（関門の外）。 **L54 で足した**: 形は次の直しを選ぶためだけに分けて読み、結びは替えない（V2 は ×）。(i) 写真「<name> — no menu」が編集のシート「予定を編集」なら、押しがタップとして届いた形（試し `r151-alt-menu1` の iPhone の回 1 と同じ）。(ii) 写真が紙と PencilKit のメニューなら、0k-50 が閉じる前に押した形。(iii) どちらでもなければ新しい形。同じテストの同じ回で :365 より前に 5 つの字の落ちが記録されていても、:365 の読みは替わらない。0k-50 の 2 つ目の形の新しい落ちの字も「PencilKit's own menu stayed …」の頭で、上の読み（0i-27 で本当の落ち）に当たる。ただし XCTest の誤りの字を含みうる 3 つの字（「… on the bar to tap between: 」「no frame of PencilKit's menu row to keep the tap off: 」「… could not be read again: 」）の後に 5 つの字のどれかがある時の読みは、V2 の宣言（4a の決め 2）で決める。iPhone ではタップしないので、PencilKit のメニューが出たらこの字で落ちる（本当の落ち）。
  - **同期の段**: 上限（30 分）で止まったら、観る段「Sync engine tests, what their log holds when they did not pass (1.5.1)」の行で読む。終わりの無い started のテスト（「open: …」）があれば、その名前で上の決まりを当てる（同じテストが続けて 2 回なら本当の落ち）。テストの行が無いか、テストの間で止まった時は、名の出たテストの無い実行機の側の止まりとして `rerun --failed`（attempt 3 まで）。V1 の止まりは、どのテストの 1 回目にも数えない。名の無い止まりが V2 の中で 2 回続いたら、回し続けずに止めて読む。
  - **ジョブの上限**: 越えたら写真の抜けとして `rerun --job`（attempt 3 まで。回し直しの間も通しの run と数える）。
  - **試し**: `r151-alt-menu1` の late-nofix と late-fix-month はわざと落ちる作りで（late-fix-phone も `checkInkStays` で落ちうる）、試しの見込み（`docs/R1_5_1.md` の L53）で読む。§8.1・0i-27 は試しに当てない。asis・late-fix・late-fix-delete・late-fix-ro が見込みのとおりでなければ、試しの × として止めて直す。 **L54**: 1 回目（run 48566405559）は ×（asis は道具の誤りで走らず、late-fix の 3 つの部は題のタップで閉じた後に紙が上端へ動いて落ち、iPhone は回 1 の最初の押しがタップとして届いて :365）。2 回目は `r151-alt-menu2`（h2'' の上。取り込まない）: late-nofix を外し、inert（メニューの無い時に同じ点を 1 回タップし、画面・「指でも書く」の値・帯の 2 つの枠が替わらず、「動かす」の選びが出ない）と判定しない暖機を足し、asis は `-test-iterations` なしで回す。late-fix・late-fix-delete・late-fix-ro は、帯のタップの閉じた行を見込みにする。late-fix-month は 1 回目と同じく、わざと落ちる作り。見込みの表は `docs/R1_5_1.md` の L54 の節（iPad 54 行、iPhone 7 行）。全部 ○ でなければ試しの × として止めて直す。§8.1・0i-27 は試しに当てない。
- **手書きの写真の段の中の撮り直しと V3 の 3 本（0k-52。V3 run 48689199149 の後に足した。L56・L57）**: V3 の attempt 1 で、palette の `ipad13-portrait-month-top` の手書き 3 本が無く（1.5 の V3 と強い差 5,009）、span-my の `ipad13-portrait-month-overview` の黄色のマーカーが x≈400 px（PencilKit の 512 lu のタイルの境）で切れた（強い差 2,142）。どちらもデータは全部あった（`pk=3;ink=3`・`pk=15;ink=15`）。撮った時に描き終わっていなかった見込み（palette は起動し直しの後の最初の起動）で、アプリの欠けの証拠は無い（「遅れて来る」か「来ない」かは分からない）と読んだ。（**この読みは L74・0k-59 で直した**: 12/14 の手元の測りで、この形の欠け（データはそろい、PencilKit のタイルの単位で欠ける）は待っても出ない「来ない」欠けで、アプリの描く順の欠けと分かった。V3 の 2 枚も同じ形の見込み【推定】）2 枚を埋めるには数える回し直しが合わせて 3 回要り、上限の 2 回を越えるので、V3 は V でない（L56。本当の落ちは 0）。替えるのは CI・tools と凍結でない `PaletteShotsUITests.swift` だけ（0k-52）。読み方（V4 の宣言に、V4 の run の前に写す。L57）:
  - **段の中の撮り直し**: span-shots の写真の段「Shots on four devices (SpanShotsUITests)」と span-shots-my の写真の段「The joined months' photos on four devices (SpanMonthYearShotsUITests)」は、台ごとに撮った直後に、palette と span-my の写真の手書きを `tools/shots/ink_ref_xcui_151.tsv`（1.5 の V3 run 47526969816・像 20261123.0387.2 の写真から作った 80 行。今の `tools/shots/ink_ref_xcui.tsv` は替えない）で確かめる（`tools/ci/ink-photos.sh`）。1 つのジョブの走りの 1 つの台で、1 回目の欠けがちょうど 1 枚の時だけ、その写真を同じ台で 1 回だけ撮り直す（その写真のテストだけの xcodebuild を 1 回。1 枚の撮りは 2 回まで）。2 枚以上なら撮り直さない（止め C）。撮り直さない物（警告を出し、1 回目を残す）: 1 回目の行が無いか、1 回だけでないか、`ok=no`（span-my は `ok=no` か `same=no`）の写真、その台でもう 1 回の xcodebuild（`-again`・余白の撮り直し）を使った時（1 つの台でもう 1 回の xcodebuild まで。1.5 の L12）、span-my でその台の最後の xcodebuild が 0 でない時、span-my の組の写真（`ipad11-portrait-month-shift-before|after`）、名前から撮るテストが決まらない写真、その段で 1 回目の欠けと使わなかった撮り直しの写真の欠けが合わせて 3 枚以上になった後（止め B。CI はその段（1 つのジョブの走りの 1 つの段）だけを数える。run の全部は下の止め B のとおり読む人が足す）、読めない写真、枠か段の残りが足りない時。
  - **使う条件**（全部そろった時だけ撮り直しを使う。1 つでも欠けたら使わず、1 回目を残す。取れない・空・無いは「違う」と読む）: (1) 撮り直しの xcodebuild が 0 で終わり、硬い上限・watchdog で止めていない。(2) 撮り直しの写真があり、縦横の大きさが 1 回目と同じ。(3) 行が 1 回目と 1 字も違わない（palette は `palette shot: device=<台> name=<名前> ` の行をバイトまで、除く欄なし。span-my は `span-my shots:`・`span cap:`・`span-my paper:` の 3 つの行を、` attempt=<n>` と `;trace=` から行の終わりまで（時刻）を除いて）。(4) 1 回目と撮り直しの強い差（`shift_pair --max-strong 0`、iPad は `--exclude-rows 20-47`）が 0 か、ink_check の欠けの箱を四方に 48 px 広げた中だけ。(5) 撮り直しの手書きがそろった（欠けなら px の少ない方を残し、警告「stayed short」）。使う時は 1 回目を `ink-retake/<名前>.first-png` へ移し、撮り直しを元の名前に置く。置き替えの `mv` が失敗したら 1 回目を元に戻し、`::error::` と FAILED=1（`span_margins_retake` の誤りと同じ。元に戻せなければその字も出し、写真の数が替わるので止め F）。使わなかった撮り直しは `ink-retake/<台>/<名前>.retake-png`。撮り直しの行・ログ・アプリの出力は `ink-retake/` に分け、写真の数・関門 3 の行（状態の行 71・`toolbar: paperArea=` 14・帯 22）・`palette/lines-<台>.txt`・`lines/<台>.txt`・`paper-area-<台>.txt` には入れない。段の後の確かめ（警告だけ）に palette の 33 枚と span-my の 47 枚（PDF の PNG を含む）を足す。
  - **上限**: 撮り直しの枠は段ごとに 600 秒（段の全部の台で足す）。「段の始まりから今まで ＋ その撮り直しの硬い上限 ＞ 段の上限 − 10 分」なら撮り直さない（段の始まりは `inkp_setup` の時刻で、本当の始まりより数秒遅い。10 分の余りの中）。span-shots の写真の段 110 → 120 分、ジョブ 155 → 165 分（V3 で段 95.05 分・86%、ジョブ 125.65 分・81%。遅い実行機。0k-51 と同じ止まりの守り）。span-shots-my（段 140・ジョブ 160 分）と UI（段 90・ジョブ 105 分）は替えない。上限で止まった段は、今と同じく数える落ち。
  - **遅れの写真**（palette だけ）: 本番の撮り（run_shots と `-again`）に `TEST_RUNNER_TEGAKI_PALETTE_LATE=4` を渡し、縦・`scrolledToo` なし・`panel` なし・`move` なしの写真で、写真と行の後に同じ起動のまま 4 秒待ってもう 1 枚撮る（`palette/late/<名前>.late-png`。本番の写真には触れない。数・確かめ・成果物の PNG の数に入らない。撮り直しの run では撮らない）。1 回目が欠けで遅れの写真がそろえば「遅れ（同じ起動で約 5 秒の内に描けた）」と記録する。遅れの写真も欠けで、読む人が目で線が無い（覆う物のせいでない）と見たら止め E。1 回目がそろい遅れの写真が欠けたら記録だけ（見張り）。`-again` の後は、`palette/late/` に 1 回目の走りの遅れの写真が残りうる（`span_again_set_aside` は `late/` を移さない）ので、起動し直しの走りのログ（`<台>-tests.log`、その走りの始めに新しく作られる）より古い遅れの写真は読まない（`ink-steps.txt` に 1 枚 1 行）。
  - **撮り直しの読み**: (1) 段の中の撮り直しは、GitHub の attempt でも 0k-41 のやり直しでもない。数える回し直しを使わず、attempt を進めない。(2) 撮り直しで足り、使う条件がそろい、止めの形に当たらない写真は、写真の中身の × にしない（最後の写真を 1.5 の V3 と強い差 0 で読む）。1 枚ごとに「手書きの遅れ（撮り直しで足りた）」の 1 回として、台・名前・1 回目の px・タイル・箱・起動し直しの後の何回目の起動か・遅れの写真の結果を記録に書く。(3) 撮り直しても欠けた写真、撮り直さなかった欠け、撮り直しを使わなかった元の写真は、今と同じく写真の中身の × で数える落ち。(4) 撮り直しを使った写真は、1 回目（`.first-png`）も 1.5 の V3 と強い差で読む。欠けの箱を四方に 48 px 広げた外に強い差が 1 画素でもあれば、写真の中身の ×。使わなかった撮り直し（`.retake-png`）も読み、手書きの外の違いは ×、手書きの欠けは止め B の数に入れる。数える回し直しを打つ前に、その attempt の全部の写真の組を読み終える。(5) 撮り直しの回のテストの名の出た落ち（ログは `ink-retake/` に残る）は、どの回でも数える落ち。span-my の段は continue-on-error なので、ジョブが緑でも読む人が数える。撮り直しの `span-my paper:` が `same=no` なら、関門 3 の止めと同じ。(6) **像の違う組**: ink_check が欠けと言った写真は、読む人が 1.5 の V3 と並べて目で見て、見本の線が無ければ（ずれただけでなければ）写真の中身の ×（それ以外の強い差は今のとおり記録だけ）。止め A・B・C・E も、像の違う組では目で線が無いと見た物だけを数える。(7) 撮り直しを硬い上限か watchdog で止めた時は、ジョブ・段・台・字を記録に書く（写真は 1 回目のまま欠けなので (3) の落ち）。暗い写真の撮り直しの後に light に戻っていなければ、その台の後の写真を全部読み直す。(8) 撮り直しは毎回見える形で残る（notice・`ink-retakes.txt`・Summary の数・`.first-png`）。黙って吸わない（1.5 の L16 の形）。CI は撮り直しても欠けた写真でジョブを赤にしない。合否は今のとおり、読む役と確かめる役の強い差の読み。
  - **止めて読む形**（当たったらその run を回し直さず、V4 は ○ にならない。続け方はリードが記録に書いて決める。「欠け」は ink_check の欠けで、像の違う組では (6) のとおり）: **A** V3 で欠けた名前（palette `ipad13-portrait-month-top`、span-my `ipad13-portrait-month-overview`）が、どの attempt でも 1 回目で欠けた（撮り直しで足りても）。**B** run の全部（どの attempt も、palette と span-my）で、1 回目の欠けと、使わなかった撮り直しの写真の欠け（狙いの写真の使わなかった撮り直しも、同じ xcodebuild のほかの写真も）が合わせて 3 枚以上。CI の止め B の行と撮り直しの止めは 1 つのジョブの走りの 1 つの段だけを数える。run の全部は、読む人が span-shots-app と span-shots-my の Summary（どの attempt も）の「Stop form B」の行の 2 つの数（1 回目の欠け、使わなかった撮り直しの写真の欠け）を足して数える。**C** 1 つのジョブの走りの 1 つの台で、1 回目の欠けが 2 枚以上（撮り直しもしない）。**D** 撮り直しの行が 1 回目と違った（使う条件の (3)）か、強い差が欠けの箱の外に出た（同じく (4)）。撮り直しが写真の行を書く前に止まった時（硬い上限・watchdog など）も (3) が欠けて D の行が出る（「the retake has no line for it」と xcodebuild の値）。読む人は撮り直しの xcodebuild の値・硬い上限・watchdog の行で、データか画面の違いと見分ける。**E** palette の 1 回目が欠けで、同じ起動の 4 秒後の写真も欠け（目でも線が無い）。**F** 撮り直しの道具の後に、写真の数か関門 3 の行の数が宣言と違った。V4 の後の通しの run（`r151` や main）にも写す: V4 で欠けた名前が次の run でも 1 回目で欠けたら、止めて読む。J-4・Blank・l10n の `ink_retake.sh` の notice は数の行に並べて出すが、止め B の数に入れない。（L75 の後（V5）: **E** の形（1 回目も、同じ起動の遅れの写真も欠け）は、L75 の (4) の「続く欠け」に当たり、V5 では L75 の (4) で読む（残りのケース R-n。先に読む。0k-58 の段の中の撮り直しの行の注）。止めの形 A〜F を L75 の (4) とどう合わせて読むかは、V5 の宣言に書く）
  - **UI の C2 と C1**: C2 は段「UI tests that passed only on the retry (1.5.1)」で、`retried-tests.sh` の前に `tools/ci/picker-wait.py` が ColorPanel の回ごとに、タップから窓の始まり・見えるまで（見えなければその時まで）・余りの秒を出す（合否の外）。C1 は UI の段の `sleep 60` の後に、色の選びのプロセス（`com.apple.UIKit.ColorPickerUIService`）を 1 回起こす（`xcrun simctl launch` をバックグラウンドで走らせ、15 秒で終わらなければ止める。落ちうるコマンドは守り、段を止めない。行「colour picker warm-up: launched | not launched」と、xcodebuild の直前に `launchctl list` にプロセスが有るかの行）。C1 は凍結のテストの前提（環境）を替える物で、アプリの直しでもテストの直しでもない。:118 の読みは緩めない（下の見張り）。C1 は、試し `r151-alt-ink1` で次の 4 つが全部そろった時だけ V4 に残す: 「launched」で xcodebuild の直前にプロセスが有る、`ColorPanelUITests.testThePanelOnTheBottomBar` が回 1 で通る、C2 の行が出て見えるまでの秒が 12.4 秒より短い、試しの UI のジョブにほかの新しい名の出た落ちが無い。1 つでも欠けたら V4 から外す（C2 は残す）。どちらにしたかを V4 の宣言に書く。
  - **V3 の 3 本の厳しい見張り**（上の除く 3 の字より厳しく、わざと。前の V でやり直しか数える回し直しに頼ったテストを厳しく見る、V3 の宣言の前例にそろえる）: V4 のどの attempt でも（元でもやり直しでも）、次のどれかが同じ形（同じファイル・同じ行・同じ失敗の字）で 1 回でも落ちたら、0k-41 のやり直しで通っても、ジョブが緑でも本当の落ち: `ColorPanelUITests.testThePanelOnTheBottomBar` の :118「4: the system's colour picker」、同じテストの :149「6: the line was written (ink 2 → 2)」（読む時は trace の B・Df・Uf・E・C の有り無しを記録に写す）、`SpanUITests` の :90「a finger stroke with the pen did not add a line」。:118 が出たら C2 の秒と C1 の行も記録に書き、C1 を入れていたら「C1 は効かなかった」と書く。
  - **試し**: `r151-alt-ink1`（V4 の作業の頭 ＋ 試しだけの塊。取り込まない）は、試しの見込み（push の前に記録に書く）で読む。§8.1・0i-27 は試しに当てない。見込みが全部 ○ でなければ、試しの × として止めて直す。試しの枝の push が自動の判定で止まった時は、待たずに**置き替えをしない形**で V4 へ進む: CI は撮り直しを `ink-retake/` に置き、使う条件がそろった・そろわないの行を書くだけで、1 回目は元の名前のまま残る。読む人が宣言の条件で撮り直しの方を読む。この時は C1 を入れない。この形を取るのは、手元の偽の xcodebuild の 24 の場合が全部 ○ の時だけ。V4 の木の docs の外とログで、試しの字（`INKP_TRIAL_SHORT`・`r151-alt-ink1`）は 0。
- **iPhone の帯の前の静かさの守り（0k-53。試し `r151-alt-ink1` の 1 回目の後に足した。L58〜L60）**（**使わない（試し 2 で ×、L62）**。試し 2（run 48841004900）で守りは足りなかった。0k-54 に替えた。build.yml に守りの行は無く、`PaletteShotsUITests.swift` は 069fc39 のバイトに戻した。以下は第 4 版の直し（5）の字のまま）: 試し（run 48765792811）の span-shots の段で、attempt 1 と 2 が続けて同じ形で落ちた（`SpanShotsUITests.swift:191`「iphone-portrait-week-boundary: the canvas never settled」。凍結のテストとアプリは替えていない）。わけはシミュレータのアクセシビリティの止まり（XCUI の問い 1 回が 15 秒以上かかる。a1 は 1 回 31 秒答えが無く、a2 は 16.7〜27.3 秒が 3 回）。止まりは起動（`simctl boot` の直前の時刻、T0）から 10〜13.5 分に、台を問わず起きる（iPad mini・iPad Air 11-inch・iPhone の 15 の走りのうち 14 で、最初の 14.5 秒以上の止まりが T0＋10.08〜12.79 分。V4 の前の run にも、palette の無い ipad11 にもある）。1.5.1 の run から iPhone の帯 1 は T0＋10.75〜14.57 分に始まり（起動から XCUI の始まりまでが 4.2〜5.4 分から 7.8〜9.9 分に延びた）、止まりに当たる。V3 はぎりぎり通った（帯 1 が 50.6 秒）。V4 のせいではない（L60）。読み方（V4' の宣言に、V4' の run の前に写す）:
  - **守り**: span-shots の写真の段の `run_shots`（本番と `-again`）で、iPhone だけに `TEST_RUNNER_TEGAKI_PALETTE_QUIET="<起動の時刻＋870>,300,30"` を渡す（iPad には空。暗い写真の run と撮り直しの run には渡さない）。起動の時刻は `simctl boot` の直前の `STARTED`。`-again` の前に台を落として起こし直す時（WEDGED・watchdog）は、その起動の直前の時刻に替える（`BOOTED_AT`）。`PaletteShotsUITests` は iPhone の最後の起動（`iphone-portrait-week-pen-slots`）の中で、写真と行の後、アプリを閉じる前に、紙（`ink-canvas`）を `SpanShotsUITests.settled()` と同じ読み方（ある・値・枠）で 0.5 秒おきに読み、1 回ごとの時間を測る。床（T0＋870 秒＝14.5 分。止まりの終わり＋0.2 分）を過ぎて、最後の 30 秒の読みが全部 5 秒より短くなったら止める。始めから 300 秒でも止める。その後に testBands が始まる。新しい起動は足さない（止まりの中の起動は「Timed out while launching」で落ちうる）。写真・`palette shot:` の行・遅れの写真は替えない。新しい `func test…()` は足さない（`func test` は 2 つのまま）。守りに XCTFail は無い。ただし守りの読みは普通の XCUI の問いなので、遅いだけでなく誤りを返すと、XCTest はそれを testPalettePhotos の落ちとして書く。WEDGED の字（kAXErrorIPC など）なら台を起こし直して `-again`（ほかの `-again` と同じく、その後に iPhone の撮り直しはしない）。ほかの誤りは PaletteShotsUITests の名の出た落ちとして読む。返らない読み 1 回は上限（300 秒）では止まらず、600 秒の watchdog が止める。帯 1 の読みも前から同じ目に会いうるので、新しい種類の出来事ではない。ただ守りは止まりの終わりのあたりで何分も読むので、出た時に落ちる所が PaletteShotsUITests に移る（1.5.1 の run のログにこの誤りは無い）。
  - **行**: 1 行 `palette quiet: device=iphone floor=T0+870.0s start=T0+…s end=T0+…s waited=…s reads=… slow=… max=…s median=…s ended=quiet|cap|passed`（T0 は床 − 870 秒。passed は、始めに床を過ぎていて、最初の 30 秒に遅い読みが無かった時）。print だけで、`palette/lines-iphone.txt` には書かない。段はその行を、run の後に `iphone-tests.log` から、`-again` があった時は `iphone-tests-first.log` からも出す（`grep -H`）。値が 3 つの有限の数で、床 > 870・上限 > 0・静かさ ≥ 0 でなければ、`palette quiet: off …` の 1 行で、待たない。読みの秒・上限・30 秒の窓は単調な時計（`systemUptime`）で測り、床とは時刻（1970 からの秒）で比べる（時刻が飛んでも上限は延びない。`end − start` と `waited` が 0.2 秒より食い違えば、時刻が飛んだ印）。pen-slots の起動で紙が出なければ（行 `reason=no-canvas`。testPalettePhotos はもう落ちている）、守りは走らず、`palette quiet:` の行も無い。
  - **5 秒のわけ**: 13 の run の tests ログで、iPhone の紙の読み（ある・値・枠）は、止まりの外（T0＋9〜14.5 分の外）で中央 1.11 秒・p90 2.73 秒・p95 4.41 秒（302 回）、止まりの中で中央 1.91 秒・p90 5.50 秒（131 回）。5 秒以上は、止まりの外で 3.3 %、床の後（T0＋14.5 分より後）で 2.9 %、止まりの中で 13.7 %。5 秒は止まりの 10 秒の半分。settled() は 30 秒のうちに 2 回の読みがそろえば通るので、5 秒より短い読みは帯を落とさない。初めの案の 2.5 秒（止まりの外の p90 のあたり）は、床の後の読みの 15.1 % を遅いとし、30 秒の窓（読み約 18 回）がなかなか静かにならない。守りの決まりを測った読みで回すと（scratchpad の `v4trial2/fix-tools/thrmc.txt`。読みは独立と置いた）、守りの始まりが T0＋10.75〜15 分の時、2.5 秒では 31〜81 % が上限で終わり、終わりの中央が T0＋15.8〜18.2 分で、穏やかな 2 つ目の止まり（T0＋17〜21 分）に近づく。5 秒では上限は 0〜7 %、終わりの中央は T0＋15.0〜15.5 分。測った読みの多くは起動から 40 秒のうちの読みで、守りの読み（起動から時間がたち、画面は止まっている）とは違いうる。上限で終わっても時間だけ（その時は床を過ぎている）。行の `slow=` と `median=` で読む（見直しの役の指摘で 2.5 → 5 秒）。
  - **費用**: iPhone の本番の run が（14.5 分 − 守りの始まり）＋ 0〜1 分ほど延びる（床の前の 30 秒に遅い読みが無ければ、床の後の最初の読みで終わる。あれば、最後の遅い読みの 30 秒後）。1.5.1 の run の帯 1 の始まりから見て、中央 0.5〜4.3 分（上の回しで p90 1.2〜4.9 分）。多くて 300 秒 ＋ その時の読み 1 回（返らない読みは 600 秒の watchdog まで）。`-again` でももう 1 回。段（120 分。V3 は 95.05 分）と iPhone の撮り直しの守り（段の始まりから今まで ＋ 300 秒 ＞ 110 分なら撮り直さない）の余りが、その分減る。守りの始まりが床より 300 秒以上前だと（1.5 の run ほど速い実行機。帯 1 が T0＋5.9〜7.3 分）、床の前に上限で止まり（行の `end` が T0＋870 秒より前）、帯 1 が止まりに入りうる。その時は記録に書く。
  - **ipad11 は守らない（L60 の (3)）**: ipad11 の帯は T0＋6.9〜13.5 分に始まり、前に palette が無い。守ると最大 7.6 分延び、撮り直しの 110 分の守りに近づく。ipad11 の :191 は V4 の前からある危うさ（1.5.1 のおよそ 9 回の走りで 1 回。0ca244e の帯 3）で、V4' の見込みに書いて受け入れる。
  - **読み**: :191 の読みは緩めない（同じ形で続けて 2 回なら本当の落ち）。守りの行は合否の外。
  - **試し 2**: 試し 1 の T12（ほかは替わらない）は、この実行機の止まりだけで × になった。T1〜T11 は ○ のまま。T12 の iPhone の分は、試し 2 の TQ で置き替える。これはリードの決め（L60 の (5)）。試し 2 は `r151-alt-ink1` に早送りで足す commit（force なし。取り込まない）で、iPhone だけ、4 つのジョブ（守りあり 3 つと、宣言どおりの V4 の対照 1 つ）、わざとの撮り直しなし。試し 2 の見込み（T0 で書く。効き目の条件も）は push の前に書き、sha256 を commit の説明に入れる。TQ が全部 ○ で効き目が見えない時は、損の無い直しとして入れ、「効き目は確かめていない」と書く（通しの V4' の run が本当の試し）。関門の段と 4 台の順は V4' で初めて見る（残り）。§8.1・0i-27 は試しに当てない。V4' の木の docs の外とログで、試しの字（`r151-alt-ink1`・`INKP_TRIAL_SHORT`・`TRIAL_V`）は 0。
- **シミュレータの起動の後の 2 つの騒ぎを止める（0k-54。試し 2 と Stage 0 の後に足した。L62・L63）**（**順・上限・場所・`print`・行の形は 0k-57 で替えた。止める物とそのわけは今も同じ**。以下は第 4 版の直し（6）の字のまま）: 試し 2（`r151-alt-ink1` 07ce0d8、run 48841004900。iPhone だけ、守りのある 3 つと対照 1 つの 4 つのジョブ）で、0k-53 の守りは足りなかった（guard-3 は T0＋14.5 分まで待って静かに終わった後、帯 7 で :191。guard-2 は守りの後でも帯 1 の最初の問いが 12.4 秒。守りの無い対照は帯 2 で :494「Timed out while evaluating UI query」）。調べ（L62）: 止まりは、起動のたびにシミュレータの中で 1 回ずつ起きる 2 つの騒ぎと重なる。ウィジェットの騒ぎ（chronod・WidgetRenderer と 18〜25 のウィジェットの拡張、1 つ 150〜390 MB。T0＋10.9〜15.9 分）と、ポスターの騒ぎ（PosterBoard が最大 11 のポスターの拡張を一度に起こす。1 つ約 350 MB、合わせて 3.8 GB。起動ごとに 1 回、T0＋6.45〜17.45 分の決まらない時）。XCUI の問いの止まりは、騒ぎの始まりと重なる（ホストの 5 秒おきの見張りも最大 93 秒止まった。VM の全体が止まるというのは読みの一つで、示してはいない）。時の決まらない騒ぎは待ちでは避けられない（0k-53 を使わないわけ）。Stage 0（L62 の (3)〜L63。この Mac で、同じランタイム iOS 27.2 24B8117 の使い捨ての iPhone 17。CI ではない）: 1 回目の起動で、ポスターの拡張 20〜24（2.1 GB）が +1 分、ウィジェットの拡張 21 が +3 分と +11 分に来た（拡張の合計 5.1 GB）。同じ台の 2 回目の起動でも、ポスターの騒ぎは +1 分にもっと大きく来た（38〜45、7.0 GB）ので、慣らしの起動は取らない。chronod を止めるとウィジェットの拡張は来なかった。ポスターの拡張をホストから 1 秒おきに止める形は終わらない（12 分で 993 回。PosterBoard が約 1 秒に 1 つ起こし直し、台の CPU は 70〜130 %）ので取らない。chronod と PosterBoard を両方 disable と bootout すると、12 分の間 chronod・PosterBoard・ウィジェットの拡張・新しいポスターの拡張は 0 で、台の CPU は中央 1 %。設定のアプリは 2 回起動でき、`simctl io screenshot` も撮れ、ホームの画面は壁紙とアイコンを出した（ウィジェットは空の箱）。読み方（V4'' の宣言に、V4'' の run の前に写す）:
  - **止め方**: span-shots の写真の段「Shots on four devices (SpanShotsUITests)」で、4 台のそれぞれの起動の `bootstatus` の直後と、`-again` の前に台を落として起こし直した時（WEDGED・watchdog）の `bootstatus` の直後に、`tools/ci/sim-quiet.sh <udid> <台>` を走らせる。シミュレータの中の user/foreground の領域（2 つのサービスのいる所。system/ では launchctl が警告するだけ）で、`com.apple.chronod` と `com.apple.PosterBoard` を `launchctl disable`（同じ台を起こし直しても止まったまま）と `launchctl bootout`（今止める）にし、その後 `launchctl print`（113 ＝ もう無い）。別のプロセス（`bash` で走らせ、`.` で読まない）で、呼び 1 回ごとに 60 秒で止め、始まりから 150 秒を過ぎたら新しい呼びはせず、いつも 0 で終わる（段を止めない）。費用は 1 回の起動ごとに 15〜60 秒ほど（手元で 17〜31 秒）、4 台で 1〜3 分（多くて 1 回で約 3.5 分）。0k-53 の守りは外した: `PaletteShotsUITests.swift` は 069fc39 のバイト（sha256 `0415529f…`。試し 1 と同じ）に戻し、build.yml に `BOOTED_AT`・`TEST_RUNNER_TEGAKI_PALETTE_QUIET`・`palette quiet:` の grep は無い。build.yml は 312,723 B。BUILD_YML_NOTES の N201（N200 は使わない）。
  - **行**: 起動ごとに 1 行 `sim quiet: <台> chronod=off|on PosterBoard=off|on (disable rc a/b, bootout rc c/d, print rc e/f, print tries g/h)`（起こし直しの後は `<台>-again`）。off は最後の print の rc が 0 でない時（113 ＝ もう無い。台が答えない時の simctl の rc（手元の起きていない台で 149）も off と出るので、止まったと読むのは 113 だけ）。113 は領域に一度も無かったラベルでも出るので、off と読むのは、1 回目の起動では bootout rc 0/0 と print rc 113/113 の時（サービスがいて、止めた）、起こし直しの後は bootout が 0 でない rc（手元で 3/3）と print rc 113/113 の時（disable が残り、起きなかった）だけ。bootout の後の print が 0 なら、2 秒おきに 40 秒まで見直す（g・h はした print の数）。chronod の print は、launchd が SIGTERM の時間切れで chronod を止めるまで 0 で（手元で始まりから 13.6〜22.3 秒）、そのたびにホストに chronod-*.ips を 1 つ残す（手元で止めた台の全部。止め方の結果で、害ではない）。60 秒で止めた呼びは rc 124 で、その後の呼びはしない（rc `-`。行は on）。始まりから 150 秒を過ぎた後の呼びも rc `-`。起こし直しの後は disable が残っているので、bootout は 0 でない rc、print は 113 になる（手元の使い捨ての iPhone 17 で bootout 3・print 113 を見た）。iPhone は止めたまま次の段に残る（隣の手書きの PDF、r151 では言葉の写真）。行は合否の外。
  - **この段だけのわけ**: 凍結の帯（`SpanShotsUITests` の :191・:224・:494）が止まりで落ちたのはこの段で（試し 1 の 2 回、試し 2 の guard-3 と対照、0ca244e の ipad11）、試し 3 もこの段で測る（iPhone と ipad11）。ほかの台を起こす段にも、実行機の止まりの落ちはあった（UI の `EventDragUITests:892` は 115 秒の止まりの後の遅れた押し（0k-42）、V1 の fixed rows の iPad の `EventDragUITests:365` は止まりの後の遅れたタップ（0k-50）。試し 1 の span-shots-my にも 31 秒の止まり（見張り））。同じ形の止まりで、その時は起動のたびの騒ぎとは分かっていなかった。それぞれ別の直し（0k-42・0k-50）で、V3 の attempt 1 と試し 1 では緑だった。V3 の UI の `ColorPanelUITests` :118・:149 と `SpanUITests` :90 も、止まりが無かったとは示していない。ほかの段で止めるのは試していない（そのいくつかは `simctl io screenshot` の写真を強い差 0 で読む）ので、入れない。
  - **残り（V4'' で初めて見る）**: 名の付いた騒ぎの無い止まり（試し 2 の guard-1 の 15.7 秒（T0＋12.93 分）と対照の最初の 22.7 秒は、どちらの騒ぎも見張りの上の 12 に無かった。ホストのクラッシュの報告も止まりと一緒に来る）。ほかの台を起こす段（UI・span-shots-my・fixed rows・J-4・l10n・Blank）は V4 でも騒ぎにさらされたまま（UI の V3 の厳しい見張り（`ColorPanelUITests` :118・:149、`SpanUITests` :90。同じ形が 1 回出れば本当の落ち）も）。止める前に起きていた拡張と、PosterBoard なしで起きる 1 つのポスターの拡張は残る（手元で 1 つ。使い捨ての iPad mini では bootstatus の時に 12 のポスターの拡張が起きていて、bootout の後は 1 つ）。iPad mini（表では iOS 27.0）と iPad Pro 13-inch での止め方（試し 3 は iPhone と ipad11 だけ。手元の iPad mini は iOS 27.2 で、領域と効き目は同じだった）。関門の段と 4 台の順。4 台で 1〜3 分の費用と、撮り直しの 110 分の守り。止めたままの iPhone での r151 の言葉の写真。横の写真は `simctl io screenshot`（画面の全部）なので、SpringBoard がアプリの上に描く物も写る（試し 3 の写真の強い差で読む）。
  - **読み**: :191 の読みは緩めない（同じ形で続けて 2 回なら本当の落ち）。`sim quiet:` の行は合否の外。
  - **試し 3**: 試し 1 の T12 の iPhone の分（0k-53 で試し 2 の TQ で置き替えるとした分）は、試し 3 の見込み Q1〜Q7 で置き替える。T1〜T11 は ○ のまま（`PaletteShotsUITests.swift` は試し 1 のバイトに戻った）。これはリードの決め（L63）。試し 3 は `r151-alt-ink1` に早送りで足す commit（force なし。取り込まない）で、止め方ありの iPhone 2 つと ipad11 1 つ、止め方なしの対照（宣言どおりの V4）の iPhone 1 つ。どれも 1 台で、台の全部のプロセスの数え（見張りの上の 12 でなく）と vm_stat などをとる。見込み Q1〜Q7 は push の前に書いて sha256 を commit の説明に入れ、別の目で見直す。前もって決めた読み（L63）: 止め方ありのどれかに :191・:224・:494 か SpanShots の落ちがあれば（Q5 ×）入れない。Q1〜Q6 ○ で Q7 ×（止まりが残る）なら、損の無い直しとして入れ、「止まりは残る」と見積もりを書く。Q3・Q4 × か害があれば止める。§8.1・0i-27 は試しに当てない。V4'' の木の docs の外とログで、試しの字（`r151-alt-ink1`・`INKP_TRIAL_SHORT`・`TRIAL_V`）は 0。
- **騒ぎの後の静まりを待つ（0k-55。試し 3 の後に足した。L65・L66）**（**上限・場所・行の形は 0k-57 で替えた。静まりを待つ事とそのわけは今も同じ**。以下は第 4 版の直し（7）の字のまま）: 試し 3（`r151-alt-ink1` 6a4403d、run 48899791947）の読みで、止め方ありの 2 つの iPhone の Q2 が × だった（`sim quiet:` の行の後も、ウィジェットの拡張 23 と 26 が 13〜54 秒生きていた。24〜59 秒には消えた。CPU は 0〜2 %。どれも runner の始まりの前）。調べ（L66）: chronod 自身は行の 8.6〜14.5 秒前に launchd の SIGTERM の時間切れで止められていて、残ったのは拡張だけ。拡張は、ホストが chronod のクラッシュの報告を書き終えた頃に消えた（報告の時刻は行の 25 秒後と 56 秒後。手元では止められてから 21 秒後）。chronod が報告を残さなかった iPad Air 11-inch では、拡張は chronod と一緒に消えた。
  - **すること**: `tools/ci/sim-quiet.sh` が、print の後に、台の chronod・PosterBoard・ウィジェットの拡張が全部いなくなるまで待つ（静まり）。2 秒おきにホストの `ps`（1 回 20 秒で止める）で台のプロセスの木（udid を持つ launchd_sim の子孫の全部）を数える。ポスターの拡張は数えるが待たない（1 つは PosterBoard なしで起きるため）。木が見えて 3 つが 0 の最初の数えで終わり、そうならなければ 90 秒（SETTLE）か、始まりから 240 秒（TOTAL）で終わる。ホストから何も止めない（拡張を止める形と、chronod を時間切れの前に止める形は、CI で見たことの無い道なので取らない）。止めた呼びの後は待たない。呼び方（`bash`、`|| true`）・いつも 0 で終わること・行の形の前の部分は替えない。
  - **行**: `sim quiet:` の行の終わりに、`settled <n> s: chronod <c> PosterBoard <p> widget <w> poster <x>, samples <s> (no tree <t>)`、`not settled after <n> s: …` か `settle skipped: <わけ>` が付く（n は print の終わりから最後の数えの終わりまでの秒、c・p・w・x はその数え。`ps` が止まった時や木が無い時は「?」）。合否の外。
  - **場所**: `tools/ci/sim-quiet.sh` だけ（build.yml の呼び場所は 0k-54 のまま。N201 の 2 つの所に `# N202` の行を足した）。BUILD_YML_NOTES の N202。
  - **費用**: 1 回の起動ごとに 0〜90 秒。1 回目の起動では 0〜60 秒の見込み（試し 3 の 2 つの iPhone でおよそ 59 秒と 24 秒、iPad Air 11-inch で 0 秒）、起こし直しの後はほぼ 0 秒（disable が残り、拡張が起きない）。1 回の走りは多くて約 262 秒（TOTAL＋2＋20。前は約 210 秒）。段（120 分）と iPhone の撮り直し（N191: 段の今までの時間＋300 秒が 110 分を越えると撮り直さない）のゆとりがその分減る。
  - **確かめ**: 手元で、偽の xcrun と ps の 18 の場合（どれも 1 行で、段は続く）と、使い捨ての iPhone 17 1 台（settled 1 s と 0 s）。CI ではまだ回していない（試し 4 で初めて見る）。
  - **残り**: 実行機の ReportCrash が print の後 90 秒より遅いと、`not settled after 90 s` で拡張は残る（見た中で一番遅いのは行の約 59 秒後）。拡張が報告を待って消えるという読みは推定（示していない）。試し 3 の効き目の読み（止め方ありの 3 つは測りの窓で 15 秒以上の止まり 0、一番長くて 6.09・6.63・5.03 秒。対照は帯 2 のポスターの騒ぎの間に 50.0・50.8・80.1 秒の 3 つと `SpanShotsUITests.swift:477` の落ち）は記録だけで、取り込みの根拠にはしない（L65）。
- **iPhone の写真のダイナミックアイランド（0k-56。試し 3 の後に足した。L65・L66）**: 試し 3 の止め方ありの iPhone の 1 つで、パレットの `iphone-landscape-week-hand-left`（simctl の写真）の左の端に黒い丸い帯が出た（強い差 39,447、箱 y 414〜1205 x 0〜152。ほかの 506 枚の同じ写真には無い）。L65 で止めた。調べ（L66）: これはダイナミックアイランドで、SpringBoard がアプリの上に描く物。simctl の写真は普通それを含まないが、撮る時に SpringBoard が遅れていると含む（iPhone 17 では黒 38,540 px で、CI と手元で画素まで同じ。6.9 インチの iPhone では短い箱で黒 28,420 px）。止め方の無い run にも出ていた: 1.5 の V3 の span-app の `iphone-landscape-week-boundary`（12/5）、1.5.1 の V1 の l10n の pt-BR の `iphone-portrait-week`（12/10）、控えの中に少なくとも 7 枚（l10n の es・fr・zh-Hans の `iphone-portrait-week`、J-4 の閲覧専用の写真、Duo の写真、span-app の余白）。6.9 インチの iPhone でも 1 枚: 1.5 の span-shots-my の `iphone69-landscape-month-fit`（docs/R1_5.md に強い差 29,143 として書いた写真。V4''' の見直し（12/12）でアイランドと分かった）。多くはその台の新しい言語や横向きの最初の起動（試し 3 の物は一番遅い起動、21.4 秒）。手元（使い捨ての iPhone 17、iOS 27.2 24B8117）では、アプリの起動・終わり・外観の切り替えの間（1.5 秒より短い）、SpringBoard を止めている間（SIGSTOP。SIGCONT の 0.3〜0.5 秒後に消える）、simctl の写真を 2 つ同時に撮った時に出た。XCUIScreen の写真には一度も出ない。なので、アプリの変化でも止め方のせいでもない、simctl の写りの癖と読む（L66 (1)）。
  - **すること**: CI が `simctl io screenshot` で撮る iPhone の写真を `tools/ci/island_check.swift` で見て、アイランドがあれば 3 秒後に 1 回だけ撮り直す。撮り直した写真を残す（アイランドが残っていても残す）。比べ方・関門は 1 つも緩めない: 撮り直しにまだアイランドがあれば、今までどおり落ちる。iPad は見ない。3 秒は手元の一番長い切り替えの 2 倍。
  - **場所**: `tools/ci/island.sh`（読み込む。中の関数はいつも 0 で終わり、island_check の終わりの数は `|| ISLAND_RC=$?` で読み、パイプを通さない。呼ぶ所も `|| true`）。(1) `tools/ci/span-photos.sh` の `watch_photos`（span-shots-app と span-shots-my の横の写真、パレットの撮り直し）。撮り直しも 1 枚目と同じ道（`span_photo_take`）で撮るので、写真が来ない・大きさが読めない・回せない時は 1 枚目と同じく「failed」と答える。リクエストから 75 秒の上限も同じで、残りが 13 秒以下なら撮り直さず 1 枚目を残す。(2) J-4 の iPhone の段の `shoot`（build.yml と ja-baseline.yml の同じ字）と l10n の `shoot` の、それぞれの simctl の写真の直後（`island_shot`。撮り直しが書けなければ 1 枚目を残し、`::warning::screenshot failed (…)`）。(3) `tools/shots/ink_retake.sh` の撮り直し（take 2・3）の直後（段が island.sh を読んだ時だけ）。台の初めに `island_device <台>`（iphone で始まる台だけ。iPhone 17 と iPhone 18 Pro Max）、終わりに `island_count <台>`。checker は 1 つのジョブで 1 回、`$RUNNER_TEMP` に後ろで swiftc する（iPhone は多くて 300 秒待つ）。作れなかった時と iPad は、今日と全く同じに撮る。BUILD_YML_NOTES の N203。
  - **1 枚目と行**: 1 枚目は `<名>.island-first.png` として段のアイランドのフォルダに残し（比べない）、1 枚ごとに 1 行 `island: <台> <写真>: first=island retake=<island|clear|failed> after 3 s` をログとフォルダの `<台>.txt` に書く（failed は撮り直しが撮れなかったか、island_check が読めなかった時）。読めない写真は `island: <台> <写真>: not checked (island_check ended with <数>)`（数えない）。台の終わりに `island count: <台> <n>`。フォルダは、span-shots-app・span-shots-my・l10n-shots は写真のフォルダの `island/`（その成果物に入る。数えは上のフォルダだけで、l10n の PHOTOS は `island/` を除く）。J-4 は `shots/` の外の `shots-island/`（J-4 の `screenshots` と ja-baseline の写真は `compare_shots` が下のフォルダまで比べ、片方だけの写真で落ちる。R1_4_2_CONTRACT §7.1）で、自分の成果物（build.yml は `screenshots-island`、ja-baseline.yml は `ja-baseline-island-<sha>`）に上げる。合否の外。
  - **確かめ**: checker は、iPhone 17 の知っている 3 枚のアイランドの写真と、6.9 インチの 6 枚（使い捨ての iPhone 18 Pro Max で SpringBoard を止めて撮った 5 枚と、上の CI の 1 枚）で yes（3）、V3 の成果物の iPhone の写真 431 枚（iPhone 17 の 285＋35、iPhone 18 Pro Max の 91＋20）と、控えの 6.9 インチの写真 1,639 枚で no（0）。箱は、iPhone 17 では 376×110 で黒 36,000 以上、6.9 インチでは 284×110 で黒 27,000 以上（箱に対してほぼ同じ割合）。初めは 6.9 インチにも iPhone 17 の箱を当てていて、6.9 インチのアイランドを読めなかった。見直し（12/12）で分かり、直した。各場所の理屈の試し（偽の checker と偽の simctl。段と同じ `/bin/bash -e` と `set -uo pipefail`／`set -euo pipefail`。アイランド無し・1 枚目だけ・2 枚とも・checker の失敗・撮り直しの失敗・大きさ・回し・時間切れ）と、使い捨ての iPhone 17（1 台ずつ 2 回）での watch_photos の通し（段と同じ殻。SpringBoard を 3.5 秒止めた 4 回のうち 1 回で 1 枚目がアイランド、撮り直しは clear。10 秒止めた時は 2 枚ともアイランドで、撮り直しを残し `retake=island`。止めない時と 2.5 秒の時はアイランド無し。`island count: iphone 1`。どの答えも ok で段は続いた）。見直しの後（12/12）に、直した道具で、使い捨ての iPhone 17 と iPhone 18 Pro Max（1 台ずつ）でも watch_photos を通した（span-shots-app と span-shots-my と同じ殻）: SpringBoard を 2.5 秒か 3.5 秒止めた 12 回のうち 11 回で 1 枚目がアイランド、撮り直しはどれも clear。10 秒止めた時は 2 台とも 2 枚ともアイランドで、撮り直しを残した（`retake=island`）。Pro Max の J-4 の `shoot`（`set -euo pipefail`）でも、短く止めた 2 回は clear、長く止めた 1 回は island。どの段も続いた。直す前の checker は、この Pro Max の 1 枚目 9 枚を no と読んでいた。CI ではまだ回していない（試し 4 で初めて見る。QUICK の道は写真を撮らない）。
  - **残り**: 実行機で SpringBoard を遅らせる物は分かっていない。止め方（Q）が出る回数を変えるかも分からない（比の幅 0.23〜260、L66）ので、試し 4 で腕ごとに数える。凍結のファイルが要る場所は無かった（simctl の写真の場所はどれも凍結の外）が、凍結のテストが自分で撮る写真（XCUIScreen）は見ない。XCUIScreen の写真と、store-shots.yml・duo.yml の simctl の写真は替えない。6.9 インチの iPhone の箱は手元（使い捨ての iPhone 18 Pro Max）と CI の 1 枚で測ったが、6.9 インチでの撮り直しは CI ではまだ回していない（試し 4 には 6.9 インチの台が無い）。island_check の読みには自分の時間の上限が無い（1 枚 1 秒よりずっと短い。止まれば見張りや段が待つ）。SpringBoard が約 4 秒より長く遅れると、撮り直しにもアイランドが残る（今までどおり落ちる）。J-4 の `hint_shot` の写真は、撮り直しの分だけ起動からの秒が延びる（トーストの 20 秒の内かは今の読みのまま）。
- **起動の後の騒ぎを、XCUI の全部の起動で、時計の上限で止める（0k-57。V4 の後に足した。L72・L73）**: V4（run 49171932272、23b4902）は ○ にならなかった（L72）。わけの 1 つ目は、止め方の無い l10n の XCUI の段で、名の出た落ちが 1 回出たこと（attempt 2、`LanguageUITests.swift:545`「Timed out while evaluating UI query」、322 秒。段の中の起こし直しの後は通った）。2 つ目は、span-shots の 4 台のうち 2 台で `sim-quiet.sh` が終わりまで行かなかったこと（上限を時計でなく眠りの数で数えていて、60 秒のはずの呼び 1 回が iPad mini で約 235 秒かかり、残りの呼びの枠が無くなった。iPad mini は何も止まらず、iPhone は PosterBoard が残った）。
  - **すること**: `tools/ci/sim-quiet.sh` を書き直す。上限は全部時計で読む（`launchctl` の呼び 1 回 300 秒、最後の呼びの後の静まり 120 秒、全部で 3 つ目の引数の秒（無ければ 600 秒）、`ps` 1 回 20 秒。1 回の走りは多くて「全部の秒 ＋ 20 秒」）。chronod と PosterBoard を並べて止める。`bootout`（今の騒ぎを止める）を先、`disable`（次の起動でも止まったままにする）を後にする。1 つの呼びが止まっても、ほかの呼びはする。`launchctl print` はしない（ホストの `ps` の数えで分かる）。いつも 0 で終わること、別の殻で走らせること（`|| true`）、ホストから何も止めないことは替えない。
  - **場所**: 今までの span-shots（1.3 app）の 2 つの呼びに加えて、XCUI のテストが使うシミュレータの起動の全部（11 か所）で、`bootstatus` の直後: UI tests（600 秒）、l10n の写真の 2 台（420）、l10n の XCUI とその起こし直し（240）、Blank の写真の 4 台（600）・palette UI（240）・memo の 2 台（240）、span-shots-my の 4 台（600）、fixed-rows の 2 台（600）・イベントのドラッグ（240）・イベントの写真（240。新しく起こした時だけ）。span-shots（1.3 app）は 420、`-again` は 240。Build and test・ja-baseline・duo・store-shots では走らせない（XCUI を使わないか、V5 の替えを小さくするため）。BUILD_YML_NOTES の N204。
  - **行**: 起動ごとに 1 行 `sim quiet: <台> chronod=<off|on|?> PosterBoard=<off|on|?> (bootout rc a/b, disable rc c/d, call s e+f/g+h, <settled|not settled> after <n> s: chronod <c> PosterBoard <p> widget <w> poster <x>, samples <s> (no tree <t>))`。撮り直しの無い run で 23 行（UI 1・l10n 3・Blank 7・span-shots 4・span-shots-my 4・fixed-rows 4）。「止まった」と読むのは、off/off・`settled`・bootout の rc が 0/0（その台の 1 回目の起動）か 3/3（後の起動）の時。**合否の外**（記録）。この行の値を、落ちを数えないわけにしない。
  - **上限**（N206）: Blank の写真の段 120 → 150 分・ジョブ 200 → 240 分、l10n の写真の段 70 → 90 分・ジョブ 155 → 175 分、span-shots の写真の段 120 → 140 分・ジョブ 165 → 185 分。今までで一番遅い段の時間に、新しい待ちと、全部の呼びが上限まで延びた分を足すと、今の上限を越えるため（Blank 137 分、l10n 69 分、span-shots 126 分）。`inkp_setup palette` の数（段の上限。0k-52）も 120 → 140 にそろえる（緩めになる所は 0k-58 の (5)）。ほかの段は同じ足し算で上限の中。
  - **読み**: 段の中の撮り直しで通っても、実行機の字の名の出た落ちは、V4 と同じく数える落ちのまま（緩めない）。凍結のテストの読みも替えない。
  - **確かめ**: 偽の xcrun と ps の 8 つの場合（ふつう、1 回 50 秒の呼び、1 回目が 235 秒、2 つとも 235 秒、答えが無い、起こし直し、`ps` が止まる、bootout と disable の間で全部の上限）は、どれも 1 行で終わり 0、段は続く。手元の新しいシミュレータ（iOS 27.2。使った後に消した）の iPhone 17・iPad mini（A17 Pro）・iPhone 18 Pro Max と、16 本の重しを並べた iPhone 17 では、off/off・bootout 0/0・disable 0/0 で、12・24・15・20 秒で静まり、60 秒後も 2 つとも無い。起こし直すと bootout 3/3 で、8〜14 秒で静まる。`bootout` と `disable` の間をわざと約 110 秒空けても、間に 2 つは戻らない。見直しの後にもう 1 回、新しい iPhone 17（116 秒）と iPad mini（A17 Pro、122 秒）で測り、66 回の数えで 0 だった（だから順は bootout が先のまま）。
  - **残り**: 重い実行機での動き（V4 で止まった形は手元で作れない）。iPad mini（iOS 27.0）と iPhone 18 Pro Max は、CI で止めた事が無い（試し 6 で初めて見る）。この 2 つの騒ぎでない止まりは残る。
- **手書きの見本の欠けた写真（0k-58。V4 の後に足した。L72・L73。わけの字は、12/14 の手元の測りの後に直した）**: V4 の attempt 1 で、Blank の `iphone69-portrait-expanded-tall-year` に手書きが 1 つも無く、l10n の `en/ipad13-portrait-sheet-holidays` に赤い点（シートの横に見えるメモの手書き）が無かった。どちらの段も手書きを見ていなかった。控えの写真では、背の高い年は 64 枚のうち 2 枚（どちらも 1.5.1）、祝日のシートは 46 枚のうち 6 枚が欠け、祝日の 6 枚のうち 3 枚は起動の 9 秒後に祝日の画面へまだ進んでいなかった。**手元の測り（2026-12-14。この Mac の使い捨てのシミュレータ、iOS 27.2、アプリのコードは V4 と同じ）で、欠けは 2 種類と分かった**: 祝日のシートは **遅い**（待てば出る）。背の高い年は **来ない**（待っても出ない）。
  - **来ない手書き（アプリの側の見つけた事）**: 背の高い年は、iPhone 18 Pro Max で 505 回の起動のうち 156 回で欠けた。待つだけで出た回は 0 で、60 秒以上追った 16 回は全部欠けたまま。欠けは升目（PencilKit のタイル）の単位で、形の 1 つ（3,643 画素）は V4 の `iphone69` の写真と同じ箱。値を読んだ回はどれも pk=31・ink=31 で、線は失われていない（描かれていないだけ）。13 インチ iPad では、ふつうの週・月・日のページも、9 回ずつのうち 5・2・2 回で、31 秒後も欠けていた。つまむ・次のページへ行って戻る・表示を替えて戻る・ツールバーをしまって戻す、のどれでも出た（10 回のうち 10 回）。ホームの画面へ行って戻る・待つ・新しい線を書く、では出ない（新しい線も見えない）。割合は回ごとに大きく動く（51 回のうち 0、19 回のうち 12 など）ので、CI の割合の見込みには使わない。
    - **わけ（実験。写しの木だけで、この木のアプリは替えていない）**: `InkCanvasView.swift` の `attach` が、紙の大きさと倍率の決まる前に線を入れ、その後で `containerDidLayout` が倍率を決める。PencilKit だけの小さいアプリでも、この順なら 25 回のうち 3 回欠け、倍率の後に入れれば 50 回のうち 0。アプリの写しで、最初の倍率の後、main queue の次の回りで線を入れると 70 回のうち 0（交互に走らせた今の形は 70 回のうち 26）。倍率と同じ回りの中で入れる形（113 回のうち 4）と、`attach` に加えて倍率の直後にもう 1 回入れる形（8 回のうち 3）では足りない。
    - この順はこのファイルの最初の版（83dd154、2026-10-12）からで、1.5.1 の新しい物ではない。出している版（1.5 も）にも有ると読む【推定】。V3 で欠けた 2 枚（0k-52。pk・ink はそろい、1 枚はタイルの境で切れていた）も同じ形【推定】。実機と iOS 27.0 では確かめていない。
    - **L73 の「長く続くなら、アプリの直しで、1.5.1 の予定を決め直す」に当たる。** 直すかどうかはリードの決め。その決めの前に、試し 6 も V5 も push しない。0k-58 はアプリを替えない。（**L74 でリードは 1.5.1 の中で直すと決めた（L74 の案 A: 1.5.1 の中で直す）。直しは 0k-59**。試し 6 と V5 は、作った形（1e7bdd2・036e346）では push しない）（L75 の (1) で、直しを 1.5.1 に入れると決めた。直しは完全でない（L75 の (3)））
  - **背の高い年（Blank、4 枚）**: `BlankPaperShotsUITests.swift`（凍結でない）で、数える写真を、紙が落ち着いてから 1 秒後でなく **30 秒後** に撮る。途中の 1 秒後（今までの時）と 5 秒後の写真は `shots/blank/early/<名>.at-1s-png`・`.at-5s-png` に残す（記録。`.png` で終わらないので、数えにも比べにも入らない）。写真の直後にもう 1 回、紙の値を読み、1 行 `blank UI: <名> photo <秒> s after the canvas settled, early photos at <秒>, <秒> s; pk=… ink=… settled, pk=… ink=… after the photo` を出す（pk は PencilKit が持つ線、ink はページの線）。**この待ちは欠けを直さず、減らしもしない。** 途中の 2 枚と合わせて、遅い欠けと来ない欠けを分けるための物（手元でこの木のテストをそのまま 1 回走らせた時、1.2・5.2・30.2 秒後とも同じ 1,622 画素が欠けていた）。撮り直しは足さない。ほかの 39 枚と、全部で 43 枚の数は替えない。
  - **祝日のシート（l10n の en・de の 2 枚）**: 起動から 9 秒でなく **15 秒** 待つ（J-4 の同じ画面は 14〜17 秒で、25 枚のうち欠け 0。手元では 9 回のうち 1 回、4 秒後に V4 と同じ 192 画素が欠け、9 秒後には足りていた）。l10n の段だけ `INK_KEEP` を置き、手書きが欠けた写真は、1 枚目を `shots/l10n/ink-retake/<言葉>/<名>.first-png`、同じ起動の 10 秒後の写真を `.late-png` に残してから、今までどおり撮り直す（遅いのか、来ないのかを見分けるため。CI はこの 2 枚を読まない）。J-4 と ja-baseline は替えない。
  - **手書きの表（`tools/shots/ink_ref.tsv`）**: iPad の 15 行（l10n 11・J-4 の iPad mini 4）から、古くなったツールバーの升を除く（足りている写真を「欠け」と読み、13 インチ iPad の撮り直しの枠を使い切っていた）。シートの 8 行を足す（en・de の設定・祝日・支払い、pseudo の設定・支払い。赤い点の 192 画素だけ）。V3 と V4 の写真で読むと、足りない写真は V4 の attempt 1 の祝日の 1 枚だけ。BUILD_YML_NOTES の N205。
  - **読み（run の前に決めた。L73。数と字は `docs/R1_5_1.md` の V5 の宣言）**:
    - l10n のシートの欠けは、V4 と同じく **数える落ち** のまま。段の中の撮り直しが足りていても数える（緩めない）。1 枚目と同じ起動の遅れの写真は記録。
    - V4 で欠けた `en/ipad13-portrait-sheet-holidays` が、1 枚目（15 秒後）でまた欠けたら、撮り直しが足りていても **止めて読む**（V5 の設計の T2）。1 枚目が L31 の形（設定の頭のまま）だった時に、T2・L31・上の行のどれが勝つかは、V5 の宣言でリードが決める。既定の案: まず T2 で止めて読む。L31 の形と読めたら、数える落ちとして、V4 の L31 の字（数える回し直し 1 回。2 回目も L31 なら説明のついた物）で続ける。祝日の画面で赤い点だけが無いなら、止めたまま。（**L75 の (7) で既定の案に決めた**: まず止めて読む。1 枚目が L31 の形（設定の頭のまま、選びに届いていない）なら、数える落ちで、V4 の L31 の字を当てる（数える回し直し 1 回。2 回目の L31 は説明のついた物）。シートが出ていて、手書きか赤い点だけが無いなら、止めのまま（手書きには L75 の (4) を当てる。下の段の中の撮り直しの行の注）。V5 の宣言に、この字で書く）
    - 背の高い年が 30 秒後も欠けていれば、**止めて、すぐ読む**（ジョブを回し直さない）。上の「来ない手書き」の見込みで、CI の側では直せない。（L75 の後: 0k-59 の直しの後も、残る欠けがある（L75 の (3)）。V5 でのこの欠けの読みは L75 の (4)（下の段の中の撮り直しの行の注）。止めてすぐ読み、ジョブを回し直さないのは同じ）
    - 写真の直後の pk と ink は 31 と 31。ほかの値（読めなかった `?` も）は **値の落ち** で、止める。欠けた写真で 31 と 31 なら、線は有って描かれていない形。
    - 5 秒後に欠けていて 30 秒後に足りている写真は、関門では ○。ただし、本人が手書きの無いページを 5 秒見うる印なので、**アプリの見つけた事** として報告に書く。（L75 の (4): 遅れの手書き（早い写真で欠け、数える写真でそろう）は記録で、ケースにしない。L75 の (5): 数える写真は 30 秒のまま。直しでは入れ直しが `attach` の後 約 0.6 秒までに来るので、1 秒では遅れを欠けと数えうる。1 秒と 5 秒の写真は記録のまま）
    - **段の中の手書きの撮り直し**（J-4・l10n・パレット・span-shots-my の `ink.txt` の行）は、アプリを起こし直す。だから、待って出たのでなく、来ない欠けを隠していることがある。合否の読みは今のまま、撮り直しの出た写真を全部（名・欠けた画素・分かれば遅いか来ないか）、この欠けの出た回数として V5 の記録に書く。（**L75 の (4) で V5 の決まりを決めた**（L74 の次の 4 の「直した後も続く欠けは止めにする」に替わる。その字は、直しが完全な事を前にしていた）: 遅れの手書き（早い写真で欠け、数える写真でそろう）は記録で、ケースにしない。続く欠け（数える写真で欠け、遅れの写真でも欠け）は、残りのケース R-n で、先に読む。V5 の全部で 1 つの残りのケースだけは、その写真の段の自分の撮り直しがそろっている時に限り受け入れ、「L75 の (3) で説明がつく」と書く。V5 のどこかで 2 つ目のケースが出るか、撮り直しも欠けていたら、止め: V5 は ○ でない。「?」（読めない）は値の落ちで止めのまま。字と数は V5 の宣言に書く）
  - **緩めた所（全部書く）**: (1) 祝日の写真 9 → 15 秒: 9〜15 秒の遅れが見えなくなる。(2) 背の高い年 1 → 30 秒: **1〜30 秒遅れて出る手書き** が関門に掛からなくなる。1 秒後と 5 秒後の写真と pk・ink で見張る。手元では、待つだけで出た背の高い年は 1 回も無かったので、この緩めで救われる写真は見つかっていない。数える写真を 1 秒後に戻すかは、アプリの直しと一緒にリードが決める（0k-59 の後もまだ決めていない。L74 の次の 4）。（**L75 の (5) で決めた**: 30 秒のまま。1 秒と 5 秒の写真は記録のまま。新しい緩めではない）(3) XCUI の段が騒ぎの無いシミュレータで走る（0k-57）: 重い時だけ出るアプリの競り合いを見落としうる。同じアプリのコードは V1〜V4 で騒ぎのあるまま走った。Build and test の単体テスト・J-4・Duo は今までどおり（memo・span-shots-my・fixed-rows の段の PDF の単体テスト 3 組は、止めたシミュレータで走る）。(4) 「1 枚目で欠け」を、この 2 種の写真では 15 秒後と 30 秒後の写真で読む。(5) パレットの手書きの撮り直しができる最後の時が、段の 110 分から 130 分になる（`inkp_setup palette 140`。撮り直しの硬い上限の分はこれより前）: V4 なら「撮り直さなかった欠け」（数える落ち）だった写真が、撮り直されて足りうる。**L73 に名の無い緩め** なので、V5 の宣言にリードの決めとして書く。（**L75 の (6) で取ると決めた**: 上げた段の上限に合わせた止まりの守りで、出来の確かめではない。V5 の宣言に緩め (5) として名前を書く）
  - **確かめ**: l10n の `shoot` と `ink_retake.sh` の、この木の字のままの 6 つの場合（偽の simctl と checker）。`ink_check` で V3・V4 の控えの写真。テストのファイルの型の確かめ（iOS シミュレータの SDK）。
  - **残り**: アプリの「来ない手書き」が残る間は、背の高い年は CI でも欠けうる（控えの 64 枚のうち 2 枚なら、4 枚の run の 8 回に 1 回ほど【推定】）。欠ければ止めになる。（L75 の後: 0k-59 で大きく減ったが、残る欠けがある（L75 の (3)）。V5 の読みは L75 の (4)）l10n・J-4・span-shots・言葉などのほかのページも同じ順で開くので、同じ欠けが出うる。実機、iOS 27.0、アプリの直しの副作用（取り消し・台帳・つなげたページ・倍率）は見ていない。ほかの写真の組（memo・言葉・イベント・fixed-rows・l10n の XCUI・span-shots・Duo）には、段の中の手書きの確かめが無いまま（欠けは今までどおり数える落ち）。

### 8.2 規模

- 新しい Swift は 1,000〜1,400 行、テストは 1,200〜1,600 行の見込み【推定】。画面の替えは字の少ない所（1〜3 行ずつ）が 10 か所ほど。文は 1 キー × 10 言語、新機能の文 4 点 × 16 か国、SUPPORT（§7.4）× 2 言語 × 2（docs・Web）、今のプライバシーポリシーの小さな直し × 2 言語（L51 でお知らせと規約の全文を外した）。
- 1.4.5 の約 1.1〜1.4 倍【推定: 段取りの地図】。

### 8.3 役

| 役 | すること | 枝 |
| --- | --- | --- |
| C | CI（痩せ・配線・凍結の表・版・J-4・数の宣言・写真の段）、S0'、run の読み | `r151-w-diet`・`r151` |
| Y | `EventFetchPacer`・`EventFetchLog`・`EventSourceCensus`・`SyncTimeLog`・`EventRefresh`・`CloudKitDatabase` の時間・`AppDelegate` | `r151-w-y` |
| S | O6（`EventSheetCheck`・`EventStoreModel` の 2 行） | `r151-w-s` |
| Z | InkTrace 256 と DATA_1_1 の 7 行目 | `r151-w-z` |
| U | 画面の配線（`CalendarRootScreen`・`SettingsScreen`）、O4、UI テスト（L51 でお知らせ（`TermsNotice`）を外した） | `r151-w-u` |
| A | 店の道具（`asc151` ほか）、Connect（読む・本人の言葉の後に書く） | scratchpad |
| X | 訳（アプリの 1 キー × 8 言語、新機能の文、SUPPORT の en） | `r151-w-x` |
| R | 逆翻訳（REVIEW §25・§26）、文の見直し | — |
| W | 今のプライバシーポリシーの小さな直し、SUPPORT、Web（`r151-legal`）（L51 で規約の全文を取りやめた） | `r151-w-x`・Web `r151-legal` |
| リード | 見直し・取り込み・本人とのやりとり・記録の確かめ | — |

### 8.4 出し方

**道具の写し**（T0。1.5 の D5 の記録が済むまで古い道具は 1 字も替えない）: `asc15` から `base151`・`ver151`・`enter151`・`submit151`・`release151`・`whatsnew151`・`photos151`・`read_build151`・`web151_support`・`asc.py`（401 の読み直しつき）・`age151.json`（32 鍵）、`test/run_all151.sh`、`confirm151/build_page151.py`、`d4watch151`（15 分ごと、GET だけ）、`web151`。設定: `VS, PREV = '1.5.1', '1.5'`、`MIN_BUILD = 37`、ビルド 36（f041918b-…）・35・34・33・32 を拒む、`PREV_BUILD = 36`、**1.5 の版 8dc12a36・appInfo 4156b4b9・提出 4034d661** と 1.4.5 より前の物には書かない（偽の Connect の試験で名前で確かめる。§8.1 の T0）、承認の commit の守りは §6.5（`r151-v-<確かめた commit>` の子孫・§9 の 21 行（第 5 版。前は 19 行）と契約の版・2bbcdfb と V より前を拒む）、`IOS_BRANCH = 'r151'`。`photos151` は撮り直さず今の 1.5 の写真と比べるだけ。**L51 の後の結び直し（T0T）**: `web151_effective` を退け、`release151` の 31 日の守りと `--notice-day`、`submit151` の G-E、日付つきのページと頭の行の扱いを外す。§9 は 19 行のまま（その時の字。後に行 20（0k-59、第 4 版の直し（10））と行 21（第 5 版、L91 の (4)）を後ろに足した。道具の `TABLE_ROWS`・`ROWS` は 21 に直す）。

- **Web の枝 `r151-legal` の順**: 1.5 の D5 の `release15 web` は済んだ（12/10）。`r151-legal` は今の Web main の上で、SUPPORT の 1.5.1 の足しと今のプライバシーポリシーの小さな直しだけを持つ（公開日に `release151 web` が 4 つのファイル（`app/support.html`・`app/en/support.html`・`app/privacy.html`・`app/en/privacy.html`）を出す。利用規約のページは替えない）。日付つきのページを外す commit（0k-45、625038a）は 12/10 19:27 に Web main に入ったので、`r151-legal` はその上に作り直す（次の段）。道具は T0T'（T0T の後の小さな結び直し）で `WEB_BASE` を 625038a に結び直し、`DATED_ON_BASE` を外す（T0T は本人の言葉の前に始まったので f2c5681 に結んでいる）。

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | W・リード | 規約の確認ページ（§6.5）を本人へ。**済み（12/9、L48）。L51 で取りやめ** | （12/9 にいただいた。改定には使わない。今のプライバシーポリシーの小さな直しだけはこの言葉で入れる。0k-44） |
| 2 | W | 日付つきのページ 4 つを Web main へ。**済み（12/10 02:38、Web main f2c5681）。L51 で取りやめ**。4 つは本人の「4 つのページを外して良い」（12/10 19:2x）の後、**19:27 に外した**（Web main 625038a、19:28 に 404。§7.6、0k-45） | 「**4 つのページを外して良い**」（**済み**、12/10 19:2x） |
| 3 | C・リード | V ○（Duo を含む）→ タグ `r151-v-<commit>` → testflight.yml → ビルド 37 以上が VALID → 確認ページ（§6.5）と確かめ表（§9）を本人へ | 確かめ表の答え |
| 4a | A | `ver151 ready`（読むだけ） | なし |
| 4b | A | `ver151 create`（Connect に 1.5.1 の版を作る。1.5 が READY_FOR_SALE の後） | 「**1.5.1 を審査に提出して良い**」 |
| 4c | A | `enter151 plan` → `apply` → `verify`（16 か国の新機能の文・審査メモ・ビルド） | 「**この内容で入れてよい**」と承認の commit（§6.5 の守り） |
| 4d | A | `submit151 check`（READY）→ `submit`（手動公開）→ `d4watch151` | 「**1.5.1 を審査に提出して良い**」 |
| 5 | A・W・C・リード | 審査が通ったら: `release151` → `release151 web`（SUPPORT の 1.5.1 の足し（お知らせは無い）・今のプライバシーポリシーの小さな直し（§7.6。**入れる物は `docs/legal151/SMALL_FIX_NOW.md` の全部**: 「最終更新」（§1.1・§2.1）、P-5 の Google でない所の 3 点（§1.2・§2.2）、「手書きを書き出す」の PDF の例外の 4 行（§1.3〜§1.5・§2.3〜§2.5。ja :3・:42・:127・:128、en :7・:46・:131・:132）。Web の行は §3（Web main が 3cdb27c から動いていれば読み直す）。同じ日に repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` にも）・SUPPORT の「最終更新」。利用規約のページは替えない）→ `release` → `r151` を main へ `--no-ff` → main の CI（同じコードの run で代えてよい）→ 日本の店で 1.5.1 を確かめて **公開日を記録** → お手元の 2 フォルダを ff → `docs/R1_5_1.md` と `M7_PLAN` に公開日を書く | 「**1.5.1 を公開して良い**」「**まとめて良い**」 |

**D4 の関門**:

1. 1.5 が READY_FOR_SALE で、main を `r151` へ取り込み済み（§1.1）。
2. 確かめた commit とビルドのコードの差が空（`git diff r151-v-<commit> <ビルドの commit> -- Sources TegakiKit Tests tools .github project.yml`）。
3. T0' の偽のテストが緑（1.5 の公開の後の値で R15・WEB_LIVE15 を埋めて回し直す。§8.1 の T0' の行）。
4. 確かめ表が全部 ○（行 2・3 は「—」（L51 で外した）、行 11 の Google は「—」か「△」、行 18 の Duo は「—」でよい。行 4〜8 の「△（iOS）」は §9 の決まりのとき。行 20・21 が × のときは、D4 に進まない。リードが写真と行 17 の形の記録を読み、本人に (i) まれな欠けが残るのを知ったうえで 1.5.1 を出すか、(ii) 直しを待つ（コードを直すなら V からやり直し、新しいビルド、§8.5 の行 1・20・21）かを、やさしい言葉で尋ねる。(i) を選ぶ本人の言葉があるときだけ、その行を「× を受け入れた」として数える（L75 の (3)・L104））。
5. （L51 で外した。施行日の守り G-E は無い）
6. EU の製造物責任の読み直しを記録した（§1.5）。
7. 「1.5.1 を審査に提出して良い」。
8. （L51 で外した。日付つきのページの 200 は見ない）

- 年齢区分は、新しい問いが出た時だけ本人に聞く（`age151.json` の 32 鍵は 1.5 の写し）。

### 8.5 うまくいかなかったとき

| 起きたこと | すること |
| --- | --- |
| 1.5 が差し戻された | `r15` の直しが先。新しいタグを `r151` へ取り込み、`r151` の V をやり直す。1.5 の今のコードを含まない 1.5.1 のビルドは上げない |
| 痩せの P1〜P5・G1 のどれかが × | 痩せをやめ、配線だけを足す（488,886 B。490,000 まで 1,114 B）。その上で足す字は全部測り、超えそうなら止めてリードが決める（0k-3） |
| 凍結のテストが落ちる | テストは直さずコードを直す。直せなければ止め、契約を直す |
| 新しい時機のテストが 1 回でも値の違いで落ちる | 本当の落ち（§8.1）。立て役の時計の使い方を含めて直す |
| 確かめ表の行 4〜8 で 2 分たっても出ない | 記録（行 17）を読む。`events refresh` が出ていて `events changed` が無ければ iOS が取りに行っていない（受け入れの物差し、§3.5 の 14。L41 は届く早さを約束しない）→ その行を「△（iOS）」と記録し、本人にもう 1 回だけ試していただく。2 回とも「△（iOS）」なら iOS の働きとして受け入れ、記録に書く（D4 の関門 4 はこの △ を許す）。`events refresh` が出ていなければ門の誤り（直して、V からやり直してビルドを作り直す） |
| 行 6 で線が途切れる | 読み直しの数（`events load`）を見る。§5.3 の守りのテストで再現を試す。直すなら §9 の全部の行 |
| 今のプライバシーポリシーの小さな直しの字に本人の直し | 直して確認ページを作り直し、「この内容で入れてよい」をもう一度（`SMALL_FIX_NOW.md` の 9e00cba の守りは道具の結び直しで新しい commit に替える） |
| `release151 web` で Web を出したが `release151 release` が止まった（同じ日に公開できない）、または夜遅くで web を押せない | `release151 web` は 23:00 JST 以降は押さない（道具の `web_late_problem`）。web を押した後に release が止まった時は、次のどちらか 1 つ（リードが決め、`docs/R1_5_1.md` に書く）: (1) 後の日に `release151 check`・`release151 release` で出す。今のプライバシーポリシーと SUPPORT の「最終更新」は web を押した日（ページを替えた日）のままで、公開日との違いを記録と道具の記録に書く。(2) web の commit の 4 つのファイルを Web main で元に戻す（本人の言葉の後に、手で戻しを push）。施行日と日付つきのページの扱いは無い（L51） |
| V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を替えた（直してビルドを作り直す時を含む） | V をやり直す（宣言の commit → 通しの run → Duo → 新しいタグ `r151-v-<commit>`）→ 新しいビルド → 確認ページを作り直す（写真は新しい確かめた commit と同じコードの物だけ）→ 下の表の行をやり直していただく |
| 落とし所（遅れ） | 既定は何も切らない。切るならこの順で、リードが決めて記録する: ① Google の形の数（範囲 5）② 記録の項目 11・12（戻りの分け・段の変わり目）。範囲 1・2・O6 は切らない（0k-36。範囲 7 とお知らせの写真は L51 で外した） |

**やり直してもらう確かめ表の行**（§9）:

| 替えた所 | やり直す行 |
| --- | --- |
| どれでも | 1 |
| 頼む時機・門・☁・「今すぐ同期」 | 4〜8・11・15・16・17 |
| O4 | 9 |
| O6・保存の道・EventKit の書き込み | **全部** |
| 記録・InkTrace | 1・12・17 |
| 画面の配線（`CalendarRootScreen`） | 4〜8・10・12〜14（行 2・3 は L51 で「—」） |
| 手書きの描き方（`InkCanvasView`。0k-59）・つなげたページ（`ScreenPaths`・`SpanSession`） | 20・21 |

### 8.6 取り込み

- `r151-w-<役>` → `r151-w-all`: リードが `--no-ff`。`r151-w-all` → `r151`: 速い道が全部緑になってから 1 回（§6.2 の D1 の取り込みの順）。
- main → `r151`: 1.5 の D5 の後に `--no-ff`。
- `r151` → main: 1.5.1 の D5 で `--no-ff`（「まとめて良い」の後）。
- Web: SUPPORT の 1.5.1 の足しと今のプライバシーポリシーの小さな直しは D5（公開日）に `release151 web` で（§8.4 の順 5）。日付つきのページ 4 つは、本人の「4 つのページを外して良い」（12/10 19:2x）の後、19:27 に Web main から外した（625038a、19:28 に 404。§7.6、0k-45）。頭の行と E の日の入れ替えは無い（L51）。

---

## 9. 本人の確かめ表（TestFlight 1.5.1）

**対象の版: 1.5.1（TestFlight のビルド 37 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。下の準備の字は、確認ページのいちばん上にも同じ字で書きます。（この段落は確認ページに出しません。）

**上から順に**試して、○ か × を付けてください（前の行の終わりの形が、次の行の始まりになるように並べました）。× のときは画面の写真を送ってください。「長くて」の欄の時間を過ぎても出ないときは、その行をもう一度だけ試し、2 回とも過ぎたら × にしてください。もう一度試す時は、予定を作る・動かす・消す所はくり返さず、ほかの所（終わらせる・開く・戻る・書く・押す・待つ）だけをもう一度してください（行 15 は、まだ何も書いていない別の日のマスに書きます）。行 11 と行 21 は除きます（行 11 は、過ぎたら「△」。行 21 は、1 回でも過ぎたら ×）。

**準備**:

- iPad Pro 13 と iPhone 18 Pro Max に、TestFlight で 1.5.1 を入れてください。2 台とも同じ Apple アカウントで、Wi‑Fi につなぎ、低電力モードと省データモードはオフにしてください。iPad は、てがきカレンダーを**画面いっぱい**にして使ってください（ほかのアプリと並べたり、ステージマネージャの小さな窓にしたりしないでください。並べていると、見えていても取りに行かせる働きが止まることがあります）。
- 2 台とも、設定 › 画面表示と明るさ › 自動ロック を「なし」にしてください（行 19 で元に戻します）。
- **試しのカレンダーを作り直してください**（1.5 の確かめの最後に消したため）: iPhone の「カレンダー」のアプリで、下の「カレンダー」→「カレンダーを追加」→「カレンダーを追加」で、**iCloud** の新しいカレンダー「**てがきテスト**」を作ります（だれとも共有しないでください）。試しの予定は全部このカレンダーに作り、行 19 でカレンダーごと消します。
- 試しの週は **2027 年 6 月 9 日（水）を含む週**（「準備の週」）、「準備の日」は 6 月 9 日です（1.5 と同じ）。2 台とも、週のページで準備の週を開いておいてください。
- **行 4〜8 の間は「カレンダー」のアプリを開かないでください**（開くと iOS が予定を取りに行き、てがきカレンダーの働きが見えなくなります）。行 4 の後は、行 17 まで、てがきカレンダーを上へはらって終わらせないでください（行 4 をもう一度試す時を除きます）。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | 2 台とも | 設定 › 情報 で「バージョン」を見る | 1.5.1（Claude が知らせた番号） | — |
| 2 | — | —（この版では試しません。規約の改定のお知らせは 1.5.1 に入れないことにしました） | 「—」 | — |
| 3 | — | —（この版では試しません。規約の改定のお知らせは 1.5.1 に入れないことにしました） | 「—」 | — |
| 4 | iPad で作る・iPhone で見る | iPhone のてがきカレンダーを上へはらって終わらせる。iPad の「＋予定」で、6 月 10 日（木）13:00〜14:00 に「テスト5」を「てがきテスト」に作る。30 秒待って、iPhone でてがきカレンダーを開き、準備の週を見る。**雲のボタンは押さない** | 雲のボタンを押さずに「テスト5」が出る（たいてい 30 秒ほど） | 2 分（2 回とも出なければ ×。その後に雲のボタンを押して、出たかを書き添えてください） |
| 5 | iPad で動かす・iPhone で見る | iPhone はホーム画面に戻る（てがきカレンダーは終わらせない）。iPad で「テスト5」を指で長押しし、15:00 へ動かして離す。10 秒待って、iPhone でてがきカレンダーに戻る | 雲のボタンを押さずに 15:00〜16:00 になる（たいてい 20 秒ほど） | 2 分 |
| 6 | iPhone で作る・iPad で見る | iPad は準備の週を開いたまま、Apple Pencil で 6 月 11 日の何も無い所に、ゆっくり字を書き続ける（30 秒ほど）。その間に、iPhone の「＋予定」で 6 月 10 日 17:00〜18:00 に「テスト6」を「てがきテスト」に作る | iPad に「テスト6」が出る。書いている線が途切れたり、飛んだり、消えたりしない | 2 分 |
| 7 | iPhone で消す・iPad で見る | iPhone で「テスト6」を長押しして離し、「削除」→ 確かめの「削除」。すぐに iPad で紙に線を 1 本書き、ペンを離して 1 秒以内に画面の上の雲のボタンを押す | iPad で「テスト6」が消える（たいてい 10 秒ほど）。書いた線は残る | 1 分 |
| 8 | iPhone で動かす・iPad で見る | iPhone で「テスト5」を指で 16:00 へ動かす。iPad で 設定 › 同期 の「今すぐ同期」を押し、設定を閉じる | iPad で「テスト5」が 16:00〜17:00 になる（「今すぐ同期」が手書きの同期のできない時にも押せることは、自動の確かめで見ています） | 1 分 |
| 9 | 2 台とも | 設定 › 同期 の欄の下の説明を見る | 「予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。…」の一文が、切れずに出ている | — |
| 10 | iPad で編集・iPhone で消す | iPad で「テスト5」を長押しして離し「開く」。題を「テスト5改」に書き換える（まだ保存しない）。iPhone で「テスト5」を長押しして離し「削除」→「削除」。30 秒待ってから、iPad の編集の画面で保存を押す。出た字を見たら、編集の画面を「キャンセル」で閉じる | 「予定が見つかりません（別の端末で削除されたかもしれません）」と出る。2 台とも、てがきカレンダーの紙に「テスト5改」も「テスト5」も無い。**保存できてしまった時**は、iPhone で消したことがまだ iPad に届いていなかった見込みなので「△」にして、行 17 の記録を送ってください（Claude が、届いていたか（`events changed`）を読み分けます） | — |
| 11 | iPhone（任意） | **ご家族と共有していない Google のカレンダーがあるときだけ**（共有のカレンダーに作ると、ご家族の端末にも試しの予定が届きます）。Google カレンダー（Google のアプリか calendar.google.com）で、そのカレンダーの 6 月 11 日 19:00〜20:00 に「テストG2」を作る。iPhone のてがきカレンダーを開いたまま 2 分待つ。出なければ雲のボタンを押して 1 分待つ。済んだら Google で「テストG2」を消す | 出れば ○。出なくても、Google の予定の届き方は iOS の設定で決まるので「△」（× にしません）。見なければ「—」 | 3 分（過ぎたら △） |
| 12 | iPad Pro 13 | 1.5 のくり返し（1.5 の行 3・4）。「＋予定」で準備の日の 10:00〜11:00 に「テスト1」を「てがきテスト」に作る。**指の腹で**「テスト1」を長押しし、浮いたら下へ 1 時間分ほど動かして離す。10 秒以内に「取り消す」を押す | 長押しで浮き、15 分ずつ止まりながら動く。離すと 11:00〜12:00 に移り「予定を移動しました」。「取り消す」で 10:00〜11:00 に戻り「元に戻しました」 | — |
| 13 | iPad Pro 13 | 1.5 のくり返し（1.5 の行 7）。「テスト1」を長押しして**動かさずに**離し、「複製」。できた写しを指で 14:00 あたりへ動かして離す。写しを長押しして離し、「削除」→ 確かめの「削除」 | 同じ時刻に写しができ、動かせる。写しだけが消え「予定を削除しました」。「テスト1」は 10:00〜11:00 のまま | — |
| 14 | iPhone | 1.5 のくり返し（1.5 の行 26）。iPhone の「指でも書く」はオンのまま（iPhone のはじめの形。オフなら、設定 › 入力 でこの行の間だけオンにして、済んだら戻す）。準備の日の何も無い 18:00 あたりを指で長押しして、**動かさずに**離す。出た「ここに予定を作る」を押す。作成の画面で「キャンセル」。もう一度同じ所を指で長押しして**動かさずに**離し、今度はボタンを押さずに 5 秒待つ。ツールバーの ↶ を押す | 作成の画面に 18:00〜19:00 が入っている（ボタンを押した時に、長押しの点は消える）。「キャンセル」で閉じる。押さずに待つとボタンは消え、点は残る。↶ でその点が消える | — |
| 15 | iPad Pro 13 で書く・iPhone で見る | 1.4.5 のくり返し（1.5 の行 38）。iPhone は月のページで 2027 年 6 月を開いたまま触らない。iPad の月のページで 2027 年 6 月のまだ何も書いていない日のマスに、Apple Pencil で短い線を 1 本書き、**ペンを離してすぐ（1 秒以内）ホーム画面に戻る**。見終わったら iPad でてがきカレンダーを開く | 40 秒ほどで iPhone に線が出る | 2 分 |
| 16 | iPhone | 1.4.5 のくり返し（1.5 の行 39）。iPad で、2027 年 6 月のまだ線の無い別の日のマスに 1 本書き、10 秒待つ。iPhone で画面の上の雲のボタンを押す。続けて、雲の隣の ⚙ を押し、設定を閉じる | 雲のボタンで iPad の線が出て「同期済み」と出る。設定は開かない（押す前に線が出ていても ○）。⚙ で設定が開く | — |
| 17 | 2 台とも | 設定 › 情報 の「バージョン」を長押し →「記録」→〔コピー〕で写し、メッセージかメモで Claude へ送る。それぞれ、開いた時刻（時・分）を書き添える | 送れたら ○（Claude が読み、予定の行（`events` で始まる行）と「log opened」の行があること、予定の題・カレンダーの名前・メールアドレスが入っていないことを確かめてお知らせします） | — |
| 18 | iPhone Duo | — | 「—」（Duo はお持ちでないので、自動の確かめだけで見ます） | — |
| 19 | iPhone | 後片付け。「カレンダー」のアプリで、下の「カレンダー」→「てがきテスト」の ⓘ →「カレンダーを削除」。行 11 の「テストG2」が残っていれば消す。2 台とも自動ロックを元に戻す | 準備の週に試しの予定（テスト1・テスト5・テスト6 と写し）が残っていない（試しに書いた字は、消しても残しても構いません） | — |
| 20 | 2 台とも | 手書きの直しの確かめ。2 つのページで、5 回ずつ見る。まず、**手書きのいちばん多いページ**（今までに一番たくさん書いた週か月）を開いた形で、てがきカレンダーを上へはらって終わらせ、もう一度開く（同じページが開きます）。これを 5 回くり返す。次に、上の「年」で年のページにし、**手書きのいちばん多い年**（ほかの年なら、上の「‹」「›」で替える）を開いた形で、同じに 5 回くり返す。開いた後は毎回、つままず、ページも替えずに 10 秒ほど見る。欠けに気づいたら、つまむ前に、まずその画面の写真を撮る。それから、つまんで手書きが出るかを見る | 10 回とも（2 つのページで 5 回ずつ）、開いたページの手書きが全部出ている（一部が四角く欠けていて、つまむと出る、ということが無い）。開いてすぐ手書きが一瞬消えて戻る（ちらつき）・数秒止まる、ということも無い | — |
| 21 | 2 台とも（線は iPad で書く） | 行 20 の続き。始まりは行 20 の後のまま（てがきカレンダーは開いている）。2 台とも縦にする。設定 › ページ の「前後のページを横につなげる」はオンのまま。iPad の「指でも書く」はオフ（iPad のはじめの形。オンなら、この行の間だけオフにして、済んだら戻す）。iPhone の「指でも書く」はオンでもオフでもよい。**準備**: iPhone で、年のページ（行 20 の終わりの形）のまま、上の「‹」「›」（前の年・次の年）を押して、上の題を「2027年」にする。6 月の列の「9 水」の字を指で 1 回たたいて、6 月 9 日の日のページを開く。2 本の指でつまんで**いちばん小さく**する（2 台とも、いちばん小さくすると、9 日の左に 8 日の「メモ」の欄が、右に 10 日の時刻の数字が見える）。上の「年」で年のページに戻して、そのまま置いておく。iPad でも同じように 2027 年の 6 月 9 日の日のページを開いて、**いちばん小さく**する。iPad で、9 日の右の「メモ」の欄と、左に見える 8 日の「メモ」の欄（9 日の時刻の数字のすぐ左）の、いちばん上のあたりに、Apple Pencil で短い線を 2 本ずつ書く。**見る**: iPad で上の「年」を押して年のページに戻り、「9 水」の字を指で 1 回たたく。開いたら、つままず、すべらせずに、8 日と 9 日のメモ欄を 10 秒ほど見る。欠けに気づいたら、つまむ前に、まずその画面の写真を撮る。それから、つまんで線が出るかを見て、2 本の指でいちばん小さくに戻す。これを 3 回くり返す。続けて iPhone でも、年のページから同じに 3 回（iPad で書いてから 1 分たってから。iPhone の画面が消えていたら、つけて 30 秒待ってから）。済んだら、日のページの大きさはお好きな大きさに戻してください（書いた線は、消しても残しても構いません） | 6 回とも、開いてすぐ、8 日と 9 日のメモ欄に書いた線が全部出ていて、10 秒の間そのまま（8 日の欄だけ線が無い、線の一部が四角く欠けていて、つまむと出る、ということが無い）。開いてすぐ線が一瞬消えて戻る（ちらつき）・数秒止まる、ということも無い。iPhone で、つまんでも出ない線がある時は、まだ iPad から届いていない見込みなので、いちばん小さくしてから 1 分待ち、その回をやり直す（× にしない）。× のときは、欠けた画面の写真（つまむ前の物）と、行 17 の形の記録を送ってください。何回目か、どちらの端末か、欠けがつまむと出るかも書き添えてください | 1 秒ほど（過ぎても欠けていれば、その回で ×。この行は、もう一度は試しません） |

- **行 20 で × のとき**: 欠けた画面の写真（つまむ前の物）と、行 17 の形の記録を送ってください。どのページか、何回目か、どちらの端末か、欠けがつまむと出るかも書き添えてください。
- **行 21 で × のとき**: 欠けた画面の写真（つまむ前の物）と、行 17 の形の記録を送ってください。何回目か、どちらの端末か、欠けがつまむと出るかも書き添えてください。行 21 は、「長くて」を過ぎても、もう一度は試しません（まれに残る欠けを見るための行なので、1 回でも見えたら知らせていただきます）。iPhone で、つまんでも出ない線がある時だけは、まだ iPad から届いていない見込みなので、1 分待ってその回をやり直します（× にしません）。
- **「—」でよい行**: 2・3（この版では試しません）、11（Google）と 18（Duo）。行 2・3 は「—」だけ。行 11 は「△」でもよい（× にしない。Google の取得の間隔は iOS が決めるため）。行 18 は「—」だけ。
- **「△（iOS）」**: 行 4〜8 で、記録にてがきカレンダーの頼み（`events refresh`）があるのに iOS が届けていない（`events changed` が無い）時は、Claude がその行を「△（iOS）」と書き、もう 1 回だけ試していただきます。2 回とも「△（iOS）」なら iOS の働きとして受け入れます。行 10 の「△」も記録を読んで同じに扱います。
- 行 4〜8・15 で「長くて」を 2 回とも過ぎたら × にして、すぐに行 17 の形で記録を送ってください（Claude が、てがきカレンダーが頼んだか（`events refresh`）、iOS が届けたか（`events changed`）を読み分けます）。

---

## 10. 危険と減らし方

| 危険 | 見込み | 減らし方 |
| --- | --- | --- |
| build.yml が 500 KB を超えて run が起きない | 痩せなしでは 488,886 B（490,000 まで 1,114 B） | 第 1 段の痩せを最初に（P1〜P5・G1・G2）。push の前に毎回測り 330,000 以下を記録 |
| 痩せで働きが替わる | 注だけを動かし run の中は触らない | P1（注でない行が同じ）・P2（解いた JSON が同じ）・G1・G2（段の一覧が V3 と同じ） |
| 1 分ごとの頼みで電池・熱 | 頼むだけで、iOS は要る時だけ取りに行く【推定】 | 低電力モード・熱・Mac では poll しない。裏ではしない。記録で回数を見る |
| 読み直しが増えて、ペンや指の操作と重なる | 自動の頼みは読み直さない。届いた時の 1 秒まとめだけ。ただし iOS が中身の替わらない頼みにも知らせを出すなら、60 秒ごとの読み直しになる【未確認】 | §5.3 の守り、確かめ表の行 6・12・13。V と D3 の記録で poll の後の `events changed`・`+0 -0` を数え、続けば §3.12 の落とし所（触れてから 10 秒は poll しない・`+0 -0` が 3 回で 300 秒） |
| `refreshSourcesIfNecessary` が Google を取りに行かない | iOS の決まり（頼みは助言） | Google は目標を置かない（行 11 は △ 可）。SUPPORT の案内（「フェッチ」「15 分ごと」）。直すのは Google と直につなぐ版（番号なし・保留） |
| 画面の字を読む凍結のテストが落ちる | `syncTapped`・`manualSync`・`scenePhase` の字に触れる | §2 の守りの字を D1 の前に全部読む。新しい関数を下に置く。`) {` と `manualSync(` を書かない |
| 記録に題やメールが漏れる | 源の題は Google ではメールアドレス | 題を読んだらすぐ `@` の有無だけにする。`testNoLineCarriesAnAtSignATitleOrAnId`・MY1 |
| 1.5 の差し戻し | ある | `r15` の直しが先（0k-2） |
| O6 で今の削除の道のエラーの順が替わる | 許可が無い時の順 | 門を `canRead` の時だけ。凍結の `EventStoreModelMoveTests` が守る |
| 日付つきの 4 つのページが Web に残る | **無くなった**: 本人の言葉（12/10 19:2x）の後、19:27 に外した（Web main 625038a、19:28 に 404。0k-45） | 何もしない。外したページの代わりのページや「取りやめ」の字は出さない（新しい公開の字になるため） |
| 今のプライバシーポリシーの小さな直しが、§10 の「小さな文言の修正」に当たらない | 法律の判断はしていない（`docs/legal151/OPEN_POINTS.md` の 1.9） | 字は 12/9 に見ていただき、TestFlight の確認ページでも見せる（0k-44）。§12.1 の 10 |
| 0k-59 の入れ直しが、重いページで開いた直後に止まり・ちらつきになる | ページを開くたびに、最初の倍率の 73〜248 ms 後（12/16、シミュレータ）に、台帳から絵を作り直して空の絵と合わせて 2 回入れる。手元のテストのホストの測りは 0k-59 の行。実機・描く速さ（PencilKit のタイル）は測っていない | §9 の行 20（実機・いちばん重いページ）。重ければ、台帳から作り直さず canvas の今の絵を入れ直す形を測る（まだ測っていない。そのまま入れない） |
| 0k-59 の後も、まれに 1 か所のタイルが欠けたまま残る | 12/16 の比べで直しの形も背の高い年 1/40（1,622 画素の下の端のタイル。どの形にもあり、今の形 3/40）。直した木の測りでは iPad の月で 592 画素が 1 回、新しい線 1 本が見えない回が 1 回（MEASURE）。原因は分かっていない | V5 の宣言の前に、この形を「止め」にするか「知っている欠け」として記録するかをリードが決める（L74 の次 4）。**L75 の (3)・(4) で決めた**: 直しは完全でないとはっきり書き、残りは後の版で、それだけの項目（Things）として実機での見と一緒に扱う。V5 では、続く欠けは残りのケース R-n として先に読み、V5 の全部で 1 つだけ、その写真の段の自分の撮り直しがそろっている時に限り受け入れる（「L75 の (3) で説明がつく」）。2 つ目のケースか、撮り直しも欠けていたら止め（V5 は ○ でない）。原因の調べ（倍率・contentSize・layout の回を、欠けた起動とそろった起動で比べる）は別に。実機の目は §9 の行 20・21（行 21 は試し 6 の R-1（`docs/R1_5_1.md` の L90）の場所: 年のページから開いた、つなげた日の窓の、となりの日のメモ。L91 の (4)。第 5 版で足した） |
| 0k-59 の持ち越し（ペンの下・落ち着きの待ち・投げ縄で動かしている・予定の押さえ）が来ない | 持ち越しは次の `applyPending` で入れる。ペンを離した後と押さえの終わりは `applyPending` が来る（単体テスト 2 本）。投げ縄の動きの終わりは `applyPending` を呼ばないので、次の線か次の替わりまで待つ（開いて 73〜248 ms のうちに投げ縄で動かすことは、手では起きない見込み）。シミュレータの起動では持ち越しは 1 回も起きていない | データは失われない（欠けが残るだけ）。§12.1 の 24。投げ縄の点は L75 の (8) で、知っている小さな点として受け入れた |

---

## 11. 決めどころ（既定と理由。番号は 0k-n）

番号は今までの 0<字>-n の決まり（0f・0g・0h・0j・0i）に合わせて 0k-n にした（第 1 版の 151-n から。§13.1）。段取りの地図（scratchpad）が使っていた 0k- の番号とは中身が違う。この契約の 0k-n はこの表だけを指す。

| # | 決めどころ | 既定 | 理由（参照） |
| --- | --- | --- | --- |
| 0k-1 | 版・枝・番号・ほかの版との順 | **1.5.1**（`project.yml:23`）、ビルド **37 以上**、枝 `r151` を 6ab5fd8 から、TestFlight はタグ `r151-v-<commit>` から。結果は `docs/R1_5_1.md`。**ほかの版との順の条件は無い**（L51・L52。Google と直につなぐ版は番号なしで保留。第 3 版までの問い 2 は 12/9 に「はい」、L48） | 本人 12/10「この件は保留」（L51）・「Googleカレンダーと直接繋ぐ以外の、計画を進めて下さい」（L52）。1.6 は繰り返しの予定（L52）で、1.5.1 と順の結びは無い。第 3 版までの理由（L47 と問い 2、1.6 の前の 30 日のお知らせ）は §13 の記録に残る |
| 0k-2 | 1.5 との順 | 1.5 を先に公開。1.5 の D5 の後に main を `r151` へ。差し戻しなら `r15` の直しが先で、`r151` の V をやり直す。1.5 の今のコードを含まない 1.5.1 のビルドは上げない | L47。2 つの版が別のコードで店に並ばないように |
| 0k-3 | build.yml の痩せ | **第 1 段だけ**（注を `docs/ci/BUILD_YML_NOTES.md` へ。働きは同じ）。第 2 段（錨・重なる段・一覧のファイル・古い名前）は次の版（番号はその契約で） | 第 1 段は P1〜P5 で働きが同じと示せる。第 2 段は働きが替わりうる（錨の対応【未確認】、古い名前を消すと古い枝の run が替わる）。1.5.1 の足しは配線だけで 1,114 B しか余らない |
| 0k-4 | 1.5.1 の配線と枝の名前 | §6.1 の表（`r151`・`r151-quick`・`r151-q-`・`r151-w-`・`r151-q-m1`・`r151-duo*`） | 1.5 までと同じ形。`r15-q-` と `r151-q-` は互いに当たらない【事実: CI の地図の評価】 |
| 0k-5 | ☁ の頼み | `syncTapped` の switch の前に `askEventsForTap()`。どの結果でも**ちょうど 1 回**（`.syncNow` は `ManualSync.run` の `events()` に任せる） | 範囲 1 をそのまま。2 回頼むと記録が読みにくい。switch の字を替えない（W1） |
| 0k-6 | 「今すぐ同期」 | **`syncingNow` の間のほかはいつも押せる**（:579 を `.disabled(syncingNow)`）。手書きの同期ができない状態（`.localOnly`・`.accountMismatch`・`.syncing`）では予定だけを頼み、手書きの同期は始めない | 範囲 1（「今すぐ同期」も必ず頼む）は、灰色のボタンでは満たせない。W2 は `.disabled` を読まない。本人が言えば灰色に戻せる（§0.5） |
| 0k-7 | 頼む時機 | launch（最初の active と attach の両方の後に 1 回）・active・follow5・follow15・poll 60 秒（最後の頼みから）・write（最後の書き込みから 2 秒）・tap・now | L41・L45 S1 の時機。follow5・follow15 は 1.4.5 の手書きのペーサーと同じ（0j-9） |
| 0k-8 | 門 | 前面・`canAskSources`。poll だけ低電力モード・熱（`.serious` 以上）で止め、**落とした tick は 60 秒眠る**。Mac では poll の時計を作らない。次の時刻は `min(今+60, max(今+1, 最後の頼み+60))`。追いかけ・write・tap・now は電力の門なし。回線・省データの門なし（省データは【未確認】、§12.1 の 17。D3 の記録で見て次の版の前に決める） | 頼みは軽い。iOS が取りに行くかを決める。手書きのペーサーの P15（門の閉じた tick は 1 間隔眠る）・P16（時計が戻っても間隔より先へ眠らない）・Mac で時計を作らない（0j-29）と同じ形にし、1 秒ごとに起きる穴を作らない |
| 0k-9 | 自動の頼みで読み直すか | **読み直さない**（`refreshSourcesIfNecessary()` だけ）。L45 S1 の「と読み直し」から外れる | すぐの読み直しは古い写しを読む（`EventRefresh.swift:7-9`）。読み直しのたびに窓と VoiceOver が作り直される（§3.12）。届けば知らせの 1 秒まとめで出る |
| 0k-10 | まとめ | 3 秒以内の頼みは落とす（tap・now は例外、write は待つ）。待つ write は 1 つ。裏へ行けば全部捨てる | 戻りの 0 秒・画面の読み直し・追いかけが重なるのを防ぐ |
| 0k-11 | 記録の行の形 | §3.5 の表の字（ASCII、数と相対の秒、ID・題・メール・日付なし）。記録が有効（TestFlight・審査）で live の時だけ | 記録の決まり（`SyncTimeLog.swift:8-9`）。App Store の版では何もしない |
| 0k-12 | 記録の部屋 | 一般 100 のまま（T2）、**予定の部屋 200** を足す。部屋は `append` の中で頭の字が決める。最初の `launch` の行を残し、**一般の部屋の印 `trimmed n=K` は残した `launch` の行がある時だけその直後に**。空の pull は同じきっかけだけまとめ `[a..b]` | plan-additions の 10（「400 か、予定の別の 200」）のうち、凍結の T2 を替えない方。T2 は `launch` の行なしで 100 行ちょうどを見るので、印を条件なしに置くと落ちる |
| 0k-13 | 戻り・段・カレンダーの健やかさ・目印 | `return acct X pull Y`（acct は `accountStatus()`＋`userRecordName()`、pull は戻りの後 60 秒まで。1 回の戻りに 1 行）、`first page` は SyncTimeLog の行にせず InkTrace の `PA` と次の `A:` の差で読む、`phase …`・`bg budget=`（UIApplication の知らせ）、`cals …`・`src …`（起動と戻りの後の最初の札つきの読み直しで、替わった時だけ）、`log opened`（plan-additions 9 の `copy at` の代わり） | scenePhase の見張りを足さない（ColorPanelWiringTests）。`leave budget` は K8 のため替えない。`A:` を書くのは凍結の `InkCanvasView.swift:813` で、足す所が無い。開いた時刻を本人に書き添えていただけば 2 台を並べられる |
| 0k-14 | Google の形の数 | `src`・`src caldav`・`src#i …`・`ext google k/n` を起動と戻りに（替わった時だけ）。Google のコードは入れない | GOOGLE_SYNC_STUDY §3.2 の (5)。Google と直につなぐ版（番号なし・保留）の重なりの見分け（§5）の下見で、L51 の後は iOS の設定で足した Google のアカウントの予定の届き方の調べ（§0.1 の 5）。題は `@` の有無だけ |
| 0k-15 | InkTrace の上限 | `limit` 64 → **256**。DATA_1_1 の 7 行目を同じ commit で作り直す（§3.8 の 1〜6） | 1.5 の記録で 71 秒が押し出された。凍結を守る形の作り直しは 1.4.1・1.4.3・1.5 に前例 |
| 0k-16 | O4 | `sync.footer.events` を :586 の footer に（`VStack`、写真モードでは出さない）。新しい Section は作らない | L41（凍結の `SettingsPageSectionTests` と写真 06-settings・sheet-sync を替えない） |
| 0k-17 | O5 | SUPPORT の「同期の間隔」の行の足しと、新しい問い「なかなか出ない」、「版が違うと？」の 1 文（§7.4） | L42 |
| 0k-18 | O6 | `update`・`delete` の写真モードの門の後に `readAgainBeforeWrite`（`facts` で読み直し、無ければ今の `eventNotFound`）。許可がある時だけ | L41（約 1 秒の行き違いの穴。文言は既存）。エラーの順を替えない |
| 0k-19 | EventSource の継ぎ目（範囲 6） | **入れない**（Google と直につなぐ版で。番号なし・保留） | (a) 2 つ目の源（Google）が無いまま形を決めると、その版で作り直しになりやすい。(b) `EventStoreModel` の口を読む凍結のテスト（`EventStoreModelSpanTests`・`EventStoreModelYearTests`、1.5.1 で凍結する `EventStoreModelMoveTests`・`EventDragControllerTests`）に当たる所が広く、1.5.1 を遅らせる（GOOGLE_SYNC_STUDY §3.2 の「遅らせないなら」の条件を満たせない見込み）。(c) 確かめ表が予定の全部の行に広がる。(d) 1.5.1 のきっかけの名前（`EventFetchTrigger`）は GOOGLE_SYNC_STUDY の `RefreshTrigger` と同じ語なので、その版でそのまま差し込める |
| 0k-20 | お知らせの形 | **取りやめ（L51）** | 0k-43 |
| 0k-21 | 施行日 E | **取りやめ（L51）**。施行日も 2027-01-08・01-15 の締め切りも無い | 0k-43 |
| 0k-22 | 文の置き方 | **取りやめ（L51）**。今のページの頭の行と E の日の入れ替えは無い | 0k-43 |
| 0k-23 | 1.6 との結び | **取りやめ（L51）**。Google と直につなぐ版を再開する時は、日付と文を作り直す | 0k-43・0k-49 |
| 0k-24 | 新しい URL の置き場 | **取りやめ（L51）**。アプリは日付つきのページを持たない | 0k-43 |
| 0k-25 | 新しい本人の言葉 | **取りやめ（L51）**。「規約の改定はこの内容でよい」は 12/9 にいただいたが、改定には使わない（今のプライバシーポリシーの小さな直しだけ、0k-44） | 0k-43・0k-44 |
| 0k-26 | 新機能の文と審査メモ | 新機能の文は 4 点（§7.2。L51 で規約の点を外した）。審査メモは「What is new in 1.5.1」の 2 点と要約の替え（L-9 3,494 B） | O6 は保存の安心として別の点にした。4,000 B の内に収まる形を試しに組んだ |
| 0k-27 | 版と J-4 | `MARKETING_VERSION "1.5.1"`。J-4 の宣言は sheet-info の版の字だけ | 1.5 と同じ形 |
| 0k-28 | 凍結の表 | `TESTS_1_4_5`（12 行）と `TESTS_1_5`（17 行。単体 12・UI 4（`LanguageUITests` を含む）・KitChecks の `EventDragChecks.swift`。§5.1 に名前で並べた）を足し、凍結 200・12 段 | 1.5.1 は 1.4.5・1.5 のテストを書き直さずに通すべき版。前の版のテストを凍らせるのは毎版の形。KitChecks を入れるのは 1.4.3 の表の形 |
| 0k-29 | お知らせの写真 | **取りやめ（L51）**。段「Terms notice shots (1.5.1)」も 40 枚も無い。l10n-shots の上限は 155 分 | 0k-43 |
| 0k-30 | Duo | `r151` の commit で duo.yml を dispatch（job=shots）。`'r151-duo*'` の無視の行は足す | 1.5 の V3 の後の Duo と同じ |
| 0k-31 | 1.5 の §11.1 の残し | 1.5.1 に入れない（1.7 以降）。PRIVACY §3 の宿題（0i-34）は公開の日の今のプライバシーポリシーの小さな直しで閉じる（§7.6、0k-44） | 1.5.1 は予定の届き方の版。月の指・手書きと一緒に動かすは大きい |
| 0k-32 | 同期の繰り返しの段 | `EventFetchPacerTests` を足さない（5,600 のまま） | その段は SyncEngine を回すクラスの揺れを見る所。新しいクラスは立て役の時計で揺れない |
| 0k-33 | 確かめ表 | 21 行（§9。19 行の後ろに、0k-59 の行 20（第 4 版の直し（10））と、つなげた日の窓の行 21（第 5 版。L91 の (4)）を足した）。行 2・3 は「—」（L51 で外した。番号は替えない、0k-48）。1.5 の行 3・4・7・26 と 1.4.5 の繰り返し（1.5 の行 38・39）を入れる | O6 と指の包み（`EventWriteWatch`）が指の書き込みの道に触れる。読み直しの数が届いた時に増える |
| 0k-34 | 変異 | `r151-q-m1` に §5.7 の 44 本＋MQ0。§5.7 の手順 (1)〜(4)（手元の Catalyst で 1 つずつ回して表を決める）の後、表とちょうど同じで ○ | 1.5 と同じ形（§14.11 の MV3 の扱い） |
| 0k-35 | 店の写真・年齢区分 | 写真は撮り直さない（`photos151` は比べるだけ）。年齢区分は新しい問いだけ本人に | 画面の形が写真モードで替わらない |
| 0k-36 | 落とし所 | **何も切らない**。切るなら ① Google の形の数 ② 記録の 11・12 の順。範囲 1・2・O6 は切らない（範囲 7 とお知らせの写真は L51 で外した） | 本人の決まり（落とし所 1 は何も切らない） |
| 0k-37 | 揺れの決まり | 1.5 の §8.1・0i-27 を受け継ぐ（0k-41 で UI の 1 回のやり直しを足した）。新しい時機のテストは厳しく読む | §8.1 |
| 0k-38 | Web に置く時 | SUPPORT の 1.5.1 の足しと今のプライバシーポリシーの小さな直しは公開日に `release151 web`（4 つのファイル）。日付つきのページ 4 つは本人の「4 つのページを外して良い」の後に外した（12/10 19:27、0k-45）。頭の行・SUPPORT のお知らせ・E の日の入れ替えは無い（L51） | SUPPORT は今までの版と同じく公開の日。小さな直しは 12/9 の言葉（0k-44）。ページは公開の物を消すので本人の言葉 |
| 0k-39 | お知らせの出し方の細部 | **取りやめ（L51）** | 0k-43 |
| 0k-40 | `--no-icloud` | 予定の頼みは `--no-icloud` でも動く（`isLive` は見ない） | 予定は EventKit で、手書きの iCloud と別 |
| 0k-41 | UI テストの 1 回のやり直し | iPhone の UI のジョブと iPad 13 のパレットの段は、落ちたテストをその場で 1 回やり直す。通ったテストは名前と落ちた回の行を出して記録に書く。0i-27 の値の違い・やり直しで飛ばした物・続けて 2 回は通ったと数えない（§8.1、BUILD_YML_NOTES N187〜N189） | XCUI の問いの止まりで UI のジョブが 3 回とも落ちた（D1 の直しの run）。V の前に入れるので V をやり直さない |
| 0k-42 | `EventDragUITests:892` の 2 回目 | `testOnASundayFirstWeekTheSampleMovesToTheNextColumn` 1 本だけ押す時間を `Rig.hold`＋0.6 秒にする（値の確かめは 1 字も替えない。:892 の行も同じ）。`TESTS_1_5` の 1 行を作り直す（OK 200 のまま）。直しの後にまた線になった落ちが 1 回でも出たら本当の落ち（やり直しで通っても ○ にしない）で、止めて P2（門のある 2 回目の押し。§8.1）かアプリの調べへ。試し `r151-alt-drag1` の見込み（`docs/R1_5_1.md` の L50）が全部 ○ の後に取り込む。パレットのクラッシュは記録して見張る。`retried-tests.sh` はクラッシュの行も出す | D1 の直しの run の 3 回目と run 48450056105 の attempt 1 で同じ形＝ §8.1 の本当の落ち。1.5.1 のコードは関わらず、実行機の XCUI の止まりの後に指の押し下げが遅れて届き、1.0 秒の押しが 0.7 秒に届かなかった。凍結のテストで、コードに直す所が無い（押す道は 1.5 のまま、1.5.1 の道は写真モードで動かない）ので、§5.1 の「直せなければ止めて、契約を直す」。V の前に入れるので V をやり直さない |
| 0k-43 | 規約の改定のお知らせ（L51） | **1.5.1 に入れない**。アプリの中（紙の上の行・シート・設定 › 情報 の行）、店の新機能の文の 4 点目、審査メモの 3 点目、SUPPORT のお知らせ、今のページの頭の行、E の日の入れ替えを全部外す。施行日も 1/8・1/15 の締め切りも無い | 本人 12/10 18:0x「この件は保留」、18:3x「Googleカレンダーと直接繋ぐ以外の、計画を進めて下さい」（L52）。改定は Google と直につなぐ機能のためだけ（§0.1 の 6・§0.6）。今の規約は 1.5.1 でも字のとおり正しい。第 11 条は変更の時だけの決まりで、まだ何も知らせていない |
| 0k-44 | 今のプライバシーポリシーの小さな直し | **残す**。`SMALL_FIX_NOW.md` は 9e00cba とバイトまで同じのまま、公開日に入れる（12/9 の言葉のまま。新しい言葉は要らない）。TestFlight の確認ページに「公開の日に入れる物」として、「この内容で入れてよい」が含む物の 1 つに挙げる（新しい言い回しは作らない） | Google と直の字が無い。12/9 の言葉が名指しで含む（`docs/R1_5_1.md` の「本人の言葉（2026-12-09…）」）。`SMALL_FIX_NOW.md:3` は取りやめた改定の言葉に結んでいるので、確認ページでも見せて、後から「別の物への言葉で出した」と言われないようにする。字を替えれば言葉をもう一度（§8.5） |
| 0k-45 | 日付つきの 4 ページ（12/10 02:38 に Web main f2c5681 で公開） | **外した**。本人 12/10 19:2x「4 つのページを外して良い」の後、Web main から 4 つを消す 1 commit 625038a（木は bf8e9ba と同じ）を 19:27 に早送りで push（f2c5681..625038a）。19:28 に 4 つの URL が 404、今の利用規約・プライバシーポリシー・SUPPORT（日本語・英語）が 200 で中身が repo とバイトまで同じ。消す前の写しは backup。残り: 本人の Web のフォルダの早送り、`r151-legal` を 625038a の上へ作り直す、T0T' で道具の `WEB_BASE` を 625038a に結び直し `DATED_ON_BASE` を外す | 公開の物を消すので本人の言葉（第 3 版の §0.4・§7.6 と同じ決まり）。行わない改定を事実として書いていた。2/15 を過ぎるとページの頭「2027年2月15日から適用される」が嘘になった |
| 0k-46 | run 48500259686 | **V でない**（コードが替わる。§6.5）。回し直さない。§8.1 の読みの材料として最後まで読む。**§8.1 で本当の落ちになる読み**（0k-42 の線の形・パレットのクラッシュの繰り返し・新しい時機のテストの値の落ち・除く 1〜3・同じ形で続けて 2 回）**が 1 つでも出たら、原因を記録するまで V2 を push しない**（外すお知らせのテストと段だけの落ちは除く）。**読みの記録は h1 に書く（L53）**: `docs/R1_5_1.md` の「V1（48500259686）の読み」の節。iPad の :365 が除く 1（0i-27）で本当の落ち（初めての形）で、その原因をその節に書いたので止めは解けた。ほかの落ち（同期の段の上限・ジョブの上限・新しい像の組の写真の差）は止めではない。V2 の宣言の commit（`r151-v2`、取り込みの下）には、試し `r151-alt-menu1`（1 回目、×）と `r151-alt-menu2`（2 回目。L54）の結果・変異の代わりの確かめ（0k-47）・V2 の宣言（L53 の「V2 の宣言に前もって書く読み」を含む）を書く。新しい V（V2）は手元の `r151-w-hold16b`（`r151-w-hold16` の名前で push して速い道で緑だった頭。L53。L54 の後は h2''）の取り込みで、宣言から。手元の `r151-w-hold16`（3582feb。0k-50・0k-51 の前）は取り込まない | §6.5・§8.1 の揺れの決まり。押せば取り消されるので、終わるまで `r151` に push しない。読みの記録を h1 に置くのは、0k-50・0k-51 と試しの見込みがその節を引き、試しの push の前に要るから（L53。0k-42 でも L50 と見込みを試しの前に commit した）。V2 の宣言の commit はファイルの終わりに足すので、取り込みでぶつからない |
| 0k-47 | 変異（D1c） | **回し直さない**。MX1〜MX5（表の 6 行・変異 5）は無効、残りの変異 40（49 行）は ○ のまま。手元で、残りの行の場所のファイルが ec62ec4 とバイトまで同じか、替わったファイルでは引く行の字がずれた先で同じことを確かめ、V2 の宣言の commit に記録。替わるのは 2 つ: `SettingsScreen.swift` は :272 → :270（−2）、:588 → :582・:598〜:601 → :592〜:595・:613 → :607（−6）。`EventFetchWiringTests.swift` は :64 → :63・:93 → :92・:170 → :169（−1。ほかに :183 の 1 行の字が替わるが、引く行ではない） | 消すだけの替えで、残りの行のコードとテストは替わらない。0k-41・0k-42 も D1c の後の替えで回し直していない |
| 0k-48 | 確かめ表 | **19 の番号のまま**（番号を詰めない）、行 2・3 を「—（L51 で外した）」。後に行 20・21 を後ろに足した（今は 21 行。第 5 版）。「—」でよい行は 2・3・11・18（D4 の関門 4 も） | 道具と承認の commit の守りが 1〜21 で数える（`asc151/base151.py` の `TABLE_ROWS`、`confirm151/build_page151.py` の `ROWS`、§6.5。第 5 版で 19 から 21 に直す） |
| 0k-49 | 日付つきの下書きと作業の紙 | `docs/TERMS_20270215*.md`・`docs/PRIVACY_20270215*.md` を消す（お知らせのテストと同じ commit）。控えは `r151-w-legal` 9e00cba と backup。`docs/legal151/` の 4 つの紙は頭に「保留（L51）」の 1 行。`SMALL_FIX_NOW.md` は 1 字も替えない | repo は公開。main に「施行日 2027年2月15日」を持ち込まない |
| 0k-50 | iPad の遅れたタップの後の PencilKit のメニュー（`EventDragUITests:365`、L53） | 凍結の `EventDragUITests` を §5.1 の「止めて、契約を直す」の道で直す（0k-42 と同じ）。遅れたタップの後（`stillAsBefore` を `tapped` で呼ぶ 5 か所）、押し直しの前に、PencilKit の編集メニューの 4 つの字（「すべてを選択」「空白を挿入」「Select All」「Insert Space」）を `noPencilKitMenu` と同じ探し方で 3 秒探す。あれば、下の帯の「指でも書く」と「動かす」（`toolbar.move`）の間の空いた所（2 つの枠の真ん中、トグルの midY。iPad 13 で約 (884, 1319)）を 1 回タップして閉じ（L54 の 2 つ目の形。1 つ目の形のページの題のタップは、試し `r151-alt-menu1` で閉じた後に紙が上端へ動いた）、5 秒のうちに消えたのを確かめ、「指でも書く」の値をもう一度読んで前と同じことを確かめ、シートを見直してから `stillAsBefore` のほかの確かめを閉じた後の画面で読む。タップするのは、すき間が 40 pt 以上・点が紙の下端より 12 pt 以上下・2 つが同じ行・点が PencilKit のメニューの行の枠を 12 pt 広げた所の外、の全部が成り立つ時だけ（L54）。iPhone ではタップしない（L54）。閉じられない・タップする所が無い・iPhone で出た・「指でも書く」が替わったか読めない時は、別の字「PencilKit's own menu stayed over the press point after a late tap; not pressed again」で落とし、押し直さない。値の確かめ・押し直しの数（1 回）・late の行の字と数え方・:365 の XCTFail の字と行・段の行の数え方・実行機の型の 5 つの字・アプリのコードは替えない。`TESTS_1_5` の 1 行を作り直す（OK 200 のまま。L54 の後は `1ce3a2ac7f660cc8db5687b4d927d1022e3a8c7433b8d3ed10c1b1ab45bd78ac`）。試し `r151-alt-menu2` の見込み（`docs/R1_5_1.md` の L54 の節。1 回目の `r151-alt-menu1`（L53）は ×）が全部 ○ で、速い道が緑の後に取り込む。D' は入れない（L54）。10 秒の寿命と XCUI の待ちの競りは直さない。月（:691）の遅れた「開く」は日付か帯に落ちて、0k-50 の前のまま遅れたタップ自身の形で落ちる（1.5 からの作り。0k-50 では替わらない）。iPhone では遅れたタップの点で `checkInkStays` が落ちうる【推定】。V2 で :365 の「did not come」がまた出たら、同じ形の 2 回目で本当の落ち（§8.1） | V1 run 48500259686 の iPad で、:365 が除く 1（0i-27）の本当の落ち（初めての形）。1.5.1 のコードは関わらない。実行機の止まりで「複製」のタップがメニューの 10 秒の後に届き、紙に落ちたタップに PencilKit が自分の編集メニューを押す所の上に出し、押し直しの前の `stillAsBefore` がそれを見なかったので、2 回目の押しが「すべてを選択」に当たった（`docs/R1_5_1.md` の「V1（48500259686）の読み」の節）。最近の iPad の 6 回中 3 回で、タップが 10 秒の縁まで来ている。V2 で同じ形が出れば、2 回目で V2 を失う。凍結のテストで、アプリに直す所が無い（短いタップでの PencilKit のメニューは 1.4.4 からの動き【推定】）ので §5.1 の道。V の前に入れるので V をやり直さない。L54: 試しの 1 回目で、題のタップは 7 回ともメニューを閉じたが、約 0.2 秒後に紙が上端へ動いた（【推定・強】システムの上端へのスクロール）。帯は紙の下で、上端から最も遠い。「指でも書く」を読み直すのは、点の隣の 2 つ（トグル・「動かす」）が触れれば設定か画面を替えるから |
| 0k-51 | 上限と同期の段のログ（build.yml、L53） | Build and test のジョブ 160 → 200 分。段「Sync engine tests, repeated (1.2.3)」20 → 30 分（`id: syncrepeat` を足すだけで、run の中は 1 字も替えない。§6.1）。その段が通らなかった時（outcome が failure か cancelled）だけ走る観るだけの段「Sync engine tests, what their log holds when they did not pass (1.5.1)」（`# N190`。速い道では走らない、`continue-on-error: true`、3 分）を足す: ログの最後の 120 行、passed・failed・started の数、最初の時刻の行とテスト、終わりの無い最後の started のテスト、lockdown と 120 秒の待ちの行。Blank の段「Shots on four devices」95 → 120 分、Blank のジョブ 175 → 200 分。数・落ち 0・写真の数・大きさの閾値（330,000・470,000・490,000）は替えない。観る段は `LC_ALL=C` で読み、落ちうるコマンドを守る（実行機の shell は `bash -e`）。build.yml は 310,147 B（§5.6） | 上限は値の確かめでなく、止まりの守り。V1 で同期の段が 20 分で止まり（出力はファイルにだけ書き、止められると tail が出ないので、中身は読めない）、Build and test のジョブが 2h40m を越えて写真が抜けた（J-4 70／77）。新しい像 `20261207.0423.1` で、同期の段のテストの前が 123〜256 秒から 415・576 秒に延び、段は 799・885・1,240 秒以上、ジョブは 138.7・147.1・160.9 分以上（古い像の最大 121.4）。Blank の段は V1 で 91.2／95。V1 で 9 割を越えた上限だけを上げる（Blank のジョブは 120＋35＋40＋残り約 3 ＝ 約 198）。止まりは 30 分で止まり、観る段で止まりか遅さかを読む（`docs/R1_5_1.md` の L53、BUILD_YML_NOTES の N190 と N11・N46・N108・N115）。V の前に入れるので V をやり直さない |
| 0k-52 | 手書きの写真の段の中の撮り直し（V3 run 48689199149 の後。L56・L57） | CI・tools と凍結でない `PaletteShotsUITests.swift` だけを替える（Sources・TegakiKit・project.yml・凍結のテストと凍結の表・`tools/shots/ink_ref_xcui.tsv` は替えない。新しい `func test…()` は足さないので、§5.6 の数（UI 117・飛ばし 42 ほか）は替わらない）。span-shots と span-shots-my の写真の段で、台ごとに palette と span-my の写真の手書きを新しい参照 `tools/shots/ink_ref_xcui_151.tsv` で確かめ、1 つの台で欠けがちょうど 1 枚の時だけ、その写真を同じ台で 1 回撮り直す（`tools/ci/ink-photos.sh`。BUILD_YML_NOTES の N191〜N199）。`PaletteShotsUITests` は `TEGAKI_PALETTE_ONLY`（その名前の写真だけ撮る）と `TEGAKI_PALETTE_LATE`（同じ起動の遅れの写真）を読み、どちらも空なら今と同じ。使う条件 5 つ・置き場・上限（枠 600 秒・段の残りの守り・span-shots の写真の段 110 → 120 分・ジョブ 155 → 165 分）・遅れの写真（4 秒）・撮り直しの読み・止め A〜F・C2 と C1（試しの 4 つの条件つき）・V3 の 3 本の厳しい見張り・試しと置き替えをしない形は §8.1。値の確かめ・写真の数・閾値（330,000・470,000・490,000）・数える回し直しの数（run の全部で 2 回）は替えない。build.yml の大きさは push の前に測って記録する（330,000 以下）。試し `r151-alt-ink1` の見込みが全部 ○ で、速い道が緑の後に、新しい V4 の宣言から | V3 の attempt 1 で、palette と span-my の写真が 1 枚ずつ、データは全部あるのに手書きを描き終わる前に撮られた（palette は冷えた台の最初の起動、span-my は 512 lu のタイル 1 枚）。埋めるには数える回し直しが 3 回要り、V3 は V でなかった（L56。本当の落ちは 0）。撮り直しは新しい起動で描き直す（1.4 D0b の `tools/shots/ink_retake.sh` と同じ考え。1.4.5 の ko の月は 2 回目で足りた）。読みの決まりを緩める（pk・ink が無事なら欠けを数えない）のは結果を見てから緩める向きなので取らず、撮り直しを見える形で残し、1 回目も読み、止めの形を run の前に書く（L57。設計は scratchpad の `v4design/DESIGN.md`）。撮り直しで足りた写真を × にしないのは数える落ちの形を替える読みなので、宣言だけでなく契約にも書く（前例: M7D §3.5 (f) の D0b、0k-41、0k-51）。ColorPanel :118 は色の選びのプロセスが 10 秒の窓の後に来た（33 の run でタップから 3.8〜19.5 秒、中央 8.0 秒。窓はタップから 11〜15 秒で終わる。薄い余りは 1.4.2 から）。:149（わけは分からない。33 の run で初めて）と Span :90（線は描けていて、XCUI の読み 1 回が約 6 秒かかった）は CI で狙う手が無いので、厳しく見張る。【推定】撮り直しで足りるか、C1 が効くか、手書きが「遅れて来る」か「来ない」かは分からない。止めの形が増えたので、アプリに欠けが無くても V4 が止まりうる（止め A 約 2%・B 約 3%・3 本の見張りで数 %〜約 8%。厳しい側を取った）。V3 は V でないので、V4 の前に入れる |
| 0k-53 | iPhone の帯の前の静かさの守り（試し `r151-alt-ink1` の 1 回目の後。L58〜L60） | **使わない（試し 2 で ×、L62）**。試し 2（run 48841004900）で、guard-3 は床まで待った後に帯 7 で :191、guard-2 は帯 1 の最初の問いが 12.4 秒、守りの無い対照は :494。0k-54 に替えた（build.yml に守りの行は無く、`PaletteShotsUITests.swift` は 069fc39 のバイト）。以下は第 4 版の直し（5）の字のまま。CI と凍結でない `PaletteShotsUITests.swift` だけを替える（Sources・TegakiKit・project.yml・凍結のテスト（`SpanShotsUITests` も）と凍結の表は替えない。新しい `func test…()` は足さないので `func test` は 2 つのまま、§5.6 の数は替わらない）。span-shots の写真の段の `run_shots`（本番と `-again`）で、iPhone だけに `TEST_RUNNER_TEGAKI_PALETTE_QUIET="<起動の時刻＋870>,300,30"` を渡す（起動し直した時はその起動の時刻。`BOOTED_AT`）。iPhone の最後の起動の中で、写真と行の後に紙を `settled()` と同じ読み方で 0.5 秒おきに読み、床（T0＋14.5 分）を過ぎて最後の 30 秒の読みが全部 5 秒より短くなるか、300 秒で止める（読みの秒・上限・窓は単調な時計）。1 行 `palette quiet:`（段がログから出す。合否の外）。守りに XCTFail は無いが、守りの読みが XCUI の誤りを返せば testPalettePhotos の落ちになる（WEDGED の字なら `-again`、ほかは名の出た落ちとして読む）。返らない読みは上限でなく 600 秒の watchdog が止める。写真・`palette shot:` の行・遅れの写真は替えない。ipad11 は守らない。:191 の読みは緩めない。試し 1 の T12 の iPhone の分は、試し 2 の TQ で置き替える（リードの決め。L60 の (5)）。試し 2 の見込みは push の前に書く。build.yml は 312,985 B（330,000 以下。push の前に測り直す）。BUILD_YML_NOTES の N200。詳しくは §8.1 | 試し 1 の span-shots が、iPhone の :191「the canvas never settled」で続けて 2 回落ちた。わけは起動から 10〜13.5 分のアクセシビリティの止まり（15 の走りのうち 14 で T0＋10.08〜12.79 分に始まる。V4 の前の run にも ipad11 にもある）で、V4 のせいではない（L59・L60）。1.5.1 の run から、iPhone の帯 1 がそこに当たる（T0＋10.75〜14.57 分）。凍結のテストは替えられないので、テストの前の待ちを替える（起動の後の `sleep 60` と同じ種類。読みは緩めない）。床は XCUI の始まりでなく起動に合わせる（XCUI の始まりに合わせると、走りによって帯 1 が止まりの終わりにかかる。見直しの役の指摘）。最後の起動の中で読むので、起動は増えない。費用は iPhone で中央 0.5〜4.3 分、多くて約 5 分（返らない読みは 600 秒の watchdog まで）。ipad11 を守ると最大 7.6 分延び、撮り直しの 110 分の守りに近づくので、V4 の前からの危うさ（およそ 9 回の走りで 1 回）として受け入れる（L60 の (3)）。【推定】効くかは試し 2 と V4' で見る。止まりが床の後まで続けば守りは上限で終わり、帯 1 はまだ落ちうる。遅い読みの線は 5 秒（止まりの外で 3.3 %、中で 13.7 %）。初めの案の 2.5 秒は床の後の読みの 15 % を遅いとし、守りの多くが上限まで待って帯 1 を 2 つ目の止まり（T0＋17〜21 分）に近づける（見直しの役の指摘） |
| 0k-54 | シミュレータの起動の後の 2 つの騒ぎを止める（試し 2 と Stage 0 の後。L62・L63） | （順・上限・場所・`print`・行の形は 0k-57 で替えた）CI と tools だけを替える（Sources・TegakiKit・project.yml・凍結のテスト（`SpanShotsUITests` も）と凍結の表は替えない。`PaletteShotsUITests.swift` は 069fc39 のバイトに戻す。`func test` は 2 つのまま、§5.6 の数は替わらない）。span-shots の写真の段で、4 台のそれぞれの起動の `bootstatus` の直後と、`-again` の前の起こし直しの `bootstatus` の直後に、`tools/ci/sim-quiet.sh` がシミュレータの中の chronod と PosterBoard を disable と bootout にする（user/foreground）。1 行 `sim quiet:`（合否の外）。段を止めない（別のプロセス・呼び 1 回 60 秒まで・始まりから 150 秒の後は呼ばない・いつも 0）。費用は 1 回の起動ごとに 15〜60 秒ほど、4 台で 1〜3 分。ほかの段には入れない。0k-53 の守りは外す。:191 の読みは緩めない。試し 1 の T12 の iPhone の分は、試し 3 の Q1〜Q7 で置き替える（リードの決め。L63）。試し 3 の見込みは push の前に書く。build.yml は 312,723 B（330,000 以下。push の前に測り直す）。BUILD_YML_NOTES の N201（N200 は使わない）。詳しくは §8.1 | 試し 2 で 0k-53 の守りは足りなかった（guard-3 の帯 7 の :191、対照の :494）。止まりは起動のたびの 2 つの騒ぎ（ウィジェット T0＋10.9〜15.9 分、ポスター T0＋6.45〜17.45 分の決まらない時）の始まりと重なる（VM の全体が止まるというのは読みの一つ）。待ちでは時の決まらない騒ぎを避けられない。Stage 0（この Mac の使い捨ての iPhone 17）で、慣らしの起動はポスターの騒ぎを消さず（2 回目の起動で 38〜45、7.0 GB）、ホストから拡張を止める形は終わらなかった（12 分で 993 回）。chronod と PosterBoard を止めると、12 分の間どちらの拡張も新しく来ず、台の CPU は中央 1 %、起動と写真は普通だった。アプリと凍結のテストは替えない（凍結のテストの前提の環境を替える物で、起動の後の `sleep 60` や C1 と同じ種類）。この段だけにするのは、凍結の帯が止まりで落ちたのがこの段で、試し 3 もここで測るから。ほかの段にも実行機の止まりの落ちはあった（0k-42 の :892、0k-50 の V1 の iPad :365。試し 1 の span-shots-my に 31 秒の止まり）が、それぞれ別の直しで V3 の attempt 1・試し 1 では緑で、そこでの止め方は試していない（ほかの段は V4 でも騒ぎにさらされたまま。UI の V3 の厳しい見張りも）。【推定】名の付いた騒ぎの無い止まりは残りうる（試し 2 で 2 つ）。止める前に起きていた拡張と、PosterBoard なしで起きる 1 つのポスターの拡張は残る（手元で 1 つ）。iPad mini と iPad Pro 13-inch、関門の段、4 台の順は V4'' で初めて見る。ホームの画面の見た目（ウィジェットが空の箱）は、アプリの画面の写真には入らない見込み（横の写真は画面の全部なので、試し 3 の強い差で読む） |
| 0k-55 | 騒ぎの後の静まりを待つ（試し 3 の後。L65・L66） | （上限・場所・行の形は 0k-57 で替えた）`tools/ci/sim-quiet.sh` だけを替える（build.yml の呼び場所と呼び方は 0k-54 のまま。`# N202` の行だけ足す）。print の後、2 秒おきにホストの `ps` で台のプロセスの木を数え、chronod・PosterBoard・ウィジェットの拡張が 0 になる最初の数えまで待つ（90 秒まで、始まりから 240 秒まで、`ps` は 1 回 20 秒まで）。何も止めない。止めた呼びの後は待たない。行の終わりに `settled <n> s: …`／`not settled after <n> s: …`／`settle skipped: <わけ>`（合否の外）。いつも 0 で終わる。費用は 1 回の起動ごとに 0〜90 秒（1 回目の起動で 0〜60 秒の見込み、起こし直しの後はほぼ 0）。BUILD_YML_NOTES の N202。詳しくは §8.1 | 試し 3 の Q2 ×: 止め方ありの 2 つの iPhone で、ウィジェットの拡張 23 と 26 が `sim quiet:` の行の後 13〜54 秒生きていた。chronod 自身は行の前に止められていて、拡張はホストが chronod の報告を書き終えた頃に消えた（行の 25 秒後と 56 秒後）。待てば、試しがひとりでに着いた形に行の前で着く。ホストから止める形は CI で見たことの無い道で、写りが替わった後なので取らない。【推定】拡張が報告を待つという読みは示していない。実行機の ReportCrash が 90 秒より遅ければ拡張は残る。CI では試し 4 で初めて見る |
| 0k-56 | iPhone の写真のダイナミックアイランドを 1 回撮り直す（試し 3 の後。L65・L66） | CI と tools だけを替える（Sources・TegakiKit・project.yml・凍結のテスト（`SpanShotsUITests` も）と凍結の表は替えない。`PaletteShotsUITests.swift` は 069fc39 のバイトのまま）。CI が `simctl io screenshot` で撮る iPhone の写真（`watch_photos`、J-4 と l10n の `shoot`、`ink_retake.sh` の撮り直し）を `tools/ci/island_check.swift` で見て、アイランドがあれば 3 秒後に 1 回だけ撮り直し、撮り直しを残す（アイランドが残っても残す）。比べ方と関門は緩めない。撮り直しの失敗は 1 枚目と同じ道（watch_photos では「failed」の答え）。1 枚目は `<名>.island-first.png`（比べない）、1 行 `island: <台> <写真>: first=island retake=<island\|clear\|failed> after 3 s` と台ごとの `island count: <台> <n>`（合否の外）。J-4 の物は `shots/` の外（`compare_shots` が片方だけの写真で落ちるため）。iPad は見ない。checker が無い時は今日と同じ。BUILD_YML_NOTES の N203。詳しくは §8.1 | 試し 3 を止めた写りの替わり（L65）は、simctl の写真に SpringBoard のアイランドが入る癖で、止め方の無い run でも少なくとも 9 回出ていた（L66）。アプリも止め方も替えていない写りで、帯のテストや V の読みを落とす物ではないので、撮り直しで避ける。凍結のテストは替えない。【推定】実行機で SpringBoard を遅らせる物は分かっていない。止め方が回数を変えるかも分からない（比の幅 0.23〜260）ので、試し 4 で腕ごとに数える。6.9 インチの箱（284×110）は手元と CI の 1 枚で測ったが、CI での撮り直しは試していない。XCUIScreen の写真と store-shots・duo の写真は見ない。約 4 秒より長い遅れは撮り直しにも残る |
| 0k-57 | 起動の後の騒ぎを、XCUI の全部の起動で、時計の上限で止める（V4 の後。L72・L73） | CI と tools だけを替える（Sources・TegakiKit・project.yml・凍結のテストと表は替えない）。`tools/ci/sim-quiet.sh` を書き直す: 上限は時計（呼び 300 秒・静まり 120 秒・全部 600 秒か 3 つ目の引数・`ps` 20 秒）、chronod と PosterBoard を並べて、`bootout` の後に `disable`、止まった呼びがほかを止めない、`print` は無し。呼ぶ所を XCUI のテストの起動の全部に広げる（新しく 11 か所。撮り直しの無い run で 23 行）。行は合否の外。上限: Blank の写真の段 150 分・ジョブ 240 分、l10n の写真の段 90 分・ジョブ 175 分、span-shots の写真の段 140 分（`inkp_setup palette 140` も）・ジョブ 185 分。BUILD_YML_NOTES の N204・N206。詳しくは §8.1 | V4 は、止め方の無い l10n の XCUI の段の止まりで落ちが 1 回出て、止め方のある段でも 4 台のうち 2 台で終わりまで行かなかった（L72）。時計だけを直しても V4 の 2 台は止まらないので、順番と並べ方も替える。段の撮り直しで通った名の出た落ちは数える落ちのまま（読みは緩めない）。【推定】重い実行機で上限の中に終わるかは CI でしか分からない。iPad mini（iOS 27.0）と iPhone 18 Pro Max は試し 6 で初めて見る |
| 0k-58 | 手書きの見本の欠けた写真（V4 の後。L72・L73） | CI・tools と凍結でない `BlankPaperShotsUITests.swift` だけを替える。背の高い年の写真は紙が落ち着いて 30 秒後（1 秒後と 5 秒後は `early/` に記録、pk と ink を写真の直後にもう 1 回読んで出す）。l10n の祝日の 2 枚は 15 秒後。l10n だけ `INK_KEEP` で、欠けた 1 枚目と同じ起動の 10 秒後の写真を残す。`ink_ref.tsv` の 15 行から古い升を除き、シートの 8 行を足す。写真の数は替えない。読み: シートの欠けは撮り直しが足りても数える落ち（en の祝日は止めて読む）、背の高い年が 30 秒後も欠けなら止める（ジョブを回し直さない）、pk・ink が 31 と 31 でなければ（`?` も）値の落ち、段の中の撮り直しは欠けの出た回数として書く、5 秒後に欠けて 30 秒後に足りていればアプリの見つけた事として報告。BUILD_YML_NOTES の N205。詳しくは §8.1。L75 の後: 手書きの欠けの V5 の読みは L75 の (4)、背の高い年の 30 秒は (5)、`inkp_setup palette 140` は (6)、en の祝日の T2 と L31 は (7)（§8.1 の注） | V4 の attempt 1 の写真の欠け 2 枚は、手書きを見る仕組みが無いか、古い表で働いていなかった。手元の測り（12/14）で、祝日の欠けは「遅い」、背の高い年の欠けは「来ない」（60 秒以上追った 16 回が全部欠けたまま。アプリの `attach` が倍率の決まる前に線を入れるため）と分かった。だから背の高い年の 30 秒は、欠けを直す物でなく、遅い欠けと来ない欠けを分ける物。待つだけにして撮り直しを足さないのは、30 秒後も無い手書きを CI が黙って直さないため。アプリを直すかはリードの決め（§8.1）で、0k-58 は替えない。1〜30 秒の遅れは関門に掛からなくなるので、途中の写真と値で見張り、見つけた時は報告する |
| 0k-59 | 手書きが描かれないまま残る（アプリの欠け。L74。12/16 に足した） | **最初の倍率の後、main actor の次の回りで、線をもう 1 回入れる**（`InkCanvasView.swift` の `scheduleRedrawAfterFirstZoom`・`redrawAfterFirstZoom`）。`attach` の 1 回目（:809 の `setDrawing`）は残す。入れ方は 1 つの同期の塊: 空の絵を入れ、すぐに台帳の絵を入れ、その間は何も比べない（`isApplyingDrawing`）、台帳の対応を canvas の線に結び直し（`bind`）、最後に PencilKit の取り消しを空にする。何もしない時: canvas が無い（`detach` の後）、もっと新しい最初の倍率がある（ページの替わり）、新しいページの作り直しを待っている（`resetScroll`。そのページの最初の倍率が自分の分を入れる）。ペンが下りている・落ち着きの待ち・投げ縄で動かしている時は入れず、持ち越して、ペンの上がった後の `applyPending` の次の回りで入れる（同じ絵をもう 1 回入れるだけの `pendingDrawing` の道は使わない。B の形で治らないため）。つなげたページ（1.3）も同じ道（`setWindowDrawing` は使わず、shiftProbe の印は出さない）。凍結の表は `DATA_1_1` の 1 行目だけを作り直す（§4.4）。凍結のテストは 1 字も替えない。新しいテストは凍結でない `Tests/TegakiCalendarTests/InkFirstDrawingTests.swift`（11 本。順・空の絵が先・間の比べで消えない・線・↶・ページの替わり（イベントの押さえの間も）・detach・ペンの下・つなげたページの attach と detach・PencilKit の取り消し）。直しの一部を戻す変異 12 のうち 10 を、この 11 本が捕まえた（今の順に戻す変異では 11 本のうち 9 本が落ちる）。捕まえない 2 つ（PencilKit の取り消しを空にしない・`bind` しない）は、試しのホストでは何も替わらない（PencilKit がこの入れ方で取り消しを積まず、同じ線を返す）ので、`setDrawing` と同じく残す。（L75 で取り込んだ時の数と決め: `InkFirstDrawingTests` は直しの見直しの後の 12 本（§1.3 の 10・§5.4）で、変異は F1〜F13 の 13 のうち 10 を捕まえる。捕まえない F8・F12 は L75 の (8) で受け入れた（F9 は今の形では同じ働きの変異。`FIX.md`）。直しは L75 の (1) で 1.5.1 に入れ、完全でないことは (3)、`DATA_1_1` の 1 行目は (2) で受け入れた） | **わけ（測り）**: `attach` が、紙の大きさと最初の倍率の決まる前（frame 0・倍率 1）に線を入れ、その後で `containerDidLayout` が倍率を決めても線を入れ直さない。この順だと PencilKit がタイルの単位で線を描かないまま残し、待っても出ない（12/14、iPhone 18 Pro Max の背の高い年で 505 回の起動のうち 156 回、待って出た回 0、60 秒以上追った 16 回は全部欠けたまま。13 インチ iPad の週・月・日も 9 回ずつのうち 5・2・2 回。どの回も pk=31・ink=31 で、線は失われていない）。12/14 の実験: 次の回りで入れると 70 回のうち 0（同じ回りで今の形は 26）。倍率と同じ回りの中で入れると 113 回のうち 4、倍率の直後にもう 1 回入れると 8 回のうち 3。12/16 の比べ（使い捨てのシミュレータ、6 秒と 31 秒の写真、1 つの形につき 40 回の起動）: 今の形 34/80（背の高い年 24/40・iPad の週 10/40）、空の絵を先に入れる次の回りの形（この直し）1/80（1/40・0/40）、同じ絵をもう 1 回だけ入れる形 30/80（20/40・10/40）。背の高い年の Fisher の正確検定で、今の形と直しは p≈1e-8。1,622 画素の下の端のタイルの欠けは、どの形でも残った（今の形 3、直し 1）。遅らせた入れ直しは倍率の後 75〜290 ms で走り、contentSize・offset・倍率を 1 回も動かさなかった（120 回のうち 0）。**出している版にもある見込み**: この順は `InkCanvasView.swift` の最初の版（83dd154、2026-10-12）からで、1.0 から 1.5 まで同じ【推定】。実機・iOS 27.0 では確かめていない。0k-52 の「アプリの欠けの証拠は無い」の読みと BUILD_YML_NOTES の N191 の「描き終わっていなかった」の読みは、この欠けだった見込みで直した |

---

## 12. 確かめていないことと出典

### 12.1 確かめていないこと

1. ~~1.5.1 を先に出すことへの本人の字~~ → 12/9 に問い 2 は「はい」（L48）。L51 の後は順の結びが無い（0k-1）。
2. `refreshSourcesIfNecessary()` がすぐ返る（同期の呼び出し）こと、オフラインでも軽いこと、iCloud をたいてい数秒〜数十秒で取りに行くこと（Apple の資料は「頼み」とだけ言う）。電池への影響（測っていない）。
3. Google の予定の `calendarItemExternalIdentifier` が `@google.com` で終わる形（GOOGLE_SYNC_STUDY §5 の見込み）。iCloud の源の題が全部の言葉で「iCloud」であること。
4. `.EKEventStoreChanged` が裏でも届く（届いた時の `bg` の行）こと。
5. 痩せの G1・G2（GitHub が注の無い build.yml を同じに読むこと）。試しは手元の Ruby Psych まで。YAML の錨の対応（第 2 段）。
6. 速い道: 今の正規表現（`build.yml:935`）は新しい 9 クラスのどれにも当たらない【事実: 第 2 版で Python で当てた】ので、c2 で 9 クラスを名前で足す（N_q ＝ 59、k ＝ 9 の見込み。§5.6）。足した名前で本当に走ることは G1 と D1 の速い道で確かめる。iPad 13 の予定の指の数の書き方（12 か 11＋1）。UI の数の元（1.5 の §15.10 の「UI functions 120」と、V3 で走った iPhone の 117（飛ばし 42）の関係。§5.6 は V3 の 117 に 3 を足した）。
7. 手元の Mac Catalyst で変異の表を作る道が今も使えること。
8. ~~お知らせの写真の段の時間~~ → L51 で段を外した（0k-29）。
9. ~~アプリの中のお知らせの Google の名前と審査 2.3~~ → L51 でお知らせを外した。審査メモにも Google の名前は無い（§7.3）。
10. **法律の判断**: EU の製造物責任（指令 2024/2853 の適用の始まりの日を含む。D4 の関門 6）。今のプライバシーポリシーの小さな直し（§7.6）が §10 の「小さな文言の修正」に当たるか（`docs/legal151/OPEN_POINTS.md` の 1.9）。専門の人に見てもらっていない（改定の文・第 11 条・お知らせの形の問いは L51 で無くなった）。
11. ~~Google の確認（OAuth の審査）に要る文~~ → L51 で Google と直につなぐ件は保留（GOOGLE_SYNC_STUDY）。
12. App Store Connect の年末年始の受け付け（2026 年の休みの日）。
13. ~~en-US の新機能の文でのアプリの呼び名~~ → 第 2 版で決めた: 「the app」（今の `docs/store/en-US/whatsnew.txt` に合わせる。§7.2）。
14. `revision` が読み直しのたびに 1 つずつ進むことに頼る `events load` の数え方が、窓の道（つないだページ）でも同じ札で読めること（`SpanSession.reloadEvents` は `revision` を見て読む。§3.5 の 4 は画面のページの `events` を数える）。
15. 1.5 の審査の結果と日（12/9 12:43 提出）。§0.3 の日は全部その見込みの上。
16. iOS が、中身の替わらない `refreshSourcesIfNecessary()` のたびに `.EKEventStoreChanged` を出すか（出すなら 60 秒ごとの読み直しと窓の組み直しになる。§3.12 の「前提と落とし所」）。V と D3 の記録で数える。
17. 省データモード（Low Data Mode）で iOS が予定を取りに行くか。手書きのペーサーは定期の取得を `constrained` で止める（`Sync/ForegroundPacer.swift:202` の門 4・5）が、予定の poll は止めない（§3.3）。D3 の記録で見て、そろえるかを次の版の前に決める。
18. iPad のマルチタスク（Stage Manager・ほかの窓と並べる）で、見えていても `inactive` の間は poll も追いかけも止まる（§3.3）。確かめ表は画面いっぱいだけで見る（§9 の準備）。
19. ~~2027-01-15 までに審査が通るか~~ → L51 で締め切りが無くなった。
20. ~~Google の許可の範囲と 2 度目のお知らせ~~ → L51 で無くなった（Google と直につなぐ件は保留）。
21. ~~紙の上のお知らせの行の幅と文字の大きさ~~ → L51 でお知らせを外した。
22. XCUI では 1.5.1 の live の main thread の仕事と長押しの重なりを見ていない（§9 の行 5・7・8・10・12〜14 の指の押しと、行 17 の記録で見る）。写真モードでは、ペーサーの約 60 秒ごとの `refreshSourcesIfNecessary()`、EventFetchLog の書き込み、`.EKEventStoreChanged` の後の読み直しが止まるため（0k-42。押す道そのものは 1.5 のまま）。
23. 0k-50（L54 の 2 つ目の形）: 下の帯の「指でも書く」と「動かす」の間の 1 回のタップで PencilKit の編集メニューが閉じること、そのタップが何も替えないこと（画面・「指でも書く」の値・帯の枠・「動かす」の選び）、XCUI が読む 2 つの枠のすき間が 40 pt 以上あること（写真の測りでは約 57 pt）、3 秒の探しがとても遅く出るメニュー（V1 ではタップの約 6 秒後）を逃さないことは、手元のシミュレータで確かめていない（XcodeGen が手元に無い）。試し `r151-alt-menu2` の late-fix の 3 つの部と inert の部で見る。左利きの時と、帯を横や上に移した iPad では、条件が外れてタップせずに落ちる（V2 のテストは既定の位置だけ）。1 つ目の形（ページの題のタップ）は、試し `r151-alt-menu1` で 7 回とも閉じたが、その後に紙が上端へ動いた。10 秒の寿命と XCUI の待ちの競りは残る。0k-51 の観る段は、手元の偽のログ 9 つ（止まった・終わった・無い・空・テストの前だけ・NUL・壊れた UTF-8 のバイト 2 形・正しい日本語）を `/bin/bash -e` と C・UTF-8 の 2 つのロケールで確かめただけで、本物の止まりではまだ走っていない。

24. **0k-59（L74 の後に足した）で確かめていないこと**: 実機（iPad・iPhone）と iOS 27.0。写真モードでない、保存した手書きのあるふつうの起動（試しは全部写真モードの見本の手書き）。重いページ（線の予算の近く）の開く時間とちらつき（§10）。ペンが下りている・落ち着きの待ち・投げ縄で動かしている・予定の押さえの持ち越しは単体テストだけ（シミュレータの起動では 1 回も起きていない）。Apple Pencil で開いてすぐ書く線（試しは指だけで、XCUI は起動の約 1.6 秒後までタップを送れない）。つなげたページ（つなげた月・週）の起動の数え。残りの欠け（背の高い年の 1,622 画素、iPad の月の 592 画素、新しい線 1 本が見えない回）の原因。シミュレータで欠けの出る割合は日と起動のしかたで大きく動く（12/16 の夕方の simctl の起動では今の形でも 73 回のうち 1）ので、数えは XCUI の起動で今の形と交互に比べた。（L75 の (3): 直しは完全でない。残りは後の版で、それだけの項目（Things）として、実機での見と一緒に扱う）。実機の目は §9 の行 20・21（行 21 は第 5 版で足した。L91 の (4)）

### 12.2 出典

- 本人の言葉と決定: `docs/R1_5.md` L40〜L47（:3160-3201）。
- 版の計画と下調べ: `docs/GOOGLE_SYNC_STUDY.md` §3.2（:141-）、§4.1、§4.9、§8.1、§9.1。
- 1.5 の契約と記録: `docs/R1_5_CONTRACT.md`（§8.1・§9・§11.1（:1373-1384）・§14.13・§15.4・§15.10・§15.11）、`docs/R1_5.md`（V3 の読み :2961-、D4 の記録 L47 の後）。
- 形の元: `docs/R1_4_5_CONTRACT.md`（§0〜§13）。
- 記録の項目: scratchpad `synclog15/plan-additions.txt`（14 項目、LOGGING GAPS、CALENDAR IDENTITY）。
- 下書き: scratchpad `c16/rows40-46-and-texts-drafts.md`（行 40〜46、店・SUPPORT・確認ページの字）。
- 規約: `docs/TERMS.md`（第 3 条 :22-31、第 4 条 :33-38、第 7 条 :70-75、第 8 条 :77-82、第 9 条 :84-96、第 11 条 :103-107、付則 :124-126）、`docs/PRIVACY.md`（§3 :33-44、§10 :81-83）。
- Google の決まり（法律の判断はしていない）: Google Workspace API User Data and Developer Policy（<https://developers.google.com/workspace/workspace-api-user-data-developer-policy>）、Google API Services User Data Policy（<https://developers.google.com/terms/api-services-user-data-policy>）、Google アカウントのヘルプ 13533235、Google のプライバシーポリシー。
- Apple: `EKEventStore.refreshSourcesIfNecessary`（頼みであること。developer.apple.com/forums/thread/766375 の話）、`EKCalendar.calendarIdentifier`（完全な同期で ID が失われる）。

---

## 13. 記録

| 版 | 日時（JST） | だれ | 替えたこと |
| --- | --- | --- | --- |
| 第 1 版 | 2026-12-09 14:2x | 書く役（Workflow wf_6866240a-ba8） | 初めて書いた。4 つの地図（コード・CI・段取り・文）と plan-additions・c16 の下書きから。地図どうしの食い違いは: 決めどころの番号を 151-n に（段取りの地図の 0k- は使わない）、施行日を 2/1 から 2/15 に（151-21）、「今すぐ同期」はいつも押せる（151-6）、確かめ表は 18 行から 19 行に（1.5 の行 7 を足した。151-33）、変異は 2 つの地図の頭の字をまとめて MQ0 を足した（151-34）、新機能の文を 4 点から 5 点に（O6、151-26） |
| 第 2 版 | 2026-12-09 15:1x | 直す役（Workflow wf_6866240a-ba8） | 3 つの目（決まり・コード・本人と規約）の見直しを入れた。must 16 は全部、repo で確かめてから入れた（退けた物は無い）。should 48 は 44 を入れ、4 を一部だけ入れた（§13.1）。主な替え: §0.4 に問い 2（1.5.1 を 1.6 より先に出すか、L46 の字を引く）と問い 3（新しい 4 つのページ）、Web に出すのは言葉の後だけ、E の日の入れ替えの守り、凍結の T2 と `trimmed` の行、`TESTS_1_5` 17 行を名前で、速い道に 9 クラスを名前で、poll の時計（落とした tick は 60 秒）、お知らせの日付の門、テストの継ぎ目（純粋な関数）、変異の表（44＋MQ0、手順 (1)〜(4)）、`first page`、公開日と T0・T0' の呼び分け、プライバシーポリシーの変わる所（P-2・P-3・P-5・P-8・P-11）、お知らせの字（「この機能のある版のアプリでだけ」・第 11 条 第 3 項）、施行日を 3/1 に替える時の全部、決めどころの番号を 0k-n に |
| 第 3 版 | 2026-12-09 17:0x | リード | 規約の確認ページの見直し（Workflow wf_ca06c58c-010 の A1・A2・A6）に合わせた: §0 の頭「同じ字」→「同じ中身」、§0.4 問い 2 の理由（30 日は法律の確かめをしていない、安全のための選び）、問い 3 のページのつなぎ（公開の日までつながず、公開の日から今のページの頭の行と SUPPORT から）と答えが無い時（「1.5.1 を審査に提出して良い」を問い 3 の「はい」と受け取る）、§7.4 の「主な変更箇所」（字が変わる節。第 5 条を含む）。§7.6 の小さな直しに PDF の例外を足す（リードの決め。OPEN_POINTS 1.19 (4) の (a)） |
| 第 3 版の直し | 2026-12-09 18:4x | リード | §6.4 のお知らせの写真の数を §5.5・0k-29 の 40 枚にそろえた。§7.6 の字の誤り（。。）を直した |
| 第 3 版の直し（2） | 2026-12-09 19:4x | リード | D1 の C（r151-w-c 1521456）と W（9e00cba）の直しを記録した: お知らせの写真の 40 枚は 10 言語 × 4 で pseudo を入れない（入れると 44 枚で V の宣言が替わる。幅は de・fr・pt-BR で見る。§5.5・0k-29）。段「Terms notice shots (1.5.1)」は 60 分（N185）、l10n-shots のジョブの上限は 155 → 215 分（N94 の数え方、N186）。§6.5・§8.4 の 5（release151 web は SMALL_FIX_NOW の全部を入れる）と O-S2 の行（9e00cba）。§7.6 の字の直しは契約の中のリードの決めの字で、本人に見ていただいた字（下書き・SMALL_FIX_NOW・SUPPORT）は替わらないので、§8.5 の言葉のやり直しは要らない |
| 第 3 版の直し（3） | 2026-12-09 21:0x | リード | D2 の見直し（Workflow wf_99a42c15-ef3）を受けた: §7.2 の 4 つ目の点に「（日本時間）」「(Japan time)」（施行は日本時間 0:00 で、西の国では現地の 2 月 14 日。アプリの紙の行・SUPPORT と同じ）、en の 2 つ目の点の “Sync Now” と 4 つ目の点の “Changes to the Terms” を曲がった引用符に（GLOSSARY §1）、§7.3 の 14 行目を「elapsed, sync and event-fetch times, calendar kinds and counts」に（記録はカレンダーの種類も書く。L-9 3,999）。SUPPORT.en の O5 はアプリの字のとおり「The app asks」。R の nit の N2（en の when to fetch）・N6・N7 は替えない、N9（iOS 17 の道）は今の字のまま |
| 第 3 版の直し（4） | 2026-12-10 00:3x | リード | D1 の通しの run 48298135905 のお知らせの写真で、iPhone（402 pt）の紙の上の行が de・fr・es・it・pt-BR で 3 行目の末に「…」で切れていた。CI の写真に合わせたモデルでは ja も 375〜393 pt で切れる【推定】。L49（`docs/R1_5_1.md`）で、標準の文字の大きさでは行の字を切らない形にした（アクセシビリティの大きさだけ 3 行で止める）: §3.11 の紙の上の行（「標準の文字の大きさ」を xSmall〜xxxLarge と定めた）、§5.5 と 0k-29 の写真で見る事、§7.1 の最後の点、§10 の紙が下がる行、§12.1 の 21。字（`Localizable.xcstrings`）は替えないので、新しい訳の見直しも本人の言葉も要らない（§8.5） |
| 第 3 版の直し（5） | 2026-12-10 03:3x | リード | §8.5 に「web を出したが release が止まった／夜遅くで web を押せない」の行を足した（T0b の見直しの直し F2・F6 の願い 1。道具の `REMEDY_85`・`--notice-day`・`web_late_problem`） |
| 第 3 版の直し（6） | 2026-12-10 04:4x | リード | D1c（変異の手元の測り）を受けて §5.7 を直した: MQ3 の行（`testAppDelegateStartsBothOnlyWhenLive` は落ちる、E4 は表に入れない、CI のホストの効きの読み方）と MQ15 の行（等価の変異、手順 (4) の決め） |
| 第 3 版の直し（7） | 2026-12-10 06:4x | リード | D1 の直しの run 48343112833 の UI のジョブが 3 回とも別のテストで落ちた（XCUI の問いの止まり）のを受けて、0k-41 を足した: iPhone の UI のジョブと iPad 13 のパレットの段は落ちたテストを 1 回だけその場でやり直し、通った名前を出す（§8.1 の新しい点、§5.6 の UI の行は名前で数える、`tools/ci/retried-tests.sh`、BUILD_YML_NOTES N187〜N189）。V の前なので V はやり直さない |
| 第 3 版の直し（8） | 2026-12-10 07:0x | リード | 0k-41 の見直し（Workflow wf_b5dec9ad-467、CI の目と決まりの目）を受けた: 0i-27 と食い違わないよう、やり直しで通っても数えない 3 つ（0i-27 の値の違い・やり直しで飛ばした物・続けて 2 回）を書いた。§8.1 の頭と 0k-37 の「そのまま」を直した。「実行機の止まり」を XCUI の問いの止まりと呼び分けた。§5.6 のパレットの 6 も名前で数える。xcodebuild のやり直しの働き（終わりの値、行の形、Executed の数え方、飛ばしでも 0）を Xcode 27.2 で手元で確かめた。`retried-tests.sh` は落ちた回の `error:` の行・やり直しで飛ばした物・started と結果の行の組の合わなさも出す |
| 第 3 版の直し（9） | 2026-12-10 07:1x | リード | もう一度の見直し（Workflow wf_68392b7f-6bf、must 0）を受けた: 試しは macOS のパッケージと書いた・「Failing tests:」の一覧で読まない・除く 3 は 5 つの文でも同じ・second presses の 2 回は 1.5 の「2 つの run」に当たる・やり直した HeaderRoomUITests の 8 行はやり直しの回だけで読む・段の字の長さの限り。`retried-tests.sh` は 0i-27 の値の違いを「not a pass」と出し、行を残さず止まったテスト（クラッシュ）を落ちと数え、テストの行の無いログに警告し、ASCII のロケールでも止まらない |
| 第 3 版の直し（10） | 2026-12-10 15:2x | リード | 0k-42 を足した（§5.1 の表の 1 行・§8.1 の頭と点・§11・§12.1 の 22）: run 48450056105 の attempt 1 で `EventDragUITests:892` が D1 の直しの run の 3 回目と同じ形でもう一度落ちた（`docs/R1_5_1.md` の L50）。このテスト 1 本だけ押す時間を `Rig.hold`＋0.6 秒にし、`TESTS_1_5` の 1 行を作り直す（OK 200 のまま）。直しの後の厳しい読み・見張り・P2 の決まり（作らない）・パレットのクラッシュの見張り・`retried-tests.sh` のクラッシュの行。V の前なので V はやり直さない |
| 第 3 版の直し（11） | 2026-12-10 16:0x | リード | 0k-42 の見直し（Workflow、must 1・should 4・nit 8）を受けた: §8.1 の厳しい読みが効くのは通しの run（試しの probe の部は除く）と書いた。見張りの線は「その機の操作の長さ − 300 ms」（iPhone 2,316 ms）にした。§12.1 の 22 の行を本人の確かめ表の行 5・7・8・10・12〜14 と行 17 にそろえた。§5.1 に、見出しの「例外を作らない」と 0k-42 の関係を書いた。試しの見込みの直し（late500old・late1200・Df→EP の幅）は `docs/R1_5_1.md` の L50 の節。V の前なので V はやり直さない |
| 第 4 版 | 2026-12-10 19:3x | リード（Workflow の作業の枝 `r151-w-hold16`） | 本人 12/10 18:0x「この件は保留にして下さい」（L51）と 18:3x「Googleカレンダーと直接繋ぐ以外の、計画を進めて下さい。」（L52）を受けた（計画は scratchpad の nonotice/PLAN.md、案 A）: 規約の改定のお知らせ（範囲 7）を 1.5.1 から外した。§0（§0.1 の 5・6、§0.2、§0.3 を今日の日程に、§0.4 を新しいお願いの無い形に（日付つきの 4 つのページは、本人 12/10 19:2x の「4 つのページを外して良い」の後、19:27 に外した。Web main 625038a。0k-45。§0.4 の 1 に、小さな直しは 12/9 の言葉で入れることを足した）、§0.5、§0.6）、§1.2 に L51・L52、§1.3 の行 7、§1.4・§1.5、§2・§2.1・§3.11（外した）・§4.1、§5.4〜§5.7（53 本・8 クラス・UI 117・L-2 551・L-6 4,788・MX1〜MX5 は無効）、§6.1〜§6.5、§7.1（1 キー）・§7.2（4 点）・§7.3（2 点・27 行目・L-9 3,494）・§7.4・§7.5、§7.6 を「今のプライバシーポリシーの小さな直し（公開日に）」に（今のページの頭の行・施行日・T・P の表を外した）、§8.1・§8.2〜§8.6（D4 の関門 5・8 は外した、番号は替えない）、§9（19 行のまま、行 2・3 は「—」）、§10、§11（0k-1・0k-3・0k-8・0k-14・0k-19・0k-20〜0k-26・0k-29・0k-31・0k-33・0k-36・0k-38・0k-39 を替え、0k-43〜0k-49 を足した）、§12.1。Google と直につなぐ版は「番号なし・保留」と書き、1.6 は繰り返しの予定（L52）。§13.1 の記録と本人の言葉の引用は書いた時の字のまま |
| 第 4 版の直し（1） | 2026-12-10 22:3x | リード（L53。Workflow の作業の枝 `r151-w-hold16b`） | V1 run 48500259686 の読み（`docs/R1_5_1.md` の「V1（48500259686）の読み」の節、L53）を受けた。0k-50（iPad の遅れたタップの後、押し直しの前に PencilKit の編集メニューを閉じる。凍結の `EventDragUITests` を §5.1 の道で直し、`TESTS_1_5` の 1 行を作り直す）と 0k-51（Build and test のジョブ 160 → 200 分、同期の段 20 → 30 分と `id`、同期の段が通らなかった時だけの観る段、Blank の段 95 → 120 分とジョブ 175 → 200 分）を足した: §5.1 の表の 1 行と「0k-42 との関係」の点、§5.6 の大きさの行（310,065 B）、§8.1 の点、§11、§12.1 の 23。0k-46 の「読みの記録は V2 の宣言の commit に書く」を「h1 に書く（L53）」に替え、V2 の宣言の commit には試しの結果・変異の代わりの確かめ・V2 の宣言を書く。値の確かめ・数・閾値は替えない。V の前なので V をやり直さない。頭の版の行は第 4 版のまま |
| 第 4 版の直し（2） | 2026-12-10 23:09 | リード（L53 の見直し。Workflow の作業の枝 `r151-w-hold16b`） | 0k-50・0k-51 と試しの見直し（Workflow、テスト・CI・docs の 3 つの役、must 0・should 9・nit 24）を受けた: 観る段を `LC_ALL=C` にして落ちうるコマンドを守った（build.yml 310,147 B。§5.6・0k-51）。V2 の取り込みは手元の `r151-w-hold16b` と書いた（0k-46）。§8.1 の点に試しの読みを足した。0k-50 に、月の遅れた「開く」と iPhone の点は 0k-50 では替わらないことを足した。§12.1 の 23 の偽のログ。記録（`docs/R1_5_1.md` の V1 の読みの節）の字の直し・試しの直し・「4a で決めて宣言に書く事」は記録の側。値の確かめ・数・閾値は替えない。V の前なので V をやり直さない。頭の版の行は第 4 版のまま |
| 第 4 版の直し（3） | 2026-12-11 01:4x | リード（L54。Workflow の作業の枝 `r151-w-hold16b`） | 試し `r151-alt-menu1` の 1 回目（run 48566405559）の読み（`docs/R1_5_1.md` の「試し `r151-alt-menu1` の 1 回目（48566405559）の読み（L54）」の節）を受けた。0k-50 の閉じ方を 2 つ目の形にした: 下の帯の「指でも書く」と「動かす」の間を 1 回タップする（iPad だけ。すき間 40 pt 以上・紙の下端より 12 pt 以上下・同じ行・PencilKit のメニューの行の枠から 12 pt 外の時だけ。外れればタップせずに落とす）。iPhone ではタップせずに落とす。閉じた後に「指でも書く」の値を読み直す。`TESTS_1_5` の 15 行目は `1ce3a2ac7f660cc8db5687b4d927d1022e3a8c7433b8d3ed10c1b1ab45bd78ac`。替えた所: 0k-50 の行、0k-46 の行（試しの結果・取り込む頭）、§5.1 の「0k-42 との関係」の点、§8.1 の :365 の点（形の分け (i)〜(iii)。結びは同じ。同じ回の前の 5 つの字の落ちは :365 の読みを替えない）と試しの点（2 回目 `r151-alt-menu2`）、§12.1 の 23。D' は入れない。値の確かめ・数・閾値・:365 の字は替えない。V の前なので V をやり直さない。頭の版の行は第 4 版のまま |
| 第 4 版の直し（4） | 2026-12-11 16:0x | リード（L57。Workflow の作業の枝 `r151-w-ink`） | V3 run 48689199149 の読み（L56: 数える回し直しの上限で V3 は V でない。本当の落ちは 0）と V4 の設計の決め（L57）を受けた。0k-52 を足した: §8.1 の点（手書きの写真の段の中の撮り直し・使う条件・上限・遅れの写真・撮り直しの読み・止め A〜F・C2 と C1（試しの条件つき）・V3 の 3 本の厳しい見張り・試しと置き替えをしない形）、§11。替えるのは CI・tools と凍結でない `PaletteShotsUITests.swift` だけで、アプリのコード・凍結のテストと凍結の表・§5.6 の数・値の確かめ・閾値・数える回し直しの数は替えない（span-shots の写真の段 110 → 120 分とジョブ 155 → 165 分は止まりの守り）。V3 は V でないので、新しい V4 の宣言から。見直し（2 つ）の後に §8.1 の字を直した（撮り直さない物に「1 回だけでない」と span-my の `same=no`、止め B の数え方（使わなかった撮り直しの写真の欠けも）と CI の数える範囲（1 つの段だけ。run の全部は読む人が足す）、止め D が行を書く前に止まった撮り直しからも出ること、置き替えの失敗の FAILED=1、`-again` の後の遅れの写真、段の始まりの時刻）。頭の版の行は第 4 版のまま |
| 第 4 版の直し（5） | 2026-12-12 00:5x | リード（L60。Workflow の作業の枝 `r151-w-ink`） | 試し `r151-alt-ink1` の 1 回目（run 48765792811）の読み（L58・L59: span-shots の iPhone の :191 が続けて 2 回で、V4 は push しない）と調べ（L60: 起動から 10〜13.5 分のアクセシビリティの止まり。V4 のせいではない）を受けた。0k-53 を足した: §8.1 の点（iPhone の帯の前の静かさの守り・行・遅い読みの線のわけ・費用・ipad11 は守らない・読み・試し 2）、§11。替えるのは CI と凍結でない `PaletteShotsUITests.swift` だけで、アプリのコード・凍結のテスト（`SpanShotsUITests` も）と凍結の表・§5.6 の数・値の確かめ・閾値・数える回し直しの数・:191 の読みは替えない。試し 1 の T12 の iPhone の分を試し 2 の TQ で置き替えるのはリードの決め（L60 の (5)）で、試し 2 の見込みは push の前に書く。V4 の宣言（efed482）は使わず、新しい木で書き直す。見直し（2 つ）の後に直した: 遅い読みの線を 2.5 → 5 秒（床の後の読みの 15 % が 2.5 秒以上で、守りの多くが上限まで待つため。`PaletteShotsUITests` の定数）、読みの秒・上限・窓を単調な時計に、費用の字（床の後の最初の読みで終わる。中央 0.5〜4.3 分）、守りの読みの XCUI の誤り（testPalettePhotos の落ち。WEDGED なら `-again`）と返らない読み（600 秒の watchdog）、`off` の条件と紙が出ない時（行が無い）、段がログから出す字。頭の版の行は第 4 版のまま |
| 第 4 版の直し（6） | 2026-12-12 05:5x | リード（L63。Workflow の作業の枝 `r151-w-ink`） | 試し 2（run 48841004900）の読み（L62: 守りは足りない。TQ4・TQ6 ×）と Stage 0（この Mac の使い捨ての iPhone 17。L62 の (3)〜L63）を受けた。0k-53 を「使わない（試し 2 で ×、L62）」とし（§8.1 の点と §11 の行。字は残す）、0k-54 を足した: §8.1 の点（止め方・行・この段だけのわけ・残り・読み・試し 3）、§11。`PaletteShotsUITests.swift` は 069fc39 のバイトに戻し、build.yml から守りの行を外して、起動の直後の `tools/ci/sim-quiet.sh` を足した。替えるのは CI と tools だけで、アプリのコード・凍結のテスト（`SpanShotsUITests` も）と凍結の表・§5.6 の数・値の確かめ・閾値・数える回し直しの数・:191 の読みは替えない。試し 1 の T12 の iPhone の分を試し 3 の Q1〜Q7 で置き替えるのはリードの決め（L63）。頭の版の行は第 4 版のまま |
| 第 4 版の直し（7） | 2026-12-12 11:4x | リード（L66。Workflow の作業の枝 `r151-w-ink`） | 試し 3（run 48899791947）の読み（L65: 止めた。Q2 × と Q4 × の写りの替わり）と、その後の調べ（L66: 写りの替わりは simctl の写真のダイナミックアイランドで、止め方の無い run にも出ていた。Q2 は chronod でなくウィジェットの拡張）を受けた。0k-55（`sim-quiet.sh` の静まりを待つ。N202）と 0k-56（iPhone の simctl の写真のアイランドを 3 秒後に 1 回撮り直す。1 枚目は比べずに残し、行で数える。`tools/ci/island.sh`・`tools/ci/island_check.swift`・`span-photos.sh`・`ink_retake.sh`・build.yml の 4 つの段と 1 つの上げる段・ja-baseline.yml の同じ字と上げる段。N203）を足した: §8.1 の 2 つの点と §11 の 2 行。比べ方・関門・閾値は替えない。build.yml は 314,063 B（330,000 以下。push の前に測り直す）。CI では試し 4（L66 (3)）で初めて見る。値の確かめ・数・閾値は替えない。12/12 13:1x（同じ直しの続き、見直しの後）: 6.9 インチの iPhone のアイランドは短い（284×110、黒 28,420。使い捨ての iPhone 18 Pro Max で測り、1.5 の span-shots-my の写真にもあった）と分かり、`island_check.swift` に台の大きさごとの箱を入れた（6.9 インチは黒 27,000 以上。iPhone 17 は替えない）。頭の版の行は第 4 版のまま |
| 第 4 版の直し（8） | 2026-12-14 13:45 | リード（L73。Workflow の作業の枝 `r151-w-ink`） | V4（run 49171932272、23b4902）の読み（L72: ○ にならなかった。数える落ちは、手書きの欠けた写真 2 枚と、l10n の XCUI の 1 回）と、V5 の設計とその見直し（L73）を受けた。0k-57（`sim-quiet.sh` の書き直しと、XCUI の全部の起動で呼ぶこと、3 つのジョブの上限。N204・N206）と 0k-58（背の高い年と祝日のシートの写真、手書きの表。N205）を足した: §8.1 の 2 つの点と §11 の 2 行。アプリのコード・凍結のテスト・凍結の表・写真の数は替えない。build.yml は 315,161 B（330,000 以下）。緩めた所は 0k-58 に全部書いた。CI では試し 6（`r151-alt-ink1`）で初めて見る。12/14 17:0x（同じ直しの続き、見直しと手元の測りの後）: 手元の測りで、背の高い年の欠けは「遅い」のでなく「来ない」と分かり、わけはアプリの側だった（0k-58 の「来ない手書き」）。0k-58 のわけ・読み・残りを直し、読みに T2・`?`・撮り直しの数えを、緩めた所に (5) を足した。0k-54 と 0k-55 の頭に、0k-57 が替えた所を書いた。`BlankPaperShotsUITests.swift` は注の字だけ。段・上限・待ち・道具は替えない。試し 6 と V5 の push は、アプリの直しのリードの決めの後 |
| 第 4 版の直し（9） | 2026-12-16 16:06 | 作る役（L74。Workflow wf_de676def-8c4 の作業の枝 `r151-w-ink`。取り込みの前にリードが読む） | L74（アプリの欠け: 手書きが描かれないまま残る）の直しを入れた。0k-59 を足した（§11）。§4.4 に 1 行目の作り直しを足した。§5.6 の単体の数に 0k-59 の 11 本を書いた。§8.1 の 0k-52 の「遅れて来るか来ないかは分からない」の読みと、0k-58 の「直すかどうかはリードの決め」に、L74・0k-59 の注を足した |
| 第 4 版の直し（10） | 2026-12-16 20:26 | 直す役（L74 の直しの見直し・測りの後。Workflow wf_de676def-8c4 の作業の枝 `r151-w-ink`。取り込みの前にリードが読む） | 見直し（must 3・should 7・nit 7）と、測る役の 9b7ee67 の測り（直しは完全でない・測れていない所）を受けた。コード: 2 つの代入の間の canvas の読みを外し、テストの記録を塊の後・Debug だけにした（S1・S2）。予定の押さえ（`holdForEvent`）でも入れ直しを持ち越す（S3）。テスト: 空の絵が先なことを probe の `c` の数で見る（S1）、押さえの間の外からの替わりのテストを足して 12 本。速い道の組に `InkFirstDrawingTests` を足した（S5。build.yml 315,182 B）。文: 0k-59（A の形の数・C を選んだわけ・測りと重さ）、§0.1 の 7、§1.3 の 10、§2（ファイルの表と変えないもの）、§4.1、§4.4（新旧の sha256 を省かずに。リードの受け入れ待ち）、§5.4・§5.6、§6.1、§8.1 の 0k-58 の注、§9 の行 20、§10 の 3 行、§12.1 の 24。BUILD_YML_NOTES の N179・N191（見込みに）・N205（A の形）。`docs/R1_5_1.md` の L74 の「その後」に A の形と測りと 1 行目の作り直しの記録を足した |
| 第 4 版の直し（11） | 2026-12-16 22:0x | 作る役（L75。作業の枝 `r151-w-ink` で `r151`（23b4902）を取り込んだ候補。push の前に別の読み手が見る） | リードの決め L75（直しを 1.5.1 に入れる。`DATA_1_1` の 1 行目の作り直しの受け入れ（M1）。直しは完全でない。V5 の残りのケースの決まり（S7）。背の高い年は 30 秒のまま。`inkp_setup palette 140` を取る。en の祝日の T2 と L31 は 0k-58 の既定。知っている小さな点）を受けて、注を足した: §0.1 の 7、§1.3 の 10、§4.4、§8.1 の 0k-52 の止めの形（E と L75 の (4)）、§8.1 の 0k-58（L74 の後の注・T2・背の高い年・遅れの手書き・段の中の撮り直し・緩めた所の (2) と (5)・残り）、§10 の 0k-59 の 2 行、§11 の 0k-58 と 0k-59（0k-59 の本数と変異の数を、§1.3 の 10 と同じ 12 本・13 のうち 10 と書いた）、§12.1 の 24。BUILD_YML_NOTES の N192・N205・N206。`docs/R1_5_1.md` に L75 の節と、L74 の節の受け入れの記録。前の字は消していない。コード・テストの中身・凍結の表・§5.6 の数・値の確かめ・閾値・写真の数は替えない。頭の版の行は第 4 版のまま |
| 第 5 版 | 2026-12-17 16 時台 | リード（V5 の後、D3 の承認の commit の前の docs だけの commit。`docs/R1_5_1.md` の「V5（49923131224）の読み」の節と同じ commit） | V5（通しの run 49923131224 と Duo 49955802596、28130cf。タグ `r151-v-28130cf`）の後に、V5 の宣言の L82 の (14) と L91 の (4)、記録 N の L96 と L103（リードの D3 の決め）を入れた: §9 に行 21 を足した（iPhone と iPad で、年のページから日を開き、つなげた日の窓で、となりの日のメモの手書きがすぐ出るかを見る。試し 6 の R-1（`docs/R1_5_1.md` の L90）の場所。準備（8 日・9 日のメモの線）・始まりの形（行 20 の後）・「指でも書く」・1 秒・× のときに送る物を、確認ページに出る行の中に書いた）。§9 の頭の「長くて」のやり直しから行 21 を除き、表の下に「行 21 で × のとき」を足した。行 1〜20 の番号と、行 1〜19 の字は替えない。行 20 は、確認ページで本人が読む欄の頭の「0k-59（L74 の後に足した行）。」を「手書きの直しの確かめ。」に替えただけで、すること・合格・長くての中身は替えない（L103 の S8）。行 21 の頭も「行 20 の続き。」とし、0k-59・L91 の (4) の出どころは §0.1 の 7・§10・§12.1 の 24・0k-33 とこの行に書く。確かめ表の行の数の字を 21 行に直した（§0.3・§0.4 の 3・§6.5 の確認ページと承認の commit の守りの (2)・§8.4 の道具の写し・0k-33・0k-48）。§0.1 の 7、§8.5 のやり直す行の表（行 20・21 の行を足した）、§10 の 0k-59 の残りの行、§12.1 の 24 に行 21 を書いた。§6.5 の守りの (2) に、道具（`asc151/base151.py` の `contract_vs_v_problems`）がすでにしている V の木との比べ（版が古くない・版が同じなら §9 が同じ・版の日が今日より後でない）を書いた。§9 を替えたので、版を第 5 版に上げた（守りの (2) は、版が同じなら §9 が V の木と 1 字も違わない事を求める）。§8 の D3 の行と §8.4 の 4 に、行 20・21 が × のときの決まり（D4 に進まず、本人に出すか待つかを尋ね、出すと決める本人の言葉があるときだけ「× を受け入れた」と数える。L75 の (3)・L104）を足した。§6.5 に、ページの 7（確かめで見つけた事）と、8 の §9 の表の下の注を足した。道具の `TABLE_ROWS`（`asc151/base151.py`）と `ROWS`（`confirm151/build_page151.py`）は repo の外にあり、この commit では替えない（V5 までは 19。承認の commit の前に 21 にする）。§13 の前の行と §13.1 の「19 行」は、書いた時の字のまま。コード・テスト・CI・凍結の表・§5.6 の数・値の確かめは替えない（守りの (3): V との差は docs だけ） |
| 第 6 版 | 2026-12-17 21 時台 | リード（D3 の確認ページの下書きの 2 つの目（本人の目・事実の目、Workflow wf_a69823aa-4f4）の後、承認の commit の前の docs だけの直し。記録 N の L105） | 本人は確認ページだけを見て一人で確かめるので、§9 の読み違えやすい所を直した。§9 の外は、頭の版の行とこの行のほか替えない。(1) 行 20: 回数を「2 つのページ（手書きのいちばん多い週か月と、手書きのいちばん多い年の年のページ）で 5 回ずつ」にした（合格は 10 回とも）。わけ: 起動では前に見ていたページが開く（`CalendarRootScreen.swift` :540-543 の `lastPageKind`・`lastFocusDate`）ので、1 回の起動で見るページは 1 つで、前の合格の「5 回とも、そのページの」はページごとの読み。直す前の欠けは 1 回の起動で 1/3〜1/2（L74、L75 の (4)）なので、ページごとに 5 回あれば、直っていない形を見つけやすい。年のページは手書きのいちばん多い年（上の「‹」「›」で替える）。(2) 行 20・21: 欠けに気づいたら、つまむ前に写真を撮り、その後でつまんで出るかを見る（行 21 は、見た後にいちばん小さくに戻す。つまんで大きくしたままだと、次に年のページから開く日も大きいまま）。表の下の「行 20 で × のとき」に、どのページか・何回目か・どちらの端末かを足した。(3) 行 2・3 と表の下の注の「L51 で外した」「§3.5 の 14」「（§8.5）」を、本人に分かる字（「この版では試しません」など）にした。行の番号は替えない。(4) 行 21: 2027 年へは、年のページの上の「‹」「›」（`PageHeaderView.swift` の `todayCapsule`、`CalendarRootScreen.swift` の `move(by:)`、TegakiKit の `PageNavigation.move` で 1 年ずつ。題は「2027年」）。「となりの日が少し見える」は iPad だけに書いていたので、2 台とも本当の形（いちばん小さくすると、9 日の左に 8 日のメモの欄、右に 10 日の時刻の数字。V5 の span-shots の `iphone-portrait-day-overview`・`ipad13-portrait-day-overview` と、`PaperSpec` の日の紙: 時刻 0〜72、予定 72〜660、メモ 660〜1000）を書き、「左の端に見える 8 日」を「左に見える 8 日」にした（iPad では 8 日の欄の左に 8 日の予定の欄も見え、端ではない）。(5) 表の下の行 11 の注を「「△」でもよい（× にしない）」に。(6) §9 の頭の段落を 2 つに分けた: 1 つ目（対象の版・「改めて渡します」・準備の字を確認ページのいちばん上にも書くこと）は「（この段落は確認ページに出しません。）」で終わり、2 つ目を確認ページの 8 の表の上に出す（道具の替え。§6.5 の字は替えない）。2 つ目のやり直しの決まりに、もう一度試す時は予定を作る・動かす・消す所をくり返さないこと（行 15 は別の日のマスに書く）と、除く行に行 11（過ぎたら「△」。行 11 の「長くて」の欄のとおり）を足した。行 4 の「長くて」を「2 回とも出なければ ×」にした（前の「出なければ ×」は、頭の段落と表の下の「行 4〜8・15 で「長くて」を 2 回とも過ぎたら ×」と食い違っていた）。(7) 準備の最後の点「（この準備の字は、確認ページの最初の画面にも同じ字で書きます。）」は、確認ページの上ではそのページ自身を指して読みにくいので、点から外し、1 つ目の段落へ移した（準備の点を読んだり比べたりする道具は無い。`build_page151.py` は「- 」で始まる行を出すだけ）。準備の点は 5 つ。(8) 行 14: iPhone の「指でも書く」がオンの前提を書いた（オフでは、長押しで仮の枠が出て、離すと作成の画面が開き、点も「ここに予定を作る」も出ない。`EventDragController.swift` の `beginEmpty`・`pressEnded`）。あわせて、↶ の前に 2 回目の長押し（ボタンを押さずに 5 秒）を戻した（1.5 の行 26 の形）。前の字では、「ここに予定を作る」を押した時に点が消え（`finishCreateHere` の `.removeStrokes`、`InkLedger.removeStrokes` が ↶ 1 つ分を積む）、その後の ↶ は消した点を戻すので、「↶ で点が消える」がアプリと合わなかった（第 1 版から）。(9) 準備の「行 4 の後は、行 17 まで…終わらせないでください」に「（行 4 をもう一度試す時を除きます）」を足した（(6) のやり直しの決まりの「終わらせる」とそろえる。v3 の見直しの N1）。道具（`confirm151/build_page151.py`）は repo の外にあり、この commit では替えない。§13 の前の行は、書いた時の字のまま。コード・テスト・CI・凍結の表は替えない（守りの (3): V との差は docs だけ） |

### 13.1 第 2 版の見直しの指摘と判定

判定: **入れた**（直した）・**一部**（入れた所と入れない所とそのわけ）・**入れない**（わけ）。must を退けた物は無い。番号は見直しの番号（決まり R・コード C・本人と規約 O。should はコードだけ番号が無いので CS1〜CS18 と振った）。

**決まりの目（R）**

| 番号 | 指摘の要点 | 判定 | 直した所 |
| --- | --- | --- | --- |
| R-M1 | 日付つきのページ 4 つを「規約の改定はこの内容でよい」だけで出す。1.5.1 を先に出すことも新しいページも本人の字が無い（L46・M7B-3） | 入れた | §0.4 の問い 2・問い 3、§1.2、§6.5、§7.6、§8.4 の順 1・2、§8.6、D4 の関門 7・8、0k-1・0k-25・0k-38。答えの前は Web に何も出さない |
| R-M2 | E の日の入れ替え（`web151_effective`）に守りが無い | 入れた | §8.4 の守り（公開日の記録・公開日 ≤ 2027-01-15・READY_FOR_SALE、欠ければ止めて聞く、dry-run を記録）と順 6、§0.4 の 4、§8.1 の E の行 |
| R-M3 | 一般の部屋の `trimmed n=K` が凍結の T2 を落とす | 入れた | §3.7（残した `launch` の行がある時だけその直後）、§2 の T2（:41-49）、0k-12。【事実: T2 は `launch` の行なしで 130 行 → 100 行・最初が " line 30" を見る】 |
| R-M4 | `TESTS_1_5` 17 行の元のコマンドは 28 ファイル、新しいのは 16 | 入れた | §5.1 に 17 行を名前で（単体 12・UI 4・KitChecks の `EventDragChecks.swift`）、0k-28。【事実: 28 のうち 12 は `TESTS_1_4_5`】 |
| R-M5 | 新しい 9 クラスが速い道の正規表現に 1 つも当たらない | 入れた | §6.1 の配線の表に 9 クラスを名前で、§5.4・§5.6（N_q 59・k 9）、G1 の見る所、§12.1 の 6。【事実: 当たらないのを確かめた】 |
| R-M6 | T0 が「道具の写し」と「店で配信中の日」の 2 つの意味。T0' が段の表に無い | 入れた | 配信中の日を **公開日** と呼び替え（§0・§7.4・§7.6・§8.4・§10・0k-21・0k-38）、§8.1 に T0' の行と呼び分けの注 |
| R-S1 | 役ごとに `r151` へ取り込むと通しの run が取り消し合う。V の前に通しの run が無い | 入れた | §6.2 の D1 の取り込みの順（`r151-w-all` → 1 回だけ push）、§8.1 の D1・D1c、§8.6 |
| R-S2 | V に Duo を入れる・宣言を先に commit・V の後の替えでやり直し・写真は同じコードの物だけ | 入れた | §8.1 の V の行、§6.5、§8.5 の新しい行 |
| R-S3 | T0 の偽の Connect に 1.5 の ID の守り。古い道具の名前の並びが今の scratchpad と違う | 入れた | §8.1 の T0 の行（`asc15`・`confirm15`・`web15`・`d4watch15` を比べる）、§8.4 |
| R-S4 | 承認の commit の守りが弱い | 入れた | §6.5（`r151-v-` の子孫・§9 の 19 行と契約の版・docs だけの差・2bbcdfb と V より前を拒む）、§8.4 |
| R-S5 | §8.4 の 4 の言葉を段ごとに | 入れた | §8.4 の順 4a〜4d |
| R-S6 | 1/8 までに出しても 1/15 までに通らない道 | 入れた | §8.5 の新しい行（取り下げ → 3/1 → V → 新しいビルド → 言葉をもう一度）、§0.3、0k-21 |
| R-S7 | 番号 151-n を 0k-n に | 入れた | 全体。§11 の頭に注（段取りの地図の 0k- とは別）。第 1 版の記録の行だけは書いた時のまま |
| R-S8 | §4.4 の前例の誤り、7 行目の作り直しは「リードの決定」 | 入れた | §4.4 |
| R-S9 | G1 に c3・c4 も入れる | 入れた | §6.1 の G1、D0 の関門 1 |
| R-S10 | 変異の「落ちうる」を run の前に決める | 入れた | §5.7 の手順 (1)〜(4)、0k-34 |
| R-S11 | `CalendarRootScreen.swift` の字を読むテスト 9 つが §2 に無い | 入れた | §2 の画面の字の守り（9 つを名前で）、D1 の関門（数が D0 と同じ） |
| R-S12 | D4 の関門 4 の行 18 の「△」が §9 と食い違う | 入れた | D4 の関門 4（行 18 は「—」だけ）、§9 |
| R-S13 | :931 の echo は変異の節を指す | 入れた | §6.1 の配線の表（`docs/R1_5_CONTRACT.md §5.8` の後に `, docs/R1_5_1_CONTRACT.md §5.7`）【事実: 今の :931 の字を読んだ】 |
| R-S14 | Web の枝 `r151-legal` の順 | 入れた | §8.4 の「Web の枝 `r151-legal` の順」 |
| R-S15 | `whatsnew151` は Emoji=Yes の字を全部拒む | 入れた | §7.2、D2 の関門 |
| R-S16 | c2 より前の `r151-*` の push は `[skip ci]` | 入れた | §6.1 の commit の順の下 |
| R-S17 | D0 の関門に duo.yml の起き方、速い道は G1 を指す | 入れた | D0 の関門 9・10 |

**コードの目（C）**

| 番号 | 指摘の要点 | 判定 | 直した所 |
| --- | --- | --- | --- |
| C-M1 | 門で落とした poll の tick が 1 秒ごとに起きる。時計が戻った時の上限が無い | 入れた | §3.3（落とした tick は 60 秒眠る、次の時刻 `min(今+60, max(今+1, 最後の頼み+60))`、Mac は時計を作らない）、§5.4 と §5.7 の MQ16・MQ17、0k-8 |
| C-M2 | 凍結の T2（R-M3 と同じ） | 入れた | R-M3 と同じ |
| C-M3 | 実時計の日付の門で、E の後の CI でお知らせの UI テストと写真が全部落ちる | 入れた | §3.11（`--screenshot-notice` は写真モード・ホスト・日付の門だけを外す。`TermsNotice.isDue(…forced:)`）、§2.1、§5.5 |
| C-M4 | `EKSource` などに公開の init が無く、テストの継ぎ目が無い | 入れた | §2.1（純粋な関数＋薄い包み。`kind(type:title:)`・`sample(…)`・`googleExternal(ids:)`・`health(…)`）、§5.4 |
| C-M5 | 変異の表に落ちないテストが書いてある | 入れた | §5.7（MQ3・MQ12・MO1・MO2・MO4・MX5 を直し、手順 (1)〜(4) を足した）、§5.4、44 本＋MQ0、0k-34 |
| C-M6 | 項目 11 の `first page` が抜けている | 入れた | §3.5 の 11（`first page` は InkTrace の `PA` と次の `A:` で読む。`InkCanvasView.swift:813` は凍結で足す所が無い）、0k-13 |
| CS1 | iOS が中身の替わらない頼みにも知らせを出すなら読み直しが増える | 入れた | §3.12 の「前提と落とし所」（数える・落とし所 ① ② を先に決める）、§10、§12.1 の 16 |
| CS2 | 輪が無いことをテストで固める | 入れた | §5.4 `testStoreChangesNeverAsk`、§5.7 の MQ18 |
| CS3 | follow5・15 は `didBecomeActive` から | 入れた | §3.3、§5.4 |
| CS4 | 省データモードで poll を止めるか | 一部 | 【未確認】として §3.3・§12.1 の 17 に書き、D3 の記録で見て 1.6 の前に決める。そろえない（わけ: 予定の頼みは iOS に頼むだけで、アプリが通信量を出さない。止めると省データの人に予定が遅れる） |
| CS5 | `cals`・`src`・`ext google` を書く時 | 入れた | §3.5 の 5・13（attach・戻りの後の最初の札つきの読み直しで） |
| CS6 | O6 の効き目と行 10 | 入れた | §3.10、§0.1 の 3、新機能の文、審査メモ（O-S9 と同じ） |
| CS7 | ECx を onCancel と onDismiss の両方に | 入れた | §3.6 |
| CS8 | `events …` の部屋は `append` の中で頭の字で決める、2 行出ること | 入れた | §2.1、§3.4、§3.5 |
| CS9 | `return acct` は 2 つの時間を足し、60 秒の上限 | 入れた | §3.5 の 11 |
| CS10 | EventWriteWatch の calendarId の取り所 | 入れた | §2.1 |
| CS11 | 画面の作り直し | 入れた | §2.1、§3.3 |
| CS12 | `tapAction` を 2 回数える例外 | 入れた | §3.1（受け入れて書いた） |
| CS13 | 許可の行が出ている間はお知らせの行が出ない | 入れた | §3.11、0k-39（許可の行の下に重ねる）、§12.1 の 10（O-S4 と同じ） |
| CS14 | X3 と文の下書きを同じ時に | 入れた | §8.1 の D1 |
| CS15 | iPad のマルチタスク | 入れた | §3.3、§9 の準備、§12.1 の 18 |
| CS16 | 行 4〜8 で iOS が取りに行かない時 | 入れた | §8.5、§9（「△（iOS）」）、D4 の関門 4 |
| CS17 | `testAsksNeverReload` は本物の `askSources()` で | 入れた | §5.4 |
| CS18 | 細かい直し（:208・:46・`refreshFromSources` の書き方・`events quiet 60s`） | 入れた | §3.10、§3.5、§3.1、§2 |

**本人と規約の目（O）**

| 番号 | 指摘の要点 | 判定 | 直した所 |
| --- | --- | --- | --- |
| O-M1 | §0 が本人の言葉（L46）との食い違いを言わず、聞いていない | 入れた | §0.1 の 6、§0.4 の問い 2（L46 の字を引く）、R-M1 と同じ所 |
| O-M2 | プライバシーポリシーの変わる所の取りこぼし（:14・:18・P-2 の替え方・:77・:128） | 入れた | §7.6 の P-2（一部だけ替える）・P-3・P-8・P-11、全部の行を見る決まり |
| O-M3 | P-5 の「何をしないか」が P-7・T-4 と食い違う | 入れた | P-5（端末のカレンダーの予定に限る）、:44 の添え書き |
| O-M4 | お知らせの「対応する版から」は 1.6 が出ないと嘘になる | 入れた | §7.1（「この機能のある版のアプリでだけ使えます」/ "only in a version of the app that offers it"）、§7.4、T-2・T-4・P-2・P-10、§0.6 |
| O-S1 | お知らせの本文が SUPPORT より足りない | 入れた | §7.1 の `notice.terms.body`（今の機能の書き足し・第 11 条 第 3 項・「改定の日以後も」/ "on or after that date"） |
| O-S2 | P-5 の Google でない所を公開日に小さな直しとして | 入れた | §7.6 の「今のプライバシーポリシーの小さな直し」、§6.5、§8.4 の順 5。規約の確認ページで見せて同じ言葉に含める。第 3 版で、同じ小さな直しに「手書きを書き出す」の PDF の例外（ja :3・:42・:127・:128、en :7・:46・:131・:132）も足した（リードの決め。`docs/legal151/OPEN_POINTS.md` 1.19 の (4) の (a)）。§7.6 はリードの第 3 版、§6.5 と §8.4 の順 5 はその後の見直しで同じ所を指すようにした。字と行は `docs/legal151/SMALL_FIX_NOW.md`（§1.3〜§1.5・§2.3〜§2.5、Web は §3） |
| O-S3 | 「（日本時間）」が行と設定に無い | 一部 | 行とシートに入れた。設定 › 情報 の行の説明には入れない（わけ: 行が短く、押せば同じ日付と「日本時間」を書いたシートが開く。§3.11） |
| O-S4 | 許可の無い人に紙の上の行が出ない | 入れた | CS13 と同じ |
| O-S5 | 設定の行の字の長さを誰も見ない、シートのスクロール | 入れた | §3.11（`--screenshot-notice` で設定の行も出す、本文は ScrollView）、§5.5 の写真 40 枚、0k-29 |
| O-S6 | 3/1 へ替える時に替える物の全部（名前・鍵） | 入れた | §7.6 の「施行日を替える時」、§8.5、0k-21 |
| O-S7 | (a) 頭の行を E の後も嘘にならない形に (b) 頭の行を審査の前に載せる | 一部 | (a) 入れた（§7.6）。(b) 入れない（わけ: 公開日から E まで 31 日以上載るので足し分が小さく、施行日を替える時に書き直しが増える。§7.6 に書いた） |
| O-S8 | en-US の新機能の文の呼び名と 2 点目の言い替え | 入れた | §7.2（"the app"、"Sync Now (Settings › Sync)"）、§7.4 の en、§12.1 の 13 を決めた |
| O-S9 | O6 の言い方が強すぎる | 入れた | §0.1 の 3・§0.6、新機能の文（ja・en）、審査メモの 2。審査メモは +4 バイトで L-9 3,983 の見込み（D2 で数え直す） |
| O-S10 | 確かめ表の行 11・10・2・8 | 一部 | 行 11 の注意を戻した、行 10 は保存できた時「△」と記録、行 2 のため D3 の関門に「4 つのページが 200」、行 8 の「押せる」を外した。行 2 は分けない（わけ: 19 行の番号は §8.5 のやり直しの表・確認ページ・承認の commit の守りが使っていて、行 2 の動きは 1 続きで 1 分で済む） |
| O-S11 | §0 を平らな言葉に、1/8 の意味、1.6 の待ち | 入れた | §0.3 の表、「1/8 までに審査に出せない時」、§0.4 の 1 |
| O-S12 | SUPPORT のお知らせの「施行日の前に解約」 | 入れた | §7.4（第 11 条 第 3 項の字、解約しても支払い済みの期間は続く、「施行日以後も」） |
| O-S13 | 2 度目の 30 日になりうる物と「軽微」 | 入れた | 0k-23、§0.6、§12.1 の 10・20。「軽微」かは法律の判断で【未確認】のまま |
| 確かめて良かった | 月曜・31 日・Limited Use・L-9 3,979・en のラベル・記号・T の行の指し | 受け取った | L-9 は O-S9 の直しで 3,983 になる見込み |
