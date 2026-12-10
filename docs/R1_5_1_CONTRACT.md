# 1.5.1 の契約（予定を取りに行かせる・記録・規約の改定のお知らせ）

> **版**: 第 3 版（2026-12-09 17 時台 JST、リード。規約の確認ページの見直しに合わせた §0.4・§7.4・§7.6 の直し。§13）。第 2 版（2026-12-09 15 時台 JST、直す役。3 つの目（決まり・コード・本人と規約）の見直しの must 16 と should の直しを入れた。§13.1）。第 1 版は 2026-12-09 14:2x JST、書く役。見直しで替えた所は §13 に版ごとに書く。
>
> **本人が読む所**: **§0 だけ**です。確かめ表（§9）は、TestFlight のビルドが届いた時に番号を書いて改めてお渡しします。規約とプライバシーポリシーの改定の文（§7.6）は、「規約の改定はこの内容でよい」を言っていただく前に、別の確認ページでお見せします。その確認ページには、§0.4 の問い 2（1.5.1 を Google の版より先に出すか）と問い 3（新しい 4 つのページを公開するか）も、同じ中身で載せます（ページの方が本人に向けて言葉を足している。§13 の第 3 版）。
>
> **この文書の決まり**: 元は `docs/GOOGLE_SYNC_STUDY.md` §3.2（版の計画）・§4.9（記録）・§8.1（規約）・§9.1（build.yml）、`docs/R1_5.md` の L40〜L47（:3160-3201）、`docs/R1_5_CONTRACT.md`（1.5 の契約。とくに §8.1 の揺れの決まり、§9 の確かめ表、§11.1 の残し、§15.10 の数）、scratchpad の `synclog15/plan-additions.txt`（記録の 14 項目）と `c16/rows40-46-and-texts-drafts.md`（12/6 の行 40〜46 と文の下書き）、コード・CI・段取り・文の 4 つの地図（Workflow wf_6866240a-ba8）。**食い違いはこの文書が勝つ**（地図どうしの食い違いを決めた所は §11 に書いた）。結果と記録は `docs/R1_5_1.md`（新しく作る）。
>
> **材料と行番号**: 行番号は、断りが無ければ `r15` の 6ab5fd8 の木（コードは 1.5 の確かめた commit 5b15f0f と同じ。§1.1）。パスは、断りが無ければ `Sources/TegakiCalendar/` からの相対。印は【事実】（読んで確かめた）・【推定】（読んだ物からの見込み）・【未確認】（§12.1 に並べた）。決めどころの番号は **0k-n**（§11。既定と理由つき）。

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
5. TestFlight と審査の版だけにある「記録」に、予定を取りに行かせた時、予定が届いた時、自分で予定を書いた時の行を足し、長く残すようにします（数と秒だけで、予定の題・カレンダーの名前・メールアドレスは書きません）。Google と直につなぐ版（1.6）の準備に、端末のカレンダーの種類の数も書きます。
6. **利用規約とプライバシーポリシーの改定のお知らせ**を、アプリの中（紙の上の 1 行と、設定 › 情報）とサポートページに出します。改定は、Google カレンダーと直につなぐ機能（1.6 の予定。任意）のための決まりを足すものです。**改定の日（施行日）は 2027 年 2 月 15 日**（問い 1）。利用規約の第 11 条で、施行日の 30 日前からのお知らせが要るため、1.5.1 で始めます。**これは、12/6 にいただいた「Google と直接つながるようになるまで更新は待つ」とは違う順番です**（問い 2 でお聞きします）。

### 0.2 変わらないこと

- 手書きのデータ、手書きの同期のしくみ、料金、購入、年齢区分、店の写真。
- 開発者は何も集めません。サーバーも持ちません。**1.5.1 は Google とつながりません**（Google のコードは入りません）。
- 画面の形（お知らせの 1 行と、設定の一文と 1 行のほか）。1.5 の指の操作も同じです。

### 0.3 版・順番・目安の日

今日は 2026 年 12 月 9 日（水）。1.5 は 12/9 12:43 に審査へ出しました。**1.5 を先に出し、1.5.1 はその後**です。

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/9 夜〜12/10 | 準備（この計画書の見直しなど） | なし |
| 1.5 の審査が通った日（12/10〜12/11 の見込み） | 1.5 の公開と後片付け（いただいた言葉どおり） | なし |
| 12/10〜12/12 | 作る・自動の確かめ | 問い 1 の答え（言っていただかなければ 2 月 15 日） |
| 12/11〜12/12 | 規約とプライバシーポリシーの改定の文の確認ページ（問い 2・問い 3 も載せます） | 読んで「**規約の改定はこの内容でよい**」と、問い 2・問い 3 の答え |
| 12/12 夜〜12/13 | 全部の自動の確かめ | なし |
| 12/13〜12/14 | TestFlight 1.5.1（ビルド 37 以上）と確認ページ | 確かめ表（§9、19 行）と言葉 |
| 12/14〜12/16 | 審査へ提出 | 「この内容で入れてよい」「1.5.1 を審査に提出して良い」 |
| 審査が通った日（12/15〜12/18 の見込み） | 公開。この日がお知らせの始まり | 「1.5.1 を公開して良い」「まとめて良い」 |
| 2027-01-15 まで | 公開の締め切り（施行日の 31 日前） | — |
| 2027-02-15 0:00 | 施行。Web の利用規約とプライバシーポリシーを改定後の字に入れ替え | なし（「規約の改定はこの内容でよい」に含みます） |
| 2027-02-15 より後 | Google と直につなぐ版（1.6）を出せる | 1.6 のときに |

- 12/18 までに出せなければ、年末年始の後（1/5 ごろ提出、1/6〜1/8 ごろ公開）にします。それでも 1/15 の締め切りに間に合います。**1/8 までに審査に出せない時**、または出しても審査が 1/15 までに通らない時は、施行日を 2027 年 3 月 1 日に替えます。そのときは日付の入った字（ページの名前・お知らせ・新機能の文）が全部替わるので、改定の文をもう一度見ていただき、「規約の改定はこの内容でよい」をもう一度いただきます（0k-21）。

### 0.4 本人にお願いすること

1. **問い 1: 施行日**
   - **A（既定）: 2027 年 2 月 15 日（月）**。1.5.1 の公開が 1 月 15 日までなら間に合います。年末の審査が遅れても余裕があります。
   - B: 2027 年 2 月 1 日（月）。1.5.1 の公開を 1 月 1 日までに済ませる必要があり、年末の審査の遅れで間に合わないことがあります。
   - C: ほかの日（1.5.1 の公開から 31 日以上後）。
   - 1.6（Google と直）は、施行日より前には出しません。Google の準備と審査は、うまくいって約 6 週間（1 月 20 日ごろ）、ふつうは 7〜10 週間の見込みです。2 月 15 日にすると、いちばんうまくいった時に 1.6 が 3〜4 週間ほど待つことがあります。ふつうの見込みなら、ほとんど待ちません。
2. **問い 2: Google と直につなぐ版（1.6）より前に、1.5.1 を出してよいですか**（既定: はい）
   - 12/6 にいただいた言葉は「Google と直接つながるように出来て、同期がスムーズになるまで、更新は待った方が良いでしょう。」でした。12/9 に 1.5 だけを先に出すことになりましたが、1.5.1 を先に出すことは、まだお聞きしていません。
   - はいをおすすめするわけ: 利用規約 第 11 条は、変更を施行日の 30 日前からアプリの中とサポートページで知らせると決めています。任意の機能だけに関わる改定にもこれが要るかは法律の確かめをしていませんが（§12.1）、安全のため **30 日前からアプリの中でお知らせする**ことにしました。そのためのお知らせを出す版が 1.6 より前にどのみち要り、1.5.1 はそれと、予定が届くのを早める手当て（iCloud の予定にも効く見込み）を一緒にします。
   - いいえの時は、1.5.1 を審査に出さず、お知らせだけの出し方をあらためてご相談します（その分 1.6 も遅れます）。
   - この問いに別に答えをいただかなかった時は、後の「1.5.1 を審査に提出して良い」をもって「はい」と受け取ります。ただし下の問い 3 のページは、この問い 2 の「はい」をいただくまで Web に出しません。
3. **問い 3: 新しい 4 つのページを公開してよいですか**（「他の Pages を公開しない」というお約束に関わります。今と同じサイトの中の新しいページです。前例は 1.2 の英語のページ）
   - 公開するページ（改定後の全文。公開の日までは、どこからもつながず、1.5.1 のお知らせの画面だけが開きます。公開の日からは、今の利用規約・プライバシーポリシーの頭の 1 行とサポートページのお知らせからつなぎます）:
     - <https://syfan0-star.github.io/tegaki-calendar/app/terms-20270215.html>（利用規約・日本語）
     - <https://syfan0-star.github.io/tegaki-calendar/app/privacy-20270215.html>（プライバシーポリシー・日本語）
     - <https://syfan0-star.github.io/tegaki-calendar/app/en/terms-20270215.html>（利用規約・英語）
     - <https://syfan0-star.github.io/tegaki-calendar/app/en/privacy-20270215.html>（プライバシーポリシー・英語）
   - いつ: 審査の前（審査の人が、アプリのお知らせの画面からページを開けるように）。
   - 既定: はい。**「規約の改定はこの内容でよい」と問い 2・問い 3 の「はい」がそろうまで、Web には何も出しません**。問い 3 にだけ答えがない時は、「1.5.1 を審査に提出して良い」をもって問い 3 の「はい」と受け取り、その後・提出の前に出します（その言葉をお願いする時に、出すページをもう一度お示しします）。いいえの時は、ほかの形（サポートページの中に全文を置くなど）を作って改めてお聞きします。
4. **規約の改定の文**: 確認ページで、改定後の利用規約・プライバシーポリシー（日本語と英語）、お知らせの字、アプリの中の字を読んでいただき、よければ「**規約の改定はこの内容でよい**」。この言葉（と問い 2・問い 3 の答え）で、改定後の字の Web への掲載（審査の前。まだどこからもつながない）、公開日のお知らせ、施行日の入れ替えまでを進めます。施行日の入れ替えは、1.5.1 が施行日の 31 日以上前に公開されていることを確かめてからにし、そうでなければ止めてお聞きします。
   - この文を認めていただくと、Google の版の作りのうち、**使う許可の範囲（2 つ）・端末に置く物・外し方**が決まります。Google の審査で許可の範囲を替えるよう言われた時や、独自のドメインに移る時（ページの URL が替わる時）は、もう一度 30 日前のお知らせが要ることがあります（0k-23）。
5. **確認ページと確かめ表**: TestFlight 1.5.1 が届いたら、確かめ表（19 行。2 台を並べて使います）で ○ か × を付けてください。
6. **言葉**: 「この内容で入れてよい」「1.5.1 を審査に提出して良い」「1.5.1 を公開して良い」「まとめて良い」。
   - 起きた時だけ: 1/8 までに出しても 1/15 までに審査が通らない時は「1.5.1 を取り下げて良い」と、施行日を 3 月 1 日に替えた文への「規約の改定はこの内容でよい」をもう一度（その後の「この内容で入れてよい」「1.5.1 を審査に提出して良い」も、もう一度）。1.5.1 が出ないまま 1/15 を過ぎた時は、Web に出した 4 つのページを外すことへの言葉。
7. 年齢区分に新しい問いが出た時だけ、その問いへの答え。

### 0.5 本人が決めなくてよいこと

- 取りに行かせる時機（すぐ・5 秒・15 秒・約 1 分・書いた 2 秒後）と、止める時（低電力モード・本体が熱い時・Mac では 1 分ごとの分をしない）。
- 記録の行の形、自動の確かめの形、CI のファイルの整理（説明の字を別の文書へ移す。働きは変えない）。
- お知らせの出し方（紙の上の 1 行。「内容を見る」か × で消え、その端末では二度と出ない。カレンダーの許可のお願いの行が出ている時は、その下にもう 1 行として出す。設定 › 情報 の行は施行日まで）。
- **言っていただければ替えられること**: 1 分ごとをやめる・間隔を替える／「今すぐ同期」を今のように灰色に戻す／お知らせを紙の上でなく設定の中だけにする／施行日。

### 0.6 知っておいてほしいこと

- 「頼む」は頼みです。iCloud の予定はたいてい数秒〜数十秒で届く見込みですが、**Google の予定は iOS の「データの取得方法」の設定次第で、数分以上かかることがあります**。Google を直につなぐのは 1.6 です。今の「15 分ごと」の設定はそのままにしてください。
- 1 分ごとの頼みは、開いて見ている間だけで、iOS は要る時だけ取りに行くので、電池への影響は小さい見込みです（測ってはいません）。
- 1.5.1 を入れていない端末（古い版のまま）には、アプリの中のお知らせは出ません。サポートページと店の新機能の文でお知らせします。
- 規約の文は下書きで、法律の判断はしていません（§12.1）。
- 1.5.1 で Google と直につながないので、改定後の Google の節は「この機能のある版のアプリでだけ使えます」の形で書きます（1.6 が出なくても嘘にならない形）。1.6 の働きが改定後の字を超える時は、もう一度 30 日前のお知らせが要ります。そうなりうる物: Google の審査で許可の範囲が替わる時、お願いする決めどころ（Google の調べ `docs/GOOGLE_SYNC_STUDY.md` §11 の決め 4・5）で別の案を選んだ時、Google のために独自のドメインへ移ってページの URL が替わる時（同じく決め 1・7。0k-23）。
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
- **L46**（:3189）: Google と直の同期ができるまで更新を出さない → **L47**（:3194）で 1.5 だけ先に出すことになった。本人の 12/9 の言葉は「これを実施して下さい。それからGoogleと直接繋がる同期を開始します。」。**1.5.1 を 1.6 より先に出すことは、本人の字ではまだ言われていない**【未確認】。GOOGLE_SYNC_STUDY §3.2 の版の計画（1.5 → 1.5.1 → 1.6）に従って作りは進めるが、§0.4 の**問い 2** で L46 の字を引いてはっきり聞く（規約の確認ページにも同じ字で載せる）。問い 2 に別の答えが無ければ「1.5.1 を審査に提出して良い」を「はい」と受け取る。ただし、日付つきのページを Web に出すのは問い 2 の「はい」の後だけ（0k-1・0k-38）。
- この契約の範囲（ワークフローの割り当て。GOOGLE_SYNC_STUDY §3.2 の 1.5.1 の行）: (0) build.yml の痩せが最初、(1) ☁ と「今すぐ同期」、(2) 時機、(3) plan-additions.txt の全部、(4) O4・O5・O6、(5) Google の形の数、(6) EventSource の継ぎ目は**既定で入れない**、(7) 規約の改定のお知らせ、(8) InkTrace の上限（DATA_1_1 の作り直しで）。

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
| 7 | 規約の改定のお知らせ（アプリの中の行とシート、設定 › 情報 の行、SUPPORT、改定後の全文の Web の日付つきのページ、店の新機能の文） | 0k-20〜0k-25 | U・W・X・R | D1・D2・D5 |
| 8 | `InkTrace.limit` 64 → 256（`DATA_1_1` の 7 行目を同じ commit で作り直す） | 0k-15 | Z | D1 |
| 9 | 版 1.5.1、J-4 の宣言、凍結の表を 2 つ足す（1.4.5・1.5 のテスト） | 0k-27・0k-28 | C | D0 |

### 1.4 範囲外

- EventSource の継ぎ目（0k-19）と、Google のコード（OAuth・Keychain・Google の源）全部 → 1.6。
- 繰り返しの予定を作る（L43）→ 1.7。O7・O8（L44）。
- 1.5 の §11.1 の残し（`docs/R1_5_CONTRACT.md:1373-1384`）: 月のページで指で動かす・月の空きの長押しで終日を作る、予定と一緒に手書きを動かす、取り消しの枠を手書きと組にする、主催者の判定（0i-52・0i-53）、許可の説明の文の替え、ko・zh の月の札（§14.13）→ 1.7 以降（0k-31）。ただし PRIVACY §3 の「何に使うか」（0i-34、`docs/PRIVACY.md:38-41`）は、改定後のプライバシーポリシー（施行日から）の P-5 に入れる（§7.6）。
- build.yml の第 2 段の痩せ（YAML の錨・重なる段を tools/ci へ・速い道のクラスの一覧をファイルへ・r13〜r145 の名前を消す）→ 1.6（0k-3）。
- 手書きの同期（`SyncEngine`・`ForegroundPacer`・`LeaveSender`・`ManualSync.run`）の働き。店の写真の撮り直し（0k-35）。

### 1.5 前の版から送られたもの

| 残り | で | 役 | 確かめ |
| --- | --- | --- | --- |
| 1.5 の §11.1 の残し | 1.7 以降（0k-31） | リード | `docs/M7_PLAN.md` に行を置く（D5） |
| PRIVACY §3 の「何に使うか」（0i-34） | 改定後のプライバシーポリシー P-5（施行日から） | W | §7.6 の P-5 |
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
  Support/ScreenshotMode.swift       変 (U)  引数 --screenshot-notice（お知らせの写真と UI テストだけ）。Config に足す欄は既定値つき
                                            （凍結のテストが memberwise init と == を使う）
  Views/CalendarRootScreen.swift     変 (U)  ☁ の前の askEventsForTap、manualSync の頭の guard、appear の attach、
                                            :1822 の前の expectLoad、handleSubmit の EventWrites、:4219 の Watch、
                                            :4258 の fingerToast、:2470 の後の EC、:1540 の onCancel と :1025 の
                                            .sheet(item:onDismiss:) の sheetClosed、お知らせの行
  Views/SettingsScreen.swift         変 (U)  :579 を .disabled(syncingNow)、:586 の足しの一文、:753 の log opened、
                                            情報の欄の「規約の改定のお知らせ」の行（施行日まで）
  Views/TermsNotice.swift            新 (U)  施行日の定数・日付つきのページの URL・紙の上の行・シート
  Ink/InkTrace.swift                 変 (Z)  :15 の 64 → 256 だけ（tools/compat10/DATA_1_1.sha256 の 7 行目を同じ commit で）
  Resources/Localizable.xcstrings    変 (X)  新しいキー 9（sync.footer.events とお知らせの 8）× 10 言語
Tests/TegakiCalendarTests/           新 (各役) §5.4 の 9 クラス（project.yml:148-149 がフォルダごと入れる）
Tests/TegakiCalendarUITests/TermsNoticeUITests.swift  新 (U)  お知らせの行・シート・閉じる（--screenshot-notice）
.github/workflows/build.yml          変 (C)  説明の字を移す（# N<k> の指し）→ r151 の配線（速い道の組に §5.4 の 9 クラスを名前で）
                                            → 凍結の段 2 つ → 版
.github/workflows/duo.yml・ja-baseline.yml  変 (C)  'r151-duo*' と ja-baseline-ref-1.5.1.txt
docs/ci/BUILD_YML_NOTES.md           新 (C)  移した説明の字（## N1〜N175。元の字のまま）
tools/span/TESTS_1_4_5.sha256        新 (C)  12 行（9788e79 / f253227 の blob）
tools/span/TESTS_1_5.sha256          新 (C)  17 行（5b15f0f の blob。§5.1 に名前で並べた。LanguageUITests と
                                            KitChecks の EventDragChecks.swift を含む）
tools/l10n/ja-baseline-ref-1.5.1.txt 新 (C)  5b15f0f8952657430087ed7fc669df2917540e10
project.yml                          変 (C)  :23 MARKETING_VERSION "1.5.1"
docs/store/…（新機能の文 16・審査メモ）・docs/SUPPORT*.md・docs/TERMS_20270215*.md・docs/PRIVACY_20270215*.md
                                     変・新 (W・X・R)  §7
docs/R1_5_1.md                       新 (リード)  記録
```

**変えないもの**:

- `Sync/SyncEngine.swift`（DATA_1_1 の 11 行目）、`Ink/InkCanvasView.swift`（1 行目）、`Ink/InkLedger.swift`（2 行目）ほか DATA_1_1 の 7 行目のほかの 19 行。TegakiKit 全部（`FROZEN.sha256` 11 行、KitChecks 43,134）。
- `Sync/ForegroundPacer.swift`・`Sync/LeaveSender.swift`・`Sync/ManualSync.swift`（`ManualSync.run` の順と `tapAction` の表）。手書きの同期の門と時機は 1.4.5 のまま。
- `Views/EventDragController.swift`（効果の並びを断言するテストが多い。新しい `.trace` も効果も足さない。包みは `EventWriteWatch` で画面の側に置く）。
- `Calendar/EventKitService.swift`（O6 は今ある `facts(eventId:)` :308-312 を使う）。
- `Span/SpanSession.swift`・`Span/ScreenPaths.swift`（`revision` の数え方を替えないため、読み直しを足さない。0k-9）。
- `TegakiKit/Sources/Access/LegalLinks.swift`（日付つきのページの URL はアプリの側の `TermsNotice.swift` に置く。0k-24）。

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

// Views/TermsNotice.swift（新）
enum TermsNotice {
    static let effective: Date        // 2027-02-15 00:00 Asia/Tokyo（0k-21）
    static let seenKey = "termsNotice20270215Seen"            // UserDefaults（端末ごと。iCloud へは送らない）
    static func newTerms(for: UILanguage) -> URL              // app/terms-20270215.html か app/en/terms-20270215.html
    static func newPrivacy(for: UILanguage) -> URL
    /// forced（--screenshot-notice）が外すのは screenshot・testHost・日付の門だけ。seen・readOnly・coverShown は見る。
    /// 「消した」は画面の @State（メモリ）で持ち、UserDefaults へは書くだけ（引数の領域の値は、その起動の中では書いても
    /// 読み値が替わらない。ScreenshotMode.swift:475 の注と同じ決まり）。
    static func isDue(now: Date, seen: Bool, screenshot: Bool, testHost: Bool, forced: Bool,
                      readOnly: Bool, coverShown: Bool) -> Bool   // coverShown ＝ オンボーディングか購入の画面
    static func dateText(_ language: UILanguage) -> String    // DateFormatter .long、timeZone Asia/Tokyo
}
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
- 回線・省データの門はかけない（頼むだけで、取りに行くかは iOS が決める。【推定】`refreshSourcesIfNecessary()` はオフラインでも軽い）。手書きのペーサーは省データモードで定期の取得を止める（`Sync/ForegroundPacer.swift:202` の門 4・5）が、予定の poll は止めない。iOS が省データモードでアカウントの取得を控えるかは【未確認】（§12.1 の 17）。D3 の記録で省データモードの間の `events refresh poll` と `events changed` を見て、iOS が取りに行っていれば 1.6 の前に門を足すかを決める（0k-8）。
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

### 3.11 規約の改定のお知らせ（範囲 7）

- **施行日**: `TermsNotice.effective` ＝ 2027-02-15 00:00（Asia/Tokyo）（0k-21）。画面の日付は `DateFormatter`（`.long`、timeZone Asia/Tokyo、その言葉の locale）で作り、`%@` に入れる。コードに日本語を書かない（L-1）。
- **紙の上の行**: `accessNotice`（`CalendarRootScreen.swift:1576-1591` と `noticeRow`）と同じ形の 1 行（`notice.terms.banner`、「内容を見る」、× は VoiceOver で「閉じる」（`event.close`））。標準の文字の大きさ（`DynamicTypeSize` の xSmall〜xxxLarge。アクセシビリティの大きさでない全部。以下同じ）では字を切らない（`.lineLimit(nil)` にあたる形と `.fixedSize(horizontal: false, vertical: true)`。幅が狭いほど行が増え、紙はその分下がる）。アクセシビリティの大きさ（`dynamicTypeSize.isAccessibilitySize`）の時だけ 3 行で止める（全文はシートと 設定 › 情報 で読める）。L49。出る時（`TermsNotice.isDue`）: 施行日より前・この端末でまだ「内容を見る」も × も押していない・オンボーディングと購入の画面が閉じている・写真モードでない・テストのホストでない。閲覧専用でも出す。**`accessNotice` が出ている時（許可が無い・書くだけ・制限・まだ決めていない）は、その下にもう 1 行として出す**（許可の行は許可が無い人には消えないので、「許可の行の後」にすると、その人には紙の上の行が出ず、設定 › 情報 の行だけになる。第 11 条の「アプリ内の表示」を確かにするため。0k-39）。紙はその分下がる。
- **`--screenshot-notice`**（写真と UI テストだけ）: 外すのは写真モード・テストのホスト・**日付**の門だけ（2027-02-15 の後の CI でも UI テストと写真が同じに走るように。0k-28 で次の版がこのテストを凍結するため、必ず当たる）。見た印（seen）は見る（`testTheNoticeStaysClosedAfterRelaunch` の 2 回目に出ないように）。写真の段は毎回 `-termsNotice20270215Seen NO` を渡す。単体テスト（X）は `now` を渡すので、施行日の後も同じに通る。`--screenshot-notice` の時は設定 › 情報 の行も出す（お知らせの写真で行の字の長さを見るため。§5.5）。
- **見た印**: `UserDefaults` の `termsNotice20270215Seen`（端末ごと。iCloud へは送らない）。「内容を見る」か × で真を**書く**。行を隠すのは画面の `@State`（メモリ）の「消した」で、`UserDefaults` や `@AppStorage` からは起動の時に 1 回読むだけ（UI テストの 1 回目は `-termsNotice20270215Seen NO` が引数の領域にあり、その起動の中ではアプリが真を書いても読み値は NO のまま。`Support/ScreenshotMode.swift:475` の注と同じ決まり。読み値で隠すと × で消えず、`testTheNoticeShowsAndClosesWithX` が落ちる）。
- **シート**: 題 `notice.terms.title`、本文 `notice.terms.body`（`ScrollView` に入れ、大きな文字の設定でも切れずに読める）、ボタン 2 つ（`notice.terms.newTerms` → `TermsNotice.newTerms(for:)`、`notice.terms.newPrivacy` → `newPrivacy(for:)`）、閉じる（`event.close`）。日本語の画面は `app/terms-20270215.html`、ほかの言葉は `app/en/terms-20270215.html`（`LegalLinks.englishPagesPublished` と同じ決まり）。
- **設定 › 情報**: 「サポート」の行（`SettingsScreen.swift:719`）の下に `settings.info.termsNotice`（右に `settings.info.termsNotice.detail` ＝「2027年2月15日から」）。施行日より前だけ、写真モードでは出さない（J-4 の sheet-info の写真を替えない）。ただし `--screenshot-notice` の時は出す（お知らせの写真の 4 枚目）。押すとシート。
- **日本時間**: 日付は日本時間（Asia/Tokyo）。紙の上の行とシートの本文に「（日本時間）」を書く（日本より西の国では、その国の 2 月 14 日に始まるため）。設定の行の右の字は短さのため書かない（押せばシートに書いてある。受け入れ）。
- 施行日の後: 行も設定の行も出ない。設定の「利用規約」「プライバシーポリシー」（:716-717）は、その時には Web の中身が改定後の字になっている（§7.6、D5 の後の E の日の入れ替え）。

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
- 新しい鍵は UserDefaults の `termsNotice20270215Seen`（Bool、端末ごと、iCloud へ送らない）の 1 つだけ。記録（同期の記録・InkTrace）はメモリだけで、保存しない。App Privacy（データの収集なし）は変わらない。
- 予定の書き込み（EventKit）は今と同じ。O6 は書く前の読みを 1 つ足すだけ。
- **古い版（1.0〜1.5）と混ぜても**、手書きの形が同じなので今までどおり合わさる。1.5.1 が変えるのは「いつ iOS に予定を頼むか」と記録・お知らせ・O4・O6 だけ。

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

- **替えるのは 7 行目（`Sources/TegakiCalendar/Ink/InkTrace.swift`）だけ**（0k-15）。手順は §3.8 の 1〜6。ほかの 19 行（1 行目 `InkCanvasView.swift`、2 行目 `InkLedger.swift`、11 行目 `SyncEngine.swift` ほか）は 1 バイトも替えない。段「Data code frozen」（`build.yml:575-578`。痩せの後は行が替わる）の `shasum -c` で見る。
- 7 行目を作り直すのは 1.5.1 が初めて。前例は 1 行目（`InkCanvasView.swift`）の作り直しで、1.4.1（c067210・bf3da7b・03652a8）・1.4.3（59bba09）・1.5（5bd9c20・6d9de75・d06097c・56bfe3a）【事実: `git log -- tools/compat10/DATA_1_1.sha256`】。11 行目（`SyncEngine.swift`）を替えたのは 1.2.3・1.3 まで。前例の形（同じ commit・lint・記録・リードの 1 行ずつの読み）は同じ。
- 1.5 の §4.5 の手順 5 にならい、7 行目の作り直しは**リードの決定**として `docs/R1_5_1.md` に記録し（替えた字は :15 の 1 字の数だけ、新旧の sha256、読んだ時刻）、本人には最後の報告（D5 の後）で知らせる。本人の言葉は要らない（凍結を守る形の作り直しで、保存の形に触れない）。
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
| **`TESTS_1_5`（新）** | **17** | 名前で全部（`git diff --name-status b12b648..5b15f0f -- Tests` の 28 ファイルから `TESTS_1_4_5` の 12 を除いた 16【事実】と、1.5 が足した KitChecks の 1 つ。1.4.3 の表が KitChecks を持つのと同じ形）: 単体 12 `AllDayBandMenuTests`・`DemoEventBookTests`・`EventAccessibilityTests`・`EventDragControllerTests`（効果の並び）・`EventKitServiceMoveTests`・`EventMoveRulesTests`・`EventPressTests`（:571-574 の 64）・`EventStoreModelMoveTests`（:65-146 のモデルの口）・`InkCanvasEventPressTests`・`ScreenPathsEventTests`・`ScreenshotModeStoreMemoTests`・`ToastActionTests`、UI 4 `EraserAndBelowDayUITests`・`EventDragUITests`（0k-42 の直しの後）・`EventShotsUITests`・`LanguageUITests`（L39 の直しの後）、Kit 1 `TegakiKit/Sources/KitChecks/EventDragChecks.swift`（`main.swift` は版ごとに替わるので入れない）。C が D0 で 5b15f0f の blob の sha256 から作る（6ab5fd8 の木と同じ【事実: `git diff 5b15f0f HEAD -- Tests TegakiKit` が空】）。`EventDragUITests` の 1 行だけは 0k-42 で、直した blob の `shasum -a 256` から作り直す（行は 17、凍結は 200 のまま） |

- 凍結の OK の行は **171 → 200**、段は 10 → 12（「1.4.5 tests frozen (1.5.1)」「1.5 tests frozen (1.5.1)」を「1.4.4 tests frozen (1.5)」（`build.yml:651`）の後に置く）。
- **落ちたら**: 凍結のテストが 1 つでも落ちたら、テストは直さずコードを直す。直せなければ止めて、契約を直す。
- **0k-42 との関係**: 見出しの「1 字も直さない。例外を作らない」は、契約を直さずにテストを直さないこと。0k-42 は上の「止めて、契約を直す」の道で、契約を先に直してから `EventDragUITests` を直し、`TESTS_1_5` の 1 行を直した blob で作り直した。例外ではなく、直した後のファイルがまた 1 字も直さない凍結の物になる（OK 200 のまま）。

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
| U | `TermsNoticeTests`（6） | X1 `testItShowsOnceNotEveryLaunch` | MX1 |
| | | X2 `testHiddenInScreenshotModeTheTestHostAndUITests`（`--screenshot-notice` の時だけ出る） | MX2 |
| | | X3 `testTheDateMatchesTheDocuments`（`#filePath` から `docs/TERMS_20270215.md`・`docs/SUPPORT.md` の日付の字と定数が同じ） | MX3 |
| | | X4 `testLinksPerLanguage`（ja は `app/`、ほかは `app/en/` の日付つきのページ） | MX4 |
| | | X5 `testItShowsInViewOnly`（`isDue(…, readOnly: true, …)` が真） | MX5 |
| | | X6 `testDismissalIsRemembered` | MX1 |
| U | `SettingsSyncNoteTests`（2） | SN1 `testNoNewSection`（syncSection の `Section {` は 1 つ、`Button(` 2・`HStack {` 2 のまま） | MO4 |
| | | SN2 `testHiddenInScreenshotMode` | MO3 |

- 合わせて **59 本**（18＋12＋8＋8＋2＋2＋1＋6＋2）。D1 で足したら V の宣言で数を書き直す。
- 9 クラスは全部、速い道の組（`build.yml` の `CLASSES=` の正規表現、今の :935）に **D0 の c2 で名前で足す**（今の正規表現に当てると 9 クラスとも当たらない【事実: 正規表現を Python で当てた】。1.5 の §14.16 と同じく、まだ無いクラスは走らないので D0 の組の数は替わらない）。

### 5.5 UI テスト

- 新 `TermsNoticeUITests`（U、3 本。iPhone の ui-tests のジョブ）: `testTheNoticeShowsAndClosesWithX`・`testDetailsOpensTheSheetWithTwoLinks`・`testTheNoticeStaysClosedAfterRelaunch`。起動は `--screenshot-mode --screenshot-notice`（日付の門を外すので、2027-02-15 の後の CI でも同じに走る。§3.11）。1 回目は引数の領域で `-termsNotice20270215Seen NO`（前の run の値に左右されない。アプリが × で真を書いてもその起動の中の読み値は NO のままなので、行を隠すのは画面の `@State`）、2 回目は `-termsNotice20270215Seen NO` を付けずに（`--screenshot-notice` は付けたまま）起動して、見た印で出ないことを見る（forced は見た印を外さない）。ログの頭「terms notice UI:」を ui-tests の grep に足す（C）。
- 今の UI テスト（iPhone 117、飛ばし 42）は写真モードなので、ペーサー・記録・お知らせの行は動かない。数は 117＋3 ＝ **120**。
- J-4 の写真（77）は、版の字（`ipad13-portrait-sheet-info.png` の y 1568–1670 の「1.5 (1)」→「1.5.1 (1)」）のほかは替わらない（お知らせ・O4・情報の行は写真モードで出さない）。
- お知らせの写真（0k-29）: l10n-shots のジョブに新しい段「Terms notice shots (1.5.1)」を J-4 の外に置き、`--screenshot-notice` と毎回の `-termsNotice20270215Seen NO` で **40 枚**（10 言語 × iPad 13 の行・iPhone の行・iPhone のシート・iPhone の設定 › 情報 の行）。行が「…」で切れない（402 pt の iPhone の行の数の見込みは de・fr・es・it・pt-BR 4 行、ja・en 3 行、ko・zh-Hans・zh-Hant 2 行、iPad 13 は 1 行。モデルの見積り【推定】。L49）・シートの字が切れない・設定の行の右の字（de「15. Februar 2027」の形・pt-BR「A partir de 15 de fevereiro de 2027」の形）が切れないことを目で見る（de・fr・pt-BR の幅）。pseudo（l10n-shots の `pseudo/`、英語の字を 2 倍にした物）は 40 枚に入れない（入れると 44 枚になり、V の宣言が替わる）。数は V の宣言に書く。

### 5.6 そのまま通す数（V の宣言の式。1.5 の V3 の run 47526969816 が元）

| 項目 | 1.5 の V3 | 1.5.1 の宣言 |
| --- | --- | --- |
| 単体 | 1,382（飛ばし 2） | 1,382＋59 ＝ **1,441**（飛ばし 2） |
| 速い道 | 975（91 クラス） | 975＋N_q（91＋k クラス）。c2 で 9 クラスを名前で足すので、見込みは **N_q ＝ 59・k ＝ 9（1,034・100 クラス）**。C が D0 で足した後の正規表現を §5.4 のクラスに当てて数え、宣言する（D1 で本数が替われば V の宣言で直す） |
| 同期の繰り返し | 5,600（13 クラス） | **5,600**（クラスを足さない。0k-32） |
| KitChecks・Kit | 43,134（閾値 43,084）・369 | 同じ |
| 凍結 | 171（10 段） | **200**（12 段） |
| lint | L-1 161・L-2 550・L-6 4,779・idiom 91 ファイル 0 件 | L-1 161＋s・**L-2 559**（9 キー）・**L-6 4,860**（＋9×9）・idiom 91＋s'（s・s' は D1 の新しい Swift ファイルの数で C が数える） |
| UI（iPhone） | 117（飛ばし 42） | **120**（飛ばし 42）。テストの名前で数える（0k-41 のやり直しで通ったテストは 1 本。「Executed N tests」は 2 回と数えるので使わない。段「UI tests that passed only on the retry (1.5.1)」の行「N tests by name, S skipped」で読む） |
| iPad 13 の予定の指・パレット | 12（飛ばし 1）・6（飛ばし 1） | 同じ（S0 で V3 のログから写す。地図どうしで 11＋1 と 12 の書き方が違うため）。パレットの 6 は名前で数える（0k-41 のやり直しの後。段の中の行「Palette UI tests (13-inch iPad): N tests by name, S skipped」で読む） |
| compat | 131（26 の場合） | 同じ |
| 写真 | J-4 77、blank 43、memo 16＋PDF 1、palette 33、span-app 64＋PDF 1、language 60、l10n 80、XCUI 17、fixed-rows 8＋PDF 1、event-shots 10、span-my 46＋PDF 1 | 同じ。足して notice 40（0k-29） |
| 関門 3 | zoom reset 36、status rows 71、paperArea 14、header room UI 8 / Blank 10、band 22（same=no 0） | 同じ |
| 大きさの段 | 警告 1（487,803）・error 0 | **警告 0**・error 0（330,000 以下の見込み） |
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
| MX1 | 見た印を読まない（毎回出す） | `TermsNoticeTests` X1・X6 |
| MX2 | 写真モードでも出す | X2 |
| MX3 | 施行日の定数を 1 日ずらす | X3 |
| MX4 | ja 以外でも日本語のページを開く | X4 |
| MX5 | 閲覧専用では出さない（`isDue` が `readOnly` で偽を返す） | X5（`readOnly` を `isDue` の引数にしたので捕まる） |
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
- **第 2 段（記録だけ。1.6 で）**: (a) YAML の錨 −55,395 B（GitHub の対応は【未確認】）、(b) 重なる段を tools/ci へ（約 −60 KB）、(c) 速い道のクラスの一覧（:935、1,768 B）をファイルへ、(d) r13〜r145 の名前を消す（約 5 KB。働きが替わる）。

**配線（c2）**:

| 場所 | 足す字 |
| --- | --- |
| `branches-ignore`（:147-165 の後） | `- 'r151-duo*'` |
| QUICK（:231） | `\|\| github.ref_name == 'r151-quick' \|\| startsWith(github.ref_name, 'r151-q-') \|\| startsWith(github.ref_name, 'r151-w-')` |
| MUTATIONS（:241） | `\|\| github.ref_name == 'r151-q-m1'` |
| 速い道の組（:935 の `CLASSES=` の正規表現の `^(…)$` の並び） | §5.4 の 9 クラス（`EventFetchPacerTests`・`EventFetchLogTests`・`SyncTimeLogRoomsTests`・`EventFetchWiringTests`・`EventSheetCheckTests`・`EventReloadDuringFingerTests`・`InkTraceLimitTests`・`TermsNoticeTests`・`SettingsSyncNoteTests`）を名前で。足した後に build.yml の大きさを測る |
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
- **D1 の取り込みの順（1.5 の 0i-38・§14.18 の形）**: `r151` は 8 ジョブの通しの run が起きる枝で、同じ ref の run は前の run を取り消す（cancel-in-progress）。だから役ごとの枝を `r151` へ 1 つずつ push しない。役の枝はまとめの枝 `r151-w-all` に `--no-ff` で集め（役ごとの速い道は省いてよい）、`r151-w-all` の速い道が全部緑になってから、`r151` へ **1 回だけ** push する（＝ D1 の通しの run）。それまでの `r151` への push（記録だけ）は `[skip ci]`。D1 の通しの run で、`TermsNoticeUITests`・段「Terms notice shots (1.5.1)」・compat が V の前に一度走る。D1c（変異・Duo）は D1 の通しの run が終わってから起こす。
- 新しい枝の名前（変異 `r151-q-m1`・Duo `r151-duo<n>` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚。V3 の J-4 の写し（`r151-base/`、§6.6）と比べ、**宣言の所の外で強い差 0**（`shift_pair --max-strong 0`、iPad は y 20–47 を除く、今の決まり）。
- **宣言**: `ipad13-portrait-sheet-info.png` の y 1568–1670（版の字「1.5 (1)」→「1.5.1 (1)」。字が長くなり右の端が動く）。ほかの写真は 1 px も替わらない見込み（お知らせ・O4・情報の行は写真モードで出さない。0k-29）。
- V3 で初めて出た `iphone-portrait-pinch-hint.png` の警告（take 1 が 75 s）は、出ても今の決まり（2 回とも外れたら良い方を残す）で読む。2 回続けて出たら記録する。

### 6.4 関門 3 と写真

- 関門 3 の数（§5.6）は 1.5 と同じ。
- お知らせの写真（0k-29）: l10n-shots のジョブに段「Terms notice shots (1.5.1)」を足す（J-4 の外）。出力の行「terms notice shots: 40 photos (40 expected)」。成果物 `terms-notice-shots`。l10n-shots は V3 で 61.62／155 分で、足す段は 20〜25 分ほど【推定】（XCUI の起動 20 回 × 34〜46 秒）。段の上限は 60 分（シミュレーターの失敗の後に新しく起動してもう 1 回撮る分。`docs/ci/BUILD_YML_NOTES.md` の N185）、ジョブの上限は段の上限の和に合わせて 155 → 215 分（N186）。
- Duo（0k-30）: `r151` の commit で duo.yml を `workflow_dispatch`（job=shots）。DuoLayoutUITests 5（4＋飛ばし 1）、写真 16 が V3 の Duo（47537468834）と強い差 0（決め 8 のガラスの縁を除く）。**V ○ はこの Duo を含む**（§8.1 の V の行）。

### 6.5 確認ページの材料

- TestFlight 1.5.1: タグ `r151-v-<確かめた commit>` から testflight.yml を dispatch。ビルド 37 以上（36・35・34・33・32 は道具が拒む）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら**、V をやり直し（宣言から）、新しいタグと新しいビルドを作る（§8.5）。
- 確認ページ（Artifact、公開しない）: `confirm151/build_page151.py`（`BUILD_MIN = 37`、行 1〜19。§9）で作る。お知らせの写真（ja・en の行とシート・設定の行）、O4 の一文、新機能の文（16 か国）、審査メモ、SUPPORT の差、規約の改定の文の要点。**写真は確かめた commit と同じコードの run と Duo の物だけ**を使う。
- **承認の commit の守り**（1.5 の §15.12 の守りと同じ形）: 承認の commit は (1) タグ `r151-v-<確かめた commit>` の子孫、(2) その commit の木の契約が §9 の 19 行と契約の版（§13 の版の行）を持つ、(3) 確かめた commit との差が docs だけ（`git diff r151-v-<commit> <承認の commit> -- Sources TegakiKit Tests tools .github project.yml` が空）。`2bbcdfb`（1.5 の承認）と、V より前の commit は拒む。
- 規約の確認ページ（D2 の早い所。0k-25）: 改定後の利用規約・プライバシーポリシーの全文（日本語・英語）、変わる所の一覧、お知らせの字（アプリ・SUPPORT・今のページの頭の行）、施行日、**§0.4 の問い 2（L46 の字を引く）と問い 3（新しい 4 つの URL と「他の Pages を公開しない」お約束）**、今のプライバシーポリシーの小さな直し（P-5 の Google でない所の 3 点と、「手書きを書き出す」の PDF の例外（ja :3・:42・:127・:128、en :7・:46・:131・:132）。§7.6。字と行は `docs/legal151/SMALL_FIX_NOW.md` の §1.3〜§1.5・§2.3〜§2.5、Web の行は §3）。

### 6.6 控え（S0'）

- V3 の成果物は API で 12/12 22:4x JST ごろ消える。**12/10 まで**に、J-4・l10n・blank・memo・palette・span-app・span-my・language・fixed-rows・XCUI・event-shots の zip を `~/.local/share/tegaki-backup/2026-12-05/v3/`（今は event-shots と pages だけ）と `r151-base/` に控え、`unzip -t` と `shasum -a 256 -c check.txt` を記録する。Duo（47537468834）の zip は控え済み（`~/.local/share/tegaki-backup/2026-12-05/duo/`）。

---

## 7. 文字・訳・App Store

**この節の文は全部「要本人承認」の下書き**。本人に見せる前に、R が逆翻訳で読み、リードが直す。

### 7.1 アプリの文（新しいキー 9。要本人承認）

| キー | ja | en |
| --- | --- | --- |
| `sync.footer.events` | 予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。このアプリは、開いた時・開いている間・画面の上の雲のボタンを押した時に、予定を取りに行くよう iOS・iPadOS に頼みます。 | Events are the ones iOS or iPadOS has brought to this device from each calendar. The app asks iOS or iPadOS to fetch them when you open it, while it is open, and when you tap the cloud button at the top of the screen. |
| `notice.terms.banner` | %@（日本時間）に、利用規約とプライバシーポリシーを改定します。 | The Terms of Service and the Privacy Policy will change on %@ (Japan time). |
| `notice.terms.open` | 内容を見る | Details |
| `notice.terms.title` | 規約の改定のお知らせ | Changes to the Terms |
| `notice.terms.body` | %@（日本時間）に、利用規約とプライバシーポリシーを改定します。¶¶Google カレンダーにアプリから直接つなぐ機能（任意。この機能のある版のアプリでだけ使えます）を使うときの、Google のデータの扱いと決まりを書き足します。プライバシーポリシーには、予定の複製や長押しでの作成など、今の機能での予定の使い方も書き足します。¶¶つながなければ、使い方もデータの扱いも今までと変わりません。開発者があなたの情報を集めないことも、今までと同じです。¶¶改定の日以後もアプリを使い続けると、改定後の利用規約に同意したことになります。同意できない場合は、サブスクリプションを解約し、アプリの利用をやめてください（利用規約 第 11 条）。 | On %@ (Japan time), the Terms of Service and the Privacy Policy will change.¶¶They add how Google data is handled, and the rules, when you use an optional feature that connects the app directly to Google Calendar (only in a version of the app that offers it). The Privacy Policy also adds how events are used by today's features, such as duplicating an event or creating one with a long press.¶¶If you do not connect, nothing changes in how you use the app or how your data is handled. The developer still collects no information about you.¶¶If you keep using the app on or after that date, you agree to the new Terms of Service. If you do not agree, cancel your subscription and stop using the app (Article 11). |
| `notice.terms.newTerms` | 改定後の利用規約 | New Terms of Service |
| `notice.terms.newPrivacy` | 改定後のプライバシーポリシー | New Privacy Policy |
| `settings.info.termsNotice` | 規約の改定のお知らせ | Changes to the Terms |
| `settings.info.termsNotice.detail` | %@から | From %@ |

- ¶ は改行。`%@` は `TermsNotice.dateText`（ja「2027年2月15日」、en「February 15, 2027」）。閉じるは今の `event.close`（「閉じる」）を使う。
- 「（任意。この機能のある版のアプリでだけ使えます）」は、1.6 が出なくても嘘にならない形（「対応する版から使えます」「available from a later version」は後の版が出ると約束して読めるので使わない）。ほかの 8 言語も同じ意味で訳す（X）。
- ほかの 8 言語（de・es・fr・it・ko・pt-BR・zh-Hans・zh-Hant）は X が訳す（`GLOSSARY` §11 の語。「雲のボタン」は en "cloud button"、de „Wolken-Schaltfläche“、fr « bouton en forme de nuage »、ko "구름 버튼"、zh-Hans "云朵按钮"、zh-Hant "雲朵按鈕"、es "botón de la nube"、it "pulsante a forma di nuvola"、pt-BR "botão da nuvem"）。R が逆翻訳を `REVIEW` の新しい §25 に書く。
- 紙の上の行の字は、標準の文字の大きさでは「…」で切らない（行の数は幅で決まる。§3.11、L49）。L-12 は警告だけのまま。お知らせの写真で「…」が無いことを目で見る。

### 7.2 新機能の文（16 か国。要本人承認）

- 置き場: ja は `docs/store/ja/whatsnew.txt`、ほかは `source-ja/whatsnew.txt` から 11 の訳（de-DE・en-US・es-ES・es-MX・fr-FR・it・ko・pt-BR・pt-PT・zh-Hans・zh-Hant）、en-GB・en-AU・en-CA は en-US の写し、fr-CA は fr-FR の写し。ja 以外の最後の行は AI の訳の断り。逆翻訳は `REVIEW` §26、提案は `PROPOSALS_1_5_1.md`、`locales.json` の `whatsnewSource`。道具は `whatsnew151`（点の数・NOTE_EDITS・L-9 のバイト・**Unicode の Emoji=Yes の字を全部**拒む。☁ ⚙ ↶ ™ ® © はその例で、`Emoji` の性質の表から作り、一覧を道具に書き込まない）。
- 決まり: 秒や回数を書かない。Google の名前を書かない（審査 2.3 の見込み【未確認】）。☁（U+2601）・⚙（U+2699）・↶（U+21B6）・™・®・© を使わない（Connect が絵文字の記号を拒む。1.4.5 で 409）。「›」は前に通った。

**ja（5 点）**:

> ・ほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても出やすくなりました。てがきカレンダーを開いた時、ほかのアプリから戻った時、開いている間もときどき、てがきカレンダーで予定を作ったり変えたりした後にも、iOS・iPadOS に予定を取りに行くよう頼みます（取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます）。
> ・画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、手書きの同期の様子にかかわらず、押すたびに予定も取りに行くよう頼みます（これまでは、手書きを送っている途中などには頼まないことがありました）。
> ・予定の編集の画面で保存や削除をする前に、予定を読み直すようにしました。ほかの端末で消された予定は、その変化がこの端末に届いていれば、古い中身で書き戻しません。
> ・利用規約とプライバシーポリシーを、2027年2月15日（日本時間）に改定します。お知らせは、設定 › 情報 の「規約の改定のお知らせ」と、サポートページにあります。
> ・iPad と iPhone の両方をこの版にすると、どちらの端末でも予定が出やすくなります。手書きのデータは変わりません。

**en-US（5 点）**:

> • Events created or changed on your other devices or in other apps now show up more readily, without opening the Calendar app. The app asks iOS and iPadOS to fetch events when you open it, when you come back from another app, from time to time while it is open, and after you create or change an event in the app (iOS and iPadOS decide whether and when to fetch).
> • The cloud button at the top of the screen and “Sync Now” (Settings › Sync) now always ask for events too, whatever the handwriting sync is doing (before, they sometimes did not ask, for example while handwriting was being sent).
> • The event editor now reads the event again before it saves or deletes, so an event deleted on another device is not written back with old details, once that change has reached this device.
> • The Terms of Service and the Privacy Policy will change on February 15, 2027 (Japan time). See “Changes to the Terms” in Settings › About, and the support page.
> • Update both your iPad and your iPhone to this version so events show up more readily on both. Your handwriting data does not change.

（行頭の記号は今の en-US の whatsnew の形「•」に合わせる。アプリは「the app」と呼ぶ【事実: 今の `docs/store/en-US/whatsnew.txt` は「the app」と書き、「Tegaki」とは書かない。en の名前は `name.txt` の 1 行目「Tegaki Calendar」】。ラベルの About・Sync・Sync Now は `Localizable.xcstrings` の en と同じ。）

### 7.3 審査メモ（要本人承認）

- 4,000 バイトまで（L-9 は UTF-8 のバイトを最後の改行を除いて数える）。今の 1.5 のメモは `wc -c` 3,999、L-9 3,998 で、ほぼ余りが無い。**3〜6 行目（What is new in 1.5）を下に替え、14 行目の「elapsed and sync times」を「elapsed, sync and event-fetch times, calendar kinds and counts」（D2 の事実の確かめで、記録にカレンダーの種類も書くので足した。L-9 3,999）に、28 行目の日本語の要約を替える**。下の形で L-9 **3,983** バイト【事実: 第 1 版で試しに組んで数えた 3,979 に、2 の「届いていれば」の直し（+4 バイト、`if it was deleted or moved on another device,` 45 → `if another device's deletion or move has arrived,` 49）を足した。D2 で W が組み直して数え直す】。

```text
What is new in 1.5.1
1. The app asks iOS to fetch calendar events on launch, on return to the foreground (again 5 s and 15 s later), about every 60 s while open (not in Low Power Mode or on a Mac) and 2 s after its own event edits; never in the background. The cloud button and Settings > Sync > Sync Now always ask too, whatever the handwriting sync state.
2. Before a save or delete in the event editor, the event is read again; if another device's deletion or move has arrived, "The event cannot be found" appears and nothing is written.
3. A one-time notice (also Settings > About > Changes to the Terms) says the Terms of Service and the Privacy Policy change on February 15, 2027, adding sections for an optional Google Calendar connection planned for a later version. This version has no Google sign-in or Google code and does not connect to Google. App Privacy stays "Data Not Collected".
```

日本語の要約（28 行目）:

> 予定を iOS に取りに行かせる時を増やした（起動・戻り・開いている間・自分の書き込みの後。裏ではしない）。雲のボタンと今すぐ同期は必ず頼む。編集の保存の前に読み直す。規約の改定のお知らせ（2027年2月15日施行、後の版の任意の Google 接続のため。この版は Google とつながない）。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。

- 審査メモの英語に Google の名前は出る（審査の人への説明。店の文ではない）。

### 7.4 SUPPORT（docs と Web。要本人承認）

- 置き場: `docs/SUPPORT.md`・`docs/SUPPORT.en.md`（D2 で `r151` へ）、Web の `app/support.html`・`app/en/support.html`（Web の枝 `r151-legal`、公開日に `release151 web`）。「最終更新」を書き替える。
- **お知らせ**（「## お知らせ」の一番上、Web の id `terms-2027-02`）:
  > 2026年12月XX日：**利用規約とプライバシーポリシーを、2027年2月15日（日本時間）に改定します。** 変わること: Google カレンダーにアプリから直接つなぐ機能（任意。この機能のある版のアプリでだけ使えます）を使うときの、Google のデータの扱いと決まりを書き足します。プライバシーポリシーには、予定の複製や長押しでの作成、iOS・iPadOS に予定の取得を頼むことなど、今の機能での予定の使い方も書き足します。変わらないこと: 開発者は情報を集めません。開発者のサーバーはありません。手書きは端末とあなたの iCloud だけに保存されます。つながなければ、今までと同じです。改定後の全文: [利用規約](terms-20270215.html)・[プライバシーポリシー](privacy-20270215.html)。主な変更箇所: （一覧。改定後の全文で字が変わる節。規約の確認ページの一覧と同じで、`release151 web` もその一覧を使う。T・P の行の見出しから作ると第 5 条が抜ける）。施行日以後も本アプリを使い続けた場合、改定後の利用規約に同意したものとします。同意できない場合は、サブスクリプションを解約し、本アプリの利用をやめてください（利用規約 第 11 条 第 3 項。解約しても、支払い済みの期間の終わりまではサブスクリプションが続きます）。お問い合わせ: （今の窓口）。
  - 「XX日」は公開日を `release151 web` が入れる。en は同じ中身。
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

- `docs/R1_5_1.md`（記録）、`docs/M7_PLAN.md`（1.5.1 の行・1.5 の §11.1 の残しを 1.7 以降へ・「1.6 は施行日の後」の行）、`docs/GLOSSARY` §11、`REVIEW` §25（アプリ）・§26（店と Web）、`PROPOSALS_1_5_1.md`、`locales.json`。
- 改定後の全文（新しいファイル）: `docs/TERMS_20270215.md`・`docs/TERMS_20270215.en.md`・`docs/PRIVACY_20270215.md`・`docs/PRIVACY_20270215.en.md`（ja が正本）。今の `docs/TERMS.md`・`docs/PRIVACY.md` は施行日まで中身を替えず、頭にお知らせの 1 行を足す（§7.6）。

### 7.6 規約とプライバシーポリシーの改定の文（全部 要本人承認。日本語が正本）

**決まり**:

- 利用規約 第 11 条（`docs/TERMS.md:103-107`）: 変更は「変更後の内容と施行日を、少なくとも施行日の 30 日前から、アプリ内の表示とサポートページで」知らせる。プライバシーポリシー §10（`docs/PRIVACY.md:81-83`）: 大きな変更は「施行前にアプリ内とサポートページで」知らせる。
- **施行日 E ＝ 2027年2月15日 0:00（日本時間）**（0k-21）。**公開日** ＝ 1.5.1 が日本の店で「配信中」になった日（段階的な公開はしない。§8.1 の段の T0（道具の写し）とは別の物）。SUPPORT のお知らせは公開日に出す。**公開日 ≤ 2027-01-15**（E の 31 日前）でなければならない。
- 改定後の全文は、日付つきの新しいページ（Web: `app/terms-20270215.html`・`app/privacy-20270215.html`・`app/en/` の 2 つ。repo: `docs/TERMS_20270215*.md`・`docs/PRIVACY_20270215*.md`）。審査の前に Web に置く（どこからもつながない。1.5.1 のシートだけが開く）。**置くのは、本人の「規約の改定はこの内容でよい」と、§0.4 の問い 2・問い 3 の「はい」がそろった後だけ**（問い 3 にだけ答えが無ければ、「1.5.1 を審査に提出して良い」の後・提出の前。0k-38）。
- 今のページ（`terms.html`・`privacy.html`・`support.html`、ja・en）は E まで中身を替えず、公開日に頭に 1 行を足す。E の日に、`terms.html`・`privacy.html` の中身を改定後の字に入れ替え、日付つきのページは残す。SUPPORT のお知らせに「2027年2月15日：改定しました」の行を足す（0k-22）。入れ替えは守りの後だけ（§8.4 の 6）。
- **今のプライバシーポリシーの小さな直し（公開日に）**: §3「何に使うか」（`docs/PRIVACY.md:38-41`）は、1.5 の公開から 1.5 の働き（予定の複製・長押しや「＋予定」での作成）を書いていない（0i-34）。P-5 のうち **Google でない所**（予定の複製、手書きからでない予定の作成、iOS・iPadOS に予定の取得を頼むこと）は、§10（:83「小さな文言の修正は…「最終更新」を更新するだけ」）の小さな直しとして、公開日に今の `privacy.html`（ja・en）にも入れ、「最終更新」を替える（Apple 5.1.1(i) はポリシーが正しいことを求める）。字は規約の確認ページで見せ、「規約の改定はこの内容でよい」に含める。**リードの決め（2026-12-09、第 3 版）**: 「手書きを書き出す」の PDF（開いているページの予定が入り、利用者が選んだ先へ送れる）の例外も、今のプライバシーポリシーの要約・「何をしないか」・付録 B の 2 行に小さな直しとして入れる（1.0 からの書き漏れ。今の利用者に正しくないため、Apple 5.1.1(i)）。字は `docs/legal151/SMALL_FIX_NOW.md`（改定後の全文の PDF の字と同じ言い回し）で、規約の確認ページで見せ、「規約の改定はこの内容でよい」に含める。
- **1.5.1 が取り下げられた・出なかった時の日付つきのページ**: 公開日が来ないまま 2027-01-15 を過ぎたら、日付つきのページ 4 つは本人の言葉の後に Web から外す（外すまでは、どこからもつながないページとして残る。改定は施行しない）。施行日を替える時は下の「施行日を替える時」。
- 番号は今の節の番号を動かさない（新しい項は「第 3 条 第 5 項」と「3 の 2」）。

**今のページの頭の 1 行（公開日から E の日の入れ替えまで）**。E を過ぎて入れ替えが遅れても嘘にならない形（入れ替えは月曜 0:00 JST で、作業の場と使用量の都合で遅れうる）:

- 利用規約 ja: 「**お知らせ**：2027年2月15日（日本時間）から、改定後の利用規約（[全文](terms-20270215.html)）が適用されます。」 ／ en: "**Notice**: From February 15, 2027 (Japan time), the new Terms of Service apply ([full text](terms-20270215.html))."
- プライバシーポリシー ja: 「**お知らせ**：2027年2月15日（日本時間）から、改定後のプライバシーポリシー（[全文](privacy-20270215.html)）が適用されます。」 ／ en: "**Notice**: From February 15, 2027 (Japan time), the new Privacy Policy applies ([full text](privacy-20270215.html))."
- この頭の行を審査の前に今のページへ足す案（更新しない古い版の端末にも、設定の「利用規約」から届く道を長くする）は採らない: 公開日から E まで 31 日以上載るので足し分が小さく、施行日を替える時に書き直しが増える（§13.1）。

**改定後のページの頭（E の日の入れ替えまで）**: 「これは、2027年2月15日（日本時間）から適用される、改定後の利用規約です。2027年2月14日までは、[改定前の利用規約](terms.html)が適用されます。」（プライバシーポリシーも同じ形）。E の日の入れ替えの後: 「この版は 2027年2月15日から適用されています。」

**施行日を替える時**（0k-21。2027-03-01 へ）: 日付は字だけでなく名前にも入っている。替える物は全部: 定数 `TermsNotice.effective`・見た印の鍵（`termsNotice20270301Seen`。前の鍵は読まない）・ページの名前（`terms-20270301.html` ほか 4 つ。前の 0215 の 4 つは本人の言葉の後に外すか、新しいページへの 1 行だけにする）・docs の名前（`docs/TERMS_20270301*.md` ほか）・T-1・T-10・P-1 の字・お知らせの字（アプリの 9 キーは日付が `%@` なので定数だけ。SUPPORT・頭の行）・新機能の文 16 か国・審査メモ・X3。定数・鍵・字・X3 は 1 つの commit で。字が替わるので、規約の確認ページを作り直し、**「規約の改定はこの内容でよい」をもう一度**いただく（日付だけの確かめでは足りない）。

**利用規約の変わる所（T-1〜T-10）**:

| # | 場所（今の行） | 改定後の字（ja） |
| --- | --- | --- |
| T-1 | 「最終更新」の行（:7） | 「最終更新：2026年12月XX日（公表）　施行日：2027年2月15日（改定前の版の施行日：本アプリの App Store 公開日）」。審査の前に置く版では「（公表）」の部分を書かず「施行日：2027年2月15日」だけにし、公開日に `release151 web` が「2026年12月XX日（公表）」を入れる |
| T-2 | 要約（:3）の最後 | 「この機能のある版のアプリでは、あなたが選んだときだけ、Google カレンダーに直接つなぐこともできます（任意。そのときも、Google のデータは開発者に届きません）。」を足す |
| T-3 | 第 3 条 第 2 項（:27）の最後 | 「第 5 項の接続をしたときは、つないだ Google カレンダーの予定も表示し、作成・変更・削除できます。」を足す |
| T-4 | 第 3 条 第 5 項（新） | 「5. **Google カレンダーとの接続（任意）**：この機能のある版のアプリでは、設定から、あなたの Google アカウントの Google カレンダーにアプリから直接つなげます。」と、次の点: ・使うかどうかは任意です。・つなぐと、アプリは Google のサーバーと直接やりとりし、あなたの操作に応じて予定を読み、作成・変更・削除します。その変更は、あなたのほかの端末や、そのカレンダーを共有している人・予定の出席者にも届くことがあります。・接続は端末ごとです。Google のサービスには Google の利用規約が適用されます。・通信できないとき、Google が混み合っているとき、Google がアプリの利用を制限したときは、読み書きできないことがあります。・閲覧専用の間は、予定の作成・変更・削除はできません。・接続は、アプリの設定か、Google アカウントの設定でいつでも外せます。扱うデータはプライバシーポリシー「3 の 2」のとおりです。 |
| T-5 | 第 3 条の後の段落（:31） | 「本アプリは、端末の設定アプリで追加したアカウント（iCloud・Google など）の予定を、iOS・iPadOS が同期したものとして表示します。第 5 項の接続をしたときは、その Google カレンダーと直接やりとりします。**第 5 項の接続をしない限り、本アプリは Google のサーバーと直接やりとりしません。**」に替える |
| T-6 | 第 4 条（:35-36） | 第 1 項の後に「第 3 条 第 5 項の接続は、あなた自身の Google アカウントで行い、開発者のアカウントは使いません。」、第 2 項の後に「接続のための情報（Google が発行する鍵）と Google の予定の控えは、その端末の中にだけ保存され（iCloud には送りません）、開発者は受け取りません。」を足す |
| T-7 | 第 7 条 第 2 項（:73） | 「iOS・iPadOS を通じた Google カレンダーの同期」の後に「と、第 3 条 第 5 項の接続で使う Google のしくみ（Google の API と、Google によるアプリの審査）」を足す |
| T-8 | 第 8 条 第 4 項（:82） | 「Google カレンダーに直接つないで作った予定も、Google カレンダーの予定として残ります。」を足す |
| T-9 | 第 9 条 第 4 項の 1 点目（:90） | 「Google の障害・仕様変更・サービス終了」の後に「（Google が第 3 条 第 5 項の接続を止めたり制限したりすることを含みます）」を足す |
| T-10 | 付則（:126） | 「- この規約は、本アプリの App Store 公開日に施行します。」の後に「- 2027年2月15日の改定（第 3 条 第 5 項の追加ほか）は、2027年2月15日に施行します。」 |

**プライバシーポリシーの変わる所（P-1〜P-11）**:

| # | 場所（今の行） | 改定後の字（ja、要点） |
| --- | --- | --- |
| P-1 | 「最終更新」（:7） | 「最終更新：2026年12月XX日（公表）　施行日：2027年2月15日」（T-1 と同じく、公表の日は公開日に入れる） |
| P-2 | 頭の要約（:3）。**一部だけ替える**（Apple の料金とサポートのメールの文は残す） | 「予定は端末の「カレンダー」から読み書きしますが、そのデータがアプリの外に送られることはありません。」を、「予定は端末の「カレンダー」から読み書きし、そのデータをアプリの外に送ることはありません。**Google カレンダーに直接つなぐ機能（任意。この機能のある版のアプリでだけ使えます）を使うときは、つないだ Google カレンダーの予定を、あなたの端末と Google の間だけでやりとりし、開発者には届きません（3 の 2）。**」に替える。「開発者のサーバーはなく、アカウント登録もなく」は「開発者のサーバーはなく、開発者のアカウントの登録もなく」に替える。ほかの文（手書きの保存場所・料金は Apple・サポートのメール）はそのまま |
| P-3 | §1（:14・:18） | :14「アプリが通信する相手は、Apple の iCloud（あなた自身の保存領域）と、Apple の App Store（購入の確認と、第 7 節の年齢の区分）だけです。」の後に「Google カレンダーに直接つないだときは、Google（ログインと Google カレンダーのサーバー）とも、あなたの端末から直接通信します（3 の 2）。」を足す。:18「アカウント登録やログインはありません。」は「開発者のアカウントの登録やログインはありません（Google カレンダーに直接つなぐときは、Google のページで Google アカウントにログインします。パスワードはアプリに渡りません。3 の 2）。」に替える。:13「集める情報はありません」の節の頭に「Google カレンダーにつないだときも同じです（3 の 2）。」を足す |
| P-4 | §2 の表 | 3 行を足す: ①接続の鍵（Google が発行するトークン）と、どのアカウントにつないだかの印 → その端末のキーチェーン ②Google の予定とカレンダーの一覧の控え → その端末の中（iCloud には送らない） ③接続の設定 → その端末の中。どれも開発者は見られない |
| P-5 | §3「何に使うか」（:38-41）・「何をしないか」（:42）・「Google カレンダーについて」（:43）・「許可の取り消し」（:44） | 「何に使うか」に、予定の複製、手書きからでない予定の作成（長押し・「＋予定」）、iOS・iPadOS に予定の取得を頼むこと を足す（1.5 の宿題 0i-34。この Google でない所は公開日に今のページにも小さな直しとして入れる、上の決まり）。「何をしないか」は「**この許可で読む端末のカレンダーの予定の中身を、端末の外（開発者・Google・そのほかのだれにも）へ送りません**（Google カレンダーに直接つないだときの扱いは 3 の 2）。あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません。」（P-7・T-4 と食い違わない形。iCloud などの予定を Google へ送らないことは GOOGLE_SYNC_STUDY §8.1 と同じ）。「Google カレンダーについて」は「端末の設定で追加した Google アカウントの予定は、iOS・iPadOS が同期した物を読みます。アプリから直接つなぐときは 3 の 2 のとおりです」に替える。「許可の取り消し」の最後に「（Google カレンダーに直接つないだ予定の表示は、この許可とは別です。3 の 2）」を足す |
| P-6 | 「3 の 2. Google カレンダーとの接続（任意）」（新。§3 と §4 の間） | 下の 11 点 |
| P-7 | §6（第三者への提供） | 「Google カレンダーにつないだときは、あなたの操作に応じて、あなたの予定を Google へ送ります（あなた自身のアカウントへの保存で、第三者への提供ではありません）」を足す |
| P-8 | §9（データの削除、:76-79） | 「接続を外すと、その端末の鍵と Google の予定の控えを消します。Google 側の許可は Google アカウントの設定でも取り消せます」を足す。:77「アプリを削除すると、端末内のデータは消えます。」の後に「ただし Google カレンダーにつないでいたときは、接続の鍵がキーチェーンに残ることがあり、Google アカウントの「サードパーティのアプリとサービス」にも本アプリが残ります。アプリを削除する前に設定で接続を外すか、削除の後に Google アカウントの設定で本アプリの許可を取り消してください（3 の 2 の 9）。」を足す（GOOGLE_SYNC_STUDY §4.3） |
| P-9 | §13（EU ほか） | Google のデータの移転について 1 点（Google のサービスには Google のプライバシーポリシーが適用されること） |
| P-10 | 付録 A（Web 版との違い） | 「アプリも、この機能のある版では Google カレンダーに直接つなげます（任意）。Web 版と違い、開発者のサーバーは通りません」に書き直す |
| P-11 | 付録 B（App Privacy の回答案、:120-129） | 「データの収集なし」のまま。Google の接続でも開発者は集めないことを足す。:127 の考え方と :128 の審査の説明文（案）「…端末外へ送信しません。」に「（Google カレンダーに直接つないだときは、その Google カレンダーの予定を利用者の端末と Google の間でだけやりとりし、開発者には届きません。端末のカレンダーの予定を Google へ送ることはありません）」を添える。許可の説明（:129）は替えない（EventKit の予定は外へ送らないので、今も正しい） |

- P-2〜P-11 で、つないだ人に嘘になる今の文を残さないため、W は D2 で `docs/PRIVACY.md` の全部の行を読み、`GOOGLE_SYNC_STUDY.md` §8.1 の表の行（:3・:14・:17・:18・:22-28・:42・:43・:44・:61-62・:78・:83・:114・:120-129）のどれにも、改定後の字か「替えない」とそのわけを書く（en も同じ）。

**P-6「3 の 2. Google カレンダーとの接続（任意）」の 11 点**（ja の要点。全文は D2 で W が書き、規約の確認ページで見せる）:

1. つなぎ方: 設定から、iOS の安全なログインの画面（Google のページ）を開きます。パスワードは Google のページにだけ入力し、アプリは受け取りません。
2. 許可の範囲: Google カレンダーの予定の読み書き（`calendar.events`）と、カレンダーの一覧の読み取り（`calendar.calendarlist.readonly`）の 2 つ（両方が要ります）。名前・メールアドレス・プロフィールの許可は求めません。
3. 読むもの: カレンダーの一覧（メインのカレンダーの ID は、多くの場合メールアドレスです）、予定の題・時刻・場所・メモ・繰り返し・出席者などの項目。
4. 使い道: 画面に出す。あなたが変えた所を保存する（表示しない項目も消さずに残す）。変えてよい予定かを確かめる。iOS が同期した同じ予定と重ならないよう、端末の中で見分ける。どのアカウントにつないでいるかを出し、アカウントの切り替えに気づく。
5. 書き込みは、あなたの操作（作成・移動・時間の変更・複製・削除・取り消し）のときだけです。
6. 保存: 鍵は端末のキーチェーン、予定の控えは端末の中。端末ごとで、iCloud には送りません。接続を外したとき・アカウントを替えたときに消します。
7. 開発者には何も届きません。手書きや、Google 以外の予定を Google へ送ることはありません。
8. 広告・分析・AI の学習・信用の判断には使わず、売りません。
9. 外し方: アプリの設定で外す。Google アカウントの設定（<https://support.google.com/accounts/answer/13533235>）でも、アプリの許可を取り消せます。
10. Google の決まり: 「The use of information received from Google Workspace scopes will adhere to the [Google User Data Policy](https://developers.google.com/terms/api-services-user-data-policy), including the [Limited Use requirements](https://developers.google.com/workspace/workspace-api-user-data-developer-policy).」（Google が求める英語の文をそのまま置き、日本語の訳を添える: 「Google Workspace のスコープで受け取った情報の利用は、Google API サービスのユーザーデータに関するポリシー（限定使用の要件を含む）に従います。」）
11. Google のプライバシーポリシー: <https://policies.google.com/privacy>。（商標の行は、Google のブランドの決まりを確かめてから足すか決める【未確認】。）

- en の全文は D2 で W が ja から作り、R が逆翻訳で読む（ja が正本、en は参考訳と書く今の形）。
- 法律の判断はしていない（§12.1）。とくに「施行日以後の利用で同意」の形と、1.5.1 を入れていない端末への知らせ方が第 11 条の「アプリ内の表示」に足りるかは、法律の専門の人に見てもらっていない。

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
| D1 | 12/10〜12/13 | 作り（Y・S・U・Z・X）。役の枝 `r151-w-<役>` をまとめの枝 `r151-w-all` に `--no-ff` で集め（役ごとの速い道は省いてよい。1.5 の §14.18）、`r151-w-all` の速い道が全部緑になってから `r151` へ **1 回だけ** push ＝ D1 の通しの run（§6.2）。U の枝（X3 が `docs/TERMS_20270215.md`・`docs/SUPPORT.md` の日付の字を読む）と**同じ時に**、W が改定後の全文の下書き（施行日の字だけでも）と SUPPORT の日付の行を `r151-w-all` に入れる（入れないと X3 で速い道が赤になる） | `r151-w-all` の速い道の緑、D1 の通しの run の緑（揺れの決まりの範囲で）、凍結 200、§2 の画面の字の守り（ソースの字を読むテストの数が D0 と同じ）、新しいテストが §5.4 の数（59） |
| D1c | 12/12〜12/13（D1 の通しの run が終わってから） | 変異（`r151-q-m1`。§5.7 の手順 (1)〜(4) で表を決めてから）、Duo（dispatch。見込みを読む） | 変異の表とちょうど同じ、Duo 強い差 0 |
| D2 | 12/11〜12/13 | 文（訳・逆翻訳・SUPPORT・審査メモ・新機能の文）。**規約の確認ページを早めに**（0k-25。問い 2・問い 3 を載せる）→ 本人の「規約の改定はこの内容でよい」と問い 2・問い 3 の「はい」の後に、Web の日付つきのページ（4 つ）だけ | L-9 ≤ 4,000、店の文に Emoji=Yes の字 0（`whatsnew151` が全部を拒む。§7.2）、16 か国、「規約の改定はこの内容でよい」、Web に出したなら 4 つのページが 200 |
| V | 12/12 夜〜12/13 | **V の宣言（§5.6 の数）を run の前に `docs/R1_5_1.md` へ commit**（`[skip ci]` の記録の commit）→ `r151` の通しの run → 緑の後に、同じ commit で Duo（duo.yml を dispatch、job=shots） | 宣言どおり。**Duo も** DuoLayoutUITests 5（4＋飛ばし 1）・写真 16 が 47537468834 と強い差 0（決め 8 のガラスの縁を除く）。通しの run と Duo がそろって V ○ で、その後にタグ `r151-v-<commit>` |
| D3 | 12/13〜12/14 | TestFlight（ビルド 37 以上）、確認ページ、本人の確かめ表（§9） | 日付つきのページ 4 つが 200（行 2 のため。まだ Web に無ければ D3 を渡さない）、表が全部 ○（— の許される行のほか、行 4〜8 の「△（iOS）」は §9 の決まりのとき）、「この内容で入れてよい」 |
| D4 | 12/14〜12/16 | 審査へ提出（§8.4） | D4 の関門 1〜8 |
| D5 | 審査が通った日 | 公開と後片付け（§8.4） | 日本の店で 1.5.1 が配信中、**公開日**の記録 |
| E | 2027-02-15 | Web の利用規約・プライバシーポリシーの入れ替え（§8.4 の 6 の守りの後だけ） | 守りの dry-run の出力が記録にある、入れ替えの後のページを読む |

- 12/18 までに D4 ができなければ、1/5 ごろに提出、1/6〜1/8 ごろ公開。**D4 の日が 2027-01-08 を過ぎる見込みになったら、または 1/8 までに出しても 2027-01-15 までに審査が通る見込みが無くなったら、施行日を 2027-03-01 に替える**（0k-21。§7.6 の「施行日を替える時」の全部の物を 1 つの commit で替え、規約の確認ページを作り直して「規約の改定はこの内容でよい」をもう一度いただく。§8.5）。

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

### 8.2 規模

- 新しい Swift は 1,000〜1,400 行、テストは 1,200〜1,600 行の見込み【推定】。画面の替えは字の少ない所（1〜3 行ずつ）が 10 か所ほど。文は 9 キー × 10 言語、新機能の文 5 点 × 16 か国、SUPPORT 4 か所 × 2 言語 × 2（docs・Web）、規約の全文 2 × 2 言語。
- 1.4.5 の約 1.1〜1.4 倍【推定: 段取りの地図】。

### 8.3 役

| 役 | すること | 枝 |
| --- | --- | --- |
| C | CI（痩せ・配線・凍結の表・版・J-4・数の宣言・写真の段）、S0'、run の読み | `r151-w-diet`・`r151` |
| Y | `EventFetchPacer`・`EventFetchLog`・`EventSourceCensus`・`SyncTimeLog`・`EventRefresh`・`CloudKitDatabase` の時間・`AppDelegate` | `r151-w-y` |
| S | O6（`EventSheetCheck`・`EventStoreModel` の 2 行） | `r151-w-s` |
| Z | InkTrace 256 と DATA_1_1 の 7 行目 | `r151-w-z` |
| U | 画面の配線（`CalendarRootScreen`・`SettingsScreen`）、O4、お知らせ（`TermsNotice`）、UI テスト | `r151-w-u` |
| A | 店の道具（`asc151` ほか）、Connect（読む・本人の言葉の後に書く） | scratchpad |
| X | 訳（アプリの 9 キー × 8 言語、新機能の文、SUPPORT の en） | `r151-w-x` |
| R | 逆翻訳（REVIEW §25・§26）、文の見直し | — |
| W | 規約の全文、SUPPORT、Web（`r151-legal`） | `r151-w-x`・Web `r151-legal` |
| リード | 見直し・取り込み・本人とのやりとり・記録の確かめ | — |

### 8.4 出し方

**道具の写し**（T0。1.5 の D5 の記録が済むまで古い道具は 1 字も替えない）: `asc15` から `base151`・`ver151`・`enter151`・`submit151`・`release151`・`whatsnew151`・`photos151`・`read_build151`・`web151_support`・`asc.py`（401 の読み直しつき）・`age151.json`（32 鍵）、`test/run_all151.sh`、`confirm151/build_page151.py`、`d4watch151`（15 分ごと、GET だけ）、`web151`。設定: `VS, PREV = '1.5.1', '1.5'`、`MIN_BUILD = 37`、ビルド 36（f041918b-…）・35・34・33・32 を拒む、`PREV_BUILD = 36`、**1.5 の版 8dc12a36・appInfo 4156b4b9・提出 4034d661** と 1.4.5 より前の物には書かない（偽の Connect の試験で名前で確かめる。§8.1 の T0）、承認の commit の守りは §6.5（`r151-v-<確かめた commit>` の子孫・§9 の 19 行と契約の版・2bbcdfb と V より前を拒む）、`IOS_BRANCH = 'r151'`。`photos151` は撮り直さず今の 1.5 の写真と比べるだけ。

- **Web の枝 `r151-legal` の順**: 1.5 の D5 の `release15 web`（1.5 の SUPPORT を Web main へ）を**先に**済ませ、その後の Web main の上に `r151-legal` を作る（作り直す）。1.5 の公開より前に日付つきのページを出すことになった時（D2 が先に来た時）は、`r151-legal` を今の Web main（3cdb27c）の上に作り、日付つきのページ 4 つだけを Web main へ入れ、1.5 の `release15 web` の後に `r151-legal` をその上へ作り直す（1.5 の Web の文 c1adce2 は本人に見ていただいた形のまま替えない）。
- **`release151` の守り**（新しい）: 公開（`release`）の前に、今日（日本時間）から E まで 31 日以上（今日 ≤ 2027-01-15）を確かめ、足りなければ公開しない（§8.5 の「審査の遅れ」）。公開日を `docs/R1_5_1.md` と道具の記録に書く。
- **`web151_effective` の守り**（新しい。E の日の入れ替え）: `apply` の前に、(1) 公開日の記録がある、(2) 公開日 ≤ 2027-01-15（E の 31 日前）、(3) Connect で 1.5.1 が READY_FOR_SALE、の 3 つを確かめる。どれかが欠ければ**止めて本人に聞く**（入れ替えない）。`dry-run` の出力（入れ替える 4 つのページの差と、守りの 3 つの答え）を `docs/R1_5_1.md` に残してから `apply`。

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | W・リード | 規約の確認ページ（§6.5。§0.4 の問い 2・問い 3 を載せる）を本人へ | 「**規約の改定はこの内容でよい**」と、問い 2・問い 3 の答え |
| 2 | W | **言葉と問い 2・問い 3 の「はい」がそろった後に**、Web の `r151-legal` の日付つきのページ（4 つ）だけを Web main へ（どこからもつながない）。200 で開くことを確かめる。そろわない間は Web に何も出さない。問い 3 にだけ答えが無ければ、順 4 の「1.5.1 を審査に提出して良い」の後・`submit` の前に出す（その時にページの URL をもう一度示す） | 1 の言葉と、問い 2・問い 3 の「はい」 |
| 3 | C・リード | V ○（Duo を含む）→ タグ `r151-v-<commit>` → testflight.yml → ビルド 37 以上が VALID → 確認ページ（§6.5）と確かめ表（§9）を本人へ | 確かめ表の答え |
| 4a | A | `ver151 ready`（読むだけ） | なし |
| 4b | A | `ver151 create`（Connect に 1.5.1 の版を作る。1.5 が READY_FOR_SALE の後） | 「**1.5.1 を審査に提出して良い**」 |
| 4c | A | `enter151 plan` → `apply` → `verify`（16 か国の新機能の文・審査メモ・ビルド） | 「**この内容で入れてよい**」と承認の commit（§6.5 の守り） |
| 4d | A | `submit151 check`（READY）→ `submit`（手動公開）→ `d4watch151` | 「**1.5.1 を審査に提出して良い**」 |
| 5 | A・W・C・リード | 審査が通ったら: `release151`（31 日の守り）→ `release151 web`（SUPPORT のお知らせ（XX 日＝今日）・今のページの頭の 1 行・今のプライバシーポリシーの小さな直し（§7.6。**入れる物は `docs/legal151/SMALL_FIX_NOW.md` の全部**: 「最終更新」（§1.1・§2.1）、P-5 の Google でない所の 3 点（§1.2・§2.2）、「手書きを書き出す」の PDF の例外の 4 行（§1.3〜§1.5・§2.3〜§2.5。ja :3・:42・:127・:128、en :7・:46・:131・:132）。Web の行は §3（Web main が 3cdb27c から動いていれば読み直す）。同じ日に repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` にも）・「最終更新」）→ `release` → `r151` を main へ `--no-ff` → main の CI（同じコードの run で代えてよい）→ 日本の店で 1.5.1 を確かめて **公開日を記録** → お手元の 2 フォルダを ff → `docs/R1_5_1.md` と `M7_PLAN` に公開日・E を書き、「1.6 は E の後」を 1.6 の関門にする。E の日の入れ替えを Things に置く | 「**1.5.1 を公開して良い**」「**まとめて良い**」 |
| 6 | W | 2027-02-15: `web151_effective` の守りと `dry-run` の後に `apply` で `terms.html`・`privacy.html`（ja・en）を改定後の字に入れ替え、SUPPORT に「改定しました」の行 | （1 に含む。ただし守りのどれかが欠ければ止めて聞く） |

**D4 の関門**:

1. 1.5 が READY_FOR_SALE で、main を `r151` へ取り込み済み（§1.1）。
2. 確かめた commit とビルドのコードの差が空（`git diff r151-v-<commit> <ビルドの commit> -- Sources TegakiKit Tests tools .github project.yml`）。
3. T0' の偽のテストが緑（1.5 の公開の後の値で R15・WEB_LIVE15 を埋めて回し直す。§8.1 の T0' の行）。
4. 確かめ表が全部 ○（行 11 の Google は「—」か「△」、行 18 の Duo は「—」でよい。行 4〜8 の「△（iOS）」は §9 の決まりのとき）。
5. **施行日の守り（G-E）**: 今日が 2027-01-08 以前（審査に 7 日見て公開日 ≤ 2027-01-15）。過ぎていれば施行日を替えてから（0k-21）。
6. EU の製造物責任の読み直しを記録した（§1.5）。
7. 「1.5.1 を審査に提出して良い」（問い 2 に別の答えが無ければ、この言葉を問い 2 の「はい」と受け取る。§0.4）。
8. 日付つきのページ 4 つが Web にあり 200（審査の人がお知らせの画面から開くため）。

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
| 規約の文に本人の直し | 直して規約の確認ページを作り直し、言葉をもう一度 |
| D4 が 2027-01-08 を過ぎる | 施行日を 2027-03-01 に（0k-21。§7.6 の「施行日を替える時」の全部） |
| 1/8 までに提出したが、2027-01-15 までに審査が通らない（`release151` の 31 日の守りが公開を拒む。ビルドには E ＝ 2/15 が入っている） | (1) 開発者の取り下げ（Connect で 1.5.1 を審査から外す。本人の言葉「1.5.1 を取り下げて良い」の後）。(2) 施行日を 2027-03-01 に替える（§7.6 の「施行日を替える時」の全部を 1 つの commit で。定数・鍵・字・X3）。(3) V からやり直す（新しいタグ・新しいビルド）。(4) 規約の確認ページを作り直して「規約の改定はこの内容でよい」をもう一度、確かめ表は行 1〜3（お知らせ）と行 1 をやり直し。(5) 本人の「この内容で入れてよい」「1.5.1 を審査に提出して良い」をもう一度いただいて出し直す。公開日 ≤ 2027-01-29 |
| `release151 web` で Web を出したが `release151 release` が止まった（同じ日に公開できない）、または夜遅くで web を押せない | `release151 web` は 23:00 JST 以降は押さない（最後の日 2027-01-15 は 22:00 以降。道具の `web_late_problem`）。web を押した後に release が止まった時は、次のどちらか 1 つ（道具が `REMEDY_85` として出す）: (1) 後の日に `release151 check`・`release151 release` に `--notice-day <ページの告知の日>` を付けて出す（リードが決め、`docs/R1_5_1.md` に書く。道具の記録 `release151.date.json` に notice_day が残る）。(2) 公開日の commit の 10 のファイルを Web main で元に戻す（本人の言葉の後に、手で戻しを push）。どちらでも、公開の日でない日をページに残さない。31 日の守り（2027-01-15）を過ぎるなら上の行（施行日を 2027-03-01 に） |
| V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を替えた（直してビルドを作り直す時を含む） | V をやり直す（宣言の commit → 通しの run → Duo → 新しいタグ `r151-v-<commit>`）→ 新しいビルド → 確認ページを作り直す（写真は新しい確かめた commit と同じコードの物だけ）→ 下の表の行をやり直していただく |
| 落とし所（遅れ） | 既定は何も切らない。切るならこの順で、リードが決めて記録する: ① お知らせの写真（0k-29）② Google の形の数（範囲 5）③ 記録の項目 11・12（戻りの分け・段の変わり目）。範囲 1・2・7・O6 は切らない（0k-36） |

**やり直してもらう確かめ表の行**（§9）:

| 替えた所 | やり直す行 |
| --- | --- |
| どれでも | 1 |
| 頼む時機・門・☁・「今すぐ同期」 | 4〜8・11・15・16・17 |
| お知らせ | 2・3 |
| O4 | 9 |
| O6・保存の道・EventKit の書き込み | **全部** |
| 記録・InkTrace | 1・12・17 |
| 画面の配線（`CalendarRootScreen`） | 2〜8・10・12〜14 |

### 8.6 取り込み

- `r151-w-<役>` → `r151-w-all`: リードが `--no-ff`。`r151-w-all` → `r151`: 速い道が全部緑になってから 1 回（§6.2 の D1 の取り込みの順）。
- main → `r151`: 1.5 の D5 の後に `--no-ff`。
- `r151` → main: 1.5.1 の D5 で `--no-ff`（「まとめて良い」の後）。
- Web: `r151-legal` の日付つきのページだけを、「規約の改定はこの内容でよい」と §0.4 の問い 2・問い 3 の「はい」の後に Web main へ（審査の前。§8.4 の順 2。枝の順は §8.4 の「Web の枝 `r151-legal` の順」）。SUPPORT・頭の行・今のプライバシーポリシーの小さな直しは D5（公開日）に。E の日の入れ替えは E の日に、守りの後だけ。

---

## 9. 本人の確かめ表（TestFlight 1.5.1）

**対象の版: 1.5.1（TestFlight のビルド 37 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。**上から順に**試して、○ か × を付けてください（前の行の終わりの形が、次の行の始まりになるように並べました）。× のときは画面の写真を送ってください。「長くて」の欄の時間を過ぎても出ないときは、その行をもう一度だけ試し、2 回とも過ぎたら × にしてください。

**準備**:

- iPad Pro 13 と iPhone 18 Pro Max に、TestFlight で 1.5.1 を入れてください。2 台とも同じ Apple アカウントで、Wi‑Fi につなぎ、低電力モードと省データモードはオフにしてください。iPad は、てがきカレンダーを**画面いっぱい**にして使ってください（ほかのアプリと並べたり、ステージマネージャの小さな窓にしたりしないでください。並べていると、見えていても取りに行かせる働きが止まることがあります）。
- **お知らせの行は、行 2・3 まで押さずに残しておいてください**（開いて見るだけなら構いません）。
- 2 台とも、設定 › 画面表示と明るさ › 自動ロック を「なし」にしてください（行 19 で元に戻します）。
- **試しのカレンダーを作り直してください**（1.5 の確かめの最後に消したため）: iPhone の「カレンダー」のアプリで、下の「カレンダー」→「カレンダーを追加」→「カレンダーを追加」で、**iCloud** の新しいカレンダー「**てがきテスト**」を作ります（だれとも共有しないでください）。試しの予定は全部このカレンダーに作り、行 19 でカレンダーごと消します。
- 試しの週は **2027 年 6 月 9 日（水）を含む週**（「準備の週」）、「準備の日」は 6 月 9 日です（1.5 と同じ）。2 台とも、週のページで準備の週を開いておいてください。
- **行 4〜8 の間は「カレンダー」のアプリを開かないでください**（開くと iOS が予定を取りに行き、てがきカレンダーの働きが見えなくなります）。行 4 の後は、行 17 まで、てがきカレンダーを上へはらって終わらせないでください。
- （この準備の字は、確認ページの最初の画面にも同じ字で書きます。）

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | 2 台とも | 設定 › 情報 で「バージョン」を見る | 1.5.1（Claude が知らせた番号） | — |
| 2 | iPad Pro 13 | 紙の上のお知らせの行を見て「内容を見る」を押す。出た画面で「改定後の利用規約」を押す。ページを見たら、てがきカレンダーに戻り「閉じる」。設定 › 情報 の「規約の改定のお知らせ」を押し、出た画面を「閉じる」。設定を閉じ、てがきカレンダーを上へはらって終わらせ、もう一度開く | 行に「2027年2月15日（日本時間）に、利用規約とプライバシーポリシーを改定します。」。画面に改定のあらましと 2 つのボタン。ページの頭に「これは 2027年2月15日（日本時間）に施行する、改定後の利用規約です」。設定の行の右に「2027年2月15日から」。開き直すと紙の上の行は出ない | — |
| 3 | iPhone | 紙の上のお知らせの行の × を押す。てがきカレンダーを上へはらって終わらせ、もう一度開く。設定 › 情報 を見る | × で行が消え、紙が 1 行分上がる。開き直しても行は出ない。設定 › 情報 に「規約の改定のお知らせ」がある | — |
| 4 | iPad で作る・iPhone で見る | iPhone のてがきカレンダーを上へはらって終わらせる。iPad の「＋予定」で、6 月 10 日（木）13:00〜14:00 に「テスト5」を「てがきテスト」に作る。30 秒待って、iPhone でてがきカレンダーを開き、準備の週を見る。**雲のボタンは押さない** | 雲のボタンを押さずに「テスト5」が出る（たいてい 30 秒ほど） | 2 分（出なければ ×。その後に雲のボタンを押して出たかを書き添えてください） |
| 5 | iPad で動かす・iPhone で見る | iPhone はホーム画面に戻る（てがきカレンダーは終わらせない）。iPad で「テスト5」を指で長押しし、15:00 へ動かして離す。10 秒待って、iPhone でてがきカレンダーに戻る | 雲のボタンを押さずに 15:00〜16:00 になる（たいてい 20 秒ほど） | 2 分 |
| 6 | iPhone で作る・iPad で見る | iPad は準備の週を開いたまま、Apple Pencil で 6 月 11 日の何も無い所に、ゆっくり字を書き続ける（30 秒ほど）。その間に、iPhone の「＋予定」で 6 月 10 日 17:00〜18:00 に「テスト6」を「てがきテスト」に作る | iPad に「テスト6」が出る。書いている線が途切れたり、飛んだり、消えたりしない | 2 分 |
| 7 | iPhone で消す・iPad で見る | iPhone で「テスト6」を長押しして離し、「削除」→ 確かめの「削除」。すぐに iPad で紙に線を 1 本書き、ペンを離して 1 秒以内に画面の上の雲のボタンを押す | iPad で「テスト6」が消える（たいてい 10 秒ほど）。書いた線は残る | 1 分 |
| 8 | iPhone で動かす・iPad で見る | iPhone で「テスト5」を指で 16:00 へ動かす。iPad で 設定 › 同期 の「今すぐ同期」を押し、設定を閉じる | iPad で「テスト5」が 16:00〜17:00 になる（「今すぐ同期」が手書きの同期のできない時にも押せることは、自動の確かめで見ています） | 1 分 |
| 9 | 2 台とも | 設定 › 同期 の欄の下の説明を見る | 「予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。…」の一文が、切れずに出ている | — |
| 10 | iPad で編集・iPhone で消す | iPad で「テスト5」を長押しして離し「開く」。題を「テスト5改」に書き換える（まだ保存しない）。iPhone で「テスト5」を長押しして離し「削除」→「削除」。30 秒待ってから、iPad の編集の画面で保存を押す。出た字を見たら、編集の画面を「キャンセル」で閉じる | 「予定が見つかりません（別の端末で削除されたかもしれません）」と出る。2 台とも、てがきカレンダーの紙に「テスト5改」も「テスト5」も無い。**保存できてしまった時**は、iPhone で消したことがまだ iPad に届いていなかった見込みなので「△」にして、行 17 の記録を送ってください（Claude が、届いていたか（`events changed`）を読み分けます） | — |
| 11 | iPhone（任意） | **ご家族と共有していない Google のカレンダーがあるときだけ**（共有のカレンダーに作ると、ご家族の端末にも試しの予定が届きます）。Google カレンダー（Google のアプリか calendar.google.com）で、そのカレンダーの 6 月 11 日 19:00〜20:00 に「テストG2」を作る。iPhone のてがきカレンダーを開いたまま 2 分待つ。出なければ雲のボタンを押して 1 分待つ。済んだら Google で「テストG2」を消す | 出れば ○。出なくても、Google の予定の届き方は iOS の設定で決まるので「△」（× にしません）。見なければ「—」 | 3 分（過ぎたら △） |
| 12 | iPad Pro 13 | 1.5 のくり返し（1.5 の行 3・4）。「＋予定」で準備の日の 10:00〜11:00 に「テスト1」を「てがきテスト」に作る。**指の腹で**「テスト1」を長押しし、浮いたら下へ 1 時間分ほど動かして離す。10 秒以内に「取り消す」を押す | 長押しで浮き、15 分ずつ止まりながら動く。離すと 11:00〜12:00 に移り「予定を移動しました」。「取り消す」で 10:00〜11:00 に戻り「元に戻しました」 | — |
| 13 | iPad Pro 13 | 1.5 のくり返し（1.5 の行 7）。「テスト1」を長押しして**動かさずに**離し、「複製」。できた写しを指で 14:00 あたりへ動かして離す。写しを長押しして離し、「削除」→ 確かめの「削除」 | 同じ時刻に写しができ、動かせる。写しだけが消え「予定を削除しました」。「テスト1」は 10:00〜11:00 のまま | — |
| 14 | iPhone | 1.5 のくり返し（1.5 の行 26）。準備の日の何も無い 18:00 あたりを指で長押しして、**動かさずに**離す。出た「ここに予定を作る」を押す。作成の画面で「キャンセル」。ツールバーの ↶ を押す | 作成の画面に 18:00〜19:00 が入っている。「キャンセル」で閉じる。↶ で点が消える | — |
| 15 | iPad Pro 13 で書く・iPhone で見る | 1.4.5 のくり返し（1.5 の行 38）。iPhone は月のページで 2027 年 6 月を開いたまま触らない。iPad の月のページで 2027 年 6 月のまだ何も書いていない日のマスに、Apple Pencil で短い線を 1 本書き、**ペンを離してすぐ（1 秒以内）ホーム画面に戻る**。見終わったら iPad でてがきカレンダーを開く | 40 秒ほどで iPhone に線が出る | 2 分 |
| 16 | iPhone | 1.4.5 のくり返し（1.5 の行 39）。iPad で、2027 年 6 月のまだ線の無い別の日のマスに 1 本書き、10 秒待つ。iPhone で画面の上の雲のボタンを押す。続けて、雲の隣の ⚙ を押し、設定を閉じる | 雲のボタンで iPad の線が出て「同期済み」と出る。設定は開かない（押す前に線が出ていても ○）。⚙ で設定が開く | — |
| 17 | 2 台とも | 設定 › 情報 の「バージョン」を長押し →「記録」→〔コピー〕で写し、メッセージかメモで Claude へ送る。それぞれ、開いた時刻（時・分）を書き添える | 送れたら ○（Claude が読み、予定の行（`events` で始まる行）と「log opened」の行があること、予定の題・カレンダーの名前・メールアドレスが入っていないことを確かめてお知らせします） | — |
| 18 | iPhone Duo | — | 「—」（Duo はお持ちでないので、自動の確かめだけで見ます） | — |
| 19 | iPhone | 後片付け。「カレンダー」のアプリで、下の「カレンダー」→「てがきテスト」の ⓘ →「カレンダーを削除」。行 11 の「テストG2」が残っていれば消す。2 台とも自動ロックを元に戻す | 準備の週に試しの予定（テスト1・テスト5・テスト6 と写し）が残っていない（試しに書いた字は、消しても残しても構いません） | — |

- **「—」でよい行**: 11（Google）と 18（Duo）。行 11 は「△」も × にしない（Google の取得の間隔は iOS が決めるため。§3.5 の 14）。行 18 は「—」だけ。
- **「△（iOS）」**: 行 4〜8 で、記録にてがきカレンダーの頼み（`events refresh`）があるのに iOS が届けていない（`events changed` が無い）時は、Claude がその行を「△（iOS）」と書き、もう 1 回だけ試していただきます。2 回とも「△（iOS）」なら iOS の働きとして受け入れます（§8.5）。行 10 の「△」も記録を読んで同じに扱います。
- 行 4〜8・15 で「長くて」を 2 回とも過ぎたら × にして、すぐに行 17 の形で記録を送ってください（Claude が、てがきカレンダーが頼んだか（`events refresh`）、iOS が届けたか（`events changed`）を読み分けます）。
- お知らせの行は、施行日（2027 年 2 月 15 日）より前で、まだ押していない端末にだけ出ます。iPad Air 11 など、ほかの端末に 1.5.1 を入れたときは、その端末でも 1 回出ます。

---

## 10. 危険と減らし方

| 危険 | 見込み | 減らし方 |
| --- | --- | --- |
| build.yml が 500 KB を超えて run が起きない | 痩せなしでは 488,886 B（490,000 まで 1,114 B） | 第 1 段の痩せを最初に（P1〜P5・G1・G2）。push の前に毎回測り 330,000 以下を記録 |
| 痩せで働きが替わる | 注だけを動かし run の中は触らない | P1（注でない行が同じ）・P2（解いた JSON が同じ）・G1・G2（段の一覧が V3 と同じ） |
| 1 分ごとの頼みで電池・熱 | 頼むだけで、iOS は要る時だけ取りに行く【推定】 | 低電力モード・熱・Mac では poll しない。裏ではしない。記録で回数を見る |
| 読み直しが増えて、ペンや指の操作と重なる | 自動の頼みは読み直さない。届いた時の 1 秒まとめだけ。ただし iOS が中身の替わらない頼みにも知らせを出すなら、60 秒ごとの読み直しになる【未確認】 | §5.3 の守り、確かめ表の行 6・12・13。V と D3 の記録で poll の後の `events changed`・`+0 -0` を数え、続けば §3.12 の落とし所（触れてから 10 秒は poll しない・`+0 -0` が 3 回で 300 秒） |
| `refreshSourcesIfNecessary` が Google を取りに行かない | iOS の決まり（頼みは助言） | Google は目標を置かない（行 11 は △ 可）。SUPPORT の案内（「フェッチ」「15 分ごと」）。直すのは 1.6 |
| 画面の字を読む凍結のテストが落ちる | `syncTapped`・`manualSync`・`scenePhase` の字に触れる | §2 の守りの字を D1 の前に全部読む。新しい関数を下に置く。`) {` と `manualSync(` を書かない |
| 記録に題やメールが漏れる | 源の題は Google ではメールアドレス | 題を読んだらすぐ `@` の有無だけにする。`testNoLineCarriesAnAtSignATitleOrAnId`・MY1 |
| お知らせが 30 日に足りない | 年末の審査の遅れ・提出の後の審査の遅れ | 施行日 2/15（公開日 ≤ 1/15）。D4 の G-E。1/8 を過ぎたら 3/1 へ。`release151` の 31 日の守り、`web151_effective` の 3 つの守り（§8.4）、§8.5 の「審査が 1/15 までに通らない」 |
| 1.5.1 を本人の言葉に反して先に出す | L46 は Google の版まで更新を待つと言い、L47 は 1.5 だけを替えた | §0.4 の問い 2 で L46 の字を引いて聞く。答えの前に Web に何も出さない（§8.4 の順 2） |
| 規約の文が 1.6 の後に嘘になり、2 度目の 30 日が要る | 今の文の取りこぼし、Google の審査での許可の範囲の替え、独自のドメインへの移り | P-2〜P-11 で今の文を行ごとに見直す（§7.6）。2 度目になりうる物を本人に先に知らせる（§0.4・§0.6・0k-23） |
| 1.5 の差し戻し | ある | `r15` の直しが先（0k-2） |
| 規約の文の法律の足りなさ | 判断していない | 下書きとして本人に見せ、§12.1 に書く。Google の Limited Use の文は Google の字のまま |
| O6 で今の削除の道のエラーの順が替わる | 許可が無い時の順 | 門を `canRead` の時だけ。凍結の `EventStoreModelMoveTests` が守る |
| お知らせの行で紙が下がり、指や手のひらの位置がずれる | 一度だけで、押せば消える。許可の行と重なる時は 2 行分。iPhone（ja は 375〜393 pt、de・fr・es・it・pt-BR は 375〜402 pt）では字が 4 行になり、押すまで紙がもう字 1 行分（約 18 pt）下がる。340 pt 以下（Slide Over の 320 pt）では 5 行以上【推定】（L49） | 確かめ表の行 2・3 を先に置く。写真モードでは出さない（J-4 を替えない） |

---

## 11. 決めどころ（既定と理由。番号は 0k-n）

番号は今までの 0<字>-n の決まり（0f・0g・0h・0j・0i）に合わせて 0k-n にした（第 1 版の 151-n から。§13.1）。段取りの地図（scratchpad）が使っていた 0k- の番号とは中身が違う。この契約の 0k-n はこの表だけを指す。

| # | 決めどころ | 既定 | 理由（参照） |
| --- | --- | --- | --- |
| 0k-1 | 版・枝・番号・1.6 との順 | **1.5.1**（`project.yml:23`）、ビルド **37 以上**、枝 `r151` を 6ab5fd8 から、TestFlight はタグ `r151-v-<commit>` から。結果は `docs/R1_5_1.md`。1.5.1 は 1.6 より先（GOOGLE_SYNC_STUDY §3.2）として作りを進めるが、**§0.4 の問い 2 で L46 の字を引いてはっきり聞く**（既定: はい）。別の答えが無ければ「1.5.1 を審査に提出して良い」を「はい」と受け取る。日付つきのページを Web に出すのは問い 2 の「はい」の後だけ | L47 は 1.5 だけを先に出すと決め、1.5.1 を先に出すことは本人の字にまだ無い（§1.2）。本人が読むのは §0 だけなので、§0 で聞く。1.6 は 30 日のお知らせを出した版が先に要るので、どのみち 1.6 の前の版が要る |
| 0k-2 | 1.5 との順 | 1.5 を先に公開。1.5 の D5 の後に main を `r151` へ。差し戻しなら `r15` の直しが先で、`r151` の V をやり直す。1.5 の今のコードを含まない 1.5.1 のビルドは上げない | L47。2 つの版が別のコードで店に並ばないように |
| 0k-3 | build.yml の痩せ | **第 1 段だけ**（注を `docs/ci/BUILD_YML_NOTES.md` へ。働きは同じ）。第 2 段（錨・重なる段・一覧のファイル・古い名前）は 1.6 | 第 1 段は P1〜P5 で働きが同じと示せる。第 2 段は働きが替わりうる（錨の対応【未確認】、古い名前を消すと古い枝の run が替わる）。1.5.1 の足しは配線だけで 1,114 B しか余らない |
| 0k-4 | 1.5.1 の配線と枝の名前 | §6.1 の表（`r151`・`r151-quick`・`r151-q-`・`r151-w-`・`r151-q-m1`・`r151-duo*`） | 1.5 までと同じ形。`r15-q-` と `r151-q-` は互いに当たらない【事実: CI の地図の評価】 |
| 0k-5 | ☁ の頼み | `syncTapped` の switch の前に `askEventsForTap()`。どの結果でも**ちょうど 1 回**（`.syncNow` は `ManualSync.run` の `events()` に任せる） | 範囲 1 をそのまま。2 回頼むと記録が読みにくい。switch の字を替えない（W1） |
| 0k-6 | 「今すぐ同期」 | **`syncingNow` の間のほかはいつも押せる**（:579 を `.disabled(syncingNow)`）。手書きの同期ができない状態（`.localOnly`・`.accountMismatch`・`.syncing`）では予定だけを頼み、手書きの同期は始めない | 範囲 1（「今すぐ同期」も必ず頼む）は、灰色のボタンでは満たせない。W2 は `.disabled` を読まない。本人が言えば灰色に戻せる（§0.5） |
| 0k-7 | 頼む時機 | launch（最初の active と attach の両方の後に 1 回）・active・follow5・follow15・poll 60 秒（最後の頼みから）・write（最後の書き込みから 2 秒）・tap・now | L41・L45 S1 の時機。follow5・follow15 は 1.4.5 の手書きのペーサーと同じ（0j-9） |
| 0k-8 | 門 | 前面・`canAskSources`。poll だけ低電力モード・熱（`.serious` 以上）で止め、**落とした tick は 60 秒眠る**。Mac では poll の時計を作らない。次の時刻は `min(今+60, max(今+1, 最後の頼み+60))`。追いかけ・write・tap・now は電力の門なし。回線・省データの門なし（省データは【未確認】、§12.1 の 17。D3 の記録で見て 1.6 の前に決める） | 頼みは軽い。iOS が取りに行くかを決める。手書きのペーサーの P15（門の閉じた tick は 1 間隔眠る）・P16（時計が戻っても間隔より先へ眠らない）・Mac で時計を作らない（0j-29）と同じ形にし、1 秒ごとに起きる穴を作らない |
| 0k-9 | 自動の頼みで読み直すか | **読み直さない**（`refreshSourcesIfNecessary()` だけ）。L45 S1 の「と読み直し」から外れる | すぐの読み直しは古い写しを読む（`EventRefresh.swift:7-9`）。読み直しのたびに窓と VoiceOver が作り直される（§3.12）。届けば知らせの 1 秒まとめで出る |
| 0k-10 | まとめ | 3 秒以内の頼みは落とす（tap・now は例外、write は待つ）。待つ write は 1 つ。裏へ行けば全部捨てる | 戻りの 0 秒・画面の読み直し・追いかけが重なるのを防ぐ |
| 0k-11 | 記録の行の形 | §3.5 の表の字（ASCII、数と相対の秒、ID・題・メール・日付なし）。記録が有効（TestFlight・審査）で live の時だけ | 記録の決まり（`SyncTimeLog.swift:8-9`）。App Store の版では何もしない |
| 0k-12 | 記録の部屋 | 一般 100 のまま（T2）、**予定の部屋 200** を足す。部屋は `append` の中で頭の字が決める。最初の `launch` の行を残し、**一般の部屋の印 `trimmed n=K` は残した `launch` の行がある時だけその直後に**。空の pull は同じきっかけだけまとめ `[a..b]` | plan-additions の 10（「400 か、予定の別の 200」）のうち、凍結の T2 を替えない方。T2 は `launch` の行なしで 100 行ちょうどを見るので、印を条件なしに置くと落ちる |
| 0k-13 | 戻り・段・カレンダーの健やかさ・目印 | `return acct X pull Y`（acct は `accountStatus()`＋`userRecordName()`、pull は戻りの後 60 秒まで。1 回の戻りに 1 行）、`first page` は SyncTimeLog の行にせず InkTrace の `PA` と次の `A:` の差で読む、`phase …`・`bg budget=`（UIApplication の知らせ）、`cals …`・`src …`（起動と戻りの後の最初の札つきの読み直しで、替わった時だけ）、`log opened`（plan-additions 9 の `copy at` の代わり） | scenePhase の見張りを足さない（ColorPanelWiringTests）。`leave budget` は K8 のため替えない。`A:` を書くのは凍結の `InkCanvasView.swift:813` で、足す所が無い。開いた時刻を本人に書き添えていただけば 2 台を並べられる |
| 0k-14 | Google の形の数 | `src`・`src caldav`・`src#i …`・`ext google k/n` を起動と戻りに（替わった時だけ）。Google のコードは入れない | GOOGLE_SYNC_STUDY §3.2 の (5)。1.6 の重なりの見分け（§5）の下見。題は `@` の有無だけ |
| 0k-15 | InkTrace の上限 | `limit` 64 → **256**。DATA_1_1 の 7 行目を同じ commit で作り直す（§3.8 の 1〜6） | 1.5 の記録で 71 秒が押し出された。凍結を守る形の作り直しは 1.4.1・1.4.3・1.5 に前例 |
| 0k-16 | O4 | `sync.footer.events` を :586 の footer に（`VStack`、写真モードでは出さない）。新しい Section は作らない | L41（凍結の `SettingsPageSectionTests` と写真 06-settings・sheet-sync を替えない） |
| 0k-17 | O5 | SUPPORT の「同期の間隔」の行の足しと、新しい問い「なかなか出ない」、「版が違うと？」の 1 文（§7.4） | L42 |
| 0k-18 | O6 | `update`・`delete` の写真モードの門の後に `readAgainBeforeWrite`（`facts` で読み直し、無ければ今の `eventNotFound`）。許可がある時だけ | L41（約 1 秒の行き違いの穴。文言は既存）。エラーの順を替えない |
| 0k-19 | EventSource の継ぎ目（範囲 6） | **入れない**（1.6 で） | (a) 2 つ目の源（Google）が無いまま形を決めると、1.6 で作り直しになりやすい。(b) `EventStoreModel` の口を読む凍結のテスト（`EventStoreModelSpanTests`・`EventStoreModelYearTests`、1.5.1 で凍結する `EventStoreModelMoveTests`・`EventDragControllerTests`）に当たる所が広く、1.5.1 を遅らせる（GOOGLE_SYNC_STUDY §3.2 の「遅らせないなら」の条件を満たせない見込み）。(c) 確かめ表が予定の全部の行に広がる。(d) 1.5.1 のきっかけの名前（`EventFetchTrigger`）は 1.6 の `RefreshTrigger` と同じ語なので、1.6 でそのまま差し込める |
| 0k-20 | お知らせの形 | アプリの中（紙の上の 1 行とシート、設定 › 情報 の行）、SUPPORT のお知らせ、今のページの頭の 1 行、店の新機能の文。改定後の全文は日付つきのページ | 第 11 条の「アプリ内の表示とサポートページ」と「変更後の内容と施行日」。1 回で消える行にし、毎回は出さない |
| 0k-21 | 施行日 E | **2027-02-15 0:00 JST**（問い 1 の A）。公開日 ≤ 2027-01-15（31 日）。D4 が 2027-01-08 を過ぎる見込み、または 1/15 までに審査が通る見込みが無くなったら **2027-03-01**（公開日 ≤ 2027-01-29）に替える。替える時は §7.6 の「施行日を替える時」の全部（名前・鍵・字）を 1 つの commit で替え、「規約の改定はこの内容でよい」をもう一度 | 年末年始の審査の遅れに余裕。1.6 は Google の準備と審査でうまくいって約 6 週間（1/20 ごろ）なので、2/15 は最良の時に 3〜4 週間待たせうる（§0.4 に書いた）。2/1 は公開日 ≤ 1/1 で、12/18 の提出が要る |
| 0k-22 | 文の置き方 | 日付つきの新しいページ（`terms-20270215.html` ほか）。今のページは E まで中身を替えず頭に 1 行。E の日に入れ替え、日付つきのページは残す | 施行の前に新旧が同時に読める。リンクが切れない |
| 0k-23 | 1.6 との結び | **1.6 は E の前に出さない**。1.6 の働きが改定後の字を超える時は、もう一度 30 日前のお知らせ。**2 度目になりうる物**（本人に §0.4・§0.6 で先に知らせる）: (a) Google の審査で許可の範囲が替わる（`calendar.calendarlist.readonly` の区分は GOOGLE_SYNC_STUDY §6.1 で【未確認】、P-6 の 2 は 2 つの範囲を書く）、(b) 調べの決め 4・5 で別の案を選ぶ、(c) Google のために独自のドメインへ移り、PRIVACY §11・§12・TERMS §13 の github.io の URL が替わる（決め 1・7）。第 11 条 第 2 項の「軽微」に当たるかは法律の判断で、既定は (a)(b) は 2 度目のお知らせ、(c) は URL だけなら軽微と読むが【未確認】（§12.1 の 10） | 第 11 条。2/15 の文を認めると、Google の版の作りのうち許可の範囲・端末に置く物・外し方が決まる |
| 0k-24 | 新しい URL の置き場 | アプリの側の `TermsNotice.swift`。`LegalLinks`（TegakiKit）は替えない | TegakiKit の凍結（FROZEN 11・KitChecks）に触れない |
| 0k-25 | 新しい本人の言葉 | 「**規約の改定はこの内容でよい**」。規約だけの確認ページを D2 の早い所で。同じページで §0.4 の問い 2（1.5.1 を先に出すか）と問い 3（新しい 4 つのページを出すか。URL を挙げる）を聞く | 前例 M7B-3（新しいページを URL を挙げて聞いた、`docs/M7B_CONTRACT.md:1305`）・M7B-17（文書の言葉を別にした）。Web に置くのは審査の前で、店の言葉より先に要る |
| 0k-26 | 新機能の文と審査メモ | 新機能の文は 5 点（§7.2）。審査メモは「What is new in 1.5.1」の 3 点と要約の替え（L-9 3,979 B） | O6 は保存の安心として別の点にした。4,000 B の内に収まる形を試しに組んだ |
| 0k-27 | 版と J-4 | `MARKETING_VERSION "1.5.1"`。J-4 の宣言は sheet-info の版の字だけ | 1.5 と同じ形 |
| 0k-28 | 凍結の表 | `TESTS_1_4_5`（12 行）と `TESTS_1_5`（17 行。単体 12・UI 4（`LanguageUITests` を含む）・KitChecks の `EventDragChecks.swift`。§5.1 に名前で並べた）を足し、凍結 200・12 段 | 1.5.1 は 1.4.5・1.5 のテストを書き直さずに通すべき版。前の版のテストを凍らせるのは毎版の形。KitChecks を入れるのは 1.4.3 の表の形 |
| 0k-29 | お知らせの写真 | **撮る**（l10n-shots の新しい段、40 枚 ＝ 10 言語 × iPad の行・iPhone の行・iPhone のシート・iPhone の設定 › 情報 の行、J-4 の外） | de・fr・es・it・pt-BR の幅で行が「…」で切れないか（402 pt の iPhone の見込みは de・fr・es・it・pt-BR 4 行、ja・en 3 行、ko・zh-Hans・zh-Hant 2 行、iPad 13 は 1 行。モデルの見積り【推定】。L49）、シートと設定の行の字が切れないかを目で見るため（pseudo は 40 枚に入れない。§5.5）。要らなければ落とし所 ① |
| 0k-30 | Duo | `r151` の commit で duo.yml を dispatch（job=shots）。`'r151-duo*'` の無視の行は足す | 1.5 の V3 の後の Duo と同じ |
| 0k-31 | 1.5 の §11.1 の残し | 1.5.1 に入れない（1.7 以降）。PRIVACY §3 の宿題だけ改定後の P-5 に | 1.5.1 は予定の届き方と規約の版。月の指・手書きと一緒に動かすは大きい |
| 0k-32 | 同期の繰り返しの段 | `EventFetchPacerTests` を足さない（5,600 のまま） | その段は SyncEngine を回すクラスの揺れを見る所。新しいクラスは立て役の時計で揺れない |
| 0k-33 | 確かめ表 | 19 行（§9）。1.5 の行 3・4・7・26 と 1.4.5 の繰り返し（1.5 の行 38・39）を入れる | O6 と指の包み（`EventWriteWatch`）が指の書き込みの道に触れる。読み直しの数が届いた時に増える |
| 0k-34 | 変異 | `r151-q-m1` に §5.7 の 44 本＋MQ0。§5.7 の手順 (1)〜(4)（手元の Catalyst で 1 つずつ回して表を決める）の後、表とちょうど同じで ○ | 1.5 と同じ形（§14.11 の MV3 の扱い） |
| 0k-35 | 店の写真・年齢区分 | 写真は撮り直さない（`photos151` は比べるだけ）。年齢区分は新しい問いだけ本人に | 画面の形が写真モードで替わらない |
| 0k-36 | 落とし所 | **何も切らない**。切るなら ① 写真 ② Google の形の数 ③ 記録の 11・12 の順。範囲 1・2・7・O6 は切らない | 本人の決まり（落とし所 1 は何も切らない） |
| 0k-37 | 揺れの決まり | 1.5 の §8.1・0i-27 を受け継ぐ（0k-41 で UI の 1 回のやり直しを足した）。新しい時機のテストは厳しく読む | §8.1 |
| 0k-38 | Web に置く時 | 日付つきのページは「規約の改定はこの内容でよい」と §0.4 の問い 2・問い 3 の「はい」の後、審査の前（問い 3 にだけ答えが無ければ「1.5.1 を審査に提出して良い」の後・提出の前）。SUPPORT のお知らせと頭の行と今のプライバシーポリシーの小さな直しは公開日。入れ替えは E の日に `web151_effective` の守りの後 | 審査の人がアプリのシートから開けるように。新しいページは「他の Pages を公開しない」お約束に関わるので URL を挙げて聞く（M7B-3）。お知らせの始まりをアプリの公開と同じ日にそろえる |
| 0k-39 | お知らせの出し方の細部 | 閲覧専用でも出す。ja 以外の画面は英語のページ。**許可の行が出ている時はその下にもう 1 行として出す**（第 1 版の「許可の行の後」から替えた）。設定の行はいつも（E まで）。`--screenshot-notice` は写真モード・ホスト・日付の門だけを外す | 閲覧専用の人も規約の当事者。許可の行は許可の無い人には消えないので、「後」だと紙の上の行が出ない（第 11 条の「アプリ内の表示」） |
| 0k-40 | `--no-icloud` | 予定の頼みは `--no-icloud` でも動く（`isLive` は見ない） | 予定は EventKit で、手書きの iCloud と別 |
| 0k-41 | UI テストの 1 回のやり直し | iPhone の UI のジョブと iPad 13 のパレットの段は、落ちたテストをその場で 1 回やり直す。通ったテストは名前と落ちた回の行を出して記録に書く。0i-27 の値の違い・やり直しで飛ばした物・続けて 2 回は通ったと数えない（§8.1、BUILD_YML_NOTES N187〜N189） | XCUI の問いの止まりで UI のジョブが 3 回とも落ちた（D1 の直しの run）。V の前に入れるので V をやり直さない |
| 0k-42 | `EventDragUITests:892` の 2 回目 | `testOnASundayFirstWeekTheSampleMovesToTheNextColumn` 1 本だけ押す時間を `Rig.hold`＋0.6 秒にする（値の確かめは 1 字も替えない。:892 の行も同じ）。`TESTS_1_5` の 1 行を作り直す（OK 200 のまま）。直しの後にまた線になった落ちが 1 回でも出たら本当の落ち（やり直しで通っても ○ にしない）で、止めて P2（門のある 2 回目の押し。§8.1）かアプリの調べへ。試し `r151-alt-drag1` の見込み（`docs/R1_5_1.md` の L50）が全部 ○ の後に取り込む。パレットのクラッシュは記録して見張る。`retried-tests.sh` はクラッシュの行も出す | D1 の直しの run の 3 回目と run 48450056105 の attempt 1 で同じ形＝ §8.1 の本当の落ち。1.5.1 のコードは関わらず、実行機の XCUI の止まりの後に指の押し下げが遅れて届き、1.0 秒の押しが 0.7 秒に届かなかった。凍結のテストで、コードに直す所が無い（押す道は 1.5 のまま、1.5.1 の道は写真モードで動かない）ので、§5.1 の「直せなければ止めて、契約を直す」。V の前に入れるので V をやり直さない |

---

## 12. 確かめていないことと出典

### 12.1 確かめていないこと

1. 1.5.1 を 1.6 より先に出すことへの本人の字（§1.2）。§0.4 の問い 2 で L46 の字を引いて聞く。答えの前に Web に何も出さない（0k-1・0k-38）。
2. `refreshSourcesIfNecessary()` がすぐ返る（同期の呼び出し）こと、オフラインでも軽いこと、iCloud をたいてい数秒〜数十秒で取りに行くこと（Apple の資料は「頼み」とだけ言う）。電池への影響（測っていない）。
3. Google の予定の `calendarItemExternalIdentifier` が `@google.com` で終わる形（GOOGLE_SYNC_STUDY §5 の見込み）。iCloud の源の題が全部の言葉で「iCloud」であること。
4. `.EKEventStoreChanged` が裏でも届く（届いた時の `bg` の行）こと。
5. 痩せの G1・G2（GitHub が注の無い build.yml を同じに読むこと）。試しは手元の Ruby Psych まで。YAML の錨の対応（第 2 段）。
6. 速い道: 今の正規表現（`build.yml:935`）は新しい 9 クラスのどれにも当たらない【事実: 第 2 版で Python で当てた】ので、c2 で 9 クラスを名前で足す（N_q ＝ 59、k ＝ 9 の見込み。§5.6）。足した名前で本当に走ることは G1 と D1 の速い道で確かめる。iPad 13 の予定の指の数の書き方（12 か 11＋1）。UI の数の元（1.5 の §15.10 の「UI functions 120」と、V3 で走った iPhone の 117（飛ばし 42）の関係。§5.6 は V3 の 117 に 3 を足した）。
7. 手元の Mac Catalyst で変異の表を作る道が今も使えること。
8. お知らせの写真の段の時間（約 15 分の見込み）と、l10n-shots の時間の余り。
9. 審査で、店の文やアプリの中のお知らせに Google の名前が出ることが 2.3 に当たるか（店の文では書かない。シートと Web には書く）。
10. **法律の判断**: 改定の文、施行日以後の利用での同意（第 11 条 第 3 項）、1.5.1 を入れない端末への知らせが第 11 条の「アプリ内の表示」に足りるか、カレンダーの許可の無い人には紙の上のお知らせを許可の行の下に重ねて出す形（0k-39）で足りるか、2 度目のお知らせになりうる物のうちどれが第 11 条 第 2 項の「軽微」か（0k-23）、EU の製造物責任（指令 2024/2853 の適用の始まりの日を含む）、Google の Limited Use の文の置き方、商標の行。専門の人に見てもらっていない。
11. Google の確認（OAuth の審査）に要る文の全部（1.6 で替わりうる。替われば 0k-23）。
12. App Store Connect の年末年始の受け付け（2026 年の休みの日）。
13. ~~en-US の新機能の文でのアプリの呼び名~~ → 第 2 版で決めた: 「the app」（今の `docs/store/en-US/whatsnew.txt` に合わせる。§7.2）。
14. `revision` が読み直しのたびに 1 つずつ進むことに頼る `events load` の数え方が、窓の道（つないだページ）でも同じ札で読めること（`SpanSession.reloadEvents` は `revision` を見て読む。§3.5 の 4 は画面のページの `events` を数える）。
15. 1.5 の審査の結果と日（12/9 12:43 提出）。§0.3 の日は全部その見込みの上。
16. iOS が、中身の替わらない `refreshSourcesIfNecessary()` のたびに `.EKEventStoreChanged` を出すか（出すなら 60 秒ごとの読み直しと窓の組み直しになる。§3.12 の「前提と落とし所」）。V と D3 の記録で数える。
17. 省データモード（Low Data Mode）で iOS が予定を取りに行くか。手書きのペーサーは定期の取得を `constrained` で止める（`Sync/ForegroundPacer.swift:202` の門 4・5）が、予定の poll は止めない（§3.3）。D3 の記録で見て、そろえるかを 1.6 の前に決める。
18. iPad のマルチタスク（Stage Manager・ほかの窓と並べる）で、見えていても `inactive` の間は poll も追いかけも止まる（§3.3）。確かめ表は画面いっぱいだけで見る（§9 の準備）。
19. 2027-01-15 までに 1.5.1 の審査が通るか（年末年始の審査の時間）。通らない時の流れは §8.5（取り下げ → 3/1 → V → 新しいビルド → 本人の言葉をもう一度）。
20. Google カレンダーの読み取り（`calendar.calendarlist.readonly`）の区分と、Google の確認で許可の範囲が替わるか（GOOGLE_SYNC_STUDY §6.1）。替われば 2 度目の 30 日のお知らせ（0k-23）。
21. 紙の上の行の 375〜393 pt の iPhone、Slide Over（320 pt）、大きな文字の設定での形は、CI で撮っていない（撮るのは 402 pt の iPhone と iPad 13 だけ）。行の数は CI の写真に合わせたモデルの見積り【推定】（`docs/R1_5_1.md` の L49）。標準の文字の大きさでは上限が無いので字は切れず、替わるのは行の高さだけ。アクセシビリティの大きさでは 3 行で止まる（全文はシート。§3.11）。
22. XCUI では 1.5.1 の live の main thread の仕事と長押しの重なりを見ていない（§9 の行 5・7・8・10・12〜14 の指の押しと、行 17 の記録で見る）。写真モードでは、ペーサーの約 60 秒ごとの `refreshSourcesIfNecessary()`、EventFetchLog の書き込み、`.EKEventStoreChanged` の後の読み直しが止まるため（0k-42。押す道そのものは 1.5 のまま）。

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
