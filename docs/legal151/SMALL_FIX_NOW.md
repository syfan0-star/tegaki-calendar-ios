# 今のプライバシーポリシーの小さな直し（公開日に入れる。1.5.1 D2 の下書き）

> **これは下書きです（要本人承認）**。字は規約の確認ページで見せ、本人の「規約の改定はこの内容でよい」に含めます（`docs/R1_5_1_CONTRACT.md` §7.6「今のプライバシーポリシーの小さな直し」）。
>
> **いつ**: 公開日（1.5.1 が日本の店で「配信中」になった日）に、`release151 web` が Web の `app/privacy.html`・`app/en/privacy.html` に入れ、同じ日に repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` にも入れる（契約 §8.4 の順 5。入れる物はこの文書の §1〜§3 の全部）。**今はどのファイルも替えていません**。
>
> **何を**: 次の 2 つ。どちらも、今の §10「小さな文言の修正は、このページの「最終更新」を更新するだけの場合があります」の小さな直しとして入れ、「最終更新」を替える（§1.1・§2.1）。
>
> 1. 改定後の P-5 のうち Google でない所（予定の複製、手書きからでない予定の作成、iOS・iPadOS に予定の取得を頼むこと）。§3「何に使うか」が 1.5 の働きを書いていない（1.5 の宿題 0i-34）ため。足す 3 点は、改定後の全文（`docs/PRIVACY_20270215.md` の :49・:50・:52）と 1 字も違わない字にした（E の日の入れ替えで字が動かないように）。§1.2・§2.2。
> 2. 「手書きを書き出す」の PDF の例外（要約 :3、§3「何をしないか」:42、付録 B :127・:128。en は :7・:46・:131・:132）。リードの決め（下）。§1.3〜§1.5・§2.3〜§2.5。
>
> **リードの決め（2026-12-09、第 3 稿の後）**: `OPEN_POINTS.md` の 1.19 の (4) は **(a)**（この小さな直しに PDF の例外を足す）。わけ: 今のページの「そのデータがアプリの外に送られることはありません」（要約 :3）と、同じことを言う「何をしないか」（:42）・付録 B（:127・:128）は、「手書きを書き出す」で PDF を作る人には正しくない。PDF には開いているページの予定が入り、利用者は共有シートで選んだ先（AirDrop・メールなど）へ送れる（`docs/SUPPORT.md` :191、`Sources/TegakiCalendar/Export/PDFPageRenderer.swift` の頭の説明。1.0 から）。Apple の指針 5.1.1 は、ポリシーが正しいことを求める。契約 §7.6 の小さな直しは第 2 版まで「P-5 の Google でない所」だけだったが、この決めで PDF の例外まで広げた。契約は、第 3 版で §7.6 にこの決めを書き（リード）、§6.5（規約の確認ページの材料）・§8.4 の順 5（`release151 web` が入れる物は、この文書の全部）・§13.1 の O-S2 も、この文書の §1.3〜§1.5・§2.3〜§2.5・§3 を指す。
>
> **PDF の例外の字**: 改定後の全文（第 3 稿）の同じ所の PDF の例外の字を、そのまま使った（今のページと改定後のページが同じことを言うように）。改定後の字のうち、Google の字（「Google カレンダーに直接つないだときの扱いは 3 の 2」など）と、PDF でない例外（「何をしないか」の、iOS・iPadOS の同期）は入れない。足すのは各行に括弧 1 つだけで、今の字は 1 字も消さない。
>
> **しないこと**: Google の接続の字（3 の 2 など）は入れない。「Google カレンダーについて」「許可の取り消し」は替えない（Google の接続の字を入れないため）。第 4 節（:51）は替えない（書き出したファイルが選んだ先にだけ渡ることは今も書いてあり、PDF に予定が入ることは「何をしないか」の括弧に書く）。付録 B の「カレンダー権限の説明文」（:129）は、アプリの字の引用なので替えない（`OPEN_POINTS.md` の 1.18）。利用規約は替えない。
>
> 行番号は枝 `r151` の 38b420b の木。

---

## 1. `docs/PRIVACY.md`（日本語・正本）

### 1.1 「最終更新」（:7）

前:

```text
最終更新：2026年11月8日
```

後:

```text
最終更新：2026年12月XX日
```

- 「XX」は公開日（日本時間）。公開日が 2027年1月になれば「2027年1月XX日」。

### 1.2 §3「何に使うか」（:38-41）

前:

```text
- **何に使うか**：
  - 予定を日・週・月・年のページに表示するため
  - あなたが手書きから作った予定を、あなたが選んだカレンダーに保存するため
  - あなたが編集・削除した予定を反映するため
```

後:

```text
- **何に使うか**：
  - 予定を日・週・月・年のページに表示するため
  - あなたが手書きから作った予定を、あなたが選んだカレンダーに保存するため
  - あなたが長押しや「＋予定」で作った予定を、あなたが選んだカレンダーに保存するため
  - あなたが複製した予定の写しを、元の予定と同じカレンダーに保存するため
  - あなたが編集・削除した予定を反映するため
  - 各カレンダー（iCloud・Google など）から端末へ予定を取りに行くよう、iOS・iPadOS に頼むため（取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます）
```

- 足すのは 3 行だけ（2 行目の後に 2 行、4 行目の後に 1 行）。今の 3 行は替えない。

### 1.3 要約（:3）

前:

```text
**要約**：iPad・iPhone 用のアプリ「てがきカレンダー」は、あなたの情報を**何も集めません**。開発者のサーバーはなく、アカウント登録もなく、広告や解析の仕組みも入っていません。手書きと設定は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。予定は端末の「カレンダー」から読み書きしますが、そのデータがアプリの外に送られることはありません。料金は Apple が扱い、開発者はカード情報を受け取りません。サポートにメールを送ったときの扱いは、第 12 節に書いています。
```

後:

```text
**要約**：iPad・iPhone 用のアプリ「てがきカレンダー」は、あなたの情報を**何も集めません**。開発者のサーバーはなく、アカウント登録もなく、広告や解析の仕組みも入っていません。手書きと設定は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。予定は端末の「カレンダー」から読み書きしますが、そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときを除きます。第 4 節）。料金は Apple が扱い、開発者はカード情報を受け取りません。サポートにメールを送ったときの扱いは、第 12 節に書いています。
```

- 足すのは括弧 1 つだけ（「そのデータがアプリの外に送られることはありません」と「。」の間）。今の字は 1 字も消さない。
- 括弧の字は、改定後の全文の要約（`docs/PRIVACY_20270215.md` :5）の括弧と 1 字も違わない。

### 1.4 §3「何をしないか」（:42）

前:

```text
- **何をしないか**：予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません。あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません。
```

後:

```text
- **何をしないか**：予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送ることは別です。PDF には、開いているページの予定が入ります。第 4 節）。あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません。
```

- 足すのは括弧 1 つだけ（「送ることはありません」と「。」の間）。今の字は 1 字も消さない。
- 括弧の字は、改定後の全文の「何をしないか」（`docs/PRIVACY_20270215.md` :54）の括弧から、PDF の例外の所だけを取った（「（ただし、」と「あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送ることは別です。PDF には、開いているページの予定が入ります。第 4 節」は同じ字）。改定後の括弧のうち、iOS・iPadOS の同期の例外と、3 の 2 への指し先（Google）は入れない。

### 1.5 付録 B の「考え方」と「審査で聞かれたときの説明文（案）」（:127・:128）

前:

```text
- **考え方**：Apple の定義では「収集」とは、データを端末の外に送り、開発者や第三者が後から利用できる状態にすることです。本アプリでは、予定は端末内の「カレンダー」との読み書きだけ、手書きは利用者本人の iCloud（開発者が触れない領域）への保存だけなので、「収集」に当たらないと考えます。
- **審査で聞かれたときの説明文（案）**：「本アプリにはサーバーがありません。カレンダーのデータは EventKit で端末内の予定を表示・編集するためだけに使い、端末外へ送信しません。手書きデータは利用者自身の iCloud プライベートデータベースに保存され、開発者はアクセスできません。解析・広告・第三者 SDK は含みません。」
```

後:

```text
- **考え方**：Apple の定義では「収集」とは、データを端末の外に送り、開発者や第三者が後から利用できる状態にすることです。本アプリでは、予定は端末内の「カレンダー」との読み書きだけ（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときを除く）、手書きは利用者本人の iCloud（開発者が触れない領域）への保存だけなので、「収集」に当たらないと考えます。
- **審査で聞かれたときの説明文（案）**：「本アプリにはサーバーがありません。カレンダーのデータは EventKit で端末内の予定を表示・編集するためだけに使い、端末外へ送信しません（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときを除きます）。手書きデータは利用者自身の iCloud プライベートデータベースに保存され、開発者はアクセスできません。解析・広告・第三者 SDK は含みません。」
```

- どちらも、足すのは括弧 1 つだけ（:127 は「読み書きだけ」と「、」の間、:128 は「端末外へ送信しません」と「。」の間）。今の字は 1 字も消さない。
- :127 の括弧は、改定後の全文の付録 B の考え方（`docs/PRIVACY_20270215.md` :167）の括弧と 1 字も違わない。:128 の括弧は、改定後の審査の説明文（:168）の括弧の頭の 1 文（「…送るときを除きます」）と同じ字（その後の Google の文は入れない）。
- 改定後の :167 の「開発者や、開発者がアプリに組み込んだ他社（解析・広告・SDK など）」（po-6）は入れない（PDF の例外ではないため）。
- :129（カレンダー権限の説明文）は替えない（アプリの字の引用。`OPEN_POINTS.md` の 1.18）。

---

## 2. `docs/PRIVACY.en.md`（英語・参考訳）

### 2.1 "Last updated"（:11）

前:

```text
Last updated: November 8, 2026
```

後:

```text
Last updated: December XX, 2026
```

- "XX" is the release day (Japan time). If it is in January 2027: "January XX, 2027".

### 2.2 Section 3, "What it is used for"（:42-45）

前:

```text
- **What it is used for**:
  - to show events on the day, week, month and year pages
  - to save events you create from handwriting to the calendar you choose
  - to apply the changes you make when you edit or delete events
```

後:

```text
- **What it is used for**:
  - to show events on the day, week, month and year pages
  - to save events you create from handwriting to the calendar you choose
  - to save events you create by touching and holding, or with “+ Event”, to the calendar you choose
  - to save the copies of events you duplicate to the same calendar as the original event
  - to apply the changes you make when you edit or delete events
  - to ask iOS or iPadOS to fetch events from each calendar (such as iCloud and Google) to the device (iOS and iPadOS decide whether to fetch and when the events arrive)
```

- 語は今の文書にそろえた: “+ Event” は `docs/store/en-US/description.txt:7`、"touching and holding" は `docs/SUPPORT.en.md:86`・`:95`、"Duplicate" は `docs/SUPPORT.en.md:90`、"iOS or iPadOS"・"fetch" は契約 §7.1 の `sync.footer.events`。逆翻訳は D2 の R が `REVIEW` に書く。
- 改定後の英語の全文の同じ 3 点は、`docs/PRIVACY_20270215.en.md` の :53・:54・:56 と同じ字（見直しの後の第 2 稿で、3 行とも `grep -cxF` で 1 回ずつ当たることを確かめた。ja の `docs/PRIVACY_20270215.md` の :49・:50・:52 も同じ）。

### 2.3 Summary（:7）

前:

```text
**Summary**: “Tegaki”, the app for iPad and iPhone, collects **no information** about you. There is no developer server, no account registration, and no advertising or analytics. Your handwriting and settings are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them. The App reads and writes events through the Calendar on your device, but that data is never sent outside the App. Apple handles payments, and the developer does not receive card details. Section 12 explains what happens when you email support.
```

後:

```text
**Summary**: “Tegaki”, the app for iPad and iPhone, collects **no information** about you. There is no developer server, no account registration, and no advertising or analytics. Your handwriting and settings are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them. The App reads and writes events through the Calendar on your device, but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose; see Section 4). Apple handles payments, and the developer does not receive card details. Section 12 explains what happens when you email support.
```

- 足すのは括弧 1 つだけ（"outside the App" と "." の間）。今の字は 1 字も消さない。
- 括弧の字は、改定後の英語の全文の要約（`docs/PRIVACY_20270215.en.md` :9）の括弧と 1 字も違わない。

### 2.4 Section 3, "What it is not used for"（:46）

前:

```text
- **What it is not used for**: The App never sends the contents of events outside the device (to the developer or anyone else). It never creates or changes events on its own while you are not using it.
```

後:

```text
- **What it is not used for**: The App never sends the contents of events outside the device (to the developer or anyone else) (this does not cover you sending a PDF you made with “Export Handwriting” to the place you choose; the PDF contains the events on the page that is open (Section 4)). It never creates or changes events on its own while you are not using it.
```

- 足すのは括弧 1 つだけ（"(to the developer or anyone else)" と "." の間）。今の字は 1 字も消さない。
- 括弧の字は、改定後の英語の全文の "What it is not used for"（`docs/PRIVACY_20270215.en.md` :58）の括弧から、PDF の例外の所だけを取った（"(this does not cover " と "you sending a PDF you made with “Export Handwriting” to the place you choose; the PDF contains the events on the page that is open (Section 4)" は同じ字）。改定後の括弧のうち、iOS・iPadOS の同期の例外と、Section 3-2 への指し先（Google）は入れない。括弧の終わりが "(Section 4))" と 2 つ重なるのは、改定後の字の "(Section 4)" をそのまま使ったため。

### 2.5 Appendix B, "How we see it" and "Proposed explanation if App Review asks"（:131・:132）

前:

```text
- **How we see it**: In Apple's definition, “collecting” means sending data off the device so that the developer or third parties can use it later. In the App, events are only read from and written to the Calendar on the device, and handwriting is only saved in the user's own iCloud (an area the developer cannot access), so we consider that this is not “collecting”.
- **Proposed explanation if App Review asks**: “This app has no server. Calendar data is used with EventKit only to show and edit the events on the device, and it is not sent off the device. Handwriting data is saved in the user's own iCloud private database, which the developer cannot access. The app contains no analytics, ads or third-party SDKs.”
```

後:

```text
- **How we see it**: In Apple's definition, “collecting” means sending data off the device so that the developer or third parties can use it later. In the App, events are only read from and written to the Calendar on the device (except when the user sends a PDF made with “Export Handwriting” to a place the user chooses), and handwriting is only saved in the user's own iCloud (an area the developer cannot access), so we consider that this is not “collecting”.
- **Proposed explanation if App Review asks**: “This app has no server. Calendar data is used with EventKit only to show and edit the events on the device, and it is not sent off the device (except when the user sends a PDF made with “Export Handwriting” to a place the user chooses). Handwriting data is saved in the user's own iCloud private database, which the developer cannot access. The app contains no analytics, ads or third-party SDKs.”
```

- どちらも、足すのは括弧 1 つだけ（:131 は "on the device" と "," の間、:132 は "off the device" と "." の間）。今の字は 1 字も消さない。
- :131 の括弧は、改定後の英語の全文の "How we see it"（`docs/PRIVACY_20270215.en.md` :170）の括弧と 1 字も違わない。:132 の括弧は、改定後の審査の説明文（:171）の括弧の頭（"…to a place the user chooses"）と同じ字（その後の Google の文は入れない）。
- 改定後の :170 の "the developer, or the third-party partners whose code the developer added to the App"（po-6）は入れない（PDF の例外ではないため）。
- :133（Calendar permission text）は替えない（アプリの字の引用。`OPEN_POINTS.md` の 1.18）。

---

## 3. Web（参考。`release151 web` が入れる時に読み直す）

Web の repo（`tegaki-calendar`）の main 3cdb27c の行。公開日までに Web の main が動いていれば、W が読み直してから入れる。

### 3.1 `app/privacy.html`

:31 前:

```html
    <p class="meta">てがきカレンダー（アプリ版）／最終更新：2026年11月8日</p>
```

:31 後:

```html
    <p class="meta">てがきカレンダー（アプリ版）／最終更新：2026年12月XX日</p>
```

:33 前:

```html
    <p><strong>要約</strong>：iPad・iPhone 用のアプリ「てがきカレンダー」は、あなたの情報を<strong>何も集めません</strong>。開発者のサーバーはなく、アカウント登録もなく、広告や解析の仕組みも入っていません。手書きと設定は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。予定は端末の「カレンダー」から読み書きしますが、そのデータがアプリの外に送られることはありません。料金は Apple が扱い、開発者はカード情報を受け取りません。サポートにメールを送ったときの扱いは、第 12 節に書いています。</p>
```

:33 後:

```html
    <p><strong>要約</strong>：iPad・iPhone 用のアプリ「てがきカレンダー」は、あなたの情報を<strong>何も集めません</strong>。開発者のサーバーはなく、アカウント登録もなく、広告や解析の仕組みも入っていません。手書きと設定は、あなたの端末（iPad・iPhone）の中と、あなた自身の iCloud にだけ保存され、開発者は見ることができません。予定は端末の「カレンダー」から読み書きしますが、そのデータがアプリの外に送られることはありません（あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送るときを除きます。第 4 節）。料金は Apple が扱い、開発者はカード情報を受け取りません。サポートにメールを送ったときの扱いは、第 12 節に書いています。</p>
```

:68-70 前:

```html
        <li>予定を日・週・月・年のページに表示するため</li>
        <li>あなたが手書きから作った予定を、あなたが選んだカレンダーに保存するため</li>
        <li>あなたが編集・削除した予定を反映するため</li>
```

:68-70 後:

```html
        <li>予定を日・週・月・年のページに表示するため</li>
        <li>あなたが手書きから作った予定を、あなたが選んだカレンダーに保存するため</li>
        <li>あなたが長押しや「＋予定」で作った予定を、あなたが選んだカレンダーに保存するため</li>
        <li>あなたが複製した予定の写しを、元の予定と同じカレンダーに保存するため</li>
        <li>あなたが編集・削除した予定を反映するため</li>
        <li>各カレンダー（iCloud・Google など）から端末へ予定を取りに行くよう、iOS・iPadOS に頼むため（取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます）</li>
```

:73 前:

```html
      <li><strong>何をしないか</strong>：予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません。あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません。</li>
```

:73 後:

```html
      <li><strong>何をしないか</strong>：予定の中身を、端末の外（開発者やその他の誰か）に送ることはありません（ただし、あなたが「手書きを書き出す」で作った PDF を、あなたが選んだ先へ送ることは別です。PDF には、開いているページの予定が入ります。第 4 節）。あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません。</li>
```

:153-154 前:

```html
      <li><strong>考え方</strong>：Apple の定義では「収集」とは、データを端末の外に送り、開発者や第三者が後から利用できる状態にすることです。本アプリでは、予定は端末内の「カレンダー」との読み書きだけ、手書きは利用者本人の iCloud（開発者が触れない領域）への保存だけなので、「収集」に当たらないと考えます。</li>
      <li><strong>審査で聞かれたときの説明文（案）</strong>：「本アプリにはサーバーがありません。カレンダーのデータは EventKit で端末内の予定を表示・編集するためだけに使い、端末外へ送信しません。手書きデータは利用者自身の iCloud プライベートデータベースに保存され、開発者はアクセスできません。解析・広告・第三者 SDK は含みません。」</li>
```

:153-154 後:

```html
      <li><strong>考え方</strong>：Apple の定義では「収集」とは、データを端末の外に送り、開発者や第三者が後から利用できる状態にすることです。本アプリでは、予定は端末内の「カレンダー」との読み書きだけ（利用者が「手書きを書き出す」で作った PDF を、自分で選んだ先へ送るときを除く）、手書きは利用者本人の iCloud（開発者が触れない領域）への保存だけなので、「収集」に当たらないと考えます。</li>
      <li><strong>審査で聞かれたときの説明文（案）</strong>：「本アプリにはサーバーがありません。カレンダーのデータは EventKit で端末内の予定を表示・編集するためだけに使い、端末外へ送信しません（利用者が「手書きを書き出す」で作った PDF を、利用者が選んだ先へ送るときを除きます）。手書きデータは利用者自身の iCloud プライベートデータベースに保存され、開発者はアクセスできません。解析・広告・第三者 SDK は含みません。」</li>
```

### 3.2 `app/en/privacy.html`

:30 前:

```html
    <p class="meta">Tegaki (App) / Last updated: November 8, 2026</p>
```

:30 後:

```html
    <p class="meta">Tegaki (App) / Last updated: December XX, 2026</p>
```

:34 前:

```html
    <p><strong>Summary</strong>: “Tegaki”, the app for iPad and iPhone, collects <strong>no information</strong> about you. There is no developer server, no account registration, and no advertising or analytics. Your handwriting and settings are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them. The App reads and writes events through the Calendar on your device, but that data is never sent outside the App. Apple handles payments, and the developer does not receive card details. Section 12 explains what happens when you email support.</p>
```

:34 後:

```html
    <p><strong>Summary</strong>: “Tegaki”, the app for iPad and iPhone, collects <strong>no information</strong> about you. There is no developer server, no account registration, and no advertising or analytics. Your handwriting and settings are saved only on your device (iPad or iPhone) and in your own iCloud, and the developer cannot see them. The App reads and writes events through the Calendar on your device, but that data is never sent outside the App (except when you send a PDF you made with “Export Handwriting” to a place you choose; see Section 4). Apple handles payments, and the developer does not receive card details. Section 12 explains what happens when you email support.</p>
```

:69-71 前:

```html
        <li>to show events on the day, week, month and year pages</li>
        <li>to save events you create from handwriting to the calendar you choose</li>
        <li>to apply the changes you make when you edit or delete events</li>
```

:69-71 後:

```html
        <li>to show events on the day, week, month and year pages</li>
        <li>to save events you create from handwriting to the calendar you choose</li>
        <li>to save events you create by touching and holding, or with “+ Event”, to the calendar you choose</li>
        <li>to save the copies of events you duplicate to the same calendar as the original event</li>
        <li>to apply the changes you make when you edit or delete events</li>
        <li>to ask iOS or iPadOS to fetch events from each calendar (such as iCloud and Google) to the device (iOS and iPadOS decide whether to fetch and when the events arrive)</li>
```

:74 前:

```html
      <li><strong>What it is not used for</strong>: The App never sends the contents of events outside the device (to the developer or anyone else). It never creates or changes events on its own while you are not using it.</li>
```

:74 後:

```html
      <li><strong>What it is not used for</strong>: The App never sends the contents of events outside the device (to the developer or anyone else) (this does not cover you sending a PDF you made with “Export Handwriting” to the place you choose; the PDF contains the events on the page that is open (Section 4)). It never creates or changes events on its own while you are not using it.</li>
```

:154-155 前:

```html
      <li><strong>How we see it</strong>: In Apple's definition, “collecting” means sending data off the device so that the developer or third parties can use it later. In the App, events are only read from and written to the Calendar on the device, and handwriting is only saved in the user's own iCloud (an area the developer cannot access), so we consider that this is not “collecting”.</li>
      <li><strong>Proposed explanation if App Review asks</strong>: “This app has no server. Calendar data is used with EventKit only to show and edit the events on the device, and it is not sent off the device. Handwriting data is saved in the user's own iCloud private database, which the developer cannot access. The app contains no analytics, ads or third-party SDKs.”</li>
```

:154-155 後:

```html
      <li><strong>How we see it</strong>: In Apple's definition, “collecting” means sending data off the device so that the developer or third parties can use it later. In the App, events are only read from and written to the Calendar on the device (except when the user sends a PDF made with “Export Handwriting” to a place the user chooses), and handwriting is only saved in the user's own iCloud (an area the developer cannot access), so we consider that this is not “collecting”.</li>
      <li><strong>Proposed explanation if App Review asks</strong>: “This app has no server. Calendar data is used with EventKit only to show and edit the events on the device, and it is not sent off the device (except when the user sends a PDF made with “Export Handwriting” to a place the user chooses). Handwriting data is saved in the user's own iCloud private database, which the developer cannot access. The app contains no analytics, ads or third-party SDKs.”</li>
```

---

## 4. 確かめ

- 3 点の ja が `docs/PRIVACY_20270215.md` の :49・:50・:52 と同じ字であること（`grep -F` で 3 行とも当たる）。
- PDF の例外の括弧の字が、改定後の全文の同じ所の字にあること（`grep -F`。ja :5・:54・:167・:168、en :9・:58・:170・:171）。括弧に「Google」の字が無いこと。
- 今のページのほかの行が 1 字も替わらないこと（`diff` で、足した 3 行と、括弧を足した 4 行と、「最終更新」の 1 行だけ。替えた 4 行は、括弧を取ると今の行と 1 字も違わない）。en も同じ。
- 規約の確認ページの道具（`legal-151/page/build_page.py`）は、この 3 行と 4 行が上の形のとおりかを確かめてから載せる（違えば止まる）。
- これが §10 の「小さな文言の修正」に当たるかは法律の判断で、`OPEN_POINTS.md` の 1.9 に【要確認】で書いた（既定: 小さな直し。集める情報も働きも変わらず、今の働きと、1.0 からある PDF の書き出しを正しく書くだけ）。
