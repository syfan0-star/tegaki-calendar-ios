# 1.4.4 の店と Web の文の字の選び（本人の確認ページで見せる）

**対象の版: 1.4.4**（契約 [R1_4_4_CONTRACT.md](../R1_4_4_CONTRACT.md) の第 2 版。月と年のページで、手書きしてもマス（行）の高さを広げない）。ここにある字は、どれもまだ Connect にも Web にも入れていない。本人の確認ページ（契約 §0.4）で全部の行を見せ、「この内容で入れてよい」をもらってから入れる（契約 §7.2。その言葉は全部の組み合わせに効く）。

**本人の 8 つの問い（契約 §0.4）の答えはまだ無い**ので、文は全部、既定（1 はみ出した字はそのまま見せる（案 A）・2 予定で行が広がるのは今のまま・3 前に広がった行の字は重ねて見せる・4 メモ欄は今のまま・5 PDF に出す・6 設定は付けない・7 版は 1.4.4）の形で書いた。既定と違う答えが来たときに替わる文は §5 にまとめた。

§1 は新機能の文（契約 §7.2）、§2 は審査メモ（§7.3）、§3 は SUPPORT 日英（§7.4）、§4 は GLOSSARY の新しい §8、§5 は本人の答えが既定と違うとき、§6 は確かめたこととまだのこと。書いた人は D2 の役 W（新機能の文と審査メモの A、訳の X も兼ねた。2026-11-30、枝 `r144-w-d2`、手元だけ）。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §2（マス・予定）・§6（メモ欄）・§8（1.4.4 の語）。

## 1. 新機能の文

### 1.1 ja と source-ja（契約の字に 3 か所の字を足した。3 つ目は判定の後）

- `ja/whatsnew.txt` は契約 §7.2 の 3 つの `>` の行を機械で写し、**3 か所に字を足した**（下の表。(a)・(b) は W、(c) は判定（[REVIEW.md](../i18n/REVIEW.md) の 21 の F1）の後に直しの役が足した。足したのは字だけで、消した字は無い。機械で比べて、契約の字との違いがこの 3 つの挿入だけであることを確かめた）。3 つ目の点（K-8 の文の 1.4.4 の形）は契約の字のまま。
- `source-ja/whatsnew.txt` は ja と同じ 3 つの点 → 空の行 → 訳についての 1 行（1.4.3 と 1 字も同じ。機械で照らした）。
- 字数（L-9 の数え方。ファイルの末尾の改行 1 つを除く）: ja 318・source-ja 363（判定の前は 277・322）。ファイルのバイト（`wc -c`）: ja 919・source-ja 1,042（判定の前は 802・925）。

| 所 | 契約の字 | 入れた字 | 理由 |
| --- | --- | --- | --- |
| (a) 1 つ目の点の最後の文 | 書いたとおりに下のマスに重なって見えます | 書いたとおりに下のマス**やメモ欄**に重なって見えます | 月のいちばん下の週の下はマスではなく、下のメモ欄（契約 §3.5「月: いちばん下の週の線はメモ欄（最初から 6,000 lu）に重なって見える」、§0.1、§3.7 の A4）。契約の字のままだと、月の最後の週（どの月にもある）で書いたときにどこに重なるかが書かれない。「メモ欄」は 1.4.3 の新機能の文の「下のメモ欄」と同じ語（GLOSSARY §7 の 7 行目）。年の 31 日の行の下（紙の外）には、マスもメモ欄も無い（その所は (c) で言う） |
| (c) 1 つ目の点の最後の文の終わり（判定の後） | （無し） | 下のマスやメモ欄に重なって見えます**（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）** | 判定の F1（should）。この文は「はみ出して書いた所は書いたとおりに見える」と月と年の両方について言い切るが、年の 31 日の行（1・3・5・7・8・10・12 月の 7 つのマス）の下の端は紙の下の端で、そこより下に書いた所は描かれず、線の真ん中が紙の外ならペンを離したときに捨てられる（契約 §0.1・§0.2・§0.6・§3.5 の 2）。1.4.3 までは行が広がって残ったので、1.4.4 で悪くなる所。言い切りのままだと言い過ぎになるので、点の数は 3 のまま（0h-22）括弧を 1 つ足した。年のマスは小さく（Pro 13 縦で約 7 mm、契約 §0.6）、31 日に書いて下へはみ出すことは十分ありうる。字は判定の案のまま |
| (b) 2 つ目の点 | 行が広がって、予定が全部見えます | 行が広がって、**終日の**予定が全部見えます | 月のマスの時刻の予定は、3 つを超えると 2 つと「+n件」のチップにまとめる（`TegakiKit/Sources/Layout/MonthLayoutEngine.swift` の `shownChipCount`、`PaperSpec.timedChipCap` = 3）。行が広がるのは今のまま（チップの数でも広がる）だが、「予定が全部見えます」は時刻の予定について言い過ぎになる。全部見えると言えるのは終日の予定で、店の説明の「終日の予定は省略せずに全部表示します」、契約 §0.4 の問い 2 の理由、審査メモの英語 every all-day event stays visible と同じ範囲 |

- 1 つ目の点の 2 文目「書いたことで、字が後から動いて割れて見えることは無くなります（予定が増えて行が広がったときは、これまでどおり少しずれることがあります）」は、契約の字のまま。1.4.4 の端末では書いたことで何も動かない（契約 §3.4 の A1・A3。動きは 0）。古い版の端末で割れて見えることは 3 つ目の点が言う。予定によるずれは括弧が言う（契約 §0.6・§3.4）。
- 3 つ目の点の「古い版では、マスからはみ出して書いた所に合わせて行が広がり」は、1.0〜1.4.3 の計算の部品の式（`inkBottom + 12`、契約 §3.1・§3.7）のとおり。「（書いたものは変わりません）」は、保存の形を変えないこと（契約 §0.2・§4）。
- 新機能の文に書かなかったこと（言い過ぎにも言い足りなさにもならないように、店の文では触れず、SUPPORT の新しい FAQ に書いた。§3）: 年の 31 日の行の下（紙の外）に書いた線がペンを離したときに捨てられること（見えないことは (c) の括弧で言う）、前の版で年の 26〜31 日の行を大きく広げて書いた字が紙の外になりうること、予定を消して行が縮むと字が下に重なること、PDF の範囲。契約 0h-22 の「3 つの点」を守り、点は足していない。

### 1.2 訳の字の選び（11 組）

1 つ目と 2 つ目の点は新しく訳した。3 つ目の点は、1 文目（「iPad と iPhone の両方をこの版にしてください。」）と 2 文目の出だし（「古い版では、」）に、1.4.3 の 4 つ目の点（同じ ja。1.3 の K-8 の点から使ってきた字）の各言語の字を 1 バイトも替えずに使い、その後ろを新しく訳した（機械で照らした）。訳についての 1 行は 1.4.3 の各フォルダの最後の行と 1 字も同じ。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`。フォルダは無い）。es-ES は es-MX と同じ字で、1 つ目の点の「書いた場所」の過去の形だけを lo ha escrito にした（es-MX は lo escribió）。pt-PT は別に書いた（deixa de、continuam a ficar、tal como antes、para além de、deslocar-se ligeiramente、o escreveu）。

| ja の語 | 選んだ語（どの語にそろえたか） |
| --- | --- |
| マス | アプリの `onboarding.dayPageTap`（「マスを指でダブルタップ」）と `settings.weekStart.confirm.message.*`（「同じ日付のマスに移ります」）の各言語の字（GLOSSARY §2 の「前後の月の日のマス」と同じ）: en cell、zh 格子、ko 칸、fr case、de Feld、it casella、es casilla、pt célula。機械で照らした |
| 行（マス（行）・行が広がる） | アプリの字に無いので GLOSSARY §8 の 2 行目で決めた: en row、zh-Hans 行、**zh-Hant 橫列**（台湾の「列」（横）・「行」（縦）は中国本土と逆なので、どの読み手にも横と分かる語）、ko 줄、fr ligne、de Zeile、it riga、es fila、pt linha。「マス（行）」の括弧の形は ja のまま、どの言語も括弧で添えた |
| 高さが広がる・行が広がる | 高さが増える語（GLOSSARY §8 の 3・4 行目）: en get taller、zh 变高・變高、ko 높아지다、fr s’agrandir（1 つ目の点は en hauteur を添えた）、de höher werden、it diventare più alto／rendere più alto、es hacerse más alto、pt ficar mais alto（pt-BR は deixar mais altas、pt-PT は tornar mais altas）。「広がる」を横に広がると読まれないように、どの言語も「高く」の語にした |
| 手書きしても | 1 つ目の点の主語を手書きにした形（en from your handwriting、zh 手写内容不会再使…、de durch Ihre Handschrift、it la scrittura a mano non rende…、es la escritura a mano ya no hace…、pt a escrita à mão não deixa mais…／deixa de tornar…）。fr は quand vous écrivez à la main、ko は 손글씨를 써도（ja と同じ「書いても」の形）。手書きの名詞は GLOSSARY §2 の語 |
| 書いたことで、字が後から動いて割れて見えることは無くなります | 字は GLOSSARY §8 の 11 行目（en character、zh・zh-Hant 字、ko 글자、fr caractère、de Zeichen、it carattere、es carácter、pt caractere）。「割れて見える」は 8 行目（en look split apart、zh 看起来断开・看起來斷開、ko 갈라져 보이다、fr paraître coupé en deux、de zerteilt aussehen、it apparire spezzato、es verse partido、pt parecer partido）。en・zh・de・it・es・pt は「書くことが字を動かさない」の形、fr は「書いた物が動かない」の形（Ce que vous écrivez ne bouge donc plus après coup…）、ko は ja と同じ「書いたことで」（쓴 것 때문에） |
| 予定が増えて行が広がったときは、これまでどおり少しずれることがあります | 「ずれる」は GLOSSARY §8 の 9 行目（en shift slightly、zh 稍有错位・稍有錯位、ko 조금 어긋나다、fr se décaler légèrement、de sich leicht verschieben、it spostarsi leggermente、es desplazarse un poco、pt se deslocar um pouco（pt-PT deslocar-se ligeiramente））。「予定が増えて」は en more events、zh 日程增多・行程增加、ko 일정이 늘어나、fr des évènements s’ajoutent、de mehr Termine、it più eventi（初めは altri eventi。「ほかの予定」とも読めるので判定の F5 で直した）、es・pt más／mais eventos。予定は GLOSSARY §2 の語 |
| マスからはみ出して書いた所 | GLOSSARY §8 の 5 行目: en writing that goes past a cell（審査メモの契約の字 goes past the bottom of a cell と同じ動詞。1 つ目の点の 3 文目の主語だけは、判定の F4 で what you write past a cell にした）、zh 超出格子书写的部分・超出格子書寫的部分、ko 칸을 벗어나서 쓴 부분、fr ce que vous écrivez au-delà d’une case、de was Sie über ein Feld hinaus schreiben、it ciò che scrive oltre una casella、es lo que escriba más allá de una casilla、pt o que você escrever além de uma célula（pt-PT o que escrever para além de） |
| 書いたとおりに | 「書いた場所に」の意味で訳した（GLOSSARY §8 の 6 行目）: en appears where you wrote it、zh 显示在书写的位置・顯示在書寫的位置、ko 쓴 그대로、fr apparaît là où vous l’avez écrit、de erscheint dort, wo Sie es geschrieben haben、it compare dove l’ha scritto、es aparece donde lo escribió（es-ES lo ha escrito）、pt aparece onde você escreveu（pt-PT onde o escreveu） |
| 下のマスやメモ欄に重なって見えます | GLOSSARY §8 の 7 行目: en overlapping the cell below or the notes area、zh 与下方的格子或备忘栏重叠・與下方的格子或備忘欄重疊（「下方的」は 1.4.3 の「下方的备忘栏」と同じ位置の語）、ko 아래 칸이나 메모 칸에 겹쳐 보여요、fr en chevauchant la case du dessous ou la zone de notes、de überlappt das Feld darunter oder den Notizbereich、it sovrapposto alla casella sotto o all’area delle note、es superpuesto a la casilla de abajo o a la zona de notas、pt sobreposto à célula de baixo ou à área de notas。メモ欄はアプリの `toast.growthCap` の語（機械で照らした）。この文の中では「下の」を 1 度だけ言い、メモ欄にも掛けた（1.4.3 の「下のメモ欄」の at the bottom などは、ここでは付けない。文が月のページの話で、メモ欄は 1 つしか無いため） |
| 予定が多い日は、これまでどおり行が広がって、終日の予定が全部見えます | 終日の予定は各言語の店の説明（`description.txt` の 8 行目「終日の予定は省略せずに全部表示します」）の語: en all-day event（every all-day event is shown）、zh-Hans 全天日程、zh-Hant 整天行程、ko 종일 일정、fr évènements sur la journée entière、de ganztägige Termine、it eventi di tutto il giorno、es eventos de todo el día、pt eventos de dia inteiro。機械で照らした |
| （年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）（1 つ目の点の括弧。判定の後） | GLOSSARY §8 の 13・14 行目と §2 の「年のページ」「紙」: en (on year pages, the bottom of the row for the 31st is the bottom of the paper, and what you write below it does not appear)（SUPPORT.en の S.c.5a・5b と同じ the bottom of the paper・What you write below it does not appear）、zh-Hans 在年页面上，31 日那一行的下边缘就是纸的边缘，在其下方书写的部分不会显示、zh-Hant 在年頁面上，31 日那一橫列的下邊緣就是紙的邊緣，在其下方書寫的部分不會顯示、ko 연 페이지에서는 31일 줄의 아래쪽 끝이 종이의 끝이라서, 그보다 아래에 쓴 부분은 보이지 않아요、fr sur les pages de l’année, le bas de la ligne du 31 est le bord du papier, et ce que vous écrivez en dessous n’apparaît pas、de auf Jahresseiten endet das Papier am unteren Rand der Zeile für den 31., und was Sie darunter schreiben, erscheint nicht（「Zeile des 31. der Rand」の形は「31.」の後で文が切れて見えるので、「紙が…で終わる」の形にした）、it nelle pagine dell’anno, il bordo inferiore della riga del 31 è il bordo della carta, e ciò che scrive sotto non compare、pt-BR nas páginas do ano, a borda inferior da linha do dia 31 é a borda do papel, e o que você escrever abaixo dela não aparece、pt-PT nas páginas do ano, o limite inferior da linha do dia 31 é o limite do papel, e o que escrever abaixo dele não aparece、es-MX・es-ES en las páginas del año, el borde inferior de la fila del día 31 es el borde del papel, y lo que escriba debajo no aparece。「見えない」は 6 行目の「見える」と同じ動詞の否定（appear・显示・보이다・apparaître・erscheinen・comparire・aparecer） |
| 古い版では、…行が広がり、字の一部がずれて見えることがあります（書いたものは変わりません） | 「古い版では」は 1.4.3 の字（上）。「ずれて見える」は GLOSSARY §8 の 9 行目（en look out of place。SUPPORT.en の既知の制限の 1.2 からの字 may look slightly out of place と同じ語）。「書いたものは変わりません」は「書いた手書きそのものは変わらない」の意味で、en your handwriting itself does not change、zh・zh-Hant 手写内容本身不会改变・手寫內容本身不會改變、ko 쓴 손글씨 자체는 바뀌지 않아요、fr votre écriture manuscrite elle-même ne change pas、de Ihre Handschrift selbst ändert sich nicht、it la Sua scrittura a mano in sé non cambia、es su escritura a mano no cambia、pt a sua escrita à mão em si não muda |

- **en の 1 つ目の点**: ja の 2 文目の主語（書いたこと）と 3 文目の主語（はみ出して書いた所）が、en ではどちらも Writing になっていた（Writing no longer makes… ／ Writing that goes past a cell…）。判定の F4（nit）で、3 文目の頭を What you write past a cell にした（SUPPORT.en の The part you write past a cell と同じ形の主語）。en-GB・en-AU・en-CA は写しなので同じに替わる。
- **zh の括弧**: ja と同じく全角の（）。zh-Hant の「格子（橫列）」も同じ。
- **アプリの語を引用符で引く所は無い**（この版はアプリの画面の名前を文に出さない）。

### 1.3 字数（上限 4,000 字）

数え方は L-9（`tools/l10n/lint.py` の `store_text`）と同じで、ファイルの末尾の改行 1 つを除いた字の数。機械で数えた（2026-11-30。下の表は判定の後の字。判定の前は 249（zh-Hans）〜 1,000（fr-FR）で、[REVIEW.md](../i18n/REVIEW.md) の 21 の「字数とバイト」に両方ある）。

| ロケール | 字 | バイト（`wc -c`） | ロケール | 字 | バイト |
| --- | ---: | ---: | --- | ---: | ---: |
| ja | 318 | 919 | it | 1,021 | 1,056 |
| source-ja | 363 | 1,042 | pt-BR | 987 | 1,023 |
| en-US（en-GB・en-AU・en-CA も） | 886 | 893 | pt-PT | 996 | 1,027 |
| zh-Hans | 288 | 809 | es-MX | 1,006 | 1,035 |
| zh-Hant | 293 | 824 | es-ES | 1,009 | 1,037 |
| ko | 420 | 989 | fr-FR（fr-CA も） | 1,125 | 1,202 |
| de-DE | 1,067 | 1,090 | | | |

- どれも 4,000 字より下（いちばん長い fr-FR でも 2,875 字残る）。L-9 は ok（12 のロケール）。
- プロモーションテキスト（`promo.txt`）は替えていない。新しい版で空になったときは、今の文を入れ直して読み戻す（契約 §7.2。1.4.3 では 16 とも写っていて、入れ直しは 0）。

## 2. 審査メモ（契約 §7.3）

- `review-note.txt` は **3,766 バイト**（`wc -c`。最後の改行を除くと 3,765 バイト・3,477 字。判定の前は 3,605 バイト、1.4.3 の文は 3,789 バイト）。替えたのは「What is new in 1.4.3」の段（4 つ）→「What is new in 1.4.4」の段（3 つ）と、日本語の要約の 1.4.3 の文だけ。「What is new in」の行は 1 つだけで、1.4.3 の段は残していない。ほかの段と、要約の最後の「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は 1 バイトも替えていない（機械で照らした）。4,000 バイトまで 234 バイト残る。
- 新しい段（英語）:
  1. On month and year pages, handwriting alone no longer makes a row taller or moves what is below it. Writing that goes past the bottom of a cell stays where it was written and overlaps the cell below (in a month's last week, the notes area; on a year page, the row for the 31st ends at the bottom of the paper, and nothing below it appears). Rows still grow for events, so every all-day event stays visible (as before, a row that grows for events can still shift strokes that cross into it).
  2. To check: open a month page, write a large character across the bottom line of a day cell, lift the pencil (or finger) and wait a second: the row keeps its height and the character keeps its shape.
  3. Unchanged: data (App Privacy stays "Data Not Collected"), handwriting storage, purchases and the age rating.
- 日本語の要約の新しい文: 「月と年のページで、手書きしても行の高さが広がらなくなりました（はみ出した所は下のマスやメモ欄に重なって見えます。年の 31 日の行より下は紙の外で見えません。予定では今までどおり広がります）。」（「年の 31 日の…」の 1 文は、判定の後に 1 の括弧と合わせて足した）

### 2.1 契約 §7.3 の英語から替えた所（1 つ）

| 所 | 契約の字 | 入れた字 | 理由 |
| --- | --- | --- | --- |
| (a) 1 の 2 文目 | …stays where it was written and overlaps the cell below. | …stays where it was written and overlaps the cell below (in a month's last week, the notes area; on a year page, the row for the 31st ends at the bottom of the paper, and nothing below it appears). | 前半は新機能の文の (a) と同じ。月のいちばん下の週の下はメモ欄（契約 §3.5）。審査の人が確かめ方の月のページで最後の週に書いても、言うとおりに見える（+41 バイト）。後半は判定の F2（nit）で直しの役が足した。新機能の文の (c) と同じ事（年の 31 日の行の下の端は紙の下の端、契約 §3.5）。判定の案の「…the row for the 31st, the bottom of the paper」は、the bottom of the paper が 31 日を言い換えたとも読めるので、「the row for the 31st ends at the bottom of the paper」の形にした（+100 バイト） |

- 2 と 3 は契約の字のまま（3 は 1.4.3 の 4 と 1 字も同じで、REVIEW の 14・16.y・18・20 の判定のある字）。
- 2 の「lift the pencil (or finger)」は、指で書くには「指でも書く」（"Use Finger"）がオンであることが要るが、同じメモの To test の段（替えない段）が「with a finger after turning on "Use Finger"」と書いているので、契約の字のままにした。
- 1 の「Rows still grow for events」の grow と、新機能の文の en の get taller は同じ意味（GLOSSARY §8 の 4 行目）。審査メモは契約の字を使った。
- 0e-28 の教訓どおり、「新しい文は無い」のような文は書いていない（この版はアプリの文を替えないが、それを審査メモに書く必要は無い）。

## 3. SUPPORT 日英（契約 §7.4。役 W）

最終更新の日の行（`SUPPORT.md:7`・`SUPPORT.en.md:11`）は替えていない（公開の日にリードが替える）。版の印は、同じページのほかの所と同じ「（1.4.4 から）」「(from version 1.4.4)」と、文の頭の「1.4.4 から、」「From version 1.4.4,」にした。

| 所 | 替えたこと（ja。en は同じ所を同じ中身で） | 出どころ |
| --- | --- | --- |
| 「月と年のページで、となりのページへ続けて書くには？」の月の 5 つ目の点 | 「となりの月より予定や書き込みが少なく」→「となりの月より予定が少なく」（en because it has fewer events or less writing → because it has fewer events）。最後の文「1 ページずつの表示（設定でオフにしたときや、1.4.2 までの端末）では、書いたものに合わせて、その行がのびて見えます。」を、「1 ページずつの表示（設定でオフにしたとき）では、その行はのびないので、のびた所に書いたものは、下のメモ欄に重なって見えます（1.4.4 から）。1.4.3 までの端末では、書いたものに合わせて、その行がのびて見えます。」の 2 文にした | 契約 §7.4 の 2 つ目の点、§0.6 の最後の点（のびる理由が予定だけになる）。1 ページずつの表示には窓のそろえ（ア）が無く、行は予定だけで決まる（§3.2）。1.4.2 までの端末はいつも 1 ページずつで、1.4.3 の端末は手書きで行が伸びるので、どちらも「1.4.3 までの端末」で言える |
| **新しい FAQ「月と年のページで、マスからはみ出して書くと？」**（en What happens when I write past a cell on month and year pages?） | 置き場所は、「月と年のページで、となりのページへ続けて書くには？」のすぐ後、「拡大・縮小するには？」のすぐ前（月と年のページの FAQ がまとまり、FAQ の中の「2 本の指で広げてから小さめに書く」がすぐ後の拡大・縮小の FAQ につながるため）。1 段落（1.4.4 から手書きでマスの高さは変わらない・はみ出した所は書いた場所に見え下のマスに重なる（月の最後の週はメモ欄）・日付の数字や予定の帯の上にも重なる・書いたことで行は広がらず下の行も動かない）と 8 つの点（線は真ん中のマスに保存・2 本の指で広げて小さめに書く・投げなわで動かせる／予定で今までどおり広がり（終日の予定は全部表示）、予定で行が広がると下の行の画が一緒に下がる・予定を消して縮むと下に重なる／前の版で手書きで広がっていた行の字も重なる／年のいちばん下の行（31 日）の下の端が紙の下の端・そこより下は見えず、真ん中が紙より下の線は書き終えたときに消えて残らない（「残らない」は判定の F3 の後）・31 日は広げて小さめに・投げなわで紙の下へ動かすと見えない（↶ で戻せる）／前の版で年の 26〜31 日の行を大きく広げて書いた字は見えないことがある（消えていない、1.4.3 までの端末では見える）／月の PDF はメモ欄に重なった所も含めて今までどおり出る、年の PDF は画面と同じくいちばん下の行の下の端まで／1.4.3 までの端末では今までどおり行が広がりずれて見えることがある、両方を最新の版に） | 契約 §7.4 の新しい FAQ の中身の全部。足したのは「日付の数字や予定の帯の上にも重なる」（§3.6）、「前の版で手書きで広がっていた行の字も重なる」（§0.2 の 1 つ目の「見え方が変わる所」、問い 3 の既定）、PDF の点（§0.1・§3.9・問い 5 の既定。P の実装 a0727b7 の `paperRect`・`gridMemoBottom` と同じ範囲） |
| 「iPad と iPhone で版が違うと？」 | 最後に 1 段落: 「月と年のページでマスからはみ出して書いた線は、1.4.4 では行を広げずに、下のマスやメモ欄に重ねて見せます。1.4.3 までの端末では、今までどおりその線に合わせて行が広がり、字の一部がずれて見えることがあります（データは同じです）。」 | 契約 §7.4 の 4 つ目の点。K-8 |
| 既知の制限「マスをまたぐ手書き」 | 2 文目の後に 1 文: 「1.4.4 から、月と年のページでは、手書きではマスの高さが変わりません（1.4.3 までの端末では、今までどおり変わります）。」 | 契約 §7.4 の 5 つ目の点。予定でずれることがあるのは、すぐ前の今の文（終日の予定が増えて…わずかにずれて見えることがあります）がそのまま言う |

### 3.1 W が決めたこと

- **「予定や手書きの多いページは下へスクロールできます」（`SUPPORT.md` の拡大・縮小の FAQ の 1 段落目、`SUPPORT.en.md` の「Pages with many events or a lot of handwriting can be scrolled down」）は替えない**（契約 §7.4 の最後の点で W が決める物）。理由: (1) 月のメモ欄と、日と週の「自由メモ」は 1.4.4 でも手書きで伸びる（契約 §0.2・問い 4、`FixedRows` が月のメモ欄の深さを残す）ので、「手書きの多いページ」が下へ伸びることは 1.4.4 でもある。(2) この文の目当ては「下へスクロールできる（指でも書くがオンなら 2 本の指で）」で、手書きで月と年の行が伸びるとは言っていない。(3) 月と年の行が手書きで広がらないことは、すぐ前に置いた新しい FAQ が言う。替えると 1.4.3 で判定を受けた英文を R にかけ直すことになり、得る物が小さい。README の同じ字（`README.md:56`・:71）はリードが決める（契約 §7.5）。
- 同じ段落の「月と年のページは、予定や手書きの量によらず同じ大きさで開きます」も替えない（1.4.4 でも正しい）。年の FAQ の「行の高さはとなりの年とそろいます」も替えない（予定でそろう）。
- **「1 本ずつ」の言い方**: 線は 1 画ごとに、外接矩形の真ん中が入ったマスに属す（契約 §3.1 の 5、`InkLedger.swift:737-757`）。SUPPORT では「線の真ん中があるマス」と書いた（既知の制限の行の「線の真ん中があるページ」と同じ言い方）。
- **年の紙の下の端の言い方**: 契約 §0.2 は「残りません」と書くが、真ん中が紙の上にある線は保存されて紙の下の端で切れて見え（`InkCanvasView` の `contentSize` が紙の大きさ）、真ん中が紙の下の線だけがペンを離したときに捨てられる（`PaperGrowth.drop` の `outsidePaper`、契約 §3.5 の 2）。両方に当たるように「そこより下に書いた所は見えません（線の真ん中が紙より下にあると、書き終えたときに、その線ごと消えます）」とした。判定の F3（nit）で、括弧の終わりを「その線ごと消えて、残りません」（en …disappears when you finish writing it and is not kept）にした（「消えます」だけでは、前後の点の「消えてはいません」と並んで、隠れただけとも読めるため。捨てられて保存されないのは契約 §3.5 の 2）。↶ で戻せるかは確かめていないので書かない。「ペンを離したとき」は、指で書くときもあるので「書き終えたとき」（en when you finish writing it）にした。
- **前の版の年の深い字**: 契約は「投げなわでも届かない見込み【推定】」と書くが、確かめていないので SUPPORT には書かず、「見えないことがあります（消えてはいません。1.4.3 までの端末では見えます）」までにした。
- **PDF の点**: 契約 §7.4 の FAQ の中身には無いが、§0.1 と問い 5 の既定が本人に約束する見え方なので足した。月は「今までどおり」（1.4.3 までは行が伸びて PDF に全部出ていた。1.4.4 は P が範囲をメモ欄まで広げて同じにする）、年は 1.4.4 で変わる所（31 日の行の下の端まで）。「全部」とは書かず「書いたものが出ます」にした（範囲の下限は `PaperGrowth.exportTailHeight` と紙の高さ）。
- 英語のアプリの語: “This Page as PDF”（`export.pdf.title` の en）、the notes area（`toast.growthCap`）、“Join Neighboring Pages Sideways”（`settings.page.span`）、lasso・↶（今の SUPPORT.en の字）。「既知の制限」は en の見出し “Known limitations” を引いた。

## 4. GLOSSARY（新しい §8）

[GLOSSARY.md](../i18n/GLOSSARY.md) に §8「1.4.4 の語」を足し、頭の段落に 1 文を足した。12 行（マス・行・高さが広がらない・行が広がる・はみ出して書いた所・書いたとおりに見える・下のマスやメモ欄に重なる・割れて見える・ずれて見える・終日の予定・字・古い版）と、決めたこと 8 点・確かめていないこと 3 点。マス・メモ欄・予定・終日の予定はアプリと店の説明の今の字、ほかはアプリに無いのでここで決めた（アプリの字は 1 字も替えていない。`tools/l10n/` と `Localizable.xcstrings` に触れていない。契約 §7.1）。

## 5. 本人の答えが既定と違うときに替わる文

本人の 8 つの問い（契約 §0.4）の答えが既定と違うときは、契約 §8.5 のとおり、次の文を書き直して、元を見ない逆翻訳と判定をやり直す。

| 答え | 替わる文 |
| --- | --- |
| 問い 1 で B（マスで切る） | 契約の作り直し。新機能の文の 1 つ目の点の 3 文目、審査メモの 1 の 2 文目と要約の括弧、SUPPORT の新しい FAQ の 1 段落目と 2・4・5 つ目の点、版の FAQ の段落 |
| 問い 2 で「予定でも広げない」 | 契約の作り直し。新機能の文の 1 つ目の点の括弧と 2 つ目の点、審査メモの 1 の 3 文目と要約、SUPPORT の新しい FAQ の 3 つ目の点、既知の制限の行 |
| 問い 3 で「前の字は重ねない」 | SUPPORT の新しい FAQ の 4 つ目と 6 つ目の点（作り方は契約 §8.5） |
| 問い 4 でメモ欄も替える | SUPPORT の新しい FAQ の 1 段落目の括弧と、「1 ページにどれだけ書けますか？」 |
| 問い 5 で「PDF に出さない」 | SUPPORT の新しい FAQ の 7 つ目の点 |
| 問い 6 で設定を付ける | 契約の作り直し。新機能の文に 1 点、SUPPORT に設定の名前 |
| 問い 7 で版の番号が替わる | 審査メモの「What is new in 1.4.4」、SUPPORT の「1.4.4」の字の全部（ja 5 か所・en 5 か所）、README・このファイル |
| 問い 8 | 替わる文は無い |

## 6. 確かめたことと、まだのこと

**機械で照らしたこと（W、2026-11-30）**（使い捨ての道具は scratchpad の `r144-wd2-tools/`。リポジトリには入れていない）:

- ja の 3 つの点と契約 §7.2 の `>` の行の違いは、§1.1 の 3 つの挿入（「やメモ欄」「終日の」と、判定の後の (c) の括弧）だけ（判定の後に直しの役が照らし直した）。source-ja は ja と同じ 3 つの点 → 空の行 → 1.4.3 と同じ訳についての 1 行。
- 11 のフォルダ: 3 つの点 → 空の行 → 訳についての 1 行の形。3 つ目の点の 1 文目と「古い版では」の出だしは 1.4.3 の 4 つ目の点と同じ字。訳についての 1 行は 1.4.3 と同じ。マスの語（アプリの 2 キー）・メモ欄の語（`toast.growthCap`）・予定の語（GLOSSARY §2）・終日の予定の語（各言語の `description.txt`）が、それぞれの点に入っている（11 × 8 の確かめ、全部 ok）。1.4.3 の点の語（横つなぎ・虫めがね・中国）は残っていない。copyOf の 4 つ（en-GB・en-AU・en-CA・fr-CA）はフォルダが無い。
- 審査メモ: 契約 §7.3 の英語の 3 つと照らし、違いは §2.1 の (a) だけ（判定の後の後半を含む）。「What is new in」の行は 1 つ。替えた段と要約の 1.4.3 の文のほかは、1.4.3 のファイルと行ごとに同じ。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations で 1.4.3 と同じ。L-9 は 12 のロケールで ok。L-12 の警告は前からのアプリの字だけ）。`build.py --check`・`baseline.py --check` も ok。`locales.json` は JSON として読める。

**まだのこと**:

- **元を見ない逆翻訳と判定は済み**（2026-11-30）: 役 R の元を見ない逆翻訳（202cc9c。`docs/i18n/back/store-1_4_4.md`・`store-1_4_4-en.md`）と判定 J（x 0・should 1・nit 7）。判定の後の直し（F1〜F5）と、替えた 13 の行の 2 回目の逆翻訳（直しの役が書いた弱い形）と判定は [REVIEW.md](../i18n/REVIEW.md) の 21。
- 本人の確認ページで見せる（16 ロケール・審査メモ・SUPPORT 日英の差。SUPPORT の差は 1.4.3 の字（`r143-legal` 6a32aef）との差で見せる、契約 §7.4）。
- `r144-legal`（Web の枝）への SUPPORT の写しと、`README.md`（ルート）・`docs/DESIGN.md`・`docs/M7_PLAN.md` の直しはリード（契約 §7.4・§7.5）。この commit は `docs/` の店の文・SUPPORT・GLOSSARY だけ。
