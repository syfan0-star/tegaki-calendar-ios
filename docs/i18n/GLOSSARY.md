# 用語集（1.2「世界対応」）

アプリ・ストアの文の語を、言語ごとに 1 つに決めた表です（[M7B_CONTRACT.md](../M7B_CONTRACT.md) §6.1・§6.2、書いた人は X）。英語は契約が決めた語です。1.4.1 で足した語（等倍・利き手・ツールバーを動かす）は §5 です（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md) §8.1・§8.2。等倍の語は §16.9 で直し、「動かす」ボタンの名前は §17.3 で足した）。1.4.2 で足した語（ペンの色の名前 4 つ・色の板・メモ欄の紙）は §6 です（[R1_4_2_CONTRACT.md](../R1_4_2_CONTRACT.md) §8.1・§8.2）。1.4.2 では §2 の「指でも書く」の de・es・pt-BR と en も短くしました（§4 の「指でも書く」）。1.4.3 で足した語（月と年の横つなぎ・下のメモ欄でまたぐ・月の札と年の札・等倍のボタンの見た目）は §7 です（[R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md) §13.2）。1.4.3 では §5 の等倍の定義を「日・週・月・年とも 1 ページの幅が画面の幅にちょうど合う大きさ」に直しました（語は替えていない）。1.4.4 で足した語（マス・行・行が広がる・はみ出して書く・重なる・割れて見える・ずれて見える・31 日の行・紙の端）は §8 です（[R1_4_4_CONTRACT.md](../R1_4_4_CONTRACT.md) §7.2〜§7.4。アプリの字は替えない版なので、店と Web の文だけの語）。1.5 で足した語（長押し・持ち上げる・つまみ・複製・取り消す・この回だけ・変更できない予定・ここに予定を作る・読み上げの操作）と、アプリの新しい 18 キーの訳は §9 です（[R1_5_CONTRACT.md](../R1_5_CONTRACT.md) §7.1・§7.3）。1.4.5 で足した語（iOS の低電力モードと省データモードの名前）は §10 です（[R1_4_5_CONTRACT.md](../R1_4_5_CONTRACT.md) §7.2。1.4.5 は 1.5 より先に出ましたが、§9 は 1.5 の番号なので、1.4.5 の main では §9 を空けていました）。1.5.1 で足した語（雲のボタン・日本時間・規約の改定のお知らせ・改定後の・この機能のある版）と、アプリの新しい 9 キーの訳は §11 です（[R1_5_1_CONTRACT.md](../R1_5_1_CONTRACT.md) §7.1）。1.6 で足した語（繰り返し・終わり・カスタム・1 回だけ変えた回・1 回だけ消した回・前の回と後の回・最初の回）と、アプリの新しい 26 キーの訳は §12 です（[R1_6_CONTRACT.md](../R1_6_CONTRACT.md) §7.1）。1.8 で足した語（カード・余白・終日の欄・書類・目次・いまここ・元のページ）と、カードのキーの訳は §14 です（[R1_8_CONTRACT.md](../R1_8_CONTRACT.md) §7.1。§13 は 1.7 の語のために空けてあります）。

**正直に書くこと**: 訳は Claude が書き、別の Claude が日本語の元を見ずに訳し戻して照らします（`REVIEW.md`）。**各言語を母語とする人の確認はありません。** 本人は日本語しか読めません。誤りはサポートのメールで受け、次の版で直します（§6.1 の 8）。

## 1. 書き方

| 言語 | 丁寧さ（§6.1 の 1） | 読み手と書き方（§6.1 の 9、§11.2） | 引用符 |
| --- | --- | --- | --- |
| en | 普通の丁寧さ | 英語の店頭すべて。米国のつづり | “ ” |
| zh-Hans | 你（您は使わない） | 中国本土・シンガポール | “ ” |
| zh-Hant | 你（您は使わない） | 台湾の語を主に。香港・マカオも読む | 「 」 |
| ko | 해요체 | 韓国 | ‘ ’ |
| fr | vous | **フランスの書き方**（évènement は Apple のつづり）。記号の前に改行しない空白（U+00A0）。ベルギー・ルクセンブルク・スイス・カナダ・アフリカの 3 か国も読む | « » |
| de | Sie | **標準のドイツ語（ß を使う）**。ドイツ・オーストリアの既定で、スイスとルクセンブルクも読む | „ “ |
| es | usted | **画面は 1 つでスペインと中南米が読む**。中南米だけの語を使わない（celular・computadora など。§6.1 の 9）。「Agregar」は iOS の中南米の画面の名前を添えるときだけ | “ ” |
| it | Lei（Le・Suo は大文字） | 標準のイタリア語。スイスも読む | “ ” |
| pt-BR | você | ブラジル。**画面は pt-PT の端末にもこの文が出る**（0-2） | “ ” |

ストアの文だけの 2 つ（画面の言語は上の es・pt-BR）:

| ロケール | 書き方 | アプリの画面の名前 |
| --- | --- | --- |
| **es-ES** | es-MX から直した。スペインの語（añadir、iOS の Ajustes、sitio）。usted | アプリの es の語のまま（Ajustes・Días festivos・Exportar escritura a mano） |
| **pt-PT** | pt-BR の写しにせず別に書いた（ecrã、ficheiro、aplicação、programador、eliminar、guardar、“à segunda-feira”）。iOS は Definições | アプリの **pt-BR の語のまま**（Ajustes・Feriados・Exportar escrita à mão）。そう表示されるため。説明の 1 点に「画面はブラジルのポルトガル語」と書いた（§11.2） |
| fr-CA | fr-FR と同じ文 | — |

en-GB・en-AU・en-CA は en-US と同じ文です。

## 2. アプリ自身の言葉

| 日本語 | en（契約） | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 手帳 | planner | 手帐 | 手帳 | 플래너 | agenda | Planer | agenda | agenda | agenda |
| 紙 | paper | 纸 | 紙 | 종이 | papier | Papier | papel | carta | papel |
| 日のページ | day page | 日页面 | 日頁面 | 일 페이지 | page du jour | Tagesseite | página del día | pagina del giorno | página do dia |
| 週のページ | week page | 周页面 | 週頁面 | 주 페이지 | page de la semaine | Wochenseite | página de la semana | pagina della settimana | página da semana |
| 月のページ | month page | 月页面 | 月頁面 | 월 페이지 | page du mois | Monatsseite | página del mes | pagina del mese | página do mês |
| 年のページ | year page | 年页面 | 年頁面 | 연 페이지 | page de l’année | Jahresseite | página del año | pagina dell’anno | página do ano |
| 指でも書く（1.4.2 で de・es・pt-BR・en を短くした。§4） | Use Finger（1.4.1 までは契約の語 Draw with Finger） | 用手指书写 | 用手指書寫 | 손가락으로 쓰기 | Écrire au doigt | Fingereingabe | Usar el dedo | Scrivi con il dito | Usar o dedo |
| メモ | Notes | 备忘 | 備忘 | 메모 | Notes | Notizen | Notas | Note | Notas |
| 自由メモ | Free Notes | 自由备忘 | 自由備忘 | 자유 메모 | Notes libres | Freie Notizen | Notas libres | Note libere | Notas livres |
| 閲覧専用 | View Only | 仅查看 | 僅檢視 | 보기 전용 | Lecture seule | Nur ansehen | Solo lectura | Sola lettura | Somente leitura |
| 予定（文の中） | event | 日程 | 行程 | 일정 | évènement | Termin | evento | evento | evento |
| ペン（文の中） | pen | 钢笔 | 鋼筆 | 펜 | stylo | Stift | pluma | penna | caneta |
| マーカー（文の中） | marker | 马克笔 | 麥克筆 | 마커 | feutre | Marker | marcador | marker | marcador |
| 消しゴム（文の中） | eraser | 橡皮擦 | 橡皮擦 | 지우개 | gomme | Radierer | goma | gomma | borracha |
| 投げなわ（文の中） | lasso | 套索 | 套索 | 올가미 | lasso | Lasso | lazo | lazo | laço |
| 元に戻す | Undo | 撤销 | 還原 | 실행 취소 | Annuler | Widerrufen | Deshacer | Annulla | Desfazer |
| やり直す | Redo | 重做 | 重做 | 실행 복귀 | Rétablir | Wiederholen | Rehacer | Ripeti | Refazer |
| 太さ | Width | 粗细 | 粗細 | 굵기 | Épaisseur | Stärke | Grosor | Spessore | Espessura |
| 終日 | All-day | 全天 | 整天 | 종일（予定のシートは 하루 종일） | Journée entière | Ganztägig | Todo el día | Tutto il giorno | Dia inteiro |
| 祝日 | Holidays | 节假日 | 假日 | 공휴일 | Jours fériés | Feiertage | Días festivos | Festività | Feriados |
| （推定） | (est.) | （推算） | （推估） | (추정) | (estimé) | (geschätzt) | (estimado) | (stima) | (estimado) |
| 振替の休み | Day off | 休息日 | 休息日 | 쉬는 날 | Jour de repos | Freier Tag | Día libre | Giorno libero | Dia de folga |
| 振替出勤日（店の文と SUPPORT の語。アプリは字を出さず、色を通常の日の色にするだけ。1.4.3 の新機能の文から。pt-PT・es-ES も同じ字） | substitute working days | 调休上班日 | 補班日 | 대체 근무일 | jours de travail de rattrapage | Ersatzarbeitstage | días laborables de recuperación | giorni lavorativi di recupero | dias de trabalho de compensação |
| 同期 | Sync | 同步 | 同步 | 동기화 | Synchronisation | Synchronisierung | Sincronización | Sincronizzazione | Sincronização |
| この端末 | this device | 此设备 | 這部裝置 | 이 기기 | cet appareil | dieses Gerät | este dispositivo | questo dispositivo | este dispositivo |
| 手書き | handwriting | 手写内容 | 手寫內容 | 손글씨 | écriture manuscrite | Handschrift | escritura a mano | scrittura a mano | escrita à mão |
| 線（本） | stroke(s) | 条线 | 條線 | 선 ○개 | trait(s) | Strich/Striche | trazo(s) | tratto/tratti | traço(s) |
| 手書きを書き出す | Export Handwriting | 导出手写内容 | 匯出手寫內容 | 손글씨 내보내기 | Exporter l’écriture manuscrite | Handschrift exportieren | Exportar escritura a mano | Esporta scrittura a mano | Exportar escrita à mão |
| Web 版の手書きを取り込む | Import from the Web Version | 导入网页版手写内容 | 匯入網頁版手寫內容 | 웹 버전 손글씨 가져오기 | Importer depuis la version web | Aus der Web-Version importieren | Importar de la versión web | Importa dalla versione web | Importar da versão web |
| このページを PDF | This Page as PDF | 此页面的 PDF | 此頁面的 PDF | 이 페이지를 PDF로 | Cette page en PDF | Diese Seite als PDF | Esta página en PDF | Questa pagina in PDF | Esta página em PDF |
| データ（節） | Data | 数据 | 資料 | 데이터 | Données | Daten | Datos | Dati | Dados |
| 購読する | Subscribe | 订阅 | 訂閱 | 구독 | S’abonner | Abonnieren | Suscribirse | Abbonarsi | Assinar |
| 無料試用 | free trial | 免费试用 | 免費試用 | 무료 체험 | essai gratuit | kostenlose Testphase | prueba gratuita | prova gratuita | teste grátis |
| 月額 | Monthly | 按月 | 月繳 | 월간 | Mensuel | Monatlich | Mensual | Mensile | Mensal |
| 年額 | Yearly | 按年 | 年繳 | 연간 | Annuel | Jährlich | Anual | Annuale | Anual |
| 解約 | cancel | 取消 | 取消 | 해지 | résilier | kündigen | cancelar | disdire | cancelar |
| 猶予の期間 | grace period | 宽限期 | 寬限期 | 유예 기간 | délai de grâce | Nachfrist | periodo de gracia | periodo di tolleranza | período de carência |
| 表示する祝日 | Holidays to Show | 显示的节假日 | 顯示的假日 | 표시할 공휴일 | Jours fériés à afficher | Angezeigte Feiertage | Días festivos que se muestran | Festività da mostrare | Feriados exibidos |
| 週の始まり（画面の名前） | Week Starts On | 一周的第一天 | 一週的第一天 | 한 주의 첫째 날 | Premier jour de la semaine | Erster Tag der Woche | Primer día de la semana | Primo giorno della settimana | Primeiro dia da semana |
| もう一方の週の始まり（文の中） | the other week start | 另一种一周的第一天 | 另一種一週的第一天 | 다른 한 주의 첫째 날 | l’autre premier jour | anderer Wochenstart | el otro primer día | l’altro primo giorno | o outro primeiro dia |
| 月曜 / 日曜 | Monday / Sunday | 周一 / 周日 | 週一 / 週日 | 월요일 / 일요일 | Lundi / Dimanche | Montag / Sonntag | Lunes / Domingo | Lunedì / Domenica | Segunda-feira / Domingo |
| 前後の月の日のマス | cells for days of the previous or next month | 前后月份日期格子 | 前後月份日期格子 | 앞뒤 달의 날짜 칸 | cases des jours du mois précédent ou suivant | Felder für Tage des vorherigen oder nächsten Monats | casillas de días del mes anterior o siguiente | caselle dei giorni del mese precedente o successivo | células de dias do mês anterior ou seguinte |
| 2 本の指を広げる（拡大）・つまむ（縮小） | Spread two fingers to zoom in, pinch to zoom out | 双指张开可放大，双指捏合可缩小 | 兩指張開可放大，兩指捏合可縮小 | 두 손가락을 벌리면 확대, 오므리면 축소 | Écartez deux doigts pour zoomer, pincez pour dézoomer | Zwei Finger spreizen zum Vergrößern, zusammenziehen zum Verkleinern | Separe dos dedos para ampliar y júntelos para reducir | Allarghi due dita per ingrandire, le avvicini per rimpicciolire | Afaste dois dedos para ampliar e aproxime-os para reduzir |
| てがきカレンダー（ホーム画面） | Tegaki | Tegaki | Tegaki | Tegaki | Tegaki | Tegaki | Tegaki | Tegaki | Tegaki |

週の始まりの画面の名前は、iOS の「言語と地域」の同じ項目の語（Apple の記事の語）にそろえました。英語だけは契約の “Week Starts On” です。トーストは 3 行に入れるので、文の中では短い語を使います（de の Wochenstart など）。

`settings.data.importFooter` の「手書きを書き出す（iPad アプリ用）」は、どの言語でも日本語のまま括弧の中に置き、後ろにその言語の説明を添えました（Web 版は日本語だけ。§6.2、`allowJapanese`）。

## 3. iOS の画面の名前（§6.1 の 4）

Apple のサポート記事の各言語版を 2026-11-05 に読んだ語です（公開のページを読むだけ。ログインしていない）。**同じ言語でも国で違うので、es-ES・es-MX、pt-BR・pt-PT は別々に確かめました。**

| 日本語の名前 | en-US | fr-FR | de-DE | it-IT | es-ES | es-MX | pt-BR | pt-PT | zh-CN | zh-TW | ko-KR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 「設定」アプリ | Settings | Réglages | Einstellungen | Impostazioni | Ajustes | Configuración | Ajustes | Definições | 设置 | 設定 | 설정 |
| 自分の名前（Apple Account の行） | your name | votre nom | deinen Namen | il tuo nome | tu nombre | tu nombre | seu nome | seu nome | 你的姓名 | 你的姓名 | 사용자의 이름 |
| Apple Account | Apple Account | compte Apple | Apple Account | Apple Account | Cuenta de Apple | cuenta de Apple | Conta Apple | conta Apple | Apple 账户 | Apple 帳號 | Apple 계정 |
| サブスクリプション | Subscriptions | Abonnements | Abonnements | Abbonamenti | Suscripciones | Suscripciones | Assinaturas | Assinaturas | 订阅 | 訂閱項目 | 구독 |
| お支払いと配送先 | Payment & Shipping | Paiement et livraison | Zahlung & Versand | Pagamento e spedizione | Pago y envío | Pago y Envío | Pagamento e Entrega | Pagamento e envio | 付款与配送 | 付款與寄送 | 결제 및 배송 |
| 一般 | General | Général | Allgemein | Generali | General | General | Geral | Geral | 通用 | 一般 | 일반 |
| 言語と地域 | Language & Region | Langue et région | Sprache & Region | Lingua e zona | Idioma y región | Idioma y región | Idioma e Região | Idioma e região | 语言与地区 | 語言與地區 | 언어 및 지역 |
| 言語を追加 | Add Language | Ajouter une langue | Sprache hinzufügen | Aggiungi lingua | Añadir idioma | Agregar idioma | Adicionar Idioma | Adicionar idioma | 添加语言 | 加入語言 | 언어 추가 |
| 週の始まり（地域の項目） | First day of the week | Premier jour de la semaine | Erster Tag der Woche | Primo giorno della settimana | Primer día de la semana | Primer día de la semana | Primeiro dia da semana | Primeiro dia da semana | 一周的第一天 | 一週的第一天 | 한 주의 첫째 날 |
| アプリ（設定の項目） | Apps | Apps | Apps | App | Apps | Apps | Apps | Aplicações | App | App | 앱 |
| カレンダー | Calendar | Calendrier | Kalender | Calendario | Calendario | Calendario | Calendário | Calendário | 日历 | 行事曆 | 캘린더 |
| カレンダーアカウント | Calendar Accounts | Comptes Calendrier | Kalender-Accounts | Account Calendario | Cuentas de Calendario | Cuentas de Calendario | Contas de Calendário | Contas de calendário | 日历账户 | 行事曆帳號 | 캘린더 계정 |
| アカウントを追加 | Add Account | Ajouter un compte | Account hinzufügen | Aggiungi account | Añadir cuenta | Agregar cuenta | Adicionar Conta | Adicionar conta | 添加账户 | 加入帳號 | 계정 추가 |
| データの取得方法 | Fetch New Data | Nouvelles données | Datenabgleich | Scarica nuovi dati | Obtener datos | Obtener datos | Obter Novos Dados | Obter dados | 抓取新数据 | 擷取新資料 | 데이터 업데이트 |
| スクリブル | Scribble | Griffonner | Kritzeln | Scrivi a mano | Escribir a mano | Escribir a mano | Escrever à Mão | Escrever à mão | 随手写 | 隨手寫 | 손글씨 입력 |
| ダブルタップ（Apple Pencil の項目） | Double Tap | Toucher deux fois | Doppeltippen | Doppio tocco | Doble toque | Tocar dos veces | Toque Duplo | Dois toques | 轻点两下 | 點兩下 | 두 번 탭 |
| スクイーズ（Apple Pencil の項目） | Squeeze | Pincement | Drücken | Pressione | Gesto de apretar | Apretar | Apertar | Apertar | 轻捏 | 擠壓 | 스퀴즈 |
| フルアクセス（記事の文の語。下の注） | full access | accéder complètement | vollen Zugriff | accesso totale | pleno acceso | acceso completo | acesso total | acesso pleno | 完全访问 | 完整權限 | 전체 접근 권한 |

読んだ記事（`<loc>` は `en-us`・`fr-fr`・`de-de`・`it-it`・`es-es`・`es-mx`・`pt-br`・`pt-pt`・`zh-cn`・`zh-tw`・`ko-kr`）:

| 語 | URL |
| --- | --- |
| 解約の道（サブスクリプション） | `https://support.apple.com/<loc>/118428` |
| お支払いと配送先 | `https://support.apple.com/<loc>/118293` |
| 言語を追加（端末の言語） | `https://support.apple.com/<loc>/109358` |
| 一般・言語と地域・週の始まり | `https://support.apple.com/<loc>/guide/iphone/iphce20717a3/ios` |
| カレンダーアカウント・アカウントを追加 | `https://support.apple.com/<loc>/guide/iphone/ipha0d932e96/ios` |
| データの取得方法 | `https://support.apple.com/<loc>/guide/iphone/iphc37be2016/ios` |
| スクリブル | `https://support.apple.com/<loc>/guide/ipad/ipad355ab2a7/ipados` |
| ダブルタップ・スクイーズ | `https://support.apple.com/<loc>/guide/ipad/ipadc55b6c7a/ipados` |
| フルアクセス（Mac の記事） | `https://support.apple.com/<loc>/guide/mac-help/mh43710/mac` |

### 決めたこと

- **解約の道は「設定 > 自分の名前 > サブスクリプション」にしました。** 日本語の文は「Apple Account」ですが、Apple の 9 言語の記事の手順はどれも「設定で自分の名前を押す」です。この書き方なら iOS・iPadOS 17（Apple ID の時代）でも同じ道になるので、Apple ID を書き分ける文が要りません（英語の TERMS.en も同じ書き方）。`REVIEW.md` では △ になります。
- **アプリの es の画面の「設定」アプリは「Ajustes (Configuración)」と両方書きました。** スペインの iOS は Ajustes、中南米の iOS は Configuración で、es の画面は 1 つです。アプリ自身の設定の題名は Ajustes です。ストアの es-ES は Ajustes だけ、es-MX は iOS の話が Configuración、アプリの話が Ajustes です。
- **pt-PT は iOS の話が Definições、アプリの話が Ajustes です**（アプリの画面はブラジルのポルトガル語なので）。
- **de のアカウントは Account です**（Konto と混ぜません。iOS の Kalender-Accounts と `settings.sync.newAccount` にそろえました）。
- **de の「州・地域」の画面の語は Regionen です。** Bundesland はドイツとオーストリアの語で、米国の州などは Bundesstaat なので、国を問わない語にしました。ストアの文は例を挙げるので Bundesland と Bundesstaat を両方書いています。

### 確かめられなかった語（TestFlight でリードが見る）

- **「言語」「優先する言語」**: アプリごとの言語の項目は Apple の記事に見つかりませんでした。次の語は iOS の普段の語から書いたもので、確かめていません: en Language / Preferred Language、fr Langue / Langue préférée、de Sprache / Bevorzugte Sprache、it Lingua / Lingua preferita、es Idioma / Idioma preferido、pt-BR Idioma / Idioma Preferido、pt-PT Idioma / Idioma preferido、zh-Hans 语言 / 首选语言、zh-Hant 語言 / 偏好的語言、ko 언어 / 선호하는 언어。§2.1 のとおり、道そのものをリードが TestFlight で確かめるときに語も見てください。
- **「15 分ごと」**: 選択肢の語は記事にありませんでした。en Every 15 Minutes、fr Toutes les 15 minutes、de Alle 15 Minuten、it Ogni 15 minuti、es Cada 15 minutos、pt-BR A Cada 15 Minutos、zh-Hans 每 15 分钟、zh-Hant 每 15 分鐘、ko 15분마다 は確かめていません。
- **「フルアクセス」**: iOS の画面の字は iPhone の記事に無く、上の表は Mac の記事の文の中の語です。アプリの字は iOS の普段の語から次にしました: fr accès complet、de Voller Zugriff、it accesso completo、es acceso total、pt-BR Acesso Total、zh-Hans 完全访问、zh-Hant 完整取用權限、ko 전체 접근。iOS の表記と違っても、文は「すべてのカレンダーへのアクセスを許す」の意味で読めます。
- **iOS・iPadOS 17 の「カレンダー > アカウント」**: 今の記事に 17 の道はありません。各言語の Accounts にあたる普段の語です。

## 4. 幅を測った語（F-5〜F-7、F-12〜F-16）

幅はこの Mac の Mac Catalyst の UIFont で 2026-11-05 に測りました（単位 pt）。Catalyst の字は同じ大きさの AppKit より約 4% 広く、契約の数字（AppKit で測った値）より大きく出ます。本当の判定は CI-0 のシミュレータの `ToolbarFitTests`・`PaperFitTests`・`WeekStartChoiceTests` です。

### ツールバーの名前（10 pt。38 以内を先に選ぶ。47.5 まで。F-12）

| キー | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ペン | Pen 18.8 | 钢笔 18.5 | 鋼筆 18.5 | 펜 8.7 | Stylo 25.7 | Stift 21.5 | Pluma 30.7 | Penna 30.9 | Caneta 35.5 |
| マーカー | Marker 34.9 | 马克笔 27.7 | 麥克筆 27.7 | 마커 17.3 | Feutre 32.4 | Marker 34.9 | Marcar 35.0 | Marker 34.9 | Marcar 35.0 |
| 消しゴム | Eraser 32.2 | 橡皮擦 27.7 | 橡皮擦 27.7 | 지우개 26.0 | Gomme 38.3 | Radierer 42.5 | Goma 29.0 | Gomma 38.1 | Borracha 45.6 |
| 投げなわ | Lasso 29.3 | 套索 18.5 | 套索 18.5 | 올가미 26.0 | Lasso 29.3 | Lasso 29.3 | Lazo 23.8 | Lazo 23.8 | Laço 24.1 |
| 予定 | Event 28.2 | 日程 18.5 | 行程 18.5 | 일정 17.3 | RDV 21.4 | Termin 34.2 | Evento 34.4 | Evento 34.4 | Evento 34.4 |
| しまう | Hide 23.2 | 收起 18.5 | 收起 18.5 | 숨기기 26.0 | Réduire 38.5 | Ablegen 41.3 | Ocultar 37.2 | Riduci 31.2 | Ocultar 37.2 |
| 動かす（1.4.1。下の注） | Move 25.9 | 移动 19.3 | 移動 18.7 | 옮기기 26.0 | Déplacer 43.2 | Bewegen 44.0 | Mover 29.8 | Sposta 33.4 | Mover 29.8 |
| 細 | Thin 22.0 | 细 9.2 | 細 9.2 | 가늘게 26.0 | Fin 15.1 | Dünn 26.2 | Fino 21.4 | Sottile 32.8 | Fino 21.4 |
| 中 | Medium 39.8 | 中 9.2 | 中 9.2 | 보통 17.3 | Moyen 33.0 | Mittel 28.8 | Medio 30.8 | Medio 30.8 | Médio 30.8 |
| 太 | Thick 27.5 | 粗 9.2 | 粗 9.2 | 굵게 17.3 | Épais 27.1 | Dick 22.2 | Grueso 36.1 | Spesso 36.6 | Grosso 35.5 |

言い換えの理由:

- **fr 予定 = RDV**: Évènement は 10 pt で 53 pt あり、上限 47.5 に入りません。RDV（rendez-vous）はフランス語の手帳で普通の略です。文の中は évènement です。
- **fr マーカー = Feutre**、**it マーカー = Marker**: Marqueur・Surligneur・Marcatore・Pennarello は 38 を超えるか上限に近いので。
- **es・pt-BR マーカー = Marcar**: Marcador は 47.8 pt で上限を超えます。動詞ですが、文の中の marcador と同じ語の仲間です。文の中は marcador です。
- **es ペン = Pluma**、**es 消しゴム = Goma**: Apple のスペインとメキシコの記事が両方 pluma です。消しゴムは Apple のスペインが goma、メキシコが borrador で、borrador はスペインでは「下書き」の意味が強いので goma にしました（メキシコでも goma は通じます）。
- **de しまう = Ablegen**: Ausblenden 56.6・Einklappen 52.7・Verbergen 50.0 は上限を超えます。読み上げは「Werkzeugleiste ausblenden」です。
- **fr・it しまう = Réduire・Riduci**: Masquer・Nascondi は 38 を超えます。
- **動かす（1.4.1、`toolbar.move.title`）の幅はシミュレータの値です**（CI の run 45019147085 の `PaletteMoveButtonTests.testTheNameFitsTheFaceInEveryLanguage` のログ。ja の 動かす は 28.1）。ほかの行の Catalyst の値ではありません（この Mac の AppKit で 2026-11-22 に測ると、欧文の語はシミュレータと同じ値でした）。fr と de は 38 を超え、縮み（0.8 まで）で入ります（Déplacer は約 0.88 倍、Bewegen は約 0.86 倍）。テストは 47.5 以内を見ます。
- **de 動かす = Bewegen**: 読み上げの名前（Werkzeugleiste verschieben）の動詞の Verschieben は 59.6 で上限を超え、Schieben も 44.7 で短くなりません。Bewegen は、投げなわの説明（Ziehen zum Bewegen）と同じ語です。Ziehen（32.9）は「引く」だけの意味で、押して端を選べることを言わないので使いません。しまう の Ablegen（読み上げは ausblenden）と同じく、画面の名前と読み上げで動詞が違います。
- **fr 動かす = Déplacer**: 読み上げ（Déplacer la barre d’outils）と 4 つの操作（Déplacer en haut など）と同じ動詞です。Bouger（34.6）は 38 に入りますが、くだけた語なので使いません。

### 「指でも書く」（13 pt。1.4.2 から、字の終わりが 13 インチの縦の行のぼかしの手前まで。1.4.1 までは ja の幅 60.0 ＋ 76 = 136 まで。F-13）

en Draw with Finger 105.8、zh-Hans 用手指书写 60.0、zh-Hant 用手指書寫 60.0、ko 손가락으로 쓰기 82.6、fr Écrire au doigt 91.7、de Mit Finger zeichnen 123.6、es Dibujar con el dedo 122.4、it Scrivi con il dito 100.8、pt-BR Traçar com o dedo 117.9（Desenhar com o dedo は 137.9 で超えた）。

**1.4.2 の直し（2026-11-26、X）**: 1.4.1 で同じ行の右に「動かす」（48 pt と前の 4 pt）が入り、13 インチの iPad（縦 1032 pt）で行の見える幅が 947.5 → 899.5 pt になりました。上の「ja ＋ 76」はもう当たりません。1.4.1 の店の写真（iPad 13 インチ、10 の言語の 00-span・01-month・02-week・03-day・04-year）と CI の Localized の写真（run 45074645599 の `l10n-screenshots`）で測ると、どの言語も字の頭は x 約 795.5 pt、行の右の端（「動かす」の前の区切りの線）は 911.5 pt、その手前の 12 pt（899.5〜911.5）がぼかしです。字の終わりは ja 851.5、zh 857、ko 875、fr 881.5、it 889.5、en 895.5 pt でぼかしの前、**de・es・pt-BR は字がぼかしの中まで続いて、最後の字が切れていました**（本人の 11/25 の写真のとおり）。

- **上限は fr « Écrire au doigt » の幅（この Mac の AppKit で 87.8 pt。ja の 60.0 ＋ 約 28）にしました。** 10 の言語で、字の終わりの後ろのスイッチの余白（約 15 pt。`ToolbarLogicTests` の注の、1.0.1 の写真で測ったスイッチの幅 108.5 pt（ja）と、今の写真のスイッチの頭 758 pt から）と行の右の余白 14 pt まで行に収まる（行の終わり ≈ 910 ≤ 911.5 pt、スクロールしない）いちばん長い語が fr です（この余白は写真に写らないので推定。字がぼかしの前で終わることは写真で確かめた）。fr 以下なら、字はぼかしの 16 pt 以上手前で終わり、オンのときのスイッチの地の色もぼかしにかかりません（地の色は 1032 pt のとき。縦 1024 pt では fr・de の地の色の右の端がぼかしにかかる。下の「その 2」）。12.9 インチと 13 インチの iPad Air（縦 1024 pt、ぼかしは 891.5 pt から）でも、fr 以下の字は切れない見込みでした（ここを書いたときは推定。**あとで写真で測り、そのとおりでした**: fr の字の終わりは 882.0 pt で、ぼかしの 9.5 pt 手前。下の「その 2」）。
- **de Fingereingabe 86.1**（指での入力。設定の節の見出しが Eingabe で、Stifteingabe と並ぶふつうの語）。Mit Finger zeichnen 118.7 は入らず、Fingerzeichnen 92.4 は字は切れないが fr より長く、行が約 4 pt はみ出してスクロールします。Finger als Stift 87.5 は、同じ行の左の道具「Stift」（ペン）と読み違えるので使いません。Mit Finger 60.7 は動詞も名詞も無く、何のスイッチか分かりにくいので使いません。
- **es Usar el dedo 76.7**、**pt-BR Usar o dedo 73.7**（指を使う。ペンや消しゴムと並ぶ書く道具の帯で、指を書く道具として使うと読める。読み上げのヒントが「オンにすると指でも線が引けます」と続ける）。動詞「書く・描く」を残す形は、どれも fr より長いか、冠詞を落として不自然です（es Trazar con dedo 98.3・Dibujar con dedo 103.3、pt-BR Traçar com dedo 102.3・Traço com dedo 98.0）。Con el dedo・Com o dedo（指で）は、初回案内の「…を有効にしてください」の引用の中で文にならないので使いません。es と pt-BR は同じ形にそろえました。
- en Draw with Finger（101.6）と it Scrivi con il dito（96.1）は、写真で字は切れていません（ぼかしの前で終わる）が、行は 13 インチでも少しはみ出して（en 約 14 pt、it 約 8 pt）スクロールし、オンのときの地の色の右の端はぼかしにかかります。X はここで、en は契約の語で SUPPORT.en と審査メモにも出るので変えない、としました（it は Scrivi col dito 81.9 にすれば収まる。リードの決め）。縦 1024 pt の iPad（12.9 インチ・13 インチの iPad Air）では、ぼかしが 8 pt 左（891.5 pt から）になるので、en の最後の約 4 pt がぼかしにかかる見込み（推定）とし、確かめるかはリードに送りました。**写真で測ると、そのとおり en だけがぼかしにかかっていたので、en は Use Finger に短くしました**（下の「その 2」）。it はそのままです。
- 設定の `settings.input.allowFinger`（ツールバーと同じ語にする決まり）と、初回案内 `onboarding.pen.text` の引用も同じ語にしました。今の店の文には de・es・pt-BR のこの語は出ません（1.4 の新機能の文だけで、もう出ていない）。
- 幅はこの Mac の AppKit（13 pt）。欧文は写真の幅と 1 pt 以内で合いました（fr 写真 87 / AppKit 87.8、it 95 / 96.1、en 101 / 101.6）。`ToolbarFitTests` の F-13（ja ＋ 76）と 13 インチの式は「動かす」を数えていないので、この上限は確かめません（リードへの申し送り。F-13 は「その 2」で、字の終わりがぼかしの手前かを見る形に直した）。その代わりの粗い目安として、`app-S.json` の `toolbar.fingerToggle` の `maxEm` を 10.5 → 9.0 にしました（見直しの後、2026-11-26）。9.0 は fr の 15 字を L-12 の数え方（1 字 0.6 em）にした数で、それより字の多い訳は L-12 の警告になります（このときは en と it の 2 つ。「その 2」で en を短くした後は it の 1 つ。警告で、lint は落ちない）。

**1.4.2 の直し その 2（2026-11-26、縦 1024 pt の iPad の写真）**: 上の「推定」を、写真で測りました。

- **測り**: run 45709406386（使い捨ての枝 `r142-fit1024` の 0c6aaa5 で、workflow fit1024 だけを走らせた。アプリのコードは `r142-w-d2` の 4ca4744 と同じ。取り込まない）で、iPad Air 13 インチ（M4、iOS 27.2、縦 1024 pt）と、対照の iPad Pro 13 インチ（M5、縦 1032 pt）の週のページを、10 の言語で撮りました（店の写真の 02-week と同じ起動の引数と地域。「指でも書く」はオフで 2 回、オンで 1 回）。1024 pt では、アイコンの頭 771.0 pt・字の頭 795.5 pt（1032 pt と同じ）、「動かす」の前の区切り 903.5 pt で、ぼかしは 891.5〜903.5 pt です（オンの地の色が 1783 px から区切りまで 24 px で消えていくのを、画素で直接測った）。1032 pt の対照は、上の数（ぼかし 899.5〜911.5 pt、字の終わり en 896.0・fr 882.0・it 890.0 pt）と同じでした（上の数は同じ最後の列の左の端）。
- **字の終わり（1024 pt、オフ。見える青の最後の列の右の端）**: en Draw with Finger 896.0（**ぼかしに 4.5 pt 入る**。最後の r が左 94 %・右 64 % の濃さで、字は切れていないが薄い）、it 890.0（ぼかしの 1.5 pt 手前）、fr 882.0、de Fingereingabe 880.0、ko 875.5、es Usar el dedo 870.5、pt-BR Usar o dedo 867.5、zh-Hant 858.0、zh-Hans 857.5、ja 852.0 pt。ぼかしにかかったのは en だけでした。
- **en は Use Finger（この Mac の AppKit の 13 pt で 65.2）にしました**（リードの決め）。es Usar el dedo・pt-BR Usar o dedo と同じ「指を使う」の形です。字の終わりは 1024 pt で約 860 pt（ぼかしの約 31 pt 手前）の見込みです（この字の写真は無い。字の頭が 795.5 pt で同じと見た数）。使わなかった案（AppKit 13 pt）: Finger Drawing 91.2・Draw by Finger 90.9・Use Your Finger 96.2・Write with Finger 102.6 は fr より長い。Finger Writing 84.9 は入るが、アプリの英語は線を draw で言う（読み上げのヒント `toolbar.fingerToggle.hint` と設定の脚注の draw lines）ので、ここだけ別の動詞になり、字（文字）を書くことと読める。Finger Input 72.6 はタッチの入力全体の語で、オフが「指で何もできない」と読める（17 の de の △ と同じ弱さ）。Finger Mode 75.8 は何のモードか分からない。
- 替えた所: `toolbar.fingerToggle`・`settings.input.allowFinger`（ツールバーと同じ語にする決まり）・初回案内 `onboarding.pen.text` の引用（en）、`docs/SUPPORT.en.md` の 2 か所（iPhone の答えと拡大の答え）、審査メモ `docs/store/review-note.txt` の To test の 1 か所（"Use Finger" と、引用符を付けた）、`docs/store/README.md` の英語の画面の名前の表。字の判定は `REVIEW.md` の 18.x です。
- **it Scrivi con il dito はそのままです**（1024 pt でもぼかしの 1.5 pt 手前で、本人の写真の形にならない）。ただ余りは 1.5 pt しかなく、字を太くする設定など、13 pt の字を広げる設定では、it（と、短くする前の en）はぼかしにかかるかもしれません（試していない）。
- **オンのときの地の色**: 1024 pt では、字がかからない言語でも、地の色の右の端がぼかしに入ります（短くする前の en Draw with Finger は区切りまで、it 約 901.5、fr 894.5（3.0 pt 入る）、de 893.0 pt（1.5 pt 入る））。1032 pt では、短くする前の en と it だけです（it 903.0 で 3.5 pt 入る。fr は 5 pt 手前）。Use Finger は fr より 22.6 pt 短いので、どちらの幅でも地の色はぼかしの手前で終わる見込みです（写真は無い）。字はかかりません。店の写真はオフの形です。
- **F-13 の直し**: `ToolbarFitTests.testFingerToggleFitsTheThirteenInchRow` を、「ja ＋ 76」から「字の終わり ≤ 13 インチの縦の行の見える幅 − 「動かす」52 pt − ぼかし 12 pt」に直しました。字の頭は、写真の 795.5 pt を、この式のスイッチの頭（12 ＋ 748 ＝ 760 pt）からの 35.5 pt として入れました（上の 1 つ目の点の、写真の地の色の頭 758 pt とは別の数）。字の幅は 99.5 pt まで（883 − 783.5）で、10 の言語の字は全部入ります（いちばん狭いのは it の残り 3.4 pt。短くする前の en Draw with Finger 101.6 は落ちる）。「動かす」は写真では行を 48 pt 狭めます（前の 4 pt は、前から「しまう」の前にあった）が、52 として 4 pt の余りを持たせました。行の全部が入るかを見る 13 インチの式（`testRowKeepsWhatOneOneShowedInEveryLanguage` と `ToolbarLogicTests.testRowWinsBackTheCollapseButton`）は、1.1 の約束のまま替えていません。そこから 52 を引くと、it・fr・de の行の終わりが見える幅を超えて落ちるためです（行は少しはみ出してスクロールするが、字はぼかしの手前で終わる）。縦 1024 pt の式も足していません。it の字の送りの幅（96.1）は、1024 pt のぼかしの頭を約 0.6 pt 超えて落ちるためです（写真のインクは 1.5 pt 手前で終わる。o の右の余白の分）。

### 投げなわのメニュー（14 pt、1 つ目は semibold。合計 220 まで。F-15）

| 言語 | 予定にする | 削除 | 選択解除 | 合計 |
| --- | --- | --- | --- | --- |
| en | Make Event 80.1 | Delete 43.4 | Deselect 59.1 | 182.6 |
| zh-Hans | 转为日程 50.5 | 删除 25.9 | 取消选择 51.7 | 128.1 |
| zh-Hant | 轉為行程 51.7 | 刪除 25.9 | 取消選取 51.7 | 129.3 |
| ko | 일정 만들기 64.4 | 삭제 24.2 | 선택 해제 52.5 | 141.1 |
| fr | Créer RDV 72.4 | Supprimer 69.6 | Annuler 51.7 | 193.7 |
| de | Als Termin 73.6 | Löschen 56.3 | Abwählen 65.1 | 195.0 |
| es | Crear evento 89.7 | Eliminar 53.2 | Cancelar 59.3 | 202.2 |
| it | Crea evento 83.8 | Elimina 47.7 | Deseleziona 81.6 | 213.1 |
| pt-BR | Criar evento 85.5 | Apagar 48.0 | Desmarcar 72.5 | 206.0 |

**fr・es の選択解除は Annuler・Cancelar です。** Désélectionner・Deseleccionar だと合計が 220 を超えます。iOS の選択の画面を抜けるボタンと同じ語です。

### 見出しの切り替え（13 pt の semibold。44 が目安で、テストは 44.5。F-16）

| | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 日 | Day 24.9 | 日 12.0 | 日 12.0 | 일 11.2 | Jour 29.4 | Tag 23.5 | Día 21.2 | Giorno 43.7 | Dia 21.2 |
| 週 | Week 35.8 | 周 12.0 | 週 12.0 | 주 11.2 | **Sem.** 33.1 | Woche 44.2 | **Sem.** 33.1 | **Sett.** 31.8 | **Sem.** 33.1 |
| 月 | Month 41.6 | 月 12.0 | 月 12.0 | 월 11.2 | Mois 31.0 | Monat 41.0 | Mes 27.0 | Mese 34.9 | Mês 27.0 |
| 年 | Year 29.1 | 年 12.0 | 年 12.0 | 연 11.2 | Année 41.4 | Jahr 29.1 | Año 25.7 | Anno 33.8 | Ano 25.7 |

### 「今日」（17 pt。ja の幅 31.4 ＋ 16 = 47.4 まで。テストは測りの余裕の 0.5 を足した 47.9。F-16）

en Today 47.3、zh-Hans 今天 31.4、zh-Hant 今天 31.4、ko 오늘 29.4、**fr Auj. 29.7**（Aujourd’hui は iPhone の題名の幅を削りすぎるので、契約どおり略した）、de Heute 47.4、es Hoy 31.2、it Oggi 37.5、pt-BR Hoje 36.1。**en と de はほとんど余裕がありません**（契約が入ると決めた語）。

### 終日の帯（10 pt。短い形は 24 まで。F-7）

| | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 正式 | All-day 35.9 | 全天 18.5 | 整天 18.5 | 종일 17.3 | Journée entière 79.3 | Ganztägig 51.3 | Todo el día 55.3 | Tutto il giorno 70.7 | Dia inteiro 51.7 |
| 短い形 | All 12.9 | 全天 18.5 | 整天 18.5 | 종일 17.3 | Jour 22.4 | Tag 18.0 | Día 16.3 | **24h** 19.3 | Dia 16.3 |

it の短い形は Tutto が 25 pt で入らないので 24h にしました（「24 時間」の意味）。

### そのほか

- **メモ（幅 ＋ 0.15 em × 字数 が 8.0 em まで。F-6）**: いちばん長いのは de Freie Notizen 7.98 em（契約の語。余裕はほとんどありません）。
- **「+99 …」（7 em まで。F-5）**: いちばん長いのは de +99 weitere 5.52 em。
- **ツールバーの説明（12 pt。消しゴムは 144、投げなわと予定は 155。F-14）**: いちばん長いのは de Löscht berührte Striche 140、fr Tracez pour créer un RDV. 154。全部測ってテストが通っています。
- **週の始まりのトースト（15 pt、幅 402 − 64 = 338 で 3 行まで。§10.4）**: 全部入ります。幅 375 − 64 = 311 でも、Mac Catalyst の字では全部 3 行に入ります（検証の後に de・it・pt-BR・fr の `otherForm` と pt-BR の `regionChanged` を短くしました。fr は日曜でも入ります。`REVIEW.md` の 10）。311 は 1 pt も余らない文があるので（it の `hiddenInk.other`）、`testWeekStartToastsFitThreeLines` はログだけで、判定は 402 pt です。
- **`demo.*`（ストアの写真の見本。終日 4.2 em、時刻 5.7 em）**: 入るように短い語にしました（「出張（大阪）」は Osaka だけなど）。見本なので元の意味に厳密でない語があります。

## 5. 1.4.1 の語（等倍・利き手・ツールバーを動かす）

[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md) §8.1 の 11 キーのための語です（§8.2 の「GLOSSARY を先に直す」。2026-11-22、書いた人は X）。en は契約 §8.1 の案の語で、案が「—」のキー（つまみの名前・ヒント・4 つの操作）の語はここで決めました。アプリの訳（`tools/l10n/translations/<言語>.json`）、新機能の文（契約 §8.3）、SUPPORT と審査メモの英語は、この表の字を使います。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

**2026-11-22 の直し（契約第 3 版の §16.9）**: 本人の直しで、日と週の等倍が「1 日・1 週のページの幅が画面の幅にちょうど合う大きさ」になりました（月と年は開いたときの大きさのまま）。そのため、表の等倍の 2 行（名詞と読み上げ）と、下の「決めたこと」の等倍の 3 点と字のボタンの点を、X が書き直しました。ほかの行と点は前のままです。

**2026-11-22 の直し 2（契約第 4 版の §17.3）**: 「しまう」の左に出る「動かす」ボタンの名前（`toolbar.move.title`、10 pt）の行と、下の「決めたこと」の「動かす」の点を、X が足しました。画面に出る名前なので、幅は §4 の決まり（F-12）で、§4 の表にも行があります。ほかの行と点は前のままです。

**2026-11-28 の直し（1.4.3 の契約 [R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md) §6・§13.2）**: 1.4.3 で、月と年の等倍も「1 ページの幅が画面の幅にちょうど合う大きさ」になります（本人の 11/22 の言葉「月と年は、横スクロールができる仕様にしてから、幅が両端にくる等倍を適用します」）。そのため、表の等倍の名詞の行の定義と、下の「決めたこと」の等倍の点（中身・名詞・文の書き方・「合わせる」の語を名前に使わない理由）と、「確かめていないこと」の等倍の 1 点を、X が書き直しました。**語（標準の大きさ・Reset Zoom などの 9 言語の字）は 1 字も替えていません**。ほかの行と点は前のままです。年が 1.4.4 に遅れたとき（契約 0g-3）は、1.4.3 の年の等倍は開いたときの大きさのままなので、この節の「日・週・月・年」を「日・週・月」と読み、年の理由の文を足します（リードが直す）。

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 等倍（文の中の名詞。日・週・月・年とも 1 ページの幅が画面の幅にちょうど合う大きさ。月と年は 1.4.3 から。1.4.2 までの月と年は開いたときの大きさ） | standard size | 标准大小 | 標準大小 | 표준 크기 | taille standard | Standardgröße | tamaño estándar | dimensione standard | tamanho padrão |
| 等倍に戻す（虫めがねに「1」のボタンの読み上げ。`header.zoomReset.spoken`。意味は「ズームを戻す」） | Reset Zoom | 重置缩放 | 重置縮放 | 확대·축소 재설정 | Réinitialiser le zoom | Zoom zurücksetzen | Restablecer el zoom | Reimposta lo zoom | Redefinir o zoom |
| 利き手（設定の節の見出し。`settings.hand.header`） | Dominant Hand | 惯用手 | 慣用手 | 주로 쓰는 손 | Main dominante | Dominante Hand | Mano dominante | Mano dominante | Mão dominante |
| 右手（選び。`settings.hand.right`） | Right Hand | 右手 | 右手 | 오른손 | Main droite | Rechte Hand | Mano derecha | Mano destra | Mão direita |
| 左手（選び。`settings.hand.left`） | Left Hand | 左手 | 左手 | 왼손 | Main gauche | Linke Hand | Mano izquierda | Mano sinistra | Mão esquerda |
| 設定 › 利き手（文の中の道） | Settings > Dominant Hand | “设置” > 惯用手 | 「設定」> 慣用手 | 설정 > 주로 쓰는 손 | Réglages > Main dominante | Einstellungen > Dominante Hand | Ajustes > Mano dominante | Impostazioni > Mano dominante | Ajustes > Mão dominante |
| ツールバー（今の語。1.1 から） | toolbar | 工具栏 | 工具列 | 도구 막대 | barre d’outils | Werkzeugleiste | barra de herramientas | barra degli strumenti | barra de ferramentas |
| ツールバーを動かす（つまみの読み上げの名前。`toolbar.grip.spoken`） | Move Toolbar | 移动工具栏 | 移動工具列 | 도구 막대 옮기기 | Déplacer la barre d’outils | Werkzeugleiste verschieben | Mover la barra de herramientas | Sposta la barra degli strumenti | Mover a barra de ferramentas |
| 動かす（「しまう」の左のボタンの名前。`toolbar.move.title`。10 pt、§4） | Move | 移动 | 移動 | 옮기기 | Déplacer | Bewegen | Mover | Sposta | Mover |
| つまみ（文書の中だけ。アプリの字には無い） | handle | — | — | — | — | — | — | — | — |
| 端（上下左右の端。`toolbar.grip.hint`） | edge | 边缘 | 邊緣 | 가장자리 | bord | Rand | borde | bordo | borda |
| 上へ移す（`toolbar.moveTo.top`） | Move to Top | 移到顶部 | 移到頂端 | 위로 옮기기 | Déplacer en haut | Nach oben | Mover arriba | Sposta in alto | Mover para cima |
| 下へ移す（`toolbar.moveTo.bottom`） | Move to Bottom | 移到底部 | 移到底部 | 아래로 옮기기 | Déplacer en bas | Nach unten | Mover abajo | Sposta in basso | Mover para baixo |
| 左へ移す（`toolbar.moveTo.left`） | Move to Left | 移到左侧 | 移到左側 | 왼쪽으로 옮기기 | Déplacer à gauche | Nach links | Mover a la izquierda | Sposta a sinistra | Mover para a esquerda |
| 右へ移す（`toolbar.moveTo.right`） | Move to Right | 移到右侧 | 移到右側 | 오른쪽으로 옮기기 | Déplacer à droite | Nach rechts | Mover a la derecha | Sposta a destra | Mover para a direita |
| しまった（ツールバー。`settings.hand.footer`） | hidden | 收起的 | 收起的 | 숨긴 | réduite | abgelegte | oculta | ridotta | oculta |
| 丸いボタン（しまったツールバー。`settings.hand.footer`） | round button | 圆形按钮 | 圓形按鈕 | 둥근 버튼 | bouton rond | runde Schaltfläche | botón redondo | pulsante rotondo | botão redondo |

### 決めたこと

- **等倍は、日・週・月・年とも、1 ページの幅が画面の幅にちょうど合う大きさです（1.4.3 から。[R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md) §6）。** 日と週は 1.4.1 の本人の 11/22 の直し（契約 §16.3.1・§16.9）から、月と年は 1.4.3 からです。1.4.1・1.4.2 の月と年は、ページを初めて開いたときの大きさでした（その字は 1.4.1 の新機能の文・審査メモ・SUPPORT の記録に残る。1.4.3 の文では使わない）。前の定義（拡大も縮小もしていないもとの大きさ）と、その語（en original size、zh 原始大小、ko 원래 크기、fr taille d’origine、de Originalgröße、es・pt-BR tamaño・tamanho original、it dimensione originale）は使いません。等倍は、開いたときより大きいことが多いためです（iPad の日では約 2 倍、横の iPad の月では 6 週のうち 4 週前後が見える大きさ。契約 R1_4_3 §0.1）。縦の iPad の月と、縦の iPhone の月と年は、開いたときにもう幅がちょうどなので、等倍と開いたときの大きさが同じです。
  - **名詞は「標準の大きさ」の語です**（表の 1 行目）。「もとの大きさ」は上のとおり等倍と違い、「既定の大きさ」（en default size など）も、初めて開いたときの大きさ（等倍を一度押すまで。1.4.3 でも開く大きさは今のまま）と違うことが多いので避けました。de の Standardgröße と pt-BR の tamanho padrão は「既定」の意味も持ちますが、ほかに「もとの」「実際の」「合わせる」のどれでもない、ふつうの語がありません。
  - **文では、できるだけ名詞を使いません。** 読み上げと同じ「ズームを戻す」の動詞（下の点）で書き、大きさを言う所では上の定義をそのまま書きます（en は 1.4.3 の新機能の文の字: resets the zoom so that one page fits the width of the screen exactly。1.4.1 の審査メモの字「on day and week pages, one day or one week fits the screen width exactly; month and year pages go back to the size they open at」は 1.4.2 までの定義なので、もう使いません）。名詞は、そう書けない所だけで使います。ボタンを見た目で言うときの語は §7 の表です。
  - 「拡大も縮小もしていない」は、もう添えません（等倍は拡大した大きさのことがあるため）。拡大・縮小の語は今までどおり §2 の「2 本の指を広げる（拡大）・つまむ（縮小）」の行と同じです（en zoom in / zoom out、fr zoomer / dézoomer、de vergrößern / verkleinern、es・pt-BR ampliar / reducir・reduzir、it ingrandire / rimpicciolire、zh 放大 / 缩小・縮小、ko 확대 / 축소）。
  - 「実際の大きさ」の語（en Actual Size、zh-Hans 实际大小、zh-Hant 實際大小、ko 실제 크기、fr taille réelle、es tamaño real、it dimensioni reali、pt-BR tamanho real）は使いません。等倍は倍率 1.0（実寸）ではないためです（契約 §3.6。本人の iPhone の月では、倍率 1.0 は開いたときの約 3.2 倍）。
  - 「合わせる」の語（en Fit、fr Ajuster、de Einpassen、es・pt-BR Ajustar、it Adatta、zh 适合・適合、ko 맞춤）を、等倍の名前（読み上げと名詞）に使いません。**1.4.3 から 4 種とも幅に合わせますが、名前はそのまま（en Reset Zoom ほか表の 2 行目の字）で、理由だけを替えました**（契約 R1_4_3 §13.2）。前の理由（「幅に合わせるのは日と週だけで、月と年は幅に合わせない（開いたときの大きさ）ため」、契約 §16.9）は、1.4.3 で当たらなくなりました。今の理由は 3 つです。
    1. ボタンの役は、2 本の指で変えた大きさを取り消して等倍に戻すことです。名前はその動作（ズームを戻す）を言います。「合わせる」の名前は大きさを言うだけで、押すと何が起きるか（指で変えた大きさが消え、次からもその大きさで開く）を言いません。縦の iPad の月のように、押しても見た目が変わらない所でも、「戻す」なら読み違えません。
    2. 読み上げの名前は 1.4.1 から 9 言語で出ていて、SUPPORT.en の “(Reset Zoom)” も同じ字です。替えると 9 言語の訳し直しと、元を見ない逆翻訳・判定のやり直しになりますが、読み手の得はありません。
    3. 年が 1.4.4 に遅れたとき（契約 R1_4_3 0g-3）、1.4.3 の年の等倍は開いたときの大きさのままです。「合わせる」の名前は、そのとき年で事実と違います。「戻す」の名前は、どちらの形でも正しいままです。
  - 説明の文で「画面の幅にちょうど合う」と動詞で書くのは、今までどおり構いません（en fits the width of the screen exactly）。読み上げの comment（`header.zoomReset.spoken`、`app-P.json`）の等倍の定義を「日・週・月・年とも…（月と年は 1.4.3 から）」にするのは、アプリの文の段（契約 R1_4_3 §13.1。comment だけで、ja の字と jaSha1 は同じ）です。
- **読み上げ（等倍に戻す）は、どの言語も「ズームを戻す（リセットする）」の形です（契約 §16.9）。** en は契約 §8.1 の Reset Zoom のまま（英語の画面で、拡大を戻すボタンのふつうの名前。SUPPORT.en も “(Reset Zoom)” と書き、審査メモは見た目から “the 1× button” と書く）。8 言語は 2026-11-22 に、前の「もとの大きさに戻す」の訳（恢复原始大小、Auf Originalgröße zurücksetzen など）から訳し直しました。日と週では押すと大きくなることがあり、「もとの大きさに戻す」と聞くと違ってしまうためです。ja の字（等倍に戻す）と jaSha1 は同じなので、lint と `build.py` は前の訳が古いことを知らせません（契約 §16.10 の危険の行。元を見ない逆翻訳と判定は `REVIEW.md` の 15）。
  - ズームの語: zh・ko はアプリの今の字（zh は `onboarding.pen.text`・`settings.purchase.footer.readOnly` の 缩放・縮放、ko は `onboarding.pen.text` の 확대·축소）。fr・de もアプリの今の語（zoomer・zoomen）の名詞の zoom・Zoom。es・it・pt-BR のアプリは拡大を ampliar・ingrandire と書きますが、ズームを戻すボタンの名前では名詞の zoom がふつうなので、el zoom・lo zoom・o zoom にしました。
  - リセットの語: zh-Hans・zh-Hant 重置（契約 §16.9 の例。zh-Hans の iOS は「リセット」に 还原 を使う所もありますが、zh-Hant の 還原 はアプリの「元に戻す」なので、両方とも 重置 にそろえた）、ko 재설정（「-기」の形の 재설정하기 は不自然なので名詞のまま）、fr Réinitialiser、de zurücksetzen、es Restablecer、it Reimposta（Ripristina は購入の復元と同じ語なので避けた。下の点）、pt-BR Redefinir。どれもリセットのふつうの語です（出典は無い。下の「確かめていないこと」）。形は今の読み上げと同じです（fr・es・pt-BR は不定詞と定冠詞、de は名詞と不定詞、it は命令形、zh は動詞と名詞）。
- **「戻す」に、§2 の「元に戻す」「やり直す」の語を使いません。** 別のボタンと聞き違えないためです。特に zh-Hant の 還原（元に戻す）、fr の Rétablir（やり直す）と Annuler、es の Deshacer、it の Annulla、pt-BR の Desfazer。購入の復元（`settings.purchase.restore`）の語（zh-Hans 恢复、zh-Hant 回復、ko 복원、fr Restaurer、de wiederherstellen、es・pt-BR Restaurar、it Ripristina）も使いません（前の zh-Hans の 恢复原始大小 は 恢复购买 と同じ字でした）。
- **利き手・右手・左手は、人ではなく「手」の語にしました（性別の無い形）。** de・fr・es・it・pt-BR の「右利き・左利き」の語は人を指し、男女で形が変わります（de Rechtshänder／Rechtshänderin・Linkshänder／Linkshänderin、fr droitier／droitière・gaucher／gauchère、es diestro／diestra・zurdo／zurda、it destrimano／destrimana・mancino／mancina、pt-BR destro／destra・canhoto／canhota）。「手」の語（Hand・main・mano・mão）は、語に文法の性があっても、人の性別を言いません。見出しは「利き手」（dominant hand）、選びは「右の手」「左の手」です。en の Dominant Hand・Right Hand・Left Hand は契約 §8.1 の案のままです。
  - 文の中（脚注・新機能の文・ストアの文）でも、読み手を「左利きの人」と呼びません。選びの名前を引くか（« Main gauche »・„Linke Hand“・“Mano izquierda”・“Mano sinistra”・“Mão esquerda”）、読み手に向けた動詞で書きます（fr si vous écrivez de la main gauche、de wenn Sie mit der linken Hand schreiben、es si escribe con la mano izquierda、it se scrive con la mano sinistra、pt-BR se você escreve com a mão esquerda。§1 の丁寧さ）。en も left-handed people と書かず、“Left Hand” を引くか if you write with your left hand。zh は 左撇子（くだけた語）を使わず 左手、ko は 왼손잡이 を使わず 왼손（画面の選びと同じ字）。
  - 新機能の文の「利き手」「左手」は、アプリの `settings.hand.header`・`settings.hand.left` と同じ字にします（[docs/store/README.md](../store/README.md) の 1.4.1 の行）。
  - es は中南米でよく言う mano hábil ではなく、スペインと中南米の両方で通じる mano dominante です（§1 の es の決まり）。ko は 주로 쓰는 손（「主に使う手」。쓰다 は「使う」と「書く」の両方の意味で、アプリの 손가락으로 쓰기 と同じ動詞）。zh は 惯用手・慣用手（ふつうの語）。
- **ツールバーとしまうは、今の語のままです**（`toolbar.collapse.spoken`・`toolbar.dock.spoken` など 1.1〜1.2 の訳。しまうは §4 の表）。「ツールバーを動かす」は、今の「ツールバーをしまう」「ツールバーを出す」の読み上げと同じ形です（fr・es・pt-BR は不定詞と定冠詞、de は名詞と不定詞、it は命令形（§2 の Scrivi con il dito と同じ）、zh は動詞と名詞、ko は「명사 ＋ -기」）。脚注の「しまった」はしまうの語の形（en hidden、fr réduite、de abgelegte（Ablegen）、es・pt-BR oculta、it ridotta、zh 收起的、ko 숨긴）です。
- **4 つの操作は、今の丸いボタンの操作 `toolbar.moveEdge.*`（「左下へ移す」「右下へ移す」）と同じ形です。** en Move to Bottom Left → Move to Top、fr Déplacer en bas à gauche → Déplacer en haut、de Nach unten links → Nach oben（動詞を付けない今の形）、es Mover abajo a la izquierda → Mover arriba、it Sposta in basso a sinistra → Sposta in alto、pt-BR Mover para baixo à esquerda → Mover para cima、ko 왼쪽 아래로 옮기기 → 위로 옮기기、zh 移到左下角 → 移到顶部・移到頂端。
  - zh は「上方・下方」（上のほう）ではなく、端を指す 顶部・底部（zh-Hant は 頂端・底部）にしました。脚注の 屏幕顶部・螢幕頂端 と同じ字です。
- **「動かす」ボタンの名前（`toolbar.move.title`）は、読み上げの「ツールバーを動かす」（`toolbar.grip.spoken`。このボタンの読み上げの名前でもある）から「ツールバー」を除いた動詞です**（契約 §17.2・§17.3）。形は「しまう」の名前（§4 の表）と同じです: fr・es・pt-BR は不定詞（Déplacer・Mover。Réduire・Ocultar と同じ）、it は命令形（Sposta。Riduci と同じ）、ko は「-기」（옮기기。숨기기 と同じ）、zh は動詞だけ（移动・移動。收起 と同じ）。en は契約の Move（Hide と同じく 1 語の動詞）。
  - 例外は de だけです。読み上げは verschieben ですが、画面の名前は Bewegen です（Verschieben は幅に入らない。§4 の注。しまう の Ablegen／ausblenden と同じ扱い）。
  - ko は名詞の 이동 ではなく、アプリの今の動詞 옮기기（読み上げ、4 つの操作、閲覧専用の説明）にそろえました。zh の 移动・移動 は、読み上げと閲覧専用の説明の今の語です（4 つの操作の 移到 は行き先を言う形）。
  - 押すと端を選ぶ吹き出し、引くとそのまま動くので、「引く」だけの語（de Ziehen、en Drag など）は使いません。
- **en の大文字**: 1.4.1 の en の名前は全部 Title Case です（契約の Reset Zoom・Dominant Hand と、今の `toolbar.moveEdge.*` の Move to Bottom Left・`toolbar.pin` の Always Show Toolbar にそろえた）。今の読み上げの Hide toolbar・Show toolbar は変えません（読み上げでは大文字は聞こえません）。
- **つまみは、アプリの字に出ません**（読み上げは「ツールバーを動かす」で、つまみの名前を言わない）。名前が要るのは ja と en の SUPPORT と審査メモだけで、en は handle（SUPPORT.en の “the small handle”）。grip（コードの名前）と grabber（Apple の HIG の語）は、読み手に通じにくいので使いません。ほかの 8 言語の店の文では、つまみを名指さず「指でツールバーを動かす」と書きます（新機能の文の 4 行目のとおり）。
- **端**は、今の「左端」（`onboarding.dayPageTap`）の語にそろえました（en edge、fr bord、de Rand、es borde、it bordo、pt-BR borda）。zh は 边缘・邊緣、ko は 가장자리 です（今の 왼쪽 끝 の 끝 は「終わり」に近いので、4 つの辺には 가장자리）。
- 脚注と新機能の文の 3 行目の「画面の上のボタンの並びが左右逆」は、同じ言語では同じ言い方にします。
- **幅**: 読み上げだけの文（等倍に戻す・ツールバーを動かす・ヒント・4 つの操作）は画面に出ないので、§4 の幅の決まりはありません。「動かす」ボタンの名前は画面に出るので、§4 の決まり（F-12）です。利き手の見出し・選び・脚注は設定の画面の行で、折り返します。
  - **1.4.2 の直し（0e-32、2026-11-26、X）**: 上の「ツールバーを動かす」と「4 つの操作」は、ビルド 31（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md) §17・§18）から画面にも出ます。「動かす」を押すと開く吹き出し（iPad ではポップオーバー）の題が「ツールバーを動かす」（`toolbar.grip.spoken`）、その下のボタンが「…へ移す」（`toolbar.moveTo.*`、今ある端は出ない）です。`app-S.json` の説明（comment）だけを直し、9 言語の訳はそのままにしました。どの訳も、画面の吹き出しの題（動詞の句の名前）とボタン（行き先を言う操作）としてそのまま読めるためです。題は今の「ツールバーをしまう」などと同じ名前の形、ボタンは丸ボタンの長押しのメニュー（`toolbar.moveEdge.*`「左下へ移す」。もともと画面に出る字）と同じ形です。吹き出しは字の幅に合わせて広がるので、幅の決まりもありません。de の題 Werkzeugleiste verschieben とボタンの名前 Bewegen の動詞が違うのは、上の「動かす」の点のとおり（Verschieben は 10 pt の幅に入らない）で、吹き出しの題としては verschieben の方がふつうです。
- **「等倍」の字のボタン（`header.zoomReset`）は作りません。** 本人が 2026-11-22 に虫めがねに「1」の印を採りました（契約 §16.11 の問い 8・§16.12 の 0e-2）。字の訳と幅の確かめもしません。

### 確かめていないこと

- 利き手の語は、iOS に同じ項目が無く、Apple の記事で確かめた語ではありません（§3 のような出典はありません）。各言語のふつうの語から選びました。
- zh-Hant の 頂端・底部、ko の 주로 쓰는 손、de の Dominante Hand が、その言語の設定の画面で一番ふつうの言い方かは確かめていません。TestFlight で設定の画面と VoiceOver を見るときに、リードが字を見てください。
- 「ズームを戻す」の 8 言語（2026-11-22）が、その言語の VoiceOver でいちばんふつうに聞こえる名前かは確かめていません。Apple の画面に同じ役のボタンが無く、出典はありません。「標準の大きさ」の名詞（taille standard など）が、1 ページの幅にちょうど合う大きさ（日と週は 1.4.1 から、月と年は 1.4.3 から）の呼び名として自然かも、母語の人の確認はありません。
- 「動かす」の 9 言語が、iPad のツールバーのボタンの名前としていちばんふつうかは、母語の人の確認がありません。fr の Déplacer と de の Bewegen は縮んで入る（約 0.88・0.86 倍）ので、Localized の写真で字が読めるかをリードが見てください（契約 §17.3）。

## 6. 1.4.2 の語（ペンの色・色の板・メモ欄の紙）

[R1_4_2_CONTRACT.md](../R1_4_2_CONTRACT.md) §8.1 の 13 キーのための語です（§8.2 の「GLOSSARY を先に直す」。2026-11-26、書いた人は X）。キーは `tools/l10n/source/app-S.json` の 8 つ（`toolbar.color.brown`・`gray`・`darkGreen`・`navy`、`toolbar.colorPanel.title`・`hint`・`otherColor`・`reset`）と `app-U.json` の 5 つ（`settings.memoPaper.title`・`ruled`・`dots`・`plain`・`footer`）。「その他の色…」のキーは `toolbar.colorPanel.otherColor` です（契約 §14 の第 2 版への注。画面の identifier は `toolbar.colorPanel.other`）。D1a・D1b の仮の訳を下の表と照らして決めました。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 茶（色の名前。読み上げだけ） | Brown | 棕色 | 棕色 | 갈색 | Marron | Braun | Marrón | Marrone | Marrom |
| グレー（同じ） | Gray | 灰色 | 灰色 | 회색 | Gris | Grau | Gris | Grigio | Cinza |
| 深緑（同じ） | Dark green | 深绿色 | 深綠色 | 진초록 | Vert foncé | Dunkelgrün | Verde oscuro | Verde scuro | Verde-escuro |
| 紺（同じ） | Navy | 藏青色 | 藏青色 | 남색 | Bleu marine | Marineblau | Azul marino | Blu marino | Azul-marinho |
| （今の語）緑・青・水色 | Green・Blue・Light blue | 绿色・蓝色・浅蓝色 | 綠色・藍色・淺藍色 | 초록・파랑・하늘색 | Vert・Bleu・Bleu clair | Grün・Blau・Hellblau | Verde・Azul・Azul claro | Verde・Blu・Azzurro | Verde・Azul・Azul-claro |
| ペンの色を選ぶ（板の読み上げの名前と、色の丸の読み上げの操作。画面に出ない） | Choose Pen Color | 选择钢笔颜色 | 選擇鋼筆顏色 | 펜 색상 선택 | Choisir la couleur du stylo | Stiftfarbe wählen | Elegir el color de la pluma | Scegli il colore della penna | Escolher a cor da caneta |
| もう一度押すと、色を替えられます（光っている丸の読み上げのヒント） | Tap again to change the color | 再轻点一下可更换颜色 | 再點一下可更換顏色 | 한 번 더 누르면 색상을 바꿀 수 있어요 | Touchez à nouveau pour changer la couleur | Tippen Sie erneut, um die Farbe zu ändern | Toque de nuevo para cambiar el color | Tocchi di nuovo per cambiare il colore | Toque de novo para trocar a cor |
| その他の色…（板のボタン。画面に出る） | Other Color… | 其他颜色… | 其他顏色… | 기타 색상… | Autre couleur… | Andere Farbe… | Otro color… | Altro colore… | Outra cor… |
| 最初の色に戻す（板のボタン。画面に出る） | Reset Colors | 重置颜色 | 重置顏色 | 색상 재설정 | Réinitialiser les couleurs | Farben zurücksetzen | Restablecer los colores | Reimposta i colori | Redefinir as cores |
| メモ欄（今の語。`toast.growthCap`） | notes area | 备忘栏 | 備忘欄 | 메모 칸 | zone de notes | Notizbereich | zona de notas | area delle note | área de notas |
| メモ欄の紙（設定の行と、選ぶ画面の題） | Notes Paper | 备忘栏纸张 | 備忘欄紙張 | 메모 칸 종이 | Papier des notes | Notizpapier | Papel de notas | Carta delle note | Papel das notas |
| 罫線（選び） | Lined | 横线 | 橫線 | 줄 | Ligné | Liniert | Rayado | A righe | Pautado |
| ドット方眼（選び） | Dot Grid | 点阵 | 點陣 | 도트 격자 | Grille de points | Punktraster | Cuadrícula de puntos | Griglia a punti | Grade de pontos |
| 無地（選び） | Blank | 空白 | 空白 | 무지 | Uni | Blanko | Liso | Bianca | Liso |
| 柄（紙の。脚注の文の中） | pattern | 图案 | 圖案 | 무늬 | motif | Muster | diseño | motivo | padrão |

### 決めたこと

- **色の名前は、今の `toolbar.color.*` の形にそろえました。** en は 2 語のとき後ろを小文字（今の Light blue と同じ。契約 §8.1 の案は Dark Green でしたが、読み上げでは大文字は聞こえないので、今の形を優先）。zh は「〜色」（浅蓝色 と同じ）、ko は今の 초록・하늘색 と同じ短い名詞（갈색・회색・남색 は 색 の付く形がふつう）、pt-BR は今の Azul-claro と同じハイフンの形（Verde-escuro・Azul-marinho）。
  - **青・水色・紺**: どの言語も別の語です（en Blue・Light blue・Navy、de Blau・Hellblau・Marineblau、fr Bleu・Bleu clair・Bleu marine、es Azul・Azul claro・Azul marino、it Blu・Azzurro・Blu marino、pt-BR Azul・Azul-claro・Azul-marinho、ko 파랑・하늘색・남색、zh 蓝色・浅蓝色・藏青色 / 藍色・淺藍色・藏青色）。紺は「濃い青」（深蓝色・Dunkelblau など）ではなく、どの言語でも紺の色の名前（navy の語）にしました。濃い青だと、ja の 紺 にある「名前のある色」の感じが消え、青の濃さの違いだけに聞こえるためです。
  - **緑・深緑**: 「濃い・深い」＋緑（en Dark green、de Dunkelgrün、fr Vert foncé、es Verde oscuro、it Verde scuro、pt-BR Verde-escuro、ko 진초록、zh 深绿色・深綠色）。緑の語はそのまま前か後ろに残るので、同じ系統の色だと分かります。
  - es の茶は Marrón（スペインと中南米の両方で通じる。中南米の café は使わない。§1 の es の決まり）。zh-Hant も 棕色（台湾のふだんの話し言葉は 咖啡色 ですが、書き言葉の 棕色 にそろえた）。
  - 12 の色の名前は、どの言語でも 12 とも別の字です（`ColorPanelFitTests` が確かめる）。
- **「ペンの色を選ぶ」は、1.4.1 の「ツールバーを動かす」と同じ形です**（fr・es・pt-BR は不定詞と定冠詞、de は名詞と不定詞、it は命令形、zh は動詞と名詞）。ペンは §2 の語（stylo・Stift・pluma・penna・caneta・钢笔・鋼筆・펜）。ko は 펜 색상 선택（1.4.1 の 확대·축소 재설정 と同じく名詞の形。선택하기 は長い）。
- **ヒントの「押す」は、各言語の「タップ」の語です**（en Tap、de tippen、fr toucher、es・pt-BR tocar、it toccare、ko 누르다、zh-Hans 轻点、zh-Hant 點一下。アプリの今のヒントの語）。de は §1 の Sie の形（Tippen Sie erneut …）にしました（仮の訳は不定詞）。zh-Hans は仮の訳の 点一下 を、アプリの今の 轻点 に直しました。
- **「その他の色…」の「…」は、どの言語も 1 字の U+2026 です。** 前に空白を置きません（fr も、省略の「…」の前には空白を入れない）。zh も 1 字（Apple の中国語の画面のメニューと同じ。文の中の「……」2 字ではない）。字は今の読み上げの名前 `toolbar.color.unknown`（その他の色）の訳に「…」を足した形です（en は画面のボタンなので Title Case の Other Color…、読み上げの名前は Other color のまま）。
- **「最初の色に戻す」は、1.4.1 の「等倍に戻す」（§5）と同じ「リセット」の動詞で短くしました**（en Reset、de zurücksetzen、fr Réinitialiser、es Restablecer、it Reimposta、pt-BR Redefinir、ko 재설정、zh 重置）。§5 の決まりのとおり、元に戻す・やり直す・購入の復元の語は使いません（仮の訳の fr Rétablir はアプリの「やり直す」、de wiederherstellen・it Ripristina・pt-BR Restaurar・zh-Hans 恢复 は購入の復元の語でした）。板の小さなボタンなので「最初の」は訳に入れていません（リセットは最初の状態に戻すことで、板の上では 6 つの丸の色のことだと分かる）。17 pt（Dynamic Type の xLarge の `.subheadline`）でも、どの言語も 1 行で 264 pt の行に入ります（いちばん長いのは fr Réinitialiser les couleurs 182.1 pt。この Mac の AppKit）。
- **メモ欄は、今の `toast.growthCap` の語にそろえました**（ko 메모 칸、zh 备忘栏・備忘欄。仮の訳の 메모란・备忘区 は今のアプリに無い語）。en・欧州の言語の設定の行の名前は「メモの紙」の短い形（Notes Paper・Notizpapier・Papel de notas・Papier des notes・Carta delle note・Papel das notas）で、紙の見出しの語（§2 のメモ = Notes・Notizen・Notas・Note）を使います。
- **罫線・ドット方眼・無地は、各言語の文房具（ノート）のふつうの呼び方です**（en Lined・Dot Grid・Blank は契約の案。de liniert・Punktraster・blanko、fr ligné・grille de points・uni、es rayado・cuadrícula de puntos・liso、it a righe・griglia a punti・bianca（carta bianca）、pt-BR pautado・grade de pontos・liso、ko 줄（줄 노트）・도트 격자・무지（무지 노트）、zh 横线・点阵・空白（横线本・点阵本・空白本））。ドット方眼は、方眼（線のマス目）ではなく点の並びなので、どの言語も「点の格子」の語にしました（仮の訳の fr Points は「点」だけで、選びの名前として足りないので Grille de points に直した）。
- **脚注は、計画 §2 の文のとおり 3 つの文です。** 「この設定は端末ごとです」は、週の始まりの脚注（`settings.weekStart.footer`）の同じ文の訳と同じ字です。「手書き」は §2 の語（es escritura a mano、it scrittura a mano、pt-BR escrita à mão。仮の訳の es・it・pt-BR は「書いたもの」の言い方だったので、§2 の語に直した）。メモと自由メモは紙の見出しの名前（§2）。
- **幅**: 色の名前・「ペンの色を選ぶ」・ヒントは読み上げだけで、幅の決まりはありません。「その他の色…」「最初の色に戻す」は板の 264 pt の行で、2 行まで・0.8 まで縮む（`ColorPanelFitTests`）。設定の行・選び・脚注は折り返します。

### 確かめていないこと

- 茶・グレー・深緑・紺の名前と、罫線・ドット方眼・無地が、その言語の設定の画面と VoiceOver でいちばんふつうの言い方かは、母語の人の確認がありません（出典の記事も無い）。とくに ko の 줄（1 字で「線」）、it の Bianca（「白い」とも読める）、zh の 点阵（「ドットマトリクス」とも読める）は、元を見ない逆翻訳と判定で見てください。
- 「最初の色に戻す」を「色をリセット」の形にしたことで、「最初の」が訳に無いことを、判定で見てください（板の上でだけ出る字なので、意味は通ると考えた）。
- **判定の結果（2026-11-26）**: 元を見ない逆翻訳（`back/app-1_4_2.md`）と判定の 2 人は `REVIEW.md` の 17 です。× は 0 でした。zh の 点阵・點陣 は 2 人とも ○、ko の 줄 は 1 人が △、it の Bianca は 2 人とも △、「最初の色に戻す」は ko・it・pt-BR だけ 1 人が △ でした。どれも訳を替えていません（理由は 17 の「△ と気づきの扱い」の 1〜3）。

## 7. 1.4.3 の語（月と年の横つなぎ・下のメモ欄でまたぐ・月の札と年の札・等倍のボタンの見た目）

[R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md) §13.2 の「GLOSSARY を先に直す」のための語です（2026-11-28、書いた人は X）。使う所は、アプリの新しい 4 キー（`span.guide.month.oneFinger`・`span.guide.month.twoFingers`・`span.guide.year.oneFinger`・`span.guide.year.twoFingers`。契約 §13.1。D1b・D1y で S が足す仮の訳を、D2 でこの表と照らして決める）、設定の脚注 `settings.page.span.footer` の新しい ja（§13.1。年を 1.4.3 に入れる決め（0g-3）を 11/29 に前倒ししたので、D2 の 11/29 に入れた。REVIEW.md §19）、新機能の文（§13.3）、審査メモ（§13.4）、SUPPORT の英語（§13.5）です。**週と日の札（`span.guide.week.*`・`span.guide.day.*`、1.3）と、設定の行・脚注（`settings.page.span`・`settings.page.span.footer`）の今の訳の語にそろえました**。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。年が 1.4.4 に遅れたとき（契約 0g-3）は、年の行（2・4・10・14）と、5 行目の注の「年の札」、下の「決めたこと」の年の 2 つの点（年の境目の月の名前・ko の「年」）を 1.4.3 の文では使いません（このファイルの頭の段落の「日・週・月・年とも」も「日・週・月とも」に直します）。

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. 前後の月が横につながりました（札の 1 つ目の文） | The previous and next months are now joined sideways. | 前一个月和后一个月已横向相连。 | 前一個月和後一個月已橫向相連。 | 앞뒤 달이 가로로 이어졌어요. | Les mois précédent et suivant sont désormais reliés côte à côte. | Vorheriger und nächster Monat sind jetzt seitlich verbunden. | Los meses anterior y siguiente ya están unidos en horizontal. | I mesi precedente e successivo ora sono uniti in orizzontale. | Os meses anterior e seguinte agora estão unidos na horizontal. |
| 2. 前後の年が横につながりました（同じ） | The previous and next years are now joined sideways. | 前一年和后一年已横向相连。 | 前一年和後一年已橫向相連。 | 앞뒤 해가 가로로 이어졌어요. | Les années précédente et suivante sont désormais reliées côte à côte. | Vorheriges und nächstes Jahr sind jetzt seitlich verbunden. | Los años anterior y siguiente ya están unidos en horizontal. | Gli anni precedente e successivo ora sono uniti in orizzontale. | Os anos anterior e seguinte agora estão unidos na horizontal. |
| 3. となりの月 | the neighboring month | 相邻的一个月 | 相鄰的一個月 | 이웃한 달 | le mois voisin | der Monat daneben | el mes contiguo | il mese accanto | o mês ao lado |
| 4. となりの年 | the neighboring year | 相邻的一年 | 相鄰的一年 | 이웃한 해 | l’année voisine | das Jahr daneben | el año contiguo | l’anno accanto | o ano ao lado |
| 5. 境目をまたいで、そのまま書けます（年の札の 3 つ目の文。週・日の札と同じ字） | You can write straight across the boundary. | 可以跨过交界处直接书写。 | 可以跨越交界處直接書寫。 | 경계를 넘어 그대로 쓸 수 있어요. | Vous pouvez écrire directement à cheval sur la jonction. | Über den Übergang hinweg können Sie direkt schreiben. | Puede escribir directamente cruzando la unión. | Può scrivere direttamente a cavallo del confine. | Você pode escrever direto atravessando a emenda. |
| 6. 月の境目 | the boundary between months | 月与月之间的交界处 | 月與月之間的交界處 | 달과 달 사이의 경계 | la jonction entre deux mois | der Übergang zwischen zwei Monaten | la unión entre dos meses | il confine tra due mesi | a emenda entre dois meses |
| 7. 下のメモ欄（月のページの表の下の欄） | the notes area at the bottom | 下方的备忘栏 | 下方的備忘欄 | 아래쪽 메모 칸 | la zone de notes du bas | der Notizbereich unten | la zona de notas de abajo | l’area delle note in basso | a área de notas de baixo（1.4.3 は a área de notas na parte de baixo。1.5 で直した。下の「確かめていないこと」） |
| 8. 下のメモ欄は、月の境目をまたいで、そのまま書けます（月の札の 3 つ目の文） | In the notes area at the bottom, you can write straight across the boundary between months. | 在下方的备忘栏中，可以跨过月与月之间的交界处直接书写。 | 在下方的備忘欄中，可以跨越月與月之間的交界處直接書寫。 | 아래쪽 메모 칸에서는 달과 달 사이의 경계를 넘어 그대로 쓸 수 있어요. | Dans la zone de notes du bas, vous pouvez écrire directement à cheval sur la jonction entre deux mois. | Im Notizbereich unten können Sie direkt über den Übergang zwischen zwei Monaten hinweg schreiben. | En la zona de notas de abajo, puede escribir directamente cruzando la unión entre dos meses. | Nell’area delle note in basso può scrivere direttamente a cavallo del confine tra due mesi. | Na área de notas de baixo, você pode escrever direto atravessando a emenda entre dois meses. |
| 9. （月のページでは、下のメモ欄でまたげます）（設定の脚注の新しい括弧） | (on month pages, in the notes area at the bottom) | （在月页面上，可在下方的备忘栏中跨过） | （在月頁面上，可在下方的備忘欄中跨越） | (월 페이지에서는 아래쪽 메모 칸에서 넘어 쓸 수 있어요) | (sur les pages du mois, dans la zone de notes du bas) | (auf Monatsseiten im Notizbereich unten) | (en las páginas del mes, en la zona de notas de abajo) | (nelle pagine del mese, nell’area delle note in basso) | (nas páginas do mês, na área de notas de baixo) |
| 10. 12 月から次の年の 1 月へ | from December into January of the next year | 从 12 月跨到下一年的 1 月 | 從 12 月跨到下一年的 1 月 | 12월에서 다음 해 1월로 | de décembre à janvier de l’année suivante | vom Dezember in den Januar des nächsten Jahres | de diciembre a enero del año siguiente | da dicembre a gennaio dell’anno successivo | de dezembro para janeiro do ano seguinte |
| 11. 虫めがねに「1」のボタン（等倍のボタンを見た目で言うとき） | the button showing a magnifying glass with “1” | 放大镜中带“1”的按钮 | 放大鏡中有「1」的按鈕 | 돋보기 안에 ‘1’이 있는 버튼 | le bouton avec une loupe et un « 1 » | die Schaltfläche mit der Lupe und der „1“ | el botón con una lupa y el número “1” | il pulsante con la lente d’ingrandimento e il numero “1” | o botão com uma lupa e o número “1” |
| 12. 1 ページの幅が画面の幅にちょうど合う | one page fits the width of the screen exactly | 一页的宽度正好与屏幕宽度相同 | 一頁的寬度正好與螢幕寬度相同 | 한 페이지의 너비가 화면 너비에 딱 맞다 | une page occupe exactement la largeur de l’écran | eine Seite ist genauso breit wie der Bildschirm | una página ocupa exactamente el ancho de la pantalla | una pagina occupa esattamente la larghezza dello schermo | uma página ocupa exatamente a largura da tela |
| 13. 月の札（曜日の行の各表の左端の月の名前。文書の中だけ。アプリの字には無い） | month label | — | — | — | — | — | — | — | — |
| 14. 年の札（日付の列の上の年の数字。同じ） | year label | — | — | — | — | — | — | — | — |

### 決めたこと

- **横つなぎの語は、週と日の札と設定の行・脚注の今の訳の語です**（新しい語を作らない。契約 §13.2）。月・年の札の 2 つ目の文は、週・日の札の 2 つ目の文の週（日）を月・年に替えた形です（en Slide your finger sideways to see the neighboring month. ／ Slide two fingers sideways to see the neighboring year.。指の言い方は週・日の札と同じ字）。性と数は各言語の文法に合わせます（fr reliés／reliées・voisin／voisine、de Vorheriger und nächster Monat／Vorheriges und nächstes Jahr・den Monat／das Jahr daneben、it I mesi／Gli anni、es・pt-BR は男性の複数）。
- **en の店の文・SUPPORT.en・審査メモの「前後のページ」は the pages before and after (them) です**（1.3 の審査メモと SUPPORT.en の既知の制限の行からの字）。表の 1・2 行目の the previous and next … は、札と設定の脚注の字です。意味は同じで、en の 3 つの文の中ではそろっています（判定の T5。ほかの 9 言語の店の文は脚注の語 précédentes et suivantes・vorherigen und nächsten などです）。
- **1.3 の新機能の文の語とは違う所があります。** 1.3 の店の文は札と別に訳していました（en side by side・border、ko 옆으로・페이지의 경계、fr par-dessus la limite、de über die Grenze、es lado a lado・por encima del límite、it collegate lateralmente・attraverso il confine、pt-BR ligadas lado a lado・por cima do limite、zh-Hans 跨过页面的交界处、zh-Hant 跨過頁面的交界處）。1.4.3 の店の文（新機能の文・審査メモ）は、読み手が画面の札と設定で見る語（上の表）を使います。1.3 の店の文は出した後なので直しません（記録として残す）。1.3 の新機能の文の最後の点（K-8 の文。1.4.3 の 3 つ目の点と同じ ja）は、横つなぎの語を含まないので、1.3 の訳のまま使います。
- **月の 3 つ目の文（メモ欄でまたげる）は、「境目」の語を変えず、「月の境目」（月と月の間の境目）と言います。** 月の格子では日付が続かないので、週・日の 3 つ目の文のままでは間違った案内になるためです（契約 §7.3）。
  - メモ欄は §6 の「メモ欄」の語（`toast.growthCap`。en notes area、zh 备忘栏・備忘欄、ko 메모 칸、fr zone de notes、de Notizbereich、es zona de notas、it area delle note、pt-BR área de notas）です。欄の見出しの名前「メモ」（§2 の Notes など）を引用符で引く形（1.4.2 の新機能の文の the “Notes” area）にはしません。1.4.3 の文は欄の場所を言い、見出しの名前を言わないためです。
  - 「下の」は位置の語です（en at the bottom）。below は「この文の下」とも読めるので、札と店の文では使いません。審査メモの英語だけは、審査の人が札を見ずに読むので、契約 §13.4 の字 the notes area below the calendar のままにします。
  - 「またげる」は新しい動詞を作らず、「またいで書ける」と同じ語（en write across、zh 跨过・跨越、ko 넘어 쓰다、fr à cheval sur、de über … hinweg、es cruzando、it a cavallo di、pt-BR atravessando）で言います。脚注の括弧（表の 9 行目）では、前の文が「境目をまたいで書けます」と言うので、欧文は動詞を省いて場所だけを言います（zh・ko は短い動詞を残す）。
- **年の境目（12 月から次の年の 1 月へ）は、その言語の月の名前です**（en December・January、de Dezember・Januar、fr décembre・janvier、es diciembre・enero、it dicembre・gennaio、pt-BR dezembro・janeiro は小文字）。zh は「12 月」「1 月」と数字と字の間に空白を置きます（今の店の文の「12 种」「24 点」と同じ）。ko は 12월・1월（空白なし）。「次の年」は en the next year、fr l’année suivante、de des nächsten Jahres、es del año siguiente、it dell’anno successivo、pt-BR do ano seguinte、zh 下一年、ko 다음 해。
- **ko の「年」**: ページの名前は §2 の 연 페이지 のまま、「前後の年」「となりの年」「次の年」は 해（ふつうの語）です（연 だけでは文の中の名詞として使いにくい）。zh の「一个月・一年」（相邻的一个月）は、週・日の札の 一周・一天 と同じ数の形です。
- **月の札・年の札は、アプリの新しい字ではありません**（月の札は題名の月の名前、年の札は題名の年の数字と同じ作り。契約 §4.4・§5.3）。名前が要るのは ja と en の文書（SUPPORT・審査メモ・契約）だけで、en は month label・year label です。**card は使いません。** card は初めての案内の札（`span.guide.*`。1.3 の審査メモの “A small card explains the swipe”）の語で、別の物です。ほかの 8 言語の文では札を名指さず、月の名前・年の数字と書きます（§5 の「つまみ」と同じ扱い）。
- **等倍のボタンを見た目で言うときは、表の 11 行目の語です**（ボタンに字は無く、読み上げの名前は §5 の Reset Zoom など）。en は SUPPORT.en（1.4.1 から）の字 the button showing a magnifying glass with “1” にそろえました（新機能の文も同じ字。初めの案の the button with a magnifying glass and “1” は、「1」が虫めがねの横にあるとも読めるので、判定の J1・T1 で直した。[REVIEW.md](REVIEW.md) の 20）。契約 §13.4 の案の magnifier は同じ物ですが、1 つの語にそろえるため使いません。審査メモの英語は、1.4.1 の審査メモの形 the 1× button (a magnifying glass with "1")（引用符は審査メモの ASCII）です。ほかの言語の虫めがねは 放大镜・放大鏡・돋보기・loupe・Lupe・lupa・lente d’ingrandimento で、「1」はその言語の引用符で囲みます（fr は « 1 » の内側に U+00A0）。
- **大きさの文（表の 12 行目）は、1.4.1 の新機能の文の各言語の字**（日と週の幅の文）の「1 日・1 週のページ」を「1 ページ」に替えた形です。§5 の決まりどおり、店の文では名詞の「標準の大きさ」を使わず、「ズームを戻す」の動詞（en resets the zoom、zh-Hans 重置缩放、zh-Hant 重置縮放、ko 확대·축소를 재설정、fr réinitialise le zoom、de setzt den Zoom … zurück、es restablece el zoom、it reimposta lo zoom、pt-BR redefine o zoom。pt-PT は 1.4.1 の店の文の repor o zoom）とこの文で書きます。

### 確かめていないこと

- ko の 해（앞뒤 해・이웃한 해・다음 해）が 연 페이지 と並んで自然か、de の der Monat daneben・das Jahr daneben（札の die Woche daneben の形）が自然か、母語の人の確認はありません。
- fr の jonction と pt-BR の emenda（縫い目）を、月の下のメモの帯の境目に使うのが自然か（週・日の札と同じ語にそろえた）。es の la zona de notas de abajo、it の in basso、pt-BR の de baixo が、ページの下の欄を指すふつうの言い方か。pt-BR の 1.4.3 の字「Na área de notas na parte de baixo」は na が 2 回続いて少し重い、と 19 の判定の 2 人が書きました（nit）。**1.5 の D2 で X が直しました**（[R1_5_CONTRACT.md](../R1_5_CONTRACT.md) §7.2 の 2）: 7〜9 行目とアプリの 3 キー（`settings.page.span.footer`・`span.guide.month.oneFinger`・`span.guide.month.twoFingers`）を「a área de notas de baixo」（es の de abajo、fr の du bas と同じ形。§8 の pt-BR の「célula de baixo」とも同じ）にしました。ja は同じなので jaSha1 も同じです。1.4.3 の店の pt-BR の新機能の文は、出した後なので直しません（記録として残す）。元を見ない逆翻訳と判定は `REVIEW.md` の 22 です。
- 月の札（`span.guide.month.*`）は週の札より 45〜50 字長く（de・fr は 229〜232 字）、iPhone の縦で何行になり、見出しを隠さないかは、写真でまだ見ていません（19 の J19-N3）。はみ出したときだけ、8 行目を短くします。
- 元を見ない逆翻訳と判定は、`REVIEW.md` の新しい節（19 がアプリ、20 が店と Web。役 R）で行います。この節の字は、判定で × が出たら直します。店と Web の文の判定は 20 で済みました（2026-11-28。× 0。should の J1・T1 で 11 行目の en を直し、T5 で「決めたこと」に en の「前後のページ」の 1 点を足した）。アプリの 4 キーと脚注の判定も 19 で済みました（2026-11-29。× 0・should 0、nit だけ。判定の後に替えた訳は 0 で、この表の字は替わっていない）。

## 8. 1.4.4 の語（マス・行・行が広がる・はみ出して書く・重なる・割れて見える・ずれて見える）

[R1_4_4_CONTRACT.md](../R1_4_4_CONTRACT.md) §7.2（新機能の文）・§7.3（審査メモ）・§7.4（SUPPORT）のための語です（2026-11-30、書いた人は D2 の役 W）。1.4.4 は月と年のページで、手書きではマス（行）の高さが広がらないようにする版で、**アプリの字は 1 字も替えません**（契約 §7.1）。だから、この節の語はアプリの訳には出ず、新機能の文（11 のフォルダ）、審査メモの英語、SUPPORT の英語だけで使います。アプリにある語（マス・メモ欄・予定・終日の予定）は、アプリの今の訳と店の説明の字にそろえ、アプリに無い語（行・広がる・はみ出す・重なる・割れる・ずれる）をここで決めました。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. マス（月と年のページの日付の枠。アプリの `onboarding.dayPageTap`・`settings.weekStart.confirm.message.*` の語） | cell | 格子 | 格子 | 칸 | case | Feld | casilla | casella | célula |
| 2. 行（月の週の 1 段・年の日付の 1 段。マスの横の並び。アプリの字には無い） | row | 行 | 橫列 | 줄 | ligne | Zeile | fila | riga | linha |
| 3. 手書きしてもマス（行）の高さが広がらない（新機能の文の 1 つ目の点の 1 文目） | cells (rows) no longer get taller from your handwriting | 手写内容不会再使格子（行）变高 | 手寫內容不會再使格子（橫列）變高 | 손글씨를 써도 칸(줄)이 높아지지 않다 | les cases (lignes) ne s’agrandissent plus en hauteur quand vous écrivez à la main | Felder (Zeilen) werden durch Ihre Handschrift nicht mehr höher | la escritura a mano ya no hace más altas las casillas (filas) | la scrittura a mano non rende più alte le caselle (le righe) | a escrita à mão não deixa mais as células (linhas) mais altas |
| 4. （予定で）行が広がる | rows get taller（審査メモ・SUPPORT.en の 1.4.3 からの文は grow も使う） | 行变高 | 橫列變高 | 줄이 높아지다 | les lignes s’agrandissent | Zeilen werden höher | las filas se hacen más altas | le righe diventano più alte | as linhas ficam mais altas |
| 5. マスからはみ出して書いた所 | writing that goes past a cell（新機能の文の 1 つ目の点の 3 文目の主語は what you write past a cell。判定の F4） | 超出格子书写的部分 | 超出格子書寫的部分 | 칸을 벗어나서 쓴 부분 | ce que vous écrivez au-delà d’une case | was Sie über ein Feld hinaus schreiben | lo que escriba más allá de una casilla | ciò che scrive oltre una casella | o que você escrever além de uma célula |
| 6. 書いたとおりに（書いた場所に）見える | appears where you wrote it | 显示在书写的位置 | 顯示在書寫的位置 | 쓴 그대로 보이다 | apparaît là où vous l’avez écrit | erscheint dort, wo Sie es geschrieben haben | aparece donde lo escribió | compare dove l’ha scritto | aparece onde você escreveu |
| 7. 下のマスやメモ欄に重なる | overlapping the cell below or the notes area | 与下方的格子或备忘栏重叠 | 與下方的格子或備忘欄重疊 | 아래 칸이나 메모 칸에 겹치다 | en chevauchant la case du dessous ou la zone de notes | überlappt das Feld darunter oder den Notizbereich | superpuesto a la casilla de abajo o a la zona de notas | sovrapposto alla casella sotto o all’area delle note | sobreposto à célula de baixo ou à área de notas |
| 8. （字が）割れて見える | look split apart | 看起来断开 | 看起來斷開 | 갈라져 보이다 | paraître coupé en deux | zerteilt aussehen | verse partido | apparire spezzato | parecer partido |
| 9. ずれて見える・少しずれる | look out of place・shift slightly | 看起来错位・稍有错位 | 看起來錯位・稍有錯位 | 어긋나 보이다・조금 어긋나다 | paraître décalé・se décaler légèrement | verschoben aussehen・sich leicht verschieben | verse desplazado・desplazarse un poco | apparire spostato・spostarsi leggermente | parecer deslocado・se deslocar um pouco |
| 10. 終日の予定（店の説明の「終日の予定は省略せずに全部表示します」の行の語） | all-day event | 全天日程 | 整天行程 | 종일 일정 | évènements sur la journée entière | ganztägige Termine | eventos de todo el día | eventi di tutto il giorno | eventos de dia inteiro |
| 11. 字（手書きの 1 文字） | character | 字 | 字 | 글자 | caractère | Zeichen | carácter | carattere | caractere |
| 12. 古い版（K-8 の点。1.4.3 の 4 つ目の点の字） | older versions | 旧版本 | 舊版本 | 이전 버전 | versions précédentes | ältere Versionen | versiones anteriores | versioni precedenti | versões anteriores |
| 13. 31 日の行（年のページのいちばん下の行。新機能の文の 1 つ目の点の括弧と審査メモ。判定の後に足した） | the row for the 31st（SUPPORT.en は the last row (the 31st)） | 31 日那一行 | 31 日那一橫列 | 31일 줄 | la ligne du 31 | die Zeile für den 31. | la fila del día 31 | la riga del 31 | a linha do dia 31 |
| 14. 紙の端（31 日の行の下の端。同じ括弧。「紙」は §2 の語） | the bottom of the paper（SUPPORT.en の S.c.5a と同じ） | 纸的边缘 | 紙的邊緣 | 종이의 끝 | le bord du papier | der Rand des Papiers（括弧の文は「das Papier endet am unteren Rand der Zeile für den 31.」の形） | el borde del papel | il bordo della carta | a borda do papel（pt-PT は o limite do papel） |

### 決めたこと

- **マスはアプリの語です**（1 行目。§2 の「前後の月の日のマス」と同じ語）。新しい語を作りません。メモ欄は §6・§7 の `toast.growthCap` の語（en notes area など）、予定は §2 の語、終日の予定は各言語の店の説明（`docs/store/<ロケール>/description.txt` の 8 行目）の語です。
- **行（2 行目）はアプリの字に無いので、ここで決めました。** en は SUPPORT.en の 1.4.3 からの字（the bottom row）と契約 §7.3 の審査メモの字 row。zh-Hans は 行。**zh-Hant は 橫列**: 台湾では「列」が横の並び・「行」が縦の並びで、中国本土の「行」（横）と逆になり、香港の読み手はどちらにも読みうるため、どの読み手にも横と分かる 橫列 にしました（行程（予定）の「行」とも重なりません）。ko は 줄（カレンダーの週の段のふつうの言い方。행 は表計算の語）。fr ligne、de Zeile、it riga、es fila（renglón は罫線の行で使わない）、pt linha。
- **「広がる」は高さが増えること**なので、en は get taller（新機能の文・SUPPORT.en の新しい文）、zh 变高・變高、ko 높아지다、fr s’agrandir（1 か所は en hauteur を添えた）、de höher werden、it diventare più alto、es hacerse más alto、pt ficar mais alto と、どの言語も「高くなる」の語にしました（「広がる」を「横に広がる」と読まれないように）。審査メモの英語は契約 §7.3 の字（makes a row taller・Rows still grow for events）のまま、SUPPORT.en の 1.4.3 からの文も grows のままです。意味は同じです。
- **「はみ出して書く」は「マスを越えて書く」**の語です（en goes past a cell。契約 §7.3 の goes past the bottom of a cell と同じ動詞）。zh 超出格子、ko 칸을 벗어나다、fr au-delà d’une case、de über ein Feld hinaus、it oltre una casella、es más allá de una casilla、pt além de uma célula（pt-PT は para além de）。
- **「重なる」は上に重なって見えること**（overlap）で、zh 重叠・重疊、ko 겹치다、fr chevaucher、de überlappen、it sovrapporsi、es superponerse、pt sobrepor-se。紙の上に手書きが描かれる（契約 §3.6）ので、字が上です。
- **「割れて見える」（8 行目）は字が上と下に分かれて見えること**で、zh は 断开・斷開（裂开 は物が裂ける・ひびの語）、ko 갈라지다、fr coupé en deux、de zerteilt、it spezzato、es・pt partido。「ずれて見える」（9 行目）は SUPPORT.en の既知の制限の 1.2 からの字 look slightly out of place にそろえ、ほかの言語は「位置が外れる」の語（错位・錯位・어긋나다・décalé・verschoben・spostato・desplazado・deslocado）にしました。
- **字（11 行目）は character** です。手書きの字は漢字のことも欧文の文字のこともあるので、欧文の言語も「文字」の広い語（caractère・Zeichen・carattere・carácter・caractere）にしました（letter にしない）。
- **ストアの文だけの 2 つ**: pt-PT は pt-BR と同じ語で、文の形をポルトガルの書き方にしました（deixa de、a ficar、para além de、deslocar-se ligeiramente、o escreveu）。es-ES は es-MX と同じ字で、過去の形だけを lo ha escrito（es-MX は lo escribió）にしました。
- **年の 31 日の行の下（13・14 行目）**: 1.4.4 では年の紙は広がらず、31 日の行の下の端が紙の下の端で、そこより下に書いた所は見えない（契約 §0.1・§3.5）。新機能の文の 1 つ目の点は、判定（`REVIEW.md` の 21 の F1）の後に、このことを括弧で言う（ja「（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）」）。「見えない」は 6 行目の「見える」と同じ動詞の否定（en does not appear、zh 不会显示・不會顯示、ko 보이지 않아요、fr n’apparaît pas、de erscheint nicht、it non compare、es・pt no aparece・não aparece）。日付の 31 は数字のまま、zh は「31 日」（数字と字の間に空白。§7 の「12 月」と同じ）、ko は 31일、欧文は「the 31st・du 31・für den 31.・del 31・del día 31・do dia 31」です。de は「Zeile des 31. der Rand…」の形だと「31.」で文が切れて見えるので、「das Papier endet am unteren Rand der Zeile für den 31.」（紙が…で終わる）の形にしました。
- **K-8 の点（新機能の文の 3 つ目の点）の 1 文目と 2 文目の出だし**（「iPad と iPhone の両方をこの版にしてください。古い版では、」）は、1.4.3 の 4 つ目の点の各言語の字をそのまま使います（12 行目の「古い版」も同じ字）。

### 確かめていないこと

- ko の 줄（칸(줄)）、zh-Hant の 橫列 が、カレンダーの週の段・日付の段を指すふつうの言い方か。de の Feld（アプリの語）をカレンダーのマスに使うのが自然か（アプリでは 1.2 から使っている）。
- fr の「les cases (lignes) ne s’agrandissent plus en hauteur」、it の「non rende più alte le caselle」、es の「ya no hace más altas las casillas」、pt-BR の「não deixa mais as células (linhas) mais altas」（mais が 2 回）が、母語の人に自然か。
- ko の 31일 줄・종이의 끝、zh の 纸的边缘・紙的邊緣、it の il bordo della carta が、カレンダーの紙の下の端を指すふつうの言い方か（13・14 行目。判定の後に足した語で、元を見ない逆翻訳は直しの役の 2 回目だけ）。
- 元を見ない逆翻訳と判定は `REVIEW.md` の 21 です（× 0。判定の後に 5 行目の en の注と 13・14 行目を足し、it の「予定が増えて」を più eventi にした。替えた訳の行は 2 回目の逆翻訳で ○）。

## 9. 1.5 の語（長押し・持ち上げる・つまみ・複製・取り消す・この回だけ・変更できない予定・ここに予定を作る・読み上げの操作）

[R1_5_CONTRACT.md](../R1_5_CONTRACT.md) §7.3 の「GLOSSARY を先に直す」のための語です（2026-12-02、書いた人は D2 の役 X）。1.5 は、週と日のページで予定を指で長押しして動かす版です（契約 §0.1）。使う所は、アプリの新しい 18 キー（契約 §7.1。`app-U.json` の 12 キーと `app-P.json` の 6 キー。D1v で V が、D1c で S が仮の訳を足し、D2 で X がこの表と照らして決める）、新機能の文（§7.4）、App Store の説明の 1.5 の行（§7.4.1）、審査メモの英語（§7.5）、SUPPORT の英語（§7.6）です。アプリの今の訳にある語（予定・削除・この回だけ・終日・長押し・指でも書く など）は今の字にそろえ、無い語は、各言語の Apple のカレンダーの語（下の出典）に近づけて、ここで決めました。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

**本人の 3 つの問い（契約 §0.4）には、まだ答えがありません。この節は既定で書きました**: 問い 1 は「となりの週・日へ運べる」、問い 2 は「繰り返しの予定は『この回だけ』動かす」、問い 3 は「まだ何も 1.5.1 へ回さない」（全部の機能の語を書く）。答えが既定と違ったときは、下の「決めたこと」の最後の点のとおりに直します。

出典: Apple の iPhone ユーザガイド「カレンダーで予定を作成する／編集する」（`https://support.apple.com/<loc>/guide/iphone/iph3d110f84/ios`、`<loc>` は `en-us`・`fr-fr`・`de-de`・`it-it`・`es-es`・`es-mx`・`pt-br`・`pt-pt`・`zh-cn`・`zh-tw`・`ko-kr`）を 2026-12-02 に読みました（公開のページを読むだけ。ログインしていない）。この記事で語を確かめたのは、長押し・ドラッグ・つまみ（Apple の grab points）・指を離す・「新しい予定」の画面の呼び方・拷贝（Copy）・「予定を削除」です。「複製」（Duplicate）はこの記事に無く、確かめていません（下の「確かめていないこと」）。

### 9.1 語

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. 長押し（指で押したままにする。約 0.5 秒、「指でも書く」がオンのときは約 0.7 秒。アプリの `toolbar.dock.hint.*` の語） | touch and hold | 长按 | 長按 | 길게 누르다 | maintenir le doigt sur | gedrückt halten（画面のヒントの短い形は Halten） | mantener pulsado | tenere premuto | manter pressionado（pt-PT は tocar sem soltar。1.8 の「新機能」の訳し戻しの後に替えた。1.7 までの店の文は tocar e manter o dedo） |
| 2. 持ち上がる・浮き上がる（長押しした予定が紙から浮く。アプリの字には無い） | the event is picked up（pick up） | 浮起 | 浮起 | 떠오르다 | se soulever | sich anheben | elevarse | sollevarsi | se elevar（pt-PT は elevar-se） |
| 3. 指を離す（持ち上げた予定を置く・長押しを終える） | lift your finger | 松开手指 | 放開手指 | 손가락을 떼다 | relâcher le doigt | loslassen | soltar el dedo | staccare il dito | levantar o dedo |
| 4. 予定を動かす（動詞） | move | 移动 | 移動 | 옮기다 | déplacer | verschieben | mover | spostare | mover |
| 5. 指で予定を動かす（この版の機能の名前。店の文と SUPPORT の見出し） | move events with your finger | 用手指移动日程 | 用手指移動行程 | 손가락으로 일정 옮기기 | déplacer les évènements au doigt | Termine mit dem Finger verschieben | mover eventos con el dedo | spostare gli eventi con il dito | mover eventos com o dedo |
| 6. 時刻・日（上下に動かすと時刻、左右に動かすと日が変わる） | time・day | 时间・日期 | 時間・日期 | 시간・날짜 | heure・jour | Uhrzeit・Tag | hora・día | orario・giorno | horário・dia（pt-PT は時刻を a hora。店の説明の今の「As horas nas páginas」と同じ語。REVIEW 23 の F8） |
| 7. 長さ（予定の。つまみで変える） | length | 时长 | 時長 | 길이 | durée | Dauer | duración | durata | duração |
| 8. 15 分ずつ | in 15-minute steps | 以 15 分钟为单位 | 以 15 分鐘為單位 | 15분 단위로 | par tranches de 15 minutes | in 15-Minuten-Schritten | en intervalos de 15 minutos | a intervalli di 15 minuti | em intervalos de 15 minutos |
| 9. つまみ（選んだ予定の上下の真ん中の小さな丸。動かすと長さが変わる。アプリの字には無い（読み上げの要素にもしない）） | handles（§5 のツールバーのつまみと同じ語。Apple の記事は grab points） | 抓取点 | 抓取點 | 선택 포인트 | poignées | Aktivpunkte | puntos de selección | punti di trascinamento | puxadores（pt-PT は pontas de seleção） |
| 10. 開く（長押しのメニュー・読み上げの操作。`event.menu.open`） | Open | 打开 | 打開 | 열기 | Ouvrir | Öffnen | Abrir | Apri | Abrir |
| 11. 複製（長押しのメニュー。`event.menu.duplicate`） | Duplicate | 复制 | 複製 | 복제 | Dupliquer | Duplizieren | Duplicar | Duplica | Duplicar |
| 12. 削除（今の `event.delete`。字は替えない） | Delete | 删除 | 刪除 | 삭제 | Supprimer | Löschen | Eliminar | Elimina | Apagar |
| 13. 取り消す（トーストのボタン。`toast.event.undo`） | Undo | 撤销 | 還原 | 실행 취소 | Annuler | Widerrufen | Deshacer | Annulla | Desfazer |
| 14. 元に戻す（↶ のボタンの読み上げの名前。今の `toolbar.undo`。字は替えない。§2） | Undo | 撤销 | 還原 | 실행 취소 | Annuler | Widerrufen | Deshacer | Annulla | Desfazer |
| 15. この回だけ（繰り返しの予定。今の `recurrence.thisEvent`。字は替えない） | This Event Only（文の中は only this event。店の文と SUPPORT.en の「繰り返しの予定は『この回だけ』動かします」は For a repeating event, only that occurrence is moved (“This Event Only”)。前の is moved for “This Event Only” は英語として不自然なので判定の後に替えた。REVIEW 23 の F2） | 仅此次 | 僅此次 | 이번만 | Celui-ci seulement | Nur dieser Termin | Solo este evento | Solo questo evento | Só este evento |
| 16. 以降すべて（今の `recurrence.futureEvents`。編集画面で選ぶ方。字は替えない） | This and Future Events | 此次及以后 | 此次及之後 | 이후 모두 | Celui-ci et les suivants | Dieser und alle folgenden | Este y los siguientes | Questo e i successivi | Este e os seguintes |
| 17. 変更できない予定 | events that cannot be changed | 无法更改的日程 | 無法更改的行程 | 변경할 수 없는 일정 | évènements qui ne peuvent pas être modifiés | Termine, die nicht geändert werden können | eventos que no se pueden cambiar | eventi che non possono essere modificati | eventos que não podem ser alterados |
| 18. 招待された予定（ほかの人が主催者の予定） | events you were invited to | 受邀参加的日程 | 受邀參加的行程 | 초대받은 일정 | évènements reçus en invitation | Termine, zu denen Sie eingeladen wurden | eventos recibidos como invitación | eventi ricevuti come invito | eventos recebidos como convite |
| 19. 出席者のいる予定（自分が招待を送った予定） | events with invitees | 有受邀人的日程 | 有受邀者的行程 | 참석자가 있는 일정 | évènements avec des invités | Termine mit eingeladenen Personen | eventos con invitados | eventi con invitati | eventos com convidados |
| 20. 編集画面（予定をタップすると開くシート。題名は `event.title.edit`） | the Edit Event screen | “编辑日程”屏幕 | 「編輯行程」畫面 | ‘일정 편집’ 화면 | l’écran « Modifier l’évènement » | der Bildschirm „Termin bearbeiten“ | la pantalla “Editar evento” | la schermata “Modifica evento” | a tela “Editar evento” |
| 21. 作成画面（新しい予定のシート。題名は `event.title.create`） | the Add Event screen | “添加日程”屏幕 | 「加入行程」畫面 | ‘일정 추가’ 화면 | l’écran « Ajouter un évènement » | der Bildschirm „Termin hinzufügen“ | la pantalla “Añadir evento” | la schermata “Aggiungi evento” | a tela “Adicionar evento” |
| 22. 空いている時間（予定の無い所。長押しすると作成画面が開く） | an empty time slot | 空白时段 | 空白時段 | 비어 있는 시간 | un créneau libre | ein freier Zeitraum | una franja horaria libre（判定の後に un espacio libre から替えた。ほかの言語と同じく「時間帯」の語で、it の fascia oraria と同じ形。REVIEW 23 の F9） | una fascia oraria libera | um horário livre（pt-PT は um intervalo de tempo livre。ポルトガルの horário は「時間割・予定表」と読まれやすいため。REVIEW 23 の F8） |
| 23. 手のひら | palm | 手掌 | 手掌 | 손바닥 | paume | Handballen | palma de la mano | palmo della mano | palma da mão |
| 24. （手のひらが触れても予定が）動かないようにしています（言い過ぎをしない形。契約 §7.4） | the app is designed so that … does not move | 设计为…不会移动 | 設計為…不會移動 | …움직이지 않도록 설계했어요（判定の後に 했어요 から替えた。ほかの言語の「設計されている」の形にそろえる。REVIEW 23） | l’app est conçue pour que … ne bouge pas | die App ist so ausgelegt, dass … nicht verschoben wird | la app está pensada para que … no se mueva | l’app è pensata in modo che … non si sposti | o app foi feito para que … não se mova |
| 25. 読み上げの操作（VoiceOver で選べる操作。iOS のローターの「アクション」の語） | VoiceOver actions | VoiceOver 操作 | VoiceOver 動作 | VoiceOver 동작 | actions VoiceOver | VoiceOver-Aktionen | acciones de VoiceOver | azioni di VoiceOver | ações do VoiceOver |
| 26. 週・日の上の終日の欄（週と日のページの上の、終日の予定の欄。1.5 では長押しでメニューが出るだけ。アプリの字には無い。各言語の説明（`description.txt`）の「終日の予定」の行（1.5 の行を足した後は 9 行目）の語に「欄」を足した形。新機能の文の 2 つ目の点と SUPPORT.en。判定で ○ になったので足した。REVIEW 23 の F8） | the all-day area at the top of week and day pages | 周页面和日页面顶部的全天日程栏 | 週頁面和日頁面頂端的整天行程欄 | 주 페이지와 일 페이지 위쪽의 종일 일정 칸 | la zone des évènements sur la journée entière en haut des pages de la semaine et du jour | der Bereich für ganztägige Termine oben auf Wochen- und Tagesseiten | la zona de los eventos de todo el día en la parte superior de las páginas de la semana y del día | l’area degli eventi di tutto il giorno in cima alle pagine della settimana e del giorno | a área dos eventos de dia inteiro no topo das páginas da semana e do dia |
| 27. 時刻のある予定（終日でない予定。週・日の時間軸の箱で、指で動かせるのはこの予定だけ（契約 §0.1・§3.4・§3.8）。アプリの字には無い。説明（`description.txt`）の 1.5 の行（8 行目）・審査メモの 1 と 3・SUPPORT.en の FAQ の 1 文目と既知の制限の行の語。[PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §2.3 の「時刻のある予定」の行の字を写した（D2 の後半、2026-12-02、X）。6 行目の「時刻」の語を使い、文の中ではすぐ後の「時刻を変える」と同じ語をくり返す（ja の「時刻のある予定を…時刻や日」と同じ形）。リードの決め（2026-12-02 05:1x）で説明の 1.5 の行に足した語。REVIEW 23 の F10・G6 と、23 の追記の H6） | a timed event（SUPPORT.en と審査メモの文の中は timed events・a timed event） | 有具体时间的日程 | 有具體時間的行程 | 시간이 정해진 일정 | un évènement avec horaire（horaire は 9.2 の 4 行目 `toast.event.resized` の語。heure を 2 回続けない） | ein Termin mit Uhrzeit（説明の 8 行目の文の中は 2 格の eines Termins mit Uhrzeit。PROPOSALS の字はこの 2 格の形） | un evento con hora（es-MX・es-ES とも） | un evento con orario | um evento com horário（pt-PT は um evento com hora marcada。pt-PT の時刻は a hora（6 行目）で、「com hora」だけでは足りないので marcada を添えた） |

### 9.2 アプリの新しい 18 キー（契約 §7.1）

V と S が D1v・D1c で足す仮の訳は、この表の字にします（D2 で X がキーの訳とこの表を照らし、違えばキーの訳を直す）。キーと ja は契約 §7.1 のとおりです。

**D2 の後半（2026-12-02 10:3x JST、X。枝 `r15-w-x`）**: V（`app-P.json` の 6 キー）と S（`app-U.json` の 12 キー）が足した仮の訳は、この表の字と 1 字も違いませんでした（9 言語 × 18 キーを機械で比べた。改行しない空白 U+00A0 も同じ）。X がこの節の 9.1・アプリの今の訳・キーの comment と使う所（`EventAccessibility.swift`・`EventDragOverlay.swift`・`EventDragController.swift`・`ToastView.swift`）と照らして訳し直し、**8（`toast.event.changedElsewhere`）の 6 言語（en・zh-Hans・zh-Hant・de・es・it）と、12（`event.drag.recurring`）の ko を替えました**。この表もその字にしました（理由は下の「決めたこと」の 8 と 12 の点）。ほかの 16 キーと、8・12 のほかの言語は仮の訳のままです。キーの訳は `tools/l10n/translations/<言語>.json`、`Localizable.xcstrings` は `build.py` で作り直しました。元を見ない逆翻訳（R）と判定（2 役）は、この後に REVIEW の 22 で行います（**済み**: 2026-12-02、REVIEW 22。162 行とも 2 役で ○、× 0。判定の後に替えた訳は無いので、この表の字は今の訳のまま）。

| キー（ja） | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. `event.menu.open`（開く） | Open | 打开 | 打開 | 열기 | Ouvrir | Öffnen | Abrir | Apri | Abrir |
| 2. `event.menu.duplicate`（複製） | Duplicate | 复制 | 複製 | 복제 | Dupliquer | Duplizieren | Duplicar | Duplica | Duplicar |
| 3. `toast.event.moved`（予定を移動しました） | Event moved | 已移动日程 | 已移動行程 | 일정을 옮겼어요 | Évènement déplacé | Termin verschoben | Evento movido | Evento spostato | Evento movido |
| 4. `toast.event.resized`（予定の時間を変えました） | Event time changed | 已更改日程时间 | 已更改行程時間 | 일정 시간을 변경했어요 | Horaire de l’évènement modifié | Terminzeit geändert | Horario del evento cambiado | Orario dell’evento modificato | Horário do evento alterado |
| 5. `toast.event.duplicated`（予定を複製しました） | Event duplicated | 已复制日程 | 已複製行程 | 일정을 복제했어요 | Évènement dupliqué | Termin dupliziert | Evento duplicado | Evento duplicato | Evento duplicado |
| 6. `toast.event.undo`（取り消す） | Undo | 撤销 | 還原 | 실행 취소 | Annuler | Widerrufen | Deshacer | Annulla | Desfazer |
| 7. `toast.event.undone`（元に戻しました） | Change undone | 已撤销更改 | 已還原更改 | 원래대로 되돌렸어요 | Modification annulée | Änderung rückgängig gemacht | Cambio deshecho | Modifica annullata | Alteração desfeita |
| 8. `toast.event.changedElsewhere`（ほかの所で予定が変わっていたため、変更しませんでした） | The event was updated elsewhere, so nothing was changed | 日程已在其他地方更新，因此未做任何更改 | 行程已在其他地方更新，因此未做任何更改 | 다른 곳에서 일정이 바뀌어 있어서 변경하지 않았어요 | L’évènement avait été modifié ailleurs, rien n’a donc été changé | Der Termin wurde anderswo bearbeitet, daher wurde nichts geändert | El evento se había modificado en otro lugar, así que no se ha cambiado nada | L’evento era stato modificato altrove, quindi non è stato cambiato nulla | O evento tinha sido alterado em outro lugar, então nada foi mudado |
| 9. `toast.event.cannotMove`（この予定は変更できません） | This event cannot be changed | 无法更改此日程 | 無法更改此行程 | 이 일정은 변경할 수 없어요 | Cet évènement ne peut pas être modifié | Dieser Termin kann nicht geändert werden | Este evento no se puede cambiar | Questo evento non può essere modificato | Este evento não pode ser alterado |
| 10. `toast.event.useEditor`（この予定は、編集画面で変えてください） | Change this event on the Edit Event screen | 请在“编辑日程”屏幕中更改此日程 | 請在「編輯行程」畫面中更改此行程 | 이 일정은 ‘일정 편집’ 화면에서 변경해 주세요 | Pour cet évènement, passez par l’écran « Modifier l’évènement » | Ändern Sie diesen Termin auf dem Bildschirm „Termin bearbeiten“ | Cambie este evento en la pantalla “Editar evento” | Per questo evento, usi la schermata “Modifica evento” | Altere este evento na tela “Editar evento” |
| 11. `event.createHere`（ここに予定を作る） | Create Event Here | 在此创建日程 | 在此製作行程 | 여기에 일정 만들기 | Créer un évènement ici | Termin hier erstellen | Crear evento aquí | Crea evento qui | Criar evento aqui |
| 12. `event.drag.recurring`（この回だけ動かします。ほかの回は、編集画面で変えられます。） | Only this event will be moved. You can change the rest of the series on the Edit Event screen. | 只会移动此次日程。其余各次可在“编辑日程”屏幕中更改。 | 只會移動此次行程。其餘各次可在「編輯行程」畫面中更改。 | 이번 일정만 옮겨요. 나머지 반복 일정은 ‘일정 편집’ 화면에서 변경할 수 있어요. | Seul cet évènement sera déplacé. Vous pouvez modifier les autres occurrences dans l’écran « Modifier l’évènement ». | Nur dieser Termin wird verschoben. Die anderen Termine der Serie können Sie auf dem Bildschirm „Termin bearbeiten“ ändern. | Solo se moverá este evento. Puede cambiar los demás en la pantalla “Editar evento”. | Verrà spostato solo questo evento. Può modificare gli altri nella schermata “Modifica evento”. | Só este evento será movido. Você pode alterar os outros na tela “Editar evento”. |
| 13. `event.spoken.timed`（%1$@から%2$@、%3$@） | %1$@ to %2$@, %3$@ | %1$@至%2$@，%3$@ | %1$@至%2$@，%3$@ | %1$@부터 %2$@까지, %3$@ | De %1$@ à %2$@, %3$@ | Von %1$@ bis %2$@, %3$@ | De %1$@ a %2$@, %3$@ | Dalle ore %1$@ alle ore %2$@, %3$@ | De %1$@ a %2$@, %3$@ |
| 14. `event.spoken.allDay`（終日、%@） | All-day, %@ | 全天，%@ | 整天，%@ | 하루 종일, %@ | Journée entière, %@ | Ganztägig, %@ | Todo el día, %@ | Tutto il giorno, %@ | Dia inteiro, %@ |
| 15. `event.action.earlier`（15分早く） | Move 15 Minutes Earlier | 提前 15 分钟 | 提前 15 分鐘 | 15분 앞당기기 | Déplacer 15 minutes plus tôt | 15 Minuten früher | Mover 15 minutos antes | Sposta 15 minuti prima | Mover 15 minutos antes |
| 16. `event.action.later`（15分遅く） | Move 15 Minutes Later | 推迟 15 分钟 | 延後 15 分鐘 | 15분 미루기 | Déplacer 15 minutes plus tard | 15 Minuten später | Mover 15 minutos después | Sposta 15 minuti dopo | Mover 15 minutos depois |
| 17. `event.action.previousDay`（前の日へ） | Move to Previous Day | 移到前一天 | 移到前一天 | 전날로 옮기기 | Déplacer au jour précédent | Auf den vorherigen Tag | Mover al día anterior | Sposta al giorno precedente | Mover para o dia anterior |
| 18. `event.action.nextDay`（次の日へ） | Move to Next Day | 移到后一天 | 移到後一天 | 다음 날로 옮기기 | Déplacer au jour suivant | Auf den nächsten Tag | Mover al día siguiente | Sposta al giorno successivo | Mover para o dia seguinte |

使い回す今のキー（契約 §7.1。ja も訳も替えない）: `event.delete`（9.1 の 12 行目）、`event.cancel`、`event.deleteConfirm`、`recurrence.title`、`recurrence.thisEvent`（9.1 の 15 行目）、`recurrence.futureEvents`（16 行目）、`recurrence.message.delete`、`toast.event.deleted`、`toast.readOnly`、`event.error.*`。字は `tools/l10n/translations/<言語>.json` の今の訳です。

### 決めたこと

- **アプリの今の語を先に、無い語は Apple のカレンダーの語にしました。** 予定は §2 の語（日程・行程・일정・évènement・Termin・evento）のままです。Apple の記事は ko 이벤트・de Ereignis ですが、アプリは 1.2 から 일정・Termin なので替えません。
- **長押し（9.1 の 1 行目）は、アプリの今のヒント `toolbar.dock.hint.*` の語です。** Apple の記事の語と違う所（zh 按住、ko 길게 터치、de den Finger auf … legen）は、アプリの中の語を 1 つにするため、アプリの語（长按・長按・길게 누르다・Halten）を使います。意味は同じです。de は文の中では gedrückt halten（Sie の形は Halten Sie … gedrückt）、画面のヒントの短い形が Halten です。fr maintenir le doigt sur、es mantener pulsado、it tenere premuto、pt-BR manter pressionado は、アプリと Apple の記事の両方の語です（es は Apple のスペインの記事の語。中南米の記事の presionado はスペインでも通じますが、アプリの es の今の字は pulsado）。
- **持ち上がる（2 行目）と指を離す（3 行目）は、同じ言語の中で別の動詞にしました。** 1 つの文に両方が出る（「長押しすると予定が浮き、指を離すと保存される」）ためです。en は指に lift（SUPPORT.en の 1.4.1 からの字 lift your finger）を使うので、予定は pick up。fr は指 relâcher（Apple の記事の語）と予定 se soulever、de は指 loslassen と予定 sich anheben（Apple の記事の den Finger heben は anheben と同じ語根なので避けた）、it は指 staccare il dito と予定 sollevarsi（Apple の記事の sollevare il dito は避けた）、es は指 soltar（Apple のスペインの記事の語）と予定 elevarse、pt-BR は指 levantar o dedo（Apple の記事の語）と予定 se elevar、zh は指 松开・放開（Apple の記事の語）と予定 浮起、ko は指 떼다（Apple の記事の語）と予定 떠오르다。どれも ja の「浮き上がる」の見た目の語で、予定を手でつかむ動作の語ではありません。
- **予定を動かす（4・5 行目）は、§5 の「ツールバーを動かす」と同じ動詞です**（en move、fr déplacer、es・pt-BR mover、it spostare、zh 移动・移動、ko 옮기다）。de だけは、ツールバーの画面の名前 Bewegen ではなく、予定の時刻を動かすふつうの語 verschieben（読み上げの Werkzeugleiste verschieben と同じ動詞）です。
- **つまみ（9 行目）は、名前が要るのは店の文と SUPPORT だけです**（アプリの字に無く、読み上げの要素にもしない。契約 §3.14）。en は §5 のツールバーのつまみと同じ handle（1 つの ja の語に 1 つの en の語。審査メモの案の handles for the length とも同じ）。Apple の英語の記事の grab points は使いません。ほかの 8 言語には今までつまみの語が無かった（§5 では名指さなかった）ので、Apple の記事のその言語の語にしました: zh 抓取点・抓取點、ko 선택 포인트、fr poignées（記事は points des poignées）、de Aktivpunkte、it punti di trascinamento、pt-BR puxadores、pt-PT pontas de seleção。es は Apple のスペインの記事の puntos de selección です。中南米の記事の manijas de selección の manija は中南米だけの語なので、§1 の es の決まりで使いません（es-MX と es-ES の店の文とも puntos de selección）。店の文の「上下の丸いつまみ」は、各言語で「丸い」を添えます（en the round handles、fr les poignées rondes、de die runden Aktivpunkte、es los puntos de selección redondos、it i punti di trascinamento rotondi、pt-BR os puxadores redondos、zh 圆形抓取点・圓形抓取點、ko 둥근 선택 포인트）。
- **複製（11 行目）は、Apple の画面の「複製」（Duplicate）の語です**（Mac のカレンダーと Finder の「複製」の項目の語として覚えている字。下の「確かめていないこと」）。zh-Hans の 复制、zh-Hant の 複製 は Apple の画面では「複製」の語で、「コピー」（Copy）は 拷贝・拷貝 です（Apple の記事の長押しのメニューの「拷贝」「拷貝」）。ko も 복제（Duplicate）と 복사（Copy）が別です。アプリのメニューに「コピー」は無いので、ぶつかりません。it は今のメニューの命令形（Elimina・Annulla・Apri）にそろえて Duplica、ほかは不定詞か動詞の名前です（§5 の形）。
- **取り消す（13 行目、トーストのボタン）と元に戻す（14 行目、↶ の読み上げ）は、9 言語とも同じ字（その言語の Undo の語）にしました。** ja で字を分けたのは、トーストのボタンの短い動詞と ↶ の名前を分けるためで、9 言語には Undo にあたる語が 1 つしかありません。理由は 3 つです。
  1. ↶ の「元に戻す」は読み上げの名前だけで、画面に字は出ません。画面に Undo の字が出るのはトーストのボタンだけです。
  2. どちらのボタンも、その予定の移動・長さ・複製を取り消します（契約 §3.11）。別の語にすると、同じ働きに 2 つの名前ができます。
  3. 契約 §7.3 の例が en「Undo」で、今の `toolbar.undo` の en も Undo です。zh-Hant の 還原 は「元に戻す」の語で、§5 の決まり（「戻す」の名前に元に戻す・やり直すの語を使わない）は等倍と色のリセットのための決まりなので、ここには当たりません。
  - 店の文と SUPPORT で両方を 1 つの文に書くときは、場所で分けます（en “Undo” in the message, or the toolbar’s undo button (↶)。ja「画面の下にすぐ出る『取り消す』か、ツールバーの ↶」。ja の「画面の下に」は判定の後に足した字で、9 言語は前から「画面の下にすぐ出るメッセージの」の形。REVIEW 23 の F4）。ツールバーのボタンを ↶ で名指すのは、2026-12-04 からは SUPPORT だけです（Connect に入れる文は次の点の形）。
  - **2026-12-04 から、App Store Connect に入れる文（新機能の文・審査メモ）には ↶ を書きません。** 1.4.5 の新機能の文の ☁・⚙ を Connect が 409 INVALID_CHARACTERS で拒み、↶（U+21B6、Emoji=No）も Connect が受け付けた前例が無いためです。ツールバーのボタンは 14 行目の字（`toolbar.undo`）で名指し、en のほかはその字をその言語の引用符で囲みます（ja「ツールバーの『元に戻す』ボタン」、en the toolbar's undo button、zh-Hans 工具栏上的“撤销”按钮、zh-Hant 工具列上的「還原」按鈕、ko 도구 막대의 ‘실행 취소’ 버튼、fr le bouton « Annuler » de la barre d’outils、de die Schaltfläche „Widerrufen“ in der Werkzeugleiste、it il pulsante “Annulla” nella barra degli strumenti、es el botón “Deshacer” de la barra de herramientas、pt o botão “Desfazer” da barra de ferramentas）。en は囲まず、文の中の小文字の undo button の形です（アポストロフィは en-US のファイルの字のとおり、まっすぐな '）。トーストのボタンと同じ名前が 1 つの文に 2 回出る言語も、上のとおり場所で分けます。SUPPORT（Web のページ）は ↶ のままです（Connect に入れない）。[PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §8、REVIEW 23 の追記 3。
  - fr Annuler・it Annulla は、キャンセル（`event.cancel`）と同じ字です。トーストのボタンは 1 つだけで、キャンセルと並ばないので、Apple の画面と同じくそのままにしました。de は Apple の Widerrufen（今の `toolbar.undo`）です。
- **トーストの形は、今の `toast.event.created`・`toast.event.deleted` の形です**（en は Event ＋ 過去分詞、zh は 已…、ko は「-했어요」、fr・de・es・it・pt-BR は名詞 ＋ 過去分詞）。
  - 「予定の時間を変えました」（4）は、ja の「時間」に合わせて時刻の幅の語にしました（en time、fr horaire、de Terminzeit、es horario、it orario、pt-BR horário、zh 时间・時間、ko 시간）。長さ（duration）の語にしなかったのは、上のつまみを動かすと始まりか終わりの時刻が変わる（長さだけでなく）ためです。
  - 「元に戻しました」（7）は「変更を取り消した」の形です（en Change undone、fr Modification annulée、es Cambio deshecho、it Modifica annullata、pt-BR Alteração desfeita、zh-Hans 已撤销更改、zh-Hant 已還原更改）。de だけは Widerrufen の過去分詞 widerrufen が不定詞と同じ形で「変更を取り消す」（命令）とも読めるので、Änderung rückgängig gemacht にしました。ko は 실행 취소했어요 が不自然なので、ja の字どおりの 원래대로 되돌렸어요 です。複製を取り消したとき（写しが消える）も、同じ字で正しく読めます。
  - 「ほかの所で…変更しませんでした」（8）は、移動の前の比べと取り消しの比べの両方で出ます（契約 §7.1）。どちらでも正しいように、「予定がほかで変えられていた → （このアプリは）何も変えなかった」の 2 つだけを言います。9 言語とも、後ろの半分は「（何も）変えなかった」の形です（en nothing was changed、fr rien n’a donc été changé、de daher wurde nichts geändert、es no se ha cambiado nada、it non è stato cambiato nulla、pt-BR nada foi mudado、zh 未做任何更改、ko 변경하지 않았어요）。同じ動詞が 2 回続いて重くならないように、前の半分は別の動詞です（en updated、fr modifié、de bearbeitet（アプリの「Termin bearbeiten」の動詞）、es・it modificado・modificato、pt-BR alterado、zh 更新、ko 바뀌다）。
    - **D2 の後半で X が替えた（2026-12-02）**: 仮の訳（この表の前の字）は、de・it・zh が「そのままにした」の形（de bleibt daher unverändert、it è rimasto invariato、zh 保持不变・保持不變）、es が「（予定は）変えられなかった」の形（no se ha modificado）でした。どれも主語が予定のままなので、前の半分の「ほかで変えられていた」と並ぶと「変えられたのに変わっていない」と読めます（ja の「変更しませんでした」の主語はアプリで、予定はほかで変わったまま）。だから主語を予定から離した「何も変えなかった」の形にそろえました。en は前の字 The event had been changed elsewhere, so nothing was changed が changed を 2 回くり返すので、前の半分を updated にし、時制もトーストの短い形（過去形）にしました（5 字短くなった。倍の長さの疑似の言語は、6.9 インチの iPhone の縦（440 pt）では 3 行に入りますが、それより狭い iPhone の縦（375 pt・393 pt）では 4 行になり、4 行目は切れます。判定 J2 が `NSLayoutManager` の 15 pt で、エラーの印の後に残る幅で測った字で、前の「iPhone の縦で 3 行に入る見込み」を直した（REVIEW 22 の J2-3）。疑似の言語のトーストの文は契約 §7.1 の条件の外（条件はメニューとトーストのボタン）で、9 言語は 375 pt で 2 行まで）。fr・pt-BR・ko は前から 2 つの動詞で「何も変えなかった」の形なので、替えていません。
    - **前の半分の動詞の範囲（REVIEW 22 の J2-4。判定の後、直しの役が記録だけ）**: 取り消しの道では、予定がほかで消されたときや、カレンダーが書けなくなったときにも、このトーストが出ます（`mayRestore` が偽、契約 §3.11）。en updated・de bearbeitet・zh 更新 は、ja の「変わっていた」や前の changed・geändert・更改 より、消された場合に狭く読めます。後ろの半分「何も変えなかった」はどの道でも正しいので、字は替えていません。消された・書けなくなった場合も「ほかで更新された」に含めて読む、とこの節に書きます（広い動詞にするとリードが決めたら、4 言語を訳し直して R と判定にかける）。
  - 「この予定は変更できません」（9）は、今の `event.error.readOnlyCalendar`（このカレンダーは変更できません）の訳の「カレンダー」を「予定」に替えた字です。9.1 の 17 行目（変更できない予定）も同じ動詞です。
- **編集画面・作成画面（9.1 の 20・21 行目）は、Apple の記事の「『新しい予定』の画面」と同じ「画面の題名 ＋ 画面」の形で、題名はアプリのシートの題名（`event.title.edit`・`event.title.create`）です。** 画面の語は Apple の記事の語です（zh-Hans 屏幕、zh-Hant 畫面、ko 화면、fr écran、de Bildschirm、it schermata、pt-BR tela）。es は Apple のスペインの記事は ventana ですが、アプリの es の今の字は pantalla（`onboarding.access.text`・`onboarding.askPermission`）なので pantalla です。題名はその言語の引用符で囲みます（§1）。en は引用符を付けず大文字の題名（the Edit Event screen。Apple の the New Event screen の形）。
  - トースト（10）と繰り返しの問いの文（12）は、この語を使います。fr のトーストは「Modifiez cet évènement dans l’écran « Modifier l’évènement »」だと modifier が 2 回続くので、「この予定は『予定を編集』の画面を通してください」の形（Pour cet évènement, passez par l’écran …）にしました。it も同じ理由で、modificare を 2 回続けず「この予定には『予定を編集』の画面を使ってください」の形（Per questo evento, usi la schermata “Modifica evento”）です。
  - 繰り返しの問いの文（12）の「ほかの回」は、en the rest of the series、fr les autres occurrences、de die anderen Termine der Serie、zh 其余各次、ko 나머지 반복 일정、es・it・pt-BR は前の文の evento を受ける los demás・gli altri・os outros です。ko は D2 の後半で X が 다른 반복 일정 から替えました（「ほかの繰り返しの予定」、つまり別の繰り返しの予定とも読めるため。나머지 は「残りの」で、en の the rest と同じ）。今の `recurrence.thisEvent` のボタン（This Event Only など）と同じ問いに出るので、1 つ目の文は「この回だけ」の語（only this event・Nur dieser Termin・Solo este evento・Só este evento・仅此次 の 此次・이번）で書きました。
- **「ここに予定を作る」（11）は、アプリの今の「作る」の動詞です**（zh-Hans 创建、zh-Hant 製作、ko 만들기、fr Créer、de erstellen、es Crear、it Crea、pt-BR Criar。`toast.eventBelowDay`・`toast.readOnly` の語）。予定のシートの題名の「追加」（Add Event など）ではありません。このボタンは作成画面を開くだけで、保存するまで予定はできません（契約 §0.1）が、ja の字どおり「作る」の名前にしました（押した先の画面で作る、の意味で読めるため）。en は画面のボタンなので Title Case（契約 §7.5 の “Create Event Here”）。it は今の `selection.makeEvent`（Crea evento）と同じ命令形です。
- **読み上げの名前（13・14）**: 時刻の幅は、時刻の字（アプリの言葉の短い時刻の形）に前置詞を足すだけにしました（契約 §7.1）。it は「dalle 1:00」が文法で dall’1:00 になる（冠詞が縮む）ので、時刻の前に ore を置いて、どの時刻でも同じ形にしました（Dalle ore … alle ore …）。pt-BR・es は「das 1:00」「de la 1:00」のように時刻で冠詞の性と数が変わるので、冠詞の無い De … a … です。fr は De … à …、de は Von … bis …、zh は 至、ko は「부터 … 까지」。終日は今の `event.allDay` の字です（ko はシートと同じ 하루 종일）。区切りの読点は、zh が全角の「，」、ほかは「,」です。
  - 時刻の字（REVIEW 23 の G10）: `EventAccessibility` の `DateFormatter`（アプリの言葉 ＋ 端末の地域、`timeStyle = .short`）が作るので、地域で 12 時間か 24 時間かが替わります。D2 の後半に X が、この Mac の Foundation の `DateFormatter` で 10 言語・34 の地域の 1:00 と 13:30 を作って 10 言語の形（ja と 9 言語）に入れ、どれも文になることを確かめました（例 en_US「1:00 AM to 1:30 PM, …」、en_GB「01:00 to 13:30, …」、ko_KR「오전 1:00부터 오후 1:30까지, …」、zh-Hant_TW「凌晨1:00至下午1:30，…」、es_MX「De 1:00 a.m. a 1:30 p.m., …」、it_IT「Dalle ore 01:00 alle ore 13:30, …」）。ko の 부터・까지 は前の字の終わりの音で形が替わらないので、数字にも「오후」の形にも付きます。SUPPORT.en の例「10:00 to 11:00, Meeting」は 24 時間の地域の形で、「for example」なので替えません。
- **読み上げの操作（15〜18）は、§5 の「…へ移す」（`toolbar.moveTo.*`）と同じ形です**: en・fr・es・it・pt-BR は動詞 ＋ 行き先（en Move …、fr Déplacer …、es・pt-BR Mover …、it Sposta …）、de は動詞を付けない形（Nach oben と同じく 15 Minuten früher・Auf den vorherigen Tag）、ko は「-기」、zh は動詞から。ja は動詞を省いていますが、en などは副詞だけでは操作の名前にならないので、動詞を付けました。zh と ko の 15 分は、時刻を早める・遅らせるときのふつうの動詞です（zh-Hans 提前・推迟、zh-Hant 提前・延後、ko 앞당기다・미루다）。「前の日・次の日」は §7 の札の 前一天・后一天（zh）、vorheriger・nächster（de）と同じ語です。zh の数字と字の間には空白を置きます（§7 の「12 月」と同じ）。fr の「15 minutes」の間は改行しない空白（U+00A0）です。
- **招待された予定・出席者のいる予定（18・19 行目）は、店の文と SUPPORT だけの語です**（アプリの字には無い）。fr・es・it・pt-BR の「招待された（人）」は性で形が変わる（invité／invitée など）ので、読み手を指さない「招待で受け取った予定」の形にしました（reçus en invitation・recibidos como invitación・ricevuti come invito・recebidos como convite）。出席者は、Apple のカレンダーの予定の「出席者」（Invitees）の欄の語として覚えている字です（下の「確かめていないこと」）。店の文（新機能の文の 4 つ目の点）は、2 つの組をまとめて「指では動かせない」と言い、編集画面へ案内するのは出席者のいる予定だけです（招待された予定は、アプリでは「この予定は変更できません」と出て、メニューは「開く」だけ。契約 §0.1・§3.9。判定の後に替えた。REVIEW 23 の F1）。
- **言い過ぎをしない（24 行目）**: 手のひらの見分けは仮の数に頼るので、「動かない」と言い切らず「動かないようにしている」の形にします（契約 §7.4）。空いている時間の長押し（22 行目）は「作成画面が開く」と書き、「予定ができる」とは書きません（保存するまで作らない）。
- **幅**: メニューの 3 つ（開く・複製・削除）、トーストのボタン（取り消す）、「ここに予定を作る」は画面に出ます。長い字は de Duplizieren・Widerrufen・Termin hier erstellen、fr Dupliquer・Créer un évènement ici、pt-BR Desfazer・Criar evento aqui です。この節では測っていません。D2 の後半に X が L-12 と同じ目安（ラテン文字 1 字 0.6 em、CJK 1 em）で見積もった幅は、メニュー（14 pt、3 つのボタンのアイコンと余白込み）が de・fr 約 342 pt・es 316・en・pt-BR 300・it 291・ko・zh 224、「ここに予定を作る」（15 pt）が fr 250・de 241、トーストの「取り消す」（15 pt）が de Widerrufen 90 です。どのボタンも `.fixedSize()` で切れず（字は折り返さない）、メニューは iPhone の縦（375 pt から余白 8 pt × 2）の 359 pt に入る見込みです。倍の長さの疑似の言語（en の 2 倍）はメニュー約 459 pt で iPhone の縦の幅を越える見込みなので、写真で見てください。
  - **判定 J2 が測った幅（REVIEW 22 の J2-2。2026-12-02）**: SF Pro 14 pt の字と記号、`EventMenuBar` の余白 12 pt と区切りで測ると、メニューは en 286・de 320・fr 318・es 285 pt で、375 pt の iPhone の縦の 359 pt に入ります。倍の長さの疑似の言語は 435 pt で、どの iPhone の縦も越えます（6.9 インチで使える幅 424 pt、6.1 インチ 377 pt、4.7 インチと mini 359 pt）。そのとき `SelectionMenuView.placement` は x を余白に置くので、右の「Delete Delete」が画面の外へ出ます。de・fr のメニュー（318〜320 pt）は、iPad の Slide Over の 320 pt の窓（使える幅 304 pt。`UIRequiresFullScreen` は偽）も越えます。「ここに予定を作る」は 9 言語 140〜221 pt・疑似 320 pt で 359 pt に入り、トーストの「取り消す」はいちばん広い de Widerrufen（疑似 Undo Undo）でも 81 pt です。訳の字はこれ以上短くできない（各言語の Apple の Open・Duplicate・Delete の語）ので替えていません。メニューの作り（入らないときの形）か、疑似の言語と Slide Over を外す決めかは、リードが決めます（REVIEW 22 の「リードが決める物」）。今の `ToastActionTests` に幅のテストは無く、`EventShotsUITests`（契約 §6.5）は ja の写真だけなので、契約 §7.1 の「切れないこと」を見る物はまだありません。
  - 18 キーには `maxEm` が無く、L-12 の警告（58）は前からのキーだけです。切れないことは、契約 §7.1 のとおり `ToastActionTests` と写真で見る決まりです（上の点のとおり、今はまだ見る物がありません。L-12 は警告だけ）。トーストの文（3〜10）は今のトーストと同じく 3 行まで折り返します。
- **3 つの問いの答えが既定と違ったとき**: 問い 1 が B（ページの中だけ）でも、語は替わりません（新機能の文の括弧を消すだけ）。問い 2 が B なら、`event.drag.recurring`（12）は作らず、今の `recurrence.message.save` を使い回します（契約 §7.1）。9.1 の 16 行目（以降すべて）が新機能の文にも出ます。問い 3 で一部を 1.5.1 へ回しても、キーは消しません（契約 §7.1）。店の文と SUPPORT から、回した部分の文を消すだけです。

### 確かめていないこと

- **複製（Duplicate）の 9 言語は、記事で確かめていません。** iPhone のカレンダーの記事に「複製」は無く（長押しのメニューは「コピー」）、Mac のカレンダーの記事も「コピー」と「ペースト」だけでした（`https://support.apple.com/guide/calendar/icalwr13-events`、2026-12-02）。字は Mac と Finder の「複製」の項目の語として覚えているものです。TestFlight の写真でリードが見てください。
- つまみの 8 言語（Apple の記事の語）が、予定の上下の小さな丸を指す語として読み手に通じるか。とくに ko の 선택 포인트、de の Aktivpunkte、pt-BR の puxadores は、Apple の記事の外ではあまり見ない語です。
- 出席者（Invitees）の語（有受邀人・有受邀者・참석자・invités・eingeladene Personen・invitados・invitati・convidados）が、各言語の iOS のカレンダーの欄の字と同じか。
- 読み上げの名前（13）が、各言語の VoiceOver で自然に聞こえるか（en の “10:00 to 11:00”、zh の 至、ko の 부터 … 까지、it の Dalle ore …）。端末で聞いていません。TestFlight で VoiceOver を使うときに、リードが聞いてください。
- zh-Hans の 屏幕 をアプリの中の画面に使うこと（Apple の記事の「“新建日程”屏幕」と同じ形にしたが、界面 の方がふつうと読む人もいる）。ko の ‘일정 편집’ 화면 で「일정」が 2 回続く所（10 のトースト）が重くないか。
- 「元に戻しました」（7）の 9 言語、「ほかの所で…」（8）の 9 言語が、トーストの文として自然か。どれも母語の人の確認がありません。
- **繰り返しの問いの文（12）は、つまみで長さを変えたときにも出ます**（`EventDragController` の `PendingWrite` の kind が `.resize` のときも同じ問い）。そのときの ja「この回だけ動かします」と 9 言語の moved・déplacé・verschoben などは、長さを変えただけの人には少しずれて読めます。「この回だけが変わる」という要は伝わり、9 言語は ja どおりの訳です（REVIEW 22 の J1-3・J2-6。訳の誤りではない）。1.5 では替えません（新しいキーでも ja を替えると、9 言語の訳し直しと R と判定がもう一度要る）。TestFlight で見て気になったら、後の版で中立の動詞（ja「この回だけ変えます」、en Only this event will be changed など）に替えます。
- 繰り返しの問いの文（12）の es・it・pt-BR の los demás・gli altri・os outros（「ほかのもの」だけ）は、題名 `recurrence.title` と 1 文目の este evento などを受けて「ほかの回」と読める、と判定 J1 は ○ にしました（REVIEW 22 の J1-4。R の気づき 4）。替えるなら los demás de la serie・gli altri della serie・os outros da série で、R と判定がもう一度要ります。今のままにしています。
- 「この予定は変更できません」（9）は、招待された予定には、アプリが守る事より決まりを言う字です。編集画面では今も招待された予定の時刻を変えられます（契約 §3.9・§1.4 の穴。1.5 では直さない）。購読しているカレンダーと誕生日のカレンダーには字どおりです（REVIEW 22 の J2-5。扱いはリードが決める）。
- 元を見ない逆翻訳と判定: 店と Web の文は `REVIEW.md` の 23 で済みました（2026-12-02。× 0。判定の後に、この節の 6・15・22・24 行目の注と字、26 行目、上の「決めたこと」の 2 か所を直した）。**アプリの新しい 18 キーは `REVIEW.md` の 22 で済みました**（2026-12-02。R3 の元を見ない逆翻訳 f918b63、判定 J1・J2。162 行とも 2 役で ○、× 0、判定の後に替えた訳は無い。9.2 の表の字は今の訳のまま）。判定の後に、この節では「決めたこと」の 8 の注（疑似の言語の行の数、前の半分の動詞の範囲）と幅の点（J2 の測った幅）、この「確かめていないこと」の 3 つの点を足しました。

## 10. 1.4.5 の語（iOS の低電力モードと省データモードの名前）

[R1_4_5_CONTRACT.md](../R1_4_5_CONTRACT.md) §7.2（新機能の文）・§7.3（審査メモ）・§7.4（SUPPORT）で使う、iOS の画面の名前です（2026-12-04 00:57 に足した。書いた人は文書の役、決めはリード）。§3 と同じく、Apple のサポート記事の各言語版の語に合わせます（[M7B_CONTRACT.md](../M7B_CONTRACT.md) §6.1 の 4）。アプリの字には無い語で、新機能の文の 1 つ目の点の括弧、審査メモの英語、SUPPORT 日英の「同期しない」の 4 の括弧だけで使います。番号が §10 なのは、§9 を 1.5（枝 `r15`）が使うためです（契約 §7.2）。

| 日本語（Apple の日本語の名前） | en-US | de-DE | fr-FR | it | es-ES | es-MX | pt-BR | pt-PT | zh-Hans | zh-Hant | ko |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 低電力モード | Low Power Mode | Stromsparmodus | mode Économie d’énergie | modalità Risparmio energetico | modo de bajo consumo | modo Ahorrar batería | Modo Pouca Energia | Modo de baixo consumo | 低电量模式 | 低耗電模式 | 저전력 모드 |
| 省データモード | Low Data Mode | Datensparmodus | mode Faibles données | modalità Consumo limitato di dati | modo de datos reducidos | modo Ahorrar datos | Modo de Economia de Dados | Modo de dados reduzidos | 低数据模式 | 低數據模式 | 저데이터 모드 |

読んだ記事:

| 語 | 日本語（リードが 2026-12-04 00:47 JST に読んだ） | ほかの言語（役 N が 2026-12-03 15:30 ごろ JST に読んだ。`<loc>` は [PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) §1.2） |
| --- | --- | --- |
| 低電力モード | https://support.apple.com/ja-jp/101604（題「iPhoneやiPadで低電力モードを使ってバッテリーを長持ちさせる」。「低電力モード」が 21 回） | `https://support.apple.com/<loc>/101604` と、iPhone・iPad の使い方の電力モードのページ |
| 省データモード | https://support.apple.com/ja-jp/102433（題「iPhoneやiPadで省データモードを使う」。「省データモード」が 20 回、「低データモード」は 0 回） | `https://support.apple.com/<loc>/102433` と、iPhone の使い方のモバイルデータ通信のページ |

### 決めたこと

- **日本語は「省データモード」です**（「低データモード」ではない）。1.4.5 の契約の本文は「低データモード」と書いていますが、Apple の日本語の記事に無い字なので、店の文（`docs/store/ja/whatsnew.txt`・`source-ja/whatsnew.txt`）と SUPPORT の日本語は Apple の字にしました（[PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) §1.1 の (f)。契約の本文は書き直さず、契約 §13 の第 4 版への注で読み替える）。低電力モードは Apple の字と同じです。
- 表の各言語の字は、店の新機能の文に入っている字です（11 のフォルダの `whatsnew.txt` に 1 回ずつあることを機械で照らした）。大文字と小文字は Apple の記事の文の中の形にそろえ、es-ES の「modo de datos reducidos」だけは、Apple の記事の「Modo」（M が大文字）でなく、同じ括弧の「modo de bajo consumo」とそろえた小文字です（[R1_4_5.md](../R1_4_5.md) の 0j-63）。
- en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しです。Apple のカナダのフランス語は省データモードを「mode de données réduites」と言いますが、fr-CA にフォルダは作りません（[R1_4_5.md](../R1_4_5.md) の 0j-62）。
- zh-Hant は台湾・香港とも「低耗電模式」です（香港の iPhone の使い方の 1 ページだけ、手順が「低電量模式」。PROPOSALS §1.2）。
- 英語の審査メモと SUPPORT.en は Low Power Mode・Low Data Mode（「Low Power or Low Data Mode」の形もある）で、この表の en-US と同じ名前です。

### 確かめていないこと

- 日本語以外の 11 の言語の名前は、役 N が 2026-12-03 に Apple の記事で読んだ字で、この節を足した時には読み直していません。iOS の画面そのものは見ていません。
- 母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

## 11. 1.5.1 の語（雲のボタン・画面の上の・予定を取りに行くよう頼む。規約の改定のお知らせの語は使わない（L51））

[R1_5_1_CONTRACT.md](../R1_5_1_CONTRACT.md) §7.1 の語です（2026-12-09、書いた人は D1 の役 X、枝 `r151-w-x`）。使う所は、アプリの新しい 9 キー（`app-U.json`。設定 › 同期 の脚注の一文 `sync.footer.events` と、規約の改定のお知らせの 8 キー）です。D2 の新機能の文（契約 §7.2）と SUPPORT の英語（§7.4）も、この語にそろえます。雲のボタンの語は契約 §7.1 の字で、1.4.5 の店の文の語（[PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) の ☁・⚙ の行）と同じです。利用規約・プライバシーポリシー・サブスクリプション・解約は、アプリの今の字（`settings.info.terms`・`settings.info.privacy`・§2・§3）にそろえました。訳し戻しは R が `REVIEW.md` §25 に書きます。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

> **L51（2026-12-10、契約の第 4 版・0k-43）**: 規約の改定のお知らせを 1.5.1 から外した（Google と直につなぐ件は番号なしで保留）。アプリの新しいキーは `sync.footer.events` の 1 つだけになり、お知らせの 8 キーは消した。1.5.1 で使う語は 11.1 の 1〜3 だけ（`sync.footer.events`・店の新機能の文・SUPPORT）。4〜13 の語と、お知らせのための決めたこと・確かめていないことは 11.2 に移した（使わない。Google と直につなぐ件を再開する時の材料として残す）。

### 11.1 語

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. 雲のボタン（☁。記号を書かず言葉で書く） | the cloud button | 云朵按钮 | 雲朵按鈕 | 구름 버튼 | le bouton en forme de nuage | die Wolken-Schaltfläche | el botón de la nube | il pulsante a forma di nuvola | o botão da nuvem |
| 2. 画面の上の（雲のボタンの場所） | at the top of the screen | 屏幕顶部的 | 螢幕頂端的 | 화면 위쪽의 | en haut de l’écran | oben auf dem Bildschirm | en la parte superior de la pantalla | in alto sullo schermo | no alto da tela |
| 3. 予定を取りに行くよう（iOS・iPadOS に）頼む | ask iOS or iPadOS to fetch events | 请求 iOS 或 iPadOS 获取日程 | 請求 iOS 或 iPadOS 擷取行程 | iOS나 iPadOS에 일정을 가져오도록 요청하다 | demander à iOS ou iPadOS de récupérer les évènements | iOS oder iPadOS bitten, die Termine abzurufen | pedir a iOS o iPadOS que obtenga los eventos | chiedere a iOS o iPadOS di recuperare gli eventi | pedir ao iOS ou ao iPadOS que busque os eventos |

### 確かめていないこと

- 母語の人の確認は無い（上の「正直に書くこと」）。

### 11.2 使わない（L51）

規約の改定のお知らせ（8 キー）・店の新機能の文の前の 4 つ目の点・SUPPORT のお知らせのための語と決めたこと（2026-12-09 に書いた時のまま）。1.5.1 では使わない。

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 4. 日本時間 | Japan time | 日本时间 | 日本時間 | 일본 시간 | heure du Japon | japanische Zeit | hora de Japón | ora del Giappone | horário do Japão |
| 5. （規約を）改定する | change（the Terms … will change） | 修订 | 修訂 | 개정되다 | changer | sich ändern | cambiar | cambiare | mudar |
| 6. 規約の改定のお知らせ（シートの題名と 設定 › 情報 の行） | Changes to the Terms | 条款修订通知 | 條款修訂通知 | 약관 개정 안내 | Modification des conditions | Änderungen der Bedingungen | Cambios en las condiciones | Modifiche alle condizioni | Alterações nos termos |
| 7. 改定後の利用規約 | New Terms of Service | 修订后的服务条款 | 修訂後的服務條款 | 개정된 서비스 약관 | Nouvelles Conditions de service | Neue Nutzungsbedingungen des Dienstes | Nuevas Condiciones del servicio | Nuove Condizioni del servizio | Novos Termos de Serviço |
| 8. 改定後のプライバシーポリシー | New Privacy Policy | 修订后的隐私政策 | 修訂後的隱私權政策 | 개정된 개인정보 처리방침 | Nouvelle Politique de confidentialité | Neue Datenschutzerklärung | Nueva Política de privacidad | Nuova Informativa sulla privacy | Nova Política de Privacidade |
| 9. 内容を見る（行の右のボタン） | Details | 查看内容 | 查看內容 | 내용 보기 | Détails | Details | Detalles | Dettagli | Detalhes |
| 10. 任意（の機能） | optional | 可选 | 可選用 | 선택 사항 | facultative | optional | opcional | facoltativa | opcional |
| 11. この機能のある版のアプリでだけ使えます | only in a version of the app that offers it | 仅在具备此功能的 App 版本中可用 | 僅在具備此功能的 App 版本中可使用 | 이 기능이 있는 버전의 앱에서만 쓸 수 있어요 | utilisable seulement dans une version de l’app qui la propose | nur in einer Version der App nutzbar, die diese Funktion hat | solo se puede usar en una versión de la app que tenga esta función | utilizzabile solo in una versione dell’app che la offra | só pode ser usado em uma versão do app que tenha esse recurso |
| 12. （施行日）から（設定の行の右） | From %@ | %@起 | %@起 | %@부터 | À partir du %@ | Ab %@ | A partir del %@ | Dal %@ | A partir de %@ |
| 13. （利用規約）第 11 条 | Article 11 | 第 11 条 | 第 11 條 | 제11조 | article 11 | Artikel 11 | artículo 11 | articolo 11 | artigo 11 |

**決めたこと（お知らせのため。使わない）**

- **利用規約とプライバシーポリシーの名前は、設定 › 情報 の行の字にそろえました**（`settings.info.terms`・`settings.info.privacy`。シートのボタンと本文）。de の設定の行は「Nutzungsbedingungen des Dienstes」で、Apple の使用許諾の行「Nutzungsbedingungen (Apple Standard-EULA)」（`kit.legal.appleEULATitle`）と分けています。**紙の上の 1 行（`notice.terms.banner`）だけは、行の幅のため短い「Nutzungsbedingungen」にしました**（日付を入れて 116 字 → 103 字。en は 90 字）。Apple の使用許諾と取り違えて読まれないかは、R とリードが見てください。
- 「規約の改定のお知らせ」は en「Changes to the Terms」にそろえ、de・es・fr・it・pt-BR は利用規約とプライバシーポリシーの両方を指せる「条件」の語（Bedingungen・condiciones・conditions・condizioni・termos）にしました。ko・zh は「約款・条項の改定の案内・通知」です。シートの題名と設定の行は同じ字です。
- 「内容を見る」は、en「Details」と同じく名詞にしました（行の右のボタンが短いほど、字が 3 行に入りやすいため）。ko・zh は「内容を見る」の形です。
- es・fr・it・pt-BR の紙の上の行と本文の 1 段落目は、決まった日のことを言う今の形（cambian・changent・cambiano・mudam）です。ja「改定します」・en「will change」と同じ意味で、少し短くなります。
- 「この機能のある版のアプリでだけ使えます」は、後の版が出ると約束して読める語（later・später・prochaine・próxima・futura・이후 버전・以后的版本 など）を使いません。es・fr・it・pt-BR は接続法（que tenga・qui la propose・che la offra・que tenha）で、そういう版があると言い切りません（契約 §7.1）。
- 「改定の日以後」は当日を含みます。zh は「当天及以后」「當天及以後」（当日とその後）と書き、de は「ab dem Tag der Änderung」、es・fr・it・pt-BR は「a partir de」の形です。
- 「（日本時間）」は紙の上の行と本文の 1 段落目に書き、設定の行の右の字には書きません（契約 §3.11）。
- 閉じるは今の `event.close` の字です（契約 §7.1）。

**確かめていないこと（お知らせのため。使わない）**

- 紙の上の行の字が「…」で切れないか（行の数は幅で決まる。L49）、シートと設定の行の字が切れないかは、お知らせの写真（契約 §5.5、0k-29）で目で見ます。日付を入れた字の長さは、en 90 字に対して de 103・es 106・fr 107・it 105・pt-BR 102 です（全角を 2 と数えて ja 73・ko 72・zh 54〜56）。
- 日付の字（`TermsNotice.dateText`。DateFormatter の `.long`）の形は、各言語で「15. Februar 2027」「15 de febrero de 2027」「15 février 2027」「15 febbraio 2027」「2027년 2월 15일」「15 de fevereiro de 2027」「2027年2月15日」の見込みで訳しました【推定】。施行日が 1 日の時（2027-03-01 に替えた時）は、fr「1er」・it「1º」・pt-BR「1º」の形にならず「1 mars 2027」などのままになる見込みです（文としては読める）。

## 12. 1.6 の語（繰り返し・終わり・カスタム・1 回だけ変えた回・1 回だけ消した回・前の回と後の回・最初の回）

[R1_6_CONTRACT.md](../R1_6_CONTRACT.md) §7.1 の語です（2026-12-18、書いた人は D1 の役 X、枝 `r16-w-x`）。契約 §7.1 は「`docs/i18n/GLOSSARY.md` §11 に足す」と書いていますが、§11 は 1.5.1 の語の節なので、1.6 の語はこの新しい §12 に書きました（§11 の表と決めたことは替えていません）。使う所は、アプリの新しい 26 キー（`app-S.json`。予定のシートの「繰り返し」「終わり」の行・注記、保存の前の赤い字と保存できない時の字、繰り返しを変える時とやめる時の問いの文）、新機能の文（契約 §7.2）、審査メモの英語（§7.3）、SUPPORT（§7.4）です。en は契約の字です（iOS のカレンダーの字にそろえた字。契約 0m-11。アポストロフィだけ、アプリの en の字にそろえて ’ にしました）。ただし D2 の逆翻訳の後、en の 6 キー（`event.error.repeatEndBeforeStart`・`event.error.repeatMonthEndBlocked`・`event.error.repeatChanged`・`event.repeat.note.detached`・`recurrence.message.rule`・`recurrence.message.ruleOff`）は字を直しました（下の「決めたこと」の最後の点。契約 §7.1 の en の字も D2 で合わせました。契約 §13 の「第 2 版の直し（4）」）。今のアプリの語（予定・この回だけ・以降すべて・キャンセル・「カレンダー」のアプリ・§9 の 19 行目の出席者のいる予定）は今の字にそろえました。訳し戻しと判定は `REVIEW.md` の 27（アプリの 26 キー）と 28（店の文・審査メモ・SUPPORT）です（D2。元を見ない逆翻訳ではない）。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

**本人のお尋ね 1〜3（契約 §0.3）は、2026-12-18 に本人が 3 つとも既定と答えました（`R1_6.md` の L10）。この節は既定のとおりです**: お尋ね 1 は「てがきカレンダーの画面に行を足す」、お尋ね 2 は「ほかのアプリで作ったカスタムの繰り返しを置き換えてよい」、お尋ね 3 は「このまま出す」（繰り返しを変える時とやめる時の問いの文に、1 回だけ変えた回と 1 回だけ消した回の一文を入れる）です。答えが既定と違ったときは、下の「決めたこと」の最後の点のとおりに直します。

### 12.1 語

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. 繰り返し（行の名前。`event.repeat`） | Repeat | 重复 | 重複 | 반복 | Répéter | Wiederholen | Repetir | Ripeti | Repetir |
| 2. 繰り返し（文の中の名詞） | repeat | 重复 | 重複 | 반복 | répétition | Wiederholung | repetición | ripetizione | repetição |
| 3. しない（繰り返しの選び。`event.repeat.never`） | Never | 永不 | 永不 | 안 함 | Jamais | Nie | Nunca | Mai | Nunca |
| 4. 毎日・毎週・2 週ごと・毎月・毎年（繰り返しの選び） | Every Day・Every Week・Every 2 Weeks・Every Month・Every Year | 每天・每周・每 2 周・每月・每年 | 每天・每週・每 2 週・每月・每年 | 매일・매주・2주마다・매월・매년 | Tous les jours・Toutes les semaines・Toutes les 2 semaines・Tous les mois・Tous les ans | Jeden Tag・Jede Woche・Alle 2 Wochen・Jeden Monat・Jedes Jahr | Cada día・Cada semana・Cada 2 semanas・Cada mes・Cada año | Ogni giorno・Ogni settimana・Ogni 2 settimane・Ogni mese・Ogni anno | Todos os dias・Todas as semanas・A cada 2 semanas・Todos os meses・Todos os anos |
| 5. カスタム（ほかのアプリで作った、6 つで表せない繰り返し。`event.repeat.custom`） | Custom | 自定义 | 自訂 | 사용자 지정 | Personnalisé | Benutzerdefiniert | Personalizado | Personalizzato | Personalizado |
| 6. 終わり（繰り返しの。行の名前。`event.repeat.end`） | End Repeat | 结束重复 | 結束重複 | 반복 종료 | Fin de la répétition | Wiederholung beenden | Fin de la repetición | Fine ripetizione | Fim da repetição |
| 7. なし・日付・回数（終わりの選び） | Never・On Date・After | 永不・日期・次数 | 永不・日期・次數 | 안 함・날짜・횟수 | Jamais・À une date・Après | Nie・Am Datum・Nach | Nunca・En una fecha・Después de | Mai・In una data・Dopo | Nunca・Em uma data・Após |
| 8. N 回（回数の行。`event.repeat.end.times.one`／`.other`） | %@ time／%@ times | %@ 次 | %@ 次 | %@회 | %@ fois | %@ Mal | %@ vez／%@ veces | %@ volta／%@ volte | %@ vez／%@ vezes |
| 9. この回（開いた回） | this event | 此次（日程） | 此次（行程） | 이번 일정 | cet évènement | dieser Termin | este evento | questo evento | este evento |
| 10. 前の回・後の回（開いた回より前・後の回） | earlier events・later events | 之前的日程・此次之后的日程 | 之前的行程・此次之後的行程 | 이전 일정・이번 일정 이후의 일정 | les évènements précédents・les évènements suivants | frühere Termine・spätere Termine | los eventos anteriores・los eventos posteriores | gli eventi precedenti・gli eventi successivi | os eventos anteriores・os eventos seguintes |
| 11. 1 回だけ変えた回（「この回だけ」で直した回・指で動かした回） | events that were changed individually | 单独更改过的日程 | 單獨更改過的行程 | 따로 변경한 일정 | évènements modifiés individuellement | einzeln geänderte Termine | eventos que se cambiaron por separado | eventi modificati singolarmente | eventos alterados individualmente |
| 12. 1 回だけ消した回（「この回だけ」で消した回） | events that were deleted individually | 单独删除过的日程 | 單獨刪除過的行程 | 따로 삭제한 일정 | évènements supprimés individuellement | einzeln gelöschte Termine | eventos que se eliminaron por separado | eventi eliminati singolarmente | eventos apagados individualmente |
| 13. 最初の回 | the first event of the series | 该系列的第一次日程 | 該系列的第一次行程 | 첫 번째 일정 | le premier évènement de la série | der erste Termin der Serie | el primer evento de la serie | il primo evento della serie | o primeiro evento da série |
| 14. 途中の回（最初でない回） | a later event | 之后的某次日程 | 之後的某次行程 | 중간 회차 | un évènement ultérieur | ein späterer Termin | un evento posterior | un evento successivo | um evento posterior |
| 15. 繰り返しをやめる（「しない」にする） | stop the repeat | 停止重复 | 停止重複 | 반복을 중단하다 | arrêter la répétition | die Wiederholung aufheben | dejar de repetir el evento | interrompere la ripetizione | parar a repetição |
| 16. 月の最後の日に寄った回（29〜31 日の毎月・2 月 29 日の毎年の、その日の無い月の回） | an event that falls on the last day of a shorter month | 落在较短月份最后一天的日程 | 落在較短月份最後一天的行程 | 더 짧은 달의 마지막 날에 놓인 회차 | évènement qui tombe le dernier jour d’un mois plus court | auf den letzten Tag eines kürzeren Monats fallender Termin | evento que cae el último día de un mes más corto | evento che cade l’ultimo giorno di un mese più corto | evento que cai no último dia de um mês mais curto |
| 17. 細かい暦の決まり（旧暦など） | calendar rules | 较复杂的日期规则 | 較複雜的日期規則 | 세부적인 달력 규칙 | règles de calendrier | Kalenderregeln | reglas de calendario | regole di calendario | regras de calendário |
| 18. 出席者のいる予定（§9 の 19 行目と同じ字。招待のある予定の注記 `event.repeat.note.locked` に使う） | events with invitees | 有受邀人的日程 | 有受邀者的行程 | 참석자가 있는 일정 | évènements avec des invités | Termine mit eingeladenen Personen | eventos con invitados | eventi con invitati | eventos com convidados |
| 19. 「カレンダー」のアプリ（Apple のアプリ。今の `onboarding.account.text` の字） | the Calendar app | “日历”App | 「行事曆」App | ‘캘린더’ 앱 | l’app Calendrier | die App „Kalender“ | la app Calendario | l’app Calendario | o app Calendário |
| 20. 以降すべて（今の `recurrence.futureEvents`。字は替えない。§9 の 16 行目） | This and Future Events | 此次及以后 | 此次及之後 | 이후 모두 | Celui-ci et les suivants | Dieser und alle folgenden | Este y los siguientes | Questo e i successivi | Este e os seguintes |

### 決めたこと

- **行の名前と選びは、en と同じく各言語の iOS のカレンダーの字に近づけました**（「繰り返し」「終わり」と、その選び）。ja だけは契約の決め（0m-11）で、iOS の「隔週」「繰り返しの終了」より短い・分かりやすい字です。
- **「2 週ごと」は、どの言語も「2 週ごと」の字どおりの形にしました**（Every 2 Weeks・Alle 2 Wochen・Toutes les 2 semaines・Cada 2 semanas・Ogni 2 settimane・A cada 2 semanas・2주마다・每 2 周・每 2 週）。ko の 격주、zh の 隔周・隔週 のような「1 語の隔週」は使いません（ja が「隔週」を使わない決め（0m-11）に合わせ、数字の 2 で en とそろえました）。数字とほかの字の間の空白は、今の訳の「每 15 分钟」「15분마다」の形です。
- **「終わり」の「回数」は、de・es・fr・it・pt-BR は en の After にそろえて前置詞だけ（Nach・Después de・Après・Dopo・Após）、ko・zh は ja にそろえて名詞（횟수・次数・次數）にしました。** 回数を選ぶと、その下の行に「10 Mal」「10 veces」「10 fois」「10 volte」「10 vezes」が出て、2 つの行を続けて「Nach / 10 Mal」と読む形です（Apple のカレンダーの「After 10 times」と同じ組み）。ko・zh は前置詞の形が 1 語で立たないので、名詞にしました。
- **回数の字（N 回）は .one／.other の組です**（契約 §7.1。L-4）。ko・zh-Hans・zh-Hant は 2 つが同じ字です。fr は 1 も 2 以上も fois、de は Mal です。回数は 2〜999 なので .one は出ません。
- **「1 回だけ変えた回」は、「この回だけ」で直した回と指で動かした回の両方を指します。** en changed individually（D2 で on their own から替えた。「ひとりでに変わった」とも読めるため）、de einzeln geändert、fr modifié individuellement、it modificato singolarmente、pt-BR alterado individualmente、es se cambió por separado、ko 따로 변경한、zh 单独更改过・單獨更改過。切り離された回の注記（`event.repeat.note.detached`）と問いの文（`recurrence.message.rule`・`ruleOff`）で同じ語です。「1 回だけ消した回」も同じ組み（deleted individually・einzeln gelöscht・supprimé individuellement・eliminato singolarmente・apagado individualmente・se eliminó por separado・따로 삭제한・单独删除过・單獨刪除過）です。
- **`recurrence.message.rule` の最後の文は、en と同じく「この回の後で」消した回と書きました**（ja は「1 回だけ消した回が戻る事もあります。」で、前の文の「この回の後で」を受けています。en は Later events that were deleted individually）。試しでは、戻るのは開いた回より後に消した回だけでした（契約 §3.6、P0-30）。de Spätere Termine, die einzeln gelöscht wurden、fr Les évènements suivants supprimés individuellement、ko 이번 일정 이후의 일정 중 따로 삭제한 일정、zh 此次之后单独删除过的日程・此次之後單獨刪除過的行程 など。
- **招待のある予定の注記（`event.repeat.note.locked`）は、en と同じく §9 の 19 行目「出席者のいる予定」の字にしました**（招待された予定も、出席者のいる予定です）。
- **`event.error.repeatEndBeforeStart` は、ja に無い「繰り返しの」を 9 言語で足しました**（en The repeat must end on or after the event’s start date.・Enddatum der Wiederholung・fecha de fin de la repetición・date de fin de la répétition・data di fine della ripetizione・data de término da repetição・반복 종료일・重复的结束日期・重複的結束日期）。今の `event.error.endDayBeforeStart`（予定の終了の日。en The end date must be on or after the start date）とほぼ同じ字になり、どちらの誤りか分かりにくいためです。en は D1 では契約の字（The end date must be on or after the start date.）で、endDayBeforeStart と最後の句点だけが違ったので、D2 で直しました（D1 の見直しの指摘 9）。endDayBeforeStart は替えません。ja の「終わりの日」は「終わり」の行の日付です（ja の endDayBeforeStart は「終了日は開始日以降にしてください」で、字が違います）。
- **ラベルの引用は、その言語のアプリの字です**: `event.repeat.note.future` の「以降すべて」は `recurrence.futureEvents`（「Dieser und alle folgenden」など）、`event.error.repeatMonthEndBlocked` の「毎月」「毎年」は `event.repeat.monthly`・`yearly` の字を、§1 の引用符で囲みました（en も D2 で “Every Month”・“Every Year” と囲みました）。「カレンダー」のアプリは今の `onboarding.account.text` の字です。
- **fr は、« » の内側と「:」の前に、改行しない空白（U+00A0）を入れました**（今の訳と同じ）。
- 丁寧さは §1 の表のとおりです（de Sie・es usted・it Lei・ko 해요체・pt-BR você・zh 你の形で命令にしない「请…」）。
- **お尋ねの答えが既定と違ったとき**: お尋ね 1 がほかの道（Apple の予定の画面）なら、新しいキーの多くは使われなくなります（キーを消すかはリードが決める）。お尋ね 2 がほかの道なら、`event.repeat.note.custom` の後ろの文（ほかの選びにすると置き換わる）を、10 言語とも外します。お尋ね 3 がほかの道なら、契約 §7.1 のとおり `recurrence.message.rule` の最後の一文を外し、案 F のキーを足します（版を上げる）。どれも ja を替えるので、9 言語の訳し直しと R の訳し戻しがもう一度要ります。
- **D2 の逆翻訳で直した字（2026-12-19。R の逆翻訳 3 つ: de・fr・it・es、ko・zh-Hans・zh-Hant、en・pt-BR）**: ja は替えていません（jaSha1 も同じ）。(1) 「月の最後の日に寄った回」は、自分で指で動かした回や、だれかが置いた回と読めないよう、「動かされた」「置かれた」の語をやめ、「その日に当たる」の語にしました（en falls on・de fällt auf・fr tombe・it cade・es cae・pt-BR cai・ko 놓인。zh 落在 は前からこの形です。de・fr は D2 の見直しの nit で gelegt・placé から替えました）。de は「毎月」「毎年」の「のまま」が抜けていたので solange … beibehalten wird、ko・zh は「月の日どおりの回」を 제날짜에 있는・日期未调整的・日期未調整的 にしました。(2) en の「1 回だけ変えた回・消した回」は on their own をやめ individually に（アプリの字・SUPPORT の英語とも）。(3) zh の「細かい暦の決まり」は 历法・曆法（旧暦のような暦の体系だけを指す）をやめ、ほかのアプリの 2 週ごと以上の細かい繰り返しにも当たる 较复杂的日期规则・較複雜的日期規則 に。(4) 「繰り返しをやめる」は、de が「終わり」の行の名前（Wiederholung beenden）と同じ字だったので aufheben に、ko は 중단하다 に、es は目的語を足して dejar de repetir el evento に。(5) そのほか: en `event.error.repeatEndBeforeStart`（上の点）と `event.error.repeatChanged`（Close this screen and open the event again）、ko `event.repeat.note.count`（세요 が「数えてください」とも読めるので 계산돼요）と `recurrence.message.rule`（置き換わる は 대체돼요）、zh `recurrence.message.rule`（将改为新的重复。`event.repeat.note.custom` と同じ形）、fr `recurrence.message.rule`・`ruleOff` の 1 文目、pt-BR `event.repeat.note.custom`（esta repetição será substituída）と `event.repeat.note.future`。新機能の文は、es・pt-BR・pt-PT・ko・zh の 1 つ目の点の「終わり」を、アプリの行の名前（Fin de la repetición・Fim da repetição・반복 종료・结束重复・結束重複）で引くようにしました。ko の 2 つ目の点の 연 일정（「年の予定」とも読める）は 열어 둔 일정 に、zh の 2 つ目の点は 将改为新的重复・將改為新的重複 にしました。D2 の見直しの nit で、de-DE・fr-FR（fr-CA も）・it の 1 つ目の点の「終わり」も同じ形（Unter „Wiederholung beenden“・Dans « Fin de la répétition »・In “Fine ripetizione”）にし、16 の地域で書き方をそろえました。

### 確かめていないこと

- **各言語の iOS のカレンダーの字は、Apple の記事で確かめていません**（この段ではウェブを読んでいません）。en は契約の字です（ただし 6 キーは D2 で直しました。上の頭の段）。ほかの言語の「繰り返し」「終わり」の行の名前と選び（Wiederholen・Wiederholung beenden・Jeden Tag・Am Datum・Benutzerdefiniert、Répéter・Fin de la répétition・Personnalisé、Repetir・Fin de la repetición・Personalizado、Ripeti・Fine ripetizione・Personalizzato、Repetir・Fim da repetição・Personalizado、반복・반복 종료・사용자 지정、重复・结束重复・自定义、重複・結束重複・自訂）は、覚えている iOS の字と、その言語の普段の語から書きました。D1 の後の手元の通し（契約 §8.1）か §9 の字の通しで、シミュレータの「カレンダー」のアプリをその言語で開けば見比べられます（違っても、意味は通じる字です）。
- de・fr・es の長い行（Wiederholung beenden と Am Datum、Fin de la répétition と À une date、Fin de la repetición と En una fecha）が iPhone で切れないかは、写真の段の de の 4 枚（契約 §6.1・§7.1）と TestFlight で見ます。問いの文（`confirmationDialog`）と赤い字は写真には写りません（写真の段「Repeat sheet shots (1.6)」が撮るのは create-weekly と edit-custom だけ）。いちばん長い問いの文は `recurrence.message.rule` の fr・pt-BR の 294 字（es 292・de 290・it 290）、いちばん長い赤い字は `event.error.repeatMonthEndBlocked` の de の 254 字（fr 231）です（D2 の見直しの後）。この 2 つは、D3 の §9 の字の通し（契約 §8.1）で、iPhone を de と fr にして 1 回ずつ見ます（問いの文は 31 日の毎月の途中の回を「2 週ごと」にする時、赤い字は P0-36 の形で出ます）。
- 「終わり」の「回数」の前置詞だけの選び（Nach・Après・Después de・Dopo・Após）が、メニューの中で 1 つで読みにくくないか。

## 14. 1.8 の語（カード・余白・終日の欄・書類・目次・いまここ・元のページ）

[R1_8_CONTRACT.md](../R1_8_CONTRACT.md) §7.1 の語です（2026-12-23、書いた人は D2 の役 X、枝 `r18-w-xt`）。使う所は、カードのキー（`app-D.json`・`app-F.json`・`app-P.json` の 50 行）と、ページの呼び方（`kit-K.json` の `kit.budget.page.weekBand`・`dayBand`・`dayCard`・`eventCard`）です。D2 で足すキー（`band.*`・`day.spoken.*`・`relief.*`）も、この表の語を使ってください。訳し戻しと判定は `REVIEW.md` の 31 です（元を見ない逆翻訳は 31.13）。母語の人の確認が無いことは、上の「正直に書くこと」のとおりです。

### 14.1 語

| 日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1. カード（日や予定を押すと開く、中身の一覧） | card | 卡片 | 卡片 | 카드 | fiche | Karte（合成語 Tageskarte・Terminkarte） | tarjeta | scheda | cartão |
| 2. 日のカード・予定のカード | day card・event card | 日卡片・日程卡片 | 日卡片・行程卡片 | 일 카드・일정 카드 | fiche du jour・fiche d’évènement | Tageskarte・Terminkarte | tarjeta del día・tarjeta de un evento | scheda del giorno・scheda di un evento | cartão do dia・cartão de um evento |
| 3. 余白（カードの下の、書ける所。`card.margin`） | Margin | 空白处 | 空白處 | 여백 | Marge | Rand | Margen | Margine | Margem |
| 4. 終日の欄（週・日のページの上の、終日の予定の所。`card.source.band`） | all-day area（row・band と書かない） | 全天栏 | 整天欄 | 종일 칸 | zone « Journée entière » | Bereich „Ganztägig“ | zona de todo el día | area “Tutto il giorno” | área de dia inteiro |
| 5. 年・月・週・日のページ（`card.source.*`） | Year・Month・Week・Day Page | 年・月・周・日页面 | 年・月・週・日頁面 | 연・월・주・일 페이지 | Page de l’année・du mois・de la semaine・du jour | Jahres-・Monats-・Wochen-・Tagesseite | Página del año・del mes・de la semana・del día | Pagina dell’anno・del mese・della settimana・del giorno | Página do ano・do mês・da semana・do dia |
| 6. この日のページへ（`card.toDayPage`） | Go to This Day’s Page | 前往当天页面 | 前往當天頁面 | 이날의 페이지로 이동 | Aller à la page du jour | Zur Tagesseite | Ir a la página del día | Alla pagina del giorno | Ir à página do dia |
| 7. 元のページで見る・紙の上で見る | Show on Original Page・Show on the Paper | 在原页面中查看・在纸上查看 | 在原頁面中檢視・在紙上檢視 | 원래 페이지에서 보기・종이 위에서 보기 | Afficher sur la page d’origine・Afficher sur le papier | Auf der Originalseite anzeigen・Auf dem Papier anzeigen | Ver en la página original・Ver en el papel | Mostra nella pagina originale・Mostra sulla carta | Ver na página original・Ver no papel |
| 8. 書類（貼った PDF。iOS の字） | document | 文稿 | 文件 | 문서 | document | Dokument | documento | documento | documento |
| 9. 目次（長いメモの見出しの一覧） | Contents | 目录 | 目錄 | 목차 | Sommaire | Inhaltsverzeichnis | Índice | Indice | Índice |
| 10. いまここ（長いメモの、今の時刻の所の印） | Now | 现在到这里 | 現在到這裡 | 지금 여기 | Ici maintenant | Jetzt hier | Ahora aquí | Ora qui | Agora aqui |
| 11. そばに書いたこと・ほかのページに書いたこと | Written Near This Event・Written on Other Pages | 写在旁边的内容・写在其他页面的内容 | 寫在旁邊的內容・寫在其他頁面的內容 | 옆에 쓴 내용・다른 페이지에 쓴 내용 | Écrit à côté・Écrit sur d’autres pages | Daneben geschrieben・Auf anderen Seiten geschrieben | Escrito al lado・Escrito en otras páginas | Scritto accanto・Scritto su altre pagine | Escrito ao lado・Escrito em outras páginas |
| 12. マップで開く（iOS の字） | Open in Maps | 在“地图”中打开 | 在「地圖」中打開 | 지도에서 열기 | Ouvrir dans Plans | In „Karten“ öffnen | Abrir en Mapas | Apri in Mappe | Abrir no app Mapas |
| 13. 開始時刻・n 前・n 後（予定の知らせ。iOS の字。ko・zh-Hant の 1 つ目だけは同じ意味のアプリの字） | At time of event・%@ before・%@ after | 日程开始时・%@前・%@后 | 行程開始時・%@前・%@後 | 시작 시간・%@ 전・%@ 후 | À l’heure de l’évènement・%@ avant・%@ après | Bei Terminbeginn・%@ vorher・%@ danach | A la hora del evento・%@ antes・%@ después | All’ora dell’evento・%@ prima・%@ dopo | Na hora do evento・%@ antes・%@ depois |
| 14. この予定の中身（読み上げの操作。`allday.bar.action.content`） | Event Contents | 此日程的内容 | 此行程的內容 | 이 일정의 내용 | Contenu de l’évènement | Inhalt des Termins | Contenido del evento | Contenuto dell’evento | Conteúdo do evento |
| 15. 立体のマス（設定 › 表示 のスイッチ。`relief.title`） | Raised Cells | 立体格子 | 立體格子 | 입체 칸 | Cases en relief | Felder mit 3D-Effekt | Casillas en relieve | Caselle in rilievo | Células em relevo |
| 16. 浮いた板（「立体のマス」がオンの時の、日や予定の見た目） | raised tiles | 浮起的方块 | 浮起的方塊 | 떠 있는 판 | tuiles en relief | leicht angehobene Kacheln | placas en relieve | tessere in rilievo | blocos em relevo |
| 17. 以前の終日欄の手書きを戻す（`relief.bandRestore.title`） | Restore Old All-Day Handwriting | 将以前的手写内容移回全天栏 | 將以前的手寫內容移回整天欄 | 이전 종일 칸의 손글씨 되돌리기 | Rétablir l’ancienne écriture manuscrite de « Journée entière » | Frühere Handschrift aus „Ganztägig“ zurückholen | Recuperar la escritura a mano antigua de la zona de todo el día | Ripristina la vecchia scrittura a mano di “Tutto il giorno” | Restaurar a escrita à mão antiga da área de dia inteiro |
| 18. この日の中身（項目のメニュー。`item.menu.dayContents`） | Contents of This Day | 这一天的内容 | 這一天的內容 | 이날의 내용 | Contenu de ce jour | Inhalt dieses Tages | Contenido de este día | Contenuto di questo giorno | Conteúdo deste dia |
| 19. 表示（設定の節。`relief.header`） | Display | 显示 | 顯示 | 화면 표시 | Affichage | Anzeige | Visualización | Visualizzazione | Exibição |
| 20. 戻す（昔の手書きを終日の欄へ。`band.restore.restore`） | Restore | 移回 | 移回 | 되돌리기 | Remettre | Zurückholen | Recuperar | Ripristina | Restaurar |
| 21. Apple のマップのサービス（`onboarding.access.text`・許可・プライバシーの文） | Apple’s Maps service | Apple 的地图服务 | Apple 的地圖服務 | Apple의 지도 서비스 | service de cartographie d’Apple | Kartendienst von Apple | servicio de mapas de Apple | servizio di mappe di Apple | serviço de mapas da Apple |
| 22. 手書きあり（読み上げの日。`day.spoken.ink`） | handwriting | 有手写内容 | 有手寫內容 | 손글씨 있음 | écriture manuscrite | Handschrift | escritura a mano | scrittura a mano | escrita à mão |

### 決めたこと

- **終日の欄の en は area です**（SUPPORT.en と §9 の語）。row は表の行、band はコードの中の名前なので、画面の字では使いません。
- **fr・it の「カード」は fiche・scheda です**。carte は「地図」、carta は「紙」とも読めます（予定のカードには小さな地図があり、アプリは「紙」の語を使う）。
- **de の「カードの余白」は、日付が付く所は Rand der Tageskarte・Rand einer Terminkarte**、短い札（`card.source.margin`）は Kartenrand です。
- **手書き・写真・文字の札・メモ・予定は、今のアプリの語です**（§2・1.7 のキー）。新しい語を作りません。
- 「済み」の札（`card.chip.done`）は、予定が終わった印です。en は Ended（Done は「済ませた」とも「閉じる」のボタンとも読めるため、訳を見ない読み手の確かめで替えた）、ほかの言語は iOS の「終了」の語（已结束・종료됨・Terminé・Beendet・Finalizado・Terminato・Encerrado）です。やる事を済ませた印ではありません。
- **fr の「戻す」のボタンは Remettre です**。Rétablir は ↷「やり直す」の語（`toolbar.redo`）で、隣の Annuler が ↶「取り消す」と同じ字だからです。設定の行の題（17）は Rétablir のままです。
- **「表示していないカレンダー」は、設定の「表示するカレンダー」（`settings.calendar.shown`）で外してあるカレンダー**です。訳は「表示されていない」と言い、「隠した」「無効」とは書きません（本人が外した物だけでなく、アプリが初めから外す物もあるため）。
- **場所の送り先は「Apple のマップのサービス」**と書き、「Apple」だけにしません（中国本土では一部をほかの会社が行うと、Apple の公開の文にあるため）。店の文（`docs/store/`）には、この名前を書きません（会社とサービスの名前を書かない決まり）。

### 確かめていないこと

- iOS の字は、手元の iOS 27.2 のシミュレータの字の表で読みました。Apple の記事では確かめていません。
- 大きな字（Dynamic Type）で、`card.toDayPage` と左の札が並んだ時の見た目。
