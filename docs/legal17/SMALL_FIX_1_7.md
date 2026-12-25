# 1.7 の規約類の小さな直し（下書き。1.7 の公開の日に入れる）

> **対象の版: 1.7**（契約 [R1_7_CONTRACT.md](../R1_7_CONTRACT.md) §7.5・0q-40）。**全部が下書き**です。D3 の確認ページで日英の差を並べて見せ、本人の「この内容で入れてよい」（契約 §0.4 の 1）の後にだけ入れます。書いた人は D2 の役 W（2026-12-22、枝 `r17-w-text`、手元だけ）。
>
> **入れ方（D5、公開の日）**: (1) この iOS の repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md`・`docs/TERMS.md`・`docs/TERMS.en.md` を下の「直した字」にする。(2) Web の repo の `app/privacy.html`・`app/en/privacy.html`・`app/terms.html`・`app/en/terms.html` の同じ所に同じ字を入れる（Markdown の `**…**` は `<strong>…</strong>`、表の行は `<tr><td>…</td></tr>`、箇条は `<li>…</li>`、日付の行は `<p class="meta">…</p>`。下の §6）。SUPPORT の 2 ページと合わせて Web のファイルは 6 つ（契約 §7.5 の `WEB_FILES`）。**この下書きを書いた時点では、Web の repo にも、この repo の 4 つの文書にも、まだ何も入れていない。**
>
> **D2 の X2 で入れた所（2026-12-22、枝 `r17-w-x2`、手元だけ）**: プライバシーポリシーの日英の **P1〜P4**（契約 §7.5 の行のとおり）を、この repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` に入れた（P4 は契約 §3.7 の掃除に合わせて字を直した物）。**P5（最終更新）は D5 に公開の日で**入れる（今は 2026年12月18日 のまま）。P6・P7（すすめ。契約 §7.5 の行に無い）と利用規約の T1〜T4 は、まだ下書きのまま（docs に入れていない）。本人の承認（確認ページの「この内容で入れてよい」）の前の字なので、確認ページで日英の差を見せる所は替わらない。Web の 4 ページへは今までどおり D5 で入れる。
>
> **直しの役で入れた所（2026-12-23、枝 `r17-w-x2`、手元だけ。契約第 6 版 §6.6・§7.5・0q-99）**: 利用規約の日英の **T1〜T3** も、下の「直した字」のまま `docs/TERMS.md`・`docs/TERMS.en.md` に入れた（プライバシーポリシーだけが入った半端な形をやめ、承認の commit の木の 4 つの文書が、本人に見せて承認をいただく字を持つ形にした。契約 §6.6 の照らし合わせは、その木の 4 つの文書に P5・T4 を当てた物と Web の 4 ページを比べる）。**P5 と T4（「最終更新」の日付と付則の 1 行）は、日付が要るので D5 に公開の日で**、docs と Web に同時に入れる。P6・P7（すすめ）は契約 §7.5 の行に無いので docs に入れていない（取るかは確認ページの前にリードが決める。取らなければ今の字のまま）。
>
> **法律の判断はしていない**: 集める情報は替わらない（「データの収集なし」のまま）ので、プライバシーポリシー §10 の「小さな文言の修正」と、利用規約 第 11 条 第 2 項の「軽微な変更」に当たると読んだ【推定。要確認。契約 §12.1 の 6】。施行は 1.7 の公開の日、30 日前のお知らせはしない。法律の専門の人には見てもらっていない。
>
> **書かない物**: ほかのサービスの名前（今の文書にある所は替えない・引かない）、開発者の名前とメールの行（§11・第 13 条は替えない）、保留中の改定（`docs/legal151`）の字。付録 B（App Privacy の回答案）は替えない（契約 §7.5）。

---

## 1. 何を足すか（まとめ）

| # | 文書 | 所 | 足す中身 | 元 |
| --- | --- | --- | --- | --- |
| P1 | プライバシーポリシー（日英） | §2 の表 | 1 行「貼った写真・PDF・文字の札 ｜ 端末内、および iCloud（プライベートデータベース）｜ 見えません」 | 契約 §7.5 |
| P2 | 同 | §2 の 2 つ目の点 | 開発者が受け取らない物に「写真・PDF・文字の札」 | 契約 §7.5 |
| P3 | 同 | §2 の新しい点（2 つ目の後） | 写真のライブラリ全体へのアクセスを求めず、選んだ物だけを受け取る・ファイルも選んだ物だけ・撮影場所・日時・機種などの情報は外して保存・PDF は選んだファイルのまま保存（中の情報も残る。契約 §3.9）・iCloud の容量を使う | 契約 §7.5・§3.9 |
| P4 | 同 | §9 の新しい点（1 つ目の後） | 「全て消す」で写真・PDF・文字の札も端末と iCloud から消える（通信が無い時は次に通信できた時）・ほかの端末の写真と PDF は、その端末が次に同期した時に消える・古い版（1.6.1 まで）で押した時は、iCloud の写真と PDF を、1.7 以上の端末が、使われなくなったと知ってから 30 日の後に、その端末を開いた時（通信できる時）に消す（§3.7 の掃除の 4 条件の (2) 自前の表の時刻から 30 日・(3) レコードも 30 日より前、前面に戻った時・1 日 1 回まで・iCloud の物は通信できる時だけ。D2 の X2 で字を直した） | 契約 §7.5・§3.7 |
| P5 | 同 | 「最終更新」 | 1.7 の公開の日 | 契約 §7.5 |
| P6（すすめ） | 同 | 要約 | 「手書きと設定は」の後に、貼った物も同じ所にだけ置く事 | 下書きの役のすすめ（契約の行に無い。取らなくてよい） |
| P7（すすめ） | 同 | §4 の 4 つ目の点（書き出し） | 「写真と PDF を書き出す」の zip も、選んだ先にだけ渡る事。zip の一覧に文字の札の文が入る事 | 下書きの役のすすめ（同上） |
| T1 | 利用規約（日英） | 第 3 条 | 新しい 5 号「写真・PDF・文字の札を貼る」 | 契約 §7.5 |
| T2 | 同 | 第 4 条 第 2 項 | 保存する物の一覧に「貼った写真・PDF・文字の札」 | 契約 §7.5 |
| T3 | 同 | 第 8 条 第 2 項 | 書き出す手段に「写真と PDF の書き出し」 | 契約 §7.5 |
| T4 | 同 | 「最終更新」と付則 | 最終更新を公開の日に。付則に 1 行（この追記の適用の日） | 契約 §7.5 |

- 日付は `【公開日】`（日本語は「2027年M月D日」、英語は「Month D, 2027」の形）と書いた。D5 で、日本の店で配信中になった日（日本時間）に替える。`【公開日】` が 1 つでも残ったら入れない。
- アプリの画面の名前（設定の節「写真と PDF」、ボタン「写真と PDF を書き出す」、英語の “Photos and PDFs”・“Export Photos and PDFs”）は、契約 §7.1 の新しいキーの字（D2 で決める）に合わせる。アプリの字が違う字になったら、ここも同じ字に直してから確認ページに出す。

---

## 2. プライバシーポリシー（日本語。正本。`docs/PRIVACY.md`・`app/privacy.html`）

**P5 「最終更新」**

- 今: `最終更新：2026年12月18日`
- 直した字: `最終更新：【公開日】`（Web は `<p class="meta">てがきカレンダー（アプリ版）／最終更新：【公開日】</p>`）

**P1 §2 の表**（「手書き（線のデータ）」の行のすぐ下に 1 行足す）

- 足す行: `| 貼った写真・PDF・文字の札（1.7 から） | 端末内、および iCloud（プライベートデータベース） | 見えません |`

**P2 §2 の 2 つ目の点**

- 今: `- 開発者は、あなたの手書きや予定を受け取らず、閲覧・復元・削除のどれもできません。`
- 直した字: `- 開発者は、あなたの手書き・貼った写真・PDF・文字の札や予定を受け取らず、閲覧・復元・削除のどれもできません。`

**P3 §2 に足す点**（P2 の点のすぐ下）

- 足す点: `- **写真・PDF・文字の札**（1.7 から）：写真を選ぶときは、iOS・iPadOS の写真を選ぶ画面を使います。アプリは写真のライブラリ全体へのアクセスを求めず、あなたが選んだ写真だけを受け取ります。PDF と画像のファイルも、あなたが「ファイル」の画面で選んだものだけを受け取ります。写真は、撮影場所・日時・機種などの情報を外し、絵だけを保存し直します。PDF は、あなたが選んだファイルのまま保存します（作成者など、ファイルの中の情報もそのまま残ります）。写真と PDF は、あなたの iCloud の容量を使います。文字の札の文は、手書きと同じページのデータに入ります。`

**P4 §9 に足す点**（1 つ目の点「アプリの設定の『この端末の手書きを全て消す』で、端末と iCloud の両方から手書きを消せます。」のすぐ下）

- 足す点: `- 「この端末の手書きを全て消す」では、貼った写真・PDF・文字の札も、この端末と iCloud から消えます（通信が無いときは、次に通信できたときに iCloud から消します）。ほかの端末の写真と PDF も、その端末が次に同期したときに消えます。古い版（1.6.1 まで）の端末で押したときは、iCloud に残った写真と PDF を、1.7 以上の端末が、それらが使われなくなったことを知ってから 30 日たった後に、その端末を開いたとき（通信できるとき）に消します。`

**P6（すすめ） 要約**

- 今（要約の 2 文目の頭だけ）: `手書きと設定は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。`
- 直した字: `手書きと設定（1.7 から、貼った写真・PDF・文字の札も）は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。`

**P7（すすめ） §4 の 4 つ目の点の後ろに 1 文**

- 今の点の終わり: `…（このアプリ用のランダムな識別子。端末の名前やシリアル番号ではありません）が入ります。`
- 直した字（後ろに足す）: `…（このアプリ用のランダムな識別子。端末の名前やシリアル番号ではありません）が入ります。設定の「写真と PDF を書き出す」（1.7 から）で作るファイル（zip）も同じで、あなたが選んだ先にだけ渡ります。zip には写真と PDF と、どのページに何を貼ったかの一覧（文字の札の文を含みます）が入ります。`

---

## 3. Privacy Policy（英語。参考訳。`docs/PRIVACY.en.md`・`app/en/privacy.html`）

**P5 Last updated**

- Now: `Last updated: December 18, 2026`
- New: `Last updated: 【公開日】` (as “Month D, 2027”)

**P1 Section 2, the table** (one row right below “Handwriting (stroke data)”)

- Row to add: `| Inserted photos, PDFs and text labels (from version 1.7) | On the device, and in iCloud (private database) | No |`

**P2 Section 2, the second point**

- Now: `- The developer does not receive your handwriting or events and cannot view, restore or delete them.`
- New: `- The developer does not receive your handwriting, the photos, PDFs and text labels you insert, or your events, and cannot view, restore or delete them.`

**P3 Section 2, a new point** (right below P2)

- Point to add: `- **Photos, PDFs and text labels** (from version 1.7): To choose photos, the App uses the photo picker of iOS and iPadOS. The App does not ask for access to your whole photo library and receives only the photos you choose. It also receives only the PDF and image files you choose in the Files screen. Photos are saved again as pictures only, without their location, date, camera model and other such information. PDFs are saved as the files you chose (information in them, such as the author, stays as it is). Photos and PDFs use your iCloud storage. The text of text labels is part of the same page data as your handwriting.`

**P4 Section 9, a new point** (right below the first point, `- “Erase All Handwriting on This Device” in the App's settings erases your handwriting from both the device and iCloud.`)

- Point to add: `- “Erase All Handwriting on This Device” also erases the photos, PDFs and text labels you inserted, from this device and from iCloud (if there is no connection, they are erased from iCloud the next time there is one). The photos and PDFs on your other devices are erased when those devices next sync. If you use it on a device with an older version (1.6.1 or earlier), the photos and PDFs left in iCloud are erased by a device with version 1.7 or later, 30 days after that device learns they are no longer used, when that device is opened (and can connect).`

**P6 (suggested) Summary**

- Now (the start of the summary's second sentence): `Your handwriting and settings are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them.`
- New: `Your handwriting and settings (and, from version 1.7, the photos, PDFs and text labels you insert) are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them.`

**P7 (suggested) Section 4, one sentence at the end of the fourth point**

- Add after `(random identifiers for this App; not device names or serial numbers).`: ` The same is true of the file (a zip) you create with “Export Photos and PDFs” in the settings (from version 1.7): it goes only to the place you choose. The zip contains the photos and PDFs and a list of what was inserted on which page (including the text of text labels).`

---

## 4. 利用規約（日本語。正本。`docs/TERMS.md`・`app/terms.html`）

**T4 「最終更新」**

- 今: `最終更新：2026年11月6日　施行日：本アプリの App Store 公開日`
- 直した字: `最終更新：【公開日】　施行日：本アプリの App Store 公開日`

**T1 第 3 条に 5 号を足す**（4 号「祝日の表示、…手書きの書き出し…」のすぐ下）

- 足す号: `5. **写真・PDF・文字の札を貼る**（1.7 から）：日・週・月のページに、写真の中から選んだ写真、「ファイル」から選んだ PDF と画像のファイル、打った文の札（文字の札）を貼れます。貼った写真と PDF は、設定 › 写真と PDF › 「写真と PDF を書き出す」で書き出せます。`

**T2 第 4 条 第 2 項**

- 今: `2. 手書き・設定・予定の控えは、あなたの端末の中と、あなた自身の iCloud にだけ保存されます。開発者はそれらを受け取らず、閲覧も復元もできません。`
- 直した字: `2. 手書き・貼った写真・PDF・文字の札・設定・予定の控えは、あなたの端末の中と、あなた自身の iCloud にだけ保存されます。開発者はそれらを受け取らず、閲覧も復元もできません。`

**T3 第 8 条 第 2 項**

- 今: `2. 手書きを書き出す手段（設定 › データ › 「手書きを書き出す」のデータファイルと PDF）は用意してあり、終了まで使える状態に保ちます。手書きはあなたの iCloud に残りますが、アプリがなくなると読めなくなるため、終了前に書き出しておいてください。`
- 直した字: `2. 手書きを書き出す手段（設定 › データ › 「手書きを書き出す」のデータファイルと PDF）と、貼った写真と PDF を書き出す手段（設定 › 写真と PDF › 「写真と PDF を書き出す」）は用意してあり、終了まで使える状態に保ちます。手書きと写真・PDF はあなたの iCloud に残りますが、アプリがなくなると読めなくなるため、終了前に書き出しておいてください。`

**T4 付則に 1 行**（今の 1 行の下）

- 足す行: `- 第 3 条 第 5 号、第 4 条 第 2 項と第 8 条 第 2 項の写真・PDF・文字の札についての追記は、【公開日】から適用します（第 11 条 第 2 項の軽微な変更）。`

---

## 5. Terms of Service（英語。参考訳。`docs/TERMS.en.md`・`app/en/terms.html`）

**T4 Last updated**

- Now: `Last updated: November 6, 2026. Effective date: the date the App was released on the App Store.`
- New: `Last updated: 【公開日】. Effective date: the date the App was released on the App Store.`

**T1 Article 3, a new item 5** (right below item 4)

- Item to add: `5. **Inserting photos, PDFs and text labels** (from version 1.7): On the day, week and month pages, you can insert photos chosen from your photos, PDF and image files chosen from Files, and labels with text you type (text labels). You can export the inserted photos and PDFs with Settings > Photos and PDFs > “Export Photos and PDFs”.`

**T2 Article 4, paragraph 2**

- Now: `2. Your handwriting, your settings and the saved copy of your events are stored only on your device and in your own iCloud. The developer does not receive them and cannot view or restore them.`
- New: `2. Your handwriting, the photos, PDFs and text labels you insert, your settings and the saved copy of your events are stored only on your device and in your own iCloud. The developer does not receive them and cannot view or restore them.`

**T3 Article 8, paragraph 2**

- Now: `2. A way to export your handwriting (the data file and the PDF in Settings > Data > “Export Handwriting”) is available, and it will be kept working until the end. Your handwriting stays in your iCloud, but it cannot be read once the App is gone, so please export it before the end.`
- New: `2. A way to export your handwriting (the data file and the PDF in Settings > Data > “Export Handwriting”) and a way to export the photos and PDFs you inserted (Settings > Photos and PDFs > “Export Photos and PDFs”) are available, and they will be kept working until the end. Your handwriting, photos and PDFs stay in your iCloud, but they cannot be read once the App is gone, so please export them before the end.`

**T4 Supplementary provision, one line** (below the line that is there now)

- Line to add: `- The additions about photos, PDFs and text labels in Article 3, item 5, Article 4, paragraph 2 and Article 8, paragraph 2 apply from 【公開日】 (a minor change under Article 11, paragraph 2).`

---

## 6. Web のページ（HTML）の当て方（D5。Web の repo）

| Web のファイル | 直す所（上の番号） | HTML の形 |
| --- | --- | --- |
| `app/privacy.html` | P5・P1・P2・P3・P4（すすめを取れば P6・P7） | P5 は `<p class="meta">` の日付。P1 は §2 の `<tbody>` の 1 つ目の `<tr>` の下に `<tr><td>貼った写真・PDF・文字の札（1.7 から）</td><td>端末内、および iCloud（プライベートデータベース）</td><td>見えません</td></tr>`。P2・P3 は §2 の表の下の `<ul>` の 2 つ目の `<li>` と、その下の新しい `<li>`（`<strong>写真・PDF・文字の札</strong>`）。P4 は §9 の `<ul>` の 1 つ目の `<li>` の下の新しい `<li>`。P6 は要約の `<p>`、P7 は §4 の `<ul>` の 4 つ目の `<li>` |
| `app/en/privacy.html` | 同じ（英語の字） | 同じ形 |
| `app/terms.html` | T4・T1・T2・T3・付則 | 日付の `<p class="meta">`。T1 は第 3 条の `<ol>` の 4 つ目の `<li>` の下に `<li><strong>写真・PDF・文字の札を貼る</strong>（1.7 から）：…</li>`。T2・T3 は第 4 条・第 8 条の `<ol>` の 2 つ目の `<li>`。付則は `<ul>` に `<li>` を 1 つ |
| `app/en/terms.html` | 同じ（英語の字） | 同じ形 |

- 字は Markdown の字と 1 字も違えない（`**` と表の `|` を HTML に替えるだけ）。見出しの `id` は替えない（今のリンクを切らない）。
- 確かめ: Web の 4 ファイルの差が、上の所の行だけ（`git diff --stat` と、`<p class="meta">` の日付の行のほかに替わった行の数）。`【公開日】` と `XX` が残っていない。英語のページの「This is a translation for convenience. The Japanese version prevails.」は替えない。
- 1.7 の道具（`release17` の `WEB_FILES`）は、SUPPORT の 2 つにこの 4 つを足した 6 つを扱う（契約 §8.4。1.6.1 の道具は SUPPORT の 2 つだけ）。

---

## 7. 英語の逆翻訳（日本語へ。下書きの役が自分で訳し戻した物。元を見ない逆翻訳ではない）

| # | 英語の字の訳し戻し | 日本語の元と同じか |
| --- | --- | --- |
| P1 | 挿入した写真・PDF・文字のラベル（1.7 から）｜端末の上、および iCloud（プライベートデータベース）｜いいえ | ○ |
| P2 | 開発者は、あなたの手書き、あなたが挿入した写真・PDF・文字のラベル、あなたの予定を受け取らず、見る・戻す・消すことはできません。 | ○ |
| P3 | 写真・PDF・文字のラベル（1.7 から）：写真を選ぶには、iOS・iPadOS の写真の選び手を使う。アプリは写真ライブラリ全体へのアクセスを求めず、あなたが選んだ写真だけを受け取る。「ファイル」の画面であなたが選んだ PDF と画像ファイルだけを受け取る。写真は絵だけとして、場所・日付・カメラの機種などの情報なしに保存し直す。PDF は選んだファイルのまま保存する（作成者など、中の情報もそのまま）。写真と PDF はあなたの iCloud の容量を使う。文字のラベルの文は、手書きと同じページのデータの一部。 | ○ |
| P4 | 「この端末の手書きを全て消す」は、挿入した写真・PDF・文字のラベルも、この端末と iCloud から消す（通信が無ければ、次に通信がある時に iCloud から消す）。ほかの端末の写真と PDF は、その端末が次に同期した時に消える。古い版（1.6.1 以前）の端末で使った時は、iCloud に残った写真と PDF を、1.7 以降の端末が、それらが使われなくなったと知ってから 30 日後に、その端末が開かれた時（通信できる時）に消す。 | ○（D2 の X2 の直しの後の字。訳し戻しは X2） |
| P6 | 手書きと設定（1.7 からは、挿入した写真・PDF・文字のラベルも）は、端末の中と自分の iCloud にだけ保存され、開発者は見られない。 | ○ |
| P7 | 設定の「写真と PDF を書き出す」（1.7 から）で作るファイル（zip）も同じで、選んだ先にだけ行く。zip には写真と PDF と、どのページに何を挿入したかの一覧（文字のラベルの文を含む）が入る。 | ○ |
| T1 | 写真・PDF・文字のラベルを挿入する（1.7 から）：日・週・月のページに、写真から選んだ写真、「ファイル」から選んだ PDF と画像ファイル、打った文のラベル（文字のラベル）を挿入できる。挿入した写真と PDF は、設定 › 写真と PDF ›「写真と PDF を書き出す」で書き出せる。 | ○ |
| T2 | あなたの手書き、あなたが挿入した写真・PDF・文字のラベル、設定、予定の控えは、端末の中と自分の iCloud にだけ保存される。開発者は受け取らず、見ることも戻すこともできない。 | ○ |
| T3 | 手書きを書き出す手段（設定 › データ ›「手書きを書き出す」のデータファイルと PDF）と、挿入した写真と PDF を書き出す手段（設定 › 写真と PDF ›「写真と PDF を書き出す」）は用意してあり、終わりまで使えるように保つ。手書き・写真・PDF は iCloud に残るが、アプリが無くなると読めないので、終わりの前に書き出してほしい。 | ○ |
| T4 | 第 3 条 第 5 号、第 4 条 第 2 項、第 8 条 第 2 項の写真・PDF・文字のラベルについての追記は、【公開日】から適用する（第 11 条 第 2 項の軽微な変更）。 | ○ |

- 「貼る」は、アプリの英語の字の案（“Insert”。契約 §7.1 の `toolbar.paste` の字は D2 で決める）に合わせて insert にした。「文字の札」は “text label”（同じく `paste.label` の案 “Text Label”）。

---

## 8. 開いている点

1. 【要確認】小さな直しと読んだこと（プライバシーポリシー §10・利用規約 第 11 条 第 2 項）。とくに、保存する物の種類を足す事が「集める情報の種類が変わる」に当たらないか（開発者は受け取らないので当たらないと読んだ）。
2. 【要確認】利用規約の付則の 1 行の要否と形。今の付則は 1 行（施行の日）だけで、1.2 の改定（2026-11-06）は「最終更新」だけを替えた。今回は適用の日をはっきりさせるため 1 行を足す案にした（取らなければ「最終更新」だけを替える）。
3. 【未確認】アプリの画面の字（“Insert”、“Photos and PDFs”、“Export Photos and PDFs”、「写真と PDF」「写真と PDF を書き出す」）が D1・D2 のアプリの字と同じか。違ったらこの文書の字を合わせる。
4. 【未確認】P3 の「撮影場所・日時・機種などの情報を外し」は、手元の試し MP-6（GPS・EXIF・TIFF の情報が 0）の結果で確かめる。MP-6 が × なら P3 の字を契約の手当てに合わせて直す。
5. 【未確認】P4 の「使われなくなったことを知ってから 30 日たった後」は契約 §3.7 の掃除の 4 条件（(2) 自前の表の時刻から 30 日・(3) レコードの作られた日も 30 日より前）の値。§3.17 の数が替わったら合わせる。2026-12-22 の見直しで「1.7 以上の端末が 30 日の後に消します」を「30 日以上たったものから消します」に直し、同じ日の D2 の X2 で、何から 30 日かが読めるよう「使われなくなったことを知ってから 30 日たった後に、その端末を開いたとき（通信できるとき）に」にした（30 日はその端末が使われなくなった事を知った時から数え、掃除は前面に戻った時に 1 日 1 回まで・iCloud の物は通信できる時だけ動くので、その端末を開かなければ残る）。契約 §7.5 の箇条の字（「30 日の後に消すこと」）を同じ字に直す案は、X2 の報告で契約の役へ渡した。SUPPORT 日英の 2 か所も同じ字にした。（前の字: 【未確認】P4 の「30 日以上たったものから消します」は契約 §3.7 の掃除の 4 条件（30 日の猶予）の値。§3.17 の数が替わったら合わせる。2026-12-22 の見直しで「1.7 以上の端末が 30 日の後に消します」を直した（掃除は 4 条件がそろい、1.7 以上の端末を前面にした時に 1 日 1 回まで動くので、その端末を開かなければ残る）。契約 §7.5 の箇条の字（「30 日の後に消すこと」）も同じ補いをするかは契約の役が決める。）
6. P6・P7 は契約 §7.5 の行に無い、下書きの役のすすめ。取らなくても、要約と §4 の字は 1.7 で間違いにはならない（要約は「手書きと設定は」の文で、貼った物の事を言っていない）。
