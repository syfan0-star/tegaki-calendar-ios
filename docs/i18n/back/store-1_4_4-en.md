# ストア 1.4.4 の逆翻訳（en：新機能の文・審査メモの 1.4.4 の段・SUPPORT.en.md の新しい FAQ と替わった文）

> **判定の後の追記（2026-11-30）**: 判定 J の後に、新機能の文の 1 つ目の点の 3 文目（頭と括弧）、審査メモの 1 の 2 文目（括弧）、SUPPORT.en の S.c.5b（括弧）を替えました。替えた 3 文の 2 回目の逆翻訳は、このファイルの最後の節「2 回目」です（直しの役が書いた弱い形。判定は [REVIEW.md](../REVIEW.md) の 21）。下の 1 回目の表は替える前の字のままです。

D2 の R（元を見ない逆翻訳の役の Claude）が、日本語の元を見ずに訳し戻した表です（2026-11-30 18:35〜 JST に書いた）。R はこの仕事の間、日本語の元を一度も開いていません。元との照らし合わせ（○・△・×）は R の仕事に入れていないので、このファイルにはありません（判定はリードが [REVIEW.md](../REVIEW.md) の 1.4.4 の節で行う）。母語の人の確認ではありません。10 の訳の新機能の文は [store-1_4_4.md](store-1_4_4.md) です。

- **R が読んだもの**（逆翻訳を書く前。どれも枝 `r144-w-d2` の 2cff4ec）: `docs/store/en-US/whatsnew.txt` を丸ごと（123987d からの差分も）。`docs/store/review-note.txt` を丸ごと（ひらがな・カタカナを含む行は機械で伏せて読んだ。ファイル全体で伏せた行は 2。最後の日本語の要約の行）と、123987d からの差分（同じく伏せた。英語で替わったのは「What is new in 1.4.4」の段だけ）。`docs/SUPPORT.en.md` の 123987d からの差分（日本語の字を含む行は機械で伏せて読んだ。伏せた行は 0）と、見出しの一覧と、替わった所のまわりの英語の段落（月と年の横つなぎの FAQ の頭、拡大と縮小の FAQ、メモの紙の FAQ、1 ページに書ける量の FAQ、版が違うときの FAQ、News とファイルの最後）。替わった 2 つの段落（月のページの最後の点と、既知の制限の「Handwriting across cells」の行）は、前の英語と文ごとに機械で照らし、新しい文と替わった文だけを訳し戻した（同じ字の文は訳していない）。
- **読んでいないもの**: 日本語の元（`docs/store/source-ja`・`docs/store/ja`、`docs/SUPPORT.md`、審査メモの日本語の要約）、契約 `docs/R1_4_4_CONTRACT.md`（どの節も開いていない）、`docs/i18n/GLOSSARY.md`、`docs/store/PROPOSALS_1_4_4.md`、この枝の `docs/store/README.md` と `docs/store/locales.json`、記録 `docs/R1_4_4.md`、`docs/i18n/REVIEW.md`、アプリの字（`tools/l10n`・`Localizable.xcstrings`。日本語も en の訳も）、W の報告。
- **先に目に入ったもの**: [store-1_4_4.md](store-1_4_4.md) の頭の 1〜4 と同じです。とくに、この役への指示の文（英語）に「月と年のページで手書きで行が伸びない。マスを越えて書いたものは書いた所に出る。予定では今も行が高くなる。古い版の端末では今も行が伸びる。PDF の変更は契約のとおり」とありました。英語の字からも同じに読めるので、表は字だけから訳し戻しましたが、この 5 つにあたる所は、元を見ない逆翻訳として少し弱い物です。
- アプリの語（引用符つきの名前と、設定の道の名前）は、英語の字のあとに R の訳を（）で添えました。アプリの字を見ていないので、（）の中はアプリの ja の字と違ってかまいません。
- 文は 1 つずつ訳し戻し、文の数と順を英語と同じにしました。cell は「マス」、row は「行」、notes area は「メモ欄」、event は「予定」、stroke は「線」、lasso は「投げ縄」と訳し戻しました。

## 新機能の文（`docs/store/en-US/whatsnew.txt`）

1.4.3 の 4 つの点（月と年の横つなぎ・等倍・中国の 2027 年・iPad と iPhone の両方を）は全部外れ、3 つの点になった。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| 1.4.4.W1.en-US | • On month and year pages, cells (rows) no longer get taller from your handwriting. Writing no longer makes characters move afterward and look split apart (as before, they may shift slightly when more events make a row taller). Writing that goes past a cell appears where you wrote it, overlapping the cell below or the notes area. | ・月と年のページでは、マス（行）が、あなたの手書きによって高くなることは、もうありません。書くことで、字が後から動いて、分かれて見えることは、もうありません（今までどおり、予定が増えて行が高くなると、字が少しずれることがあります）。マスを越えて書いたものは、書いた所に出て、下のマスかメモ欄（notes area）に重なります。 | 「cells (rows)」は、マスと、そのマスの並ぶ行を同じ物として言っている（マスは行の一部なので、少し不思議な並べ方だが、意味は通る）。afterward は「後から（書き終えた後に）」。2 文目に「so（だから）」が無い（10 の訳にはある。store-1_4_4.md の気づきの 2）。3 文目は年のページの 31 日の下では当たらない（下の気づきの 1） |
| 1.4.4.W2.en-US | • On days with many events, rows still get taller as before, so every all-day event is shown. | ・予定の多い日は、今までどおり、行は今も高くなるので、終日の予定がどれも出ます。 | 「still」と「as before」が重なっている（意味は同じ方向）。時刻のある予定のことは書いていない |
| 1.4.4.W3.en-US ＊ | • Please update both your iPad and your iPhone to this version. On older versions, rows get taller to fit writing that goes past a cell, and parts of characters may look out of place (your handwriting itself does not change). | ・iPad と iPhone の両方を、この版に更新してください。古い版では、マスを越えて書いたものが入るように行が高くなり、字の一部が、ずれて見えることがあります（手書きそのものは変わりません）。 | 1 文目は 1.4.3 の最後の点の 1 文目と 1 字も同じ（＊ は store-1_4_4.md と同じわけ）。「古い版」がどの版までか（SUPPORT.en では 1.4.3 以前）は書いていない。look out of place は「場違いに見える・ずれて見える」 |
| 1.4.4.AI.en-US | Translations were made with AI and have not yet been reviewed by native speakers. Please tell us about mistakes. | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | 1.4.3（123987d）と 1 字も同じ。参考 |

## 審査メモ（`review-note.txt` の「What is new in 1.4.4」）

見出し「What is new in 1.4.4」は「1.4.4 の新しいこと」。文ごとに分けました（a・b…は R が付けた印で、ファイルには無い）。審査メモ全体は 3,355 字（3,605 バイト。機械で数えた。日本語の要約の行も入る）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| RN144.1a | 1. On month and year pages, handwriting alone no longer makes a row taller or moves what is below it. | 1. 月と年のページでは、手書きだけで、行が高くなったり、その下にあるものが動いたりすることは、もうありません。 | 「alone（だけで）」は、予定と一緒なら今も高くなる、という含み（1c で言っている） |
| RN144.1b | Writing that goes past the bottom of a cell stays where it was written and overlaps the cell below (in a month's last week, the notes area). | マスの下の端を越えて書いたものは、書いた所にとどまり、下のマスに重なります（月の最後の週では、メモ欄に）。 | 年のページの最後の行（31 日）の下のこと（SUPPORT.en の S.c.5a・S.c.5b では、紙の下に書いたものは出ない）は書いていない |
| RN144.1c | Rows still grow for events, so every all-day event stays visible (as before, a row that grows for events can still shift strokes that cross into it). | 行は、予定のためには今も伸びるので、終日の予定はどれも見えたままです（今までどおり、予定のために伸びる行は、その行の中へまたいで入ってくる線を、今もずらすことがあります）。 | 「strokes that cross into it」は、行の境をまたいでその行に入る線と読んだ。SUPPORT.en（S.c.3b）は「下の行が保存された線と一緒に下へ動くので、境の線をまたいだ字がずれて見える」で、どちらの行から見た言い方かが少し違うが、同じ事と読める |
| RN144.2 | 2. To check: open a month page, write a large character across the bottom line of a day cell, lift the pencil (or finger) and wait a second: the row keeps its height and the character keeps its shape. | 2. 確かめ方: 月のページを開き、日のマスの下の線をまたいで大きな字を 1 つ書き、ペンシル（または指）を離して、1 秒（少し）待ってください: 行は高さを保ち、字は形を保ちます。 | 「wait a second」は「1 秒待つ」とも「少し待つ」とも読める。指で書くときに "Use Finger"（指を使う）をオンにしておくことは、この項には無い（同じメモの後の段落にある）。年のページの確かめ方は無い |
| RN144.3 | 3. Unchanged: data (App Privacy stays "Data Not Collected"), handwriting storage, purchases and the age rating. | 3. 変わらないもの: データ（App のプライバシーは「データの収集なし」のまま）、手書きの保存、購入、年齢区分。 | 1.4.3 の 4 と番号のほかは 1 字も同じ（機械で照らした）。参考 |

## SUPPORT.en.md

### What happens when I write past a cell on month and year pages?（月と年のページで、マスを越えて書くと、どうなりますか？）

新しい FAQ です（「How do I keep writing onto the neighboring page on month and year pages?」の後、「How do I zoom in and out?」の前）。頭の段落の 4 文（S.c.0a〜0d）と、8 つの点（S.c.1〜8）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.c.0a | From version 1.4.4, on month and year pages, your handwriting does not change the height of the cells (rows). | バージョン 1.4.4 から、月と年のページでは、手書きでマス（行）の高さは変わりません。 | なし |
| S.c.0b | The part you write past a cell appears just where you wrote it, overlapping the cell below (in the last week of a month page, it overlaps the notes area at the bottom). | マスを越えて書いた部分は、ちょうど書いた所に出て、下のマスに重なります（月のページの最後の週では、下のメモ欄に重なります）。 | 年のページの 31 日の下は S.c.5a・5b で別に言っている |
| S.c.0c | It also overlaps date numbers and event bars. | 日付の数字や予定の帯（バー）にも重なります。 | 下のマスの日付の数字と予定の帯、と読める。「event bars」は SUPPORT.en ではこの文が初めて（前の 123987d には 0 回。機械で数えた）。アプリの中の呼び名とそろっているかは R には分からない |
| S.c.0d | Writing does not make a row taller or move the rows below. | 書いても、行は高くならず、下の行も動きません。 | なし |
| S.c.1a | Each stroke is saved in the cell where the middle of the stroke is. | 線は 1 本ずつ、その線のまん中があるマスに保存されます。 | 「middle of the stroke」が、線の長さの半分の点か、線を囲む四角のまん中かは書いていない（ページをまたぐ線の FAQ・既知の制限でも同じ言い方。前から） |
| S.c.1b | The lower part of a character may belong to the cell of the day below. | 字の下の部分が、下の日のマスのものになることがあります。 | 「belong to」は「そのマスに保存される」と読んだ。そうなると何が起きるか（予定で行が伸びたときに字の上と下が離れる、など）は S.c.3b から読む |
| S.c.2a | To write in a small cell, spread two fingers to zoom in first, and write a little smaller so that your writing fits more easily. | 小さなマスに書くには、先に 2 本の指を広げて拡大し、手書きが入りやすいように、少し小さめに書いてください。 | なし |
| S.c.2b | You can circle writing that goes past a cell with the lasso and move it. | マスを越えた手書きは、投げ縄で囲んで動かせます。 | lasso は前からの SUPPORT.en の語（前の 123987d に 1 回） |
| S.c.3a | On days with many events, rows still get taller, as before (all-day events are all shown). | 予定の多い日は、今までどおり、行は今も高くなります（終日の予定は全部出ます）。 | 新機能の文の 2 つ目の点と同じ中身 |
| S.c.3b | When events make a row taller, the rows below it move down together with the strokes saved in them, so a character written across the line between them may look slightly out of place (see “Known limitations” below). | 予定で行が高くなると、その下の行は、そこに保存された線と一緒に下へ動くので、その間の線をまたいで書いた字が、少しずれて見えることがあります（下の「Known limitations」（既知の制限）を見てください）。 | 「the line between them」の line は、行と行の境の線（手書きの線ではない）と読んだ。stroke（手書きの線）と line（境の線）を英語では書き分けているが、日本語に戻すとどちらも「線」になる |
| S.c.3c | When you delete events and a row becomes shorter, what you wrote low in that row overlaps the cell below. | 予定を消して行が低くなると、その行の下の方に書いたものは、下のマスに重なります。 | なし |
| S.c.4 | Rows that grew to fit your handwriting on an earlier version (1.4.3 or earlier) do not grow in version 1.4.4, so what you wrote there overlaps the cell below or the notes area (it has not been deleted). | 前のバージョン（1.4.3 以前）で手書きに合わせて伸びた行は、バージョン 1.4.4 では伸びないので、そこに書いたものは、下のマスかメモ欄に重なります（消されたのではありません）。 | 「do not grow」は「1.4.4 では伸びた形にならない」と読んだ |
| S.c.5a | On year pages, the bottom of the last row (the 31st) is the bottom of the paper. | 年のページでは、最後の行（31 日）の下の端が、紙の下の端です。 | なし |
| S.c.5b | What you write below it does not appear (if the middle of a stroke is below the paper, the whole stroke disappears when you finish writing it). | それより下に書いたものは出ません（線のまん中が紙より下にあると、書き終えたとき、その線が丸ごと消えます）。 | 「disappears（消える）」が、見えないだけで保存されているのか、残らないのかは書いていない。↶ で戻せるかも書いていない（S.c.5d の投げ縄のときは「↶ で戻せる」とある）。書いた人には、書いたものが無くなったと読める（下の気づきの 2） |
| S.c.5c | In the cells of the 31st, spread two fingers to zoom in first, and write a little smaller. | 31 日のマスでは、先に 2 本の指を広げて拡大し、少し小さめに書いてください。 | なし |
| S.c.5d | If you use the lasso to move strokes on a year page below the bottom of the paper, they can no longer be seen (you can bring them back with ↶). | 年のページで、投げ縄で線を紙の下の端より下へ動かすと、その線はもう見えなくなります（↶ で戻せます）。 | ↶ は取り消しのボタンと読んだ（名前は書いていない）。取り消せるのは動かした直後だけか、あとからでもかは書いていない |
| S.c.6 | On year pages, writing in the rows of days near the end of a month (the 26th to the 31st) that you made much taller on an earlier version may now be below the bottom of the paper and not be visible (it has not been deleted, and it is visible on a device with version 1.4.3 or earlier). | 年のページでは、前のバージョンで（書いて）ずっと高くした、月の終わり近くの日（26 日〜31 日）の行の中の手書きは、今は紙の下の端より下になって、見えないことがあります（消されたのではなく、バージョン 1.4.3 以前の端末では見えます）。 | 「that you made much taller」は行に掛かると読んだ（手書きに掛かるとは読みにくい）。1.4.4 の端末で、その手書きを紙の上へ戻す道（投げ縄など）があるかは書いていない（下の気づきの 3） |
| S.c.7a | A PDF of a month page made with “This Page as PDF” still includes what you wrote, as before, including the parts over the notes area. | “This Page as PDF”（このページを PDF に）で作った月のページの PDF には、今までどおり、メモ欄に重なった部分も含めて、書いたものが入ります。 | なし |
| S.c.7b | A PDF of a year page goes down to the bottom of the last row (the 31st), as on the screen. | 年のページの PDF は、画面と同じように、最後の行（31 日）の下の端までです。 | これが 1.4.4 からの変わりかどうか（「from version 1.4.4」）は書いていない。紙より下の手書きは PDF にも入らない、と読める |
| S.c.8a | On a device with version 1.4.3 or earlier, rows on the same page still get taller to fit writing that goes past a cell, as before, and parts of characters may look out of place (the data is the same). | バージョン 1.4.3 以前の端末では、同じページでも、今までどおり、マスを越えて書いたものに合わせて行が高くなり、字の一部がずれて見えることがあります（データは同じです）。 | 「rows on the same page」の「same」は、1.4.4 で見ているのと同じページ、と読んだ（何と同じかは字に無い） |
| S.c.8b | Please update both your iPad and your iPhone to the latest version. | iPad と iPhone の両方を、最新のバージョンに更新してください。 | 既知の制限の行の文と 1 字も同じ（SUPPORT.en の中でこの文は 2 回から 3 回になった。機械で数えた） |

### How do I keep writing onto the neighboring page on month and year pages?（月と年のページで、隣のページへ続けて書くには？）の「On month pages:」の最後の点の替わった 2 文と足した 1 文

1 文目を替え（「or less writing」を外した）、2 文目は前の字のまま、3 文目を替え、4 文目を足した（機械で照らした）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.m6a | In a month whose calendar is shorter than the neighboring month's because it has fewer events, the bottom row grows so that the notes areas line up (what you wrote in the notes area moves down with it, so your writing and the lines stay together). | 予定が少ないために、カレンダーが隣の月のものより短い月では、メモ欄がそろうように、いちばん下の行が伸びます（メモ欄に書いたものもそれと一緒に下へ動くので、手書きと罫線は離れません）。 | 前の字の「または書いたものが少ないために」が無くなった。短くなるわけは予定の量だけを書いている（週の行の数が月によって違うときのことは、1.4.3 のときと同じく書いていない） |
| S.m6c | When pages are shown one at a time (when “Join Neighboring Pages Sideways” is turned off), that row does not grow, so what you wrote in the grown part overlaps the notes area below it (from version 1.4.4). | ページが 1 枚ずつ出るとき（“Join Neighboring Pages Sideways”（隣のページと横につなぐ）をオフにしたとき）は、その行は伸びないので、伸びた部分に書いたものは、その下のメモ欄に重なります（バージョン 1.4.4 から）。 | 1 枚ずつのときは行が伸びないので、「the grown part（伸びた部分）」は「横につないだときに伸びる部分」と読む必要がある。「(from version 1.4.4)」は文の全体に掛かると読んだ。前の字の「またはバージョン 1.4.2 以前の端末で」は外れ、次の文に移った |
| S.m6d | On a device with version 1.4.3 or earlier, that row grows to fit what you wrote there. | バージョン 1.4.3 以前の端末では、その行は、そこに書いたものに合わせて伸びます。 | 1 枚ずつのときの話の続きと読める（横につないだときの 1.4.3 の端末でも同じかは、この文だけでは分からない） |

### What if my iPad and iPhone have different versions?（iPad と iPhone の版が違うときは？）の足した 1 段落

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.v.2a | On month and year pages, version 1.4.4 shows a stroke written past a cell over the cell below or the notes area, without making the row taller. | 月と年のページでは、バージョン 1.4.4 は、マスを越えて書いた線を、行を高くせずに、下のマスかメモ欄の上に重ねて出します。 | なし |
| S.v.2b | On a device with version 1.4.3 or earlier, the row still gets taller to fit that stroke, as before, and parts of characters may look out of place (the data is the same). | バージョン 1.4.3 以前の端末では、今までどおり、その線に合わせて行が今も高くなり、字の一部がずれて見えることがあります（データは同じです）。 | S.c.8a とほぼ同じ中身 |

### Known limitations（既知の制限）の「Handwriting across cells」の行の足した 1 文

3 文目に足した（ほかの 10 文は前の字のまま。機械で照らした）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.l.4 | From version 1.4.4, on month and year pages, handwriting does not change the height of the cells (on a device with version 1.4.3 or earlier, it still does). | バージョン 1.4.4 から、月と年のページでは、手書きでマスの高さは変わりません（バージョン 1.4.3 以前の端末では、今も変わります）。 | 前の 2 文目「終日の予定が増えてマスの高さが変わると、マスの境をまたいだ線が少しずれて見えることがある」の後なので、「予定では今も変わるが、手書きでは変わらない」とつながって読める |

## R の気づき（リードへ。直していない）

1. **新機能の文の 1 つ目の点と年のページの 31 日**: 1 つ目の点（en-US と 10 の訳）は「マスを越えて書いたものは書いた所に出る」と月と年の両方について言うが、SUPPORT.en の S.c.5a・5b では、年のページの 31 日より下に書いたものは出ない（線が丸ごと消える）。新機能の文にも審査メモにも、年のページの紙の下の端のことは無い。言い過ぎと読まれないか、判定で中身と照らしてほしい。
2. **S.c.5b の「消える」**: 紙より下に書いた線が、保存されて見えないだけなのか、残らないのか、↶ で戻せるのかが書いていない。S.c.5d（投げ縄で下へ動かした線は ↶ で戻せる）と S.c.6（前の版の手書きは消されていない）とは書き方が違うので、読む人は「書いたものが無くなった」と受け取るかもしれない。
3. **S.c.6 の戻し方**: 1.4.4 の端末で、紙の下になった 26〜31 日の手書きを見る（戻す）道は「1.4.3 以前の端末では見える」だけ。1.4.4 の端末でできること（あれば）は書いていない。
4. **PDF**: 年のページの PDF が「最後の行の下の端まで」（S.c.7b）なのが 1.4.4 からの変わりかどうかが、字からは分からない。新機能の文と審査メモには PDF のことは無い。
5. **審査メモの確かめ方**: 月のページだけで、年のページの確かめ方は無い。「wait a second」は 1 秒とも少しとも読める。指で書くときの "Use Finger" のことは、この項には無い（後の段落にある）。
6. **変わっていない文で、気になったもの**（R が読んだまわりの英語。差分には無い）: 拡大と縮小の FAQ の「Pages with many events or a lot of handwriting can be scrolled down」は、1.4.4 の月と年のページでは手書きでページが高くならないので、「a lot of handwriting」は日と週のページ（または 1.4.3 以前）だけに当たるように読める。直すかどうかは、リードが中身と照らしてほしい。同じ段落の「Month and year pages open at the same size, no matter how many events or how much handwriting they have」は 1.4.4 でもそのまま合うと読める。
7. **語**: 「event bars」（S.c.0c）は SUPPORT.en で初めて出る語。stroke（手書きの線）と line（マスの境の線、S.c.3b・RN144.2）は英語では書き分けているが、日本語に戻すとどちらも「線」になる。

## 2 回目（2026-11-30 18:55〜 JST。判定の後に替えた英語の 3 文だけ）

判定 J の指摘のうち、英語の字を替えた所です（[REVIEW.md](../REVIEW.md) の 21。F1・F4: 新機能の文の 1 つ目の点の 3 文目の頭と括弧、F2: 審査メモの 1 の 2 文目の括弧、F3: SUPPORT.en の S.c.5b の括弧）。上の 1 回目の表は、替える前の字のまま残しています（記録）。

- **誰が訳し戻したか（正直に書きます）**: 2 回目は、直しの役（W をもう一度した Claude）が、替えた後の英語の字だけを見て、文の字から読めることだけで訳し戻しました。ただ、**この Claude は直す前に日本語の元（`docs/store/source-ja/whatsnew.txt`・`docs/SUPPORT.md`・審査メモの日本語の要約）と判定の指摘と 1 回目の逆翻訳を読み、英語の字も自分で書いています**。だから 1 回目の R より弱い、元を見ない逆翻訳です（REVIEW.md の 18.x・20 と同じ形）。この作業の場には、別の Claude を立てる道具がありませんでした。別の Claude の 2 回目が要るとリードが決めたときは、下の表の id と「訳」の列だけを渡せます。
- 字はファイルから機械で写しました。en-GB・en-AU・en-CA は en-US と同じ字です。

| id | 訳（2 回目に読んだ字） | 元を見ない逆翻訳（2 回目） | 注 |
| --- | --- | --- | --- |
| 1.4.4.W1.en-US（2 回目。3 文目） | What you write past a cell appears where you wrote it, overlapping the cell below or the notes area (on year pages, the bottom of the row for the 31st is the bottom of the paper, and what you write below it does not appear). | マスを越えて書いたものは、書いた所に出て、下のマスかメモ欄（notes area）に重なります（年のページでは、31 日の行の下の端が紙の下の端で、その下に書いたものは出ません）。 | 文の頭が「What you write（あなたが書くもの）」になり、2 文目の「Writing（書くこと）」と主語が分かれた。括弧の「the bottom of the paper」「what you write below it does not appear」は SUPPORT.en の S.c.5a・5b と同じ言い方。「What you write」が 1 文の中で 2 回出るが、どちらも「書いたもの」で意味はぶつからない。en-GB・en-AU・en-CA も同じ字 |
| RN144.1b（2 回目） | Writing that goes past the bottom of a cell stays where it was written and overlaps the cell below (in a month's last week, the notes area; on a year page, the row for the 31st ends at the bottom of the paper, and nothing below it appears). | マスの下の端を越えて書いたものは、書いた所にとどまり、下のマスに重なります（月の最後の週では、メモ欄に。年のページでは、31 日の行は紙の下の端で終わり、その下には何も出ません）。 | 括弧の後半で、年のページの 31 日の下に書いたものは出ないと読める。「nothing below it appears」の it は「the row for the 31st」 |
| S.c.5b（2 回目） | What you write below it does not appear (if the middle of a stroke is below the paper, the whole stroke disappears when you finish writing it and is not kept). | それより下に書いたものは出ません（線の真ん中が紙より下にあると、書き終えたときに、その線が丸ごと消え、残されません）。 | 「is not kept」で、見えないだけではなく、保存されない（残らない）と読める。すぐ前後の点の「it has not been deleted（消されたのではありません）」と書き分けが付いた。↶ で戻せるかは書いていない（S.c.5d の投げ縄のときだけ書いてある） |
