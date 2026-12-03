# 1.4.5 の店の文の字の選び（本人の確認ページで見せる）

**対象の版: 1.4.5**（契約 [R1_4_5_CONTRACT.md](../R1_4_5_CONTRACT.md) の第 4 版。手書きの同期を速くする）。ここにある字は、どれもまだ Connect に入れていない。本人の確認ページ（契約 §0.4）で全部の行を見せ、「この内容で入れてよい」をもらってから入れる（契約 §7.2）。

**問い 1（画面の上の ☁ を押した時、A すぐに同期する・B 今のまま設定を開く。契約 §0.4）の答えはまだ無い**ので、文は全部、既定 A の形で書いた。B を選ばれたときに替わる文は §4 に、訳まで用意した。

§1 は新機能の文（契約 §7.2）、§2 は審査メモ（§7.3）、§3 は宣伝文の取り込み（§7.2）、§4 は問い 1 で B のとき、§5 は確かめたこととまだのこと。書いた人は D2 の役 A（訳の X も兼ねた。2026-12-03 13:4x、枝 `r145-w-text`（`r145-w-all` cf5e618 から）、手元だけ）。SUPPORT 日英（§7.4、役 W）と GLOSSARY・逆翻訳・判定（役 R）はこの commit に無い。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §1（書き方）・§2（手書き・同期・予定・この端末）と、アプリの今の訳（`tools/l10n/translations`、`Sources/TegakiCalendar/Resources/Localizable.xcstrings`）。

## 1. 新機能の文

### 1.1 ja と source-ja（契約の字を、この木のコードと照らして 4 か所直した）

- `ja/whatsnew.txt` は契約 §7.2 の 3 つの `>` の行を元に書き、文の言うことを 1 つずつ、この木（`r145-w-all` cf5e618）のコードと照らした。**コードと違った 3 か所と、言い方をそろえた 1 か所を直した**（下の表）。消した中身は無い（「除く」を「回数を減らします」にした所だけ、言い切りを弱めた）。3 つ目の点（K-8 の文の 1.4.5 の形）は契約の字のまま。1 文目「iPad と iPhone の両方をこの版にしてください。」は 1.4.4 の 3 つ目の点の 1 文目と 1 バイトも同じ（契約 §7.2）。
- `source-ja/whatsnew.txt` は ja と同じ 3 つの点 → 空の行 → 訳についての 1 行（1.4.4 と 1 字も同じ。機械で照らした）。
- 問い 1 の答えが無いので、2 つ目の点は既定 A の文。

| 所 | 契約の字 | 入れた字 | 理由（コード） |
| --- | --- | --- | --- |
| (a) 1 つ目の点の 2 文目 | iOS が許す間 | **iOS・iPadOS** が許す間 | iPad で動く時の OS は iPadOS（`beginBackgroundTask` の時間を決めるのも iPadOS）。契約 §7.4 の SUPPORT の案（「iOS・iPadOS が許す間」）とそろえた。コードの違いではなく、言い方をそろえた所 |
| (b) 1 つ目の点の括弧 | （低電力モード・低データモードの時を除く） | （低電力モード・低データモードの時は**回数を減らします**） | 低電力モードと低データモードで止まるのは **30 秒ごとの取得だけ**（門 5、`ForegroundPacer.swift:202`（`constrained`）・:205（`lowPowerMode`））。アプリに戻った 5 秒後・15 秒後の追いかけ（`followUpGatesOpen`、:210-223）は電力と低データの門を持たず、その間も取りに行く（契約 §3.3「門 5 の電力の決まりはかけない」）。「除く」だと、その間は取りに行かないと読める。0j-18 が Mac を書かない理由（「Mac でも前面への戻り・+5／+15 秒・回線の戻りでは取りに行くので『ときどき取りに行き』は Mac でも外れない」）と同じ事が、この 2 つのモードにも当たる |
| (c) 1 つ目の点の最後 | 回線が戻るとすぐに同期します | **回線が切れて同期できなかった分は、つながると**すぐに同期します | 回線が戻った時に同期するのは、状態が `.offline`（回線が無くて往復に失敗した後）の時だけ（`networkGatesOpen`、`ForegroundPacer.swift:227-231`。2 秒待ってから、:46）。`.synced` のままなら何もせず、次の 30 秒ごとの取得が拾う（契約 §0.1「開いていただけで同期を待っていなかった時は、次に見に行く時（30 秒以内）に取ります」・§3.3）。「回線が戻ると」だけだと、いつでも戻るとすぐ同期すると読める |
| (d) 2 つ目の点の頭 | 画面の上の ☁ を押すと、すぐに同期します | **iCloud で同期している時は、**画面の上の ☁ を押すと、すぐに同期します | ☁ は、状態が `.localOnly`（iCloud を使っていない・サインインしていない）と `.accountMismatch`（別の iCloud アカウント。同期は止まっている）の時、今までどおり設定を開く（`ManualSync.tapAction`、`ManualSync.swift:36-39`。契約 §0.4・§3.4・0j-11）。字のままだと、iCloud を使っていない人には「押しても同期しない（設定が開く）」が書いた事と違って見える。審査メモの To check を iCloud の有無で分けた（0j-45）のと同じ理由 |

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

- 字数（L-9 の数え方。ファイルの末尾の改行 1 つを除く）: ja 342・source-ja 387。ファイルのバイト（`wc -c`）: ja 947・source-ja 1,070。

### 1.2 訳の字の選び（11 組）

1 つ目と 2 つ目の点と、3 つ目の点の 2 文目は新しく訳した。3 つ目の点の 1 文目は、1.4.4 の各フォルダの 3 つ目の点の 1 文目（「iPad と iPhone の両方をこの版にしてください。」の訳。1.3 の K-8 の点から使ってきた字）を 1 バイトも替えずに使った（機械で照らした）。訳についての 1 行は 1.4.4 の各フォルダの最後の行と 1 字も同じ。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`。フォルダは無い）。es-ES は es-MX と同じ字で、過去の形の 2 か所（no se ha podido sincronizar porque se ha cortado la conexión・lo que ha escrito）だけを替えた。pt-PT は別に書いた（passa a sincronizar mais depressa、ecrã principal、a aplicação continua o envio、vai buscar、ligação、secção、roda dentada、voltar a ser aberta）。

| ja の語 | 選んだ語（どの語にそろえたか） |
| --- | --- |
| 設定・同期（節）・今すぐ同期 | アプリの `settings.title`・`settings.sync.header`・`settings.sync.now` の各言語の字（`tools/l10n/translations` と `Localizable.xcstrings` で照らした）: en Settings・“Sync”・“Sync Now”、de Einstellungen・„Synchronisierung“・„Jetzt synchronisieren“、fr Réglages・« Synchronisation »・« Synchroniser maintenant »、es Ajustes・“Sincronización”・“Sincronizar ahora”（es-MX・es-ES とも、アプリの es の字）、it Impostazioni・“Sincronizzazione”・“Sincronizza ora”、pt Ajustes・“Sincronização”・“Sincronizar agora”（pt-PT もアプリの pt-BR の字。GLOSSARY §1）、zh-Hans “设置”・“同步”・“立即同步”、zh-Hant 「設定」・「同步」・「立即同步」、ko 설정・‘동기화’・‘지금 동기화’。「設定 › 同期 の「今すぐ同期」」は、1.3 の「設定の「ページ」」の各言語の形（en “Sync Now” in the “Sync” section of Settings、de im Bereich „…“ der Einstellungen、fr dans la section « … » des Réglages、es en la sección “…” de Ajustes、it nella sezione “…” delle Impostazioni、pt na seção／secção “…” dos Ajustes、zh “设置”的“同步”中的“立即同步”・「設定」的「同步」中的「立即同步」、ko 설정의 ‘동기화’에 있는 ‘지금 동기화’）。引用符は GLOSSARY §1（fr は « » の内側に U+00A0） |
| 手書き・同期（する） | GLOSSARY §2: en handwriting・sync、de Handschrift・synchronisieren、fr écriture manuscrite・synchroniser、es escritura a mano・sincronizar、it scrittura a mano・sincronizzare、pt escrita à mão・sincronizar、zh-Hans 手写内容・同步、zh-Hant 手寫內容・同步、ko 손글씨・동기화하다。「ほかの端末で書いた手書き」は fr・es・it・pt で「ほかの端末で手で書いたもの」（ce que vous avez écrit à la main・lo que haya escrito a mano・ciò che ha scritto a mano・o que (você) escreveu à mão）にした（écriture manuscrite écrite のような重なりを避けた） |
| 予定（カレンダーの予定） | GLOSSARY §2 の「予定（文の中）」: en events、de Termine、fr évènements、es・it・pt eventos／eventi、zh-Hans 日程、zh-Hant 行程、ko 일정。「カレンダー」は端末のカレンダー（複数）で、en the events from your calendars、de die Termine aus Ihren Kalendern、fr les évènements de vos calendriers、es los eventos de sus calendarios、it gli eventi dei Suoi calendari、pt os eventos dos seus calendários、zh-Hans 日历中的日程、zh-Hant 行事曆中的行程、ko 캘린더의 일정 |
| 端末 | GLOSSARY §2 の「この端末」の名詞: device、Gerät、appareil、dispositivo、设备、裝置、기기 |
| ☁・⚙ | **記号を使わず、形の語で言った**（店の欄の字の形で ☁・⚙ が絵文字に見えることがあり、読み上げでも読めないため）。en the cloud button・the gear button（契約 §7.2 の字。SUPPORT 英もこの語にそろえる、W へ）、de die Wolken-Schaltfläche・die Zahnrad-Schaltfläche（ボタンは 1.4.1 の Schaltflächen と同じ語）、fr le bouton en forme de nuage・le bouton en forme d’engrenage、es el botón de la nube・el botón del engranaje、it il pulsante a forma di nuvola・il pulsante a forma di ingranaggio、pt-BR o botão da nuvem・o botão da engrenagem、pt-PT o botão da nuvem・o botão da roda dentada、zh-Hans 云朵按钮・齿轮按钮、zh-Hant 雲朵按鈕・齒輪按鈕、ko 구름 버튼・톱니바퀴 버튼。アプリの ☁ は SF Symbols の `icloud` 系（`SyncStatus.swift:63-80`）、⚙ は `gearshape`（`PageHeaderView.swift:380`） |
| 画面の上の | 1.4.1 の新機能の文の「画面の上のボタンの並び」の各言語の字: en at the top of the screen、de oben auf dem Bildschirm、fr en haut de l’écran、es en la parte superior de la pantalla、it in alto sullo schermo、pt-BR no alto da tela、pt-PT no topo do ecrã、zh-Hans 屏幕顶部、zh-Hant 螢幕頂端、ko 화면 위쪽 |
| 押す | Apple の各言語の「タップ」の語: en tap、de tippen、fr toucher、es tocar、it toccare、pt tocar、zh-Hans 轻点、zh-Hant 點一下、ko 탭하다 |
| ホーム画面 | iOS の名前【未確認】: en Home Screen、de Home-Bildschirm、fr écran d’accueil、es pantalla de inicio、it schermata Home、pt-BR Tela de Início、pt-PT ecrã principal、zh-Hans 主屏幕、zh-Hant 主畫面、ko 홈 화면 |
| 低電力モード | iOS の名前【未確認】: en Low Power Mode、de Stromsparmodus、fr mode Économie d’énergie、es modo de bajo consumo、it modalità Risparmio energetico、pt-BR Modo Pouca Energia、pt-PT modo de poupança de energia、zh-Hans 低电量模式、zh-Hant 低耗電模式、ko 저전력 모드 |
| 低データモード | iOS の名前【未確認】: en Low Data Mode、de Datensparmodus、fr mode Données faibles、es modo de datos reducidos、it modalità Dati ridotti、pt-BR Modo Dados Reduzidos、pt-PT modo de poucos dados、zh-Hans 低数据模式、zh-Hant 低數據模式、ko 저데이터 모드 |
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

### 1.3 字数（上限 4,000 字）

数え方は L-9（`tools/l10n/lint.py` の `store_text`）と同じで、ファイルの末尾の改行 1 つを除いた字の数。機械で数えた（2026-12-03）。

| ロケール | 字 | バイト（`wc -c`） | ロケール | 字 | バイト |
| --- | ---: | ---: | --- | ---: | ---: |
| ja | 342 | 947 | it | 1,293 | 1,333 |
| source-ja | 387 | 1,070 | pt-BR | 1,135 | 1,186 |
| en-US（en-GB・en-AU・en-CA も） | 1,061 | 1,076 | pt-PT | 1,164 | 1,221 |
| zh-Hans | 362 | 961 | es-MX | 1,215 | 1,252 |
| zh-Hant | 363 | 964 | es-ES | 1,228 | 1,263 |
| ko | 489 | 1,148 | fr-FR（fr-CA も） | 1,337 | 1,424 |
| de-DE | 1,351 | 1,387 | | | |

- どれも 4,000 字より下（いちばん長い de-DE でも 2,649 字残る）。L-9 は ok（12 のロケール）。

## 2. 審査メモ（契約 §7.3）

- `review-note.txt` は **3,997 バイト**（`wc -c`。最後の改行を除くと 3,996 バイト・3,798 字。1.4.4 の文は 3,766 バイト）。替えたのは「What is new in 1.4.4」の段（3 つ）→「What is new in 1.4.5」の段（5 つ）と、日本語の要約の 1.4.4 の文だけ。「What is new in」の行は 1 つだけ。ほかの段（サインイン不要・言語・To test・購読・「記録」・サーバー無し・6 つの URL）と、要約の最後の「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は 1 バイトも替えていない（機械で照らした）。**4,000 バイトまで 4 バイト残る**（L-9 の数え方）。
- 新しい段（英語）:
  1. Handwriting is now sent as soon as the app leaves the screen (Home, another app or the app switcher). While it finishes, the app asks iOS for a short background time with UIApplication.beginBackgroundTask and ends it when the upload is done or the time runs out. No new background modes are added.
  2. While open, it checks iCloud for changes every 30 s (60 s on cellular or a hotspot), except in Low Power or Low Data Mode, when the device is hot and on a Mac, and syncs a few seconds after it becomes active and when the network returns after a failed sync.
  3. Tapping the cloud icon at the top now syncs at once (it used to open Settings; Settings is the gear next to it). The cloud icon and Settings > Sync > Sync Now also ask iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).
  4. To check (signed in to iCloud): tap the cloud icon at the top; a "Synced" or "Syncing…" message appears and Settings does not open. Without iCloud the cloud icon opens Settings as before, which shows why.
  5. Unchanged: data (App Privacy stays "Data Not Collected"; the sync times in the log sheet stay on the device), handwriting storage, purchases and the age rating.
- 日本語の要約の新しい文（契約 §7.3 の字のまま、139 バイト）: 「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く・☁ で今すぐ同期）。」

### 2.1 契約 §7.3 の英語から替えた所（2 つ。コードと照らした）

| 所 | 契約の字 | 入れた字 | 理由（コード） |
| --- | --- | --- | --- |
| (a) 2 | every 30 s on Wi-Fi (60 s on cellular), except in Low Power Mode, in Low Data Mode and on a Mac, and syncs … and when the network comes back. | every 30 s (60 s on cellular or a hotspot), except in Low Power or Low Data Mode, when the device is hot and on a Mac, and syncs … and when the network returns after a failed sync. | 3 つの違い: (1) 60 秒は `NWPath.isExpensive` で決まり（`ForegroundPacer.swift:182`、`NetworkWatch.swift:7`）、テザリング（Personal Hotspot）の Wi-Fi も 60 秒。「on Wi-Fi」だとテザリングで違う。Wi-Fi の字を外し、60 秒の方にテザリングを足した（Ethernet も 30 秒になり、こちらが合う）。(2) 本体が熱い時（`thermalState` が `.serious` 以上、`PowerState.swift:14-21`）も 30 秒ごとの取得を止める（門 5、:205）。(3) 回線の戻りで同期するのは状態が `.offline` の時だけ（`ForegroundPacer.swift:227-231`）。バイトを収めるため「Low Power Mode, in Low Data Mode」を「Low Power or Low Data Mode」に、「comes back」を「returns」にした（そのままの言い方で足すと +57 バイトの所を、+39 バイトにした） |
| (b) 5 | the sync times shown in TestFlight builds stay on the device | the sync times in the log sheet stay on the device | 時間の記録（`SyncTimeLog`）は TestFlight の版だけでなく**審査の版でも書く**（`SyncTimeLog.enable(InkTrace.isAvailable)`、`AppDelegate.swift:29`。`InkTrace.isAvailable` は sandbox の receipt、`InkTrace.swift:40-42`）。審査の人の版で「記録」を開くと時間の行が出るので、「TestFlight builds」だけだと書いた事と違う。「the log sheet」は同じメモの記録の段（16 行目、替えない段）が「TestFlight and App Review builds (sandbox receipt) only」と言っているシート（−10 バイト） |

- 1・3・4 は契約の字のまま。1 は `LeaveSender`（`beginBackgroundTask(withName:)`、期限のハンドラで返す）と `project.yml`（`UIBackgroundModes` は替えていない。1.4.4 からの差は `MARKETING_VERSION` だけ）と合う。3 は `ManualSync.run` と `EventRefresh.run` と合う。4 の「"Synced" or "Syncing…"」は en の `sync.status.synced`・`sync.status.syncing`（…は U+2026）と同じ字で、`.localOnly` で設定が開く（`ManualSync.swift:36-39`）のとも合う。
- 引用符は 1.4.4 と同じ ASCII。
- **上限まで 4 バイト**: 判定の後に字を足すときは、契約 §7.3 の決まりどおり日本語の要約の 1.4.5 の文を短くする（英語の 1〜5 は削らない）。案: 「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で今すぐ同期）。」（130 バイト、−9）、「手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で同期）。」（121 バイト、−18）。
- 契約 §7.3 の字のままだと 3,967 バイト（契約の計算と同じ）。(a) で +39、(b) で −10、合わせて +29 で 3,996。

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
- **審査メモ**（契約 §7.3 の B の形）: 3 と 4 を 1 つの項目「3. Settings > Sync > Sync Now also asks iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).」にし、5 を 4 にする（To check は無くす）。日本語の要約の 1.4.5 の文は「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く）。」（114 バイト）。このとき L-9 の数え方で 3,630 バイト（機械で数えた）。
- SUPPORT 日英の B の字（契約 §7.4）は W、`README.md:77` はリード（契約 §7.5。B なら今のまま）。

## 5. 確かめたことと、まだのこと

**機械で照らしたこと（A、2026-12-03）**（使い捨ての道具は scratchpad の `r145-wtext-tools/`。リポジトリには入れていない）:

- ja の 3 つの点と契約 §7.2 の `>` の行の違いは、§1.1 の (a)〜(d) の 4 か所だけ。source-ja は ja と同じ 3 つの点 → 空の行 → 1.4.4 と同じ訳についての 1 行。
- 11 のフォルダ: 3 つの点 → 空の行 → 訳についての 1 行の形。3 つ目の点の 1 文目は 1.4.4 の 3 つ目の点の 1 文目と同じ字、訳についての 1 行は 1.4.4 と同じ字。copyOf の 4 つ（en-GB・en-AU・en-CA・fr-CA）はフォルダが無い。1.4.4 の点の語（マス・行・メモ欄）は残っていない。
- 審査メモ: 替えた段と要約の 1.4.4 の文のほかは、1.4.4 のファイルと行ごとに同じ。契約 §7.3 の英語との違いは §2.1 の 2 つだけ。
- 宣伝文: 13 ファイルの blob が afc66fc と同じ。
- `locales.json` は JSON として読める（ja の `whatsnewSource` の頭に 1.4.5 の行を足し、1.4.4 の行を「前の版の 1.4.4」にした）。
- `tools/l10n/lint.py`（L-1〜L-14）: ok（L-2 532 keys・L-6 4,617 translations で 1.4.4 と同じ。L-9 は 12 のロケールで ok。L-12 の警告 58 は前からのアプリの字だけで、この commit の前と同じ数）。

**まだのこと**:

- **元を見ない逆翻訳と判定**（役 R。`docs/i18n/back/store-1_4_5.md`・`store-1_4_5-en.md`、判定は [REVIEW.md](../i18n/REVIEW.md) の §24。契約 §7.2）。英語の審査メモの新しい 5 文も、元を見ずに逆翻訳する（契約 §7.3）。
- **iOS の名前の確かめ**【未確認】: ホーム画面・低電力モード・低データモードの各言語の字（§1.2）は、この作業が通信しない決まりなので Apple のサポート記事では読んでいない。GLOSSARY §3 の形で、各言語の Apple の記事（Low Power Mode・Low Data Mode・Home Screen）の語と照らしてから確認ページに出す（リードか R）。特に de の Datensparmodus、pt-BR の Modo Pouca Energia・Modo Dados Reduzidos、pt-PT の modo de poupança de energia・modo de poucos dados、zh-Hant の低數據模式は、版によって字が違うことがある。
- GLOSSARY §10（足すならリード。§1.2 の表が元）。
- SUPPORT 日英（役 W。☁・⚙ の英語は the cloud button・the gear button にそろえる）と `r145-legal`。
- 問い 1 の答え（無ければ既定 A のまま。B なら §4）。
- 本人の確認ページで見せる（16 ロケール・審査メモ・SUPPORT 日英の差）。Connect に入れるのは「この内容で入れてよい」の後（リード）。
