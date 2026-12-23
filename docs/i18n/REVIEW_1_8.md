# 1.8 の新機能の文・審査メモ・SUPPORT の確認（D2 の前倒しの下書き）

> **対象の版: 1.8**（契約 [R1_8_CONTRACT.md](../R1_8_CONTRACT.md) 第 4 版の直し 2、枝 `r18-plan` の 4d26689a の §0・§1.3・§1.4・§3・§7.2〜§7.6・§9）。書いた人は文の役（2026-12-23、枝 `r18-w-text`、手元だけ。push しない）。**元の commit は `r17-w-x2` の c08419ca**（1.7 の文が入った最後の commit）。
>
> **コードはまだ動いている**（終日の欄・VoiceOver・最後の数）。ここの文は契約が約束する事だけを書いた。**V の前に、下の §6 の文を 1 つずつコードと照らす**。
>
> **まだの物**: 元を見ない逆翻訳（別の役。書いた役は自分の訳を合格にしない）、本人の承認（契約 §0.4 の 1）。

---

## 1. 新機能の文の 5 つの点と契約

| 点 | ja の中身 | 契約 §7.2 | 替えた所 |
| --- | --- | --- | --- |
| 1 | 年と月の、予定や手書きのある日が浮く → 指で押すとくるりと裏返ってカードが開く → 予定とそのメモ・場所の小さな地図・貼った写真・手書き。週と日は予定のカード。直すのは「予定を編集」 | (1) | 「板」「厚み」は書かない（初めての人に分からない言葉）。1.7 まで予定を押すとすぐ編集の画面が出たので、直し方を 1 文足した |
| 2 | どのページに書いた字もその日のカードに集まる。カードの下の方の「余白」に続けて書ける | (4) | — |
| 3 | 週と日の終日の欄に手書きできる（終日の予定が無い日も） | (3) | — |
| 4 | 落ち着いた新しい色合い。アプリの設定で今までの紙と色に戻せる | (2) | うれしい事から先に並べるため、後ろへ動かした。設定の行の名前「立体のマス」は引かない（訳が 8 つの言葉でまだ無い） |
| 5 | iPad と iPhone の両方を 1.8 に。1.7 までの端末では、終日の欄とカードの手書きは見えない（消えない） | (5)（K-8） | 1.7 の形に合わせた |

- 字数（最後の訳についての 1 行を入れて）: ja 431・source-ja 476・en-US 1,181・de-DE 1,417・es-ES 1,368・es-MX 1,367・fr-FR 1,515・it 1,400・ko 573・pt-BR 1,270・pt-PT 1,274・zh-Hans 416・zh-Hant 418（上限 4,000）。
- 書かない物: Apple の会社・サービスの名前（地図は「小さな地図」）、ほかのアプリやカレンダーのサービスの名前、回数と秒、絵文字の字。止めてから上へ動かす開き方は、「指でも書く」がオフの時だけなので、店の文では書かない（SUPPORT と審査メモにある）。
- es-ES と es-MX の 5 つの点は同じ字（1.7 と同じ形）。pt-PT は pt-PT の言い方で、引用符の中のアプリの語だけ pt-BR の字。

## 2. 引いたアプリの語

引用符で囲んだ語は 2 つだけ（`tools/l10n`。`r18-w-int3` の 7399bf7c と `r18-w-xt` の 31a7e4aa で同じ字）。

| 言葉 | 予定を編集 `event.title.edit` | 余白 `card.margin` | 終日の欄（囲まない。用語集 §14） | カード（同） |
| --- | --- | --- | --- | --- |
| ja | 予定を編集 | 余白 | 終日の欄 | カード |
| en | Edit Event | Margin | all-day area | card |
| de | Termin bearbeiten | Rand | Bereich „Ganztägig“ | Karte |
| fr | Modifier l’évènement | Marge | zone « Journée entière » | fiche |
| es | Editar evento | Margen | zona de todo el día | tarjeta |
| it | Modifica evento | Margine | area “Tutto il giorno” | scheda |
| pt-BR（pt-PT も） | Editar evento | Margem | área de dia inteiro | cartão |
| ko | 일정 편집 | 여백 | 종일 칸 | 카드 |
| zh-Hans | 编辑日程 | 空白处 | 全天栏 | 卡片 |
| zh-Hant | 編輯行程 | 空白處 | 整天欄 | 卡片 |

- 地図とカードが同じ語になる言葉では、分けた（de は地図を Lageplan、fr はカードを fiche）。
- 契約 §3.7・§9 の表はカードのボタンを「編集」と書いているが、コードの字は「予定を編集」（`Views/Card/EventCardView.swift`）。文はコードの字に合わせた。

## 3. 審査メモ（`docs/store/review-note.txt`、3,954 B。上限 4,000 B）

| 替えた所 | 中身 |
| --- | --- |
| 「What is new in 1.7」の段 → 「What is new in 1.8」 | (1) 浮く日と予定・押すと裏返ってカード（止めてから上へは “Use Finger” がオフの時だけ） (2) 終日の欄と “Margin” に書ける・ほかの手書きと同じ保存と同期 (3) 地図は `MKMapSnapshotter` の静止画・カードを開いた時だけ場所の字か座標が Apple Maps へ・開発者は受け取らない・新しい権限は無い（位置情報も）・「Data Not Collected」のまま (4) 確かめ方 (5) 1.7 の “Insert” を 1 文で |
| 「No server」の段 | `calendar data is used with EventKit on the device only` の後に `, except the place sent to Apple Maps for a card's map,` を足した（地図で字のとおりでなくなるため） |
| 記録（「記録」の画面）の段の並び | `item kinds and counts` の後に `and how cards open` を足した（`InkTrace` の `relief.card.opened source=…`） |
| 「To test」の段 | 1.3 の横つなぎの試し方の 1 文を外した（上限のため。1.3 の時に入れた文） |
| 日本語の要約 | 1 文目を 1.8 の物に。終わりの「データ・購入・年齢区分は同じ。…」は同じ字 |

- `whatsnew18` を作る時の `NOTE_EDITS` は、上の表の 2〜4 行目の 3 つ。`NOTE_TERMS` は `toolbar.fingerToggle`・`card.margin`・`toolbar.paste`。
- 1.7 の段にあった「写真は場所などの情報を外す・PDF は選んだまま」は、上限のため外した（1.7 の審査で見せた物）。

## 4. SUPPORT（日英。新しい節 3 つ、箇条 42 ずつ、同じ並び）

「写真・PDF・文字の札を貼るには？」の後、「ツールバーをしまうには？」の前に入れた。「最終更新」は替えていない（D5）。

| 節 | 契約 |
| --- | --- |
| 立体のマスとカード / Raised cells and cards | §3.1〜§3.7・§3.14・§0.1（押す・止めて上へ・払う・閉じる・地図・設定のオフ・動きを減らす・ダークモード・閲覧専用） |
| 終日の欄とカードに書くには？ / How do I write in the all-day area and on cards? | §3.10・§3.11・§1.4（週と日の欄は別々・予定の無い日も・余白は予定に付く・結び先の無い手書き・以前の欄の手書きを戻す・1.7 までの端末） |
| VoiceOver で日のカードを開くには？ / How do I open a day card with VoiceOver? | §3.15（日の要素・予定の要素は編集のまま・終日の欄の「この予定の中身」） |

- 数（0.25 秒など）は書いていない（まだ動くため）。カードの余白の上の ↶ ↷ は契約で【仮】なので書いていない。
- 英語では、以前の欄の手書きを戻す行の字（`band.restore.row`）を引かずに書いた: `r18-w-b` の英語は “…all-day row (restore)” で、用語集の “area” と食い違い、まだ替わる見込みのため。日本語は契約の字「以前この欄に書いた手書きがあります（戻す）」を引いた。

### 4.1 今の SUPPORT で、1.8 で古くなる所（まだ直していない。直しの案）

頼まれた 3 つの節の外なので、字は替えずに案だけ置く。

| 所 | 今の字 | 1.8 での案（ja / en） |
| --- | --- | --- |
| 予定を指で動かすには？・メニューとつまみ | 「開く」は、予定をタップしたときと同じ画面を開きます。 / “Open” opens the same screen as when you tap the event. | 「開く」は、予定を直す画面を開きます（予定をタップすると、1.8 からは予定のカードが開きます）。 / “Open” opens the event editor (from version 1.8, tapping the event opens its card instead). |
| 写真・PDF・文字の札 | 予定と重なっているときは、予定が上に出て、押すと予定が開きます。 / When an item and an event overlap, the event is shown on top, and tapping there opens the event. | …押すと予定のカード（月のページでは、その日のカード）が開きます。 / …and tapping there opens the event's card (on the month page, the card of that day). |
| 手書きを書き出すには？ | 手書き全部（月・週・日・年） / (month, week, day and year) | 手書き全部（月・週・日・年、1.8 からは終日の欄とカードも） / (month, week, day and year, and from version 1.8 also the all-day area and cards) |
| iPad と iPhone で版が違うと？ | （1.8 の段が無い） | 1.8 で終日の欄とカードに書いた手書きは、1.7 までの端末では見えません（消えてはいません。その端末を 1.8 にすると見えます）。浮いた見た目と新しい色も、1.7 までの端末では出ません。 / What you write in the all-day area and on cards in version 1.8 is not shown on a device with version 1.7 or earlier (it has not been deleted; you can see it when you update that device to version 1.8). The raised look and the new colors do not appear there either. |
| 既知の制限の表 | （1.8 の行が無い） | カードと終日の欄 ｜ カードの中では、写真・PDF・文字の札を動かしたり消したりできません。終日の欄に書いた字からは予定を作れません。終日の欄の予定は、Apple Pencil で押してもカードが開きます。 / Cards and the all-day area ｜ You cannot move or delete photos, PDFs or text labels on a card. You cannot make an event from what you write in the all-day area. Tapping an event in the all-day area with Apple Pencil also opens its card. |

## 5. 確かめ（この役の道具。手元だけ）

| 見た事 | 結果 |
| --- | --- |
| 新機能の文 13（店のフォルダ 12 と source-ja）: 点 5 つ、4,000 字まで、NFC、終わりの改行 1 つ、訳についての 1 行が 1.7 とバイトまで同じ、ja ＝ source-ja の点、es-ES ＝ es-MX の点 | ○ |
| 拒まれる字（Emoji=Yes、↶、見えない字、fr-FR のほかの U+00A0。1.7 の道具の表と決め） | 0（新機能の文・審査メモ・宣伝の文の案） |
| 秒・回数・ほかのサービスの名前・Apple の会社やサービスの名前 | 0（新機能の文・宣伝の文の案） |
| 引用符の中の語 ＝ その言葉のアプリの字 | ○（13 とも） |
| 審査メモ | 3,954 B。“Use Finger”・“Margin”・“Insert” は en のアプリの字 |
| SUPPORT の日英の形（見出し・段・箇条の並び） | 同じ（55 行、箇条 42 ずつ） |
| SUPPORT の引用の語 | アプリの字と同じ。アプリの字でない物は、端末の設定の名前・ボタンの印（× ‹ ›）・読み上げの例だけ |
| `tools/l10n/lint.py --only L-9` | ok |

## 6. V の前にコードと照らす文

| # | 文 | 所 | 照らす物 |
| --- | --- | --- | --- |
| C1 | 予定や手書きのある日が浮く。初めからオン。週・日では予定が 1 つずつ | 新機能 1、SUPPORT 1、審査メモ 1、宣伝の案 | `relief.enabled` の既定、`ReliefDayTable`（貼った物だけの日も浮くか） |
| C2 | 指で押すと裏返ってカードが開く。月の予定を押すとその日のカードで、押した予定が一度光る | 新機能 1、SUPPORT 1 | `ReliefTap.target`、`shining` |
| C3 | カードに予定・メモ・小さな地図・貼った写真・手書きが 1 枚に | 新機能 1、SUPPORT 1、審査メモ 1、宣伝の案 | `DayCardView`・`EventCardView`、`map`・`gatherOtherPages` のスイッチ |
| C4 | 直すのは「予定を編集」 | 新機能 1、SUPPORT 1 | `event.title.edit` の字とボタンのある所（直せない予定では出ない） |
| C5 | 年・月・週・日のどのページの字も、その日のカードに集まる | 新機能 2、SUPPORT 1 | `InkGather`。週・日の見出しから開いた時は、開いているページの字は出さない（契約 §3.9）ので、「集まる」が言い過ぎでないか |
| C6 | カードの下の方の「余白」に書ける | 新機能 2、SUPPORT 2、審査メモ 2 | `CardMarginCanvas`（今は余白の下に「編集」「複製」やページへのボタンがあるので「下の方」と書いた）、`cardInk` |
| C7 | 終日の欄に書ける。終日の予定が無い日も | 新機能 3、SUPPORT 2、審査メモ 2 | `AllDayInkCanvas`・`BandInkLayout`、`bandInk` |
| C8 | 設定で今までの平らな紙と色に戻せる。オフでもカードは開く。端末ごと | 新機能 4、SUPPORT 1 | `ReliefSettingsSection` と、書いてある所（設定 › 表示） |
| C9 | 1.7 までの端末では見えない・消えない | 新機能 5、SUPPORT 2 | 1.7 の公開の版で開く確かめ（§9 の行 11） |
| C10 | 止めてから上へ動かしても開く（「指でも書く」がオフの時だけ）。戻せば開かない | SUPPORT 1、審査メモ 1 | `StopUpTracker`、`stopUp`、本人の表の行 2 の結果 |
| C11 | 押してから少し間がある・2 回続けて押すと日のページ | SUPPORT 1 | `secondTapWithin` |
| C12 | iPhone の年はマス全体でカード。月の日付の数字は日のページ | SUPPORT 1 | §3.1 の 8 の作り |
| C13 | Apple Pencil では開かない（終日の欄の予定だけ開く） | SUPPORT 1 | `onBarTap`（B のまとめの後） |
| C14 | 閉じ方（×・上の列を下へ・まわり・Esc）、送り方（払う・‹ ›・← →） | SUPPORT 1 | `FlipCardHost` |
| C15 | 地図は**カードを開いた時だけ**送る。通信が無い時は「マップで開く」だけ | SUPPORT 1、審査メモ 3、[SMALL_FIX_1_8.md](../legal18/SMALL_FIX_1_8.md) の Q1 | `CardMapView` の `.task` が、先に作った面（`FlipCardController.prepare`・`liftArmed`）で、開かなかった時に動かないか |
| C16 | ほかのページの字はカードでは見るだけ・長押しの「元のページで見る」で書いたページへ | SUPPORT 1 | `CardInkSection`（`r18-w-int3` の 7399bf7c では、長押しのメニュー `card.showSource` と、出どころの札を押す道の 2 つ。余白の字には出ない） |
| C17 | 閲覧専用で開ける・書けない | SUPPORT 1・2 | `EntitlementGate`、余白のお知らせ |
| C18 | 初めて開いた時、浮きの厚みが少し後で変わることがある | SUPPORT 1 | `ReliefDayIndex` の最初の作り |
| C19 | PDF は平らな紙・終日の欄の字は入る・余白は入らない。データファイルには両方入る | SUPPORT 1・2 | `PDFPageRenderer`、書き出しのページの形 |
| C20 | 欄も余白も、下の端の近くまで書くと、ある所まで広がる | SUPPORT 2 | `BandInkLayout`・余白の伸び |
| C21 | 予定は字の上に出る・週と日の欄は別々・投げなわは欄の中だけ | SUPPORT 2 | B のまとめの後 |
| C22 | 空いた所を指で押すと終日の予定を作る画面。オンの時は点が消える | SUPPORT 2 | 同 |
| C23 | オンの時: 欄は 1 本で書き 2 本で上下、余白は 1 本で書き 2 本か余白の外の 1 本で動かす | SUPPORT 2 | 欄のキャンバス、`CardScrollView` |
| C24 | 予定の余白は予定に付いて来る・繰り返しは 1 回ごと・切れたら「結び先の無い手書き」 | SUPPORT 2 | `CardPageKey`。**端末をまたいで同じ鍵になるかは【未確認】**（本人の表の行 11・13） |
| C25 | 以前の欄の字は 0 時の上・行・光る・「戻す」・元へ返せない | SUPPORT 2 | `r18-w-b` の戻す道と `band.restore.*` の字（英語の「戻す」は “Restore”） |
| C26 | 「全て消す」で欄とカードの字も消える。1.7 までの端末で押しても | SUPPORT 2 | 消す道と、1.7 の版での確かめ |
| C27 | VoiceOver: 日の読み方の例・ダブルタップで日のカード・週と日の上の日付・アクション「この日のページへ」 | SUPPORT 3 | `DayAccessibility`・`DaySpokenDate`（`r18-w-y`。数の無い時の読み方、中身の無い日付は日のページへ移るまま） |
| C28 | 予定そのもののダブルタップは直す画面・終日の欄のアクション「この予定の中身」 | SUPPORT 3 | `EventAccessibility`・`BandBarSpoken` |
| C29 | カードの中の「前の日」「次の日」「前の予定」「次の予定」「閉じる」、2 本の指の Z | SUPPORT 3 | `FlipCardHost` |
| C30 | 記録の画面に、カードがどう開いたかが入る（中身・日付は入らない） | 審査メモ | `InkTrace.note("relief.…")` の全部の行 |
| C31 | 「マップ」へ送る場所は保存しない | [SMALL_FIX_1_8.md](../legal18/SMALL_FIX_1_8.md) §4 | `CardGeocoder` |

## 7. 外して出す時に切る文（契約 §8.5 の `ReliefFeatures`）

| 偽にする物 | 切る・替える所 |
| --- | --- |
| `bandInk` | 新機能の点 3 の全部と点 5 の「終日の欄と」、審査メモ 2 の前半と要約の「終日の欄と」、SUPPORT 2 の題と「終日の欄」「以前の終日の欄に書いた字」の 2 つの組と、ほかの点の「終日の欄」の字 |
| `cardInk` | 新機能の点 2 の 2 文目と点 5 の「カード」、審査メモ 2 の後半と 4、SUPPORT 2 の「カードの余白」の組、宣伝の案の「カードの余白にも」 |
| `map` | 新機能の点 1 の「場所の小さな地図」、審査メモ 3 と「No server」の段の例外、SUPPORT 1 の地図の点、SMALL_FIX_1_8 の全部、宣伝の案の「地図」 |
| `gatherOtherPages` | 新機能の点 2 の 1 文目、SUPPORT 1 の「どのページに書いた字も」 |
| `stopUp` | 審査メモ 1 の 3 文目、SUPPORT 1 の「少し止めてから上へ」の点 |

## 8. 開いている点

1. 元を見ない逆翻訳と、その突き合わせ（別の役）。
2. 「立体のマス」などの `relief.*` の訳が 8 つの言葉でまだ無い（`tools/l10n/translations`）。入った後も、店の文は今のままでよい（引いていない）。
3. §4.1 の、今の SUPPORT で古くなる所を直すか。
4. プライバシーポリシーの食い違う文と、アプリの中の「外部には送りません」の字（[SMALL_FIX_1_8.md](../legal18/SMALL_FIX_1_8.md) §3・§7）。
5. 宣伝の文を替えるか（[PROMO_1_8.md](PROMO_1_8.md)。既定は替えない）。
