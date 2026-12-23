# 1.8 の規約類の小さな直し（本人の承認待ち。1.8 の公開の日に Web へ入れる）

> **対象の版: 1.8**（契約 [R1_8_CONTRACT.md](../R1_8_CONTRACT.md) §7.5）。**全部、本人の承認の前**です。Q1・Q3・Q4・Q5・Q7・Q9・Q10・Q11 と、付録 B の許可の文の写し（Q8）は、この枝の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` に入れました（1.7 の P1〜P4 と同じやり方。確認ページで日英の差を並べて見せるため）。**「最終更新」の日付と Web のページは替えていません**（公開の日に。§5）。確認ページで本人の「この内容で入れてよい」（契約 §0.4 の 1）をいただけない時は、この枝の直しを戻します。書いた人は、D2 の前倒しの文の役・その直しの役・D3 の字の役・合わせる役（2026-12-23〜24、枝 `r18-w-text`、手元だけ）。
>
> **元の字**: 下の「1.7 の字」は、1.7 の小さな直し（[SMALL_FIX_1_7.md](../legal17/SMALL_FIX_1_7.md)）の P1〜P4 が入った、枝 `r17-w-x2` の c08419ca の 2 つの文書。1.7 の公開の日に「最終更新」が替わるほかは、同じ字の見込み。
>
> **法律の判断はしていない**: 開発者が集める物は替わらない（「データの収集なし」のまま）ので、プライバシーポリシー §10 の「小さな文言の修正」と読んだ【推定。要確認。契約 §7.5】。ただし、予定の場所を Apple のマップのサービスへ送るのは 1.8 が初めてで、1.7 の文には「送りません」「だけです」と書いた所がある（§3）。法律の専門の人には見てもらっていない。

---

## 1. 何を足すか（まとめ）

| # | 文書 | 所 | 中身 | 状態 |
| --- | --- | --- | --- | --- |
| Q1 | プライバシーポリシー（日英） | §3 の「何をしないか」のすぐ下に新しい点 1 つ | 地図を出す時に、予定の場所が Apple のマップのサービスへ送られる事 | 枝に入れた |
| Q2 | 同 | 「最終更新」 | 1.8 の公開の日 | 公開の日に |
| Q3・Q4・Q5 | 同 | 要約・§1・§3 の「何をしないか」 | Q1 と食い違う 3 つの文に、地図の時の例外を足す。**Q1 と一緒に入れる**（リードの決め L313） | 枝に入れた |
| Q6 | 同 | §6 の 2 つ目の点 | **字を替えない**（§3） | — |
| Q7 | 同（日英） | 付録 B | 「収集」の考え方と、審査で聞かれた時の説明文に、同じ例外を足す。前の下書きは「日本語だけ」としていたが、英語の付録 B にも同じ 2 つの文がある | 枝に入れた |
| Q8 | アプリの字と、日英の付録 B の写し | カレンダーの許可の画面の説明と、初めての案内 | 「外部には送りません」の文を、1.8 でも正しい文に替える（10 の言葉。§7） | アプリの字は枝 `r18-w-c3`、写しはこの枝に入れた |
| Q9・Q10・Q11 | プライバシーポリシー（日英） | §6・§13・§3 | Q1 とそろえるための 3 つの文（§3.1）。リードの決め（2026-12-24）で入れた | 枝に入れた |
| — | 利用規約（日英） | — | **替えない**（§4） | — |

---

## 2. 足す 1 行（Q1）と日付（Q2）

**Q1 日本語**（正本。§3 の「**何をしないか**」の点のすぐ下に、新しい点）

- 契約 §7.5 の字【見込み】: `予定のカードで地図を表示する時、予定の場所の文字列または座標が、地図の絵を作るために Apple のマップのサービスへ送られます（Apple のプライバシーポリシーが適用されます。開発者には送られません）。`
- **入れた字**: `- **カードの地図について**（1.8 から）：日のカードや予定のカードに地図を出すとき、場所を探して地図の絵を作るために、予定の「場所」に書いてある文字や、その位置（座標）が、Apple のマップのサービスへ送られます。アプリがこのサービスに渡すのは、カードを開いたときの、そのカードの予定の場所だけです。開発者には送られません。このサービスでの情報の扱いについては、Apple のプライバシーポリシー（<https://www.apple.com/jp/legal/privacy/>）をご覧ください。`

**Q1 英語**（§3 の “What it is not used for” の点のすぐ下）

- **入れた字**: `- **About the map on cards** (from version 1.8): When a day card or an event card shows a map, the text in the event's location and its coordinates (sometimes only one of them) are sent to Apple's Maps service to find the place and make the picture of the map. The App gives this service only the places of the events on the card, and only when you open the card. They are not sent to the developer. For how information is handled in this service, please see Apple's privacy policy (<https://www.apple.com/legal/privacy/>).`

契約の字から替えた所と訳:

- 「予定のカード」→「日のカードや予定のカード」: 日のカードの予定の欄にも同じ小さな地図が出る（契約 §3.6 の 1、`Views/Card/DayCardView.swift`）。
- 「文字列または座標」→「書いてある文字や、その位置（座標）」: 場所が字だけの時は、先に字を送って座標を探し、次にその座標で地図の絵を作るので、**両方が送られる事がある**（`Views/Card/CardMapView.swift` の `load`）。「場所」の欄に打った物は、住所でなくても（会議のリンクなど）そのまま送られるので、「場所の名前」ではなく「書いてある文字」とした。
- 「送られるのは…場所だけ」→「**アプリがこのサービスに渡すのは**…場所だけ」: アプリが渡す物は、コードで分かる。通信の時に iOS・iPadOS が一緒に送る物（端末の種類など）は、アプリからは分からないので、「それだけが送られる」とは言わない。
- 「（Apple のプライバシーポリシーが適用されます）」→「このサービスでの情報の扱いについては、Apple のプライバシーポリシーをご覧ください」: 下の §2.1。

**Q2 「最終更新」**: 日本語 `最終更新：【公開日】`（「2027年M月D日」の形）、英語 `Last updated: 【公開日】`（「Month D, 2027」の形）。日本の店で 1.8 が配信中になった日（日本時間）。`【公開日】` が 1 つでも残ったら入れない。

### 2.1 Apple の公開のページで確かめた事（2026-12-23）

| ページ | 書いてある事（言い換え） | 何が言えるか |
| --- | --- | --- |
| <https://www.apple.com/legal/internet-services/maps/terms-en.html>（マップの利用条件。2024-07-24 の版） | §6: このサービスに関して Apple がする情報の扱いは、公開しているプライバシーポリシーに沿う。§1.1: 使う許しは、ウェブやアプリの中で使う場合にも及ぶ | マップのサービスでの扱いを知りたい人を、Apple のプライバシーポリシーへ案内するのは正しい |
| <https://www.apple.com/legal/privacy/data/en/apple-maps/>（Apple Maps & Privacy。2026-09-14 の版） | 「マップ」のアプリを使う時に送られる物（探した言葉・見た場所・端末の種類など）と、その扱い。中国本土では Amap の地図のサービスを使う | **「マップ」のアプリの話**で、ほかの会社のアプリの中の地図（MapKit）がどう扱われるかは書いていない |
| <https://www.apple.com/legal/privacy/en-ww/>（プライバシーポリシー。2025-07-31 の版） | Apple のサービスの全体の決まり | ほかの会社のアプリがマップのサービスを使う時の文は無い |
| <https://developer.apple.com/support/terms/apple-developer-program-license-agreement/>（§3.3.3 と Attachment 6） | MapKit の仕組みを使う事は、Apple のマップのサービスを使う事に当たる。中国の利用者へは Amap の物が配られる部分がある | 「Apple のマップのサービスへ送られます」は正しい。使う人の情報がどう扱われるかの文は、Attachment 6 に無い |
| <https://developer.apple.com/app-store/app-privacy-details/>（App のプライバシーの答え方） | MapKit などの仕組みを使う時、開発者が申告するのは自分が受け取る物。Apple が集める物は “You are not responsible for disclosing data collected by Apple.” | 「データの収集なし」のままでよい（§8 の 5）。付録 B の考え方に足した 1 文の元 |

**結論**: 「マップのサービスでの Apple の扱いは、Apple のプライバシーポリシーに沿う」とは Apple が書いている。でも、**ほかの会社のアプリから送った場所にそれが当てはまると、はっきり書いたページは見つからなかった**。何が一緒に送られるかも書いていない。だから、契約の案の「（Apple のプライバシーポリシーが適用されます）」と言い切る字は**使わず**、確かめなくても正しい「…については、Apple のプライバシーポリシーをご覧ください」にした。契約 §7.5 の 1 行も、この字に直す必要がある。

---

## 3. 食い違う文の直し（Q3〜Q7）

予定の全部ではなく、**場所だけ**が送られる事が、どの文でも一度で分かるようにした。送り先は、どの文でも「Apple のマップのサービス」と書く（前の案の「Apple へ」は、中国本土ではほかの会社の物が入るため、字のとおりにならない所がある）。

| # | 所 | 1.7 の字 | 入れた字 |
| --- | --- | --- | --- |
| Q3 ja | 要約 | `そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときを除きます。第 4 節）。` | `そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときと、カードに地図を出すために、予定の場所だけを Apple のマップのサービスへ送るときを除きます。第 3 節・第 4 節）。` |
| Q3 en | Summary | `but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose; see Section 4).` | `but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose, and when only the place of an event is sent to Apple's Maps service to show a map on a card; see Sections 3 and 4).` |
| Q4 ja | §1 の 2 つ目の点 | `アプリが通信する相手は、Apple の iCloud（あなた自身の保存領域）と、Apple の App Store（購入の確認と、第 7 節の年齢の区分）だけです。` | `アプリが通信する相手は、Apple の iCloud（あなた自身の保存領域）と、Apple の App Store（購入の確認と、第 7 節の年齢の区分）と、Apple のマップのサービス（カードに地図を出すときの、予定の場所。第 3 節）だけです。` |
| Q4 en | 同 | `The App communicates only with Apple's iCloud (your own storage space) and Apple's App Store (to check purchases, and the age range in Section 7).` | `The App communicates only with Apple's iCloud (your own storage space), Apple's App Store (to check purchases, and the age range in Section 7) and Apple's Maps service (the place of an event, to show a map on a card; Section 3).` |
| Q5 ja | §3 の「何をしないか」 | `予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、` | `予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、カードに地図を出すときは、予定の場所だけが Apple のマップのサービスへ送られます。下の「カードの地図について」をご覧ください。また、` |
| Q5 en | 同 | `(this does not cover you sending a PDF you made with “Export Handwriting” to the place you choose; the PDF contains the events on the page that is open (Section 4)).` | `(there are two exceptions: to show a map on a card, only the place of the event is sent to Apple's Maps service, as described in the next item; and you can send a PDF you made with “Export Handwriting” to the place you choose, and the PDF contains the events on the page that is open (Section 4)).` |
| Q6 | §6 の 2 つ目の点 | `Apple の iCloud と App Store は、あなたと Apple との契約に基づいて動いています。` / `Apple's iCloud and App Store work under your agreement with Apple.` | **替えない**。マップのサービスが「あなたと Apple との契約に基づいて」動くとは、Apple のページで確かめられなかった（§2.1） |
| Q7 ja | 付録 B の「考え方」 | `（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときを除く）` | `（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときと、カードに地図を出すために、予定の場所だけを Apple のマップのサービスへ送るときを除く）` |
| Q7 ja | 同、終わりに 1 文 | （無い） | `地図のための場所を受け取るのは Apple で、Apple の説明では、Apple が自分の仕組みで集める情報は、開発者の申告に入れなくてよい物です。` |
| Q7 ja | 付録 B の「審査で聞かれたときの説明文（案）」 | `（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときを除きます）` | `（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときと、カードに地図を出すために、予定の場所だけを Apple のマップのサービスへ送るときを除きます）` |
| Q7 en | 付録 B の上の 2 つの文 | `(except when the user sends a PDF made with “Export Handwriting” to a place the user chooses)` | `(except when the user sends a PDF made with “Export Handwriting” to a place the user chooses, and when only the place of an event is sent to Apple's Maps service to show a map on a card)` |
| Q7 en | “How we see it” の終わりに 1 文 | （無い） | `For the map, it is Apple that receives the place, and according to Apple, developers do not have to declare the information that Apple itself collects.` |
- 「マップで開く」を押すと、「マップ」のアプリが開き、その場所を探す。利用者が自分で押す操作なので、上の文には入れていない。入れるなら Q1 の終わりに `「マップで開く」を押したときも、その場所が Apple の「マップ」のアプリに渡ります。` / `When you tap “Open in Maps”, the place is also passed to Apple's Maps app.` を足す（リードが決める）。
- **地図を外して出す時**（`ReliefFeatures.map` を偽。契約 §8.5）も、1 行は残す（「マップで開く」が場所を渡すため）。その時は Q1 の代わりに `- **「マップで開く」について**（1.8 から）：カードの「マップで開く」を押すと、予定の場所が Apple の「マップ」のアプリに渡ります。開発者には送られません。` / `- **About “Open in Maps”** (from version 1.8): When you tap “Open in Maps” on a card, the place of the event is passed to Apple's Maps app. It is not sent to the developer.` を入れ、Q3〜Q5・Q7 は 1.7 の字へ戻し、初めての案内の最後の 1 文（§7）も外す（利用者が押した時だけなので）。

### 3.1 Q1 とそろえるために足した所（リードの決め、2026-12-24。本人の承認待ち）

| # | 所 | 入れた字 | わけ |
| --- | --- | --- | --- |
| Q9 | §6「第三者への提供：ありません」の 1 つ目の点の終わり | `カードに地図を出すときに、予定の場所が Apple のマップのサービスへ送られることは、第 3 節のとおりです。` / `When a card shows a map, the place of an event is sent to Apple's Maps service, as described in Section 3.` | 今の文は「**開発者は**誰にも渡しません」なので誤りではないが、題だけを読むと第 3 節と食い違って見える |
| Q10 | §13 の終わりの点 | `iCloud・App Store・マップのサービスでの情報の扱いは Apple が決めています。…` / `Apple decides how information is handled in iCloud, the App Store and the Maps service. …` | EU などの人向けのまとめに、送り先がもう 1 つ増える |
| Q11 | Q1 の終わり | `中国本土では、Apple の公開している文によると、このサービスの一部をほかの会社が提供しています。` / `In mainland China, according to Apple, part of this service is provided by another company.` | 中国本土の店でも売っている。§2.1 の 2 つ目と 4 つ目のページ |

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
| `docs/PRIVACY.md` | 本文は入っている。Q2 の日付だけ | — |
| Web の `app/privacy.html` | Q1〜Q5・Q9〜Q11（付録 B は、ページにある時だけ Q7・Q8 も） | Q2 は `<p class="meta">` の日付。Q1 は §3 の `<ul>` の「何をしないか」の `<li>` の下に `<li><strong>カードの地図について</strong>（1.8 から）：…</li>` |
| `docs/PRIVACY.en.md` | 本文は入っている。Q2 の日付だけ | — |
| Web の `app/en/privacy.html` | Q1〜Q5・Q9〜Q11（英語の字。付録 B は同じく） | 同じ形 |

- 字は Markdown と 1 字も違えない（`**` を `<strong>` に替えるだけ）。見出しの `id` は替えない。1.8 の道具（`release18` の `WEB_FILES`・`LEGAL_PAGE_SHA256`）は、SUPPORT の 2 つにこの 2 つを足した 4 つを扱う（契約 §8.4）。
- 1.8 が 1.7 より後に出る事が前提（1.7 の P5・T4 が先に入る）。

---

## 6. 英語の訳し戻し（書いた役が自分で訳し戻した物。元を見ない逆翻訳ではない）

| # | 英語の字の訳し戻し | 日本語と同じか |
| --- | --- | --- |
| Q1 | カードの地図について（1.8 から）: 日のカードか予定のカードが地図を出す時、予定の「場所」の文字とその座標（どちらかだけのこともある）が、場所を探して地図の絵を作るために Apple のマップのサービスへ送られる。アプリがこのサービスに渡すのはそのカードの予定の場所だけで、カードを開いた時だけ。開発者には送られない。このサービスで情報がどう扱われるかは、Apple のプライバシーポリシーを見てください。 | ○（日本語の「や」を、英語は「両方、どちらかだけの事もある」と書いた） |
| Q3 | …そのデータがアプリの外へ送られる事は無い（「手書きを書き出す」で作った PDF を選んだ先へ送る時と、カードに地図を出すために予定の場所だけが Apple のマップのサービスへ送られる時を除く。第 3 節・第 4 節）。 | ○ |
| Q4 | アプリが通信するのは、Apple の iCloud（自分の保存場所）、App Store（購入の確認と第 7 節の年齢の範囲）、マップのサービス（カードに地図を出すための、予定の場所。第 3 節）だけ。 | ○ |
| Q5 | …（例外は 2 つ: カードに地図を出すために、予定の場所だけが、次の項目のとおり Apple のマップのサービスへ送られる。「手書きを書き出す」で作った PDF を自分が選んだ先へ送れて、PDF には開いているページの予定が入る（第 4 節））。 | ○ |
| Q7 | …（使う人が「手書きを書き出す」で作った PDF を選んだ先へ送る時と、カードに地図を出すために予定の場所だけが Apple のマップのサービスへ送られる時を除く）…。地図では、場所を受け取るのは Apple で、Apple によると、Apple 自身が集める情報を開発者が申告する必要は無い。 | ○ |
| Q9 | カードが地図を出す時、予定の場所が Apple のマップのサービスへ送られる。第 3 節に書いたとおり。 | ○ |
| Q10 | iCloud・App Store・マップのサービスで情報がどう扱われるかは、Apple が決める。 | ○ |
| Q11 | 中国本土では、Apple によると、このサービスの一部をほかの会社が提供している。 | ○ |

---

## 7. アプリの中の字（Q8。枝 `r18-w-c3` に入れた。**本人の承認待ち**）

カレンダーの許可の画面（`NSCalendarsFullAccessUsageDescription`）の終わりの文「予定はこの端末の中だけで扱い、外部には送りません。」と、初めての案内（`onboarding.access.text`）の終わりの文「予定はこの端末の中だけで扱い、開発者やほかの誰にも送りません。」は、カードに地図が出ると字のとおりではなくなる。**どちらも終わりの 1 文だけ**を、下の字に替えた。

| 言葉 | 許可の画面の終わりの文 | 初めての案内の終わり（左の文に続けて足す文） |
| --- | --- | --- |
| ja | 予定が開発者に届くことはありません。 | 予定の場所を小さな地図で見せるために、その場所だけが Apple のマップのサービスへ送られます。 |
| en | Your events are never sent to the developer. | To show the place of an event on a small map, only that place is sent to Apple’s Maps service. |
| de | Ihre Termine werden nie an den Entwickler gesendet. | Damit der Ort eines Termins auf einem kleinen Kartenausschnitt erscheint, wird nur dieser Ort an den Kartendienst von Apple gesendet. |
| fr | Vos évènements ne sont jamais envoyés au développeur. | Pour afficher le lieu d’un évènement sur une petite carte, seul ce lieu est envoyé au service de cartographie d’Apple. |
| es | Sus eventos nunca se envían al desarrollador. | Para mostrar el lugar de un evento en un pequeño mapa, solo se envía ese lugar al servicio de mapas de Apple. |
| it | Gli eventi non vengono mai inviati allo sviluppatore. | Per mostrare il luogo di un evento su una piccola mappa, solo quel luogo viene inviato al servizio di mappe di Apple. |
| pt-BR | Seus eventos nunca são enviados ao desenvolvedor. | Para mostrar o local de um evento em um pequeno mapa, somente esse local é enviado ao serviço de mapas da Apple. |
| ko | 일정은 개발자에게 전송되지 않아요. | 일정의 장소를 작은 지도로 보여 주기 위해, 그 장소만 Apple의 지도 서비스로 전송돼요. |
| zh-Hans | 日程不会发送给开发者。 | 为了用小地图显示日程的地点，只有该地点会发送给 Apple 的地图服务。 |
| zh-Hant | 行程不會傳送給開發者。 | 為了用小地圖顯示行程的地點，只有該地點會傳送給 Apple 的地圖服務。 |

前の案（「カードに地図を出すときだけ、予定の場所が Apple へ送られます」）から替えた所と訳:

- 「カードに地図を出すときだけ」→「予定の場所を小さな地図で見せるために」: 初めての案内を読む人は、カードをまだ知らない。地図が出なかった時（場所が見つからない時）も場所は送られているので、「地図を出すときだけ」は字のとおりにならない。
- 「Apple へ」→「Apple のマップのサービスへ」: §3 の頭と同じ。
- 「その場所だけ」: 題・時刻・メモは送らない事が、この 1 文で分かるように。
- 許可の画面の文には、2 文目を足していない。短い用の説明の所で、「開発者に届くことはありません」は地図があってもなくても正しいため。

ほか:

- 一緒に直した所（`r18-w-c3`）: `project.yml`、`tools/l10n/source/app-S.json` の 2 つのキーと 9 つの訳、Resources の xcstrings、`SettingsScreenTests`、`docs/DESIGN.md` の 2 か所。`tools/l10n/ja-baseline.tsv` は替えない（1.1 の字の控えなので、行の結び方だけを `was` から `composedOf` に替えた）。止めた表（sha256 の表）に入っているファイルは、1 つも替わっていない。
- 訳し戻しは `r18-w-c3` の `docs/i18n/REVIEW.md` の 31.15（書いた役の物。元を見ない逆翻訳はまだ）。
- 地図を外して出す時は、最後の 1 文を外す（`MapPlaceWordsTests` が、`ReliefFeatures.map` と案内の文が食い違うと赤くなる）。
- 審査メモの「No new permission」はそのまま（許可の種類は増えない）。

---

## 8. 開いている点

1. 【本人】Q1〜Q5・Q7〜Q11 の承認（確認ページで、1.7 の字と並べて）。
2. 【本人】Q9〜Q11 の承認（§3.1。1 と一緒に見せる）。取らない時は、3 つの文だけを外す（ほかの文は替わらない）。
3. 【要確認】契約 §7.5 の 1 行を、Q1 の「入れた字」に直す（リード）。
4. 【要確認】小さな直しと読んだ事（プライバシーポリシー §10）。「集める情報の種類が変わる」には当たらないと読んだ（開発者は受け取らない）。
5. App Privacy の答えは「データの収集なし」のままでよいと読んだ（§2.1 の 5 つ目。契約 §7.6・§12.1 の 5）。提出の時に、Connect の問いの字でもう一度見る。
6. V の前にコードと照らす: 地図のための通信が、カードを開いた時だけ起きる事（先に作った面が閉じたままの時に送られないか。見直しの読みでは送られない）、日のカードにも地図が出る事、場所の座標をどこにも保存しない事。
