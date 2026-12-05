# 1.5 の店の文の字の選び（本人の確認ページで見せる）

**対象の版: 1.5**（契約 [R1_5_CONTRACT.md](../R1_5_CONTRACT.md) の第 2 版。週と日のページで、予定を指で長押しして動かす）。ここにある字は、どれもまだ Connect に入れていない。本人の確認ページ（契約 §0.4）で全部の行を見せ、「この内容で入れてよい」をもらってから入れる（契約 §7.4。その言葉は全部の組み合わせに効く）。

**本人の 3 つの問い（契約 §0.4）の答えはまだ無い**ので、文は全部、既定（問い 1 となりの週・日へ運べる・問い 2 繰り返しの予定は「この回だけ」動かす・問い 3 まだ何も 1.5.1 へ回さない（全部の機能を書く））の形で書いた。既定と違う答えが来たときと、落とし所（12/6・12/10）で一部を回したときに替わる文は §5 にまとめた（回したときは、文を消すだけで足りる形にしてある）。

§1 は新機能の文（契約 §7.4）、§2 は App Store の説明（§7.4.1）、§3 は審査メモ（§7.5）、§4 は SUPPORT（この文書の外）、§5 は本人の答えが既定と違うとき・落とし所、§6 は確かめたこととまだのこと。書いた人は D2 の役 A（日本語の店の文。2026-12-02、枝 `r15-w-d2`、手元だけ）。訳は役 X、元を見ない逆翻訳は役 R で、この文書の §1.2・§2.3 は X が書き足す。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §2（予定・マス）・§6・§7（メモ欄・下のメモ欄）・§9（1.5 の語。X が先に書いた、c618a1e）。

## 1. 新機能の文

### 1.1 ja と source-ja（契約の字に、判定の後に 2 か所を替えた）

- `ja/whatsnew.txt` は契約 §7.4 の 8 つの `>` の行を機械で写した（`> ` を外しただけ）。A の時点では、**足した字も消した字も無かった**（機械で照らした）。
- **判定の後（[REVIEW.md](../i18n/REVIEW.md) の 23、2026-12-02）に、4 つ目の点の 2 か所を替えた**（直しの役。source-ja も同じ字）:
  - (a) 1 文目「すぐ下に出る「取り消す」」→「**画面の下に**すぐ出る「取り消す」」（判定 J1 の F4・J2 の nit。ja だけでは「予定のすぐ下」とも読める。トーストは画面の下に出る、契約 §0.1。11 の訳は前から「画面の下にすぐ出るメッセージの」の意味なので、訳は替えていない）。
  - (b) 3 文目「招待された予定や出席者のいる予定は、指では動かさず、編集画面で変えます。」→「招待された予定や出席者のいる予定は、**指では動かせません（出席者のいる予定は、編集画面で変えます）**。」（判定 J1 の F1・J2 の should。アプリは招待された予定に「この予定は変更できません」と出し、メニューは「開く」だけ（契約 §0.1・§3.9・§7.1 の `toast.event.cannotMove`）。前の字は招待された予定も編集画面へ案内していて、契約が 1.5 では直さないとした「編集の画面の穴」（§3.9）へ店の文が案内する形だった。字は J1 の案のまま）。11 の訳も、この 1 文を訳し直した（§1.2）。
  - (c) **2026-12-04（D3 の前。本人にはまだ見せていない）に、1 文目の「ツールバーの ↶ で元に戻せます」→「ツールバーの『元に戻す』ボタンで戻せます」**（§8。1.4.5 の新機能の文の ☁・⚙ を App Store Connect が 409 INVALID_CHARACTERS で拒んだので、Connect が受け付けた前例の無い ↶ も外した（リードの決め）。「元に戻す」はアプリの `toolbar.undo` の ja。11 の訳も同じ所を各言語の `toolbar.undo` の字にした）。
  - (d) **2026-12-06（D3。確認ページを本人に渡す前）に、2 つ目の点の 2 文目の「上下の丸い つまみ で長さも変えられます」→「上下の丸いつまみで長さも変えられます」**（確認ページの本人の目の見直しの S9 と、リードの決め（2026-12-06 02:3x JST）。「つまみ」の前後の空白は、契約 §0.1 の太字（`**つまみ**`）を写した時の名残で、店でそのまま出ると打ち間違いに見える。ja と source-ja だけの直し。11 の訳は、もともと空白を写していない（§1.2）ので替えない。逆翻訳と判定の要る字も無い）。
  - **契約 §7.4 の `>` の行から離れる所が 2 つになった**（12/4 の (c) で 3 つ）。**12/6 の (d) で 4 つになった**（替わった文は 3 つ）ので、確認ページで本人に見せる。リードが契約の字を守ると決めたときは、REVIEW 23 の「リードが決める物」のとおり戻す。
- `source-ja/whatsnew.txt` は ja と同じ 8 つの点 → 空の行 → 訳についての 1 行（1.4.4 の最後の行と 1 字も同じ。機械で照らした）。
- 字数（L-9 の数え方。ファイルの末尾の改行 1 つを除く）: ja 615・source-ja 660（12/6 の (d) の前は 617・662、12/4 の (c) の前は 613・658、判定の前は 597・642）。ファイルのバイト（`wc -c`）: ja 1,772・source-ja 1,895（(d) の前は 1,774・1,897、(c) の前は 1,758・1,881、判定の前は 1,710・1,833）。4,000 字まで ja は 3,385 字残る。

**言い過ぎの照らし**（契約 §7.4 の決まり。R1_4_3_CONTRACT.md:1003・0e-28）と、契約の §0.1・§3 の動きとの照らし:

| 点 | 照らしたこと | 結果 |
| --- | --- | --- |
| 1 指で動かす | 週・日のページだけ（月・年はメニューだけ、契約 §0.1）と書いている。括弧の「となりの週や日へも運べます」は問い 1 の既定（つながって読み込まれている前後のページまで） | 契約の字のまま |
| 2 メニューとつまみ | 招待された予定・書けないカレンダーは「開く」だけ、出席者のいる予定は「開く」「複製」（契約 §3.5）だが、この点は動かせるふつうの予定の話で、4 つ目の点が招待された予定と出席者のいる予定を別に言う。月・年・終日の欄は「開く」「複製」「削除」（同じ決まり） | 契約の字のまま |
| 3 空いた所の長押し | 「作成画面が開きます」と書き、「予定を作れます」とは書いていない（保存するまで作らない、契約 §0.1・§3.6）。「指でも書く」オンは「ここに予定を作る」を押したときだけ開く（P-3 の D） | 契約の字のまま。言い過ぎの決まりに合う |
| 4 取り消し・繰り返し・招待 | 「すぐ下に出る」は、画面の下に 10 秒出るトースト（契約 §0.1）を「すぐ（に）・下に出る」と言う形だったが、「予定のすぐ下」とも読めるので、判定の後に「画面の下にすぐ出る」にした（上の (a)）。↶ は「手書きより後に動かした予定のとき・動かしてから 10 分の間」の条件があるが、点では書かない（条件は SUPPORT の FAQ が言う、契約 §7.6。判定も ○、R の気づき 11）。招待された予定は、アプリでは持ち上がらず「この予定は変更できません」と出て、メニューは「開く」だけ（契約 §0.1・§3.9）。A は「編集の画面では時刻を変えられる（契約 §3.9 の「編集の画面の穴」）ので『編集画面で変えます』は今のアプリで正しい」と見たが、判定（J1 の F1・J2 の should）は、指で動かさない理由（§0.5「主催者の方の予定を変えてしまうため」）と食い違い、契約が直さないとした穴へ案内する形だとした。そこで判定の後に、2 つの組とも「指では動かせません」と言い、編集画面へ案内するのは出席者のいる予定だけにした（上の (b)） | **判定の後に 2 か所を替えた**（契約 §7.4 の字から離れる。確認ページで見せる）。**12/4 に ↶ をボタンの名前（「元に戻す」ボタン）にした**（上の (c)、§8） |
| 5 Apple Pencil と手のひら | 「動かないようにしています」で、「動きません」と言い切らない（手のひらの見分けは仮の数、契約 §7.4） | 契約の字のまま。言い過ぎの決まりに合う |
| 6 手書きは元の時刻に | P-11 の A（0i-45） | 契約の字のまま |
| 7 VoiceOver | 読み上げの操作は、週・日の動かせる予定で「15分早く」「15分遅く」「前の日へ」「次の日へ」（契約 §3.14）。点は「時刻を変えられる」と言い、日を変えられることは言わない（言い足りないが、言い過ぎではない） | 契約の字のまま |
| 8 カレンダーに保存（K-8 の 1.5 の形） | 手書きは変わらないので「両方の端末を新しい版に」は書かない（契約 §7.4） | 契約の字のまま |

- **アプリの語**（「指でも書く」「開く」「複製」「削除」「取り消す」「ここに予定を作る」「この回だけ」）は、アプリの ja と同じ字（機械で照らした）: 今あるキーは `toolbar.fingerToggle`・`event.delete`・`recurrence.thisEvent` の ja、新しいキーは契約 §7.1 の `event.menu.open`・`event.menu.duplicate`・`toast.event.undo`・`event.createHere` の ja（キーはまだ `tools/l10n/source` に無い。V と S が D1v・D1c で足す）。「編集画面」「作成画面」は鉤括弧で引かない語（シートの題名は「予定を編集」「予定を追加」）で、`toast.event.useEditor` の「編集画面」と同じ。
- 2 つ目の点の「上下の丸いつまみで」は、12/6 の (d) で「つまみ」の前後の空白を外した字。それまでは契約の字のまま「上下の丸い つまみ で」で、ひらがなが続くのを分ける形として残していたが、空白は契約 §0.1 の太字の名残で、店では打ち間違いに見えるため外した（上の (d)。GLOSSARY §9 の決めたことの引用も同じ字にした）。
- README の「事実だけを書く」（比べる言い方・いちばん・約束・感嘆符をしない）にも当たらない。

### 1.2 訳の字の選び（11 組）

書いた人は D2 の役 X（2026-12-02、枝 `r15-w-d2`、手元だけ）。8 つの点はどれも新しく訳した（前の版の点を使い回せる文は無かった）。訳についての 1 行は、1.4.4 の各フォルダの最後の行と 1 バイトも同じ（機械で照らした）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`。フォルダは無い）。es-ES は es-MX と同じ字で、6 つ目の点の過去の形だけを que ha hecho にした（es-MX は que hizo。1.4.4 の lo ha escrito と同じ扱い）。pt-PT は別に書いた（passa a poder、toque num evento e mantenha o dedo、ecrã、a hora、alterar、guardadas、a aplicação、logo a seguir、lhe toque）。本人の 3 つの問いの答えはまだ無いので、§1.1 と同じく既定の形（1 つ目の点の括弧・4 つ目の点の「この回だけ」・3 つ目と 7 つ目の点を残す）で訳した。答えが違うときは §5 の表のとおり、その文を各言語で消す・替えるだけで足りる（ほかの文に掛かっていない）。

**アプリの語**（7 つ。各言語の引用符（GLOSSARY §1）で囲む）: 今あるキー `toolbar.fingerToggle`（指でも書く）・`event.delete`（削除）・`recurrence.thisEvent`（この回だけ）は `tools/l10n/translations/<言語>.json` の今の字、新しいキー `event.menu.open`（開く）・`event.menu.duplicate`（複製）・`toast.event.undo`（取り消す）・`event.createHere`（ここに予定を作る）は、キーがまだ `tools/l10n` に無いので GLOSSARY §9.2 の字（V・S が D1v・D1c で同じ字を入れる）。画面の題名（作成画面＝`event.title.create`、編集画面＝`event.title.edit`）も今の字を引用符で囲んだ（en は GLOSSARY §9.1 の 20・21 行目のとおり引用符なしの the Add Event screen・the Edit Event screen）。pt-PT はアプリの pt-BR の字、es-MX・es-ES はアプリの es の字（README の「X への手引き」）。11 のフォルダとも、9 つの字（7 つの語と 2 つの画面）が引用符ごと入っていることを機械で照らした。

| ja の語 | 選んだ語（どの語にそろえたか） |
| --- | --- |
| 長押し（1・2・3 つ目の点） | GLOSSARY §9.1 の 1 行目: en touch and hold、zh-Hans 长按、zh-Hant 長按、ko 길게 누르다、fr maintenir le doigt sur、de gedrückt halten、es mantener pulsado（es-MX も。§9 の es の列は 1 つで、つまみの puntos de selección と同じく es-MX と es-ES で分けない）、it tenere premuto、pt-BR manter pressionado、pt-PT tocar … e manter o dedo（§9.1 の pt-PT の注） |
| そのまま上下に動かす | 「指を離さずに」の意味で訳し（en without lifting your finger、zh 不松开手指・不放開手指、ko 누른 채 그대로、fr sans relâcher le doigt、de ohne loszulassen、it senza staccare il dito、es sin soltar el dedo、pt sem levantar o dedo）、動かす物を代名詞でなく「予定」と書いた（en move the event、zh 将日程・將行程、fr faites glisser l’évènement、de bewegen Sie den Termin、it sposti l’evento、es mueva el evento、pt mova o evento）。代名詞にすると、すぐ前の「指」を指すと読めるため |
| 時刻・日・長さ | GLOSSARY §9.1 の 6・7 行目（en time・day・length、zh 时间・日期・时长、zh-Hant 時間・日期・時長、ko 시간・날짜・길이、fr heure・jour・durée、de Uhrzeit・Tag・Dauer、es hora・día・duración、it orario・giorno・durata、pt-BR horário・dia・duração）。pt-PT は時刻を a hora（説明の「As horas nas páginas」と同じ語） |
| 横につないだページでは、となりの週や日へも運べます（問い 1 の既定） | 「横につないだ」はアプリの `settings.page.span`（前後のページを横につなげる）の語: en pages joined sideways、zh-Hans 横向连接的页面、zh-Hant 橫向連接的頁面、ko 가로로 이어진 페이지、fr pages reliées côte à côte、de seitlich verbundene Seiten、it pagine unite in orizzontale、es páginas unidas en horizontal、pt páginas unidas na horizontal。「となりの」は en neighboring（同じキーの en Join Neighboring Pages Sideways）、zh 相邻的一周或一天・相鄰的一週或一天（1.4.3 の点の「相邻的一个月」）、ko 이웃한 주나 날（1.4.3 の 이웃한 달）、fr la semaine voisine ou le jour voisin（1.4.3 の le mois voisin）、de die benachbarte Woche bzw. den benachbarten Tag（1.3 の点）、it nella settimana o nel giorno accanto（1.4.3）、es la semana contigua o al día contiguo（1.4.3）、pt a semana vizinha ou o dia vizinho（1.3）。「運ぶ」は en carry（SUPPORT.en の FAQ と同じ）、ほかは「持って行く」のふつうの動詞（移到・옮기다・emmener・bringen・portare・llevar・levar） |
| 長押しして指を離すと | 指を離すは GLOSSARY §9.1 の 3 行目（en lift your finger、zh 松开手指・放開手指、ko 손가락을 떼다、fr relâcher le doigt、de loslassen、it staccare il dito、es soltar el dedo、pt levantar o dedo） |
| 上下の丸いつまみで長さも変えられます（12/6 の (d) の前は「丸い つまみ で」） | GLOSSARY §9 の決めたこと（店の文は各言語で「丸い」を添える）: en the round handles above and below it、zh 上下的圆形抓取点・上下的圓形抓取點、ko 위아래의 둥근 선택 포인트、fr les poignées rondes en haut et en bas、de den runden Aktivpunkten oben und unten、it i punti di trascinamento rotondi in alto e in basso、es los puntos de selección redondos de arriba y abajo、pt-BR os puxadores redondos em cima e embaixo、pt-PT as pontas de seleção redondas em cima e em baixo。ja の「つまみ」の前後の空白（12/6 の (d) で外した）は、写していない。en の above and below は SUPPORT.en（round handles above and below the event）と同じ |
| 週・日の上の終日の欄（アプリの字にも GLOSSARY §9 にも無い語） | en は W の SUPPORT.en の字 the all-day area at the top of week and day pages。ほかは、各言語の説明（`description.txt` の 8 行目）の「終日の予定」の語に「欄」を足した形: zh-Hans 全天日程栏、zh-Hant 整天行程欄、ko 종일 일정 칸、fr la zone des évènements sur la journée entière、de der Bereich für ganztägige Termine、it l’area degli eventi di tutto il giorno、es la zona de los eventos de todo el día、pt a área dos eventos de dia inteiro。「上の」は en at the top、zh 顶部・頂端、ko 위쪽、fr en haut、de oben、it in cima、es en la parte superior、pt no topo。**判定（REVIEW 23）で見てほしい語**で、○ なら GLOSSARY §9 に行を足す |
| 空いている時間 | GLOSSARY §9.1 の 22 行目（an empty time slot、空白时段・空白時段、비어 있는 시간、un créneau libre、ein freier Zeitraum、una franja horaria libre（判定の後に un espacio libre から替えた。es だけ「時間帯」の語が無く、紙の空いた所とも読めたため。it の fascia oraria と同じ形。判定 J1 の F9。性に合わせて mantiene pulsada）、una fascia oraria libera、pt-BR um horário livre）。pt-PT だけは um intervalo de tempo livre にした（ポルトガルの horário は「時間割・予定表」と読まれやすく、§9.1 に pt-PT の字が無いため） |
| その時間の入った予定の作成画面が開きます | 作成画面は GLOSSARY §9.1 の 21 行目（en the Add Event screen、zh “添加日程”屏幕、zh-Hant 「加入行程」畫面、ko ‘일정 추가’ 화면、fr l’écran « Ajouter un évènement »、de der Bildschirm „Termin hinzufügen“、it la schermata “Aggiungi evento”、es la pantalla “Añadir evento”（es-MX も。画面の題名はアプリの es の字で、説明の es-MX の agregar とは別）、pt-BR a tela “Adicionar evento”、pt-PT o ecrã “Adicionar evento”）。「その時間の入った」は en with that time filled in（SUPPORT.en と同じ）、zh 已填入该时间的・已填入該時間的、ko 그 시간이 들어간、fr avec cette heure déjà indiquée、de in dem diese Uhrzeit bereits eingetragen ist、it con quell’orario già inserito、es con esa hora ya indicada、pt com esse horário já preenchido（pt-PT essa hora）。「予定を作れます」とは書かない（言い過ぎの決まり。§1.1 の表の 3） |
| 指を離すと出る「ここに予定を作る」を押します | 押すは各言語の説明の「タップ」の語（en tap、zh-Hans 轻点、zh-Hant 點一下、ko 탭하다、fr toucher、de tippen auf、it toccare、es tocar、pt tocar em） |
| 画面の下にすぐ出る「取り消す」（判定の前の ja は「すぐ下に出る」） | **「画面の下にすぐ出るメッセージの『取り消す』」の意味で訳した**: en “Undo” in the message that appears right away at the bottom of the screen、zh-Hans 屏幕下方随即出现的提示中的“撤销”、zh-Hant 螢幕下方隨即出現的提示中的「還原」、ko 화면 아래쪽에 바로 나오는 메시지의 ‘실행 취소’、fr « Annuler » dans le message qui apparaît aussitôt en bas de l’écran、de „Widerrufen“ in der Meldung, die sofort unten auf dem Bildschirm erscheint、it “Annulla” nel messaggio che compare subito in basso sullo schermo、es “Deshacer” en el mensaje que aparece enseguida en la parte inferior de la pantalla、pt “Desfazer” na mensagem que aparece logo na parte de baixo da tela（pt-PT do ecrã）。A が §6 に書いたとおり、ja は「予定のすぐ下」とも読めるが、トーストは画面の下に 10 秒出る（契約 §0.1「画面の下に『予定を移動しました』と『取り消す』が 10 秒出ます」）。GLOSSARY §9 の決めたこと（“Undo” in the message）の形で、「メッセージ」と「画面の」を足して、その読み違いが起きない字にした。逆翻訳には ja に無い「画面の」「メッセージ」が出る（わざと。判定で見てほしい所）。**判定の後**: ja・source-ja を「画面の下にすぐ出る」にした（§1.1 の (a)）ので、訳の「画面の」は ja に無い字ではなくなった。「メッセージ」だけは訳が足した字のまま（トーストの文を指す。判定は ○、REVIEW 23 の F4） |
| ツールバーの ↶（12/4 から「元に戻す」ボタン） | en は GLOSSARY §9 の決めたことの the toolbar's undo button (↶)。ほかも「ツールバーの ↶ のボタン」の形（zh 工具栏上的 ↶ 按钮・工具列上的 ↶ 按鈕、ko 도구 막대의 ↶ 버튼、fr le bouton ↶ de la barre d’outils、de die Schaltfläche ↶ in der Werkzeugleiste、it il pulsante ↶ nella barra degli strumenti、es el botón ↶ de la barra de herramientas、pt o botão ↶ da barra de ferramentas）。ツールバーは GLOSSARY §5、ボタンは 1.4.3 の点の字（Schaltfläche・pulsante・botón・botão）。**2026-12-04 に ↶ を外した**（§8）:各言語のアプリの `toolbar.undo` の字を、その言語の引用符（GLOSSARY §1）で囲んで ↶ の所に入れた（en the toolbar's undo button、zh-Hans 工具栏上的“撤销”按钮、zh-Hant 工具列上的「還原」按鈕、ko 도구 막대의 ‘실행 취소’ 버튼、fr le bouton « Annuler » de la barre d’outils、de die Schaltfläche „Widerrufen“ in der Werkzeugleiste、it il pulsante “Annulla” nella barra degli strumenti、es el botón “Deshacer” de la barra de herramientas、pt o botão “Desfazer” da barra de ferramentas）。en は前から undo button と名前を言っていたので、括弧の (↶) だけを外した。ほかの語は替えていない |
| 繰り返しの予定は「この回だけ」動かします（問い 2 の既定） | 繰り返しの予定はアプリの `recurrence.title`（繰り返しの予定です）の語: en repeating event、zh 重复日程・重複行程、ko 반복 일정、fr évènement périodique、de wiederkehrender Termin、it evento ripetuto、es evento que se repite、pt-BR evento repetido、pt-PT evento que se repete。zh・ko はボタンの名前をそのまま動かし方の語にした（zh 会按“仅此次”移动・會按「僅此次」移動、ko ‘이번만’ 옮겨요）。fr・de・it・es・pt と en は「その回だけが動く」と書いてボタンの名前を括弧で添えた（en は判定の後に For a repeating event, only that occurrence is moved (“This Event Only”) にした。前の is moved for “This Event Only” は英語として不自然（判定 J1 の F2）。SUPPORT.en の同じ文も替えた）（fr seule cette occurrence est déplacée (« Celui-ci seulement »)、de wird nur dieser eine Termin verschoben („Nur dieser Termin“)、it viene spostata solo questa occorrenza、es solo se mueve esta ocurrencia、pt só esta ocorrência é movida）。ボタンの名前を動詞の目的に置くと文にならないため |
| 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）（判定の後の字。§1.1 の (b)） | GLOSSARY §9.1 の 18・19・20 行目。判定の後に、11 の訳ともこの 1 文を訳し直した（前の字は「指では動かさず、編集画面で変えます」の訳）。「動かせません」は en cannot be moved with your finger（前からの字）、zh-Hans 不能用手指移动・zh-Hant 無法用手指移動（前からの字）、ko 옮길 수 없어요、fr ne peuvent pas être déplacés au doigt、de können nicht mit dem Finger verschoben werden、it non si possono spostare con il dito、pt não podem ser movidos com o dedo、es no se pueden mover con el dedo。括弧は ja と同じく 1 つ目の文の終わりの前に置き、「出席者のいる予定」を GLOSSARY §9.1 の 19 行目の語でくり返した（代名詞にすると、2 つの組のどちらを指すかが分からないため）: en (change events with invitees on the Edit Event screen)、zh-Hans（有受邀人的日程请在“编辑日程”屏幕中更改）、zh-Hant（有受邀者的行程請在「編輯行程」畫面中更改）、ko (참석자가 있는 일정은 ‘일정 편집’ 화면에서 바꿔요)、fr (pour les évènements avec des invités, passez par l’écran « Modifier l’évènement »)（§9 のトーストと同じ形）、de (Termine mit eingeladenen Personen ändern Sie auf dem Bildschirm „Termin bearbeiten“)、it (per cambiare gli eventi con invitati, usi la schermata “Modifica evento”)（modificare を 2 回続けない形のまま）、pt-BR (altere os eventos com convidados na tela “Editar evento”)、pt-PT (… no ecrã “Editar evento”)、es (cambie los eventos con invitados en la pantalla “Editar evento”)。zh の括弧は全角、ko は半角を語にすき間なく付けた（§1.2 の下の点のとおり） |
| Apple Pencil は今までどおり書くためのものです。Pencil で書いているとき | ja の 2 つ目の「Pencil」も、どの言語も Apple Pencil と全部書いた（製品の名前。各言語の説明もいつも全部書く）。冠詞は各言語の説明のとおり（fr l’Apple Pencil、de der／dem Apple Pencil、es el Apple Pencil、pt o Apple Pencil、it・en・zh・ko は無し） |
| 書き終えてすぐは、手のひらが予定に触れても予定が動かないようにしています | 手のひらは GLOSSARY §9.1 の 23 行目、「動かないようにしています」は 24 行目の言い過ぎをしない形（en the app is designed so that an event does not move、zh 设计为…不会移动・設計為…不會移動、ko …움직이지 않도록 설계했어요（判定の後に 했어요 から替えた。ほかの 10 の訳と同じ「設計した」の形にそろえ、言い切りに近く読めないようにした。J2 の nit）、fr l’app est conçue pour qu’un évènement ne bouge pas、de die App ist so ausgelegt, dass ein Termin nicht verschoben wird、it l’app è pensata in modo che un evento non si sposti、es la app está pensada para que un evento no se mueva、pt-BR o app foi feito para que um evento não se mova、pt-PT a aplicação foi feita para que…）。「動きません」と言い切る形はどの言語にも無い。「書き終えてすぐ」は right after you finish・刚写完时・剛寫完時・다 쓴 직후・juste après・direkt danach・subito dopo・justo después・logo depois（pt-PT logo a seguir） |
| その上に書いた手書きは元の時刻に残ります | 手書きは GLOSSARY §2 の語。「元の時刻」は en the original time、zh 原来的时间・原來的時間、ko 원래 시간、fr l’heure d’origine、de die ursprüngliche Uhrzeit、it l’orario originale、es la hora original、pt-BR o horário original（pt-PT a hora original） |
| VoiceOver で、紙の上の予定を読み上げて、時刻を変えられる | 紙は GLOSSARY §2 の語（paper・纸・紙・종이・papier・Papier・carta・papel）。「読み上げる」は「（VoiceOver に）読み上げさせる」の形（en have … read aloud、zh 朗读、ko 읽어 주다、fr faire lire à voix haute、de sich … vorlesen lassen、it farsi leggere ad alta voce、es hacer que se lean en voz alta、pt ouvir a leitura em voz alta）。§1.1 の表の 7 のとおり「時刻を」だけで、日を変えられることは足していない（ja のまま） |
| 予定の変更はカレンダーに保存されるので、ほかの端末やカレンダーのアプリにも届きます。手書きのデータは変わりません（K-8 の文の 1.5 の形） | 「届く」は en reach、fr parvenir à、de erreichen、it arrivare su、es llegar a、pt chegar a、ko は説明の「Google カレンダーにも反映されます」の訳の語（반영되다）、zh は「反映される」の語 反映到（説明の訳の同じ文は 显示在・顯示在（表示される）だが、「届く」に近い方の語にした）。「カレンダーのアプリ」は特定のアプリでない小文字の語（en calendar apps、fr apps de calendrier、de Kalender-Apps、it app di calendario、es apps de calendario、pt-BR apps de calendário、pt-PT aplicações de calendário、zh 日历 App・行事曆 App、ko 캘린더 앱）。「手書きのデータ」は en your handwriting data、zh 手写内容的数据・手寫內容的資料、ko 손글씨 데이터、fr vos données d’écriture manuscrite、de Ihre Handschriftdaten、it i dati della scrittura a mano、es los datos de su escritura a mano、pt os dados da sua escrita à mão |

- **zh の括弧**: ja と同じく全角の（）。ko は 1.4.4 と同じく半角の ( ) を語にすき間なく付けた。
- **fr の空白**: 引用符 « » の内側と「:」「;」の前は、1.4.3・1.4.4 の点と同じく改行しない空白（U+00A0）。
- **en の綴りと引用符**: 米国の綴り（neighboring）。アプリの語は “ ”、所有の ' は 1.4.3 の点（China's）と同じ ASCII。

### 1.3 字数（上限 4,000 字）

数え方は L-9（`tools/l10n/lint.py` の `store_text`）と同じで、ファイルの末尾の改行 1 つを除いた字の数。機械で数えた（2026-12-02、X）。「1.4.4」は 1.4.4 の公開の字（この commit の前の各フォルダの字）。

| ロケール | 字 | バイト（`wc -c`） | 1.4.4 の字 |
| --- | ---: | ---: | ---: |
| ja | 615（12/6 の前 617、12/4 の前 613、判定の前 597） | 1,772（1,774・1,758） | 318 |
| source-ja | 660（662・658・642） | 1,895（1,897・1,881） | 363 |
| en-US（en-GB・en-AU・en-CA も） | 1,846（1,850・1,809） | 1,903（1,909） | 886 |
| zh-Hans | 581（580・572） | 1,608（1,601） | 288 |
| zh-Hant | 587（586・578） | 1,626（1,619） | 293 |
| ko | 859（853・836） | 2,032（2,016） | 420 |
| fr-FR（fr-CA も） | 2,315（2,305・2,275） | 2,522（2,510） | 1,125 |
| de-DE | 2,299（2,288・2,252） | 2,406（2,393） | 1,067 |
| it | 2,093（2,085・2,053） | 2,189（2,179） | 1,021 |
| pt-BR | 2,046（2,037・2,007） | 2,167（2,156） | 987 |
| pt-PT | 2,044（2,035・2,005） | 2,158（2,147） | 996 |
| es-MX | 2,118（2,109・2,071） | 2,213（2,202） | 1,006 |
| es-ES | 2,123（2,114・2,076） | 2,218（2,207） | 1,009 |

- 2026-12-04 に ↶ を外した後（§8）の字数とバイト。字の括弧は「↶ を外す前（判定の後、REVIEW 23）・判定の前の X の字数」、バイトの括弧は ↶ を外す前。どれも 4,000 字より下（いちばん長い fr-FR でも 1,685 字残る。↶ を外す前は 1,695、判定の前は 1,725）。source-ja に対して fr-FR は約 3.5 倍で、下の目安（約 3.1 倍・約 2,000 字）より約 315 字長い（↶ を外す前は約 305 字、判定の前は約 275 字）。L-9 は ok（12 のロケール）。
- ja と source-ja の行は、2026-12-06 の (d)（§1.1。「つまみ」の前後の空白を外した）の後の字数とバイト。括弧の最初の数が (d) の前（ほかの行は (d) で替わらない）。
- 目安【計算】（訳す前に A が書いた行）: 1.4.4 では source-ja 363 字に対していちばん長い fr-FR が 1,125 字（約 3.1 倍）。同じ割合なら 1.5 の fr-FR は約 2,000 字で、4,000 字より下。
- プロモーションテキスト（`promo.txt`）は替えていない（契約 §7.4・0i-62。1.5 では文を替えず、版を作った後に 16 ロケールとも読み戻し、空なら今の文を入れ直す）。

## 2. App Store の説明（契約 §7.4.1・0i-62）

### 2.1 ja（`ja/description.txt`、新しいファイル）

- 元: `source-ja/description-1.5-draft.txt`（12/2 の下書き。`r15-w-storetext` から 2865745 で取り込み済み。字の選びは [PROPOSALS_STORE_1202.md](PROPOSALS_STORE_1202.md) §4）。**替えたのは【1.5 で足す】の 1 行だけ**で、その行を次の 1 行にした（ほかの行は下書きと 1 バイトも同じ。機械で照らした）:

> ・週・日のページでは、時刻のある予定を指で長押しして、時刻や日、長さを変えることもできます

- **リードの決め（2026-12-02 05:1x JST）で「時刻のある」を足した**（前の字は「・週・日のページでは、予定を指で長押しして、…」。判定 J1 の nit F10・J2 の nit G6。§7 の 2）。行のほかの字は替えていない。
- 置いた所は下書きの印の所のまま（「■ できること」の「・予定をタップして編集・削除、「＋予定」やなぞり書きで新しい予定を作成」のすぐ後）。
- **契約 §7.4.1 の `>` の行（第 2 版の字）からの替え**: 契約の行は「・予定をタップして編集・削除できます。指で長押しして、時刻や日、長さを変えることもできます。「＋予定」やなぞり書きで新しい予定を作れます。」で、今の説明のタップの行を 1 行ごと替えるための字（リードの直しの注のとおり、第 2 版の記録として残っている字）。下書きにはタップの行がすぐ上にそのままあるので、行ごと入れると「タップして編集・削除」と「＋予定・なぞり書き」が 2 回続く。そこで、契約の行の新しい中身の 1 文「指で長押しして、時刻や日、長さを変えることもできます」だけを、字を替えずに印の所へ入れ、次の 2 つを足した:

| 足した字 | 理由 |
| --- | --- |
| 「予定を」 | 独りの行になると、何を長押しするかが書かれない（契約の行では、同じ行の前の文の「予定を」を受けていた） |
| 「週・日のページでは、」 | 指で動かせるのは週と日のページの時刻のある予定だけで、月・年のページと終日の欄はメニューだけ（契約 §0.1・§3.8）。ページを書かないと、月のページでも動かせると読める（言い過ぎの決まり）。新機能の文の 1 つ目の点の「週・日のページで」と同じ |
| 「時刻のある」（リードの決めの後に足した。§7 の 2） | 「予定を」だけでは、週・日のページの終日の欄の予定や日をまたぐ予定も動かせると読める（契約 §3.4・§3.8。判定 F10・G6）。SUPPORT の FAQ の 1 文目「時刻のある予定を指で動かせます」と同じ語 |

- 行の終わりに句点を付けない（下書きの「・」の行の決まり。PROPOSALS_STORE_1202 §4.2）。
- **書かなかったこと**: 下書きの印の字は「予定を指で動かす・長押しで予定を作る」だったが、「長押しで予定を作る」（空いた時間の長押しで作成画面が開く）は書いていない。契約 §7.4.1 の 1.5 の行と 0i-62 が「指で動かす」だけを言い、ほかの 15 ロケールに足す中身も「指で動かす」なので、ja だけに別の中身を足さないため。足すなら、両方に「空いている時間を指で長押しすると、その時間の入った作成画面が開きます」の形（新機能の文の 3 つ目の点と同じ字）を足す（§6 のまだのことに書いた）。
- 字数（L-9 の数え方）: **1,745 字**（「時刻のある」を足す前は 1,740 字。下書きは印の行を入れて 1,761 字）。4,000 字まで 2,255 字残る。`wc -c` は 4,234 バイト（前は 4,219）。
- **L-9 の照らし**: `locales.json` の ja の `fields` に `description.txt` は無いので、`lint.py` の L-9 はこのファイルを読まない（ja の説明は 1.2 から Connect にだけあったため）。そこで L-9 の説明の決まりを手で当てた: (1) 4,000 字まで ○。(2) 利用規約の URL: ja は日本語のページ（`app/terms.html`）のまま（README の「URL は日本語のページ」の 1.2.1 からの段「ja は日本語のページのまま」）。L-9 の決まり（`englishPagesPublished = true` のとき英語の `app/en/terms.html` を求め、日本語の方があると止める）は ja 以外のための物なので、`fields` に足すと止まる。だから足していない。Apple 標準 EULA の URL もある ○。(3) 価格の記号と額: ja は書いてよい（README の「価格の額を書かない（ja 以外）」）。価格の行は下書きのまま（Connect の今の値と照らすのは、1.5 を入れる前のリードの務め。PROPOSALS_STORE_1202 §4.2）。(4) Apple の商標・「無料」: 説明の中では書いてよい（L-9 が止めるのは名前・サブタイトル・キーワードだけ）。
- 下書きのファイル（`source-ja/description-1.5-draft.txt`）は消していない（PROPOSALS_STORE_1202 が指す元の字の記録。消すかはリードが決める）。

### 2.2 source-ja（`source-ja/description.txt`。ほかの 15 ロケールの元）

**足したのは 2 か所（6 行）だけで、ほかの行は 1 バイトも替えていない**（行ごとに比べて、違いが挿入だけであることを機械で確かめた）。差:

```
@@ -7,0 +8 @@（「■ できること」のタップの行の後）
 ・予定をタップして編集・削除できます。「＋予定」やなぞり書きで新しい予定を作れます。
+・週・日のページでは、時刻のある予定を指で長押しして、時刻や日、長さを変えることもできます。
@@ -15,0 +17,5 @@（「■ できること」の最後の行と空の行の後、「■ Google カレンダーを使うには」の前）
 ・手書きは 設定 › データ ›「手書きを書き出す」で、…書き出しは購読していなくても使えます。
 
+■ 書く所と、拡大・縮小
+・日と週のページは、24 時間の欄の下に広い「自由メモ」があります（時間の欄の 2 倍以上の長さ）。日のページは右にも「メモ」の欄があります。
+・前後のページは横につながり、境目をまたいで書けます（週・日・月・年。月のページは下のメモ欄でまたげます）。設定 › ページ でオフにできます。
+・2 本の指を広げると拡大、つまむと縮小します。拡大すると、小さなマスにも細かく書けます。
+
```

| 足した行 | 元の字 | 理由 |
| --- | --- | --- |
| 指で動かす（新しい 8 行目） | ja の 1.5 の行（§2.1）に句点を付けた字（リードの決めの後は「時刻のある」も ja と同じく足した。§7 の 2） | ja と同じ中身・同じ所（タップの行のすぐ後）。source-ja の「・」の行は句点で終わる |
| 「■ 書く所と、拡大・縮小」（新しい 17 行目） | ja の下書きの節の見出しと同じ字 | 自由メモ・横つなぎ・拡大と縮小の 3 行を、ja と同じ見出しの下にまとめた（「■ できること」に足すと、1 つの節に 15 行が並ぶ） |
| 自由メモ（18 行目） | ja の下書きの 12 行目に句点 | 契約 §7.4.1 の「自由メモ」。日の右の「メモ」の欄の 1 文も ja のまま入れた（下書きの同じ行）。「（時間の欄の 2 倍以上の長さ）」は ja の既定（PROPOSALS_STORE_1202 の選ぶもの 4。残す）と同じにした。本人が ja で外したら、ここも外す |
| 横つなぎ（19 行目） | ja の下書きの 14 行目に句点 | 契約 §7.4.1 の「横つなぎ」。字はアプリの `settings.page.span.footer` と同じ中身（週・日・月・年、月は下のメモ欄でまたぐ） |
| 拡大と縮小（20 行目） | ja の下書きの 15 行目に句点 | 契約 §7.4.1 の「拡大と縮小」。本人の 12/2 の言葉（PROPOSALS_STORE_1202 §0） |

- **足さなかった下書きの行**: 月のメモ欄（13 行目）・等倍のボタン（16 行目）・メモ欄の紙（17 行目）・ペンとツールバーの節・保存の節。契約 §7.4.1 が 15 ロケールに足す中身を「自由メモ・拡大と縮小・横つなぎ・指で動かす」の 4 つに決めているため（訳と逆翻訳を小さく保つ）。横つなぎの行の「下のメモ欄」は、その行だけで分かる字。
- 置き場所を ja の下書きと同じ形（指で動かすは「■ できること」のタップの行の後、ほかの 3 つは新しい節）にしたのは、確認ページで ja と 15 ロケールの説明を並べたときに、同じ所に同じ中身が見えるようにするため。
- 字数（L-9）: 1,338 字 → **1,590 字**（`wc -c` 3,141 → 3,861 バイト。「時刻のある」を足す前は 1,585 字・3,846 バイト）。
- **訳の字数の目安【計算】**: 今いちばん長い fr-FR の説明は 2,882 字で、今の source-ja の約 2.15 倍。足した 247 字が同じ割合なら約 530 字増えて約 3,410 字（4,000 字まで約 590 字）。de-DE（2,863 字）も同じくらい。X が訳した後に数える（数えた字は §2.3。fr-FR は 3,664 字で、この目安より約 250 字長かった）。
- X への手がかり（アプリの語）: 「自由メモ」＝ `paper.freeMemo`（en Free Notes）、「メモ」＝ `paper.memo`（en Notes）、「設定 › ページ」＝ `settings.title` ＋ 設定のページの節の見出し（審査メモの en は Settings > Pages）、「下のメモ欄」＝ GLOSSARY §7 の語（`toast.growthCap` の notes area）、「マス」＝ GLOSSARY §2・§8（en cell）、「長押し」「時刻・日」「長さ」＝ GLOSSARY §9.1 の 1・6・7 行目。説明の今の訳の「設定 › データ ›「手書きを書き出す」」の書き方（各言語の › と引用符）にそろえる。

### 2.3 訳の字の選び（11 組）

書いた人は D2 の役 X（2026-12-02）。11 のフォルダの `description.txt` に、source-ja と同じ 2 か所・6 行を足した。**ほかの行は 1 バイトも替えていない**（行ごとに比べて、違いが 2 つの挿入・6 行だけであることを機械で確かめた。`git diff --numstat` も 11 のフォルダとも 6 行足し・0 行消し）。

**フォルダごとの差**（行の番号は前のファイルの番号。足した後の番号は 1 つ目の挿入の分だけ後ろへずれる）:

| フォルダ | 1 つ目の挿入（1 行） | 2 つ目の挿入（5 行） | 替えた行・消した行 |
| --- | --- | --- | --- |
| en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・es-MX・es-ES | 7 行目（タップの行「予定をタップして編集・削除…」の訳）の後に、指で動かす行（`@@ -7,0 +8 @@`） | 14 行目（書き出しの行）と 15 行目（空の行）の後、16 行目（「■ Google カレンダーを使うには」の訳の見出し）の前に、見出し 1 行・3 行・空の行 1 行（`@@ -15,0 +17,5 @@`。source-ja の A の差と同じ形） | 0・0 |
| pt-PT | 同じ（7 行目の後。`@@ -7,0 +8 @@`） | 15 行目（書き出しの行）と 16 行目（空の行）の後、17 行目（「■ Para usar o Google Calendar」）の前（`@@ -16,0 +18,5 @@`）。pt-PT は言語の行の後に「画面はブラジルのポルトガル語」の 1 行があるため、1 行後ろ | 0・0 |

- 置いた所は source-ja と同じ（タップの行のすぐ後と、「■ できること」と「■ Google カレンダーを使うには」の間の新しい節）。確認ページで 16 ロケールを並べたときに、同じ所に同じ中身が見える（§2.2）。
- es-ES の足した 6 行は es-MX と 1 バイトも同じ（スペインと中南米で分ける語が無い。「Añadir」などの語は使っていない。設定の道の Ajustes はアプリの es の字で、es-MX の説明の今の「Ajustes > Datos」と同じ）。

**字の選び**:

| ja の語 | 選んだ語 |
| --- | --- |
| 指で動かす行の形 | 各言語の説明の、すぐ上のタップの行と同じ形: fr・de・it・es・pt は不定詞の行（fr changer aussi l’heure, le jour ou la durée d’un évènement en maintenant le doigt dessus、de außerdem Uhrzeit, Tag oder Dauer eines Termins ändern, indem Sie ihn mit dem Finger gedrückt halten、it cambiare anche…tenendolo premuto con il dito、es cambiar también…manteniéndolo pulsado con el dedo、pt-BR mudar também…mantendo-o pressionado com o dedo、pt-PT alterar também…tocando nele e mantendo o dedo）、en・zh・ko は文（en you can also touch and hold an event with your finger to change its time, day or length、zh 还可以用手指长按日程来更改时间、日期或时长・還可以用手指長按行程來更改時間、日期或時長、ko …길게 눌러 시간, 날짜, 길이를 바꿀 수도 있어요）。長押し・時刻・日・長さは §1.2 と同じ GLOSSARY §9.1 の語。「週・日のページでは」は各言語の説明の 4 行目のページの名前の並べ方（en week and day pages、zh 周、日页面・週、日頁面、ko 주, 일 페이지、fr les pages de semaine et de jour、de Wochen- und Tagesseiten、it le pagine di settimana e giorno、es las páginas de semana y día、pt as páginas de semana e dia）。「も」（ほかの操作に加えて）は also・还・還・-도・aussi・außerdem・anche・también・también |
| 時刻のある予定（リードの決めの後に足した。§7 の 2） | GLOSSARY §9 に行の無い語なので、§9.1 の 6 行目の「時刻」の語を使った「時刻のある予定」の形: en a timed event（SUPPORT.en の FAQ の 1 文目 timed events・審査メモの a timed event と同じ）、zh-Hans 有具体时间的日程、zh-Hant 有具體時間的行程、ko 시간이 정해진 일정、fr un évènement avec horaire（horaire は §9.2 の注の `toast.event.resized` の fr の語。heure を 2 回続けない）、de eines Termins mit Uhrzeit、it un evento con orario、pt-BR um evento com horário、pt-PT um evento com hora marcada（pt-PT の時刻は a hora。「com hora」だけでは足りないので marcada を添えた）、es-MX・es-ES un evento con hora。どの言語も、すぐ後の「時刻を変える」と同じ語をくり返す（ja の「時刻のある予定を…時刻や日」と同じ形）。判定の後に GLOSSARY §9.1 に行を足すかは X・リードが決める |
| ■ 書く所と、拡大・縮小（見出し） | en Writing space and zoom、zh-Hans 书写区域与放大、缩小、zh-Hant 書寫區域與放大、縮小、ko 쓰는 곳과 확대·축소、fr Espace d’écriture et zoom、de Platz zum Schreiben und Zoomen、it Spazio per scrivere e zoom、es Espacio para escribir y zoom、pt Espaço para escrever e zoom。fr・de・it・es・pt・en は「拡大・縮小」を 1 語の zoom（1.4.3 の等倍の点の zoom・Zoom）にした。見出しを短くするため |
| 24 時間の欄・時間の欄 | アプリに字の無い語。en the 24-hour time section・the time section、zh 24 小时栏・时间栏、zh-Hant 24 小時欄・時間欄、ko 24시간 칸・시간 칸、fr la zone des 24 heures・la zone des heures、de der 24-Stunden-Bereich・der Stundenbereich、it la sezione delle 24 ore・la sezione delle ore、es la zona de las 24 horas・la zona de las horas、pt a área das 24 horas・a área das horas |
| 「自由メモ」「メモ」の欄 | アプリの `paper.freeMemo`・`paper.memo` の字を引用符で囲んだ（en “Free Notes” area・“Notes” column（SUPPORT.en の “Free Notes” area below 24:00、“Notes” column on the right と同じ）、zh “自由备忘”・“备忘”栏、zh-Hant 「自由備忘」・「備忘」欄、ko ‘자유 메모’・‘메모’ 칸、fr zone « Notes libres »・colonne « Notes »、de Bereich „Freie Notizen“・Spalte „Notizen“、it area “Note libere”・colonna “Note”、es zona de “Notas libres”・columna de “Notas”、pt área de “Notas livres”・coluna de “Notas”（pt-PT もアプリの pt-BR の字））。機械で照らした |
| （時間の欄の 2 倍以上の長さ） | 「以上」なので「少なくとも 2 倍」（en at least twice as long、fr au moins deux fois plus longue、de mindestens doppelt so lang、it lunga almeno il doppio、es al menos el doble de larga、pt com pelo menos o dobro do comprimento、zh 2 倍以上、ko 2배 이상）。A の §2.2 のとおり、本人が ja でこの括弧を外したら、11 のフォルダでも外す |
| 前後のページは横につながり、境目をまたいで書けます（週・日・月・年。月のページは下のメモ欄でまたげます） | アプリの `settings.page.span.footer`（設定 › ページ の脚注）の各言語の字にそろえた: 境目 en boundary、zh 交界处・交界處、ko 경계、fr jonction（à cheval sur la jonction）、de Übergang（über den Übergang hinweg）、it confine（a cavallo del confine）、es unión（cruzando la unión）、pt emenda（atravessando a emenda）。下のメモ欄も同じ脚注の字（en in the notes area at the bottom、zh 下方的备忘栏・下方的備忘欄、ko 아래쪽 메모 칸、fr la zone de notes du bas、de im Notizbereich unten、it nell’area delle note in basso、es la zona de notas de abajo、pt-BR na área de notas de baixo（1.4.4 から送られた「na … na」の直しの後の字、f1e7998））。括弧の「週・日・月・年」は「…のページ」と書き足した（en week, day, month and year pages など。ページの名前だけが並ぶと何の名前か分からないため） |
| 設定 › ページ でオフにできます | 各言語の説明の今の「設定 › データ ›『手書きを書き出す』」と同じ書き方で、`settings.title` ＋ `settings.page.header` の字: en Settings > Pages、zh-Hans “设置” > “页面”、zh-Hant 「設定」>「頁面」、ko 설정 > 페이지、fr Réglages > Pages、de Einstellungen > Seiten、it Impostazioni > Pagine、es・pt Ajustes > Páginas（pt-PT もアプリの pt-BR の字。iOS の「設定」アプリの Definições ではない）。機械で照らした。「オフにできます」は en turn this off、zh 关闭・關閉、ko 끄다、fr désactiver cette option、de ausschalten、it disattivarlo、es desactivarlo、pt desativar |
| 2 本の指を広げると拡大、つまむと縮小します | GLOSSARY §2 の行（2 本の指を広げる（拡大）・つまむ（縮小））の字をそのまま（en Spread two fingers to zoom in, and pinch to zoom out（SUPPORT.en の FAQ と同じ）、zh 双指张开可放大，双指捏合可缩小・兩指張開可放大，兩指捏合可縮小、ko 두 손가락을 벌리면 확대, 오므리면 축소、fr Écartez deux doigts pour zoomer, pincez pour dézoomer、de Zwei Finger spreizen zum Vergrößern, zusammenziehen zum Verkleinern、it Allarghi due dita per ingrandire, le avvicini per rimpicciolire、es Separe dos dedos para ampliar y júntelos para reducir、pt Afaste dois dedos para ampliar e aproxime-os para reduzir） |
| 拡大すると、小さなマスにも細かく書けます | マスは GLOSSARY §8 の 1 行目（cell・格子・칸・case・Feld・casella・casilla・célula）。「細かく」は en in fine detail、zh・zh-Hant 写得很细・寫得很細、ko 세밀하게、fr finement、de fein、it con precisione、es con detalle、pt-BR com detalhes、pt-PT com pormenor |

**字数**（L-9 の数え方。機械で数えた）:

| ロケール | 前の字 → 1.5 の字 | `wc -c`（前 → 1.5） | 4,000 字まで |
| --- | ---: | ---: | ---: |
| ja（新しいファイル、A） | — → 1,745 | — → 4,234 | 2,255 |
| source-ja（A） | 1,338 → 1,590 | 3,141 → 3,861 | 2,410 |
| en-US（en-GB・en-AU・en-CA も） | 2,565 → 3,230 | 2,610 → 3,293 | 770 |
| zh-Hans | 1,113 → 1,327 | 2,364 → 2,964 | 2,673 |
| zh-Hant | 1,112 → 1,324 | 2,377 → 2,975 | 2,676 |
| ko | 1,441 → 1,760 | 2,886 → 3,624 | 2,240 |
| fr-FR（fr-CA も） | 2,882 → 3,677 | 3,045 → 3,888 | 323 |
| de-DE | 2,863 → 3,645 | 2,952 → 3,767 | 355 |
| it | 2,713 → 3,477 | 2,797 → 3,588 | 523 |
| pt-BR | 2,643 → 3,404 | 2,762 → 3,569 | 596 |
| pt-PT | 2,789 → 3,547 | 2,929 → 3,730 | 453 |
| es-MX | 2,734 → 3,491 | 2,819 → 3,614 | 509 |
| es-ES | 2,724 → 3,481 | 2,810 → 3,605 | 519 |

- 表の 1.5 の字は、リードの決めの後に 8 行目へ「時刻のある予定」を足した後の数（2026-12-02、機械で数えた。§7 の 2）。足す前は ja 1,740・source-ja 1,585・en-US 3,225・zh-Hans 1,321・zh-Hant 1,318・ko 1,752・fr-FR 3,664・de-DE 3,633・it 3,466・pt-BR 3,392・pt-PT 3,530・es-MX 3,482・es-ES 3,472。
- どれも 4,000 字より下で、L-9 は ok（12 のロケール。説明の URL は英語のページのまま、価格の記号なし）。ただし **fr-FR は 323 字、de-DE は 355 字しか残らない**（足す前は 336・367）（§2.2 の目安の約 3,410 字より約 250 字長い。足した 247 字が fr では 782 字になった（約 3.2 倍。今の説明全体の約 2.15 倍より大きい。ja の短い語（長押し・時刻・自由メモ など）が、どの言語でも数語になるため））。次の版で説明に行を足すときは、先に fr-FR と de-DE を数える。

## 3. 審査メモ（契約 §7.5）

- `review-note.txt` は **3,766 → 3,992 バイト**（`wc -c`。最後の改行を除くと 3,991 バイト。A の時点は 3,970 で、判定の後に +10（下の §3.1 の (c)〜(e)）、リードの決めの後に日本語の要約で +12（§7 の 3））。4,000 バイトまで 8 バイト残る。**その後**、2026-12-03 の D1 の c7b97ce で記録の段に "sizes" の 1 語が入って **3,999 バイト**（L-9 の数え方で 3,998。契約 §14.32）、2026-12-04 に §3.1 の (b) の「 (↶)」を外して **3,993 バイト**（−6。L-9 の数え方で 3,992、3,740 字。§8）、2026-12-05 に記録の段に同期の時間を足して **3,999 バイト**（+6。L-9 の数え方で 3,998、3,746 字。下の §3.2、契約 §15.11）。今は 4,000 バイトまで 1 バイト（L-9 の数え方で 2 バイト）残る。
- 替えたのは「What is new in 1.4.4」の段（4 行、828 バイト（後ろの空の行を含む））→「What is new in 1.5」の段（4 行、1,089 バイト）と、日本語の要約の 1.4.4 の文（280 バイト）→ 1.5 の文（235 バイト。リードの決めの前は 223 バイト）だけ。「What is new in」の行は 1 つだけで、1.4.4 の段は残していない。ほかの段（サインイン不要・言語・To test・購読・記録・サーバー無し・6 つの URL）と要約の最後の「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は 1 バイトも替えていない（行ごとに機械で照らした）。
- 契約の字のままなら 3,951 バイト（契約 §7.5 の計算と同じ数になることを確かめた）。

**新しい段（英語）**:

1. Events move with a finger. On week and day pages, touch and hold a timed event (0.5 s; 0.7 s with "Use Finger" on) and drag it up or down to change the time in 15-minute steps, or sideways to another day. It is saved once, when the finger lifts; "Undo" in the message or the toolbar's undo button puts it back. Lifting without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. With "Use Finger" off, holding an empty time slot opens the Add Event screen at that time (nothing is saved until Save); with it on, tap "Create Event Here" after the hold.
2. Apple Pencil never moves events; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. Handwriting stays where it was written. Events change only after the user's own touch, within the full calendar access already requested.
3. To check (trial or subscription; in View Only, moving shows the purchase screen): add a timed event in the Calendar app, open its week page, hold it with one finger and drag it down. App Privacy stays "Data Not Collected".

（1 の 3 文目の「 (↶)」は 2026-12-04 に外した。§3.1 の (b)、§8。「What is new in 1.5」の段は 6 バイト短くなった。）

**日本語の要約の新しい文**: 「指で予定を動かせるようになりました（週・日のページで長押しして時刻・日・長さを変える。開く・複製・削除のメニュー。取り消せる。Apple Pencil では予定は動かない）。」（契約 §7.5 の案の最後の句「Apple Pencil は書くだけ」を、リードの決め（2026-12-02 05:1x）で英語の 2 の「Apple Pencil never moves events」（§3.1 の (d)）にそろえた。§7 の 3。ほかは契約の案のまま）

### 3.1 契約 §7.5 の英語から替えた所（5 つ。(a)・(b) は A がアプリの en の語を GLOSSARY §9 にそろえた所、(c)〜(e) は判定の後に直しの役が替えた所）

| 所 | 契約の字 | 入れた字 | 理由 |
| --- | --- | --- | --- |
| (a) 1 の 5 文目 | holding an empty time opens the new-event sheet at that time | holding an empty time **slot** opens the **Add Event screen** at that time | GLOSSARY §9.1 の 21 行目（作成画面 = the Add Event screen。題名はアプリの `event.title.create` の en の Add Event）と 22 行目（空いている時間 = an empty time slot）。審査の人は画面の題名で見つけられる（+6 バイト） |
| (b) 1 の 3 文目 | the toolbar's undo puts it back | the toolbar's undo button puts it back（2026-12-04 までは the toolbar's undo button (↶) puts it back） | GLOSSARY §9 の決めたことの「両方を 1 つの文に書くときは場所で分ける」形（“Undo” in the message, or the toolbar's undo button (↶)）。↶ の名前（`toolbar.undo` の Undo）は読み上げだけで、画面には ↶ の形しか出ないので、形を添えた（+13 バイト）。**2026-12-04 に「 (↶)」を外した**（−6 バイト。§8。↶ は Connect が受け付けた前例の無い字で、1.4.5 で ☁・⚙ が 409 で拒まれたため。名前の undo button は残る） |
| (c) 1 の 4 文目（判定の後） | Holding without moving shows Open, Duplicate and Delete … | **Lifting** without moving shows Open, Duplicate and Delete … | 判定 J1 の F3・J2 の should。Holding だと押さえている間にメニューとつまみが出るように読めるが、出るのは動かさずに指を離したとき（契約 §0.1、§3.5 の `.ended(moved: false)`。新機能の文の 2 つ目の点・SUPPORT も同じ）。審査の人の確かめ方に効く。Holding と Lifting は同じ 7 字（±0 バイト） |
| (d) 2 の 1 文目（判定の後） | Apple Pencil still only writes; | Apple Pencil **never moves events**; | 判定 J1 の nit F5・J2 の nit。既知の制限（契約 0i-48、SUPPORT の S.l.c）では、週・日の上の終日の欄のメニューは Apple Pencil の長押しでも開く。審査の人が Pencil で終日の欄を長押ししてメニューが出ても、「only writes」と食い違わない字にした（Pencil で予定は動かない、は契約 §0.1 のとおり）（+1 バイト）。日本語の要約の「Apple Pencil は書くだけ」は、判定の後には契約 §7.5 の案のまま替えなかった（REVIEW 23 の F5 の扱い）が、リードの決めの後に「Apple Pencil では予定は動かない」にした（§7 の 3） |
| (e) 2 の 3 文目（判定の後） | within the full access already requested | within the full **calendar** access already requested | 判定 J1 の nit F7（R の気づき 4）。この文は許可の説明の文を替えない代わり（0i-34）の 1 文なので、何のフルアクセスかを書いた（+9 バイト） |

- 契約の字のままにしたアプリの語: "Use Finger"（`toolbar.fingerToggle`）、"Undo"（`toast.event.undo`）、Open・Duplicate・Delete（`event.menu.open`・`event.menu.duplicate`・`event.delete`）、"Create Event Here"（`event.createHere`）、Save（`event.save`）、View Only（`kit.plan.badge.readOnly`）、handles（GLOSSARY §9.1 の 9 行目）、touch and hold（1 行目）。どれも GLOSSARY §9 とアプリの en の今の字と同じ。引用符は 1.4.4 と同じ ASCII の "。
- 契約 §7.5 は「アプリの en の字が D2 の訳で長くなったら、1 の『(Delete asks first)』の外の字から削る」と言う。X の §9 の字は契約の案と同じ長さで、削らずに入った。判定の後の (c)〜(e) で +10 バイト、3,980 バイト。リードの決めの後の日本語の要約で +12 バイト、**3,992 バイト（8 バイト残る）**。その後 c7b97ce（記録の段の "sizes"）で 3,999、2026-12-04 の §8 で 3,993（7 バイト残る）。
- 判定 J1 の nit F6（長押しの時間と手のひらの数は仮の数で、確かめ表の結果で直す。契約 §0.5）: 確かめ表の後に数を替えたら、この段の 0.5 s・0.7 s・1.5 s も替えて、バイトを測り直す（数の桁が同じなら ±0 バイト）。この手順は記録 `docs/R1_5.md`（リードのファイル）の D3・D4 の段取りに書く物で、この段では書いていない。
- **言い過ぎの照らし**（契約 §7.5 の最後の段）: 「X だけが変わった」の形の文は無い。手のひらは「is designed to ignore」で、「決して動かない」と言い切らない（判定の後の (d)「Apple Pencil never moves events」は Pencil の話で、Pencil で予定を押しても動かないことは仮の数に頼らない。契約 §0.1・§3.3）。空いた所の長押しは「opens the Add Event screen … (nothing is saved until Save)」で、「予定を作る」と言わない。2 の最後の文は、許可の説明の文を替えない代わりの 1 文（0i-34）。
- 問い 1 の既定（となりの週・日へ運べる）は「or sideways to another day」に含まれる（となりの週の日も「another day」）。問い 2 の既定（繰り返しは「この回だけ」）は、審査メモでは言わない（契約 §7.5 の字に無く、A の時点で 30 バイト、今は 8 バイトしか残らない）。

### 3.2 2026-12-05 の直し: 記録の段に同期の時間を足した（リードの決め L24。契約 §15.11）

- **替えた字**（`review-note.txt` 14 行目、記録の段。1 か所だけ）: "touch types, sizes and elapsed times" → "touch types, sizes, elapsed and sync times"（+6 バイト）。公開中の 1.4.5（f253227）の字から数えると "touch types and elapsed times" → "touch types, sizes, elapsed and sync times"（契約 §15.11。§14.32 の 6 の "sizes" の替えは記録として残る）。
- **わけ**: 1.4.5 から、TestFlight と審査の版の「記録」には同期にかかった時間（「--- sync ---」の下、`Sync/SyncTimeLog.swift`）も入る。1.4.5 の審査メモはそれを「What is new in 1.4.5」の 5 で言っていた（"the sync times in the log sheet stay on the device"）が、記録の段には書いていなかった。1.5 は「What is new」の段を入れ替えるので、その事実は記録の段で言う（1.4.5 の取り込み 1 の「表の外の判断」4 で D2 に回した宿題）。
- **字の選び**: "elapsed times and sync times" ではなく "elapsed and sync times" と短く言ったので、ほかの語を 1 つも削らずに 4,000 バイトに入った。削る所を決める要が無かった（契約 §7.5 は英語の 1、この文書の前の記録と REVIEW §24 の F3 は日本語の要約と、記録が食い違っていたが、どちらも使っていない）。日本語の要約は記録に触れないので替えていない。
- **数**: `wc -c` で 3,993 → 3,999 バイト。L-9 と whatsnew15 の数え方（最後の改行を除く）で 3,992 → 3,998。字数 3,740 → 3,746。記録の段は 488 → 494 バイト（1.4.5 の記録の段は 481）。4,000 バイトまで 1 バイト（L-9 の数え方で 2 バイト）残る。この後に字を足すときは、先に英語の 1 を短くしてから入れる（契約 §7.5・§15.11）。
- **言い過ぎの照らし**: 「It holds only」の後の一覧に足したのは時間だけ。括弧の「no handwriting content, dates or personal information」は正しいまま（`SyncTimeLog.swift:8-10` はページの id・名前・手書き・日付・アカウントを書かず、時刻は最初の行からの秒でメモリにだけ持つ）。「nothing is sent automatically」と「never appears in App Store builds」も替わらない。
- **知っている nit（足していない物。リードの決め L24）**: 「It holds only」の後の一覧は、記録の中身のすべてではない。同期の行には時間のほかに、ページの数（pull の n=・del=・echo=、leave の dirty=・unsent dirty=）、回線の種類と省データ（net now up cell low・net lost・net back など）、失敗の種類の語（net・quota・auth など）、きっかけの名前（via launch・active・follow・poll・network・tap・push・leave）、events refresh / events changed の行、state …KB も入る（state …KB は REVIEW 23 の追記 5 の読みでは "sizes" に入る）。どれも ASCII で、書いた字や個人の情報ではないので、約束は偽にならない。足すには 1 バイトでは足りないので、足していない。REVIEW 23 の追記 6 にも同じ一覧を書いた。
- 元を見ない逆翻訳と判定: REVIEW 23 の追記 6。

## 4. SUPPORT（契約 §7.6）

この文書の外（役 W。`docs/SUPPORT.md`・`SUPPORT.en.md` と Web の枝 `r15-legal`）。A の commit は SUPPORT に触れていない。リードの決め（2026-12-02 05:1x）の後に替えた SUPPORT の 2 文（小さな動き・削除と ↶）は §7 の 1・4 に書いた。

## 5. 本人の答えが既定と違うとき・落とし所で回したときに替わる文

契約 §7.4 と §8.5（「落とし所で切る物と替える物」の表）のとおり。替えたら、替えた文の元を見ない逆翻訳と判定をやり直し、確認ページで「この内容で入れてよい」をもらい直す（落とし所 2 のとき）。12/10 の決めの後に 1 通りだけ書く（契約 §7.4）。

| 答え・回した物 | 新機能の文（16 ロケール） | 説明の 1.5 の行（16 ロケール） | 審査メモ |
| --- | --- | --- | --- |
| 問い 1 で B・落とし所 1（となりの週・日へ運ぶ） | 1 つ目の点の括弧「（横につないだページでは、となりの週や日へも運べます）」を消す | 替えない（となりのページのことを言っていない） | 替えない（「sideways to another day」はページの中でも正しい） |
| 問い 2 で B | 4 つ目の点の「繰り返しの予定は「この回だけ」動かします。」を「繰り返しの予定は「この回だけ」か「以降すべて」を選べます。」に（契約 §7.4）。「以降すべて」はアプリの `recurrence.futureEvents` の字（GLOSSARY §9.1 の 16 行目） | 替えない | 替えない |
| 問い 3・落とし所 2（「ここに予定を作る」） | 3 つ目の点の括弧「（「指でも書く」がオンのときは、…押します）」を消す | 替えない | 1 の最後の句「; with it on, tap "Create Event Here" after the hold」を消す（契約 §8.5 の表の 2） |
| 問い 3・落とし所 3（読み上げで時刻を変える） | 7 つ目の点を「VoiceOver で、紙の上の予定を読み上げられるようになりました。」に（契約 §8.5 の表の 3） | 替えない | 替えない（読み上げのことを言っていない） |
| 問い 3・落とし所 4（「指でも書く」オンの長押し全部） | 「iPhone で『指でも書く』がオンのときは、次の版から」の 1 文を足す（契約 §8.5 の表の 4。どの点に足すかと字はリードが決める）。3 つ目の点の括弧も消す（「ここに予定を作る」も出ない） | 「指でも書く」がオンのときは動かせないことを括弧で足す（契約 §8.5 の落とし所 2 の「説明の 1 行」） | 1 の「0.7 s with "Use Finger" on」と最後の句を消す |
| 問い 3 で B・C | 替わる文は無い（全部そろうまで待つ） | — | — |
| 本人が契約 §0.5 の「言っていただければ替えられること」で、招待された予定や出席者のいる予定も指で動かせるようにと言ったとき | 4 つ目の点の 3 文目（判定の後の字「招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。」）を、動かせるようにした組に合わせて替えるか消す（字はそのときにリードが決め、11 の訳と逆翻訳をやり直す） | 替えない | 替えない（審査メモはこの 2 つの組を言っていない） |

- どの場合も、アプリのキーは消さない（契約 §7.1）。
- 判定の後に替えた 4 つ目の点の 1 文目（「画面の下に」）と 3 文目は、3 つの問いの答えでは替わらない（問い 2 で B のときに替わるのは 2 文目だけ）。
- 新機能の文の 2 つ目の点（メニューとつまみ）・5 つ目（手のひら）・6 つ目（手書きは元の時刻）・8 つ目（K-8）は、どの落とし所でも替わらない（手のひら・取り消し・守りは削らない、契約 §8.5）。

## 6. 確かめたことと、まだのこと

**機械で照らしたこと（A、2026-12-02）**（使い捨ての道具は scratchpad の `r15-a-tools/`。リポジトリには入れていない）:

- `ja/whatsnew.txt` は契約 §7.4 の `>` の行の 8 つと 1 字も同じ。`source-ja/whatsnew.txt` は ja → 空の行 → 1.4.4 と同じ訳についての 1 行。
- `ja/description.txt` と下書きの違いは、【1.5 で足す】の行 → 1.5 の行の 1 行だけ。1.5 の行の中に契約 §7.4.1 の 2 つ目の文「指で長押しして、時刻や日、長さを変えることもできます」がそのまま入っている。
- `source-ja/description.txt` の前の 27 行は、順も字もそのまま（違いは 2 か所の挿入、6 行だけ）。
- `review-note.txt`: 替えた段と要約の 1.4.4 の文のほかは、1.4.4 のファイルと行ごとに同じ。契約の字のままなら 3,951 バイトで、契約 §7.5 の計算と同じ。
- `tools/l10n/lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` の結果は commit の文に書いた（アプリの文（`tools/l10n`・`Localizable.xcstrings`）には触れていない）。`locales.json` は JSON として読める（ja の `whatsnewSource` を 1.5 の字にした）。

**まだのこと**:

- 役 X: **済み**（2026-12-02）。11 のフォルダの `whatsnew.txt` を訳し、各言語の `description.txt` に 2 か所（6 行）を足した（ほかの行は 1 バイトも替えていない。機械で照らした）。字の選びと字数は §1.2・§1.3・§2.3。
- 役 R: **済み**（24bc826）。元を見ない逆翻訳（`docs/i18n/back/store-1_5.md`（新機能の文と説明の足した行）・`store-1_5-en.md`（審査メモの英語の新しい段と SUPPORT.en））。判定の 2 役（J1・J2）も済み。[REVIEW.md](../i18n/REVIEW.md) の 23（契約 §7.3）に結果と扱いを書いた（× 0。判定の後に替えた訳は、直しの役が 2 回目の逆翻訳をした弱い形。REVIEW 23 の頭）。日本語の元（ja・source-ja）には逆翻訳は要らない。
- 判定で見てほしい所（A が契約の字のままにした所）: 新機能の文の 4 つ目の点の「すぐ下に出る「取り消す」」（「予定のすぐ下」とも読めるか）と ↶ の条件を書かないこと、7 つ目の点が「時刻を」だけで日を言わないこと。説明の 1.5 の行に足した「週・日のページでは、」「予定を」。審査メモの 2 か所の替え。X が訳で足した所: 4 つ目の点の「すぐ下に出る」を 11 の訳では「画面の下にすぐ出るメッセージの」とした（§1.2。逆翻訳に ja に無い字が出る）、週・日の上の終日の欄の各言語の語（GLOSSARY §9 に無い。§1.2）、pt-PT の um intervalo de tempo livre（§1.2）。
  - **判定の結果**（REVIEW 23）: 「すぐ下に出る」は「画面の下にすぐ出る」にした（F4）。4 つ目の点の 3 文目は招待された予定について言い過ぎで、替えた（F1）。↶ の条件を書かないこと・7 つ目の点が「時刻を」だけなこと・説明の「週・日のページでは、」「予定を」は ○。審査メモの 2 か所の替えは ○ で、ほかに 3 か所を替えた（§3.1 の (c)〜(e)）。週・日の上の終日の欄の語は ○ で GLOSSARY §9.1 の 26 行目に足した。pt-PT の um intervalo de tempo livre は ○ で GLOSSARY §9.1 の 22 行目に注を足した。
- リードが決めること: 説明に「長押しで予定を作る」（空いた時間の長押し）の 1 文を足すか（§2.1。足すなら ja と source-ja の両方）。~~説明の 1.5 の行を「週・日のページでは、時刻のある予定を指で長押しして…」にするか~~ → **リードが決めた（2026-12-02 05:1x）。替えた（§7 の 2）**（判定 J1 の nit F10・J2 の nit。前の字は、終日の予定・日をまたぐ予定・招待された予定なども動かせるように読め、長さもつまみで変えることを書いていない。16 ロケールとも替え、ほかの行は 1 バイトも替えていない。REVIEW 23）。下書きのファイルを残すか。ja の説明の価格の行を Connect の今の値と照らすこと（PROPOSALS_STORE_1202 §4.2）。L-9 に ja の説明（日本語のページの URL）を読ませるか（`tools/l10n` の直しになる）。
- 本人の確認ページで見せる（16 ロケールの新機能の文・説明の替わる所・審査メモ。説明は今 Connect にある字との差で見せる）。D4 で Connect の版 1.5 の説明と新機能の文に入れて読み戻す（契約 §7.4.1）。
- `README.md`（ルート）・`docs/DESIGN.md`・`docs/M7_PLAN.md` の直しはリード（契約 §7.8）。この commit は `docs/store/` の文だけ。

## 7. リードの決め（2026-12-02 05:1x JST）の後の直し

書いた人は D2 の直しの役（書き手・訳し手。2026-12-02 05:2x、枝 `r15-w-d2`、手元だけ）。リードの 5 つの決めのとおりに替えた。**替えた文の元を見ない逆翻訳と判定はまだ**（この役は逆翻訳を書かない。[store-1_5.md](../i18n/back/store-1_5.md)・[store-1_5-en.md](../i18n/back/store-1_5-en.md) の頭に、まだの文の id を書いた）。新機能の文（`whatsnew.txt`）と `promo.txt` は替えていない。

1. **小さな動き**（記録 `docs/R1_5.md` の「D1a」のリードの決め 3）: アプリは動かした量を近い 15 分へ丸め（契約 §3.4・0i-54）、画面の 10 pt に満たない指の動きは無いものとする（`EventDrag.touchSlop`）。だから「15 分に満たない動きでは何も変わらない」は合わない（7.5 分ほどの動きで 15 分動く）。作りは替えず、字を替えた。
   - `SUPPORT.md` の「動かすとき：」の 1 つ目の点（S.m.1）: 「15 分に満たない小さな動きでは、何も変わりません。」→「指が少し動いたくらいでは、何も変わりません（動かした量は、近い 15 分の目盛りに合わせます）。」（リードの字のまま）
   - `SUPPORT.en.md` の同じ点: "A small movement of less than 15 minutes changes nothing." → "A slight movement of your finger changes nothing (the move snaps to the nearest 15 minutes)."（リードの例の字のまま）。**判定 J3 の should（REVIEW 23 の H1）で、括弧を "(the distance you move it is rounded to the nearest 15-minute step)" に替えた**（判定の字のまま。"the move snaps to the nearest 15 minutes" は、予定が時計の :00・:15・:30・:45 に吸い付くと読める（R2 も最初そう読んだ）が、アプリは動かした量だけを丸め、予定の半端な分は残す（10:07 の予定を 15 分動かすと 10:22。契約 §3.4・0i-54）。15-minute step は GLOSSARY §9.1 の 8 行目の語。ja は替えていない）
   - Web の 2 ページ（`r15-legal`）も同じ字にした（caf1695 と同じ、字の置き換えだけ）。
   - **ほかの新しい 1.5 の文を探した**（新機能の文 13 のファイル・説明 13 のファイル・審査メモ・この文書・GLOSSARY §9。「15 分に満たない」「小さな動き」「less than 15」「small movement」と、各言語の「15 分」の語で）: 同じ言い方は無かった。審査メモの "in 15-minute steps"、SUPPORT の「時刻は 15 分ずつ変わり」、GLOSSARY §9.1 の 8 行目「15 分ずつ」、新機能の文（15 分の字は無い）は、近い 15 分へ丸める作りでも正しいので替えていない。契約 §0.1・§7.6 の字はリードが第 3 版で直す（決め 3）。
2. **説明の 1.5 の行**（判定 J1 の nit F10・J2 の nit G6）: 「予定を指で長押しして」→「**時刻のある予定**を指で長押しして」。ja（`ja/description.txt` 8 行目、句点なし）と source-ja（8 行目、句点あり）の行のほかの字は替えていない。11 のフォルダの 8 行目をこの 1 行だけ訳し直した（語は §2.3 の「時刻のある予定」の行。GLOSSARY §9.1 の 6 行目の「時刻」の語）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`）。**13 のファイルとも、違うのは 8 行目だけで、行の数も同じ**（HEAD の字と行ごとに機械で比べた）。字数は §2.3 の表（いちばん長い fr-FR で 3,677 字、323 字残る）。
3. **審査メモの日本語の要約**: 「…取り消せる。Apple Pencil は書くだけ）。」→「…取り消せる。Apple Pencil では予定は動かない）。」（英語の 2 の "Apple Pencil never moves events"（§3.1 の (d)）にそろえた。英語は 1 バイトも替えていない）。**3,980 → 3,992 バイト**（`wc -c`。+12。4,000 バイトまで 8 バイト残る）。
4. **SUPPORT の S.h.6b**（R の en の気づき 10）: **足した**。「消した予定は、「取り消す」では戻せません。」→「消した予定は、「取り消す」**か ↶** では戻せません。」、"A deleted event cannot be brought back with “Undo”." → "… with “Undo” **or ↶**."（Web の 2 ページも）。
   - わけ: 契約 §3.11 は題が「取り消し（「取り消す」と ↶）」の節で、「**削除は取り消せない**（必ず確かめる）」と言う。取り消しの枠の種類は移動・長さ・複製だけで、↶ は枠の予定を戻すか、今どおり手書きを戻すかのどちらか。だから ↶ で消した予定が戻ることは無く、足した字はその事実だけを言う（REVIEW 23 の判定も「「or ↶」を足すのは正しい」）。
   - リードの指示の字は「§3.11 が ↶ でその操作を取り消すと言うときだけ足す」だったが、足す字は「↶ でも戻らない」と言う字なので、そのまま読むと、正しくない字を足す条件になる。そこで「§3.11 が、削除に対する ↶ の働きを決めているときだけ」と読んで足した。指示の字どおりの意味だったときは、この 4 か所（SUPPORT 日英・Web の 2 ページ）を戻す。
5. **まだのこと**: (a) 元を見ない逆翻訳（R）: SUPPORT.en の S.m.1・S.h.6b、説明の 1.5.D1 の 10 の字（en-US と 9 つの訳。es-ES は es-MX と同じ字）。審査メモの日本語の要約は ja の元なので逆翻訳は要らない。(b) 判定（REVIEW 23 に足すのはリード・判定の役）。(c) `docs/store/README.md` の 1.5 の審査メモの行（:100）は「3,980 バイト」「Apple Pencil は書くだけ」のままで、この commit では替えていない（この役が替えるファイルに入っていないため。リードが替える）。REVIEW 23 の Web の commit（caf1695）の行も、新しい Web の commit に合わせてリードが書く。(d) 確認ページで、替えた行を見せる。
6. **判定 J3 の後（2026-12-02 05:4x JST、D2 の直しの役）**: 5 の (a) は R2 が書いた（60d89fb。[store-1_5.md](../i18n/back/store-1_5.md)・[store-1_5-en.md](../i18n/back/store-1_5-en.md) の最後の節「第 2 回」）。(b) は判定 J3 が見て、○ 12・△ 1（SUPPORT.en の S.m.1）・× 0、指摘は should 2・nit 4（REVIEW 23 の「リードの決めの後」の節）。should の 2 つを直した: S.m.1 の en の括弧（上の 1。Web の en のページも）と、(c) の `README.md` の 1.5 の審査メモの行（3,992 バイト・要約の字・8 バイト残る）。**S.m.1 の新しい en の字の逆翻訳は、直しの役が書いた又聞きの形だけ**（REVIEW 23）で、元を見ない逆翻訳はまだ。REVIEW 23 の Web の頭も新しい commit にした。契約 §0.1・§7.5・§7.6 の字と GLOSSARY §9.1 の「時刻のある予定」の行はリードの段（REVIEW 23 の H4・H6）。(d) はそのまま。

## 8. 2026-12-04 の直し: ↶ を外した（App Store Connect が受け付けない字の用心）

書いた人は 1.5 の記号の直しの役（2026-12-04 10 時台 JST、枝 `r15-w-sym`（origin/r15 103131b から）、手元だけ。リードの指示）。新機能の文の 4 つ目の点の 1 文目（13 のファイル）と審査メモの 1 の 3 文目だけを替えた。ほかの字・説明・宣伝文・SUPPORT は替えていない。

- **わけ**【事実】: 2026-12-04 07:14 JST、App Store Connect が 1.4.5 の ja の新機能の文を 409 `ENTITY_ERROR.ATTRIBUTE.INVALID.INVALID_CHARACTERS` で拒んだ（☁ U+2601 と ⚙ U+2699。2 字とも Unicode の Emoji=Yes）。Apple は受け付けない字の一覧を出していない。1.4.5 は言葉に替えて出した（[PROPOSALS_1_4_5.md](PROPOSALS_1_4_5.md) §1.1 の (g)）。
- 1.5 の文には ↶（U+21B6 ANTICLOCKWISE TOP SEMICIRCLE ARROW。Emoji=No）が、新機能の文の 4 つ目の点（12 のフォルダと source-ja。写しを入れて 16 ロケール）と審査メモの 1 の 3 文目にあった。Connect がこの字を受け付けた前例は無い（下の「数えたこと」）。通るかは【未確認】で、拒まれると 1.5 の提出の時に 1.4.5 と同じ手戻り（本人の言葉のもらい直し）になる。
- **リードの決め**: 1.5 の店の文はまだ本人に見せていない（確認ページは D3）ので、今のうちに ↶ を外す。

### 8.1 替えた字

ボタンの名前は、アプリの `toolbar.undo`（ツールバーと丸ボタンの ↶ の読み上げの名前。`Sources/TegakiCalendar/Views/ToolbarView.swift` の 2 か所と `ToolbarDock.swift` の `.accessibilityLabel(L.text("toolbar.undo"))`。画面には字が出ず、左向きの矢印だけ）の、そのフォルダの画面の言語（`locales.json` の `language`）の字。その言語の引用符（GLOSSARY §1）で囲み、前の字の「↶」の所に入れた。

| フォルダ | 前 | 後 |
| --- | --- | --- |
| ja・source-ja | ツールバーの ↶ で元に戻せます。 | ツールバーの「元に戻す」ボタンで戻せます。 |
| en-US（en-GB・en-AU・en-CA も） | or the toolbar's undo button (↶). | or the toolbar's undo button. |
| zh-Hans | 或工具栏上的 ↶ 按钮还原。 | 或工具栏上的“撤销”按钮还原。 |
| zh-Hant | 或工具列上的 ↶ 按鈕恢復原狀。 | 或工具列上的「還原」按鈕恢復原狀。 |
| ko | 도구 막대의 ↶ 버튼으로 되돌릴 수 있어요. | 도구 막대의 ‘실행 취소’ 버튼으로 되돌릴 수 있어요. |
| fr-FR（fr-CA も） | ou le bouton ↶ de la barre d’outils. | ou le bouton « Annuler » de la barre d’outils. |
| de-DE | oder mit der Schaltfläche ↶ in der Werkzeugleiste zurückverschieben. | oder mit der Schaltfläche „Widerrufen“ in der Werkzeugleiste zurückverschieben. |
| it | oppure il pulsante ↶ nella barra degli strumenti. | oppure il pulsante “Annulla” nella barra degli strumenti. |
| pt-BR・pt-PT | ou no botão ↶ da barra de ferramentas. | ou no botão “Desfazer” da barra de ferramentas. |
| es-MX・es-ES | o el botón ↶ de la barra de herramientas. | o el botón “Deshacer” de la barra de herramientas. |
| 審査メモ（`review-note.txt` 4 行目、1 の 3 文目） | "Undo" in the message or the toolbar's undo button (↶) puts it back. | "Undo" in the message or the toolbar's undo button puts it back. |

- **ja の字の選び**: 「ツールバーの『元に戻す』で元に戻せます」の形だと「元に戻す」が 2 回続くので、後ろを「戻せます」にした。名前の後に「ボタン」を足したのは、画面のボタンに字が無く（左向きの矢印だけ）、名前だけだと字のボタンを探しうるため（11 の訳は前から「ボタン」の語を持っていた）。名前は SUPPORT の「丸ボタンの ↶ は『元に戻す』です」と同じ。
- **訳の字の選び**: 「↶」の所に、その言語の `toolbar.undo` の字（pt-PT はアプリの pt-BR、es-MX・es-ES はアプリの es の字）を引用符ごと入れただけで、ほかの語（ボタン・ツールバー・動詞）は替えていない（GLOSSARY §5・§9.1 の 14 行目）。fr の « » の内側は改行しない空白（U+00A0。§1.2 の下の点）。en は前から the toolbar's undo button と名前を言っていたので、括弧の「 (↶)」だけを外した（審査メモも同じ）。
- **同じ名前が 1 つの文に 2 回出る言語**: トーストのボタン（`toast.event.undo`）も 9 言語は `toolbar.undo` と同じ Undo の語（GLOSSARY §9 の決めたこと）なので、zh-Hans “撤销”・zh-Hant「還原」・ko ‘실행 취소’・fr « Annuler »・de „Widerrufen“・it “Annulla”・es “Deshacer”・pt “Desfazer” が 1 つの文に 2 回出る。GLOSSARY §9 の決めたことのとおり、場所（画面の下のメッセージ・ツールバー）で分けているので、どちらのボタンかは読み違えない。ja は「取り消す」と「元に戻す」で字が分かれる。
- **言い過ぎ**: 「元に戻す」ボタンで戻せるのは、手書きより後に動かした予定のとき・動かしてから 10 分の間（契約 §3.11）。条件は前の字と同じく点では書かない（§1.1 の表の 4。判定 ○、R の気づき 11）。
- **判定で見てほしい所**: (1) 名前は画面に字で出ない（読み上げの名前）が、店の文で名前で呼んでよいか（Apple の記事も字の無いボタンを名前で呼ぶ形）。形を言葉で添える案（ja「ツールバーの『元に戻す』ボタン（左向きの矢印）」など）は、字が増えて 11 の訳が要るので入れていない。(2) 同じ名前が 2 回出る 8 つの言語の読みやすさ。

### 8.2 数

字は L-9 の数え方（ファイルの末尾の改行 1 つを除く）、バイトは `wc -c`。

| ファイル | 字（前 → 後） | バイト（前 → 後） |
| --- | ---: | ---: |
| ja/whatsnew.txt | 613 → 617 | 1,758 → 1,774 |
| source-ja/whatsnew.txt | 658 → 662 | 1,881 → 1,897 |
| en-US/whatsnew.txt | 1,850 → 1,846 | 1,909 → 1,903 |
| zh-Hans/whatsnew.txt | 580 → 581 | 1,601 → 1,608 |
| zh-Hant/whatsnew.txt | 586 → 587 | 1,619 → 1,626 |
| ko/whatsnew.txt | 853 → 859 | 2,016 → 2,032 |
| fr-FR/whatsnew.txt | 2,305 → 2,315 | 2,510 → 2,522 |
| de-DE/whatsnew.txt | 2,288 → 2,299 | 2,393 → 2,406 |
| it/whatsnew.txt | 2,085 → 2,093 | 2,179 → 2,189 |
| pt-BR/whatsnew.txt | 2,037 → 2,046 | 2,156 → 2,167 |
| pt-PT/whatsnew.txt | 2,035 → 2,044 | 2,147 → 2,158 |
| es-MX/whatsnew.txt | 2,109 → 2,118 | 2,202 → 2,213 |
| es-ES/whatsnew.txt | 2,114 → 2,123 | 2,207 → 2,218 |
| review-note.txt | 3,744 → 3,740（2026-12-05 の §3.2 の後は 3,746） | 3,999 → 3,993（L-9 の数え方で 3,998 → 3,992。2026-12-05 の §3.2 の後は 3,999、L-9 の数え方で 3,998） |

- 新機能の文は、どれも 4,000 字より下（いちばん長い fr-FR で 1,685 字残る）。
- 審査メモは、2026-12-03 の D1 の c7b97ce（記録の段に "sizes" の 1 語。契約 §14.32）で 3,999 バイト（L-9 の数え方で 3,998。2 バイトしか残っていなかった）になっていた。§3 の 3,992 はその前の数。この §8 の後は 4,000 バイトまで 7 バイト（L-9 の数え方で 8 バイト）残っていた。2026-12-05 に記録の段に同期の時間を足して（§3.2）3,999 バイト（L-9 の数え方で 3,998）になり、今は 1 バイト（L-9 の数え方で 2 バイト）残る。

### 8.3 数えたこと（Connect に書く欄の字）

この役が、替えた後の木（と、比べるために origin/r15 103131b）を python で数えた（使い捨ての道具は scratchpad の `asc15-work/sym15/tools/symscan15.py`。1.4.5 の調べの `ci145/sym/research/tools/symscan.py` を写して、1.4.5 で Connect に入れた 9c02744 を前例に足した。リポジトリには入れていない）。

- 欄: 16 ロケール（12 のフォルダ）の新機能の文・宣伝文・説明（ja も）・キーワード・サブタイトル・名前（`name.txt`。Connect に入るのは `nameLine` の行だけで、1.5 は名前を書かない）と審査メモ。source-ja は Connect に入れないが、元の字として数えた。
- **Emoji=Yes（Unicode の emoji-data.txt、Emoji 16.0。ASCII の # * 0-9 を除く）・U+1F000 以上・異体字セレクタ（U+FE0E・U+FE0F。asc15 の whatsnew15.py の決まり。symscan15.py は広く U+FE00〜U+FE0F を数えた）・ゼロ幅（U+200B〜U+200D・U+2060）・BOM（U+FEFF）・制御文字（改行を除く）・私用領域（U+E000〜U+F8FF）: 0**（替えた後。替える前も 0。↶ は Emoji=No なので、この決まりには当たらない）。
- **前例**（同じ欄に、Connect が受け付けた前の版の字にあったか。前の版は main の公開の commit（1.2〜1.4.4）、今の宣伝文 afc66fc、1.4.5 で Connect に入れた 9c02744、Connect の読み戻しの控え（1.4.1〜1.4.5 の before*.json））:
  - ↶ U+21B6: 替える前は 14 のファイル（新機能の文 13・審査メモ）にあり、どの欄にも前例が無かった。替えた後は 0。
  - … U+2026（ja の説明の 20 行目「その他の色…」。アプリのボタンの字 `Localizable.xcstrings` の「その他の色…」を引いた。Emoji=No）: 説明の欄には前例が無い。審査メモで 1.4.2・1.4.3 に受け付けられた。
  - · U+00B7（ko の説明の 17 行目の見出し「확대·축소」。Emoji=No）: 説明の欄には前例が無いが、ko の新機能の文（1.4.1）と ko の宣伝文（今の Connect の字）で受け付けられた。
  - – U+2013・’ U+2019・： U+FF1A（`name.txt` の 2・3 行目の名前の案）: Connect に入る行ではない（1.5 は名前を書かない）。
  - ほかの字（■ • “ ” „ ‘ ’ « » › ※ → 、 。 「 」 ・ （ ） ＋ ， ／ ： と改行しない空白）は、どれも同じ欄に前例がある。
- **見立て**: … と · は替えなくてよい【推定】。どちらも Emoji=No の句読点で、Connect のほかの欄（…）か同じロケールのほかの欄（·）で受け付けられている。1.4.5 の 409 は Emoji=Yes の 2 字だけだった。ただし説明の欄では前例が無いので、拒まれたときの替え方を決めておく: … はアプリの読み上げの名前「その他の色」（`toolbar.color.unknown`）にして「…」を外す、· は ko の「확대 및 축소」など。替えるなら本人に見せる前（D3 の前）がよい。1.5 の店の道具（`asc15/whatsnew15.py` の `char_problems`）は、Emoji=Yes などの決まりの字を D4 の plan・verify・apply の前に止める（… と · は止めない）。
