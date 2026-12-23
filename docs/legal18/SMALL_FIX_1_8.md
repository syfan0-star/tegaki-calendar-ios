# 1.8 の規約類の小さな直し（下書き。1.8 の公開の日に入れる）

> **対象の版: 1.8**（契約 [R1_8_CONTRACT.md](../R1_8_CONTRACT.md) §7.5、枝 `r18-plan` の 4d26689a）。**全部が下書き**で、この repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` にも Web のページにも、まだ何も入れていない。確認ページで日英の差を並べて見せ、本人の「この内容で入れてよい」（契約 §0.4 の 1）の後にだけ入れる。書いた人は D2 の前倒しの文の役と、その直しの役（2026-12-23、枝 `r18-w-text`、手元だけ）。
>
> **元の字**: 下の「今」の字は、1.7 の小さな直し（[SMALL_FIX_1_7.md](../legal17/SMALL_FIX_1_7.md)）の P1〜P4 が入った、枝 `r17-w-x2` の c08419ca の 2 つの文書。1.7 の公開の日に「最終更新」が替わるほかは、同じ字の見込み。
>
> **法律の判断はしていない**: 開発者が集める物は替わらない（「データの収集なし」のまま）ので、プライバシーポリシー §10 の「小さな文言の修正」と読んだ【推定。要確認。契約 §7.5】。ただし、予定の場所を Apple のマップのサービスへ送るのは 1.8 が初めてで、今の文には「送りません」「だけです」と書いた所がある（§3）。法律の専門の人には見てもらっていない。

---

## 1. 何を足すか（まとめ）

| # | 文書 | 所 | 中身 | 元 |
| --- | --- | --- | --- | --- |
| Q1 | プライバシーポリシー（日英） | §3 の「何をしないか」のすぐ下に新しい点 1 つ | 地図を出す時に、予定の場所が Apple のマップのサービスへ送られる事 | 契約 §7.5 の 1 行 |
| Q2 | 同 | 「最終更新」 | 1.8 の公開の日 | 契約 §7.5 |
| Q3・Q4・Q5 | 同 | 要約・§1・§3 の「何をしないか」 | Q1 と食い違う 3 つの文に、地図の時の例外を足す | 見直しの must（契約の行に無い）。**Q1 と一緒に入れる**。入れないと、同じ文書の中で食い違う |
| Q6 | 同 | §6 | **字を替えない**（下の §3） | 見直しの must |
| Q7 | 日本語だけ | 付録 B | 「収集」の考え方と、審査で聞かれた時の説明文に、同じ例外を足す | 見直しの must（Web のページに付録 B があるかは D5 で見る） |
| Q8 | アプリの字と、日本語の付録 B の写し | カレンダーの許可の画面の説明と、初めての案内 | 「外部には送りません」の文を、1.8 でも正しい文に替える。10 の言葉の案は §7 | 見直しの must。**この文書の外（アプリの字）なので、リードと本人が決める** |
| — | 利用規約（日英） | — | **替えない**（§4） | 契約 §7.5 の見込みのとおり |

---

## 2. 足す 1 行（Q1）と日付（Q2）

**Q1 日本語**（正本。§3 の「**何をしないか**」の点のすぐ下に、新しい点）

- 契約 §7.5 の字【見込み】: `予定のカードで地図を表示する時、予定の場所の文字列または座標が、地図の絵を作るために Apple のマップのサービスへ送られます（Apple のプライバシーポリシーが適用されます。開発者には送られません）。`
- **入れる字（案）**: `- **カードの地図について**（1.8 から）：日のカードや予定のカードに地図を出すとき、場所を探して地図の絵を作るために、予定の「場所」に書いてある文字や、その位置（座標）が、Apple のマップのサービスへ送られます。送られるのは、カードを開いたときの、そのカードの予定の場所だけです。開発者には送られません。`

**Q1 英語**（§3 の “What it is not used for” の点のすぐ下）

- **入れる字（案）**: `- **About the map on cards** (from version 1.8): When a day card or an event card shows a map, the text in the event's location and its coordinates (sometimes only one of them) are sent to Apple's Maps service to find the place and make the picture of the map. Only the places of the events on the card are sent, only when you open the card. They are not sent to the developer.`

契約の字から替えた所と訳:

- 「予定のカード」→「日のカードや予定のカード」: 日のカードの予定の欄にも同じ小さな地図が出る（契約 §3.6 の 1、`r18-w-int3` の `Views/Card/DayCardView.swift`）。
- 「文字列または座標」→「書いてある文字や、その位置（座標）」: 場所が字だけの時は、先に字を送って座標を探し、次にその座標で地図の絵を作るので、**両方が送られる事がある**（`Views/Card/CardMapView.swift` の `load`）。「場所」の欄に打った物は、住所でなくても（会議のリンクなど）そのまま送られるので、「場所の名前」ではなく「書いてある文字」とした。「文字列」「座標」だけでは技術の言葉なので、言い換えた。
- 「（Apple のプライバシーポリシーが適用されます）」は**外した**: SDK のヘッダー（`MKMapSnapshotter.h`・`MKMapSnapshotOptions.h`・`MKGeocodingRequest.h`・`CLGeocoder.h`）には、何が送られるか・どの決まりが当てはまるかの文が無く、この役は通信ができないので、Apple のページで確かめていない【未確認】。**確かめた後だけ**、日本語は「…Apple のマップのサービスへ送られます」の後に `（Apple のプライバシーポリシーが適用されます）`、英語は `the picture of the map` の後に ` (Apple's privacy policy applies)` を足す。契約の字に入っているので、確かめられなければ契約 §7.5 の字も直す。

**Q2 「最終更新」**: 日本語 `最終更新：【公開日】`（「2027年M月D日」の形）、英語 `Last updated: 【公開日】`（「Month D, 2027」の形）。日本の店で 1.8 が配信中になった日（日本時間）。`【公開日】` が 1 つでも残ったら入れない。

---

## 3. 食い違う文の直し（Q3〜Q7）

予定の全部ではなく、**場所だけ**が送られる事が、どの文でも一度で分かるようにした。

| # | 所 | 今の字 | 直した字（案） |
| --- | --- | --- | --- |
| Q3 ja | 要約 | `そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときを除きます。第 4 節）。` | `そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときと、カードに地図を出すために予定の場所だけを Apple へ送るときを除きます。第 3 節・第 4 節）。` |
| Q3 en | Summary | `but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose; see Section 4).` | `but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose, and when only the place of an event is sent to Apple to show a map on a card; see Sections 3 and 4).` |
| Q4 ja | §1 の 2 つ目の点 | `アプリが通信する相手は、Apple の iCloud（あなた自身の保存領域）と、Apple の App Store（購入の確認と、第 7 節の年齢の区分）だけです。` | `アプリが通信する相手は、Apple の iCloud（あなた自身の保存領域）と、Apple の App Store（購入の確認と、第 7 節の年齢の区分）と、Apple のマップのサービス（カードに地図を出すときの、予定の場所。第 3 節）だけです。` |
| Q4 en | 同 | `The App communicates only with Apple's iCloud (your own storage space) and Apple's App Store (to check purchases, and the age range in Section 7).` | `The App communicates only with Apple's iCloud (your own storage space), Apple's App Store (to check purchases, and the age range in Section 7) and Apple's Maps service (the place of an event, to show a map on a card; Section 3).` |
| Q5 ja | §3 の「何をしないか」 | `予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、` | `予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、カードに地図を出すときは、予定の場所だけが Apple へ送られます。下の「カードの地図について」をご覧ください。また、` |
| Q5 en | 同 | `(this does not cover you sending a PDF you made with “Export Handwriting” to the place you choose; the PDF contains the events on the page that is open (Section 4)).` | `(there are two exceptions: to show a map on a card, only the place of the event is sent to Apple, as described in the next item; and you can send a PDF you made with “Export Handwriting” to the place you choose, and the PDF contains the events on the page that is open (Section 4)).` |
| Q6 | §6 の 2 つ目の点 | `Apple の iCloud と App Store は、あなたと Apple との契約に基づいて動いています。` / `Apple's iCloud and App Store work under your agreement with Apple.` | **替えない**。マップのサービスが「あなたと Apple との契約に基づいて」動くとは、確かめていないので書かない。Apple のページで確かめた後だけ、この点の終わりに `地図のサービスには、Apple のプライバシーポリシーが適用されます。` / `Apple's privacy policy applies to the Maps service.` を足す |
| Q7 ja | 付録 B の「考え方」 | `予定は端末内の「カレンダー」との読み書きだけ（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときを除く）` | `予定は端末内の「カレンダー」との読み書きだけ（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときと、カードに地図を出すために予定の場所だけを Apple のマップのサービスへ送るときを除く）` |
| Q7 ja | 付録 B の「審査で聞かれたときの説明文（案）」 | `端末外へ送信しません（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときを除きます）。` | `端末外へ送信しません（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときと、カードに地図を出すために予定の場所だけを Apple のマップのサービスへ送るときを除きます）。` |

- 「マップで開く」を押すと、「マップ」のアプリが開き、その場所を探す。利用者が自分で押す操作なので、上の文には入れていない。入れるなら Q1 の終わりに `「マップで開く」を押したときも、その場所が Apple の「マップ」のアプリに渡ります。` / `When you tap “Open in Maps”, the place is also passed to Apple's Maps app.` を足す（リードが決める）。
- **地図を外して出す時**（`ReliefFeatures.map` を偽。契約 §8.5）も、1 行は残す（「マップで開く」が場所を渡すため）。その時は Q1 の代わりに `- **「マップで開く」について**（1.8 から）：カードの「マップで開く」を押すと、予定の場所が Apple の「マップ」のアプリに渡ります。開発者には送られません。` / `- **About “Open in Maps”** (from version 1.8): When you tap “Open in Maps” on a card, the place of the event is passed to Apple's Maps app. It is not sent to the developer.` を入れ、Q3〜Q5・Q7・Q8 の「カードに地図を出す」は要らない（利用者が押した時だけなので）。

---

## 4. 利用規約（読んだ結果: 替えなくてよい）

`docs/TERMS.md`・`docs/TERMS.en.md`（c08419ca。1.7 の T1〜T3 入り）を全部読んだ（文の役）。

| 条 | 今の字 | 1.8 で |
| --- | --- | --- |
| 第 3 条（提供する内容） | 「おおむね次の機能を提供します。細かな機能は App Store の説明とサポートページに記載します」、1 号「日・週・月・年のページに…自由に書けます」 | 誤りにならない。終日の欄とカードの余白は SUPPORT に書いた。1 号に足す事もできるが、すすめない（機能を足すたびに規約を替える形にしないため） |
| 第 3 条の終わり | ほかのカレンダーのサービスのサーバーと直接やりとりしない（字は引かない） | そのまま正しい（地図は Apple のサービス） |
| 第 4 条 第 2 項 | 手書き・設定・予定の控えなどは、端末の中と自分の iCloud にだけ保存される | **保存**の話なので、そのまま正しい（地図のための場所は、アプリはどこにも保存しない。探した座標も覚えるのは動いている間だけ。契約 §3.7） |
| 第 8 条 第 2 項 | 書き出す手段 | そのまま正しい（データファイルに終日の欄とカードの手書きも入る） |
| 第 9 条 第 4 項 | Apple の障害・仕様変更は責任を負わない（かっこの中の例は App Store・iCloud・iOS・iPadOS） | そのままで足りる（例の並びに地図は無いが、「Apple…の障害」に入ると読んだ【推定】） |

- だから利用規約の「最終更新」も付則も替えない。Web の `app/terms.html`・`app/en/terms.html` も替えない。

---

## 5. 当て方（D5、公開の日）

| ファイル | 直す所 | HTML の形 |
| --- | --- | --- |
| `docs/PRIVACY.md` と Web の `app/privacy.html` | Q1〜Q5・Q7（Q8 を取れば、付録 B の「カレンダー権限の説明文」も） | Q2 は `<p class="meta">` の日付。Q1 は §3 の `<ul>` の「何をしないか」の `<li>` の下に `<li><strong>カードの地図について</strong>（1.8 から）：…</li>` |
| `docs/PRIVACY.en.md` と Web の `app/en/privacy.html` | Q1〜Q5（英語の字） | 同じ形 |

- 字は Markdown と 1 字も違えない（`**` を `<strong>` に替えるだけ）。見出しの `id` は替えない。1.8 の道具（`release18` の `WEB_FILES`・`LEGAL_PAGE_SHA256`）は、SUPPORT の 2 つにこの 2 つを足した 4 つを扱う（契約 §8.4）。
- 1.8 が 1.7 より後に出る事が前提（1.7 の P5・T4 が先に入る）。

---

## 6. 英語の訳し戻し（書いた役が自分で訳し戻した物。元を見ない逆翻訳ではない）

| # | 英語の字の訳し戻し | 日本語と同じか |
| --- | --- | --- |
| Q1 | カードの地図について（1.8 から）: 日のカードか予定のカードが地図を出す時、予定の「場所」の文字とその座標（どちらかだけのこともある）が、場所を探して地図の絵を作るために Apple のマップのサービスへ送られる。送られるのはそのカードの予定の場所だけで、カードを開いた時だけ。開発者には送られない。 | ○（日本語の「や」を、英語は「両方、どちらかだけの事もある」と書いた） |
| Q3 | …そのデータがアプリの外へ送られる事は無い（「手書きを書き出す」で作った PDF を選んだ先へ送る時と、カードに地図を出すために予定の場所だけが Apple へ送られる時を除く。第 3 節・第 4 節）。 | ○ |
| Q4 | アプリが通信するのは、Apple の iCloud（自分の保存場所）、App Store（購入の確認と第 7 節の年齢の範囲）、マップのサービス（カードに地図を出すための、予定の場所。第 3 節）だけ。 | ○ |
| Q5 | …（例外は 2 つ: カードに地図を出すために、予定の場所だけが、次の項目のとおり Apple へ送られる。「手書きを書き出す」で作った PDF を自分が選んだ先へ送れて、PDF には開いているページの予定が入る（第 4 節））。 | ○ |

---

## 7. アプリの中の字の案（Q8。リードと本人が決める。この枝ではアプリの字を替えていない）

カレンダーの許可の画面（`NSCalendarsFullAccessUsageDescription`）の終わりの文「予定はこの端末の中だけで扱い、外部には送りません。」と、初めての案内（`onboarding.access.text`）の終わりの文「予定はこの端末の中だけで扱い、開発者やほかの誰にも送りません。」は、カードに地図が出ると字のとおりではなくなる。**どちらも終わりの 1 文だけ**を、下の字に替える案。

| 言葉 | 許可の画面の終わりの文 | 初めての案内の終わりの文（左の文に続けて足す文） |
| --- | --- | --- |
| ja | 予定が開発者に届くことはありません。 | カードに地図を出すときだけ、予定の場所が Apple へ送られます。 |
| en | Your events are never sent to the developer. | Only when a card shows a map, the place of the event is sent to Apple. |
| de | Ihre Termine werden nie an den Entwickler gesendet. | Nur wenn auf einer Karte ein Kartenausschnitt angezeigt wird, wird der Ort des Termins an Apple gesendet. |
| fr | Vos évènements ne sont jamais envoyés au développeur. | Seulement quand une fiche affiche une carte, le lieu de l’évènement est envoyé à Apple. |
| es | Sus eventos nunca se envían al desarrollador. | Solo cuando una tarjeta muestra un mapa, el lugar del evento se envía a Apple. |
| it | Gli eventi non vengono mai inviati allo sviluppatore. | Solo quando una scheda mostra una mappa, il luogo dell’evento viene inviato a Apple. |
| pt-BR | Seus eventos nunca são enviados ao desenvolvedor. | Somente quando um cartão mostra um mapa, o local do evento é enviado à Apple. |
| ko | 일정을 개발자에게 보내지 않아요. | 카드에 지도를 표시할 때만 일정의 장소가 Apple로 전송돼요. |
| zh-Hans | 日程不会发送给开发者。 | 只有在卡片上显示地图时，日程的地点才会发送给 Apple。 |
| zh-Hant | 行程不會傳送給開發者。 | 只有在卡片上顯示地圖時，行程的地點才會傳送給 Apple。 |

- 訳は案で、逆翻訳はまだ（取る時に X と R で）。
- 替える時に一緒に直す所: `project.yml` の `NSCalendarsFullAccessUsageDescription`、`tools/l10n/source/app-S.json` の 2 つのキーと 9 つの訳、`tools/l10n/ja-baseline.tsv`、Resources の xcstrings、`SettingsScreenTests`（初めての案内の終わりの字を見ている）、`docs/PRIVACY.md` の付録 B の写し。写真の手順は初めての案内を出さないので、写真の基準は替わらない見込み【推定】。
- 間に合わずに今の字のまま出す時は、確認ページで本人にはっきり伝える（見直しの指摘）。
- 審査メモの「No new permission」は、どちらでもそのままでよい（許可の種類は増えない）。

---

## 8. 開いている点

1. 【要確認・リード】Q3〜Q5・Q7 を Q1 と一緒に入れる（契約 §7.5 は 1 行だけ。契約の字に足すか）。
2. 【要確認・リードと本人】Q8（アプリの中の 2 つの文、10 の言葉）。
3. 【未確認】Apple のプライバシーポリシーがマップのサービスに当てはまる事（Apple の公開のページで確かめる。確かめるまで Q1・Q6 に書かない）。
4. 【要確認】小さな直しと読んだ事（プライバシーポリシー §10）。「集める情報の種類が変わる」には当たらないと読んだ（開発者は受け取らない）。
5. 【未確認】App Privacy の答えが「データの収集なし」のままでよいか（契約 §7.6・§12.1 の 5）。
6. V の前にコードと照らす: 地図のための通信が、カードを開いた時だけ起きる事（先に作った面が閉じたままの時に送られないか。見直しの読みでは送られない）、日のカードにも地図が出る事、場所の座標をどこにも保存しない事。
