# 規約とプライバシーポリシーの改定：見直しの指摘と判定（1.5.1 D2、第 2 稿）

> **元**: 第 1 稿（ja 058824b・en 8908336）への 4 つの目の見直し、56 件。目は design（設計との食い違い）・nolie（嘘が無いか）・policy（Apple と Google の決まり）・backtrans（逆翻訳）。重さは must・should・nit。
>
> **判定**: fixed（直した）・partly（一部だけ直した）・rejected（退けた。わけと証拠つき）。どれも文書と元（`docs/R1_5_1_CONTRACT.md` §7.6・§0、`docs/GOOGLE_SYNC_STUDY.md`、Google と Apple の今のページ）に当てて確かめてから決めた。直しは ja が先、en は同じ中身を写した。
>
> **場所**: 行は第 2 稿の行。TERMS は `docs/TERMS_20270215.md`（en は ＋4）、PRIVACY は `docs/PRIVACY_20270215.md`（en は :78 まで ＋4、その後 ＋3）、OPEN は `docs/legal151/OPEN_POINTS.md`、ROWS は `docs/legal151/ROWS.md`（直した行の一覧は ROWS §10）。
>
> **2026-12-09 に読んだ元のページ**（指摘の証拠を確かめるため）: Google の Workspace のユーザーデータのポリシー（Limited Use の表明は「肯定の、または似た表明」の例。2 つ目のリンクは User Data Policy の `#additional_requirements_for_specific_api_scopes`）、Google のヘルプ answer/13533235 の ja・en（画面は「リンク済みアプリのページ」・"linked apps page"。「サードパーティ製のアプリとサービス」の字は無い）、Google のヘルプ answer/13464321（プライバシーポリシーはホームページと同じドメイン、ホームページからつなぐ、同意の画面のリンクと同じ）、Apple Platform Security の keychain のデータ保護の節（ThisDeviceOnly の項目はバックアップの時に UID で守られ、ほかの端末では使えない）。

---

## 1. 数

| 重さ | 件数 | fixed | partly | rejected |
| --- | --- | --- | --- | --- |
| must | 3 | 3 | 0 | 0 |
| should | 36 | 35 | 0 | 1 |
| nit | 17 | 16 | 1 | 0 |
| 計 | 56 | 54 | 1 | 1 |

同じ所を指す指摘が多い（読む時機: de-1・nl-3・bt-2。キーチェーンと iCloud: de-10・nl-5・po-4・bt-3。画面の名前: po-2・bt-1 ほか）。同じ直しで閉じた物は、どれも fixed にした。

---

## 2. 指摘ごとの判定

| # | 目 | 重さ | 判定 | 場所（第 2 稿） | 中身・わけ |
| --- | --- | --- | --- | --- | --- |
| de-1 | design | must | fixed | TERMS :34、PRIVACY :64 | 「操作に応じて予定を読み」は読むのも操作の時だけと読めた。調べ §4.4 の Cadence（起動・前面に戻る・使用中のくり返し）のとおり、読む時機と書く時機を分けた。指摘の「およそ 1 分ごと」は書かず「くり返し」にした（触らない時は 180 秒で、調べ R19 で間隔が替わりうるため。OPEN §3 の 7）。プライバシーポリシーの 3 の 2 の 3 にも読む時機を足した |
| de-2 | design | should | fixed | TERMS :29・:35 | 書き込みの限りと振る舞いを足した（調べ §4.6）。字は「など」「ことがあります」の形にし、「この回だけ」は書かなかった（1.7 で以降すべてが入っても嘘にならないため）。「Google に保存できなかった変更は、元に戻します」は指の操作（元に戻す）と編集の画面（保存されない）の両方に当たる形 |
| de-3 | design | should | fixed | TERMS :37・:40 | 「接続は端末ごと」と「外せます」を並べると、外すのも端末ごとと読めた。「つなぐのは端末ごと」にし、外すとほかの端末も外れる 1 文を足した（調べ §4.8 の Disconnect） |
| de-4 | design | should | fixed | TERMS :36・:42、PRIVACY :69 | iOS の写しを隠すこと（調べ §3.1・§5、決め 4 の既定）を利用規約に足した。プライバシーポリシーの使い道も「見分けて、片方だけを出すため」に |
| de-5 | design | should | fixed | PRIVACY :63 | calendar.events の範囲を「あなたが見られるすべての Google カレンダー（共有されたカレンダーを含みます）」に（調べ §6.1・§7.2） |
| de-6 | design | should | fixed | PRIVACY :64・:72 | 読む項目に色・通知・出席者と主催者・会議のリンク・添付の情報を足し、控えに受け取った項目をそのまま置くと書いた（調べ §4.4・§4.5） |
| de-7 | design | should | fixed | PRIVACY :72・:75・:115・:116 | 外した時に消す物（鍵・印・控え・接続の設定）と、アプリを消した時に印も残りうること、もう一度入れた時に消すこと（調べ §4.3・§4.8） |
| de-8 | design | should | fixed | PRIVACY :75・:115 | Google アカウントの設定やほかの端末で取り消した時、その端末の控えはアプリで外すまで残る（調べ §4.8 の Freshness）。消す働きを 1.6 の作りの前提にした（OPEN §3 の 1） |
| de-9 | design | should | fixed | PRIVACY :63 | 片方だけを許可した時、Google 側に許可が残ること（調べ §4.2 の Partial grants） |
| de-10 | design | should | fixed | PRIVACY :33・:34・:72、TERMS :47 | 「iCloud には送りません」は鍵について言い切りすぎ（ThisDeviceOnly の項目は UID で守られた形でバックアップに入る。Apple Platform Security）。鍵と印は「iCloud キーチェーンでは同期せず、ほかの端末へは移りません」、控えは「iCloud にも、端末のバックアップにも入れません」に。OPEN 2.7 に【未確認】 |
| de-11 | design | should | fixed | PRIVACY :34・:72 | 控えの範囲（おおむね今日の 13 か月前から 25 か月先までと、この 7 日に表示した範囲）と、それ以外は消すことを書いた（調べ §4.4）。広げる時は 2 度目のお知らせになりうる（OPEN 1.4 の (f)） |
| de-12 | design | should | fixed | PRIVACY :15 | §1 の頭に、Google から読むもの（印＝多くはメールアドレスを含む）は開発者に届かない、と書き、「集めない」の意味を分かるようにした |
| de-13 | design | nit | fixed | PRIVACY :54 | 「何をしないか」の括弧に、iOS・iPadOS がそのカレンダーのサーバーと同期するのは別、を添えた |
| de-14 | design | nit | fixed | OPEN 1.4 の (d) | 決め 2 で Web 版のプロジェクトを使い回すと「ほかの端末も外れる」の字が足りなくなる。2 度目のお知らせになりうる物に足した |
| de-15 | design | nit | fixed | TERMS :34、OPEN 1.4 の (e)・1.8 | 2 つの案のうち、今の設計に合わせる方を選び、届く先から「予定の出席者」を外した（1.6 は出席者のいる予定に書き込まない。調べ §4.6）。1.7 で出席者の編集を入れる時は 2 度目のお知らせになりうる |
| nl-1 | nolie | must | fixed | PRIVACY :99、OPEN 1.7 | 「あなた自身の Google アカウントへの保存で、第三者への提供ではありません」は、共有のカレンダー（持ち主がほかの人）では事実と違い、また法律の判断。事実だけ（あなたの Google アカウントを通じて Google カレンダーへ送る、共有なら共有の相手にも見える、開発者が渡すものではない）にし、法律の言い方は OPEN 1.7 にだけ残した |
| nl-2 | nolie | must | fixed | TERMS :64 | 閲覧専用の「できないこと」の括弧は、直につないだ Google の予定には当たらなかった（端末の「カレンダー」に無い）。「第 3 条 第 5 項でつないだ Google カレンダーの予定は Google カレンダーで」を足した。T 表の外の直し（ROWS §10.1） |
| nl-3 | nolie | should | fixed | TERMS :34 | de-1 と同じ直し |
| nl-4 | nolie | should | fixed | TERMS :37・:40 | de-3 と同じ直し |
| nl-5 | nolie | should | fixed | PRIVACY :33・:34・:72、TERMS :47、OPEN 2.7 | de-10 と同じ直し。Apple のページは 2026-12-09 に読み、指摘の【未確認】（UID で包んでバックアップに入る）は確かめた。iCloud バックアップそのものはページに無いので OPEN 2.7 に【未確認】で残した |
| nl-6 | nolie | should | fixed | PRIVACY :73、OPEN 2.8 | 「開発者には何も届きません」の「何も」を外し、Google の管理画面で個人を特定しない集計を見ることがある、と書いた（「だけ」とは書かない。管理画面に何が出るかは OPEN 2.8 で確かめる） |
| nl-7 | nolie | should | fixed | TERMS :46 | 「開発者のアカウントは使いません」は、開発者が作る Google Cloud のプロジェクトと読み違えうる。「あなた自身の Google アカウントで Google にログインします（開発者のアカウントを作ることはありません）」に |
| nl-8 | nolie | should | fixed | PRIVACY :53 | カレンダーの許可で読むデータの使い道（直につないだ時の重なりの見分け。調べ §5）を「何に使うか」に足した。Google の所なので今のページの小さな直し（SMALL_FIX_NOW）には入れない |
| nl-9 | nolie | should | fixed | TERMS :36・:42 | de-4 と同じ直し。T-5 の段落にも「隠すことがあります」を足した |
| nl-10 | nolie | should | rejected | （替えない）PRIVACY :56、OPEN §3 の 6 | 指摘は「調べはカレンダーの許可が無い時に Google の予定を出す作りを書いていない（grep 0 件）」とした。調べ §4.1（`GOOGLE_SYNC_STUDY.md` :223-231）の「Readability gate」は、`ekCanRead` と `googleConnected` を分け、許可を断った人も設定から Google につなげ、つないだ後はバナーと設定の空の字が「何も出せない」と言わなくなる（Google-first path）と決めている。重なりの見分けは、許可が無ければ iOS の写しも出ないので要らない。よって「Google カレンダーに直接つないだ予定の表示は、この許可とは別です」は設計どおり。1.6 の確かめ表に 1 行足すことを OPEN §3 の 6 に書いた |
| nl-11 | nolie | should | fixed | PRIVACY :75、OPEN §3 の 1・2 | Google アカウントで取り消した時に控えが残ること（de-8）と、通信できない時に外すと Google 側の許可が残りうること（「g auth revoke fail」）を書いた。消す働きと知らせ方は 1.6 の作りの前提に |
| nl-12 | nolie | should | fixed | TERMS :5・:44 | 利用規約の要約を「開発者のアカウントの登録はなく」、第 4 条の見出しを「開発者のアカウントは不要、データはあなたの手元に」に（プライバシーポリシーの P-2 とそろえた。見出しの「だけ」は、共有のカレンダーと Google の予定があるので落とした）。T 表の外の直し |
| nl-13 | nolie | should | fixed | ROWS §11 | 調べ §8.1 の SUPPORT（ja・en）と DESIGN の行に、「この改定では替えない（1.6 で替える）」とわけを書いた |
| nl-14 | nolie | nit | fixed | TERMS :84 | T-7 を 2 文にし、Google の仕組みに頼るのは「第 3 条 第 5 項の接続をしたときは」と条件を付けた |
| nl-15 | nolie | nit | fixed | PRIVACY :18 | 「Google カレンダーに直接つないだときを除き、」を前に置き、「だけです」の直後に崩れないようにした |
| nl-16 | nolie | nit | fixed | PRIVACY :63 | de-9 と同じ直し |
| nl-17 | nolie | nit | fixed | TERMS :47、PRIVACY :33-35・:72 | ja の「その端末」（指す端末が前に無い）を「接続した端末」に。en の 3 の 2 の 6 も "the device where you connected" にそろえた |
| nl-18 | nolie | nit | fixed | ROWS §12 | 「作成の経緯」の 2 つの字（逆翻訳した・内容を確認した）が正しくなってから Web に置く関門を書いた |
| po-1 | policy | should | fixed | PRIVACY :78（en :82） | 2 つ目のリンクを Google の見本どおり `https://developers.google.com/terms/api-services-user-data-policy#additional_requirements_for_specific_api_scopes` に（2026-12-09 に Google のページで確かめた）。英語の字は替えていない。OPEN 1.5 は字を確かめ済みにし、置き方を残した |
| po-2 | policy | should | fixed | PRIVACY :116、OPEN 2.1 | Google のヘルプの今の名前は「リンク済みアプリ」（en "linked apps"）で、「サードパーティ製のアプリとサービス」は無かった（2026-12-09 に ja・en とも読んだ）。名前が替わっても困らないよう、画面の名前を書かない形（「Google アカウントの、アクセスを許したアプリの一覧」）にし、ヘルプの URL を残した（3 の 2 の 9）。§7.6 の P-8 の字から外れることは ROWS §10.2 に |
| po-3 | policy | should | fixed | OPEN 1.17 | Google の確認を施行日の前に出すと、ホームページからつながるポリシーに Google の節が無い時期の食い違い。指摘のとおり 3 つの案と 0k-23 との結びを OPEN に書いた。文書の字は替えない |
| po-4 | policy | should | fixed | PRIVACY :33・:72、TERMS :47 | de-10 と同じ直し |
| po-5 | policy | should | fixed | PRIVACY :15・:33・:72 | 印の中身（メインのカレンダーの ID。多くの場合メールアドレス）を表と 3 の 2 の 6 に書き、§1 の頭で「集めない」の意味を分かるようにした（de-12） |
| po-6 | policy | should | fixed | PRIVACY :167（en :170） | 付録 B の考え方の「第三者」を、Apple の "third-party partners" の定義（開発者がアプリに組み込んだコードの他社）に合わせた。判断はしない（OPEN 1.10 は【要確認】のまま） |
| po-7 | policy | should | fixed | PRIVACY :74 | 3 の 2 の 8 に、Google から受け取ったデータは Google のほかには開発者にも AI のサービスにも渡らず、第 12 節は自分で書いた物だけの扱い、と書いた。新しい働きは足していない |
| po-8 | policy | should | fixed | OPEN 1.7 の (3) | Apple 5.1.1(i) の「渡す第三者の保護」の読みを【要確認】で足した。文書の字は替えない |
| po-9 | policy | nit | partly | PRIVACY :34・:72 | 保存の長さは書いた。指摘は「日数は書かない」としたが、de-11 に合わせて 3 の 2 の 6 には調べ §4.4 の範囲（13 か月前〜25 か月先・この 7 日）を書いた。表の行は日数なしの形（「表示を速くするための一時的なもの」）。範囲を広げる時は 2 度目のお知らせになりうる（OPEN 1.4 の (f)） |
| po-10 | policy | nit | fixed | PRIVACY :71 | 3 の 2 の 5 に、保存した変更が共有の設定に応じてほかの人にも見えることを足した（利用規約 第 3 条 第 5 項と同じ中身） |
| po-11 | policy | nit | fixed | OPEN 1.18 | カレンダーの許可の説明文が Google の版でも足りるかを【要確認】で足した（既定は替えない） |
| po-12 | policy | nit | fixed | `SMALL_FIX_NOW.md` :102 | 「まだ無い」を消し、en :53・:54・:56 と同じ字であることを第 2 稿で `grep -cxF` で確かめた、と書いた |
| bt-1 | backtrans | should | fixed | PRIVACY :116 | po-2 と同じ直し |
| bt-2 | backtrans | should | fixed | TERMS :34（en :38） | de-1 と同じ直し。en も ja と同じ形にした |
| bt-3 | backtrans | should | fixed | PRIVACY :33・:34・:39・:72、TERMS :47、OPEN 2.7・2.9 | de-10 の直しに加え、表の下の 1 点を「接続した端末にできます」にし、バックアップから別の端末へ戻すと接続の設定は戻りうるが鍵・印・控えは戻らない、と書いた（調べ §4.3 の Restore） |
| bt-4 | backtrans | should | fixed | PRIVACY :75・:115、OPEN §3 の 1 | de-8 と同じ直し。「もう一度つなぐ」の状態でも外せることは 1.6 の作りの前提に |
| bt-5 | backtrans | should | fixed | PRIVACY :33・:72 | po-5 と同じ直し |
| bt-6 | backtrans | should | fixed | PRIVACY :71・:99 | 3 の 2 の 5 に共有の相手に見えることを足し（po-10）、§6 の言い切りは nl-1 で事実だけの形にした |
| bt-7 | backtrans | nit | fixed | TERMS en :42 | "When you are offline" → "When the App cannot communicate over the network" |
| bt-8 | backtrans | nit | fixed | PRIVACY :76・:80（en :80） | 頭の 1 文を「Google が求める表明として、Google が示す英語の文を」（en "As the statement Google requires … Google's own English wording"）に。訳の名前を英語の文に合わせて「Google ユーザーデータ ポリシー（Google API サービスのユーザーデータに関するポリシー）」に。OPEN 1.5 は字の確かめ済みと書いた |
| bt-9 | backtrans | nit | fixed | PRIVACY :72・:75・:115 | de-7 と同じ直し |
| bt-10 | backtrans | nit | fixed | PRIVACY :18 | nl-15 と同じ直し |
| bt-11 | backtrans | nit | fixed | `SMALL_FIX_NOW.md` :102 | po-12 と同じ直し |

---

## 3. 第 2 稿の確かめ

- 番号は今のまま（新しい項は利用規約 第 3 条 第 5 項、新しい節はプライバシーポリシー 3 の 2 だけ。第 3 条 第 5 項の中の点は 6 から 8 に増えた）。
- 【要確認】は文書の中に書かず、`OPEN_POINTS.md` にだけ書いた（文書の中を grep して 0 件）。
- 開発者の名前・メール・サポートページの URL は今の文書と同じ所にだけある（新しい個人の情報は足していない）。
- Google の節は「この機能のある版のアプリでだけ」の形のまま。1.6 が出なければ、どの字も働かない。
- 今のページの小さな直しの 3 点（`SMALL_FIX_NOW.md`）は、第 2 稿の ja :49・:50・:52、en :53・:54・:56 と 1 字も違わない（`grep -cxF` で各 1）。
