# 1.5.1 の店の文の字の選び（本人の確認ページで見せる）

**対象の版: 1.5.1**（契約 [R1_5_1_CONTRACT.md](../R1_5_1_CONTRACT.md) の第 3 版。予定を iOS・iPadOS に取りに行かせる・保存の前の読み直し・規約の改定のお知らせ）。ここにある字は、どれもまだ Connect に入れていない。**全部が下書き**で、TestFlight 1.5.1 の確認ページ（契約 §6.5・§9）で全部の行を見せ、本人の「この内容で入れてよい」をもらってから入れる（契約 §7 の頭「この節の文は全部『要本人承認』の下書き」）。

§1 は新機能の文（契約 §7.2）、§2 は審査メモ（§7.3）と SUPPORT（§7.4）への道しるべ、§3 は確かめたこととまだのこと。書いた人は D2 の役 X（店の文。2026-12-09 20 時台 JST、枝 `r151-w-d2`（`r151-w-all` 1352e95 から）、手元だけ）。元を見ない逆翻訳と判定は役 R が [REVIEW.md](../i18n/REVIEW.md) §26 に書く（まだ）。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §1（書き方・引用符）・§2（予定・手書き・同期・この端末）・§11（1.5.1 の語。D1 の役 X が先に書いた）と、アプリの今の訳（`Sources/TegakiCalendar/Resources/Localizable.xcstrings`）。

## 1. 新機能の文

### 1.1 ja・source-ja・en-US（契約の字のまま。en-US は引用符だけ替えた）

- `ja/whatsnew.txt` は契約 §7.2 の ja の 5 つの `>` の行を機械で写した（`> ` を外しただけ）。**足した字も消した字も無い**（機械で照らした）。
- `source-ja/whatsnew.txt` は ja と同じ 5 つの点 → 空の行 → 訳についての 1 行（1.5 の最後の行と 1 字も同じ。機械で写した）。
- `en-US/whatsnew.txt` は、**今回は訳ではなく契約 §7.2 の en-US の 5 つの `>` の行を機械で写した**（1.5 までは source-ja から訳していた）。替えたのは 1 か所だけ: 4 つ目の点の引用符 `"Changes to the Terms"`（ASCII）を GLOSSARY §1 の en の引用符で “Changes to the Terms” にした（今の en-US の新機能の文も “ ”。契約の ASCII の引用符は Markdown で打った形と見た。字数は同じ）。後ろに空の行と訳についての 1 行（1.5 の最後の行と 1 字も同じ。en-US はいつもこの行で終わる）。en-GB・en-AU・en-CA は en-US の写し（`locales.json` の `copyOf`。フォルダは無い）。
- 契約の字は、ja と en で 2 か所だけ言い方が違う（どちらも契約の字なので替えていない。11 の訳は ja を元にした）:
  - 1 つ目の点の括弧: ja「取りに行くかどうかと、**いつ届くか**は iOS・iPadOS が決めます」、en「iOS and iPadOS decide whether and **when to fetch**」。訳は ja の「いつ届くか」（予定がいつ来るか）で書いた。
  - 3 つ目の点: ja「予定の編集の画面」、en「The event editor」。訳は 1.5 の新機能の文と同じく、画面の題名（アプリの `event.title.edit`）を引用符で囲んだ（§1.2）。
- 契約の字と契約 §3 の働きの照らし（言い過ぎの決まり。書いたのは契約で、ここでは読んだだけ）:

| 点 | 照らしたこと（契約） | 結果 |
| --- | --- | --- |
| 1 出やすく・頼む時 | §3.3 の表: `launch`（開いた時）・`active` と 5・15 秒後の追いかけ（ほかのアプリから戻った時）・`poll`（60 秒。低電力モード・熱い時・Mac ではしない）・`write`（自分の書き込みの 2 秒後）。裏では頼まない。「出やすく」「頼みます」「取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます」は §3.3 の「頼むだけで、取りに行くかは iOS が決める」と合い、「出ます」と言い切らない。秒の数は書いていない（審査メモだけが書く） | 契約の字のまま |
| 2 雲のボタンと「今すぐ同期」 | §3.1（☁ はどの結果でもちょうど 1 回頼む）・§3.2（「今すぐ同期」は `.localOnly`・`.accountMismatch`・`.syncing` でも押せ、その時は予定だけを頼む） | 契約の字のまま |
| 3 保存の前の読み直し | §3.10（O6）。「その変化がこの端末に届いていれば」は §3.10 の「まだ届いていない変化（iOS が取りに行く前）は、O6 でも分からない」と合う | 契約の字のまま |
| 4 規約の改定 | §3.11・§7.6（施行日 E ＝ 2027-02-15 0:00 日本時間）。設定 › 情報 の行はアプリの `settings.info.termsNotice`。サポートページのお知らせは §7.4（公開日に出す）。**店の文は「（日本時間）」を書いていない**（アプリの紙の上の行とシートは書く。§3.11「日本より西の国では、その国の 2 月 14 日に始まる」）。契約の字なので替えていない。訳も ja のとおり書いていない（§3 のまだのこと） | 契約の字のまま |
| 5 両方の端末（K-8 の文の 1.5.1 の形） | §7.4 の K-8 の文（「1.5.1 の予定の取りに行きは、その版にした端末で働きます」）。手書きのデータは変わらない（§4） | 契約の字のまま |

- 字数（L-9 の数え方。ファイルの末尾の改行 1 つを除く）: ja 509・source-ja 554・en-US 1,182。ファイルのバイト（`wc -c`）: ja 1,426・source-ja 1,549・en-US 1,201（§1.3）。

### 1.2 訳の字の選び（10 組）

書いた人は D2 の役 X（2026-12-09）。`source-ja/whatsnew.txt` を元に、契約の en-US を意味の確かめに使って訳した。5 つの点はどれも新しく訳した（1.4.5 の K-8 の点の 1 文目「iPad と iPhone の両方をこの版にしてください。」とは ja の字が違う（「この版にすると、…出やすくなります」）ので、前の字を使い回していない）。訳についての 1 行は 1.5 の各フォルダの最後の行と 1 バイトも同じ（機械で写した）。fr-CA は fr-FR の写し（`copyOf`）。es-ES は es-MX と同じ字で、3 つ目の点の過去の形だけを ya ha llegado にした（es-MX は ya llegó。1.4.5・1.5 と同じ扱い）。pt-PT は別に書いた（passa a aparecer、noutras aplicações、a aplicação、obter、ecrã、no topo do ecrã、por vezes、estava a ser enviada、guardar、eliminar、noutro dispositivo、a 15 de fevereiro）。

**アプリの語**（各言語の引用符（GLOSSARY §1）で囲む。設定の道は囲まない）: `settings.title`（設定）・`settings.sync.header`（同期）・`settings.sync.now`（今すぐ同期）・`settings.info.header`（情報）・`settings.info.termsNotice`（規約の改定のお知らせ）・`settings.info.terms`（利用規約）・`settings.info.privacy`（プライバシーポリシー）・`event.title.edit`（予定を編集）の各言語の字（`Localizable.xcstrings` の今の字）。es-MX・es-ES はアプリの es、pt-PT はアプリの pt-BR の字（README の「X への手引き」、GLOSSARY §1 の表）。**10 のフォルダとも、8 つの字が入っていることを機械で照らした**（`whatsnew151` の APP_TERMS の 4 つを含む）。

| ja の語 | 選んだ語（どの語にそろえたか） |
| --- | --- |
| ほかの端末やほかのアプリで作ったり変えたりした予定 | 「だれが」を言わない受け身（共有のカレンダーで、ほかの人が作った予定も入る）: de Termine, die auf Ihren anderen Geräten oder in anderen Apps erstellt oder geändert wurden、fr les évènements créés ou modifiés sur vos autres appareils ou dans d’autres apps、es los eventos creados o modificados en sus otros dispositivos o en otras apps、it gli eventi creati o modificati sugli altri Suoi dispositivi o in altre app、pt-BR os eventos criados ou alterados nos seus outros dispositivos ou em outros apps、pt-PT … noutras aplicações、ko 다른 기기나 다른 앱에서 만들거나 바꾼 일정、zh-Hans 在其他设备或其他 App 中创建或更改的日程、zh-Hant 在其他裝置或其他 App 中製作或更改的行程（「作る」は 1.5 の zh-Hant の 製作） |
| 出やすくなりました（1 つ目と 5 つ目の点） | 「出る」と言い切らない形（言い過ぎの決まり）: de erscheinen jetzt eher（eher は「より起きやすい」で、「より早く」とも読める。どちらでも嘘にならない）、fr s’affichent désormais plus facilement、es ahora aparecen con más facilidad、it ora compaiono più facilmente、pt-BR agora aparecem com mais facilidade、pt-PT passam a aparecer com mais facilidade、ko 이제 … 더 쉽게 표시돼요、zh 更容易显示出来・更容易顯示出來。5 つ目の点も同じ語（de erscheinen … eher、fr s’affichent plus facilement、es aparecerán con más facilidad、it compariranno più facilmente、pt vão aparecer／passam a aparecer com mais facilidade、ko 더 쉽게 표시돼요、zh 更容易显示・更容易顯示） |
| 「カレンダー」のアプリ（Apple のアプリ） | 各言語の説明（`description.txt` の 5 行目）の字: de die App „Kalender“、fr l’app Calendrier、es la app Calendario、it l’app Calendario、pt-BR o app Calendário、pt-PT a aplicação Calendário、ko ‘캘린더’ 앱、zh-Hans “日历”App、zh-Hant 「行事曆」App |
| てがきカレンダー | en と同じく「アプリ」と呼んだ（die App・l’app・la app・l’app・o app・a aplicação・앱・App）。1.4.5・1.5 の訳と同じ |
| 開いた時、ほかのアプリから戻った時、開いている間もときどき、…予定を作ったり変えたりした後にも | 4 つを ja の順に並べた（de・fr・es・it・pt・ko）。**zh-Hans・zh-Hant だけは「開いている間もときどき」を後ろの 1 文に分けた**（打开 App 时、从其他 App 返回时，以及在 App 中创建或更改日程之后，App 都会请求…；App 打开期间也会不时请求）。「App 打开期间不时地」を並びの中に置くと副詞が浮くため。中身は同じ。「ときどき」は 1.4.5 の点の語（von Zeit zu Zeit・de temps en temps・de vez en cuando・di tanto in tanto・de vez em quando・때때로・不时・不時） |
| iOS・iPadOS に予定を取りに行くよう頼みます | GLOSSARY §11 の 3 行目（アプリの `sync.footer.events` と同じ語）: de iOS oder iPadOS bitten, die Termine abzurufen、fr demander à iOS ou iPadOS de récupérer les évènements、es pedir a iOS o iPadOS que obtenga los eventos、it chiedere a iOS o iPadOS di recuperare gli eventi、pt-BR pedir ao iOS ou ao iPadOS que busque os eventos、ko iOS나 iPadOS에 일정을 가져오도록 요청하다、zh-Hans 请求 iOS 或 iPadOS 获取日程、zh-Hant 請求 iOS 或 iPadOS 擷取行程。**pt-PT は obter**（pede ao iOS ou ao iPadOS que obtenha os eventos。§11 に pt-PT の列が無く、ポルトガルの iOS の「Obter dados」（データの取得方法）の語にそろえた）。**de は「iOS oder iPadOS」**（§11 とアプリの字。1.4.5 の店の文は iOS bzw. iPadOS だった） |
| 取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます | ja の「いつ届くか」で訳した（§1.1。en の when to fetch とは少し違う）: de ob abgerufen wird und wann die Termine ankommen, entscheidet iOS oder iPadOS、fr c’est iOS ou iPadOS qui décide s’il les récupère et quand ils arrivent、es iOS o iPadOS decide si los obtiene y cuándo llegan、it è iOS o iPadOS a decidere se recuperarli e quando arrivano、pt-BR o iOS ou o iPadOS decide se busca os eventos e quando eles chegam、pt-PT é o iOS ou o iPadOS que decide se os obtém e quando chegam、ko 가져올지 여부와 언제 도착할지는 iOS나 iPadOS가 정해요、zh 是否获取以及何时送达，由 iOS 或 iPadOS 决定・是否擷取以及何時送達，由 iOS 或 iPadOS 決定 |
| 画面の上の雲のボタン | GLOSSARY §11 の 1・2 行目（1.4.5 の店の文の語と同じ）: de die Wolken-Schaltfläche oben auf dem Bildschirm、fr le bouton en forme de nuage en haut de l’écran、es el botón de la nube en la parte superior de la pantalla、it il pulsante a forma di nuvola in alto sullo schermo、pt-BR o botão da nuvem no alto da tela、**pt-PT o botão da nuvem no topo do ecrã**（1.4.5 の pt-PT の字。§11 に pt-PT の列は無い）、ko 화면 위쪽의 구름 버튼、zh-Hans 屏幕顶部的云朵按钮、zh-Hant 螢幕頂端的雲朵按鈕。記号 ☁ は書かない（契約 §7.2） |
| 設定 › 同期 の「今すぐ同期」 | **「›」の道の形にした**（ja と en-US の 1.5.1 の字に合わせた。1.4.5 の訳は「設定の『同期』の節の『今すぐ同期』」の形、説明の訳は「>」（ASCII）の形）。道の語は囲まず、ボタンの名前だけを引用符で囲んだ（ja と同じ）: de „Jetzt synchronisieren“ unter Einstellungen › Synchronisierung、fr «&nbsp;Synchroniser maintenant&nbsp;» dans Réglages › Synchronisation、es “Sincronizar ahora” en Ajustes › Sincronización、it “Sincronizza ora” in Impostazioni › Sincronizzazione、pt “Sincronizar agora” em Ajustes › Sincronização、ko 설정 › 동기화의 ‘지금 동기화’。**zh は道の語も引用符で囲んだ**（説明の訳の “设置” > “数据” の形。囲まないと 设置 › 同步 が文に紛れるため）: zh-Hans “设置” › “同步”中的“立即同步”（› の前後に空白、説明と同じ）、zh-Hant 「設定」›「同步」中的「立即同步」（空白なし、説明と同じ） |
| 手書きの同期の様子にかかわらず | de unabhängig vom Stand der Synchronisierung der Handschrift、fr quel que soit l’état de la synchronisation de l’écriture manuscrite、es sea cual sea el estado de la sincronización de la escritura a mano、it qualunque sia lo stato della sincronizzazione della scrittura a mano、pt seja qual for o estado da sincronização da escrita à mão、ko 손글씨 동기화 상태와 관계없이、zh 无论手写内容的同步状态如何・無論手寫內容的同步狀態如何 |
| 押すたびに予定も取りに行くよう頼みます | 押すは Apple の「タップ」の語（de bei jedem Tippen、fr chaque fois que vous les touchez、es cada vez que toca、it ogni volta che tocca、pt sempre que (você) toca、ko 탭할 때마다、zh-Hans 每次轻点、zh-Hant 每次點一下）。**es・it・pt は「押すたびに、アプリが予定も頼む」の形に組み替えた**（Cada vez que toca … la app también pide obtener los eventos）。es・it・pt は主語を「ボタンと『今すぐ同期』」にすると、ボタンの名前「Sincronizar ahora・Sincronizza ora・Sincronizar agora」のすぐ後に「ahora（今）」が続くため。ja の「も」は auch・aussi・también・anche・também・도・同时 |
| （これまでは、手書きを送っている途中などには頼まないことがありました） | de (bisher geschah das manchmal nicht, etwa während Handschrift gesendet wurde)、fr (auparavant, il arrivait qu’ils ne la demandent pas, par exemple pendant l’envoi de l’écriture manuscrite)、es (antes, a veces no lo pedía, por ejemplo, mientras se enviaba la escritura a mano)、it (prima, a volte non lo chiedeva, ad esempio mentre la scrittura a mano veniva inviata)、pt-BR (antes, às vezes ele não pedia, …estava sendo enviada)、pt-PT (antes, por vezes não o pedia, …estava a ser enviada)、ko (전에는 손글씨를 보내는 중일 때 등에는 요청하지 않을 때가 있었어요)、zh（以前在发送手写内容期间等情况下，有时不会请求）・（以前在傳送手寫內容期間等情況下，有時不會請求） |
| 予定の編集の画面 | アプリの `event.title.edit` を引用符で囲んだ画面の名前（1.5 の新機能の文の「編集画面」と同じ字）: de auf dem Bildschirm „Termin bearbeiten“、fr sur l’écran «&nbsp;Modifier l’évènement&nbsp;»、es en la pantalla “Editar evento”、it nella schermata “Modifica evento”、pt-BR na tela “Editar evento”、pt-PT no ecrã “Editar evento”、ko ‘일정 편집’ 화면、zh-Hans “编辑日程”屏幕、zh-Hant 「編輯行程」畫面。en-US（契約）は The event editor で題名を言わない（§1.1） |
| 保存や削除をする前に、予定を読み直す | 保存・削除は動詞で（ボタンの名前として囲まない）。de bevor sie ihn sichert oder löscht（アプリの保存は Sichern）、fr avant de l’enregistrer ou de le supprimer、es antes de guardarlo o eliminarlo、it prima di salvarlo o eliminarlo、pt-BR antes de salvar ou apagar、**pt-PT antes de o guardar ou eliminar**（GLOSSARY §1 の pt-PT の語。アプリの pt-BR のボタンは Salvar・Apagar だが、ここは動詞）、ko 저장하거나 삭제하기 전에、zh 保存或删除之前・儲存或刪除之前。「読み直す」は liest … erneut・relit・vuelve a leer・rilegge・lê … de novo・ler novamente・다시 읽다・重新读取・重新讀取 |
| ほかの端末で消された予定は、その変化がこの端末に届いていれば、古い中身で書き戻しません | 「届いていれば」は「その変更がこの端末にもう着いていれば」の条件の形: de wenn diese Änderung bereits auf diesem Gerät angekommen ist、fr si cette modification est déjà parvenue sur cet appareil、es si ese cambio ya llegó（es-ES ya ha llegado）a este dispositivo、it se quella modifica è già arrivata su questo dispositivo、pt se essa alteração já tiver chegado a este dispositivo、ko 그 변경이 이 기기에 전달되었다면、zh 如果该更改已送达此设备・如果該變更已送達這部裝置。「書き戻す」は zurückgeschrieben・réécrit・se vuelve a escribir・riscritto・gravado de volta／volta a ser gravado・다시 쓰지 않아요・写回・寫回。「古い中身」は mit dem alten Inhalt・avec son ancien contenu・con su contenido anterior・con il contenuto precedente・com o conteúdo antigo・예전 내용으로・用旧内容・用舊內容 |
| 利用規約とプライバシーポリシー | アプリの `settings.info.terms`・`settings.info.privacy`（GLOSSARY §11 の決めたこと）: de die Nutzungsbedingungen des Dienstes und die Datenschutzerklärung（設定の行の長い字。紙の上の行の短い Nutzungsbedingungen ではない）、fr les Conditions de service et la Politique de confidentialité、es las Condiciones del servicio y la Política de privacidad、it le Condizioni del servizio e l’Informativa sulla privacy、pt os Termos de Serviço e a Política de Privacidade、ko 서비스 약관과 개인정보 처리방침、zh-Hans 服务条款和隐私政策、zh-Hant 服務條款和隱私權政策。**pt-PT もアプリの pt-BR の字**（Termos de Serviço・Política de Privacidade。pt-PT の説明の最後の行は Termos do serviço・Política de privacidade だが、設定の行とお知らせのシートに出る字にそろえた。1.2.x の pt-PT の点も同じ扱い） |
| 改定します | GLOSSARY §11 の 5 行目（アプリの紙の上の行と同じ動詞）: de ändern sich、fr changent、es・it cambian・cambiano、pt mudam、ko 개정돼요、zh 将于…修订・將於…修訂。決まった日のことなので現在形（en の will change と同じ意味。§11 の決めたこと） |
| 2027年2月15日 | 各言語の DateFormatter の `.long` の字（アプリの `TermsNotice.dateText` と同じ。Foundation で確かめた）に、その言語の日の前置詞: de Am 15. Februar 2027、fr le 15 février 2027、es el 15 de febrero de 2027、it il 15 febbraio 2027、pt-BR em 15 de fevereiro de 2027、**pt-PT a 15 de fevereiro de 2027**（ポルトガルの日付の前置詞）、ko 2027년 2월 15일에、zh-Hans 将于 2027年2月15日修订、zh-Hant 將於 2027年2月15日修訂（日付の前の空白はアプリの紙の上の行の `将于 %@` と同じ。日付の中は空白なし） |
| お知らせは、設定 › 情報 の「規約の改定のお知らせ」と、サポートページにあります | 「お知らせ」は de den Hinweis、fr l’annonce、es el aviso、it l’avviso、pt o aviso、ko 안내、zh 通知。道は 2 つ目の点と同じ形で、行の名前だけ囲んだ: de unter Einstellungen › Info bei „Änderungen der Bedingungen“、fr dans Réglages › Informations, sous «&nbsp;Modification des conditions&nbsp;»、es en “Cambios en las condiciones”, en Ajustes › Información、it in Impostazioni › Informazioni, alla voce “Modifiche alle condizioni”、pt em “Alterações nos termos”, em Ajustes › Sobre、ko 설정 › 정보의 ‘약관 개정 안내’、zh-Hans “设置” › “关于”中的“条款修订通知”、zh-Hant 「設定」›「關於」中的「條款修訂通知」。**サポートページ**はアプリの `settings.info.support` の語に「ページ」を足した小文字の語（en の the support page と同じく囲まない）: de die Support-Seite、fr la page d’assistance、es la página de soporte、it la pagina di supporto、pt a página de suporte、ko 지원 페이지、zh-Hans 支持页面、zh-Hant 支援頁面（前の店の文に「サポートページ」の訳は無かった） |
| iPad と iPhone の両方をこの版にすると、どちらの端末でも予定が出やすくなります（K-8 の文の 1.5.1 の形） | ja の「〜すると」の条件の形で訳した（en-US（契約）は Update both … so events show up … の命令の形）: de Wenn Sie sowohl Ihr iPad als auch Ihr iPhone auf diese Version aktualisieren, …、fr Si vous mettez à jour à la fois votre iPad et votre iPhone vers cette version, …、es Si actualiza a esta versión tanto el iPad como el iPhone, …、it Se aggiorna a questa versione sia l’iPad sia l’iPhone, …、pt-BR Se você atualizar tanto o iPad quanto o iPhone para esta versão, …、pt-PT Se atualizar tanto o iPad como o iPhone para esta versão, …、ko iPad와 iPhone을 모두 이 버전으로 업데이트하면 …、zh 将 iPad 和 iPhone 都更新到此版本后，…・將 iPad 和 iPhone 都更新到此版本後，…（「両方を…して」の語は 1.4.5 の K-8 の点の各言語の字）。「どちらの端末でも」は auf beiden Geräten・sur les deux appareils・en ambos dispositivos・su entrambi i dispositivi・nos dois dispositivos・두 기기 모두에서・两台设备上・兩部裝置上 |
| 手書きのデータは変わりません | 1.5 の 8 つ目の点の各言語の字のまま（de Ihre Handschriftdaten ändern sich nicht、fr Vos données d’écriture manuscrite ne changent pas、es Los datos de su escritura a mano no cambian、it I dati della scrittura a mano non cambiano、pt Os dados da sua escrita à mão não mudam、ko 손글씨 데이터는 바뀌지 않아요、zh 手写内容的数据不会改变・手寫內容的資料不會改變） |

- **zh の括弧**: ja と同じく全角の（）。ko は 1.4.5・1.5 と同じく半角の ( ) を語にすき間なく付けた。
- **fr の空白**: 引用符 « » の内側は、1.4.5・1.5 の点と同じく改行しない空白（U+00A0。上の表の `&nbsp;`）。「:」「;」は使っていない。
- **「›」**（U+203A）は ja・en-US と同じ字。Emoji=Yes ではなく、1.4.5 の新機能の文で Connect に通った（契約 §7.2）。
- **書かなかったこと**: 秒・回数（「ときどき」「押すたびに」だけ）、Google の名前、☁ などの記号（契約 §7.2）。「（日本時間）」は ja に無いので訳にも足していない（§1.1 の表の 4）。

### 1.3 字数（上限 4,000 字）

数え方は L-9（`tools/l10n/lint.py` の `store_text`）と同じで、ファイルの末尾の改行 1 つを除いた字の数。機械で数えた（2026-12-09、X）。「1.5」は 1.5 の字（この commit の前の各フォルダの字。1352e95）。

| ロケール | 字 | バイト（`wc -c`） | 点 | 1.5 の字 |
| --- | ---: | ---: | ---: | ---: |
| ja | 509 | 1,426 | 5 | 615 |
| source-ja | 554 | 1,549 | 5 | 660 |
| en-US（en-GB・en-AU・en-CA も） | 1,182 | 1,201 | 5 | 1,846 |
| zh-Hans | 465 | 1,200 | 5 | 581 |
| zh-Hant | 465 | 1,208 | 5 | 587 |
| ko | 611 | 1,428 | 5 | 859 |
| fr-FR（fr-CA も） | 1,637 | 1,775 | 5 | 2,315 |
| de-DE | 1,582 | 1,637 | 5 | 2,299 |
| it | 1,471 | 1,528 | 5 | 2,093 |
| pt-BR | 1,412 | 1,478 | 5 | 2,046 |
| pt-PT | 1,440 | 1,516 | 5 | 2,044 |
| es-MX | 1,433 | 1,479 | 5 | 2,118 |
| es-ES | 1,439 | 1,484 | 5 | 2,123 |

- どれも 4,000 字より下（いちばん長い fr-FR でも 2,363 字残る）。「点」は行頭が「・」（ja・source-ja）か「• 」（ほか）の行の数で、どれも 5（契約 §7.2 の 5 点）。
- プロモーションテキスト・説明・キーワード・サブタイトル・名前・URL は替えていない（1.5.1 は新機能の文と審査メモだけ。`whatsnew151` の UNCHANGED_FILES）。

## 2. 審査メモ（契約 §7.3）と SUPPORT（§7.4）

この文書の commit には無い。D2 の役 W が `docs/store/review-note.txt`（L-9 は 4,000 バイトまで、最後の改行を除く）と `docs/SUPPORT.md`・`docs/SUPPORT.en.md` を書いた（同じ枝の 3afdad2）。字の選びは W かリードがここ（§2 の下）に書き足す。審査メモは Google の名前を書いてよい（審査の人への説明。店の文ではない）。

## 3. 確かめたことと、まだのこと

**確かめたこと**（2026-12-09 20 時台、X。どれも手元だけで、ネットにつながない）:

- `tools/l10n/lint.py . --only L-9`: 「L-9: ok: 12 locales, the URLs on the English side」（終わりの値 0）。
- 13 のファイルとも点は 5 つ、ja 以外は「5 つの点 → 空の行 → 訳についての 1 行」で、その 1 行は 1.5 と 1 字も同じ（機械で照らした）。
- Unicode の Emoji=Yes の字（scratchpad の `asc151/emoji-data-16.0.txt` の表。`whatsnew151` が読む表と同じ）: ASCII の数字（日付の 0・1・2・5・7）のほかは 0。U+1F000 から上・異体字セレクタ・幅の無い字・BOM・制御文字・↶ も 0。Google の名前・秒・回数の字も 0。
- アプリの語: 10 の訳のフォルダとも、§1.2 の 8 つの字（その言語のアプリの `Localizable.xcstrings` の字）が入っている。ja・source-ja・en-US は、`event.title.edit` のほか 7 つが入っている（契約の字が画面の題名を言わないため）。
- scratchpad の `asc151/whatsnew151.py` の検査（`consistency`）を、手元だけの立て役で回した: `show` は `base151.R15` などが T0' まで空なので止まる（「the values only 1.5's release gives」）。そこで、道具のファイルは替えずに、1 回の実行の中だけ `R15`・`R15_R` を 1.5 の字を持つ `r151-w-all` 1352e95 に、`WEB_LIVE15` を空でない仮の値にして `consistency(root, None)` を呼んだ（`--approved` なし＝承認の照らしと `git ls-remote` をしない）。1 回目（20:2x、W の commit の前）は、新機能の文・説明・宣伝文・キーワード・サブタイトル・URL・名前・`locales.json`・Connect が拒む字・アプリの語・審査メモは問題 0 で、残った問題は SUPPORT の 4 つ（`1.5.1 から` の印が無い・1.5 の字のまま。§2 の W の分）だけ。2 回目（20:35 ごろ、W の 3afdad2 の上にこの commit の字を置いた木）は **AGREE**（問題 0）。

**まだのこと**:

- 元を見ない逆翻訳（役 R）と判定（[REVIEW.md](../i18n/REVIEW.md) §26）。とくに見てほしい所: (a) de の eher（「より起きやすく」と「より早く」の両方に読める）、(b) es・it・pt の 2 つ目の点の組み替え（主語をアプリにした）、(c) zh の 1 つ目の点の並び（「開いている間もときどき」を後ろの文に分けた）、(d) pt-PT の obter と a 15 de fevereiro、(e) 訳が ja の「いつ届くか」に従い、en-US（契約）の when to fetch と少し違うこと、(f) 3 つ目の点で訳だけが画面の題名を引用符で言うこと、(g) 店の文に「（日本時間）」が無いこと（契約の字。日本より西の国では施行がその国の 2 月 14 日に始まる。アプリの行とシートには書いてある）。
- 母語の人の確認は無い（GLOSSARY の「正直に書くこと」）。
- Connect に入れる前の道具の検査（`whatsnew151 show <root> --approved <承認の commit>`、`enter151.py plan`）は、T0'（1.5 の公開の値が入った後）と本人の言葉の後（契約 §8.1・§8.4）。
