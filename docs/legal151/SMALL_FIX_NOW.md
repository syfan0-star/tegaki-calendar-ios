# 今のプライバシーポリシーの小さな直し（公開日に入れる。1.5.1 D2 の下書き）

> **これは下書きです（要本人承認）**。字は規約の確認ページで見せ、本人の「規約の改定はこの内容でよい」に含めます（`docs/R1_5_1_CONTRACT.md` §7.6「今のプライバシーポリシーの小さな直し」）。
>
> **いつ**: 公開日（1.5.1 が日本の店で「配信中」になった日）に、`release151 web` が Web の `app/privacy.html`・`app/en/privacy.html` に入れ、同じ日に repo の `docs/PRIVACY.md`・`docs/PRIVACY.en.md` にも入れる。**今はどのファイルも替えていません**。
>
> **何を**: 改定後の P-5 のうち Google でない所（予定の複製、手書きからでない予定の作成、iOS・iPadOS に予定の取得を頼むこと）だけ。§3「何に使うか」が 1.5 の働きを書いていない（1.5 の宿題 0i-34）ので、今の §10「小さな文言の修正は、このページの「最終更新」を更新するだけの場合があります」の小さな直しとして入れ、「最終更新」を替える。足す 3 点は、改定後の全文（`docs/PRIVACY_20270215.md` の :49・:50・:52）と 1 字も違わない字にした（E の日の入れ替えで字が動かないように）。
>
> **しないこと**: Google の接続の字（3 の 2 など）は入れない。「何をしないか」「Google カレンダーについて」「許可の取り消し」は替えない（Google の接続の字を入れないため）。利用規約は替えない。
>
> **見直し 2 で分かったこと**: 今のページの要約（:3）と「何をしないか」（:42）、付録 B（:127・:128）には、「手書きを書き出す」の PDF（開いているページの予定が入り、利用者が選んだ先へ送れる）の例外が書いていない（1.0 から。改定後の全文には第 3 稿で書いた）。この直しに足すかはリードが決める（`OPEN_POINTS.md` の 1.19 の (4)）。**この稿では足していない**。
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

### 3.2 `app/en/privacy.html`

:30 前:

```html
    <p class="meta">Tegaki (App) / Last updated: November 8, 2026</p>
```

:30 後:

```html
    <p class="meta">Tegaki (App) / Last updated: December XX, 2026</p>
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

---

## 4. 確かめ

- 3 点の ja が `docs/PRIVACY_20270215.md` の :49・:50・:52 と同じ字であること（`grep -F` で 3 行とも当たる）。
- 今のページのほかの行が 1 字も替わらないこと（`diff` で、足した 3 行と「最終更新」の 1 行だけ）。
- これが §10 の「小さな文言の修正」に当たるかは法律の判断で、`OPEN_POINTS.md` の 1.9 に【要確認】で書いた（既定: 小さな直し。集める情報も働きも変わらず、今の働きを正しく書くだけ）。
