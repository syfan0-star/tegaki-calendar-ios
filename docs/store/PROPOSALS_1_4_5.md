# 1.4.5 の店の文の字の選び（本人の確認ページで見せる）

**対象の版: 1.4.5**（契約 [R1_4_5_CONTRACT.md](../R1_4_5_CONTRACT.md) の第 4 版。手書きの同期を速くする）。ここにある字は、どれもまだ Connect に入れていない。本人の確認ページ（契約 §0.4）で全部の行を見せ、「この内容で入れてよい」をもらってから入れる（契約 §7.2）。

**問い 1（画面の上の ☁ を押した時、A すぐに同期する・B 今のまま設定を開く。契約 §0.4）は、本人の答えで A**（2026-12-03 20:42 JST「A：すぐに同期する（既定）」。[R1_4_5.md](../R1_4_5.md) の「1.4.5 のための本人の言葉」）。文は全部、答えの前に既定 A の形で書いてあったので、替える所は無い。B を選ばれたときに替わる文（§4。訳まで用意した）は使わない。記録として残す。

§1 は新機能の文（契約 §7.2）、§2 は審査メモ（§7.3）、§3 は宣伝文の取り込み（§7.2）、§4 は問い 1 で B のとき、§5 は確かめたこととまだのこと。書いた人は D2 の役 A（訳の X も兼ねた。2026-12-03 13:4x、枝 `r145-w-text`（`r145-w-all` cf5e618 から）、手元だけ）。SUPPORT 日英（§7.4、役 W）と GLOSSARY・逆翻訳・判定（役 R）はこの commit に無い。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §1（書き方）・§2（手書き・同期・予定・この端末）と、アプリの今の訳（`tools/l10n/translations`、`Sources/TegakiCalendar/Resources/Localizable.xcstrings`）。**判定の後の直し**（リードの決め 0j-51〜0j-59 と、役 N の iOS の名前の確かめ。2026-12-03 16 時台、D2 の役 W2、同じ枝、手元だけ）は、所ごとに「判定の後」と書いた。決めとわけは [R1_4_5.md](../R1_4_5.md) の「D2 の見直し（low）の決め」。

## 1. 新機能の文

### 1.1 ja と source-ja（契約の字を、この木のコードと照らして 4 か所直した。判定の後に 1 か所、確認ページの見直しの後に 1 か所、Connect に拒まれた後に 1 か所）

- `ja/whatsnew.txt` は契約 §7.2 の 3 つの `>` の行を元に書き、文の言うことを 1 つずつ、この木（`r145-w-all` cf5e618）のコードと照らした。**コードと違った 3 か所と、言い方をそろえた 1 か所を直した**（下の表）。判定の後に、記号に語を添えた (e) を足した（0j-57）。確認ページの見直しの後（2026-12-04 00:57 JST）に、「低データモード」を Apple の日本語の画面の名前「省データモード」にした (f) を足した（名前だけの替えで、字数とバイトは同じ）。Connect への入力（2026-12-04 07:14 JST に始めた scratchpad の `asc145/enter145.py apply`）で ja の新機能の文が 409 で拒まれた（`ENTITY_ERROR.ATTRIBUTE.INVALID.INVALID_CHARACTERS`、What's New に ☁・⚙ は使えない）ので、2 つ目の点から記号を外して語だけにした (g) を足した（リードの決め）。消した中身は無い（「除く」を「回数を減らします」にした所だけ、言い切りを弱めた）。3 つ目の点（K-8 の文の 1.4.5 の形）は契約の字のまま。1 文目「iPad と iPhone の両方をこの版にしてください。」は 1.4.4 の 3 つ目の点の 1 文目と 1 バイトも同じ（契約 §7.2）。
- `source-ja/whatsnew.txt` は ja と同じ 3 つの点 → 空の行 → 訳についての 1 行（1.4.4 と 1 字も同じ。機械で照らした）。
- 問い 1 は本人の答えで A（2026-12-03 20:42 JST）なので、2 つ目の点は A の文（書いた時は答えが無く、既定 A で書いた）。

| 所 | 契約の字 | 入れた字 | 理由（コード） |
| --- | --- | --- | --- |
| (a) 1 つ目の点の 2 文目 | iOS が許す間 | **iOS・iPadOS** が許す間 | iPad で動く時の OS は iPadOS（`beginBackgroundTask` の時間を決めるのも iPadOS）。契約 §7.4 の SUPPORT の案（「iOS・iPadOS が許す間」）とそろえた。コードの違いではなく、言い方をそろえた所 |
| (b) 1 つ目の点の括弧 | （低電力モード・低データモードの時を除く） | （低電力モード・低データモードの時は**回数を減らします**） | 低電力モードと低データモードで止まるのは **30 秒ごとの取得だけ**（門 5、`ForegroundPacer.swift:202`（`constrained`）・:205（`lowPowerMode`））。アプリに戻った 5 秒後・15 秒後の追いかけ（`followUpGatesOpen`、:210-223）は電力と低データの門を持たず、その間も取りに行く（契約 §3.3「門 5 の電力の決まりはかけない」）。「除く」だと、その間は取りに行かないと読める。0j-18 が Mac を書かない理由（「Mac でも前面への戻り・+5／+15 秒・回線の戻りでは取りに行くので『ときどき取りに行き』は Mac でも外れない」）と同じ事が、この 2 つのモードにも当たる |
| (c) 1 つ目の点の最後 | 回線が戻るとすぐに同期します | **回線が切れて同期できなかった分は、つながると**すぐに同期します | 回線が戻った時に同期するのは、状態が `.offline`（回線が無くて往復に失敗した後）の時だけ（`networkGatesOpen`、`ForegroundPacer.swift:227-231`。2 秒待ってから、:46）。`.synced` のままなら何もせず、次の 30 秒ごとの取得が拾う（契約 §0.1「開いていただけで同期を待っていなかった時は、次に見に行く時（30 秒以内）に取ります」・§3.3）。「回線が戻ると」だけだと、いつでも戻るとすぐ同期すると読める |
| (d) 2 つ目の点の頭 | 画面の上の ☁ を押すと、すぐに同期します | **iCloud で同期している時は、**画面の上の ☁ を押すと、すぐに同期します | ☁ は、状態が `.localOnly`（iCloud を使っていない・サインインしていない）と `.accountMismatch`（別の iCloud アカウント。同期は止まっている）の時、今までどおり設定を開く（`ManualSync.tapAction`、`ManualSync.swift:36-39`。契約 §0.4・§3.4・0j-11）。字のままだと、iCloud を使っていない人には「押しても同期しない（設定が開く）」が書いた事と違って見える。審査メモの To check を iCloud の有無で分けた（0j-45）のと同じ理由 |
| (e) 2 つ目の点の ☁ と ⚙（判定の後、0j-57。2026-12-04 に (g) で記号を外した） | 画面の上の ☁ を押すと…設定は ⚙ から開きます | 画面の上の ☁**（雲のボタン）**を押すと…設定は ⚙**（歯車のボタン）**から開きます | 記号だけでは何のボタンか分かりにくいので、1 回目だけ形の語を添えた（2 文目の「☁ と」は語なし）。⚙ はヘッダーの設定のボタン（`PageHeaderView.swift:380` の `gearshape`。押すと `onSettings` → `showSettings = true`、`CalendarRootScreen.swift:1101`）で、広い並び（`HeaderOrder.swift:57`）にも狭い時の 1 段目（:60）にもある。どちらのファイルも 1.4.5 で替えていない（5583b0e との差は 0）。☁ は状態の SF Symbols の `icloud` 系（`SyncStatus.swift:63-80`）。訳は前から語で言っている（§1.2）ので替えない |
| (f) 1 つ目の点の括弧の名前（確認ページの見直しの後、2026-12-04 00:57 JST） | 低データモード | **省データモード** | コードの違いではなく、Apple の日本語の画面の名前に合わせた所。GLOSSARY §3 の決まり（iOS の画面の名前は、Apple のサポート記事の各言語版の語に合わせる。[M7B_CONTRACT.md](../M7B_CONTRACT.md) §6.1 の 4）どおりで、日本語の名前は GLOSSARY §10。【事実】リードが 2026-12-04 00:47 JST に読んだ Apple の日本語の記事: https://support.apple.com/ja-jp/102433 は題が「iPhoneやiPadで省データモードを使う」で、「省データモード」が 20 回、「低データモード」は 0 回。https://support.apple.com/ja-jp/101604 は題が「iPhoneやiPadで低電力モードを使ってバッテリーを長持ちさせる」で、「低電力モード」が 21 回（低電力モードは替えない）。門のコードは同じ（`NWPath.isConstrained`、`ForegroundPacer.swift:202` の `state.constrained`）で、替えたのは名前だけ。どちらも 7 字で、「低」と「省」は UTF-8 でどちらも 3 バイトなので、字数とバイトは同じ。11 の訳はすでに各言語の Apple の名前（§1.2）なので替えない（元を見ない逆翻訳の R も、Low Data Mode などを「省データモード」と訳し戻していた。REVIEW §24.3） |
| (g) 2 つ目の点の記号（Connect に拒まれた後、2026-12-04） | 画面の上の ☁ を押すと…設定は ⚙ から開きます）。☁ と、設定 › 同期 の… | 画面の上の**雲のボタン**を押すと…設定は**歯車のボタン**から開きます）。**雲のボタン**と、設定 › 同期 の… | コードの違いではなく、Connect が受け付けない字を外した所。【事実】2026-12-04 07:14 JST に始めた scratchpad の `asc145/enter145.py apply` で（記録は scratchpad の `ci145/d4-apply.txt`）、ja の `whatsNew` の PATCH が 409 `ENTITY_ERROR.ATTRIBUTE.INVALID.INVALID_CHARACTERS`「What's New in This Version can't contain the following character(s): ☁, ⚙.」を受けた（ほかの 10 のロケールは書けた）。(e) の「☁（雲のボタン）」「⚙（歯車のボタン）」から記号と括弧を外し、2 文目の「☁ と」も「雲のボタンと」にした（字はリードの決め）。「›」（U+203A）は Apple の知らせに入っていないので残した。指すボタンは (e) と同じ（`icloud` 系と `gearshape`）。11 の訳は前から語で言っている（§1.2）ので替えない。2 つ目の点は 120 字・334 バイトから 115 字・325 バイトに |

**照らして、替えなかった所**（コードと合っていた。または契約が決めて書かない所）:

| 文 | コード | 扱い |
| --- | --- | --- |
| 書いてすぐホーム画面に戻っても、…送り続けます | 画面が `.active` から離れた 1 回目に `LeaveSender.sceneLeft` が往復を 1 つ始め（`CalendarRootScreen.swift:1757`、`LeaveSender.swift:132-160`）、`beginBackgroundTask(withName: "tegaki.sync.leave")`（:49）の時間を持つ。送る物（`dirtyCount > 0` か全消去の残り、:155）がある時だけ `syncNow()`（:157。pull が先） | そのまま。サーバの待ての間と `.localOnly`・`.accountMismatch` では始めない（:132-144）が、どれも「同期していない・待てと言われている」時で、書かない |
| ほかの端末で書いた手書きを**ときどき**取りに行き | 30 秒（`Timing.wifi`、`ForegroundPacer.swift:38`）、高い回線（`NWPath.isExpensive`。携帯回線とテザリング）は 60 秒（:39・:182）。Mac（:135・:192）と本体が熱い時（`thermalState` が `.serious` 以上、`PowerState.swift:16`、門は :205）も 30 秒ごとの取得をしない。前面になった 5・15 秒後（:42）はどれでも走る | 契約の「ときどき」のまま（数を書かない）。Mac と本体の熱は書かない（0j-18。「ときどき」はどちらでも外れない。審査メモの 2 には書いた、§2.1） |
| つながると**すぐに** | 2 秒待つ（`Timing.networkSettle`、:46）。まだ `.offline` なら 5 秒後にもう 1 回（:48・:300-308） | そのまま（2 秒は「すぐに」と読める） |
| ☁ を押すと、すぐに同期します | `syncTapped()`（`CalendarRootScreen.swift:3184-3198`）→ `ManualSync.run`（保存 → 予定の読み直し → `syncNow()`）。サーバの待ての間は「同期中…」のトーストだけで同期しない（`ManualSync.swift:43-44`）。☁ か「今すぐ同期」の同期が走っている間の 2 度押しは何もしない | 書かない（サーバの待ては CloudKit の混み合いの時だけで、待ちの後はエンジンの再試行が同期する。2 度押しは同期が走っている時） |
| これまでは設定が開きました。設定は ⚙ から開きます | 1.4.4 は `onSyncTap: { showSettings = true }`（契約 §3.4）。⚙ はどの並びでも ☁ のすぐ隣（`HeaderOrder.swift:57`・:60） | そのまま |
| ☁ と、設定 › 同期 の「今すぐ同期」では、カレンダーの予定も読み直します | どちらも `ManualSync.run` → `model.refreshFromSources()`（`CalendarRootScreen.swift:3202-3208`、`EventRefresh.swift:145-149`）。カレンダーの許可があり写真モードでない時だけ、`refreshSourcesIfNecessary()` → 読み直し（`EventRefresh.swift:33-37`）。iOS が取りに行くかは iOS が決める。「今すぐ同期」は設定の「同期」の節にある（`SettingsScreen.swift:576`・:584） | そのまま（「読み直します」は約束の言い過ぎにならない。届くとは書かない、契約 §3.5） |
| 古い版の端末では、書いてすぐ閉じると、…送られないことがあります | 離れる時の送り（`LeaveSender`）は 1.4.5 で足した新しいファイル。1.4.4 は離れても待ちの送りだけ（契約 §3.1 の「今」） | そのまま |

**判定の後も替えなかった所**（リードの決め）: 1 つ目の点の括弧「（低電力モード・低データモードの時は回数を減らします）」は残す（0j-51。30 秒ごとの取得は止まり、アプリに戻った後の追いかけだけが残るので、回数が減るのは本当。替えると 11 の訳もやり直しになる。括弧の中の「低データモード」は、後で (f) で Apple の日本語の名前「省データモード」にした）。3 つ目の点の 2 文目も残す（0j-52。「閉じる」はホーム画面に戻ることで、1.4.5 はその時も送り続ける。アプリを終わらせた時のことは SUPPORT の「同期しない」の 5。1 文目は 1.4.4 と 1 バイトも同じのまま）。

- 字数（L-9 の数え方。ファイルの末尾の改行 1 つを除く）: ja 350・source-ja 395（(g) の後、2026-12-04。(g) の前は 355・400、判定の前は 342・387）。ファイルのバイト（`wc -c`）: ja 981・source-ja 1,104（(g) の前は 990・1,113、判定の前は 947・1,070）。(f) は字数もバイトも替えていない（名前の 1 字を替えただけ）。

### 1.2 訳の字の選び（11 組）

1 つ目と 2 つ目の点と、3 つ目の点の 2 文目は新しく訳した。3 つ目の点の 1 文目は、1.4.4 の各フォルダの 3 つ目の点の 1 文目（「iPad と iPhone の両方をこの版にしてください。」の訳。1.3 の K-8 の点から使ってきた字）を 1 バイトも替えずに使った（機械で照らした）。訳についての 1 行は 1.4.4 の各フォルダの最後の行と 1 字も同じ。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`。フォルダは無い）。es-ES は es-MX と同じ字で、過去の形の 2 か所（no se ha podido sincronizar porque se ha cortado la conexión・lo que ha escrito）だけを替えた。判定の後、es-MX の 1 つ目の点の括弧の iOS の名前を Apple の es-MX の名前（modo Ahorrar batería・modo Ahorrar datos）にしたので、es-ES とはその括弧も違う（es-ES は Apple の es-ES の名前 modo de bajo consumo・modo de datos reducidos のまま。下の「iOS の名前の確かめ」）。pt-PT は別に書いた（passa a sincronizar mais depressa、ecrã principal、a aplicação continua o envio、vai buscar、ligação、secção、roda dentada、voltar a ser aberta）。

| ja の語 | 選んだ語（どの語にそろえたか） |
| --- | --- |
| 設定・同期（節）・今すぐ同期 | アプリの `settings.title`・`settings.sync.header`・`settings.sync.now` の各言語の字（`tools/l10n/translations` と `Localizable.xcstrings` で照らした）: en Settings・“Sync”・“Sync Now”、de Einstellungen・„Synchronisierung“・„Jetzt synchronisieren“、fr Réglages・« Synchronisation »・« Synchroniser maintenant »、es Ajustes・“Sincronización”・“Sincronizar ahora”（es-MX・es-ES とも、アプリの es の字）、it Impostazioni・“Sincronizzazione”・“Sincronizza ora”、pt Ajustes・“Sincronização”・“Sincronizar agora”（pt-PT もアプリの pt-BR の字。GLOSSARY §1）、zh-Hans “设置”・“同步”・“立即同步”、zh-Hant 「設定」・「同步」・「立即同步」、ko 설정・‘동기화’・‘지금 동기화’。「設定 › 同期 の「今すぐ同期」」は、1.3 の「設定の「ページ」」の各言語の形（en “Sync Now” in the “Sync” section of Settings、de im Bereich „…“ der Einstellungen、fr dans la section « … » des Réglages、es en la sección “…” de Ajustes、it nella sezione “…” delle Impostazioni、pt na seção／secção “…” dos Ajustes、zh “设置”的“同步”中的“立即同步”・「設定」的「同步」中的「立即同步」、ko 설정의 ‘동기화’에 있는 ‘지금 동기화’）。引用符は GLOSSARY §1（fr は « » の内側に U+00A0） |
| 手書き・同期（する） | GLOSSARY §2: en handwriting・sync、de Handschrift・synchronisieren、fr écriture manuscrite・synchroniser、es escritura a mano・sincronizar、it scrittura a mano・sincronizzare、pt escrita à mão・sincronizar、zh-Hans 手写内容・同步、zh-Hant 手寫內容・同步、ko 손글씨・동기화하다。「ほかの端末で書いた手書き」は fr・es・it・pt で「ほかの端末で手で書いたもの」（ce que vous avez écrit à la main・lo que haya escrito a mano・ciò che ha scritto a mano・o que (você) escreveu à mão）にした（écriture manuscrite écrite のような重なりを避けた） |
| 予定（カレンダーの予定） | GLOSSARY §2 の「予定（文の中）」: en events、de Termine、fr évènements、es・it・pt eventos／eventi、zh-Hans 日程、zh-Hant 行程、ko 일정。「カレンダー」は端末のカレンダー（複数）で、en the events from your calendars、de die Termine aus Ihren Kalendern、fr les évènements de vos calendriers、es los eventos de sus calendarios、it gli eventi dei Suoi calendari、pt os eventos dos seus calendários、zh-Hans 日历中的日程、zh-Hant 行事曆中的行程、ko 캘린더의 일정 |
| 端末 | GLOSSARY §2 の「この端末」の名詞: device、Gerät、appareil、dispositivo、设备、裝置、기기 |
| ☁・⚙ | **記号を使わず、形の語で言った**（店の欄の字の形で ☁・⚙ が絵文字に見えることがあり、読み上げでも読めないため）。en the cloud button・the gear button（契約 §7.2 の字。SUPPORT 英もこの語にそろえる、W へ）、de die Wolken-Schaltfläche・die Zahnrad-Schaltfläche（ボタンは 1.4.1 の Schaltflächen と同じ語）、fr le bouton en forme de nuage・le bouton en forme d’engrenage、es el botón de la nube・el botón del engranaje、it il pulsante a forma di nuvola・il pulsante a forma di ingranaggio、pt-BR o botão da nuvem・o botão da engrenagem、pt-PT o botão da nuvem・o botão da roda dentada、zh-Hans 云朵按钮・齿轮按钮、zh-Hant 雲朵按鈕・齒輪按鈕、ko 구름 버튼・톱니바퀴 버튼。アプリの ☁ は SF Symbols の `icloud` 系（`SyncStatus.swift:63-80`）、⚙ は `gearshape`（`PageHeaderView.swift:380`） |
| 画面の上の | 1.4.1 の新機能の文の「画面の上のボタンの並び」の各言語の字: en at the top of the screen、de oben auf dem Bildschirm、fr en haut de l’écran、es en la parte superior de la pantalla、it in alto sullo schermo、pt-BR no alto da tela、pt-PT no topo do ecrã、zh-Hans 屏幕顶部、zh-Hant 螢幕頂端、ko 화면 위쪽 |
| 押す | Apple の各言語の「タップ」の語: en tap、de tippen、fr toucher、es tocar、it toccare、pt tocar、zh-Hans 轻点、zh-Hant 點一下、ko 탭하다 |
| ホーム画面 | iOS の名前（判定の後に役 N が Apple の記事で確かめた。11 の言語とも同じ）: en Home Screen、de Home-Bildschirm、fr écran d’accueil、es pantalla de inicio、it schermata Home、pt-BR Tela de Início、pt-PT ecrã principal、zh-Hans 主屏幕、zh-Hant 主畫面、ko 홈 화면 |
| 低電力モード | iOS の名前（判定の後に役 N が確かめ、違った 2 つを替えた）: en Low Power Mode、de Stromsparmodus、fr mode Économie d’énergie、es-ES modo de bajo consumo、**es-MX modo Ahorrar batería**（前は modo de bajo consumo）、it modalità Risparmio energetico、pt-BR Modo Pouca Energia、**pt-PT Modo de baixo consumo**（前は modo de poupança de energia）、zh-Hans 低电量模式、zh-Hant 低耗電模式、ko 저전력 모드 |
| 省データモード（契約の字は低データモード。§1.1 の (f)） | iOS の名前（判定の後に役 N が確かめ、違った 5 つを替えた）: en Low Data Mode、de Datensparmodus、**fr mode Faibles données**（前は mode Données faibles）、es-ES modo de datos reducidos、**es-MX modo Ahorrar datos**（前は modo de datos reducidos）、**it modalità Consumo limitato di dati**（前は modalità Dati ridotti）、**pt-BR Modo de Economia de Dados**（前は Modo Dados Reduzidos）、**pt-PT Modo de dados reduzidos**（前は modo de poucos dados）、zh-Hans 低数据模式、zh-Hant 低數據模式、ko 저데이터 모드 |
| iOS・iPadOS | en iOS or iPadOS、de iOS bzw. iPadOS、fr iOS ou iPadOS、es iOS o iPadOS、it iOS o iPadOS、pt o iOS ou o iPadOS、zh iOS 或 iPadOS、ko iOS나 iPadOS |
| ときどき | from time to time、von Zeit zu Zeit、de temps en temps、de vez en cuando、di tanto in tanto、de vez em quando、不时・不時、때때로 |
| 回数を減らします | less often、seltener、moins souvent、con menos frecuencia、meno spesso、com menos frequência、减少获取的次数・減少取得的次數、가져오는 횟수를 줄여요 |
| 回線が切れて同期できなかった分は、つながるとすぐに | 「回線」は接続（connection）の語: en whatever could not sync because the connection was lost syncs as soon as you are connected again、de was wegen einer unterbrochenen Verbindung nicht synchronisiert werden konnte, wird synchronisiert, sobald die Verbindung wieder besteht、fr ce qui n’a pas pu être synchronisé à cause d’une coupure de connexion se synchronise dès que la connexion revient、es lo que no se pudo sincronizar porque se cortó la conexión se sincroniza en cuanto vuelve la conexión、it ciò che non è stato possibile sincronizzare per un’interruzione della connessione viene sincronizzato non appena la connessione torna、pt-BR o que não pôde ser sincronizado porque a conexão caiu é sincronizado assim que a conexão volta、pt-PT … porque a ligação caiu … assim que a ligação volta、zh 因网络断开而未能同步的内容，会在网络恢复后立即同步・因網路中斷而未能同步的內容，會在網路恢復後立即同步、ko 연결이 끊겨 동기화하지 못한 부분은 다시 연결되면 바로 동기화해요 |
| iCloud で同期している時は | en When you sync with iCloud、de Wenn Sie mit iCloud synchronisieren、fr Si vous synchronisez avec iCloud、es Si sincroniza con iCloud、it Se sincronizza con iCloud、pt-BR Se você sincroniza com o iCloud、pt-PT Se sincroniza com o iCloud、zh 使用 iCloud 同步时・使用 iCloud 同步時、ko iCloud로 동기화하고 있을 때 |
| 古い版の端末では | 1.4.4 の「古い版では」の各言語の字に「端末」を足した形: en On devices with an older version、de Auf Geräten mit einer älteren Version、fr Sur les appareils dotés d’une version précédente、es En los dispositivos con una versión anterior、it Sui dispositivi con una versione precedente、pt Nos dispositivos com uma versão anterior、zh-Hans 在装有旧版本的设备上、zh-Hant 在裝有舊版本的裝置上、ko 이전 버전의 기기에서는 |
| （書いたものは消えません） | 「書いた手書きは失われない」の意味: en (what you wrote is not lost)、de (Geschriebenes geht nicht verloren)、fr (ce que vous avez écrit n’est pas perdu)、es-MX (lo que escribió no se pierde)、es-ES (lo que ha escrito no se pierde)、it (ciò che ha scritto non va perso)、pt-BR (o que você escreveu não se perde)、pt-PT (o que escreveu não se perde)、zh-Hans （写下的内容不会丢失）、zh-Hant （寫下的內容不會遺失）、ko (쓴 내용은 사라지지 않아요) |

- **アプリに無い語は GLOSSARY に足していない**（☁・⚙ の言い方、iOS の 3 つの名前、回線の語）。契約 §7.2 は「語を足すなら GLOSSARY は §10」。この表を §10 の元にできる（足すかはリードが決める。`r15` の §9 と番号を重ねない）。
- **en の 2 つ目の点の “; ”** は審査メモと同じ形（括弧の中の 2 文）。fr・de・it・es・pt は関係詞でつないで「;」を使っていない（fr の「;」の前の空白の決まりを避けた）。zh は「，」でつないだ。ko は ja と同じく括弧の中で 2 文。
- **zh の 1 つ目の点**は、取りに行く文と回線の文の間を「；」にした（1 つの文の中の 2 つの事）。

**iOS の名前の確かめ（判定の後。役 N）**

役 N が 2026-12-03 15:30 ごろ（JST）に Apple の各言語のサポートの記事を読み、新機能の文の iOS の名前（ホーム画面・低電力モード・低データモード）と、SUPPORT 英の 4・5 の名前（Low Power Mode・Low Data Mode・Home Screen・App Switcher）を照らした。読んだのは、低電力モードの記事 `https://support.apple.com/<loc>/101604`、低データモードの記事 `https://support.apple.com/<loc>/102433`、iPhone の使い方の 4 ページ（`https://support.apple.com/<loc>/guide/iphone/<id>/ios` の iphcab9aecd1（電力モード）・iph3dd5f213（モバイルデータ通信の低データモード）・iph1a1f981ad（App スイッチャー）・iphd2fc8ce30（ホーム画面））、iPad の使い方の 2 ページ（`https://support.apple.com/<loc>/guide/ipad/<id>/ipados` の ipadbaefc31d（低電力モード）・ipadf6ea1ce5（ホーム画面））。`<loc>` は en-us・de-de・fr-fr・it-it・es-es・es-mx・pt-br・pt-pt・ko-kr・zh-cn・zh-tw・zh-hk（写しのロケールの確かめに fr-ca・en-gb・en-au・en-ca も）。どれも HTTP 200。読んだ字の写しは scratchpad の `applepages`（リポジトリには入れていない）。**違ったのは 7 つで、どれも 1 つ目の点の括弧の中**（N の返事のまとめは「8」と書いたが、N の表で違うとした行は 7）。その言語の `whatsnew.txt` の括弧の中の名前だけを替えた:

| ロケール | 前の字 | 替えた字 | Apple の字（読んだ URL） |
| --- | --- | --- | --- |
| fr-FR | mode Données faibles | mode Faibles données | 「Utiliser le mode Faibles données」「activer le mode Faibles données」（https://support.apple.com/fr-fr/102433。iPhone の使い方も「Mode Faibles données」） |
| it | modalità Dati ridotti | modalità Consumo limitato di dati | 「l'opzione Consumo limitato di dati」「In modalità Consumo limitato di dati, le app …」（https://support.apple.com/it-it/102433。iPhone の使い方は「Consumo limitato di dati」）。N の案は「con l’opzione Consumo limitato di dati attiva」だったが、同じ記事が「modalità」でも言うので、低電力モードの側と同じ「in modalità …」の形のまま名前だけ替えた |
| es-MX | modo de bajo consumo | modo Ahorrar batería | 「Usar el modo Ahorrar batería」「activa el modo Ahorrar batería」（https://support.apple.com/es-mx/101604。iPhone と iPad の使い方も Ahorrar batería） |
| es-MX | modo de datos reducidos | modo Ahorrar datos | 「Usar Ahorrar datos」「el modo Ahorrar datos」（https://support.apple.com/es-mx/102433。iPhone の使い方も Ahorrar datos） |
| pt-BR | Modo Dados Reduzidos | Modo de Economia de Dados | 「Usar o Modo de Economia de Dados」「ativar o Modo de Economia de Dados」（https://support.apple.com/pt-br/102433。iPhone の使い方も同じ） |
| pt-PT | modo de poupança de energia | Modo de baixo consumo | 「Utilizar o Modo de baixo consumo」「ativar ou desativar o Modo de baixo consumo」（https://support.apple.com/pt-pt/101604。iPhone の使い方の手順も「Modo de baixo consumo」。「poupança de energia」は機能の説明の語で、モードの名前ではない） |
| pt-PT | modo de poucos dados | Modo de dados reduzidos | 「Utilizar o Modo de dados reduzidos」「ativar o Modo de dados reduzidos」（https://support.apple.com/pt-pt/102433。iPhone の使い方も「Modo de dados reduzidos」） |

- 大文字と小文字は Apple の記事の文の中の形に合わせた（pt-PT は文の中でも「Modo de …」、es-MX の「modo」は小文字）。
- 字数（L-9）: fr-FR 1,337（同じ）、it 1,293 → 1,305、es-MX 1,215 → 1,210、pt-BR 1,135 → 1,140、pt-PT 1,164 → 1,161。どれも 4,000 字より下。
- **同じだった物**: ホーム画面は 11 の言語とも Apple の字と同じ（iPhone・iPad とも）。低電力モードは en・de・fr・it・es-ES・pt-BR・ko・zh-Hans・zh-Hant、低データモードは en・de・es-ES・ko・zh-Hans・zh-Hant が同じ。SUPPORT 英の Low Power Mode・Low Data Mode・Home Screen・App Switcher も同じ。en-GB・en-AU・en-CA は en-US と同じ字。
- **替えなかった物**:
  - es-ES の「modo de datos reducidos」: Apple の es-ES の記事は文の中でも「Modo de datos reducidos」と M を大文字で書く（小文字の形は 0 回）。N の判定は「同じ（大文字だけ違う。替えるかは任意）」。この直しは N が違うとした所だけを替える決まりなので替えていない（替えるなら「en el Modo de datos reducidos」、字数は同じ。リードが決める）。**決め: 小文字のまま残す**（0j-63。同じ括弧の「modo de bajo consumo」とそろえる。わけと Apple の字は [R1_4_5.md](../R1_4_5.md) の「D2 の見直し（low）の決め」）。es-ES の「modo de bajo consumo」は Apple の es-ES の記事の文の中の字（「el modo de bajo consumo」）と同じ。
  - fr-CA（fr-FR の写し、`locales.json` の `copyOf`）: Apple のカナダのフランス語は低データモードを「le mode de données réduites」と言う（https://support.apple.com/fr-ca/102433）。写しのままだと fr-CA の店では「mode Faibles données」と出る。低電力モード・ホーム画面は fr-FR と同じ。fr-CA に自分のフォルダを作るかは【リードが決める】（作らなければ小さな地域の違いが残る）。**決め: 作らない**（0j-62。fr-CA は 1.2 から fr-FR の写しで、店の fr-CA にはずっと fr-FR の字が出てきた。1 語のために 12 個目の訳とその逆翻訳を足さない。違いは記録に残す）。
  - zh-Hant: 香港の iPhone の使い方の電力モードのページ（iphcab9aecd1）は見出しが「低耗電模式」、手順が「低電量模式」とそろっていないが、香港の記事 101604 と iPad の使い方が「低耗電模式」なので、台湾・香港とも「低耗電模式」のまま。
  - es-MX の「Ajustes」: Apple の es-MX の iOS の設定のアプリの名前は「Configuración」だが、この文の「Ajustes」はアプリ自身の設定の画面（アプリの `settings.title`。アプリの es は 1 つ）なので替えない。
- 【未確認】で残った名前は無い（N が全部を Apple の記事で読んだ）。W2 は通信していない。N の写しの字で、替えた 7 つの大文字と小文字、it の「In modalità」の形を照らした。
- 前の名前は、逆翻訳と判定の記録（`docs/i18n/back/store-1_4_5.md`、[REVIEW.md](../i18n/REVIEW.md) の §24）にそのまま残る（その時の字の記録なので替えない）。替えた 5 つの言語の 1 つ目の点は、元を見ない逆翻訳と判定をやり直す（§5）。
- **日本語の名前**（2026-12-04 00:57 JST、確認ページの見直しの後。リード）: 役 N が照らしたのは 11 の訳の名前で、日本語の元の名前は照らしていなかった。Apple の日本語の記事では、低データモードは「省データモード」（https://support.apple.com/ja-jp/102433。題「iPhoneやiPadで省データモードを使う」、「省データモード」20 回・「低データモード」0 回）、低電力モードは「低電力モード」（https://support.apple.com/ja-jp/101604。21 回）。だから ja・source-ja の 1 つ目の点の「低データモード」を「省データモード」にし（§1.1 の (f)）、SUPPORT の日本語（「同期しない」の 4 の括弧）も同じに替えた。訳は替えない。日本語の 2 つの名前は [GLOSSARY.md](../i18n/GLOSSARY.md) §10。

### 1.3 字数（上限 4,000 字）

数え方は L-9（`tools/l10n/lint.py` の `store_text`）と同じで、ファイルの末尾の改行 1 つを除いた字の数。機械で数えた（2026-12-03。下の表は判定の後の字。ja と source-ja は 2026-12-04 の (g) の後の字（(g) の前は ja 355・990 バイト、source-ja 400・1,113 バイト）。判定の前は ja 342・source-ja 387・it 1,293・pt-BR 1,135・pt-PT 1,164・es-MX 1,215 で、ほかは同じ）。

| ロケール | 字 | バイト（`wc -c`） | ロケール | 字 | バイト |
| --- | ---: | ---: | --- | ---: | ---: |
| ja | 350 | 981 | it | 1,305 | 1,345 |
| source-ja | 395 | 1,104 | pt-BR | 1,140 | 1,191 |
| en-US（en-GB・en-AU・en-CA も） | 1,061 | 1,076 | pt-PT | 1,161 | 1,217 |
| zh-Hans | 362 | 961 | es-MX | 1,210 | 1,248 |
| zh-Hant | 363 | 964 | es-ES | 1,228 | 1,263 |
| ko | 489 | 1,148 | fr-FR（fr-CA も） | 1,337 | 1,424 |
| de-DE | 1,351 | 1,387 | | | |

- どれも 4,000 字より下（いちばん長い de-DE でも 2,649 字残る）。L-9 は ok（12 のロケール）。

## 2. 審査メモ（契約 §7.3）

- `review-note.txt` は **3,997 バイト**（`wc -c`。最後の改行を除くと 3,996 バイト・3,802 字。2026-12-04 の記号の替えの前は 3,995 バイト、0j-60 の前は 3,996 バイト、判定の前は 3,997 バイト、1.4.4 の文は 3,766 バイト）。替えたのは「What is new in 1.4.4」の段（3 つ）→「What is new in 1.4.5」の段（5 つ）と、日本語の要約の 1.4.4 の文だけ。「What is new in」の行は 1 つだけ。ほかの段（サインイン不要・言語・To test・購読・「記録」・サーバー無し・6 つの URL）と、要約の最後の「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は 1 バイトも替えていない（機械で照らした）。**4,000 バイトまで 4 バイト残る**（L-9 の数え方。記号の替えの前は 6、0j-60 の前は 5、判定の前は 4）。
- 新しい段（英語）:
  1. Handwriting is now sent as soon as the app leaves the screen (Home, another app or the app switcher). While it finishes, the app asks iOS for a short background time with UIApplication.beginBackgroundTask and ends it when the upload is done or the time runs out. No new background modes are added.
  2. While open, it checks iCloud for changes every 30 s (60 s on cellular or a hotspot), except on a Mac, in Low Power or Low Data Mode or when the device is hot, and syncs a few seconds after it becomes active and when the network returns after a failed sync.（0j-60 で並べ替えた。前は「except in Low Power or Low Data Mode, when the device is hot and on a Mac,」で、熱い時と Mac が 1 つの条件にも読めた。R2 の G1）
  3. Tapping the cloud icon at the top now syncs at once (it used to open Settings; Settings is the gear next to it). The cloud icon and Settings > Sync > Sync Now also ask iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).
  4. To check (signed in to iCloud): tap the cloud icon at the top; a message such as "Synced" or "Syncing…" appears and Settings does not open. Without iCloud the cloud icon opens Settings as before, which shows why.（判定の後に「a message such as …」にした。§2.1 の (c)）
  5. Unchanged: data (App Privacy stays "Data Not Collected"; the sync times in the log sheet stay on the device), handwriting storage, purchases and the age rating.
- 日本語の要約の新しい文（判定の後に 130 バイトの案「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で今すぐ同期）。」にした、0j-55。2026-12-04 に、Connect が新機能の文の ☁・⚙ を受け付けなかったのに合わせ、「☁ で今すぐ同期」を「雲のボタンで同期」にした（+2 バイト、字数は同じ。リードの決め）。契約 §7.3 の字「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く・☁ で今すぐ同期）。」は 139 バイト）: 「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・雲のボタンで同期）。」（132 バイト）

### 2.1 契約 §7.3 の英語から替えた所（2 つ。コードと照らした。判定の後に 1 つ。(a) は 0j-60 で並べ替えた）

| 所 | 契約の字 | 入れた字 | 理由（コード） |
| --- | --- | --- | --- |
| (a) 2 | every 30 s on Wi-Fi (60 s on cellular), except in Low Power Mode, in Low Data Mode and on a Mac, and syncs … and when the network comes back. | every 30 s (60 s on cellular or a hotspot), except on a Mac, in Low Power or Low Data Mode or when the device is hot, and syncs … and when the network returns after a failed sync.（0j-60 の後。前は「except in Low Power or Low Data Mode, when the device is hot and on a Mac,」） | 3 つの違い: (1) 60 秒は `NWPath.isExpensive` で決まり（`ForegroundPacer.swift:182`、`NetworkWatch.swift:7`）、テザリング（Personal Hotspot）の Wi-Fi も 60 秒。「on Wi-Fi」だとテザリングで違う。Wi-Fi の字を外し、60 秒の方にテザリングを足した（Ethernet も 30 秒になり、こちらが合う）。(2) 本体が熱い時（`thermalState` が `.serious` 以上、`PowerState.swift:14-21`）も 30 秒ごとの取得を止める（門 5、:205）。(3) 回線の戻りで同期するのは状態が `.offline` の時だけ（`ForegroundPacer.swift:227-231`）。バイトを収めるため「Low Power Mode, in Low Data Mode」を「Low Power or Low Data Mode」に、「comes back」を「returns」にした（そのままの言い方で足すと +57 バイトの所を、+39 バイトにした）。0j-60（R2 の G1）: 「…, when the device is hot and on a Mac」が 1 つの条件にも読めたので、Mac を先にして「or」でつないだ。意味は同じで −1 バイト |
| (b) 5 | the sync times shown in TestFlight builds stay on the device | the sync times in the log sheet stay on the device | 時間の記録（`SyncTimeLog`）は TestFlight の版だけでなく**審査の版でも書く**（`SyncTimeLog.enable(InkTrace.isAvailable)`、`AppDelegate.swift:29`。`InkTrace.isAvailable` は sandbox の receipt、`InkTrace.swift:40-42`）。審査の人の版で「記録」を開くと時間の行が出るので、「TestFlight builds」だけだと書いた事と違う。「the log sheet」は同じメモの記録の段（16 行目、替えない段）が「TestFlight and App Review builds (sandbox receipt) only」と言っているシート（−10 バイト） |
| (c) 4（判定の後、0j-55） | a "Synced" or "Syncing…" message appears | a message such as "Synced" or "Syncing…" appears | ☁ の後のトーストは、iCloud に届けば「Synced」（`sync.status.synced`）、届かなければ状態の設定の字（`ManualSync.swift:24-25`、`SyncStatus.settingsText`。「Syncing…」のほか、回線が無ければ「Offline」（`sync.status.offline`）など。契約 §7.1）。2 つだけと読めない形にした（+8 バイト。要約の文を 130 バイトの案にして収めた） |

- 1・3 は契約の字のまま。4 は判定の後の (c) のほかは契約の字のまま。1 は `LeaveSender`（`beginBackgroundTask(withName:)`、期限のハンドラで返す）と `project.yml`（`UIBackgroundModes` は替えていない。1.4.4 からの差は `MARKETING_VERSION` だけ）と合う。3 は `ManualSync.run` と `EventRefresh.run` と合う。4 の「"Synced" or "Syncing…"」は en の `sync.status.synced`・`sync.status.syncing`（…は U+2026）と同じ字で、`.localOnly` で設定が開く（`ManualSync.swift:36-39`）のとも合う。
- 引用符は 1.4.4 と同じ ASCII。
- **上限まで 4 バイト**（判定の前）: 判定の後に字を足すときは、契約 §7.3 の決まりどおり日本語の要約の 1.4.5 の文を短くする（英語の 1〜5 は削らない）。案: 「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で今すぐ同期）。」（130 バイト、−9）、「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で同期）。」（121 バイト、−18）。**判定の後**（0j-55）: 4 に 8 バイト足し（(c)）、要約の文を 130 バイトの案にした。上限まで **5 バイト**。121 バイトの案は残してある。R の F4（3・4 の「cloud icon」を、新機能の文・SUPPORT 英と同じ「cloud button」に）は、4 か所で +8 バイトになり 4,003 バイトで超えるので替えていない（0j-59。121 バイトの案にすれば 3,994 バイトで入る。替えるかはリード）。**0j-60 の後**: 2 の並べ替えで −1 バイト、上限まで **6 バイト**。cloud button にそろえると 4,002 バイトで、まだ超える（121 バイトの案なら 3,993 バイト）。**記号の替えの後**（2026-12-04）: 要約の「☁ で今すぐ同期」を「雲のボタンで同期」にして +2 バイト、上限まで **4 バイト**。cloud button にそろえると 4,004 バイト（121 バイトの案なら 3,993 バイトのまま。ただし 121 バイトの案は ☁ を含むので、使うなら語に替えて数え直す）。
- 契約 §7.3 の字のままだと 3,967 バイト（契約の計算と同じ）。(a) で +39、(b) で −10、合わせて +29 で 3,996。判定の後に (c) で +8、要約で −9 の 3,995。0j-60 の並べ替えで −1 の 3,994。記号の替え（2026-12-04）で +2 の 3,996。

## 3. 宣伝文の取り込み（契約 §7.2・0j-23）

- `r15-w-storetext` afc66fc（2026-12-02 01:28、「Store text draft: promo text with the free memo and zoom」）の `promo.txt` **13 ファイル**（ja・source-ja と 11 の訳のフォルダ。en-GB・en-AU・en-CA・fr-CA はフォルダが無く、写しの元の字が入る）を `git checkout afc66fc -- <13 のパス>` で持ってきた。**13 とも、ファイルの blob が afc66fc のものと同じ**（`git hash-object` と `git rev-parse afc66fc:<パス>` で照らした）。afc66fc の親の `promo.txt` は、この枝の元（cf5e618）の `promo.txt` と 13 とも同じだったので、afc66fc が替えた所だけがここに入った。
- この字は、2026-12-02 に公開中の 1.4.4（版 e5db1ae7）の 16 ロケールの宣伝文に入れてあり、07:40 の読み戻しで 16 とも同じだった（scratchpad の `promo-apply-1202/verify.out` の「VERIFY OK」。この作業では Connect に触れていない）。だから 1.4.4 の形の道具の「公開中の宣伝文 ＝ 承認の commit の `promo.txt`」が、この枝の字でも成り立つ。
- afc66fc のほかのファイル（逆翻訳の 11 の節、`PROPOSALS_STORE_1202.md`、`source-ja/description-1.5-draft.txt`）は持ってきていない（1.5 の物。`r15` に入っている）。同じ替えなので、`r145` を `r15` へ入れてもぶつからない見込み【推定】。
- 字数（L-9 の上限 170）: ja 168・en-US 169・de-DE 166・fr-FR 168・it 165・pt-BR 169・pt-PT 170・es-MX 168・es-ES 168・ko 94・zh-Hans 54・zh-Hant 55（source-ja は元の字で 75）。L-9 は ok。
- Connect で 1.4.5 の版を作った後に、16 ロケールの宣伝文を読み戻し、空なら入れ直す（リード。契約 §7.2）。

## 4. 問い 1 で B（今のまま設定を開く）のときの文

答えが B なら、次の字に替え、替えた行の元を見ない逆翻訳と判定をやり直す（契約 §8.5）。1 つ目と 3 つ目の点はそのまま。

- **新機能の文の 2 つ目の点**（契約 §7.2 の B の字）:
  - ja・source-ja: 「・設定 › 同期 の「今すぐ同期」で、カレンダーの予定も読み直します。」
  - en-US: • “Sync Now” in the “Sync” section of Settings also reloads the events from your calendars.
  - de-DE: • „Jetzt synchronisieren“ im Bereich „Synchronisierung“ der Einstellungen lädt außerdem die Termine aus Ihren Kalendern neu.
  - fr-FR: • «␣Synchroniser maintenant␣» dans la section «␣Synchronisation␣» des Réglages recharge aussi les évènements de vos calendriers.（␣ は U+00A0）
  - es-MX・es-ES: • “Sincronizar ahora” en la sección “Sincronización” de Ajustes también vuelve a cargar los eventos de sus calendarios.
  - it: • “Sincronizza ora” nella sezione “Sincronizzazione” delle Impostazioni ricarica anche gli eventi dei Suoi calendari.
  - pt-BR: • “Sincronizar agora” na seção “Sincronização” dos Ajustes também recarrega os eventos dos seus calendários.
  - pt-PT: • “Sincronizar agora” na secção “Sincronização” dos Ajustes também volta a carregar os eventos dos seus calendários.
  - zh-Hans: • “设置”的“同步”中的“立即同步”还会重新读取日历中的日程。
  - zh-Hant: • 「設定」的「同步」中的「立即同步」也會重新讀取行事曆中的行程。
  - ko: • 설정의 ‘동기화’에 있는 ‘지금 동기화’는 캘린더의 일정도 다시 읽어 와요.
- **審査メモ**（契約 §7.3 の B の形）: 3 と 4 を 1 つの項目「3. Settings > Sync > Sync Now also asks iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).」にし、5 を 4 にする（To check は無くす）。日本語の要約の 1.4.5 の文は「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く）。」（114 バイト）。このとき L-9 の数え方で 3,630 バイト（機械で数えた。判定の後の 4 の替えと 130 バイトの要約は、B では 4 と要約の文ごと替わるので、判定の後に数え直しても 3,630 バイト）。
- `README.md:77` はリード（契約 §7.5。B なら今のまま）。新機能の文の B の 2 つ目の点には ☁・⚙ が無いので、判定の後の 0j-57（記号に語を添える）は B の字には当たらない。

### 4.1 SUPPORT 日英（契約 §7.4。B のときの字）

役 W（7108ee7）が返事に書いた B の字に、判定の後の 0j-53（本体が熱いとき）を足した形（2026-12-03、W2 が写した）。en の 4 の括弧の 4 つの時は、A の字と同じく 0j-60 で並べ替えた（W3）。B のときに替わるのは「同期しない」の 4 と、既知の制限の「同期の間隔」の行の最後の 1 文（R の F5。契約 §7.4 の B の字に無かった所）。5 と版の FAQ の 1 文は ☁ を言わないので替わらない。B の字は、まだ誰も元を見ずに逆翻訳していない（B を選ばれたら、元を読んでいない R が。契約 §8.5）。

- **ja の 4**（全文）: 「4. 両方の端末がインターネットにつながっていますか？ 同期には数秒〜数分かかることがあります。1.4.5 からは、アプリを開いている間も、ほかの端末で書いた手書きを 30 秒〜1 分ごとに取りに行きます（低電力モード・低データモードのとき、本体が熱いときと Mac では、30 秒〜1 分ごとには取りに行きません。「今すぐ同期」を押すと同期します）。すぐに取り込みたいときは、受け取る側の端末でアプリの 設定 › 同期 の「今すぐ同期」を押してください。1.4.4 までの版では、設定 › 同期 の「今すぐ同期」を押すか、ほかのアプリに切り替えてから戻ってください。」（最後の文は、契約の B の決まり（2 か所の置き換えだけ）どおり残す。前の文と重なるが本当の字、W）
- **en の 4**（全文）: "4. Are both devices connected to the internet? Sync can take from a few seconds to a few minutes. From version 1.4.5, while the App is open, it also checks for handwriting written on your other devices every 30 seconds to 1 minute (on a Mac, in Low Power Mode, in Low Data Mode or when the device is hot, it does not check every 30 seconds to 1 minute; tap “Sync Now” to sync). To bring in the changes right away, tap “Sync Now” in the App's Settings > Sync on the receiving device. On version 1.4.4 or earlier, tap “Sync Now” in the App's Settings > Sync, or switch to another app and come back."
- **ja の「同期の間隔」の行の最後の 1 文**: 「1.4.5 から、手書きを iCloud で同期しているときは、アプリの 設定 › 同期 の「今すぐ同期」を押すと、iOS・iPadOS に予定の取得を頼んでから読み直します（取りに行くかどうかは iOS・iPadOS が決めるので、すぐには届かないことがあります）。」
- **en の “Sync interval” の行の最後の 1 文**: "From version 1.4.5, while your handwriting syncs with iCloud, tapping “Sync Now” in the App's Settings > Sync asks iOS and iPadOS to fetch events before reading them again (iOS and iPadOS decide whether to fetch, so changes may not arrive right away)."
- 道具の B の字（scratchpad の `asc145/whatsnew145.py:73` の `SUPPORT_JA_B`、「設定 › 同期 の「今すぐ同期」を押してください」と「「今すぐ同期」を押すと同期します」）は、上の ja の 4 に両方とも入っている。R の案（[REVIEW.md](../i18n/REVIEW.md) §24 の「問い 1 で B のときの字」）とは、en の 4 の括弧の終わりだけが違う（R「tap “Sync Now” in the App's Settings > Sync to sync」、W「tap “Sync Now” to sync」。ここは W の字。すぐ後の文が場所を言う）。

## 5. 確かめたことと、まだのこと

**機械で照らしたこと（A、2026-12-03）**（使い捨ての道具は scratchpad の `r145-wtext-tools/`。リポジトリには入れていない）:

- ja の 3 つの点と契約 §7.2 の `>` の行の違いは、§1.1 の (a)〜(d) の 4 か所だけ。source-ja は ja と同じ 3 つの点 → 空の行 → 1.4.4 と同じ訳についての 1 行。
- 11 のフォルダ: 3 つの点 → 空の行 → 訳についての 1 行の形。3 つ目の点の 1 文目は 1.4.4 の 3 つ目の点の 1 文目と同じ字、訳についての 1 行は 1.4.4 と同じ字。copyOf の 4 つ（en-GB・en-AU・en-CA・fr-CA）はフォルダが無い。1.4.4 の点の語（マス・行・メモ欄）は残っていない。
- 審査メモ: 替えた段と要約の 1.4.4 の文のほかは、1.4.4 のファイルと行ごとに同じ。契約 §7.3 の英語との違いは §2.1 の 2 つだけ。
- 宣伝文: 13 ファイルの blob が afc66fc と同じ。
- `locales.json` は JSON として読める（ja の `whatsnewSource` の頭に 1.4.5 の行を足し、1.4.4 の行を「前の版の 1.4.4」にした）。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations で 1.4.4 と同じ。L-9 は 12 のロケールで ok。L-12 の警告 58 は前からのアプリの字だけで、この commit の前と同じ数）。

**機械で照らしたこと（W2、判定の後、2026-12-03 16:04 JST）**（使い捨ての道具は scratchpad の `w145lows-tools/`。リポジトリには入れていない）:

- 9661e58 との差は、決めた所だけ: 新機能の文は ja・source-ja の 2 つ目の点の 2 か所（☁ と ⚙ の後の空白を「（雲のボタン）」「（歯車のボタン）」に）と、fr-FR・it・es-MX・pt-BR・pt-PT の 1 つ目の点の括弧の名前だけ。審査メモは 4 と要約の文の 2 行だけ。SUPPORT は日英とも「同期しない」の 4 と 5 の 2 行だけ。宣伝文・ほかの店のファイルは替えていない。
- 16 のロケールの 3 つ目の点の 1 文目（13 のファイル）は 1.4.4（cfeceb1）の 3 つ目の点の 1 文目と 1 バイトも同じ。訳についての 1 行（ja のほかの 12 のファイル）も 1.4.4 と 1 バイトも同じ（ja は 1.4.4 も今もこの行が無い）。
- 審査メモは L-9 の数え方で 3,995 バイト（`wc -c` 3,996、3,803 字）。B の形に替えると 3,630 バイト。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations、L-9 は 12 のロケールで ok、L-12 の警告 58 は前と同じ数）。`build.py --check`・`baseline.py --check` も ok。`locales.json` は JSON として読める。

**機械で照らしたこと（W3、0j-60 の後、2026-12-03 16 時台 JST）**:

- a20f6f4 との差は、SUPPORT.en の「同期しない」の 4 の括弧（4 つの時の並べ替え）と、審査メモの 2（5 行目、同じ並べ替え）の 2 行だけ（店の文と SUPPORT の中では）。SUPPORT 日本語は替えていない。
- 審査メモは L-9 の数え方で **3,994 バイト**（`wc -c` 3,995、3,802 字）。上限まで 6 バイト。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations、L-9 は「ok: 12 locales, the URLs on the English side」、L-12 の警告 58 は前と同じ数）。

**機械で照らしたこと（記号の替えの後、2026-12-04 07:25 JST）**:

- 02a354c との差は、店の文では ja・source-ja の 2 行目（2 つ目の点）と審査メモの 30 行目（日本語の要約）の 3 行だけ。ほかのロケールの新機能の文・宣伝文・ほかの店のファイルは替えていない。ja・source-ja の 2 つ目の点は、替えの前の行から「 ☁（雲のボタン）」→「雲のボタン」、「 ⚙（歯車のボタン）」→「歯車のボタン」、「☁ と」→「雲のボタンと」の 3 つを置き換えた字と同じ（機械で照らした）。ja・source-ja・審査メモに ☁・⚙ は残っていない（「›」は残る）。
- 審査メモは L-9 の数え方で **3,996 バイト**（`wc -c` 3,997、3,802 字）。上限まで 4 バイト。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations、L-9 は「ok: 12 locales, the URLs on the English side」、L-12 の警告 58 は前と同じ数）。`--only L-9` も ok。`build.py --check`・`baseline.py --check` も ok。`locales.json` は JSON として読める。
- scratchpad の `asc145/whatsnew145.py` の `consistency`（形だけ）は、ja・source-ja の 2 つ目の点が ☁・⚙ を言わない、の 2 つだけを問題にする（`q1_problems`。問い 1 が A なら 2 つ目の点は ☁ と ⚙ を言う、という道具の決まり）。道具の直しはリード（この枝では道具を替えていない）。

**まだのこと**:

- **元を見ない逆翻訳と判定は済み**（2026-12-03、役 R、9661e58）: 10 の訳の 3 つの点の 30 行と英語の 23 行（`docs/i18n/back/store-1_4_5.md`・`store-1_4_5-en.md`）、判定は [REVIEW.md](../i18n/REVIEW.md) の §24 で **○ 54・△ 0・× 0**、気づき F1〜F5（どれも nit）。扱い（リードの決め、[R1_4_5.md](../R1_4_5.md) の「D2 の見直し（low）の決め」）: F1 は 0j-54 で直した。F2 は R の扱いのまま（直さない）。F3 は 0j-56 で今は替えない（`r15` が 16 行目を替える時に足せる）。F4 は 0j-59（130 バイトの案では入らないので替えない）。F5 は B のときだけの字で、§4.1 に入れた。
- **判定の後に替えた行の、元を見ない逆翻訳と判定（2 回目）**: 済み（役 R2、4740a7e・a20f6f4。REVIEW §24.1 で ○ 9・△ 0・× 0、nit G1。ja・source-ja の 2 つ目の点は逆翻訳なしで ○、0j-61）。**0j-60 で並べ替えた英語の 2 行（SUPPORT.en の 4 の括弧の 3 文目と、審査メモの 2）の、新しい元を見ない逆翻訳と判定は済み（役 R3、9574bbc・6e02cd8。REVIEW §24.2 で ○ 2・△ 0・× 0）**。2 回目のときの替えた行は、新機能の文の 1 つ目の点（fr-FR・it・es-MX・pt-BR・pt-PT）、ja・source-ja の 2 つ目の点（日本語だけ。訳は替えていない）、審査メモの 4（英語）と日本語の要約の文、SUPPORT 日英の 4 の括弧（S.s4c）と 5 の 4 文目（S.s5d）。1.4.4 と同じく、元を読んでいない役が訳し戻し、REVIEW の §24 に足す（リード）。
- **iOS の名前の確かめは済み**（判定の後、役 N、2026-12-03 15:30 ごろ）: §1.2 の「iOS の名前の確かめ」。違った 7 つを Apple の字に替えた。fr-CA の低データモードの名前（写しの元の fr-FR と Apple の字が違う）と es-ES の大文字は、リードの決めでどちらも替えない（0j-62・0j-63）。
- GLOSSARY §10（足すならリード。§1.2 の表が元）。2026-12-04 00:57 に、低電力モードと省データモードの 2 つの名前だけを足した（☁・⚙ の言い方、ホーム画面、回線の語は足していない）。
- SUPPORT 日英は済み（役 W、7108ee7。英語の ☁ は「the cloud button (☁)」で、新機能の文とそろっている。⚙ は SUPPORT に出ない）。判定の後に 4 の括弧（0j-53、本体が熱いとき）と 5 の 4 文目（0j-54、送り終える前なら次に開くまで送られない）を日英とも直した。`r145-legal`（Web の枝）への写しはリード（契約 §7.4）。
- 問い 1 の答えは済み: 本人の答えで A（2026-12-03 20:42 JST）。文は A のまま（§4 の B の字は使わない）。
- 本人の確認ページで見せる（16 ロケール・審査メモ・SUPPORT 日英の差）。Connect に入れるのは「この内容で入れてよい」の後（リード）。
