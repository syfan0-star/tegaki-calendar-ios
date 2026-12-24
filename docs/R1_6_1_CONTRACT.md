# 1.6.1 の契約（予定の画面の日にちと時刻を、純正の「カレンダー」の形に）

> **版**: 第 9 版（2026-12-24 16 時台 JST。D2 で書いた字を契約に写した版: §7.2 の ja・en-US の 3 点と、§7.3 の「What is new in 1.6.1」の塊と日本語の要約（`docs/store` と 1 バイトも同じ。道具 `whatsnew161` がこの字と店の文を比べる）。どの字も第 7 版のコード（4b46e2a）のふるまいと見比べ、替えた字は無い。ほかに、手元の通しの 3 の括弧（§8.1）を、リードの判断（記録 `docs/R1_6_1.md` の L17 の (d)）の字に直した。docs だけの版で、V のタグの後に入れる。字は 2026-12-23 07 時台 JST に、自分を第 8 版と書いた手元の枝 `r161-w-d2c` で作った（第 8 版の番号は台の守りの版が使ったので、第 9 版にした。記録の L22）。2026-12-23 09 時台 JST に、確認ページの下書きを本人の目で読んだ見直しと、決まりの見直しの指摘を同じ版のまま入れた: 本人に見ていただく所（§0.1・§0.3・§0.4・§0.5・§9）の字（試しのカレンダーの作り方、押す順の番号、iPhone の「＋」、終わりの日付の暦が開く月、結果の送り方、消し方。行の数・端末・見る物は同じ）と、古い字の直し（§3.11・R12・§7.2・§7.3）。アプリの決め（§3.1 の表）、数、V の宣言は替えていない（§13 の第 9 版の行）。第 8 版（2026-12-23 22 時台 JST）は、CI の道具だけの版: iPad mini の台が答えなくなった時に、台 1 つの番を時計で切って 1 回だけやり直す「台の守り」（`docs/ci/BUILD_YML_NOTES.md` の N260。3 つの段。§6.1）、その行の読み方と数え方（§6.1・§8.1）、build.yml の大きさ 327,476 B（§5.6・§6.2）、V をもう一度宣言からやり直す時に何を回すか（§8.1・§8.5）、R29・0n-36・§12.1 の 22。2 回目の V の run 51254629905 が ○ にならない時だけ `r161` に入れる（記録 `docs/R1_6_1.md` の L22）。`Sources`・`TegakiKit`・`Tests`・`project.yml`・`Support` は第 7 版のコード 4b46e2a とバイトまで同じで、本人に見ていただく所（§0・§9）、アプリの決め（§3.1 の表）、写真・テスト・凍結・変異の数と表は替えていない（§13 の第 8 版の行）。第 7 版（2026-12-23 04 時台 JST）は、V の run 51001338929 の止め（記録 `docs/R1_6_1.md` の L18）の手当てと、リードの決め（2026-12-23 03:57 JST。記録の L19）を入れた版: 開いた物のいちばん少ない送りの落ち着かせ（L18。§2.1 の `EventDateSettle`・`layoutDelay`・`EventDateEditor`・`EventDateFormWatch`、§3.2、§5.4、R21・R26・0n-31）、変異 RD-16〜RD-23（今ある組 `r161-q-m1-d` に足す。新しい組・枝は作らない）と 29 行の落ちるはずの表（§5.7・0n-29）、span-app の自分の手書きの撮り直し（`docs/ci/BUILD_YML_NOTES.md` の N229。§6.1）、iPhone の date の 14 枚と繰り返しの 6 枚のガラスの帯 G1・G2（§6.5）、数（単体 1,600・速い道 1,202・build.yml 326,547 B。§5.4・§5.6・§6.2）、D1c の組（§5.7・§8.1）。push の前に、読むだけの見直し（must 0・should 7・nit 12。記録の L19 の「見直しの直し」）の直しを同じ版のまま入れた（05 時台 JST）。本人に見ていただく所（§0・§9）と、アプリの決め（§3.1 の表）は替えていない（§13 の第 7 版の行）。第 6 版（2026-12-22 09 時台 JST）は、D1 の通しの run 50714382836 の読み（記録 `docs/R1_6_1.md` の L15。D1 ○）と、リードの決め（2026-12-22 08:45 JST。記録の L16）を入れた版: 開いた時の送りをもう 1 回（L14。0.6 秒後、同じ物が開いている時、いちばん少ない送りだけ。§2.1・§3.2・§5.4・R21・R26・0n-31）、span-shots の台のガード（L13。N228。§6.1）、変異 RD-15 と 26 行の落ちるはずの表（§5.7・0n-29）、UI テストの 5 の余白の引き（§5.5・0n-16）、【見込み】の数を D1 の数に（§5.4・§5.6）、宣言の所の y を数で（§6.3〜§6.5）、写真モードの `end-before` の題（§3.9）、B3 の参照の 2 行を D1 の写真から作り直した事（§6.3。`tools/shots/ink_ref_xcui.tsv` の :83・:95）。本人に見ていただく所（§0・§9）と、アプリの決め（§3.1 の表）は替えていない（§13 の第 6 版の行）。第 5 版（2026-12-20 16 時台 JST）は、第 4 版を読むだけの見直し（must 0・should 3・nit 7。記録 `docs/R1_6_1.md` の L11）の should 3 つを入れた版: 純正と違う所を「本人の決めで純正と違えるのは分の刻みの 1 か所」と限って書いた（§0.1・§0.3・§3.1 の 9・§3.4・R28・0n-35。ほかの違いは §0.2・0n-10）、D0 の関門 18（手元の 27.3 で純正の「カレンダー」を見比べる。R15・§12.1 の 1）、シミュレータのアプリの zip（保ち 3 日）を D1 と V の通しの run の後すぐ手元に控える（§8.1）。コード・テスト・CI の形と数は第 4 版のまま（§13 の第 5 版の行）。第 4 版（同じ日の 15 時台）は、第 3 版に、本人の 2026-12-20 13:40 の決め「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」（記録 `docs/R1_6_1.md` の L10）を入れた版: 時刻の輪は今の 1.6 と同じ **1 分ずつ**（00〜59 を 1 つずつ）にし、純正の 5 分ずつは写さない（本人の決めで純正と違えるのはここ 1 か所。0n-35）。§0・§1.2〜§1.4・§2.1・§3.1 の 9 と 24・§3.4・§3.12 の DP-2・§4・§5.4・§5.7 の RD-4・§7.3・§7.4・§8.1 の手元の通しの 1・§9 の行 1 と 6・§10 の R4 と R28・§11 の 0n-5・0n-10・0n-29・0n-35・§12.1 の 15 と 19・§12.2 を直した（§13 の第 4 版の行）。第 3 版（同じ日の 15 時台）は、第 2 版に、D0 の手元の試し DP-1〜DP-8 の結果（記録 `docs/R1_6_1.md` の L7）と、D0 の commit 70b73ae の読むだけの見直し（L9）を入れた版: ボタンの字を `DateFormatter` の `.medium`／`.short` に（DP-4・DP-8）、iPhone の横では暦の上の端から見せる（DP-6）、広い時の送りを 2 つに（下の行 → 押した行。DP-6 の 27.3 の切り替え）、DP の数と結果を §3・§5・§8・§10〜§12 に。第 2 版（同じ日の 13 時台）は、第 1 版（同じ日の 12 時台、1.6 を審査に出している間に前倒しで書いた版。本人の 12/20 の依頼と、お尋ね 1 の答え「そろえる」を入れた）を、だれにも見せる前に読むだけの見直し（must 4・should 13・nit 10。記録 `docs/R1_6_1.md` の L6）で直した版。iPad のカードで開いた物の下の行まで送る、断られた「保存」で閉じて赤い字へ送る、1 つだけ・閉じ方・線・送り先を純粋な関数にして変異を単体テストで落とす、道具の写しを 2 つに分けて TestFlight を 1.6 の公開と切り離す、D0 の関門を 1.6 の形に、5 分の輪の丸め、暦と輪の言葉を `L.locale` に、ほか）
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§9 の確かめ表は、TestFlight のビルドが届いた時に、番号を書いて改めてお渡しします（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.6.1 の作業はこの文書に従います。元は、本人の 2026-12-20 の依頼（§1.2。字のまま）、リードの決め L42（版は 1.6.1）、本人へのお尋ね 2 つの答え（§0.3）、下調べの 4 つのメモ（scratchpad の `r161/`: シミュレータで純正の「カレンダー」とてがき 1.6 を押し比べたメモと写真、コードの読み、Web の読み、設計のメモ。repo には写真を入れない。記録 `docs/R1_6_1.md` の L3）。[M7_PLAN.md](M7_PLAN.md) の §1.3（K-1〜K-11）と §4（版の表）。1.6 の契約 [R1_6_CONTRACT.md](R1_6_CONTRACT.md)（以下 C16）の決まりのうち、この文書が書き替えない物（CI の順番・揺れの読み方・承認の commit の守り・道具の形）は、そのまま 1.6.1 にも当てはめます。食い違ったら、この文書が先です。
>
> **材料と行番号**: 第 8 版で足した字の build.yml の行番号は、第 8 版の木（枝 `r161-w-spare`。`r161` 0207371 に `r161-w-guard2` d2e6641 を `--no-ff` で入れた物）の物。それより前の版の字が引く build.yml の行は、第 8 版の木では :1175 より後で 5〜24 行下にずれる（字は同じ）。第 7 版で足した字の行番号は、断りが無ければ第 7 版の候補の木（枝 `r161-w-v4`。コードは c0d7226。D1 の形の通しの run（§8.1）と新しい V で確かめるコード。記録の L19 と、V の run の前に commit する「V の宣言（1.6.1、2 回目。第 7 版のコード）」）の物。第 6 版で足した字の行番号は、断りが無ければ D1 のコード **0405944**（`r161`。第 6 版の V（記録の「V の宣言（1.6.1）」。run 51001338929 で止めた）で確かめたコードと `Sources`・`TegakiKit`・`Tests`・`.github`・`project.yml` が同じで、`tools` は B3 の参照の 2 行（§6.3）だけ違う）の物。それより前の版の字の行番号は枝 `r161` の頭 5231309 の物（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.6 の確かめた commit da70603 と 1 バイトも同じ。`git diff --stat da70603 5231309 -- Sources TegakiKit Tests tools .github project.yml` が空【事実】）。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。印: 【事実】はコードか記録で確かめた事、【観察】は下調べでシミュレータ（iOS 27.2）を押して見た事、【推定】は事実から考えた事、【未確認】は確かめられなかった事（§12.1 にどこで確かめるかを書く）、【見込み】は数の前もっての見積り（D1 で数えて V の宣言に書き直す）。決めどころの番号は **0n-n**（§11。1.6 の 0m-、1.5.1 の 0k- とは別）。変異の番号は **RD-n**（§5.7）。手元の試しの番号は **DP-n**（§3.12）。

---

## 0. まとめ（本人向け）

### 0.1 1.6.1 ですること

- 予定を作る画面・直す画面の「開始」「終了」の行を、**純正の「カレンダー」と同じ形**にします。
- 「開始」と「終了」の行に、**日にちのボタン**（2026/12/20 のような所）と**時刻のボタン**（13:00 のような所）が並びます。2 つの行で、ボタンの位置がそろいます。
- 日にちのボタンを押すと、**その行のすぐ下に月の暦**が開きます。下の行は押し下げられるだけで、隠れません（開いた時に、暦と、そのすぐ下の「終了」の行が見える所まで画面が送られます）。日を選んでも暦は開いたままで、「終了」も同じ長さのまま付いて動くのが見えます。iPhone を横にした時だけは、暦が画面の高さより高いので、暦の上の端（月の名前と矢印）から見え、下は指で送ると見えます（時刻の輪は横でも全部見えます）。
- 時刻のボタンを押すと、同じ所に**時刻の輪**（時と分を回して選ぶ所）が開きます。分は今と同じく **1 分ずつ**（00・01・02…59）動くので、電車やバスの 7:23 のような時刻も、そのまま選べます。純正の「カレンダー」は 5 分ずつですが、**ここだけは、ご希望（2026-12-20）に合わせて純正と違えます**。ほかに、アプリの作りの上で今のままにする所は、下の「変わらないもの」にあります。
- 開くのは**いつも 1 つだけ**です。ほかのボタンを押せば 1 回で切り替わり、**同じボタンをもう一度押すと閉じます**。閉じるために外を押す手間はなくなります。
- 終わりを始まりより前にすると、「終了」の日にちと時刻に**取り消し線**が付きます。今のように黙って直すことはしません。そのまま「保存」を押すと、開いていた暦や輪が閉じて、今と同じ赤い字「終了は開始より後にしてください」が見える所に出て、保存しません（お尋ね 2 の答え）。「開始」を前に動かせば線は消えます。
- 「終日」のスイッチは、いちばん上から**「終了」の下**に移ります。終日の時も、行の名前は「開始」「終了」のままです（今は「開始日」「終了日」に替わります）。
- 暦の**週の始まり**を、アプリの設定（設定 › 週の始まり）に合わせます。今は暦だけ日曜始まりで、月のページ（月曜始まり）とそろっていません。
- 1.6 で入った**繰り返しの「終わり」の日付**も、同じく「押すと下に暦が開く」形にそろえます（お尋ね 1 の答え）。開くのは、ここも含めていつも 1 つだけです。
- ほかのアプリで作った 9:07 のような予定も、ボタンと輪にそのまま 9:07 と出ます。輪を開いて閉じただけでは、時刻は替わりません。
- iPad も同じ使い方です。予定の画面は今と同じく真ん中のカードで、暦と時刻の輪はカードの中の押した行のすぐ下に開き、開いた所と、そのすぐ下の行（「開始」の暦なら「終了」の行）が見えるようにカードの中が送られます。

### 0.2 変わらないもの

- 「開始」を動かすと「終了」が長さを保って付いて来ること（今も純正と同じです）。
- 時刻の分の選び方（今と同じ 1 分ずつ。上のとおり、ここは純正の 5 分ずつに合わせません）。
- 予定を作る時の開き方と最初の時刻（「＋予定」、長押し、枠を描く、投げなわの「予定にする」）。
- タイトルの手書き、「繰り返し」の行の選び方と言葉（「2 週ごと」など）、保存の時の「この回だけ／以降すべて」、カレンダー、場所、メモ。
- iPad の予定の画面の形（真ん中のカード）。純正は「＋」から出る小さな枠ですが、手書きのタイトル欄を広く使えるので今のままにします。
- 「時間帯」の行は付けません（このアプリは端末の時間帯だけを使うためです）。
- キャンセルの時の確かめ（純正は「破棄しますか」と聞きますが、今回のご依頼の外なので今のままです。ご希望があれば別の版で合わせます）。
- 予定の保存のしかた、手書きのデータ、同期、ほかの端末やアプリとの行き来には触れません。新しく覚える設定もありません。
- アプリの画面の字は増えません（今ある「開始」「終了」「終日」などをそのまま使います）。

### 0.3 お尋ねの答え（2 つとも決まりました）

1. 繰り返しの「終わり」の日付も、開始・終了と同じ「押すと下に暦が開く」形にするか → **そろえる**（本人 2026-12-20「1.揃える。」）。
2. 終わりを始まりより前にしたまま「保存」を押した時 → **おすすめのとおり**にします（本人 2026-12-20「2.おすすめで。」）: 「保存」は押せるままで、押すと今と同じ赤い字でお知らせし、保存しません（純正も、線が付いた間も保存のボタンは押せるままでした）。

この 2 つは、決まったとおりに作ってあります。お返事は要りません。

お尋ねとは別に、いただいたご希望（2026-12-20「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」）で、時刻の輪の分は今と同じ **1 分ずつ**にします。

### 0.4 いただく言葉（字のまま）

1. 「**この内容で入れてよい**」— TestFlight の 1.6.1 と確認ページを見ていただいた後。
2. 「**1.6.1 を審査に提出して良い**」
3. 「**1.6.1 を公開して良い**」
4. 「**まとめて良い**」— 公開の後、1.6.1 を次の版づくりの元にする時（アプリの見え方は変わりません）。

1.6 と同じく、4 つを一度にいただいても構いません。**審査に出すのは 1.6 が公開された後**です（1 つのアプリで審査に出せる版は 1 つずつのため）。ほかに伺うのは、年齢区分に新しい問いが出た時だけです。

### 0.5 確かめ表

- **10 行**です（§9）。前の 5 行は iPad、後の 5 行は iPhone で行います。
- どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません。保存する行は、試しのカレンダー「てがきテスト」に保存します（1.6 の時の物は消したので、§9 の準備でもう一度作ります）。
- 押し方と、どうなれば合格かを行ごとに書きます。迷った行は「?」と書いていただければ、こちらで読みます。
- 自動の確かめで分かる事（言葉ごとの見え方、字の大きさを最大にした時など）は表に入れず、こちらで見ます。

### 0.6 日程の目安（外の締め切りはありません。進められる所は前倒しします）

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/20 | この約束（第 1 版〜第 5 版。第 4 版で分を 1 分ずつに）と記録 | このまとめを読む（お尋ねは済み） |
| 12/21〜12/22 | 自動の確かめの準備（版の番号・1.6 のテストの守り・比べる元の写真） | なし |
| 12/22〜12/25 | 作り・テスト・写真 | なし |
| 12/24〜12/26 | 新機能の文（16 の言葉）・サポートページ（日本語・英語）・審査メモ | なし |
| 12/26〜12/28 ごろ | TestFlight 1.6.1（ビルド 39 以上）と確認ページ | 確かめ表（§9）、「この内容で入れてよい」 |
| 1.6 が公開され、確かめ表が全部 ○ になった後 | 審査に提出（手動公開） | 「1.6.1 を審査に提出して良い」 |
| 審査が通った後 | 公開 → 本流にまとめる | 「1.6.1 を公開して良い」「まとめて良い」 |

- TestFlight と確認ページは、1.6 の公開を待たずにお渡しできます（審査に出す道具の準備を、1.6 の公開の前にできる分と後の分に分けました。§8.4）。審査に出すのだけが 1.6 の公開の後です。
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
- 読み（下調べの見比べ【観察】）: 純正の「カレンダー」も、1 回押して日にちと時刻を 1 つの枠に同時に出すことはしない。「開始」「終了」のそれぞれに日にちと時刻のボタンがあり、押した物の編集が**その行のすぐ下に**開き、下の行を押し下げる。開くのは 1 つだけで、ほかのボタンは 1 回で切り替わり、閉じる手間が要らない。これが「一度に変えられる」感じの元。だから 1.6.1 は、**今の浮いた枠（compact の `DatePicker`）を、純正の「下に開く・1 つだけ」の形に替え**、同じカードで見えた周りの細部（黙って直さず線、行の順、終日の行の名前、ボタンのそろい）も純正に合わせる。純正の輪の 5 分ずつだけは、本人の決め（下）で写さず、今の 1 分ずつのまま（第 4 版）。
- 本人の決め（2026-12-20 13:40 JST、字のまま。記録 L10）: 「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」→ 時刻の輪は **1 分ずつ**（分の列は 00〜59 を 1 つずつ。`minuteInterval = 1`。0n-35）。リードは本人に「分は 00〜59 を 1 つずつ回せる形にする」と返した。第 3 版までの 5 分ずつ（純正に合わせた形）は、本人の言葉で替わった（第 4 版）。
- 版（リードの決め L42。0n-1）: 1.6 のすぐ後の小さな版 **1.6.1**（1.4 の後の 1.4.1 と同じ形）。1.7 は 1.5 の残しのまま。理由: 予定の画面の日付のカードだけに触れる（K-1〜K-11 は替わらない、新しいキー 0）。1.7 は重く（手書きのデータ・互換のテスト）、依頼が遅れる。「次回の修正依頼」は次の版と読める。1.7 は 1.6.1 のシートの上に作れる。
- お尋ねの答え（`docs/R1_6_1.md` の L4）: 1 は**そろえる**（本人 2026-12-20「1.揃える。」）。2 は**既定（おすすめ）**のとおり（保存は押せるまま、押すと今の赤い字で保存しない）。本人 2026-12-20 12:39「2.おすすめで。」（L4）。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 「開始」「終了」の行を、日にちのボタン＋時刻のボタンに。押すとその行の下に開く・1 つだけ・同じボタンで閉じる | 0n-3 | Y | D1 |
| 2 | 日にちは `.graphical` の日付だけの `DatePicker`、時刻は別の輪（`UIDatePicker` の `.wheels`、1 分。第 4 版） | 0n-3・0n-5・0n-35 | Y | D1 |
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
- 時刻の輪の 5 分ずつ（純正の形。本人の決めで写さず、今の 1 分ずつのまま。0n-35。第 4 版）。
- 繰り返しのメニューの言葉（「2 週ごと」と純正の「隔週」、「カスタム」）と、1.6 の繰り返しの決まり全部。
- キャンセルの時の「破棄しますか」の問い（別の小さな項目にできる。本人のご希望があれば）。
- 新しい予定の最初の時刻（純正は次の正時から 1 時間。てがきは週・日で 9:00〜10:00、月・年で終日、長押しは 15 分に寄せる。`openCreate` は凍結の字。F-10）。
- 場所・メモ・カレンダーの節、通知（純正の「通知」「オプション」）。
- 終日をオフに戻した時に、純正で一度だけ見えた「終了の輪がひとりでに開く」動き（たまたまに見えるので写さない。0n-10）。
- Web 版（`event-dialog.js` の `moveEnd` は今の直しのまま。Web とアプリを結ぶテストは無い【事実】）。

### 1.5 1.6 から送られたもの

- **1.6 のテストの凍結**: 1.6 の新しいテスト 10 ファイル（§5.1）を `tools/span/TESTS_1_6.sha256` で凍結する（D0。各版が前の版のテストを凍結した形）。
- **比べる元の写真**: 1.6 の V の run 50455455557 の J-4（77 枚）、繰り返しの写真 12 枚、XCUI の添付、Duo の run 50481632574（16 枚）。保ちは 7 日なので、消える前に控える（§6.7 の S0'）。
- **出し方の道具**: 手元の `asc16`・`confirm16`・`d4watch16` を写して 1.6.1 の物を作る（§8.4。写しと、もう分かる値の当てはめ（T0a）は **D3 の前**、1.6 の D5 の後に決まる値の当てはめ（T0b）は **1.6 の D5 の後で D4 の前**。写しても 1.6 の道具は 1 バイトも替わらない）。
- **1.6 の D5 の後片付け**（`r16` を main へ、Web の SUPPORT、日本の店）は 1.6 の契約のとおり。1.6.1 はそれを待ってから main を取り込む（§1.1）。

---

## 2. 構成とファイル所有

| 役 | ファイル | すること |
| --- | --- | --- |
| Y | `Views/EventDateRows.swift`（新しい） | `EventDateField`（1 つだけ・閉じ方・送り先の純粋な関数）・`EventDateChange`・`EventDateRowID`・`EventDatePill`・`EventDateRow`・`EventTimeWheel`（§2.1）。250 行ほど【見込み】 |
| Y | `Views/EventEditorSheet.swift` | `dateSection`（:331-352）を新しい行に。日付の Binding（:394-426 の `startBinding`・`endBinding`）を 4 つに。`@State openField`、`ScrollViewReader`、閉じる・送る `.onChange` と `.onAppear`（§3.2）、`init` で週の始まりと写真モードの `dateShot` を読む。**`save()`（:430〜）・2 つの `.recurrenceScopeDialog`（:270・:275）・「保存」の `.disabled(isBusy)`（:262）・`usesFormSheet` は 1 字も替えない** |
| Y | `Views/EventRepeatSection.swift` | :48 の `DatePicker`（「終わり」の日付）をボタン＋下に開く暦に。`open: EventDateField?`（シートの `openField` を読むだけ）と `onTapDate: (EventDateField) -> Void`（シートのボタンを押した時の関数をそのまま呼ぶ）を足す（1.6 の §2.1 の接点はこの契約が替える。第 2 版で Binding から替えた: 押した時に赤い字も消すため、シートの 1 つの関数を通す） |
| Y | `Persistence/WeekStartChoice.swift` | 暦に渡す `Calendar` を作る関数を 1 つ足す（§3.5。lint L-14 のため、`firstWeekday` を書くのはこのファイルだけ。DP-1 は ○ で、手当て (1) の `pickerLocale` は要らない（第 3 版）） |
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
/// 開け閉めと送り先の決めは全部ここの純粋な関数（単体テストと変異 RD-3・RD-11〜RD-13 で守る。§5.7）。
enum EventDateField: Hashable {
    case startDay, startTime, endDay, endTime, repeatEnd
    /// ボタンを押した後に開いている物: 同じ物なら nil（閉じる）、ほかなら tapped（1 回で切り替え）。
    static func next(open: EventDateField?, tapped: EventDateField) -> EventDateField?
    /// 何かが替わった後に開いている物（閉じ方の決まり。§3.2）。
    static func after(_ change: EventDateChange, open: EventDateField?) -> EventDateField?
    /// 開いた時の送り（§3.2。第 3 版）: ids を前から順に、1 つずつ次の runloop で送る（anchor は全部に同じ物）。
    /// roomy: 開始の物は [.endRow, .startRow]、終了の物は [.allDayRow, .endRow]（開いた物のすぐ下の行 → 押した行。anchor nil）。
    /// .repeatEnd は [.picker(.repeatEnd)]（anchor nil）。狭い時はどれも [.picker(開いた物)] で、暦（.startDay・.endDay・.repeatEnd）は
    /// anchor .top（暦の上の端から見せる。iPhone の横では暦が見える高さより高い。DP-6）、輪（.startTime・.endTime）は nil。
    static func scrollTarget(open: EventDateField, roomy: Bool) -> EventDateScroll
}
/// 送りの中身（scrollTarget の戻り値。第 3 版）。第 6 版（L14）: settles と settleDelay を足した。第 7 版（L18）: layoutDelay を足し、settles を「落ち着かせる」の意味に広げた。
struct EventDateScroll: Equatable {
    var ids: [EventDateRowID]; var anchor: UnitPoint?
    /// 開いた後、配置に関わらずもう一度送るまでの時間（0.6 秒。開く動き .snappy の 0.5 秒の後。EventDateSettle.window の中）。
    static let settleDelay: TimeInterval = 0.6
    /// 落ち着かせの送りの後、もう 1 回送るまでの時間（0.2 秒）。高さの知らせは開いた物の行の物で、Form はその下の行を後の配置
    /// （iPad 13 で 24 ms 後。L18）で動かすので、知らせのすぐ後の送りは古い配置を見ることがある。後の 1 回はその配置の後に当たる。
    /// それでも紙が動かない事がある（L18 の 4 回。わけは分からない）ので、落ち着かせは 1 回の送りでなく、替わるたびの送りに頼る。
    static let layoutDelay: TimeInterval = 0.2
    /// 落ち着かせるか（settleDelay の後と、高さが替わった時にもう一度送る。EventDateSettle）: いちばん少ない送り（anchor nil）だけ true。
    /// 狭い時の暦（anchor .top）は false（1 回だけ。R27）。
    var settles: Bool { anchor == nil }
}
/// 開いた物のいちばん少ない送りの落ち着かせ（第 7 版。L18）。画面の状態だけ（どこにも保存しない）。純粋（単体テストと RD-15・RD-18〜RD-20。§5.7）。
struct EventDateSettle: Equatable {
    var field: EventDateField        // 開いた物
    var since: TimeInterval          // 開いた時（ProcessInfo.systemUptime の秒）
    var laidOut: TimeInterval?       // 開いた物が初めて配置の高さを知らせた時（nil = まだ）。後の知らせでは動かない
    /// 落ち着かせの長さ（2.0 秒）。開いた時か最初の配置の時（遅い方）から数える。人が紙を大きく送る前に終わる。
    static let window: TimeInterval = 2.0
    /// 開いた時の落ち着かせ。target.settles の時だけ（狭い時の暦は nil）。
    static func start(_ field: EventDateField, target: EventDateScroll, at now: TimeInterval) -> EventDateSettle?
    /// 開いた物の高さの知らせ: field が開いた物で、laidOut が nil で、now が since 以後の時だけ laidOut = now。ほかは替えない。
    func heightReported(_ field: EventDateField, at now: TimeInterval) -> EventDateSettle
    /// 今もう一度送るか: target.settles で、field が開いた物で、今も開いていて（open == field）、now が since 以後で、
    /// now − max(since, laidOut ?? since) ≤ window。
    func sendsAgain(_ field: EventDateField, open: EventDateField?, target: EventDateScroll, at now: TimeInterval) -> Bool
}
/// 閉じ方のきっかけ（§3.2）。
enum EventDateChange: Equatable {
    case allDay(Bool)                          // true: 時刻の輪（.startTime・.endTime）だけ閉じる。暦は残す
    case fieldsDisabled(Bool)                  // true: 閉じる
    case refused                               // 「保存」が断られた（dateError か repeatError が nil でなくなった）: 閉じる
    case repeatEndRow(shown: Bool)             // 繰り返しの「日付」の行が無くなった・使えなくなった（false）: .repeatEnd を閉じる
}
/// 送る先の id（ScrollViewReader）。.picker は開いた編集の行、ほかは行と赤い字。
enum EventDateRowID: Hashable { case picker(EventDateField), startRow, endRow, allDayRow, dateError, repeatError }
/// 開いた物の行の中身（§3.2）。読み上げの入れ物で、名前は field.pickerIdentifier（"event.date.picker.startDay" など。UI テストが読む）。
/// 第 7 版（L18）: 配置の高さが替わるたびに、行の中から環境の eventDateEditorHeightChanged を field で呼ぶ（onGeometryChange）。
/// 呼ぶ側の .id(EventDateRowID.picker(field)) は外側のままで、その後に modifier を付けない（Form の行を id の外で包むと scrollTo が
/// その行を見つけない。L18。EventDateWiringTests が字で見る）。
struct EventDateEditor<Content: View>: View { var field: EventDateField; @ViewBuilder var content: () -> Content }
extension EnvironmentValues { var eventDateEditorHeightChanged: ((EventDateField) -> Void)? }   // 既定 nil（何もしない）。シートが Form に置く
/// シートの Form が落ち着かせに知らせる物（第 7 版。L18）。heightChanged: Form の配置の高さが替わった（iOS 18 から
/// onScrollGeometryChange の中身の高さと見える高さ、iOS 17 は Form の枠の高さ）。personScrolled: 人が紙を送った
/// （iOS 18 から onScrollPhaseChange。iOS 17 は無く、窓・形の替わり・キーボードで終わる）。
struct EventDateFormWatch: ViewModifier {
    var heightChanged: () -> Void; var personScrolled: () -> Void
    /// 人の送りの相か: .tracking・.interacting・.decelerating は true、.idle・.animating は false（シートの送りは動きを付けない）。RD-20。
    @available(iOS 18.0, *) static func personScrolls(_ phase: ScrollPhase) -> Bool
}

/// 日にちか時刻を見せる灰色の丸いボタン。templates は同じ種類のボタンの字（自分と、もう一方の行の物）。
/// 見えないまま（.hidden()）重ねて、いちばん広い字の幅にそろえる（読み上げの木には出ない）。
/// ForEach の id は字でなく位置（indices）: 開始と終了の字が同じ時（よくある形）に id が重ならないように。
struct EventDatePill: View {
    var text: String          // 見せる字（dayText・timeText の字。例 "2026/12/20"、"17:00"。§3.4）
    var templates: [String]   // 幅を決める字
    var spokenTitle: String   // 「開始」「終了」、終日は「開始日」「終了日」、繰り返しは「日付」（今あるキー）
    var isOpen: Bool
    var isStruck: Bool        // 呼ぶ所が EventDatePill.isStruck(_:endIsBeforeStart:) で渡す
    var struckNote: String?   // 線の時の読み上げ: EventFormError.endBeforeStart / .endDayBeforeStart の errorDescription（今の赤い字と同じ物）
    var identifier: String    // "event.date.start.day" など（ASCII、訳さない）
    var action: () -> Void
    /// 読み上げのラベル = spokenTitle + " " + text（見える字を必ず含める。「から」を含めない。§5.2 の 1。RD-5）。
    static func label(_ spokenTitle: String, _ text: String) -> String
    /// 線を付けるか: 終了の 2 つ（.endDay・.endTime）で、endIsBeforeStart の時だけ（RD-2）。
    static func isStruck(_ field: EventDateField, endIsBeforeStart: Bool) -> Bool
    /// ボタンの字（§3.4・DP-4。第 3 版）: DateFormatter の dateStyle .medium（日にち）か timeStyle .short（時刻）。locale は L.locale、
    /// calendar（と時間帯）は形の暦（form.calendar）。今の compact の DatePicker と同じ字（ja「2026/12/20」「9:00」、
    /// de「20.12.2026」「09:00」、en_US「Dec 20, 2026」「9:00 AM」（AM の前は U+202F））。templates の字もこれで作る（RD-14）。
    static func dayText(_ date: Date, locale: Locale, calendar: Calendar) -> String
    static func timeText(_ date: Date, locale: Locale, calendar: Calendar) -> String
}
// 値 = 線の時だけ struckNote。開いている時は .isSelected。.buttonStyle(.borderless)（1 行に 2 つのボタン）。
// Button に .accessibilityElement(children: .ignore) を付けない（ボタンの trait が落ちることがある。隠した字は .hidden() で出ない）。

/// 「開始」か「終了」の 1 行。左に名前、右にボタン。形は 3 つ（ViewThatFits）: 1 行 → 2 段（名前の下に右寄せのボタン）→
/// 縦積み（名前・日にち・時刻を 1 つずつ。字の大きさが最大の側）。名前の列も titleTemplates（「開始」「終了」の 2 つ）を
/// 見えないまま重ねて幅をそろえるので、2 つの行の中身の幅が同じになり、ViewThatFits は 2 つの行で同じ形を選ぶ（R24・R25）。
struct EventDateRow: View { var title: String; var titleTemplates: [String]; var day: EventDatePill; var time: EventDatePill? }

/// 時刻の輪: UIDatePicker（.time・.wheels・minuteInterval 1。第 4 版、本人の決め 0n-35）。値を書くのは .valueChanged の時だけ。
/// roundsToMinuteInterval には触れない（1 分の刻みでは丸める先が無い。第 3 版までは 5 分の丸めのために true を書いていた）。
struct EventTimeWheel: UIViewRepresentable {
    static let minuteInterval = 1   // 00〜59 を 1 つずつ（純正の 5 は写さない。単体テストが 1 を見る。変異 RD-4 は 5）
    @Binding var date: Date
    var calendar: Calendar
    var locale: Locale        // L.locale（§3.4。Locale.current ではない）
    /// makeUIView の中身（.valueChanged の target のほか全部）。単体テストが実物の UIDatePicker で読む（RD-4）。
    static func configure(_ picker: UIDatePicker)
    /// updateUIView で setDate するか: コーディネータが最後に置いた値（setDate で置いた値か .valueChanged で読んだ値。
    /// 初めは nil）と形の値の差が 60 秒以上の時だけ（秒だけの差では置かない）。picker.date とは比べない
    /// （回している途中の輪を戻さないため。UIKit の読み返し（DP-2 では 5 分の刻みで切り下げた）にも頼らない。§3.4）。
    static func needsSet(lastSet: Date?, model: Date) -> Bool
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
// init に open: EventDateField?（読むだけ）と onTapDate: (EventDateField) -> Void を足す。「日付」は EventDatePill(.repeatEnd) と、
// open == .repeatEnd の時の暦。開きの状態を自分で持たない（@State に EventDateField を持たない。RD-8）。
// scopeNote・rowNotes・scopeNoteKeys（EventRepeatFormTests が読む static）は替えない。

// Support/ScreenshotMode.swift
enum DateShot: String, CaseIterable { case timed, startDay = "start-day", startTime = "start-time",
    endBefore = "end-before", repeatEnd = "repeat-end" }
// --screenshot-date <値>。無い時・知らない値は nil（今の写真とテストは 1 枚も替わらない）。作る画面の init だけが読む。
// 第 1 版の end-day・end-time は、使う写真もテストも無いので外した（第 2 版。5 つの値）。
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
| 4 | ボタンの字 | 「2026/12/20」「13:00」 | 「2026/12/20」「9:00」 | 今の compact と同じ字: `DateFormatter` の日付 `.medium`・時刻 `.short`（`L.locale`。第 3 版）。DP-4 で、ja・en・de と言葉の違う 5 つの設定の全部で compact と同じ字になったのはこの形だけ（第 2 版の `.abbreviated`・`.shortened` は ja「2026年12月20日」、de「20. Dez. 2026」「9:00」で違った） |
| 5 | 開いている時のボタン | 字の色は替わらない | 字が青くなる | 純正どおり**替えない**。読み上げには `.isSelected` |
| 6 | 日にちを押す | 行のすぐ下に月の暦。下の行は押し下げ | 浮いた枠の暦が「終了」の行を隠す | **行の下に** `.graphical` の日付だけの暦 |
| 7 | 暦の週の始まり | 月曜（何の設定に従うかは【未確認】） | 日曜（`Calendar` の既定の `firstWeekday` 1）。月のページは月曜 | **アプリの週の始まりの設定**（暦だけ） |
| 8 | 日を選ぶ | ボタンがすぐ替わり、暦は**開いたまま**。終了の日も長さを保って付いて来る | 開いたまま。終了は付いて来るが枠の下で見えない | 開いたまま。終了が付いて来るのが見える（開いた時に「終了」の行まで送る。§3.2） |
| 9 | 時刻を押す | 行の下に時と分の輪。**5 分ずつ**。「時間帯」の行もある | 浮いた枠の輪。1 分ずつ。時間帯なし | **行の下に輪・1 分ずつ**（今と同じ。00〜59 を 1 つずつ。純正の 5 分ずつとは本人の決めで違える（本人の決めで純正と違えるのはここだけ。ほかの違いは 0n-10。第 5 版で限った）。0n-35。第 4 版）。時間帯の行は付けない（0n-10） |
| 10 | 開始を動かす | 終了が長さを保って付いて来る | 同じ（`setStart`） | 同じ（`setStart` を替えない） |
| 11 | 1 つだけ・切り替え | 1 つだけ。ほかのボタン（同じ行でも別の行でも）は 1 回で切り替え。同じボタンで閉じる | 浮いた枠 1 つ。隠れた「終了」の行を押すと閉じるだけ | **純正の決まり**（§3.2） |
| 12 | ほかの閉じ方 | 「開始」の名前を押しても何も起きない。タイトルを押すとキーボードが出て、暦は**開いたまま**。ボタンを押すとキーボードは閉じる | 外を押す（その 1 回は飲まれる） | 純正の決まり。ほかに: 終日オン（時刻の輪だけ閉じる）、見るだけ・保存中になった時、繰り返しの「日付」の行が無くなった・使えなくなった時（`.repeatEnd`）、「保存」が断られた時（閉じて赤い字へ送る。`save()` は替えない）。キャンセル・削除・通った保存はシートごと閉じる（か問いが出る）ので何もしない（§3.2） |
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
| 24 | ほかのアプリで作った予定の分（9:07 など） | 【未確認】（純正の輪は 5 分ずつ） | 出て、そのまま残る | ボタンは 9:07、輪も 9:07 を指す（1 分ずつなので、どの分も輪の目の上。第 4 版）。値は輪の `.valueChanged` の時だけ替わるので、輪を開いて閉じただけでは何も書かない（§3.4） |

### 3.2 「1 つだけ」の決まり（0n-3）

- シートに `@State private var openField: EventDateField?` を 1 つ。`Form` を `ScrollViewReader` で包む。
- **`openField` に入れるのは `EventDateField.next(…)` と `EventDateField.after(…)` の戻り値だけ**（`init` の `_openField = State(initialValue:)` を除く）。`EventDateWiringTests` が字で数える（RD-7: 「タイトルに触れたら閉じる」のような直の `openField = nil` を足すと落ちる）。
- ボタンを押す: `titleFocused = false`（キーボードを閉じる）、`dateError = nil`・`repeatError = nil`（赤い字を消す。線は残る。次に断られた時に `.onChange(of: dateError)` が必ず起きるように。日付の Binding の setter も今どおり消す）、`openField = EventDateField.next(open: openField, tapped: f)`（同じ物なら nil、ほかなら f）。動きは `reduceMotion` なら無し、そうでなければ `.snappy`。
- **送り**: `.onChange(of: openField)` で、nil でなければ**次の runloop で**（`DispatchQueue.main.async`。`Form` の行は遅れて作られるので、同じ更新の中で送ると外れることがある。R21。DP-7 の試しでは同じ更新の中でも当たったが、決まりは替えない）`let s = EventDateField.scrollTarget(open:roomy:)` の `s.ids` を前から順に `proxy.scrollTo(id, anchor: s.anchor)`。2 つ目は 1 つ目を送った次の runloop で（第 3 版）。
  - 送る先は、`roomy` の時は**開いた物のすぐ下の行、次に押した行**の 2 つ（開始の物 → `[.endRow, .startRow]`、終了の物 → `[.allDayRow, .endRow]`。anchor は nil ＝ いちばん少ない送り。第 3 版）。わけ: iPad の form sheet は 580×660 pt（横は 580×640）で見える高さは 596 pt（横 576）、暦の行は 405.5 pt（暦 375.5 pt。5 週の月でもいつも 6 週分の高さ）【事実: DP-3・DP-6 の試しのアプリ、27.2・27.3】。開始の行の下に暦を入れると「終了」の行（と「終日」）が見える所の下へ出るので、開いた物だけを送ると §0.1・§9 の行 1 の「終了も付いて来るのが見える」が守れない（R22）。下の行だけを送る第 2 版の形は、27.3 の iPad 13 で開いたまま「終了」の日にち → 「開始」の日にちと切り替えた時に、押した「開始」の行が見える所の上に 20.5 pt 出た（縦 3 回中 1 回、横 2 回中 2 回。27.2 の iPad 13 と iPad mini は 0 回。DP-6。R26）。だから次の runloop で押した行へもう 1 回、いちばん少なく送る。押した行・開いた暦・下の行は合わせても見える高さに入る（暦の行 405.5 pt と 2 つの行で 576 pt より低い）ので、2 つ目の送りで下の行は外れない【推定】。27.3 で揺れが消える事は D1 の後の手元の通しの 6 で見る【見込み】（CI のランタイムは 27.2 で、この揺れは出ない見込み）。
  - 繰り返しの日付（`.repeatEnd`）は開いた暦そのもの（`.picker(.repeatEnd)`）。
  - `roomy` = `verticalSizeClass != .compact && !dynamicTypeSize.isAccessibilitySize`。狭い時（iPhone の横、字の大きさが最大の側）は、どれも開いた物そのもの（開いた物を見せるのが先。下の行は指で送れば見える）。狭い時の暦（`.startDay`・`.endDay`・`.repeatEnd`）は anchor `.top`（暦の上の端、月の名前と矢印から見せる）、輪は nil（第 3 版）。iPhone の横は見える高さが 304 pt で、暦（375 pt）は全部は入らない（上が見えて下が切れる。指で送れば見える）。輪（162 pt）は入る【事実: DP-6】。
  - **初めから開いた形**（写真モードの `start-day` など。`.onChange` が起きない）: `.onAppear` でも同じ送りを次の runloop でする。iPad のカードでは、ずっと下の繰り返しの暦（`repeat-end`）もこれで見える（DP-7・`DateRowsUITests` の 5）。
  - **送りの落ち着かせ**（第 7 版。記録の L14・L18。第 6 版の「もう 1 回の送り」を広げた）: 送りは 1 か所（シートの `scrollToOpen(_:_:)`。`.onChange(of: openField)` と `.onAppear` の両方がここを呼ぶ）で、上の送りの後に `settle = EventDateSettle.start(open, target: s, at: ProcessInfo.processInfo.systemUptime)`（`@State private var settle: EventDateSettle?`。`s.settles` でなければ nil）。落ち着かせている間、次の 3 つのきっかけのどれでも、**今と `EventDateScroll.layoutDelay`（0.2 秒）後の 2 回**、そのつど `settle.sendsAgain(field, open: openField, target: s, at: 今)` を見てから同じ物（`s.ids` と `s.anchor`）を送る（`settleAgain` → `sendSettling`。`s` はそのつど `scrollTarget(open:roomy:)` で作る）:
    - (a) 開いてから `EventDateScroll.settleDelay`（0.6 秒）後（`DispatchQueue.main.asyncAfter`。第 6 版の 1 回）。
    - (b) 開いた物の配置の高さが替わった時（`EventDateEditor` の体の `onGeometryChange` → 環境の `eventDateEditorHeightChanged`）。その最初の 1 回で `settle = settle?.heightReported(field, at: 今)`（窓を最初の配置から数える）。
    - (c) Form の配置の高さが替わった時（`EventDateFormWatch` の `heightChanged`。iOS 18 から `onScrollGeometryChange` の中身の高さと見える高さ、iOS 17 は Form の枠の高さ）。今開いている物（`openField`）の送り。
    - 終わり（`settle = nil` か `sendsAgain` が false）: ほかの物が開いた・閉じた（今開いている物と比べる）、形の値が替わった（`.onChange(of: form) { settle = nil }`）、人が紙を送った（`EventDateFormWatch` の `personScrolled`。iOS 18 から `onScrollPhaseChange` の `.tracking`・`.interacting`・`.decelerating`）、キーボードが出る（`UIResponder.keyboardWillShowNotification`）、開いた時か最初の配置の時（遅い方）から `EventDateSettle.window`（2.0 秒）を過ぎた。iOS 18 からは、指やトラックパッドの送りで終わるので、人が送った後は送らない。iOS 17 には送りの相が無く、窓・形の替わり・キーボードでだけ終わる（窓の中の人の送りを戻すことがありうる。iOS 17 では回していない【未確認】。§12.1 の 21）。VoiceOver などシステムの送り（`.animating`）は人の送りと数えない。窓の後は送らない。`settle` に入れるのはこの 5 か所（`start` 1・`heightReported` 1・nil 3）だけ。
    - わけ: `.graphical` の暦は初めに描く高さより低く置かれ（324.5 pt）、23〜56 ms 後に 375.5 pt になる（UIKit が開くたびに「UICalendarView's height is smaller than it can render its content in」を 2 回出す）。Form は暦の下の行を、その後の配置（iPad 13 で 24 ms 後）で動かす。いちばん少ない送りが古い配置の上で走ると、下の行は見える所にあるので紙は動かず、その後に下の行がカードの下へ出る。開いた時のシートの最初の配置には手元で 0.3〜0.7 秒かかり、その間メインのキューが塞がるので、次の runloop の送りも 0.6 秒後の送りもその配置の後まで待たされ、暦が伸びる前か Form が行を動かす前に走ることがある（L18: 手元の 27.2 の iPad 13 で第 6 版の形は de を 105 回開いて 10 回「Ende」がカードの下。V の run 51001338929 の de の写真も同じ形。D1 の run 50677518462 の iPad の `DateRowsUITests` の 2 の落ち（L14）も同じ順）。時刻で決めた送りは配置がいつ来るかに頼るので、配置の高さの替わりを見て送り、次の配置の後にもう 1 回送る。配置の後の送りでも紙が動かない事がある（L18 の基の落ち 6 回のうち 4 回。わけは分からない）。手当ては 1 回の送りに頼らず、落ち着かせの間に替わるたびに送る事に頼る（手当ての記録では 20 回とも、配置の 0〜5 ms 後に紙が動いた）。いちばん少ない送りは見えている行を動かさないので、合っている時は何も替わらない。窓の後に伸びた時は追わない（人とぶつからない事を先にする）。
    - **狭い時の暦（anchor `.top`）は落ち着かせない**（`start` が nil。今どおり 1 回だけ。暦の上の端は下が伸びても動かず、送り直すと、下の週を見ようと送り始めた指の下で紙を戻すため。R27）。動きは足さない（Reduce Motion で替わる所は無い）。`scrollTarget` の返す物は替えない（RD-13 はそのまま）。
    - 行の `.id(EventDateRowID.…)` の後に modifier を付けない（Form の行を id の外で包むと、`scrollTo` がその行を見つけない【事実: L18 の手元の診断の組み】）。開いた物の高さは行の中（`EventDateEditor` の体）で読む。`EventDateWiringTests` が字で見る（RD-23）。
    - 変異: `settles` をいつも false は RD-15、ほかは RD-16〜RD-23（§5.7）。
- **閉じ方**（全部 `EventDateField.after(_:open:)` を通す）:
  - `.onChange(of: form.allDay)` → `.allDay(on)`: オンで時刻の輪（`.startTime`・`.endTime`）を閉じる。暦は閉じない。
  - `.onChange(of: fieldsDisabled)` → `.fieldsDisabled(on)`: true で閉じる。
  - `.onChange(of: repeatEndRowShown)` → `.repeatEndRow(shown:)`: `repeatEndRowShown` は、繰り返しの「日付」の行があって使える事（`form.repeatPick.frequency != nil && form.repeatEndKind == .date && !(fieldsDisabled || form.repeatNow.lock != .open)`。`EventRepeatSection` の行の条件と `disabled` の式と同じ）。false で `.repeatEnd` を閉じる（行が消えたまま開いた形を持つと、行が戻った時に暦がひとりでに開くため）。ほかの開いた物はそのまま。
  - `.onChange(of: dateError)`・`.onChange(of: repeatError)` → nil でなくなったら（「保存」が断られた）`.refused` で閉じ、次の runloop で赤い字（`.dateError`・`.repeatError`）へ送る。断られた時に終わりの輪が開いていると、赤い字（日付の節の下）が iPad のカードの見えない所に出て、本人には「何も起きない」ように見えるため。**`save()` は 1 字も替えない**（赤い字を置くのは今の `save()`。シートはその替わりを見るだけ。題の誤りは今どおり `titleFocused = true` で、開いた物は閉じない）。
  - キャンセル・削除・通った保存: シートごと閉じる（か問いが出る）ので何もしない。
- タイトルに触れても閉じない（純正どおり）。
- 開いた物の下の行: `dateSection` の中で、開いた行のすぐ後に編集の行を 1 つ入れる。編集の行は `.id(EventDateRowID.picker(<場合>))` と `.accessibilityIdentifier("event.date.picker.<場合>")`（UI テストが読む）。「開始」の行（`.startRow`。第 3 版）・「終了」の行・「終日」の行・2 つの赤い字にも `.id(EventDateRowID.…)` を付ける。
- 繰り返しの「終わり」の日付（`.repeatEnd`）も同じ `openField` を使う（`EventRepeatSection` に `open: openField` と、シートのボタンを押した時の関数 `onTapDate` を渡す。節は開きの状態を自分で持たない）。だから日付の行の物が開いている時に「終わり」の日付を押すと、そちらへ切り替わる。

### 3.3 形の部品（`EventEditorForm`。0n-4・0n-19）

- 形は今どおり、日（`DayKey`）と分で持つ（`startDay`・`startMinute`・`endDay`・`endMinute`。終日は最後の日を含む形）【事実: :117〜】。
- `setStartDay(day)` = `setStart(allDay ? day.startOfDay : date(day, minute: startMinute))`。`setStartTime(minute:)` = `setStart(date(startDay, minute: minute))`。どちらも `setStart` の「長さを保つ」をそのまま使う。
- `setEndDay(day)`・`setEndTime(minute:)` は、その部分だけを置く。**直さない**。だから「時刻を先に、日を後に」でも「日を先に、時刻を後に」でも同じ結果になる（今は 12/20 22:00〜23:00 を「翌 1:00」にする時、押す順で結果が違う【事実: コードの読み】。新しい形はこの弱さを無くす。§5.4 のテスト）。
- `setEnd(_:)` は名前を残し、直しを外す（`:313` の `endDay = last < startDay ? startDay : last` と `if end <= start` の＋1 時間を消す）。型の注（「終わりが始まりより後でなければ直す」）と、Web 版の `moveEnd` と違うことの注を直す。
- `init`・`setAllDay`・`draft()`・繰り返しの関数は替えない。開いた予定の終わりが始まり以前なら、今どおり `init` が直す。`draft()` の確かめ（`endBeforeStart`・`endDayBeforeStart`）が保存の守りのまま。
- `endIsBeforeStart` = `allDay ? endDay < startDay : end <= start`。終日で同じ日は線を付けない。

### 3.4 時刻の輪（`EventTimeWheel`。0n-5・0n-35）

- **分は 1 分ずつ**（第 4 版。本人の 2026-12-20 13:40 の決め「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」。0n-35）。分の列は 00〜59 を 1 つずつ回す。今の 1.6 の浮いた枠の輪と同じ刻みで、純正の 5 分ずつは写さない（本人の決めで純正と違えるのはここ 1 か所。ほかの違いは 0n-10。第 5 版で限った）。
- `UIDatePicker` を `UIViewRepresentable` で包む形は第 3 版のまま残す（SwiftUI の `.wheel` の `DatePicker` も 1 分ずつだが、DP-2・DP-3・DP-7 で測ったのはこの包みの形で、形を替えると測り直しが要る。値を書く時（下の `.valueChanged` だけ）と `setDate` の決まりを字で持てる。分の刻みを `configure` に字で書き、実物の `UIDatePicker` で単体テストできる）。`makeUIView` は `Self.configure(picker)` と `.valueChanged` の target だけ。`configure`: `.datePickerMode = .time`、`.preferredDatePickerStyle = .wheels`、`.minuteInterval = Self.minuteInterval`（**1**。UIKit の既定も 1【事実: SDK の `UIDatePicker.h` の字「default is 1」】だが、既定に頼らず字で書いて決める。単体テストが 1 を見るので、純正に合わせて 5 にする変異 RD-4 は落ちる）。`roundsToMinuteInterval` は置かない（既定のまま。1 分の刻みでは丸める先が無く、形の値はいつも分にそろっている【事実: `EventEditorForm` は日と分で持ち、`date(_:minute:calendar:)` で日時を作る。`Views/EventEditorForm.swift:79-91`・`:337`】）。第 3 版までの `.minuteInterval = 5`・`.roundsToMinuteInterval = true`（5 分の目に丸めるための決め）は外した。`configure` は単体テストが実物の `UIDatePicker` で読む（§5.4・RD-4）。
- `updateUIView`: `calendar`・`timeZone`・`locale`（`L.locale`。0n-30）は**替わった時だけ**置く（毎回置くと輪を作り直すことがある）。`isEnabled`（環境の）。`setDate(_:animated: false)` は `needsSet(lastSet:model:)` が true の時だけ。コーディネータが**最後に置いた値**（`setDate` で置いた値か、`.valueChanged` で読んだ値。初めは nil）を持ち、形の値との差が 60 秒以上の時だけ置いて、`lastSet` を替える。この決まりは 1 分の刻みでも残す: (1) **`picker.date` とは比べない**ので、回している途中にほかの状態が替わって `updateUIView` が呼ばれても、輪を戻さない（コーディネータの値と形の値はどちらも替わっていない）【推定】。UIKit が `picker.date` をどう読み返すかにも頼らない（DP-2 では 5 分の刻みで 9:07 を 9:05 と切り下げて読んだ。1 分の刻みでは分にそろった形の値はそのまま読める見込み【推定】）。(2) **60 秒の閾値**で、秒だけの差では置かない（輪やほかの所から来る値が秒を持つことがある。形は `setStart` で分にそろえ直す【事実: `EventEditorForm.swift:304` の注】）。
- **値を書くのは `.valueChanged` の時だけ**（コーディネータの 1 か所。書く時に `lastSet` も替える）。だから輪を開いて閉じただけでは、形に何も書かない（ほかのアプリの 9:07 の予定は、ボタンも輪も 9:07 で、回さなければ 9:07 のまま）。輪を回すと、止まった所の分（例 9:08）が書かれる。
- DP-2 の結果の使い方（第 4 版）: DP-2 は 5 分の形（`minuteInterval = 5`・`roundsToMinuteInterval = true`）で測った。(a) `setDate` では `.valueChanged` が来ない、(c) `updateUIView` を何度呼んでも `setDate` しない、(d) 回すと `.valueChanged` で書かれる、は分の刻みに関わらない所なので 1 分でも当てにする【推定】。(b) の切り下げは 1 分の形では当たらない。1 分の形の確かめは、D1 の写真 `start-time`、D1 の後の手元の通しの 1（§8.1）、本人の確かめ表の行 1・6（§9）。
- 輪の行の高さ: `UIViewRepresentable` は `Form` の行で高さが決まらないことがあるので、`sizeThatFits` で `UIDatePicker` の `intrinsicContentSize`（輪は約 216 pt）を返す（R23）。DP-3 で、輪の行は 216 pt（セル 246 pt）、暦の行も切れ・跳ねが無かった（27.2・27.3。輪は 5 分の形で測った。分の刻みで輪の高さは替わらない見込み【推定】。D1 の写真 `start-time` で見る）。`sizeThatFits` が無くても 216 pt だったが、字で決めるために残す。
- 言葉: ボタンの字（`EventDatePill.dayText`・`timeText` ＝ `DateFormatter` の `dateStyle = .medium`・`timeStyle = .short`。第 3 版、DP-4。第 2 版の `Date.FormatStyle` の `.abbreviated`・`.shortened` は ja・de で今の compact と違う字になった）・暦・輪はどれも **`L.locale`**（アプリの字と同じ言葉と端末の地域。`Support/L10n.swift:24-26` の注のとおり `Locale.current` とは言葉が違うことがある）。暦には `.environment(\.locale, L.locale)`、輪には `locale` で渡す。シート全体には付けない（ほかの部品の今の見え方を替えない。0n-30）。
- 時刻つきの日付の暦と時刻を 1 つの `.graphical` に入れない（条件で入れた時に時刻の所が切れる不具合が報告されている【事実: Web の読み、FB13699023】）。

### 3.5 暦と週の始まり（0n-9。lint L-14）

- 暦: `DatePicker("", selection:, displayedComponents: [.date]).datePickerStyle(.graphical).labelsHidden().environment(\.calendar, pickerCalendar).environment(\.locale, L.locale)`。終了の暦に `in:` の幅を付けない（純正と同じく、線の形に行けるように）。
- `pickerCalendar` は、シートの `init` で 1 回、`WeekStartChoice.pickerCalendar(form.calendar, weekStart: WeekStartChoice.current)` で作る。暦（日付の行の 2 つと繰り返しの日付）と輪は、どれもこの `pickerCalendar` を使う（`EventDateWiringTests` が字で読む。RD-10）。
- **lint L-14**（`tools/l10n/lint.py`）は、アプリのコードで `Persistence/WeekStartChoice.swift` の外に `firstWeekday` か `firstDayOfWeek` の字があると落とす【事実】。下調べの設計のメモは「L-14 は地域の話で当たらない」と書いたが誤り。だから `firstWeekday` を書く関数は `WeekStartChoice.swift` に置く。シートと新しいファイルには `firstWeekday` の字を書かない（`WeekStart.firstWeekday`（Kit の `DayKey.weekday` の 1/0）とも混ぜない: `Calendar.firstWeekday` は 1 = 日曜、2 = 月曜）。
- `CalendarRootScreen` は替えない（F-10）。週の始まりは今ある `weekStart.setting` を `WeekStartChoice.current` で読むだけ（新しい保存の名前は無い）。
- `.graphical` は `calendar.firstWeekday` に従う【事実: DP-1】（R6。iOS の版によって locale に従うという報告があった）。DP-1 で、地域の既定が日曜の ja_JP・en_US と、月曜の en_GB・de_DE の 4 つ × `firstWeekday` 1/2 の 8 通りとも、27.2・27.3 の 3 機種で、1 で日曜始まり・2 で月曜始まりだった。だから下の手当ては要らない（第 3 版。試しでは (1)・(2) も 8/8）。第 2 版の字（従わなければ、次の順で手当てする（契約の版を上げる））: (1) 暦の locale を `@fw=mon`・`@fw=sun` 付きにする（`WeekStartChoice.pickerLocale(_:weekStart:)`。L-14 のため同じファイル。暦の見た目にだけ使う）、(2) `UICalendarView`（iOS 16 から。暦に従う）を同じ形で包む。iOS 17〜26 では見ない（手元にそのランタイムが無く、入れるにはダウンロードが要る。§12.1。外れても暦の列の並びだけで、選んだ値は替わらない）。

### 3.6 線と保存（0n-4・0n-12）

- 線: 終了の日にちと時刻の 2 つのボタンに `.strikethrough(isStruck)`。`isStruck` は呼ぶ所が `EventDatePill.isStruck(<場合>, endIsBeforeStart: form.endIsBeforeStart)` で渡す（RD-2）。読み上げの値は今の赤い字と同じ物を `EventFormError.endBeforeStart.errorDescription`（時刻つき）・`EventFormError.endDayBeforeStart.errorDescription`（終日）から取る（キーを 2 か所に書かず、字のずれを起こさない）。
- 線の間、言葉は出さない。「保存」は押せるまま（`.disabled(isBusy)` を替えない）。押すと今の `save()` → `draft()` の道で `dateError` が赤い字で出て、保存しない。シートは `dateError` の替わりを見て、開いた物を閉じ、赤い字へ送る（§3.2）。**`save()` は 1 字も替えない**。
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
- 見本の作る画面は終日なので、`timed`・`start-day`・`start-time`・`end-before` は `setAllDay(false)` で時刻つきにしてから最初の `openField` を置く（`timed` は何も開かない、`start-day` は `.startDay`、`start-time` は `.startTime`）。`end-before` は `setEndTime(minute: startMinute - 60)`（線の形）で、`.endTime` を開く（断られた「保存」で輪が閉じる事を UI テストの 4 で見るため）。`repeat-end` は繰り返しを「毎週」・終わりを「日付」にして `.repeatEnd` を開く。初めから開いた形は `.onAppear` で送る（§3.2）。
- **`end-before` の題**（第 6 版。記録の L12 の nit 1、リードの決め L16）: `end-before` は、作る画面の題が空の時に、今あるキー `demo.event.weeklyMeeting`（1.6 の `repeatTitle` と同じキー。新しいキーは 0）の字をその言葉で入れる（`ScreenshotMode.dateTitle(_:language:)`・`DateShot.apply`。`Support/ScreenshotMode.swift:816`・`:327`）。わけ: `draft()` は日付より先に題を確かめるので、題が空だと「保存」が `emptyTitle` で止まり、日付の赤い字が出ず、UI テストの 4 が輪の閉じを見られない（UI テストは題の欄に触れない。0n-16）。ほかの 4 つの値（`timed`・`start-day`・`start-time`・`repeat-end`）は題を入れない（写真とテストで「保存」を押さない）。`DateShotTests` が読む。
- `--screenshot-date` を付けない作る画面は今どおり終日（UI テストの 3 が終日の形をこれで見る。スイッチを押さない）。
- `Sheet` の場合（11）には足さない（F-4）。

### 3.10 見るだけ・保存中

- `fieldsDisabled`（見るだけか保存中）の間、ボタンは使えない（字は読める）。開いていた物は閉じる。1.6 の鍵（繰り返しの行だけを見るだけにする）は替えない。

### 3.11 読み上げ・字の大きさ・狭い幅

- ボタンの読み上げのラベルは「名前＋見える字」（例「開始 17:00」。`EventDatePill.label`）。値は線の時だけ今の赤い字。開いている物は `.isSelected`。ボタンの trait（`.isButton`）が残る（`Button` に `.accessibilityElement(children: .ignore)` を付けない）。見えない幅の字は `.hidden()` で読み上げに出ない。
- 字の大きさ: `ViewThatFits` で 1 行 → 2 段 → 縦積み（AX の大きさ）に落ちる。名前の列も 2 つの名前の幅にそろえるので、2 つの行はいつも同じ形（§2.1・R24・R25・DP-8）。ボタンは `fixedSize`。暦と輪はシステムが大きくする。
- 狭い幅（Duo の外の画面、Slide Over、Stage Manager、de・fr）: 1 行・2 段・縦積みのうち、入る形になる（2 つの行はいつも同じ形）。Duo の写真は目で読む（§6.4）。
- Reduce Motion: 開け閉めの動きを付けない。

### 3.12 手元の試し（DP。D0 の中。手元だけ。CI を使わない）

手元ではアプリを組めない（XcodeGen が無い。C16 §8.1 の「ビルドの出どころ」）ので、1.6 の P0 と同じく `swiftc` の単独の試しのアプリを使い捨てのシミュレータで動かす。ランタイムは iOS 27.2 と **27.3**（手元に両方ある【事実: 2026-12-20 の `xcrun simctl list runtimes`】。本人の端末は 27.3）。DP-6・DP-7 の試しのアプリには、シートと同じ節の並び（タイトルの節と iPad の注、日付の節、繰り返しの節、カレンダーの節、場所、メモ）を置いた `Form` を、iPad では form sheet で出す。見込みを回す前に書き、結果は `docs/R1_6_1.md` に写す。

| # | 確かめる事 | 合格 | 落ちた時 |
| --- | --- | --- | --- |
| DP-1 | `.graphical` の日付の暦の週の始まりが `calendar.firstWeekday` に従う。ja_JP・en_US（地域の既定は日曜）と en_GB・de_DE（既定は月曜）の 4 つ × `firstWeekday` 1/2 の 8 通り、27.2 と 27.3 | 8 通りとも、1 で日曜始まり・2 で月曜始まり | §3.5 の手当て (1) `@fw=` の locale、だめなら (2) `UICalendarView`。契約の版を上げる（R6） |
| DP-2 | `UIDatePicker`（`configure` の形: `.wheels`・`minuteInterval = 5`・`roundsToMinuteInterval = true`）を包みの形で使い、9:07 を置く。(a) `.valueChanged` が来ない、(b) `picker.date` が 5 分の目に丸めて読める（見込み。9:05 か 9:10）、(c) ほかの状態を替えて `updateUIView` を何度呼んでも `setDate` が呼ばれず（`lastSet` が 9:07 のまま）、形の値も 9:07 のまま、(d) 輪を回すと `.valueChanged` で 5 分の目の値が書かれる（第 3 版までの 5 分の形の試し。第 4 版で輪は 1 分ずつになった。1 分の形での当てにし方は §3.4） | (a)・(c)・(d)。(b) はどちらでも記録 | (a) が × なら、値を書く所に「ユーザーの操作の時だけ」の印を足す。(b) が丸められないなら §3.4 の注を直すだけ。(c) が × なら `needsSet` と書く所を直す。§3.4 を直し、版を上げる |
| DP-3 | `Form` の行に条件で入れた `.graphical` の暦と輪（`UIViewRepresentable`・`sizeThatFits`）が、入れた時・6 週の月に替わった時に切れない・跳ねない。輪の行の高さが輪の高さ（約 216 pt）になる | 切れない・高さが合う | 暦の行に決まった `minHeight`、輪の行に `.frame(height:)`（R2・R23）。DP-3 は ○ で要らない（第 3 版） |
| DP-4 | ボタンの字の形（`Date.FormatStyle` の日付 `.abbreviated`・時刻 `.shortened`、`L.locale`）が、今の compact の `DatePicker` の字と ja・en・de で同じ。加えて、アプリの言葉と端末の言葉が違う時（`-AppleLanguages (en)` と `-AppleLocale ja_JP`、端末の言葉がアプリに無い時 `-AppleLanguages (sv)`。第 2 版の ko はアプリの 10 の言葉に入っていた）に、ボタンの字・暦の月の名前・輪の午前/午後がアプリの字の言葉にそろう | 同じ・そろう | 形を選び直し、§3.1 の 4・§3.4 を直す |
| DP-5 | 1 つの `Form` の行の 2 つの `Button`（`.borderless`）が、押した方だけ動く | 押した方だけ | 行の作りを替える（R3）。指で押した時は手元で測れない（合成の触れが `.borderless` の SwiftUI のジェスチャーに届かない）ので、CI の `DateRowsUITests` の 1（iPhone と iPad）で見る。D1 でそこが落ちたら、テストでなく行の作りを替える（第 3 版） |
| DP-6 | iPad 13 の縦・横と iPad mini の縦の form sheet、iPhone の縦で、「開始」の日にち・時刻のボタンを押した後（§3.2 の送り）、開いた物と「終了」の行の frame が見える所に入る。「終了」の物を開いた後、開いた物と「終日」の行も同じ。iPhone の横では開いた物が見える所に入る | 全部入る | 送り先を直す。保てない形があれば §0.1・§9 の字を直し、版を上げる（R22） |
| DP-7 | (a) 開いた直後に次の runloop で送ると当たる（同じ更新の中で送った時との比べも記録）、(b) `openField` が初めから入った形で `.onAppear` から送って当たる（iPad の form sheet で、いちばん下の繰り返しの暦）、(c) 断られた「保存」の形（終わりの輪を開いて `dateError` を置く）で、輪が閉じて赤い字が見える所に入る | (a)〜(c) | 送る時を直す（`.task` で 1 回待つなど）。§3.2 を直し、版を上げる（R21） |
| DP-8 | 字の大きさ AX5 と de と pseudo（`-NSDoubleLocalizedStrings YES`）で、2 つの行が同じ形（1 行・2 段・縦積みのどれか）を選び、ボタンが切れない | 同じ形・切れない | 行の形を直す（R24・R25） |

**結果**（第 3 版。記録 `docs/R1_6_1.md` の L7。2026-12-20 13:45〜15:24 JST、使い捨てのシミュレータ 6 台 ＝ iPhone 17・iPad Pro 13-inch (M5)・iPad mini (A17 Pro) × iOS 27.2・27.3。見込みは回す前に書いた）:

- **DP-1 ○**: 8 通りとも暦は `calendar.firstWeekday` に従った（3 機種 × 2 ランタイム）。§3.5 の手当ては要らない。R6 は 27.2・27.3 で閉じた（17〜26 は見ない。§12.1 の 5）。
- **DP-2 ○**: (a)・(c)・(d) ○。(b) は**切り下げ**（9:07 → 9:05、9:02 → 9:00、9:58 → 9:55）。`picker.date` と比べる素朴な形は 20 回とも `setDate` を呼んだ。§3.4 と §2.1 の注を直した。**第 4 版**: 本人の決め（0n-35）で輪は 1 分ずつになり、(b) の切り下げは当たらなくなった。(a)・(c)・(d) は分の刻みに関わらない所なので、1 分の形でも当てにする【推定】。`needsSet`・`lastSet` と「値は `.valueChanged` だけ」は残す（§3.4）。
- **DP-3 ○**: 暦の行は iPhone 361 pt（暦 331 pt）・iPad 405.5 pt（暦 375.5 pt）で、5 週・6 週の月で替わらない（暦はいつも 6 週分の高さ）。切れ・跳ねは無い。輪の行 216 pt（セル 246 pt）。`minHeight`・`.frame(height:)` は要らない。
- **DP-4 ×**: `.abbreviated`・`.shortened` は ja・de で今の compact と違った（ja「2026年12月20日」と「2026/12/20」、de「20. Dez. 2026」「9:00」と「20.12.2026」「09:00」。en は同じ）。言葉がそろう方は ○。8 つの設定の全部で compact と同じ字になったのは `DateFormatter` の `.medium`／`.short` だけ → §3.1 の 4・§3.4・§2.1 をこれにした（0n-34、RD-14、§5.4 のテスト）。
- **DP-5 ○（読み上げの activate、4/4）**: 指で押した時は手元で測れない → CI の `DateRowsUITests` の 1（iPhone・iPad）で見る（§5.5・R3）。
- **DP-6 ×（一部）**: 契約の 4 つの形（iPad 13 の縦・横、iPad mini の縦、iPhone の縦）は 4 つのボタンとも 2 ランタイムで ○。iPhone の横は、暦（375 pt）が見える高さ（304 pt）に入らない（輪は入る）→ §0.1・§3.2（狭い時の暦は anchor `.top`）・§8.1 の手元の通しの 3 の字を直した（§9 の行 9 は輪なので替えない）。27.3 の iPad 13 で開いたまま「終了」の日にち → 「開始」の日にちと切り替えると、押した行が見える所の上に 20.5 pt 出た（5 回中 3 回）→ 広い時の送りを 2 つにした（§3.2・§2.1・RD-13・R26）。iPad の横は、試しのアプリから向きを替えられず、横だけの双子（`UIRequiresFullScreen` true）で測った（本物は false）→ 手元の通しの 6 で本物を見る。
- **DP-7 ○**: (a)〜(c) ○。送らないと iPad で暦が外れる（送りが要る事の確かめ）。同じ更新の中で送っても 3/3 当たったが、次の runloop の決まりは替えない。
- **DP-8 ×（一部）**: 118/120。2 つの行はいつも同じ形を選んだ（120/120）。× は iPhone の ja の AX5 で `.abbreviated` の 2 つ（ボタン 435 pt が行の中身の幅 330 pt に入らない）。`.medium`（297 pt）は入る → DP-4 の直しで閉じた（R25）。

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
- **ほかの版・ほかのアプリとの行き来**: 予定のデータの形が同じなので替わらない。輪は今と同じ 1 分ずつなので、選べる分も保存される分も 1.6 と同じ（第 3 版までの「5 分の輪を回すと分が 5 分の目に寄る」替わりは、第 4 版で無くなった。§3.4・0n-35）。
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
- 1.6 の写真が宣言の所の外で 1 px も替わらない: J-4 の 77 枚（宣言の所がある 3 枚を除く 74 枚は全部、3 枚は宣言の所の外）、Duo の 16 枚（宣言の所がある 1 枚を除く 15 枚は全部）（§6.3・§6.4。§5.6 の数も同じ数え方）。

### 5.4 新しい単体テスト・書き直す単体テスト（凍結でない）

`EventEditorFormTests`（どの `TESTS_*` にも無い【事実】。今 9 本）:
- `testSetEndCorrections`（:142-160）を `testSetEndKeepsAnEarlierEnd` に書き直す: 終わりは置いたまま、`endIsBeforeStart` が true（時刻つきの `<` と `==`、終日の `<`）。終日の同じ日は false。
- 足す: `testSetStartDayKeepsMinuteAndDuration`（時刻つき、終日 3 日 9〜11 日 → `draft` で 12 日 0:00 の終わり）、`testSetStartTimeKeepsDayAndDuration`（日をまたぐ: 22:00〜23:00 を 23:30 に → 翌 0:30）、`testEndDayAndTimeInEitherOrder`（12/20 22:00〜23:00 を「翌 1:00」に: 時刻→日でも日→時刻でも 12/21 1:00）、`testAllDayWithAStruckEnd`（終日オンで日で比べる、オフで `setAllDay` の＋1 時間）、`testStartMoveClearsAStruckEnd`、`testDraftRefusesAStruckEnd`（今の 2 つの誤りと字）、`testSetStartDayAcrossDaylightSaving`（America/New_York の暦で、夏時間の始まる 2027-03-14 へ開始の日を動かす: 時刻つき 9:00〜10:00 は同じ時計の時刻と長さ、終日 3 日は日数を保つ。R7）。

新しいクラス（3）:
- `EventDateRowsTests`（純粋な関数と実物の部品）:
  - `EventDateField.next`: nil から開く、同じ物で nil、ほかの物で 1 回で切り替え（日付の行と `.repeatEnd` の間も）。RD-3。
  - `EventDateField.after`: `.allDay(true)` で `.startTime`・`.endTime` は nil、`.startDay`・`.endDay`・`.repeatEnd` は残る、`.allDay(false)` は何も替えない。`.fieldsDisabled(true)` で nil。`.refused` で nil。`.repeatEndRow(shown: false)` で `.repeatEnd` だけ nil、ほかは残る。RD-11・RD-12。
  - `EventDateField.scrollTarget`（第 3 版）: roomy で `.startDay`・`.startTime` → ids `[.endRow, .startRow]`、`.endDay`・`.endTime` → `[.allDayRow, .endRow]`、`.repeatEnd` → `[.picker(.repeatEnd)]`、anchor はどれも nil。狭い時はどれも `[.picker(その物)]` で、anchor は暦（`.startDay`・`.endDay`・`.repeatEnd`）が `.top`、輪（`.startTime`・`.endTime`）が nil。RD-13（`testWhereTheSheetScrolls`）。
  - `EventDateScroll.settles`・`settleDelay`（第 6 版。L14）: `testALeastScrollIsSentAgainOnceTheEditorHasItsHeight`。`testWhereTheSheetScrolls` と同じ期待の値（ids と anchor）を自分で作って、roomy の 3 つと狭い時の輪（anchor nil）は `settles` が true、狭い時の暦（anchor `.top`）は false、`settleDelay` は 0.5 以上 1.0 以下（値は 0.6）。RD-15。
  - `EventDateSettle`・`layoutDelay`・`EventDateFormWatch.personScrolls`（第 7 版。L18）: `testAnOpenedEditorsLeastScrollSettlesForAWhile`（roomy の 5 つと狭い時の輪は `start` が `EventDateSettle(field:since:)`、狭い時の暦は nil。`sendsAgain` は開いた時から +0・0.05・`settleDelay`・1.0・`window` 秒で true、`window` ＋ 0.01 秒・開く前・閉じた時・ほかの物が開いている時・ほかの物の高さ・anchor `.top` の時は false。`personScrolls` は `.tracking`・`.interacting`・`.decelerating` で true、`.idle`・`.animating` で false（iOS 18 から）。`layoutDelay` は 0.1 以上で `settleDelay` より短い。`window` は `settleDelay` より長く、1.5 以上 3.0 以下）。`testALateFirstLayoutStartsTheWindowLate`（開いて 5 秒後の最初の高さで `laidOut` が入り、5 ＋ `window` 秒まで true、その 0.01 秒後は false。`laidOut` が無ければ 5 秒で false。後の知らせ・ほかの物の知らせ・開く前の知らせは何も替えない。0.3 秒後の最初の高さでは 0.3 ＋ `window` 秒まで）。どちらも `scrollTarget` を呼ばない（RD-13 で落ちるのは今どおり `testWhereTheSheetScrolls` だけ）。RD-15・RD-18〜RD-20。
  - `EventDatePill.isStruck`: `.endDay`・`.endTime` で `endIsBeforeStart` の時だけ true、開始の 2 つと `.repeatEnd` はいつも false。RD-2。
  - `EventDatePill.label`: 見える字を含み「から」を含まない（「開始 17:00」）。RD-5。
  - `EventDatePill.dayText`・`timeText`（第 3 版。DP-4）: 時間帯を決めた暦で 2026-12-20 9:00 を、ja_JP で「2026/12/20」「9:00」、de_DE で「20.12.2026」「09:00」、en_US で「Dec 20, 2026」「9:00\u{202F}AM」（AM の前は U+202F。DP-4 で 27.2・27.3 の compact の字がこれだった）。RD-14。
  - `EventTimeWheel.minuteInterval == 1` と、`EventTimeWheel.configure` を実物の `UIDatePicker()` に当てて `minuteInterval == 1`・`preferredDatePickerStyle == .wheels`・`datePickerMode == .time`（単体テストはシミュレータのアプリの中で走るので UIKit が使える。第 4 版で 5 から 1 に替え、`roundsToMinuteInterval == true` の見方は外した。0n-35）。5 にする変異 RD-4 はここで落ちる。テストの名前は 1 分の決めと分かる物（例 `testTimeWheelTurnsByOneMinute`）にし、注に本人の決め（0n-35）を書く。
  - `EventTimeWheel.needsSet(lastSet:model:)`（秒の見方。第 4 版でも残す）: nil で true、同じ値で false、秒だけの差（9:07:00 と 9:07:59 の 59 秒）で false、60 秒で true、1 分の目の差（9:07 と 9:08）で true。
  - `WeekStartChoice.pickerCalendar` が `.monday` で `firstWeekday` 2、`.sunday` で 1（元の暦の時間帯と識別は替えない）。RD-6。
  - 2 つの行の同じ種類のボタンが同じ templates を持ち、2 つの行の `titleTemplates` が同じ。
- `DateShotTests`: 引数の読み（5 つの値・無い時・知らない値は nil）と、それぞれが形と最初の `openField` に何をするか（画面なし）。
- `EventDateWiringTests`（コードの字を読む。`EventRepeatWiringTests` の形）: `dateSection` に compact の `DatePicker(…[.date, .hourAndMinute])` が無い。シートの `save()` と「保存」の `.disabled(isBusy)` が 5231309 の字と同じ（Q2 の既定。RD-9）。`CalendarRootScreen.swift` に `openField` が無い。シートで `openField` に入れる所は全部 `EventDateField.next(`・`EventDateField.after(` の戻り値（RD-7）。`EventRepeatSection(` を呼ぶ所が `open: openField` と `onTapDate:` を渡し、`EventRepeatSection.swift` に `EventDateField` を持つ `@State` が無い（RD-8）。シートの `init` に `WeekStartChoice.pickerCalendar(form.calendar, weekStart: WeekStartChoice.current)` があり、暦の `.environment(\.calendar, pickerCalendar)` と輪の `calendar: pickerCalendar` が全部の暦と輪にある（RD-10）。`EventTimeWheel` の `makeUIView` が `Self.configure(` を呼び、値を書く所が `.valueChanged` のコーディネータの 1 か所だけ。呼ぶ所が `isStruck: EventDatePill.isStruck(` で渡し、ボタンが `.strikethrough(isStruck)`。シートと `EventDateRows.swift` に `firstWeekday` の字が無い。第 6 版（L14）・第 7 版（L18）: `testTheClosersAndTheScrollAreWired` が、`.onAppear` と `.onChange(of: openField)` が `scrollToOpen(open, proxy)` を呼ぶ事、落ち着かせのきっかけと終わりの字（`.environment(\.eventDateEditorHeightChanged, { field in settle = settle?.heightReported(field, at: ProcessInfo.processInfo.systemUptime) settleAgain(field, proxy) })`、`.modifier(EventDateFormWatch(heightChanged: { if let open = openField { settleAgain(open, proxy) } }, personScrolled: { settle = nil }))`、`.onChange(of: form) { settle = nil }`、`keyboardWillShowNotification` の `settle = nil`）、`scrollToOpen`・`settleAgain`・`sendSettling` の体の字、`settleAgain(` 4 つ・`sendSettling(` 3 つ、`settle =` の 5 か所（`EventDateSettle.start(` 1・`settle?.heightReported(` 1・nil 3）と `@State private var settle: EventDateSettle?` 1 つ、`EventDateEditor` の体（`VStack(spacing: 0) { content() }` の後に `.onGeometryChange(…) { _ in heightChanged?(field) }`、その後に `.accessibilityElement(children: .contain)`）、`EventDateFormWatch` の体を読む（RD-16・RD-17・RD-21・RD-22）。`sendSettling` の `settle.sendsAgain(field, open: openField, …)` は `openField` を読むだけで、`openField` に入れる所の数え（RD-7）に当たらない（第 6 版の `openField == open` の比べは、第 7 版でこの `sendsAgain` に入った）。`testTheRowsComeInTheirOrderWithTheirIds` が、シートと繰り返しの節で `.id(EventDateRowID.…)` の後に modifier が無い事を読む（RD-23）。

- （D0 の時の字。行番号と【見込み】の数は D0 の時の物で、第 6 版の数は次の箇条。V の木では `build.yml:527`）速い道の組（`build.yml:518` の `CLASSES=` の正規表現）に `EventEditorFormTests`（今は入っていない【事実】）・`EventDateRowsTests`・`DateShotTests`・`EventDateWiringTests` の 4 つを名前で足す（109 → 113 クラス。D0 の配線で足すので、D0 の速い道は今ある `EventEditorFormTests` の 9 本だけ増えて 110 クラス・1,156 本【見込み】）。
- 単体のクラスは 140 → **143**。テストの数は 1,554 → 1,598（第 6 版）→ **1,600**（第 7 版。飛ばし 2。`EventEditorFormTests` 9 → **16**、`EventDateRowsTests` **16**（L14 の 1 本と L18 の 2 本を含む）、`DateShotTests` **13**、`EventDateWiringTests` **10**。1,554 ＋ 7 ＋ 16 ＋ 13 ＋ 10）、速い道は 1,147 → 1,200（第 6 版）→ **1,202**（**113** クラス）。V の宣言の厳しく読む 13 クラスのうち、この 4 クラスは 53 → **55** 本（16・16・13・10）【事実: 第 6 版の 1,598 は D1 の run 50714382836 の Build and test :13665（記録の L15）。第 7 版の 1,600 は L18 の手元の iOS 27.2 の iPad 13 の全部の単体テスト（「Executed 1600 tests」・落ち 0・143 クラス。飛ばしは `StoreKitSessionTests` の 2 本か 1 本（試しの環境））。速い道は `r161-w-sf2` の木に `build.yml:527` の `CLASSES=` の正規表現を Python で当てて 113 クラス・`func test…()` 1,202 本。第 7 版の候補の木（c0d7226）でも、手元の iOS 27.3 の iPhone 17 で全部の単体テストが「Executed 1600 tests, with 1 test skipped and 0 failures」（143 クラス。飛ばしは `StoreKitSessionTests.testUSStorefrontPrices` の 1 本で試しの環境。4 クラスは 16・16・13・10。言葉の設定なしで、CI の ja・JP は D1 の形の通しの run で見る）、速い道は `build.yml:527` の行をそのまま bash で走らせて 113 クラス、その run の 113 クラスの本数の和も 1,202（記録の L19 の「見直しの直し」）】。第 5 版までの「1,590 前後・1,190 前後【見込み】」は D1 で数えた数に替えた（第 6 版）。新しいコードの D1 の形の通しの run（§8.1）の数がこれと違えば、わけを記録に書き、V の宣言の前にリードが決める。

### 5.5 UI テスト（`DateRowsUITests`。iPhone と iPad）

- 写真モードで `--screenshot-sheet create`（と `--screenshot-date timed`・`start-day`・`end-before`・`repeat-end`）で起こす。**日付のボタンを押す・ラベルと値と frame を読む・「保存」「キャンセル」を押すだけ**。タイトルの欄・「終日」のスイッチに触れない、輪を回さない、暦の日を選ばない（1.6 の決まり: V に新しい揺れる触り方を入れない。Form の中のスイッチは、要素の真ん中を押しても切り替わらないことがある。0n-16）。タイトルに触れても閉じない事と、終日オンで輪が閉じる事は、`EventDateField.after` の単体テストと `EventDateWiringTests`（RD-7）で守る。
- 1（`timed`）: 開始の日にちのボタン → 識別 `event.date.picker.startDay` がある。開始の時刻のボタン → 暦が無くなり輪がある（1 つだけ）。終了の日にち → 切り替わる。同じボタンをもう一度 → 何も開いていない。指で押した時に 1 行の 2 つのボタンの押した方だけが動く事も、これで見る（DP-5 の手元で測れなかった半分。iPhone と iPad。第 3 版）。落ちたら行の作りを替える（R3）。テストは緩めない。
- 2（`start-day`。初めから開始の暦が開いた形）: 「開始」と「終了」の行の 4 つのボタンが `isHittable`（§3.2 の 2 つの送りで見える所にある。第 3 版で「開始」を足した。must の見直しの 1 件目、iPad のカードで大事）。
- 3（`--screenshot-date` なし。見本は終日）: 時刻のボタンが無い、行の名前は「開始」「終了」（ラベルの頭）、「終日」の行の frame が「終了」の行より下。
- 4（`end-before`。線の形で終了の輪が開いた形）: 終了の 2 つのボタンの値が赤い字の文。「保存」→ 輪（`event.date.picker.endTime`）が無くなり、赤い字が `isHittable`、シートが残る。「キャンセル」で閉じる。
- 5（`repeat-end`。初めから繰り返しの暦が開いた形）: 暦 `event.date.picker.repeatEnd` が `isHittable`（`.onAppear` の送り）。「開始」の日にちのボタン → 繰り返しの暦が無くなり開始の暦がある。「日付」のボタン → 開始の暦が無くなり繰り返しの暦がある（1 つだけ。0n-11）。見える所の外のボタンは XCUITest が自分で送って押す。押せない時は D1 でテストの作りを直す（V で緩めない）。
  - **余白の引き**（第 6 版。記録の L15 の「0n-16 と余白の引き」、リードの決め L16）: まだ作られていない行（`Form` は見える所の外の行を作らない）を木に入れる時、テストの `bringIntoTree` は、フォームの左の余白（どの行の外。x ＝ 上のバーの `minX` ＋ 8）を 200 pt ずつ、4 回まで引く（`press(forDuration: 0.05, thenDragTo:…, withVelocity: 400, thenHoldForDuration: 0.3)`。凍結の `RepeatSheetUITests.swift:167-168` の、フォームの左の余白を短く押して引く形（1.6 の V で回った触り方）と同じ考え。行ごとに「dragged the form up/down by 200 pt at x … (attempt n)」の行を出す）。触るのはどの行でもなく、タイトルの欄・「終日」のスイッチ・輪・暦の日に触れない（0n-16 の字の内）。これは **D1 のテストの作り**（D1 のコード 0405944 にあり、D1 の run 50714382836 で iPad の 5 で 1 回使われた）で、V で足した触り方でも V で緩めた事でもない。V の後にこの形を替えたら、V は宣言からやり直し（§6.6）。
- iPhone: ジョブ「UI tests (iPhone)」の段（:1733）が `-only-testing:TegakiCalendarUITests` を全部走らせるので、自動で入る（今のやり直し 1 回の中）【事実】。
- iPad: 新しい段「Date rows UI on an iPad (1.6.1)」（fixed-rows-shots のジョブ、`steps.required.outputs.ipad13`、1.5 の段「Event drag UI on an iPad (1.5)」:5217 の形）。中身は `tools/ci/date-rows-ipad.sh` に置き、段は短く（§6.2 の大きさ）。

### 5.6 そのまま通す数（V の宣言の式。1.6 の V の run 50455455557 と Duo 50481632574 が元。`docs/R1_6.md` の「V の宣言（1.6）」）

第 6 版で、【見込み】の数を D1 の通しの run 50714382836（`r161` 0405944、attempt 1。記録の L15）の数に替えた。第 7 版で、コードの替わり（L18）と CI の替わり（N229）で替わる数（単体・速い道・build.yml の大きさ）を替えた（行の中に「第 7 版」と書いた。ほかは D1 の数のまま）。第 8 版で、台の守り（N260）で替わる build.yml の大きさを替え、「device guard」の行を足した（ほかの数は第 7 版のまま）。「1.6.1 で」の列が V の宣言の値（第 6 版は記録の「V の宣言（1.6.1）」（run 51001338929 で止めた。記録として残す）。第 7 版は、新しいコードの D1 の形の通しの run（§8.1）を読んだ後に書き、V の run の前に commit する「V の宣言（1.6.1、2 回目。第 7 版のコード）」が、読む所と出典を足して写す。第 8 版は「V の宣言（1.6.1、3 回目。第 8 版のコード）」が同じ形で写す）。

| 数 | 1.6 の V | 1.6.1 で（第 6 版の D1 の数と、第 7 版で替えた数（行の中に「第 7 版」）） |
| --- | --- | --- |
| 単体（飛ばし・クラス） | 1,554（2・140） | **1,600**（**2**・**143**）。§5.4 の 4 クラスは 16・**16**・13・10（第 7 版。L18 の 2 本。D1 は 1,598 で 16・14・13・10） |
| 速い道 | 1,147（109 クラス） | **1,202**（**113** クラス。第 7 版。`r161-w-sf2` の木に正規表現を当てて数えた。D1 の 0405944 は 1,200。§5.4） |
| 同期の繰り返し | 5,600 | 同じ（D1 も 5,600） |
| KitChecks（閾値） | 43,134（43,084） | 同じ（D1 も 43,134） |
| Kit のテスト | 369 | 同じ（D1 も 369） |
| 凍結 | 209（13 段） | **219（14 段）**（D1 も 219） |
| lint L-1・L-2・L-6・idiom | 168・577・5,022・98 ファイル | **169**・577・5,022・**99** ファイル（D1。新しいファイル `Views/EventDateRows.swift` の分で L-1 と idiom が 1 ずつ） |
| lint L-4（複数形の組） | 19 | 同じ（D1 も 19） |
| build.yml の大きさ | 322,658 B | **327,476 B**（第 8 版。sha256 `26f74441501de631dad4360128bf9084df7c19b0bd343605feba902444dfacc3`。台の守り（N260）の +929 B。§6.2 の **330,000 B 以下**のまま）。第 7 版は 326,547 B（sha256 `96d0e61b11d13d5fc62e9d94cbe73df40fd47b61f98470df2b1770a97c76d006`。span-app の自分の手書きの撮り直し（N229）の +119 B）。D1 は 326,428 B（span guard の分を含む。§6.1） |
| UI tests (iPhone)（飛ばし） | 120（42） | **125**（**42**。`DateRowsUITests` 5） |
| iPhone の指で予定・iPad 13 の指で予定 | 12・12 | 同じ（D1: 12（飛ばし 2）・12（飛ばし 1）） |
| パレット・EventShots | 6・4 | 同じ（D1: 6（飛ばし 1）・4） |
| compat | 131 | 同じ（D1 も 131） |
| Duo | 5 ＋ 写真 16 | 同じ（宣言の所がある 1 枚のほか 15 枚は強い差 0。1 枚も宣言の所の外は強い差 0。§6.4） |
| J-4 | 77 | 77（宣言の所がある 3 枚のほか 74 枚は強い差 0。3 枚も宣言の所の外は強い差 0。§6.3。D1 も同じ） |
| 繰り返しの写真 | 12 | 12（日付のカードの宣言の所。§6.5。D1 も同じ） |
| 新しい写真 | — | **28**（§6.5。D1「date-rows-shots: 28 of 28 photos」） |
| iPad の日付の行の UI | — | **5**（飛ばし **0**。D1「DateRowsUITests: 5 passed on the 13-inch iPad (0 skipped)」） |
| span-shots の言葉の写真 | 60 | 同じ（D1 も 60） |
| span guard の行（§6.1。第 6 版） | — | **0**（全部の台が答えた run。D1 も 0） |
| device guard の行（§6.1。第 8 版） | — | **0**（Build and test・Blank・span-shots-my。どの台も切られなかった run。行が出た時の読み方と数え方は §6.1 の「台の守り」） |
| XCUI の手書き（ui-tests） | 125 枚・参照の行のある物 67（1.6 の V） | **125 枚・67 complete・0 short**（B3 の 2 行を作り直した後。§6.3。D1 は作り直す前の行で 65 complete・2 short）。宣言の値は写真の数と参照の行のある数（125・67）。short だけでは止めない: 記録の V の宣言の「UI tests の写真」（1.6 の V の決まりの 2・3）で目と強い差で読み、欠けだけを数える |

### 5.7 変異（`r161-q-m1`。取り込まない。D1c）

1.6 と同じ手順（C16 §5.7）: 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。先に速い道の `r161-q-m1-<組>` で回して表を決め（表に書いたのに落ちないテストは外し、落ちたのに表に無いテストは足す。どちらも `docs/R1_6_1.md` にわけを書く）、最後に `r161-q-m1`（単体の全部のクラス＋compat）で 1 回。

- **`m1-expected.tsv` には、変異の枝で走る単体テストだけを書く**（第 2 版。第 1 版は UI テストで落ちる変異を表に入れていて、満たせなかった）。`r161-q-m1` は Build and test（単体の全部のクラス）＋ compat で、UI のジョブは走らない（UI のジョブの `if:` は `r161-q-` を外す。§6.1）。手元で変異したアプリを UI テストで試す道も無い（手元でアプリを組めず、CI の zip は `r161` の段でしか作られない）。
- だから UI でしか見えなかった変異（1 つだけ・閉じ方・線・送り先）は、決めを純粋な関数（`EventDateField.next`・`after`・`scrollTarget`、`EventDatePill.isStruck`・`label`・`dayText`・`timeText`）と字の読み（`EventDateWiringTests`）に出し、単体テストで落とす（§2.1・§5.4）。UI テストの側（`DateRowsUITests`・凍結の `EventDragUITests`）は「落ちるはず」の記録だけで、表に入れない。
- 全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは表の頭に書いて受け入れる（C151 §5.7）。

| # | 変異 | 落ちるはずの物（目安。第 6 版から、決めるのは下の表（第 7 版は 29 行）。`m1-expected.tsv` は単体だけ） |
| --- | --- | --- |
| RD-1 | `setEndDay`・`setEndTime`（シートが呼ぶ 2 つ）に 1.6 の直し（終日は開始の日、時刻つきは＋1 時間）を戻す（記録の L12 の形 (b)。第 6 版で形を決めた） | `EventEditorFormTests.testEndDayAndTimeInEitherOrder`・`testSetEndKeepsAnEarlierEnd` ほか（下の表で 10 本） |
| RD-2 | `EventDatePill.isStruck` がいつも false（線を外す） | `EventDateRowsTests`（線の決め）。UI の 4・写真は記録だけ |
| RD-3 | `EventDateField.next` が開いている物を残す（`open ?? tapped`。切り替えも閉じもしない） | `EventDateRowsTests`（1 つだけ）。UI の 1・5 は記録だけ |
| RD-4 | `EventTimeWheel` の分の刻みを 5 に（純正の形・第 3 版までの形。`static let minuteInterval = 5`。第 4 版で 1 → 5 に向きを替えた） | `EventDateRowsTests`（定数と実物の `UIDatePicker` の `minuteInterval == 1`） |
| RD-5 | `EventDatePill.label` が名前だけを返す（時刻を読み上げの値だけに移す） | `EventDateRowsTests`（ラベル）。凍結の `EventDragUITests`（`sheetShows`）は記録だけ |
| RD-6 | `pickerCalendar` が base のまま（週の始まりを無視） | `EventDateRowsTests`（`firstWeekday`） |
| RD-7 | シートに `.onChange(of: titleFocused) { openField = nil }` を足す（タイトルに触れたら閉じる） | `EventDateWiringTests`（`openField` に入れる所） |
| RD-8 | `EventRepeatSection` が自分の `@State` の開き（`EventDateField?`）を持ち、シートの `openField` を使わない | `EventDateWiringTests`（繰り返しの節の接点）。UI の 5 は記録だけ |
| RD-9 | `save()` に線の時の早い戻り（赤い字を出さない）を足す | `EventDateWiringTests`（`save()` の字）。UI の 4 は記録だけ |
| RD-10 | 暦に `form.calendar` を渡す（`pickerCalendar` を使わない） | `EventDateWiringTests`（暦の `.environment(\.calendar, pickerCalendar)`） |
| RD-11 | `EventDateField.after(.repeatEndRow(shown: false), …)` が `.repeatEnd` を開いたままにする | `EventDateRowsTests`（閉じ方） |
| RD-12 | `EventDateField.after(.refused, …)` が開いたままにする | `EventDateRowsTests`（閉じ方）。UI の 4 は記録だけ |
| RD-13 | `EventDateField.scrollTarget` が roomy でも開いた物そのものだけを返す（下の行と押した行へ送らない。第 3 版） | `EventDateRowsTests`（送り先）。UI の 2 は記録だけ |
| RD-14 | `EventDatePill.dayText`・`timeText` を第 2 版の `Date.FormatStyle`（日付 `.abbreviated`・時刻 `.shortened`）に戻す（第 3 版） | `EventDateRowsTests`（ボタンの字。ja・de） |
| RD-15 | `EventDateScroll.settles` をいつも false にする（落ち着かせを外す。`Views/EventDateRows.swift:141` の `anchor == nil` → `false`。第 6 版（第 6 版の木では :133）。記録の L14・L18、リードの決め L16） | `EventDateRowsTests.testALeastScrollIsSentAgainOnceTheEditorHasItsHeight`・`testAnOpenedEditorsLeastScrollSettlesForAWhile`・`testALateFirstLayoutStartsTheWindowLate` の 3 本（第 7 版で 1 → 3。`scrollTarget` を呼ばないので RD-13 と重ならない）。UI の 2 は記録だけ |
| RD-16 | 開いた物の高さの知らせを外す（`Views/EventDateRows.swift:432` の `{ _ in heightChanged?(field) }` → `{ _ in }`。第 7 版。L18） | `EventDateWiringTests.testTheClosersAndTheScrollAreWired` |
| RD-17 | 配置の後の 1 回を外す（`Views/EventEditorSheet.swift:641`〜`:643` の `DispatchQueue.main.asyncAfter(deadline: .now() + EventDateScroll.layoutDelay) { sendSettling(field, proxy) }` を消す。第 7 版） | `EventDateWiringTests.testTheClosersAndTheScrollAreWired` |
| RD-18 | 窓を開いた時からだけ数える（`Views/EventDateRows.swift:193` の `now - max(since, laidOut ?? since)` → `now - since`。第 7 版） | `EventDateRowsTests.testALateFirstLayoutStartsTheWindowLate` |
| RD-19 | 時間の上限を外す（`Views/EventDateRows.swift:171` の `window` を 2.0 → 60。第 7 版） | `EventDateRowsTests.testAnOpenedEditorsLeastScrollSettlesForAWhile`・`testALateFirstLayoutStartsTheWindowLate` |
| RD-20 | 人の送りを指で引いている時だけにする（`Views/EventDateRows.swift:482` の `case .tracking, .interacting, .decelerating:` → `case .interacting:`。第 7 版） | `EventDateRowsTests.testAnOpenedEditorsLeastScrollSettlesForAWhile` |
| RD-21 | 形の値が替わっても終わらない（`Views/EventEditorSheet.swift:270` の `.onChange(of: form) { settle = nil }` を消す。第 7 版） | `EventDateWiringTests.testTheClosersAndTheScrollAreWired` |
| RD-22 | キーボードが出ても終わらない（`Views/EventEditorSheet.swift:271`〜`:273` の `.onReceive(…keyboardWillShowNotification) { _ in settle = nil }` を消す。第 7 版） | `EventDateWiringTests.testTheClosersAndTheScrollAreWired` |
| RD-23 | 「終了」の行の id の後に modifier を付ける（`Views/EventEditorSheet.swift:455` の `.id(EventDateRowID.endRow)` の次の行に `.onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { _ in }`。L18 で紙が一度も動かなかった形。第 7 版） | `EventDateWiringTests.testTheRowsComeInTheirOrderWithTheirIds` |

- 落ちたテストが表と**ちょうど同じ**なら ○。多くても少なくても、止めて読む（リードが決める）。
- **組と枝**（第 6 版。記録の L12 の「D1c の準備」とリードの決め L16）: 速い道の組は `r161-q-m1-a`（RD-1・RD-3・RD-4・RD-5・RD-11。14 行）・`-b`（RD-2・RD-6・RD-12・RD-13。8 行）・`-c`（RD-7・RD-8・RD-9・RD-10・RD-14。9 行）・`-d`（RD-15。1 行）。どれも D1 のコード 0405944 の上（`r161-q-m1-a` 5a8ceb7・`-b` d023a01・`-c` a08d53d・`-d` a8ec6eb。変異の行には `// MUTATION RD-n`）。最後の `r161-q-m1` は RD-1〜RD-15 の全部と第 6 版の 26 行の表（手元の 96758e8 ＝ RD-15 の案の枝 `r161-q-m1-p15` を早送りした物。第 6 版を書いた時は、まだ push していない。組の 4 つの run が表とちょうど同じになった後に 1 回）。組の表の行の数の和（32）は 26 行より多い（1 本のテストが 2〜3 の変異で落ちる行がある）。
- **組と枝の足し**（第 7 版。記録の L18、リードの決め L19）: RD-16〜RD-23 は新しい組・新しい枝を作らず、今ある組 `r161-q-m1-d` に RD-15 とともに入れる（9 つ。新しい枝の名前の push をしない）。`-d` の落ちるはずは 9 つの変異のテストの和の **5 行**: `EventDateRowsTests.testALeastScrollIsSentAgainOnceTheEditorHasItsHeight`（RD-15）、`testALateFirstLayoutStartsTheWindowLate`（RD-15・RD-18・RD-19）、`testAnOpenedEditorsLeastScrollSettlesForAWhile`（RD-15・RD-19・RD-20）、`EventDateWiringTests.testTheClosersAndTheScrollAreWired`（RD-16・RD-17・RD-21・RD-22）、`testTheRowsComeInTheirOrderWithTheirIds`（RD-23）。落ちるテストの組は 9 つの変異の和と同じだが、1 本のテストを 2〜4 の変異が落とす行（RD-15 と RD-18〜RD-20 の 2 本と、RD-16・RD-17・RD-21・RD-22 の `testTheClosersAndTheScrollAreWired`）では、どの変異で落ちたかは `-d` の中では分からない（上の「組み合わせは表の頭に書いて受け入れる」。1 つずつの落ちは L18 の手元の回しと、記録の L19 の「見直しの直し」の手元の harness で見た）。
- **組 a〜c の扱い**（第 7 版。L19 で確かめた）: 組の変異の字（`git diff 0405944 r161-q-m1-<組> -- Sources`）を第 7 版の候補の木（D1 のコード 0405944 に `r161-w-sf2` と `r161-w-retake` を入れた木）に `git apply --check` で当てた:
  - `-a`（RD-1・RD-3・RD-4・RD-5・RD-11）と `-b`（RD-2・RD-6・RD-12・RD-13）は、全部の hunk が前後 3 行の字のまま当たる（行がずれるだけ。`Views/EventDateRows.swift` の後ろの hunk は 60 行か 116 行下）。変異の所とその前後の字は第 6 版と第 7 版でバイトまで同じで、`Views/EventEditorForm.swift`・`Persistence/WeekStartChoice.swift` は替わっていない。第 7 版で足したテストの字（`EventDateRowsTests` の 2 本と、`EventDateWiringTests` の 2 本に足した所）は `next`・`after`・`scrollTarget`・`isStruck`・`label`・`dayText`・`timeText`・`minuteInterval`・`pickerCalendar`・`EventEditorForm` を呼ばず（落ち着かせのテストは送りの中身を自分で作る）、読む字（シートの落ち着かせ、`EventDateEditor`・`EventDateFormWatch` の体、シートと繰り返しの節の `.id(…)` の後）は a・b の変異の所でない。RD-13 は第 7 版のコードでも `testWhereTheSheetScrolls` だけ（L18 の手元の回し）。だから **`-a`・`-b` は第 6 版の速い道の run の結果のまま**（枝も回し直さない）。手元の harness（第 6 版の D1c の CI の run の数をちょうど当てた形。単体の 3 クラスは手元の iOS 27.3 の iPhone 17、字を読む 2 クラスは macOS）で、候補の木に第 6 版の `-a`・`-b` の変異を当てた木を回すと、落ちたテストは第 6 版の表とちょうど同じ（テスト・変異の列・テストごとの落ちの行の数）で、落ちの行の和も第 6 版の CI の run と同じ 102・26【事実: 手元の harness。記録の L19 の「見直しの直し」】。
  - **`-c` は回し直す**: RD-7 の hunk（`.onChange(of: form.allDay)` のすぐ前に `.onChange(of: titleFocused) { openField = nil }`）は、前の 3 行（`.onChange(of: openField)` の塊）と後の 3 行の間に第 7 版の落ち着かせの 13 行（`Views/EventEditorSheet.swift:261`〜`:273`）が入ったので、字のままでは当たらない（`git apply --check` が「patch does not apply」）。第 7 版の木では、変異は記録の「D1c の準備」の字どおり `.onChange(of: form.allDay)` のすぐ前（`Views/EventEditorSheet.swift:274` の前。第 6 版の木は :256 の前）に置く。RD-8・RD-9・RD-10・RD-14 の hunk は字のまま当たる。落ちるはずは第 6 版の 9 行のまま（RD-7 は `.onChange(of: titleFocused)` の数（0）と `openField =` の数で落ち、置く所に関わらない）。作り直した `-c` の木を同じ harness で回すと 9 行・落ちの行 21 で、第 6 版の表と CI の run と同じ【事実: 手元の harness。`-c` の run で確かめる】。
  - 作り直す枝（`-c`・`-d`・`r161-q-m1`）は、今の遠くの頭を親に持つ merge の commit（親は前の頭と第 7 版の候補の頭。木は候補の木にその枝の変異と表を足した物）を手元で作り、早送りで push する（force・枝の削除はしない。新しい枝の名前は無い）。`-a`・`-b` の枝は替えない。変異の行には第 6 版と同じく `// MUTATION RD-n` を付ける。表で「消す」と書いた変異（RD-17・RD-21・RD-22）は、消した所に `// MUTATION RD-n` の注の 1 行を置く（字を読むテストは注を空にして読むので、消したのと同じ）。
- 最後の `r161-q-m1` は RD-1〜RD-23 の全部と下の 29 行の表（第 7 版のコードの上）。組の表の行の数の和は 14 ＋ 8 ＋ 9 ＋ 5 ＝ 36（29 行より多い）。
- **D1c（第 7 版）**: 組 `-c` と `-d` の速い道の run（落ちたテストがそれぞれの表とちょうど同じ）→ `r161-q-m1` の 29 行の run。Duo（§6.4）は D1 の形の通しの run を読んだ後、通しの run の動いていない時に dispatch する（第 6 版と同じく組の run と同じ時でよい。記録の L17 の (c)）。Duo の commit は新しいコードの `r161` の頭（D1 の形の通しの run とコードが同じ。head_sha を記録する）。
- **落ちるはずの表**（第 7 版。`r161-q-m1` の `tools/mutations/m1-expected.tsv` の 29 行。sha256（ファイルの全部、頭の注を含む）は `eb19e0092959c0aacd69ebd63708c27c48fb81b646f896df73e8626842abbafc`（244 行・28,591 B。手元の枝 `r161-q-m1-v4` 3a6df94 を作った時に測った。記録の L19 の「見直しの直し」。V の宣言が固定する。組の表は `-c` の 9 行 `e4c70d65…` と `-d` の 5 行 `a194c664…`。第 6 版の 26 行の表は `b04a5caea755fbc8528b78b86ed458f4bbff840d3befcdb0d887b7581629cfa2`）。第 6 版の 26 行に 3 行を足し、1 行の変異の列を替えた。手元で 1 つずつ測った物で、速い道の組の run で行を決める。行を足す・外す時はわけを `docs/R1_6_1.md` に書く）:

  | テスト | 変異 |
  | --- | --- |
  | `DateShotTests.testEndBeforeIsStruckAndSavesToTheDatesRedText` | RD-1・RD-2 |
  | `DateShotTests.testEndBeforeIsStruckWhateverTheStart` | RD-1 |
  | `EventDateRowsTests.testALateFirstLayoutStartsTheWindowLate` | RD-15・RD-18・RD-19 |
  | `EventDateRowsTests.testALeastScrollIsSentAgainOnceTheEditorHasItsHeight` | RD-15 |
  | `EventDateRowsTests.testATapOpensClosesOrSwitches` | RD-3 |
  | `EventDateRowsTests.testAllDayRows` | RD-1・RD-2・RD-14 |
  | `EventDateRowsTests.testAnOpenedEditorsLeastScrollSettlesForAWhile` | RD-15・RD-19・RD-20 |
  | `EventDateRowsTests.testOnlyTheEndIsStruck` | RD-1・RD-2 |
  | `EventDateRowsTests.testTheButtonTextsAreTheCompactPickers` | RD-14 |
  | `EventDateRowsTests.testTheButtonsOfTheTwoRows` | RD-1・RD-2 |
  | `EventDateRowsTests.testTheLabelHoldsTheShownText` | RD-5 |
  | `EventDateRowsTests.testThePickerCalendarStartsOnTheAppsWeekStart` | RD-6 |
  | `EventDateRowsTests.testTheTwoRowsLineUp` | RD-14 |
  | `EventDateRowsTests.testTimeWheelTurnsByOneMinute` | RD-4 |
  | `EventDateRowsTests.testWhatAChangeCloses` | RD-11・RD-12 |
  | `EventDateRowsTests.testWhereTheSheetScrolls` | RD-13 |
  | `EventDateWiringTests.testNoFirstWeekdayOutsideWeekStartChoice` | RD-6 |
  | `EventDateWiringTests.testOnlyNextAndAfterSetTheOpenEditor` | RD-7 |
  | `EventDateWiringTests.testSaveAndTheSaveButtonAreUnchanged` | RD-9 |
  | `EventDateWiringTests.testTheCalendarsAndTheWheelsUseThePickerCalendar` | RD-10 |
  | `EventDateWiringTests.testTheClosersAndTheScrollAreWired` | RD-7・RD-16・RD-17・RD-21・RD-22 |
  | `EventDateWiringTests.testTheDatesHaveNoCompactPickerAndEachCalendarIsTheGraphicalOne` | RD-10 |
  | `EventDateWiringTests.testTheRepeatSectionReadsTheSheetsOpenEditor` | RD-8 |
  | `EventDateWiringTests.testTheRowsComeInTheirOrderWithTheirIds` | RD-23 |
  | `EventEditorFormTests.testAllDayWithAStruckEnd` | RD-1 |
  | `EventEditorFormTests.testDraftRefusesAStruckEnd` | RD-1 |
  | `EventEditorFormTests.testEndDayAndTimeInEitherOrder` | RD-1 |
  | `EventEditorFormTests.testSetEndKeepsAnEarlierEnd` | RD-1 |
  | `EventEditorFormTests.testStartMoveClearsAStruckEnd` | RD-1 |

  - 上の RD の表の「落ちるはずの物」の列にない行のわけは、記録の L12 の「D1c の準備」（RD-1 は終わりの線を `setEndDay`・`setEndTime` で作るテストを全部落とす、RD-2 は `EventDateRow.pair` が `isStruck` を渡す、RD-6 は `pickerCalendar` の体を字で読む、RD-7 はシートの `.onChange(of: titleFocused)` を数える、RD-14 は ja の日の字が長くなる）。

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
- 「Date rows shots (1.6.1)」と「Upload the date rows shots (1.6.1)」（l10n-shots のジョブ（名前「Localized shots (1.2)」）、「Repeat sheet shots (1.6)」の後、`if: … github.ref_name == 'r161'`、段の上限 45 分）。中身は `tools/ci/date-shots.sh`（1.6 の繰り返しの写真の段の形: 手書きの見本の確かめ `ink_retake.sh`、`sim-quiet.sh`、ライト、時刻 9:41）。
- 「Date rows UI on an iPad (1.6.1)」（fixed-rows-shots のジョブ。§5.5。段の上限 30 分）。中身は `tools/ci/date-rows-ipad.sh`。
- ジョブの上限は**替えない見込み**: 1.6 の V の run 50455455557 で、l10n-shots のジョブは 78 分（attempt 1）・64 分（attempt 2）で上限 215 分（:2238）、その中の「Repeat sheet shots (1.6)」（12 枚）は 8 分 54 秒。fixed-rows-shots のジョブは 44 分で上限 190 分（:4752）、その中の「Event drag UI on an iPad (1.5)」（12 本）は 11 分【事実: run の API の時刻】。足す段は、写真 28 枚で 20〜25 分、iPad の UI 5 本で 5〜8 分【見込み】。D1 の通しの run で測り、ジョブの時間と上限の差が 60 分を切った時だけ上限を上げる（注を N に書く）。
  - **D1 で測った値**（第 6 版。D1 の run 50714382836。記録の L15）: 「Date rows shots (1.6.1)」752 s（上限 45 分）、「Date rows UI on an iPad (1.6.1)」397 s（上限 30 分）。Localized shots (1.2) のジョブ 71.3 分／215、fixed-rows-shots (1.4.4) のジョブ 52.2 分／190（どちらも差 60 分以上）。だから上限は替えない。
- **span-shots の台のガード**（第 6 版。D1 で足した。記録の L13、`docs/ci/BUILD_YML_NOTES.md` の **N228**。リードの決め L16）: span-shots (1.3 app) のジョブの段「Shots on four devices (SpanShotsUITests)」で、iOS 27.0 の iPad mini の台が答えなくなって段の上限まで止まった（D1 の run 50630134970。実行機のシミュレータの止まりで、アプリのコードではない）ので、台の起動・light・9:41 の帯・テストの xcodebuild を、新しい `tools/ci/span-guard.sh` で時計で切る（`ready`・`limit`・`off`・`run`・`summary`）。答えない台は、やり直し（shutdown・erase・同じ台の起動）→ 新しい台（`simctl create`。表の台と同じ名前・機種・ランタイム）→ それでもだめなら今までの落ち（FAILED=1）。台のテストの上限は 1,800 s。ふつうの道から外れた時だけ「span guard: 」で始まる行を出し、`shots/span-app/span-guard.txt` と Summary の 1 行に数を書く（全部の台が答えた run は 0 行）。替えていない物: 台の表・ランタイム・写真の名前・関門と数・アプリとテスト・`sim-quiet.sh`・watchdog・FLAKE-1 のもう 1 回・段とジョブの上限・ほかのジョブ。段「The simulators used are the table's (1.4)」は新しい台の行も表と比べる（同じ機種・ランタイムでなければ今どおり落ちる）。D1 の run 50714382836 では 4 台とも答え、行は 0（ガードが動く道は CI でまだ見ていない）。build.yml は +898 B（325,530 → 326,428 B）。
  - **V での読み**: 「span guard: 」の行の数を読み、宣言の値は **0**。行が出た時は、行と `span-guard.txt` を記録に書く。ガードが台を落ち（`failed`・`test limit`。FAILED=1 でジョブが赤）にした時は、実行機の止まり（数える止まり。C16 §8.1 の揺れの決まり）として数え、その台の写真の抜けも数える。やり直しか新しい台で通った台は、その台の写真と数を今どおり読み、行は記録だけ（新しい台は表と同じ機種・ランタイムである事を段「The simulators used are the table's (1.4)」が見る）。
- **span-app の自分の手書きの撮り直し**（第 7 版。V の run 51001338929 の止め 1 の後に足した。`docs/ci/BUILD_YML_NOTES.md` の **N229**。記録の L19）: span-shots (1.3 app) の段「Shots on four devices (SpanShotsUITests)」で、台ごとに暗い写真の後・パレットの写真（`inkp_palette`。N191）の前に、新しい `inkp_app`（`tools/ci/ink-photos.sh`）が、その台の span-app の写真（`shots/span-app/<id>-*.png`）を `tools/shots/ink_ref_xcui.tsv`（N193 の警告だけの段が読む参照）と比べる（1 枚 1 行、`shots/span-app/ink-retake/ink-steps.txt`）。足りない写真がその台でちょうど 1 枚の時だけ、その写真のテスト 1 本（帯は `testBands`、週のメモは `testWeekMemo`、余白は `testOldVersionMargins`。ずらしの対の写真は撮り直さない）をもう 1 回、パレットの撮り直しと字のまま同じ決まりで撮る（自分の結果の束とログ、段の watchdog、上限）。撮り直しは **1 台に 1 回まで**（だから span-app の写真を撮り直した台では、パレットの写真は撮り直さない）。2 枚以上足りない（止め C）、`-again` の後、余白を撮り直した後、xcodebuild が 0 で終わらなかった時は撮り直さない。**数える写真は take 1**（撮り直した時は `shots/span-app/ink-retake/<名>.first-png`。`first/`・`retake/` の取り置きの写真ではない）。撮り直しが完全な時の知らせは「a residual case of unknown kind, read on take 1」（「遅れ」と読まない。撮り直しは別の起動）。span-app は止め B の数と 600 秒の持ち時間を自分で持ち（パレットの止めと持ち時間は今どおり）、Summary に「Handwriting retakes (span-app)」の行を足す。**止め A**: `ipad11-portrait-week-boundary`（V を止めた写真。iPad Air 11 の起動の後の最初のアプリの起動）が take 1 で足りない時は、撮り直しが完全でも警告と「stop A」の行（0k-52 が V3 の写真を止め A にした形）。替えていない物: `SpanShotsUITests.swift`（凍結 `tools/span/TESTS_1_3.sha256`）、写真の数と関門、N193 の警告だけの段（撮り直しを使った後は、その行は撮り直しの写真を数え、take 1 の足りなさを出さない）、span-shots-my、アプリ。build.yml は +119 B（326,428 → **326,547 B**）。
  - **V での読み**（V の宣言に run の前に書く。書くまでは、span-app の足りない写真は今どおり V を止める）: span-app を受け入れる組に入れる（閉じた一覧の span-app の行は「自分の撮り直し 有り（`inkp_app`、N229）」「数える写真 take 1」）。span-app の残りのケースを受け入れるのは、自分の撮り直しが使われて完全で、パレットの使い方の決まりが全部守られ、止め A〜F もほかの止めも当たらない時だけ（知らせは種類の分からない R-n として読む）。撮り直しを使った台で take 1 が足りないパレットの写真は「撮っていない」と読み、遅い写真が完全でも数える落ち（厳しい側。リードの決め L19）。止め B は span-app の Summary の行をパレット・span-my の行に足して、全部の attempt で数える。残りのケースは V・V'・Duo を通して V に 1 つまで（span-app の撮り直しで 2 つ目は増えない）。`ink-retake/<名>.first-png` と `ink-retake/<id>/` の撮り直しの写真は、パレットの物と同じに読む。

- **台の守り**（第 8 版。2 回目の V の run 51254629905 の attempt 1 の Blank の後に作り、別の役が見直した。`docs/ci/BUILD_YML_NOTES.md` の **N260**。記録の L22）: iOS 27.0 の iPad mini の台が答えなくなって、段の上限（J-4 ではジョブの上限）まで食べる形に、新しい `tools/ci/device-guard.sh` で時計を付ける。**台 1 つの番**（起動から最後の写真まで）を自分のプロセスの組で走らせ、上限を越えた時と、xcodebuild のログが 600 s のびない時に切る。切った後は、シミュレータを shutdown し（120 s まで）、`simctl list` が「Shutdown」と言う時だけ（使うシミュレータがまだ決まらないうちの切りは、閉じる物が無いのでそのまま）、切った番のファイルを脇へ置いて、起動から **1 回だけ**やり直す。`span-guard.sh`（N228。span-shots (1.3 app) の起動を呼びごとに見る）は替えない。

  | ジョブ・段（build.yml の行） | 1 回目の番の上限 | やり直しの上限 | xcodebuild のログの無言 |
  | --- | --- | --- | --- |
  | Blank paper shots の「Shots on four devices」（:3084。守りは :3115〜:3189） | 3,600 s | 1,800 s | 600 s |
  | Build and test の J-4（「Screenshots (iPhone, 6.9-inch iPhone, iPad mini, 11-inch iPad; …)」:1136。守りは :1176〜:1356） | 3,600 s | 1,500 s | 見ない（xcodebuild を使わない段） |
  | span-shots-my の「The joined months' photos on four devices (SpanMonthYearShotsUITests)」（:4371）の**起動だけ**（`guarded_boot` :4421） | 2,400 s | 1,200 s | 見ない（テストには今の watchdog と、もう 1 回がある） |

  - **切らない台には何もしない**: 上限の中で自分で終わった番は、状態をそのまま返し、行を出さず、ファイルも作らない（見込みの行 **0**）。何かした時だけ、「device guard: 」の字の注記（annotation）と、写真のフォルダの `device-guard.txt`（成果物 `screenshots`・`blank-paper`・`span-shots-my` の中）に同じ行を書く。
  - **行**: 「<台> cut: <わけ>[; tests: <n> started, <m> ended, running <名|none>]; load …[; the log's last line: …]」「<台> again: … taken once more from the boot (limit … s)」「<台> again: ended with <値> after <秒> s」「<台> given up: <わけ>」「<台> attachments stopped: <わけ>」と、`span-guard.sh` の「span guard: <台> shutdown did not end in 120 s」（この 3 つの段でも、台を閉じる `dg_off` が使う）。
  - **やり直さない時**（`given up`）: テストが落ちたかクラッシュした後の切り（落ちたテストを隠さない）、shutdown の後も「Shutdown」でない時（テストを動かす役はシミュレータの中のプロセスで、写真を書き続けうる）、やり直しも切られたか始まらない時。`given up` の台は `env.txt` の行が外れ、段「The simulators used are the table's (1.4)」でジョブが赤になる（span-shots-my は段の FAILED=1 でも）。
  - **切った番のファイル**: `<写真のフォルダ>/device-guard/<台>/` に置き、`.png` は `.first-png` に替える（数と比べに入らない）。だから、やり直した台の写真は全部、新しい起動の物。`env.txt`・`ink.txt` のその台の行も同じ所へ移す。
  - 一緒に替えた物: 「Shots on four devices」と「Memo paper shots (1.4.2)」の xcodebuild に `-collect-test-diagnostics never`（落ちたテストの後の sysdiagnose・log archive を集めない。通ったテストでは前から集めない。成果物に上げない束だけ）、写真 0 枚の台の添付の取り出しを 300 s まで、台の終わりの shutdown を 120 s まで。
  - **替えていない物**: 台の表・ランタイム・写真の名前と数・テスト・関門・`sim-quiet.sh`・段とジョブの上限・ほかのジョブ・`duo.yml`・`ja-baseline.yml`。上限は、1 つの段で止まる台が 1 つの時に段とジョブの上限に入る数（Blank は 8,841 s、状態を見る分を足して多くて 8,971 s／9,000 s。J-4 は約 8,193 s、多くて 8,323 s で、段の一番遅い始まりでもジョブは約 192 分／200 分【計算】）。1 つの段で 2 台止まれば、今までどおり上限に届きうる。build.yml は +929 B（326,547 → **327,476 B**）。
  - **V での読み**（リードの決め 0n-36 を入れた、見直しの役の字。V の宣言に run の前に写す）: 見込みは「device guard: 」の行 **0**。行が出たら、その行と `device-guard.txt` を記録に写し、次のとおり読む。
    1. **切り（`cut`）と、その後の「again: … taken once more」の数え方**: その台のテストが 1 本も始まらず、その台の写真も 1 枚も撮れないうちの切り（起動・待ち・ステータスバー）は、やり直しが通れば**記録だけ**（N228 と同じ）。「やり直しが通る」は、「again: ended with 0」で、やり直しの番にその台の落ちたテストが無く、その台の写真が全部そろう事（Blank の段はテストが落ちても先へ進むので、ended with 0 だけでは言えない）。通らなければ始まる前の切りも数え、やり直しの番の落ちと写真の抜けは今までどおり別に数える（名の出た落ちの無い止まりで終わったやり直しは、2 の「同じ台の続けた 2 つの走り」と読む）。それより後の切りは、ジョブが緑で終わっても**数える実行機の止まり 1 回**で、数える回し直し 1 回と同じに数える（`gh run rerun` の数える分と合わせて、run の全部で 2 回まで。越えたら V は ○ にしない）。見分け方: Blank は、cut の行が「tests: none started (no log yet)」か「tests: 0 started, …」で、脇のフォルダ（`shots/blank/device-guard/<台>/`）に写真（`*.first-png`）が 0。J-4 は cut の行に tests の字が無いので、脇のフォルダ（`shots/device-guard/<台>/`・`shots-island/device-guard/<台>/`）の写真が 0。span-shots-my は起動だけを切るので、台の 1 回目の起動は記録だけ、もう 1 回（`-again`）の前の起動はテストが始まった後なので数える。見分けられない時は数える。
    2. **`given up`**: ジョブは赤で、数える止まり（その台の写真の抜けも数える）。わけの字で読む: 「a test had failed or crashed before the cut」は、名の出た落ち（同じテストの続けた 2 回・厳しく読むクラスなど、C16 §8.1 のまま）で、回し直しは数える回し直し 1 回（この切りと二重に数えない）。「the retry was cut too」「the retry did not start」は、切られた番とやり直しが「同じ台の続けた 2 つの走り」なので、回し直さず止めて読む。「its simulator is not down after the shutdown」は、やり直しの無い数える止まり 1 回。
    3. **脇に置いた物**: 脇に置いた写真（`*.first-png`）・ログ・`env.txt` と `ink.txt` の行・注記は、`-again` の前の走りと同じに読む（回し直しの前に全部読む）。数える物（名の出た落ち・写真の中身の ×・残りのケース・値の落ち）はそのまま数える。写真の数に入れるのは、やり直しの写真だけ。
    4. 切られた行の「running <テスト>」が、同じテストで続けて 2 回出たら、本当の止まりとして止めて読む。
    5. ipadmini の**ほかの台**が切られたら、先例が無いので止めて読む（1 より先に当てる。始まる前の切りで、やり直しが通っても同じ）。
    6. 「attachments stopped」と「shutdown did not end in 120 s」だけの行は記録だけ（2 の「given up」が付いた時は 2 で読む。添付の取り出しを止めた台の写真の抜けと落ちたテストは、今までどおり数える）。
    - 守りの切りで緑になったジョブは、緑でない所にも写真の抜けにも入らない。だから、その attempt のほかの緑でない所が (J)・(S) だけなら、その回し直しは数えない（`docs/R1_5_1.md:3237` の「数えない回し直し」の字のまま）。切りの 1 回はそのまま残る。
  - **確かめた事・確かめていない事**: 偽の `simctl`・`xcodebuild` を先に置いた手元の試し（段の字のまま、`/bin/bash` 3.2。書いた役が 29 の形、見直しの役が 37 の形）で、切らない台は前の段と `shots/` の全部のファイルがバイトまで同じ、`simctl` の呼びも同じ順、`given up` の台はどれも段「The simulators used are the table's」が赤。**シミュレータ・本物の xcodebuild・GitHub の実行機ではまだ走っていない**（R29・§12.1 の 22）。

- 注は `docs/ci/BUILD_YML_NOTES.md` の **N217** から（今の最後は N216【事実】）。
- **commit の順（`r161`）**: S0 の契約（`[skip ci]`。この commit）→ c2〜c4（配線・凍結の表と段・版の番号と `ja-baseline-ref-1.6.1.txt`）を 1 つの commit にして `r161-w-d0` の速い道で見た後、`r161` へ一度に push（＝ D0 の通しの run）。

### 6.2 順番の決まり（そのまま守る）

- **通しの run を 2 つ同時に走らせない**。`rerun --failed` の間も通しの run と数え、その間に変異・Duo・ほかの通しの run・`r161-alt-*` を起こさない。1.6 の審査が戻されて `r16` の run が要る時も、1.6 の run が先。main への 1.6 のまとめの run（1.6 の D5）が走っている間も、`r161` の通しの run・変異・Duo を起こさない。
- **macOS のジョブは同時に 5 まで**。速い道（1 ジョブ）は、走っている macOS のジョブ＋1 が 5 以下の時だけ。
- **push・dispatch の前に毎回** `gh run list` で in_progress・queued・waiting を見る。
- build.yml は `concurrency` が ref ごとで `cancel-in-progress: true`: 通しの run の途中に `r161` へ push しない。記録の commit は `[skip ci]` を付けても、通しの run の間は push しない（終わってから）。
- **大きさ**: build.yml は **330,000 B 以下**（契約の数。第 5 版を書いた時は 322,658 B、残り約 7.3 KB【事実】。第 6 版: D1 のコード 0405944 で **326,428 B**、残り 3,572 B【事実】。第 7 版: span-app の自分の手書きの撮り直し（N229）で **326,547 B**、残り 3,453 B【事実: `r161-w-retake` 58d334e の木】。第 8 版: 台の守り（N260）で **327,476 B**、残り 2,524 B【事実: `r161-w-spare` の木】）。1 版の配線は約 1 KB。1.6 の繰り返しの写真の段は約 4.6 KB あり、同じ形で写すと上を越えるので、新しい段の中身は `tools/ci/*.sh` に置く。push の前に `wc -c` で測る。GitHub は 500 KB を超えるワークフローを走らせない（段「Workflow file sizes」は 470,000 B で警告、490,000 B で error）。
- **skip の印**: CI を走らせるつもりの push の頭の commit の説明のどこにも `[skip ci]` などの印を書かない（引用でも run が起きない）。docs だけの commit にだけ使う（件名の頭に `[skip ci] docs:`）。
- **c2 より前の push**: 配線（c2）が入る前に `r161*` の名前で push すると、どれも QUICK に当たらず 8 ジョブの通しの run が起きる。だから c2 より前に `r161*` で push する物は、頭の commit の説明に `[skip ci]` を付ける。`r161` を初めて作る push は、この契約の commit（`[skip ci]`）を頭にする。
- 新しい枝の名前（`r161` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚。**基準は 1.6 の V の run 50455455557 の J-4 の写し**（S0' で控えた物）。比べ方は今の決まり（`shift_pair --max-strong 0`、iPad は y 20–47 を除く）。V の run の `env.txt` が 1.6 の V と違う時は、V の run と同じ UTC の日に `ja-baseline.yml` を `r161` で dispatch して da70603 の写真を撮り直し、それと比べる（C16 §6.3 と同じ）。
- **宣言の所**:
  - `ipad13-portrait-sheet-info.png` の版の字（「1.6 (1)」→「1.6.1 (1)」）。
  - `ipad13-portrait-sheet-create.png`・`ipad13-portrait-sheet-edit.png` の、日付の節の上の端から下の全部（終日の行が下へ動き、ボタンの形が替わり、節の高さが替わると下の節が動く）。y の値は D1 の通しの run の J-4 で測り、V の宣言に数で書く。
  - **数**（第 6 版。D1 の run 50714382836 の J-4 で測った。記録の L15 と「V の宣言（1.6.1）」）: 除き方は 1.6 の V と同じく**箱**（その y の行の全部でなく、シートの面の矩形。1.6 の L18 の 5）。`ipad13-portrait-sheet-create.png` は箱 **x 452–1611・y 1208–2035**（日付のカードの上の端 y 1208 から、シートの下の端 y 2035 まで。シートの面 (242,242,247) は y 1600 の行で x 452–1611、y 2036 から後ろの月の面。D1 の 1.6 の V との強い差の箱 y 1233–2035・x 525–1543 はこの中）。`ipad13-portrait-sheet-edit.png` は箱 **x 452–1611・y 1211–2035**（カードの上の端 y 1211。D1 の差の箱 y 1236–2035・x 524–1543 はこの中）。`ipad13-portrait-sheet-info.png` は帯 **y 1568–1670**（1.6 の V の宣言と同じ帯。D1 の差は 664 px・y 1607–1632・x 1429–1489）。どれも iPad の y 20–47 も除く。カードの上の端は 1.6 と 1.6.1 で同じ値（x 560 の色の列）。
  - 宣言の所の中は、D1 の同じ写真（手元の控えの場所の 2026-12-22 のフォルダ `r161-d1-read/artifacts-50714382836/screenshots`）と比べて強い差 0（V の `env.txt` の Xcode・ランタイムの行が D1 と同じ時。違う時は記録だけ。1.6 の V の宣言の J-4 の形）。
- ほかの 74 枚は 1 px も替わらない見込み（シートが写らない）。D1 でも 74 枚は強い差 0【事実】。
- XCUI の添付（`EventDragUITests` の「— the create sheet」:580・:1094、「— the sheet of 開く」:704）は見た目が替わるが、比べる物でない【推定】。
- **B3 の 2 枚**（`EraserAndBelowDayUITests`・`EraserAndBelowDaySpanRerunUITests` の「B3 preselected above 2400 — after 予定にする」）と、その手書きの参照の行 `tools/shots/ink_ref_xcui.tsv` の **:73・:85**（da70603 の行。C16 の :64・:76 は 409567d の時の行）: 0〜36 行のマスに終日・開始・終了が入るので、行の順の替わりでこの行が替わる【推定】。D1 で測り直し、わけの行を添えて替える（1.6 と同じ）。宣言の所に入れる。
  - **作り直した**（第 6 版。記録の L15 の B3・リードの決め L16）: D1 の run 50714382836 では 2 枚とも「handwriting missing (4290 px short in 20 tiles, px box 96,1680-1103,2063)」で、目で手書きは全部あった（カードの行の字のマスが動いた分。L15）。`xcui_ink.py ref`（`ink_check` は `swiftc -O`）でその run の `ui-tests` の写真から作った 2 行に替え、ファイルの頭にわけの 10 行（1.6.1 の段落）を足した。頭の行を足したので、2 行は **:83**（`EraserAndBelowDaySpanRerunUITests`）・**:95**（`EraserAndBelowDayUITests`）に下がった（V の木の行）。マスの行 0〜26（y 0–1295: バー・手書き・題）は前と同じマスで、替わったのは 27・28・31・32・35・36・40〜42・47・48 の行（マス 123 → 129）。色の井戸の青いマスは入っていない。ほかの行は 1 字も替えていない（頭の注を除くと、手元の控えの場所の 2026-12-22 のフォルダ `r161-d1-read` の候補 `ink_ref_xcui.cand-lines73-85.tsv`（sha256 `b618dffa…`）とバイトまで同じ）。この行でその run の 125 枚は「67 complete, 0 short」（前の行では 65 と 2）。
  - **宣言の所**: 1.6 の V の同じ 2 枚と比べる時は、日付のカードから下 **y 1263–2621**（全部の幅。カードの上の端は 1.6 も 1.6.1 も y 1263）と、iPhone の UI テストの写真の決まりの y 0–159 を除く（D1 はこれで強い差 0）。D1 の同じ 2 枚とは、y 0–159 を除いて全部を比べる（1.6 の V の宣言の UI tests の写真の決まりのまま）。

### 6.4 Duo

- D1c と V で、`r161` の commit に duo.yml を `workflow_dispatch`（job=shots。新しい枝の push は使わない）。DuoLayoutUITests 5（4＋飛ばし 1）、写真 16。1.6 の Duo（50481632574）と強い差 0（決め 8 のガラスの縁を除く）。
- **宣言の所**: `outer-portrait-month-sheet-create.png` の日付の節の上の端から下（狭いので 2 段の行になることがある）。目で読む（§3.11）。
  - **数**（第 6 版）: 箱 **x 24–1373・y 634–2033**（シートの面の矩形の、日付のカードの上の端から写真の下の端まで）。1.6 の Duo 50481632574 の同じ写真（1398×2034。S0' の控え）で測った【事実: x 700 の列で、題の欄の下の灰 (242,242,247) が y 529–633、カードの白が y 634 から。y 1600 の行でシートの面は x 24–1373、x 1374–1397 は灰】。1.6 の宣言（日付の節の**下**から、y 1179–2033）より上へ広い（1.6.1 は節の中が替わる）。決め 8 のガラスの縁（x 957–1142・y 205–247）は今どおり除く。宣言の所の中は D1c の Duo（50927940472、`r161` dfe2620 ＝ D1 のコード）の同じ写真と比べて強い差 0。**D1c の Duo の読みで、カードの上の端が y 634 で、1.6 の Duo との強い差の箱がこの箱の中である事を確かめてから V に進む**（外れたら D1c は × で、V に進まない）。
- **V ○ はこの Duo を含む**（C16 §6.4 と同じ）。

### 6.5 写真（新しい物・宣言の所の物）

- **新しい写真 28 枚**（0n-17）: ja・en・de × iPad 13・iPhone × 4 つの状態（`timed` 閉じた形、`start-day` 暦が開いた形、`start-time` 輪が開いた形、`end-before` 線の形で終了の輪が開いた形）＝ 24 枚と、ja × 2 台 × `repeat-end`（「終わり」の日付の暦）＝ 2 枚と、pseudo（`-AppleLanguages (en)`・`-NSDoubleLocalizedStrings YES`。1.2 からの l10n-shots の pseudo の写真と同じ形）× 2 台 × `timed` ＝ 2 枚（第 2 版。名前の字が倍の長さでも 2 つの行が同じ形を選び、ボタンが切れない事を見る。R24。fr は de より短い見込みで、手元の通し 3 で見る）。名前 `<lang>/<台>-portrait-sheet-date-<状態>.png`。撮るのは l10n-shots のジョブの「Date rows shots (1.6.1)」（§6.1）。D1 で初めの基準を作り、リードが 1 回目で読む（en は日曜始まり、ja・de は月曜始まりの暦であること。写真モードの `--screenshot-week-start auto` で地域どおり。`start-day` では暦と「終了」の行が両方写る事。§3.2）。
- **ライトだけ**（0n-28。1.6 の写真の段もライトだけで撮っている。ダークの写真を撮る契約は無い）。
- **繰り返しの写真 12 枚**（1.6 の段）: 日付のカードが替わるので宣言の所（日付の節の上の端から下）。`edit-custom` の「終わり」の行が無いのは替わらない。
  - **数**（第 6 版。D1 の run 50714382836 の `repeat-sheet-screenshots` で測った。記録の L15）: iPad 13 は箱（J-4 と同じ形）。ja の 2 枚は **x 452–1611・y 1211–2035**、en と de の 4 枚は **x 452–1611・y 1210–2035**（カードの上の端は x 560 の色の列で ja 1211、en・de 1210。シートの面は y 1600 の行で x 452–1611、下の端 y 2035。6 枚とも測った）。iPad は y 20–47 も除く。iPhone の 6 枚はシートが写真の幅の全部（x 0–1205）なので、帯 **y 790–2621**（カードの上の端 790）。D1 の 1.6 の V との強い差は、iPad が y 1234 か 1236 から 2035（de の `edit-custom` は 1997）・x 524–1543、iPhone が y 826 か 827 から 2494〜2621・x 108–1103 で、どれもこの中。
  - 宣言の所の中は、D1 の同じ写真（手元の控えの場所の 2026-12-22 のフォルダ `r161-d1-read/artifacts-50714382836/repeat-sheet-screenshots`）と比べて強い差 0（iPad は y 20–47 を除く）。
- **新しい写真 28 枚の V での比べ**（第 6 版）: 前の版の写しが無いので、D1 の同じ写真（同じフォルダの `date-rows-screenshots`、28 枚と `photos.txt`・`ink.txt`）と写真の全部で強い差 0（iPad は y 20–47 を除く。iPad の帯には撮った日が出る）。目でも 28 枚を開いて、記録の L15 の「新しい写真 28」の字（行の順、週の始まり、1 分の輪、線、ボタンの字、pseudo の形）を見る。iPad の 14 枚はシートの後ろにメモの欄の見本の手書き（赤い点）が見え、iPhone の 14 枚は見えない（シートが画面の全部）。
- **iPhone のシートの上のバーのガラスの帯 G1・G2**（第 7 版。リードの決め L19。V の run 51001338929 の読みの後のガラスの調べ）: iPhone 17 の縦（1206×2622）では、シートの上のバーの「キャンセル」「保存」の丸い枠のガラスが、同じビルドの起動ごとに替わる（D1 の同じ run の中で、en の `start-time` と `end-before` のバーの強い差 192 px（丸い枠の縁の行 y 234–253 と 351–365。写真の下の 398 から後ろは除いて比べた）、ja 60 px、de 0。V の en・ja の `start-time` は D1 と 36 px・30 px で、どれも y 234–365）。アプリの替わりではない。だから iPhone の **date の 14 枚**（3 つの言葉 × 4 つの状態、ja の `repeat-end`、pseudo の `timed`）と**繰り返しの 6 枚**は、D1 と比べる時に帯 **G1 y 230–276** と **G2 y 324–370**（x 0–1205。行ごと）を除き、`shift_pair --max-strong 0 --exclude-rows 230-276 --exclude-rows 324-370` で読む。繰り返しの 6 枚は 1.6 の V と比べる時も、帯 y 790–2621 に G1・G2 を足して除く。ほかの所（間の y 277–323 の題とボタンの字を含む）は強い差 0 のまま。弱い差は記録だけ。iPad は帯を置かない（iPad 13 の縦のバー y 720–845 は中身が透けて見え、D1 と V の date の 13 対と繰り返しの 126 対で強い差 0）。調べでは、G1・G2 で 161 の対と同じ run の中の 36 の対の強い差が全部 0 になり、題を消す・ボタンの字を消す・丸い枠を消す・色を替える・3 px ずらす・言葉を替える、のどれも強い差が残った（1 つの大きな箱 y 230–370 では字の替わりが消えるので使わない）。l10n の `pseudo/iphone-portrait-sheet-settings.png`（D1 は 1.6 の V の attempt 2 と 18 px）には帯を当てない（記録の L19 の (c) は帯を 20 枚だけにした。この写真は V の宣言の「l10n の 80 枚」の読み（1.6 の V の 2 つの attempt の形）で読む。記録の L19 の「見直しの直し」）。帯は V の宣言に run の前に書く（第 6 版の宣言で止めた V には当てない）。
- **店の写真**: 撮り直さない。`store-shots.yml` に `--screenshot-sheet` は無く、店の写真に予定の画面は写らない【事実】。

### 6.6 確認ページの材料と承認の commit の守り

- TestFlight 1.6.1: タグ `r161-v-<確かめた commit>` から testflight.yml を dispatch。**ビルド 39 以上**（38 以下は道具が拒む。0n-20）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら V をやり直し（宣言から）、新しいタグと新しいビルド**。
- 確認ページ（Artifact、公開しない）: `confirm161/build_page161.py`（`BUILD_MIN = 39`、`ROWS = 10`）。中身: §0 の要約、§9 の準備・表・終わったら、新機能の文（16 か国）、SUPPORT の差、審査メモ、新しい写真 28 枚と、1.6 と 1.6.1 の作る画面の並べ（J-4 の `ipad13-portrait-sheet-create.png`）。お尋ねは無い（2 つとも答え済み）。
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
- 訳す人への注（`app-S.json` の `comment`。例 `event.start`「時刻のある予定の開始の選び方の名前」、`event.startDay`「終日の予定の開始の日の選び方の名前」）は、1.6.1 の使い方（終日でも行の名前、終日の日にちのボタンの読み上げの名前）と少しずれるが、**1.6.1 では替えない**（注は `tools/l10n/build.py` が `Localizable.xcstrings` にも写すので、替えると資源のファイルが替わる。今の訳はそのまま通じる。lint は注を読まない）。次にこれらのキーを替える版で直す（申し送り。0n-33）。

### 7.2 新機能の文（要本人承認。16 ロケール）

- `docs/store/<ロケール>/whatsnew.txt` の 16。ja が元（A）、訳（X）、元を見ない逆翻訳と判定（R、`docs/i18n/REVIEW.md` の新しい節）。点は 2〜3 つ【見込み】: (1) 日にちと時刻を押すと、その行のすぐ下に暦と時刻の輪が開き、続けて変えられる（純正の「カレンダー」と同じ形）、(2) 終わりが始まりより前なら取り消し線で知らせる、(3) 暦の週の始まりがアプリの設定に合う。K-8 の句は入れない（0n-22）。
- Apple の名前（「アップル」など）は店の文に書かない（D2 で決めた）。新機能の文は「純正の『カレンダー』」と書く（下の「D2 で書いた字」。lint と `docs/i18n/REVIEW.md` の §29 で見た）。
- Emoji=Yes の字 0（Connect が拒む）。
- **D2 で書いた字**（2026-12-22。下の 2 つの塊が新機能の文の元。道具 `whatsnew161` が ja・en-US の `whatsnew.txt` の点とこの字を 1 バイトずつ比べる）: 点は 3 つ。(1) は §7.2 の (1) に、分は今までどおり 1 分ずつ（0n-35）と繰り返しの「終わり」の日付（0n-11）を足した。(2) は線と「保存」の赤い字（0n-12）。(3) は週の始まり（0n-9）と「終日」の行の場所（0n-6）。純正の「カレンダー」は、各ロケールの説明が端末の「カレンダー」アプリを呼ぶ字に「純正の」に当たる語を足した（en は「the built-in Calendar app」）。アプリの語は「開始」`event.start`・「終了」`event.end`・「終日」`event.allDay`・「終わり」`event.repeat.end`・「保存」`event.save`・「週の始まり」`settings.weekStart.title`（道具の `APP_TERMS`。その言語のアプリの字）。Apple の名前は書かない。

**ja（3 点）**:

> ・予定を作る画面と直す画面の「開始」「終了」を、純正の「カレンダー」と同じ形にしました。日にちや時刻を押すと、その行のすぐ下に暦や時刻の輪が開きます。ほかのボタンを押すとそのまま切り替わり、同じボタンをもう一度押すと閉じます。時刻の分は今までどおり 1 分ずつ選べます。繰り返しの「終わり」の日付も、同じ形で選べます。
> ・終わりを始まりより前にすると、「終了」の日にちと時刻に取り消し線が付きます。そのまま「保存」を押すと赤い字でお知らせし、保存しません。
> ・暦の週の始まりが、設定の「週の始まり」に合うようになりました。「終日」は「終了」の下に移りました。

**en-US（3 点）**:

> • The Starts and Ends rows of the event editor now work like the built-in Calendar app. Tap a date or a time to open a calendar or a time wheel right below that row. Tapping another button switches to it, and tapping the same button again closes it. Minutes still change in 1-minute steps. The End Repeat date opens the same way.
> • If the end is before the start, the Ends date and time are struck through. Tapping Save then shows a message in red and does not save.
> • The calendar now starts the week as set in Week Starts On in Settings. The All-day switch has moved below Ends.

（行頭の記号は今の en-US の whatsnew の形「•」。ラベルは 1.6 の en-US と同じく引用符なしで、`Localizable.xcstrings` の en と同じ字。）

- **コードとの見比べ**（第 9 版。2026-12-23）: この 6 点と §7.3 の字、SUPPORT 日英の新しい節を、第 7 版のコード（4b46e2a）と 1 つずつ見比べた。第 7 版で替わったのは、開いた時の送りを落ち着くまで送り直す所だけ（§3.2）で、どの字にも食い違わない。替えた字は無い（`docs/i18n/REVIEW.md` の §29 の「第 7 版のコードとの見比べ」）。

### 7.3 審査メモ（要本人承認。`docs/store/review-note.txt`）

- 英語が主で日本語の要約、**4,000 B 以下**（1.6 は 3,899 B、D2 の後は 3,989 B【事実: `wc -c`】）。3〜5 行目の「What is new in 1.6」を「What is new in 1.6.1」に替え（日付の行が下に開く・時刻の輪は今と同じ 1 分ずつ（第 4 版。審査の人が純正の 5 分ずつと比べても迷わないように一言）・線・週の始まり。データと同期は替わらない）、27 行目の日本語の要約を直す。1.6 の繰り返しの説明は短くして残す（審査の人が繰り返しの予定を開いた時のため）。
- **D2 で書いた字**（2026-12-22）: 「What is new in 1.6.1」の塊は見出しと 3 つの項目で 4 行（3〜6 行目）になり、日本語の要約は 28 行目に動いた。1 は 1.6.1 の替わり（「Starts」「Ends」が下に開く・1 つだけ・輪は 1 分ずつで純正は 5 分ずつ・「終わり」の日付・線と「保存」・「All-day」の場所・週の始まり・データと同期は同じ）、2 は 1.6 の繰り返しを短くした物（審査の人が繰り返しの予定を開いた時のため。1.6 の文はそのまま残さない）、3 は確かめの手順。13 行目（記録の段）は替えない（1.6.1 は記録の行を足さない。道具の `NOTE_EDITS` は空）。引用のラベル "Starts"・"Ends"・"All-day"・"This and Future Events"・"Custom" はアプリの en の字（道具の `NOTE_TERMS`）。`wc -c` 3,989・L-9 3,988【事実】。ほかの段は 1 バイトも替えない。

```text
What is new in 1.6.1
1. The event editor's "Starts" and "Ends" rows work like the Calendar app: tapping a date or a time opens a calendar or a time wheel right below that row, one at a time (another button switches, the same button closes). The wheel keeps 1-minute steps (Calendar uses 5), so 7:23 can be set. The End Repeat date opens the same way. An end before the start is struck through, not changed; Save then shows the red message and saves nothing. "All-day" is below "Ends"; the calendar's week start follows Settings > Week Starts On. Data and sync are unchanged.
2. Repeats (since 1.6): one standard EventKit rule; changing a repeat offers only "This and Future Events"; one these choices cannot express shows as "Custom" and is kept.
3. To check: on a week or day page tap "+ Event" ("+" on a narrow screen), enter a title, change the start time (the end keeps the length), choose an end date before the start and tap Save.
```

日本語の要約（28 行目）:

> 予定の画面の「開始」「終了」を純正の「カレンダー」の形にした（日にちと時刻のボタン、押すと行の下に暦か輪、1 つだけ、分は 1 分ずつのまま）。終わりが前なら線、保存で赤い字。暦の週の始まりは設定どおり。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。

### 7.4 SUPPORT（`docs/SUPPORT.md`・`docs/SUPPORT.en.md`）

- 新しい `###` の節を 1 つ（「予定の日にちと時刻を変えるには？」と英語の対）: 押すと下に開く・1 つだけ・同じボタンで閉じる・分は 1 分ずつ（電車やバスの時刻もそのまま選べる。第 4 版）・線と保存の赤い字・終日の行の名前と並び・週の始まり・繰り返しの「終わり」の日付も同じ。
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
| S0 | この契約（第 1 版、見直しの後の第 2 版）・`docs/R1_6_1.md`・`docs/M7_PLAN.md` 第 11 版（`[skip ci]` の docs の commit。第 2 版の commit で `r161` を初めて push する。§6.2） | — |
| S0' | 1.6 の V と Duo の成果物の控え（§6.7） | `unzip -t`・`shasum -c` が全部 OK。**12/25 まで** |
| DP | 手元の試し DP-1〜DP-8（§3.12） | 8 つとも合格か、落ちた物の手当てを契約に入れた（版を上げる）。→ DP-4・DP-6・DP-8 が × で、手当てを第 3 版に入れた（§3.12 の結果） |
| D0 | c2〜c4（§6.1）。`r161-w-d0`（速い道）→ `r161` の push ＝ **D0 の通しの run** | 下の D0 の関門 1〜18 |
| D1 | 作り。役の枝 → `r161-w-all`（`--no-ff`）→ 速い道が全部緑 → `r161` へ 1 回だけ push ＝ D1 の通しの run。写真の段と iPad の UI の段もここで足す | 通しの run が緑（揺れの決まりで）。凍結 219、新しいテストが §5.4・§5.5 のとおり。J-4 の create・edit と繰り返しの写真 12 の y、B3 の参照を測った。新しい写真 28 をリードが読んだ。足した 2 つの段と 2 つのジョブの時間が §6.1 の見込みの中（上限との差 60 分以上）。run の後すぐ `tegaki-sim-app-1.6.1` を手元に控えた（下の「zip の控え」。第 5 版）。第 7 版（記録の L19）: コードを替えた（L18・N229）ので、D1 の形の通しの run を新しいコードの `r161` でもう 1 回（V の宣言の前。V の同じコードの run の数に入れない）し、D1 と同じに読む（`DateRowsUITests` 5 本を 2 台で、date の 28 枚を CI の実行機で）。第 8 版（記録の L22）: 替えたのは `tools/ci`・`.github`・docs だけ（台の守り。§6.1）で、アプリとテストは第 7 版のコード 4b46e2a とバイトまで同じ。この形の時、V の前の D1 の形の通しの run は字の上では要らない（C16 §8.1 の「コードか CI を替えて新しい宣言から」。先例: 第 6 版の V は、D1 の後に `tools` の B3 の 2 行だけを替え、D1 の形の run を足さずに回した）。回すか回さないかは、リードが push の前に記録の L22 の「道」に書く: **甲**＝回さず、新しい宣言を commit して次の通しの run を V にする。**乙**（厳しい形）＝先に D1 の形の通しの run を 1 回回し、D1 と同じに読んでから宣言を commit する（V の数に入れない）。run の結果を見てから道を替えない（甲で始めた run は V、乙で始めた run は D1 の形）。甲は、2 回目の V の attempt 5 が終わる前に、リードがわけとともに記録 N に書いた時だけ選べる（記録 N の L351・L352 は乙の形で書いてある。結果を見てから厳しい形をやめない）。書いていなければ乙 |
| D1c | 変異（§5.7）と Duo（dispatch）。同じ時に、リードが **D1 の後の手元の通し**（下） | 落ちた単体テストが `m1-expected.tsv`（単体だけ。§5.7。第 6 版: 組 a〜d の 4 つの速い道の run と、最後の `r161-q-m1` の 26 行。第 7 版: 組 `-c`・`-d` の速い道の run（`-a`・`-b` は第 6 版の結果のまま。§5.7 の「組 a〜c の扱い」）と、最後の `r161-q-m1` の 29 行。Duo は D1 の形の通しの run を読んだ後に、新しいコードの `r161` の頭へ dispatch。§5.7 の「D1c（第 7 版）」）とちょうど同じ。Duo の強い差 0（宣言の所を除く。第 6 版: 宣言の所の箱は §6.4 の数で、D1c の Duo で確かめる）。手元の通しが全部 ○（第 7 版: 1〜6 は D1 のコードで ○（記録の L17 の (d)）。第 7 版で替えた送りに当たる 3・6 は、下の「D1 の後の手元の通し」の第 7 版の箇条）。第 8 版: 回し直さない。変異の組・29 行の run・D1c の Duo・手元の通しは第 7 版の結果のまま（変異の当たる `Sources`・落ちるはずのテスト・表・`duo.yml` がバイトまで同じで、台の守りの 3 つの段は変異の枝（QUICK）と Duo では走らない。§5.7 の「組 a〜c の扱い」と同じ考え） |
| D2 | 文（§7）。訳・逆翻訳・SUPPORT・審査メモ・新機能の文 | 審査メモ ≤ 4,000 B、店の文に Emoji=Yes の字 0、16 か国、REVIEW の × 0 |
| V | **宣言（§5.6 の数と §6.3〜§6.5 の宣言の所）を run の前に `docs/R1_6_1.md` へ commit**（第 6 版: 記録の「V の宣言（1.6.1）」。run 51001338929 で止めた。第 7 版: 記録の「V の宣言（1.6.1、2 回目。第 7 版のコード）」。D1 の形の通しの run と D1c（第 7 版）の後に書き、run の前に commit する。同じコードの通しの run の数はこの宣言から数える。形は 1.6 の V と同じ (A')＝宣言の `[skip ci]` の docs の commit と、その上の中身の無い V の commit を一度に push。第 8 版: 記録の「V の宣言（1.6.1、3 回目。第 8 版のコード）」。2 回目の V（run 51254629905。第 7 版のコード）は ○ にならず、名の出た落ちが attempt 1 にあって V' にもできない（記録の L22）。道具と CI が違うので同じコードでなく、同じコードの通しの run の数は新しい宣言から数える）→ 通しの run → 緑の後に同じ commit で Duo（dispatch）→ タグ `r161-v-<commit>` | 宣言どおり。Duo も強い差 0。run の後すぐ `tegaki-sim-app-1.6.1` を手元に控えた（下の「zip の控え」。第 5 版） |
| T0a・T0' | 道具の写しと、もう分かる値の当てはめ（§8.4）。**D3 の前**（1.6 の公開を待たない。写しても 1.6 の道具は 1 バイトも替わらない） | `test/run_all161.sh` が緑。偽の Connect の試験で 1.6 の版・appInfo・提出と、ビルド 38 以下に書き込まない。Web のファイルが 2 つ（SUPPORT）だけ |
| D3 | TestFlight（ビルド 39 以上）、EU の記録、§9 の字の通し（手元に控えた V の zip を手元のシミュレータで。第 5 版）、確認ページ、承認の commit、本人の確かめ表（§9） | 表が全部 ○ |
| T0b | 1.6 の D5 の後に決まる値の当てはめ（§8.4）。**1.6 の D5 の後で D4 の前** | 当てはめた値を `docs/R1_6_1.md` に書いた。`test/run_all161.sh` と T0' の偽の試験がもう一度緑。確認ページの SUPPORT の差が替わる時は、その所だけ作り直して本人に知らせた（確かめ表はやり直さない） |
| D4 | 1.6 が READY_FOR_SALE・main にまとまった後、main を `r161` へ merge → 審査へ提出（§8.4 の 4a〜4d） | D4 の関門 1〜9 |
| D5 | 公開と後片付け（§8.4 の 5） | 日本の店で配信中・公開日の記録・Web の文・repo の SUPPORT の「最終更新」 |

**D0 の関門**（全部そろって D1 へ。1.6 の D0 の関門 1〜14（C16 §8.1）を 1.6.1 に合わせ、3 つを足した。第 2 版。18 は第 5 版で足した）:

1. `project.yml:23` が `"1.6.1"`（`CURRENT_PROJECT_VERSION` の :24 は替えない）。
2. `r161-w-d0` の速い道が緑で、数は 1.6 の V の速い道（1,147・109 クラス）に、正規表現に足した名前のうち今ある `EventEditorFormTests`（9 本）を足した物（1,156・110 クラス）。速い道で速い道の組だけが走る（1 回）。
3. D0 の通しの run の 8 ジョブが緑（揺れの決まりの範囲で）。
4. 段の一覧が 1.6 の V と、足した凍結の段 1 つ（「1.6 tests frozen (1.6.1)」）と、名前を 1.6.1 にした zip の 2 段（「Zip the simulator app (1.6.1)」「Upload simulator app (1.6.1)」）のほか同じ。zip の 2 段は outcome が success で、Zip の段が sha256 の `::notice::` の行を出し、上げた zip `tegaki-sim-app-1.6.1` が成果物の一覧にある（2 つとも続ける形なので、ジョブの色でなくこの 3 つで読む）。span-shots-app の段の一覧に「Language photos (…, r16 and r161 only)」があり、言葉の写真が 1.6 の V と同じ数撮れた。l10n-shots の「Repeat sheet shots (1.6)」とその Upload が `r161` で動き、12 枚が撮れた（§6.1。足さないと宣言の 12 枚が比べられない）。
5. 凍結 219 行・14 段が OK・FAILED 0（`TESTS_1_6` の 10 行は da70603 の 10 ファイルの sha256）。
6. 数が 1.6 の V と同じ（§5.6 の 1.6 の列。単体 1,554・同期の繰り返し 5,600・KitChecks 43,134・Kit 369・L-1 168・L-2 577・L-6 5,022・idiom 98・UI 120・compat 131 ほか。版の字のほか替わらない）。
7. J-4: 強い差は `ipad13-portrait-sheet-info.png` の版の字だけ。
8. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が da70603 と同じ（`git diff da70603 -- Sources TegakiKit/Sources Tests` が空）。
9. `env.txt` の Xcode・XcodeGen・ランタイムが 1.6 の V と同じ。替わっていたら記録し、写真の合否は同じ UTC の日・同じ版の組でだけ決める（§6.3）。実行機に iOS 27.3 のランタイムがあれば記録する（R15）。
10. 段「Workflow file sizes」の警告 0・error 0、build.yml ≤ 330,000 B（`wc -c`。今 322,658 B で残り約 7.3 KB）。
11. `r161` の配線（§6.1 の配線の表の全部の所）。`r16` の配線は残す。1.6 の D0 と同じ評価（`eval_ifs.rb` の形）で build.yml・duo.yml の `if:` を枝の名前（`r161`・`r161-quick`・`r161-q-x`・`r161-q-m1`・`r161-q-m1-a`・`r161-w-x`・`r161-alt-x`・`r161-duo1`・`r16`・`r16-q-x`・`r16-duo1`）ごとに評価した表が `docs/R1_6_1.md` にあり、§6.1 の枝の表と同じ。
12. `ja-baseline.yml` の `FILE=` の行（:139）が `tools/l10n/ja-baseline-ref-1.6.1.txt` で、中身が da70603 の全 sha（1 行）。
13. 速い道の正規表現（build.yml の `CLASSES=` の行）を Python で読み、§5.4 の 4 つの名前（`EventEditorFormTests`・`EventDateRowsTests`・`DateShotTests`・`EventDateWiringTests`）に当たり、1.6 の 109 クラスの名前にも今どおり当たる。
14. D0 の push の頭の commit の説明に skip の印が無い。それより前の `r161*` の push は全部 `[skip ci]` の頭だった（§6.2）。duo.yml が `r161` の commit への dispatch で起きる事は D1c の Duo で確かめる。
15. DP-1〜DP-8 の結果が記録にある（落ちた物は手当てを契約に入れて版を上げた）。
16. 読み物: テストと道具に `WeekStartChoice.swift` の字を読む物が無い（grep。今は無い【事実】）。`project.yml` は `- path: Sources/TegakiCalendar`（:51）でフォルダごと拾うので、新しいファイルを足しても一覧を直さない【事実: 第 2 版の見直しで読んだ】。
17. l10n-shots と fixed-rows-shots のジョブの時間を D0 の run で読み、§6.1 の見込み（足す段の分）を足しても上限との差が 60 分以上ある。
18. （第 5 版。R15・§12.1 の 1）手元の iOS 27.3 のシミュレータで、純正の「カレンダー」の予定の画面を見比べる（数分。CI の run は要らない）: 時刻の輪の分の刻み（27.2 の下調べでは 5 分ずつ）、日にちと時刻のボタンを押すとその行のすぐ下に開く形、終わりを始まりより前にした時の線。結果を `docs/R1_6_1.md` に書く。27.2 の【観察】と違ったら、§0.1・§0.2・§7.3 の純正についての字（「5 分ずつ」など）を直して契約の版を上げ、D2 の文の前に本人向けの字を合わせる。

**揺れの読み方**（C16 §8.1 と同じ）: 落ちた段は attempt の終わりに `gh run rerun --failed`。実行機が付かない取り消し（(J)）は数えずに回し直して記録。数える回し直しは 2 回まで、attempt は 5 まで。同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す。V の宣言は run の前に commit し、結果を見てから緩めない。V の宣言の後の同じコードの通しの run は 2 回まで。第 8 版: 台の守り（N260）の切りの読み方と数え方は §6.1 の「台の守り」の「V での読み」（テストも写真も始まる前の切りは記録だけ、後の切りはジョブが緑でも数える止まり 1 回）。

**zip の控え**（第 5 版）: シミュレータのアプリの zip `tegaki-sim-app-1.6.1` は保ちが 3 日（build.yml の段「Upload simulator app (1.6.1)」の `retention-days: 3`）で、消えた後に取り直すには通しの run がもう 1 回要る（V の宣言の後の同じコードの通しの run は 2 回まで）。だから D1 と V の通しの run（第 7 版: D1 の形の通しの run も）が終わったらすぐ（その日のうちに）、`gh run download <run> -n tegaki-sim-app-1.6.1` で手元の控えの場所の日付のフォルダ（新しい空のフォルダ）へ取り、中の `TegakiCalendar-sim-1.6.1.zip` の sha256（`shasum -a 256`）を段「Zip the simulator app (1.6.1)」の `::notice::` の値と比べ、run・attempt・sha256 を `docs/R1_6_1.md` に書く。D1 の後の手元の通しと D3 の §9 の字の通しは、この控えから入れる。

**D1 の後の手元の通し**（D1 の通しの run の zip を手元のシミュレータ（iPad 13 と iPhone、iOS 27.2）に `--no-icloud` で入れる。C16 §8.1 の形）:
1. （第 4 版。1 分の輪）(a) 試しのアプリ（`swiftc` の単独のアプリ。EventKit で 9:07〜10:07 の予定を書く。純正の「カレンダー」は輪が 5 分ずつなので 9:07 を作れない）で予定を作り、てがきで開く → 時刻のボタンは 9:07、輪を開くと 9:07 を指す → 回さずに閉じて「保存」→ 9:07〜10:07 のまま（§3.1 の 24。値は `.valueChanged` の時だけ書く）。(b) 同じ予定で開始の輪の分の列を 1 目だけ回す → 開始 9:08・終了 10:08（1 分ずつ。長さを保つ）→ 「保存」→ 試しのアプリで EventKit から読んで 9:08〜10:08（秒は 0）。(c) 「＋予定」で開始を 7:23 にして保存 → EventKit で 7:23（電車やバスの時刻。0n-35）。(d) 分の列に 00〜59 の 60 の目が 1 つずつ並ぶ（5 分ごとに飛ばない）。
2. 週の始まりを日曜にして暦が日曜始まり、月曜に戻して月曜始まり。
3. 字の大きさを最大・iPhone の横・iPad の Slide Over・fr で、2 つの行が同じ形（1 行・2 段・縦積みのどれか。字の大きさ最大では 2 段か縦積み）になり、開いた所が見える（輪は全部。暦は上の端（月の名前と矢印）が見え、指で送ると下まで見える。iPhone の横では暦が見える高さより高い。DP-6。第 3 版。形の括弧は第 9 版で直した。わけは記録の L17 の (d)）。
4. 読み上げ（Accessibility Inspector）で「開始 17:00」、線の時の値、`.isSelected`。
5. 繰り返しの予定（毎週）の 2 回目の開始の日を替えて保存 → 1.6 と同じ「この回だけ／以降すべて」。
6. iOS 27.3 の iPad 13（手元にある。第 3 版）で、縦と横のそれぞれ 3 回、開始の暦を開いてから「終了」の日にちのボタン → 「開始」の日にちのボタンと切り替え、押した「開始」の行・開いた暦・「終了」の行が見える所にある（DP-6 の 27.3 の揺れと §3.2 の 2 つの送り）。横はアプリの本物の form sheet で見る（DP-6 の iPad の横は、試しのアプリの `UIRequiresFullScreen` の双子で測った）。
- **第 7 版**（記録の L19 の「見直しの直し」）: 1〜6 は D1 のコードで ○（記録の L17 の (d)）。第 7 版で替えた送り（L18 の落ち着かせ）に当たる 3（狭い形）と 6（27.3 の iPad 13 の切り替え）は、D1 の形の通しの run の zip で、答える手元のシミュレータでもう一度見る（3 は iOS 27.2 の iPad 13 と iPhone、6 は iOS 27.3 の iPad 13）。V の宣言の push の前に答える台が無ければ、その項目を §12.1 の 20 に【未確認】として残して V に進む（V を止める理由にしない。27.2 は CI の `DateRowsUITests` の 2・5 と、de・ja の date の写真が同じ送りを見る。27.3 は本人の確かめ表の行 1・3（iPad Pro 13、TestFlight）で見る）。見て × なら、次の箇条のとおり止めて読む。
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

**道具の写し（T0a・T0b。第 2 版で 2 つに分けた。今はしない）**: `asc16` → `asc161`（`base161`・`ver161`・`enter161`・`submit161`・`release161`・`whatsnew161`・`read_build161`・`web161_support`・`asc`・`jwt`・`age161.json`・`emoji-data-16.0.txt`・`test/`。写真の入れ替えは無いので `photos161` は作らない）。`confirm16` → `confirm161`、`d4watch16` → `d4watch161`、`d3-16`・`d3env16.sh` → `d3-161`・`d3env161.sh` も同じ形で作る。**1.6 の道具と 1.6 の審査の見張り（`d4watch16`）は、1.6 の D5 を記録するまで 1 字も替えない・名前も替えない**（写すのは新しいフォルダへで、1.6 の物は替わらない）。

- **T0a（D3 の前。1.6 の公開を待たない）**: 写しと、下の表の「T0a」の値の当てはめ。`read_build161`（TestFlight のビルドを読む）と `confirm161`（確認ページ）は T0a の後で使える。T0' の偽の Connect の試験もここで回す。第 1 版は T0 を丸ごと 1.6 の D5 の後に置いたので、D3（TestFlight と確認ページ）が 1.6 の審査しだいになり、§0.6 の「12/26〜28 ごろ」と食い違っていた。
- **T0b（1.6 の D5 の後で D4 の前）**: 下の表の「T0b」の値を読んで当てはめ直し、`test/run_all161.sh` と T0' をもう一度回す。Web の結び（`WEB_BASE`・`WEB_LIVE16`）が T0a の仮の値と替わり、確認ページの SUPPORT の差が替わる時は、確認ページのその所だけを作り直して本人に知らせる（コードは替わらないので確かめ表はやり直さない）。

**結び直し**（`base161.py` ほか）:

| 名前 | 1.6.1 | いつ |
| --- | --- | --- |
| `VS, PREV` | `'1.6.1', '1.6'` | T0a |
| `MIN_BUILD`・`PREV_BUILD` | 39・38（1.6 のビルド。番号と id） | T0a |
| 拒む古いビルド（`OLD_BUILDS`・`OLD_NAMES`） | 38 以下（38 の id は T0' の GET で読む）。番号と id の両方で | T0a |
| 書かない前の版の id（足す） | 1.6 の版 b7f50bf3-8aa8-44ab-9635-ee8ef0c6dd59、appInfo 1ce674bf-8308-4064-bb1a-80c55ea0af45、提出 5b23abed-84b5-43b3-91c5-be4d86fbd1f9【事実: `docs/R1_6.md` の D4】。1.5.1 以前の id も残す | T0a |
| `APPROVED16`（拒む承認の commit） | b3e3244 | T0a |
| `V16_COMMIT`（`OLD_COMMITS` に足す） | da70603 | T0a |
| `V161`（確かめた commit） | V の後にリードが入れる（タグ `r161-v-<commit>` の commit。1.6 の `V16` と同じ形） | V の後（D3） |
| `IOS_BRANCH`・`V_TAG_PREFIX`・`CONTRACT` | `'r161'`・`'r161-v-'`・`'docs/R1_6_1_CONTRACT.md'` | T0a |
| `OWNER_ENTER`・`OWNER_SUBMIT`・`OWNER_RELEASE` | 「この内容で入れてよい」・「1.6.1 を審査に提出して良い」・「1.6.1 を公開して良い」 | T0a |
| `TABLE_HEAD` | 1.6 と同じ `'\| # \| 端末 \| すること（1 文目は始まりの形） \| こうなれば合格 \| 長くて \|'`（5 列） | T0a |
| `TABLE_ROWS`・`ROWS`・試験の数 | 10（契約と同じ commit で決める） | T0a |
| `contract_vs_v_problems` | 写す（§6.6 の守り 2） | T0a |
| `LEGAL_PAGE_SHA256` | 1.6 と同じ値（88d92f7 の 4 ページの sha256。1.6 も 1.6.1 も規約とプライバシーポリシーを替えないので、替わらない事を見るだけ）。`FIX_DOC` は無し。T0b で 1.6 の D5 の後の Web main の 4 ページが同じ sha256 である事を読む | T0a（T0b で読む） |
| `WEB_FILES`（release161） | SUPPORT の 2 つ（`app/support.html`・`app/en/support.html`） | T0a |
| `WEB_TREE` | `web161`（新しい独立 clone） | T0a |
| `WEB_LATEST` | `'23:00'`（1.6 のまま） | T0a |
| `AGE` | `age161.json`（今の鍵のまま） | T0a |
| `WEB_BASE`（web161_support） | T0a では仮に 1.6 の D5 で公開する Web の候補（1.6 の記録から読む）。T0b で 1.6 の D5 の後の Web main に替える | T0a（仮）→ T0b |
| `R16`・`R16_R` | 1.6 の D5 の後の main と、その 2 つ目の親 | T0b |
| `WEB_LIVE16` | 1.6 の D5 の後の Web main | T0b |
| main の取り込み | 1.6 の D5 の後の main を `r161` へ `--no-ff`（§1.1。D4 の 4o） | T0b の後・D4 |

**whatsnew161 の結び直し**（T0a。値は D2 の文で決まる）: `POINTS` は §7.2 の点の数、`APP_TERMS` は新機能の文が使うアプリの字（`event.start`・`event.end`・`event.allDay` など）、`NOTE_OLDS` に "What is new in 1.6" を足す。`NOTE_EDITS` は §7.3 の 3〜5 行目と 27 行目のほかに替える行（1.6 の繰り返しの説明を短くする所。無ければ空）、`NOTE_TERMS` は審査メモが引くアプリの en の字（1.6 の `('recurrence.futureEvents', 'event.repeat.custom')` を残すかを含めて D2 で決める）。契約の読みは 1.6 と同じ形（§7.2 に D2 で書く `**ja（N 点）**:`・`**en-US（N 点）**:` の点、§7.3 の ```text の塊 1 つ、「日本語の要約（27 行目）:」の行）。

**順**:
1. T0a・T0'（上）。D3 の前（1.6 の公開を待たない）。
2. D3: testflight.yml（タグ `r161-v-…`）→ `read_build161`（VALID）→ EU の記録 → §9 の字の通し → 承認の commit → `confirm161/build_page161.py` → 本人の表と言葉。
3. T0b（上）。1.6 の D5 の後。
4. D4:
   - 4o 1.6 が READY_FOR_SALE で main にまとまったことを確かめ、main を `r161` へ `--no-ff` で merge（§1.1）。`git diff <確かめた commit> HEAD -- Sources TegakiKit Tests tools .github project.yml` が空を確かめる。
   - 4a `ver161 ready`（作れるかだけを読む）
   - 4b `ver161 create --build N`（「1.6.1 を審査に提出して良い」が要る）
   - 4c `enter161 plan → apply → verify`（「この内容で入れてよい」と承認の commit が要る）
   - 4d `submit161 check → submit`（「1.6.1 を審査に提出して良い」）→ 見張り `d4watch161`（15 分ごと、GET だけ）
5. D5: iOS の読み場所で `git fetch` → `release161 check` → `release161 web`（Web の SUPPORT 2 つ）→ `release161 release`（「1.6.1 を公開して良い」）→ repo の SUPPORT の「最終更新」を公開日に → `r161` を main へ `--no-ff`（「まとめて良い」）→ main の CI → 日本の店 → 本人の手元の 2 つのフォルダを `pull --ff-only` → 記録。

**D4 の関門**:
1. V ○（タグ `r161-v-…`）と Duo ○。
2. ビルドが VALID で 39 以上、タグの commit から作った物。
3. T0b の当てはめの後に、`test/run_all161.sh` と T0' の偽の試験が緑。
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
| V が ○ にならず、V' の決まりにも当たらない（第 8 版で足した。2 回目の V の形） | 同じコードの通しの run はもう回さない（C16 §8.1）。続け方を記録に書き、コードか CI を替えて契約の版を上げ、新しい宣言から V。替えが `tools`・`.github`・docs だけなら、D1 の形の通しの run は §8.1 の D1 の行の甲か乙、変異・D1c の Duo・手元の通しは前の結果のまま。アプリかテストを替えたら、D1 の形の通しの run と D1c（替わった所に当たる組）から |
| D3 で不具合 | コードを直し、V を宣言からやり直し、新しいビルド。確かめ表は全部やり直す（10 行） |
| §9 の字の通しで表の字と画面が違った | §9 を直し、版を上げる（コードを替えなければ V はそのまま） |
| お尋ね 1 を「今のまま」に替えたい | `EventRepeatSection` の変更を外す（Y の 1 commit）。§3.8・`.repeatEnd` と `.repeatEndRow`・RD-8・RD-11・`DateRowsUITests` の 5・写真 2 枚を外し、版を上げる。確かめ表の行 4・10 をやり直す |
| お尋ね 2 を「保存を押せなくする」に替えたい | 「保存」に `.disabled(isBusy \|\| form.endIsBeforeStart)` を足す（`EventDateWiringTests` と RD-9 を替える。線 ⇔ 日付の誤りなので、§3.2 の断られた時の閉じと送りは繰り返しの赤い字にだけ残る）。`DateRowsUITests` の 4 を「保存が押せない」に替える。版を上げ、確かめ表の行 2・7 をやり直す |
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

**上から順に**試してください。行 1〜5 は iPad（iPad Pro 13）、行 6〜10 は iPhone（iPhone 18 Pro Max）です。どの行も、その行の中で試しの予定を作るところから始まり、前の行の結果を使いません。「すること」の ①②③ は押す順番で、「こうなれば合格」の同じ番号は、その時の見え方です。結果は「1〜4 ○、5 ?、6〜10 ○」のように、番号と印だけをこの会話に書いて送ってください。○ = 「こうなれば合格」のとおり。× = 違う（その画面の写真も送ってください）。? = 迷った・できなかった（そのまま次の行へ進んで構いません）。

**準備**:

- 使うのは **iPad Pro 13 と iPhone の 2 台**です。ほかの iPad では何もしなくて構いません。
- その 2 台に、TestFlight で 1.6.1 を入れてください。2 台とも、てがきカレンダーの 設定 › 情報 の「バージョン」に「1.6.1 (番号)」と出る事を見てください。
- **試しのカレンダーを作ってください**（1.6 の時の物は消したので、もう一度作ります）: iPhone の「カレンダー」のアプリで、画面の下の、暦の絵のボタン（字はありません）→ いちばん下の「カレンダーを追加」→ 出てきた 2 つのうちの「カレンダーを追加」。名前を「**てがきテスト**」、「アカウント」を **iCloud** にして、右上の ✓ を押します（だれとも共有しないでください）。カレンダーの一覧で、「iCloud」の見出しの下に「てがきテスト」があれば、できています。無ければ消して作り直してください。**2 回作っても出なければ、ここで止めて知らせてください**。
- iPad の「カレンダー」のアプリでも、左上のいちばん左の暦の絵のボタン（字はありません）で一覧を出し、「てがきテスト」が「iCloud」の見出しの下に出るまで待ってください（数分かかる事があります）。
- **iPad と iPhone の両方で**、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を「**てがきテスト**」にしてください。替える前に、今出ている名前をメモしてください（終わったら元に戻します）。
- 2 台とも、てがきカレンダーの上の「＋予定」（iPhone では「＋」だけ）を押し、「カレンダー」の行が「てがきテスト」になっている事を見て、「キャンセル」で閉じてください。
- 試しの日は、どの行も **2027 年**です。「開始」の暦は今月で開くので、暦の右上の「›」（月の名前の横の「›」ではない方）で送り、年も見てください。
- 月のページで「ひにち」の予定が見えない時は、その日の「+2件」のような字を押すと、その日のページで見られます。
- 予定を指で押した所に、小さな点が残る事があります。前の版からの動きなので、× にしないでください（消しゴムで消せます）。
- てがきカレンダーの 設定 › 週の始まり は、今のままで構いません。ここまでできたら、行 1 に進みます。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | iPad | てがきカレンダーを開いている（どのページでもよい）。① 上の「＋予定」を押し、「タイトル」に「ひにち1」と入れる。「終日」がオンならオフにする。② 「開始」の行の日にちのボタンを押す。③ 暦の「›」で **2027 年** 3 月まで送り、8 日を押す。④ 「開始」の行の時刻のボタンを押し、輪を回して 10:07 にする。⑤ 同じ時刻のボタンをもう一度押す。⑥ 「保存」を押す。⑦ 上の「月」を押し、「›」で 2027 年 3 月まで送り、8 日の「ひにち1」を指で押して開く。見終わったら「キャンセル」で閉じる | ② その行のすぐ下に月の暦が開き、その下に「終了」の行も、指で動かさなくても見えている。暦のいちばん左の列は、月のページと同じ曜日（設定が自動か月曜なら「月」）。③ 暦は開いたままで、「終了」の日にちも 3 月 8 日に替わる。④ 暦が閉じて、同じ所に時と分の輪が開く。分は 00・01・02 と 1 つずつ動く（5 分ごとに飛ばない）。10:07 にすると「終了」は 11:07 に替わる。⑤ 輪が閉じる。⑥ 画面が閉じる。⑦ 「開始」が 10:07、「終了」が 11:07 と出る | — |
| 2 | iPad | てがきカレンダーを開いている。① 上の「＋予定」を押し、「タイトル」に「ひにち2」と入れる。「終日」がオンならオフにする。② 「開始」を **2027 年** 3 月 9 日 14:00 にする（「終了」は自動で 15:00 になります）。③ 「終了」の行の時刻のボタンを押し、輪を 13:00 にする。④ 「保存」を押す。⑤ 「開始」の行の時刻のボタンを押す。⑥ 輪を 12:00 にする。⑦ 「保存」を押す。⑧ 月のページで 2027 年 3 月 9 日の「ひにち2」を指で押して開く。見終わったら「キャンセル」で閉じる | ③ 「終了」の日にちと時刻の 2 つのボタンに取り消し線が付く（赤い字はまだ出ない）。④ 開いていた輪が閉じ、「終日」の行のすぐ下に赤い字「終了は開始より後にしてください」が、指で動かさなくても見える所に出る。画面は閉じない。⑤ 赤い字が消える（線は残る）。⑥ 線が消える。「終了」は 13:00 のまま。⑦ 画面が閉じる。⑧ 「開始」が 12:00、「終了」が 13:00 と出る | — |
| 3 | iPad | てがきカレンダーを開いている。① 上の「＋予定」を押し、「タイトル」に「ひにち3」と入れる。「終日」がオンならオフにする。② 「終了」の行の時刻のボタンを押す。③ 輪を開いたまま、「終日」をオンにする。④ 「開始」の行の日にちのボタンを押し、**2027 年** 3 月 10 日にする。⑤ 「終了」の行の日にちのボタンを押し、3 月 12 日にする。⑥ 「保存」を押す。⑦ 月のページで 2027 年 3 月を見る | ① 上から「開始」「終了」「終日」の順に並んでいる。② 「終了」の行のすぐ下に時刻の輪が開く。③ 時刻のボタンが消えて、開いていた輪も閉じる。行の名前は「開始」「終了」のまま。④ 「開始」の行のすぐ下に暦が開く。⑤ 「開始」の暦が閉じて、「終了」の行のすぐ下に暦が開く（開くのは 1 つだけ）。⑥ 画面が閉じる。⑦ 3 月 10 日〜12 日に終日の予定「ひにち3」が出る | — |
| 4 | iPad | てがきカレンダーを開いている。① 上の「＋予定」を押し、「タイトル」に「ひにち4」と入れる。「終日」がオンならオフにする。② 「開始」を **2027 年** 4 月 5 日（月）9:00 にする。③ 「繰り返し」（見えなければ、指で動かして出す）を「毎週」にし、出てきた「終わり」を「日付」にする。④ 出てきた「日付」の行のボタンを押す。暦は 5 月（5 月 5 日）で開くので、「‹」を 1 回押して **2027 年 4 月**に戻し、26 日を押す。⑤ 「開始」の行の日にちのボタンを押す（見えなければ、指で動かして出す）。⑥ 「保存」を押す。⑦ 月のページで 2027 年 4 月を開き、5・12・19・26 日を見る。⑧ 12 日の「ひにち4」を指で押して開き、「開始」の日にちを 4 月 13 日にして「保存」を押す。⑨ 出た問いで「この回だけ」を選ぶ | ④ その行のすぐ下に暦が開く（浮いた枠ではない）。⑤ 「開始」の行のすぐ下に暦が開く。⑥ 画面が閉じる。⑦ 4 日とも「ひにち4」がある。⑧ 1.6 と同じ「この回だけ」「以降すべて」の問いが出る。⑨ 12 日の「ひにち4」だけが 13 日へ動く（5・19・26 日はそのまま） | — |
| 5 | iPad | てがきカレンダーを開いている。① 上の「＋予定」を押す。「終日」がオンならオフにする。② 「開始」の行の時刻のボタンを押して輪を開く。③ 輪の真ん中の時刻を指で 1 回押し、出てきた数字の入れ方で「1430」と入れる（入れ方が出なければ、輪を回して 14:30 にする）。④ 「キャンセル」を押す（数字の入れ方だけが閉じて、予定の画面が残った時は、もう 1 回押す） | ③ 「開始」の行の時刻のボタンが 14:30 になる（数字で入れても、輪を回しても ○）。数字の代わりに細い帯だけが出た時は、輪を回して 14:30 にして、「?」とどう見えたかを書いてください。輪も回せない時は ×。④ 何も保存されずに閉じる | — |
| 6 | iPhone | てがきカレンダーを開いている（どのページでもよい）。① 上の「＋」を押し、「タイトル」に「ひにち6」と入れる。「終日」がオンならオフにする。② 「開始」の行の日にちのボタンを押し、暦の「›」で **2027 年** 3 月まで送り、15 日を押す。③ 「開始」の行の時刻のボタンを押し、輪を 7:23 にする。④ 同じ時刻のボタンをもう一度押す。⑤ 「保存」を押す。⑥ 上の「月」を押し、「›」で 2027 年 3 月まで送り、15 日の「ひにち6」を指で押して開く。見終わったら「キャンセル」で閉じる | ② 「開始」の行のすぐ下に暦が開き、その下に「終了」の行も、指で動かさなくても見えている。15 日を押しても暦は開いたままで、「終了」の日にちも 3 月 15 日に替わる。③ 暦が閉じて、同じ所に輪が開く。分は 1 つずつ動き、7:23 も選べる。「終了」は 8:23 に替わる。④ 輪が閉じる。⑤ 画面が閉じる。⑥ 「開始」が 7:23、「終了」が 8:23 と出る | — |
| 7 | iPhone | てがきカレンダーを開いている。① 上の「＋」を押し、「タイトル」に「ひにち7」と入れる。「終日」がオンならオフにする。② 「開始」を **2027 年** 3 月 16 日 14:00 にする（「終了」は自動で 15:00 になります）。③ 「終了」の行の時刻のボタンを押し、輪を 13:00 にする。④ 「保存」を押す。⑤ 「開始」の行の時刻のボタンを押す。⑥ 輪を 12:00 にする。⑦ 「保存」を押す。⑧ 月のページで 2027 年 3 月 16 日の「ひにち7」を指で押して開く。見終わったら「キャンセル」で閉じる | ③ 「終了」の日にちと時刻の 2 つのボタンに取り消し線が付く（赤い字はまだ出ない）。④ 開いていた輪が閉じ、「終日」の行のすぐ下に赤い字「終了は開始より後にしてください」が、指で動かさなくても見える所に出る。画面は閉じない。⑤ 赤い字が消える（線は残る）。⑥ 線が消える。「終了」は 13:00 のまま。⑦ 画面が閉じる。⑧ 「開始」が 12:00、「終了」が 13:00 と出る | — |
| 8 | iPhone | てがきカレンダーを開いている。① 上の「＋」を押し、「タイトル」に「ひにち8」と入れる。「終日」がオフなら、オンにする。② 「開始」の行の日にちのボタンを押し、暦の「›」で **2027 年** 3 月まで送り、17 日を押す。③ 「保存」を押す。④ 上の「月」を押し、2027 年 3 月を見る | ① 「開始」「終了」「終日」の順に並び、終日の時も行の名前は「開始」「終了」のまま。② 暦のいちばん左の列が、月のページと同じ曜日。③ 画面が閉じる。④ 3 月 17 日に終日の予定「ひにち8」が出る | — |
| 9 | iPhone | てがきカレンダーを開いている。① iPhone を横にする（画面が回らない時は、コントロールセンターの「画面縦向きのロック」を切る）。② 上の「＋」（横では「＋予定」と出る事もあります）を押す。「終日」がオンならオフにする。③ 「終了」の行の時刻のボタンを押す（見えなければ、指で動かして出す）。④ 輪を指で回して、少し後の時刻にする。⑤ 「キャンセル」を押し、iPhone を縦に戻す（ロックを切った時は、元に戻す） | ③ 開いた輪が、指で動かさなくても全部見える。④ 輪が回り、「終了」の時刻のボタンの字も替わる。⑤ 何も保存されずに閉じる | — |
| 10 | iPhone | てがきカレンダーを開いている。① 上の「＋」を押し、「タイトル」に「ひにち10」と入れる。「終日」がオンならオフにする。② 「開始」を **2027 年** 5 月 3 日（月）9:00 にする。③ 「繰り返し」（見えなければ、指で動かして出す）を「毎週」にし、出てきた「終わり」を「日付」にする。④ 出てきた「日付」の行のボタンを押す。暦は 6 月（6 月 3 日）で開くので、「‹」を 1 回押して **2027 年 5 月**に戻し、17 日を押す。⑤ 「保存」を押す。⑥ 上の「月」を押し、2027 年 5 月を見る | ④ その行のすぐ下に暦が開く。⑤ 画面が閉じる。⑥ 5 月 3・10・17 日に「ひにち10」があり、24 日には無い | — |

**終わったら**:

- まず、iPad と iPhone の両方で、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を、メモした元の名前に戻してください。
- × の行や、行 5 のほかに「?」の行がある時は、試しの予定を消さずに、先に結果を送ってください（こちらで読んでから、消してよいとお伝えします）。
- それ以外（全部 ○ か、「?」が行 5 だけ）の時は、試しの予定をまとめて消します: iPhone の「カレンダー」のアプリで、画面の下の、暦の絵のボタン（字はありません）→「てがきテスト」の ⓘ →「カレンダーを編集」の画面の下の赤い「カレンダーを削除」（もう一度聞かれたら、もう一度「カレンダーを削除」を押します）。中の「ひにち」の予定もいっしょに消え、iPad からも消えます。消すのは「てがきテスト」だけです（ほかのカレンダーの予定は消えません）。
- 最後に、結果を送ってください。全部 ○（行 5 だけは「?」でも構いません）なら、「お願いする言葉」の 4 行もいっしょに送ってください。

**表の下**（確認ページに出さない）: 行 5 は iPadOS 27.3 のシステムの輪の不具合（細い帯だけが出る。Web の読みでは 27 で一部直った）に当たるかを見る行で、「?」でも、輪を回して選べれば提出を止めない（てがきの作りでなくシステムの輪のため）。× は「輪も回せない」時だけ。

---

## 10. 危険

| # | 危険 | 見込み | 減らし方 |
| --- | --- | --- | --- |
| R1 | 凍結の `EventDragUITests` が時刻をラベルで探す | 中 | 見える字をラベルに（「開始 17:00」）。「から」を入れない。RD-5 |
| R2 | `.graphical` の暦を `Form` の行に入れた時、切れる・跳ねる（6 週の月に替わる時も） | 中 | 日付だけの暦と別の輪（FB13699023 を避ける）。DP-3、D1 の写真、本人の 27.3 の端末（行 1・6）。DP-3 は ○（27.2・27.3。暦はいつも 6 週分の高さで、切れ・跳ねは無い）なので、`minHeight` の手当ては要らない（第 3 版） |
| R3 | 1 行の 2 つのボタンが両方動く | 低 | `.borderless`。行そのものは押せない（純正も名前を押しても何も起きない）。DP-5 は読み上げで ○。指で押した時は CI の `DateRowsUITests` の 1（iPhone・iPad）で見て、落ちたら行の作りを替える（第 3 版） |
| R4 | 輪の値の書き戻し（回している途中に輪が戻る、秒だけの差で置き直す、開いただけで値が替わる）。第 3 版までの「5 分の外の分が丸められる」は、第 4 版の 1 分の輪で無くなった | 低 | 値は `.valueChanged` の時だけ書く。`setDate` は最後に置いた値と 60 秒以上違う時だけで、`picker.date` と比べない（§3.4）。DP-2（5 分の形で測った）、手元の通しの 1（1 分の形） |
| R5 | iPad の輪の数字の入れ方の不具合（FB22517457、27 で一部直った） | 中 | システムの部品で、今の浮いた枠の輪と同じ。行 5。回せばどちらでも選べる |
| R6 | `.graphical` が `calendar.firstWeekday` に従わない（iOS の版によって locale に従う報告がある） | 低〜中 | 今の浮いた枠は日曜（既定の 1）、純正は月曜を同じシミュレータで見た。DP-1（既定が日曜と月曜の地域 4 つ × 1/2、27.2 と 27.3）。DP-1 は ○ で、27.2・27.3 では閉じた（手当て (1)・(2) は要らない。第 3 版）。iOS 17〜26 は見ない（§12.1） |
| R7 | 時間帯・夏時間・終日の終わり（次の日の 0:00） | 低 | 形の値（`start`・`end`・`endPickerDate`・`draft`）は替えない。単体テスト（終日 3 日、日をまたぐ） |
| R8 | 1.6 の繰り返しとの絡み | 低 | 規則は今どおり保存の時に開始から作る。問いの出し分けは `repeatEdit` だけを読む（替えない）。線の間は日付の誤りが先。行 4、手元の通しの 5 |
| R9 | 黙って直さなくなる、ふるまいの替わり | 低 | 線がその場で知らせ、「保存」で赤い字（Q2）。行 2・7 |
| R10 | キーボードと手書き入力（Scribble） | 低 | ボタンを押すとまずタイトルの focus を外す。タイトルの手書きは替わらない。タイトルに触れても開いた物は閉じない（純正） |
| R11 | 読み上げ | 低 | 線も読む（値＝今の赤い字）。開いた物に `.isSelected`。Reduce Motion |
| R12 | 狭い幅（Duo の外・Slide Over・大きい字・de・fr） | 中 | `ViewThatFits`（1 行・2 段・縦積みのうち入る形。§3.11）。Duo の写真を目で、手元の通しの 3 |
| R13 | lint のキー（L-8・L-3）と L-14 | 中 | キーの足し引き 0（§3.7）。`firstWeekday` は `WeekStartChoice.swift` だけ（§3.5）。下調べの設計のメモの読み違いを契約で直した |
| R14 | 写真の替わり・B3 の参照 | 中 | 宣言の所と、わけを添えた測り直し（§6.3） |
| R15 | 下調べのシミュレータは 27.2、本人の端末は 27.3 | 中 | 手元に 27.3 のランタイムがある【事実: 2026-12-20 の `xcrun simctl list runtimes`】ので、DP を 27.2 と 27.3 で回し、D0 で純正の見比べを 27.3 でもやり直す（D0 の関門 18。第 5 版）。残る【未確認】の所と R2・R5 は本人の行 |
| R16 | 1.6 の審査中・年末年始の審査の遅れ | 中 | `r16` の上で今から作り、1.6 の公開の後に main を merge で取り込む（rebase しない）。1.6 が戻されたら、その直しを merge。提出は 1.6 の公開の後 |
| R17 | 1.7（主催者の判定・月の長押しの終日）が同じシートに触れる | 低 | 1.6.1 を先に出す。1.7 の基準の写真は 1.6.1 の物になる |
| R18 | 手元のデバッグのビルドがシミュレータでアイコンを押すと落ちる（`CKContainer` の作り） | 低 | 手元の通しは `--no-icloud` で起こす（1.6 と同じ）。CI には当たらない |
| R19 | build.yml の大きさ（330,000 B） | 中 | 新しい段の中身を `tools/ci/*.sh` に（§6.2）。push の前に測る |
| R20 | 1.6 の V の成果物が消える前に控えられない | 低 | S0' を 12/25 まで（§6.7）。消えたら `ja-baseline.yml` で da70603 の写真を同じ日に撮り直して比べる |
| R21 | `Form`（List）は行を遅れて作るので、開いた同じ更新の中で `scrollTo` すると、入れたばかりの行がまだ無く外れる。初めから開いた形では `.onChange` が起きず送られない | 中 | 次の runloop で送る。`.onAppear` でも送る（§3.2）。DP-7、`DateRowsUITests` の 2・5。第 6 版（L14）: 暦が後で伸びて下の行を押し出す形（D1 の run 50677518462 の iPad の 2 が 1 回落ちた）に、0.6 秒後のもう 1 回の送り（いちばん少ない送りだけ。§3.2）。RD-15 で守る。D1 の run 50714382836 では iPad の 2 は 27.5 s で通った。第 7 版（L18）: V の run 51001338929 の de の iPad 13 で、開いた時のシートの最初の配置がメインのキューを塞ぎ、2 つの送りが Form の動かしの前か直後に走って「Ende」がカードの下に残った。送りの落ち着かせ（2 秒の窓の中で 0.6 秒後と、開いた物と Form の高さが替わるたびに、今と 0.2 秒後。§3.2）。RD-15〜RD-23 で守る |
| R22 | iPad の form sheet（580×660 pt、横 580×640、見える高さ 596 pt・横 576 pt）で、開始の行の下に暦の行（405.5 pt）が開くと「終了」の行が見える所の外へ押し出される（第 2 版の見直しの【推定】を、第 3 版で DP-3・DP-6 の数に直した） | 中 | 開いた物のすぐ下の行と押した行へ送る（§3.2 の `scrollTarget`）。DP-6 は契約の 4 つの形で ○、`DateRowsUITests` の 2、確かめ表の行 1 |
| R23 | `UIViewRepresentable` の輪が `Form` の行で高さを取らない・取りすぎる（輪は約 216 pt） | 中 | `sizeThatFits` で `intrinsicContentSize` を返す。DP-3 は ○（輪の行 216 pt）、写真 `start-time` |
| R24 | `ViewThatFits` は行ごとに別々に決めるので、開始だけ 2 段・終了は 1 段になり、ボタンの位置がそろわない | 中 | 名前の列も 2 つの名前の幅にそろえ、2 つの行の中身の幅を同じにする（§2.1）。DP-8、写真 pseudo・de |
| R25 | 字の大きさ AX5 では 2 段でもボタンが入らない | 低〜中 | 3 つ目の形（縦積み）を足す（§2.1）。DP-8 で、iPhone の ja の AX5 は `.abbreviated` の字（ボタン 435 pt）だと縦積みでも入らなかった。`.medium`（297 pt）は入るので、DP-4 の直し（§3.4）で閉じた（第 3 版）。手元の通しの 3 |
| R26 | 27.3 の iPad 13 で、開いたまま「終了」の日にち → 「開始」の日にちと切り替えると、押した行が見える所の上に出る（DP-6、5 回中 3 回、20.5 pt。27.2 と iPad mini は 0 回。第 3 版） | 中 | 広い時は下の行 → 押した行の 2 つの送り（§3.2）。第 6 版: 0.6 秒後にもう 1 回同じ 2 つを送る（いちばん少ない送りなので、合っていれば動かない）。第 7 版: 落ち着かせの間、高さが替わるたびにも同じ 2 つを送る（§3.2）。CI は 27.2 で出ない見込みなので、D1 の後の手元の通しの 6（27.3）で見る。本人の端末は 27.3（確かめ表の行 1・3） |
| R27 | iPhone の横では暦（375 pt）が見える高さ（304 pt）に入らない（DP-6。第 3 版） | 低 | 受け入れる（§0.1 に書いた）。狭い時の暦は anchor `.top` で上の端（月の名前と矢印）から見せ、下は指で送る。輪は入る（確かめ表の行 9） |
| R28 | 本人の決めで純正と違える所が 1 つある（選び方のうちの分の刻み: 輪の分は 1 分ずつ、純正は 5 分ずつ。ほかの違いは 0n-10。第 5 版で限った）。大きく動かす時は分の列を長く回す（60 の目。今の 1.6 の輪と同じ）。1 分の輪の包みは DP で測っていない（DP-2・DP-3 は 5 分の形。第 4 版） | 低 | 本人の決め（0n-35）。§0.1 に違いをそのまま書いた。数字の入れ方（確かめ表の行 5）も使える。1 分の形は D1 の写真 `start-time`、手元の通しの 1、確かめ表の行 1・6 で見る（§12.1 の 19） |
| R29 | 台の守り（N260）が実行機で初めて走る。元気な台を切る（自分で戻るはずの遅い台が、やり直しの分だけ長くなる）、やり直しの iPad mini も答えない、`-collect-test-diagnostics never` が Xcode 27.2 で違う動きをする（第 8 版） | 低〜中 | 上限は、止まらなかった番の一番長い物（Blank 1,395 s・J-4 1,026 s・span-shots-my の起動 893 s）と、通った 47 の番の一番長い無言（186 s）から決めた。1.6 の D0 から 2 回目の V までの読めるログの止まった 13 の番では、切るのは 6（そのうち 3 は自分で戻った番で、やり直しが値段）。切らない台は前の段とバイトまで同じ（手元の偽の道具の試し）。見込みは行 0 で、出たら §6.1 の読み方で数える。初めての証拠は、第 8 版の初めの通しの run |

---

## 11. 決めどころ（0n-n）

| # | 決めどころ | 既定 | 理由 |
| --- | --- | --- | --- |
| 0n-1 | 版 | 1.6.1（1.6 のすぐ後の小さな版） | リードの決め L42（§1.2） |
| 0n-2 | 枝と 1.6 との順 | `r161` ← `r16` 5231309。1.6 の D5 の後に main を `--no-ff` の merge で取り込む。提出は 1.6 が READY_FOR_SALE の後 | 履歴を書き替えない。1 つのアプリで審査に出せる版は 1 つずつ |
| 0n-3 | 下に開く・1 つだけ | `@State openField` 1 つ。日付は `.graphical` の日付だけ、時刻は別の輪。開け閉め・閉じ方・送り先は `EventDateField` の純粋な関数だけで決め、`openField` に入れるのはその戻り値だけ（第 2 版） | 純正【観察】。時刻つきの `.graphical` を条件で入れると切れる（FB13699023）。変異の枝では UI テストが走らないので、決めを単体テストで守る（§5.7） |
| 0n-4 | 終わりが始まりより前 | 黙って直さず線。`setEnd` の直しを外す。`init`・`setAllDay` の直しは残す | 純正【観察】。押す順で結果が違う弱さを無くす |
| 0n-5 | 時刻の輪 | `UIDatePicker` の `.wheels` を包む（`configure`）。分の刻みは **1**（第 4 版。0n-35。第 3 版までの 5 分・`roundsToMinuteInterval = true` は外した）。値は `.valueChanged` だけ。`setDate` は最後に置いた値と 60 秒以上違う時だけ（第 2 版） | 行の下に置く輪（純正【観察】）。DP-2・DP-3・DP-7 で測ったのはこの包みの形。回している途中の輪を戻さず、秒だけの差で置き直さない（§3.4） |
| 0n-6 | 行の順・名前 | 開始・終了・終日。終日も名前は開始/終了。`event.startDay`・`event.endDay` は読み上げに残す | 純正【観察】。lint L-8・L-3 |
| 0n-7 | ボタンのそろい | 種類ごとに見えない字で幅をそろえる | 純正【観察】 |
| 0n-8 | 開いている時の色 | 替えない（`.isSelected` で読み上げ） | 純正【観察】（写真の拡大で黒のまま） |
| 0n-9 | 暦の週の始まり | アプリの設定。`Calendar` を作る関数は `WeekStartChoice.swift` に | 月のページとそろえる。lint L-14 |
| 0n-10 | 純正から写さない物 | iPad の吹き出し・時間帯の行・終日オフで輪がひとりでに開く動き・繰り返しの言葉・破棄の問い・次の正時の既定・輪の 5 分ずつ（第 4 版。0n-35） | 依頼の外か、アプリの作り（手書きのタイトル・端末の時間帯）に合わない。輪の 5 分ずつは本人の決め |
| 0n-11 | 繰り返しの「終わり」の日付 | 同じボタン＋下に開く暦、同じ `openField`。始まりより前の日は 1.6 のまま保存の時の赤い字（線なし） | **本人の答え「そろえる」（2026-12-20）**。線は純正で見ていない |
| 0n-12 | 線のまま「保存」 | 押せるまま、押すと今の赤い字、保存しない（`save()` を替えない）。断られたら開いた物を閉じ、赤い字へ送る（`.onChange(of: dateError)`。第 2 版） | お尋ね 2 は既定（おすすめ）のとおり（L4）。純正の ✓ も押せるまま【観察】。開いたままだと iPad で赤い字が見えない |
| 0n-13 | アプリの字 | 新しいキー 0。`L.text` はシートと繰り返しの行のファイルで呼び、新しいファイルには引数で | キーの `where` を替えない |
| 0n-14 | 凍結 | `TESTS_1_6`（10 行）を D0 で。219 行・14 段 | 各版が前の版のテストを凍結した形 |
| 0n-15 | 写真モード | `--screenshot-date`（5 つの値。第 2 版で end-day・end-time を外した）。`Sheet` に足さない | F-4。1.6 の `--screenshot-repeat` と同じ形。使わない値を持たない |
| 0n-16 | UI テストの触り方 | 日付のボタンを押す・読む（ラベル・値・frame・`isHittable`）・保存/キャンセルだけ。タイトルの欄と「終日」のスイッチに触れない、輪を回さない、暦の日を選ばない（第 2 版）。見える所の外の行を木に入れる時だけ、フォームの左の余白（どの行の外）を 200 pt ずつ 4 回まで短く引く（D1 のテストの作り。第 6 版で字にした。§5.5 の 5） | V に新しい揺れる触り方を入れない（1.6 の 0m-17 の形）。Form のスイッチは真ん中を押しても切り替わらないことがある。終日の形は写真モードの見本（終日）で見る |
| 0n-17 | 新しい写真 | 28 枚（ja・en・de × 2 台 × 4 つ、ja × 2 台 × repeat-end、pseudo × 2 台 × timed） | 確認ページと次の版の基準。en は日曜始まりの暦を見せる。pseudo は長い字の行の形（第 2 版） |
| 0n-18 | iPad の UI | fixed-rows-shots に段を 1 つ（中身は `tools/ci/`） | iPhone のジョブは自動で入るが、iPad は段が要る |
| 0n-19 | `setEnd` | 名前を残し、直しを外す | 呼ぶのはシートの Binding と凍結でない `EventEditorFormTests` だけ【事実】 |
| 0n-20 | ビルドの番号 | 39 以上 | 38 は 1.6 |
| 0n-21 | 店の写真 | 撮り直さない | 店の写真に予定の画面は無い【事実】 |
| 0n-22 | 新機能の文の K-8 の句 | 入れない | 新しい欄・保存の形が無い（1.4.1 と同じ） |
| 0n-23 | SUPPORT | 新しい `###` の節 1 つ（日英） | 使い方の替わりを書く場所 |
| 0n-24 | 審査メモ | 「What is new in 1.6.1」に替え、1.6 の繰り返しは短く残す | 4,000 B の中で |
| 0n-25 | 確かめ表 | 10 行（iPad 5・iPhone 5）、見出しは 1.6 と同じ 5 列、記録を送る行は無い（新しい記録の行が無い） | 道具の `TABLE_ROWS = 10` |
| 0n-26 | 道具の写し | T0a（写しと分かる値）は D3 の前、T0b（1.6 の D5 の後に決まる値）は D4 の前。1.6 の道具と見張りは替えない（第 2 版） | 前の版の道具は前の版の D5 まで 1 バイトも替えない（写しは別のフォルダ）。TestFlight と確認ページを 1.6 の審査しだいにしない（§0.6） |
| 0n-27 | Duo | D1c と V で dispatch。V ○ は Duo を含む | 1.6 の契約と同じ |
| 0n-28 | ダークの写真 | 撮らない（ライトだけ） | どの版の契約もライトだけで撮る |
| 0n-29 | 変異 | RD-1〜RD-14（RD-14 は第 3 版。RD-4 は第 4 版で「分の刻みを 5 に」へ向きを替えた）。`m1-expected.tsv` は単体テストだけで、表とちょうど同じで ○（第 2 版）。第 6 版: RD-15（もう 1 回の送りを外す）を足し、RD-1 は形 (b)、表は 26 行（§5.7）。第 7 版: RD-16〜RD-23（落ち着かせ。今ある組 `-d` に入れる）を足し、表は 29 行（§5.7。L19） | §5.7。変異の枝では UI テストが走らない |
| 0n-30 | 暦と輪とボタンの字の言葉 | `L.locale`（暦は `.environment(\.locale, L.locale)`、輪は `locale` で渡す。シート全体には付けない） | アプリの字は `L.locale`。`Locale.current` と言葉が違う時に、ボタン・暦・輪の言葉がずれないように（第 2 版） |
| 0n-31 | 開いた時の送り先 | 広い時は開いた物のすぐ下の行（開始 → 「終了」、終了 → 「終日」）、次の runloop で押した行（2 つの送り。第 3 版）。狭い時と繰り返しの日付は開いた物（狭い時の暦は anchor `.top`。第 3 版）。次の runloop で、初めから開いた形は `.onAppear` でも。いちばん少ない送り（anchor nil）は 0.6 秒後に同じ物をもう 1 回（同じ物が開いている時だけ。第 6 版。L14）。第 7 版（L18）: 落ち着かせ（0.6 秒後と、開いた物と Form の高さが替わるたびに、今と 0.2 秒後。開いた時か最初の配置から 2 秒の窓、人が触れたら終わり。§3.2） | iPad のカードで「終了」の行が押し出される（R22）。Form の行は遅れて作られる（R21）（第 2 版）。27.3 の iPad 13 の切り替えで押した行が隠れた（R26）。iPhone の横では暦が見える高さより高い（R27）（第 3 版。DP-6） |
| 0n-32 | 行の形 | 1 行・2 段・縦積みの 3 つ。名前の列も 2 つの名前の幅にそろえ、2 つの行は同じ形 | ViewThatFits が行ごとに決めるとボタンがそろわない（R24）。AX5（R25）（第 2 版） |
| 0n-33 | 訳す人への注（`app-S.json` の `comment`） | 1.6.1 では替えない。次にこれらのキーを替える版で「行の名前とボタンの読み上げの名前」に直す（申し送り） | 注は `Localizable.xcstrings` にも写るので、替えると資源のファイルが替わる。訳は今のままで通じる（§7.1。第 2 版） |
| 0n-34 | ボタンの字の形 | `DateFormatter` の `dateStyle = .medium`（日にち）・`timeStyle = .short`（時刻）、locale は `L.locale`、暦と時間帯は形の暦（`EventDatePill.dayText`・`timeText`。第 3 版） | DP-4: 第 2 版の `.abbreviated`・`.shortened` は ja・de で今の compact と違い、8 つの設定の全部で同じ字になったのはこの形だけ。DP-8 の iPhone の ja の AX5 の × もこれで消える |
| 0n-35 | 時刻の輪の分の刻み | **1 分**（`EventTimeWheel.minuteInterval = 1`。分の列は 00〜59 を 1 つずつ。今の 1.6 と同じ）。純正の 5 分ずつは写さない（本人の決めで純正と違えるのはここ 1 か所。ほかの違いは 0n-10。第 5 版で限った）。単体テストが 1 を見て、5 にする変異 RD-4 を落とす（第 4 版） | **本人の決め（2026-12-20 13:40 JST、字のまま）**: 「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」リードは本人に、分は 00〜59 を 1 つずつ回せる形にすると返した（記録 L10） |
| 0n-36 | 台の守り（N260）の切りの数え方 | テストも写真も始まる前の切りは、やり直しが通れば記録だけ（N228 と同じ）。それより後の切りは、ジョブが緑で終わっても数える実行機の止まり 1 回で、run の全部の 2 回に入る。`given up` は赤で、数える止まりか名の出た落ち。ipadmini のほかの台と、同じテストの続けた 2 回は止めて読む（§6.1。リードの決め。run の前に書く。第 8 版） | 数えない止まりは (J)・(S) の 2 つだけ（C16 §8.1）。段の中のやり直しは attempt を進めないので、書かないと緑のジョブに隠れる。起動だけの切りは、span-shots (1.3 app) の N228 の読み（回復した台は記録だけ）とそろえる |

---

## 12. 確かめていないことと出典

### 12.1 未確認（どこで確かめるか）

| # | 確かめていない事 | どこで |
| --- | --- | --- |
| 1 | 純正の「カレンダー」の **27.3** での形（下調べは 27.2。Web の読みでは 27.3 は移り方だけが替わった） | D0 の関門 18（手元の 27.3 のランタイムで。あると第 2 版の見直しの時に読んだ。第 5 版で関門にした）・本人の端末 |
| 2 | 線のまま純正の ✓ を押した時に何が起きるか | 写さない（Q2 の既定で足りる） |
| 3 | 純正で、終わり＝始まり、線の間に開始を動かす、繰り返しの終わりの暦、1 桁の時の字、輪の数字の入れ方、読み上げの言葉 | 1.6.1 は §3.1 の決まりで作る。本人の行 5 |
| 4 | 純正の暦の週の始まりが何の設定に従うか | 写さない（てがきはアプリの設定） |
| 5 | `.graphical` が `calendar.firstWeekday` に従うか（R6）。27.2・27.3 は DP-1 で ○（第 3 版。閉じた）。**iOS 17〜26（minOS は 17.0）では見ない**（手元にランタイムが無く、入れるにはダウンロードが要る。CI のワークフローにも iOS 17 のランタイムを選ぶ所は無い【事実: grep】。外れても暦の列の並びだけで、選んだ値は替わらない） | DP-1。17〜26 は見ない（本人の言葉があればランタイムを入れて見る） |
| 6 | ~~ボタンの字の形が言葉ごとに今の compact と同じか~~ → **閉じた**（第 3 版）: DP-4 で第 2 版の `.abbreviated`・`.shortened` は ja・de で違い、`DateFormatter` の `.medium`／`.short` は 8 つの設定の全部で同じだった。§3.4 をこれにした（0n-34） | — |
| 7 | ~~`project.yml` が新しいファイルをフォルダで拾うか~~ → **閉じた**（第 2 版の見直し）: `- path: Sources/TegakiCalendar`（`project.yml:51`）でフォルダごと拾う【事実】 | — |
| 8 | ~~変異の枝で UI の変異をどこで落とすか~~ → **閉じた**（第 2 版）: 変異は単体テストで落とす形にした（決めを純粋な関数と字の読みに出した。`m1-expected.tsv` は単体だけ。§5.7）。手元の zip の案は、CI の zip が `r161` でしか作られず変異したコードを試せないので取らない | — |
| 9 | 1.6 の審査が通る日と、1.6 の D5 の後の main の commit | 1.6 の見張り |
| 10 | 新機能の文で「純正の『カレンダー』」をどう書くか（Apple の名前の扱い） | D2（lint と REVIEW） |
| 11 | ~~l10n-shots のジョブの時間（新しい写真の段の分。見込み 20〜25 分、上限は替えない見込み。§6.1）~~ → 第 6 版で【事実】: D1 の run 50714382836 で段 752 s・ジョブ 71.3 分／215（§6.1） | D0 の関門 17・D1 の通しの run |
| 12 | iPad の下調べの写真（終日・繰り返し・線）は撮っていない（iPhone で見た。てがきのコードは同じ） | D1 の写真 |
| 13 | 下調べのメモでは、iPad の月のページの「予定を追加」は終日オンで開いたとあるが、残した写真は終日オフ 9:00〜10:00（写す前に切り替えた見込み）。最初の形は範囲外なので作りは替わらない | — |
| 14 | ~~iPad のカードで開いた時に「終了」の行が押し出される件と、断られた「保存」の赤い字が見えない件（第 2 版の見直し）は、写真の px からの見積り~~ → **試しで閉じた**（第 3 版）: DP-6（契約の 4 つの形で ○）・DP-7（(c) ○）。アプリの本物では `DateRowsUITests` の 2・4 で見る | D1（`DateRowsUITests` の 2・4） |
| 15 | ~~`roundsToMinuteInterval` で `picker.date` が丸めて読めるか~~ → **閉じた**（第 3 版）: DP-2 で 27.2・27.3 とも切り下げ（9:07 → 9:05）。17〜26 の動きは試していないが、値は `.valueChanged` の時だけ書くので形の値は替わらない。第 4 版で輪は 1 分ずつになり、`roundsToMinuteInterval` は置かない（当たらなくなった） | — |
| 16 | ~~XCUITest で、見える所の外の日付のボタン（iPad のカードの「開始」と繰り返しの「日付」）を押せるか~~ → 第 6 版で【事実】: D1 の run 50714382836 で iPhone・iPad とも 5 が通った（iPad は余白を 1 回引いた。§5.5 の 5） | D1（`DateRowsUITests` の 5） |
| 17 | 2 つの送り（§3.2）で、27.3 の iPad 13 の切り替えの揺れ（DP-6、押した行が 20.5 pt 隠れた）が消えるか。iPad の横のアプリの本物の form sheet（DP-6 は試しのアプリの `UIRequiresFullScreen` true の双子で測った。本物は false）（第 3 版） | D1 の後の手元の通しの 6（27.3）・本人の端末（行 1・3） |
| 18 | 指で押した時に 1 行の 2 つのボタンの押した方だけが動くか（DP-5 は読み上げで ○。合成の触れは `.borderless` の SwiftUI のジェスチャーに届かず、手元で測れない）（第 3 版） | D1（`DateRowsUITests` の 1、iPhone と iPad）。落ちたら行の作りを替える（R3） |
| 19 | 1 分の輪（`minuteInterval = 1`）の包みの形を、手元の試しで測っていない（DP-2・DP-3 は 5 分の形。輪の高さ・`.valueChanged` の来方・`setDate` の決まりは分の刻みに関わらない見込み【推定】）（第 4 版） | D1 の写真 `start-time`、D1 の後の手元の通しの 1（§8.1）、確かめ表の行 1・6 |
| 20 | 第 7 版の送りの落ち着かせ（L18）の iOS 27.3 での形と、狭い形（字の大きさ最大・iPhone の横・iPad の Slide Over・fr）での形。手元の 27.3 の iPad 13 は止まっていて使えず（2026-12-23）、CI は 27.2 だけ（R26）（第 7 版） | D1 の形の通しの run の zip での手元の通しの 3・6（§8.1 の第 7 版の箇条。答える台がある時）・本人の端末（行 1・3）。27.2 は CI の `DateRowsUITests` の 2・5 と date の写真 |
| 21 | iOS 17 で、落ち着かせの窓（2 秒）の中の人の送りを戻すことがあるか（iOS 17 には送りの相が無い。§3.2）。iOS 17〜26 のランタイムは手元にも CI にも無い（第 7 版） | 見ない（本人の言葉があればランタイムを入れて見る。上の 5 と同じ）。戻しても窓の 2 秒の間の送りだけで、予定の値は替わらない |
| 22 | 台の守り（N260）が実行機で働くか: やり直した iPad mini が答えるか、重い実行機で `simctl list` が 60 s の中に答えるか（答えなければ `given up` で赤）、`-collect-test-diagnostics never` の Xcode 27.2 での動き（man page の字だけを読んだ）（第 8 版） | 第 8 版の初めの通しの run（行が 0 なら、守りが何もしない事だけが分かる）。切りが出た run の読み |

### 12.2 出典

- 本人の依頼とお尋ねの答え: `docs/R1_6_1.md` の L1・L4。分を 1 分ずつにする本人の決め: L10（第 4 版）。
- 下調べ（scratchpad の `r161/`。repo には写さない）: シミュレータの押し比べのメモと写真 18 枚（iPhone 11・iPad 7）、設計のメモ、コードの読み、Web の読み（HIG の Pickers「その場で、欄の下に」、FB13699023、FB22517457、27.3 の「カレンダー」の替わり）、本人へのお尋ねの文。手元の控えの場所の日付のフォルダにも写す（S0）。
- コード: 5231309（＝ da70603 のコード）の `Views/EventEditorSheet.swift`・`Views/EventEditorForm.swift`・`Views/EventRepeatSection.swift`・`Persistence/WeekStartChoice.swift`・`Support/ScreenshotMode.swift`・`tools/l10n/lint.py`（L-14）・`Tests/TegakiCalendarUITests/EventDragUITests.swift:2517-2536`・`RepeatSheetUITests.swift`・`.github/workflows/*.yml`。
- 1.6 の数: `docs/R1_6.md` の「V の宣言（1.6）」・D0・D4。
- 第 7 版の手当てと決め: `docs/R1_6_1.md` の L18（送りの落ち着かせ。わけ・確かめ・見直し・FIX）と L19（リードの決め）、`docs/ci/BUILD_YML_NOTES.md` の N229（span-app の自分の手書きの撮り直し）。
- 第 8 版の台の守り: `docs/ci/BUILD_YML_NOTES.md` の N260、`tools/ci/device-guard.sh` の頭の字、`docs/R1_6_1.md` の L22（2 回目の V の run の attempt 1〜5 と、入れるわけ）。

---

## 13. 記録

| 版 | 日時 | だれ | 替えたこと |
| --- | --- | --- | --- |
| 第 1 版 | 2026-12-20 12 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r161` の作業の木、手元だけ。push しない） | 初めの形。本人の依頼・L42・お尋ねの答え（1 そろえる、2 既定）と下調べの 4 つのメモから §0〜§13。決めどころ 0n-1〜0n-29、変異 RD-1〜RD-9、手元の試し DP-1〜DP-5、確かめ表 10 行。下調べの設計のメモの「L-14 は当たらない」を直した（§3.5） |
| 第 2 版 | 2026-12-20 13 時台 JST | 見直しの直しの役（リードの Workflow の頼み。第 1 版を読むだけの見直し（must 4・should 13・nit 10）の正しい物を入れた。記録 L6） | must: iPad のカードで「終了」の行が押し出される → 開いた物のすぐ下の行まで送る（§3.2 の `scrollTarget`、R22・DP-6、UI の 2）。断られた「保存」 → `.onChange(of: dateError)` で閉じて赤い字へ送り、`save()` は替えない（§3.1 行 12・§3.2・§9 行 2、UI の 4）。変異の表を単体テストだけにし、1 つだけ・閉じ方・線・送り先・ラベルを純粋な関数に出し、RD-1〜RD-13（§5.7）。道具の写しを T0a（D3 の前）と T0b（1.6 の D5 の後）に分け、TestFlight と確認ページを 1.6 の審査と切り離した（§0.6・§8.1・§8.4）。should: お尋ね 2 の書き方（L4 でリードが確かめる）、D0 の関門 1〜17（1.6 の 14 の形）、繰り返しの「日付」の行が消えた・使えない時に閉じる、UI テストはタイトルとスイッチに触れない（0n-16）、輪の `roundsToMinuteInterval` と最後に置いた値で比べる `needsSet`、`configure` を実物で単体テスト、`pickerCalendar` を字で読む（RD-10）、暦と輪とボタンの言葉を `L.locale` に（0n-30）、DP-1 を 4 つの地域 × 1/2・27.2 と 27.3 に、初めから開いた形を `.onAppear` で送る、`base161` の表に `LEGAL_PAGE_SHA256`・`WEB_BASE`・`WEB_LATEST`、whatsnew161 に `NOTE_EDITS`・`NOTE_TERMS`、写真の段のジョブと時間（1.6 の V の実測）、R21〜R25 と DP-6〜DP-8。nit: templates の id は位置、Button に `.ignore` を付けない、`project.yml` の未確認を閉じた、`--screenshot-date` を 5 つの値に、輪の calendar・locale は替わった時だけ、手元の通し 1 は試しのアプリで、訳す人への注は替えず申し送り（0n-33）、線の読み上げは `EventFormError` から、夏時間のテスト、pseudo の写真 2 枚（28 枚）、J-4・Duo の数え方をそろえた。手元に iOS 27.3 のランタイムがある事を R15・§12.1 に書いた。決めどころ 0n-30〜0n-33 |
| 第 3 版 | 2026-12-20 15 時台 JST | D0 の push の役（リードの Workflow の頼み。枝 `r161-w-d0` の作業の木、手元だけ。DP が契約の版上げの要る形で落ちたので push しない） | D0 の手元の試し DP-1〜DP-8 の結果（記録 L7）と、D0 の commit 70b73ae の読むだけの見直し（記録 L9。must 4・should 5・nit 8）のうち、must 4・契約の字の should 3（3〜5）・DP の結果に関わる nit 4（1〜4）を入れた。must: ボタンの字を `DateFormatter` の `.medium`／`.short` に（DP-4 ×。§3.1 の 4・§3.4・§2.1 の `dayText`・`timeText`、§5.4 のテスト、RD-14、0n-34。DP-8 の × もこれで閉じる）。iPhone の横では暦の上の端から見せる（DP-6 ×。§0.1、§3.2 の狭い時の暦は anchor `.top`、§8.1 の手元の通しの 3、R27）。広い時の送りを 2 つに（下の行 → 押した行。27.3 の iPad 13 の切り替えで押した行が 20.5 pt 隠れた。§3.2、§2.1 の `EventDateScroll`・`.startRow`、RD-13、`DateRowsUITests` の 2、手元の通しの 6、R26、0n-31）。DP の結果を §3.12 に、版をこの行と頭に。should: DP-5 の指は `DateRowsUITests` の 1 で見る（§3.12・§5.5・R3・§12.1 の 18）。DP-3 の数（form sheet 580×660、暦の行 405.5 pt・361 pt）を §3.2・R22 に、`minHeight`・`.frame(height:)` は要らない（§3.12・R2・R23）。DP-8 は DP-4 の直しで閉じる（R25）。nit: DP-2 は切り下げ（§2.1・§3.4、§12.1 の 15 を閉じた）。DP-4 の行のアプリに無い言葉は sv。DP-1 ○ で `pickerLocale` の手当ては要らない（§2・§3.5・R6・§12.1 の 5）。iPad の横は試しのアプリの双子で測った（§12.1 の 17・手元の通しの 6）。§9 の表は替えない（行 9 は輪で、横でも入る） |
| 第 4 版 | 2026-12-20 15 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r161-w-d0` の作業の木、手元だけ。push しない） | 本人の決め（2026-12-20 13:40 JST、字のまま）「予定は、一分単位で作成出来るようにしてください。電車、バスの予定作成に便利です。」（記録 L10）を入れた。時刻の輪は今の 1.6 と同じ 1 分ずつ（分の列は 00〜59 を 1 つずつ）、純正の 5 分ずつは写さない（純正と違うのはここ 1 か所。0n-35、0n-10 に足した）。§0: §0.1 の輪の行（1 分ずつ、電車やバスの時刻、純正と違うのは本人の選び）と 9:07 の行、§0.2 に分の選び方、§0.3 に本人の決め、§0.6 の版。§1.2 の読みと本人の決めの行、§1.3 の 2、§1.4 に 5 分ずつ。§2.1 の `EventTimeWheel`（`minuteInterval = 1`、`roundsToMinuteInterval` に触れない、`needsSet` の注を 60 秒と回している途中に直した）。§3.1 の 9 と 24。§3.4（1 分の決め、包みを残すわけ、`configure` から `.minuteInterval = 5`・`.roundsToMinuteInterval = true` を外して `.minuteInterval = Self.minuteInterval`（1）に、`needsSet`・`lastSet` と「値は `.valueChanged` だけ」は残すわけ（回している途中・秒）、DP-2 の結果の使い方、DP-3 の輪の高さは 5 分の形で測った）。§3.12 の DP-2 の行と結果に第 4 版の注（行の字は試した時のまま）。§4 の行き来（5 分の目に寄る替わりは無くなった）。§5.4（`minuteInterval == 1` を定数と実物の `UIDatePicker` で、`roundsToMinuteInterval == true` の見方は外す、`needsSet` は秒の見方として残す）。§5.7 の RD-4 を「分の刻みを 5 に」へ、0n-29。§7.3・§7.4 の 5 分ずつを 1 分ずつに。§8.1 の手元の通しの 1（1 分の輪: 開いて閉じても 9:07、1 目回して 9:08、7:23 を作る、00〜59 が並ぶ）。§9 の行 1（輪を 10:07 に、分は 1 分ずつ、合格は 10:07〜11:07）と行 6（7:23〜8:23）。§10 の R4 を書き直し、R28（純正と違う所が 1 つ、1 分の包みは DP で測っていない）。§11 の 0n-5・0n-10・0n-29・0n-35。§12.1 の 15 に注、19 を足した。§12.2 に L10。表の行の数（10）と見出しは替えない |
| 第 5 版 | 2026-12-20 16 時台 JST | D0 の push の役（リードの Workflow の頼み。枝 `r161-w-d0` の作業の木） | 第 4 版を読むだけの見直し（記録 L11。must 0・should 3・nit 7）の should 3 つを入れた。should 1: 「純正と違うのはここ 1 か所」を「本人の決めで純正と違えるのはここ 1 か所」に限った（§0.1・§0.3・§3.1 の 9・§3.4・R28・0n-35、頭の第 4 版の要約。ほかの違いは §0.2・0n-10。この表の第 4 版の行は記録として替えない）。should 2: D0 の関門 18（手元の 27.3 で純正の「カレンダー」の輪の刻み・下に開く形・線を見比べる。R15・§12.1 の 1・§8.1 の D0 の行）。should 3: シミュレータのアプリの zip（保ち 3 日）を D1 と V の通しの run の後すぐ手元に控え、sha256 を `::notice::` の値と比べる（§8.1 の D1・V・D3 の行と「zip の控え」）。nit 7 つは入れていない（記録 L11）。§0.6 の版の字（第 1 版〜第 5 版）も直した。コード・テスト・道具・CI の形と数は第 4 版のまま |
| 第 6 版 | 2026-12-22 09 時台 JST | 契約と V の宣言の役（リードの Workflow の頼み。枝 `r161-w-v` の作業の木、手元だけ。push しない） | D1 の通しの run 50714382836 の読み（記録 L15。D1 ○）と、リードの決め（2026-12-22 08:45 JST。記録 L16）を入れた。(1) もう 1 回の送り（L14）: §2.1 の `EventDateScroll.settles`・`settleDelay`、§3.2 の「もう 1 回の送り」、§5.4 の `EventDateRowsTests` 13 → 14 本と `EventDateWiringTests` の `scrollToOpen` の字、R21・R26・0n-31。(2) span-shots の台のガード（L13、N228）を §6.1 に、V での行の読み方とともに。(3) 変異 RD-15 と、RD-1 の形 (b)、組 a〜d、26 行の落ちるはずの表を §5.7 に、0n-29。(4) `DateRowsUITests` の 5 の余白の引きを §5.5 と 0n-16 に（D1 のテストの作りで、V で足した触り方でない）。(5) 数: 単体 1,598（飛ばし 2・143 クラス）、速い道 1,200（113 クラス）、UI の iPhone 125（飛ばし 42）、iPad の日付の行 5、L-1 169・idiom 99、build.yml 326,428 B ほかを §5.4・§5.6 に（【見込み】を外した）。(6) 宣言の所の数を §6.3（J-4 の create・edit の箱と info の帯）・§6.4（Duo の箱）・§6.5（繰り返しの 12 枚の箱と帯、新しい 28 枚の比べ）に。(7) §3.9 に `end-before` の題（`demo.event.weeklyMeeting`。L12 の nit 1）。(8) §6.3 に B3 の参照の 2 行の作り直し（V の前の `tools` だけの commit。記録の V の宣言の「形」の (i)。`tools/shots/ink_ref_xcui.tsv` の :83・:95）。§12.1 の 11・16 を【事実】に。§8.1 の D1c・V の行に一言。本人の見る所（§0・§9）、アプリのふるまい（§3.1 の表）、凍結、K-1〜K-11 は替えていない。コードとテストは D1 のコード 0405944 のまま（この版はそのコードを字にした）。push の前の読むだけの見直し（2026-12-22 10 時台 JST。記録 L16 の「見直し」）で、(8) の commit の id を役の名に替え、§5.4 の速い道の箇条が D0 の時の字である事と、§5.6 の XCUI の手書きの行の short の読み方を書き添えた（数と決まりの値は替えていない） |
| 第 7 版 | 2026-12-23 04 時台 JST | 候補の役 INT（リードの Workflow の頼み。枝 `r161-w-v4` ← `origin/r161` eff7c01、手元だけ。push しない） | V の run 51001338929 の止め（de の iPad 13 の「Ende」と span-app の手書きの R-1。記録 L18）の手当てと、リードの決め（2026-12-23 03:57 JST。記録 L19）を入れた。出典: 記録 L18（送りの落ち着かせ。`r161-w-sf2` の 853a522・376b86a）、N229（span-app の撮り直し。`r161-w-retake` の 7beda24・f1c4b15・58d334e）、その 2 つの読むだけの見直し（853a522 は must 0・should 2・nit 4、7beda24 は must 0・should 5・nit 2）と FIX（2026-12-23 03 時台 JST）、ガラスの調べ。(1) 送りの落ち着かせ: §2.1 の `EventDateScroll.layoutDelay`・`EventDateSettle`・`EventDateEditor`・`eventDateEditorHeightChanged`・`EventDateFormWatch`、§3.2 の「送りの落ち着かせ」（iOS 17 と 18 の終わり方、配置の後の送りでも紙が動かない事がある、行の id の後に modifier を付けない）、§5.4 の `EventDateRowsTests` 14 → 16 本と `EventDateWiringTests` の字（第 6 版の `openField == open` は `sendsAgain` に入った）、R21・R26・0n-31。(2) 変異 RD-16〜RD-23（行は第 7 版の木の物。RD-15 は :141）を今ある組 `-d` に入れた（新しい組・枝は作らない）。`-d` の落ちるはずは 5 行。組 a・b は第 6 版の結果のまま（変異の字と前後 3 行が第 7 版の木にバイトまで同じに当たる事を確かめた）。組 `-c` は RD-7 の hunk の前後の間に落ち着かせの 13 行が入ったので作り直して回し直す。表は 29 行（3 行を足し、`testTheClosersAndTheScrollAreWired` の変異の列を替えた）。0n-29（§5.7）。(3) 数: 単体 1,600（飛ばし 2・143 クラス。4 クラスは 16・16・13・10 の 55 本）、速い道 1,202（113 クラス）、build.yml 326,547 B（sha256 `96d0e61b…`）（§5.4・§5.6・§6.2）。(4) span-app の自分の手書きの撮り直し（N229）と、止め A・数える写真 take 1・1 台に 1 回・V での読み（§6.1）。(5) iPhone の date の 14 枚と繰り返しの 6 枚のガラスの帯 G1 y 230–276・G2 y 324–370、iPad は帯なし（§6.5）。(6) §8.1 の D1・D1c の行（新しいコードの D1 の形の通しの run、D1c は組 c・d と 29 行と Duo）、§12.2。本人の見る所（§0・§9）、アプリの決め（§3.1 の表）、凍結、ほかの決まりは替えていない。D2 の文の手元の案（枝 `r161-w-d2v` の 1f7be0b。自分を第 7 版と書いていた）は入れていない（V のタグの後に第 8 版として作り直す。L19）。アプリの手書きの替え（cand）は 1.6.1 に入れない（後の版。L19）。push の前に、読むだけの見直し（must 0・should 7・nit 12）の直しを同じ版のまま入れた（2026-12-23 05 時台 JST、FIX の役。記録の L19 の「見直しの直し」）: 29 行と組 `-c`・`-d` の表の sha256 と、組 a〜c の手元の harness の【事実】（§5.7）、候補の木の単体の【事実】（§5.4）、第 7 版の行番号と新しい V の宣言の指し先（頭の「材料と行番号」・§5.6・§8.1 の V の行）、D1c の Duo の時（§5.7・§8.1）、手元の通しの 3・6（§8.1・§12.1 の 20）、iOS 17 の人の送り（§3.2・§12.1 の 21）、「消す」の変異の注の 1 行と `-d` の中の落ちの読み（§5.7）、`pseudo/iphone-portrait-sheet-settings.png` に帯を当てない事（§6.5）、§5.6 の表の頭、zip の控えに D1 の形の通しの run（§8.1） |
| 第 8 版 | 2026-12-23 22 時台 JST（見直しの直しも同じ時台） | 予備の道の役（リードの Workflow の頼み。枝 `r161-w-spare` ← `r161` 0207371、手元だけ。push しない） | 2 回目の V の run 51254629905 が ○ にならない時のための、CI の道具だけの版（わけと attempt の表は記録 `docs/R1_6_1.md` の L22 と「2 回目の V（run 51254629905）の結果」）。V が ○ なら使わない。(1) §6.1 に「台の守り」（N260。`tools/ci/device-guard.sh`。`r161-w-guard2` の c27eb28 と、見直しの直し d2e6641 を `--no-ff` で入れた）: 3 つの段と上限、やり直さない時、脇に置く物、替えていない物、V での読み 1〜6（見直しの役の字に、テストも写真も始まる前の切りは記録だけ、というリードの決めを入れた。0n-36）。(2) 数: build.yml 327,476 B（sha256 `26f74441…`。+929 B、残り 2,524 B）と「device guard」の行 0（§5.6・§6.2）。(3) §8.1: D1 の行に、替えが `tools`・`.github`・docs だけの時の甲（宣言からすぐ V）と乙（先に D1 の形の通しの run）、D1c は第 7 版の結果のまま、V の行に 3 回目の宣言、揺れの読み方に守りの切り。(4) §8.5 に、V が ○ にならず V' にもできない時の行。(5) R29・0n-36・§12.1 の 22・§12.2、頭の版の行と「材料と行番号」。本人の見る所（§0・§9）、アプリの決め（§3.1 の表）、写真・テスト・凍結・変異の数と表、`Sources`・`TegakiKit`・`Tests`・`project.yml`・`Support`・`duo.yml`・`ja-baseline.yml` は替えていない。D2 の文の手元の案（枝 `r161-w-d2c` の 51a2b14。自分を第 8 版と書いている）は入れていない（V のタグの後に**第 9 版**として入れる。記録の L22） |
| 第 9 版 | 2026-12-24 16 時台 JST（字は 2026-12-23 07〜09 時台 JST） | D2 の字の作り直しの役と、見直しの直しの役（リードの Workflow の頼み。枝 `r161-w-d2c` ← 第 7 版の候補 4b46e2a、手元だけ。push しない） | D2 で書いた字を契約に入れた。docs だけの版で、V のタグの後に、D2 の docs の commit（新機能の文 16 か国・審査メモ・SUPPORT 日英・`docs/i18n/REVIEW.md` の §29）とともに `r161` へ入れる（§6.6 の守り 2。V の契約は第 8 版で、アプリのコードは第 7 版と同じ 4b46e2a）。替えた所は次の 8 つだけ: (1) §7.2 に「D2 で書いた字」、ja と en-US の 3 点、「コードとの見比べ」。(2) §7.3 に「D2 で書いた字」、「What is new in 1.6.1」の塊、日本語の要約（28 行目）。(1) と (2) の字は `docs/store` と 1 バイトも同じで、道具 `whatsnew161` の `contract_texts` が読む（無いと道具が止まる）。字は 2026-12-22 に手元の枝 `r161-w-d2`・`r161-w-d2v` で書いた物のままで、第 7 版のコードと見比べて替えた字は無い。(3) §8.1 の手元の通しの 3 の括弧「2 段か縦積み」を「1 行・2 段・縦積みのどれか。字の大きさ最大では 2 段か縦積み」に直した（リードの判断。記録 L17 の (d)。§3.11・DP-8・0n-32 のふるまいの字に合わせた。通しの結果とアプリのふるまいは替わらない）。(4) 頭の版の行（この版の要約を足し、第 7 版・第 6 版の要約の書き出しを「…は、」にして括弧をそろえた）。(5) この行。手元の枝 `r161-w-d2v` の 1f7be0b は自分を第 7 版と書いていたが、その番号は V の候補の版が使ったので、この版で作り直した（記録 L19）。この版も初めは自分を第 8 版と書いていたが、その番号は台の守りの版が使ったので、`r161` へ入れる時に第 9 版にした（記録 L22）。(6) **見直しの直し（本人に見ていただく字）**。確認ページの下書きを本人の目で上から読んだ見直しと、決まりの見直しの must・should（2026-12-23 08 時台 JST）を入れた。§0.1・§0.3 は、確認ページに無い節の番号（§0.1・§0.2・§8.5）と、もう一度尋ねるように読める 1 行（答えを替える時の事は §8.5 にある）を外した。§0.4 の 4 は「本流」を外した。§0.5 と §9 の準備は、1.6 の時の「てがきテスト」を消した（2026-12-20）ので、作り方を C16 §9 の準備の字で書いた（第 7 版は「確認ページに押し方を書きます」とだけ書き、押し方がどこにも無かった）。使うのは iPad Pro 13 と iPhone の 2 台で、ほかの iPad では何もしない。§9 の表は、行の数（10）・端末・見る物を替えずに、押す順の番号と、同じ番号の見え方に書き直した。コードで確かめて直した事: iPhone の縦では「＋」だけが出る（`PageHeaderView.addEventTextWidth` 760）、月・年のページから開くと「終日」は初めからオン（`CalendarRootScreen.addEvent`。行 8）、「終わり」の日付は初めに開始の 1 か月後なので暦が 1 つ先の月で開く（`EventEditorForm.defaultEndDay`。行 4・10）。行 6・7 は「行 1・2 と同じ」でなく全部書いた。行 1・6 は「終了」の行が指で動かさなくても見える事を合格にした（L18 の直しを見る）。「終わったら」に、登録先の戻し方・消し方（C16 §9 の後片付けの字）・結果の送り方を書いた。§9 が替わったのでこの版の §9 は V の木（第 8 版。§9 は第 7 版と同じ）と違う（§6.6 の守り 2 は、版が上なら認める）。替えた字は、D3 の §9 の字の通し（§8.1）で画面と見比べる。(7) 古い字の直し: §3.11・R12（狭い幅は 2 段だけでなく入る形。(3) と同じわけ）、§7.2 の Apple の名前の行（D2 で決めた）、§7.3 の審査メモのバイト。アプリの決め（§3.1 の表）、数、凍結、V の宣言、コード・テスト・CI の決まりは替えていない。(8) **字の通しで直した §9 の字**（2026-12-24 16〜18 時台 JST）。3 回目の V の run 51471620714 のアプリで、§9 を字のとおりに、2 つの役がシミュレータで試した（iPhone は iOS 27.3、iPad Pro 13 は iPadOS 27.2。V の判定ではない）。アプリの × は 0 で、直したのは字だけ: 準備と「終わったら」の、iPhone の「カレンダー」のアプリのボタンの場所（下の並びが iOS 27.2 と 27.3 で違うので、どちらでも正しい「画面の下の、暦の絵のボタン」）、行 5 の ④（iPad では、数字の入れ方が出ている時の 1 回目の「キャンセル」は、それが閉じるだけ）、「終わったら」の消し方（もう一度聞かれる）。同じ通しで迷いやすいと分かった所にも、短い字を足した（18 時台 JST。リードの決め、記録 N の L392）: 準備に、使う「›」は暦の右上の方である事と、月のページで予定が隠れた時の「+2件」と、指で押した所に残る小さな点（1.6 の時からある動き。1.6 の記録の L31）、行 4・10 の ③ に、「繰り返し」が見えない時の出し方。その後、確認ページを本人の目で初めから読み、順と長さを直した（19 時台 JST）: 「行 1 に進みます」を準備の最後へ、行 5 の合格 ③ は「細い帯が出たら、輪を回して「?」」と 1 つに決まる形に、行 9 の ④ は回す向きを（前へ回すと取り消し線が出る）、行 4〜6・8〜10 の、無くても試せる字を外した。行の数と端末は替えていない。見る物は 1 つだけ減らした: 行 4 の合格 ⑤ の「開くのは 1 つだけ」（閉じる「日付」の暦は画面の下に隠れて見えない。同じ事は、行 3 の合格 ⑤ と `DateRowsUITests` の 5 が見る） |
