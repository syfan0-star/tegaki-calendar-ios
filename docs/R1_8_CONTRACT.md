# 1.8 の契約（立体: 浮いた板・くるりと開くカード・上品な色合い・終日の欄とカードに書く）

> **版**: **第 6 版**（2026-12-24 13 時台 JST。まとめ part C の直しの役。枝 `r18-plan`、手元だけ。push しない）: 1.8 の全部を 1.7 のコードの上に移した枝 `r18-w-on17`、UI テストの枝 `r18-w-u`、CI の枝 `r18-w-ci` の役が出した契約の字と、見直し 2 つ（`rev-on17`・`rev-uici`）とリードの決めの直しを入れた（§3.1・§3.2・§3.5〜§3.7・§3.10・§3.12・§3.13・§5.4〜§5.7・§6.1・§6.5・§6.6・§9・§18.7・§18.8）。1.8 のコードの頭は `r18-w-on17` 600d82cb。1.7 の V はまだ無い（**S0 の版はこの次**）。文書だけ（この版の commit は Swift・テスト・CI・`project.yml` を 1 字も替えない）。
>
> **第 5 版**（2026-12-24 04 時台 JST。まとめ part B の直しの役。枝 `r18-plan`、手元だけ。push しない）: 役 B（終日の欄に書く）と役 Y（日の読み上げ）を入れたまとめ `r18-w-int3` に、part B の直し（枝 `r18-w-c1`・`c2`・`c3` とその後の直し）と、見直し 3 つ（動きと触れの読み R1・字と守りの読み R2・元を見ない逆翻訳）の直しを入れ、役 B・Y・S・X と part B が出した契約の字と、リードの決めを、§0〜§3・§4・§5・§7・§9〜§12・§18 に入れた。1.7 の V はまだ無い（**S0 の版はこの次**）。文書だけ（この版の commit は Swift・テスト・CI・`project.yml` を 1 字も替えない）。part B でコードとテストを替えた commit は `r18-w-int3` にある（§18.6）。
>
> **第 4 版**（2026-12-23 02 時台 JST。枝 `r18-plan`、手元だけ。push しない）。1.7 の V を待たずに、リードの決め **L293**（第 3 版の直しと役 K の後）と **L295**（D1a の役 G・D1b の役 Z の凍結の付け替えの見直しの後）、役 G・Z の作りの見直し（試しの読み・行の読み・直しの役）の案の字、C9（S0 の関門の字）を入れた（§17）。**S0 の読み直し (a)・(c)・(d)・(g) はしていない**（1.7 の V のタグが要る。**S0 の版**（第 4 版の次の版）でする。第 3 版までの「第 4 版（S0）」はこの「S0 の版」の事）。第 4 版で足した行番号は、断りが無ければ手元のまとめの枝 `r18-w-int1` 6ae6451 の物。凍結の 2 つのファイルの付け替え（R8・G8）は手元で済んだ（L295。§5.1）。役 P・F・D・M（その後に B・Y・S、最後に U）の作りは、L293 の 9・L295 の 10 で手元の枝 `r18-w-<役>` に `r18-w-int1` から前倒しする（push しない・CI を使わない。§8.1 の「手元の前倒し」）。**CI の D0 は S0 の版の後**（替わらない）。文書だけです（Swift・テスト・CI・`project.yml` は 1 字も替えていません）。
>
> **第 4 版の直し**（2026-12-23 07 時台 JST。まとめの直しの役。枝 `r18-plan`、手元だけ。push しない）: まとめ `r18-w-int2` の統合の報告と見直し 2 つ（R1・R2）の must 3 つと should を、役の枝（`r18-w-p`・`r18-w-d`・`r18-w-m`・`r18-w-f`）の新しい commit とまとめの継ぎの commit で直した。§2 の末尾で未決だった継ぎ目の形を §2.1 の末尾に決め、§2・§3.5〜§3.7・§3.12・§3.15・§7.1・§8.1 を直し、§18 を足した。文書だけ（この節の commit は Swift・テスト・CI・`project.yml` を 1 字も替えない）。
>
> **第 4 版の直し 2**（2026-12-23 08 時台 JST。まとめの直しの役の続き。枝 `r18-plan`、手元だけ。push しない）: R1・R2 の should で残っていた物（止めて上への見た目、予定が替わった時・消えた時のカード、カードの操作 4 つと項目の操作、余白の ↶ ↷、先に作るのは「指でも書く」オンの時も、閲覧専用の余白のお知らせ、「この日の中身」、年の並びの速さ）を直し、§2・§2.1 の末尾・§3.1・§3.3〜§3.8・§3.10・§3.12・§5.3・§5.4・§7.1・§12.1・§18 の字を合わせた。文書だけ。
>
> **第 4 版の直し 3**（2026-12-23 21 時台 JST。まとめ `r18-w-int3` の直しの役。枝 `r18-plan`、手元だけ。push しない）: まとめ `r18-w-int3`（役 S・X と、触れの役 L・集める役 N を入れた形）の見直し 2 つ（速さの読み・字と見た目の読み）の must・should・安い nit を `r18-w-int3` の新しい commit で直し、リードの決め **L306** の 1〜5 と、役 S・X・L・N とまとめの役が出した契約の字を、§0.1・§2・§3.3〜§3.10・§3.12〜§3.16・§5.4・§6.5・§7.1・§9・§18 に入れた。役 B と Y の字は、2 つをまとめる時（次の直し）に入れる。文書だけ。
>
> **前の版**: **第 3 版**（2026-12-22 18 時台）と **第 3 版の直し**（同じ日の 20 時台。リードの決め L289 と第 3 版の見直し 2 つ。§15.1・§16）。第 3 版は手元の試し RP-1〜RP-11 の結果とリードの決め L288 の 1〜12 を入れ（§15）、§1.1 の読み直しのうち (b)・(e)・(f)・(h) を済ませた（(b) は 1.7 の契約の第 4 版 ff7e723 と 1.7 のコード 2523a11・c963681・e4cfd47・3ff52ea、直しで `r17-w-g2` cd4c72c）。第 2 版は同じ日の 09 時台、第 1 版は 08 時台。Kit の純粋な部分（役 K）は L288 の 14 で枝 `r18-w-k` で前倒しした。
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。お尋ね 2 つ（§0.3。設計のお尋ねの 2 と 3）は、12/22 10:13 に「お勧めで」とお答えいただきました。§9 の確かめ表は、TestFlight のビルドが届いた時に、番号を書いて改めてお渡しします（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.8 の作業はこの文書に従います。元は、本人の言葉（§1.2。字のまま）、設計 [DESIGN_1_7_1_8.md](DESIGN_1_7_1_8.md)（以下 **D78**。1.8 の事で D78 とこの文書が食い違ったら、この文書が先。D78 の頭の決まり）、[M7_PLAN.md](M7_PLAN.md) の §1.3（K-1〜K-11）と §4（版の表。第 12 版）と §2.1（書ける終日欄 1-A。D78 と食い違う所は D78 が先）。1.7 の契約（以下 **C17**）・1.6.1 の契約 [R1_6_1_CONTRACT.md](R1_6_1_CONTRACT.md)（以下 C161）・1.6 の契約 [R1_6_CONTRACT.md](R1_6_CONTRACT.md)（以下 C16）・1.5 の契約 [R1_5_CONTRACT.md](R1_5_CONTRACT.md)（以下 C15）の決まりのうち、この文書が書き替えない物（CI の順番・揺れの読み方・承認の commit の守り・道具の形・凍結の付け替えの手順）は、そのまま 1.8 にも当てはめます。C17 が D78 の名前や形を替えた時は C17 が先で、この文書を次の版で合わせます（第 2 版で C17 の第 2 版、第 3 版で C17 の第 4 版と 1.7 のコードと照らした）。リードの決め（`docs/R1_8.md` の L の節。第 3 版は L288・L289、第 4 版は L293・L295）は、この文書の前の版より先です（決め ＞ 契約 ＞ 設計。C17 と同じ）。
>
> **材料と行番号**: 行番号は枝 `r161` の 0405944 の物（`r17-plan` の頭 a386e7c とコードは 1 バイトも同じ。`git diff --stat 0405944 a386e7c -- Sources TegakiKit Tests tools .github project.yml` が空【事実】。第 3 版の土台 ff7e723 も docs だけの差）。1.7 で行が動くので、S0（S0 の版、§1.1 の (a)）で 1.7 の V のタグの木で読み直します。第 3 版で 1.7 のコードから足した行番号は、断りの commit（2523a11・c963681 ほか）の物です。第 4 版で足した行番号は、断りが無ければ `r18-w-int1` 6ae6451 の物です。凍結の 2 つのファイル（`Ink/InkCanvasView.swift`・`TegakiKit/Sources/InkModel/SpanGuard.swift`）では、0405944 の行番号は付け替えの前の土台 `r18-w-base` e422c35 とそのまま同じです【事実: `git diff --stat 0405944 r18-w-base` がこの 2 つで空。L295】。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。材料は D78 と、その下調べの 3 つのメモ（scratchpad の `r17design/`: 立体のコードの読み、手の操作の棚卸し、写真・札・PDF のコードの読み。repo には入れない）、立体の見本の第 2 版と調べの控え（repo の外）、この契約のために読んだコード（§12.2）、手元の試しの記録（scratchpad の `r18rp/` の `a/`・`b/`、控えは手元の控えの場所の 2026-12-22。repo には入れない。§3.17 の結果の列のファイル名はこのフォルダからの相対）。印: 【事実】はコードか記録で確かめた事、【推定】は事実から考えた事、【未確認】は確かめていない事（§12.1 にどこで確かめるかを書く）、【見込み】は前もっての数（D0・D1 で数えて V の宣言に書き直す）。決めどころの番号は **0r-n**（§11。設計の 0p-、1.6 の 0m-、1.6.1 の 0n-、同じ日に書かれた 1.7 の契約の 0q- とは別）。変異は **RF-n**（§5.7。1.3 の契約の RM- と 1.7 の契約の RI- とは別）、手元の試しは **RP-n**（§3.17。1.7 の契約の MP- とは別）、凍結のキャンバスの付け替えの行は **R8-n**、凍結の `SpanGuard` の付け替えの行は **G8-n**（§5.1）、役 Z が自分で決めて回した変異は **MZ-n**（§5.7。第 4 版で入れた）。`0r-`・`RF-`・`RP-`・`R8-`・`G8-` は、この契約を書いた時の docs・tools・Sources・Tests・TegakiKit・.github に 0 件【事実: grep】。第 4 版で足した `0r-73`〜`0r-84`・`RF-59`〜`RF-61`・`MZ-` は、`r18-w-int1` 6ae6451 の Sources・Tests・TegakiKit・tools・.github・docs に 0 件【事実: grep】。言葉: 「板」＝浮いたマス・予定、「くるり」＝裏返って開く動き、「カード」＝開いた後の大きな面、「余白」＝カードの下の書ける欄、「終日の欄」＝週・日の終日の帯の書ける所。機能の写真は「貼った写真」、CI の画面の写真は「画面の写真」と書き分けます。

---

## 0. まとめ（本人向け）

### 0.1 1.8 ですること

- **板**: 年・月では、予定・手書き・写真などがある日のマスが、紙から少し浮いた板になります（その日の手書きは、年・月・週・日・終日の欄・カードの余白のどこに書いた物も数えます）。中身が多いほど少し厚くなります。何も無い日は今のまま平らです。週・日では、予定の一つ一つが板になります（終日の予定のバーは薄い板）。1.8 を初めて開いた時だけ、ほかのページの手書きを数え終えるまで少しの間（手書きの量によります）、年・月の板の厚みが後から 1 度替わります。
- **くるり**: 板を押すと、くるりと裏返って大きなカードが開きます。
  - **日のカード**（年・月の日の板と「+n件」。週・日の見出しの日付を上へ擦った時も）: その日の予定（メモの全文、場所の小さな地図）、その日に書いた手書き（年・月・週・日のどのページに書いた物も集まります。年・月から開いた時は、開いたページのマスの手書きを先頭に「このページ」として大きく出します）、1.7 で貼った写真・PDF・文字の札が並びます。見出しの「この日のページへ」で、その日のページへ移れます。
  - **予定のカード**（週・日の予定、終日のバー）: 長いメモも読みやすい形で出ます（見出しが多ければ目次、時刻を押すとその時刻へ、今日の予定なら「いまここ」）。
  - 予定を直すのは、カードの「予定を編集」から（今の編集の画面です）。
- 「指でも書く」がオフの時（iPad のふだんの使い方）は、板に指を置いて少し（約 0.25 秒）止めてから上へ擦っても裏返ります。指について来るので、途中で戻せます。「指でも書く」がオンの時は、押すと開きます（上へ向かう線を消さないため、擦って開くことはしません）。止めたまま上へ動かさずに離した時は、開きません（板が元に座ります）。Pencil で書いている間と、Pencil を離して少しの間は、指で擦っても裏返りません（書く手の邪魔をしないため）。
- カードを左右に払うと、次・前の予定へ（年・月では、中身のある次・前の日へ）。上に「2 / 7」のように出ます。
- 閉じる: ×、見出しを下へ払う、まわりの暗い所を押す、キーボードの Esc。閉じると、板は元の場所へ戻ります。
- **色合い**: 紙は温かい白、字は温かい灰色、日曜・祝日と土曜の色は落ち着いた赤と青、予定は薄い色の面に同じ色の濃い字になります。暗い時も紙は明るいままです（紙のまわりの机と、カードの後ろの幕と、月の曜日の行だけ暗くなります。「立体のマス」がオフの時は、今どおり机も明るいままです）。
- **終日の欄に書ける**: 週・日の上の終日の帯に、Pencil で書けます（予定のバーの上にも書けます。書いた字はバーの上に見えます）。予定が 0 件の日も、書ける行が出ます。週の欄と日の欄は別々です（今の紙と同じ）。2026 年 10 月 12〜15 日にその帯へ書いて、今は 0:00 の上にある手書きだけ、欄へ戻せます（App Store の版から使い始めた人には出ません）。
- **カードの余白に書ける**: 日のカード・予定のカードの下に、書ける余白があります。書くと、その板が少し厚くなります。「指でも書く」がオンの時、余白で 1 本の指で書き始めた後に、もう 1 本の指が触れると書きかけの線は消え、2 本で動かすとカードが巻かれます。
- 設定 › 表示 に「**立体のマス**」が入ります。オフにすると、今の平らな紙と今の色に戻ります（押すとカードが開くのはオフでも同じです）。
- 動きを減らす・透明度を下げる・コントラストを上げる・太い字・大きな字・VoiceOver に合わせます。VoiceOver では、日を選ぶと「12月19日 土曜日、予定 3、手書きあり、写真 2」のように読み、ダブルタップで日のカードが開きます。
- 初めての時に一度だけ、板が少し傾いて「押すと開きます。指を少し止めて上に引くと、くるりと裏返ります」と教えます（「指でも書く」がオンの時は「押すと開きます」だけ）。
- App Store の写真を、立体の見た目で撮り直します。

### 0.2 変わらないもの

- 手書きの線のデータの形、1.7 の写真・PDF・札の形と置き場、同期のしかた。1.8 では、iCloud の管理画面での作業（1.7 でお願いする反映）は要りません。
- 長押しで予定や写真を持ち上げて動かす操作（1.5・1.7）、長押しのメニューの「開く」（今の編集の画面）、VoiceOver の予定の操作。
- 日付の数字を押すとその日のページへ、週・月・年で 2 回叩くとその日のページへ。
- 中身の無い日のマスは今のままです（押してもカードは開きません）。
- 写真・PDF・札を押した時（1.7 の「大きく見る」「文を直す」）。
- Pencil は書くだけです（予定を開いたり、裏返したりしません）。
- ページの PDF の書き出しは平らなままです（終日の欄の手書きは出ます）。
- **1.7 までの端末**では、立体・カード・新しい色は出ず、終日の欄とカードの手書きは見えませんが、消えません。新機能の文に「両方の端末を 1.8 にしてください」と書きます。
- 予定のカードの余白の手書きは、その予定に結びつきます。iPad で書いた物は iPhone の同じ予定のカードにも出ます。繰り返しでない予定は、別の日へ動かしても付いて来ます。繰り返しの予定は回ごと（日ごと）に別の余白で、「この回だけ」直した時や、繰り返し全体の時刻を同じ日の中で動かした時も付いて来ます（同じ繰り返しの回が同じ日に 2 つある時は、1 つの余白にまとまります）。予定がカレンダーの側で作り直されたり、繰り返しの有無を替えたりして結びつきが切れた時は、消えずに、その日の日のカードの「結び先の無い手書き」に出ます。
- データの収集はしません（App Store の「データの収集なし」のまま）。カードを開いて地図を出す時だけ、予定の場所の字や座標が Apple のマップのサービスへ送られます（開発者には届きません。プライバシーポリシーに 1 行足します）。

### 0.3 お尋ね（2 つ。設計のお尋ねの 2 と 3。**お答えいただきました**）

1. **週・日の見出しの日付を押した時**
   - **ア（おすすめ・お答え）**: 今どおり、その日のページへ移る。その日のカードは、見出しの日付を上へ擦ると開く。
   - イ: その日のカードが開く。その日のページへは 2 回叩く。
2. **月のページで予定（棒・チップ）を押した時**
   - **ア（おすすめ・お答え）**: その日のカードが開き、押した予定の所が一度光る（そこから予定のカードへ入れる）。
   - イ: その予定のカードがすぐ開く。

- 2026-12-22 10:13 に「お勧めで」とお答えいただいたので、2 つともアです（この契約は初めからアで書いていたので、ふるまいは替わりません）。後で替えたくなった時は、作りと確かめ表の一部のやり直し（数日）になります（§8.5）。
- 設計のお尋ねの 1（PDF の貼り方）は 1.7 の物です。
- 12/20 にいただいた 3 つの答え（押すと裏返って開く・暗い時も紙は明るい・年のカードにほかのページの手書きも集める）は、そのまま入っています。

### 0.4 いただく言葉（字のまま）

1. 「**この内容で入れてよい**」— TestFlight の 1.8 と確認ページを見ていただいた後。
2. 「**1.8 を審査に提出して良い**」
3. 「**1.8 を公開して良い**」
4. 「**まとめて良い**」— 公開の後、1.8 の作業を本流にまとめる時。

いつものように、4 つを一度にいただいても構いません。**審査に出すのは 1.7 が公開された後**です（1 つのアプリで審査に出せる版は 1 つずつのため）。ほかに伺うのは、年齢区分に新しい問いが出た時と、文の承認（新機能の文・サポートページ・プライバシーポリシーの 1 行。確認ページで一度に）だけです。

### 0.5 確かめ表

- **22 行**です（§9）。行 1〜10 と 20・21 は iPad、行 11〜19 と 22 は iPhone です（第 3 版で 3 行足しました。手元の試しで、シミュレータでは決められなかった所です）。
- 行 11 だけは、**iPhone をまだ 1.7 のまま**にして始めます（古い版で手書きが消えない事を見るため。行の途中で 1.8 を入れていただきます）。
- 行 9 と 21 では、紙を横に送った時と、縮めて・広げて送った時の滑らかさ（指に遅れずについて来るか、途中で止まったりガクッと飛んだりしないか）を iPad で見ていただきます。行 22 は iPhone でくるりの滑らかさと、1 日使った後の電池の減り方です（1 日の終わりに書いていただければ足ります）。
- 押し方の「数」（止めてから上へ擦る時の待ち 0.25 秒と長さ、カードを閉じる・送る払いの長さ）を決める行があります。「ちょうどよい」「重い」「軽い」を書き添えていただければ、それで直します。指を置いて止めるつもりの間に、少し動いただけで紙が動き出してしまう時も書き添えてください。
- 自動の確かめで分かる事（言葉ごとの見え方、大きな字の時など）は表に入れず、こちらで見ます。

### 0.6 日程の目安（外の締め切りはありません。進められる所は前倒しします）

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/22 | この約束の第 1 版（前倒しの下書き）、見直しの直しの第 2 版、手元の試し（止めてから上への時間、年の描き直しの速さ、くるりの見え方。自動の確かめは使っていません）の結果を入れた第 3 版 | このまとめを読む（お尋ね 2 つは 10:13 にお答え済み） |
| 12/23 | 約束の第 4 版（手元で先に作った部分の見直しを入れた）。作りの一部を手元で前倒し（自動の確かめは使いません） | なし |
| 1.7 の確かめ（V）の後 | 約束の S0 の版（1.7 の確かめた形で読み直す）、自動の確かめを使った作り | なし |
| 2 月 | 作り・テスト・写真・新機能の文 | なし |
| 3 月ごろ | TestFlight 1.8 と確認ページ | 確かめ表（§9）、「この内容で入れてよい」 |
| 1.7 が公開され、確かめ表が全部 ○ になった後 | 審査に提出（手動公開） | 「1.8 を審査に提出して良い」 |
| 審査が通った後 | 公開 → 本流にまとめる | 「1.8 を公開して良い」「まとめて良い」 |

- 1.8 でいちばん重いのは「終日の欄に書く」です。遅れた時は、立体とカードを先に 1.8 で出し、終日の欄だけを次の小さな版（1.8.1）にします（その時はお知らせします）。
- 自動の確かめは 1 回に 3 時間前後かかり、1 日に回せるのは数回です。直しが要れば日がずれます。
- 週の使用量が 95% に届いたら止め、使える日に続けます。

---

## 1. 土台・決定・範囲

### 1.1 土台

- 1.6 は 2026-12-21 に公開（main 14e51da）【事実: D78 §1.1】。1.6.1 は枝 `r161` で作り途中（D1 ○、0405944。`project.yml:23` は `"1.6.1"`【事実】）。1.7 は契約の前（設計は D78、枝 `r17` は 1.6.1 の V のタグから切る。0p-1）。
- 第 3 版の時点（2026-12-22 18 時台）【事実: `git log`】: 1.7 の契約は第 4 版（`r17-plan` ff7e723）。1.7 のコードは作り途中で、まとめの枝 `r17-w-int` 2523a11（K 6c76f00 ＋ M a5657fa ＋ P 44cb09e）、G は `r17-w-g` c963681（2523a11 の上）と `r17-w-gv` e4cfd47（同じく 2523a11 の上）、写真モードの S は `r17-w-s` 96f96e3、文の X は `r17-w-x` 3ff52ea、D0 は `r17-w-d0` 486d175。`r17-w-g2` は無かった。どれも読んだだけで替えていない。
- **枝 `r18`** は 1.7 の確かめた commit（タグ `r17-v-<commit>`）から切る（0p-1・0r-1）。`r17` が `r161` の上にあるのと同じ形。この文書は `r17-plan` → `r17` の最初の commit で `r17` に入るので、`r18` の木にもある。
- **1.7 との順番**（C161 §1.1 と同じ形。0r-1）:
  1. 1.7 の D5 で、リードが `r17` を main へ `--no-ff` でまとめる。
  2. その後で、`r18` に新しい main を **`--no-ff` の merge で**取り込む（rebase しない。履歴を書き替えない。force push しない）。docs のぶつかり（この契約・`docs/R1_8.md`・`docs/M7_PLAN.md`・`docs/SUPPORT*.md`・`docs/PRIVACY*.md`）はリードが解いて記録する。
  3. 取り込んだ後、`git diff <確かめた commit> HEAD -- Sources TegakiKit Tests tools .github project.yml` が空なら V と確かめ表はそのまま。空でなければ §8.5 の表のとおり。
  4. 1.8 を審査に出すのは、**1.7 が READY_FOR_SALE になり、main にまとまり、`r18` がその main を取り込んだ後**だけ。
- 1.7 が審査で戻されてコードが替わった時は、`r18` に新しい `r17` を merge で入れ、基準（J-4 の写し・`TESTS_1_7` の blob・1.7 の V の数）を 1.7 の新しい確かめた commit とその run に替えて、D0 の関門からやり直す（§8.5）。
- **読み直しの決まり（0r-2・0r-70）**: 第 1 版は C17 より前に書き、第 2 版（見直しの直し）で C17 の第 2 版と名前・形を照らした。第 3 版（リードの決め L288 の 12）で、1.7 の V を待たずにできる (b)・(e)・(f)・(h) を済ませた（下の「第 3 版の結果」）。**(a)・(c)・(d)・(g) は 1.7 の V のタグの木が要るので、1.8 の S0 でして S0 の版にする**（第 3 版までは「第 4 版」と書いていた。第 4 版は 1.7 の V の前にリードの決め L293・L295 を入れた版になったので、S0 の読み直しは次の版。L295 の 10）。(b)・(e)・(h) も S0 で 1.7 の V の木でもう一度する（第 3 版で照らしたのは作り途中の 1.7 のため）。どれかが合わなければ、合わせた版を作るまで D0 に進まない。**§8.1 の S0 の関門は第 4 版で「(a)〜(h) が全部済み、記録にある」にした**（L293 の 2。第 3 版の直しで入れなかった C9。第 3 版までは「(a)〜(f)」）。
  - (a) 行番号を 1.7 の V のタグの木で読み直す（§2・§3・§5.1 の R8-n・G8-n の行、§5.2 の縛りの行、§6.1 の配線の行）。**S0 の版で**。R8・G8 の行は、第 4 版で手元の付け替えの実際の行（`r18-w-int1` 6ae6451）を §5.1 に書いた。S0 では、1.7 の V の木に付け替えを取り込んだ木で読み直す。
  - (b) §1.5 の「1.7 から受け取る物」23 行を C17 と 1.7 のコードで照らし、名前・形・置き場所を C17 の物に直す。D78 §1.3 の 10 の約束のどれかが 1.7 で替わっていたら止めて、リードが契約を直す（その約束に立つ所を全部読み直す）。**第 3 版で済み**（S0 で V の木でもう一度）。
  - (c) 1.7 の V の数（§5.6 の「1.7 の V」の列）と、1.7 の新しいテストのファイルの一覧（`TESTS_1_7`）を入れる。**S0 の版で**。
  - (d) build.yml の大きさと、`docs/ci/BUILD_YML_NOTES.md` の最後の番号を読む（§6.2）。**S0 の版で**。
  - (e) 1.7 と 1.8 の写真の手順の見本（`ScreenshotMode` の見本の予定・手書き・写真・札・PDF。**どのページの物も**。1.8 は日の点にほかのページの手書きと項目を数えるため）に、凍結の `SpanRerunUITests`（`TESTS_1_3`。凍結でない `YearTapUITests` を受け継ぐ）が押す 2026-03-16 の中身が無い事（§5.2 の 11）。**第 3 版で済み**（S0 で V の木でもう一度。1.8 の写真の手順の見本はまだ無いので、D1 の S の作りで同じ事を守る）。
  - (f) お尋ね 2・3 の答え（§0.3）。替わっていれば §3.1 と §9 を直す。**第 3 版で済み**。
  - (g) `TESTS_1_7` の全部のファイルを grep し、1.8 が替える所（予定のタップの行き先・点の答え、項目のメニューの要素の数、`ItemWiringTests` の数え）を留めるテストが無い事（C17 §1.6 の 10・§5.4）。あれば止めて、C17 か 1.7 のテストを直すか、この契約を直す。**S0 の版で**（`DayContentsTests` が今の 4 種より外のページを「数えない」と留めていない事もここで見る。§3.12・0r-68）。
  - (h) 新しいページ id の前置 `wa-`・`da-`・`dc-`・`ec-` が、凍結の一覧（`tools/span/*.sha256` の全部のファイル、`tools/compat10/DATA_1_1.sha256`、`TegakiKit/Tests/Compat10/FROZEN.sha256`）の中に字として無い事。第 2 版を書いた時は 0 件（0405944 の凍結の一覧のファイル 208）。**第 3 版で済み**（S0 で V の木でもう一度）。
- **第 3 版の結果**（2026-12-22 18 時台。どれも手元の読みだけ）:
  - (b): §1.5 の 23 行を照らした結果は §1.5 の表の「1.7 での決めと置き場」の列と、表の下の「照らして直した物」。約束 1〜10 はどれも 1.7 で替わっていない【事実: C17 §1.6（第 4 版）の表が第 2 版の 10 行のまま、コードの名前も同じ】。直したのは名前・形・置き場所だけ（`ReliefTap` が窓の項目を `ItemHit.Placed` で受ける、`relief` を 1.7 の予定の層 `PaperEventsLayer` にも渡す、`DayContents` に 1.8 の 4 つの新しい形を足す、キャンバスへのつなぎを `withRelief` に、fixture と道具の名前、ほか。0r-66〜0r-68）。**直し**（20 時台）: `r17-w-g2` cd4c72c（`r17-w-g` の上の G の続き）でもう一度照らし、§1.5 の行 4・13・23 と §2 の行番号を直した。cd4c72c の `ItemWiringTests` が `.withItems(itemCanvas) .id(canvasIdentity)` と `.withItems(itemCanvas) .id(span.id)` の並びを `contains` で読む【事実: `ItemWiringTests.swift:39-50`】ので、`withRelief` は `withEvents` と `withItems` の間に置く（第 3 版の「`withItems` の後」では落ちる。§2.1・§5.2 の 22・0r-66）。
  - (e): 【事実】次の grep が 4 つの木で全部 0 件。`/usr/bin/grep -cE '2026-03-16|03-16|month: 3, day: 16|\(3, 16\)' Sources/TegakiCalendar/Support/ScreenshotMode.swift Sources/TegakiCalendar/Support/ScreenshotStoreInk.swift Sources/TegakiCalendar/Calendar/DemoEventBook.swift`（`r17-plan` ff7e723・`r17-w-int` 2523a11・`r17-w-g` c963681）と、同じ grep に `Sources/TegakiCalendar/Support/ScreenshotItems.swift` を足した物（`r17-w-s` 96f96e3。1.7 の項目の見本）。見本は日付を字で持たず見本の月（`--screenshot-month`）からの日で作るので、読んでも確かめた: 凍結の `YearTapUITests` は `--screenshot-month 2026-10` を渡す（`YearTapUITests.swift:88`、2523a11）。見本の予定はその月だけ（終日の予定に 16 日があるが 2026-10-16）、年の見本の手書きは見本の日（10/7）の丸と 2/30 の線、店の手書きの年は 1/12・2/4・3/6・4/8・5/20・6/9・7/9・8/6・9/3・9/5・10/2・10/8・11/3・11/5・11/9〜13・12/4、横つなぎの年の線は 20 日の行、1.7 の項目の見本は見本の月の 2・11・17・19・24・26 日と週・日の 7 日（`--screenshot-items` の時だけ）。3/16 はどれにも無い。
  - (f): 本人 2026-12-22 10:13「お勧めで」→ お尋ね 1（設計の 2）・2（設計の 3）ともア。この契約は初めからアで書いていたので、§3.1 と §9 は替えない。
  - (h): 【事実】凍結の一覧の全部のファイル（`tools/span/*.sha256` の 12 ファイル（`r17-w-d0` 486d175 では `TESTS_1_6_1` が足されて 13）と `tools/compat10/DATA_1_1.sha256` の行のパス、`TegakiKit/Tests/Compat10/FROZEN.sha256` の 11 行は `TegakiKit/Tests/Compat10/` を前に付けたパス。重なりを除いて 219 ファイル。`ORIGIN.sha256` は 1.0 のタグの木のファイルなので外した）を 1 つずつ `/usr/bin/grep -c '"wa-\|"da-\|"dc-\|"ec-' <ファイル>` で数えた。`r17-plan` ff7e723・`r17-w-int` 2523a11・`r17-w-g` c963681 で 219 ファイル・0 件、`r17-w-d0` 486d175（`TESTS_1_6_1` が足されて 224 ファイル）で 0 件。見えない所が無い事の確かめに `"wb-`・`"db-` を同じ形で数えると 5 行（`SpanChecks.swift` 2・`SpanInkChecks.swift` 3。どちらも凍結）。`Sources`・`TegakiKit`・`Tests` 全部を `/usr/bin/grep -rn '"wa-\|"da-\|"dc-\|"ec-'` で 4 つの木とも 0 件。手順は手元の scratchpad の `r18c3/ed3/rule_h.sh`（repo に入れない）。
- **第 4 版で入れた物**（2026-12-23。どれも手元の読みと手元の確かめだけ。S0 の読み直しではない。表は §17）:
  - 手元の前倒しの土台（L293 の 9・L295 の 10）: `r18-w-base` e422c35（1.7 の作りの `r17-w-g2` 5bf334c に役 K の `r18-w-k` 4070c59 を `--no-ff`）に、役 G（`r18-w-g` 42ba518。G8 の commit 9a22078）と役 Z（`r18-w-z` 2a5ad5e。R8 の commit 23bd0d8）とそれぞれの見直しの直しを `--no-ff` で入れた **`r18-w-int1` 6ae6451**（ぶつかり 0）。手元の確かめ: 凍結の表 219/219、lint、KitChecks 136,029 件、Kit のテスト 497 件・失敗 0、iOS のシミュレータの組み立ての新しい warning 0、iPhone 17 27.2 の 168 クラス 1,896 件・失敗 0（int1 67fea19 の時）、iPad 13 27.2・iPhone 17 27.2 の固定の 39 クラス（§8.1）703 件・失敗 0・飛ばし 0【事実: 手元の記録。`docs/R1_8.md` の L295 の節】。
  - 役 P・F・D・M は `r18-w-int1` 6ae6451 から `r18-w-p`・`r18-w-f`・`r18-w-d`・`r18-w-m` で作り、まとめは `r18-w-int2`（§8.1 の「手元の前倒し」）。1.7 の作りが 5bf334c の後に替わった分は、リードが前へ取り込む（L293 の 9）。S0 の (a)・(b)・(g) は、その取り込みの後の木と 1.7 の V の木で読む。
- 配布は iOS・iPadOS 17 以上（`project.yml`）。iOS 18 以上・26 以上の物は `#available` で分け、17 で同じ働きの道を持つ（§3.4・§3.5）。

### 1.2 依頼と決定（字のまま。データ）

- 本人 2026-12-20（案 B「中身のある日のマスが浮き、上に擦ると札が回って大きく広がり、その日の全部を一覧」の見本に）:「良いですね。この仕様で、年間、週間、日カレンダーも依頼します。週間、日カレンダーでは、一つ一つの予定に、同じ立体性と、一覧表示を依頼します。年間は、月間カレンダーと同様の仕様にして下さい。つまり全件表示です。大事な事は、Appleのアプリに相応しい見栄えの良さと、センスの良さです。操作している人がリッチな気分になれるよう、また自分は頭が良いなあと悦に浸れるような細かい工夫ができると良いです。」
- 本人 2026-12-20:「後は背景や、予定にも上品な色合いやセンスが欲しいです。Appleのアプリの格を上げるようなものが良いですね。そして終日部分には現在、手書きできませんが、そこも手書きできるようにしたいです。そして一覧表示した予定にも、手書きできると良いですね。」
- 本人 2026-12-20 20:55、見本についてのお尋ね 3 つに「3ともお勧めで」: (1) 日・予定を押すと裏返ってカードが開く（編集はカードの「編集」）、(2) 暗い時も紙は明るいまま、(3) 年のカードに、その日の月・週・日のページの手書きも集める。
- 本人 2026-12-21:「1. 写真・文字の札・PDF と立体を、1 つの設計にまとめる 2. 1.6.1 の次に「写真・文字の札・PDF の取り込み」の版を出す 3. そのすぐ後に「立体」の版を出す」。リードの既定（同じ日）: 写真の版 ＝ 1.7、立体 ＝ **1.8**。もとの 1.10 の書ける終日欄（M7_PLAN の項目 1、1-A）と昔の帯の手書きを戻す（P-7）は 1.8 へ。終日の欄が遅れた時だけ 1.8.1 に分ける（M7_PLAN 第 12 版）。
- 本人 2026-12-22:「利用枠が回復しました。枠も二倍になっています。ガンガン進めて下さい。」→ リードはこの契約を前倒しで書く（設計の日程では「1.7 の TestFlight の後」）。前倒しでも、本人の言葉が要る所（お尋ね・確かめ表・4 つの言葉・文の承認）は要る。
- 読み（リード）: 「全件表示」は「中身のある日・予定は全部が板になり、押せばその日・その予定の全部が見える」と読む（空の日は板にしない。D78 §2.10）。「リッチな気分」「悦に浸れる」は、§3.16 の細かい工夫 11 で受ける。「一覧表示した予定にも、手書きできる」は、カードの余白（`dc-`・`ec-`）と読む。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 色合いの表 `ReliefPalette` と、予定の色から面・字・縁を作る `EventTint`（4.5:1、コントラストを上げる時 7:1） | 0r-20・0r-21 | K | D1 |
| 2 | 板の厚みの段 `ReliefLevel`（月・年は中身の数、週・日は豊かさの点） | 0r-18 | K | D1 |
| 3 | 板を描く（月・年はまとめて塗る、週・日は 9 分割の影、帯のバーは薄い板、見出しの板、今の線・過ぎた予定・今の予定の輪） | 0r-17・0r-19 | P | D1 |
| 4 | 描く部品の既定の引数は今の絵（`PaperView`・`AllDayBandView`・`StickyHeaderView`）。設定「立体のマス」 | 0r-22・0r-23 | P・S | D1 |
| 5 | 当たり `ReliefHit`（予定 ＞ 写真・PDF・札（1.7 の `ItemHit.target`）＞ 日付の字の枠 ＞ 日の板 ＞ 紙）と、タップの行き先（§3.1。月・年の予定と「+n件」は日のカード）。開いたタップの点を消す答え `ReliefTap.leavesPage`。Pencil の後 0.5 秒の指と、0.25 秒以上止めた指は開かない（`handleTap` と点の答えに同じ見張りの値を渡す） | 0r-5・0r-6・0r-7 | K・F | D1 |
| 6 | くるり（開く 600 ms・閉じる 470 ms、写しを回す、くぼみ、iPhone の触覚、動きを減らす時は溶け合い） | 0r-10 | F | D1 |
| 7 | カードの枠（大きさ、1 枚だけ・予定のカードを重ねる、閉じる道、横に払う、幕、キーボード、回転、シートの間） | 0r-11・0r-12 | F・K | D1 |
| 8 | 日のカードの中身 | 0r-13 | D | D1 |
| 9 | 予定のカードの中身（読み物・目次・時刻・いまここ・読んだ割合・通知・URL・地図）と `EventCardFacts` | 0r-14・0r-15 | D | D1 |
| 10 | カードの写真・書類・札（1.7 の物を見る・開く・紙の上で見る・札の文を直す） | 0r-16 | D | D1 |
| 11 | 止めて上へ（凍結のキャンバス `InkCanvasView.swift` を 1 回付け替える。R8-n） | 0r-8・0r-9 | Z | D1b |
| 12 | 週・日の見出しの日付を上へ擦る（指とポインタだけ） | 0r-9 | F | D1 |
| 13 | ほかのページの手書きを集める・そばの手書き `InkGather` | 0r-25 | K・D | D1 |
| 14 | カードの余白に書く（`dc-`・`ec-`、`CardPageKey`、結び先の無い手書き） | 0r-26・0r-27 | M・K | D1 |
| 15 | 終日の欄に書く（`wa-`・`da-`、2 枚目のキャンバス、`SpanSession` をもう 1 つ、35% の上限、48 pt、列のタップ、P-7、PDF） | 0r-28〜0r-32 | B | D1（落とし所は 1.8.1） |
| 16 | ページ id の守り（凍結の `SpanGuard.swift` を 1 回付け替える。G8-n）、`SpanName`、新しい KitChecks（`CardPageChecks`。凍結の `SpanInkChecks` は替えない）、互換 | 0r-33・0r-34・0r-48 | G | D1a |
| 16a | ほかのページの日の表 `ReliefDayIndex`（`Caches`、作り直せる。月・年の日の点に、ほかのページの手書きと項目を数える） | 0r-18・0r-49 | D・K | D1 |
| 17 | 年の時刻の予定のまとめ・週と日の予定の豊かさ（今の EventKit のループで残す） | 0r-19 | D | D1 |
| 18 | 読み上げ（日の要素、カードのモーダル・見出し・次・前・Z、帯のバーの活性化）、動きを減らす・透明度・コントラスト・太字・AX5 | 0r-35・0r-36 | Y | D1 |
| 19 | 細かい工夫 11（§3.16） | 0r-37 | F・D・P | D1 |
| 20 | 写真モード `--screenshot-relief`・`--screenshot-card`・`--screenshot-band-ink`・`--screenshot-band-restore` | 0r-23・0r-38 | S | D1 |
| 21 | 単体・UI・変異・互換のテスト | §5 | K・U・G・C | D1・D1c |
| 22 | CI（配線・`TESTS_1_7`・写真の段・iPad の UI の段・版の番号） | §6 | C | D0・D1 |
| 23 | 文（新しいキー、新機能の文 16（K-8 の句）、審査メモ、SUPPORT、プライバシーポリシーの 1 行（日英）） | §7 | A・X・R・W | D2 |
| 24 | App Store の写真を立体で撮り直す | 0r-40 | C・リード | D3 |
| 25 | 確認ページ・確かめ表・提出・公開 | §8・§9 | リード | D3〜D5 |

### 1.4 範囲外（1.8 ではしない）

- 夜の紙（暗い紙）。凍結のキャンバスの `.light`（`Ink/InkCanvasView.swift:768`）とインクの色の作り直しが要る（D78 §9.1）。
- ポインタで板を浮かせる・傾ける（凍結のキャンバスに `UIPointerInteraction` が要る。紙の上はポインタの押しも今は届かない、C15 §3.2）。
- 効果音、Pencil を近づけると浮く、年の 365 マスの視差、紙吹雪、止まらない速い上フリックで裏返す、空の日の板（D78 §8.6 の「採らない」）。
- 動かせる地図・Look Around（余力。入れるなら契約の版を上げる）。
- カードの中で写真・PDF・札・手書きを動かす・消す（直すのは紙の上で。D78 §8.5）。カードに写真を貼る。
- ほかのページから集めた手書きをカードで直す（読むだけ。「元のページで見る」で移る）。
- 終日の帯のバーを指で動かす（もとの 1.10 の 11 の帯の分）と週の重点（9）: 1.11。帯をまるごと UIKit で作り直すのも後の版（凍結の `AllDayBandMenuTests` を守る。D78 §9.2）。
- 月のページで予定を指で動かす（1.9）。
- 予定の箱の中の手書きを予定と一緒に動かす（1.9。M7_PLAN の P-11）。1.8 の `ec-` は予定の鍵で結ぶので、予定を動かしてもカードの余白の手書きは付いて来る（§3.10）が、紙の上の手書きは動かない（今どおり）。
- カードの余白・集めた手書きをページの PDF に出す（カードは紙でない。書き出しの JSON には入る。0r-27）。
- 週の始まりのもう 1 つの形（K-11 の 6）で書いた `wa-` の欄を見せる（今の設定の形だけを読む）。
- Web 版は替えない。

### 1.5 1.7 から受け取る物（1.8 が要る物。第 3 版で C17 の第 4 版と 1.7 のコードで照らした）

1.8 は 1.7 の上に足すだけで、1.7 のデータの形と項目の操作を替えない（D78 §1.3、0p-2）。次の 23 は 1.7 で決まり、1.8 が名前・形のまま使う。第 2 版で C17 の第 2 版の名前と照らし、**第 3 版で C17 の第 4 版（ff7e723）と 1.7 のコードで照らした**（§1.1 の (b)）。読んだコードは、まとめの枝 `r17-w-int` 2523a11（K・M・P）、G の作り途中の `r17-w-g` c963681（2523a11 の上）と `r17-w-gv` e4cfd47（画面の部品）、文の `r17-w-x` 3ff52ea。`r17-w-g2` は第 3 版の時は無く、直しで cd4c72c（`r17-w-g` の上の G の続き）を照らした（行 4・13・23 と §2 の行番号）。行番号は断りの commit の物で、S0（S0 の版）で 1.7 の V の木で読み直す（§1.1 の (a)）。G は作り途中なので、G の行（4・9・11〜15・22・23）は S0 の版でもう一度照らす。第 4 版は照らし直していない（手元の土台の 1.7 の作りは `r17-w-g2` 5bf334c。§1.1）。

| # | 物（D78 の名前） | 1.8 での使い方 | 1.7 での決めと置き場（第 3 版で照らした） | 無い・名前が違う時 |
| --- | --- | --- | --- | --- |
| 1 | 項目の日付の鍵 `day`（約束 1） | 日のカードの写真・書類・札を集める、`DayContents` | C17 §2.1。`PaperItem.day`（`TegakiKit/Sources/InkModel/PaperItem.swift:82`）、`PaperItems.items(on:pages:)`（`PaperItems.swift:25`）【事実: 2523a11】 | 名前だけ違う → 次の版で直す。`day` が無い形 → 止めて契約を直す（位置から日を求めるのは重い） |
| 2 | 予定と項目を位置で結ぶ（約束 2） | 予定のカードの「そばの写真・書類・札」 | `PaperItems.items(in:layout:intersecting:)`（`PaperItems.swift:40`）【事実: 2523a11】 | 同上 |
| 3 | 描く層「紙 → 項目 → 予定の箱 → 今の線 → 手書き」（約束 3） | 日の板は項目の下、予定の板は項目の上、今の線は予定の板の上（§3.12） | C17 §3.2 の R1。1.7 は紙の絵を 3 つに分けた: `PaperView.draw` は紙だけ（`MonthPaper`・`WeekPaper`・`DayPaper` の `drawPaper`）、項目の層 `PaperItemsStage`（`Paper/PaperItemsLayer.swift:511`）、予定の層 `PaperEventsLayer`（:882。`drawEvents(…, under:)` が予定の箱 → 今の線の順に描く）。項目が無い時は層を作らない（:5-13 の説明）【事実: 2523a11】 | 日の板は紙（`drawPaper` の後）、予定の板は予定の層の中で描く（§3.12。0r-67） |
| 4 | 項目のタップ ＝ 開く、項目の長押しのメニュー `PaperItemMenu.actions(kind:extras:)`（約束 4・10） | 1.8 は足し口 `extras` に「この日の中身」を渡すだけ（1.7 のテストは `contains` で見る） | C17 §2.1・§5.4。`PaperItemMenu.actions(kind:extras:)`（`Views/PaperItemMenu.swift:52`）、`PaperItemMenuAction.extra(id:title:)`（c963681 では `extra(id:titleKey:)`・:51。直しで cd4c72c に合わせた）、要素の id は `item.menu.` ＋ id【事実: cd4c72c】 | 同上 |
| 5 | 札の色を名で持つ（約束 5） | 1.8 では 1.7 の値のまま使う（値を整えるのは後の版。名は替えない） | `LabelColor`（yellow・rose・sage・sky・stone。`PaperItem.swift:18`）【事実: 2523a11】 | 同上 |
| 6 | `DayContents`・`PaperItems`・`MediaStore.image` を 1 つずつ（約束 6） | 厚み・札の列・日の要素／予定のカードの項目／カードの縮小版 | `DayContents.make(day:events:pages:calendar:)`（`TegakiKit/Sources/InkModel/DayContents.swift:33`）、`MediaStore.image(sha:pixels:)`（`Media/MediaStore.swift:472`）【事実: 2523a11】。**`DayContents.inkPageIds` は今の 4 種（`d-`・`w-`・`m1-`・`y-`）だけを数える**（`holdsInk`、:58。`PageNavigation.parse` で読めないページは偽） | 1.8 が `holdsInk` に 4 つの新しい形を新しい行で足す（`wa-` は列、`da-`・`dc-` は線があれば、`ec-` はマス `note:YYYY-MM-DD` の日。今の 4 種の答えは替えない。役 K。0r-68）。数え方は 1 つのまま（§3.8・§3.12）。**済み**（K の caa62c1: `DayContents.swift` に 1 行、中身は新しいファイル `DayContents+Relief.swift`。L293 の 1）。週の始まりの形は `DayContents` では見ない（`DayContents` はこれ以上替えない。今の形だけにするのは渡す側と `ReliefDayTable`。L293 の 4・§3.12） |
| 7 | `Media` の型（約束 7） | 読むだけ（新しい種類を作らない。CloudKit の反映なし） | C17 §2.1。`Media/MediaStore.swift`・`Media/MediaSync.swift`【事実: 2523a11】 | 1.8 で型を替える要が出たら止める（本人の作業が要る） |
| 8 | 項目は持ち主のページの紙の中（約束 8） | 集める範囲（§3.9） | `PaperItems.clamped`・`PaperItems.paperRect`（`PaperItems.swift`）【事実: 2523a11】 | — |
| 9 | 項目の操作は `updatedAt` を上げる（約束 9。`max(updatedAt + 1, 今)`） | `wa-`・`da-`・`dc-`・`ec-` のページの操作も同じ（§4） | C17 §3.4。`applyLocalItemEdit(pageId:_:)`（`OnePageSession`・`SpanSession`・`ScreenPaths`）と `raisedForItems(from:now:)`【事実: c963681】 | — |
| 10 | `PaperItem`（純粋な読み書き） | 項目の種類・`rect`・`t` の順 | `TegakiKit/Sources/InkModel/PaperItem.swift`（`PaperItemKind` :12、`struct PaperItem` :60）【事実: 2523a11】 | — |
| 11 | 項目の当たり（`EventHit.Kind` の項目の case、画面の `eventAt`、純粋な `ItemHit`） | `ReliefTap.target` が項目の層で `ItemHit.target(point:event:placed:)` を呼ぶ（§3.2。窓の項目は `ItemHit.Placed`）。点の答えとタップは `withRelief` が先に決め、nil の時だけ 1.7 の形へ（§2.1） | C17 §2.1・§3.2 の R1〜R3。`Views/ItemHit.swift`: `ItemTarget`（:6）、`ItemHit.Placed`（:21）、`target(point:event:items:layout:)`（:29）、`leavesPage(_:)`（:36）、`placements(layout:items:)`（:58）、`target(point:event:placed:)`（:71）。`EventHit.Kind.item`（`Ink/EventPress.swift:324`）。画面へは `InkCanvasView.withItems(_:)`（`Views/PaperItemCanvas.swift:105`）が `withEvents` の後で答えを重ねる（`PaperItemRouting`。予定 ＞ 項目 ＞ 画面の答え）【事実: c963681】 | 第 2 版の `items: [PaperItem]` を `placed: [ItemHit.Placed]` に直した。`event` は予定の側の答え（`withItems` の前の `eventAt`）から取り、`EventHit.Kind.item` は予定と見ない（0r-66・0r-67） |
| 12 | 大きく見る画面（Quick Look）、札の文を直すシート | カードから開く | `Views/ItemPreview.swift`・`Views/LabelSheet.swift`【事実: e4cfd47】 | — |
| 13 | 項目の操作の入口（「この端末での項目の操作」） | カードからの札の字の直し（K-3） | `applyLocalItemEdit(pageId:_:)`（`OnePageSession`・`SpanSession`・`ScreenPaths`）・`InkPage.itemClock(_:)`（`Span/OnePageSession.swift` の `extension InkPage` の static。第 3 版の `OnePageSession.itemClock` は名前の誤り）・`ScreenPaths.itemPage(_:)`【事実: c963681・cd4c72c】 | — |
| 14 | 届いていない本体の枠と取りに行く（`MediaSync` の 2 段） | カードの「まだ届いていません」 | `PaperItemImageStatus`（`Paper/PaperItemsLayer.swift:21`、2523a11）、`MediaStore.status(sha:)`（c963681 の :505）、`MediaSync.scan(pages:)`（:260）・`syncNow(_:)`（:295。引数 `MediaSyncTrigger` は既定 `.tap` で、C17 §2.1 の `syncNow()` と同じ呼び方）【事実】 | — |
| 15 | 項目の読み上げを `eventSpoken` に混ぜる形（`item:<id>`、0p-29） | 日の要素も同じ形（`day:YYYY-MM-DD`、§3.15） | C17 §3.13。`ItemHit.eventIdPrefix = "item:"`（:17）。`withItems` が `eventSpoken` の後ろに項目を足し、`makeEventElements` を `item:` の物とほかに分ける（`PaperItemRouting.elements`）【事実: c963681】。`ItemAccessibility.spokenPrefix`（e4cfd47 の :96） | 1.8 の `day:` も同じ形で、`withRelief` が `eventSpoken` に混ぜ、`makeEventElements` を分ける（§3.15） |
| 16 | 1.7 の互換の fixture（写真・PDF・札） | 1.8 の新しいページ id の互換（§4） | C17 §4.2。`TegakiKit/Tests/Fixtures/compat-span-17/`（第 2 版の「`tools/span-compat` の fixture」から名前を直した）【事実: C17 第 4 版】 | 1.8 の `compat-relief/` は同じ形（§4） |
| 17 | 1.7 の新しいテストのファイル | `TESTS_1_7` で凍結（§5.1） | C17 §5。一覧は 1.7 の V で決まる（S0 の版で入れる。§1.1 の (c)） | — |
| 18 | 1.7 の V の数と画面の写真（J-4・Duo・1.7 の新しい写真） | 1.8 の基準（§5.6・§6.3〜§6.5） | C17 §5.6（S0 の版で入れる） | — |
| 19 | 1.7 の出し方の道具 | 写して 1.8 の物を作る（§8.4） | C17 §8.4: `asc17`（`base17`・`ver17`・`enter17`・`submit17`・`release17`・`whatsnew17`・`read_build17`・`web17_support`・`age17.json` ほか）・`confirm17`・`d4watch17`・`d3-17`・`d3env17.sh`。`photos17` は無い【事実: C17 第 4 版】 | — |
| 20 | 1.6.1 の予定の画面（日付の行・時刻の輪、`EventDateRows`） | カードの「予定を編集」で開く画面（替えない） | C161 | — |
| 21 | 紙に項目を届ける `PaperItemsBoard`（page id ごと。紙の中身の型に足さない。約束 10） | 板の厚み・札の列は `PaperItemsBoard` と `ReliefDayIndex` から。立体の値は同じ形で `PaperView.relief`（`ReliefStyle`）に日ごと・予定ごとに入れる（§2.1） | C17 §2.1・§3.5・§3.10。`Paper/PaperItemsBoard.swift`: `shared`（:16）、`didChange`（:20。触れたページ id の組）、`items(pageId:)`（:30）、`set(pageId:items:)`（:41）、`set(page:)`（:49）、`removeAll`（:54）。`PaperView` の `span`（:198）・`memoPaper`（:213）・`itemsBoard`（:233）・`itemsOverride`（:241）【事実: 2523a11】 | `relief` は `PaperView` から予定の層 `PaperEventsLayer` にも渡す（予定の板は予定の層で描く。0r-67）。`ReliefDayIndex` は `PaperItemsBoard.didChange` のページ id で、そのページだけ直す |
| 22 | `MediaStore.loadImage(sha:pixels:fetchBody:)`・`MediaSync.scan(pages:)` | カードの写真の絵（待って解く）、カードの「まだ届いていません」 | `MediaStore.swift:490`（2523a11。c963681 では :488）、`MediaSync.swift:260`。紙が絵を読む口は `PaperItemImageSource`（`Paper/PaperItemsLayer.swift:46`）と `PaperItemImages.source`（:65〜）で、`MediaStore` がそれに従う形は G（`extension MediaStore: PaperItemImageSource {}`、c963681 の `MediaStore.swift:733`。入れるのは `CalendarRootScreen.swift:4515`）【事実】 | カードは `PaperItemImages`（紙と同じ口・同じ覚え）から読む |
| 23 | 選んだ項目の間の `onEventGesture` の回し先と、取り消しのお知らせ（`toast.item.*`） | 1.8 の止めて上へは、項目か予定を選んでいる間は始まらない（§3.3）。カードの中で項目を動かさないので取り消しは使わない | C17 §3.2 の R5。`PaperItemRouting.onGesture`（`Views/PaperItemCanvas.swift:72`。`items.takes(_:)` が取る物を `PaperItemDragController.handle(_:)` へ）、`PaperItemDragController.selection`（`Views/PaperItemDragController.swift:178`）【事実: c963681・cd4c72c】。お知らせのキー `toast.item.moved`・`toast.item.resized`・`toast.item.deleted`【事実: 3ff52ea】 | — |

- **照らして直した物**（第 3 版。どれも名前・形・置き場所で、約束 1〜10 は替わっていない【事実: C17 §1.6 の 10 行は第 2 版と同じ】）: 行 3（1.7 の紙の 3 つの部分と、予定の板を描く所）、行 6（`DayContents` が新しいページを数えない事と、1.8 が足す行）、行 11（`ItemHit.Placed`・`withItems` の合成と、1.8 の `withRelief`）、行 14（`syncNow` の引数）、行 16（fixture の場所）、行 19（道具の名前）、行 21（予定の層にも `relief`）、行 22（`PaperItemImageSource` の口）。
- **1.7 の作りで替わりうる所**（S0 の版で 1.7 の V の木で見る）: G の配線（c963681 は作り途中。`CalendarRootScreen.swift:1471`・:3433（cd4c72c では :1479・:3441）の `tapLeavesPage:` の閉包は 1.6.1 の形のままで、項目の答えは `withItems` が包む。cd4c72c の `ItemWiringTests` は `PaperItemCanvas.swift` の `tapLeavesPage(` と `withItems` の中身、`CalendarRootScreen.swift` の `.withItems(itemCanvas) .id(…)` の並びを読み、閉包の字は読まない【事実】。V の木で (g) でもう一度見る）。
- 1.7 が出る前に 1.8 を出すことはしない（1.8 の板の厚みと札の列は 1.7 の物を数える）。
- 1.7 の作りの途中で 1.8 が要る物（例: 項目の当たりの順）の形を替えたくなった時は、1.7 の契約の側で決め、この文書は次の版で合わせる（1.7 を 1.8 のために遅らせない）。

### 1.6 前の版から送られたもの

- **1.7 のテストの凍結**: `tools/span/TESTS_1_7.sha256`（1.7 の新しいテストのファイル。行の数は 1.7 の V で決まる）を D0 で足す（各版が前の版のテストを凍結した形）。
- **比べる元の写真**: 1.7 の V の run の J-4（77 枚の見込み）、1.7 の新しい写真、XCUI の添付、Duo（16 枚）。保ちは 7 日なので、消える前に控える（§6.7 の S0'）。
- **出し方の道具**: 1.7 の道具を写して 1.8 の物を作る（§8.4。T0a は D3 の前、T0b は 1.7 の D5 の後で D4 の前）。
- **D78 の未確認の 8〜13**（数の手触り、`calendarItemExternalIdentifier` の性質、年の描き直しの時間、`CADisableMinimumFrameDurationOnPhone`、地図と App Privacy、凍結の UI テストの遅れたタップ）は 1.8 で確かめる（§12.1）。第 3 版で手元の試しで一部を確かめた（数の手触りの一部は RP-1、外の id の性質は RP-8、年の描き直しの時間は RP-3、120 Hz の鍵は手元では決まらず足す形にした RP-4。§3.17）。
- **M7_PLAN の 1-A と P-7**（§2.1）。D78 §9.2 が先。M7_PLAN の「帯のタップを UIKit で作り直す」「帯の長押しメニューを指だけの認識器に」は、D78 の 0p-7（バーの絵と読み上げは SwiftUI のまま。押しと長押しは上の帯のキャンバスが受ける）で取らない。
- **1.5 の C26**（凍結の UI テストの遅れたタップ）: 1.8 ではカードが開く形になる（§5.2 の 10・R17）。

---

## 2. 構成とファイル所有

| 役 | ファイル | すること |
| --- | --- | --- |
| K | `TegakiKit/Sources/Layout/ReliefPalette.swift`（新しい） | 色の表（§3.13）、`EventTint.of(hex:past:increasedContrast:)`、`contrastRatio` |
| K | `TegakiKit/Sources/Layout/ReliefLevel.swift`（新しい） | 厚みの段の 1 つの式 `ReliefLevel.of(score:)` と、日の点・予定の点（§3.12） |
| K | `TegakiKit/Sources/Layout/ReliefMotion.swift`（新しい） | 動きの表 `MotionPlan`（くるり・閉じる・弾む・教えの傾き・数の転がり・光る、動きを減らす時の形。§3.4） |
| K | `TegakiKit/Sources/Layout/CardPageKey.swift`（新しい） | `wa-`・`da-`・`dc-`・`ec-` の id を作る・読む（§3.10・§3.11） |
| K | `TegakiKit/Sources/Layout/InkGather.swift`（新しい） | 日・予定ごとに集める線の決め（§3.9。予定のそばは ±30 分・箱 +8 lu、0r-25。箱が重なる所は両方に結ぶ、0r-72）。入力は線の id・マス・外接の四角の値だけ（Layout は InkModel より下なので、InkModel の型を受けない）。InkModel の `DayContents` と `ReliefDayTable` がこれを呼び、カード・板・`DayContents` の決めを 1 つにする（第 3 版の直し） |
| K | `TegakiKit/Sources/InkModel/DayContents.swift`（1.7 の物。凍結でない） | `holdsInk` に `wa-`・`da-`・`dc-`・`ec-` を新しい行で足す（今の 4 種の答えは替えない。§1.5 の 6・0r-68。新しいファイル `DayContents+Relief.swift` の関数を 1 行で呼ぶ形でもよい）。**済み**（caa62c1。この 1 行のほかは替えない。週の始まりの形も足さない。L293 の 4） |
| K | `TegakiKit/Sources/InkModel/ReliefDayTable.swift`（新しい） | ほかのページの日の表の純粋な部分（ページごとの日の入り、1 ページの差し替え・消す、起動の時に読むページと捨てるページの決め、表の形の番号。§3.12・0r-57）。`Caches` の読み書きはアプリの `ReliefDayIndex` |
| K | `TegakiKit/Sources/Layout/ReliefGesture.swift`（新しい） | 数の表（§3.3。0.25 秒より前の 6 pt と後の 10 pt は別の数）と、止めて上へ・見出しを上へ・カードを払う・閉じるの純粋な決め |
| K | `TegakiKit/Sources/Layout/CardSize.swift`（新しい） | カードの大きさと場所（§3.5） |
| K | `TegakiKit/Sources/Layout/BandInkLayout.swift`（新しい） | 終日の欄のマスと原点、書ける行の高さ（48 pt・24 pt・+144 pt）。帯全体の上限は今の `AllDayBand.heightCap` を読むだけで、その値と式は替えない（§3.11） |
| G | `TegakiKit/Sources/Layout/SpanName.swift` | `wa-`・`da-` の前置を読む（§3.11。凍結でない。第 3 版の直しで持ち主を K から G に。§8.3 の G の仕事）。**済み**（G8 の commit 9a22078 に入れた。L293 の 8。広げたための答えの替わりは §5.1 の G8 の表の下） |
| K・X | `TegakiKit/Sources/InkModel/StrokeBudget.swift`・`WeekStartImpact.swift`（凍結でない） | `WeekStartImpact.weekPages` が `wa-` も週の始まりの形で数える（§3.11。K で済み、caa62c1）。`pageLabel` に 4 つの新しい形の言葉（「週の終日の欄（…）」「日の終日の欄（…）」「日のカードの余白（…）」「予定のカードの余白」）と `PageLabelTests` は、KitStrings の鍵が要るので **1.8 の D2 で役 X**（L293 の 8。K は替えていない。X で済み、13fe939・cb911bc） |
| G | `TegakiKit/Sources/InkModel/SpanGuard.swift`（**凍結。1 回付け替え**、G8-n） | 新しいページ id の形（§5.1）。**済み**（9a22078。L295 の 1。この後はどの役も 1 バイトも替えない） |
| K・G | `TegakiKit/Sources/KitChecks/CardPageChecks.swift`（新しい。新しいページ id の守りの期待）、`ReliefChecks.swift`（新しい）。**凍結の `SpanInkChecks.swift`（`TESTS_1_3`）とその期待の正規表現は 1 字も替えない** | §5.1・§5.4 |
| P | `Paper/ReliefPaper.swift`（新しい） | 板を描く（§3.12） |
| P | `Paper/PaperView.swift`・`MonthPaper.swift`・`YearPaper.swift`・`TimeGridPaper.swift`・`WeekPaper.swift`・`DayPaper.swift`・`Paper/PaperItemsLayer.swift`（1.7 の予定の層 `PaperEventsLayer`。新しい行だけ） | `relief` が nil でない時だけ立体で描く（日の板は紙の `drawPaper` の後、予定の板は予定の層の `drawEvents` の箱の所。§1.5 の 3）。**nil（既定）は今の絵を 1 バイトも替えない**（§3.14）。日の段・予定の豊かさ・年のまとめは**紙の中身の型に足さず**、`ReliefStyle` に日・予定の鍵ごとに持たせて `PaperView.relief` で運ぶ（横つなぎの窓は `PaperSpan.window(for:focus:)` が layout だけから紙を作るので、中身の型に足すと既定の道で届かない。C17 の `PaperItemsBoard` と同じ穴） |
| P | `Paper/PaperView.swift` の `PaperPalette` | 替えない（今の色は立体オフの色。新しい色は `ReliefPalette`） |
| P | `Paper/ReliefStyle.swift`（Z が作った最小の形 1efc26f を引き取る）・`PaperView.relief`（Z が P のファイルに新しい行だけで足した 9 行 a85ab6b を引き取る。名前 `relief` は替えない） | `ReliefStyle` を §2.1 の 6 つの欄に広げる。`eventRelief`・`yearSummaries` は `dayLevels` の後に `= [:]` の既定値つきで足す（Z のテストが `ReliefStyle()` と 4 つの欄のメンバーごとの初期化を呼ぶ）。`EventRelief`・`YearDaySummary` の型も P（L295 の 9）。`relief` が nil（既定）の時は今の紙をバイトまで同じに描く（§3.14） |
| P・B | `Views/AllDayBandView.swift` | 新しい引数（既定値つき）: `relief`、`layer`（`.all` が既定で今の絵、`.columns`・`.bars` に分け、どちらも 2 枚目のキャンバスの下に重ねる）、`heldLanes`（書いている間の段の数。第 5 版。§3.11 の「高さ」）、`onBarSpokenOpen`・`onBarSpokenContent`（第 4 版の直し。`barView` の `.accessibilityLabel(Self.barLabel(bar))` の後の新しい 1 行 `.modifier(BandBarSpoken(…))`）。**`private func barView(` の中の読まれている字は 1 字も替えない**（§5.2 の 9）。`content(_:)` の 3 つの `ForEach` は `layer` で分ける（今の行は `if` の下に入れ直すだけ。字は替えない）。色のプロパティ `paperColor`・`ink3`・`lineStrongColor` は `relief` で立体の色に替える（nil は今の値） |
| P・F | `Views/StickyHeaderView.swift` | 新しい引数（既定値つき）: `relief`、日付の枠を画面に知らせる `onDateFrames`（窓の認識器の `shouldReceive` に使う。§3.3）。色のプロパティ 8 つは `relief` で立体の色に替える（`toneColor` の呼び出しは替えない。nil は今の値） |
| F | `Views/HeaderSwipeUp.swift`（新しい） | 見出しの日付を上へ擦る認識器（UIKit、窓に 1 つ。iOS 17〜27 で同じ 1 つの道。`canBePrevented(by:)` は偽・ほかと同時に認める・`shouldReceive` は見出しの日付の枠の中だけ・`allowedTouchTypes` は `[.direct, .indirectPointer]`・擦りを認めた同じ触れの見出しのボタンのタップを 1 回だけ呑む（時計で決めない。L289）・認める前に下か横へ 10 pt・2 本目の指で失敗。§3.3・0r-62） |
| F | `Views/Card/FlipCardHost.swift`（新しい） | くるり・カードの枠・幕・閉じる・送る（§3.4・§3.5。写しとカードは指が板の上で離れた時に作り始め、2 回目のタップを待つ間に作り終える。2 回目かどうかは `UITouch` の時刻で決める。0r-56・L289） |
| F | `Views/Card/ReliefPaperPlace.swift`（新しい。第 4 版の直し 2） | 紙の場所と窓の点の行き来（キャンバスは画面へ x・倍率・幅だけを知らせ、y を知らせないので、1.7 の `PaperSeen` と同じく画面のキャンバスを読む）。先に作る時の指の下の紙の点（§3.4）と、カードを閉じた後に紙の上で光らせる所（§3.7・§3.8） |
| F | `Span/ScreenPaths.swift`（新しい行だけ。第 4 版の直し 2） | `revealOnPage(_:pageId:)`: 横つなぎの窓の 1 ページの場所を、画面の今の `revealRect` の道へ（§3.7・§3.8） |
| F | 1.7 の `PaperItemDragController` の足し口 `menuExtras`・`onExtra`（字は替えない。値だけ。第 4 版の直し 2） | 写真・PDF・札のメニューの「この日の中身」（id `dayContents`、キー `item.menu.dayContents`。§3.1 の 14） |
| F | `tools/l10n/source/app-F.json`（新しい。第 4 版の直し） | 枠の ‹ › の名前 `card.previous.event`・`card.next.event`（予定のカードの時。日のカードの時は今の `header.previous.day`・`header.next.day`。§3.15）と、`item.menu.dayContents`（「この日の中身」）。ja と en の元の行だけ。訳は D2 で X |
| F | `Views/Card/CardScrollView.swift`（新しい） | カードの中身の縦の巻き（UIKit。余白で書く指と巻く指の分け。余白で始まった触れに 2 本目の指が触れた時、余白の認識器を全部 1 回切って戻し、書きかけの線を捨てる（start4。L289）。たどりで認識器が見つからない時は今の形のまま、記録を 1 回だけ（守り）。§3.5・0r-64） |
| D | `Views/Card/DayCardView.swift`・`EventCardView.swift`・`CardMemoReader.swift`・`CardMapView.swift`・`CardItemsSection.swift`・`CardInkSection.swift`（新しい） | §3.6〜§3.9。枠の中の形 `chrome: .hosted`（巻きと見出しの列を持たない。第 4 版の直し、§3.5） |
| P | `Views/BandBarSpoken.swift`（新しい。第 4 版の直し） | 帯のバーの読み上げの活性化（`onBarSpokenOpen`）と名前付きの操作「この予定の中身」（`onBarSpokenContent`、キー `allday.bar.action.content`）の modifier。どちらも nil（既定）なら何も足さない（§3.15・§5.2 の 9） |
| M | `Views/Card/CardMarginSession.swift`・`CardMarginCanvas.swift`・`CardMarginPage.swift`（新しい） | §3.10。`CardMarginModel.onCanvas`（余白の `PKCanvasView` を作った時と放した時。枠の巻きへ。第 4 版の直し）、`onBlockedInput`（閲覧専用の余白に Pencil が触れた時。紙の `blockedInputRecognizer` と同じ形の、Pencil だけの認識器。直し 2） |
| D | `Calendar/EventCardFacts.swift`（新しい）と `Calendar/EventKitService.swift` | カードの事実を開いた時に 1 件だけ読む（§3.7）。**`EventFacts` は替えない**（凍結の `EventDragControllerTests` が memberwise で作る【事実】） |
| D | `Calendar/EventKitService.swift`（:156-163 のループ）・`Calendar/EventStoreModel.swift` | 年の時刻の予定のまとめと、週・日の予定の豊かさを、今のループで残す（問い合わせを増やさない。§3.12）。値は画面が `ReliefStyle` へ |
| D | `Views/ReliefDayIndex.swift`（新しい） | ほかのページの日の表（日 → 手書きのある所・項目の数）。表の決めは Kit の `ReliefDayTable`（K）で、ここは `Caches` の読み書きと呼ぶ所だけ。`Caches` に保存した表を起動の時に読み、ページの保存・届いた・消えた時にそのページの分だけ直す。**起動の時は、表を書いた時刻より `updatedAt` が新しいページも読み直す**（ページの保存と表の書き込みの間にアプリが落ちた時の手当て。L293 の 5・0r-80）。表が無い・形が古い時だけ全部を裏で 1 回作る（同期しない・保存の名前に数えない。§3.12・0r-57）。読む時は今の週の始まりの形だけ（`ReliefDayTable.days(weekStart:)`。L293 の 4） |
| B | `Views/AllDayInkCanvas.swift`・`Span/BandInkSession.swift`・`Support/ReliefFeatures.swift`（§8.5 の形）・`Views/ScreenUndoLine.swift`・`Views/WritingHold.swift`（新しい。後の 3 つは第 5 版で足した）、新しい行だけ: `Span/ScreenPaths.swift`・`Views/SurfaceUndoOrder.swift`（`onChange`・`forget`・`redoEnds`）・`Export/ExportBuilder.swift`（`band`） | 終日の欄（§3.11）。`WritingHold` は、書いている間に終日の欄の高さを替えない決め（窓の見張りの触れを聞く）。`ScreenUndoLine` は紙と終日の欄を ↶ ↷ の 1 本の並びに入れる。`Span/SpanSession.swift` と `Span/OnePageSession.swift` は B では替えない。凍結の `InkLedger`・`SpanComposer`・`InkSnapshot` は替えずに使う |
| B | `Views/BandRestore.swift`（新しい） | 昔の帯の手書きを戻す（P-7、§3.11） |
| B | `Export/PDFPageRenderer.swift` | 週・日のページの PDF に終日の欄の手書きを重ねる。紙は立体にしない（`relief` は nil のまま） |
| Z | `Ink/InkCanvasView.swift`（**凍結。1 回付け替え**、R8-n） | `paperRelief` を紙へ渡す、立体オンの時だけ机の色を暗い時に暗くする（R8-10）、止めて上への認識器をつなぐ行（§5.1）。**済み**（23bd0d8。足した 52 行・消した 0 行。L295 の 1。この後はどの役も 1 バイトも替えない） |
| Z | `Ink/ReliefLift.swift`（新しい） | 止めて上への認識器の子のクラス `ReliefLiftRecognizer`、状態の純粋な部分 `ReliefLiftTracker`（Kit の `StopUpTracker` を包む。離す速さ・触れの時刻で見る押しの時間）、役どうしで使う型 `ReliefLiftMode`・`ReliefSlab`・`ReliefLiftEvent`（§2.1。L295 の 9）、キャンバスの決まり `ReliefLift`（`paperWaits`・`together`（R8-6）・`desk`・`deskColor`（R8-10））（`EventPress.swift` と同じ形）。**済み**（1efc26f・209e740） |
| Z | `Paper/ReliefStyle.swift`（新しい。最小の形）・`Paper/PaperView.swift`（`relief` の 9 行） | キャンバスの宣言（R8-1・R8-2）に要る最小の形を作り、P に渡した（1efc26f・a85ab6b。P が引き取る。L295 の 9） |
| F | `Views/PencilRecency.swift`（新しい） | 窓の触れの見張り（凍結の `InkTouchObserver` を窓に置くだけ。`Support/PencilPhone.swift` と同じ形）。Pencil の触れと離れの時刻、指の触れ始めと離れの時刻（`UITouch.timestamp`。2 回目のタップの決め、§3.4）、板の上で離れたタップの候補（くるりを先に作る合図、§3.4）、新しい触れの始まり（見出しの呑む印を消す、§3.3）、押した瞬間の板の沈み。タップの時刻から決まる純粋な値 `PencilRecency.Snapshot` を、`withRelief` の `onTap` と `tapLeavesPage` の包みの両方に同じ物で渡す（第 3 版。§2.1） |
| F | `Views/SurfaceUndoOrder.swift`（新しい） | ↶ ↷ の 1 本の並び（紙・終日の欄・カードの余白の PencilKit の undo と、1.7 の項目の 1 枠を、書いた順に並べる。§3.10） |
| F | `Views/ReliefHit.swift`（新しい） | 当たりとタップの行き先（§3.1・§3.2）。凍結のテストが読む `CalendarRootScreen.tapTarget` はそのまま呼ぶ。項目の層は 1.7 の `ItemHit.target`。点の答えは立体の行き先の時だけ `ReliefTap.leavesPage` が決め、ほかは nil で今の `CalendarRootScreen.leavesPage` へ落とす（§5.2 の 1） |
| F | `Views/CalendarRootScreen.swift` | **新しい行だけ**: カードの状態、`onBarTap` の閉包の中身、`pressMode(covered:)` にカード（:4185-4189 の呼び出しの引数の式）、2 つのキャンバスの `.withEvents(…)` と `.withItems(itemCanvas)` の間に `.withRelief(…)` の 1 行ずつ（cd4c72c の :1518・:3487 の `.withItems(itemCanvas)` の前。1.7 の `ItemWiringTests` が `.withItems(itemCanvas) .id(…)` の並びを読むため。§2.1・§5.2 の 22・0r-66）。`pressMode(covered:)` は cd4c72c では :4249。立体の行き先（点の答えとタップ）は `withRelief` の中で決め、`handleTap` と `tapLeavesPage:` の閉包の字は替えない（第 2 版の「`handleTap` の頭の行・閉包の中身（:1458-1460）」をやめた。§5.2 の 1）。**読まれている行（`openEdit(eventId:)` の塊、`openCreate`・`handleSubmit` の字、`.sheet(item: $editor, …)` ほか）は 1 字も替えない**（§5.2）。第 4 版の直しの継ぎの新しい行（まとめ）: `@StateObject private var reliefLive = ReliefCardLive()`、`StickyHeaderView(…)` の閉じ括弧の次の `.reliefDateFrames { … }`、`AllDayBandView(…)` の閉じ括弧の次の `.reliefSpoken(open: { openEdit(eventId: $0) }, content: { reliefOpenBar($0) })`、`appear()` の `mediaAppear()` の次の `reliefAppear()`、`eraseAllInk()` の `itemDrag.discardUndo() // 1.7: the item's too` の次の `reliefErased()`、`chooseAccount(_:)` の最後の `reliefAccountAnswered(choice)`、`itemAppear()` の `itemDrag.onEffect = …` の次の `reliefItemAppear()`（直し 2）、`arranged` の `paletteState` の重ねの後の `.overlay { reliefCardLayer }`、`.background(itemObservers())` の後の `.background(reliefObservers())`、画面のトーストの `.id(toast.id)` の次の `.opacity(flipCard.isShown ? 0 : 1)`（直し 2）。`StickyHeaderView` の `onDayTap` の閉包の中身（`headerSwipe.dateTapPasses()` の時だけ日のページへ）は、今ある行の中身を替えた物。1.8 の塊（`extension CalendarRootScreen` の relief の節）の中は 1.8 の行なので替えてよい。**画面に `.onChange(of: scenePhase)` を足さない**（凍結の `EventFetchWiringTests` が 3 つと数える。アプリの境目は `ReliefCardLive.followBoundaries` が通知で聞く） |
| まとめ（リード） | `Views/Card/ReliefCardGlue.swift`・`Views/ReliefScreenGlue.swift`（新しい。第 4 版の直し） | 継ぎ（§2.1 の末尾）: F の枠に D のカード（`.hosted`）と M の余白を出す `ReliefCardContent`、カードが開いている間に替わる値の `ReliefCardLive`（画面の `@StateObject`。道具・「指でも書く」・閲覧専用・予定の読み直し・開いている余白・アプリの境目）、見出しと帯の新しい値を呼び出しの後の新しい行で渡す `reliefDateFrames`・`reliefSpoken`（§5.2 の 9・12・15）。直し 2 で足した物: 予定が新しい id になった時の結び（`ReliefCardLive.successor`・`follow`・`current`）、↶ ↷ の本の持ち主（`ReliefCardLive.undoBook`）と余白の上のボタン `ReliefCardUndoButtons`、開いていないページの札の直し `ReliefLabelPage`、元のページの決め `ReliefSourcePage`、多くの日を 1 回で答える `ReliefDayMap.every`、余白の鍵を 1 つにする `EventCardFacts.marginIdentity` |
| まとめ（B のファイル） | `Span/SpanSession.swift` の `PageSlot`（第 4 版の直し） | `@MainActor static var didWrite: ((InkPage) -> Void)?` と、`persist` の書けた後の 1 行 `didWrite?(out)`。1 ページの道・窓のページ・カードの余白の保存は全部 `PageSlot.persist` を通るので、日の表（`ReliefDayIndex.pageSaved`）へはここから 1 つの道で届く（§3.12）。凍結の `SyncEngine` は替えない |
| M | `Calendar/EventCardKeys.swift`（新しい。第 5 版） | 別の日へ動かした予定の余白を、前後 1,400 日の予定から主スレッドの外で探す（§3.10） |
| D | `Views/Card/CardPlace.swift`（新しい。第 5 版） | 場所の座標・通信の戻り・地図を聞く時（§3.7） |
| Y | `Paper/DayAccessibility.swift`（新しい） | 日の要素（§3.15）と、キャンバスの上の透明な入れ物 `SpokenPaperView`。`Views/PaperItemCanvas.swift` は、`DayAccessibility.onPaper` へ渡す 2 行だけ足した（写真の手順では 1.7 のまま。§5.2 の 22）。**`Paper/EventAccessibility.swift` は替えない** |
| S | `Support/ScreenshotMode.swift` | `--screenshot-relief on\|off`・`--screenshot-card`・`--screenshot-band-ink`・`--screenshot-band-restore`（§3.14）。`Sheet` の 11 の場合は替えない（F-4） |
| S | `Persistence/ReliefChoice.swift`（新しい）・`Views/ReliefSettingsSection.swift`（新しい）・`Views/SettingsScreen.swift`（新しい行だけ） | 設定「立体のマス」と「以前の終日欄の手書きを戻す」の入口（§3.14・§3.11） |
| F | `Views/ReliefTip.swift`（新しい） | 一度だけの教え（TipKit、§3.16 の 11）: `ReliefTip`（言葉）、`ReliefTipGuide`（いつ出すか）、`ReliefTipCard`（紙の下の端の小さな面）。写真の手順と UI テストでは出さない |
| F・まとめ | `Views/Card/SlabTurn.swift`（新しい。直し 3） | 回る板の絵 `SlabPicture`（面・左の側面・回る時の陰）と、面を一度走る光 `SlabLight`（§3.4） |
| F・まとめ | `Views/ReliefBounce.swift`（新しい。直し 3） | 書いて厚くなった板の弾み: どの板が・いつ（`ReliefRise`、純粋な決め）と、窓の触れから時を見る `ReliefBouncer`（§3.12） |
| F | `Views/ReliefSink.swift`（新しい。役 L） | 指が板に触れた時の沈み（§3.4）。決めの純粋な部分と、写しを 0.985 倍にする見た目 |
| F・D | `Views/Card/CardHeadings.swift`（新しい。役 L） | `.hosted` のカードの中の見出しの場所を枠へ伝え、読んでいる節の題を枠の見出しの列の下に残す `CardHeadingStrip`（§3.7） |
| D・まとめ | `Views/Card/CardLook.swift`（新しい） | カードの中の色と形の 1 つの置き場（字・押せる字・赤・札・行の面・静かなボタン・灯り。§3.13）。`ReliefPalette` の値だけを読む |
| N | `Views/Card/CardOtherPages.swift`（新しい） | 予定のカードの、開いていない方のページを裏で読む `CardPageReader` と、入れる時に読んでいる所を動かさない `CardAnchor`（§3.9） |
| P・まとめ | `Views/ReliefHeading.swift`（新しい） | 月の曜日の行・年と週と日の見出しの、立体の時の色と板（§3.13） |
| S | `Views/ReliefStyleGlue.swift`（新しい） | 紙・帯・見出しに渡す 1 つの値を作る `ReliefPaperBook`（画面の `@StateObject`）と `ReliefStyleMaker`、`inRelief(_:)`。オフの時は何も読まずに nil。線を 1 本足した時は、変わったページだけを読み直す（`ReliefReads`。直し 3）。手書きだけで段が上がった板を `onRise` で知らせる |
| S | `Support/ScreenshotRelief.swift`（新しい） | 立体の引数の値（`ReliefShot`・`CardShot`）と見本（`reliefPages`・`bandInkPage`・`cardExtra`・`ReliefDayIndex.shot`） |
| S | `Calendar/EventStoreModel.swift`・`Views/ReliefDayIndex.swift`（新しい行と 1 行ずつの替え） | 年のページで開いた日のカードの予定 `eventsForCard(on:)`、予定のカードの別のページの予定 `eventsForCard(from:to:)`（次の読み直しまで覚える。直し 3）、写真の手順では見本だけを読む日の表 |
| まとめ（リード） | `Views/CalendarRootScreen.swift` の直し 3 までの新しい行 | `reliefPaper`、`.inRelief(…)` 2 か所、`showReliefShot`、`reliefSinks`、`reliefPageEvents`・`reliefShownEvents`・`reliefShownPages`、`reliefToolTakesFingers`、`reliefPlace(of:in:)`、`card.level`、`reliefPaper.onRise`、`card.bouncer`、`card.onPaper`、`pencilRecency.onChange`、教えの 4 行（`reliefTip`・`ReliefTipCard`・`reliefOfferTip()`・`reliefTipMayShow`） |
| F | `Views/ReliefCanvas.swift`（新しい） | `InkCanvasView.withRelief(_:)` と純粋な合成 `ReliefRouting`（1.7 の `Views/PaperItemCanvas.swift` の `withItems`・`PaperItemRouting` と同じ形。`withEvents` と `withItems` の間につなぐ）。R8-1 の 4 つのプロパティ（`paperRelief`・`reliefSlabAt`・`reliefLiftMode`・`onReliefLift`）に、**この中で構造体に**値を入れ（画面の 2 つの `InkCanvasView(` の呼び出しの引数にしない。RF-49・L295 の 9）、`tapLeavesPage`・`onTap`・`eventSpoken`・`makeEventElements` を包む（§2.1・0r-66）。`ReliefCanvasWiring` は、閲覧専用の間と「指でも書く」オンの間は `reliefLiftMode` に `.off` を渡す（L295 の 5・0r-73） |
| C | `project.yml`（:23 の版、`info.properties` に `CADisableMinimumFrameDurationOnPhone: true` を D0 で足す。0r-61） | §6 |
| Z | `Tests/TegakiCalendarTests/ReliefLiftTests.swift`・`ReliefDefaultPixelsDeskTests.swift`（新しい。済み） | §5.4（机の行は P の `ReliefDefaultPixelsTests` とぶつからないよう別のクラス。まとめで P のクラスに入れてもよい） |
| F・D・K・Y・B・M・U | `Tests/TegakiCalendarTests/*`（新しいクラス）・`TegakiKit/Tests/LayoutTests/Relief*Tests.swift`・`TegakiKit/Tests/InkModelTests/`（`DayContentsReliefTests`・`ReliefDayTableTests`）・`Tests/TegakiCalendarUITests/ReliefCardUITests.swift`・`BandInkUITests.swift`（新しい） | §5.4・§5.5 |
| G・C | `TegakiKit/Tests/Fixtures/compat-relief/`（新しい fixture と `MANIFEST`）・KitChecks の書き出しの口 `--write-compat-relief`・`tools/span-compat/`（Probe の期待の表、`Real123LedgerTests`・`Real13LedgerTests` の新しいフォルダ）・`tools/span/FIXTURES_1_8.sha256`（D1）・`tools/compat10/DATA_1_1.sha256`（2 行の値。1 行目と 19 行目） | §4・§5.1・§5.4 の互換 |
| C | `.github/workflows/build.yml`・`duo.yml`・`ja-baseline.yml`・`store-shots.yml`、`tools/ci/relief-shots.sh`・`tools/ci/relief-ui-ipad.sh`（新しい）、`tools/span/TESTS_1_7.sha256`、`tools/l10n/ja-baseline-ref-1.8.txt`、`docs/ci/BUILD_YML_NOTES.md` | §6 |
| A・X・R・W | `tools/l10n/source/*.json`（新しいキー）、`docs/store/*/whatsnew.txt`（16）、`docs/store/review-note.txt`、`docs/i18n/REVIEW.md`、`docs/SUPPORT.md`・`docs/SUPPORT.en.md`、`docs/PRIVACY.md`・`docs/PRIVACY.en.md` | §7 |
| リード | `docs/R1_8.md`（記録）・この契約・`docs/M7_PLAN.md`、確認ページ、Connect、本人への知らせ | — |

**替えないファイル**（触れたら見直しで戻す）: 付け替えの済んだ凍結の 2 つのファイル `Ink/InkCanvasView.swift`・`TegakiKit/Sources/InkModel/SpanGuard.swift` と `DATA_1_1` の 1 行目・19 行目（L295 の 1。どの役も 2 回目は替えない。凍結のテストが落ちたら新しいコードが誤り）、`tools/span/*.sha256`・`TegakiKit/Tests/Compat10/FROZEN.sha256` の全部の行と、そこに挙がった全部のファイル、凍結の表 `tools/compat10/DATA_1_1.sha256` の 20 行のうち 1 行目と 19 行目のほか 18 ファイル（`InkLedger`・`InkOverlayView`・`InkSnapshot`・`InkTools`・`InkTouchObserver`・`InkTrace`・`PencilInteraction`・`InkPageStore`・`InkPageRecord`・`SyncEngine`・`BandMigration`・`InkImport`・`InkPage`・`InkPageCodec`・`InkStroke`・`JSONValue`・`SpanComposer`・`WebImport`）、`Paper/EventAccessibility.swift`、`Ink/EventPress.swift` の `EventSpokenAction`・`SelectionPart`・`EventHit.Kind` の 1.7 までの case、`Views/EventDragController.swift` のメニュー（`[.open, .duplicate, .delete]`）、`Calendar/EventMoveRules.swift` の `EventFacts`、1.7 の `Media`・`MediaSync` のレコードの形、凍結のテスト全部。

**役の間の継ぎ目で、第 4 版でまだ形を決めていない物**（L295 の 10 の手元の作りで役が決め、まとめ `r18-w-int2` の時にリードが記録に書き、次の版でこの §2.1 に入れる）。**第 4 版の直しで決めた**: §2.1 の末尾「継ぎ目の形（第 4 版の直し）」。下は元の字:
- F の `FlipCardHost` が D の `DayCardView`・`EventCardView` と M の `CardMarginCanvas` を出す形。F は中身を知らずに出せる形（プロトコルか閉包）で枠を作り、D のカードは値だけを受ける形で作る（§2.1 の値の形を替えない）。まとめで足すのは「つなぎ」の commit だけ。
- M の余白の ↶ ↷ を F の `SurfaceUndoOrder` の 1 本の並びに入れる形（M が要る最小のプロトコル）。
- どちらも、§3.4〜§3.10 のふるまいと §5.4 のテストの名前は替えない。

### 2.1 接点（Swift の形。名前は D1 で役が替えてよいが、形と意味は替えない）

```swift
// TegakiKit/Sources/Layout/ReliefGesture.swift — 数は §3.3 の表。仮の数は確かめ表で決める（0r-8）
public enum ReliefNumbers {
    public static let armDelay: TimeInterval = 0.25          // T_arm（仮）
    public static let startDistance: CGFloat = 10             // 上への始まり
    public static let earlyFailDistance: CGFloat = 6          // armDelay より前に動いたら止めて上へを捨てる（下・横・上のどれでも。紙の巻きを待たせない）。RP-1
    public static let postArmFailDistance: CGFloat = 10       // armDelay の後、下か横へこれだけ動いたら捨てる（earlyFailDistance と別の数。1 つにして 6 にすると止めてから上が壊れた。RP-1）
    public static let verticalRatio: CGFloat = 1.5            // 縦 ≧ 横 × 1.5
    public static let flipDistance: CGFloat = 44              // 裏返る（仮）
    public static let flipShortDistance: CGFloat = 22         // 速い時
    public static let flipVelocity: CGFloat = 500             // pt/s
    public static let headerUpDistance: CGFloat = 22          // 見出しを上へ（待ち無し、縦 ≧ 横）
    public static let headerFailDistance: CGFloat = 10        // 見出しを上へ: 認める前に下へ、または横へ（横 ＞ 上）これだけ動いたら失敗。RP-5 の形（第 3 版の直し）
    public static let dismissHeader: CGFloat = 60             // カードの見出しを下へ（仮）
    public static let dismissVelocity: CGFloat = 500
    public static let dismissContent: CGFloat = 90            // 一番上で中を下へ（仮）
    public static let swipeDistance: CGFloat = 70             // 横へ（仮）
    public static let swipeShortDistance: CGFloat = 40
    public static let swipeVelocity: CGFloat = 400
    public static let swipeRatio: CGFloat = 2                 // 横 ＞ 縦 × 2
    public static let swipeStartWithin: TimeInterval = 0.4
    public static let screenEdge: CGFloat = 16
    public static let pencilQuiet: TimeInterval = 0.5         // Pencil の後、開くタップを受けない時間
    public static let liftPencilQuiet: TimeInterval = 1.5     // Pencil が触れている間とこの間、止めて上へを始めない
    public static let holdNoOpen: TimeInterval = 0.25         // この長さ以上止めた指を、足りない動きで離しても開かない（タップでない）
    public static let secondTapWithin: TimeInterval = 0.3     // 1 回目の指が離れた時刻から次の触れの始まりまで（UITouch の時刻）。この内なら 2 回目のタップ（その日のページ）。凍結のダブルタップの待ちに合わせた仮の数（D1 で測る。L289）
    public static let smallScreenDateTarget: CGFloat = 44     // 小さい画面の月の日付の字の当たり（日付の数字を真ん中に、マスの中に収める）
}

public enum StopUpPhase: Equatable { case idle, waiting, armed, tilting(progress: CGFloat), failed, settled, flipped }   // settled: 止めて離した・戻した（開かない）
public struct StopUpTracker: Equatable {          // 純粋。認識器（Ink/ReliefLift.swift の ReliefLiftTracker）が触れの時刻と点を渡す（第 4 版で K の形に合わせた）
    public private(set) var phase: StopUpPhase; public private(set) var downTime: TimeInterval
    public mutating func down(at: CGPoint, time: TimeInterval, pencilDown: Bool, sincePencilUp: TimeInterval?)   // Pencil の間・1.5 秒の間は .failed
    public mutating func timeReached(_ time: TimeInterval) -> StopUpPhase    // 待っている指が armDelay に来た → .armed（move も先に呼ぶ）
    public mutating func move(to: CGPoint, time: TimeInterval) -> StopUpPhase   // armDelay より前は earlyFailDistance、後は下・横へ postArmFailDistance で .failed
    public mutating func up(at: CGPoint, velocity: CGVector, time: TimeInterval) -> StopUpPhase
    public mutating func pressTimeReached() -> StopUpPhase   // 1.5 の長押しの時間に来た → 待ち・掴みは .failed（長押しへ譲る）
    public mutating func cancel() -> StopUpPhase              // 2 本目・Pencil・手のひら: 傾きは .settled、その前は .failed
}
public enum HeaderSwipe {                         // 純粋。窓の認識器（Views/HeaderSwipeUp.swift）が使う
    public static func receives(point: CGPoint, dateFrames: [CGRect]) -> Bool          // 見出しの日付の枠の中だけ
    public static func recognized(translation: CGVector) -> Bool                       // 上へ headerUpDistance 以上・縦 ≧ 横
    public static func fails(translation: CGVector) -> Bool                            // 認める前: 下へ headerFailDistance、または横へ headerFailDistance で横 ＞ 上（RP-5 の形）
}
public struct HeaderSwallow: Equatable {          // 純粋。擦りを認めた触れの見出しのボタンのタップを 1 回だけ呑む（時計で決めない。L289）
    public mutating func touchBegan()             // 窓の新しい触れの始まり（どの所でも。PencilRecency が知らせる）: 印を消す
    public mutating func recognized()             // 擦りを認めた: 印を立てる
    public mutating func tapArrived() -> Bool     // 印があれば true（呑む）で、印を消す。無ければ false（今どおりその日のページ）
}
public enum CardGesture {
    public static func dismiss(fromHeader translation: CGVector, velocity: CGVector) -> Bool
    public static func dismiss(fromContentAtTop translation: CGVector) -> Bool
    public static func swipe(translation: CGVector, velocity: CGVector, startedAfter: TimeInterval,
                             startX: CGFloat, screenWidth: CGFloat) -> CardStep?   // .next / .previous / nil
}

// TegakiKit/Sources/Layout/CardPageKey.swift
public enum CardPageKey {
    public static func bandWeek(firstDay: DayKey) -> String            // "wa-YYYY-MM-DD"（週の終日の欄。凍結の KitChecks が「書く形でない」と見る `wb-` は使わない）
    public static func bandDay(_ day: DayKey) -> String                // "da-YYYY-MM-DD"（日の終日の欄。同じ理由で `db-` は使わない）
    public static func dayCard(_ day: DayKey) -> String                // "dc-YYYY-MM-DD"
    public static func seriesId(_ externalId: String) -> String       // 末尾の "/RID=<数字>" を 1 回だけ切った系列の外の id（末尾に固定。途中の /RID= と数字でない後ろは切らない。L289）
    public static func occurrenceDay(_ occurrenceDate: Date, timeZone: TimeZone?, allDay: Bool,
                                     deviceTimeZone: TimeZone) -> DayKey   // 予定の時間帯で読む。終日と時間帯の無い予定（浮動）は端末の今の時間帯で（§3.10）
    public static func eventCard(seriesExternalId: String, occurrenceDay: DayKey?) -> String   // "ec-" + sha256 の頭 32 字（小文字）。日があれば sha256(系列の外の id + "\n" + "YYYY-MM-DD")、nil なら sha256(外の id)
    public static func eventCard(externalId: String, occurrenceDate: Date, timeZone: TimeZone?, allDay: Bool,
                                 repeats: Bool, isSaved: Bool, deviceTimeZone: TimeZone) -> String?
        // repeats（hasRecurrenceRules か isDetached）なら seriesId と回の日、でなければ外の id だけ（日を足さない。第 3 版の直し）。
        // 保存の済んでいない予定と空の id は nil（§3.10）
    public static func kind(of pageId: String) -> Kind?                // .bandWeek / .bandDay / .dayCard / .eventCard
}

// TegakiKit/Sources/Layout/ReliefPalette.swift
public struct EventTint: Equatable { public let face: String; public let text: String; public let edge: String }
public enum ReliefPalette {
    public static func tint(eventHex: String, past: Bool, increasedContrast: Bool) -> EventTint
    public static func contrastRatio(_ a: String, _ b: String) -> Double
}

// Ink/ReliefLift.swift — 役 Z（済み。1efc26f・209e740）。役どうしで使う型（L295 の 9・0r-81）
enum ReliefLiftMode: Equatable { case off, on }   // 画面が決める（ReliefCanvasWiring.liftMode）。キャンバスも自分で off にする（R8-5）
struct ReliefSlab: Equatable {                    // 点の下の板。画面の reliefSlabAt(紙の点 lu, 倍率) が答える。nil なら認識器は触れた時に失敗
    enum Kind: Equatable { case event(String); case day(DayKey, pressed: String?) }   // 週・日の時刻の予定の箱 / 月・年の中身のある日（押した予定の id）
    var kind: Kind
    var paperRect: CGRect                         // 板の面（紙の lu。横つなぎの道は窓の lu）
}
enum ReliefLiftEvent: Equatable {                 // .armed の後には終わりがちょうど 1 つ（.flipped・.settled・.cancelled）。.tilted はその間だけ
    case armed(ReliefSlab), tilted(ReliefSlab, progress: CGFloat), flipped(ReliefSlab), settled(ReliefSlab), cancelled(Cancel)
    enum Cancel: Equatable { case moved, pressTime, secondFinger, pencil, palm, refused, inactive, sheet, tool, window }
}
struct ReliefLiftTracker {                        // 認識器の中の純粋な状態（Kit の StopUpTracker を包む）
    static let liftOffStill: CGFloat = 0.5        // 離した点が最後の点からこれより近ければ、最後の動きの速さを残す（仮。L295 の 7）
    static let restBeforeLift: TimeInterval = 0.05   // 最後の動きからこれより長く止まって離したら、速さは 0（仮。L295 の 7）
    // 押しの時間 pressDuration は既定 EventPress.duration（0.5 秒、「指でも書く」オフ）。触れの時刻でも見る（§3.3。L295 の 6）
}
enum ReliefLift {                                 // キャンバスの決まり
    static func paperWaits(_ other: UIGestureRecognizer, lift: UIGestureRecognizer) -> Bool   // 紙の pan だけが待つ
    static func together(_ a: UIGestureRecognizer, _ b: UIGestureRecognizer, lift: UIGestureRecognizer,
                         alongside: [UIGestureRecognizer], canvas: PKCanvasView?) -> Bool?   // R8-6。止めて上へを含まない組は nil
    static let desk: UIColor                      // R8-10。明るい時 ReliefPalette.deskLight #ecebe6、暗い時 deskDark #1c1c1b
    static func deskColor(_ relief: ReliefStyle?) -> UIColor   // nil なら今の InkCanvasContainerView.deskColor
}

// Views/ReliefHit.swift — 当たり。凍結のテストが答えを見る `CalendarRootScreen.tapTarget` は中でそのまま呼ぶ
enum ReliefTarget: Equatable {
    case event(String)                       // 週・日の箱、週・日の帯のバー（id）→ 予定のカード
    case item(String)                        // 1.7 の写真・PDF・札（id。`ItemHit.target` の答え）→ 1.7 の開く
    case dateLabel(DayKey)                   // 日付の字の枠（1.0 の枠、小さい画面の月は 44 pt）・年の溝の数字 → その日のページ（今どおり）
    case daySlab(DayKey, pressed: String?)   // 中身のある日の板・「+n件」・月の棒とチップ・年のチップ（押した予定の id。
                                             //   何日もまたぐ棒は押した点の下のマスの日）→ 日のカード
    case quiet                               // Pencil の後 0.5 秒・0.25 秒以上止めた指: 何も開かない
    case paper
}
enum ReliefTap {
    static func target(layout: any PageLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool,
                       currentMonth: Int, event: EventHit?, placed: [ItemHit.Placed], days: ReliefDayMap,
                       selecting: Bool, recency: PencilRecency.Snapshot) -> ReliefTarget
    //   withRelief は 1.7 の withItems の内側なので、項目のタップと項目を選んでいる間のタップは withItems が先に受け、ここに来ない。
    //   項目の層（1.7 の ItemHit.target(point:event:placed:)）は表のテストと守りのため。event は予定の側の答え（withItems の前の eventAt）で、
    //   EventHit.Kind.item は予定と見ない。placed は 1.7 の PaperItemDragController.placements()（窓の全部のページ）。
    //   selecting（予定か項目を選んでいる間）は event・daySlab を出さず paper（1.7 の「選びを外すだけ」を保つ。C17 R2・R3）
    /// 立体の行き先（event・daySlab）は true、quiet は false、ほか（item・dateLabel・paper）は nil
    /// （nil の時は画面の tapLeavesPage: の閉包 → 今の CalendarRootScreen.leavesPage へ落とす。項目の答えは外側の withItems の ItemHit.leavesPage が先）
    static func leavesPage(_ target: ReliefTarget) -> Bool?
}

// Views/ReliefCanvas.swift — 1.7 の withItems と同じ形。画面は .withEvents(…) → .withRelief(…) → .withItems(itemCanvas) → .id(…) の順につなぐ（第 3 版の直し）
struct ReliefCanvasWiring {
    var paperRelief: ReliefStyle?                              // R8-1 の新しいプロパティへ（4 つとも withRelief の中で構造体に入れる。呼び出しの引数にしない。RF-49）
    var slabAt: (CGPoint, CGFloat) -> ReliefSlab?
    var liftMode: ReliefLiftMode                               // .on は「指でも書く」オフで、閲覧専用でなく、カード・シートが紙を覆わず、項目を選んでいない時だけ。
                                                               //   閲覧専用の間と「指でも書く」オンの間は .off（キャンバスは閲覧専用を見ない。L295 の 5・0r-73）
    var onLift: (ReliefLiftEvent) -> Void
    var target: (CGPoint, CGFloat) -> ReliefTarget            // 画面が ReliefTap.target を同じ PencilRecency.Snapshot で包んだ物
    var open: (ReliefTarget) -> Bool                           // event・daySlab ならカードを開いて true、quiet なら何もせず true、ほかは false
    var daySpoken: [EventSpokenItem]                           // 日の要素（id day:YYYY-MM-DD、§3.15）
}
extension InkCanvasView {
    func withRelief(_ wiring: ReliefCanvasWiring) -> InkCanvasView
    // tapLeavesPage: ReliefTap.leavesPage(target) ?? 画面の閉包。onTap: open(target) が true ならそこで終わり、偽なら画面の onTap（1.5 の withEvents の合成を含む）。
    // eventSpoken: 日を先に（月・年のマスの順、§3.15。外側の withItems が後ろに項目を足す）。makeEventElements: day: の物を日の要素に、ほかを画面へ（item: の物は外側の withItems が先に分ける）
}

// Paper — 既定 nil が今の絵。日・予定の鍵で持つので、横つなぎの窓の全部のページに同じ値を渡せる
struct ReliefStyle: Equatable {                  // Paper/ReliefStyle.swift。Z が最小の形（上の 4 つ）を作り、P が引き取って広げる（L295 の 9）
    var increasedContrast = false; var reduceTransparency = false
    var now: Date?                              // 週・日だけ（今の線・過ぎた予定・今の予定の輪）。月・年は nil（毎分の描き直しを起こさない）
    var dayLevels: [DayKey: ReliefLevel] = [:]  // 月・年の日の板（日の点から。§3.12）
    var eventRelief: [String: EventRelief] = [:]      // 週・日の予定の段・過ぎた・今（予定の id）。P が足す（dayLevels の後、既定値つき）
    var yearSummaries: [DayKey: YearDaySummary] = [:] // 年の時刻の予定のまとめ（数・色 3 つ）。P が足す（同じ）
}
```

- `PaperView` は `var relief: ReliefStyle?`（既定 nil）を持ち、`span`・`memoPaper` と同じく替わった時だけ 1 回描き直す（Z が a85ab6b で新しい行だけで足した: `didSet` で `relief != oldValue` の時だけ `setNeedsDisplay()`【事実: `Paper/PaperView.swift:222-226`】。P が引き取る。値は日・予定の鍵の表なので、横つなぎの窓では同じ値を窓の全部のページの紙が自分の日・予定の分だけ読む。キャンバスが窓の紙を `paperSpan(for:focus:)` で layout から作り直しても、`relief` は `PaperView` の別のプロパティなので残る）。**`init` で設定を読まない**（1.4.2 の `memoPaper` は `init` で `MemoPaperStyle.current` を読む【事実: `Paper/PaperView.swift:227`】が、`relief` の利用者の既定はオンなので、同じ形で読むと、アプリの中で走る凍結の画素のテスト（`PaperViewTests` ほか。`displayRequestCount` で描き直しの回数も数える）の絵が替わる）。値を入れるのはキャンバス（R8-2）だけ。PDF は自分の `PaperView` を作るので nil のまま（平ら）。
- **閲覧専用と「指でも書く」**（第 4 版。L295 の 5・0r-73）: 凍結のキャンバスは閲覧専用（`readOnly`）を見ない（R8-5 は 2 回目に替えない）。画面（役 F の `ReliefCanvasWiring`）が、閲覧専用の間と「指でも書く」オンの間は `liftMode` に `.off` を渡す。F の `ReliefWiringTests` がこの 2 つを縛る。Z の `ReliefLiftTests` の行（キャンバスだけの答えで、閲覧専用でもオン）は残す（キャンバスの答えとしては正しい）。閲覧専用でもタップでカードを開く・見るはできる（§3.5）。
- `AllDayBandView` の `layer: BandLayer = .all`。`.all` は今の 1 枚（凍結の `PaperSpanTests` の 1.2.3 の写しと画素で同じ）。2 枚目のキャンバスを出す時だけ、画面が `.columns`（列の色と曜日の地）→ `.bars`（バー）→ 帯のキャンバスの順に重ねる（バーの押しと長押しはキャンバスが受けて渡す。第 5 版。§3.11）。
- **キャンバスへのつなぎは `withRelief`**（第 3 版で直した。0r-66）: 凍結の `ZoomFitWiringTests`（`TESTS_1_4_1` の 12 行目）は、`InkCanvasView` の 2 つの呼び出しが `zoomResetTrigger: zoomResetTrigger, initialFit: currentFit, onZoomFitChange: { fit in guard !ScreenshotMode.isActive else { return } AppSettings.setZoomFit(fit, for: kind) } )` で終わる事を、注を除き空白を詰めた字で 2 回と数える【事実: `ZoomFitWiringTests.swift:258-260`（ff7e723 ＝ 0405944 と同じテスト）。`CalendarRootScreen.swift` の `withEvents` の注も同じ理由を書いている】。第 2 版の R8-1 の「2 つの呼び出しの最後に足す」はこの数えを壊す。1.5 の `withEvents`（`CalendarRootScreen.swift` の `extension InkCanvasView`）と 1.7 の `withItems`（`Views/PaperItemCanvas.swift:105`、c963681）は、この縛りのため呼び出しの後ろにつなぐ形を取った。1.8 も同じく、R8-1 のプロパティは `InkCanvasView` に宣言だけし（既定値つき）、値は `Views/ReliefCanvas.swift` の `withRelief(_:)` で `.withEvents(…)` と `.withItems(itemCanvas)` の間に入れる（第 3 版の直し。1.7 の `ItemWiringTests`（cd4c72c。`TESTS_1_7` で凍結になる）が `.withItems(itemCanvas) .id(canvasIdentity)`・`.withItems(itemCanvas) .id(span.id)` の並びと、`.withEvents(` が 2 回・`.withItems(itemCanvas)` が 2 回である事を、注を除き空白を詰めた字で読む【事実: `ItemWiringTests.swift:39-50`】ので、`.withItems(itemCanvas)` と `.id(…)` の間には置けない。§5.2 の 22）。`PaperItemCanvas.swift` は、`DayAccessibility.onPaper` へ渡す 2 行だけ足した（写真の手順では 1.7 のまま。1.7 の字は替えない。`ItemWiringTests` は替えずに通る。第 5 版）。`withEvents` の字を読むテストは、0405944 では無く【事実: `/usr/bin/grep -rln withEvents Tests` が 0 件、r17-plan】、1.7 の `ItemWiringTests` が数を読むだけ。
- **立体の答えの順**（第 3 版の直しで替えた。0r-67）: `withRelief` は 1.5 の `withEvents` の外、1.7 の `withItems` の内側。だから、1.7 の `withItems` が先に項目を決め（項目のタップ、項目を選んでいる間の選び外し、予定を押した時の項目の選び外し。1.7 の R1〜R3）、項目でない時だけ `withRelief` が立体の行き先（予定のカード・日のカード・何も開かない）を決め、立体の行き先でない時（日付の字・紙）は nil で画面の閉包へ落ちる【事実: `withItems` の合成は cd4c72c の `Views/PaperItemCanvas.swift:105` から】。1.7 の項目のタップ・選び・メニューは替わらない。予定を選んでいる間は立体の行き先を出さない（`selecting`）。点の答え（`tapLeavesPage`）とタップ（`onTap`）は同じ `PencilRecency.Snapshot` から作った同じ `ReliefTarget` で決める。読み上げの並びは日 → 予定 → 項目（`withItems` が後ろに項目を足す。§3.15 の順のまま）。第 3 版の「1.7 の合成の外側で先に決める」はやめた（`withItems` の後に置くと 1.7 の `ItemWiringTests` が落ちる）。

#### 継ぎ目の形（第 4 版の直し。まとめ `r18-w-int2`。名前はコードの物）

```swift
// F — Views/Card/FlipCardHost.swift: 枠は中身を知らずに出す（閉包）。枠が見出しの列と縦の巻きを持つ。
final class FlipCardController: ObservableObject {
    var content: (ReliefCardSubject, ReliefCardActions) -> AnyView   // 顔を作るたびに呼ぶ（送り・戻る・読み直しも新しい顔）
    var onScroll: ((CardScrollPosition) -> Void)?                     // 枠の巻きの場所（予定のカードの読んだ割合の帯）
    var uptime: () -> TimeInterval                                    // 先に作った顔の新しさ（FlipPrebuild.keepFor）
    func setMargin(_ canvas: UIView, fingerWrites: Bool)              // 余白の PKCanvasView を枠の CardScrollView へ
    func marginGone(_ canvas: UIView)                                 // 同じ物の時だけ忘れる
    func setFingerWrites(_ on: Bool)                                  // 「指でも書く」
    func liftArmed(_ subject: ReliefCardSubject, at rect: CGRect?)    // 止めて上へ: 浮く（顔を作り始める）
    func liftTilted(_ progress: CGFloat); func liftEnded(springs: Bool)   // 傾く・座る（裏返る時は open がそのまま続ける）
    func rename(event: String, to: String); func keep(where: (ReliefCardSubject) -> Bool); func restep(_ steps: [ReliefCardSubject])
    func glow(_ rect: CGRect)                                         // 窓の四角を一度光らせる（カードの無い時）
    var onUndo: () -> Void; var onRedo: () -> Void                    // ⌘Z・⇧⌘Z（カードの間）
}
struct ReliefCardActions {
    var openEvent: (String) -> Void; var back: () -> Void; var close: () -> Void
    var showDay: (DayKey) -> Void; var edit: (String) -> Void
    var duplicate: (String) -> Void              // 1.5 の複製（カードは閉じる。閲覧専用はお知らせだけで閉じない）
    var showSource: (String, DayKey) -> Void     // 元のページ（ページ id、カードの日）
    var goToTime: (DayKey, Int) -> Void          // 日のページのその分へ
    var contentHeight: (CGFloat) -> Void   // 中身が自分の高さを知らせる（枠が巻く）
    var reveal: (CGRect) -> Void           // 中身の中の場所（中身の点、上から）を見えている所の真ん中へ
}
struct CardScrollPosition: Equatable { var offset: CGFloat; var viewport: CGFloat; var content: CGFloat }

// D — Views/Card/DayCardView.swift・EventCardView.swift: 値だけを受け、枠の中では .hosted。
enum CardChromeForm: Equatable { case own, hosted }   // .own は枠の外で使う時の形（今の巻きと見出しの列）
// DayCardView(model:ink:items:imageSource:sampleMap:actions:chrome:margin:)、DayCardActions.reveal: (CGRect) -> Void
// EventCardView(model:nearby:items:imageSource:backTitle:sampleMap:actions:chrome:progress:margin:)
@MainActor final class CardReadProgress: ObservableObject { func update(offset:viewport:content:); var ratio: CGFloat }

// M — Views/Card/CardMarginSession.swift
final class CardMarginModel { var onCanvas: ((PKCanvasView, Bool) -> Void)? }   // 作った時 true、放した時 false

// F — Views/SurfaceUndoOrder.swift: ↶ ↷ の 1 本の並びに入る形（M・P・B・1.7 の枠が登録する）
@MainActor final class SurfaceUndoBook {
    func register(_ surface: UndoSurface, _ handlers: SurfaceUndoHandlers)   // canUndo・canRedo・undo・redo
    func unregister(_ surface: UndoSurface)
    func wrote(on surface: UndoSurface)
}

// まとめ — Views/Card/ReliefCardGlue.swift・Views/ReliefScreenGlue.swift・Span/SpanSession.swift
struct ReliefCardValues { /* 顔を作る時の値: events は閉包（読み直しのため）、facts、weekStart、opener、openPages、near、source、
                             table、imageSource、sync、live、compact、holidayName、now、sampleMap、step、discardMargin、
                             budgetFull: (Int) -> Void、saveFailed: (String) -> Void、blockedInput: () -> Void、
                             items: CardItemActions。openPages と near も閉包（聞いた時の今のページ） */ }
                             // openPages は ScreenPaths.openPages の 1 か所: 紙のページ（横つなぎなら窓の全部）、その後に終日の欄のページ。どちらも保存の前の線を含む（第 5 版）
@MainActor final class ReliefCardLive: ObservableObject {   // 画面の @StateObject
    @Published var tool: CanvasTool; @Published var allowFinger: Bool; @Published var readOnly: Bool
    func eventsChanged()                       // 予定が替わった（編集の保存）: 開いているカードが事実を読み直す
    func pageArrived(_ page: InkPage); func pageRemoved(_ pageId: String)   // iCloud の更新・消去を開いている余白へ
    func saveMargins(); func discardMargins()  // 境目で書く／「全て消す」で捨てる（epoch）
    func followBoundaries(index: ReliefDayIndex, center: NotificationCenter = .default)
    // カードの予定の id（直し 2）: 事実を読んだ時に外の鍵を覚え、id が替わったら 1 つだけ合う新しい id へ
    func current(_ id: String) -> String; func follow(_ old: String, to new: String); func cardClosed()
    func successor(of old: String, among events: [LayoutEvent], cardPageId: (String) -> String?) -> String?
    func itemsChanged()                                 // 開いていないページの札が替わった: カードがページを読み直す
    let undoBook: SurfaceUndoBook                       // ↶ ↷ の 1 本の並びの持ち主
    func registerUndo(_ surface: UndoSurface, owner: AnyObject, _ handlers: SurfaceUndoHandlers)
    func unregisterUndo(_ surface: UndoSurface, owner: AnyObject); func wrote(on surface: UndoSurface); func undo(); func redo()
}
struct ReliefCardContent: View { init(subject: ReliefCardSubject, actions: ReliefCardActions, values: ReliefCardValues) }
extension StickyHeaderView { func reliefDateFrames(_ report: @escaping ([DayKey: CGRect]) -> Void) -> StickyHeaderView }
extension AllDayBandView { func reliefSpoken(open: @escaping (String) -> Void, content: @escaping (String) -> Void) -> AllDayBandView }
extension PageSlot { @MainActor static var didWrite: ((InkPage) -> Void)? }   // 実際は PageSlot の中の宣言
```

- **顔の作り方**: 枠は顔を出すたびに `content` を呼ぶ（送り・「開く ›」・「‹ 12月19日」・読み直し）。だから余白のセッションは顔が現れた時に開き、顔が消えた時に閉じる（書く。アカウントの問いの間と「全て消す」の後は捨てる）。日のカードから予定のカードへ入る時、日のカードの余白は書いて閉じ、戻った時に新しい顔が開き直す。
- **巻きの持ち主**: 枠の `CardScrollView` だけが巻く。中身は `.fixedSize(horizontal: false, vertical: true)` で自分の高さに並べて `contentHeight` で知らせ、枠は `max(見えている高さ, 知らされた高さ)` を巻く。顔を替えた時と閉じた時、枠は余白を忘れる（`scroll.margin = nil`。新しい顔の余白は作られた時に `setMargin` で知らせる）。
- **値の流れ**: 顔を作る時の値は `ReliefCardValues`、開いている間に替わる値（道具・「指でも書く」・閲覧専用・予定の読み直し）は `ReliefCardLive`。画面は 1.8 の塊の `reliefObservers()` で `tool`・`allowFinger`・`readOnly`・`model.revision` を `ReliefCardLive` へ渡す。`openPages` の中身は `ScreenPaths.openPages` の 1 か所で決める: 紙のページ（横つなぎなら窓の全部）、その後に終日の欄のページ。どちらも保存の前の線を含む。カード・日の読み上げが同じ物を読むので、たった今終日の欄に書いた線も日のカードに出る（第 5 版）。
- **日の表**（§3.12）: 画面の `reliefAppear()`（`appear()` の新しい行）が、`ReliefDayIndex.shared` に 1.7 の項目の板を聞かせ（`follow`）、作られていなければ `start()`、`PageSlot.didWrite` で書いた全部のページ、`SyncEngine.onRemoteUpdate`・`onRemoteDelete` を包んで届いた・消えたページを渡す。「全て消す」と「消して始める」の答えで `reset()`。背景へ行く時に `writeNow()`（`ReliefCardLive.followBoundaries`）。板とタップの「中身のある日」は、開いているページを今のセッションから、ほかのページを表から数える（`table.day(_:weekStart:excluding:)`）。

---

## 3. しくみ

### 3.1 ふるまいの表（タップ・擦る・長押し。D78 §2 の R0〜R7 の 1.8 の分）

| # | ページ・所 | 入力 | 1.7 まで | 1.8 |
| --- | --- | --- | --- | --- |
| 1 | 週・日の予定の箱 | 指のタップ | 編集 | **予定のカード** |
| 2 | 週・日の予定の箱 | 指（オフ）で止めて上へ（§3.3） | スクロール | **予定のカード**（指について来る） |
| 3 | 週・日の予定の箱 | 指の長押し（0.5 / 0.7 秒） | 持ち上げ・メニュー（「開く」＝編集） | 同じ（凍結のテストが縛る） |
| 4 | 週・日の終日の帯のバー | 指・マウスのタップ | 編集 | **予定のカード**（帯のキャンバスが受けて `onBarTap` を呼ぶ）。長押しは今のメニュー。Pencil は書く（行 18） |
| 5 | 帯のバー | VoiceOver の活性化 | 編集 | **編集のまま**（読み上げ「題名（予定を編集）」が凍結なので、それに合わせる。新しい操作「この予定の中身」でカード。0r-35） |
| 6 | 月の棒・チップ、年のチップ、「+n件」 | 指のタップ | 月・年の棒とチップは編集、「+n件」はその日のページ | **その日のカード**（`.daySlab(day, pressed:)`）。押した予定の所まで送り一度光らせる（お尋ね 2 のア。「+n件」は光らせない）。何日もまたぐ棒は、押した点の下のマスの日のカード |
| 7 | 月・年の中身のある日のマスの空いた所 | 指のタップ・止めて上へ | 何もしない（点） | **その日のカード** |
| 8 | 月の日付の数字・年の曜日・溝の数字 | 指のタップ | その日のページ | 中身のある日: **1.0 の字の枠だけ**がその日のページ（小さい画面の月は、日付の数字を真ん中にした 44 pt の四角をマスの中に収めた所）、残りは板（7）。年の溝の数字はいつもその日のページ。小さい画面の年の中身のある日はマス全体が板（マスが 44 pt より小さいため。その日のページへは、カードの見出しの「この日のページへ」か 2 回叩く）。中身の無い日: 今の `DateTap` のまま（iPhone の年はマス全体、44 pt。凍結の `SpanRerunUITests` が 3/16 を見る） |
| 9 | 中身の無い日のマスの空いた所 | 指 | 今どおり | 今どおり（板にならない） |
| 10 | 週・日の見出しの日付 | 指・Pencil のタップ | その日のページ | 今どおり（お尋ね 1 のア） |
| 11 | 週・日の見出しの日付 | 指・ポインタで上へ擦る | 何もしない | **その日のカード**（待ち無し、22 pt、縦 ≧ 横。Pencil では起きない。中身の無い日も開く: 見出しは書けない所なので誤りの邪魔が小さく、その日の手書きを集めて見られる） |
| 12 | 写真・PDF・札（1.7） | 指のタップ | 大きく見る・文を直す | 同じ |
| 13 | 写真・PDF・札 | 指（オフ）で止めて上へ | — | それが乗っている板（月なら日の板）を裏返す。板の無い所では何も起きない。項目を選んでいる間は始まらない（1.7 の選んだ物のドラッグが先） |
| 14 | 写真・PDF・札 | 長押しのメニュー | 1.7 の項目（開く・表示するページ・削除） | 1.7 の足し口 `menuExtras` に「この日の中身」（日のカード。`onExtra` で開く）を渡す。`day` の無い項目には出さない |
| 15 | どこでも | ダブルタップ（週・月・年） | その日のページ | 同じ |
| 16 | 紙・板 | Pencil | 書く | 書く（開かない・裏返さない） |
| 17 | 紙・板 | Pencil が触れている間と離して 0.5 秒の間の指のタップ | 今どおり開く | **開かない**（カードを開くタップだけ。日付の字の枠でその日のページへ行くタップは今どおり。0r-7）。止めて上へは、Pencil が触れている間と離して 1.5 秒の間は始まらない |
| 17a | 紙・板 | 指（オフ）を 0.25 秒以上止めて、足りない動きで離す | 今どおり（タップとして来れば開く） | **開かない**（板が元に座る。キャンバスのタップの認識器がその指をタップとして送っても、`PencilRecency` の指の触れ始めの時刻で `.quiet`） |
| 17b | 紙・板 | 「指でも書く」オンの指が、触れた所から 10 pt 以上動いて離れたタップ | 月・年は何もしない（線が残る）。週・日の予定の箱は編集 | **開かない**（書いた線。UIKit は 45 pt までタップとして送る。線は残る。終日の欄の `BandTapRecognizer` と同じ数 `PencilRecencyBook.tapSlop`） |
| 17c | 紙・板・終日の欄 | 「指でも書く」オンの指が線を書いて離してから、1.0 秒の内に打った点（濁点・句点・「い」の 2 画目の短い点） | 月・年は何もしない（点が残る）。週・日の予定の箱とバーは編集 | **開かない**（書いた点。点は残る。§3.2 の「線の後の点」） |
| 18 | 週・日の終日の欄（空いた所も、バーの上も） | Pencil | 何も（帯は書けない。バーの上は編集） | **書く** |
| 18a | 終日の欄（空いた所も、バーの上も） | Pencil が触れている間と、離して 0.5 秒の間に離れた指のタップ・ダブルタップ | 今どおり | **何も開かない**（書いている手の手のひらや指。第 5 版）。バーの長押しのメニューは、Pencil が触れている間と離して 1.5 秒の間は出ない |
| 19 | 終日の欄の列の空いた所 | 指のタップ | 終日の予定を作る | 同じ（2 枚目のキャンバスの指だけのタップで受ける。「指でも書く」オンはその点を消す） |
| 20 | 終日の欄 | 指（オン） | — | 1 本で書く、2 本で縦の巻き |
| 21 | 帯 | Pencil の 2 回のタップ | 日のページ（M4C-15 の例外） | 点が 2 つ（例外は無くなる。D78 §2.8） |

- **「指でも書く」オン**の書ける面（紙・終日の欄）では、止めて上へは無し（上へ向かう線「/」「1」を書いた人の線を消さない）。開くのはタップ（D78 §2.5）。書けない見出しの上へ擦る（11）はオンでも効く。
- **何かを開いたタップの点は消す**（「指でも書く」の時）: 1.8 は予定・日を開くタップにも広げる（1.0.1 からの「編集が開くタップの点は残る」は 1.8 で替わる。0p-4）。広げ方は §5.2 の 1。
  - **カードの後から届く点**（第 6 版。0r-93）: 凍結のキャンバス（`fingerTapped`）が消すのは、タップの時にもう PencilKit から届いている点だけ。日のページはダブルタップを待たないので、いつもタップの方が先に来る。ほかのページでも、端末が忙しいと後になる。その時は、1.7 の「項目を開いたタップの点」と同じ仕組みで（`PaperItemDragController.takeLateDot(at:zoom:)`。0.35 秒ごとに 3 回まで待つ）、届いた点だけを消す。カードはすぐ開き、↶ の段は増えない。その触れの点だけを消し、ほかの点と線は残す。消しゴム・投げなわ・予定の道具の時と、「指でも書く」がオフの時はしない。直す前は、日のページで予定を押すと、いつも点が 1 つ紙に残った【事実: iPhone 17 のシミュレータの実際のタッチ。線の数 3 → 4、直した後は 3 → 3】。
- カードが開いている間、紙の操作は全部止める（幕の下）。1.5 の押しは `pressMode(covered:)` にカードを足して `.off`（`Views/CalendarRootScreen.swift:4185-4189` の呼び出しの式）。止めて上へも `.off`（R8-5）。

### 3.2 当たりの順（`ReliefTap.target`。0r-5）

- 上が勝つ: **予定**（週・日の箱と帯のバー → `.event`。月の棒・チップ、年のチップ → `.daySlab(その日, pressed: id)`）＞ **写真・PDF・札**（1.7 の `ItemHit.target` をそのまま呼ぶ。重なった項目どうしは `t` の新しい方、同じなら `id`）＞ **日付の字の枠**（今の `DateTap` の答えが `.date` の所のうち 1.0 の字の枠。小さい画面の月は 44 pt。年の溝の数字）＞ **中身のある日の板**（月・年。今の答えが `.moreChips`（「+n件」）の所も板 → 日のカード）＞ 紙。描く順（§3.12）と同じなので、見えている物が押せる。
- **Pencil と止めた指**: `PencilRecency.Snapshot`（タップの時刻で決まる値）が「Pencil が触れている・離して 0.5 秒の間」か「その指が 0.25 秒以上止まっていた」なら、1.8 の開く行き先（`.event`・`.daySlab`）を `.quiet` にする（項目のタップは外側の 1.7 の `withItems` が先に受けるので 1.7 のまま。第 3 版の直し）。`withRelief`（§2.1）の `onTap` と `tapLeavesPage` の包みに、**同じ Snapshot** から作った同じ `ReliefTarget` を渡す（片方だけが守りを見ると、開かないのに点が消える・開いたのに点が残る。第 2 版の「`handleTap` と `tapLeavesPage:` の閉包」を、1.7 の `withItems` の形に合わせて替えた）。日付の字の枠でその日のページへ行くタップは今どおり。「指でも書く」がオンの時は、触れた所から 10 pt 以上動いたタップも `.quiet` にする（`Snapshot.moved`）。書いた線は残り、何も開かない。
- **線の後の点**（第 6 版。リードの決め。0r-91）: 「指でも書く」がオンの時、1 本の指の線（触れた所から 10 pt 以上動いて、普通に終わった物。長さは問わない）が離れてから **1.0 秒**（`ReliefNumbers.fingerLineQuiet`【仮】）の内に触れたタップは、書いている字の続きとみなして `.quiet` にする（`Snapshot.followsALine`）。点は残り、月・年・週・日のどのページでも、終日の欄のバーの上でも、何も開かない。その点が離れた時から、また 1.0 秒を数える（「゛」の 2 つ目・「…」のため）。
  - 数える線は、紙か終日の欄のキャンバスの上で始まった物だけ（`ReliefPaperPlace.takesInk`）。見出しの擦り、カードを下へ閉じる動き、項目を運ぶ動きの後のタップは、すぐ開く。2 本の指の送りと、取り消された触れは数えない。
  - この点では板は沈まず、カードの顔も先に作らない（`ReliefSink.dotFollowsALine`）。
  - 替わらない物: 日付の数字の枠でその日のページへ行くタップ、写真・PDF・札のタップ、2 回叩く、「指でも書く」がオフの時。どれも 1.7 のまま。
  - 線を書いてすぐ（1.0 秒の内に）板を押しても、カードは開かない。もう一度押すと、2 回目も点とみなす間は開かないので、少し待つ。本人の表の行 12 で、この間が長すぎないかも見る。
- 中では、凍結のテストが答えを縛る `CalendarRootScreen.tapTarget`（`Views/CalendarRootScreen.swift:2305-2308`、`CalendarRootScreenTests` :270-283 ほか、`TESTS_1_2_3`）をそのまま呼び、その答えに項目と板の層を足す。`tapTarget`・`leavesPage`（:2312-2317）と Kit の `HitTarget`（`TegakiKit/Sources/Layout/PageLayout.swift:38`）は替えない（case も足さない）。
- 中身のある日（日の点 s ＞ 0。**ほかのページの手書きと項目も**数える。§3.12 の `ReliefDayIndex`）で、今の答えが `.date(day)` のとき: 押した点が **1.0 の字の枠**（月の数字の枠・年の 40 × 28 lu の枠。1.0.1・1.1 で広げた前の形。小さい画面の月は数字を真ん中にした 44 pt の四角をマスに収めた所）の中なら `.dateLabel`、外なら `.daySlab`。小さい画面の年は、中身のある日のマス全体が `.daySlab`。中身の無い日は今の答えのまま（`.date` → `.dateLabel`、`.moreChips` は中身のある日にしか出ない）。「指でも書く」がオンの月・年では、中身のある日かどうかは、そのタップの指（かポインタ）が触れた時の中身で決める（`ReliefPressDays`）。タップは約 0.35 秒待ってから届くので、押した点そのものを中身に数えない。中身の無い日の点は残る。
- 項目は外側の 1.7 の `withItems` の `ItemHit.leavesPage` が先に決める。`ReliefTap.leavesPage` は立体の行き先だけを決め（`.event`・`.daySlab` は true、`.quiet` は false）、ほかは nil で画面の閉包の今の `CalendarRootScreen.leavesPage` へ落とす（凍結の `CalendarRootScreenTests` が見る関数は替えず、`withRelief` の包みの中で立体の行き先の時だけ呼ばない）。予定か項目を選んでいる間は立体の行き先を出さない（1.7 の R2・R3。§2.1）。
- 表のテスト（`ReliefHitTests`）: 4 種のページ × 中身の有無（そのページだけ・ほかのページだけ）× 項目の有無 × 小さい画面 × 「指でも書く」 × 倍率（凍結のテストと同じ組）× Pencil の守り・止めた指、で答えを並べる。中身の無い日では、どの組でも `tapTarget` の答えと同じ行き先（RF-1・RF-2）。「+n件」・月の棒（何日もまたぐ物の両端と真ん中）・年のチップが `.daySlab`、小さい画面の月の日付の 44 pt の境（RF-27）、`handleTap` と点の答えが同じ Snapshot で食い違わない（RF-17）。

### 3.3 止めて上へ（`ReliefLift`。「指でも書く」オフ、紙の上。0r-8・0r-9）

| 指が止まってから | 動き | 結果 |
| --- | --- | --- |
| 0〜0.25 秒（`armDelay`） | **6 pt** 以上どちらへでも（`earlyFailDistance`。第 3 版で 10 pt から） | 認識器が失敗 → スクロール（今どおり） |
| 0.25 秒に止まっている | — | 板が 1 段浮く（掴んだ合図。iPhone は選びの振動）。この指では紙を動かさない |
| 0.25 秒〜押しの時間（0.5 秒。1.5 の `EventPress.duration`。L295 の 6・0r-74） | 上へ 10 pt 以上、縦 ≧ 横 × 1.5 | 傾きが指について来る（戻せる）。1.5 の長押しは動きの許し 10 pt を越えて自分で失敗する |
| 同 | 下・横へ 10 pt 以上（`postArmFailDistance`。0.25 秒より前の 6 pt と別の数） | 板を戻し、認識器が失敗 → スクロールへ返す（紙の飛び 7.7〜22.5 pt は受け入れる。RP-1 で測った【事実】） |
| 押しの時間まで止まっている | — | 認識器が失敗し、1.5 の持ち上げ（予定・写真・札・PDF） |
| 0.25 秒〜押しの時間に止まったまま離す・上へ少し動かして元へ戻して離す | 10 pt 未満、または戻した | 板が元に座る（`.settled`）。**開かない**（タップとして来ても `.quiet`。§3.1 の 17a） |
| 傾けて離す | 上へ 44 pt 以上、または 22 pt 以上で上へ 500 pt/s 以上（離した時の速さ。下の「離した時の速さ」） | 裏返って開く |
| 同 | それ未満・下へ戻した・2 本目・Pencil・手のひら | ばねで元に座る |

- 効くのは 1.8 の板だけ（週・日の予定の箱、月・年の中身のある日。写真・札・PDF の上は乗っている板）。板の無い所では、認識器は触れた時にすぐ失敗する（スクロールの始まりを遅らせない）。選んだ物の上では無し（1.5・1.7 の選んだ物のドラッグが先）。投げなわ・予定ツール・消しゴムの間（キャンバスが自分で止める。R8-5）と、閲覧専用の間（画面が `.off` を渡す。キャンバスは閲覧専用を見ない。L295 の 5・0r-73）も無し。
- 始まるのはいつも 1 つ: 長押しは 0.25〜0.5 秒に 10 pt 動けば自分で失敗し（`allowableMovement` 10 pt、凍結の数）、裏返しは押しの時間に来たら自分で失敗する（`StopUpTracker.pressTimeReached`）。押しの時間は、タイマーのほかに触れの時刻（`UITouch.timestamp`）でも見る。押しの時間以後の動き・離し・タイマーでは、待っている指と掴んだ指が先に失敗する（`.cancelled(.pressTime)`。傾き中はそのまま）。2 つのタイマーは、どちらも触れの時刻から数える（第 4 版。見直しの案の字。RF-60・0r-74）。
- **離した時の速さ**（第 4 版。見直しの案の字。RF-59・0r-75）: 離した時の速さは最後の動きの速さ。離した点が最後の点から 0.5 pt 未満なら速さを測り直さない（UIKit が最後の点を数 ms 後にもう一度渡すため）。最後の動きから 0.05 秒より長く止まってから離したら、速さは 0（`ReliefLiftTracker.liftOffStill`・`restBeforeLift`。【仮】の数で、本人の表の行 2・3 で見る。L295 の 7）。D1 の手元の通しで、速く払う指（22〜44 pt）が裏返る事と、止めてから離すと座る事を見る（§8.1 の D1 の 14・15）。
- 認識器は `allowedTouchTypes = [.direct]`（指だけ）。手のひら（触れの半径が 68 pt を超える、1.5 の数）・2 本目の指・Pencil の触れ（`touchObserved`、R8-8）で取り消す。**Pencil が触れている間と、離して 1.5 秒の間は始まらない**（`StopUpTracker.down` が `.failed`。書いている手の指・手のひらが板に触れて裏返らないため。R8-4 で Pencil の状態と時計（`pencil`・`clock`。1.5 の長押しの物を写す）を認識器に渡す）。項目を選んでいる間も始まらない。
- **数の元**: 立体の見本の調べは 0.15 秒・22 pt を挙げていたが、0.25 秒・44 pt にした。0.15 秒はスクロールの pan が始まる頃（0.1〜0.2 秒）と重なり、すぐ上へ動かす指のスクロールを奪いやすい。22 pt は、手書きの短い上向きの線（「1」「/」）や、読むつもりの小さな指の動きで裏返ってしまう。速い指は 22 pt＋500 pt/s で受けるので、重さは速さで補う。どちらも仮の数で、本人の表の行 2・3 で決める（RP-1 はシミュレータの合成の指で、手触りは決めない）。
- **RP-1 の結果**（第 3 版。§3.17）: すぐ動かす指の紙の pan の始まりは、今も止めて上へを足しても中央値 33.3 ms（4 台。止めて上へ付きの iPhone 27.2 の下へと、6 pt の形の iPhone 27.2 の上へは 41.6 ms。遅い指は 50〜66.7 ms）で、遅れの中央値の差は 1 こま以内（−16.7〜+16.7 ms）【事実】。こまの刻み（16.7 ms）が合格の幅（1 こま）と同じなので、差は 0 か 1 こまでしか出ない【事実】。iPad 27.2 のすぐ上への 1 回は 133.3 ms で、訳は分かっていない【事実: `a/analysis/rp1sum.txt`。L289】。動画の 0.18・0.25・0.30 秒は名目で、実際は約 +17 ms【事実】。0.25 秒止めてから上は 10/10 で傾き、0.25 秒止めてから下は 10/10 で巻き、0.5 秒・0.6 秒止めると長押しだけ（10/10・5/5）【事実】。0.25 秒止めてから下へ動かした時の紙の飛びは iPhone 7.7〜18 pt・iPad 10.5〜22.5 pt で、今の紙（iPhone 7.7〜18・iPad 11〜22.5 pt）と同じ幅【事実】。第 2 版の「10〜20 pt」をこの数に直した。
- **0.25 秒より前の 6 pt**（L288 の 11）: 0.25 秒より前の失敗の距離を 10 pt から 6 pt にすると、紙の pan を待たせる時間が、すぐ動かす指で 16.6 ms から 0 ms になり（遅く動き始める指は 16.6 ms のまま）、pan が 1 こま止められた回が 5〜8/10 から 0/10 になった【事実: `a/analysis/rp1held.txt`】。ただし 1 つの数（0.25 秒の後の下・横の失敗も 6 pt）にした回は、0.25 秒止めてから上が 10/10 で巻きになり壊れた【事実】。0.25 秒の後の 10 pt と別の数にした回は 10/10 で傾いた【事実】。止めているつもりの指が少し動いて早く巻き始めないかは、本人の表の行 2・3 で見る（0r-65）。
- 紙の pan はこの認識器の失敗を待つ。形は 1.5 の `EventPress.waitsForPress`（`Ink/EventPress.swift:236-249`）と同じく子のクラスの `shouldBeRequiredToFail(by:)` の答えで（`attach` の `require(toFail:)` の行 :797・:798 は替えない）。認識器は「板の無い所」「6 pt 動いた（0.25 秒の前）」で即座に失敗するので、スクロールの始まりは今と 1 こま以内で同じ（RP-1【事実】）。
- 「指でも書く」オンの時は認識器を止める（書ける面で使わない）。画面が `.off` を渡す（`ReliefCanvasWiring`。R8-5 の字を第 4 版で直した。L295 の 5）。
- **見える形**（第 4 版の直し 2）: 浮きは紙のその四角の写しを 1.04 倍にして紙の上の重ねに置く（影つき）。傾きはくるりと同じ縦の軸で、上へ 44 pt で 40° まで（`MotionPlan.rubberBandDegrees`。【仮】の数。本人の表の行 2・3 で見る）。裏返った時は、その絵と角度のままくるりへ続く。元に座る時は、離して座る（`.settled`）はばね、ほかの操作に譲る（`.cancelled`）はすぐ消す。板の場所が窓に出せない時は絵を出さず、判定と開くは同じ。
- 動きを減らす時: 傾きは指について来ない（浮くだけ）。判定は同じで、開く時は溶け合い（§3.4）。
- **見出しの日付を上へ擦る**（§3.1 の 11。第 3 版で形を決めた。L288 の 4・0r-62）: キャンバスの外の別の認識器。**UIKit の認識器を窓に 1 つ**（`Views/HeaderSwipeUp.swift`）で、iOS 17〜27 で同じ 1 つの道（第 2 版の「18 以上は `UIGestureRecognizerRepresentable`、17 は `PanView` の形」はやめた。Representable の道は作らない。17〜26 では回していない【未確認】。L289）。待ち無し、上へ 22 pt・縦 ≧ 横で認める（`HeaderSwipe.recognized`）。
  - 認める前に、下へ 10 pt、または横へ 10 pt で横 ＞ 上なら失敗（`HeaderSwipe.fails`）。認める前に指が離れた・取り消された、触れの組が 1 本でない、2 本目の指が来た、も失敗。`cancelsTouchesInView` は真、`delaysTouchesBegan`・`delaysTouchesEnded` は偽。どれも RP-5 で回した形【事実: `a/src/RP5.swift`】。
  - `canBePrevented(by:)` は偽、ほかの認識器と同時に認める（見出しのボタンが触れを取っても止められない）。
  - `gestureRecognizer(_:shouldReceive:)` は見出しの日付の枠（`StickyHeaderView` が `onDateFrames` で知らせる）の中だけ真。ほかの所の触れは受けない（紙・帯・カードの操作に入らない）。
  - `allowedTouchTypes` は `[.direct, .indirectPointer]`（指とポインタ。Pencil は入らない。本人の表の行 20）。
  - 擦りを認めた同じ触れ（認めた `UITouch`）が見出しのボタンのタップとして来たら、1 回だけ呑む（日付を上へ擦ったのにその日のページへも移る、を起こさない）。**時計で決めない**（第 3 版の 0.5 秒の `headerSwallowWindow` はやめた。L289）: 印は擦りを認めた時に立ち、窓の見張り（`PencilRecency`）が新しい触れの始まりを見た時（どの所の触れでも）か、1 回呑んだ時に消える（Kit の `HeaderSwallow`）。だから、認めた後に 1 秒止めてから離しても呑み、後の別の触れのタップは呑まない。擦らなかったタップは今どおり（その日のページ。お尋ね 1 のア）。この形（触れに結ぶ）は RP-5 で回していない（RP-5 は 0.5 秒の時計の形）【未確認】。`HeaderSwipeUpTests` と D1 の手元の通し（§8.1 の 10）で見る。
  - **RP-5 の結果**（§3.17）: 今の見出しに作った形（Representable・UIKit とも、ボタンの下の認識器）は、指で上へ 40 pt でボタンのタップ 10・擦り 0（擦りが取られた）【事実】。`canBePrevented` を偽・同時に認める・同じ触れのタップを呑む形（np）は、iPhone 27.3・27.2・iPad 27.2 で擦り 10・呑んだタップ 10・普通のタップ 10【事実】。iPad 27.2 のポインタの上へ 40 pt は擦り 5・呑む 5、ポインタのクリックはタップ 5【事実】。合成の Pencil のドラッグは擦り 0【事実】。この Pencil の結果は UIKit の道（窓の認識器）だけの物【事実】。iPad 27.3 の np は試しの台が止まって回せなかった（§12.1）。iOS 17〜26 は回していない【未確認】（手元に 17〜26 のランタイムが無い。本人の表の行 20 は今の端末の版で見る）。

- **「立体のマス」がオフの時**（直し 3。リードの決め）: 止めて上へでカードは開く。平らな紙には板が無いので、沈み・浮き・傾きの絵は出さない（画面は `liftArmed` に場所を渡さない）。

### 3.4 くるり（D78 §8.2 の数。0r-10）

- **動きの表は 1 つ**（`MotionPlan`、Kit の `ReliefMotion.swift`）: 開く・閉じる・送る・弾む（0.25 秒）・教えの傾き（10°）・数の転がり（45 ms ずつ）・光る（「紙の上で見る」・時刻・押した予定）・沈む、の時間・ばね・角度を 1 つの表に置き、動きを減らす時の形（溶け合い 0.18 秒・傾き無し・転がり無し）も同じ表の列にする。描く所は表から読むだけ（数を散らさない）。`MotionPlanTests` が表の値と、動きを減らす時に回転・傾き・転がりが 0 である事を見る（RF-23）。
  - **K の仮の数**（第 4 版。L293 の 7・0r-79。どれも【仮】で、D1 の写真と本人の表で決める）: 閉じる後半のばね 0.25 秒（弾み 0.15。直し 3 で 0.45 秒から。前半の 0.22 秒と合わせて 470 ms。【仮】のまま。2026-12-24 のリードの決め）、次・前のカードへ送る 0.35 秒（動きを減らす時は溶け合い）、光る 0.8 秒（動きでないので動きを減らす時も残す）、沈む 0.08 秒・0.985 倍（指が板の上で 0.07 秒、2 pt 未満の動きで止まった時。それより短いタップは指が上がった時に沈み、カードが開くまで、長くても顔を先に作って取っておく時間（`FlipPrebuild.keepFor`）だけ沈んだまま待つ。動きを減らす時は 0 秒・1 倍。触れた瞬間に沈めるとスクロールの始まりにも沈むため。RP-1 で遅い指の始まりは 50〜67 ms）【事実: `TegakiKit/Sources/Layout/ReliefMotion.swift`（K）】。
  - **直し 3 で表に足した仮の数**（0r-85。どれも【仮】）: 回る板の陰 16% まで、弾む大きさ 1.03 倍、教えの傾き 1 回 0.9 秒、持ち上げた板を離した時に座る 0.25 秒（弾み 0.1。動きを減らす時は溶け合いの 0.18 秒）、くぼみが消える 0.12 秒、端で軽く弾む 12 pt・0.32 秒（弾み 0.2。減らす時は無し）、裏で読めた手書きが入る時に下の物が滑る 0.3 秒（減らす時は無し）。使わない数（開くばね 0.55・下のページの 0.985・手書きの再生）は表から外した。
- **沈む所**（役 L）: 沈むのは紙の上の板（日の板・予定の箱）だけ。立体オフ、選んでいる物がある時、紙が動いている時、Pencil が触れている間と離れて 1.5 秒の間、2 本目の指、ダブルタップの 2 回目では沈まない。6 pt 動いたら、その場で元に戻す。持ち上がらないまま 0.35 秒たったら戻す。
  - 「指でも書く」がオン（読むだけのページを除く）の時は、置いた指は書き始めかもしれないので、タップの指が上がった時だけ沈む。投げなわ・予定ツールが指を取る間は沈まず、顔も先に作らない（直し 3）。
  - 終日の帯のバー（SwiftUI のボタン）・見出しの日付・ポインタのクリックは沈まない。見出し・帯・画面の端で切れた板は、切れた側の縁を動かさずに沈む。
  - 残る限り: Pencil より先に着いた手のひらは、Pencil が触れるまで板を沈めることがある。手のひらの大きさでは見分けていない。
- 「指でも書く」がオフの時、カードを開くタップで PencilKit が出す「すべてを選択」「空白を挿入」は、カードが開く間に閉じる。

- **開く 600 ms**: 0〜120 ms で板を持ち上げ（1.04 倍）→ 100〜420 ms で 0 → 180° 回す（遠近 1800 px。`CATransform3D` の m34 = −1/1800）→ 大きくなるのは主に 90° を過ぎてから、ばね（0.5 s・弾み 0.22）。回る途中だけ板の側面（厚みの段ごとに 3 / 5 / 7 pt。左の縁。色 #e6e2d9）が見え、面は光からそれるほど少し暗くなり（16% まで）、表になるカードの面を光の帯が一度走る。幕が下りる。下のページは下げない（直し 3: 幕とくぼみで奥行きが足り、紙の全体の写しを動かすと重いため。0r-85）。着いたら 3D を外して平らに（字がくっきり、中は普通に巻ける）。
- **閉じる 470 ms**: 同じ道を戻る。開く途中でも、その場から戻れる。前半（板の絵が回っている間）はその板の絵がそのまま戻って座り、後半（カードが回って来る間）はカードの今の向き・陰・影から、来た方へ戻る。指から離した時は指の速さを引き継ぐ（残りの角度をその速さで回る。いつもの時間の 1/3 より速くはしない。直し 3）。ばねは、大きくなる時の 0.5 秒・弾み 0.22 と、板が座る時の 0.25 秒・弾み 0.15 の 2 つだけ。**閉じる形**（直し 3【仮】）: 前半 0.22 秒でカードが小さくなりながら真横（90°）まで回り、後半 0.25 秒で、開く時に回した板の絵が裏から表に来て座る。側面と陰は開く時と同じ形で見え（カードの側面は丸い角の始まる所で終わり、後ろに同じ丸さの裏の面を置く）、カードの影は回りながら薄くなる。帰り道は絵の中心を動かし、回りと縮みだけを変形に持たせる（両方を変形に入れると、iPad で板の所を行き過ぎて画面の端まで振れて戻る）。座った後は今の紙（カードの間に書いた物も入る）に溶けて替わる。画面の大きさが替わって板の絵と場所の大きさが合わない時は、絵を出さず、くぼみだけを消す。回る軸は、いつもカード自身の真ん中（紙の端の板へ帰る時も、真横で 1 本の線になる）。送った後に閉じても、最初に開いた板の場所へ戻る。板が見えない時も同じ。
- **写しを回す**: 止まった板は紙（CoreGraphics）に描く。動く間だけ、その四角の写し（自前の `PaperView` をその四角で 1 回描いた絵 ＋ 1.7 の項目 ＋ 凍結の `InkSnapshot` の手書きの絵）を、紙の上の重ねの層（1.5 の `EventDragOverlay` と同じ SwiftUI の層。元の場所の覆いの決めは `Views/EventDragOverlay.swift:316` の `coversOriginal`）に出して回す。動きの間は紙を描き直さない。地図・写真・手書きの絵はカードが着いてから入れる。
- **先に作る（必ずこの形。L288 の 1・L289・0r-56）**: 写しの絵とカードの面は、**指が板の上で離れた時（タップの候補: 短い触れで動きが 10 pt 未満）に、窓の見張り（`PencilRecency`）の合図で作り始め、2 回目のタップを待つ間に作り終える**（§9 の注の「0.3 秒ほど待つのは 2 回叩く（その日のページへ）と分けるため」の待ち。凍結のキャンバスの 1 回のタップは、週・月・年でダブルタップの失敗を約 0.3 秒待つ【事実: `Ink/InkCanvasView.swift:163-165`（`doubleTapEnabled`）・:789-791】。キャンバスの行は増やさない）。**2 回目のタップかどうかは `UITouch` の時刻で決める**: 1 回目の指が離れた時刻から次の触れの始まりまでが `ReliefNumbers.secondTapWithin`（0.3 秒。凍結のダブルタップの待ちに合わせた仮の数【未確認。D1 で測る】）の内なら 2 回目で、作った物を捨てる（その日のページへの道は凍結のダブルタップのまま）。先に作る仕事は主の流れを 18〜88 ms 止める【事実: RP-2】ので、その間に来た触れの `onTap` は遅れて届く。`onTap` が来ても、時刻で 2 回目と分かればカードを開かず捨てる（届いた時刻で決めない）。日のページ（`doubleTapEnabled` が偽で待ちが無い）では、作ってからくるりを始める（動きの間に作らない。始まりは約 0.1 秒の遅れ【見込み】）。止めて上へ（§3.3）は、板が浮いた 0.25 秒の時に作り始める。**閉じる時は、カードを描き直さず `snapshotView(afterScreenUpdates: false)` の絵を回す**。着いた後は 3D を外し、位置は整数の画素、ラスタ化しない（字がくっきり）。
  - **止めて上へが切れている間も先に作る**（第 4 版の直し 2。「指でも書く」オン・閲覧専用・項目を選んでいる間）: 凍結のキャンバスは、この間は触れた時に板を聞かない（`liftMode` が `.off`）。だから、タップの候補が来た時に、指の下の紙の点と倍率を画面のキャンバスから読み（`ReliefPaperPlace`。見出し・帯・シートの上の指では読まない）、タップと同じ決め（`ReliefTap.target`）で板を決めて作り始める。
  - **「立体のマス」がオフの時は、タップの候補では先に作らない**（`ReliefChoice.buildsFacesAhead`。役 S）。カードを開く時に作る。
  - **RP-2 の結果**（§3.17）: 叩いた時に作る形（第 2 版の形）は、閉じる 40/40 が 0 こま、開く 39/40 が 0〜2 こまで、iPad 27.3 の開く 1 回が 6 こま（その回の始めの仕事 63 ms。始めの仕事の中央値 17〜20 ms）【事実】。先に作る形は開く 40/40・閉じる 40/40 が 0〜1 こまで、先に作る仕事 18〜88 ms（中央値 23〜27 ms）は待ちの間に収まった【事実】。着いた後のカードは、平らに置いた同じカードと画素の違い 0【事実】。数え方は CADisplayLink（シミュレータでは Animation Hitches が使えない）で、60 Hz。実機の確かめは Animation Hitches で（D1 の手元の通しに実機があれば）。120 Hz の画面での落ちは本人の表の行 9・22 で見る。第 2 版の形は ×（80 回のうち 1 回が 6 こま）、先に作る形は ○（L289）。
- **くぼみ**: 開いている間、元の場所は「くぼみ」（中身を隠す覆い。手書きも隠すので、覆いはキャンバスの上の重ねの層）。くぼみは幕の下に置く（幕で紙と一緒に暗くなり、明るく浮かない。くぼみを押しても、カードの外を押した事になる。直し 3）。閉じると元の場所へ戻る。
- **触覚**: iPhone は真横（90°）を通る時に軽く、着地で小さく（`Views/EventHaptics.swift` の形）の 2 回だけ。始まりには出さない。動きを減らす時は着地の 1 回（直し 3）。iPad は無し（振動の部品が無い、`Views/EventHaptics.swift:25-27`）。
- **動きを減らす**: 回転・傾き・側面・陰・走る光・弾み・教えの傾き・数の転がり・送る時の滑りは無し。開閉は 0.18 秒の溶け合い。判定は同じ。触覚は残す。動きの決めは `MotionPlan.make(reduceMotion:)`（上の 1 つの表）から取り、表でテストする（RF-23）。日のカードで押した予定が光る 0.2・0.4 秒は `DayCardView` の値（表の外）。
- **120 Hz**（L288 の 3・0r-39・0r-61）: iPhone で 60 Hz より速い自前の動きには Info.plist の `CADisableMinimumFrameDurationOnPhone` が要る【推定】。**D0 で `project.yml` の `info.properties` に `CADisableMinimumFrameDurationOnPhone: true` を足す**（第 2 版の「RP-4 で決める」をやめた。RP-4 はシミュレータが 60 Hz で答えが出なかった: `maximumFramesPerSecond` は鍵の有無とも 60、望みを 120 にしても動きの間の中央値 58 回/秒、同じ動き 100 回の CPU 時間は鍵なし 63.2・64.2 ms/回、鍵あり 66.3・66.5 ms/回で、どちらも 60 Hz の数【事実】。鍵がアプリから読める事は確かめた【事実】）。120 Hz で電池が目立って減らないかは【推定】で、本人の表の行 22（iPhone、1 日使って）で見る。動きは表（`MotionPlan`）の時間で決まり、こまの数に寄らない。iPad は鍵が要らない【推定】。

### 3.5 カードの枠（`FlipCardHost`・`CardSize`。0r-11・0r-12）

- **大きさ**: iPad は幅 min(720, 画面 − 64)・高さ min(画面の 86%, 940)。iPhone（幅 600 pt 未満）は幅 画面 − 20・高さ min(画面 − 24, 1000)。ただし上の時計とカメラ・下のホームの線の所（窓の安全な所の外）にはかからない（例: 402×874 pt・余白 62 / 34 で (10, 62, 382, 778)）。中身の少ない日は高さ 470 まで。真ん中に置く。向き・大きさが替わっても開いたまま、大きさと場所を計り直す（`CardSize.frame(in:compact:contentHeight:)`、表でテスト）。
- **枠と中身**（第 4 版の直し。R1・R2 の must 1）: 見出しの列（つまみ・×・‹ ›・「‹ 12月19日」・「n / m」）と縦の巻き（`CardScrollView`）は枠（F）だけが持つ。D のカードは枠の中では `chrome: .hosted`（巻きも見出しの列も持たない）で、中身の高さ（`ReliefCardActions.contentHeight`）と押した予定の場所（`reveal`）を枠へ知らせ、枠がその場所を見えている所の真ん中へ送る。余白の `PKCanvasView` は作られた時と放された時に枠へ知らせ（`CardMarginModel.onCanvas` → `setMargin`・`marginGone`）、「指でも書く」も枠の巻きへ渡す（`setFingerWrites`）。「‹ 12月19日」の字は日の題（`EventDateText.dayTitle`）。‹ › の名前は、日のカードは「前の日」「次の日」（今のキー）、予定のカードは「前の予定」「次の予定」（新しいキー）。カードのビューは、出ている間だけ枠のビューの木に入れる（幕のすぐ上）。閉じたら外す。隠したまま木に置くと、大きさ 0 の「閉じる」が UI テストの木に残る。
  - カードの中身は枠の上端から吊る（枠が新しい高さになる前に中身が高くなっても、真ん中に寄せない）。中身の高さは `onGeometryChange` で枠へ伝える（好みの値では、同じコマで 2 度替わると SwiftUI が捨てる）。カードの中で測った幅・高さを状態に持つ時は、整数の pt に丸めてから持つ（小数のゆれで測り直しが続くと、カードが止まらない）。
- **1 枚だけ**: 日のカードから「開く ›」で予定のカードへ入ると重なり、見出しの「‹ 12月19日」で 1 つ戻る。それ以上は重ねない。
- **閉じる道**: ×、見出しを下へ 60 pt（または 500 pt/s）、中が一番上の時に中を下へ 90 pt、幕のタップ（指とポインタ。Pencil の後 0.5 秒と手のひらの守りを通った指だけ）、Esc・⌘W、VoiceOver の 2 本指の Z。
  - **閉じている間の触れ**（第 5 版）: 閉じ始めて 0.3 秒（`ReliefNumbers.secondTapWithin`）までは枠が触れを取り、その後は紙と終日の欄へ渡す（動きは 470 ms なので、着く前に書き始めた線も書ける）。初めの 0.3 秒を渡さないのは、× や幕を 2 回叩いた時の 2 回目で、紙に点を残さない・何も選ばないため。`FlipCardController.takesTouches`。
- **横に払う**: 見出しで 70 pt、または 40 pt で 400 pt/s、横 ＞ 縦 × 2、触れて 0.4 秒以内に動き始めた指だけ。画面の左右の端 16 pt から始まった指は送らない（システムの操作に譲る）。週・日は時刻の順の次の予定、月・年は中身のある次の日（空の日は飛ばす）。端では軽く弾んで止まる。見出しに ‹ › のボタンもある（読み上げ・ポインタ・UI テストはボタンで送る）。「2 / 7」の場所の幅は、その字の本当の幅から決める（`CardChrome.counterWidth`。80 pt より狭くしない。第 6 版）。10 の言葉のどれでも、一番長くなる数（月の 42 / 42・年の 366 / 366）が「…」にならない（`CardChromeTests.testTheCounterFitsInEveryLanguage`）。長さを倍にした試しの言葉（pseudo）の写真では、この字の切れを見ない（§6.5）。
- **キーボード**: ←→ で次・前、Esc・⌘W で閉じる（`UIKeyCommand`）。
- **カードの中の入力**: Pencil は余白に書くだけ（閉じない・送らない・字を選ばない・リンクを開かない）。指（オフ）は縦の巻き・タップ・0.5 秒の長押しで字を選ぶ（調べる・翻訳・コピー）。指（オン）は余白の中で始まった 1 本が書き、余白の外の 1 本と 2 本の指は巻く。字を選ぶ代わりに「…」の「文をコピー」。巻くのは UIKit の `CardScrollView`（SwiftUI の巻きでは指の本数と始まりの所で分けられないため。0r-12）。
- **余白で書き始めた後の 2 本目**（「指でも書く」オン。L288 の 9・L289・0r-64）: 余白で始まった触れの組に **2 本目の指が触れた時**（触れた瞬間に 1 回）、`CardScrollView` は余白の `PKCanvasView` の下の認識器の全部（ビューの木をたどる。私的な API と私的なクラスの名前は使わない）の `isEnabled` を 1 回偽にしてすぐ真に戻し、書きかけの線を捨てる。その後の 2 本の動きで巻く（**start4**。L289 で既定にした。4 台とも 6/6【事実】）。`drawingGestureRecognizer` だけを切る形では足りない。
  - **守り**: たどりで、`drawingGestureRecognizer` と同じ型の認識器が、公の `drawingGestureRecognizer` のほかに 1 つも見つからない時は、切らずに今の形（余白で始まった 1 本は巻かない、start）のまま、記録の部屋（§4）の `InkTrace` の新しい行に 1 回だけ書く（PencilKit の中が替わった時に、知らずに書きかけの線を残さない・毎回書かない）。`CardScrollViewTests` が代わりのビューの木で守りを見る（RF-57）。
  - start5（2 本とも動き始めた時に切る）は、4 台で 6/6 を測るまで既定にしない（iPad 27.3 で回していない）。
  - **RP-10 の結果**（§3.17）: 6 通りの触れ（F1 余白の中の 1 本・F2 余白から外へ出る 1 本・F3 余白の外の 1 本・F4 余白の中の 2 本・F5 余白の外の 2 本・F6 中と外にまたがる 2 本で 2 本目は 40 ms 遅れ）を 5 回ずつ。決まり無し（plain）・余白で始まった 1 本では巻かない（start）・その上で 2 本目が触れた時に `drawingGestureRecognizer` だけを切って戻す（start2）・別の 2 本指の pan で巻く（start3）の 4 つの形は F6 が 0/5（ほかは 5/5）【事実】。start4 は 4 台で 6/6、start5 は iPhone 27.3・27.2・iPad 27.2 の 3 台で 6/6（iPad 27.3 は回していない）【事実】。比べの「指でも書く」オフも 6/6【事実】。start4 がたどりで切って戻した認識器は 25 個で、その中に `drawingGestureRecognizer` と同じ型の物が 2 つ（公の物とほかに 1 つ）あった【事実: `a/out/ipad13-27.3/rp10-start4-fw1.jsonl` の `drawCancelled`】。
- **シートの間**: 「予定を編集」を押すと編集のシート（1.6.1 の画面）がカードの上に出る。シートの間はカードの操作は止まる。保存するとカードが読み直す。消された時はカードを閉じる（予定が無いので）。
  - **予定が替わった時の決め**（第 4 版の直し 2。`model.revision` が替わった次の番に 1 回。同じ更新の中で窓も予定を読み直すため）: (1) 時刻や日を替えると予定の id（`calendarItemIdentifier@開始`）が替わる。カードが読んだ余白の鍵（`EventCardFacts.cardPageId`）と同じ鍵を持つ、新しく来た予定が 1 つだけなら、同じカードのままその id へ結び直す（余白は開いたまま）。(2) 結べない時（消された・画面のページの外の日へ動いた・合う物が 2 つ以上）はカードを閉じる。日のカードの上に重なった予定のカードなら、日のカードへ戻る。(3) ‹ › の並びを今の予定で作り直す。(4) 見えているカードが事実を読み直す。保存の前の予定には鍵が無いので (2) になる。
  - **写真・札が替わった時**（開いているページは `PaperItemsBoard.didChange`、開いていないページの札は画面が直に知らせる `ReliefCardLive.itemsChanged`）: カードがページを読み直す。
- **止める時**: シート・道具の替え・閲覧専用・アプリが後ろへ・全て消す・アカウントの切り替え（G4 の型）: 傾き・くるりの途中は書かずに元へ（1.5 §3.2 の止め方）。全て消すとアカウントの切り替えでは開いたカードも閉じ、余白のセッションを捨てる（epoch。B_DESIGN §2.4 の 7）。閲覧専用でもカードを開く・見るはできる（書く・編集はお知らせ。`GatedAction` は今の 19 のまま、§5.2 の 4）。余白に Pencil が触れた時は紙と同じお知らせ（2 秒に 1 回まで。`onBlockedInput`。直し 2）。
- **カードの間のお知らせ**（第 4 版の直し 2）: 画面のトースト（閲覧専用・余白の上限・複製の結果など）は、カードの間はカードの上（下の端）に出す。画面の元のトーストは幕の下なので、カードの間は見せない（同じ物が 2 つ見えない）。
- **見た目**: 紙そのものはガラスにしない。浮かぶボタン（×・送り・中身の札）は iOS 26 以上で Liquid Glass、17〜25 は `.regularMaterial`。透明度を下げる時は紙の色の無地。幕は暗い時も明るい時も同じ黒の 35%（透明度を下げる時は 60%）【見込み。写真で決める】。枠の見出しの列は紙の色の地を持ち、下に巻かれた中身は透けない。カードは暗い時も明るい見た目（字・ボタンも）で描く。幕・板の跡・カードは奥行きを分けて重ね、回る途中で切れない。

### 3.6 日のカード（`DayCardView`。0r-13）

- **開く所**: 月・年の日の板と「+n件」・月と年の予定（§3.1 の 6・7・13）、週・日の見出しの日付を上へ（11）、日の要素の活性化（§3.15）、写真・PDF・札のメニューの「この日の中身」（14）。
- **見出し**: つまみ、大きな日付（「12月19日（土）」。言葉ごとの日付の形は `L.locale`）、前後の送り ‹ ›、**「この日のページへ」**（小さい画面の年では日のページへ行く主な道。§3.1 の 8）、×。枠の中（`.hosted`。第 4 版の直し）では、つまみ・‹ ›・× は枠の見出しの列が持ち、カードの頭は大きな日付・札の列・「この日のページへ」。札の列: 祝日名・予定 n・手書き・写真 n・書類 n・札 n（数は転がって現れる、45 ms ずつずらす。数は `DayContents.make` を、読んだページの組（`CardInkPages.ids`: 今の週の始まりの形のページだけ）の上で呼んで出す。`ReliefDayTable` と同じ答えになる。第 4 版の直し 2、§3.12）。札と「この日のページへ」が 1 行に収まらない時は、「この日のページへ」を札の下の別の行に置く（第 6 版。札が 1 つだけ次の行に落ちない）。「この日のページへ」は 1 行（字の大きさ AX では 2 行まで）で、足りない時は 0.8 倍まで小さくする。
- **中**（上から）:
  1. **予定**: 予定ごとに左に色の帯・時刻・題・「開く ›」（予定のカード）。場所・繰り返し・通知の 1 行、地図の小さな絵（座標か場所の字がある時だけ）、メモの全文と「約 n 分で読めます」。予定の行は、板の面に予定の色を 6% 重ねた面（角 12 pt・0.5 pt の縁）に置く【仮】。過ぎた予定の行は色を重ねない板の面で、左の色の帯を 45% に薄くし、字の濃さは替えない（字を薄くすると読めなくなるため。直し 3【仮】）。通知の字は「 · 」（U+00B7）でつなぐ（どの言葉も。L306 の 5）。月の予定を押して開いた時は、その予定まで送って一度光らせる（お尋ね 2 のア）。
  2. **このページ**（年・月から開いた時だけ。開いたページのそのマスの手書きを、3 倍までの大きさで先頭に（§3.9 の絵の決め）。絵は裏で描き、0.18 秒で溶けて出る。マスが小さくて紙の上では読みにくいため）と、**ほかのページに書いたこと**（§3.9）。出どころの札（「年のページ」「月のページ」「週のページ」「日のページ」「終日の欄」「カードの余白」）。押すと「元のページで見る」（カードを閉じてそのページを開く。カードの日がそのページにあればその日で、無ければページの初めの日で。終日の欄はその週・日のページ。もう開いているページなら閉じるだけ）。カードの余白の札は押せない（ページが無い。直し 2）。
  3. **写真**・**書類**・**文字の札**（§3.8）。写真・書類・札が 1 つも無い日は、その場所の空きも取らない。
  4. **結び先の無い手書き**（その日に書いた、もう無い予定のカードの余白。§3.10）。無ければ出さない。
  5. **余白**（書ける。§3.10）。
  6. 「この日のページへ」（見出しにもある）。
- 予定が多い日（10 件を超える）は、予定の欄を時刻だけの 1 行に縮め、押すと広がる【見込み。写真で決める】。
- **節の間**（第 6 版）: 節の題と中身の間は、どの節も 10 pt。節と節の間は 20 pt。予定のカードも同じ。

### 3.7 予定のカード（`EventCardView`・`CardMemoReader`・`CardMapView`・`EventCardFacts`。0r-14・0r-15）

- **開く所**: 週・日の予定の箱（タップ・止めて上へ）、帯のバー（タップ）、日のカードの「開く ›」、帯のバーの読み上げの操作「この予定の中身」。
- **見出し**: 時刻を大きく（等幅の数字）、題、札の列（繰り返し・済み／今・「メモ 1,398 字・約 3 分」。カレンダーの名前は札に出さず、下の事実の行に色の点と一緒に 1 回だけ。第 6 版）、読んでいる節（見出しが隠れた時だけ上に残る）。日のカードから入った時は「‹ 12月19日」で戻る。横に払った時の「2 / 7」。枠の中（`.hosted`。第 4 版の直し）では「‹ 12月19日」・「2 / 7」・× は枠の見出しの列で、左の読んだ割合の帯は枠の巻き（`FlipCardController.onScroll` → `CardReadProgress`）に従う。「読んでいる節」は `.hosted` でも残る（役 L）。中身が見出しの場所を枠へ伝え、枠が見出しの列の下に題を書く（`CardHeadings`・`CardHeadingStrip`）。次の見出しが来ると押し上げる。メモの中の見出しも節に数える。日のカードには残さない。メモの目次は枠の巻きでその節へ動く。
- **中**: 日付・場所・カレンダー（右に小さな地図）→ **メモ**（見出しが 4 つ以上なら目次。行頭の「■」は小見出し、「・」はぶら下げ。メモの中の時刻（「10:30」「10時30分」の形、`L.locale` の形も）は押せる → カードを閉じて日のページのその時刻へ送り、青い線が一度光る。今日の予定なら今の節に「いまここ」）→ **そばに書いたこと**（§3.9）→ **そばの写真・書類・札**（§3.8）→ 詳しく（URL・通知・繰り返し）→ **余白**（書ける）→「予定を編集」「複製」。左から 8 pt に、読んだ割合の細い帯（幅 2 pt、予定の色の 45%、上下 20 pt 内側）【仮】。
  - **時刻へ**（第 4 版の直し 2）: カードを閉じて日のページを開き、その時刻の 30 分前から 60 分後までが見えるように送り（今の `revealRect`）、紙が止まってからその分の高さに青い線（4 pt）を一度光らせる。予定の始まりの日のページへ。
  - **複製**（直し 2）: カードを閉じて、1.5 の複製の道（`EventDragController.bandChose(.duplicate)`。お知らせと取り消しも同じ）。閲覧専用ではカードを閉じず、お知らせだけ。
- **読み物の形**: 行の送り（行の頭から次の行の頭まで）は**字の大きさの 1.85 倍**（`CardMemoText.linePitch`。書体の行の高さの 1.85 倍ではない。17 pt で約 31.5 pt。どの言葉の書体でも同じ。第 6 版。見本と同じ形）、段落と項目の間はその上に字の大きさの 0.35 倍（折り返しと改行が見分けられる）。目次の飛び先と「いまここ」の場所も同じ式で出す。1 行 40 字まで（iPad。iPhone は幅で）、字の大きさは Dynamic Type に従う。見出しの上の空きは字の大きさの 0.9 倍で、見出しのすぐ前と終わりの空の行は出さない（写した文は元のまま）【仮】。「いまここ」は、今の言葉のすぐ上の左に置く。リンク・電話番号は `UITextView` の dataDetectors（Pencil の触れでは開かない）。
- **事実**: カードが開いた時に、その予定だけ EventKit から読む（`EventCardFacts`: 外の id `calendarItemExternalIdentifier`、繰り返しの回のもとの日時 `occurrenceDate` と予定の時間帯 `timeZone`（`ec-` の鍵の回の日。§3.10）、題、場所の字、座標 `structuredLocation?.geoLocation`、メモ、URL、通知 `alarms`、カレンダー、繰り返し、出席者の有無）。今の `EventFacts`（`Calendar/EventMoveRules.swift:8`、`EventKitService.swift:640-666`）は替えない（凍結の `EventDragControllerTests` が memberwise で作る【事実: grep】）。EventKit に添付を読む口は無い【事実: D78 §8.4】ので、カードの「添付」はアプリ自身の写真・札・PDF・手書き。
- **地図**（0r-15）: `MKMapSnapshotter` の静止画の小さな地図と「マップで開く」（`MKMapItem.openInMaps`）だけ。座標が無く場所の字だけの時は、カードを開いた時に座標にする（覚えはメモリだけ、保存しない）。見つかった・そんな場所は無いという答えは覚えて、もう聞かない。通信の失敗は覚えず、カードを開き直した時と、開いている間に通信が戻った時に聞き直す（1 回の開きで最初も入れて 4 回まで。時計では聞かない）。地図が無い間は「マップで開く」（字で探す）だけ残す。写真の手順では描いた見本の地図（通信しない）。地図を出す時、場所の字・座標が Apple のマップのサービスへ送られる（開発者には届かない）。プライバシーポリシーに 1 行（§7.5）。

### 3.8 カードの写真・書類・札（1.7 の物の見せ方。D78 §8.5。0r-16）

- **集める所**: 日のカードは、その日（項目の `day` ＝ その日）の月・週・日のページの項目。年のページには項目が無いので、年のカードも月・週・日から集める。予定のカードは、週・日のページで予定の箱と重なる項目（項目の面積の 30% 以上が箱に重なる、または項目の真ん中が箱を 8 lu 広げた中にある【見込み】）。予定と項目は id で結ばない（0p-9）。集めるのは `PaperItems`（1.7）で。
- **並び**: 紙の上の位置の順（上から下、左から右）。出どころが違う時は小さな札。
- **写真**: 2 列（iPhone）・3 列（iPad）の格子、正方形に切り抜いた絵（`MediaStore.image` の縮小版から）。押すと大きく見る画面（1.7 の Quick Look）。
- **書類**: 行で並べる（表示ページの縮小版・ファイル名・「12 ページ」・「開く」）。押すと Quick Look で全ページ。
- **文字の札**: 付箋のタイル（±0.8° 傾ける、全文）。押すと文を直すシート（1.7 の物）。直すと紙の上の札も替わる。そのページが画面に開いている時はそのページのセッションの「項目の操作」を通し、開いていない時は保存の道（端末のファイルと merge → 送る）を通す（K-3。1.7 の入口、§1.5 の 13）。
  - **開いていないページの札の直し**（第 4 版の直し 2。`ReliefLabelPage`）: カードから開いた札のシートのページだけ、どの道（1 ページ・窓・閉じかけの窓）にも無い時に、毎回ファイルの今の中身を読み、直し、`PageSlot.persist` → `SyncEngine.save` で書く。間に何も覚えないので、その間に届いた線・札は残る（後の ↶ も同じ道）。「全て消す」・消して始めるの間・アカウントの問いの間は書かない。
- **届いていない物**: 枠と「まだ届いていません」、押すと取りに行く（1.7 の `MediaSync`）。取れたら知らせ（`PaperItemImages.didArrive`）を出し、カードと紙のタイルが読み直す（直し 2）。
- **カードの中では項目を動かさない・消さない**。長押しのメニュー「紙の上で見る」でカードを閉じ、紙のその項目へ送って一度光らせる（送りは「元のページで見る」と同じページの決め。直し 2）。
- 数（札の列）と厚みは同じ決めから（1 つの数え方）。1.7 の `DayContents` は今の 4 種のページだけを数えるので、1.8 が 4 つの新しい形を足す（§1.5 の 6・0r-68）。1.8 の画面が出す数は `ReliefDayTable` から（中の決めは `DayContents.holdsInk` と同じ。今の週の始まりの形のページだけ。第 4 版。L293 の 4・§3.12）。

### 3.9 集める（`InkGather`。本人の答え (3)。0r-25）

- **日のカード**は、その日の次の線を集める（開いたページ自身の分は「ほかのページ」に入れない。年・月から開いた時は、開いたページのそのマスの線を「このページ」として先頭に出す。週・日の見出しから開いた時は、開いたページの線は紙の上で読めるので出さない）:
  - 年 `y-YYYY` のマス `MM-DD`、月 `m1-YYYY-MM` のマス `YYYY-MM-DD`。
  - 週 `w-<週の最初の日>` の `grid` のうち、線の外接の四角の真ん中が**その日の列**にある線（列の x は今の設定の週の始まりの形の `WeekPageLayout` から）。
  - 日 `d-YYYY-MM-DD` の `grid` と `extra`。
  - 終日の欄 `wa-<週の最初の日>` のマス `band:YYYY-MM-DD`、`da-YYYY-MM-DD` のマス `band`。
  - 日のカードの余白 `dc-YYYY-MM-DD`（カードの中で余白として出すので、ここでは数えるだけ）と、その日の予定のカードの余白 `ec-…`（マス `note:YYYY-MM-DD`。予定の欄の中に出す）。
- **予定のカード**の「そばに書いたこと」は、日のページと週のページの、予定の始まり −30 分〜終わり +30 分の高さに外接の四角の真ん中があり、**横は予定の箱を左右に 8 lu 広げた中**にある線（日は、それと右のメモの列で同じ高さの線）。第 2 版の「週は予定の列」を**形 C（±30 分・箱 +8 lu）**に替えた（L288 の 5・0r-25）。週・日の豊かさの点（§3.12）の「そばの手書き」も同じ決め。
  - **RP-6 の結果**（§3.17）: Kit の本物の `WeekLayoutEngine` の箱で、見本の週 3 つを Mac の上で数えた。S1（店の写真の週と店の手書き 49 本・19 個。正しい答えは全部「結ばない」）はどの形も誤り 0【事実】。S2・S3（書き込み 480 ずつ、乱数の種 20）の誤りの合計は、A（±30 分・列。第 2 版）166、B（±15 分・箱 +8 lu）188、C（±30 分・箱 +8 lu）106【事実】。A は横に並んだ 2 つの予定の箱の中の書き込みを両方に結び、箱のすぐ右の書き込みが次の日の列に入る。C はその誤りが消える。書き込みの置き方の割合（箱の中 40%・上 25%・下 25%・右 10%、関係ない書き込みは同じ数）は試した人の仮の数で、人の書き方を測った数ではない【事実】。日のページは測っていない。
  - **箱が重なる所**（第 3 版の直し。0r-72）: 形 C は予定ごとに別々に決めるので、広げた箱が重なる所（横に並んだ 2 つの予定の間。週の箱の間は 2 lu、日は 3 lu【事実: `TegakiKit/Sources/Layout/PaperSpec.swift:62`・:83】）の線は、両方の予定に結ぶ。見直しは「元の箱の中ならその予定だけ、広げた所だけなら横に近い方、同じなら両方」を出したが、同じ見本で数え直すと S3 の誤りが 55 から 65 に増え（箱のすぐ右の書き込みを隣の予定に取られる。取りこぼし 24 → 34）、S2 は 51 のまま【事実: 手元の scratchpad の `r18c3/fix4/rp6d`（RP-6 の道具にこの決めを足した写し）】。だから両方に結ぶ形のまま。結びの誤りは控えめな名（「そばに書いたこと」）で吸収する。この形が人の書き方に合うかは【未確認】（§12.1 の 26）。
- **週の始まりの 2 つの形**（K-11）は別のページなので、今の設定の形だけを読む。
- **読み方**: カードを開いた時だけ裏で読む（365 日分を先に読まない。ページは端末にファイルで全部ある）。開いているページは今のセッションの物（保存前の線も入る）で、すぐ出す。ほかはファイルから裏で読み、読めた時に入れる（`CardPageReader`）。出すのは一番新しい答えだけ。カードを閉じた後、「全て消す」の後、カードを開いた後にアカウントの問いが出た後は、読んだ物を出さない。指か Pencil がカードに触れている間と巻きが動いている間は、離れるまで待つ。カードの間に iCloud で届いた・消えたページと、この端末が書いたページは読み直す。どのページにも書かない。
  - **予定のカードの、開いていない方のページ**（L306 の 2）: 週で開いた時は日のページ、日で開いた時は今の週の始まりの形の週のページ、月・年で開いた時は両方を読む。日は、開いているページにある予定の最初の箱の日、無ければ予定の始まりの日の 1 日だけ（日をまたぐ予定も 1 枚）。終日の予定は読まない。箱の場所は、そのページの日の予定を Kit の `WeekLayoutEngine`・`DayLayoutEngine` に渡して出し、推し量らない。その予定は、画面のページがその日を全部持っていれば画面の予定から、無ければカレンダーを 1 回だけ読む（`EventStoreModel.eventsForCard(from:to:)`。次の読み直しまで覚える。板の点の数には入れない）。聞くのは、ページのファイルがあって、カードが着いた後だけ（直し 3）。3,000 本のページの読みは、最適化した作りで Mac の上で中央値 0.94 秒（1 本 40 点・4.9 MB）、1.94 秒（100 点・11.7 MB）【事実】。9 割以上は `InkPageCodec` の JSON の読み解き。実機は【未確認】。
  - **入り方**: 読んでいる所は動かさない（`CardAnchor`）。読んでいる所より上に入る時は、枠の巻きが同じコマで同じだけ動く。余白に書いた後で余白が見えていれば余白を、カードの終わりまで巻いてあれば余白を止める。カードの頭を見ている時は下に入り、下の物が 0.3 秒【仮】で滑る（視差効果を減らす時とくるりの間は、すぐその場所に出す）。押してメモを開いた時は巻きを動かさない。
- **絵**: 凍結の `InkSnapshot`（PencilKit 自身の絵）で、集めた線の外接の四角のまわりに 12 lu を足して切り、カードの幅に収める。拡大は 2 倍まで（「このページ」は 3 倍まで）。縦に 96 lu を超える空きは畳み、畳んだ所に細い破線を引く。紙の面は絵の大きさだけで、左にそろえる【仮】。描くのは裏で、0.18 秒【仮】で現れる。場所は描く前に線の四角から決める。読むだけ（直すのは元のページで）。名は控えめに「そばに書いたこと」「ほかのページに書いたこと」（結びつけの誤りを吸収する）。
- 純粋な決め（どのページのどの線か）は Kit の `InkGather` に置き、表でテストする（列の境・高さの境・開いたページの「このページ」と除外・週の始まりの形。RF-13・RF-14）。
- **板の厚みの日の点**（§3.12）も同じ決めで「その日に手書きのある所」を数える。月・年の紙はカードを開く前に 365 日分が要るので、ファイルを読まずに済む `ReliefDayIndex`（`Caches` の日の表）から読む（§3.12）。

### 3.10 カードの余白（`CardMarginCanvas`・`CardPageKey`。0r-26・0r-27）

- 日のカード・予定のカードの下に「余白」（罫の欄。日 160〜210 pt・予定 160 pt、下の端まで書くと 80 pt ずつ伸びる、最大 +480 pt【見込み】）。余白は板の面（角 10 pt・0.5 pt の縁）に罫を引く。罫の間が 28 pt より狭くなる幅（iPhone）では 1 本おきに引き、下の縁に重なる最後の罫は引かない（`CardMarginRules.rules(height:scale:)`。描くだけで、線の座標と保存は替わらない。第 6 版）。2 枚目（週・日では 3 枚目）の `PKCanvasView`。
- **ページ**: 日のカードは `dc-YYYY-MM-DD`、予定のカードは `ec-<32 字の 16 進>`。マスは `note`（D78 §3.4）。**予定のカードはマスを `note:YYYY-MM-DD`（書いた時の予定の始まりの日）にする**（結び先の無い手書きを日のカードに出すのに日が要る。D78 の `note` から替えた。0r-27）。
- **座標（K-4）**: 余白の幅をいつも 1,000 lu とし、原点は余白の左上。カードの幅（iPad 720 pt、iPhone 約 380 pt）で倍率が替わるだけで、中身の長さや端末が替わっても線は流れない（D78 §9.3 の「幅に対する割合」をこの形にした）。
- **`ec-` の鍵**（第 3 版で直し、第 3 版の直しで繰り返しでない予定を分けた。L288 の 7・L289・0r-27・0r-63・0r-71）: **繰り返しの予定の回**（`hasRecurrenceRules` が真か `isDetached` が真）は、**系列の外の id**（`calendarItemExternalIdentifier` の末尾の `/RID=<数字>` を 1 回だけ切った物。末尾に固定した決めで、途中の `/RID=` と数字でない後ろは切らない。無ければそのまま）に `"\n"` と**回の日**を足して sha256、頭 32 字（小文字の 16 進）。**繰り返しでない予定は日を足さず、外の id だけの sha256**（別の日へ動かしても鍵は替わらず、余白は付いて来る。§1.4 の「予定を動かしても付いて来る」のとおり）。第 3 版の「繰り返しでない予定も同じ式（回の日 ＝ 始まりの日）」は、単発と終日の予定を日をまたいで動かすと鍵が替わり余白が離れるので直した【事実: `b/out/rp8/rekey-27.3.txt` の単発と終日の行。試しの鍵は日を繰り返しの時だけ足し、日をまたいで動かしても替わらなかった】。**回の日**は `occurrenceDate` を予定の時間帯（`timeZone`）で読んだ `YYYY-MM-DD`。終日の予定と、時間帯の無い予定（浮動の時刻）は端末の今の時間帯で読む（EventKit はこの 2 つの日時を端末の時間帯の壁の時計で渡すので、どの端末でも書いた日になる【推定】。時間帯の違う 2 台は【未確認】）。**鍵は保存の済んだ予定だけで作る**（新しく作った予定は保存が済んでから。保存の前の外の id は保存で替わる）。今の予定 id `calendarItemIdentifier@開始` は端末ごとに違う（`EventKitService.swift:732`）ので使わない。
  - **RP-8 の結果**（§3.17。手元のシミュレータのローカルのカレンダー）: (1) 保存の前の外の id は空でなく、その時の `calendarItemIdentifier` と同じ値で、保存で別の値に替わる【事実】。(2) 保存の後は、時刻を動かす・題とメモを替える・別のカレンダーへ移す・新しい `EKEventStore` で読む、のどれでも替わらない（終日も同じ）【事実】。(3) 繰り返しの「この回だけ」直した回は、外の id が「系列の外の id ＋ `/RID=`（もとの日時の秒）」に替わる【事実】→ 第 2 版の鍵は替わる。(4) 繰り返し全体の時刻を動かすと、どの回の `occurrenceDate` も新しい時刻に替わる【事実】→ 第 2 版の鍵は全部の回で替わる。(5)「この回から後」を直すと、後の回は新しい系列（外の id も新しい）【事実】。新しい鍵は (3)(4) と別のカレンダーへの移動で替わらず、替わるのは (5) の分かれた後の回だけ（記録から計算し直して確かめた）【事実】。
  - **限り**: 同じ系列の回が同じ日に 2 つある時（毎時の繰り返しなど。普通のカレンダーの繰り返しには無い）は同じ鍵になり区別できず、カードの余白は 1 枚にまとまる（消えない。L289）。繰り返し全体を日をまたいで動かした時、(5)、繰り返しの有無を替えた時（繰り返しでない予定に繰り返しを足した・繰り返しを外した）は「外の id が替わった時」の道（結び先の無い手書き）。**端末をまたいで時間帯が違う時に回の日が同じになるか**、外の id が端末をまたいで同じか、iCloud のカレンダーと iCloud でない別のアカウントのカレンダーで同じ形か、は【未確認】（ローカルのカレンダーは端末の外に出ない。§12.1・本人の表の行 11 と 13）。
- **外の id が無い・同じ鍵の予定が 2 つある時**: 外の id が無ければ `calendarItemIdentifier` で作る（その端末だけで結ばれる。ほかの端末では「結び先の無い手書き」に出る）。同じ鍵の予定が 2 つあれば（上の限り）、カードの余白は 1 枚にまとまる（消えない）。
- **外の id が替わった時**（カレンダーの側で予定が作り直された・「この回から後」を直した・繰り返し全体を日をまたいで動かした・繰り返しの有無を替えた・同期の後で id が替わった【端末をまたぐ形は未確認。本人の表の行 13】。別のカレンダーへの移動では替わらない【事実: RP-8】）: 前の鍵の `ec-` のページは、どの予定にも当たらなくなるので、そのマスの日の日のカードの「結び先の無い手書き」に出る（消えない・自動で付け替えない。K-2）。新しい鍵のカードの余白は空から始まる。1.8 では手で結び直す操作は作らない（後の版の候補）。
- **結び先の無い手書き**: `ec-` のページのうち、今の予定のどれの鍵にも当たらない物を、マスの日の日のカードに出す（読むだけ。消すのは中の線を消しゴムで）。別の日へ動かした予定の余白は、その予定のカードに出るので、ここには出さない（前後 1,400 日の、見せているカレンダーの予定を主スレッドの外で探す。`EventCardKeys`。分かるまでは出さず、見つからなければ出す）。決めは `CardMarginOrphans.unlinked(_:liveKeys:moved:)` の 1 か所（L306 の 3）。その日の線がある `ec-` のページは `InkGather` の答え（読むページは §3.12 の日の表 `ReliefDayIndex` から）、予定の鍵は `EventCardFacts.cardPageId` の答えで、ここで作り直さない。別の表は持たない。
- **保存**: カードが開いている間だけ、そのページの `OnePageSession` をもう 1 つ持つ（台帳は凍結の `InkLedger` をそのまま使う）。保存は今の `sync.save` の道（入口の `SpanGuard` が `dc-`・`ec-` を通すのは G8 の後）。項目の操作と同じく `updatedAt` を必ず上げる（約束 9）。
- 書くと板の厚みが 1 段上がる（豊かさの「カードの手書き +1」）。
- カードが開いている間、下のページ（紙・終日の欄）は書けない（幕で覆う）。書ける PencilKit は同時に 1 枚。画面にある `PKCanvasView` は紙・終日の欄・カードの 3 枚まで（D78 §9.3 の「2 枚まで」は終日の欄を数えていなかった。0r-26）。カードを閉じたら余白のキャンバスを捨てる。**RP-7 の結果**（§3.17。直しなし）: 紙のキャンバス 1 枚（400 本）の時から、帯（40 本）とカード（30 本の余白）を足した 3 枚で +11.3〜18.3 MB（16 回）、余白を 690 pt に伸ばしても最大 +19.7 MB で、40 MB 以下【事実】。カードを閉じて余白のキャンバスを捨てると 3〜7 MB 戻る【事実】。開け閉め 10 回で +0.4〜1.3 MB（溜まり続けるかは 10 回では言えない）【事実】。どれもシミュレータの数（L289）。
- `UIPencilInteraction` は今の 1 つ（凍結の `Ink/PencilInteraction.swift`）を、3 枚の面の共通の親（画面の根のビュー）に付けて配る。道具は画面で 1 つ。Pencil のダブルタップ・握りは、最後に書いた面の道具を替える（3 枚の面のどこで書いていても同じ道具）。**握りは、端末の設定が「消しゴムに切り替え」の時だけ道具を替え、既定（パレットを出す）では今の凍結のハンドラーのとおり何もしない**。
  - **RP-11 の結果**（§3.17。iPad のシミュレータ）: 3 つの `PKCanvasView` を置いた窓に、PencilKit が自分で足す `UIPencilInteraction` は 0【事実】。最後に書いた面を紙 → 帯 → カードと替えながら、ダブルタップ 1 回で道具の替わりは 1 回、3 枚とも同じ道具。カードを閉じて開き直しても今の道具【事実】。握りは設定の既定（`preferredSqueezeAction` が 5）で 0 回、設定を消しゴムへの切り替え（1）にした形で離した時に 1 回（3 枚とも）【事実】。合図が 2 回届かない事は、delegate を手で呼んだ試しなので【推定】（L289）。見なかった事: 面に書く合成の指はキャンバスが道具を始めないので delegate を手で呼んだ、Tap・Squeeze の値は UIKit が作れないので代わりの物を渡した、iPad 27.3 の握りの設定を替えた回は台への入れ直しが止まって回していない【事実】。本物の Pencil は本人の表で（§12.1）。
- **↶ ↷ は 1 本の並び**（`SurfaceUndoOrder`）: 紙・終日の欄・カードの余白の PencilKit の undo と、1.7 の項目の 1 枠を、書いた・操作した順に 1 本の列に並べ、↶ はその列の一番新しい物を、その面の undo で戻す（D78 §2.7 の「最後に書いた面から」を、面をまたいで続けて押した時も順が崩れない形にした）。カードを閉じた時は、カードの余白の分を列から外す（閉じたカードの線を見えない所で戻さない）。`SurfaceUndoOrderTests`（RF-28）。
  - **カードの間の ↶ ↷**（第 4 版の直し 2。【仮】のまま（L306 の 1）。目で見て決める）: 道具の帯は幕の下なので、見出し「余白」と同じ行の右に ↶ ↷（押せる所 44 pt、記号 20 pt。字の大きさでは大きくしない。名前は今の `toolbar.undo`・`toolbar.redo`）を置き、⌘Z・⇧⌘Z でも動く。並びの持ち主は画面に 1 つの `ReliefCardLive.undoBook`。閲覧専用では切る（⌘Z は今の `.undoRedo` のお知らせ）。紙と終日の欄は `ScreenUndoLine` が `ReliefCardLive.undoBook` に入れる（画面の `undoLine.use(reliefLive.undoBook)`）。カードが開いている間は、紙と終日の欄を順のまま飛ばす（幕の下の線を見えない所で戻さない）。1.5 の予定と 1.7 の項目の取り消しは並びに入れず、今の `undo()` の頭の行のまま（後に手書きが無い時だけ先に戻る）。

### 3.11 終日の欄に書く（`AllDayInkCanvas`・`BandInkSession`・`BandInkLayout`。D78 §9.2・M7_PLAN の 1-A。0r-28〜0r-32）

- **重なり**（下から）: 列の色と曜日の地（`AllDayBandView` の `.columns`）→ バー（`.bars`。今の SwiftUI のボタン。読み上げはここを読む）→ 帯の紙（書ける面、2 枚目の `PKCanvasView`）。紙の予定と手書きと同じ順で、書いた字はバーの上に見える。触れは全部いちばん上の帯の紙に来る。指・マウス・トラックパッドでバーを押すと、2 回目を待たずにそのバーが開き（`BandBars.open`）、押し続けるとバーのメニュー（`UIContextMenuInteraction`。中身は今の `barMenu`）が出る。Pencil はバーの上でも書くだけで、押しても押し続けても何も開かない。「指でも書く」オンの時は、バーの上で 10 pt 以上動いた指は線を書き、押しの点と、押し続けている間に付いた線は消す（紙の予定の押し方と同じ決まり）。投げなわはバーの上からも囲める。
- **書いている手の指**（第 5 版）: Pencil が触れている間と、離れて 0.5 秒（`ReliefNumbers.pencilQuiet`。指が離れた時刻で見る）の内の指は、バーのカード・終日の予定を作る画面・その日のページのどれも開かない（1.7 まではバーが今のボタンなので、手のひらの軽い触れでも開きうる【推定】）。バーの長押しのメニューは、Pencil が触れている間と離れて 1.5 秒（`liftPencilQuiet`。紙の止めて上へと同じ）の間は出ず、メニューが出る所で Pencil が触れても出ない。`PencilRecency.tapIsTheWritingHands`・`pencilWrites(within:)`。
- **位置**: 横の位置と倍率は紙に追随（キャンバスの今の `onViewportChange` の値を画面が帯のキャンバスへ渡す。ピンチ中の引き伸ばしも）。縦は帯の中で自前で巻く。帯全体は今の 35% の上限を保つ（`TegakiKit/Sources/Layout/AllDayBand.swift:278` の `heightCap`。Kit のテスト `AllDayBandTests.swift:221` が値を見る）。超えたら帯の中で縦に巻く。**書ける行の高さは `BandInkLayout`（と画面）で持ち、`AllDayBand` の `heightCap` とその式（:329）は替えない**（バーの段の高さは今の Kit の物、書ける行はその下に足す）。
- **高さ**: 予定 0 件の日も書ける行を出す（今の「高さ 0」をやめる。M7_PLAN の P-7）。バーの段の下に書ける行 48 pt 以上、下の端まで書くと 24 pt ずつ伸びる、最大 +144 pt。伸びるのは、手書きの下の端が行の下の端から 12 pt（`BandInkLayout.growMarginPoints`。K の【仮】の数。L293 の 7）の内に来た時。+144 pt より下にある線は、帯の中で縦に巻いて見る。『戻す』の行は 32 pt で、書ける行とは別に帯の下に足す。行を低くするのは、低くした行での紙の倍率でも、手書きの下の端が 12 pt の余白を保てる所まで（`BandInkFrame` の `before`・`under`）。全体表示では、行が高いと紙が縮み、線が上がって行がまた低くなり、止まらない深さがあるため。境目の近くでは、行が必要より 1 段（24 pt）高いまま止まる事がある。
  - **書いている間は高さを替えない**（第 5 版。`WritingHold`）: PencilKit は、キャンバスの場所か大きさが替わった時に書きかけの線を終わらせる【事実: 手元の実際のタッチ。終日の欄の下の端に書いてすぐ紙に書くと、紙の線が 0.34 秒で切れた】。だから、紙か終日の欄に Pencil（「指でも書く」オンでは指も）が触れた時から、最後に離れて 0.3 秒（`InkCanvasView.settleDelay`）までは、書ける行・バーの段・「戻す」の行のどれも、増えも減りもしない。待った物は、手が休んだ時に 1 回で替わる。別の週・日へ移った時は待たない。iCloud から届いた線と予定の替わりも同じ。
- **マスと原点（K-4）**: 週は `wa-<週の最初の日>` のマス `band:YYYY-MM-DD`（列ごと、x は列の左端から、幅は今の週の列の lu）、日は `da-YYYY-MM-DD` のマス `band`。**`wb-`・`db-` を使わない**: 凍結の KitChecks（`SpanInkChecks.swift`、`TESTS_1_3`）が `wb-2026-11-02`・`db-2026-11-02` を「書く形でない」「断る」と決めており【事実: :151 ほか】、`SpanChecks.swift` も `wb-2026-11-09` を断る計画を見る【事実: :260】。G8 で書く形にすると凍結のテストが落ちる（0r-48）。
- **週の始まりとページの名前**: `WeekStartImpact.weekPages` は `wa-` も週の始まりの形で数える（週の始まりを替える時の「見えなくなるページ」の数に入る）。`StrokeBudget.pageLabel` に 4 つの新しい形の言葉（線の数の上限のお知らせ・大きな取り込みの確かめで出る）。言葉は KitStrings の `kit.budget.page.weekBand`（週の範囲）・`dayBand`（日付）・`dayCard`（日付）・`eventCard`（引数なし）。日付は曜日も祝日名も無い形（`DateText.plainDay`）、週の範囲は今の週のページと同じ形で、月曜始まりか日曜始まりかは `wa-` の日付から読む。`wb-`・`db-`・形の違う id は今までどおりそのまま返す（X で済み、13fe939・cb911bc）。どちらも凍結でない Kit の関数に新しい行で足す（今の 4 種の答えは替えない）。`weekPages` は K で済み（caa62c1）。`pageLabel` の 4 つの言葉と `PageLabelTests` は、KitStrings の鍵が要るので 1.8 の D2 で役 X がする（L293 の 8・0r-82。それまでの言葉は今の形の言葉）。原点（lu）は**帯の上端**から固定（D78 §9.2）。手書きはバーの上に重なり、バーの上にも書ける。帯の高さが pt で替わっても線は lu で動かない。
- **保存とセッション**: 画面は「ページの状態の組」を 2 つ持つ（格子用・帯用）。横つなぎも 1 ページの道も、帯は同じ `BandInkSession` 1 つを使う（1 ページの道は 1 ページだけの窓）。`SpanSession.swift` と `OnePageSession.swift` は替えない。凍結の `InkLedger`、`SpanComposer` の `deltas`・`unroutedNames`・`apply`、`SpanGuard` はそのまま使う。`SpanComposer.compose` は `wa-`・`da-` を読まないので、窓の 1 枚は `BandInkSession.ledgerPage()` が組む。帯のセッションの書く順は格子と同じ（D8）: 線が増えたページを先に書く。ページをまたぐ移動で線が減ったページは、移った先を書けた後に書き、先を書けない間は書かない（ディスクに 2 つ残っても、0 にはしない）。凍結の `InkCanvasView` を 2 つ目として使う道は取らない（追随の入力で付け替えの行が増える。0r-29）。
- **書き戻しの守り**: 差分は帯のセッションにだけ当てる。保存・ずらし・裏へ回る・全て消す・アカウントの切り替えの入口は、格子と帯の 2 つのセッションを同じ順で扱う（B_DESIGN §2.4 の 5・7）。帯には受け箱が無い。キャンバスの変化はその番のうちにセッションへ渡し、保存と絵の入れ替えの前にキャンバスをもう 1 度読む（`collect`）→ 安全網の merge → dirty を保存。順は格子 → 帯。iCloud でページが消えた時は、そのページの線と ↶ ↷ の履歴だけを捨てる。`epoch` は上げない（ほかのページの書きかけを残すため）。`epoch` を上げるのは、全て消すと、消して始めるの時だけ。
- **道具**: ペン・マーカー・消しゴム・投げなわ・↶ が帯でも効く。投げなわは帯の中だけ（キャンバスをまたげない）。予定ツールは帯では効かない（M7_PLAN の「なぞると終日予定を作る」は 1.11 へ。0r-30）。
- **列のタップ**: 帯のキャンバスの指とポインタだけのタップ（`allowedTouchTypes = [.direct, .indirectPointer]`。Pencil は入れない）で受け、今の `onColumnTap` を呼ぶ（終日の予定を作る）。「指でも書く」オンはその点を消す。PencilKit は点をタップの後に知らせることがある（日の欄・ダブルタップ）。帯は最後のタップの場所と時刻を覚え、タップの終わりまで（2 秒前から）に書き始めた、幅と高さが 16 pt 以内・タップから 24 pt 以内の線は、届いた時に消す（↶ の 1 歩にせず、ページも書かない。次の指が帯に触れている間に届いた点だけは、離れてから消し、↶ の 1 歩になる）。タップの後に書き始めた線は残す（Pencil の点も）。「指でも書く」オンの所では、指が降りた所から 10 pt（`PencilRecencyBook.tapSlop`）以上動いたらタップにしない（UIKit の既定は 45 pt で、短い一画のたびに予定を作る画面が開くため）。オフの所は UIKit の既定のまま。週の列のダブルタップ → その日のページ（今どおり）。Pencil の 2 回のタップは点が 2 つ（M4C-15 の例外は無くなる）。
- **ページの PDF**: 週・日のページの PDF に、帯の手書きを帯の位置に重ねる（`Export/PDFPageRenderer.swift` の帯を描く所）。描くのはそのページ（`wa-`・`da-`）の線だけ。隣のページから越えてきた線は描かない。
- **昔の帯の手書きを戻す**（P-7。0r-31）:
  - 候補 ＝ `w-`・`d-` の `grid` の線のうち、書いた時刻（`t`）が 2026-10-12 0:00 から 2026-10-16 0:00 の前（日本時間。終日の帯が紙にあった日）で、Web から取り込んだ線でなく、全体が 0:00 の上端の旧帯の高さに収まるもの。時刻が無い・おかしい線は出さない（消えも動きもしない）。旧帯の高さ ＝ `min(800, max(60, 段の数 × 25（日は 24） ＋ 30))` lu。手書きで伸びた分は数えない。伸びた所に書いた線は候補に出ない。押すまで何も動かさない。`BandMigration` は id も y も保ったまま x だけずらした（週は 64 ＋ 列 × 190.857… lu、`TegakiKit/Sources/InkModel/BandMigration.swift:22-53`【事実】）ので、逆の計算で元の列に戻せる。
  - 入口: 週・日のページで候補がある時だけ、帯の中に小さな行「以前この欄に書いた手書きがあります（戻す）」を出す（閉じたら同じページでは出さない。閉じたページの一覧は UserDefaults の新しい鍵 `relief.bandRestore.dismissed`）。設定 › 表示 の「以前の終日欄の手書きを戻す」の行と説明も、設定の後ろに見えている週か日のページに候補がある時だけ出す（`BandRestoreBook.has(on:laneCount:)`。欄の行を × で閉じたページでも、設定の行は出る）。App Store の版から使い始めた人には、どちらの行も出ない。
  - 押すと紙を 0:00 へ送り、行の下の小さな板に、候補の線だけの絵を薄い色の地で見せ、『戻す』『やめる』を出す（`PaperViewport` に縦の位置が無いので、紙の上では光らせない）。閲覧専用の間は行を出さない。「戻す」で、新しい id で `wa-`・`da-` の `band…` へ写し（帯の保存が済んでから）、元に墓標を付ける（K-2。帯の保存に失敗したら墓標を付けない）。戻したものを元へ返す操作は作らない。「戻す」の後は ↷ を終わらせる（写した線を ↷ で 2 重にしない。第 5 版）。
  - **写しの id は元の線の id から作る**（第 5 版。0r-87）: `band-` ＋ 元の id（元の id が 100 バイトを越える時は、その sha256 の 16 進）。だから、2 台で別々に「戻す」を押しても、帯の保存と墓標の間にアプリが終わってもう 1 度押しても、線は 1 本になる。その写しが帯で消されていれば（墓標）、`band2-`、`band3-`… の次の id にする（消した線の元がまだ 0:00 の上にあれば、戻せる）。元に墓標を付けられない時は、写しは残し、もう 1 度押せる（写しを消すと、ほかの端末で戻した同じ線も消えるため）。
  - 「もう 1 台も 1.8 にしてから押してください」と書く（1.7 までの端末では元の場所から消え、新しい欄は見えない。K-8）。
  - **行の見た目**（第 5 版【仮】）: 行は高さ 32 pt。字は板の面の色の小さな紙の札（左右の余白 8 pt、幅は 420 pt まで【仮】）に載せ、行の地は紙の端で終わる（立体オフでは今の紙の色で端から端まで）。問いも同じ紙の面で、行も問いもダークモードで明るいまま。行の字は xLarge まで、問いの字は accessibility1 まで（それより大きいと「戻す」「やめる」が iPhone の道具の下に隠れる）。行の 2 つのボタンは、長く押すと大きな字で見える。
- **落とし所**（0r-32。D78 0p-26）: 帯のキャンバスだけを外して出せる形で作る（`ReliefFeatures.bandInk`、§8.5）。遅れたら 1.8.1 へ。外した時は帯は今の形（予定 0 件で高さ 0、列のタップは今の SwiftUI）。

### 3.12 板の絵（`ReliefPaper`・`ReliefLevel`。D78 §8.1。0r-17〜0r-19）

**段の式は 1 つ**（`ReliefLevel.of(score:)`、Kit）: 点 s が 0 → 平ら、0 ＜ s ＜ 1 → 1 段、1 ≦ s ＜ 2.5 → 2 段、2.5 ≦ s → 3 段。点の数え方はページの種類で 2 つ（下の表）。第 1 版の「月は数 n で 1〜2 / 3〜5 / 6 以上、週は ≤1 / ≤2.5」の 2 つの式と、「月・年はそのページの中身だけ」をやめた（本人向けの「予定・手書き・写真などがある日」と、確かめ表の「書くと厚くなる」を本当にするため。§14）。

| ページ | 板になる物 | 点 s（`ReliefLevel.of(s)` で段に） |
| --- | --- | --- |
| 月 | 日の点 s ＞ 0 の日のマス（空の日は平ら）。厚みは月 3 / 4.5 / 6 lu（第 3 版で足した。0r-59） | **日の点** ＝ 0.5 × 予定の数 ＋ 1 × 手書きのある所の数 ＋ 0.5 × 項目の数。手書きのある所は、その日に線のある所を 1 つずつ（年のマス・月のマス・週のその日の列・日のページ・終日の欄 `wa-`／`da-`・日のカードの余白 `dc-`・その日の予定のカードの余白 `ec-`。どのページのどの線かは §3.9 の `InkGather` と同じ決め）。項目は `day` がその日の物を、どのページの物も（開いているページはセッションの今の中身から、開いていないページは `ReliefDayIndex` の表から。どちらも `ReliefDayTable` の 1 つの決め） |
| 年 | 同じ（存在しない日の斜線は平ら） | 月と同じ日の点（ほかのページも数える）。厚みは控えめ（年 2 / 3 / 4 lu） |
| 週 | 時刻のある予定の箱は全部（少なくとも 1 段）。終日のバーは薄い板。見出しの日付は日の点 s ＞ 0 の日だけ | **予定の点** ＝ メモ +1、メモ 300 字超 +1、座標のある場所 +1、URL +0.5、場所の字 +0.5、そばの札・PDF 0.5 ずつ、そばの写真 1 ずつ、そばの手書き +1、カードの余白の手書き +1。段 ＝ max(1 段, `of(s)`)（週 3 / 4.5 / 6 lu）。座標と場所の字の両方がある場所は 1.5（1 つずつ足す。K の読み。【仮】。L293 の 7） |
| 日 | 週と同じ（箱が広い）。上の見出しの帯 | 週と同じ。右のメモの列で予定と同じ高さに書いた手書きも「そば」（日 4 / 6 / 8 lu） |

- **ほかのページの日の表**（`ReliefDayIndex`、`Views/ReliefDayIndex.swift`。第 3 版で形を替えた。L288 の 2・0r-57）: 日 → 手書きのある所（ページの種類の組）・項目の数。`Caches` のファイル 1 つ（作り直せる覚え。同期しない、保存の名前に数えない、ファイルの日時・大きさの API を使わない）。**保存した表を起動の時に読み、ページを保存した時・届いた時・消えた時に、そのページの分だけ直す**（ページ id ごとの差し替え。`PaperItemsBoard.didChange` のページ id も同じ）。**表が無い・形が古い時だけ**、全ページから裏で 1 回作る。作り終えるまでは、ほかのページの手書きの点を出さない（そのページの中身と予定・項目の点だけで描き、出来たら 1 回描き直す。§0.1 の「初めて開いた時だけ」）。開いているページの分はセッションの今の線から（保存前の線も数える）。月・年の紙はこの表とそのページの中身から日の点を出し、`ReliefStyle.dayLevels` に入れる。表の決めは Kit の `ReliefDayTable`（`TegakiKit/Sources/InkModel/ReliefDayTable.swift`、K）に置き、`ReliefDayIndex` は `Caches` の読み書きと呼ぶ所だけ。`ReliefDayTableTests`（Kit）と `ReliefDayIndexTests`（保存した表を読んで差分だけ直す道で全部のページを読まない事・1 ページの差し替え・形が古い時の作り直し・週の始まりの形・消えたページ・下の時刻の読み直し。RF-45）。
  - **起動の時の読み直し**（第 4 版。L293 の 5・0r-80）: ページの保存と表の書き込みの間にアプリが落ちると、表がそのページの分だけ古いまま残る。だから起動の時、**表を書いた時刻より `updatedAt` が新しいページ**も読み直す（そのページの分だけ差し替える）。表は書いた時刻を持つ（`ReliefDayTable` の形に足すか、`ReliefDayIndex` が別に持つかは役 D と K が決める。形の版 `formatVersion` を上げたら、古い表は全部を 1 回作り直す道に入る）。ページの `updatedAt` を、ページのファイルを全部開かずに読む道は今の `InkPageStore` に無い（`allPageIds()` だけ）【事実: `Persistence/InkPageStore.swift:43`】。D は、全部のページを開かない形（ファイルの日時・大きさの API は使わない。上の決まり）で作り、作った形をまとめの時にリードへ知らせる（§12.1 の 27）。
  - **今の週の始まりの形だけ**（第 4 版。L293 の 4・K-11・0r-78）: 日の点・カード（§3.6）・集める（§3.9）が数える週のページ（`w-`・`wa-`）は、**今の週の始まりの形の物だけ**（`ReliefDayTable.day(_:weekStart:excluding:)`・`days(weekStart:excluding:)` が、もう一方の形の週のページを除く。K で済み）。1.7 の `DayContents` は替えない（1.7 の後は凍結のつもり）。`DayContents.make` は週の始まりを見ず、渡されたページを全部数える【事実: `TegakiKit/Sources/InkModel/DayContents.swift`】。**1.7 の設定の数との違い**: もう一方の週の始まりの形の `w-`・`wa-` のページにだけ手書きがある日は、1.7 の `DayContents` では「手書きあり」、1.8 の板・日の要素・カードでは手書きなし（そのページは今の形では見えないので）。1.8 の読み上げの数（§3.15）は `ReliefDayTable` から出す。**アプリが `DayContents.make` を呼ぶのは 4 か所**（第 4 版の直し 2。`r18-w-int2`【事実: grep】）。2 か所は今の形のページだけを渡すので、答えは `ReliefDayTable` と同じ: 日のカードの札（§3.6）、板とタップの「中身のある日」（1 日ずつ。開いているページだけ。ほかのページは表）。2 か所はページを渡さず、予定を数えるだけ: ‹ › の並び（`ReliefDayMap.every`）、日の点（`ReliefDayScores.dayScores`）。1.7 の V の木で呼ぶ所が増えていたら S0 の (g) で見る。
  - **多くの日を 1 回で**（第 4 版の直し 2）: 年は 366 日（年の窓はその 3 倍）を聞くので、開いているページの線を日ごとに読み直さない。線 3,000 本の年のページで、日ごとに読むと 1 ページ 2.6〜3.2 秒・窓 19 秒、1 回で読むと 22 ms・55 ms【事実: 手元の Mac、-O、予定 1,000】。カードの ‹ › の並び（`ReliefDayMap.every`）と日の点（`ReliefDayScores.dayScores`）は `ReliefDayTable(reading:)` で 1 回だけ読む。
  - **RP-3 の結果**（§3.17）: 2,000 ページ（年 6・月 72・週 626・日 1,000・`wa-` 150・`da-` 50・`dc-` 60・`ec-` 36）を全部読んで作ると、普通の量（1 ページ 30 本 × 40 点、18.8 MB）で 11.4〜12.9 秒、多い量（120 本 × 60 点、109 MB）で 71.9〜74.8 秒【事実】。時間の 9 割は Kit の `JSONValue.parse`（11.8〜12.2 秒）で、並べても速くならない（8 コアで 1.2 倍以下）【事実】。保存した表を読み、変わった 20 ページだけ読み直す形は 0.14〜0.26 秒【事実】。第 2 版の「起動の後に裏で全ページから 1 回作る（2 秒まで）」は越えるので、この形に替えた。シミュレータの CPU は M1 で、実機はこれより速い見込み【推定】。
- **確かめ表との突き合わせ**（`ReliefScenarioTests`。§9 の行と同じ見本の予定・線・写真を置き、段の前後を見る。第 1 版の式では行 5・7 で厚くならなかった）:

| §9 の行 | 板 | 前の点 → 段 | 後の点 → 段 | 第 1 版の式では |
| --- | --- | --- | --- | --- |
| 5（週、「りったい2」のそばに Pencil で「て」） | 予定「りったい2」（メモ・場所なし） | 0 → 1 段 | そばの手書き +1 ＝ 1 → **2 段** | ≤1 のまま 1 段（厚くならない） |
| 7（月から開いた日のカードの余白に「メモ」） | 3 月 8 日（予定 2・週の列の手書き） | 0.5×2 ＋ 1 ＝ 2 → 2 段 | ＋ `dc-` 1 ＝ 3 → **3 段** | 月のページの中身だけ（n＝2）で 1 段のまま |
| 14（3 月 4 日に写真を貼る） | 3 月 4 日（空） | 0 → 平ら | 0.5 → **1 段**（板になる） | 1 段（同じ） |

  RF-12 はこの表の 1 行目の境を壊す変異。

- **面はその場、厚みと影は下へ**: 手書きは紙の上の別の層なので、面を動かすと線とずれる。縁と影は面の下・マスや箱の内側に食い込ませて描く（隣のマス・下の予定に重ねない）。月と年はマスの内側に 2〜4 lu の余白を取り、そこに縁と影を置く（手書きはマス相対なので動かない、K-4）。
- 光は上から 1 つ。影は下へ、温かい茶色、小さく。角は連続曲線。
- **描く層**（下から）: 紙 → 日の板 → 1.7 の項目 → 予定の板 → **今の線** → 手書き。今の線はいつも予定の箱・板の上（1.7 と立体オフと同じ。今の時刻が板に隠れない）。`ReliefPaperTests` が層の順を留める（今の線の画素が予定の板の画素の上にある。RF-29）。1.7 の紙の 3 つの部分（§1.5 の 3）にあてると、日の板は紙（`PaperView.draw` の `drawPaper` の後）、1.7 の項目は項目の層（`PaperItemsStage`）、予定の板と今の線は予定の層（`PaperEventsLayer` の `drawEvents`。箱を板にし、今の線はその後）。項目が無い紙は 1.7 では層を作らず、紙が 1.6.1 の形で予定も描く【事実: `Paper/PaperItemsLayer.swift:8-12`、2523a11】ので、その時は予定の板と今の線も紙の中で同じ順に描く。
- **年の速さ**: 一覧の倍率では年の紙全体が 1 つの窓に入り、1 回で 365 日分を描く。板を 1 日ずつ `setShadow`・グラデーションで描かず、色ごとに 1 つのパスで塗る（縁を全部で 1 回、面を段ごとに 1 回、光の線を 1 回、粒を色ごと）。年はぼかし無し（平らな面 ＋ 1 px の光 ＋ 縁）。
- **細い形で塗る**（第 3 版。L288 の 2・0r-58）: 板の側面は「面の下に厚みの分だけ出る帯」だけを塗る（面と同じ大きさの板を面の下に丸ごと塗らない）。角は円（`CGPath(roundedRect:)`）。1 lu が 1 画素より小さい倍率では縁の線を描かない（側面の帯と光の線で縁が見える）。月・年・週・日とも同じ。
- **速さの関門**（0r-17・0r-60）: **iPhone・一覧の倍率・1 ページの道で、30 回描いた中央値が 16 ms 以下**（16 ms は第 2 版のまま。統計を決めた。L289）。p95 と最大は記録する（関門にしない）。D1 の手元の通しで測る（§8.1 の 13）。iPad 13 の一覧（細い形 12.1〜17.5 ms、第 2 版の形は 22 ms まで）と、iPad の横つなぎの窓の 1 ページ 8 ms は関門にせず、危険 R5 と本人の表の行 9・21 で見る【見込み】。
  - **RP-3 の結果**（§3.17。iPhone 17 のシミュレータ、一覧の倍率、見本の年 200 日・月 19 日・週 26 の箱）: 第 2 版の形（まとめて塗る）の 1 回の描きは中央値で年 9.4〜10.3 ms・月 8.6〜10.2 ms・週 7.8〜8.2 ms（p95 の跳ねは月 17.3 ms・1 回目の週 21.1 ms）【事実】。細い形は年 5.3〜5.7・月 7.0〜7.6・週 6.7〜7.2 ms（p95 5.5〜8.0、最大 8.6）【事実】。比べの 1 日ずつ影とグラデーションは年 16.8〜18.5 ms【事実】。iPad 13 の一覧（画素は iPhone の 2.5 倍）は第 2 版の形 12.4〜22.0・細い形 12.1〜17.5 ms（細い形の iPad 27.2 の週は p95 22.7・最大 27.5）で、8 ms を越える【事実】。数は中央値（L289）。月の厚みは第 2 版に数が無く、試しは 3 / 4.5 / 6 lu で描いた。
  - **読む倍率の窓**: `PaperView` は見えている所の 2 倍の窓を描き直す。iPhone の年の読む倍率では窓が 2412 × 5244 画素になり、板だけで第 2 版の形 42.9〜46.3 ms・細い形 30.1〜34.8 ms（月 15.9〜20.8・週 12.1〜15.1）【事実】。iPad 13 の年の読む倍率の窓は、細い形 47.9〜50.4 ms・第 2 版の形 68.6〜72.4 ms（月・週の窓は 5.5〜9 ms）【事実: `b/out/run-b/*-rp3b.txt`。L289】。関門（一覧の倍率）の外だが、送りの途中でこの描き直しに当たると 2〜3 こま（iPad の年は 3 こま）落ちうる（R5。本人の表の行 21）。
- **週・日の速さ**: ぼかし影は 9 分割の影の画像 1 枚を押すだけ。箱の幅か高さが画面で 31 pt より小さい時は、画像をつぶさずその割合だけ小さくして押し、下げる分もぼかしの内に収める（短い箱の影が台形にならない）。
- **書いた後の速さ**（直し 3）: 線を 1 本足すたびに、紙に出ている全部のページを読み直さない。変わったページだけを読み、ほかのページの答えは前の物を使う（`ReliefReads`）。変わった 1 ページも、日ごとの線の数は 1 回の読みで出す。最適化した作りの Mac の上の中央値で、月の窓 3 枚（1 枚 2,000 本）に 1 本足した時 61 → 4 ms、週の 6,000 本に 1 本足した時 41 → 4 ms【事実】。実機は【未確認】。
- 見出しの日付の板は、列が画面で 60 pt より狭い時、小さい形にする（角 7 pt、側面 0.75 / 1.25 / 1.75 pt、影は黒の 10%・ぼかし 1.5 pt・下へ 1 pt）【仮】。その時、週の見出しの曜日は 11 pt、数字は 17 pt、今日の丸は 26 pt（曜日の印が 2 字の言葉では 24 pt）にして、板の端に付けない【仮】。曜日の字は「…」で切らず、幅で短い形を選ぶ（リードの決め 2026-12-24）。終日の欄の「終日」は、狭い列では小さくして全部見せる（立体オンの時だけ）。
- 日のページは、今日でも紙に今日の色を敷かない（土日・祝日の色は敷く。今日が土日・祝日の時も。直し 3）。今日は見出しの丸と今の線で分かる。
- **年の今日の枠**（第 6 版）: 今日のマスが板の時は、青い枠を板の面の丸い角に沿わせる（`ReliefPaper.todayRing`）。板でない日は 1.7 の四角のまま。
- 年のページでは、時刻の予定だけの日も中身のある日（板・タップ・‹ ›）に数える。年のページで開いた日のカードと、その上の予定のカードは、その日の時刻の予定も読む（`EventStoreModel.eventsForCard(on:)`）。
- **年の時刻の予定**: 今は年で終日だけを読む（`Calendar/EventStoreModel.swift:176` の `allDayOnly: kind == .year`）が、EventKit は時刻の予定も返し、ループで捨てている（`EventKitService.swift:156-163`）【事実: D78 §10.2】。同じループで日ごとの小さなまとめ（数・色 3 つ。豊かさは役 D の `YearTimedNote` に残すが、年の紙は使わないので `YearDaySummary` に入れない。第 4 版の直し 2）を残し、画面が `ReliefStyle.yearSummaries` に入れる（紙の中身の型に足さない。§2.1。問い合わせは増えない）。年の日の点の「予定の数」にも数える。粒（色 3 つまで）で見えない時刻の予定が分かる。
- **週・日の豊かさ**: 同じく今のループで、予定ごとのメモの字数・座標の有無・URL・場所の字を残し（`LayoutEvent` は替えない、`TegakiKit/Sources/Layout/LayoutEvent.swift`）、画面が予定の点を出して `ReliefStyle.eventRelief` に入れる（紙の中身の型に足さない）。そばの項目・手書き・カードの手書きは画面が `DayContents`・`InkGather` で足す。
- **過ぎた・今**: 過ぎた予定は面を淡く（色 6%）、今の予定は予定の色の輪（画面で 2 pt。縮めた紙では倍率 × 4 pt、1.25 pt まで細くする【仮】）。今の線と同じ毎分の描き直しに乗せる（回数を増やさない）。`ReliefStyle.now` は週・日のページで、今日が紙に出ている時だけ入れる（ほかは nil。毎分の描き直しをしない）。
- **書くと弾む**: 書いて段が上がった板は、重ねの層の写しで 0.25 秒だけ小さく（1.03 倍）弾む（紙は 1 回描き直すだけ）。弾むのは、手が 0.6 秒休んだ後（書く手の下で動かさない）、この端末で 3 秒以内に書いた分だけ（iCloud で届いた線・予定の替わりでは弾まない）、1 度に 3 枚まで（それより多い時はページ全体の替わりと見て弾まない）。触れたらすぐ消える。写真の手順・動きを減らす時・カードの間は無し（直し 3【仮】。0r-85）。
- **PDF の書き出しは平ら**（`relief` は nil のまま）。
- **1.7 の項目と一緒に出す時**（第 6 版。1.7 の「項目の上の予定の小さい絵」と「直した紙」）: 決めは §18.7 の 3。直した紙（`PaperMendLayer`）は、直す場所を上下左右 1 px 広く描いてから元の場所で切る（場所の端が終日の帯の縁の線のすぐ隣に来ると、その線が 1 画素の行だけ欠けたため。約 750 の状態のうち 1 つ【事実: 見直し `rev-on17`】）。

### 3.13 色合い（`ReliefPalette`。D78 §9.1。0r-20・0r-21）

| 役 | 今【事実】 | 1.8（立体のマス オン） |
| --- | --- | --- |
| 机（紙の外） | #ecebe6、暗い時も同じ（凍結の `Ink/InkCanvasView.swift:335-339`） | 明るい時は #ecebe6 のまま。**暗い時だけ #1c1c1b**（立体オンの時だけ。キャンバスが `paperRelief != nil` の時に机の色を明暗で替わる色にする、R8-10。立体オフ・PDF・凍結のテストは今の #ecebe6 のまま）。紙 #f9f8f5 と暗い机のコントラストは 16.1:1（明るい机 #ecebe6 と暗い机でも 14.3:1）で、紙の端がはっきりする |
| 紙 | #fffdf8（`PaperPalette.paper`、`Paper/PaperView.swift:72`） | #f9f8f5（紙の粒は 1.8 では描かない。要るかどうかは D1 の写真と本人の表で決める） |
| 板の面 | — | #fffefc、上に白い光 |
| 字 / 控えめ / 薄い | #1f2937 / #4b5563 / #9ca3af | #1d1c1a / #6f6b63 / #9f9a90 |
| 線 / 強い線 / 罫 | #e5e7eb / #d7dade / #ebe7de | #e8e5de / #d6d2c9 / #efede8 |
| 日曜・祝日 / 土曜 / 強調 | #dc2626 / #2563eb / #2563eb | #c4463c / #3563c4 / #2f66d0 |
| 今の線 | #dc2626 | #e5463b |
| 予定の箱 | 予定の色 α.85 の塗り ＋ 白か濃い字（`PaperPalette.readableText`、`Paper/PaperView.swift:126`） | 面 ＝ 予定の色 12% ＋ 板、字 ＝ 同じ色相の暗い色、縁 ＝ やや暗く。過ぎた予定 6% |
| 文字の札（1.7 の 5 色） | 1.7 の値 | 1.8 では 1.7 の値のまま（整えるのは後の版。名は替えない、約束 5） |
| 暗い時 | 紙は明るいまま（キャンバスは `.light`、:768）。机も明るいまま | 紙とカードは明るいまま。机（R8-10）・幕・月の曜日の行だけ暗く（立体オンの時だけ。オフは今どおり）。年・週・日の見出しと終日の欄の地は、紙の幅の上だけ紙の色で、その左右は机の色（明るい時 #ecebe6、暗い時 #1c1c1b） |
| 月の曜日の行 | 今の色 | 地 #f3f1ec（暗い時 #1c1c1b）、曜日 #1d1c1a（#f4f2ed）、土曜 #3563c4（#6f9bff）、日曜 #be4239（#ff8a80）、横つなぎの月・年の札 #6f6b63（#b9b4aa）【仮】。日曜の赤は、この地の上で 4.6:1 になるよう #c4463c より少し濃くする |

- **カードの色**は明るい時も暗い時も同じ（`CardLook`）: 本文 #1d1c1a、控えめな字 #6f6b63、押せる字 #2f66d0、祝日・今・いまここ・地図の印 #be4239（#c4463c より少し濃い。薄い地の上でも 4.5:1 になるように。直し 3）、面 #fffefc、縁 #e8e5de 0.5 pt。中身の札（予定 n・手書き・写真 n…）の地は本文の色 4% と 0.5 pt の縁、静かなボタン（「この日のページへ」「予定を編集」「複製」など）は押せる字の色を薄くした地（直し 3【仮】）。システムの `.secondary` は紙の上で薄くなる（3.26:1）ので、カードでは使わない。地図の絵も明るい時の物を頼む。カードの面は、カードに載る前の最初の描きから明るい。予定のカードの「今」の札は、#be4239 の地に白い字（日のカードの「いまここ」と同じ）。

- **縁の色の割合**（第 4 版。L293 の 7）: 予定の箱の縁は、予定の色を地に 30%（過ぎた予定は 15%）重ねた色（`ReliefPalette.edgeShare`・`pastEdgeShare`。K の【仮】の数で、上の表に無かった。D1 の写真と本人の表で決める）。コントラストを上げる時は字の色。
- `EventTint`（Kit）: 予定の色から面・字・縁を作る。字と面のコントラストは 4.5:1 以上、コントラストを上げる設定では 7:1 と 1 pt の実線の縁。満たせない色は字を暗い方へ寄せ続け、それでも足りなければ黒 #1d1c1a。表のテスト（iOS の標準のカレンダーの色 7 つ、灰、黄、白に近い色、黒に近い色、壊れた hex）で 4.5:1 と 7:1 を確かめる（RF-11）。
- **描く字の濃さ**（第 6 版。リードの決め。0r-92）: 週・日の予定の板と、月の棒・チップ・終日のバーに描く字は、題も時刻も、過ぎた・今・これからの予定のどれでも、**描いた後の色で**面に対して 4.5:1 以上、コントラストを上げる設定では 7:1 以上にする。濃さ（過ぎた予定 0.74・時刻 0.92・過ぎた予定の時刻 0.68）は上の望みの数で、その色で足りない時は、足りるまで濃くする（`ReliefPalette.wordStrength(_:on:increasedContrast:)`。Kit）。過ぎた予定は、字でなく淡い面（6%）と淡い縁で見分ける（日のカードの行と同じ。§3.6）。
  - 直す前は、写真の画素で過ぎた予定の時刻が 3.83:1、題が 4.47:1 だった【事実: 見直し `rev-uici`】。
  - テストは、描いた絵の画素で確かめる（`ReliefDrawnTests`。`ReliefPaletteTests` の全部の色・壊れた hex・過ぎた／今／これから・コントラスト 2 通り）。式だけのテストは `ReliefPaletteTests.testTheWordsKeepTheContrastAtTheirStrength`。
  - 月の外の日の棒とチップは、1.7 と同じく全体を 55% に淡くする（1.7 の月の外の淡さのまま。この 4.5:1 の決めの外）。
- 全部のページの予定の見え方（月の棒・チップ、年のチップ、週・日の箱、終日の帯）が替わる。立体オフでは今の色。暗い時の、横つなぎの月の見出しの字も、オフでは 1.7 の色のまま（リードの決め 2026-12-24）。
- 暗い紙は入れない（§1.4）。

### 3.14 設定と既定の絵（0r-22・0r-23）

- 設定に新しい節「表示」（`SettingsScreen.inputSections` の最後、「利き手」と「ページ」の間。`Form` の 9 つの並びは替えない）を足し、「**立体のマス**」を置く（既定オン。UserDefaults の新しい鍵 `relief.enabled`。`Persistence/ReliefChoice.swift`）。オフは今の平らな紙・今の色。**タップでカードを開くのは設定と別で、オフでも開く**（D78 §8.7。止めて上へでも、板の絵は出さずに開く。リードの決め 2026-12-24）。終日の欄とカードの余白もオフで使える。
- **描く部品の既定の引数は今の絵**: `PaperView` の `relief`（nil）、`AllDayBandView` の `relief`（nil）と `layer`（`.all`）、`StickyHeaderView` の `relief`（nil）は、既定なら今の絵を 1 バイトも替えない（1.3 の `span: PaperSpan? = nil` と同じ作り）。凍結の画素のテスト（`PaperSpanTests` の帯・見出し・窓の 1.2.3 の写し、`PaperViewTests`、`MemoPaperDrawTests` ほか）はこの既定で描く。
- 値を入れるのは画面だけ: 紙はキャンバスの新しい引数 `paperRelief`（R8-2）、帯と見出しは画面が直接。設定の値は画面が読み、`ReliefStyle` を作る（アクセシビリティの設定の替わりで作り直す）。
- **写真の手順**（`ScreenshotMode`。0r-23）: `--screenshot-relief on|off`。**引数が無い時は off**。off は「**1.7 の絵**」（立体なし・今の色・終日の欄の書ける行なし。帯は予定 0 件で高さ 0）で、利用者の設定のオフとは違う（設定のオフでも書ける行は出る）。J-4（77 枚）・Duo（16 枚）・1.6 と 1.6.1 と 1.7 の写真の段は引数を替えずに今の基準のまま撮れる。立体の写真（§6.5）と App Store の写真だけ `on`。
- `--screenshot-card day:YYYY-MM-DD|event:<見本の id>[:scroll]`（開いた形のカードを撮る。動きの途中は撮らない。`--screenshot-relief` が無くてもカードは開く。カードの時計は写真の手順の時刻（その月の 7 日 10:00）で、撮る日の時計は読まない）、`--screenshot-band-ink`（見本の終日の欄の手書きを置く。`--screenshot-relief on` と一緒の時だけ見える。引数なしは 1.7 の絵で、書ける行を出さないため）。`--screenshot-band-restore`（値なし。見本の手書きを、終日の帯が紙にあった日（2026-10-12）に書いた物にする。`--screenshot-relief on` と一緒の時だけ、「戻す」の行と設定の行が出る）。この引数の無い写真には、どちらの行も出ない。F-4（`ScreenshotMode.Sheet` の 11 の場合）は替えない。凍結の `ScreenshotModeTests` が読む形は、1.6 の `--screenshot-repeat`・1.6.1 の `--screenshot-date` と同じ形で足す。
- 写真の手順と UI テスト（probe）では、TipKit の教えを出さない（`Tips.hideAllTipsForTesting()` を写真の手順の入口で。教えを出す決め `ReliefTip.mayShow` も、写真の手順・テストの台・立体オフで偽。書いた後の弾みも写真の手順では出さない。0r-38）。

### 3.15 読み上げ・動きを減らす・字の大きさ（D78 §10.3。0r-35・0r-36）

- **予定の要素**（`Paper/EventAccessibility.swift`）は替えない（名前・活性化 ＝ 編集・操作の並び。凍結の `EventAccessibilityTests`・`EventPressTests`）。
- **日の要素**（新しい。`Paper/DayAccessibility.swift`）: 月・年の中身のある日（手書きだけの日も。ほかのページの手書き・項目だけの日も。日の点 s ＞ 0）と、週・日の見出しの日。**読む順**: 月・年のマスでは、日の要素が先、そのマスの予定の要素（棒・チップ）、その日の項目の要素の順（日の要素の枠はマス全体で予定の要素と重なるが、`eventSpoken` の並びで日を先に置く。並びは `DayAccessibilityTests` が留める）。名前「12月19日 土曜日、予定 3、手書きあり、写真 2」（数は `ReliefDayTable` から。今の週の始まりの形だけ。第 3 版までの「`DayContents`」を第 4 版で替えた。L293 の 4・§3.12）。活性化 ＝ 日のカード、操作「この日のページへ」。凍結のキャンバスは `eventSpoken` が空でない時だけ要素を作る（`Ink/InkCanvasView.swift:2202-2209`）ので、1.7 の項目と同じく画面が日も `eventSpoken` に混ぜ（id `day:YYYY-MM-DD`）、画面の `makeEventElements` が日には日の操作を付ける。`EventSpokenAction` に case は足さない（凍結の並び）。要素の作り直しの合図（予定の項目か倍率が替わった時だけ、:2206）にかけるため、日の中身の変化を項目の並びに混ぜる（D78 の 0p-29 で 1.7 がする工夫と同じ）。ほかのページの項目は、表（`ReliefDayTable.Entry.items`）に数しか無いので、種類を分けず「ほかのページの写真・PDF・札 n」と読む。
  - **読ませる入れ物**（第 5 版）: PencilKit（iOS 27.2 で確かめた）は `PKCanvasView.accessibilityElements` を自分の手書きの線で上書きし、画面が渡した要素を読ませない【事実】。どのページでも、キャンバスのすぐ上の透明な `SpokenPaperView`（触れを取らない）を要素の入れ物にし、キャンバスが受け取った一覧をそのまま渡す。週・日も同じ入れ物を使う（1.5 の予定と 1.7 の項目が読まれるようになる）。写真の手順（`ScreenshotMode`）だけは 1.7 のまま（凍結の UI テストの木を替えない）。
  - 透明なビューが持つので、VoiceOver は紙を自分で送れない。透明なビューが `UIAccessibility.elementFocusedNotification` を聞き、画面の外（一部だけの時も）の要素には、いちばん小さい動きで紙を送り、`layoutChanged` を 1 回知らせる。3 本指の送りはキャンバスへ渡す。
  - 日の要素は「立体のマス」がオフでも作る（§3.14: オフでも押すとカードが開くため）。週・日の見出しの中身のある日は、VoiceOver の活性化が日表示でなく日のカードになる（VoiceOver を使わない人と、中身の無い日は今のまま）。VoiceOver とスイッチコントロールのオン・オフは環境の値で見て、使っている途中で替わっても効く。カードを閉じた後は、同じ名前の要素が 2 つ以上あれば（月のつなぎ目の日、週ごとの棒）、元の要素にいちばん近い物へ戻る。
- **帯のバー**: 読み上げの名前「題名（予定を編集）」は凍結（`AllDayBandView.swift:268-270`、`EventDragUITests` :155）なので、VoiceOver の活性化は**編集のまま**（`.accessibilityAction` の既定を新しい閉包 `onBarSpokenOpen` で編集へ。`onBarTap(` の字を 2 つにしない、§5.2 の 9）。操作「この予定の中身」で予定のカード（新しい閉包 `onBarSpokenContent`。画面は `AllDayBandView(…)` の後の新しい行 `.reliefSpoken(open:content:)` で渡す。第 4 版の直し）。**RP-9 の結果で、この形（主の道）のまま**（L288 の 8・0r-35。§3.17）: アプリの中で活性化を呼ぶと、既定を編集にしたバー 1〜3 は編集 1・カード 0、今の形のバー 0 はカード 1【事実】。名前の付いた操作「この予定の中身」はカードを開いた【事実】。XCUITest のタップはカードを開く（タップは今どおりカード）【事実】。VoiceOver の読み上げは「会議D（予定を編集） ボタン 使用可能なアクション」【事実】。本物の VoiceOver のダブルタップはシミュレータでアプリに届かず、見ていない。RP-9 の結果はシミュレータの物で、本物の VoiceOver の帯のバーは本人の表の行 18 の後半で 1 回見る（L289）。
- **カード**: `accessibilityViewIsModal`、開いた時・送った時・「開く ›」・「‹」・読み直しの後は、新しい面の見出しへ（`.screenChanged` に面のビューを渡す）、欄の見出しは header（ローターで飛べる）、2 本指の Z で閉じてフォーカスを元の要素へ。前後は枠の ‹ › のボタン（日のカードは「前の日」「次の日」）で送る。見出しに操作は付けない。日のカードの予定の行は「10:00 – 11:30, 打合せ」の 1 つのボタンで、2 回叩くと予定のカード、操作は「この予定の中身」（予定のカード）と、直せる予定の時だけ「予定を編集」（第 5 版）。日の要素 → 日のカード → 予定のカードの 2 歩で全部に届く。
- **動きを減らす**（§3.4）、**透明度を下げる**（幕は不透明に近く、ガラスは紙の色の無地）、**コントラストを上げる**（1 pt の縁、7:1）、**色以外で区別**（厚み・粒・言葉つきの札）、**太字**、**Dynamic Type**（カードは AX5 まで。大きい字では横に並ぶ物を縦に並べ、札は折り返す。頭の下に残る節の題は 1 行で、入らない時は 60% まで小さくしてから切る）。今これらを読むのは 1.6.1 の日にちの行だけ【事実: D78 §10.3】なので、全部足す。
- 日の要素は VoiceOver かスイッチコントロールがオンの時だけ作る。音声コントロールとフルキーボードアクセスは、オンかどうかをアプリから知る方法が無いので、日の要素は付かない（カードのボタンには名前がある）。

### 3.16 細かい工夫（入れる物。本人の「リッチな気分」「悦に浸れる」。D78 §8.6。0r-37）

1. 指についてくる裏返し（途中で戻せる、40° を越えるとゴムのような手応え、離すと指の速さのままばね）。
2. 厚み ＝ 中身の量。書くと、そばの板が 1 段厚くなり、手を休めた時に小さく弾む（§3.12）。
3. 回る瞬間の側面・陰・一度走る光、iPhone の軽い触覚（§3.4）。
4. 元の場所へ帰る（くぼみ、同じ道）。
5. 長いメモを読み物に（行の送りは字の大きさの 1.85 倍、1 行 40 字まで、目次、読んだ割合、今の節、時刻を押すと日のページのその時刻へ）。
6. 横に払って次の予定・次の日へ（「2 / 7」）。
7. どのページの手書きも集まる・そばの手書き。
8. 年で見えない時刻の予定が、粒（色 3 つまで）と厚みで分かる。
9. 今日の予定のメモに「いまここ」、過ぎた予定は沈み、今の予定は輪で立つ。
10. 数が 0 から転がって現れる（日のカードの札の列。45 ms ずつずらす。幅は初めから出来上がりの幅なので、札は動かない。祝日の名は転がらない）。
11. 一度だけの教え（TipKit。「指でも書く」オフは「押すと開きます」と「指を少し止めて上に引くと、くるりと裏返ります」、オンは「押すと開きます」だけ。止めずに引くと紙が動く（§3.3）ので、言葉に「少し止めて」を入れた。直し 3）。紙が落ち着いて 2 秒たち、画面に板がまるごと見えている時に、紙の下の端に小さな面で出し、真ん中に近い板が 10° だけ傾いて戻る（動きを減らす時は傾かない）。9 秒たつか、カードが開くか、×で消え、もう出ない。写真の手順と UI テストでは出さない【仮】。

- 余力で（入れたら契約の版を上げる）: カードを開いた時に手書きがもう一度書かれていく（3〜4 倍速、1.2 秒まで、60 本を超えたら静かに出す）、下のページが少しぼける、今日の日は次の予定から、⌘C でメモをコピー。
- 採らない（§1.4）。

### 3.17 手元の試し（RP。手元だけ。CI を使わない。**2026-12-22 に全部回した**）

形は 1.6 の P0・1.6.1 の DP と同じ: `swiftc` の単独の試しのアプリ、使い捨てのシミュレータ（iPad 13・iPhone、iOS 27.2 と 27.3）。1.7 の作りと並べて前倒しで回した（2 つの試しの組 `a`（RP-1・RP-5・RP-9・RP-10）と `b`（RP-2・RP-3・RP-4・RP-6・RP-7・RP-8・RP-11））。記録は手元の scratchpad の `r18rp/a`・`r18rp/b`（repo に入れない。控えは手元の控えの場所の 2026-12-22）で、下の「結果」の列のファイル名はその組のフォルダからの相対。手元の Mac は Apple M1・Xcode 27.3・Swift 6.4.4、シミュレータの数は実機の数ではない（CPU は M1、画面は 60 Hz）【事実: `b/results.md` の頭】。リードの決め L288 の 1〜11 で、落ちた物の手当てをこの版に入れた（§15）。第 3 版の直しで、L289 の読み直しを入れた（§15.1）。`docs/R1_8.md` への記録はリードが書く。

| # | 試すこと | 合格 | 結果（L288） |
| --- | --- | --- | --- |
| RP-1 | 止めて上への認識器を `PKCanvasView` の上に置き、pan をその失敗に待たせる（子のクラスの `shouldBeRequiredToFail(by:)`）。指を置いてすぐ上へ・下へ、0.25 秒止めて上へ・下へ、0.5 秒止める、の 5 通りを XCUITest の `press(forDuration:thenDragTo:withVelocity:thenHoldForDuration:)` で各 10 回 | すぐ動かした指のスクロールの始まりの遅れが今と比べて 1 こま（16.7 ms）以内。0.25 秒の後の下への指の飛びを測って記録。0.5 秒で長押しの認識器だけが始まる | **○**（L288 の 11）。pan の始まりの中央値は 4 台とも 33.3 ms（止めて上へ付きの iPhone 27.2 の下へだけ 41.6 ms）、遅れの中央値の差は −16.7〜+16.7 ms で 1 こま以内【事実: `a/analysis/rp1sum.txt`・`a/analysis/rp1x.txt`】。0.25 秒止めて上は傾き 10/10、下は巻き 10/10、0.5 秒は長押しだけ 10/10【事実: 同】。飛びは iPhone 7.7〜18 pt・iPad 10.5〜22.5 pt（今の紙も同じ幅）【事実: `a/analysis/rp1sum.txt`】。0.25 秒より前の失敗を 6 pt にすると pan の待ちが 16.6 ms → 0 ms・1 こま止められた回 5〜7/10 → 0/10、ただし 0.25 秒の後も 6 pt の 1 つの数にした回は止めてから上が 10/10 で巻きになった【事実: `a/analysis/rp1held.txt`・`a/analysis/rp1sum.txt`】。L289 の注: こまの刻みが合格の幅と同じ、iPad 27.2 のすぐ上への 133.3 ms の 1 回は訳が分からない、動画の秒は名目（約 +17 ms）。→ §3.3（6 pt と 10 pt を別の数に）・0r-65。動画は `a/video/`、静止画は `a/stills/`。iPad 27.3 の別の数の回は回していない |
| RP-2 | くるり（600 ms・470 ms、m34、写しの層）を iPad 13・iPhone で | こまの落ちが 1 回の動きで 2 こま以下。着いた後の字がくっきり（3D を外す） | **○（先に作る形で）。第 2 版の形は ×**（L288 の 1・L289）。叩いた時に作る形は iPad 27.3 の開く 1 回が 6 こま、先に作る形は 80 回とも 0〜1 こま、着いた後の画素の違い 0【事実: `b/out/run-4/*-rp2.txt`・`*-rp2pre.txt`】。Animation Hitches はシミュレータで使えず CADisplayLink で数えた【事実: `b/out/run-a/xctrace.log`・`b/out/run-b/xctrace2.log`・`xctrace3.log`】。→ §3.4（先に作る形を必ず。2 回目のタップは `UITouch` の時刻で決める、L289）・0r-56 |
| RP-3 | 年・月・週の紙の板をまとめて塗る。横つなぎの窓の 1 こまの描き。`ReliefDayIndex` を全ページから作る時間 | 1 回の描き 16 ms 以下（iPhone の一覧の倍率、1 ページの道）。横つなぎの窓では 1 ページ 8 ms 以下。`ReliefDayIndex` は 2,000 ページで 2 秒以内（裏で）。超えたら形を替える（0r-17） | **×（形を替えた）**（L288 の 2・L289。数は中央値で、関門は iPhone の一覧の 30 回の中央値、p95・最大は記録）。第 2 版の形は年 9.4〜10.3・月 8.6〜10.2・週 7.8〜8.2 ms（中央値）で横つなぎの 8 ms を年・月で越え、細い形は年 5.3〜5.7・月 7.0〜7.6・週 6.7〜7.2 ms【事実: `b/out/run-c/*-rp3.txt`・`b/out/run-b/*-rp3b.txt`】。iPad 13 は細い形でも 12.1〜17.5 ms【事実: 同】。読む倍率の窓（2412 × 5244 画素）は iPhone の年で細い形 30.1〜34.8 ms、iPad 13 の年で 47.9〜50.4 ms【事実: `b/out/run-b/*-rp3b.txt`】。index は全部読むと 11.4〜12.9 秒（多い量 71.9〜74.8 秒）、保存した表と差分 20 ページは 0.14〜0.26 秒【事実: `b/out/run-c/*-rp3index-*.txt`・`b/out/run-3/*-rp3stages.txt`】。→ §3.12（細い形・月の厚み 3 / 4.5 / 6 lu・保存した表と差分）、16 ms の 1 ページの関門は保ち、iPad の横つなぎの 8 ms は【見込み】で本人の表の行 21、R5 に読む倍率の窓。0r-17・0r-57〜0r-60 |
| RP-4 | `CADisableMinimumFrameDurationOnPhone` の有無で、iPhone の 120 Hz の動き | 無しで 60 Hz に止まるなら足す（0r-39）。有っても電池の目立つ増え（同じ動き 100 回の CPU 時間 +20% 超）が無い | **—（シミュレータでは測れない）**（L288 の 3）。シミュレータは鍵の有無とも 60 Hz、CPU 時間は鍵なし 63.2・64.2、鍵あり 66.3・66.5 ms/回（どちらも 60 Hz の数）【事実: `b/out/run-b/iphone-27.*-rp4-with.txt`・`iphone-27.*-rp4-without.txt`】。→ 鍵を足す（§3.4・0r-39・0r-61）、電池は【推定】で本人の表の行 22 |
| RP-5 | 見出しの上へ擦る: iOS 18 の `UIGestureRecognizerRepresentable` と、17 の触れを下へ通す UIKit のビュー | 見出しの日付のタップ（SwiftUI のボタン）を奪わない・Pencil で起きない・ポインタで起きる | **×（作ったまま）、○（直した形で）**（L288 の 4）。作ったままの形は指で上へ 40 pt でタップ 10・擦り 0【事実: `a/analysis/rp5s.txt`】。`canBePrevented` を偽・同時に認める・同じ触れのタップを呑む形は、iPhone 27.3・27.2・iPad 27.2 で擦り 10・呑む 10、普通のタップ 10、iPad 27.2 のポインタで擦り 5・呑む 5、ポインタのクリックでタップ 5、合成の Pencil で擦り 0【事実: 同】。iPad 27.3 の直した形は台が止まって回していない【事実: `a/out/skip-ipad13-27.3`】。L289: Pencil の結果は UIKit の道だけ、iOS 17〜26 は回していない【未確認】、呑む形は 0.5 秒の時計で回した（触れに結ぶ形は回していない）。→ §3.3（窓に UIKit の 1 つ、iOS 17〜27 で 1 つの道、Representable の道は作らない）・本人の表の行 20・0r-62 |
| RP-6 | 予定のそばの手書きの決め（±30 分・列、±15 分・箱 +8 lu）を見本の週 3 つに当てる | 結びの誤りが少ない方（数えて記録）。既定は ±30 分 | **○（形 C で）**（L288 の 5）。誤りの合計は A（±30 分・列）166、B（±15 分・箱 +8 lu）188、参考の C（±30 分・箱 +8 lu）106、店の写真の週はどれも 0【事実: `b/out/rp6/rp6.txt`・`rp6.json`・`notes.md`】。置き方の割合は試した人の仮の数【事実: `b/out/rp6/notes.md`】。→ §3.9（形 C）・0r-25 |
| RP-7 | `PKCanvasView` 3 枚（紙・帯・カード）を同時に置いた時のメモリ | 1 枚の時から +40 MB 以下【見込み】 | **○（シミュレータの数）**（L288 の 6・L289。直しなし）。+11.3〜18.3 MB（最大 +19.7 MB）、閉じると 3〜7 MB 戻る【事実: `b/out/run-d/*-rp7-*.txt`・`b/out/run-3/*-rp7.txt`】。→ §3.10 に記録だけ |
| RP-8 | `calendarItemExternalIdentifier`・`occurrenceDate` を、作った直後・保存の後・動かした後・繰り返しの回・この回だけ直した回で読む（ローカルのカレンダー。iCloud のカレンダーは本人の表で） | 動かしても替わらない。替わる形が見つかったら §3.10 を直す | **×（§3.10 を直した）**（L288 の 7）。保存の前の外の id は保存で替わる、この回だけ直した回は `/RID=` が付く、全体を動かすと `occurrenceDate` が替わる【事実: `b/out/run-a/iphone-*-rp8.txt`】。`/RID=` を切り回の日にした鍵は (3)(4) と移動で替わらない【事実: `b/out/rp8/rekey.py`・`rekey-27.2.txt`・`rekey-27.3.txt`】。→ §3.10（鍵・保存の後に作る・限り）・0r-27・0r-63、本人の表の行 11・13。L289: 末尾の `/RID=<数字>` だけを切る、浮動と終日の日の読み方、同じ日の 2 回。第 3 版の直しで、繰り返しでない予定は日を足さない形に（試しの鍵の形。0r-71） |
| RP-9 | SwiftUI の `Button` に `.accessibilityAction(.default)` を付けた時、VoiceOver の活性化がそちらへ行き、指のタップはボタンの動きのまま | 両方とも合う（§3.15） | **○（シミュレータだけ）**（L288 の 8・L289。直しなし）。アプリの中の活性化は編集、名前の付いた操作はカード、XCUITest のタップはカード、読み上げは「会議D（予定を編集） ボタン 使用可能なアクション」【事実: `a/analysis/rp9.txt`】。本物の VoiceOver のダブルタップはアプリに届かず見ていない【事実: 同】。→ §3.15 の主の道のまま。本物の VoiceOver は本人の表の行 18 の後半で 1 回 |
| RP-10 | カードの中の `UIScrollView` と余白の `PKCanvasView`（「指でも書く」オン: 余白の中の 1 本は書く、外の 1 本と 2 本は巻く） | 6 通りの触れで合う | **×（作ったまま）、○（start4 で）**（L288 の 9・L289）。plain・start・start2・start3 は F6（中と外にまたがる 2 本）が 0/5【事実: `a/analysis/rp10-verdicts.txt`。F1〜F6 は `a/EXPECT.md` の RP-10 の節】。start4 は 4 台で 6/6、start5 は 3 台で 6/6、「指でも書く」オフは 6/6【事実: 同】。→ §3.5（start4 と守り。start5 は 4 台で 6/6 を測るまで既定にしない）・本人の表の行 13・0r-64 |
| RP-11 | 凍結の `PencilInteraction.swift` の `UIPencilInteraction` 1 つを、紙・終日の欄・カードの余白の 3 枚の面に配る（手元の Pencil は無いので、`UIPencilInteraction` の delegate を手で呼ぶ試しのアプリで） | ダブルタップ・握りの合図が、最後に書いた面の道具を替える。面を替えた直後も同じ道具。合図が 2 回届かない | **○（「2 回届かない」は【推定】）**（L288 の 10・L289。直しなし）。ダブルタップ 1 回で道具の替わり 1 回、3 枚とも同じ道具。握りは設定の既定で 0 回、消しゴムへの切り替えの設定で離した時に 1 回【事実: `b/out/run-4/*-rp11.txt`・`b/out/run-5/ipad13-27.2-rp11.txt`】。見なかった事は §3.10 に書いた |

---

## 4. データ互換

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3。1.8 は新しいページを 4 つ足し、項目（1.7）・線の形は替えない。

| 規則 | 1.8 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しいマスは `band:YYYY-MM-DD`・`band`・`note`・`note:YYYY-MM-DD`。どれも `allday` で始めない |
| K-2 同じ id の線を付け替えない | 昔の帯の手書きを戻す（P-7）は新しい id（元の id から作る。§3.11）の写し ＋ 元に墓標。予定を動かしても紙の上の線は動かさない。カードの余白は予定の鍵で結ぶので、線そのものは動かない |
| K-3 1 つのページに 2 枚のキャンバスで書かない | `wa-`・`da-` は帯のキャンバスだけ、`dc-`・`ec-` はカードの余白だけ。カードからの札の字の直しは、そのページが開いていればそのセッションを通す（1.7 の入口） |
| K-4 マスの意味を変えない | 新しいページの新しいマス。帯は原点が帯の上端・列の左端（lu）、余白は幅 1,000 lu・原点が余白の左上。今のマスは替えない。帯では、手書きはバーの上に見える（マスも原点も替わらない。重なりの順だけ） |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。凍結の InkModel のうち替えるのは `SpanGuard.swift` の守りの関数だけ（G8） |
| K-6 伸びる紙の一覧は固定部分 | 紙の一覧の範囲を替えない（帯とカードは紙の外） |
| K-7 互換テストは古い版の本物のコードで | 新しいページ 4 つの fixture を、v10・v11・v123・v13 の本物の Kit とアプリの台帳（`tools/span-compat/run.sh` の形）と、1.0 の写し（`tools/compat10`）で読ませる（§5.4 の互換） |
| K-8 古い端末での見え方を新機能の文に | 「1.7 までの端末では、終日の欄とカードの手書きは見えません（消えません）。両方の端末を 1.8 にしてください」（16 の言葉） |
| K-9 線の予算 | 新しいページも今の `StrokeBudget` の 1 ページの数で数える（日のページと同じ数）。紙のページの予算は替えない |
| K-10 名前の文字 | ページ id は `wa-`・`da-`・`dc-` ＋ 日付（ASCII の数字）、`ec-` ＋ 小文字の 16 進 32 字。マスと線の id に `\|`・`~` を入れない |
| K-11 週の始まりとページ | `wa-` は週の始まりの形ごとに別のページ（`w-` と同じ）。1.8 は今の設定の形だけを読む・書く。切り替えるともう一方の形の欄は見えない（消えない） |

- **古い版（1.0〜1.7）の端末**: 新しいページは開かない（どの版のページの道も作らない id）・同期で運ぶだけ（F2）。全て消すでは消える（今の約束どおり）。書き出し・取り込みでは通る（`SpanGuard.checkForTransfer` は後の版のページ id を通す。今の凍結の KitChecks が、まだ使っていない名前の例 `wb-2026-11-02`・`db-2026-11-02` で確かめている【事実: `TegakiKit/Sources/KitChecks/SpanInkChecks.swift` の `spanGuardPageIdChecks` の終わり】。1.8 の 4 つの形 `wa-`・`da-`・`dc-`・`ec-` は、新しい `CardPageChecks` で同じ通し（書き出し・取り込みで通る、古い版の守りで開かない）を見る。凍結の例はそのまま「書く形でない」で残る）。
- **手書きのデータのコード**は 1.3（955fe67）から 1.7 まで替わっていない見込み（1.7 は InkModel に新しいファイル `PaperItem.swift` を足すだけ、凍結の 20 行は替えない。D78 §11.1）。S0 で `git log` で確かめ、替わっていなければ 1.3〜1.7 の端末は v13 で代表する。
- **保存の名前**: UserDefaults の新しい鍵は `relief.enabled`（Bool）と `relief.bandRestore.dismissed`（ページ id の並び、多くて数百）の 2 つ。TipKit の覚え（TipKit 自身の置き場）。`Caches` の `ec-` の表と日の表 `ReliefDayIndex`（作り直せる覚え）。CloudKit の新しい種類・ゾーン・欄は **0**（1.7 の `Media` を読むだけ。本人の CloudKit の作業は要らない）。今の申告（`PrivacyInfo.xcprivacy` の UserDefaults と起動からの時間）の理由の範囲の中【推定。S0 で読む】。
- **EventKit に書く物**: 替えない（カードの「予定を編集」は今の編集の画面）。読むのは開いた時の 1 件と、今のループの中身だけ。
- **記録の部屋**: カードの開き方・止めて上への失敗の数・帯のセッションの回収を `InkTrace` の新しい行で（凍結の `InkTrace.swift` は替えない。呼ぶだけ）。

---

## 5. テスト

### 5.1 凍結（1 字も直さない。落ちたらコードを直す。直せなければ止めて契約を先に直す）

- 今の凍結（C161 §5.1 と 1.7 の分）: `tools/span/TESTS_1_2_3`〜`TESTS_1_6`（10 つ）と 1.7 が足す `TESTS_1_6_1`、`FIXTURES_1_3`（37）・`FIXTURES_1_4_3`（9）と 1.7 が足す物、Compat10 `FROZEN.sha256`（11）、`DATA_1_1`（20）。1.6.1 の時点で **219 行・14 段**【事実: C161 §5.1】。1.7 の V の数は S0 で入れる。
- 1.8 で足す: **`tools/span/TESTS_1_7.sha256`**（1.7 の新しいテストのファイル。blob は 1.7 の確かめた commit の物）。段「1.7 tests frozen (1.8)」を 1.7 の段の後に足す。→ 1.7 の V の行・段 ＋ `TESTS_1_7` の行・1 段（D0 から）。
- **D1 で足す: `tools/span/FIXTURES_1_8.sha256`**（5 行: 互換の見本 4 つと `MANIFEST`。§5.4 の互換）。段「1.8 fixtures frozen (1.8)」を凍結の段の並びの最後に（C17 の `FIXTURES_1_7` と同じ形。第 3 版の直し）。
- **1.8 で替える凍結の行は 2 つ**（`tools/compat10/DATA_1_1.sha256`。行の数は 20 のまま。`tools/span/TESTS_*.sha256` の凍結のテスト（`SpanInkChecks.swift` ほか）は 1 字も替えない）:
  - **1 行目 `Sources/TegakiCalendar/Ink/InkCanvasView.swift`**（前例: 1.4.1 は 2 回、1.4.3・1.5・1.5.1 は 1 回ずつ）。許す行は下の R8-1〜R8-10 だけ。
  - **19 行目 `TegakiKit/Sources/InkModel/SpanGuard.swift`**（初めて）。許す行は下の G8-1〜G8-3 だけ。
  - ほかの 18 行は 1 バイトも替えない。
- **付け替えは済んだ**（第 4 版。手元だけ。L295 の 1 でリードが 2 つとも受け入れた。この後はどの役も 2 つのファイルと 2 つの行を替えない）:
  - **G8**（D1a の役 G）: commit 9a22078（`SpanGuard.swift` の 1 つの塊 `@@ -51,8 +51,24`）。`DATA_1_1` の 19 行目の新しい値 `db6dfc4e0e2dfe642b1b663db691c75dfbcbe692ce45ddd503ffccd54a904d43`。
  - **R8**（D1b の役 Z）: commit 23bd0d8（`InkCanvasView.swift` に足した 52 行・消した 0 行、11 の塊）。`DATA_1_1` の 1 行目の新しい値 `9cdbe68e11ed873c59ea111f2bffb515c2fed862f07160e05ce8e737db1b222b`。
  - 下の 2 つの表の「場所」は 0405944 の行番号のまま（付け替えの前の土台 e422c35 とこの 2 つのファイルで同じ）。付け替えの後の実際の行は、表の下の「付け替えの後の行」（`r18-w-int1` 6ae6451）。S0 では 1.7 の V の木に付け替えを取り込んだ木で読み直す（§1.1 の (a)）。

**R8 の許す行の全部**（0405944 の行番号。新しい型と純粋な部分は `Ink/ReliefLift.swift` に置き、1 行目には「つなぐ行」だけを書く）:

| # | 場所 | 足す・替える | 中身 |
| --- | --- | --- | --- |
| R8-1 | `InkCanvasView` のプロパティ（今の最後のプロパティ `makeEventElements`（:275）の後に宣言だけ。2 つの呼び出しには足さず、値は `.withEvents(…)` と `.withItems(itemCanvas)` の間の `.withRelief(…)` が入れる（§2.1。凍結の `ZoomFitWiringTests` が呼び出しの最後を `onZoomFitChange` と数えるため。第 3 版で直した。0r-66）） | 足す | `paperRelief: ReliefStyle? = nil`、`reliefSlabAt: (CGPoint, CGFloat) -> ReliefSlab? = { _, _ in nil }`、`reliefLiftMode: ReliefLiftMode = .off`、`onReliefLift: (ReliefLiftEvent) -> Void = { _ in }`（どれも既定値つき。既定なら 1.7 と同じふるまい） |
| R8-2 | `makeUIView` の `PaperView(content: paper)`（:287）の後と、`update` で紙の中身を替える所 | 足す（各 1〜2 行） | `paperView.relief = parent.paperRelief`（替わった時だけ。`PaperView` の `didSet` が 1 回だけ描き直す） |
| R8-3 | `Coordinator` の状態（1.5 の `eventPressRecognizer` の並び） | 足す | `reliefLiftRecognizer`（`StopUpTracker` は、認識器の中の `ReliefLiftTracker` が持つ）（第 4 版で字を直した。L295 の 8） |
| R8-4 | `attach`（:759〜）の、1.5 の 2 つの認識器を付ける所（:799-801）の後 | 足す | 認識器を `canvas` に付け、delegate を Coordinator に。Pencil の状態と時計（`pencil`・`clock`。1.5 の長押しの物を写す）、板を聞く閉包（`slabAt` → `parent.reliefSlabAt`）、知らせる閉包（`onLift` → `deliver` → `parent.onReliefLift`）を渡す。押しの時間は認識器の既定 `EventPress.duration`（「指でも書く」オフ）（第 4 版で字を直した。L295 の 6・8） |
| R8-5 | `syncRecognizers()`（:941〜） | 足す | `reliefLiftRecognizer.isEnabled`（`parent.reliefLiftMode != .off`、予定ツール・投げなわ・選んだ物・消しゴムの間は off。「指でも書く」オンと**閲覧専用（`readOnly`）**の間は、画面が `.off` を渡す（キャンバスは閲覧専用を見ない））。動いている途中で off になったら先に取り消す（`.sheet`・`.tool`）（第 4 版で字を直した。L295 の 5・0r-73） |
| R8-6 | delegate の `shouldRecognizeSimultaneouslyWith`（:2236-2255）の頭 | 足す | 止めて上へが片方の時だけの枝（1.5 の長押し・タップ・ダブルタップ・`touchObserver`、見るだけ・知らせるだけの `pencilOverlayRecognizer`・`blockedInputRecognizer` とは同時に（この 2 つは、今の行も相手を問わず真を返す）。canvas の pan・pinch と PencilKit の `drawingGestureRecognizer`、それ以外とは同時にしない）。**今の行の答えは 1 つも変えない**（止めて上へを含まない組は今の枝へ落ちる）（第 4 版で字を直した。L295 の 2） |
| R8-7 | `gestureRecognizerShouldBegin`（:2257-2267） | 足す | 止めて上へは `StopUpTracker` が認める時だけ（ほかの触れ 0、手のひらでない） |
| R8-8 | `touchObserved`（:2381〜） | 足す | `.down(.pencil)` と 2 本目の指で止めて上へを取り消す（`.cancelled`） |
| R8-9 | `detach()`（:910〜） | 足す（1〜2 行） | 止めて上へが動いていれば `.cancelled(.window)` を次の turn に送り、`StopUpTracker` を空にする |
| R8-10 | 机の色（`init` の `backgroundColor = Self.deskColor`（:345）は替えない）。R8-2 と同じ所で | 足す（1〜2 行） | `parent.paperRelief` が nil でない時だけ、コンテナの `backgroundColor` を明暗で替わる色 `ReliefLift.desk`（Kit の `ReliefPalette.deskLight`・`deskDark`。明るい #ecebe6・暗い #1c1c1b。nil の時は `ReliefLift.deskColor(nil)` = `InkCanvasContainerView.deskColor`）にし、nil に戻ったら今の机の色に戻す。キャンバス（`.light`、:768）は替えない。机の行は別のクラス `ReliefDefaultPixelsDeskTests`（役 Z）に「`paperRelief` が nil の時、暗い時も机が #ecebe6」（凍結の `InkCanvasViewTests` もこの既定で通る）（第 4 版で字を直した。L295 の 8） |

**付け替えの後の行**（第 4 版。`r18-w-int1` 6ae6451 の `Ink/InkCanvasView.swift`。見直しの直しの役が読み、リードの記録 L295 と同じ【事実】）:

| # | 行 | # | 行 |
| --- | --- | --- | --- |
| R8-1 | :276-284 | R8-5 | :997-1002 |
| R8-2（`makeUIView`） | :297-298 | R8-2・R8-10（`update`） | :1081-1086 |
| R8-10（`makeUIView`） | :306-307 | R8-6 | :2279-2284 |
| R8-3 | :506-512 | R8-7 | :2313-2314 |
| R8-4 | :822-829 | R8-8 | :2447-2448 |
| R8-9 | :942-943 | | |

- `makeUIView` の R8-2・R8-10 の行は、`update` が同じ値を入れるので、単体テストでは縛れない（最初の状態だけを見る。役 Z の `ReliefDefaultPixelsDeskTests` の `testTheHostedCanvasStartsWithTheReliefAndItsDesk`）。最初の絵は D1 の手元の通しで見る（§8.1 の D1 の 14）。
- **触らない**: 保存・merge・同期・墓標・台帳の行、`applyPending`・`applyPendingSpan`、等倍の行、`paperSpan(for:focus:)`、`fingerTapped`・`removeDots`・`tapLeavesPage` の呼び出し、`tapRecognizer`・`doubleTapRecognizer` の作りと関係（:791・:797・:798）、`blockedInputRecognizer`、1.5 の R4 の行（長押し・選んだ予定のドラッグ）、`syncEventElements`（:2202-2209）、`probeValue()`、帯の手のひらとゲート。
- 押した瞬間の板の沈みと、Pencil の後 0.5 秒の決め（§3.1 の 17）は、キャンバスの外の窓の見張り（`Views/PencilRecency.swift`）で受ける（キャンバスの行を増やさない。0r-7）。

**G8 の許す行の全部**（`TegakiKit/Sources/InkModel/SpanGuard.swift`、0405944 の行番号）:

| # | 場所 | 足す・替える | 中身 |
| --- | --- | --- | --- |
| G8-1 | `isWriteForm(_:)`（:56-66）の頭 | 足す | `wa-`・`da-`・`dc-` ＋ **ある日を、ちょうど** `YYYY-MM-DD`（ASCII の数字）で書いた物（`DayKey(ymd:)` が読めて、`description` と字が同じ。13 バイトで別の書き方の物（`dc-2027-3-002` など）は書く形でない。KitChecks の `CardPageChecks` の表が縛る。第 4 版で字を直した。L295 の 4。`wa-` の日は月曜か日曜で、`w-` と同じ決め）、`ec-` ＋ 小文字の 16 進 32 字。**`wb-`・`db-` は書く形にしない**（凍結の KitChecks の期待のまま）。どれも全体がちょうどその形の時だけ真。今の `SpanName.split` の道（`d-`・`w-`・`m1-`・`y-`）の答えは替えない |
| G8-2 | `isWriteForm` の注（:50-55） | 替える | 新しい形を書き足す |
| G8-3 | `prototypePrefix` の道（:69-75） | 替えない（`proto-` ＋ 新しい形も、`isWriteForm` を通るので同じ決めで試作が保存できる。今の答えが替わらない事を KitChecks で見る） | — |

- **付け替えの後の行**（`r18-w-int1` 6ae6451）: G8-2 は :54-60、G8-1 は :62-71、G8-3 は :72-91（替えていない）【事実】。
- **年 0000**（第 4 版。L295 の 4・0r-77）: 守りと `CardPageKey` は `da-0000-01-01` を日と読む。`CardGuardExpect.newForm` は年 1 以上を求め、表に 0000 の行は無い。`CardPageKey` は年 0000 のページ id を作らないので、届かない【推定】。記録だけにして、守りの字は替えない。
- **`SpanName` の前置を広げた事の答えの替わり**（第 4 版。L295 の 3・0r-76。リードの決定として受け入れた）: `SpanName` の前置を広げると、凍結のファイルのバイトを替えない行の答えが、`wa-YYYY-MM-DD|…`・`da-YYYY-MM-DD|…` の名前だけで替わる（窓の名前と読む）。当たる行: `SpanGuard.isWindowName`・`prefixParts`・`checkForSave`・`checkForTransfer`、`InkCanvasView`（:3060・:3063・:4080・:4081）・`InkLedger`（:465・:575・:585）・`TegakiKit/Sources/InkModel/SpanComposer.swift`（:115・:116・:268）で `SpanName` を読む行（`r18-w-int1` 6ae6451 の行番号）。ほかの名前の答えは替わらない（見直しの写しで、替わったのは `wa-`・`da-` の名前の 319,408 件、ほかは 0【事実: L295 の 3】）。守りは `CardPageChecks`（そういう名前を保存させない）と span-compat（16 回）。

- `TegakiKit/Sources/Layout/SpanName.swift`（凍結でない）の `prefixLength`（:78-104）に `wa-YYYY-MM-DD|`・`da-YYYY-MM-DD|` を足す（帯の窓の前置。`dc-`・`ec-` は窓を作らないので足さない）。**凍結の KitChecks（`SpanInkChecks.swift`、`TESTS_1_3` の 3 行目）とその期待の正規表現（`SpanInk.expectedWriteForm` の `^(d-…|w-…|m1-…|y-…)\z`・`SpanInk.isWindowName`）は 1 字も替えない**。今の KitChecks は `wb-2026-11-02`・`db-2026-11-02` を「書く形でない」「断る」「書き出し・取り込みで通る」と見ている【事実: `SpanInkChecks.swift:151` ほか】。新しい 4 つの形は前置が違うのでその期待に触れず、新しいファイル `TegakiKit/Sources/KitChecks/CardPageChecks.swift`（凍結でない。1.9 の D0 で凍結）で、書く形・窓の名前・通しを見る。第 1 版の「`wb-`・`db-` を使い、凍結の KitChecks の期待を同じ commit で直す」は、凍結のテストを直す形なので取らない（0r-48）。

**手順**（C15 §4.5 の 1〜6 と同じ形。R8 は D1b の Z の 1 つの commit、G8 は D1a の G の 1 つの commit）:
1. 同じ commit で表の該当の行（R8 は 1 行目、G8 は 19 行目）を書き直す。新しい値は commit で決まり、記録に書く。
2. 手元で `tools/l10n/lint-skip.txt` からそのファイルを一時的に外して `python3 -I tools/l10n/lint.py` が OK、元に戻す（`git diff` が空）。新しい文のキーを凍結のファイルの中だけで使わない。
3. `docs/R1_8.md` の D1a・D1b に: commit、替えた行の全部（実際の行番号）、1 ページの道と横の道のどちらが通るか、その行を通る今のテストの名前。
4. **行の見直しの前に緑**: 役の枝の速い道（凍結の表の段、ピン留めの `InkCanvasViewTests`（`testTapRecognizersAllowSimultaneousDrawing`・`testFingerTapGraphOnAnIPhoneYearPage` を含む）・`InkCanvasSpanTests`・`InkCanvasWidthCentreTests`・`InkCanvasSpanZoomResetTests`・`DuoFoldTests`、G8 は KitChecks・Kit のテスト・`CompatSpanTests`・`CompatSpan143Tests`）と、D1 の通しの run（互換の相手 compat の数が 1 つも減らない、UI テスト）。
5. リードが diff を 1 行ずつ見て、記録に「リードの決定」として書く。本人には最後の報告で知らせる。
6. build.yml の段の名前「Data code frozen (re-based in 1.4.1, 1.4.3, 1.5 and 1.5.1)」（:292）を「Data code frozen (re-based in 1.4.1, 1.4.3, 1.5, 1.5.1 and 1.8)」に直す（C。同じ commit でなくてよい）。

- ピン留めのテストが 1 つでも結果を替えたら、テストは直さず R8・G8 の行を直す。直せなければ止めて契約を直す（例外を作らない。C15 0i-22 と同じ）。

### 5.2 凍結のテストが 1.8 の形を縛る所と、避け方（D78 §11.2 を 1.8 の分に広げた）

| # | 縛り | 場所 | 避け方 |
| --- | --- | --- | --- |
| 1 | `CalendarRootScreen.leavesPage(_:)` の答え（バー・チップ・箱・nil は偽、日付と「+n件」は真） | `CalendarRootScreenTests.swift:278-283`・:306・:318・:325・:328（`TESTS_1_2_3`）【事実】 | `leavesPage` は替えない。`tapLeavesPage:` の閉包（`CalendarRootScreen.swift:1458-1460`、c963681 では :1471）の字も替えない。立体の答えは `withRelief`（§2.1）が `tapLeavesPage` を包んで先に決め（`ReliefTap.leavesPage(ReliefTap.target(…, recency:))` が nil でなければその答え）、nil なら画面の閉包の今の `CalendarRootScreen.leavesPage` へ落とす。項目の答えは、外側の 1.7 の `withItems`（`PaperItemRouting.tapLeavesPage` の `ItemHit.leavesPage`）が先に決める（第 3 版で 1.7 の `withItems` の形に合わせて置き場を替え、直しで `withItems` の内側にした）。閉包の字を読むテストは無い【事実: grep】。1.7 の `ItemWiringTests`（cd4c72c）は `PaperItemCanvas.swift` の中身と `CalendarRootScreen.swift` の並びを読み、閉包の字は読まない【事実】（V の木で S0 の (g) でもう一度）。凍結のテストが「+n件・日付は真、バー・チップ・箱は偽」と縛るのは関数の答えで、1.8 の行き先（バー・チップ・箱・「+n件」→ カード）はこの関数を呼ばずに決まるので、テストは今どおり通る。D78 の「`tapLeavesPage` の答えを広げる」はこの形 |
| 2 | `CalendarRootScreen.tapTarget(…)` の答え | `CalendarRootScreenTests`（:150〜:330） | 替えない。`ReliefTap.target` が中で呼ぶ |
| 3 | `HitTarget`（Kit）の case | `PageLayout.swift:38`。今の switch（`leavesPage`・`handleTap`） | case を足さない。新しい `ReliefTarget` |
| 4 | `GatedAction.allCases.count == 19` | `CalendarRootScreenTests.swift:77` | case を足さない。帯・余白に書く ＝ `.draw`、昔の帯の手書きを戻す ＝ `.draw`、カードの「予定を編集」は今の編集の止め方。見る・開くは止めない |
| 5 | `EventPress.SelectionPart` の switch | `EventDragControllerTests.swift:468` | case を足さない |
| 6 | `EventSpokenAction.allCases` の並び | `EventPressTests.swift:401`、`EventAccessibilityTests.swift:109` | 日の操作は画面の `makeEventElements` の中で作る |
| 7 | 予定の要素（名前・活性化 ＝ 編集・操作） | `EventAccessibilityTests` | `Paper/EventAccessibility.swift` を替えない。日の要素は別のファイル |
| 8 | メニュー `[.open, .duplicate, .delete]`、「開く」→ `.openEditor` | `EventDragControllerTests`・`AllDayBandMenuTests` | メニューは替えない（1.8 でも「開く」＝編集） |
| 9 | 帯の字: `private func barView(` から `// MARK: - Helpers` の間に `return Button { onBarTap(bar.eventId) } label: {` が 1 つ、`.buttonStyle(.plain) .modifier(BandBarMenu(…)) .accessibilityLabel(Self.barLabel(bar))` が 1 つ、ファイル全体で `.contextMenu {` が 1 つ・`onBarTap(` が 1 つ | `AllDayBandMenuTests.swift:95-106`（`TESTS_1_5`）【事実】 | `barView` の今の字を替えない。読み上げの既定の活性化（§3.15）は `.accessibilityLabel(Self.barLabel(bar))` の後に新しい行で足し、閉包の名は `onBarTap(` を含まない物（`onBarSpokenOpen`）。`layer` の分け方は `barView` の外の新しい行 |
| 10 | 帯のバーの長押しが「タップとして来た」時に編集のシートを見て 1 回だけ押し直す・「開く」の遅れたタップで編集のシートを待つ | `EventDragUITests.swift:740-775`（`BarPressAnswer` :2414-2433）・:1897-1975（`OpenAnswer.late`）（`TESTS_1_5`）【事実】 | 1.8 では、その遅れたタップがカードを開くので、テストは押し直さずに落ちる（`.neither`、`failed`）。避けられない（テストもバーの動きも替えない）。手当て: カードが開いた時に記録の印（`InkTrace` の `relief.card.opened source=bar\|box`）を出し、通しの run の読みで「遅れたタップ（環境）」と見分けて数える回し直し 1 回に入れる（§8.1 の揺れの読み方・V の宣言に書く）。D0 で 1.5〜1.7 の通しの run の記録から「came as a tap」「late」の行の数を数えて見込みを書く（R17） |
| 11 | 年の空のマス（2026-03-16、予定も手書きも無い）を押すとその日のページ | 凍結の `SpanRerunUITests.swift`（`TESTS_1_3`。凍結でない `YearTapUITests` の試しを受け継いで横つなぎの道で回す）【事実: `SpanRerunUITests.swift:95-114`、`YearTapUITests.swift:54-70`】 | 中身の無い日は今の `DateTap` のまま。1.7・1.8 の写真の手順の見本に、どのページにも 2026-03-16 の中身（予定・手書き・項目）を足さない（1.8 は日の点にほかのページも数えるので、年のページだけでなく全部のページ。S0 の (e)） |
| 12 | ソースの字を読む配線のテスト（`CalendarRootScreen.swift`・`SettingsScreen.swift`・`ToolbarView.swift`・`PageHeaderView.swift` を読む） | `ScreenEraseTests`・`SyncWiringTests`・`SettingsPageSectionTests`・`SettingsSyncNoteTests`・`HeaderOrderTests`・`HeaderTitleTests`・`PaletteMoveButtonTests`・`EventFetchWiringTests`・`EventRepeatWiringTests`（`openEdit(eventId:)` の塊）ほか | 読まれている行を 1 字も替えない。足すのは新しい行・新しいファイル。D0 で、替える予定の行（§2 の `CalendarRootScreen.swift` の行）を読むテストが無い事を grep で確かめて記録する |
| 13 | `CloudKitDatabase.map` | `CloudKitDatabaseMapTests`（`TESTS_1_4_5`） | 1.8 は CloudKit の新しい道を作らない |
| 14 | 帯・見出し・紙の画素 | `PaperSpanTests`（1.2.3 の写し `Frozen123AllDayBand`・`Frozen123StickyHeader`）・`PaperViewTests`（紙 #fffdf8、`displayRequestCount`）・`MemoPaperDrawTests` ほか | 既定の引数のまま今の絵（§3.14）。`PaperView.init` で設定を読まない |
| 15 | `AllDayBandView(…, onBarTap:, onColumnTap:)` の呼び方 | `PaperSpanTests.swift:731`・:734 | 新しい引数は全部既定値つきで、今の呼び方がそのまま通る |
| 16 | `EventFacts` の memberwise init | `EventDragControllerTests`・`EventMoveRulesTests`・`DemoEventBookTests` | `EventFacts` を替えない。カードの事実は新しい `EventCardFacts` |
| 17 | `ScreenshotMode.Sheet` の 11 の場合（F-4）と引数の読み方 | `ScreenshotModeTests`（`TESTS_1_2_3`） | `Sheet` に足さない。新しい引数は 1.6・1.6.1 と同じ形 |
| 18 | `sheetShows`（ラベルに時刻）・「保存」「キャンセル」 | `EventDragUITests`・`DateRowsUITests`（1.7 で凍結） | 編集の画面は替えない（カードの「予定を編集」は今の画面を開くだけ） |
| 19 | 1.7 の新しいテスト | `TESTS_1_7` | 1.7 の決め（約束 1〜10）を替えない。1.7 のテストは 1.8 が替える所（予定のタップの行き先・点の答え、メニューの要素の数、`ItemWiringTests` の数え）を留めない約束（C17 §1.6 の 10）。S0 の (g) で grep して確かめる |
| 20 | 凍結の KitChecks の名前の例 `wb-2026-11-02`・`db-2026-11-02`（書く形でない・断る・通る）と `SpanChecks.swift` の `wb-2026-11-09` | `SpanInkChecks.swift:151` ほか・`SpanChecks.swift:29`・:260（`TESTS_1_3`）【事実】 | 新しいページ id に `wb-`・`db-` を使わない（`wa-`・`da-`。0r-48）。凍結の期待は 1 字も替えない |
| 21 | `InkCanvasView` の 2 つの呼び出しの最後が `zoomResetTrigger: zoomResetTrigger, initialFit: currentFit, onZoomFitChange: { … } )` で 2 回 | `ZoomFitWiringTests.swift:258-260`（`TESTS_1_4_1` の 12 行目）【事実】 | 呼び出しに引数を足さない。R8-1 のプロパティは宣言だけで、値は `.withRelief(…)` で入れる（1.5 の `withEvents`、1.7 の `withItems` と同じ形。0r-66）。`ReliefWiringTests` が `withRelief(` が 2 回・`onZoomFitChange` の後に引数が無い事を見る |
| 22 | 1.7 の項目の配線の字（注を除き空白を詰めた字）: `.withEvents(` が 2 回、`.withItems(itemCanvas)` が 2 回、`.withItems(itemCanvas) .id(canvasIdentity)` と `.withItems(itemCanvas) .id(span.id)` の並び、`PaperItemCanvas.swift` の `tapLeavesPage(` と `withItems` の中身 | `ItemWiringTests.swift:39-50`・:73-80（cd4c72c。`TESTS_1_7` で凍結になる）【事実】 | `.withRelief(…)` を `.withEvents(…)` と `.withItems(itemCanvas)` の間に置く（`.withItems(itemCanvas)` と `.id(…)` の間に入れない）。`PaperItemCanvas.swift` は替えない。1.7 のファイルを 1 字も替えずに済む（第 3 版の直し。0r-66）。S0 の (g) で V の木でもう一度。`PaperItemCanvas.swift` は、`DayAccessibility.onPaper` へ渡す 2 行だけ足した（写真の手順では 1.7 のまま。1.7 の字は替えない。`ItemWiringTests` は替えずに通る。第 5 版） |

### 5.3 守り（凍結でないが、1.8 で替えない数と字）

- 1.7 の写真が宣言の所の外で 1 px も替わらない（`--screenshot-relief` が無い時は 1.7 の絵。§6.3〜§6.5）。
- `PaperPalette` の値（立体オフの色）。
- `tools/l10n/source/*.json` の今のキーの中身（足すだけ）。例外: `onboarding.access.text` と `NSCalendarsFullAccessUsageDescription`（`project.yml`・10 の言葉）の終わりの文だけを替えた（L313 の 6・§7.5。本人の承認待ち）。
- 1.5 の指で予定の UI テスト（iPhone・iPad 13 の 12・12）の数と結果。
- **平らな紙と立体の紙の写し**（第 4 版の直し 2）: `Paper/ReliefPaper.swift` は平らな紙の手順の写しを立体の形で描く（`drawPaper` の後に足す形ではない）。平らな紙（各 `drawPaper`・`YearPaper.draw`）を替える commit は、`ReliefPaper` の写しも替え、`ReliefPaperTests` で見る。

### 5.4 新しい単体テスト（凍結でない）

**Kit**（`TegakiKit/Tests/LayoutTests/`。`swift test` と KitChecks）:
- `ReliefPaletteTests`: 表の値、`EventTint` の 4.5:1・7:1（標準の 7 色・灰・黄・白に近い・黒に近い・壊れた hex）、過ぎた予定の 6%。RF-11。
- `ReliefLevelTests`: 1 つの式 `of(score:)` の境（0 / 0 と 1 の間 / 1 / 2.5）、日の点（予定 0.5・手書きのある所 1・項目 0.5、手書きのある所は同じ所を 2 回数えない）、予定の点の各項と「少なくとも 1 段」。RF-12。
- `CardPageKeyTests`: 4 つの id の形（`wa-`・`da-`・`dc-`・`ec-`。`wb-`・`db-` を作らない）、`ec-` の sha256 の頭 32 字（既知の値。日のある形と無い形）、`seriesId` が末尾の `/RID=<数字>` だけを 1 回切る（無ければそのまま、途中の `/RID=`・数字でない後ろ・数字の無い `/RID=` は切らない）、回の日（予定の時間帯の年月日。時間帯の境の見本、終日と浮動は端末の時間帯）、RP-8 の記録の形を見本に「この回だけ」直した回と全体を同じ日の中で動かした回で鍵が替わらない、**繰り返しでない予定（単発・終日）を日をまたいで動かしても鍵が同じ**、同じ系列の同じ日の 2 回は同じ鍵、保存の前は nil、`kind(of:)`、K-10 の字。RF-10・RF-40・RF-41・RF-54・RF-55。
- `InkGatherTests`: 日のカード（年・月・週の列の境・日・帯、開いたページの除外、週の始まりの 2 つの形）、予定のカード（±30 分の境、箱 +8 lu の境（形 C）、横に並んだ 2 つの予定の広げた箱が重なる所の線は両方に結び、片方の箱の側だけの所はその予定だけ、日の右のメモの列）。RF-13・RF-14・RF-46・RF-56。
- `ReliefGestureTests`: 数の表の値（`armDelay == 0.25` など。仮の数を替えたら同じ commit でここも替える）、`StopUpTracker` の状態の表（§3.3 の 8 行 × 境の値。Pencil が触れている・離して 1.5 秒の境で `.failed`、止めて離す・戻して離すで `.settled`）、`CardGesture.dismiss`・`swipe`（端 16 pt、横 ＞ 縦 × 2、0.4 秒）。RF-3〜RF-7。 第 3 版で足す: 0.25 秒より前の 6 pt（`earlyFailDistance`）と後の 10 pt（`postArmFailDistance`）が別の数で、0.25 秒止めてから上へ 10 pt の表の行が `.armed` → 傾きのまま（RF-35・RF-36）。`HeaderSwipe` の決め（日付の枠の中だけ・上へ 22 pt で縦 ≧ 横・`fails` は下へ 10 pt と横へ 10 pt で横 ＞ 上）と `HeaderSwallow` の印（擦りを認めて立ち、新しい触れの始まりか 1 回呑むと消える。認めた後に時間が経っても呑む・別の触れのタップと 2 回目のタップは呑まない・擦らなかったタップは呑まない。第 3 版の直し。RF-37・RF-58）。`secondTapWithin == 0.3`・`headerFailDistance == 10`。
- `CardSizeTests`: iPad・iPhone・横・Split View・中身の少ない日。RF-18。
- `BandInkLayoutTests`: 週・日のマス、原点、48 pt・24 pt・+144 pt、35% の上限との組（`AllDayBand.heightCap` の値と式を読むだけで替えない）。RF-19。
- `MotionPlanTests`: 動きの表の値と、動きを減らす時の形（回転・傾き・転がり 0、溶け合い 0.18 秒）。RF-23。
- `PageLabelTests`（Kit。**1.8 の D2 で役 X**。L293 の 8）: `StrokeBudget.pageLabel` の 4 つの新しい形の言葉（ja・en。KitStrings の鍵）と今の 4 種が替わらない事。`WeekStartImpact.weekPages` が `wa-` を数える事は、K が `DayContentsReliefTests` で済ませた（caa62c1）。
- `DayContentsReliefTests`（Kit の `InkModelTests`。新しいファイル。1.7 の `DayContentsTests` は `TESTS_1_7` で凍結になるので替えない）: `wa-` は列の中の線だけ、`da-`・`dc-` は線があれば、`ec-` はマス `note:YYYY-MM-DD` の日に数える。今の 4 種（`d-`・`w-`・`m1-`・`y-`）の答えは替わらない。RF-50。
- `ReliefDayTableTests`（Kit の `InkModelTests`。K）: 1 ページの日の入り、起動の時に読むページと捨てるページ、差し替え・消す、形の番号、週の始まりの形（もう一方の形の週のページを除く。K-11）、表の答えが今の形のページの中で `DayContents` と `InkGather.dayCard` と同じ（1 つの決め）。RF-45・RF-31（第 4 版で RF-31 の列にも足した。L293 の 6）。
- KitChecks（新しいファイル `CardPageChecks.swift`。凍結の `SpanInkChecks.swift` は替えない）: 新しい形（`wa-`・`da-`・`dc-`・`ec-` の正しい形・日付の無い形・`wa-` の日が月曜・日曜でない形・大文字の 16 進・31 字・33 字・`proto-` ＋ 新しい形・前置した名前）、**`wb-`・`db-` は今どおり書く形でない**、`SpanName` の `wa-`・`da-` の前置、F2 の通し（4 つとも）。新しい `ReliefChecks`（色・段・鍵・集める・数の表の全組）。RF-8・RF-9。

**アプリ**（`Tests/TegakiCalendarTests/`）:
- `ReliefHitTests`・`ReliefTapTests`: §3.2 の表、`leavesPage`（立体の行き先は true、`.quiet` は false、ほかは nil）、中身の無い日は今の答えと同じ行き先、「+n件」・月の棒（またぐ棒の点の下の日）・年のチップが `.daySlab`、年の溝の数字は `.dateLabel`、小さい画面の月の 44 pt、Pencil の後 0.5 秒・0.25 秒以上止めた指で `.quiet`、`handleTap` と点の答えに同じ Snapshot。項目の層が `ItemHit.target` の答えと同じ。RF-1・RF-2・RF-17・RF-27。
- `ReliefDayIndexTests`・`ReliefScenarioTests`: 日の表の作り直し・1 ページの差し替え・消えたページ・週の始まりの形・開いているページの保存前の線・起動の時に表を書いた時刻より `updatedAt` が新しいページを読み直す事（第 4 版。L293 の 5）。§3.12 の突き合わせの表の 3 行（確かめ表の行 5・7・14）。表の決めは Kit の `ReliefDayTableTests` で、ここは `Caches` の読み書きと呼ぶ所。 第 3 版で足す: 保存した表があれば起動で全部のページを読まない（読んだページの数を数える）、差分のページだけ読み直す、形が古い・表が無い時だけ全部を作る、出来るまでほかのページの点を出さない（RF-45）。
- `ReliefLiftTests`（役 Z。済み）: 認識器の子のクラスの答え（`shouldBeRequiredToFail(by:)` が canvas の pan にだけ真、`allowedTouchTypes`、`cancelsTouchesInView` が偽）と、`StopUpTracker` へのつなぎ。第 4 版で足した中身（L295 の 6・7・8）: 宣言の既定が 1.7 のキャンバス、キャンバスが入れ切りする所（R8-5）と、キャンバスだけの答えとして閲覧専用でもオンの行（`("read only", …, true)`。閲覧専用の `.off` は画面の `ReliefWiringTests`）、delegate の組（R8-6）、始まりの決め（R8-7）、取り消しの終わりが画面へ届く事（R8-5・R8-8・R8-9）、`.armed` の後の終わりがちょうど 1 つ、離した時の速さ（RF-59）、押しの時間を触れの時刻でも見る事と 2 つのタイマーを触れの時刻から数える事（RF-60）、`touchesEnded`・`touchesCancelled`・動いている間の手のひら・触れた時のほかの触れ（RF-61）。
- `ReliefDefaultPixelsDeskTests`（役 Z。済み。机の行を P の `ReliefDefaultPixelsTests` とぶつからないよう別のクラスにした）: 机の色が `ReliefPalette` の物、`paperRelief` が nil の時は暗い時も #ecebe6、入れると暗い時だけ #1c1c1b、ホストしたキャンバスの最初の状態（`testTheHostedCanvasStartsWithTheReliefAndItsDesk`）。R8-10。
- `FlipPlanTests` は `MotionPlanTests`（Kit）にまとめた。
- `CardChromeTests`: 閉じる道・送る・1 枚だけ・重ね・幕のタップの手のひらと Pencil の守り・キーボード。
- `DayCardModelTests`・`EventCardModelTests`: 中身の並び、予定が多い日の縮み、月の予定を押した時の光る所、「いまここ」、時刻の読み取り（ja・en・de の形）、読んだ割合、目次（見出し 4 つ以上）。
- `EventCardFactsTests`: 見本の予定（`DemoEventBook`）から読む形。
- `CardItemsTests`: 1.7 の項目の集め方（`day`、予定の箱との重なり 30% と +8 lu の境）、並び、届いていない物。
- `CardInkPageTests`: `dc-`・`ec-` のページ、余白の lu（幅 1,000）、`note:YYYY-MM-DD`、結び先の無い手書きの決め `CardMarginOrphans.unlinked`（外の id が替わった時に前の鍵のページが結び先の無い手書きに出る）、`updatedAt` を上げる（`+ 1`）。RF-21。
- `SurfaceUndoOrderTests`: 紙 → 帯 → カードの余白 → 項目の順に書いた後の ↶ の順、カードを閉じた時に余白の分が外れる。RF-28。
- `BandInkSessionTests`: 2 つのセッションの保存の順、差分は帯のセッションにだけ、全て消す・アカウントの切り替えで両方を捨てる、1 ページの道と横つなぎの道。
- `BandRestoreTests`: 候補の決め（旧帯の高さの中だけ）、x の戻し、帯の保存の後に墓標、保存に失敗したら墓標なし。RF-20。
- `ReliefPaperTests`: 立体オンで板が描かれる（画素で見る所を決めた小さな見本）、年のまとめ塗りのパスの数（色ごとに 1 つ）、描く層（今の線が予定の板の上。RF-29）、横つなぎの窓の 2 ページ目の日の板が描かれる（`ReliefStyle` の日の鍵から。紙の中身の型に足さない事の守り。RF-30）。 第 3 版で足す: 細い形（側面は面の下の帯だけ・1 lu が 1 画素より小さい倍率では縁の線を描かない。描いたパスを数える）と、月の厚み 3 / 4.5 / 6 lu（RF-48・RF-51）。
- `ReliefDefaultPixelsTests`: `PaperView`・`AllDayBandView`・`StickyHeaderView` の既定の引数の絵が、`relief: nil` を明示した物と 1 バイトも同じ、`relief` を入れて nil に戻すと描き直しが 1 回（`displayRequestCount`）。RF-15・RF-16。
- `DayAccessibilityTests`: 日の要素の名前（ja・en）、活性化 ＝ 日のカード、操作「この日のページへ」、`eventSpoken` の `day:` の混ぜ方。RF-22。
- `ReliefShotsTests`: 引数の読み（`--screenshot-relief` が無い時は off、`--screenshot-card`・`--screenshot-band-ink`・`--screenshot-band-restore`）、写真の手順で TipKit を出さない。RF-24・RF-25。
- `ReliefWiringTests`（コードの字を読む。`EventRepeatWiringTests` の形。第 4 版: 閲覧専用の間と「指でも書く」オンの間に `ReliefCanvasWiring.liftMode` が `.off` の行を足す。L295 の 5・RF-62）: `AllDayBandView.swift` の `onBarTap(` が 1 つのまま、`onBarSpokenOpen` が編集を開く、`CalendarRootScreen.swift` の `openEdit(eventId:)` の塊が 1.7 の V の字と同じ、`PaperView.init` に `ReliefChoice` の字が無い、`EventFacts` の宣言が 1.7 の V の字と同じ。RF-26。 第 3 版で足す: `CalendarRootScreen.swift` で `.withRelief(` が 2 回あり、どちらも `.withEvents(` の後で `.withItems(itemCanvas)` の前、1.7 の `.withItems(itemCanvas) .id(canvasIdentity)`・`.withItems(itemCanvas) .id(span.id)` の並びが残る（第 3 版の直し。RF-53）、`InkCanvasView(` の 2 つの呼び出しに 1.8 の引数（`paperRelief:` ほか）が無い（RF-49。凍結の `ZoomFitWiringTests` も落ちる）。`project.yml` に `CADisableMinimumFrameDurationOnPhone: true` がある（RF-47）。
- `ReliefCardGlueTests`（まとめ。第 4 版の直し・直し 2）: 枠の巻きが 1 つ、余白が枠へ渡る、iCloud の余白、境目の保存と捨てる、予定の新しい id への結び直し、余白の ↶ ↷ と並びの持ち主、項目が替わった時の読み直し、閲覧専用の余白のお知らせ、開いていないページの札、元のページの決め、多くの日を 1 回で答える形が 1 日ずつと同じ、余白の鍵が D と M で同じ、画面の新しい行。
- `ReliefHeldFlipTests`（F。直し 2）: 浮く・傾く・座る・そのままくるりへ、⌘Z、光、id の替わり、並びの作り直し、紙の場所と窓の点。
- `ReliefSettingsTests`: 設定の鍵と既定、オフでもカードが開く、アクセシビリティの設定で `ReliefStyle` が替わる。
- `CardOtherPagesTests`（L306 の 2）: 読むページの決め（開いた形ごと・週の始まりの 2 つの形・日をまたぐ予定・終日）、週で開いて日・日で開いて週・月で開いて両方、項目、1 日に多くの予定、無い・壊れたファイル、カードの間に届く・替わる・消える、この端末が書く、一番新しい答えだけ、全て消す、アカウントの切り替え、「あとで」の後、閉じたカード、予定が動く、日のカード、読んでいる所を止める表、窓の中で動かない事と滑る事、絵の場所、カレンダーに聞くのは 1 回だけでカードが着いた後（直し 3）。`ReliefCardGlueTests` に `testTheCardsOtherPagesAreWiredInTheScreen`（画面の 3 行と、週・日のページの予定の日の幅）。
- 第 6 版で足した物（1.7 のコードの上に移した後と、見直しの直し）: `ReliefEventsOnItemsTests` 9 本（立体のマスのオンで、項目の上の予定の小さい絵と直した紙。絵の場所・影・鍵・直した紙の端・透明度を下げる時に影が無い事）、`ReliefDrawnTests` 4 本（描いた字のコントラスト、過ぎた予定の面、年の今日の枠、棒の字）、`ReliefWiringTests.testACardEndsATapThatWaitsForItsInk`・`testADotThatComesAfterItsCardGoes`・`testOnlyTheTapsOwnLateDotGoes`、`DayAccessibilityTests.testTheItemsAreReadOnce`、`ReliefTapTests`・`PencilRecencyTests`・`ReliefSinkTests`・`AllDayInkCanvasTests` に線の後の点、`CardChromeTests` に数の幅、`EventCardModelTests` にメモの行の送り、`CardMarginCanvasTests` に罫。
- 直し 3 までに足したクラス: `ReliefSinkTests`（沈み）、`CardHeadingsTests`（残る節の題）、`ReliefHeadingTests`（見出しの色）、`ReliefWordsTests`（字）、`CardLookTests`（カードの色のコントラスト・過ぎた行・札の地）、`SlabTurnTests`（側面・陰・走る光・指の速さ・閉じると板の絵が裏から来て座る事・回る軸・くぼみが幕の下にある事・弾みと教えの傾きが触れで消える事・平らな紙で何も浮かない事）、`ReliefBounceTests`（どの板が・いつ弾むか、手書きだけで起きる事）、`ReliefTipTests`（言葉・出る時・1 度だけ）。Kit の `InkGatherTests`・`ReliefDayTableTests` に、1 回の読みの数が 1 本ずつの読みと同じ事。
- `YearSummaryTests`: 年の時刻の予定のまとめ（数・色 3 つ。豊かさは `YearTimedNote`）が今のループから作られ、問い合わせが増えない（見本の EventKit の数え）。
- `PencilRecencyTests`: 窓の見張りの Pencil の時刻と 0.5 秒・1.5 秒、指の触れ始めの時刻と 0.25 秒、同じタップの時刻で同じ Snapshot、指が離れた時刻と次の触れの始まりの差（`secondTapWithin`）、板の上で離れたタップの候補の合図、新しい触れの始まりの知らせ（`HeaderSwallow.touchBegan`）。第 5 版で足す: 書いている手の指（`tapIsTheWritingHands`。触れている間・離れて 0.5 秒。指が離れた時刻で見る）と `pencilWrites(within:)`。
- B（終日の欄。第 5 版）: `BandInkSessionTests`・`BandInkPathsTests`・`BandRestoreTests`・`BandRestorePathsTests`・`BandRestoreBookTests`・`BandInkFrameTests`・`BandInkPDFTests`・`AllDayInkCanvasTests`・`ScreenUndoLineTests`・`ScreenUndoCanvasTests`・`BandInkWiringTests`・`BandBarsPlaceTests`（バーの場所・メニュー・重なりの順）・`WritingHoldTests`（書いている間は行・段・「戻す」の行の高さを替えない。Pencil と、「指でも書く」の指。離れて 0.3 秒。別の週へ移った時は待たない）。`AllDayInkCanvasTests` には、バーの上の触れの分け方・押し・長押しの 3 本と、書いている手の指が何も開かない 1 本。`BandInkPathsTests` には、保存の前の終日の欄の線が日のカードに出る 2 本。`BandRestoreTests`・`BandRestorePathsTests` には、写しの id、2 台で別々に戻した時・帯の保存と墓標の間に終わった時・写しが消されていた時の 4 本。`PKCanvasView` を作る `AllDayInkCanvasTests` はシミュレータだけで回す。
- `PaperFitTests.testTheRaisedWeekHeadingIsWholeOnAnIPhone`（立体の週の見出しの曜日が、10 の言葉で 375〜440 pt の画面に 11 pt のまま入る。320 pt では縮むだけ）。
- 第 4 版の表に名前が無かったクラス: `BandBarSpokenTests`（帯のバーの読み上げ）・`CardHostedFormTests`（枠の中の形）・`CardInDarkTests`（暗い時もカードは明るい）・`CardMarginCanvasTests`（余白のキャンバス）・`CardPlaceTests`（場所の座標と聞き直し）・`EventCardKeysTests`（動かした予定の余白）・`FlipCardHostTests`（枠の開く・閉じる・触れ。閉じ始めて 0.3 秒の後は触れを紙へ渡す）・`FlipCardTreeTests`（出ている間だけ木に入る）・`MapPlaceWordsTests`（地図と許可の文の字）。
- 第 5 版で足した 1 本ずつ: `DayAccessibilityTests.testAPageWithoutDaysIsGivenByTheClearViewToo`（週・日も透明な入れ物）、`ReliefWiringTests.testEachPartCanBeLeftOut`（`ReliefFeatures` の 5 つ）、`DayCardModelTests`（予定の行の読み上げ）。
- `HeaderSwipeUpTests`（第 3 版）: 窓の認識器の作り（`canBePrevented(by:)` が偽、ほかの認識器と同時に認める、`allowedTouchTypes` が `direct` と `indirectPointer` だけで Pencil を含まない、`shouldReceive` が見出しの日付の枠の外で偽）、`cancelsTouchesInView` が真・`delaysTouchesBegan`・`delaysTouchesEnded` が偽、2 本目の指で失敗、擦りの後の同じ触れのボタンのタップを呑む道（認めた後 1.0 秒止めてから離しても呑む）と、擦らなかったタップ・後の別の触れのタップを通す道（呑んだ数・通した数を数える小さな見本。第 3 版の直し）。RF-37〜RF-39・RF-58。
- `CardScrollViewTests`（第 3 版。直しで start4）: 余白で始まった触れに 2 本目の指が触れた時（動く前）だけ、余白の下の認識器の全部（`drawingGestureRecognizer` と、試しに足した数え用の認識器）の `isEnabled` を 1 回切って戻し、書きかけの線を捨てる。余白の外で始まった触れ・1 本だけ・「指でも書く」オフでは切らない。守り: `drawingGestureRecognizer` と同じ型の認識器がほかに無い代わりのビューの木では切らず、記録が 1 回だけ出る（2 回目のたどりでも 1 回のまま）。RF-43・RF-57。
- `FlipPrebuildTests`（第 3 版。直しで時刻の決めを足した）: 指が板の上で離れた合図で写しとカードの面を作る、2 回目のタップで捨てる（その日のページへ）、2 回目かどうかは `UITouch` の時刻で決める（主の流れを 80 ms 止めた見本で、離れてから 0.25 秒後に始まった触れの `onTap` が遅れて来ても 2 回目と決め、カードを開かない。0.35 秒後なら 1 回目のタップ）、日のページでは作ってからくるりを始める、閉じる時にカードを描き直さない（描いた回数を数える）。RF-44。
- `CardInkPageTests` に足す（第 3 版）: 保存の前の予定（新しく作って保存していない物）には `ec-` の鍵を作らず、保存の後に作る。RF-42。
- `ReliefTapTests` に足す（第 3 版）: 予定か項目を選んでいる間は、予定の箱・中身のある日を押しても立体の行き先を出さない（1.7 の「選びを外すだけ」へ落ちる）。`event` が `EventHit.Kind.item` の時は予定と見ない。RF-52。

- 速い道の組（build.yml の `CLASSES=` の正規表現）に、上のアプリのクラスを名前で足す（D0 の配線で足すので、D0 の速い道は今ある物の数のまま）。
- `Real13LedgerTests` は 1.8 で 7 本になる（5 本から。`compat-relief` を読む 2 本）ので、その段の数の確かめを「Executed 5 tests」から「Executed 7 tests」に替える（D1）。
- 古い版の読み（`compat-18.sh`）は、確かめの数が README の数（v10 66・v11 70・v123 70・v13 78）より少なければ error（見本が読まれず 0 件でも緑にならないように）。多い時は警告だけ（第 6 版）。
- **互換**（K-7）: `TegakiKit/Tests/Fixtures/compat-relief/` に 4 つのページの見本（`wa-2027-03-01`（列 3 つに線・墓標つき）、`da-2027-03-02`、`dc-2027-03-02`、`ec-<16 進 32 字>`（`note:2027-03-02`）。どれも 1.7 の項目を 1 つ含む）と `MANIFEST` を足す（C17 §4.2 の `compat-span-17` と同じ形。第 3 版の直し）。
  - 見本は KitChecks の書き出しの口 `--write-compat-relief [<フォルダ>]`（`--out <フォルダ>` も読む）で書き、書き出し直すとバイトまで同じ。build.yml に段「The compat-relief fixtures the Kit writes (after a failed KitChecks)」（KitChecks が落ちた時だけ成果物に）。
  - v10・v11・v123・v13 の本物の Kit（`tools/span-compat/run.sh … compat-relief`。Probe の期待の表は 1.7 の `expectedDrawn17` と同じ形で足す。新しいページは古い版のどの道でも開かないので、描く線は 0 の見込み【見込み。D1 で数える】）で、読む → 書く で線・墓標・項目・知らない欄が 1 バイトも替わらない事。
  - アプリの台帳 `Real123LedgerTests`・`Real13LedgerTests` が新しいフォルダも読む（環境の変数 `TEGAKI_COMPAT_RELIEF_FIXTURES`。1.7 の `TEGAKI_COMPAT_SPAN_17_FIXTURES` と同じ形。build.yml の compat-v1-0 の 2 つのアプリのテストの段に `TEST_RUNNER_TEGAKI_COMPAT_RELIEF_FIXTURES` を足す）。
  - 本物の 1.0（`tools/compat10/run.sh`）: 見本を compat11 のフォルダに写し、同期の merge で消えない事（`wa-` は月曜の形だけ写す。名前は今のフォルダとぶつからない事を KitChecks で見る）。
  - Kit の新しいクラス `CompatRelief18Tests`（置く所は D1a の G が決めて記録に書く。G は `TegakiKit/Tests/CompatRelief18Tests/` に置いた。`testEveryReliefPageIsCarriedUnchanged` ほか。RF-8 の列）。見本を決めたら `tools/span/FIXTURES_1_8.sha256`（5 行）で凍結する（D1。§5.1）。第 3 版の「fixture は 1.9 の D0 で凍結する」はやめた（C17 は見本を D1 で凍結した）。

### 5.5 UI テスト（`ReliefCardUITests`・`BandInkUITests`。iPhone と iPad）

- 写真の手順の見本（`--screenshot-mode`・`--screenshot-relief on`・`--screenshot-probe`・`--screenshot-event-writes`）で起こす。**押す・ボタンを押す・ラベルと frame を読むだけ**。止めて上へ・払う・見出しを擦る（時間の窓のある触り方）は UI テストに入れない（遅い実行機で時間の窓が揺れる。1.5・1.6 の記録。0r-41）。それらは単体テスト（`StopUpTracker`・`CardGesture`）と手元の通し・本人の表で見る。
- `ReliefCardUITests`:
  1. 週の見本の予定の箱を押す → 予定のカード（識別 `card.event`）が出る。× で閉じ、紙の probe と `events.state` が前と同じで、同じ所をもう一度押すと同じカードが開く（予定の箱の要素は VoiceOver の間だけある）。
  2. 月の中身のある日の空いた所を押す → 日のカード（`card.day`）。見出しの › で次の中身のある日、‹ で戻る。× で閉じる。
  3. 月の中身の無い日（見本で決めた日。どのページにもその日の予定・手書き・項目が無い日）を押す → カードが出ない。日付の数字（中身のある日の 1.0 の字の枠）を押す → その日のページ（`span.state` か題）。iPhone は「指でも書く」オンで行い、押した点が 1 本残ることも見る。PencilKit の「すべてを選択」のメニューが出た時は、中身の無い所をもう一度押して閉じてから日付を押す（メニューが遅れて出て、日付を押してもページが替わらなかった時だけ、もう 1 度押す。log に書く）。
  4. 日のカードの予定の「開く ›」→ 予定のカードが重なり、「‹」で日のカードへ戻る。「予定を編集」→ 編集の画面（題も「予定を編集」）→「キャンセル」→ カードが残る。「開く ›」とカードのボタンは、frame の真ん中を押す（写真の手順ではカードの中の `isHittable` が偽になる）。
  5. （iPhone、「指でも書く」オン）予定の箱を押す → カード → probe の線の数が押す前と同じ（点が残らない）→ 閉じる → まだ同じ。週のページと、日のページ（点がカードの後から届く所。第 6 版）の 2 つで。
  6. （第 3 版）週の見出しの日付を押す → その日のページ（`span.state` か題）。カードは出ない（擦らないタップは呑まれない。お尋ね 1 のア。窓の認識器の呑む道を壊すと落ちる）。
- `BandInkUITests`（iPhone、「指でも書く」オン）:
  1. 週の終日の欄の、予定の無い列の書ける行を指でなぞる → 帯の probe（新しい識別 `band.probe`）の線の数が 1 増え、紙の probe は替わらない。↶ で戻る。
  2. 日のページ（予定 0 件の見本の日）で、終日の欄の書ける行が 48 pt 以上ある（frame）。
- iPhone: ジョブ「UI tests (iPhone)」が `-only-testing:TegakiCalendarUITests` を全部走らせるので自動で入る【事実: C161 §5.5】。
- **押し直し**（第 6 版）: 押してもカードが来ない時は、アプリが書いた触れの跡（`Df@`・`Uf@`）を読む。機械が押しを 250 ms（`holdNoOpen`）以上に伸ばした時だけ、「held <n> ms by the machine」と log に書いて押し直す（2 回まで）。それより短い押しでカードが来ない時は、そのまま落とす（本当の不具合を隠さない）。手元の 60 回は中央値 79 ms・最大 188 ms、CI の 10 回は 65〜84 ms【事実: 見直し `rev-uici`】。
- iPad: 新しい段「Relief UI on an iPad (1.8)」（fixed-rows-shots のジョブ、`steps.required.outputs.ipad13`、1.6.1 の段の形）。中身は `tools/ci/relief-ui-ipad.sh`。`ReliefCardUITests` の 1〜4 と 6（5 と `BandInkUITests` は「指でも書く」オンの iPhone の形）。

### 5.6 そのまま通す数（V の宣言の式。1.7 の V の run と Duo が元。S0 で「1.7 の V」の列を入れる）

| 数 | 1.7 の V | 1.8 で |
| --- | --- | --- |
| 単体（飛ばし・クラス） | （S0） | ＋ §5.4 のアプリの新しいクラス 57（第 5 版で、まとめ `r18-w-int3` を数えた【事実: grep】。1.7 の土台 e422c35 との差）。本数は S0 の版で 1.7 の V と並べる |
| 速い道 | （S0） | ＋ 同じクラス |
| 同期の繰り返し | （S0。1.6 で 5,600） | 同じ |
| KitChecks（閾値） | （S0） | ＋ `CardPageChecks` と `ReliefChecks` の分。閾値は 135987（1.7 と合わせた木で 136,037 を数え、50 を引いた。1.7 の V の後に S0 で数え直す。凍結の `SpanInkChecks` の期待は 1 つも替わらない） |
| Kit のテスト | （S0） | ＋ §5.4 の Kit の 11 クラス（`ReliefDayTableTests` を含む）と互換の `CompatRelief18Tests` |
| 凍結 | （S0） | ＋ `TESTS_1_7`（1 段、D0）＋ `FIXTURES_1_8`（5 行・1 段、D1）。`DATA_1_1` は 20 行のまま（1 行目と 19 行目の値が替わる） |
| lint L-1・idiom | （S0） | 新しいファイルの数だけ増える |
| lint L-2・L-6 | （S0） | 新しいキーの数 × 1・× 16 だけ増える（§7.1） |
| lint L-4（複数形の組） | （S0） | 「予定 n」「写真 n」「書類 n」「札 n」「約 n 分」の分【見込み: ＋ 5】 |
| build.yml の大きさ | （S0） | **345,000 B 以下**（§6.2） |
| UI tests (iPhone)（飛ばし） | （S0） | ＋ `ReliefCardUITests` 6・`BandInkUITests` 2 |
| iPhone の指で予定・iPad 13 の指で予定 | 12・12 | 同じ |
| compat | （S0。1.6 で 131） | ＋ 互換の新しい本数【見込み: ＋ 8〜12】。本物の 1.0 の real N も増える（D1 で数える） |
| Duo | 5 ＋ 写真 16 | 同じ（`--screenshot-relief` 無し ＝ 1.7 の絵。宣言の所は設定の写真の「立体のマス」の行だけ） |
| J-4 | 77（見込み） | 同じ数。宣言の所は §6.3 |
| 1.6 の繰り返し・1.6.1 の日付・1.7 の新しい写真 | （S0） | 同じ（宣言の所なし） |
| 新しい写真（立体） | — | **29**（§6.5） |
| iPad の立体の UI | — | 5（`ReliefCardUITests` の 1〜4 と 6） |

- 「1.7 の V」の列（（S0）の所）は **S0 の版で**入れる（第 4 版では入れない。1.7 の V のタグが要る）。
- **描き直しの線**（1.7 の 0q-60・0q-115）は、立体のマスのオンでも同じ数（中央値 8 ms・p95 16 ms）で、同じ中身の描き直しと、新しい画面で初めて開く時の 2 つを見る。横つなぎの月と週、開いた・2 倍・最大の倍率、iPhone 17 と iPad 13。荷 30 を越える間は測らず、荷を書く（第 6 版）。
- 手元の前倒しの数（固定の 39 クラス 703 件、iPhone の 168 クラス、KitChecks 136,029 件、Kit のテスト 497 件。§1.1・§8.1）は手元の物で、この表の宣言の数ではない（CI の数は D1 の通しの run で数える）。
- **訳の前の赤**（第 4 版の直し）: 新しいキーの訳（D2 の X）が入るまで、lint の L-2（8 つの言葉が足りない）と `LocalizationBundleTests.testEveryLanguageBundleHasEveryKey`（zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR の 8 つで新しいキーが無い）は赤のまま。手元の前倒しとまとめの読みでは、この 2 つをこの訳で赤と数え、ほかの落ちと分ける。ja と en が無い・`testJapaneseMatchesTheOneOneBaseline` の落ちは、試しの入れ物の字が古い時の物で、赤に数えない（入れ物を今の `Localizable.xcstrings` で作り直す）。D1 の通しの run の前に X の訳が入っていなければ、その時の宣言にこの 2 つを書く。

### 5.7 変異（`r18-q-m1`。取り込まない。D1c）

1.6・1.6.1 と同じ手順（C161 §5.7）: 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く。**単体テストだけ**）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。先に速い道の `r18-q-m1-<組>` で回して表を決め、最後に `r18-q-m1`（単体の全部のクラス ＋ compat）で 1 回。UI でしか見えない変異は作らない（決めを純粋な関数と字の読みに出してある）。凍結のファイルの変異（RF-8・RF-9）は変異の枝だけで許す（`DATA_1_1` の段が落ちる事も表に書く）。

| # | 変異 | 落ちるはずの物 |
| --- | --- | --- |
| RF-1 | `ReliefTap.target` で項目を予定より上にする | `ReliefHitTests` |
| RF-2 | `ReliefTap.leavesPage` がカードを開くタップで偽 | `ReliefTapTests` |
| RF-3 | `armDelay` を 0.18 に | `ReliefGestureTests`・KitChecks |
| RF-4 | 上への始まりで縦 ≧ 横 × 1.5 を見ない | `ReliefGestureTests` |
| RF-5 | 裏返るを速さなしの 22 pt に | `ReliefGestureTests` |
| RF-6 | 見出しを下へ閉じるを 30 pt に | `ReliefGestureTests` |
| RF-7 | 端 16 pt から始まった指でも送る | `ReliefGestureTests` |
| RF-8 | `SpanGuard.isWriteForm` が `dc-` を断る | KitChecks（`CardPageChecks`）・`CardInkPageTests`・`CompatRelief18Tests`（`testEveryReliefPageIsCarriedUnchanged`）・凍結の `DATA_1_1` の段（第 4 版で `CompatRelief18Tests` を足した） |
| RF-9 | `SpanGuard.isWriteForm` が大文字の 16 進の `ec-` を通す | KitChecks・凍結の `DATA_1_1` の段（手元で回した時、KitChecks の FAIL の行は 28【事実: 見直し】） |
| RF-10 | `ec-` の鍵で繰り返しの回の日を足さない（同じ系列の回がみな同じ鍵になる） | `CardPageKeyTests` |
| RF-11 | `EventTint` の面を色 20% に（字のコントラストが落ちる） | `ReliefPaletteTests` |
| RF-12 | `ReliefLevel.of` の 1 段と 2 段の境を 1.5 に（§3.12 の突き合わせの 1 行目が厚くならない） | `ReliefLevelTests`・`ReliefScenarioTests` |
| RF-13 | 週の列を線の左端で決める（真ん中でなく） | `InkGatherTests` |
| RF-14 | 年・月から開いた時に「このページ」を出さない（開いたページの線をどこにも入れない） | `InkGatherTests` |
| RF-15 | `PaperView` の `relief` の既定をオンに | `ReliefDefaultPixelsTests`・凍結の `PaperViewTests` |
| RF-16 | `AllDayBandView` の `layer` の既定を `.columns` に | `ReliefDefaultPixelsTests`・凍結の `PaperSpanTests` |
| RF-17 | Pencil の後の 0.5 秒を 0 に | `ReliefTapTests`・`PencilRecencyTests` |
| RF-18 | iPad のカードの幅を 画面 − 32 に | `CardSizeTests` |
| RF-19 | 予定 0 件の日の帯の書ける行を 0 に | `BandInkLayoutTests` |
| RF-20 | 昔の帯の手書きを戻す時、帯の保存の前に墓標を付ける | `BandRestoreTests` |
| RF-21 | 余白の線を pt で持つ（幅 1,000 lu でなく） | `CardInkPageTests` |
| RF-22 | 日の要素の活性化をその日のページへ | `DayAccessibilityTests` |
| RF-23 | 動きを減らす時も回す | `MotionPlanTests` |
| RF-24 | `--screenshot-relief` が無い時をオンに | `ReliefShotsTests` |
| RF-25 | 写真の手順でも TipKit を出す | `ReliefShotsTests` |
| RF-26 | 帯のバーの読み上げの活性化をカードへ | `ReliefWiringTests` |
| RF-27 | 「+n件」を `.dateLabel` のままにする | `ReliefHitTests` |
| RF-28 | ↶ を面ごとの並びで戻す（1 本の並びを使わない） | `SurfaceUndoOrderTests` |
| RF-29 | 今の線を予定の板の下に描く | `ReliefPaperTests` |
| RF-30 | 日の段を紙の中身の型からだけ読む（`ReliefStyle` の日の鍵を見ない） | `ReliefPaperTests` |
| RF-31 | 日の点にほかのページの手書きを数えない（`ReliefDayIndex` を見ない） | `ReliefLevelTests`・`ReliefScenarioTests`・`ReliefDayTableTests`（第 4 版で足した。L293 の 6） |
| RF-32 | 止めて上へを Pencil の後 1.5 秒の間も始める | `ReliefGestureTests` |
| RF-33 | 0.25 秒以上止めて離した指を開く | `ReliefTapTests`・`PencilRecencyTests` |
| RF-34 | 点の答えの閉包だけが Snapshot を見ない（開かないのに点が消える） | `ReliefTapTests` |
| RF-35 | 0.25 秒より前の失敗の距離 `earlyFailDistance` を 10 pt に戻す（第 3 版。L288 の 11） | `ReliefGestureTests` |
| RF-36 | 0.25 秒の後の下・横の失敗の距離を `earlyFailDistance` と同じ 1 つの数（6 pt）にする | `ReliefGestureTests` |
| RF-37 | 見出しの擦りの後のボタンのタップを呑まない／触れでなく時計（0.5 秒）で呑む／呑む印を新しい触れの始まりで消さない（3 つの変異。第 3 版の直し、L289） | `ReliefGestureTests`・`HeaderSwipeUpTests` |
| RF-38 | 窓の認識器の `canBePrevented(by:)` を真に戻す（同時に認めない） | `HeaderSwipeUpTests` |
| RF-39 | 窓の認識器の `allowedTouchTypes` に Pencil を足す／`shouldReceive` を日付の枠の外でも真にする（2 つの変異） | `HeaderSwipeUpTests` |
| RF-40 | `ec-` の鍵で外の id の後ろの `/RID=…` を切らない／末尾でない `/RID=` も切る（2 つの変異。L288 の 7・L289） | `CardPageKeyTests` |
| RF-41 | `ec-` の鍵の回の日の代わりに `occurrenceDate` の秒を使う | `CardPageKeyTests` |
| RF-42 | 保存の前の予定にも `ec-` の鍵を作る | `CardInkPageTests` |
| RF-43 | `CardScrollView` の start4 の「余白の認識器を全部切って戻す」を外す／`drawingGestureRecognizer` だけを切る（2 つの変異。L288 の 9・L289） | `CardScrollViewTests` |
| RF-44 | くるりの写しとカードを叩いた時に作る（先に作るを外す）／閉じる時にカードを描き直す／2 回目のタップを `onTap` の届いた時刻で決める（`UITouch` の時刻を見ない）（3 つの変異。L288 の 1・L289） | `FlipPrebuildTests` |
| RF-45 | `ReliefDayIndex` を起動のたびに全ページから作り直す（保存した表を読まない。L288 の 2） | `ReliefDayIndexTests`・`ReliefDayTableTests` |
| RF-46 | 予定のそばの手書きの横の決めを列（形 A）に戻す（L288 の 5） | `InkGatherTests` |
| RF-47 | `project.yml` から `CADisableMinimumFrameDurationOnPhone` を外す（L288 の 3） | `ReliefWiringTests` |
| RF-48 | 細い形をやめ、面と同じ大きさの板を面の下に丸ごと塗る（L288 の 2） | `ReliefPaperTests` |
| RF-49 | R8-1 の値を `InkCanvasView` の呼び出しの最後の引数で入れる（`withRelief` をやめる。§2.1） | `ReliefWiringTests`（凍結の `ZoomFitWiringTests` も落ちる。凍結の落ちは数に入れて表に書く） |
| RF-50 | `DayContents.holdsInk` に新しい 4 つの形を足さない | `DayContentsReliefTests`・`ReliefScenarioTests` |
| RF-51 | 月の厚みの表を 3 / 4.5 / 6 lu から替える（週の表と別の数） | `ReliefPaperTests` |
| RF-52 | 予定か項目を選んでいる間も立体の行き先を出す | `ReliefTapTests` |
| RF-53 | `.withRelief(…)` を `.withItems(itemCanvas)` の後（`.id(…)` の前）に置く（第 3 版の置き場） | `ReliefWiringTests`（凍結になる 1.7 の `ItemWiringTests` も落ちる。凍結の落ちは数に入れて表に書く） |
| RF-54 | 繰り返しでない予定の `ec-` の鍵にも日を足す（第 3 版の式） | `CardPageKeyTests` |
| RF-55 | 時間帯の無い予定（浮動）の回の日を決まった時間帯（UTC）で読む | `CardPageKeyTests` |
| RF-56 | 広げた箱が重なる所の線を、横に近い方の予定だけに結ぶ | `InkGatherTests` |
| RF-57 | start4 の守りを外す（認識器が見つからない時も切る）／守りの記録を毎回出す（2 つの変異） | `CardScrollViewTests` |
| RF-58 | `HeaderSwipe.fails` が横の動きを見ない（下へだけで失敗） | `ReliefGestureTests` |
| RF-59 | 離した点で速さを測り直す（最後の点を繰り返す離しで速さ 0） | `ReliefLiftTests` |
| RF-60 | 押しの時間をタイマーだけで見る／押しのタイマーを掴みのタイマーの後から数える（2 つの変異） | `ReliefLiftTests` |
| RF-61 | `touchesEnded` で up でなく取り消す／動いている間の手のひらを見ない／触れた時のほかの触れを見ない／`touchesCancelled` で何も送らない（4 つの変異） | `ReliefLiftTests` |
| RF-62 | `ReliefCanvasWiring.liftMode` が閲覧専用の間も `.on` を渡す（L295 の 5） | `ReliefWiringTests` |

- **RF-63〜RF-73**（第 5 版で足した。part B と見直しの直しごとに、直しを外すと落ちる単体テストを 1 つ以上）:

| # | 変異 | 落ちるはずの物 |
| --- | --- | --- |
| RF-63 | 帯のキャンバスをバーの下へ戻す | `BandBarsPlaceTests`（`testTheCanvasLiesOverTheBars`） |
| RF-64 | バーの上の Pencil をバーの押しにする | `AllDayInkCanvasTests`（`testATouchOnABarIsTheBars`） |
| RF-65 | 候補が無くても設定の行を出す | `BandRestoreBookTests`・`BandInkWiringTests` |
| RF-66 | `openPages` から終日の欄を外す | `BandInkPathsTests`（2 本） |
| RF-67 | 書いている間も帯の高さを替える（`WritingHold.isHeld` をいつも偽に） | `WritingHoldTests` |
| RF-68 | 「戻す」の写しの id を毎回新しく作る | `BandRestoreTests`・`BandRestorePathsTests` |
| RF-69 | 書いている手の指でも、バー・列のタップを開く（`BandPencil.handTapped` を見ない） | `AllDayInkCanvasTests`（`testTheWritingHandOpensNothing`） |
| RF-70 | 閉じているカードの枠が、終わりまで触れを取る | `FlipCardHostTests`（`testAClosingCardLeavesThePaperToTheHand`） |
| RF-71 | 週・日の読み上げの要素をキャンバスに持たせる（1.7 の形に戻す） | `DayAccessibilityTests` |
| RF-72 | 「戻す」の後も ↷ を残す | `ScreenUndoLineTests` |
| RF-73 | 写しの保存に失敗した時、前からあった同じ id の線も消す | `BandInkSessionTests` |

手元で回した【事実: iPhone 17 のシミュレータ、2026-12-24】: RF-64〜RF-73 を 1 つずつ入れて、関わる 13 クラス（169 本）を回すと、どれも表のクラスのテストが落ちる。変異なしでは 169 本とも通る。RF-63 はまとめの役が前に回し、表のテストが落ちた。D1c で全部のクラスで回す。

- **RF-74〜RF-84**（第 6 版で足した。1.7 のコードの上に移した後と、見直しの直し）:

| # | 変異 | 落ちるはずの物 |
| --- | --- | --- |
| RF-74 | 読み上げの鏡が透明なビューを見ない | `DayAccessibilityTests`（`testTheItemsAreReadOnce`） |
| RF-75 | 項目の上の予定の絵の鍵から `Look.relief` を外す | `ReliefEventsOnItemsTests`（`testThePictureFollowsTheRelief`） |
| RF-76 | 同じ鍵から `beside` を外す | `ReliefEventsOnItemsTests`（`testNoShadowLiesOnASlabBesideAnItem`） |
| RF-77 | 描く所の外の予定の影を描かない | `ReliefEventsOnItemsTests`（`testAPartHoldsTheShadowOfAnEventAboveIt`） |
| RF-78 | コントラストを上げた時のふちの幅を、絵の場所に入れない | `ReliefEventsOnItemsTests`（`testThePlaceHoldsTheSideAndTheShadow`） |
| RF-79 | 直した紙を、場所ちょうどの大きさで描く（1 px 広げない） | `ReliefEventsOnItemsTests`（`testAMendHasTheEdgeOfAnEventRightBesideIt`） |
| RF-80 | 透明度を下げる時も予定の影を描く | `ReliefEventsOnItemsTests`（`testReduceTransparencyDrawsNoShadow`） |
| RF-81 | 線の後の点を `.quiet` にしない（`fingerLineQuiet` を 0 に） | `ReliefGestureTests`・`ReliefTapTests`・`PencilRecencyTests`・`AllDayInkCanvasTests` |
| RF-82 | 描く字の濃さを望みの数のままにする（`wordStrength` が望みをそのまま返す） | `ReliefPaletteTests`・`ReliefDrawnTests` |
| RF-83 | カードの「×」を押しても閉じない | `CardChromeTests`（`testTheClosePaths`）・`FlipCardHostTests`（`input(.closeButton)` を無視する形）、UI テスト 1（ボタンの配線を外す形） |
| RF-84 | カードの後から届く点を消さない（`takeLateDot` を呼ばない・何もしない） | `ReliefWiringTests`（`testADotThatComesAfterItsCardGoes`）、UI テスト 5（日のページ。忙しい端末では週でも落ちる） |

  - **回した結果**【事実: シミュレータ、2026-12-24】: RF-79〜RF-84 は、上の表の単体テストで全部落ちた（RF-81 は Kit の `ReliefGestureTests` と `ReliefTapTests`・`PencilRecencyTests`・`AllDayInkCanvasTests`、RF-83 は `CardChromeTests`・`FlipCardHostTests`、RF-84 は `ReliefWiringTests`）。
  - **UI テストの変異**（iPhone 17、`r18-w-on17` のアプリを 1 つずつ壊して、当てたテストを 1 回）: 10 本とも、ねらった確かめの行で落ちた。

    | 壊した所 | 落ちたテスト（`ReliefCardUITests`・`BandInkUITests`） |
    | --- | --- |
    | 予定の箱を押しても何も開かない | `testPressingAnEventOpensItsCardAndCloseGivesThePaperBack` |
    | カードの「×」が何もしない | 同じ（閉じる所） |
    | カードの「›」が前の日へ行く | `testPressingADayOpensItsCardAndTheHeaderGoesToTheNextDay` |
    | どの日も中身があると数える | `testADayWithoutContentsOpensNoCardAndADateOpensTheDay` |
    | カードの「戻る」がカードを閉じる | `testTheDayCardsEventGoesBackToTheDayAndEdits` |
    | 予定のカードを開いた押しの点を消さない | `testWithTheFingerWritingAPressThatOpensACardLeavesNoDot` |
    | カードの後から届く点を消さない | 同じ（この回は週の所で落ちた。忙しい端末では週でも点が後から来る） |
    | 見出しの仕組みが、なぞっていない押しまで取る | `testADateOfTheWeeksHeaderOpensTheDay` |
    | 画面の「元に戻す」が終日の欄に届かない | `testAFingersLineOnTheWeeksAllDayRowIsTheRowsAndUndoTakesItBack` |
    | 予定の無い日の終日の欄が低い（38 pt） | `testADayWithoutEventsHasAnAllDayRowToWriteOn` |

- RF-35〜RF-52 は第 3 版で足した（L288 の直しごとに、直しを外すと落ちる単体テストを 1 つ以上。見出しのタップが呑まれない事は UI テストの §5.5 の 6 でも見る）。RF-53〜RF-58 は第 3 版の直しで足した（L289 と見直し。§16）。RF-59〜RF-61 は第 4 版で足した（役 Z の作りの見直しの直しの案。L295 の 8）。RF-62 は第 4 版で足した（L295 の 5 の縛りを変異で見る）。
- `CardInkPageTests`（RF-8）と `ReliefWiringTests`（RF-49・RF-53・RF-62）の列は、役 M/D と F がそのクラスを足すまで満たせない（第 4 版。手元の前倒しの間は、その列を除いて読む）。
- **MZ の表**（第 4 版。役 Z が D1b で R8 の行と `Ink/ReliefLift.swift` に手元で回した変異。27 本とも落ちた【事実: 役 Z の記録】。テストのクラスは、断りが無ければ `ReliefLiftTests`）:

| # | 行 | 変異 | 落ちたテスト |
| --- | --- | --- | --- |
| MZ-01 | R8-1 | `reliefLiftMode` の既定を `.on` に | `testTheDeclarationsDefaultToTheCanvasOf17` |
| MZ-02 | R8-2 | `update` で `paperView.relief` を入れない | `testThePaperTakesTheRelief`、`ReliefDefaultPixelsDeskTests` の `testWithTheReliefTheDeskDarkensOnlyInDarkMode` |
| MZ-03 | R8-4 | delegate を付けない | `testTheDeclarationsDefaultToTheCanvasOf17` |
| MZ-04 | R8-4 | 板を倍率で割らない点（生の点）で聞く | 4 本（`testATouchComingDownOnASlab` ほか） |
| MZ-05 | R8-5 | 消しゴムの間もオン | `testTheCanvasTurnsItOnAndOff` |
| MZ-06 | R8-5 | 予定を選んでいる間もオン | `testTheCanvasTurnsItOnAndOff` |
| MZ-07 | R8-5 | 取り消しの訳 `.tool`・`.sheet` を入れ替える | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-08 | R8-5 | オフにする前に取り消さない | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-09 | R8-6 | canvas の pan・pinch・`drawingGestureRecognizer` とも同時に | `testTheDelegatePairsHoldThenUp`（最初の MZ-09（pan だけを明示の見張りから外す）は答えが同じ変異だったので替えた） |
| MZ-10 | R8-6 | タップ・ダブルタップを同時の組から外す | `testTheDelegatePairsHoldThenUp` |
| MZ-11 | R8-7 | すぐ始める（`mayBegin` を見ない） | `testWhatTheFingerDidReachesTheScreen` |
| MZ-12 | R8-8 | Pencil を見ない | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-13 | R8-8 | 2 本目の指を 3 本目で取り消す | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-14 | R8-9 | 同じ turn で送る | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-15 | R8-9 | 何も送らない | `testTheEndsTheCanvasStartsReachTheScreen` |
| MZ-16 | R8-10 | nil の時も暗くする | `ReliefDefaultPixelsDeskTests` の 2 本 |
| MZ-17 | R8-10 | 暗い時の机を明るい色に | `testTheDeskColoursAreThePalettes`・`testWithTheReliefTheDeskDarkensOnlyInDarkMode` |
| MZ-18 | 認識器 | pan だけでなく全部の認識器を待たせる | `testFingersOnlyAndOnlyThePaperWaits` |
| MZ-19 | 認識器 | `cancelsTouchesInView` を真に | `testFingersOnlyAndOnlyThePaperWaits` |
| MZ-20 | 認識器 | Pencil も通す | `testFingersOnlyAndOnlyThePaperWaits` |
| MZ-21 | 認識器 | 手のひらも取る | `testATouchComingDownOnASlab` |
| MZ-22 | 認識器 | Pencil を離してからの時間を渡さない | `testATouchComingDownOnASlab` |
| MZ-23 | 認識器 | 動きのたびに `.armed` を送る | 11 本 |
| MZ-24 | 認識器 | 掴んだ後の失敗で何も送らない | 6 本（`testEveryArmHasExactlyOneEnd` を含む） |
| MZ-25 | 認識器 | 離した時の速さを捨てる | `testReleasedFarOrFastFlips` |
| MZ-26 | 認識器 | 始まりの保留を断りと取る | `testItBeginsOnlyAloneAndFingerSized` |
| MZ-27 | 認識器 | 取り消しで指を残す | `testTheEndsTheCanvasStartsReachTheScreen` |

  - 役 Z は RF-49 も手元で回した: 画面の呼び出しに `paperRelief: nil` を足すと、凍結の `ZoomFitWiringTests` が落ちた【事実: 役 Z の記録】。
  - MZ を D1c の `m1-expected.tsv` に入れるかは決めていない（§12.1 の 28）。

- 落ちたテストが表と**ちょうど同じ**なら ○。多くても少なくても、止めて読む（リードが決める）。

---

## 6. CI

### 6.1 配線（D0。形は C161 §6.1 と同じ）

**枝の表**（D0 で C が build.yml・duo.yml の `if:` を枝の名前ごとに全部評価し、`docs/R1_8.md` に書く）:

| 枝 | build.yml | 備考 |
| --- | --- | --- |
| `r18` | 全部のジョブ（通しの run） | D0・D1・V |
| `r18-quick`・`r18-q-<名>`・`r18-w-<名>` | Build and test だけ（速い道） | 作り・D0 の試し `r18-w-d0` |
| `r18-q-m1` | Build and test（単体の全部のクラス）＋ compat | 変異（D1c） |
| `r18-q-m1-<組の字>` | Build and test だけ（速い道） | 変異の表を決める前の回し |
| `r18-alt-<名>` | 全部のジョブ（**通しの run と数える**） | 既定で使わない |
| `r18-duo<n>` | 起きない（`branches-ignore`）。duo.yml だけ | Duo は dispatch を使う（§6.4） |
| `r17`・`r17-*`・`r161`・`r16` | `r18-` の項に当たらない（`'r18-…'` は `'r17-…'`・`'r1-…'` に当たらない。`github.ref_name == 'r18'` もちょうどの名前）【推定。D0 で評価する】 | — |

**配線**（行番号は 1.7 の V の木で S0 に読み直す。字で探せる）:

| 場所 | 足す・替える字 |
| --- | --- |
| 頭の注（`build.yml:3-4`） | 枝の名前の行を 1.8 の物に |
| `branches-ignore` | `# N…` と `- 'r18-duo*'` |
| QUICK | `\|\| github.ref_name == 'r18-quick' \|\| startsWith(github.ref_name, 'r18-q-') \|\| startsWith(github.ref_name, 'r18-w-')` |
| MUTATIONS | `\|\| github.ref_name == 'r18-q-m1'` |
| 変異の節の echo | `, docs/R1_8_CONTRACT.md §5.7` |
| 速い道の組（`CLASSES=`） | §5.4 のアプリの新しいクラス |
| UI と写真のジョブの `if:`（ui-tests・l10n-shots・blank-paper・span-shots-app・span-shots-my・fixed-rows-shots） | QUICK と同じ 3 つの項を `!( … )` の中に |
| compat の `if:` | `\|\| github.ref_name == 'r18-quick' \|\| (startsWith(github.ref_name, 'r18-q-') && github.ref_name != 'r18-q-m1') \|\| startsWith(github.ref_name, 'r18-w-')` |
| 言葉の写真の段の名前と `if` | `\|\| github.ref_name == 'r18'`、名前の並びに `r18` |
| 1.6 の繰り返しの写真・1.6.1 の日付の写真・1.7 の写真の段の `if` | `\|\| github.ref_name == 'r18'`（足さないと、宣言の物が撮られず比べられない） |
| fixed-rows-shots の「Date rows UI on an iPad (1.6.1)」と「Items UI on an iPad (1.7)」、それぞれの log の upload（第 6 版。D0 に入れた） | `\|\| github.ref_name == 'r18'`（§5.6 が数えるため） |
| 「Run KitChecks (macOS)」と「Test TegakiKit (macOS)」の `continue-on-error`（N250。第 6 版。D0 に入れた） | `\|\| startsWith(github.ref_name, 'r18-q-m1')` |
| 段「Zip the simulator app (1.7)」「Upload simulator app (1.7)」 | `if` を `r18` に、段・zip・成果物の名前を 1.8 に（`tegaki-sim-app-1.8`） |
| 凍結の段（1.7 の凍結の段の後） | 「1.7 tests frozen (1.8)」（`shasum -a 256 -c tools/span/TESTS_1_7.sha256`） |
| 「Data code frozen …」（§5.1 の手順 6） | 段の名前に 1.8 |
| `duo.yml` の `branches-ignore` | 1.8 の注と `- 'r18-duo*'` |
| `ja-baseline.yml` の `FILE=` の行 | `tools/l10n/ja-baseline-ref-1.8.txt`（中身は 1.7 の確かめた commit の全 sha） |
| `project.yml:23` | `MARKETING_VERSION: "1.8"`（`CURRENT_PROJECT_VERSION` は替えない） |
| `project.yml` の `info.properties`（第 3 版。0r-61） | `CADisableMinimumFrameDurationOnPhone: true`（ほかのキーの字は替えない。例外: `NSCalendarsFullAccessUsageDescription` の終わりの文だけを替えた（10 の言葉。L313 の 6・§7.5。本人の承認待ち）。凍結の `LocalizationBundleTests` が `project.yml` から読む日本語の値と、build-and-test が `project.yml` に無いと見るコンパイルの条件 `DUO_HINGE` に触れない） |

**D1 で足す段**:
- 「Relief shots (1.8)」と「Upload the relief shots (1.8)」（l10n-shots のジョブ、1.7 の写真の段の後、`if: … github.ref_name == 'r18'`、段の上限 60 分）。中身は `tools/ci/relief-shots.sh`（手書きの見本の確かめ `ink_retake.sh`、`sim-quiet.sh`、時刻 9:41、ライトと §6.5 のダーク 3 枚）。端末の守りは 1 台 1,500 秒、固まった時のやり直し 1 回 900 秒（段の上限 60 分に収まる）。
- 「Relief UI on an iPad (1.8)」（fixed-rows-shots のジョブ。§5.5。段の上限 **40 分**。第 6 版で 30 分から）。中身は `tools/ci/relief-ui-ipad.sh`。端末の守りは 900 秒、固まった時のやり直し 1 回 **840 秒**（540 秒では、新しく起こした iPad で 5 本が終わらない見込み。1.6.1 の CI の数からの計算）。
- ジョブの上限は替えない見込み。D1 の通しの run で測り、ジョブの時間と上限の差が 60 分を切った時だけ上限を上げる（注を N に書く）。足す段は、写真 29 枚で 25〜35 分、iPad の UI 5 本で 6〜10 分【見込み】。
- 凍結の段「1.8 fixtures frozen (1.8)」（`shasum -a 256 -c tools/span/FIXTURES_1_8.sha256`。凍結の段の並びの最後）、段「The compat-relief fixtures the Kit writes (after a failed KitChecks)」、compat-v1-0 の `compat-relief` の読み（4 つの版の Probe、2 つの台帳の変数 `TEST_RUNNER_TEGAKI_COMPAT_RELIEF_FIXTURES`、compat11 への写しと本物の 1.0）。中身は `tools/ci/compat-18.sh`（§5.4 の互換。C17 の `compat-17.sh` と同じ形。第 3 版の直し）。
- 注は `docs/ci/BUILD_YML_NOTES.md` の 1.7 の最後の番号の次から（1.7 の最後は N261。1.8 は D0 が N262〜N275、D1 が N276〜N285【事実: `r18-w-ci`】。1.7 が足したら S0 で番号を付け直す: 道具が木の次の番号から付ける）。
- **commit の順（`r18`）**: S0 の契約の版（S0 の版。`[skip ci]`）→ 配線・凍結の表と段・版の番号と `ja-baseline-ref-1.8.txt` を 1 つの commit にして `r18-w-d0` の速い道で見た後、`r18` へ一度に push（＝ D0 の通しの run）。

### 6.2 順番の決まり（そのまま守る）

- **通しの run を 2 つ同時に走らせない**。`rerun --failed` の間も通しの run と数え、その間に変異・Duo・ほかの通しの run・`r18-alt-*` を起こさない。1.7 の審査が戻されて `r17` の run が要る時は 1.7 の run が先。main への 1.7 のまとめの run（1.7 の D5）が走っている間も、`r18` の通しの run・変異・Duo を起こさない。
- **macOS のジョブは同時に 5 まで**。速い道（1 ジョブ）は、走っている macOS のジョブ ＋ 1 が 5 以下の時だけ。
- **push・dispatch の前に毎回** `gh run list` で in_progress・queued・waiting を見る。
- build.yml は `concurrency` が ref ごとで `cancel-in-progress: true`: 通しの run の途中に `r18` へ push しない。記録の commit も通しの run の間は push しない。
- **大きさ**: build.yml は **345,000 B 以下**（契約の数。この契約を書いた時 326,428 B【事実: `wc -c`、0405944】。1.7 の分は S0 で読む）。新しい段の中身は `tools/ci/*.sh` に置き、段は短く。push の前に `wc -c` で測る。GitHub は 500 KB を超えるワークフローを走らせない（段「Workflow file sizes」は 470,000 B で警告、490,000 B で error）。
- **skip の印**: CI を走らせるつもりの push の頭の commit の説明のどこにも `[skip ci]` などの印を書かない（引用でも run が起きない）。docs だけの commit にだけ使う（件名の頭に `[skip ci] docs:`）。
- **配線より前の push**: 配線が入る前に `r18*` の名前で push すると、どれも QUICK に当たらず通しの run が起きる。だから配線より前に `r18*` で push する物は、頭の commit の説明に `[skip ci]` を付ける。`r18` を初めて作る push は、契約の S0 の版の commit（`[skip ci]`）を頭にする（第 4 版は `r18-plan` の手元の版で、`r18` へは S0 の版と一緒に入る）。
- 新しい枝の名前（`r18` など）の push が自動の判定で止まった時は、本人に枝の名前を挙げた言葉をお願いする（前例どおり）。

### 6.3 J-4（今の画面の写真）

- 77 枚（1.7 の V の数。S0 で読む）。**基準は 1.7 の V の run の J-4 の写し**（S0' で控えた物）。比べ方は今の決まり（`shift_pair --max-strong 0`、iPad は y 20–47 を除く）。V の run の `env.txt` が 1.7 の V と違う時は、V の run と同じ UTC の日に `ja-baseline.yml` を `r18` で dispatch して 1.7 の確かめた commit の写真を撮り直し、それと比べる（C16 §6.3 と同じ）。
- J-4 は `--screenshot-relief` を付けない（＝ 1.7 の絵。§3.14）。
- **宣言の所**: 情報の画面の版の字（「1.7 (1)」→「1.8 (1)」）。設定の画面が写る物は、表示の節の上の端から下（「立体のマス」の行が入る。写真の手順では、その行のスイッチは引数の値（引数が無い時はオフ）を出す。利用者の既定のオンを写さない）。
- **立体オンの J-4 の 1 枚**: J-4 と同じ見本・同じ画面（ja・iPad 13・月）を `--screenshot-relief on` でも撮り、新しい写真（§6.5）に入れる（立体オンの今の画面の基準。次の版の J-4 の元）。y の値は D1 の通しの run の J-4 で測り、V の宣言に数で書く。
- ほかは 1 px も替わらない見込み（紙・帯・見出しは 1.7 の絵）。
- XCUI の添付は比べる物でない。凍結の UI テストの添付のうち、予定の箱を押した後の物（無い見込み【推定】）は D1 で読む。

### 6.4 Duo

- D1c と V で、`r18` の commit に duo.yml を `workflow_dispatch`（job=shots）。DuoLayoutUITests 5（4 ＋ 飛ばし 1）、写真 16。1.7 の Duo と強い差 0（設定の写真の宣言の所と、決め 8 のガラスの縁を除く）。
- **V ○ はこの Duo を含む**（C16 §6.4 と同じ）。

### 6.5 写真（新しい物・宣言の所の物）

- **新しい写真 29 枚**（0r-40。第 6 版で 28 から。`--screenshot-relief on`）:
  - ja × iPad 13・iPhone × 年・月・週・日 ＝ 8 枚（板・色合い・見出しの板・帯の薄い板）。
  - ja × 2 台 × カード 3 つ（月から開いた日のカード、週の予定のカード（長いメモ・見本の地図）、年から開いた日のカード（ほかのページの手書きを集めた形））＝ 6 枚。
  - ja × 2 台 × 終日の欄 2 つ（週の欄に見本の手書き、日の予定 0 件の欄）＝ 4 枚。
  - ja × iPad 13 × ダーク × 月・週・日のカード ＝ 3 枚（紙は明るいまま、机と幕は暗い。週は、見出しと終日の欄の地が紙の端で終わる所（下の表の 7）を写す。第 6 版。どの版の契約もライトだけで撮ってきたが、1.8 は暗い時の見え方が設計の点なので 3 枚だけ撮る）。
  - en × 2 台 × 月・予定のカード ＝ 4 枚。
  - pseudo（`-NSDoubleLocalizedStrings YES`）× 2 台 × 予定のカード ＝ 2 枚（長い字でボタンと札が切れない）。
  - ja × iPhone × 字の大きさ AX5 × 日のカード ＝ 1 枚。
  - ja × iPad 13 × 月 × J-4 と同じ見本（立体オン）＝ 1 枚（§6.3）。
  - 名前 `<lang>/<台>-<向き>-relief-<所>.png`。撮るのは l10n-shots のジョブの「Relief shots (1.8)」。D1 で初めの基準を作り、リードが 1 回目で全部を下の**見る所の表**で読み、1 枚ごとに ○・× を記録に書く。
  - **カードの写真の決め**（第 6 版）: 月からの日のカードは 2026-10-07、予定のカードは demo-24、年からのカードは 2026-10-02 を終わりまで送った形（ほかのページの手書きと余白が写る）、暗い日のカードは 2026-10-07 を終わりまで送った形（写真・PDF・札・余白）。年の写真は、月のページの見本の写真・PDF・札も置いて撮る（`--screenshot-items month`。それだけの日 10 月 17 日が、年でも板になる所を写す）。
  - pseudo は字の長さを 2 倍にした試しの言葉で、カードの上の数（「2 / 6」）の切れは見ない（本当の 10 の言葉は単体テストで測る。§3.5）。
- **見る所の表**（写真 1 枚ごと。× が 1 つでもあれば直す）:
  1. 板の縁と影がマス・箱の外へ出ない（隣のマス・下の予定に重ならない）。
  2. 手書きと板の面がずれない（見本の手書きがマスの同じ所にある）。
  3. 予定の字と面のコントラスト（4.5:1。ぱっと見て読める）、過ぎた予定が沈んで見える。
  4. 今の線が予定の板の上に見える（週・日）。
  5. 日曜・祝日・土曜の色、光が上から 1 つ。
  6. カードが切れない（見出し・ボタン・札の列・余白の罫）、字が切れない・重ならない（en・pseudo・AX5）。
  7. 暗い時: 紙とカードは明るく、机と幕と月の曜日の行だけ暗い。見出しと終日の欄の地は紙の端で終わり、その外は机の色。
  8. どのページにも中身の無い日が平ら（ほかのページに手書きがある日は、見えなくても板になる。見本では 11/3 と 11/5。§3.12）、中身の量で厚みが違って見える（見本の 3 段）。
  9. 写真・PDF・札（1.7 の物）が板の上で 1.7 と同じ見た目。
  10. 宣言の所の外で、1.7 の写真と 1 px も替わらない（`--screenshot-relief` の無い写真）。
- 1.6 の繰り返しの写真 12 枚・1.6.1 の日付の写真 28 枚・1.7 の写真は、`--screenshot-relief` を付けないので宣言の所なし（編集の画面・1.7 の物は 1.7 の絵）。
- **店の写真**: 立体で撮り直す（`store-shots.yml` に `--screenshot-relief on`。枚数・言葉・端末は今の店の組のまま。1.4.1 の撮り直しと同じ形）。D3 でリードが全部読み、確認ページに並べる（0r-40）。store-duo の手書きの 60 行（`tools/shots/ink_ref.tsv`）は平らな紙の物なので外し、1.8 の 1 回目の写真を読んでから足し直す（それまで 1 回目の run は、写真が全部あっても赤で終わる事がある）。

### 6.6 確認ページの材料と承認の commit の守り

- TestFlight 1.8: タグ `r18-v-<確かめた commit>` から testflight.yml を dispatch。**ビルドの番号は 1.7 のビルドより大きい**（1.6 は 38、1.6.1 は 39 以上。1.8 の下限は S0 で 1.7 の番号から決める。0r-42）。**V の後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を 1 字でも替えたら V をやり直し（宣言から）、新しいタグと新しいビルド**。
- 確認ページ（Artifact、公開しない）: `confirm18/build_page18.py`（`BUILD_MIN`、`ROWS = 22`）。中身: §0 の要約、§9 の準備・表・終わったら、新機能の文（16 か国）、SUPPORT とプライバシーポリシーの差、審査メモ、新しい写真 29 枚、1.7 と 1.8 の月・週の並べ、店の写真、RP-1 の 0.18・0.25・0.30 秒の動画の静止画（数の説明。秒は名目で、実際は約 +17 ms。L289）。お尋ね 2・3 は 12/22 10:13 に「お勧めで」とお答え済み（§0.3）なので、確認ページでは伺わない（本人が替えたいと言われた時だけ、ここで改めて伺う）。
- **承認の commit の守り**（C16 §6.5 と同じ 3 つ）:
  1. タグ `r18-v-<確かめた commit>` の子孫。
  2. その木の契約が §9 の表（見出しは 1.6 と同じ 5 列 `TABLE_HEAD`、行 1〜22。道具の `TABLE_ROWS = 22`）と契約の版（頭の版の行と §13 の最後の行が同じ）を持ち、V の木の契約より版が古くなく、版が同じなら §9 が V の木と 1 字も違わず、版の日が今日より後でない（道具の `contract_vs_v_problems`）。
  3. 確かめた commit との差が docs だけ（`git diff r18-v-<commit> <承認の commit> -- Sources TegakiKit Tests tools .github project.yml` が空）。
- 1.7 の承認の commit と、V より前の commit は拒む。

### 6.7 控え（S0'）

- 1.7 の V の run と Duo の成果物は保ち 7 日。消える前に、J-4・1.7 の写真・XCUI・Duo の zip を手元の控えの場所の日付のフォルダへ取る（1.7 の V の読みで取った控えがあれば、無い物だけ）。全部の zip で `unzip -t` と `shasum -a 256 -c` が OK。

---

## 7. 文字・訳・App Store

### 7.1 アプリの文（新しいキー。0r-43）

- 新しいキーは **約 60**【見込み: 50〜75】。`relief.*`（設定の行と説明、教え 2 つ）、`card.*`（閉じる・編集・複製（今のキーを使う）・この日のページへ・開く ›・マップで開く・約 n 分で読めます・メモ n 字・ほかのページに書いたこと・そばに書いたこと・結び先の無い手書き・余白・元のページで見る・紙の上で見る・出どころの札 5 つ・n / m・いまここ・目次・文をコピー）、`band.*`（書ける欄の読み上げ、昔の手書きを戻すの行・確かめ・済みのお知らせ）、`day.spoken.*`（日の要素の名前の形と操作）、`allday.bar.action.content`（「この予定の中身」）。今あるキー（`event.*`・1.7 の `item.*` など）は使い回す。
- **第 4 版の直しの時点**（まとめ `r18-w-int2`）: 新しいキーは 51。`card.*` 47（D。`tools/l10n/source/app-D.json`）、`allday.bar.action.content`（P。`app-P.json`）、`card.previous.event`・`card.next.event`・`item.menu.dayContents`（F。`app-F.json`。3 つ目は直し 2 で足した「この日の中身」）。どれも ja と en の元の行だけ（`translations/en.json`）。ほかの 8 つの言葉の訳は D2 の X で済み（`r18-w-xt` 3092411）。`pageLabel` の 4 キー（`kit.budget.page.weekBand`・`dayBand`・`dayCard`・`eventCard`）も足した。
- **直し 3 の時点**（まとめ `r18-w-int3`。役 S・X と教えの 2 つまで）: 新しいキーは **64**（アプリ 60・Kit 4）、lint の L-2 は 707 キー、9 つの言葉の訳は全部ある。L-1〜L-14 と `LocalizationBundleTests` は緑。教えの 2 つは `relief.tip.press`・`relief.tip.pull`。役 B と Y が足すキー（`band.*`・`day.spoken.*`）の 8 つの言葉は、まとめの後の足しで入れる（part B で済み）。
- **part B の時点**（第 5 版。まとめ `r18-w-int3`）: 新しいキーは **77**（アプリ 73・Kit 4）、lint の L-2 は 720 キー。`band.restore.*` 9 と `day.spoken.*` 4 の 8 言語の訳も入り、L-1〜L-14 と `LocalizationBundleTests` は緑。1.7 からある 2 つのキー（`NSCalendarsFullAccessUsageDescription`・`onboarding.access.text`）は、終わりの文を替えた。元を見ない逆翻訳（別の人の役）で、意味が替わっていた・硬かった訳 20 個を直した（en 13・fr 2・it 2・de・es・pt-BR 1 ずつ。`docs/i18n/REVIEW.md` §31.16・§31.17）。1.7 と同じ文の 2 つ（it・pt-BR の `relief.footer` の終わり）は、1.7 の字と一緒にしか直せないので残した。
- `L.text(...)` を呼ぶ所は新しいファイルに置く（凍結のファイルの中だけで使うキーを作らない、lint L-8 から見えないため）。
- lint: L-1（日本語の字をコードに書かない）、L-3、L-8（全部のキーが使われる）、L-4（複数形の組。§5.6）、L-13・L-14。アプリの 9 つの言葉の訳（X）と逆翻訳を `docs/i18n/REVIEW.md` の §31 に（29 は 1.6.1、30 は 1.7）。X が書いた逆翻訳は元を知った人の物なので、元を見ない逆翻訳は R が別に行う。語は `docs/i18n/GLOSSARY.md` の §14。
- 語の決め: 終日の欄の en はどこでも all-day **area**（row・band と書かない。L306 の 4）。D2 で足す `band.*`・`relief.*`・`day.spoken.*` の字も GLOSSARY §14 の語を使う。
- 設定の「以前の終日欄の手書きを戻す」の説明（`relief.bandRestore.text`）の終わりは「1.7 までの端末では、手書きは元の場所に出なくなり、終日の欄にも出ません（消えてはいません）。」（どの言葉にも「消えてはいません」に当たる字を入れる。直し 3）。フランス語の「戻す」は "Remettre" のまま（リードの決め 2026-12-24）。

### 7.2 新機能の文（要本人承認。16 ロケール）

- `docs/store/<ロケール>/whatsnew.txt` の 16。ja が元（A）、訳（X）、元を見ない逆翻訳と判定（R）。点は 4〜5 つ【見込み】: (1) 予定や中身のある日が浮いた板になり、押すとくるりと裏返って、その日・その予定の全部（メモ・地図・手書き・写真）が一覧できる、(2) 落ち着いた新しい色合い（設定でオフにできる）、(3) 週・日の終日の欄に書ける、(4) カードの余白に書ける、(5) K-8 の句「1.7 までの端末では、終日の欄とカードの手書きは見えません（消えません）。両方の端末を 1.8 にしてください」。
- Emoji=Yes の字 0（Connect が拒む。☁ ⚙ などは言葉で）。Apple の名前は書かない（「Apple のマップ」は新機能の文に入れない。地図のことは「小さな地図」と書く）。

### 7.3 審査メモ（要本人承認。`docs/store/review-note.txt`）

- 英語が主で日本語の要約、**4,000 B 以下**。「What is new in 1.8」: 板・くるり・カード（押すと開く。止めてから上へ擦る操作は「指でも書く」がオフの時だけ）、終日の欄・カードの余白に書ける、地図は `MKMapSnapshotter` の静止画で開いた時だけ・場所の字か座標が Apple のマップへ送られる・開発者は受け取らない、データの収集は無いまま、新しい権限は無い（位置情報の権限は求めない）。1.7 の写真・PDF・札の説明は短くして残す。

### 7.4 SUPPORT（`docs/SUPPORT.md`・`docs/SUPPORT.en.md`）

- 新しい `###` の節を 3 つ（日英の対）: 「立体のマスとカード」（押す・止めて上へ・払う・閉じる・設定のオフ・動きを減らす）、「終日の欄とカードに書くには？」（週と日の欄は別々・予定 0 件の日も・1.7 までの端末では見えない）、「VoiceOver で日のカードを開くには？」。昔の帯の手書きを戻す行は、App Store で公開した版の人には出ないので書かない（L313 の 2）。
- SUPPORT（日英）の終日の欄の 4 か所を、手書きがバーの上に出る形に直した（書いた字は予定の上に重なる・Apple Pencil はバーの上でも書く・メニューの Pencil の長押しは 1.7 まで。`r18-w-text` 16d143e9）。日のカードの予定は 2 回叩くと予定のカードが開く（VoiceOver）字に直した（同 5da1bbb7）。
- 「最終更新」は公開の日に（D5）。Web へは公開の日に（`release18 web`）。

### 7.5 規約・プライバシーポリシー（要本人承認）

- プライバシーポリシー（`docs/PRIVACY.md`・`docs/PRIVACY.en.md`）に足す（日英）: 「カードの地図について（1.8 から）：日のカードや予定のカードに地図を出すとき、場所を探して地図の絵を作るために、予定の「場所」に書いてある文字や、その位置（座標）が、Apple のマップのサービスへ送られます。アプリがこのサービスに渡すのは、カードを開いたときの、そのカードの予定の場所だけです。開発者には送られません。このサービスでの情報の扱いについては、Apple のプライバシーポリシー（<https://www.apple.com/jp/legal/privacy/>）をご覧ください。」（「適用されます」と言い切る字は、Apple の公開のページで確かめられなかったので外す。第 5 版）。集める物は替わらない（収集なし）ので、対象を足す小さな直しと読む（D78 の R10。法律の判断はしていない）。最終更新の日を直す。
- 同じ文書の中で食い違う 3 つの文（要約・§1・§3 の「何をしないか」）と付録 B にも、地図の時の例外を足す（SMALL_FIX_1_8 の Q3〜Q5・Q7。日英とも）。§6・§13・§3 の地図の点にも 1 文ずつ足す（同じ Q9〜Q11、日英。`r18-w-text` 8d288b49。本人の承認待ち）。カレンダーの許可の文と初回の案内の終わりの文も 10 言語で替える（要本人承認。SMALL_FIX_1_8 §7）。
- 規約は替えない見込み（機能の説明の条があれば D2 で読む）。
- Web の規約類のページは公開の日に `release18 web` で（`LEGAL_PAGE_SHA256` の値が替わる。§8.4）。

### 7.6 App Store の写真・説明

- 写真は立体で撮り直す（§6.5）。説明・キーワード・名前・サブタイトルは替えない。宣伝の文（プロモーションテキスト）は D2 で案を作り、本人の承認があれば替える（既定は替えない）。
- App Privacy の回答は替えない（「データの収集なし」。開発者は何も受け取らない【推定】。S0 で Apple の定義を読む。§12.1 の 5）。

---

## 8. 段取り・出し方

### 8.1 段

| 段 | 中身 | 関門 |
| --- | --- | --- |
| S0 | この契約の S0 の版（第 4 版の次。§1.1 の読み直しの決まり。第 3 版で (b)・(e)・(f)・(h) を済ませ、S0 で (a)・(c)・(d)・(g) をし、(b)・(e)・(h) を 1.7 の V の木でもう一度）・`docs/R1_8.md`・`docs/M7_PLAN.md` の版（`[skip ci]` の docs の commit。この commit で `r18` を初めて push する。§6.2） | **(a)〜(h) が全部済み、記録にある**（第 4 版で「(a)〜(f)」から直した。C9・L293 の 2） |
| S0' | 1.7 の V と Duo の成果物の控え（§6.7） | `unzip -t`・`shasum -c` が全部 OK。保ちの切れる日の前 |
| RP | 手元の試し RP-1〜RP-11（§3.17。1.7 の作りと並べて前倒しで、**2026-12-22 に済み**） | 11 とも合格か、落ちた物の手当てを契約に入れた（版を上げる）→ **済み**: ○ は RP-1・2・6・7・9・11（RP-2・6 は形を決めて）、× を直した形で ○ は RP-5・10、× で形を替えたのは RP-3・8、RP-4 は —（鍵を足す）。手当ては第 3 版（L288、§15）。第 3 版の直しで L289 の読み直しを入れた（RP-10 は start4、RP-7・RP-9 はシミュレータの数、RP-11 の「2 回届かない」は【推定】。§15.1） |
| D0 | 配線（§6.1）。`r18-w-d0`（速い道）→ `r18` の push ＝ **D0 の通しの run** | 下の D0 の関門 1〜16 |
| D1a | G: `SpanGuard` の付け替え（G8）・`SpanName`・KitChecks・互換の fixture。Kit の純粋な部分（K） | §5.1 の手順 1〜5（G8）。Kit のテストと KitChecks が緑。**手元で済み**（G8 9a22078・K 4070c59。L295 の 1。CI の D1 の通しの run は S0・D0 の後） |
| D1b | Z: キャンバスの付け替え（R8）と `ReliefLift` | §5.1 の手順 1〜5（R8）。ピン留めのテストが緑。**手元で済み**（R8 23bd0d8。L295 の 1。同じ） |
| D1 | 作り。役の枝 → `r18-w-all`（`--no-ff`）→ 速い道が全部緑 → `r18` へ 1 回だけ push ＝ D1 の通しの run。写真の段と iPad の UI の段もここで足す | 通しの run が緑（揺れの決まりで）。凍結の数、新しいテストが §5.4・§5.5 のとおり。J-4 の宣言の所の y を測った。新しい写真 29 をリードが §6.5 の見る所の表で読んだ（1 枚ごとの ○・× が記録にある）。足した段のジョブの時間が上限との差 60 分以上。run の後すぐ `tegaki-sim-app-1.8` を手元に控えた |
| D1c | 変異（§5.7）と Duo（dispatch）。同じ時に、リードが **D1 の後の手元の通し**（下） | 落ちた単体テストが `m1-expected.tsv` とちょうど同じ。Duo の強い差 0（宣言の所を除く）。手元の通しが全部 ○ |
| D2 | 文（§7）。訳・逆翻訳・SUPPORT・プライバシーポリシー・審査メモ・新機能の文 | 審査メモ ≤ 4,000 B、店の文に Emoji=Yes の字 0、16 か国、REVIEW の × 0 |
| V | **宣言（§5.6 の数と §6.3〜§6.5 の宣言の所、§5.2 の 10 の遅れたタップの読み方）を run の前に `docs/R1_8.md` へ commit** → 通しの run → 緑の後に同じ commit で Duo（dispatch）→ タグ `r18-v-<commit>` | 宣言どおり。Duo も強い差 0。run の後すぐ zip を控えた |
| T0a・T0' | 道具の写しと、もう分かる値の当てはめ（§8.4）。**D3 の前**（1.7 の公開を待たない） | `test/run_all18.sh` が緑。偽の Connect の試験で 1.7 の版・appInfo・提出と、1.7 以下のビルドに書き込まない |
| D3 | TestFlight、店の写真の撮り直し（§6.5）、EU の記録、§9 の字の通し（控えた V の zip を手元のシミュレータで）、確認ページ、承認の commit、本人の確かめ表（§9） | 表が全部 ○ |
| T0b | 1.7 の D5 の後に決まる値の当てはめ（§8.4）。**1.7 の D5 の後で D4 の前** | 当てはめた値を記録に書いた。試験がもう一度緑 |
| D4 | 1.7 が READY_FOR_SALE・main にまとまった後、main を `r18` へ merge → 審査へ提出（§8.4 の 4a〜4e） | D4 の関門 1〜10 |
| D5 | 公開と後片付け（§8.4 の 5） | 日本の店で配信中・公開日の記録・Web の文（SUPPORT・プライバシーポリシー）・repo の SUPPORT の「最終更新」 |

**D0 の関門**（全部そろって D1 へ。C161 の D0 の関門を 1.8 に合わせた）:

1. `project.yml:23` が `"1.8"`（`CURRENT_PROJECT_VERSION` は替えない）。
2. `r18-w-d0` の速い道が緑で、数は 1.7 の V の速い道と同じ（正規表現に足した名前は D0 ではまだ無い）。
3. D0 の通しの run の全部のジョブが緑（揺れの決まりの範囲で）。
4. 段の一覧が 1.7 の V と、足した凍結の段 1 つ（「1.7 tests frozen (1.8)」）と、名前を 1.8 にした zip の 2 段のほか同じ。zip の 2 段は outcome が success で、sha256 の `::notice::` の行があり、`tegaki-sim-app-1.8` が成果物の一覧にある。1.6・1.6.1・1.7 の写真の段が `r18` で動き、同じ数が撮れた。
5. 凍結の全部の段が OK・FAILED 0（`TESTS_1_7` は 1.7 の確かめた commit のファイルの sha256）。
6. 数が 1.7 の V と同じ（§5.6 の 1.7 の列。版の字のほか替わらない）。
7. J-4: 強い差は情報の画面の版の字だけ。
8. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が 1.7 の確かめた commit と同じ。
9. `env.txt` の Xcode・XcodeGen・ランタイムが 1.7 の V と同じ。替わっていたら記録し、写真の合否は同じ UTC の日・同じ版の組でだけ決める。
10. 段「Workflow file sizes」の警告 0・error 0、build.yml ≤ 345,000 B。
11. `r18` の配線（§6.1 の全部の所）。`r17` の配線は残す。`if:` を枝の名前（`r18`・`r18-quick`・`r18-q-x`・`r18-q-m1`・`r18-q-m1-a`・`r18-w-x`・`r18-alt-x`・`r18-duo1`・`r17`・`r17-q-x`・`r17-duo1`・`r161`）ごとに評価した表が `docs/R1_8.md` にあり、§6.1 の枝の表と同じ。
12. `ja-baseline.yml` の `FILE=` の行が `tools/l10n/ja-baseline-ref-1.8.txt` で、中身が 1.7 の確かめた commit の全 sha（1 行）。
13. 速い道の正規表現を Python で読み、§5.4 のアプリの新しいクラスの名前に当たり、1.7 のクラスの名前にも今どおり当たる。
14. D0 の push の頭の commit の説明に skip の印が無い。それより前の `r18*` の push は全部 `[skip ci]` の頭だった。
15. RP-1〜RP-11 の結果と L289 の読み直しが記録にある（落ちた物は手当てを契約に入れて版を上げた）。
16. 読み物（grep）: §2 で `CalendarRootScreen.swift`・`SettingsScreen.swift`・`AllDayBandView.swift`・`StickyHeaderView.swift` の替える予定の行を読むテストが無い（§5.2 の 12）。1.5〜1.7 の通しの run の記録から、`EventDragUITests` の「came as a tap」「late」の行の数を数え、1.8 の見込み（§5.2 の 10・R17）を記録に書いた。旧帯の高さ（§3.11 の P-7）を M3a・M4 の契約と記録から読んで書いた。凍結の一覧に `"wa-`・`"da-`・`"dc-`・`"ec-` の字が 0 件（S0 の (h) をこの木でもう一度）。`AllDayBand.heightCap` の値と式を留めるテストの一覧（§12.1 の 20）。`tapLeavesPage:` の閉包の字を読む 1.7 のテストの読み方（§12.1 の 19）。

**揺れの読み方**（C16 §8.1 と同じ）: 落ちた段は attempt の終わりに `gh run rerun --failed`。実行機が付かない取り消し（(J)）は数えずに回し直して記録。数える回し直しは 2 回まで、attempt は 5 まで。同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す。V の宣言は run の前に commit し、結果を見てから緩めない。V の宣言の後の同じコードの通しの run は 2 回まで。**1.8 の足し**: 凍結の `EventDragUITests` の帯の長押し・「開く」の遅れたタップで、記録の印 `relief.card.opened source=bar|box` が落ちた時刻の前後 3 秒にあれば「遅れたタップ（環境）」と読み、数える回し直しに入れる（宣言に書く。2 回続けば本当の落ちとして止める）。

**zip の控え**（C161 §8.1 と同じ）: `tegaki-sim-app-1.8` は保ち 3 日。D1 と V の通しの run が終わったらその日のうちに `gh run download <run> -n tegaki-sim-app-1.8` で手元の控えの場所の日付のフォルダ（新しい空のフォルダ）へ取り、sha256 を `::notice::` の値と比べ、run・attempt・sha256 を記録に書く。

**D1 の後の手元の通し**（D1 の通しの run の zip を手元のシミュレータ（iPad 13 と iPhone、iOS 27.2 と 27.3）に `--no-icloud` で入れる）:
1. 止めて上へ（iPad、XCUITest の `press(forDuration:thenDragTo:…)` を手元で各 10 回）: §3.3 の 7 行のふるまい。すぐ上へのスクロールが奪われない。
2. くるり: 開く・閉じる・開く途中で戻る・回転しながら開いたまま・動きを減らす（溶け合い）。
3. カード: 見出しを下へ・中を下へ（一番上で）・幕・Esc・⌘W・横に払う（端 16 pt からは送らない）・← →。
4. 終日の欄（iPhone の「指でも書く」オンと iPad の Pencil の代わりの手元の合成の触れ）: 書く・↶・投げなわ・ピンチで列とずれない・横つなぎでずらした後も線が残る・PDF に出る。
5. カードの余白: 書く・閉じて開き直す・ほかの端末の形（手元の 2 つのシミュレータで同じ iCloud は使えないので、書き出しの JSON を取り込んで）で残る。
6. 昔の帯の手書きを戻す: 見本（旧帯の高さの中に線を置いた `w-` の fixture を取り込んで）で、候補が光り、「戻す」で帯へ移り、元に墓標。
7. VoiceOver（Accessibility Inspector）: 日の要素の名前・活性化・操作、カードのモーダル・見出し・Z、帯のバーの活性化が編集・操作「この予定の中身」。
8. 字の大きさ AX5・iPhone の横・iPad の Slide Over・de・fr で、カードが切れない。
9. 透明度を下げる・コントラストを上げる・ダーク。
10. 見出しの日付を上へ擦る（iPhone と iPad、iOS 27.2 と 27.3。iPad 27.3 は止まった試しの台を使わず、新しい使い捨ての台で。作れない時は記録に書き、本人の表の行 20 に任せる。第 3 版の直し）: 擦り・呑む（認めた後 1 秒止めて離しても呑む）・後の別の触れのタップは通る・ほかの見出しのボタンは呑まない・合成の Pencil で起きない（§3.3）。
11. カードの余白の 2 本目の指（iPhone と iPad、27.2 と 27.3、「指でも書く」オン）: §3.5 の 6 通りの触れ（RP-10 の F1〜F6）を各 6 回で start4 が合う。守りの記録が出ていない（出たら × で読む）。
12. くるりの開け閉め 30 回のメモリ（RP-7 の続き）: 30 回目の後が 10 回目の後から +5 MB 以内【見込み】。
13. 速さ（§3.12 の関門）: iPhone の一覧の倍率で年・月・週の板の描きを 30 回ずつ測り、中央値が 16 ms 以下。p95・最大と iPad 13 の一覧・読む倍率の窓の数を記録する。`ReliefDayIndex` の初めの作りの時間（2,000 ページの見本）と、`secondTapWithin` の 2 回叩く 10 回（§3.4。【仮】の 0.3 秒をここで測る。L293 の 3）も記録する。
14. （第 4 版。L295 の 7）立体オンで開いた最初の絵で、紙の立体と暗い時の机 #1c1c1b（`makeUIView` の R8-2・R8-10 の行。単体テストは最初の状態だけを見る。§5.1）。
15. （第 4 版。L295 の 7）速く払う指（上へ 22〜44 pt、500 pt/s 以上）が裏返る事と、止めてから離すと座る事（`liftOffStill`・`restBeforeLift` の【仮】の数。§3.3）。iPad と iPhone で各 10 回。
- どれかが × なら V に進まず、止めて読む（コードを替えるなら契約の版を上げ、D1 の形で直す）。

**手元の前倒し**（第 4 版。L293 の 9・L295 の 10。S0 と D0 の前に、CI を使わず手元だけで作る形）:
- 土台は `r18-w-int1` 6ae6451（§1.1）。役 P・F・D・M はそこから `r18-w-p`・`r18-w-f`・`r18-w-d`・`r18-w-m` で作り、まとめは `r18-w-int2`（`--no-ff`）。その後に B・Y・S、最後に U。push しない・CI を使わない・凍結の 2 つのファイルと表を替えない。
- 役の枝ごとの手元の確かめ: 凍結の表 219/219（`shasum -c`）、lint、KitChecks、Kit の `swift test`、iOS のシミュレータの組み立て（新しい warning 0）、**固定の 39 クラス**（下）を iPad 13 27.2 と iPhone 17 27.2 で。まとめの `r18-w-int2` では、iPhone 17 27.2 で `StoreKitSessionTests` のほかの全部のアプリのクラスも。
- **固定の 39 クラス**（`r18-w-int1` で iPad 13・iPhone 17 とも 703 件・失敗 0【事実】。R8 の行を通る凍結と 1.8 のクラス。§5.1 の手順 4 のピン留めを含む）: `AllDayBandMenuTests`・`CalendarRootScreenTests`・`CappedOverviewWideTests`・`DuoFoldTests`・`EventAccessibilityTests`・`EventDragControllerTests`・`EventPressTests`・`InkCanvasEventPressTests`・`InkCanvasFixedRowsTests`・`InkCanvasMonthYearTests`・`InkCanvasSpanTests`・`InkCanvasSpanZoomResetTests`・`InkCanvasViewTests`・`InkCanvasWidthCentreTests`・`InkCanvasZoomResetTests`・`InkFirstDrawingTests`・`InkLedgerSpanTests`・`InkLedgerTests`・`ItemUpdatedAtTests`・`ItemWiringTests`（以上 20）、`MemoPaperDrawTests`・`PaletteGripTests`・`PaperSpanMonthYearTests`・`PaperSpanTests`・`PaperViewTests`・`PencilPhoneTests`・`ReliefDefaultPixelsDeskTests`・`ReliefLiftTests`・`ScreenEraseTests`・`ScreenPathsCanvasSpanTests`・`ScreenPathsMonthYearTests`・`ScreenPathsSpanTests`・`ScreenshotModeSpanTests`・`ScreenshotModeTests`・`SpanSessionTests`・`SpanWeightLogTests`・`SyncEngineSpanTests`・`WeekMemoSpanTests`・`ZoomFitWiringTests`（以上 19）。役が新しいアプリのクラスを足したら、そのクラスも回す。
- 手元の試しのシミュレータは、上の 2 台（iOS 27.2）だけ。作らない・消さない・起こし直さない。
- 手元の前倒しの緑は、§8.1 の D0・D1 の関門の代わりにならない（CI の通しの run は S0 の版の後に D0 から）。

### 8.2 commit と push

- docs だけの commit は件名の頭に `[skip ci] docs:`、件名は ASCII の英語、最後に `Co-Authored-By` の行。
- 作る役の枝は `r18-w-<名前>`（速い道）。作る役は push しない。リードがまとめの枝へ取り込んでから上げる。
- force push・履歴の書き替え・枝やタグの削除はしない。`r17` とほかの版の枝には触れない。
- 作業の木は手元の作業の場所（scratchpad の外）。消えたら `git worktree repair`。

### 8.3 役

| 役 | 仕事 |
| --- | --- |
| K | Kit の純粋な部分（色・段・鍵・集める・手の決め・大きさ・帯のマス・ほかのページの日の表 `ReliefDayTable`・`DayContents` の新しい行）とそのテスト（`SpanName` は G、`pageLabel` の言葉は X）。**手元で済み**（`r18-w-k` 4070c59） |
| G | `SpanGuard` の付け替え・`SpanName`・KitChecks・互換の fixture と相手。**手元で済み**（`r18-w-g` 42ba518） |
| Z | 凍結のキャンバスの付け替え（R8）・`ReliefLift`（役どうしで使う型も）・`ReliefStyle` と `PaperView.relief` の最小の形。**手元で済み**（`r18-w-z` 2a5ad5e） |
| P | 紙・帯・見出しの板の絵、既定の絵の守り、PDF。`ReliefStyle`・`PaperView.relief` を Z から引き取る（L295 の 9） |
| F | くるり・カードの枠・当たりとタップ・見出しを上へ・窓の見張り・教え。`withRelief` と `ReliefCanvasWiring`（閲覧専用と「指でも書く」で `.off`。L295 の 5） |
| D | カードの中身（日・予定・読み物・地図・項目・集めた手書き）・`EventCardFacts`・年と週・日のまとめ・`ReliefDayIndex`（起動の時の時刻の読み直し。L293 の 5） |
| M | カードの余白 |
| B | 終日の欄・帯のセッション・昔の帯の手書き |
| Y | 読み上げ・動きを減らす・字の大きさ |
| S | 設定・写真モードの引数・`ReliefShotsTests` |
| U | UI テスト |
| C | CI・版・J-4 の基準・配線・凍結の表と段・写真の段・iPad の UI の段・店の写真 |
| A・X・R・W | 新機能の文・審査メモ／訳／逆翻訳／SUPPORT・プライバシーポリシー。X は D2 で `StrokeBudget.pageLabel` の 4 つの言葉（KitStrings の鍵）と `PageLabelTests` も（L293 の 8） |
| リード | 順番・確かめ・記録・手元の試しと通し・凍結の行の見直し・確認ページ・Connect・本人への知らせ |

- 枝の順: G と K が先（D1a）。Z は K の上（D1b）。P・F・D・M・B・Y・S は K の上。U は F・D・B の上。まとめの枝で速い道が全部緑になってから `r18` へ。
- 第 4 版の手元の前倒し（§8.1）: P・F・D・M は `r18-w-int1` 6ae6451 の上（K・G・Z の後）。その後に B・Y・S、最後に U。どれも手元だけ。

### 8.4 出し方の順と道具

**道具の写し（T0a・T0b。C161 §8.4 と同じ形。今はしない）**: `asc17` → `asc18`（`base18`・`ver18`・`enter18`・`submit18`・`release18`・`whatsnew18`・`read_build18`・`web18_support`・`asc`・`jwt`・`age18.json`・`emoji-data-16.0.txt`・`test/`。店の写真を入れ替えるので、1.4.1 の写真の道具の形で `photos18` も作る）。`confirm17` → `confirm18`、`d4watch17` → `d4watch18`、`d3-17`・`d3env17.sh` → `d3-18`・`d3env18.sh`。**1.7 の道具と 1.7 の審査の見張りは、1.7 の D5 を記録するまで 1 字も替えない・名前も替えない**。

**結び直し**（`base18.py` ほか）:

| 名前 | 1.8 | いつ |
| --- | --- | --- |
| `VS, PREV` | `'1.8', '1.7'` | T0a |
| `MIN_BUILD`・`PREV_BUILD` | 1.7 のビルド ＋ 1 以上・1.7 のビルド（番号と id） | T0a |
| 拒む古いビルド（`OLD_BUILDS`・`OLD_NAMES`） | 1.7 のビルド以下。番号と id の両方で | T0a |
| 書かない前の版の id（足す） | 1.7 の版・appInfo・提出（1.7 の記録の D4 から）。1.6.1 以前の id も残す | T0a |
| `APPROVED17`（拒む承認の commit） | 1.7 の承認の commit | T0a |
| `V17_COMMIT`（`OLD_COMMITS` に足す） | 1.7 の確かめた commit | T0a |
| `V18`（確かめた commit） | V の後にリードが入れる | V の後（D3） |
| `IOS_BRANCH`・`V_TAG_PREFIX`・`CONTRACT` | `'r18'`・`'r18-v-'`・`'docs/R1_8_CONTRACT.md'` | T0a |
| `OWNER_ENTER`・`OWNER_SUBMIT`・`OWNER_RELEASE` | 「この内容で入れてよい」・「1.8 を審査に提出して良い」・「1.8 を公開して良い」 | T0a |
| `TABLE_HEAD` | 1.6 と同じ 5 列 | T0a |
| `TABLE_ROWS`・`ROWS`・試験の数 | 22（第 3 版。契約と同じ commit で決める） | T0a |
| `contract_vs_v_problems` | 写す（§6.6 の守り 2） | T0a |
| `LEGAL_PAGE_SHA256`・`FIX_DOC` | プライバシーポリシーのページ（日英）が替わるので、新しい値と `FIX_DOC`（替える 2 ページ）。規約の 2 ページは今の値のまま | T0a（T0b で読む） |
| `WEB_FILES`（release18） | SUPPORT の 2 つとプライバシーポリシーの 2 つ | T0a |
| `WEB_TREE`・`WEB_LATEST`・`AGE`・`WEB_BASE` | 1.7 と同じ形（`web18`、`age18.json`、`WEB_BASE` は T0a で仮、T0b で 1.7 の D5 の後の Web main） | T0a（仮）→ T0b |
| `PHOTOS`（photos18） | 店の写真の組（§6.5）と、替える版の id | T0a |
| main の取り込み | 1.7 の D5 の後の main を `r18` へ `--no-ff`（§1.1。D4 の 4o） | T0b の後・D4 |

**順**:
1. T0a・T0'。D3 の前（1.7 の公開を待たない）。
2. D3: testflight.yml（タグ `r18-v-…`）→ `read_build18`（VALID）→ 店の写真（`store-shots.yml`）をリードが全部読む → EU の記録 → §9 の字の通し → 承認の commit → `confirm18/build_page18.py` → 本人の表と言葉。
3. T0b。1.7 の D5 の後。
4. D4:
   - 4o 1.7 が READY_FOR_SALE で main にまとまったことを確かめ、main を `r18` へ `--no-ff` で merge。`git diff <確かめた commit> HEAD -- Sources TegakiKit Tests tools .github project.yml` が空を確かめる。
   - 4a `ver18 ready`（作れるかだけを読む）
   - 4b `ver18 create --build N`（「1.8 を審査に提出して良い」が要る）
   - 4c `enter18 plan → apply → verify`（「この内容で入れてよい」と承認の commit が要る）
   - 4d `photos18 plan → apply → verify`（店の写真。同じ言葉と承認の commit が要る）
   - 4e `submit18 check → submit`（「1.8 を審査に提出して良い」）→ 見張り `d4watch18`（15 分ごと、GET だけ）
5. D5: `release18 check` → `release18 web`（SUPPORT 2 つとプライバシーポリシー 2 つ）→ `release18 release`（「1.8 を公開して良い」）→ repo の SUPPORT の「最終更新」を公開日に → `r18` を main へ `--no-ff`（「まとめて良い」）→ main の CI → 日本の店 → 本人の手元の 2 つのフォルダを `pull --ff-only` → 記録。

**D4 の関門**:
1. V ○（タグ `r18-v-…`）と Duo ○。
2. ビルドが VALID で 1.7 のビルドより大きく、タグの commit から作った物。
3. T0b の当てはめの後に、`test/run_all18.sh` と T0' の偽の試験が緑。
4. 本人の表が全部 ○（§9）。
5. 「この内容で入れてよい」と「1.8 を審査に提出して良い」を字のままいただいた。
6. **1.7 が READY_FOR_SALE**、main に `r17` がまとまり、`r18` がその main を取り込んだ。確かめた commit とのコードの差が空。
7. EU の製造物責任の記録（D3 で書いた物）。
8. 年齢区分の鍵の外の問いが無い（あれば本人の答え）。
9. 審査メモ ≤ 4,000 B、店の文に拒まれる字 0、16 か国そろう。
10. 店の写真が全部の言葉・端末でそろい、`photos18 verify` が OK。

**本人の言葉の受け方**: 本人の言葉は、そのまま・時刻つきで `docs/R1_8.md` に写す。時刻は書く前に時計を読む。言葉はチャットの本人の発言からだけ取る。公開は、本人の確かめと言葉の後だけ。**本人が自分の端末で確かめていない版は出さない**。審査で戻されてアプリを直したときは、前にもらった公開の言葉は使わない。

### 8.5 落ちた時・既定と違う形を選んだ時

**落とし所の定数**（1.5 の `EventFeatures` と同じ形。`Support/ReliefFeatures.swift`。0r-44。第 5 版: 5 つとも入口で読む。`stopUp` は `ReliefCanvasWiring.liftMode` と教えの 2 文目、`bandInk` は帯のセッションの `isOn`、`cardInk` は日と予定のカードの余白の節、`gatherOtherPages` は日のカードの「ほかのページに書いたこと」（予定のカードの「そばに書いたこと」は残る）、`map` は地図の絵と、場所を座標にする聞き方。`ReliefWiringTests.testEachPartCanBeLeftOut` が字で見る。偽にした作りを画面で見た事は無い【未確認】）: `enum ReliefFeatures { static let stopUp = true; static let bandInk = true; static let cardInk = true; static let map = true; static let gatherOtherPages = true }`。偽にすると、その入口（認識器・帯のキャンバス・余白・地図・集める欄）が出なくなり、残りは 1.8 のまま動く。偽にする時は、その分のテストを外し（記録にわけ）、契約の版を上げ、確かめ表の行を直す。

| 起きたこと | すること |
| --- | --- |
| RP で落ちた | §3.17 の手当てを契約に入れ、版を上げてから D1 |
| 凍結が落ちた | コードを直す。直せなければ止めて契約を直す |
| R8 の付け替えが見直しで × / 止めて上へが手に合わない（確かめ表の行 2 が 2 回 ×） | `ReliefFeatures.stopUp = false`（0p-30 の落とし所: タップだけで出す）。R8-3〜R8-9 を外し、R8-1・R8-2（紙への `paperRelief`）だけ残す。それも × なら、`paperRelief` を NotificationCenter で紙へ届ける形（1.4.2 の `memoPaper` の形。ただし `init` では読まず nil から始め、画面がキャンバスを出した後と設定の替わりで知らせる）にし、`DATA_1_1` の 1 行目を替えない |
| 終日の欄が遅れた（D1 の通しの run の時点で帯の分が緑でない、またはリードの見込みで 1 週を越えて遅れる） | `ReliefFeatures.bandInk = false` で 1.8 を出し、終日の欄と P-7 は **1.8.1**（0p-26）。本人に知らせる。`wa-`・`da-` の `SpanGuard` の形は 1.8 で入れたまま（1.8.1 で凍結を替えない） |
| カードの余白・集めるが重い（RP-7 のメモリ × など） | `cardInk`・`gatherOtherPages` を偽にし、1.8.x へ。本人に知らせる（本人の答え (3) に関わるので、出す前に伺う） |
| 地図で問題（App Privacy の読みが替わる・審査で問われる） | `map = false`（「マップで開く」だけ残す）。プライバシーポリシーの 1 行は残す（「マップで開く」も場所を送る） |
| 1.7 が審査で戻された | 1.7 の直しを先にする。1.7 のコードが替わったら、`r18` に新しい `r17` を merge で入れ、基準を替え、D0 の関門からやり直す。V の後なら V をやり直し、新しいビルドで確かめ表を全部やり直していただく。日程を本人に知らせる |
| V の後に main が 1.7 のまとめだけで動いた（コードの差が空） | 止めない。main を `r18` へ `--no-ff` で入れ、docs のぶつかりはリードが解いて記録する |
| V の後に main のコードが 1.7 の確かめた commit から替わった | 提出しない。基準を替え、D0 の関門からやり直す |
| D3 で不具合 | コードを直し、V を宣言からやり直し、新しいビルド。確かめ表は全部やり直す |
| 仮の数（確かめ表の行 2・3）が「重い」「軽い」 | 数の表（§2.1・§3.3）を直し（単体テストも同じ commit で）、契約の版を上げ、V から。確かめ表はその組（行 2・3・12・14・15）をやり直す（1.5 §14.32 の形） |
| §9 の字の通しで表の字と画面が違った | §9 を直し、版を上げる（コードを替えなければ V はそのまま） |
| お尋ね 1 を「イ（見出しのタップでカード）」に替えたい | 見出しのタップの行き先と、ダブルタップでその日のページ（単タップの待ちが見出しにも入る）。`StickyHeaderView` の新しい引数と `ReliefCardUITests` を直し、版を上げる。確かめ表の行 15 をやり直す |
| お尋ね 2 を「イ（予定のカードを直接）」に替えたい | `ReliefTap.target` の月・年の予定の行き先を `.event` に（年のチップも同じ）。`ReliefHitTests` と RF-1 の表を直し、版を上げる。確かめ表に月の予定の棒を押す行を足し、その行と行 1 をやり直す |
| 審査で断られた | 字のまま記録に写し、リードが決める。コードを替えたら V から |
| 公開の後に重い不具合 | 前の版に戻せない。直した版をできるだけ早く（1.8.1 か 1.8.2）。立体の見た目の不具合なら、本人に設定の「立体のマス」をオフにしていただく案内を先に出す |

### 8.6 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| S0・D0（読み直し・配線・`TESTS_1_7`・J-4 の基準・RP） | 0.15〜0.25 | 1.6・1.6.1 の D0 の実績 ＋ RP 10 |
| Kit の純粋な部分（色・段・鍵・集める・手の決め・大きさ・帯のマス）とテスト | 0.35〜0.5 | — |
| 板の絵・色合い・設定・既定の絵の守り | 0.6〜0.8 | 立体の調べ §6 |
| 当たり・タップ・くるり・カードの枠 | 0.7〜1.0 | 同上 |
| カードの中身（日・予定・読み物・地図・項目） | 0.7〜1.0 | 同上 |
| 止めて上へ（凍結の付け替え）・見出しを上へ | 0.35〜0.55 | 1.5 の R4 の実績 |
| 集める・カードの余白 | 0.4〜0.6 | — |
| 終日の欄（帯のキャンバス・セッション・P-7・PDF） | 2.2〜2.7 | M7_PLAN §2.1（2〜2.5 ＋ 0.2） |
| `SpanGuard`・互換 | 0.15〜0.25 | 1.3 の互換の実績 |
| 読み上げ・動きを減らす・工夫 | 0.3〜0.45 | — |
| UI テスト・変異・写真・CI・店の写真 | 0.45〜0.6 | 1.6・1.6.1 の実績 |
| 文（新機能の文 16・審査メモ・SUPPORT・プライバシーポリシー）・確認ページ・確かめ表 | 0.15〜0.2 | 1.6・1.6.1 の実績 |
| **合計** | **6.5〜8.9** | D78 §15 と同じ。1 里程 ≈ 1.5 週（`M7_PLAN.md:5`）。1.5・1.6 は見積もりより速かったので、日程は S0 で見直す |

---

## 9. 本人の確かめ表（TestFlight 1.8）

**対象の版: 1.8（TestFlight のビルド。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。下の準備と「終わったら」の字は、確認ページにも同じ字で書きます。（この段落は確認ページに出しません。）

**上から順に**試して、行ごとに ○・×・? を付けてください。行 1〜10 と 20・21 は iPad（iPad Pro 13）、行 11〜19 と 22 は iPhone（iPhone 18 Pro Max）です（行 20〜22 は後から足したので最後にあります。行 22 は 1 日かけて見る行です）。× のときは画面の写真を送ってください。行 2・3 には「ちょうどよい」「重い」「軽い」も書き添えてください。

**準備**:

- **iPad** に、TestFlight で 1.8 を入れてください。設定 › 情報 の「バージョン」に「1.8 (番号)」と出る事を見てください。
- **iPhone は、行 11 の途中までは今の 1.7（App Store の物）のまま**にしてください。行 11 の中で 1.8 を入れていただきます。
- 1.6 の時の試しのカレンダー「**てがきテスト**」を使います。無ければ、1.6 の時と同じ形で iPhone の「カレンダー」のアプリで作ってください（確認ページに押し方を書きます）。
- **2 台とも**、てがきカレンダーの 設定 ›「カレンダー」の「予定の登録先」を「**てがきテスト**」にしてください（今の名を覚えておいてください。終わったら元に戻します）。
- 試しの日は **2027 年 3 月**です。
- 設定 › 表示 の「立体のマス」は、初めからオンです（変えずに始めてください）。
- iPad の「指でも書く」はオフ、iPhone はオン（どちらも初めの形）のまま始めてください。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 | 長くて |
| --- | --- | --- | --- | --- |
| 1 | iPad | てがきカレンダーを開いている（どのページでもよい）。上の「＋予定」を押し、「タイトル」に「りったい1」、「開始」を 2027 年 3 月 8 日 10:00、「場所」に「東京駅」、「メモ」に「もちもの」と入れて「保存」を押す。月のページで 2027 年 3 月を開く。3 月 8 日のマスの、日付の数字と予定の棒から離れた空いた所を、指で 1 回押す。出てきたカードの右上の「×」を押す | 3 月 8 日のマスが紙から少し浮いた板に見え、何も無い日は平らなまま。押すと 0.3 秒ほどでマスがくるりと裏返り、大きなカード「3月8日（月）」が開く。カードに「予定 1」、10:00 の「りったい1」、場所「東京駅」と小さな地図（通信できる時）、メモ「もちもの」が並ぶ。「×」でカードが元のマスへ戻るように閉じる | — |
| 2 | iPad | てがきカレンダーを開いている。週のページで 2027 年 3 月 8 日の週を開く。(a) 「りったい1」の予定の上に指を置き、少し（1 秒の 4 分の 1 ほど）止めてから、指を上へ 2 cm ほど動かして離す。出たカードを「×」で閉じる。(b) 同じ予定の上から、止めずにすぐ上へ払う。(c) 予定の上に指を置き、少し止めてから下へ動かす。(d) 予定の上に指を置き、少し止めてから上へ少しだけ動かし、元の所へ戻して離す。(e) 予定の上に指を置き、少し止めて、動かさずに離す。(f) 月のページで 2027 年 3 月を開き、3 月 8 日のマスの空いた所に指を置き、少し止めてから上へ 2 cm ほど動かして離す。カードを閉じ、年のページで 2027 年の 3 月 8 日のマスでも同じようにする | (a) 止めた時に板が少し浮き、上へ動かすと指について傾き、離すとくるりと裏返って「りったい1」の予定のカードが開く。(b) 紙が動く（裏返らない）。(c) 紙が動く。(d)・(e) 板が元に座り、開かない（止めているつもりの間に、少し動いただけで紙が動き出してしまわない）。(f) 月でも年でも、日のマスの板が指について傾き、離すとくるりと裏返って 3 月 8 日の日のカードが開く。止める時間と動かす長さが手に合うか、「ちょうどよい」「重い（もっと早く・短く開いてほしい）」「軽い（読むつもりで開いてしまう）」を書き添えてください | — |
| 3 | iPad | てがきカレンダーを開いている。上の「＋予定」で「りったい2」を 2027 年 3 月 8 日 14:00 に作って保存する。週のページで 3 月 8 日の週を開き、「りったい1」を指で 1 回押す。カードの見出し（上の時刻と題の所）を左へ払う。続けて右へ払う。カードを下までたどり、「余白」に Pencil で「かくにん」と書く。「予定を編集」を押し、出た画面で「キャンセル」を押す。カードの見出しを指で下へ払う | 押すと 0.3 秒ほどで「りったい1」のカードが開く。左へ払うと「りったい2」のカードに替わり（上に「2 / 2」のような数）、右へ払うと戻る。余白に書ける。「予定を編集」で今の予定の編集の画面が出て、「キャンセル」でカードに戻る。見出しを下へ払うとカードが元の箱へ戻るように閉じる。払う長さが手に合うか（指を置いて止めたつもりなのに、紙やカードが早く動き出さないかも）を書き添えてください | — |
| 4 | iPad | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開く。「りったい1」を指で押したまま動かさずに待ち、持ち上がったら動かさずに離す。出たメニューの「開く」を押し、出た画面で「キャンセル」を押す。月のページで 2027 年 3 月を開き、3 月 8 日の日付の数字を押す。週のページに戻り、予定の無い 3 月 10 日の列の空いた所を押す | 長押しで 1.5 と同じく予定が持ち上がり、離すとメニュー（開く・複製・削除）が出る。「開く」で今の編集の画面が出る（カードではない）。日付の数字でその日（3 月 8 日）のページへ移る。予定の無い所を押しても何も開かない | — |
| 5 | iPad | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開き、Pencil を持つ。「りったい2」（14:00）の板の上に Pencil を置いて少し止めてから、上へ線を書く。続けて板の上を Pencil で 1 回だけ軽く叩く。手のひらを板と紙に付けたまま、「りったい2」の板のすぐ横に Pencil で「て」と書く。Pencil を離してすぐ（1 秒以内に）、指で「りったい2」の板を少し止めてから上へ動かす | Pencil では裏返らず、カードも開かず、線と点が書ける（Pencil は書くだけ）。手のひらが板に触れていても何も開かない。「て」を書いた後、「りったい2」の板が少し厚くなり、小さく弾む。Pencil を離してすぐの指では裏返らない（少し待つと、また裏返る） | — |
| 6 | iPad | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開く。上の終日の欄の、3 月 9 日の列の空いた所に Pencil で「もちもの」と書く。上の「↶」を押し、もう一度「もちもの」と書く。3 月 10 日の列の空いた所を指で 1 回押し、出た画面で「キャンセル」を押す。もう一度 3 月 10 日の列を押し、「タイトル」に「りったい4」と入れて「保存」を押す。できた「りったい4」のバーの上を、Pencil で横になぞる。3 月 10 日の列の、欄の下の端に Pencil で一言書き、続けてすぐ、その下の 3 月 10 日の紙に長めの縦の線を 1 本書く。2 本の指で紙を広げてから、元の大きさに戻す | 予定が無い日の上にも書ける行があり、Pencil で書ける。「↶」で書いた字が消え、もう一度書ける。指で押すと終日の予定を作る画面が出て、「キャンセル」で閉じる。「りったい4」のバーの上に書いた線が見え、何も開かない（Pencil は書くだけ）。欄の高さは書いている間は替わらず、紙の線は途中で切れない（欄が高くなるのは、手を休めてから）。広げても縮めても、「もちもの」は 3 月 9 日の列の中で同じ所にある | — |
| 7 | iPad | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開き、3 月 8 日の列の 10 時の少し下の空いた所に Pencil で「はやめに」と書く。月のページで 2027 年 3 月を開き、3 月 8 日のマスの空いた所を押す。開いたカードを下までたどり、「余白」に Pencil で「メモ」と書き、「×」で閉じる。もう一度 3 月 8 日を押す。続けて年のページで 2027 年を開き、3 月 8 日のマスを押す | 月から開いたカードの「ほかのページに書いたこと」に、週のページの「はやめに」が出る。余白に書けて、閉じて開き直しても「メモ」が残る。「メモ」を書いて閉じた時、3 月 8 日の板が少し厚くなる。年から開いたカードにも、週の「はやめに」と、カードの余白の「メモ」が出る | — |
| 8 | iPad | てがきカレンダーを開いている。設定 › 表示 の「立体のマス」をオフにして、週のページで 3 月 8 日の週を見て、「りったい1」を指で押し、カードを「×」で閉じる。「立体のマス」をオンに戻す。iPad の「設定」のアプリの アクセシビリティ › 動作 で「視差効果を減らす」をオンにし、てがきカレンダーに戻って「りったい1」を押し、カードを「×」で閉じる。「視差効果を減らす」を元に戻す | オフでは今までの平らな紙と色になり、押すとカードは開く。オンに戻すと板に戻る。「視差効果を減らす」の時は、くるりと回らず、静かに浮かび出るように開いて閉じる | — |
| 9 | iPad | てがきカレンダーを開いている。年のページで 2027 年を開き、指で横に送って 2026 年・2028 年へ行き来する。月のページで 2027 年 3 月を開き、横に送って 2 月・4 月へ行き来する。週のページでも 3 月 8 日の週から前と次の週へ行き来する | 板のある紙が、指に遅れずに滑らかについて来る。途中で止まったり、ガクッと飛んだり、板が遅れて出たりしない（1.7 と同じくらい滑らか）。何も無い日は平ら | — |
| 10 | iPad | てがきカレンダーを開いている。前に（2026 年 10 月 12〜15 日に）週・日のページの上の終日の帯に手書きをしたことがある時だけ行う（無ければ「—」）。その週のページを開き、終日の欄に出る「以前この欄に書いた手書きがあります（戻す）」を押す。下に出た小さな板の絵を見て「戻す」を押す | 小さな板に昔の手書きの絵が出て、「戻す」で終日の欄の元の日の列へ移る。0:00 の上には残らない。「もう 1 台も 1.8 にしてから」の説明が出る | — |
| 11 | iPhone | iPhone は今の 1.7 のまま、てがきカレンダーを開いている。週のページで 2027 年 3 月 8 日の週を開き、3 月 10 日の列の紙の空いた所に指で「1.7」と書く。月のページで 3 月 8 日を見る。そのあと TestFlight で iPhone に 1.8 を入れ、てがきカレンダーを開いて週のページで 3 月 8 日の週を開き、続けて月のページで 3 月 8 日のマスの空いた所を押す。最後に iPad で 3 月 8 日の週を開く | 1.7 の iPhone では、iPad で書いた終日の欄の「もちもの」は見えず、紙は今までどおり。1.8 を入れた後は、終日の欄に「もちもの」、紙に「1.7」が見え、3 月 8 日のカードの余白に「メモ」が残っている（どれも消えていない）。iPad でも「1.7」が見える | 約 10 分 |
| 12 | iPhone | iPhone は 1.8、てがきカレンダーを開いている。週のページで 3 月 8 日の週を開く。「りったい1」を指で 1 回押す。出たカードを「×」で閉じる。続けて、「りったい1」の板の上から上へ向かって指で線を 1 本書く。次に、月のページで 2027 年 3 月を開き、2 本の指で少し広げてから、3 月 8 日のマスの空いた所に、指で「い」と「が」をいつもの速さで書く | 押すと 0.3 秒ほどでくるりと裏返って予定のカードが開き、開く時と着く時に軽い振動がある。閉じた後、押した所に点が残らない。上へ書いた線はそのまま残り、カードは開かない。「い」も「が」も、濁点まで全部残り、書いている間にカードは開かない | — |
| 13 | iPhone | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開き、「りったい1」を指で 1 回押す。カードを下までたどる。余白の空いた所に指 1 本で線を書き始め、指を離さずに、もう 1 本の指を余白の外（上のメモの所）に置いて、2 本の指で上へ動かす | 行 3 で iPad の「りったい1」のカードの余白に書いた「かくにん」が、iPhone の同じ予定のカードの余白に出ている。2 本目の指を置いて動かすと、カードが巻かれ、書きかけの線は消える（残らない） | 2 分 |
| 14 | iPhone | てがきカレンダーを開いている。月のページで 2027 年 3 月を開き、予定の無い 3 月 4 日のマスに、貼るボタンから写真を 1 枚貼る（1.7 の貼り方）。3 月 4 日のマスの写真から離れた空いた所を押す。カードの「写真」の写真を押し、出た画面を閉じる。カードの写真を長押しし、「紙の上で見る」を押す。もう一度 3 月 4 日を押し、カードの見出し（上の日付の所）を左へ払う | 平らだった 3 月 4 日のマスが、写真を貼ると板になって少し浮く。カードに「写真 1」と写真が出て、押すと大きく見る画面が開く。「紙の上で見る」でカードが閉じ、紙の上のその写真が一度光る。左へ払うと、中身のある次の日（3 月 8 日）のカードに替わる（5〜7 日の空の日は飛ばす） | — |
| 15 | iPhone | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開く。上の見出しの「8」（3 月 8 日の日付）を指で上へ擦る。出たカードを閉じる。続けて同じ日付を 1 回押す | 上へ擦ると 3 月 8 日の日のカードが開く。押すと今までどおり 3 月 8 日のページへ移る | — |
| 16 | iPhone | てがきカレンダーを開いている。年のページで 2027 年を開く。3 月 8 日のマスを指で 1 回押す。出たカードの上の「この日のページへ」を押す。年のページに戻り、予定も手書きも無い 3 月 3 日のマスを押す | 3 月 8 日はくるりと日のカードが開き、週の「はやめに」とカードの「メモ」も出る。「この日のページへ」で 3 月 8 日のページへ移る。3 月 3 日は今までどおり、その日のページへ移る（カードは開かない） | — |
| 17 | iPhone | てがきカレンダーを開いている。日のページで、予定の無い 2027 年 3 月 11 日を開く。上の終日の欄の書ける行に指で「あさ」と書く。終日の欄の何も無い所を指で 1 回押し、出た画面で「キャンセル」を押す | 予定が無い日にも終日の欄に書ける行があり、指で書ける。押すと終日の予定を作る画面が出て、「キャンセル」で閉じる。押した所に点が残らない | — |
| 18 | iPhone | てがきカレンダーを開いている。月のページで 2027 年 3 月を開き、iPhone の「設定」のアプリでアクセシビリティ › VoiceOver をオンにする。てがきカレンダーで、指を右へ払って 3 月 8 日まで進む。2 回叩く。カードの中で右へ払って読み進め、2 本の指で「Z」の形をなぞる。VoiceOver をオフに戻す。続けて、上の「＋予定」で「りったい3」を、「終日」をオンにして 2027 年 3 月 12 日に作って保存する。週のページで 3 月 8 日の週を開き、VoiceOver をオンにする。上の終日の欄の「りったい3」まで指を右へ払って進み、2 回叩く。出た画面の「キャンセル」で 2 回叩く。もう一度「りったい3」で、1 本の指で上か下へ払って「この予定の中身」を選び、2 回叩く。2 本の指で「Z」をなぞる。VoiceOver をオフに戻す | 3 月 8 日で「3月8日 月曜日、予定 2、手書きあり」のように読み、その後にその日の予定を 1 つずつ読む。2 回叩くと日のカードが開き、カードの中だけを読む。「Z」でカードが閉じ、3 月 8 日に戻る。「りったい3」は「りったい3（予定を編集）」のように読み、2 回叩くと今の予定の編集の画面が出る（カードではない）。「この予定の中身」で予定のカードが開き、「Z」で閉じる | 約 5 分 |
| 19 | iPhone | てがきカレンダーを開いている。iPhone をダークモードにする（コントロールセンターか「設定」の画面表示）。月のページで 2027 年 3 月を開き、3 月 8 日を押す。カードを閉じ、ダークモードを元に戻す | 暗い時も紙とカードは明るいまま、紙のまわりと幕だけ暗い。字が読みやすい | — |
| 20 | iPad | てがきカレンダーを開いている。週のページで 3 月 8 日の週を開く。上の見出しの「8」（3 月 8 日の日付）を、Pencil で上へ擦る。続けて同じ日付を指で上へ擦り、出たカードを「×」で閉じる。最後に同じ日付を指で 1 回押す | Pencil で擦っても何も開かず、ページも移らない（Pencil は書くだけ）。指で上へ擦ると 3 月 8 日の日のカードが開き、カードを閉じた後もページは週のまま（擦った時にページは移らない）。押すと今までどおり 3 月 8 日のページへ移る | — |
| 21 | iPad | てがきカレンダーを開いている。年のページで 2027 年を開き、紙全体が見える大きさのまま、指で横に送って 2026 年・2028 年へ行き来する。次に 2 本の指で広げて、日の数字が大きく読める大きさにし、その大きさのまま横に送って行き来する。月のページで 2027 年 3 月を開き、同じく広げた大きさで 2 月・4 月へ行き来する | どの大きさでも、板のある紙が指に遅れずに滑らかについて来る。広げた大きさでも、送りの途中で止まったり、ガクッと飛んだり、板が遅れて出たりしない（1.7 と同じくらい滑らか） | — |
| 22 | iPhone | てがきカレンダーを開いている（朝、iPhone の電池を満たしておく）。週のページで 3 月 8 日の週を開き、「りったい1」を押してカードを開き、「×」で閉じる。これを 5 回くり返す。年のページでも 3 月 8 日を押して開き、閉じる。その日は、いつもどおりにてがきカレンダーを使う。夜に iPhone の「設定」のアプリ › バッテリー で、てがきカレンダーの使った割合を見る | くるりと開く・閉じる動きが滑らかで、途中でカクッと止まらない。夜に見て、てがきカレンダーの電池の減り方が、いつもの日と比べて目立って多くない（感じたままで構いません。割合の数を書き添えてください） | 1 日 |

**終わったら**:

- 2 台とも、「予定の登録先」を元に戻してください。
- 試しの予定（「りったい」で始まる物）と、貼った写真・書いた字は、そのままで構いません。消してよい時は一言いただければ、こちらで消し方をお伝えします（1.6 の時と同じ）。

**表の下**（確認ページに出さない）: 行 1 の地図は通信と Apple の地図のサービスしだいで、地図が出なくても「マップで開く」があれば合格。行 10 は昔の帯の手書きがある人だけで、「—」は提出を止めない（日付は、終日の帯が紙にあった 2026 年 10 月 12〜15 日。候補の決めと同じ。§3.11）。行 2・3 の「重い」「軽い」は、数を直してその組（行 2・3・12・14・15）をやり直す（§8.5）。行 11・13 は「もう 1 台での出方」の行（1.6 の形）。行 13 が × で、行 3 の「かくにん」が iPad でも見えない時は余白の保存の不具合、iPad では見えて iPhone の日のカードの「結び先の無い手書き」に出る時は外の id が端末で違う（§3.10・§12.1 の 2）。行 5・7・14 の厚みの替わりは §3.12 の突き合わせの表のとおり（`ReliefScenarioTests` で同じ形を見ている）。行 9 の滑らかさは RP-3 の数（1 ページ 8 ms）の本人の目での確かめ。0.3 秒ほど待つのは、2 回叩く（その日のページへ）と分けるため（くるりの写しとカードは、指が離れた時に作り始め、この待ちの間に作り終える。§3.4）。第 3 版で: 行 2・3 の書き添えで「止めたつもりなのに早く動く」が出たら、0.25 秒より前の 6 pt（`earlyFailDistance`）を直す（§3.3・0r-65）。行 11・13 は 2 台が同じ時間帯の時の確かめで、時間帯の違う 2 台での `ec-` の回の日は【未確認】のまま（§3.10・§12.1）。行 13 の 2 本目の指は start4（触れた時に書きかけの線を捨てる。§3.5・0r-64・L289）。行 18 の後半は帯のバーの本物の VoiceOver（RP-9 はシミュレータだけ。§3.15・L289。2027-03-12 は金曜で、どちらの週の始まりでも 3 月 8 日の週に入る）。行 20 は見出しの窓の認識器（§3.3・0r-62。RP-5 で合成の Pencil は擦り 0 だったが、本物の Pencil は手元で見られない）。行 21 は iPad の横つなぎの窓の 1 ページ 8 ms と読む倍率の窓（§3.12。シミュレータでは iPad の一覧で 12.1〜17.5 ms【事実】、実機は速い見込み【推定】）。行 22 は 120 Hz の鍵（§3.4・0r-61。シミュレータは 60 Hz で答えが出なかった）。行 12 の後半は線の後の点（§3.2・0r-91。1.0 秒の内の点は書いた物）。濁点が消えてカードが開く時は 1.0 秒を長くし、書いた後にカードがなかなか開かないと言われた時は短くする。行 20・21 が × の時は §8.5 の表で読む（行 21 は塗り方の直しか `ReliefFeatures` の落とし所）。

---

## 10. 危険

| # | 危険 | 見込み | 減らし方 |
| --- | --- | --- | --- |
| R1 | 止めて上へと縦スクロールの取り合い（紙を下へ読む時、指は上へ動く） | 高 | 0.25 秒・44 pt、上以外はスクロールへ返す、0.25 秒より前は 6 pt で即座に失敗（pan を待たせない。RP-1 で待ち 0 ms【事実】）、確かめ表の行 2・3（止めたつもりの指が早く動かないか）。落とし所はタップだけ（§8.5） |
| R2 | 凍結のキャンバスの付け替え（R8） | 中 | 許す行を表に限る、ピン留めのテストが緑の後に 1 行ずつ見直す（§5.1）。落とし所 2 段（§8.5） |
| R3 | 凍結の `SpanGuard` の付け替え（G8。初めて） | 中 | 今の道の答えを替えない形（頭に足す）、KitChecks の全組、互換（v10〜v13・1.0）、RF-8・RF-9 |
| R4 | 画素のテスト・画面の写真が既定で替わる | 高 | 既定の引数は今の絵、`PaperView.init` で設定を読まない、写真の手順は引数無しで 1.7 の絵（§3.14）、`ReliefDefaultPixelsTests`・RF-15・RF-16 |
| R5 | 年の 365 日の板が重い | 中 | 色ごとにまとめて細い形で塗る、ぼかし無し、1 ページ 16 ms の関門（RP-3 で iPhone の一覧は細い形 5.3〜7.6 ms【事実】）。**読む倍率の窓の描き直しは iPhone の年で 30〜46 ms（中央値。細い形 30.1〜34.8・第 2 版の形 42.9〜46.3）【事実】**で、送りの途中に当たると 2〜3 こま落ちうる。iPad の一覧は細い形でも 12.1〜17.5 ms【事実】で、横つなぎの 8 ms は【見込み】。iPad 13 の年の読む倍率の窓は細い形 47.9〜50.4 ms【事実】。関門は iPhone の一覧の 30 回の中央値で、iPad 13 は関門にせず、この危険として受けて確かめ表の行 9・21 で見る（L289） |
| R6 | 書ける終日の欄が大きい（約 3 分の 1） | 高 | 外して出せる形（`ReliefFeatures.bandInk`）、遅れたら 1.8.1 |
| R7 | 帯のセッションが 2 つになり、保存・全て消す・アカウントの切り替えで片方を取りこぼす（G4 の型） | 高 | 入口を 1 つの関数で 2 つのセッションに同じ順で当てる、`BandInkSessionTests`、B_DESIGN §2.4 の安全網の merge を帯にも |
| R8 | 予定の鍵（外の id）が無い・重なる・替わる | 中 | 鍵は、繰り返しの回は系列の外の id（末尾の `/RID=<数字>` を切る）＋ 回の日、繰り返しでない予定は外の id だけ（日をまたいで動かしても付いて来る。第 3 版の直し）、保存の後に作る（RP-8 で「この回だけ」と全体の移動で替わらない【事実】）。限り: 同じ系列の同じ日の 2 回は 1 枚にまとまる、「この回から後」と日をまたぐ全体の移動と繰り返しの有無の替えは結び先の無い手書きへ。手書きは消さない。S0 で Apple の文書、確かめ表の行 11・13 |
| R9 | PencilKit 3 枚のメモリ | 低（第 3 版で下げた） | 書けるのは同時に 1 枚、カードを閉じたら余白のキャンバスを捨てる。RP-7 で +11.3〜19.7 MB、閉じると 3〜7 MB 戻る【事実】 |
| R10 | 帯のバーの読み上げの名前「予定を編集」とタップの行き先（カード）が違う | 低〜中 | VoiceOver の活性化は編集のまま、操作「この予定の中身」（§3.15）。RP-9 で主の道が合う【事実。シミュレータ】。本物の VoiceOver のダブルタップは確かめ表の行 18 の後半で 1 回見る（L289） |
| R11 | カードの中の巻きと余白の書きの取り合い（「指でも書く」オン） | 中 | UIKit の `CardScrollView` で始まりの所と指の本数で分ける。中と外にまたがる 2 本は start4（2 本目が触れた時に余白の認識器を全部切って戻す。RP-10 で 4 台 6/6【事実】。L289）と守り（認識器が見つからない時は今の形、記録 1 回）。確かめ表の行 13（iPhone は「指でも書く」がオン） |
| R12 | 1.7 の名前・形がこの契約と違う | 中 | 第 3 版で作り途中の 1.7 のコードと照らした（§1.5 の 23 行）。G は作り途中なので、S0 で 1.7 の V の木でもう一度（§1.1） |
| R13 | 1.7 の審査の遅れ・戻し | 中 | `r18` は 1.7 の V の上で作り、1.7 の公開の後に main を merge で取り込む。提出は 1.7 の公開の後 |
| R14 | 地図で場所が Apple へ送られる、App Privacy の読み | 低 | 開いた時だけ・覚えはメモリだけ、ポリシーに 1 行、`ReliefFeatures.map`。S0 で Apple の定義 |
| R15 | 新しい写真・店の写真の撮り直しで CI の時間が延びる | 中 | 段の中身を `tools/ci/` に、ジョブの時間を D0・D1 で測る、店の写真は D3 で 1 回 |
| R16 | build.yml の大きさ（345,000 B） | 中 | 新しい段の中身を `tools/ci/*.sh` に、push の前に測る |
| R17 | 凍結の UI テストの遅れたタップがカードを開いて落ちる（`EventDragUITests` の帯の長押し・「開く」） | 中（遅い実行機の時だけ） | 記録の印で見分けて数える回し直しに入れる（§5.2 の 10・§8.1）。D0 で 1.5〜1.7 の出方を数える。2 回続けば止めて読む |
| R18 | タップで開く時の Pencil の後 0.5 秒が、書いた直後に予定を押したい人の邪魔 | 低 | 確かめ表の行 5・12 で見る。邪魔なら 0.3 秒に（数の表を替える） |
| R19 | TipKit の教えが UI テストのタップを塞ぐ | 中 | 写真の手順の入口で `Tips.hideAllTipsForTesting()`（RF-25） |
| R21 | 昔の帯の手書きの候補に、0:00 付近の本物の手書きが混ざる | 中 | 候補を光らせて見せてから「戻す」、旧帯の高さの中に全体が収まる線だけ、戻さない操作も選べる |
| R22 | 3D の動き（120 Hz・こまの落ち）が古い iPad で重い | 中 | 写しを回す（紙を描き直さない）、写しとカードは 2 回目のタップを待つ間に先に作り、閉じる時はスナップショットを回す（RP-2 で 80 回とも 0〜1 こま【事実】）、動きを減らす時は溶け合い。120 Hz は確かめ表の行 9・22 |
| R23 | 新しいページ id が凍結の KitChecks の名前の例とぶつかる（第 1 版の `wb-`・`db-`） | 高（第 1 版のままなら G8 で凍結のテストが落ちる） | `wa-`・`da-` にした（0r-48）。S0 の (h) で凍結の一覧を grep して 0 件を確かめる |
| R24 | 立体の値が横つなぎの窓の紙に届かない（紙の中身の型に足すと、窓は layout だけから紙を作るので消える） | 高 | `ReliefStyle` を日・予定の鍵で持ち `PaperView.relief` で運ぶ（§2.1）。`ReliefPaperTests` の窓の 2 ページ目（RF-30） |
| R25 | ほかのページの日の表 `ReliefDayIndex` が古いまま（届いたページ・消えたページ）で、厚みが実際と違う。初めの作りが重い | 中 | 保存した表を読み、保存・届いた・消えた時に 1 ページ分を直す。表が無い・形が古い時だけ全部を裏で作る（シミュレータで普通の量 11.4〜12.9 秒・多い量 71.9〜74.8 秒【事実】）。出来るまではほかのページの点を出さない（§0.1 に書いた）。`ReliefDayIndexTests` |
| R26 | 凍結の `ZoomFitWiringTests` がキャンバスの呼び出しの最後を数える（第 2 版の R8-1 の形では落ちる） | 高（第 2 版のままなら） | R8-1 は宣言だけ、値は `.withRelief(…)`（§2.1・§5.2 の 21・0r-66）。`ReliefWiringTests`・RF-49 |
| R27 | 時間帯の違う 2 台で、`ec-` の回の日が違って余白が結ばれない | 低（【未確認】） | 回の日は予定の時間帯で読む。結ばれない時も手書きは消えず、結び先の無い手書きに出る。本人の表の行 11・13 は同じ時間帯の 2 台（§12.1） |
| R28 | 1.7 の G の配線（`withItems` ほか）が V までに替わり、1.8 の `withRelief` の置き場がずれる | 中 | 第 3 版の直しで cd4c72c と照らし、`withRelief` を `withEvents` と `withItems` の間に置く形にした（1.7 のファイルを替えない。0r-66）。S0 の (a)・(b)・(g) で 1.7 の V の木でもう一度（第 4 版） |
| R29 | 見出しの窓の認識器が、ほかの見出しのボタン（「今日」など）のタップを呑む | 低 | `shouldReceive` は日付の枠の中だけ、呑むのは擦りを認めた同じ触れの 1 回だけ（新しい触れの始まりで印が消える。L289。`HeaderSwipeUpTests`・RF-37〜RF-39・§5.5 の 6） |
| R30 | くるりを先に作る仕事（18〜88 ms）の間に主の流れが止まり、2 回目のタップの `onTap` が遅れて届いて、カードとその日のページの両方が動く | 中 | 2 回目かどうかは `UITouch` の時刻で決める（`secondTapWithin`。§3.4・L289）。`FlipPrebuildTests`・RF-44、D1 の手元の通しの 2 回叩く 10 回（§8.1 の 13） |

---

## 11. 決めどころ（0r-n）

| # | 決めどころ | 既定 | 理由 |
| --- | --- | --- | --- |
| 0r-1 | 枝と 1.7 との順 | `r18` ← 1.7 の V のタグ。1.7 の D5 の後に main を `--no-ff` の merge で取り込む。提出は 1.7 が READY_FOR_SALE の後 | 0p-1。履歴を書き替えない。審査は 1 つずつ |
| 0r-2 | 読み直し | 第 1 版は前倒しの下書き、第 2 版は見直しの直し（C17 の第 2 版と照らした）、第 3 版で (b)・(e)・(f)・(h)（0r-70）。第 4 版は 1.7 の V の前にリードの決め L293・L295 と見直しの字を入れた（§17）。S0 で 1.7 の V の木と C17 で (a)・(c)・(d)・(g) をし、(b)・(e)・(h) をもう一度して S0 の版（第 5 版の見込み）。それまで 1.8 の D0 と CI を使う作りは始めない（RP と、役 K・G・Z・P・F・D・M ほかの手元の前倒しだけ。L288 の 14・L293 の 9・L295 の 10） | 本人 12/22「ガンガン進めて」。1.7 の名前と行が決まっていない |
| 0r-3 | 範囲 | D78 §8・§9 の全部（板・くるり・カード・色・終日の欄・余白・集める・地図・工夫 11・読み上げ） | 本人の 12/20 の言葉と答え |
| 0r-4 | お尋ね | 1 ア（見出しのタップはその日のページ、上へ擦るとカード）、2 ア（月の予定は日のカード＋光る）。**本人 2026-12-22 10:13「お勧めで」で決まり**（第 3 版）。替える時は §8.5 | D78 §14 のおすすめ。本人の答え |
| 0r-5 | 当たり | 予定 ＞ 項目（1.7 の `ItemHit.target`）＞ 日付の字の枠 ＞ 日の板 ＞ 紙。月・年の予定と「+n件」は日の板の行き先（0r-51）。`tapTarget` を中で呼び、`HitTarget` に case を足さない | 凍結の `CalendarRootScreenTests` |
| 0r-6 | 開いたタップの点 | 消す（予定・日にも広げる）。`leavesPage` は替えず、外側の 1.7 の `ItemHit.leavesPage`（項目だけ）→ `withRelief` の `ReliefTap.leavesPage`（立体の行き先だけ）→ 今の `leavesPage` の順に（第 3 版の直し。0r-66） | 0p-4。凍結のテストが `leavesPage` の答えを縛る【事実】 |
| 0r-7 | Pencil の後の指 | Pencil が触れている間と離して 0.5 秒は、カードを開くタップを受けない（日付でその日のページへ行くタップは今どおり）。窓の見張りで受け、キャンバスの行を増やさない。同じ Snapshot をタップ（`withRelief` の `onTap`）と点の答えに（0r-53） | D78 §2.4 の 4。行き先を替えるのはカードだけにして、今のふるまいの替わりを小さく |
| 0r-8 | 止めて上への数 | 0.25 秒・上へ 10 pt で始まり・縦 ≧ 横 × 1.5・44 pt か 22 pt＋500 pt/s。0.25 秒より前の失敗は 6 pt、後の下・横の失敗は 10 pt（別の数。0r-65）（仮。確かめ表の行 2・3 で決める。RP-1 で pan の始まりが今と同じ【事実】） | 0p-5。読みながら置いた指を奪わない |
| 0r-9 | 止めて上への作り | 凍結のキャンバスに子のクラスの認識器を 1 つ（R8）。pan はその失敗を待つ（子のクラスの答え）。見出しはキャンバスの外の別の認識器（窓に UIKit の 1 つ。0r-62） | 1.5 の前例（`EventPress`）。見出しは紙でない |
| 0r-10 | くるり | 600 ms・470 ms、m34 = −1/1800、写しを回す、くぼみ、iPhone だけ触覚、動きを減らす時は 0.18 秒の溶け合い | 見本 v2（本人「良いですね」） |
| 0r-11 | カードの大きさと閉じ方・送り方 | D78 §8.2・§2.7 の数（仮の数は確かめ表の行 3）。見出しに ‹ › のボタンも | 見本 v2。読み上げ・UI テストはボタンで |
| 0r-12 | カードの中の巻き | UIKit の `CardScrollView`。余白で始まった 1 本の指は書く（オン）、ほかは巻く。余白で始まった触れに 2 本目が触れたら start4（0r-64） | SwiftUI の巻きでは指の本数と始まりで分けられない |
| 0r-13 | 日のカードの中身 | 予定 → ほかのページに書いたこと → 写真 → 書類 → 札 → 結び先の無い手書き → 余白 →「この日のページへ」 | D78 §8.3 |
| 0r-14 | 予定のカードの事実 | 開いた時に 1 件だけ `EventCardFacts` を読む。`EventFacts` は替えない | 凍結のテストが memberwise で作る【事実】 |
| 0r-15 | 地図 | 静止画と「マップで開く」だけ。座標が無ければ開いた時に座標にし、答えの覚えはメモリだけ。通信の失敗の時だけ、開き直した時か通信が戻った時に聞き直す（1 回の開きで 4 回まで） | 0p-21。通信と手間を小さく、保存しない |
| 0r-16 | カードの項目 | 見る・開くだけ、並びは紙の位置の順、札の字の直しは 1.7 の入口を通す | 0p-22・K-3 |
| 0r-17 | 年の板の描き方 | 色ごとにまとめて細い形で塗る（0r-58）、ぼかし無し。1 ページ 16 ms の関門は保つ。RP-3 で横つなぎの 8 ms を年・月で越えたので形を替えた（L288 の 2） | 365 日を 1 回で描く。RP-3 |
| 0r-18 | 厚みの段 | 1 つの式（0r-49）。月・年は日の点（ほかのページも `ReliefDayIndex` で）、週・日は予定の点 | D78 §8.1。第 1 版の「そのページの中身だけ」は、本人向けの言葉と確かめ表に合わなかった（第 2 版）。速さは `Caches` の日の表で守る（ファイルを開かない） |
| 0r-19 | 年と週・日のまとめ | 今の EventKit のループで残し、画面が `ReliefStyle` に日・予定の鍵で入れる（紙の中身の型に足さない。第 2 版。問い合わせを増やさない）。`LayoutEvent` は替えない | D78 §10.2 |
| 0r-20 | 色合い | D78 §9.1 の表。立体オンの時だけ。`PaperPalette` は替えない | テストの守り |
| 0r-21 | 予定の色 | 面 12%・過ぎた 6%、4.5:1（コントラストを上げる時 7:1 と 1 pt の縁）。満たせなければ字を暗く | 読める事が先 |
| 0r-22 | 既定の絵 | 描く部品の既定の引数は今の絵、`PaperView.init` で設定を読まない、値は画面とキャンバスの新しい引数から | 凍結の画素のテスト（`PaperViewTests` はアプリの中で走る） |
| 0r-23 | 写真の手順 | `--screenshot-relief` が無い時は off ＝ 1.7 の絵（立体なし・今の色・終日の欄の書ける行なし）。J-4・Duo・前の版の写真は引数を替えない | 回帰の基準をそのまま使う |
| 0r-24 | 設定 | 「立体のマス」既定オン、`relief.enabled`。オフでもカード・終日の欄・余白は使える | 0p-23。本人の「平らが好きな方」への道 |
| 0r-25 | 集める | 日のカードは年・月・週の列・日・帯・カードの余白から（開いたページは「ほかのページ」に入れず、年・月から開いた時だけ「このページ」として先頭に）、予定のカードは ±30 分・箱 +8 lu（形 C。第 3 版、L288 の 5）。開いた時だけ、`InkSnapshot` で、読むだけ | 本人の答え (3)・0p-27。RP-6 で誤り C 106・A 166・B 188、店の写真の週はどれも 0【事実】 |
| 0r-26 | カードの余白 | `dc-`・`ec-`、幅 1,000 lu、伸びる。画面の `PKCanvasView` は 3 枚まで、書けるのは同時に 1 枚 | K-4。D78 の「2 枚まで」は終日の欄を数えていなかった |
| 0r-27 | 予定のカードの余白のマスと鍵 | マス `note:YYYY-MM-DD`（D78 の `note` から替えた）、鍵は、繰り返しの回は系列の外の id（末尾の `/RID=<数字>` を切る）＋ 回の日（予定の時間帯の年月日）の sha256、繰り返しでない予定は外の id だけの sha256 の、頭 32 字（第 3 版。0r-63。直しで 0r-71）、外の id が無ければ端末の id。結び先の無い手書きは `Caches` の作り直せる表で探す。カードの余白・集めた手書きは PDF に出さない | 結び先の無い手書きを日のカードに出すのに日が要る。カードは紙でない |
| 0r-28 | 終日の欄の重なり | 列（`.columns`）→ バー（`.bars`、今の SwiftUI のまま）→ 帯のキャンバス。バーの押しと長押しは帯のキャンバスが受けてバーへ渡す | 書いた字がバーに隠れない（紙の予定と同じ順。リードの決め 2026-12-24）。0p-7 の「バーは SwiftUI のまま」は、絵と読み上げに残る。凍結の `AllDayBandMenuTests` は替えずに通る |
| 0r-29 | 帯のキャンバス | 新しい `AllDayInkCanvas`（凍結の台帳・合成・スナップショットを使う）。凍結の `InkCanvasView` を 2 つ目に使わない | 追随の入力で凍結の行が増える |
| 0r-30 | 帯の道具 | ペン・マーカー・消しゴム・投げなわ・↶。予定ツールで終日予定を作るのは 1.11 | 範囲を小さく |
| 0r-31 | 昔の帯の手書き | 帯が紙にあった日（2026-10-12〜10-15）に書いた線だけを候補に見せて「戻す」、新しい id（元の id から作る。0r-87）の写し → 帯の保存 → 元に墓標。入口は帯の中の行（閉じたら出さない）と設定の行（候補がある時だけ） | K-2・P-7 |
| 0r-32 | 終日の欄の落とし所 | 遅れたら 1.8.1（`ReliefFeatures.bandInk = false`）。`SpanGuard` の新しい形は 1.8 で入れたまま | 0p-26。立体を待たせない、凍結を 2 回替えない |
| 0r-33 | 凍結の付け替え | `InkCanvasView.swift`（R8-1〜R8-10）と `SpanGuard.swift`（G8-1〜G8-3）を 1 回ずつ。手順は C15 §4.5 | 0p-10・D78 §11.1 |
| 0r-34 | `SpanName` | `wa-`・`da-` の前置を足す（帯の窓）。`dc-`・`ec-` は窓を作らないので足さない | 窓の名前の守りを広げすぎない |
| 0r-35 | 帯のバーの読み上げ | 名前は凍結のまま「題名（予定を編集）」、活性化は編集、操作「この予定の中身」でカード（RP-9 で合う。主の道のまま。L288 の 8） | 名前と行き先をそろえる。凍結のテスト |
| 0r-36 | 日の要素 | 新しいファイル、`eventSpoken` に `day:` で混ぜる。予定の要素は替えない | 凍結のキャンバスの合図、凍結のテスト 3 本 |
| 0r-37 | 工夫 | D78 §8.6 の 11。余力の物は入れたら版を上げる | 本人の「リッチな気分」「悦に浸れる」 |
| 0r-38 | 教え | TipKit、一度だけ。写真の手順と UI テストでは出さない | UI テストのタップを塞がない |
| 0r-39 | 120 Hz | `CADisableMinimumFrameDurationOnPhone: true` を D0 で `project.yml` の `info.properties` に足す（第 3 版。0r-61） | D78 §10.2。RP-4 は手元で答えが出ない |
| 0r-40 | 写真 | 新しい写真 29（第 6 版で 28 から。ダーク 3 と、立体オンの J-4 の 1 枚を含む）。読みは §6.5 の見る所の表。店の写真は立体で撮り直す | 確認ページと次の版の基準。本人の「Apple のアプリに相応しい見栄え」を店でも |
| 0r-41 | UI テストの触り方 | 押す・ボタン・読むだけ。止めて上へ・払う・擦るは入れない | V に揺れる触り方を入れない（1.6 の 0m-17・1.6.1 の 0n-16 の形） |
| 0r-42 | ビルドの番号 | 1.7 のビルドより大きい（下限は S0 で） | 前の版の番号を拒む道具の守り |
| 0r-43 | アプリの文 | 新しいキー約 60、`L.text` は新しいファイルで呼ぶ | lint L-8 |
| 0r-44 | 落とし所の定数 | `ReliefFeatures`（止めて上へ・終日の欄・余白・地図・集める）。偽にしたら版を上げる | 1.5 の `EventFeatures` の形 |
| 0r-45 | 確かめ表 | 22 行（iPad 12・iPhone 10。第 2 版で滑らかさ（行 9）・予定のカードの余白の 2 台（行 13）・iPhone の年（行 16）を、第 3 版で Pencil で見出しが開かない（行 20）・年の送りの滑らかさ（行 21）・iPhone のくるりと電池（行 22）を足した）、見出しは 1.6 と同じ 5 列、行 11 は iPhone を 1.7 のまま始める | 道具の `TABLE_ROWS = 22`。「もう 1 台での出方」を表で見る（1.6 の形） |
| 0r-46 | 新機能の文の K-8 の句 | 入れる | 新しいページ（終日の欄・余白）が 1.7 までの端末で見えない |
| 0r-47 | プライバシーポリシー | 地図の 1 行（日英）。規約は替えない見込み | 0p-31 の 4。収集は替わらない |
| 0r-48 | 終日の欄のページ id（第 2 版） | 週 `wa-YYYY-MM-DD`・日 `da-YYYY-MM-DD`（第 1 版の `wb-`・`db-` をやめた）。凍結の `SpanInkChecks` とその正規表現は替えず、新しい形は新しい `CardPageChecks` で見る。G8 は `SpanGuard.swift` の 1 回のまま | 凍結の KitChecks が `wb-2026-11-02`・`db-2026-11-02` を「書く形でない」と決めている。凍結のテストを直さない（見直しの must 1。案 (b)） |
| 0r-49 | 段の式と日の点（第 2 版） | `ReliefLevel.of(score:)` 1 つ（0 / ＜1 / ＜2.5 / それ以上）。月・年は日の点（予定 0.5・手書きのある所 1・項目 0.5、ほかのページも `ReliefDayIndex` で）、週・日は予定の点（少なくとも 1 段） | 2 つの式と「そのページだけ」では、本人向けの言葉と確かめ表の「書くと厚くなる」が本当にならない（must 6・7） |
| 0r-50 | 立体の値の運び方（第 2 版） | `ReliefStyle`（日・予定の鍵の表）を `PaperView.relief` で。紙の中身の型に足さない | 横つなぎの窓は layout だけから紙を作る（must 2。C17 の `PaperItemsBoard` と同じ形） |
| 0r-51 | 月・年の予定と「+n件」（第 2 版） | `.daySlab(day, pressed:)` → 日のカード。またぐ棒は点の下の日。点の答えは立体の行き先だけ `ReliefTap.leavesPage`、ほかは 1.7 → 今の関数 | 凍結の `CalendarRootScreenTests` の関数の答えは替えない（must 4） |
| 0r-52 | 暗い時の机（第 2 版） | 立体オンの時だけ暗い時 #1c1c1b（R8-10）。オフ・PDF・凍結のテストは #ecebe6 のまま | 「机・幕・見出しの帯だけ暗く」と「机は替えない」の食い違い（must 5。案 (a)） |
| 0r-53 | Pencil と止めた指（第 2 版） | 開くタップ: Pencil の後 0.5 秒・0.25 秒以上止めた指は `.quiet`。同じ Snapshot をタップ（第 3 版で `withRelief` の `onTap`。0r-66）と点の答えに。止めて上へ: Pencil の間と後 1.5 秒は始めない | 書く手の邪魔をしない、開かないのに点が消えるのを防ぐ |
| 0r-54 | 1 つの表・1 本の並び（第 2 版） | 動きは `MotionPlan` 1 つ、↶ ↷ は `SurfaceUndoOrder` 1 本 | 数を散らさない、面をまたいだ ↶ の順 |
| 0r-55 | 小さい画面の日付（第 2 版） | 月は 44 pt の日付の当たり、年は中身のある日のマス全体が板、カードの見出しに「この日のページへ」 | 押しやすさと、iPhone の年でもその日のページへ行ける道 |
| 0r-56 | くるりの写しとカードを先に作る（第 3 版。直しで L289） | 指が板の上で離れた時に写しの絵とカードの面を作り始め、2 回目のタップを待つ間に作り終える。2 回目かどうかは `UITouch` の時刻（`secondTapWithin` 0.3 秒、仮）で決め、2 回目なら捨てる。日のページは作ってから回す。止めて上へは浮いた時に作り始める。閉じる時はカードを描き直さずスナップショットを回す（§3.4） | RP-2: 叩いた時に作る形は 1 回 6 こま、先に作る形は 80 回とも 0〜1 こま【事実】。先に作る仕事は主の流れを 88 ms まで止める【事実】。L288 の 1・L289 |
| 0r-57 | ほかのページの日の表（第 3 版） | `Caches` に保存した表を起動で読み、ページの保存・届いた・消えた時にそのページだけ直す。表が無い・形が古い時だけ全部を裏で作り、出来るまでほかのページの点を出さない（§3.12） | RP-3: 全部読むと 11.4〜12.9 秒、保存した表と差分は 0.14〜0.26 秒【事実】。L288 の 2 |
| 0r-58 | 板の塗り方（第 3 版） | 細い形（側面は面の下の帯だけ、角は円、1 画素より細い縁は描かない）。年・月・週・日とも（§3.12） | RP-3: 年 5.3〜5.7・月 7.0〜7.6・週 6.7〜7.2 ms【事実】。L288 の 2 |
| 0r-59 | 月の厚み（第 3 版） | 3 / 4.5 / 6 lu（第 2 版に数が無かった。§3.12） | RP-3 で描いた数。L288 の 2 |
| 0r-60 | 速さの関門（第 3 版。直しで L289） | iPhone・一覧の倍率・1 ページの道で、30 回の中央値 16 ms 以下を関門に（p95・最大は記録）。iPad 13 の一覧と、iPad の横つなぎの窓の 1 ページ 8 ms は【見込み】で、R5 と本人の表の行 9・21。読む倍率の窓（iPhone の年 30〜46 ms、iPad の年 48〜72 ms）は R5 に | シミュレータの iPad は細い形でも 12.1〜17.5 ms で、実機は速い見込み【推定】。L288 の 2 |
| 0r-61 | 120 Hz の鍵（第 3 版） | `CADisableMinimumFrameDurationOnPhone: true` を D0 で足す。電池は【推定】で本人の表の行 22（§3.4） | RP-4 はシミュレータが 60 Hz で答えが出ない。L288 の 3 |
| 0r-62 | 見出しを上へ擦る形（第 3 版） | UIKit の認識器を窓に 1 つ、iOS 17〜27 で 1 つの道。`canBePrevented(by:)` は偽・同時に認める・擦りを認めた同じ触れのボタンのタップを 1 回だけ呑む（時計で決めない。L289）・`shouldReceive` は見出しの日付の枠だけ・`allowedTouchTypes` は `[.direct, .indirectPointer]`・認める前に下か横へ 10 pt と 2 本目で失敗。Representable の道は作らない。本人の表の行 20（§3.3） | RP-5: 作ったままの形は擦り 0、この形（0.5 秒の時計で呑む）は擦り 10・呑む 10【事実】。触れに結ぶ形と iOS 17〜26 は回していない【未確認】。L288 の 4・L289 |
| 0r-63 | `ec-` の鍵（第 3 版。直しで L289） | 繰り返しの回は系列の外の id（末尾の `/RID=<数字>` だけを 1 回切る）＋ 回の日（予定の時間帯の年月日。終日と浮動は端末の時間帯）。繰り返しでない予定は外の id だけ（0r-71）。保存の後に作る。限り: 同じ系列の同じ日の 2 回は区別しない（1 枚にまとまる）、時間帯の違う 2 台は【未確認】（§3.10） | RP-8: 第 2 版の鍵は「この回だけ」と全体の移動で替わった【事実】。L288 の 7 |
| 0r-64 | カードの余白の 2 本目の指（第 3 版。直しで L289） | start4（2 本目の指が触れた時、余白の認識器を全部切って戻し、線を捨てる。2 本の動きで巻く）と守り（認識器が見つからない時は今の形、記録 1 回）。start5 は 4 台で 6/6 を測るまで既定にしない。`drawingGestureRecognizer` だけでは足りない（§3.5） | RP-10: start4 は 4 台・start5 は 3 台で 6/6、ほかの形は中と外にまたがる 2 本が 0/5【事実】。L288 の 9・L289 |
| 0r-65 | 0.25 秒より前の失敗の距離（第 3 版） | 6 pt（`earlyFailDistance`）。0.25 秒の後の下・横の 10 pt と別の数（§3.3） | RP-1: pan の待ち 16.6 → 0 ms、1 つの数にすると止めてから上が壊れた【事実】。L288 の 11 |
| 0r-66 | キャンバスへのつなぎ（第 3 版） | R8-1 のプロパティは宣言だけ。値と `tapLeavesPage`・`onTap`・`eventSpoken`・`makeEventElements` の包みは `Views/ReliefCanvas.swift` の `withRelief(_:)` で、`.withEvents(…)` と `.withItems(itemCanvas)` の間（§2.1。第 3 版の直しで `.withItems` の後から替えた） | 凍結の `ZoomFitWiringTests` が呼び出しの最後を数える【事実】。1.7 の `ItemWiringTests` が `.withItems(itemCanvas) .id(…)` の並びを読む【事実: cd4c72c】。1.5 の `withEvents`、1.7 の `withItems` と同じ形。**リードの決定**（L293 の 1）。第 5 版: `PaperItemCanvas.swift` は `DayAccessibility.onPaper` へ渡す 2 行だけ足した |
| 0r-67 | 1.7 の形に合わせた所（第 3 版。§1.1 の (b)） | `ReliefTap.target` は `placed: [ItemHit.Placed]` と予定の側の `event` を受ける。予定の板と今の線は 1.7 の予定の層 `PaperEventsLayer` で、日の板は紙で描く。選んでいる間は立体の行き先を出さない。第 3 版の直しで、`withRelief` は 1.7 の合成の外側でなく内側（`withItems` が項目と項目の選びを先に受け、項目でないタップを `withRelief` へ渡す。1.7 のファイルは替えない） | 1.7 のコード（2523a11・c963681・cd4c72c）。約束 1〜10 は替わっていない。**リードの決定**（L293 の 1）。第 5 版: 読み上げの要素の入れ物だけ、キャンバスでなく透明なビューにした（2 行。1.7 の字は替えない） |
| 0r-68 | `DayContents` に新しいページ（第 3 版） | 1.8 が `holdsInk` に `wa-`・`da-`・`dc-`・`ec-` を新しい行で足す（今の 4 種は替えない）。テストは新しいファイル `DayContentsReliefTests`（1.7 の `DayContentsTests` は凍結になるので替えない）。S0 の (g) で 1.7 のテストが新しい形を「数えない」と留めていない事を見る | 数え方を 1 つに（約束 6・§3.8）。1.7 の `DayContents` は今の 4 種だけを数える【事実: 2523a11】。**リードの決定**（L293 の 1。K の caa62c1 で済み） |
| 0r-69 | 手元の試しの記録の置き場（第 3 版） | 記録は手元の scratchpad の `r18rp/a`・`r18rp/b` と控え。契約には数と、その組のフォルダからの相対のファイル名だけを書く（repo に入れない） | 公開の repo に手元のパスと大きな記録を入れない |
| 0r-71 | 繰り返しでない予定の `ec-` の鍵（第 3 版の直し） | 日を足さず、外の id だけの sha256 の頭 32 字。繰り返しの回（`hasRecurrenceRules` か `isDetached`）だけ回の日を足す。繰り返しの有無を替えた時は結び先の無い手書きへ（§3.10） | 第 3 版の式では単発・終日の予定を日をまたいで動かすと余白が離れた（§1.4 の「予定を動かしても付いて来る」に合わない）。RP-8 の試しの鍵の形【事実: `b/out/rp8/rekey.py`】。L288 の 7 の「回の年月日」を繰り返しの回の事と読んだ。**リードの決定**（L293 の 1。この読みで確かめた） |
| 0r-72 | 広げた箱が重なる所の手書き（第 3 版の直し） | 形 C のまま、広げた箱が重なる所の線は両方の予定に結ぶ（§3.9） | 見直しの「横に近い方だけ」は数え直しで誤りが増えた（S3 で 55 → 65）【事実】。**リードの決定**（L293 の 1） |
| 0r-70 | 読み直しの分け方（第 3 版。第 4 版で直した） | 1.7 の V を待たずにできる (b)・(e)・(f)・(h) を第 3 版で、(a)・(c)・(d)・(g) を S0 で S0 の版に（第 3 版の「第 4 版」）。S0 の関門は「(a)〜(h) が全部済み、記録にある」（第 4 版で「(a)〜(f)」から直した。C9） | L288 の 12・L293 の 2 |
| 0r-73 | 閲覧専用と「指でも書く」の止めて上へ（第 4 版） | 画面（`ReliefCanvasWiring`）が `.off` を渡す。凍結のキャンバスは閲覧専用を見ない（R8-5 は 2 回目に替えない）。F の `ReliefWiringTests` が縛る（RF-62）。Z の `ReliefLiftTests` の閲覧専用でもオンの行は、キャンバスだけの答えとして残す | 凍結のファイルの付け替えは 1 回だけ。L295 の 5 |
| 0r-74 | 押しの時間（第 4 版） | 1.5 の `EventPress.duration`（0.5 秒）。タイマーのほかに触れの時刻でも見る。2 つのタイマーは触れの時刻から数える（§3.3） | 長押しと同じ数で、始まるのはいつも 1 つ。主の流れが遅れてもタイマーの遅れで 2 つ始まらない。L295 の 6 |
| 0r-75 | 離した時の速さ（第 4 版） | 最後の動きの速さ。0.5 pt 未満の離しで測り直さない、0.05 秒より長く止まってからの離しは 0（`liftOffStill`・`restBeforeLift`。【仮】） | UIKit が最後の点を数 ms 後にもう一度渡す【推定: 見直しの直しの役の読み】。本人の表の行 2・3 と D1 の手元の通しの 15 で見る。L295 の 7 |
| 0r-76 | `SpanName` を広げた事の答えの替わり（第 4 版） | 凍結の行の答えが `wa-`・`da-` の窓の形の名前だけで替わる事を受け入れる。守りは `CardPageChecks` と span-compat（§5.1） | そういう名前は保存させないので、届く道は無い【推定】。ほかの名前の答えは 0 件替わる【事実】。L295 の 3 |
| 0r-77 | 新しい形の日の字（第 4 版） | `wa-`・`da-`・`dc-` はある日をちょうど `YYYY-MM-DD` で書いた物だけ。年 0000 は記録だけ（`CardPageKey` が作らない。届かない【推定】） | 13 バイトの別の書き方を書く形にしない（KitChecks の 5 行）。L295 の 4 |
| 0r-78 | 週の始まりの形と数（第 4 版。K-11） | 日の点・カード・集める・読み上げの数は今の週の始まりの形のページだけ（`ReliefDayTable`）。1.7 の `DayContents` は替えない（§3.12） | 見えないページの手書きを数えない。1.7 は 1.7 の後に凍結のつもり。L293 の 4 |
| 0r-79 | K の仮の数（第 4 版） | 縁 30%・過ぎた 15%、閉じる後半のばね 0.25 秒（直し 3）・送る 0.35 秒・光る 0.8 秒・沈む 0.08 秒と 0.985 倍、座標と場所の字の両方で 1.5、帯が伸びる 12 pt。`secondTapWithin` 0.3 秒（どれも【仮】） | D1 の写真と本人の表で決める。`secondTapWithin` は D1 の手元の通しの 13 で測る。L293 の 3・7 |
| 0r-80 | 日の表の起動の時の読み直し（第 4 版） | 表を書いた時刻より `updatedAt` が新しいページを読み直す。全部のページは開かない。形は D と K が決め、まとめの時にリードへ（§3.12・§12.1 の 27） | 保存と表の書き込みの間に落ちた時の古い表。L293 の 5 |
| 0r-81 | 役どうしで使う型の置き場（第 4 版） | `ReliefLiftMode`・`ReliefSlab`・`ReliefLiftEvent` は `Ink/ReliefLift.swift`（Z）。`ReliefStyle`・`PaperView.relief` は P が Z から引き取る（名前 `relief` は替えない。`eventRelief`・`yearSummaries` は既定値つきで後ろに）。F は R8-1 の 4 つを `withRelief` の中だけで入れる | 凍結のキャンバスが型を読む。Z のテストが `ReliefStyle()` を呼ぶ。RF-49。L295 の 9 |
| 0r-82 | `pageLabel` の言葉（第 4 版） | 1.8 の D2 で役 X（KitStrings の鍵と `PageLabelTests`。X で済み、13fe939・cb911bc）。K は替えない | 新しい言葉は鍵を通す（§7）。L293 の 8 |
| 0r-83 | 手元の前倒し（第 4 版） | 1.7 の V の前に、`r18-w-int1` の上で役 P・F・D・M（その後 B・Y・S、最後 U）を手元で作る。push・CI なし。確かめは固定の 39 クラスほか（§8.1） | 本人 12/22「ガンガン進めて」。L293 の 9・L295 の 10 |
| 0r-84 | 役の間の継ぎ目（第 4 版） | F のカードの枠と D・M のカード、M の ↶ と F の `SurfaceUndoOrder` の形は、手元の作りで役が決め、まとめの時にリードが記録に書く（§2.1 の頭） | 形を先に決めるより、作った形を見て決める方が直しが少ない【推定】 |
| 0r-85 | くるりのまわりの細かい動き（第 4 版の直し 3。【仮】） | 作る: 側面・陰・走る光・書いた後の弾み・数の転がり・一度の教え。作らない: 下のページの下がり（0.985）・開くばね 0.55・手書きの再生。数は `MotionPlan` に（§3.4）。↶ ↷ の場所と傾き 40° も【仮】のまま（L306 の 1） | 本人の表と D1 の写真で決める。重い絵（紙の全体の写し）を増やさず、触れたら消える物だけ |
| 0r-86 | 書いている間の終日の欄の高さ（第 5 版） | 紙か終日の欄に書いている間と、離れて 0.3 秒は、書ける行・バーの段・「戻す」の行を替えない（`WritingHold`。§3.11）。Pencil はいつも、指とポインタは「指でも書く」の時だけ数える | PencilKit は、キャンバスの場所か大きさが替わると書きかけの線を終わらせる【事実】。凍結のキャンバスは替えない（窓の見張りで聞く） |
| 0r-87 | 「戻す」の写しの id（第 5 版） | `band-` ＋ 元の id（長い時は sha256）。消されていれば `band2-`、`band3-`…。元に墓標を付けられない時、写しは消さない（§3.11） | 2 台で別々に押しても、途中でアプリが終わっても、線は 1 本。写しに墓標を付けると、ほかの端末で戻した線も消える |
| 0r-88 | 書いている手の指（終日の欄。第 5 版） | Pencil が触れている間と離れて 0.5 秒の内の指は、バー・列・ダブルタップで何も開かない。バーの長押しのメニューは 1.5 秒（§3.1 の 18a・§3.11） | 紙のカードのタップ（0r-7）・止めて上へと同じ数。手のひらがバーに触れてカードが開くと、書く手の邪魔になる |
| 0r-89 | 閉じているカードの下の紙（第 5 版。【仮】） | 閉じ始めて 0.3 秒までは枠が触れを取り、その後は紙へ（§3.5） | 着く前に書き始めた線を無くさない。0.3 秒は ×・幕の 2 回叩きの 2 回目を紙に渡さないため |
| 0r-90 | 読み上げの要素の入れ物（第 5 版） | どのページもキャンバスの上の透明な `SpokenPaperView`。写真の手順だけ 1.7 のまま（§3.15） | PencilKit がキャンバスの要素を手書きの線で上書きする【事実】。1.7 の後の commit は自分の鏡（`PaperItemSpokenMirror`）を持つので、1.7 の上に移す時に 1 つにする（§18.7） |
| 0r-91 | 線の後の点（「指でも書く」オン。第 6 版。【仮】の数） | 線（10 pt 以上、普通に終わった 1 本の指。紙と終日の欄で始まった物だけ）が離れて 1.0 秒の内のタップは書いた点。何も開かず、点が残る。その点からまた 1.0 秒（§3.2。`ReliefNumbers.fingerLineQuiet`） | 中身のある日に濁点・句点を打つと、カードが開いて点が消えた【事実: 見直し `rev-uici` と役 U の試し。0.5 秒後の点で 4 回とも】。手書きを失う方が、カードが 1 回開かない事より重い |
| 0r-92 | 描く字の濃さ（第 6 版） | 望みの濃さ（0.74・0.92・0.68）を、描いた後の色で 4.5:1（コントラストを上げる時 7:1）に足りるまで上げる。過ぎた予定は面と縁の淡さで見分ける（§3.13） | 写真の画素で 3.83:1 と 4.47:1 だった【事実】 |
| 0r-93 | カードの後から届く点（「指でも書く」オン。第 6 版） | 1.7 の項目のタップと同じ仕組みで、届いた時に消す。カードは待たせない（§3.2） | 日のページで予定を押すたびに、点が紙に残った【事実】。カードを点が届くまで待たせる形は、押してから開くまでが 0.35 秒延びる |

---

## 12. 確かめていないことと出典

### 12.1 未確認（どこで確かめるか）

| # | 確かめていない事 | どこで |
| --- | --- | --- |
| 1 | 1.7 の名前・形・行番号・V の数（第 3 版で作り途中の 1.7 のコード 2523a11・c963681・e4cfd47・3ff52ea と C17 の第 4 版で照らした。G は作り途中、V の数と行はまだ無い） | S0（§1.1 の (a)〜(d)・(g)、(b) はもう一度） |
| 2 | `calendarItemExternalIdentifier`・`occurrenceDate` の性質のうち、端末をまたいで同じか、iCloud のカレンダーと iCloud でない別のアカウントのカレンダーで同じ形か、同期の後で替わるか、**時間帯の違う 2 台で回の日が同じか**（作った直後・保存の後・動かした後・繰り返しの回・この回だけ直した回は RP-8 で手元のローカルのカレンダーで確かめた【事実】） | S0（Apple の文書）・本人の端末（確かめ表の行 11 で 2 台の間の日のカードの余白、行 13 で予定のカードの余白。同じ時間帯の 2 台） |
| 3 | 0.25 秒・44 pt・60 pt・70 pt・90 pt と 0.25 秒より前の 6 pt が手に合うか（紙の飛び 7.7〜22.5 pt と pan の始まりは RP-1 で測った【事実】。iPad 27.2 のすぐ上への 133.3 ms の 1 回は訳が分からないまま【事実】） | 確かめ表の行 2・3 |
| 4 | 年の 365 日の描き直しの実機の時間（シミュレータは RP-3 で測った【事実】。iPad の横つなぎの 8 ms は【見込み】） | 確かめ表の行 9・21 |
| 5 | 地図で App Privacy が替わらないこと（開発者が受け取らない物は「収集」に当たらない【推定】） | S0（Apple の定義） |
| 6 | 120 Hz の鍵で電池が目立って減らないか（鍵は足すと決めた。0r-61。シミュレータは 60 Hz） | 確かめ表の行 22 |
| 7 | 凍結の UI テストの遅れたタップの道（カードが開く）が通しの run で何回出るか | D0 の関門 16（1.5〜1.7 の記録）・D1 の run |
| 8 | 旧帯の高さ（M3a〜M4）の数 | D0 の関門 16（M3a・M4 の契約と記録） |
| 9 | 見出しの窓の認識器（直した形）が iPad 27.3 で合うか（RP-5 は台が止まって回していない）、本物の Pencil で起きないか、触れに結ぶ呑み方（L289。RP-5 は 0.5 秒の時計の形で回した） | D1 の手元の通し（§8.1 の 10）・確かめ表の行 20 |
| 10 | 帯のバーの VoiceOver の本物のダブルタップが編集へ行くか（RP-9 でアプリの中の活性化は合う【事実】、本物の VoiceOver はシミュレータでアプリに届かなかった） | 確かめ表の行 18 の後半（L289）・D1 の手元の通し（実機があれば） |
| 11 | PencilKit 3 枚のメモリが開け閉めを続けて溜まらないか（RP-7 は 10 回で +0.4〜1.3 MB【事実】。シミュレータの数） | D1 の手元の通し（§8.1 の 12） |
| 12 | 新しい保存の名前（UserDefaults 2 つ・TipKit）が今の `PrivacyInfo.xcprivacy` の申告の理由の範囲に入るか | S0（Apple の文書と今の申告） |
| 13 | iOS 17〜25 でのくるりと Liquid Glass の代わり（`.regularMaterial`）の見え方（CI と手元は 27） | 見ない（17〜25 のランタイムが手元に無い。本人の言葉があれば入れて見る）。`#available` の分けを単体テストで。見出しの窓の認識器は 17〜27 で 1 つの道なので分けないが、17〜26 では回していない【未確認】（L289） |
| 15 | 店の写真の撮り直しの時間と、Connect の写真の入れ替えの道具（`photos18`）の今の形（1.7 は `photos17` を持たない【事実: C17 §8.4】） | T0a |
| 16 | 凍結の一覧に `"wa-`・`"da-`・`"dc-`・`"ec-` の字が無い事（第 3 版で 4 つの木とも 0 件【事実】） | S0 の (h)（1.7 の V の木でもう一度） |
| 17 | `ReliefDayIndex` の初めの作りの実機の時間（シミュレータは普通の量 11.4〜12.9 秒【事実】） | D1 の手元の通し・確かめ表の行 11（1.8 を入れた後の初めの起動） |
| 18 | 本物の Pencil のダブルタップ・握りが 3 枚の面で同じ道具を替えるか（RP-11 は delegate を手で呼んだ。握りの設定を替えた回は iPad 27.2 だけ） | 確かめ表の行 3・5・6（Pencil で書く行）。× は書き添えで |
| 19 | 1.7 の `ItemWiringTests` が `tapLeavesPage:` の閉包の字をどのファイルでどう読むか（G は作り途中。c963681 では項目の答えは `withItems` が包む） | S0 の (g)（C17 §5.4 は `contains` で読む約束） |
| 20 | `AllDayBand.heightCap` を読む Kit のテスト（`AllDayBandTests.swift:221`）のほかに、帯の高さの式を留めるテストが無いか | S0 の grep |
| 21 | start4（既定。4 台で 6/6）が実機で合うか、守りの記録が実機で出ないか。start5 は iPad 27.3 で回していないので既定にしない（測れたら記録に書くだけ。L289） | D1 の手元の通し（§8.1 の 11）・確かめ表の行 13 |
| 22 | 1.7 の `DayContentsTests`（凍結になる）が、今の 4 種より外のページを「数えない」と留めていないか（c963681 の時点では新しい形の字は Tests に 0 件【事実: (h) の grep】） | S0 の (g) |
| 23 | 1.7 の G の配線（`withItems`・`PaperItemRouting`）の V での形と、`withRelief` の包み方が合うか（第 3 版の直しで cd4c72c と照らし、`withEvents` と `withItems` の間に置く形にした） | S0 の (a)・(b)・(g) |
| 24 | 繰り返しでない予定の鍵（日を足さない）で、iCloud のカレンダーの予定を別の日へ動かした時も鍵が替わらないか（RP-8 はローカルのカレンダー） | S0（Apple の文書）・D1 の手元の通し（ローカルのカレンダー） |
| 25 | `secondTapWithin`（0.3 秒）が凍結のダブルタップの待ちと合うか | D1 の手元の通し（§8.1 の 13。2 回叩く 10 回） |
| 26 | 広げた箱が重なる所を両方に結ぶ形が人の書き方に合うか（RP-6 の置き方は仮の数） | 確かめ表の行 5（そばの手書き）・後の版 |
| 27 | （第 4 版）日の表の起動の時の読み直し（L293 の 5）の道: 今の `ReliefDayTable` は書いた時刻を持たず、`InkPageStore` はページ id の一覧（`allPageIds()`）だけで、`updatedAt` をファイルを全部開かずに読む道が無い【事実: `r18-w-int1` 6ae6451】。ファイルの日時の API は使わない決まり（§3.12）。D と K がどの形で作るか | 役 D の手元の作り（まとめ `r18-w-int2` の時にリードが記録に書き、次の版で §2.1 に） |
| 28 | （第 4 版）役 Z の MZ-01〜MZ-27 を D1c の `m1-expected.tsv` に入れるか（R8 の行の変異。手元では 27 本とも落ちた） | リードが D1c の前に決める |
| 29 | （第 4 版）`liftOffStill` 0.5 pt・`restBeforeLift` 0.05 秒（【仮】）で、実機の速く払う指が裏返り、止めてから離す指が座るか | D1 の手元の通し（§8.1 の 15）・本人の表の行 2・3 |
| 30 | （第 4 版）`makeUIView` の R8-2・R8-10 の行（単体テストでは縛れない）で、最初の絵が立体と暗い机になるか | D1 の手元の通し（§8.1 の 14） |
| 31 | （第 4 版）速い道の正規表現（build.yml の `CLASSES=`）に `ReliefLiftTests`・`ReliefDefaultPixelsDeskTests` がまだ無い（D0 の配線で足す。§5.4・§8.1 の D0 の 13） | D0 |
| 32 | （第 4 版の直し 2）変異 RF-47（`project.yml` の `CADisableMinimumFrameDurationOnPhone`）を見る `ReliefWiringTests` の行はまだ無い。`project.yml` の行と一緒に D0 で足す（C） | D0 |
| 33 | （第 4 版の直し 2）浮き・傾き・光・余白の ↶ ↷・お知らせの見え方。手元は単体テストだけで、指で動かした画面は見ていない | D1 の手元の通し・確かめ表の行 2・3・7 |
| 34 | （第 5 版）本物の Pencil で、終日のバーの上に書けて何も開かないか、書いている手の手のひらがバーを開かないか。手元の実際のタッチは指だけで、Pencil は触れの種類を渡す単体テストだけ | 確かめ表の行 5・6 |
| 35 | （第 5 版）本物の VoiceOver で、週・日の予定と項目が読まれるか・日のカードの行の 2 つの操作・送った後のフォーカス。手元は要素の木と単体テストだけ | 確かめ表の行 18（週・日のページを 1 つ足すかは D2 で決める） |
| 36 | （第 5 版）`ReliefFeatures` の 5 つを偽にした作りの画面（字の読みだけで、組んで見ていない） | 偽にする事を決めた時 |
| 37 | （第 5 版）iCloud から届いた予定・手書きの間も、書いている人の下で欄の高さが替わらない事を、本物の 2 台で。手元は、紙に書いている間に終日の欄が伸びる形だけを実際のタッチで見た | 確かめ表の行 11 のそば・D1 の手元の通し |
| 38 | （第 6 版）線の後の点の 1.0 秒が、人の書く速さに合うか（濁点が消えない・書いた後にカードが開かなくて困らない）。手元は合成の指で 0.5 秒後の点だけ | 確かめ表の行 12 |

### 12.2 出典

- 本人の言葉: §1.2（D78 §1.2 の字のまま。12/22 の言葉はこのセッションの本人の発言）。
- 設計: [DESIGN_1_7_1_8.md](DESIGN_1_7_1_8.md) 第 2 版（第 1 版は a386e7c）の §1.3・§2・§3.4・§5・§8・§9・§10・§11・§12・§14〜§17。
- 下調べ（scratchpad の `r17design/`。repo には写さない）: 立体のコードの読み、手の操作の棚卸し（E1〜E14・F1〜F11、ぶつかる所 C1〜C26、確かめ表の行の案 1〜13）、凍結のテストの一覧。立体の見本の調べの控え（工夫の候補 19 と API）。
- コード（0405944）: `Ink/InkCanvasView.swift:191`・:260・:275・:287・:339・:759-830・:910・:941-960・:2202-2209・:2236-2290・:2381・:3751、`Ink/EventPress.swift:220-252`・:327、`Views/CalendarRootScreen.swift:1411`・:1456-1461・:2303-2340・:3335・:4183-4190、`Views/AllDayBandView.swift:27`・:50-55・:214-224・:265-270、`Views/StickyHeaderView.swift:22`、`Paper/PaperView.swift:1-70`・:71-72・:126・:185-260、`Calendar/EventKitService.swift:156-163`・:636-670・:732、`Calendar/EventMoveRules.swift:8`、`Calendar/EventStoreModel.swift:176`、`TegakiKit/Sources/InkModel/SpanGuard.swift:45-80`・:145-160、`TegakiKit/Sources/Layout/SpanName.swift:78-104`、`TegakiKit/Sources/InkModel/BandMigration.swift:1-60`、`TegakiKit/Sources/Layout/AllDayBand.swift:278`、`TegakiKit/Sources/Layout/PageLayout.swift:38`、`TegakiKit/Sources/Layout/DateTap.swift:13`、`TegakiKit/Sources/KitChecks/SpanInkChecks.swift:145-200`、`project.yml:23-24`・:73。
- テスト（0405944）: `Tests/TegakiCalendarTests/CalendarRootScreenTests.swift:77`・:145・:270-330、`AllDayBandMenuTests.swift:1-106`、`PaperSpanTests.swift:731-734`、`InkCanvasViewTests.swift:45-184`・:637-673、`Tests/TegakiCalendarUITests/EventDragUITests.swift:151-180`・:716-780・:1897-1975・:2414-2433・:2505-2508、`YearTapUITests.swift:10-35`・:54-90、`SpanRerunUITests.swift:15-111`。凍結の表 `tools/span/TESTS_*.sha256`、`tools/compat10/DATA_1_1.sha256`（20 行）、build.yml（326,428 B）。
- 第 3 版で読んだ物: [R1_7_CONTRACT.md](R1_7_CONTRACT.md) 第 4 版（ff7e723。§1.6・§2.1・§3.2・§3.13・§4.2・§5.4・§8.4）。1.7 のコード（読んだだけ）: `r17-w-int` 2523a11（`TegakiKit/Sources/InkModel/PaperItem.swift`・`PaperItems.swift`・`DayContents.swift`、`Paper/PaperItemsLayer.swift`・`PaperItemsBoard.swift`・`PaperView.swift`、`Media/MediaStore.swift`・`MediaSync.swift`、`TegakiKit/Tests/InkModelTests/DayContentsTests.swift`、`YearTapUITests.swift:10`・:88）、`r17-w-g` c963681（`Views/ItemHit.swift`・`PaperItemCanvas.swift`・`PaperItemMenu.swift`、`Ink/EventPress.swift:324`、`Views/CalendarRootScreen.swift:1471`・:1489・:1496-1510・:3433・:3459・:3479・:4383・:4515、`Media/MediaStore.swift:733`）、`r17-w-gv` e4cfd47（`Views/ItemAccessibility.swift`・`ItemPreview.swift`・`LabelSheet.swift`）、`r17-w-x` 3ff52ea（文のキー）、`r17-w-s` 96f96e3（`Support/ScreenshotItems.swift`）、`r17-w-d0` 486d175（`TESTS_1_6_1`）。凍結のテスト `ZoomFitWiringTests.swift:244-276`（ff7e723）。手元の試しの記録 `r18rp/a`・`r18rp/b`（§3.17。repo に入れない）。
- docs: [M7_PLAN.md](M7_PLAN.md)（§1.3・§2.1・§4、第 12 版）、[B_DESIGN.md](B_DESIGN.md)（§2.4 の 5〜11）、[R1_5_CONTRACT.md](R1_5_CONTRACT.md)（§4.5・§8）、[R1_6_CONTRACT.md](R1_6_CONTRACT.md)、[R1_6_1_CONTRACT.md](R1_6_1_CONTRACT.md)（§5〜§9 の形）。

---

## 13. 記録

| 版 | 日時 | だれ | 替えたこと |
| --- | --- | --- | --- |
| 第 1 版 | 2026-12-22 08 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r17-plan` の作業の木、手元だけ。push しない。1.7 の契約と並べて書いた） | 初めの形（前倒しの下書き）。D78 の 1.8 の分（§2 の R0〜R8、§3.4、§5、§8〜§12、§14〜§17）と本人の言葉から §0〜§13。D78 から替えた・足した所: `leavesPage`・`tapTarget` は凍結のテストが答えを縛るので替えず、新しい `ReliefTap` を閉包から呼ぶ（§5.2 の 1・2）。帯のバーの読み上げの活性化は編集のまま（凍結の名前に合わせる。0r-35）。`EventFacts` を替えず `EventCardFacts`（0r-14）。予定のカードの余白のマスを `note:YYYY-MM-DD` に（0r-27）。画面の `PKCanvasView` は 3 枚まで（0r-26）。写真の手順は引数無しで 1.7 の絵（0r-23）。凍結の `EventDragUITests` の遅れたタップは押し直しにならず落ちる（§5.2 の 10）。紙への立体の値はキャンバスの新しい引数で（R8-2）。決めどころ 0r-1〜0r-47、変異 RF-1〜RF-26、手元の試し RP-1〜RP-10、確かめ表 16 行 |
| 第 2 版 | 2026-12-22 09 時台 JST | 契約の役（リードの Workflow の頼み。見直しの直し。手元だけ。push しない） | 1.8 の契約の見直し（must 7・should 16・nit 10）を全部入れ、1.7 の契約の第 2 版と照らした。主な替え: 終日の欄のページ id を `wa-`・`da-` に（凍結の KitChecks の名前の例 `wb-`・`db-` とぶつかるため。新しい `CardPageChecks`、S0 の (h)。0r-48）、立体の値を `ReliefStyle` の日・予定の鍵で `PaperView.relief` に（紙の中身の型に足さない。0r-50）、段の式を 1 つに・月と年にほかのページの手書きと項目（`ReliefDayIndex`。0r-49、§3.12 の突き合わせの表）、月・年の予定と「+n件」は日のカード（0r-51）、暗い時の机（R8-10。0r-52）、Pencil と止めた指（0r-53）、`MotionPlan`・`SurfaceUndoOrder`（0r-54）、小さい画面の日付と「この日のページへ」（0r-55）、今の線は予定の板の上、「このページ」、外の id が替わった時、`pageLabel`・`WeekStartImpact`、RP-3 の 8 ms・RP-11、RF-27〜RF-34、写真 28 と見る所の表、§9 を 19 行（滑らかさ・予定のカードの余白の 2 台・iPhone の年・月と年の止めて上へ）、§1.5 を 23 行、S0 の (g)・(h)、S0 の読み直しは第 3 版に。入れた物・入れなかった物は §14 |
| 第 3 版 | 2026-12-22 18 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r18-plan`（`r17-plan` の ff7e723 から）、手元だけ。push しない） | 手元の試し RP-1〜RP-11 の結果（§3.17 に結果の列）とリードの決め L288 の 1〜12 を入れた（§15）。§1.1 の読み直しの (b)・(e)・(f)・(h) を済ませた（(b) は C17 の第 4 版と 1.7 のコード 2523a11・c963681・e4cfd47・3ff52ea・96f96e3。`r17-w-g2` は無かった）。**(a)・(c)・(d)・(g) は 1.7 の V のタグが要るので第 4 版（S0）で**、S0 の関門（§8.1）は替えない。主な替え: くるりの写しとカードを 2 回目のタップを待つ間に先に作る（§3.4・0r-56）、`ReliefDayIndex` は保存した表と差分（§3.12・0r-57）、板は細い形・月の厚み 3 / 4.5 / 6 lu・iPad の横つなぎ 8 ms は【見込み】（0r-58〜0r-60）、`CADisableMinimumFrameDurationOnPhone` を D0 で足す（0r-61）、見出しを上へ擦るは窓の UIKit の 1 つの道（0r-62）、予定のそばは形 C（0r-25）、`ec-` の鍵は系列の外の id ＋ 回の日・保存の後（0r-63）、カードの余白の 2 本目は start5（0r-64）、0.25 秒より前の失敗は 6 pt（0r-65）、キャンバスへのつなぎは `withRelief`（凍結の `ZoomFitWiringTests`。§2.1・§5.2 の 21・0r-66）、1.7 の形に合わせた所（§1.5・0r-67・0r-68）。確かめ表は 22 行（行 2・3・13 を直し、行 20〜22 を足した）。単体テストと変異 RF-35〜RF-52、UI テストの §5.5 の 6、危険 R26〜R29、未確認 21〜23 を足した。本人の答え（12/22 10:13「お勧めで」）を §0.3・0r-4 に。§0 は本人に見えるふるまいの替わり（初めての起動の厚み、2 本目の指、繰り返しの予定の余白）だけを直した |
| 第 3 版の直し | 2026-12-22 20 時台 JST | 契約の役（リードの Workflow の頼み。枝 `r18-plan`、手元だけ。push しない） | リードの決め L289（第 3 版に入っていなかった）と、第 3 版の見直し 2 つ（試しの読み must 6・should 8・nit 3、食い違いの読み must 1・should 8・nit 4）を入れた（§15.1・§16）。主な替え: 余白の 2 本目は start4 と守り（0r-64）、見出しの呑みは触れに結ぶ（`HeaderSwallow`、0r-62）、2 回目のタップは `UITouch` の時刻（`secondTapWithin`、0r-56）、`ec-` の鍵は末尾の `/RID=<数字>`・浮動と終日の日・繰り返しでない予定は日を足さない（0r-63・0r-71）、速さの関門は iPhone の一覧の 30 回の中央値（0r-60）、`withRelief` は `withEvents` と `withItems` の間（1.7 の `ItemWiringTests`、§5.2 の 22・0r-66・0r-67）、§1.5 を cd4c72c で照らし直し、`ReliefDayTable` を Kit に、`SpanName` は G、互換の見本の形と `FIXTURES_1_8`、数の数え直し、D1 の手元の通しに 10〜13、確かめ表の行 18 に帯のバーの VoiceOver（行の数は 22 のまま）、箱が重なる所は両方に結ぶ（0r-72）。RF-53〜RF-58、R30、未確認 24〜26 を足した。入れなかった物は C9（S0 の関門）と、案の一部（§16） |
| 第 4 版 | 2026-12-23 02 時台 JST | 契約の役 E4（リードの Workflow の頼み。枝 `r18-plan`、手元だけ。push しない。1.7 の V の前） | リードの決め L293（第 3 版の直しと役 K の後: 0r-66〜68・71・72 をリードの決定に、C9 の S0 の関門、`secondTapWithin` の測り、K-11 の今の形だけ、日の表の起動の時の読み直し、RF-31、K の仮の数、`pageLabel` を X へ、手元の土台）と L295 の 2〜9（凍結の付け替え R8・G8 の受け入れの後: R8-6 の組、`SpanName` を広げた事の答えの替わり、G8-1 のちょうどの日、閲覧専用の `.off`、押しの時間、離す速さの仮の数と D1 の手元の通しの 14・15、R8-3・R8-4・R8-10 と §3.3 の字、RF-8・RF-59〜RF-61・MZ の表・固定の 39 クラス、`ReliefStyle` と `withRelief`）、役 G・Z の作りの見直しの直しの案の字、C9 を入れた。§2・§2.1（役どうしの型と K の `StopUpTracker` の形、`ReliefStyle` の既定値、継ぎ目は未決）・§3.3・§3.4・§3.8・§3.11〜§3.13・§3.15・§5.1（付け替えの後の行）・§5.4・§5.6・§5.7（RF-62 も）・§8.1（手元の前倒し）・§8.3・§11（0r-73〜0r-84）・§12.1（27〜31）を直し、§17 を足した。「第 4 版（S0）」を「S0 の版」に替えた（1.7 の V の列は S0 の版で） |
| 第 4 版の直し | 2026-12-23 07 時台 JST | まとめの直しの役（リードの Workflow の頼み。枝 `r18-plan`、手元だけ。push しない） | まとめ `r18-w-int2` の統合の報告と見直し R1・R2 の must 3 つ（枠と中身の巻きの二重・帯のバーの読み上げ・日の表が誰にも呼ばれない）と should を、役の枝と継ぎの commit で直した。継ぎ目の形を §2.1 の末尾に決め、§2（継ぎのファイル・`BandBarSpoken`・M の 3 つのファイル・`app-F.json`・`PageSlot.didWrite`・画面の新しい行）・§3.5〜§3.7・§3.15・§5.6 の注（訳の前の赤）・§7.1（新しいキー 50）を直し、§18 を足した |
| 第 4 版の直し 2 | 2026-12-23 08 時台 JST | まとめの直しの役の続き（同じ。手元だけ。push しない） | R1・R2 の should で残っていた物を直した（§18.4）。主な替え: 止めて上への見た目（§3.3）、止めて上へが切れている間も先に作る（§3.4）、予定が替わった時の決めとカードの間のお知らせ（§3.5）、数の出どころ（§3.6・§3.12）、時刻・複製・元のページ・項目の操作・開いていないページの札（§3.6〜§3.8）、カードの間の ↶ ↷（§3.10。【仮】）、多くの日を 1 回で（§3.12）、平らな紙の写し（§5.3）、テスト 2 つ（§5.4）、キー 51（§7.1）、未確認 32・33。§2 の抜けていた行を足し、この表の行の順を直した |
| 第 4 版の直し 3 | 2026-12-23 21 時台 JST | まとめ `r18-w-int3` の直しの役（同じ。手元だけ。push しない） | まとめ `r18-w-int3`（S・X・L・N 入り）の見直し 2 つの直し（§18.5）と、リードの決め L306 の 1〜5、役 S・X・L・N とまとめの役が出した契約の字を入れた。主な替え: 開いていない方のページを読む（§3.9）、結び先の無い手書きの決めは 1 か所（§3.10）、沈み・側面・陰・光・弾み・数の転がり・教え（§3.4・§3.12・§3.16。0r-85）、オフの時は浮く絵を出さない（§3.3）、暗い時とカードの色（§3.13）、紙の粒と札の色は 1.8 では入れない（§3.13）、教えの言葉（§0.1・§3.16）、キー 64（§7.1）。役 B・Y の字は次の直しで |
| 第 5 版 | 2026-12-24 04 時台 JST | まとめ `r18-w-int3` の part B の直しの役（リードの Workflow の頼み。手元だけ。push しない） | 役 B・Y を入れたまとめと、part B の直し（枝 `r18-w-c1`・`c2`・`c3`、まとめの役）、見直し 3 つ（R1・R2・元を見ない逆翻訳）の直しの字を入れた（§18.6）。主な替え: 終日の欄の手書きはバーの上（§3.1・§3.11・0r-28。R20 と §12.1 の 14 は消した）、書いている間は高さを替えない（0r-86）、「戻す」の候補は 2026-10-12〜15 の線だけ・写しの id は元の id から（0r-31・0r-87）、書いている手の指（0r-88）、閉じているカードの下の紙（0r-89）、場所の聞き直し（§3.7・0r-15）、動かした予定の余白（§3.10）、週・日も読み上げる（§3.15・0r-90）、`ReliefFeatures` の 5 つ（§8.5）、プライバシーポリシーの字（§7.5）、キー 77（§7.1）、アプリの新しいクラス 57（§5.6）、変異 RF-63〜RF-73（§5.7）、確かめ表の行 3・6・10（§9）。1.7 の最後の形の上に移す前に残る物は §18.7 |
| 第 6 版 | 2026-12-24 13 時台 JST | まとめ part C の直しの役（リードの Workflow の頼み。手元だけ。push しない） | 1.8 の全部を 1.7 のコードの上に移した枝 `r18-w-on17`（頭 600d82cb。UI テストの枝 `r18-w-u` も入れた）と CI の枝 `r18-w-ci` の役が出した契約の字、見直し 2 つとリードの決めの直しを入れた（§18.8）。主な替え: 線の後の点は 1.0 秒の間は書いた物（§3.2・0r-91）、カードの後から届く点も消す（§3.2・0r-93）、描く字のコントラスト（§3.13・0r-92）、メモの行の送りは字の大きさの 1.85 倍（§3.7）、カードの数の幅（§3.5）、写真 29 枚（§6.5）、iPad の UI の段 40 分（§6.1）、変異 RF-74〜RF-84（§5.7）、確かめ表の行 12（§9）、S0 で作り直す仮の表（§18.7 の 4）。§18.7 の 1〜3 は済み |

---

## 14. 第 2 版の見直しの扱い

見直しの項目は全部、コードと凍結の一覧で確かめて正しかったので、**全部入れた**。入れなかった項目は **無い**。見直しが案を 2 つ以上出した所は、下の「選んだ案」のとおり（選ばなかった案は入れなかった物として書く）。

### 14.1 must（7）

| 項目 | 入れた所 | 選んだ案・入れなかった物 |
| --- | --- | --- |
| 1 `wb-`・`db-` が凍結の KitChecks の名前の例とぶつかる（G8 で凍結のテストが落ちる） | §1.1 の (h)・§1.3 の 15・16・§2・§2.1・§3.9・§3.11・§4・§5.1・§5.2 の 20・§5.4・R23・0r-48 | **案 (b) 凍結の一覧に無い新しい前置 `wa-`・`da-`**。案 (a)「凍結の KitChecks を同じ commit で直す」は凍結のテストを直す形なので入れない |
| 2 立体の値・項目が横つなぎの窓の紙に届かない（窓は layout だけから紙を作る） | §1.5 の 21・§2・§2.1 `ReliefStyle`・§3.12・§5.4（RF-30）・R24・0r-50。1.7 の側は C17 の `PaperItemsBoard` | 紙の中身の型に既定値つきで足す案（第 1 版）は入れない |
| 3 1.7 の契約が 1.8 のために持つべき行 | C17 §1.6 の 10・§2.1・§3.2・§5.4・§5.5（UI テスト 4 を中立・`extras`・予定のタップを留めない・数は 1.7 のファイルの中だけ）。この契約は §1.1 の (g)・§1.5 の 4・11・§5.2 の 19 | — |
| 4 「+n件」と月・年の予定の行き先が §2.1・§3.2 と §3.1 で食い違う | §2.1 `ReliefTarget`・§3.1 の 6・§3.2・§5.2 の 1・§5.4（RF-27）・0r-51 | — |
| 5 暗い時の机（「替えない」と「暗く」の食い違い） | §0.1・§2・§3.13・§5.1 の R8-10・0r-52 | **案 (a) 立体オンの時だけ暗い時 #1c1c1b**。案 (b)「机は替えず、表の行を直す」は本人の見本（まわりが暗い）に合わないので入れない |
| 6 段の式が 2 つ（月 n と週の点） | §2・§3.12・§5.4・RF-12・0r-49 | — |
| 7 月・年が「そのページの中身だけ」で、本人向けの言葉と確かめ表（行 5・7・14）が本当にならない | §0.1・§3.2・§3.9・§3.12（`ReliefDayIndex` と突き合わせの表）・§3.15・§5.4・RF-31・R25・0r-49 | — |

### 14.2 should（16）

「押せる的が 44 pt より小さい」の 1 項目は、直しが 3 つ（月の 44 pt・カードの見出しの「この日のページへ」・iPhone の年の行）あるので 3 行に分けた。「確かめ表の行 2 の月・年」と「`pageLabel`・`WeekStartImpact`」は別の項目で、表の最後の行にまとめて書いた。

| 項目 | 入れた所 |
| --- | --- |
| `handleTap` と点の答えに同じ `PencilRecency` の値 | §2・§2.1・§3.2・§5.4・RF-34・0r-53 |
| 年の溝の数字は `.dateLabel` のまま | §2.1・§3.1 の 8・§3.2 |
| 日のカードの見出しに「この日のページへ」 | §0.1・§3.6 |
| 小さい画面の月の日付は 44 pt | §2.1・§3.1 の 8・§3.2・RF-27・0r-55 |
| iPhone の年の行を確かめ表に | §9 の行 16 |
| 動きの表を 1 つ（`MotionPlan`） | §2・§3.4・§5.4・RF-23・0r-54 |
| 止めて上へは Pencil の間と後 1.5 秒は始めない | §0.1・§2.1・§3.1 の 17・§3.3・RF-32・0r-53・§9 の行 5 |
| 止めて離した指は開かない | §0.1・§2.1・§3.1 の 17a・§3.3・RF-33・§9 の行 2 (e) |
| `ReliefTap` が 1.7 の `ItemHit.target` を呼ぶ | §1.5 の 11・§2・§2.1・§3.2 |
| 横つなぎの窓の描きの予算（1 ページ 8 ms）と本人の滑らかさの行 | §3.17 の RP-3・§9 の行 9・§0.5 |
| 予定のカードの余白の 2 台の行と、外の id が替わった時 | §0.2・§3.10・§9 の行 3・13・§12.1 の 2 |
| 年・月のカードに開いたページを「このページ」で先頭に | §0.1・§3.6・§3.9・RF-14・0r-25 |
| 書ける行の高さは `BandInkLayout`、Kit の `heightCap` は替えない | §2・§3.11・§5.4・§12.1 の 20 |
| ↶ ↷ を 1 本の並びに（`SurfaceUndoOrder`） | §2・§3.10・§5.4・RF-28・0r-54 |
| `UIPencilInteraction` の RP | §3.10・§3.17 の RP-11・§12.1 の 18 |
| 今の線の層を留める | §1.5 の 3・§3.12・§5.4・RF-29 |
| 確かめ表の行 2 に月・年の止めて上へ／`pageLabel` と `WeekStartImpact` | §9 の行 2 (f)／§2・§3.11・§5.4 |

### 14.3 nit（10）

| 項目 | 入れた所 |
| --- | --- |
| 凍結は `YearTapUITests` でなく `SpanRerunUITests` | §1.1 の (e)・§3.1 の 8・§5.2 の 11 |
| 行 10（旧 9）の日付は帯が紙から離れた日（2026-10-15） | §9 の行 10 と表の下 |
| 「すぐ」→「0.3 秒ほどで」 | §9 の行 1・3・12 と表の下 |
| 「カードの上の方」→「カードの見出し」 | §9 の行 3・14 |
| 読み上げの例（行 18）を見本の中身に合わせる | §9 の行 18 |
| 立体オンの J-4 の 1 枚 | §6.3・§6.5・§5.6・0r-40 |
| 日の要素と予定の要素が重なる時の読む順 | §3.15 |
| 写真の見る所の表 | §6.5・§8.1 の D1 |
| 滑らかさを本人の言葉で | §0.5・§9 の行 9 |
| 0.25 秒・44 pt にした訳（見本の調べの 0.15 秒・22 pt） | §3.3 |

---

## 15. 第 3 版のリードの決め（L288）の扱い

リードの決め L288（2026-12-22。手元の試し RP-1〜RP-11 の結果を読んだ後）は、この契約の第 2 版より先です（決め ＞ 契約 ＞ 設計）。記録の字（L の節）は `docs/R1_8.md` にリードが入れます。

| # | 決め | 入れた所 | 0r |
| --- | --- | --- | --- |
| 1 | RP-2 ○（先に作る形）: 写しとカードは 2 回目のタップを待つ 0.3 秒の間に作る。閉じる時はスナップショットを回す。§3.4 の必ずの形に（L289 で直した。§15.1） | §3.4・§2（`FlipCardHost`）・§5.4 の `FlipPrebuildTests`・RF-44・R22・§3.17 | 0r-56 |
| 2 | RP-3 ×（形を替える）: `ReliefDayIndex` は保存した表とページごとの差分（0.14〜0.26 秒）。塗りは細い形。読む倍率の窓（iPhone の年 30〜46 ms）を R5 に。1 ページ 16 ms の関門は保ち、iPad の横つなぎの窓の数は【見込み】、本人の端末の行を足す。月の厚み 3 / 4.5 / 6 lu（L289 で直した。§15.1） | §3.12・§2（`ReliefDayIndex`）・§0.1・§5.4・RF-45・RF-48・RF-51・R5・R25・§9 の行 21・§3.17 | 0r-17・0r-57〜0r-60 |
| 3 | RP-4 —: `CADisableMinimumFrameDurationOnPhone` を足す。電池は【推定】。iPhone の本人の行（滑らかなくるり、1 日で電池が目立って減らない） | §3.4・§2（`project.yml`）・§5.4 の `ReliefWiringTests`・RF-47・§9 の行 22・§3.17 | 0r-39・0r-61 |
| 4 | RP-5 ×（作ったまま）、○（直した形）: 見出しの擦りの認識器は `canBePrevented(by:)` 偽・同時に認める、同じ触れの 0.5 秒以内のボタンのタップを呑む、窓の UIKit の 1 つの道（iOS 17〜27）、`shouldReceive` は見出しの枠だけ、`allowedTouchTypes` は `[direct, indirectPointer]`。iOS 18 の Representable の道はやめる。本人の行（Pencil で起きない）（L289 で直した。§15.1） | §3.3・§2（`HeaderSwipeUp.swift`・`StickyHeaderView`）・§2.1（`headerSwallowWindow`・`HeaderSwipe`）・§5.4・§5.5 の 6・RF-37〜RF-39・R29・§9 の行 20・§3.17 | 0r-9・0r-62 |
| 5 | RP-6 ○: 0r-25 に形 C（±30 分・箱 +8 lu）。置き方の割合は試した人の物 | §3.9・§2（`InkGather`）・§5.4・RF-46・§3.17 | 0r-25 |
| 6 | RP-7 ○: 直しなし。+11.3〜19.7 MB と、閉じると 3〜7 MB 戻る事を記録 | §3.10・R9・§3.17 | — |
| 7 | RP-8 ×: §3.10 を直す。鍵 ＝ `/RID=…` を切った系列の外の id ＋ 予定の時間帯での回の年月日。保存の後に作る。限り: 同じ系列の同じ日の 2 回は区別できない、時間帯の違いは【未確認】（本人の行 11・13）（L289 で直した。§15.1） | §3.10・§0.2・§2.1（`CardPageKey`）・§5.4・RF-40〜RF-42・R8・R27・§9 の表の下・§12.1 の 2・§3.17 | 0r-27・0r-63 |
| 8 | RP-9 ○: 直しなし（§3.15 の主の道） | §3.15・R10・§12.1 の 10・§3.17 | 0r-35 |
| 9 | RP-10 ×（作ったまま）、○（start5）: 余白で始まった触れに 2 本目が加わり 2 本とも動いたら、`CardScrollView` が余白の `PKCanvasView` の下の認識器の全部の `isEnabled` を切って戻し（ビューの木をたどる。私的な API なし）、線を捨てて巻く。代わりは start4。`drawingGestureRecognizer` だけでは足りない。本人の行 13 に「余白の外の 2 本目で巻き、書きかけの線が消える」（L289 で直した。§15.1） | §3.5・§0.1・§2（`CardScrollView`）・§5.4 の `CardScrollViewTests`・RF-43・R11・§9 の行 13・§12.1 の 21・§3.17 | 0r-12・0r-64 |
| 10 | RP-11 ○: 直しなし。見た事・見なかった事を記録 | §3.10・§12.1 の 18・§3.17 | — |
| 11 | RP-1 ○: 「10〜20 pt」を測った 7.7〜22.5 pt に。0.25 秒より前の失敗を 6 pt（0.25 秒の後の下・横の 10 pt と別の数。1 つの 6 pt では止めてから上が壊れた）。本人の行 2・3 で止めた指が早く失敗しないかを見る | §3.3・§2.1（`earlyFailDistance`・`postArmFailDistance`）・§5.4・RF-35・RF-36・R1・§0.5・§9 の行 2・3・§12.1 の 3・§3.17 | 0r-8・0r-65 |
| 12 | 第 3 版の範囲: 試しの結果、C17 の第 4 版と `r17-w-int`（と `r17-w-g2` があれば）での (b)、(e)・(f)・(h)、本人の 12/22 10:13 の答え（お尋ね 1・2 ともア。PDF の Q1 は 1.7）。(a)・(c)・(d)・(g) は 1.7 の V のタグが要るので第 4 版（S0）、S0 の関門は替えない | 頭の版の行・§1.1・§1.5・§0.3・§6.6・§8.1・§8.4・§13・0r-2・0r-4 | 0r-2・0r-4・0r-70 |
| 13 | `docs/R1_8.md` は別の流れ（r18-rec）が書く。この版では作らない | — | — |
| 14 | 役 K（Kit の純粋な部分）の前倒しは別の頼み（枝 `r18-w-k`） | 頭の版の行・0r-2 | — |

- **(b) で見つけて、L288 の外で直した物**（リードが記録で決める）: キャンバスへのつなぎを `withRelief` に（凍結の `ZoomFitWiringTests` が第 2 版の R8-1 の形を許さない。0r-66・§5.2 の 21・R26）、`ReliefTap.target` の形と 1.7 の合成の外側での順（0r-67・R28）、`DayContents` に新しいページ（0r-68）。
- `r17-w-g2` は 18:04 の `git branch` に無かったので、(b) は `r17-w-int` 2523a11 と作り途中の `r17-w-g` c963681 で照らした。第 3 版の直しで `r17-w-g2` cd4c72c でもう一度照らした（§1.1）。

### 15.1 リードの決め L289 の扱い（第 3 版の直し）

リードの決め L289（2026-12-22。RP-1〜RP-11 の読み直し）は、第 3 版を commit した後に出たので第 3 版に入っていなかった。第 3 版の直しで入れた。L289 は L288 より先です（決め ＞ 契約 ＞ 設計）。記録の字は `docs/R1_8.md` にリードが入れます（この枝では作らない。L288 の 13）。

| # | 決め | 入れた所 | 0r |
| --- | --- | --- | --- |
| 1 | L288 の 9 を替える（RP-10）: 既定は start4（余白で始まった触れに 2 本目が加わった時、余白の `PKCanvasView` の下の認識器の全部を切って戻す。4 台で 6/6）。守りが要る（たどりで見つからない時は今の形のまま、記録 1 回、守りの単体テスト）。start5 は 4 台で 6/6 を測るまで既定にしない | §3.5・§0.1・§2（`CardScrollView`）・§5.4 の `CardScrollViewTests`・RF-43・RF-57・R11・§9 の注・§8.1 の 11・§12.1 の 21・§3.17 | 0r-12・0r-64 |
| 2 | L288 の 4 を直す（RP-5）: 呑む見出しのタップは、0.5 秒の時計でなく同じ触れ（擦りを認めた `UITouch`）に結ぶ。Pencil の結果は UIKit の道だけの物。iOS 17〜26 は回していないので【未確認】、本人の行は残す | §3.3・§2（`HeaderSwipeUp`・`PencilRecency`）・§2.1（`headerSwallowWindow` を外し `HeaderSwallow`・`fails`）・§5.4・RF-37・RF-58・R29・§8.1 の 10・§12.1 の 9・13・§3.17 | 0r-62 |
| 3 | L288 の 1 を直す（RP-2）: 第 2 版の形は ×（iPad 27.3 の 80 回中 1 回が 6 こま）、先に作る形は ○。2 回目のタップの決めは `UITouch` の時刻で（先に作る仕事は主の流れを約 88 ms まで止める）。こまは CADisplayLink で数えた | §3.4・§2（`FlipCardHost`・`PencilRecency`）・§2.1（`secondTapWithin`）・§5.4 の `FlipPrebuildTests`・RF-44・R30・§12.1 の 25・§3.17 | 0r-56 |
| 4 | L288 の 7 を直す（RP-8）: 末尾の `/RID=<数字>` だけを切る（末尾に固定した正規表現）。浮動の時刻と終日の予定の年月日の出し方、同じ系列の 2 回が同じ日にある時を書く | §3.10・§2.1（`seriesId`・`occurrenceDay`・`eventCard`）・§5.4 の `CardPageKeyTests`・RF-40・RF-55・R8・§3.17 | 0r-63 |
| 5 | L288 の 2 を直す（RP-3）: 統計を決める（関門は中央値、p95 と最大は記録）。iPad 13（細い形 12〜17.5 ms、第 2 版の形は 22 ms まで）は関門にせず、危険 R5 と本人の行で受ける | §3.12・§3.17・R5・§8.1 の 13 | 0r-60 |
| 6 | RP-1 の注: こまの刻みが合格の幅（16.7 ms）と同じ、iPad 27.2 のすぐ上への 1 回（133.3 ms）は訳が分からない、動画の 0.18・0.25・0.30 秒は名目（約 +17 ms） | §3.3・§3.17・§6.6・§12.1 の 3 | — |
| 7 | RP-11: 「合図が 2 回届かない」は【推定】 | §3.10・§3.17・§8.1 の RP の行 | — |
| 8 | RP-9・RP-7: ○ はシミュレータだけ。VoiceOver は本人の端末で 1 回見る | §3.15・§3.17・§9 の行 18・R10・§12.1 の 10・11 | 0r-35 |

---

## 16. 第 3 版の見直しの扱い（第 3 版の直し）

第 3 版に見直しが 2 つ付いた: **試しの読み**（P1〜P17。must 6・should 8・nit 3）と、**食い違いの読み**（C1〜C13。must 1・should 8・nit 4）。どの項目も、手元の試しの記録（`r18rp/a`・`r18rp/b`）、1.7 のコード（`r17-w-g2` cd4c72c ほか）、役 K の枝（`r18-w-k` e8a5287。読んだだけ）で確かめた。重なる項目はまとめた（C3 は P1、C8 は P14、C10 は P16、C13 は C2）。まとめた後の 26 のうち、**入れた物 25**（そのうち形を替えて入れた物・一部だけ入れた物 4: P5・P7・P12・C5）、**入れなかった物 1**（C9）。見直しの元の字は repo に入れない。

### 16.1 入れた物

| 項目 | 重さ | 入れた所 |
| --- | --- | --- |
| P1・C3 L289 が入っていない | must・should | §15.1 と、そこに挙げた所 |
| P2 見出しの呑みを触れに結ぶ | must | §3.3・§2.1（`HeaderSwallow`）・§5.4・RF-37・0r-62 |
| P3 start4 を既定に、守り | must | §3.5・§2・§5.4・RF-43・RF-57・R11・0r-64・§12.1 の 21 |
| P4 繰り返しでない予定の鍵に日を足さない | must | §3.10・§0.2・§2.1・§5.4・RF-54・R8・0r-27・0r-63・0r-71（L288 の 7 の読み。リードの確かめを待つ） |
| P5 末尾の `/RID=`、浮動と終日の日 | must | §3.10・§2.1（`occurrenceDay`）・§5.4・RF-40・RF-55。**案の変異「浮動を端末の時間帯で読む」は入れなかった**: それが正しいふるまいなので、変異は「決まった時間帯（UTC）で読む」にした |
| P6 2 回目のタップを `UITouch` の時刻で | must | §3.4・§2.1（`secondTapWithin`）・§5.4・RF-44・R30・0r-56 |
| P7 先に作る始まりの所 | should | §3.4・§2（`PencilRecency`）。**形を替えた**: 案の凍結のキャンバスの新しい行（1 回目のタップの終わりを知らせる閉包）は R8 の行を増やすので取らず、窓の見張りが指の離れを見て合図する |
| P8 速さの関門の統計 | should | §3.12・§3.17・0r-60・§8.1 の 13 |
| P9 iPad の読む倍率の窓 | should | §3.12・§3.17・R5 |
| P10 D1 の手元の通しの足り無い所 | should | §8.1 の 10〜13 |
| P11 iOS 17〜26 の【未確認】、`fails` と 3 つの設定 | should | §3.3・§2.1・§5.4・RF-58・0r-62・§12.1 の 13 |
| P12 形 C の重なり | should | §3.9・§5.4・RF-56・0r-72。**一部だけ**: 重なる所のふるまい（両方に結ぶ）は書いた。案の「横に近い方だけ」は、同じ見本で数え直すと S3 の誤りが 55 から 65 に増えたので入れなかった【事実】 |
| P13 RP-1 の 3 つの注 | should | §3.3・§3.17・§6.6 |
| P14・C8 帯のバーの VoiceOver の本人の行 | should | §9 の行 18（行の数は 22 のまま）・§3.15・§12.1 の 10・R10 |
| P15 5〜8/10、6 pt の 0 ms はすぐ動かす指だけ、41.6 ms の 2 つ目 | nit | §3.3・§3.17 |
| P16・C10 §3.12 の RF-41 は RF-45 | nit | §3.12 |
| P17 D0 の関門 15 を RP-11 まで、RP-11・RP-7 の印 | nit | §8.1・§3.17・§3.10 |
| C1 `withRelief` の置き場が 1.7 の `ItemWiringTests` を壊す | must | §2・§2.1・§1.1・§1.5・§3.2・§5.1・§5.2 の 1・22・§5.4・RF-53・R28・0r-6・0r-66・0r-67（`withEvents` と `withItems` の間に置き、1.7 のファイルを替えない） |
| C2・C13 §1.5 の行 4・13・23 と §2 の行番号 | should・nit | §1.5・§2（cd4c72c） |
| C4 `ReliefDayTable` を Kit に | should | §2・§3.12・§5.4・§8.3・RF-45 |
| C5 `InkGather` と InkModel の型 | should | §2。**形を替えた**: 案の「InkModel へ移す」は要らない。`InkGather` は値だけを受けて Layout に置いたまま、InkModel の `DayContents`・`ReliefDayTable` が呼ぶ（K の枝の形【事実】） |
| C6 互換の見本の形 | should | §5.4 の互換・§5.1・§5.6・§6.1・§2（C17 §4.2 の形、`FIXTURES_1_8` は D1） |
| C7 数 | should | §5.6（アプリ 25、Kit 11 と互換、UI 6、iPad 5）・§6.1 |
| C11 凍結の一覧のファイルの数 | nit | §1.1 の (h)（12、486d175 で 13）【事実: `git ls-tree`】 |
| C12 `SpanName` の持ち主 | nit | §2・§8.3（G） |

### 16.2 入れなかった物

| 項目 | 重さ | 訳 |
| --- | --- | --- |
| C9 S0 の関門を (a)〜(h) に | should | L288 の 12 が「S0 の関門は替えない」と決めている。§1.1 は (a)〜(h) のどれかが合わなければ D0 に進まないと書いてあるので、関門の字のずれで止まりは漏れない。リードに伺う（直しの記録の問い）。→ **第 4 版で入れた**（L293 の 2 でリードが決めた。§8.1 の S0 の行・§1.1・0r-70。§17） |

---

## 17. 第 4 版の扱い

第 4 版で入れた物と、入れた所（2026-12-23 02 時台 JST。1.7 の V の前。S0 の読み直しはしていない）。元は、リードの記録 `docs/R1_8.md` の L293・L295（枝 `r18-rec`）と、役 G・Z の作りの見直し（試しの読み・行の読み・直しの役）の案の字。

### 17.1 L293（第 3 版の直しと役 K の後のリードの決め）

| 項目 | 入れた所 |
| --- | --- |
| 1. 0r-66・0r-67・0r-68・0r-71・0r-72 をリードの決定に | §11 の 5 つの行（「リードの決定」）。0r-71 の「リードの確かめを待つ」を消した |
| 2. C9: S0 の関門を「(a)〜(h) が全部済み、記録にある」に | §8.1 の S0 の行・§1.1・0r-70・§16.2 |
| 3. `secondTapWithin` は【仮】のまま、D1 の手元の通しの 13 で測る | §8.1 の D1 の 13・0r-79 |
| 4. K-11: 点・カード・集めるは今の週の始まりの形だけ。1.7 の `DayContents` は替えない。1.8 の読み上げの数は `ReliefDayTable` から。1.7 の設定の数との違い | §3.12（「今の週の始まりの形だけ」）・§3.8・§3.15・§1.5 の 6・§2（K の `DayContents` の行）・0r-78 |
| 5. `ReliefDayIndex` は起動の時に、表を書いた時刻より `updatedAt` が新しいページを読み直す | §3.12（「起動の時の読み直し」）・§2（D の行）・§5.4（`ReliefDayIndexTests`）・0r-80・§12.1 の 27（道が今は無い） |
| 6. RF-31 に `ReliefDayTableTests` | §5.7 の RF-31・§5.4 |
| 7. K の仮の数（縁 30%・15%、`MotionPlan` 0.45・0.35・0.8・0.08 秒と 0.985、光るは動きを減らす時も残す、座標と場所の字で 1.5、帯 12 pt）は【仮】 | §3.4・§3.11・§3.12 の表の週の行・§3.13・0r-79 |
| 8. `SpanName` の `wa-`・`da-` は G の G8 の commit で。`pageLabel` の 4 つの言葉と `PageLabelTests` は D2 で役 X | §2（G・K・X の行）・§3.11・§5.4・§8.3・0r-82 |
| 9. D1a・D1b は手元の `r18-w-base`（`r17-w-g2` 5bf334c ＋ `r18-w-k` 4070c59）で | §1.1（第 4 版で入れた物）・§8.1 の D1a・D1b の行と「手元の前倒し」・0r-83 |

### 17.2 L295（凍結の付け替えの見直しの後のリードの決め）

| 項目 | 入れた所 |
| --- | --- |
| 1. 付け替え 2 つを受け入れる（R8 23bd0d8・G8 9a22078、`DATA_1_1` の 1 行目・19 行目の値） | §5.1（「付け替えは済んだ」）・§2 の Z・G の行・§8.1 の D1a・D1b の行 |
| 2. R8-6 の `pencilOverlayRecognizer`・`blockedInputRecognizer` との組 | §5.1 の R8-6 |
| 3. `SpanName` を広げた事の答えの替わり（`wa-`・`da-` の名前だけ。319,408 件、ほかは 0） | §5.1 の G8 の表の下・0r-76 |
| 4. G8-1 は「ある日を、ちょうど」。年 0000 は記録だけ | §5.1 の G8-1 と「年 0000」・0r-77 |
| 5. 閲覧専用と「指でも書く」オンは画面が `.off`。F の `ReliefWiringTests`。Z の行は残す。R8-5 と §2.1 を直す | §5.1 の R8-5・§2.1（`ReliefCanvasWiring.liftMode`、「閲覧専用と「指でも書く」」）・§3.3・§2 の F の行・§5.4・§5.7 の RF-62・0r-73 |
| 6. 押しの時間 ＝ `EventPress.duration`（0.5 秒） | §3.3 の表と「始まるのはいつも 1 つ」・§5.1 の R8-4・§2.1（`ReliefLiftTracker`）・0r-74 |
| 7. `liftOffStill` 0.5 pt・`restBeforeLift` 0.05 秒は【仮】。D1 の手元の通しに、最初の絵・速く払う指・止めてから離す | §3.3（「離した時の速さ」）・§8.1 の D1 の 14・15・§12.1 の 29・30・0r-75 |
| 8. 直す字: R8-3・R8-4・R8-10、§3.3 の払う・押しの字、RF-8 と `CompatRelief18Tests`、RF-59〜RF-61、MZ の表、§5.6・§8.1 の 39 の iPad のクラス | §5.1 の R8-3・R8-4・R8-10・§3.3・§5.7（RF-8・RF-59〜RF-61・MZ の表）・§5.4（`CompatRelief18Tests`）・§5.6 の注・§8.1 の「固定の 39 クラス」 |
| 9. P が `ReliefStyle`・`PaperView.relief` を引き取る。F は `withRelief`（RF-49） | §2（P・Z・F の行）・§2.1（`ReliefStyle` の既定値、`ReliefCanvasWiring` の注）・§3.14・§8.3・0r-81 |
| 10. 次: 第 4 版（S0 の所は S0 のまま）、その後 `r18-w-int1` 6ae6451 の上で役 P・F・D・M（その後 B・Y・S、最後 U）、手元だけ | 頭の版の行・§1.1・§8.1 の「手元の前倒し」・§8.3・0r-2・0r-83。「1.7 の V」の列（§5.6）と S0 の (a)・(c)・(d)・(g) は **S0 の版**のまま残した |

### 17.3 見直しの案の字（役 G・Z の作りの見直しの直しの役の contractGaps と、役 Z の記録）

| 項目 | 入れた所 |
| --- | --- |
| §3.3 の払う字（離した時の速さ・`liftOffStill`・`restBeforeLift`） | §3.3（「離した時の速さ」） |
| §3.3 の押しの字（触れの時刻・`.cancelled(.pressTime)`・2 つのタイマー） | §3.3（「始まるのはいつも 1 つ」） |
| §5.7 の RF-8 の行と「満たせない列」の一文 | §5.7（RF-62 も足した） |
| RF-59〜RF-61 | §5.7 |
| 役 Z の MZ-01〜MZ-27 の表 | §5.7（D1c に入れるかは §12.1 の 28） |
| R8-3・R8-4・R8-5・R8-6・R8-10 の字 | §5.1 |
| G8-1 の「ある日を、ちょうど」 | §5.1 |
| G8 の表の下の、広げた `SpanName` の答えの替わり | §5.1 |
| §8.1 の D1 の手元の通しの項目（最初の絵・速く払う指） | §8.1 の D1 の 14・15 |
| 固定の 39 の iPad のクラス（`ipad-a` 20・`ipad-b` 19） | §8.1 の「手元の前倒し」・§5.6 の注 |
| 役 Z の contractGaps: `ReliefSlab`・`ReliefLiftMode`・`ReliefLiftEvent` に形と持ち主が無い | §2.1（`Ink/ReliefLift.swift` の型）・§2 の Z の行・0r-81 |
| 同: `ReliefStyle` は最小の形だけ、`PaperView.relief` は Z が P のファイルに足した | §2（P・Z の行）・§2.1・§3.14 |
| 同: 机の行は別のクラス `ReliefDefaultPixelsDeskTests` | §5.1 の R8-10・§5.4 |
| 同: 速い道の正規表現（build.yml の `CLASSES=`）に `ReliefLiftTests`・`ReliefDefaultPixelsDeskTests` が無い | §12.1 の 31（D0 の配線で足す。§8.1 の D0 の 13 が見る） |
| `StopUpTracker` の形（`timeReached`・`cancel`、返り値）を K の物に | §2.1 |

### 17.4 C9

| 項目 | 入れた所 |
| --- | --- |
| C9 S0 の関門を (a)〜(h) に（第 3 版の直しで入れなかった。§16.2） | §8.1 の S0 の行・§1.1・0r-70・§16.2 |

### 17.5 第 4 版で入れなかった物・決めなかった物

| 項目 | 訳 |
| --- | --- |
| S0 の (a)・(c)・(d)・(g)、(b)・(e)・(h) のやり直し、§5.6 の「1.7 の V」の列 | 1.7 の V のタグが要る。**S0 の版で**（§1.1） |
| F のカードの枠と D・M のカード、M の ↶ と `SurfaceUndoOrder` の継ぎ目の形 | 手元の作りで役が決め、まとめの時にリードが記録に書き、次の版で §2.1 に（§2.1 の頭・0r-84） |
| 日の表の起動の時の読み直しの道（書いた時刻と `updatedAt` の読み方） | 今の Kit と保存の道に無い。D と K が作る（§12.1 の 27） |
| MZ を D1c の変異の表に入れるか | リードが D1c の前に（§12.1 の 28） |
| K の仮の数の値 | D1 の写真と本人の表で（0r-79） |

## 18. 第 4 版の直しの扱い（まとめ `r18-w-int2` の統合の報告と見直し R1・R2）

元は、まとめの統合の報告と、見直し R1・R2 の must・should（データ）。直しは役の枝の新しい commit と、まとめの継ぎの commit（どれも手元だけ。push しない）。

### 18.1 must（3。全部直した）

| # | 中身 | 直し |
| --- | --- | --- |
| 1 | 枠（F）とカード（D）の両方が見出しの列と巻きを持ち、二重になる。余白の `PKCanvasView` が枠の `CardScrollView` に渡らない | D に `CardChromeForm.hosted`（巻きと見出しの列を持たない）、F の枠が中身の高さ・場所・余白・「指でも書く」を受ける形、M の `CardMarginModel.onCanvas`、継ぎの `ReliefCardContent` が `.hosted` で出す。§3.5・§2.1 の末尾 |
| 2 | 帯のバーの VoiceOver の活性化がカードを開く（§3.15 は編集のまま） | P の `BandBarSpoken`（`onBarSpokenOpen` で活性化を編集へ、`onBarSpokenContent` で「この予定の中身」）。画面は `AllDayBandView(…)` の後の新しい行 `.reliefSpoken(…)`。§3.15 |
| 3 | 日の表 `ReliefDayIndex` がだれにも呼ばれない（起動・保存・届いた・消えた・全て消す・アカウント） | 継ぎの `reliefAppear()`・`reliefErased()`・`reliefAccountAnswered(_:)`、`PageSlot.didWrite`、`ReliefCardLive.followBoundaries`。板とタップの「中身のある日」がほかのページを表から数える。§2.1 の末尾・§3.12 |

### 18.2 should で直した物

- 先に作った顔は新しい間だけ使う（`FlipPrebuild.keepFor` ＝ `secondTapWithin` ＋ 0.25 秒）。同じ板の後のタップは作り直す（F）。
- 窓の見張りは、45 pt（`UITapGestureRecognizer` の許す動き）より少なく動いて離れた指を「前のタップ」に数え、くるりの候補は 10 pt 未満だけ（F）。
- 動きの番号: 別の動きが始まった後の前の動きの終わりは何もしない。開く途中で閉じたカードはその場で止める（F）。
- 「‹ 12月19日」の字、‹ › と戻るの名前（新しいキー 2 つ）（F）。紙が覆われている間と写真の手順では見出しの擦りを切る（F）。見出しの日付の枠を擦りの認識器へ（継ぎ `.reliefDateFrames`）。
- ↶ ↷ の並びで、今は戻せない面（ペンが余白にある）は場所を保つ（F）。月の項目が日付の上にある時の答えと、閉じる途中は開かない事のテスト（F）。
- 開いている間の道具・「指でも書く」・閲覧専用を余白へ、編集の保存の後に事実を読み直す、iCloud の余白のページの更新と消去、境目で書く、「全て消す」で捨てる（epoch）、余白の上限と保存の失敗を画面のお知らせへ（継ぎ `ReliefCardLive`）。

### 18.3 直していない物（次の版・D1・D2 で。第 5 版の後）

| 項目 | 訳 |
| --- | --- |
| 書き出し・取り込みの前の余白の保存 | 要らない見込み: 設定を開く道（道具の帯・見出し）は幕の下で、カードの間は開けない。別の道を足す時に見る |
| 予定の id の重なり（同じ `calendarItemIdentifier` の組） | nit。見ていない |
| 紙の粒（§3.13） | 1.8 では描かない。D1 の写真と本人の表で要ると決めた時に |
| 文字の札の 5 色の値を 1.8 の色合いに整える（§3.13） | 1.7 の値のまま。後の版 |
| 下のページの下がり（0.985）・手書きの再生 | 1.8 では作らない（0r-85） |
| 日のカードを開く時の読み（開いているページの線が多い時） | 最適化した作りの Mac の上で、月 3 枚・1 枚 1,000 本で 42 ms、5,000 本で 160〜220 ms、画面の番を使う【事実】。先に作る（§3.4）ので待ちの中に入る見込み。実機で重ければ裏へ |
| 立体オフ・暗い時の、横つなぎの月の見出しの字（札 2.25:1・土曜 3.29:1・日曜 3.52:1） | オフの絵は 1.7 と同じにする約束（§3.14）なので替えない（リードの決め 2026-12-24） |
| 紙の細かい形（日の板の影の角・今の予定の輪の太さ）と、カードの細かい形（書類の縮小版の縁・節の題の地・最大の字の行間） | nit。D1 の写真で。年の今日の枠・過ぎた予定の字の濃さ・カレンダー名が 2 か所は、第 6 版で直した（§18.8） |

### 18.4 直し 2 で直した物

| R1・R2 の項目 | 直し |
| --- | --- |
| 止めて上へに見た目が無い | F の `liftArmed`・`liftTilted`・`liftEnded` と画面の `reliefLifted`。§3.3 |
| 予定が消された時・id が替わった時のカード | `ReliefCardLive.successor`・`follow`、`FlipCardController.rename`・`keep`・`restep`、画面の `reliefEventsChanged()`。§3.5 |
| 複製・時刻へ・元のページで見る・項目の操作 4 つ | `ReliefCardActions` の 3 つと `CardItemActions`、`ReliefSourcePage`、`ReliefLabelPage`、`ScreenPaths.revealOnPage`、光。§3.6〜§3.8 |
| カードの間の ↶ ↷ | `ReliefCardLive.undoBook`、余白の上のボタン、⌘Z。§3.10（【仮】） |
| 先に作るのが止めて上へのオンの時だけ | `ReliefPaperPlace`。§3.4 |
| 閲覧専用の余白のお知らせ | M の `onBlockedInput`、カードの上のお知らせ。§3.5 |
| 写真・PDF・札のメニューの「この日の中身」 | `reliefItemAppear()`、キー `item.menu.dayContents`。§3.1 の 14 |
| 数え方の字（`card.position`） | 枠の数え方も `card.position` と `L.count` で |
| 数の出どころの字の食い違い | (ロ) を採った: 今の形のページの組の上なら `DayContents.make` でよい。§3.6・§3.12 |
| 年の 366 日の読み（R1 は nit） | 測ると 2.6〜19 秒だったので直した（22〜55 ms）。日の点（D）も同じ。§3.12 |
| `openEdit(eventId:)` と `EventFacts` を留めるテストが無い | `ReliefWiringTests.testOpenEditAndTheEventsFactsAreAsTheyWere`（1.8 の土台の字の sha256。S0 の版で 1.7 の V の字に替える） |
| 余白の鍵の決めが 2 か所 | `EventCardFacts.marginIdentity` と、D と M の鍵が同じ事のテスト |
| §2 の抜けた行、年のまとめの字、平らな紙の写し | §2・§3.12・§5.3 |

### 18.5 直し 3 で直した物（まとめ `r18-w-int3` の見直し 2 つ）

| 項目 | 直し |
| --- | --- |
| 線を 1 本足すたびに、紙に出ている全部のページの線を読み直す（窓 3 枚・2,000 本ずつで 61 ms） | 変わったページだけを読む `ReliefReads`・`InkGather.PageForm`。4 ms。§3.12 |
| 指が触れるたびに、沈む板を決めるのに全部の線を読む | 描いた後の値（`ReliefDayMap(drawn:)`）から答える。§3.4 |
| 予定のカードが、読むたびにカレンダーへ聞く・くるりの間に聞く | 画面の予定から。無ければ 1 回だけ、着いた後に。§3.9 |
| 側面・光・弾み・数の転がり・教えが、表に数だけあって画面に無い | 作った（下のページの下がりと手書きの再生は作らない）。§3.4・§3.12・§3.16・0r-85 |
| 閉じる時、カードが真横で消えて板が急に出る・くぼみだけが幕の上で明るい（目で見た直し） | 裏から板の絵が来て座る。くぼみは幕の下。§3.4 |
| 過ぎた予定の行の字が薄くて読めない | 字の濃さは替えず、面と帯だけ薄く。§3.6 |
| 「（消えてはいません）」が無い・止めずに引くと紙が動く | 字を直した。§3.16・§7.1 |
| オフの時も、止めて上へで板の写しが浮く | 場所を渡さない。§3.3 |
| 日のページで、今日が土日・祝日だと土日の色が消える | 今日も敷く。§3.12 |
| 予定ツール・投げなわの間に沈む | 沈まない。§3.4 |
| カードの色・札・静かなボタンのコントラスト、AX5 の「開く ›」と色の点 | §3.13・§3.15 |
| `ReliefStyle` を組んで `paperRelief` に渡す、オフの時は先に作らない | 役 S の `ReliefStyleGlue`・`ReliefChoice.buildsFacesAhead`。§3.4・§3.12 |
| 指が板に触れた時の沈み、`.hosted` の「読んでいる節」 | 役 L（`r18-w-l`）。§3.4・§3.7 |
| 予定のカードの、開いていない方のページ | `CardOtherPages.swift` の `CardPageReader`。§3.9（L306 の 2） |
| 結び先の無い手書きの決め | `CardMarginOrphans.unlinked` の 1 か所。`CardInk.unlinked`・`linked` と表から数える道は消した。§3.10（L306 の 3） |
| 新しいキーの訳と `StrokeBudget.pageLabel` の言葉 | 役 X（`r18-w-xt`）と直し 3。§7.1 |

### 18.6 part B で直した物（まとめ `r18-w-int3`。第 5 版）

役 B（終日の欄に書く）と役 Y（日の読み上げ）を入れた後の直し（枝 `r18-w-c1`・`c2`・`c3`）と、まとめの後の見直し 3 つ（R1・R2・元を見ない逆翻訳）の直し。

| 項目 | 直し |
| --- | --- |
| 終日の欄に書けない・バーの下に字が隠れる | 帯のキャンバスをバーの上に重ね、バーの押しと長押しはキャンバスが受けて渡す。§3.1 の 4・18・§3.11・0r-28 |
| iPad で、終日のバーの端の約 7 pt を押すと、カードでなく予定を作る画面が開いた（1.7 からある物） | 直った: 帯のキャンバスがバーの場所そのもので触れを受けるため。端から 2〜12 pt の所で、iPhone・iPad の週と日とも、カードが開く【事実: 手元の実際のタッチ】 |
| 前の版で帯に書いた手書きを戻す道 | 候補は 2026-10-12〜15 に書いた線だけ。小さな板の絵を見せて「戻す」。候補が無い人には、行も設定の行も出ない。§3.11 |
| 終日の欄の下の端に書いてすぐ紙に書くと、欄が伸びて紙の線が途中で切れる（R1 の must。手元の実際のタッチで 0.34 秒で切れた） | `WritingHold`: 書いている間は欄の高さを替えない。直しの後は、同じ触り方で紙の線は最後まで残り、欄は指が離れて約 0.35 秒後に伸びる【事実: 指での実際のタッチ、iPhone 17 と iPad 13 の週と日】。§3.11・0r-86 |
| 2 台で別々に「戻す」を押すと、同じ線が 2 本になる。帯の保存と墓標の間に終わっても同じ | 写しの id を元の id から作る。§3.11・0r-87 |
| 「戻す」の後の ↷ で、戻した線が紙にも出る | ↷ を終わらせる。§3.11 |
| 書いている手の手のひらがバーに触れて、カードや予定を作る画面が開く | 開かない。§3.1 の 18a・§3.11・0r-88 |
| 閉じているカードの枠が 470 ms の間触れを取り、書き始めた線が無くなる | 0.3 秒の後は紙へ渡す。§3.5・0r-89 |
| 場所を座標にするのに 1 回失敗すると、もう地図が出ない | 通信が戻った時と、開き直した時に聞き直す。§3.7・0r-15 |
| 別の日へ動かした予定の余白が「結び先の無い手書き」に出る | 出さない（前後 1,400 日を探す）。§3.10 |
| 手書きのあるページで、VoiceOver が日・予定・項目を読まない（PencilKit が要素を上書きする） | どのページも透明な入れ物 `SpokenPaperView`。§3.15・0r-90 |
| 日のカードの予定の行が、読み上げで 3 つに分かれ、押す物でもない | 1 つのボタンと操作 2 つ。§3.15 |
| カードを送った後、VoiceOver のフォーカスが前の面に残る | 新しい面へ。§3.15 |
| `ReliefFeatures` の 5 つのうち、読まれていない物があった | 5 つとも入口で読む。§8.5 |
| 週の見出しの曜日が「…」で切れる（iPhone、立体オン） | 幅で短い形を選ぶ。§3.12 |
| 訳（元を見ない逆翻訳で、意味が替わっていた・硬かった 20 個） | 直した。§7.1 |

### 18.7 1.7 の最後の形の上に移す時の物（第 5 版の一覧。第 6 版で 1〜3 は済み）

**1. 取り込む 1.7 の commit。** 1.8 の土台は 1.7 の `r17-w-g2`（5bf334c）で、その後の 1.7 の直しは入っていない（`r18-w-text` だけが `r17-w-x2` を含む）。1.7 の V のタグの木に、次が全部ある事を S0 で見る（commit は手元の枝の物。D0 で作り直すと番号は替わる）。

| 1.7 の commit | 中身 | 1.8 の側で見る所 |
| --- | --- | --- |
| 853a522・376b86a・d4c85e8（1.6.1 の L18・L21） | 日付の行の送り | 予定の編集の画面だけ。ぶつからない |
| 01ccd1d・c08419c（`r17-w-x2`） | 訳の見直しの後の字と、メディアの設定の注 | キーの数・`ja-baseline` |
| 40ececb・aa7226a・9d76619・143c2e5（`r17-w-u`） | `ItemsUITests`・`DuoItemsUITests`、読み上げの鏡 `PaperItemSpokenMirror` | **1.8 の `SpokenPaperView` と二重になる**（下の 2） |
| f053d75・41f80f7（`r17-w-lr`） | 「指でも書く」の指で項目を押した時の点（`inkWait`・`tapAfterInk`） | §3.1 の 11・14、`withRelief` の合成の順（0r-67）。`PaperItemCanvas.swift` は自動でまとまる。1.7 は、線を待つタップ（`tapAfterInk`）を、シートや別の道具の時に `leaveForScreen()` で終える。1.8 のカードも同じ扱いにする: `flipCard.isShown` が true になった時と、読み上げの操作 `reliefDaySpoke` の頭で `itemDrag.leaveForScreen()` を呼ぶ（`cancelForScreen()` では待つタップが残る）。`ReliefWiringTests.testACardEndsATapThatWaitsForItsInk` |
| c9a75a2（`r17-w-lr`） | 暗い絵の時、項目の絵を手書きの下のキャンバスの中に置く | 1.8 の板の絵（暗い時も紙は明るい）と、項目の絵を通すカード |
| 1c3b9ec・11ebd88・f7211bb（`r17-w-rd`。0q-60） | 項目の上の予定を小さい絵に分けて描く。描く手順に `onClear:` が増える | **ぶつかる**（下の 3） |
| D0 の commit（配線・1.6.1 の凍結の表・版 1.7・`ja-baseline-ref`）と `r17-w-c`・`r17-w-split` | build.yml・`tools/` | §6.1 の配線をその上に |

手元で、まとめ `r18-w-int3` と `r17-w-u2`（d4c85e8 までの作りの commit を全部持つ枝）を木だけで合わせると、ぶつかるのは `DayPaper.swift`・`WeekPaper.swift`・`MonthPaper.swift` の 3 つ、どれも `draw…Events` の頭の 1 か所【事実: `git merge-tree`、2026-12-24】。`r17-w-split`（build.yml の分）とはぶつからない。3 か所で 1.7 の引数と 1.8 の立体の行の両方を残した木は、作りのファイル 183 が型の確かめを通る（警告 0）【事実】。頭 68d5b46f・c08419ca・c6b4ee07 で実際に合わせ、単体の一式を 2 台で回して落ち 0【事実。2026-12-24、`r18-w-on17` fdd69499】。

**2. 読み上げの入れ物を 1 つにする。** 1.7 の鏡は「キャンバスが項目の要素を返さない時」に自分で項目を読ませる（`canvasCarriesItems`）。1.8 では、項目の要素は透明な `SpokenPaperView` が持ち、キャンバスは返さないので、そのまま合わせると**同じ項目が 2 回読まれる**【推定: 両方のコードの読み】。**直した**（第 6 版）: 鏡の `elements()` で、キャンバスを見る 1 行の次に、`SpokenPaperView.over(canvas)` の要素が項目を持つ時も出さない行を足す（`ItemWiringTests` が読む字は残る）。透明なビューが無い時（写真の手順。`ItemsUITests` は替わらない）や、項目を持たない時は、鏡が 1.7 のまま出る。`DayAccessibilityTests.testTheItemsAreReadOnce`。

**3. 立体の紙の写しを合わせる。** 平らな紙の `drawEvents` に `onClear:`（空の絵に描く時は、敷く色を重ねずに置く。`PaperItemUnderlay.fill`）が増えた。3 か所の両方を残すだけでは、立体のマスのオンの時に `onClear` が捨てられる（画素は同じで、描くのが遅くなるだけ。1.7 の注で約 6 倍）【推定: コードの読み】。`ReliefPaper.drawTimedEvents`・`drawMonthEvents` にも同じ引数を足して渡す（§5.3 の「平らな紙と立体の紙の写し」）。もっと大事な 2 つ: 小さい絵の場所（`PaperEventsOnItems.Group.rect`）は平らな予定の大きさなので、板の側面と影のはみ出しが切れる。絵を作り直す決め（`Look`）に立体の段階と `ReliefStyle` が入っていないので、段階やオン・オフが替わっても古い絵が残る。どちらも立体の値を足す【推定: コードの読み】。**直した**（第 6 版）: 絵の場所（`Group.rect`）は、板のふちの線の半分・側面・影まで入れる。絵を分ける決めは、影を除いた形（`shapes`）で見る。`Look.relief`（段階・オンオフ・コントラスト・影）を `Key` に入れ、`PaperView.relief` が替わったら `madeSplit` を捨てる。影が、紙の側やほかの絵が描く板に届く時は、その板の枠（`Group.beside`）を切り抜いて影を落とさず、`Key` の `place` にも入れる。月の絵は beside が空。直した紙（`PaperMendLayer`）は、`PaperView.draw` と同じ順に `ReliefPaper.fillPaper` を敷き、場所を上下左右 1 px 広く描いてから切る。`ReliefEventsOnItemsTests` の 9 本。項目の上の予定の小さい絵（`PaperEventsOnItems`）が、立体のマスのオンの時に板の色と形で描かれる事、見せている間に動かした項目の後に古い絵が残らない事を、`ReliefPaperTests` と写真で見る。

**4. 凍結の表と一緒にする物（S0・D0）。** `TESTS_1_7`（1.7 の V から）、`FIXTURES_1_8`（`compat-relief`）、`DATA_1_1` の 2 行の付け替えをもう 1 度確かめる、`ReliefWiringTests.testOpenEditAndTheEventsFactsAreAsTheyWere` の sha256 を 1.7 の V の字に、`tools/l10n/ja-baseline-ref-1.8.txt`、`project.yml` の `MARKETING_VERSION`（今は 1.6.1 のまま）と `CADisableMinimumFrameDurationOnPhone`（まだ無い。RF-47 のテストも一緒に）。

**S0 でする手順**（第 6 版。見直し `rev-uici` の字）: `r18-w-ci` の `TESTS_1_7`・`ja-baseline-ref-1.8.txt` は、1.7 の試しの木 afc77ed9 から作った**仮の物**。1.7 の V の後に、`TABLES=<1.7 の CI の commit> s0_18.sh <木> <repo> 02073713 <1.7 の V> <1.8 のコード> r18-w-ci` を回し直し、表・基準の commit・KitChecks の下限（今は 135987）を作り直す。1.7 の commit に `TESTS_1_6_1.sha256` が無い時は、`TABLES=` を付けないと rc 6 で止まる。1.6.1 の表の 2 行（`EventDateRowsTests`・`EventDateWiringTests`）は、1.7 の D0 で直す（1.8 では直さない）。1.7 の新しい頭（2a399ea2 と 68d5b46f）で試すと、32 行のうち 4 行（`ItemPreviewTests`・`ItemViewWiringTests`・`MediaSettingsTests`・`PaperItemsDrawTests`）の hash が替わる【事実: 見直しの写しで】。

**5. 作りの役がまだ書いていない物。**
- 役 U: `ReliefCardUITests`（6 本）・`BandInkUITests`（2 本）。§5.5 の 4 は「予定を編集」の名前で読む。帯の数を読む `band.probe` はある。手元で使った触れの試し（週・日で、欄に書いてすぐ紙に書く。カードを閉じてすぐ書く）は、時間の窓があるので UI テストにしない（0r-41）。
  → **済み**（第 6 版。枝 `r18-w-u`、`r18-w-on17` に取り込み済み）。
- 役 C: build.yml・duo.yml・ja-baseline.yml の配線（§6.1）と `tools/ci/relief-shots.sh`・`relief-ui-ipad.sh`・`compat-18.sh`。build.yml は 1.8 の枝では 326,428 B、`r17-w-split` で 333,208 B なので、上限 345,000 B まで約 11.7 KB【事実: `wc -c`】。速い道の組（`CLASSES`）は、アプリの新しいクラス 57 が全部入る形に。
  → **済み**（第 6 版。枝 `r18-w-ci`。build.yml は 338,468 B）。`r18` への取り込みは S0・D0 で。
- 変異: §5.7 の RF-1〜RF-73 のうち、手元で回したのは役と見直しの分だけ。表の行と落ちたテストの突き合わせは D1c（`r18-q-m1`）。

**6. CI が初めて見る物。** 1.8 の写真（`relief-shots.sh`）、iPad の UI の段、互換の写し `compat-relief` を読む古い 4 つの版、`StoreKitSessionTests`（手元の回し方では走らない）、リポジトリの UI テストの全部（手元では自分の試しだけ）、Duo（内側・外側の画面と、折る時のカード）、横向きの全体、本物の TipKit の出方。

**7. 本物の機械でしか見られない物。** Pencil（止めて上へ・バーの上に書く・書いている手の手のひら・欄の高さが書いている間は替わらない事）、VoiceOver の声と順、地図の絵と座標（通信）、2 台の iCloud で「戻す」、120 Hz の動きと熱。§12.1 と §9 の表。

**8. 本人の承認が要る字。** カレンダーの許可の文と初回の案内（10 言語）、プライバシーポリシー（SMALL_FIX_1_8 の Q3〜Q5・Q7・Q9〜Q11）、SUPPORT、店の文（16 ロケール）、審査メモ。

**9. 次に決める物（リード）。** 閉じるばね 0.25 秒・閉じる途中の 0.3 秒（どちらも【仮】）、横向きの「戻す」の問いの置き場（写真を撮っていない）、動かした予定の余白を元の日の板の厚みに数える事（今は数える。既定: 1.8 はこのまま）、確かめ表に日のページの終日の欄の指のタップの行を足すか（行 17 がほぼ同じ物を見る）。

### 18.8 part C で直した物（第 6 版）

1.8 の全部（まとめ `r18-w-int3` c6b4ee07）を 1.7 のコード（68d5b46f と言葉 c08419ca）の上に移した枝 `r18-w-on17`、UI テストの枝 `r18-w-u`、CI の枝 `r18-w-ci` と、見直し 2 つ（`rev-on17`: must 0・should 0・nit 2、`rev-uici`: must 1・should 6・nit 9）の直し。`r18-w-u` は `r18-w-on17` へ `--no-ff` で取り込んだ。やり直しの道具（`replay18.sh`）は、68d5b46f から同じ木を作る。

| 項目 | 直し |
| --- | --- |
| 「指でも書く」オンで、線の後に中身のある日へ点（濁点・句点・「い」の 2 画目）を打つと、カードが開いて点が消える（must） | 1.0 秒の内の点は書いた物。§3.1 の 17c・§3.2・0r-91 |
| 日のページで予定を押すと、押した点が紙に残る。忙しい端末では週でも残る（直しの役が見つけた） | カードの後から届く点も消す。§3.2・0r-93 |
| 過ぎた予定の字の濃さが足りない（3.83:1・4.47:1） | 描いた色で 4.5:1 以上、7:1 以上。§3.13・0r-92 |
| メモの行の間が見本の約 1.25 倍で、折り返しと改行が見分けられない | 行の送りは字の大きさの 1.85 倍、段落の後に 0.35 倍。§3.7 |
| 直した紙の端が終日の帯の縁とちょうど重なると、縁の線が 1 画素の行だけ欠ける | 1 px 広く描いて切る。§3.12 |
| 透明度を下げる時に予定の影が無い事を見るテストが無い | 足した（RF-80）。§5.7 |
| カードの上の数（「2 / 6」）の幅が決まっておらず、長い言葉で切れうる | 字の本当の幅から。10 の言葉を単体で測る。§3.5 |
| 年からのカードの余白の罫が、iPhone で細かく、下の縁と 2 重に見える | 28 pt より狭い時は 1 本おき、最後の罫は引かない。§3.10 |
| 日のカードで「札 2」だけが次の行に落ちる | 「この日のページへ」を下の行へ。§3.6 |
| 節の題と中身の間が節ごとに違う | どの節も 10 pt。§3.6 |
| 予定のカードにカレンダーの名前が 2 回出る | 札から外した。§3.7 |
| 年の今日の枠が、板の丸い角と合わない | 板の面に沿わせた。§3.12 |
| iPad の立体の UI テストの 2 回目の上限 540 秒が足りない見込み | 840 秒、段は 40 分。§6.1 |
| 遅い機械で押しが 250 ms を超えると、不具合が無くても UI テストが落ちる | 長くなった押しだけ押し直す。§5.5 |
| 古い版の読みが、確かめの数が少なくても緑になる | error にする。§5.4 |
| 暗い週の見出しと終日の欄が、写真に写らない | 1 枚足して 29 枚。§6.5 |
| 年の写真に、写真・PDF・札だけの日の板が写らない | 年の写真にも項目を置く。§6.5 |

- **確かめ**（`r18-w-on17` 600d82cb。シミュレータは iPhone 17 と iPad 13、どちらも iOS 27.2。アプリのコードは 38c6a84e と同じで、その後の 1 つはテストの速さだけ）:
  - 組み立て: アプリ 183 ファイル・テスト 225 ファイル、新しい警告 0。出荷の形の型の確かめも 0。
  - 凍結の表 219 行が同じ。`lint.py`・`build.py --check` は ok。Kit のテストは落ち 0、KitChecks 136,037。
  - 単体の一式（`StoreKitSessionTests` を除く 2,535 本。38c6a84e で）: iPhone も iPad も落ち 0。その後に替えた `ReliefDrawnTests` の 4 本は、頭の形で 2 台とも落ち 0。
  - 新しい UI テスト: iPhone 8 本・iPad 5 本（残り 3 本は iPhone だけの物）が通り、`ItemsUITests` 6 本も 2 台で通った。触った所を通る 1.7 までの UI テスト（iPhone）は、`YearTapUITests`・`HeaderAndPaperUITests`・`EventDragUITests`・`MemoPaperUITests` が通り、`EraserAndBelowDayUITests` は 8 本のうち 1 本が落ちた（下）。
  - 「指でも書く」で線を書き、0.4〜0.5 秒後に点を打つ（iPhone、月）: 中身のある日 5 回・無い日 5 回の 10 回とも、線も点も残り、カードは開かない。
  - 写真 29 枚を撮り直し、直しで替わった所を目で見た。
- **見つけて、直していない物**:
  - 終日の欄の見本の手書きが、iPad の週の写真で 1 回だけ写らなかった（同じ写真を続けて 110 枚撮ると、全部写った。111 枚のうち 1 枚）。1.5.1 の L74・L75（PencilKit がまれに描かない）と似た出方だが、原因は不明【推定】。終日の欄の見本は、写らない時は撮り直して比べる。
  - `EraserAndBelowDayUITests.testLassoAroundHandwritingBelow24ShowsTheNotice` が、手元の iOS 27.2 のシミュレータで時々落ちる（13 回のうち 5 回）。**1.7 のコード（c08419ca）だけでも同じ落ち方をする**（6 回のうち 2 回）【事実】。合成の投げなわ 1.2 秒が、10〜60 ms で届くため。1.8 の物ではない。CI で同じ事が起きるかは見ていない。
- **していない事**: 実機、Apple Pencil、VoiceOver の声、Duo、CI、`StoreKitSessionTests`、本物の iCloud。
- **この後に続く物**: 影・側面の形と描く速さ（枝 `r18-w-speed`。別の役）を `r18-w-on17` に取り込む。`git merge-tree` では、ぶつかる所は無い。取り込むと `ReliefPaper.shadow(of:relief:zoom:)` に `kind:` が付くので、`ReliefEventsOnItemsTests.testReduceTransparencyDrawsNoShadow` の呼び出しに `kind: .week` を足す。
