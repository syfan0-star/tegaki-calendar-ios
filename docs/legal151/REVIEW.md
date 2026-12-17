# 規約とプライバシーポリシーの改定：見直しの指摘と判定（1.5.1 D2、第 2 稿・第 3 稿）

> **保留（L51）: この改定は行わない。Google と直につなぐ件を再開する時は、日付と文を作り直す**（2026-12-10。契約 `docs/R1_5_1_CONTRACT.md` の第 4 版、0k-43・0k-49。今のプライバシーポリシーの小さな直し `SMALL_FIX_NOW.md` だけは 9e00cba の字のまま公開の日に入れる、0k-44）。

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

---

## 4. Round 2（見直し 2）：第 2 稿への指摘と判定（→ 第 3 稿）

> **元**: 第 2 稿（e49e355・b61fc48）への 2 つの目の見直し、37 件。目は truth（事実と違わないか。番号 r2-t）と reader（ふつうの読み手に分かるか。番号 r2-r）。重さは must・should・nit。
>
> **判定**: §2 と同じ（fixed・partly・rejected）。どれも文書と元（`docs/R1_5_1_CONTRACT.md` §0・§7.6、`docs/GOOGLE_SYNC_STUDY.md` §4.2・§4.3・§4.4・§4.6・§4.8・§5、`docs/SUPPORT.md`、`Sources/TegakiCalendar/Export/PDFPageRenderer.swift`、`git diff`）に当てて確かめてから決めた。直しは ja が先、en は同じ中身を写した。
>
> **場所**: 行は第 3 稿の行。第 3 稿の直しはどれも行の中だけなので、行の数と番号は第 2 稿と同じ（ja 利用規約 142・プライバシーポリシー 173、en 146・176）。直した行の一覧は ROWS §10.3。

### 4.1 数

| 重さ | 件数 | fixed | partly | rejected |
| --- | --- | --- | --- | --- |
| must | 1 | 1 | 0 | 0 |
| should | 17 | 17 | 0 | 0 |
| nit | 19 | 19 | 0 | 0 |
| 計 | 37 | 37 | 0 | 0 |

同じ所を指す指摘は同じ直しで閉じた（PDF: r2-t1・r2-t2・r2-r19。ほかの端末も外れる: r2-t4・r2-t5・r2-r5・r2-r15。隠す側: r2-t3・r2-r10。要約: r2-t9・r2-r17。§10 の「最終更新」: r2-t7・r2-r23。まとめ: r2-t12・r2-r1〜r2-r4）。r2-t2 のうち今のページ（`docs/PRIVACY.md`）の同じ穴は、指摘のとおりリードの決めに渡した（`OPEN_POINTS.md` の 1.19 の (4)。`SMALL_FIX_NOW.md` には足していない）。第 3 稿の後、リードが (a) に決め、足した（§4.4）。

### 4.2 指摘ごとの判定

| # | 目 | 重さ | 判定 | 場所（第 3 稿） | 中身・わけ |
| --- | --- | --- | --- | --- | --- |
| r2-t1 | truth | must | fixed | PRIVACY :74・:88（en :78・:91）、OPEN 1.5 の (4)・1.19・§3 の 11 | 確かめた: `PDFPageRenderer.swift` の頭の説明（紙・予定・祝日を画面と同じ描き方で描く）と `SUPPORT.md` :191（「紙・予定・祝日・手書き」）。PDF は共有シートで選んだ先へ渡るので、つないだ人が送ると「だれにも渡りません」は事実と違い、§4 とも食い違った。3 の 2 の 8 を「アプリは…渡しません」にし、「ただし、あなたが「手書きを書き出す」で PDF を作って送り先を選んだときは、そのページの予定（Google の予定を含みます）が、あなたの選んだ先に渡ります（第 4 節）」と「また、…第 12 節のとおりに扱います」を足した。§4 にも「PDF には、開いているページの予定も入ります（…Google の予定も入ります）」。Limited Use で足りるかは OPEN 1.5 の (4)・1.19 に【要確認】。1.6 で PDF に Google の予定を描くことを OPEN §3 の 11 の前提に |
| r2-t2 | truth | should | fixed | PRIVACY :5・:54・:167・:168（en :9・:58・:170・:171）、OPEN 1.18・1.19、`SMALL_FIX_NOW.md` の頭 | r2-t1 と同じ PDF。要約・§3「何をしないか」・付録 B の考え方と審査の説明文に例外を添えた。今のページの同じ穴（`PRIVACY.md` :3・:42・:127・:128、en :7・:46・:131・:132）は 1.0 からで、1.5・1.5.1 の人にも当たるが、契約 §7.6 の小さな直しは P-5 の Google でない所に限るので足さず、OPEN 1.19 の (4) でリードに渡した。`SMALL_FIX_NOW.md` の頭の「今の働きでは今の字が正しい」は正しくなかったので直した。付録 B の許可の説明文はアプリの字の引用なので替えず、OPEN 1.18 に書き足した |
| r2-t3 | truth | should | fixed | TERMS :36（en :40）、OPEN §3 の 9 | 調べ §5 の 5（Keep rule の例外: 書き込める端末のカレンダーと閲覧だけの Google のカレンダーの組は Google 側を隠す）と §4.8 の Freshness（Connecting・Reconnect needed は端末の側を出す）を確かめた。「同じと見分けたカレンダーは、本アプリの中ではどちらか片方だけを出します。ふつうは、端末の設定を通して iOS・iPadOS が同期した側を隠します」に。設定の切り替えが例外の組にも効くことを OPEN §3 の 9 の前提に |
| r2-t4 | truth | should | fixed | TERMS :40（en :44）、PRIVACY :75（en :79）、OPEN 2.5・§3 の 2 | 3 の 2 の 9「通信できないときにアプリで外すと、Google 側の許可が残ることがあります」と食い違った。どちらの文書も「Google に取り消しが届くと（届いたときは）」の形にし、届かないとほかの端末は外れないことがある、と添えた |
| r2-t5 | truth | should | fixed | PRIVACY :63・:75・:116（en :67・:79・:119） | 調べ §4.2（片方だけの許可は revoke しない）・§4.3（入れ直しで revoke しない）・§4.8（取り消しはプロジェクトの全部のクライアントに効く）を確かめた。アプリを削除するときの案内に「ほかの端末で同じ Google アカウントにつないでいなければ」の条件と、つないだまま使う端末も外れるという注意を足した。片方だけの許可は「取り消してください」→「つながないままにするときは、…取り消せます（…その端末の接続も外れます）」。Google アカウントの設定で取り消したときもほかの端末が外れる、と 3 の 2 の 9 に書いた |
| r2-t6 | truth | should | fixed | PRIVACY :67（en :71）、OPEN §3 の 10 | 調べ §4.4 の窓の取得（`fields` で使う項目だけ）と §4.6 の `PUT`（丸ごと置き換え、控えの JSON から作る）が食い違い、ラベルは UNCONFIRMED（G-12）。字を「消さないようにしています」（en "the App takes care not to erase"）にし、PUT の元の JSON に全部の項目を持つこと（`fields` で絞らないか、PUT の前に GET）と、G-12・G-26 が ○ でなければ出さないことを 1.6 の前提にした |
| r2-t7 | truth | nit | fixed | ROWS §6 | 審査の前の形は T-1・P-1 のとおり「施行日」だけで、§10 の指す「最終更新」の行が無い。§10 は今の字なので替えず、公開日までの承知の上の食い違いとして ROWS §6 に書いた（この間のページはどこからもつながず、小さな直しもしない） |
| r2-t8 | truth | nit | fixed | PRIVACY :35・:39（en :39・:43） | 表の下を「表の終わりの 3 行のデータは、…接続した端末の中に作られます」にし、表の接続の設定の行に「（端末のバックアップから戻すと、戻した端末にも入ることがあります）」を添えた |
| r2-t9 | truth | nit | fixed | TERMS :5（en :9） | 「あなたの Google カレンダーのデータは開発者に届きません」（en "your Google Calendar data"）。3 の 2 の 7 の集計の文とぶつからない |
| r2-t10 | truth | nit | fixed | PRIVACY :34・:72（en :38・:76）、OPEN §3 の 12 | 調べ §4.8 の Reconnect needed（端末の側が無ければ控えの Google の予定を読むだけで出す）を確かめた。「一時的」を外し、「表示を速くするためと、Google とやりとりできないときに表示するため」の 2 つを書いた |
| r2-t11 | truth | nit | fixed | ROWS §9・§10.2 | `diff` で数え直した（今の文書から書き替えた en の行: 第 2 稿は利用規約 14・プライバシーポリシー 14、第 3 稿は 14・15）。`git diff 8908336 e49e355` に en :39 の塊は無く、第 1 稿から同じ字。ROWS §9 に稿ごとの数を書き、§10.2 のその行の en を「—」に |
| r2-t12 | truth | nit | fixed | OWNER_SUMMARY :10・:11・:14・:15・:16 | 本文の直しに合わせた（隠す側、ほかの端末と通信できない時の例外、PDF、控えの範囲と使い道、アプリを消す前の条件） |
| r2-r1 | reader | should | fixed | OWNER_SUMMARY :15 | 「およそ 1 年前から 2 年先までと、この 7 日間に見た所だけを置き」に |
| r2-r2 | reader | should | fixed | OWNER_SUMMARY :14 | 「開発者は…数を見ることがあります（何が出るかは 1.6 の準備のときに確かめます）」に（OPEN 2.8） |
| r2-r3 | reader | should | fixed | OWNER_SUMMARY :3・:18 | 今のページの小さな直し（`SMALL_FIX_NOW.md`、契約 §7.6）の 1 行を足し、Web に置くのは問い 2・問い 3 の答えの後、を :3 に添えた |
| r2-r4 | reader | should | fixed | OWNER_SUMMARY :12・:13・:17 | (a) 第 7 条の Google の仕組みと第 9 条の免責の例、(b) 第 4 条の見出しから「だけ」を落としたこと、(c) §6 の見出しは今のままであること、を足した |
| r2-r5 | reader | should | fixed | TERMS :40、PRIVACY :75（en も） | r2-t4 と同じ直し |
| r2-r6 | reader | should | fixed | TERMS :5・:44・:46、PRIVACY :5・:22（en TERMS :48） | 「開発者のところでのアカウント登録」、見出し「開発者への登録は不要、データはあなたの手元に」、括弧「（開発者のところにアカウントを作ることはありません）」。en は見出しだけ "No account with the developer needed; your data stays with you"（本文はもとからはっきりしている） |
| r2-r7 | reader | should | fixed | OPEN §3 の 13 | 調べ :310・:500 の 1.6 の画面の字（「Google との接続を解除」）を確かめた。文書の字は替えず、1.6 で画面と文書の動詞をそろえることを前提にした（字だけの替えで済む） |
| r2-r8 | reader | should | fixed | PRIVACY en :19・:37・:43・:76・:79・:118・:119 | "marker" を "identifier"（"the identifier showing which account you connected"、短くは "the account identifier"）に。利用規約 en の道具の "marker" とも、§4 の "marks" とも別の語になった（`grep` で "marker" 0 件） |
| r2-r9 | reader | should | fixed | PRIVACY :71 | 「（予定の作成・編集・移動・時間の変更・複製・削除と、それを元に戻す操作）」 |
| r2-r10 | reader | should | fixed | TERMS :36（en :40） | r2-t3 と一緒に 2 文に分け、「本アプリの設定で変えられます」（en "in the App's settings"）に |
| r2-r11 | reader | should | fixed | PRIVACY :39（en :43） | 「表の終わりの 3 行のデータは、…作られます」、「鍵・印・Google の予定の控え」（en "the saved copy of Google events"） |
| r2-r12 | reader | should | fixed | PRIVACY :33・:72・:80、TERMS :84（en も） | 「（Google が発行するもの）」、第 7 条「Google カレンダーとやりとりするための Google の窓口」、訳に「スコープ（Google にお願いする許可の範囲）」。3 の 2 の 2 の許可の名前は括弧の中に残した。英語の Limited Use の文は替えていない |
| r2-r13 | reader | nit | fixed | TERMS :34・:36・:84、PRIVACY :64 | 「仕組み」「とき」「変えられます」にそろえた。「アカウントが替わった」は入れ替えの意味なので残した |
| r2-r14 | reader | nit | fixed | TERMS :34、PRIVACY :64 | 「予定を読むのは、アプリを開いたとき、ほかのアプリから戻ったとき、それと開いている間です（開いている間は、くり返し読みます）」。en はもとから読みやすいので替えない |
| r2-r15 | reader | nit | fixed | PRIVACY :63 | 「（この節の 9）」「受け取った鍵」 |
| r2-r16 | reader | nit | fixed | PRIVACY :60（en :64） | 「この機能が入っていない版のアプリには、この節は当てはまりません。」（後の版が出ると約束しない形のまま） |
| r2-r17 | reader | nit | fixed | TERMS :5（en :9） | r2-t9 と一緒に「任意。」を外した（「あなたが選んだときだけ」と同じことのため） |
| r2-r18 | reader | nit | fixed | PRIVACY :56 | 「（直接つないだ Google カレンダーの予定の表示は、この許可とは別です。3 の 2）」 |
| r2-r19 | reader | nit | fixed | PRIVACY :74（en :78） | r2-t1 と一緒に、括弧をやめて 1 文にした（ja「また、あなたが自分でサポートへのメールに書いたり添えたりしたものは、第 12 節のとおりに扱います。」、en "Also, anything you yourself write in, or attach to, an email to support is handled as described in Section 12."） |
| r2-r20 | reader | nit | fixed | PRIVACY :75（en :79） | 「Google アカウントの設定（やり方: <URL>）」（en "(how to: <URL>)"） |
| r2-r21 | reader | nit | fixed | TERMS :35 | 「アプリの中で元に戻します」 |
| r2-r22 | reader | nit | fixed | PRIVACY :15・:64・:72 | 「どのアカウントにつないだかの印」にそろえた（:33・:116 はもとからこの形）。「予定のタイトル」、「この 7 日間に表示した期間」（en "periods"） |
| r2-r23 | reader | nit | fixed | ROWS §6 | r2-t7 と同じ |
| r2-r24 | reader | nit | fixed | TERMS en :68 | 指摘の字のまま |
| r2-r25 | reader | nit | fixed | PRIVACY en :58・:80・:119 | (1) 太字を "The contents of the events the App reads from the device's calendars with this permission are never sent outside the device (…)" に（ROWS §9.2 の 8）。(2) 指摘の字のまま。(3) :119 を "Google account" に（文書の中で "Google Account" は 0 件になった） |

### 4.3 第 3 稿の確かめ

- 番号と行の数は第 2 稿のまま（`wc -l`: ja 142・173、en 146・176）。
- 【要確認】【未確認】は文書の中に 0 件（`grep -c`）。開いている点は `OPEN_POINTS.md` にだけ（1.19 と §3 の 10〜13 を足した）。
- 開発者の名前・メール・サポートページの URL は今の文書と同じ所にだけある（新しい個人の情報は足していない）。
- 今のページの小さな直しの 3 点は替えていない（ja :49・:50・:52 ／ en :53・:54・:56 が `SMALL_FIX_NOW.md` に `grep -cxF` で 1 回ずつ）。
- 替えた文を、次の 5 つの人ごとに読み直した: (1) 今 1.5・1.5.1 を使う人（Google の文はどれも「この機能のある版」「直接つないだとき」の条件の中。PDF の文は今も正しい）、(2) 古い版の人（PDF の書き出しの無い版では、PDF の文は当たる物が無いだけ）、(3) 1.6 が出ない時（3 の 2 は頭の 1 文で当てはまらない。利用規約 第 3 条 第 5 項は「この機能のある版のアプリでは」）、(4) つないだ人・つながない人（ほかの端末が外れる文は「Google に取り消しが届くと」の条件つき。隠す文は「ふつうは」）、(5) 共有のカレンダーを使う人（3 の 2 の 5・§6 の「共有している人にも見える」は替えていない。PDF の例外は共有のカレンダーの予定にも当たる書き方）。
- 確かめの途中で見た所（替えていない）: 3 の 2 の 7・§13・付録 B の「開発者には届きません」は、アプリが Google とやりとりすることについての文で、利用者が自分でサポートに送るものは 3 の 2 の 8 の「また」の文と第 12 節が書いているので、そのままにした。

### 4.4 リードの決め（第 3 稿の後）

| # | だれ | 判定 | 場所 | 中身・わけ |
| --- | --- | --- | --- | --- |
| lead-1 | リード（2026-12-09） | decided (a) | `SMALL_FIX_NOW.md` の頭・§1.3〜§1.5・§2.3〜§2.5・§3・§4、OPEN 1.9・1.19 の (4)、ROWS §10.4、OWNER_SUMMARY | `OPEN_POINTS.md` の 1.19 の (4)（r2-t2 で渡した今のページの PDF の穴）を (a) に決めた: 公開日の今のページの小さな直しに PDF の例外を足す。わけ: 今の「そのデータがアプリの外に送られることはありません」（ja :3 ／ en :7）と、「何をしないか」（:42 ／ :46）、付録 B（:127・:128 ／ :131・:132）は、PDF を書き出す人には正しくない（`docs/SUPPORT.md` :191、`PDFPageRenderer.swift`）。Apple の指針 5.1.1 は正しいポリシーを求める。字は改定後の全文（第 3 稿）の同じ所の PDF の例外の字（ja :5・:54・:167・:168 ／ en :9・:58・:170・:171）をそのまま使い、Google の字と PDF でない例外は入れない。各行に括弧 1 つを足すだけで、今の字は消さない。第 4 節（:51）とカレンダー権限の説明文（:129。OPEN 1.18）は替えない。改定後の全文は替えていない |

- 確かめ: 足した括弧の字が改定後の全文の同じ所にあること、括弧に「Google」の字が無いこと、括弧を取ると今の行と 1 字も違わないこと、Web の行（`app/privacy.html` :33・:73・:153・:154 ／ `app/en/privacy.html` :34・:74・:154・:155。Web の main 3cdb27c）も同じ括弧だけが違うこと。規約の確認ページの道具（その 4 の小さな直しを載せる）も、この形でなければ止まる。

### 4.5 第 3 稿の後の見直し（契約の字）

| # | 目 | 重さ | 判定 | 場所 | 中身・わけ |
| --- | --- | --- | --- | --- | --- |
| r3-c1 | truth | should | fixed | 契約 §6.5（:857）・§8.4 の順 5（:1111）・§13.1 の O-S2（:1394）、§7.6（:963）はリードの第 3 版（7657a1a をこの枝に取り込んだ）。`SMALL_FIX_NOW.md` の頭、ROWS §10.4 | 確かめた: 契約（第 2 版）は §7.6・§6.5・O-S2 で小さな直しを「P-5 の Google でない所」に限り、§8.4 の順 5 は `release151 web` に「今のプライバシーポリシーの小さな直し（§7.6）」を入れさせる。そのとおりにすると、公開日に PDF の例外の 4 行ずつ（ja :3・:42・:127・:128 ／ en :7・:46・:131・:132）が落ちうる。一方、確認ページの 4 は、本人の「規約の改定はこの内容でよい」がこの行にも及ぶと書く。直し: §7.6 はリードの第 3 版の字（PDF の例外と `SMALL_FIX_NOW.md` を書く）のまま、§6.5・O-S2 に PDF の例外と `SMALL_FIX_NOW.md` の §1.3〜§1.5・§2.3〜§2.5・§3 を足し、§8.4 の順 5 で「入れる物は `SMALL_FIX_NOW.md` の全部」とした。§7.6・版の行・§13 の第 3 版の行はリードの字のまま替えていない（リードの枝と同じ字にしておく） |
