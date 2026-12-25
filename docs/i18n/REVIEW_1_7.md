# 1.7 の店と SUPPORT の文の逆翻訳と確かめ（D2 の下書き、2026-12-22。2026-12-25 に 2 つの点を足した）

> **配らない文書です**（店にも Web にも出さない）。対象の版: **1.7**（契約 [R1_7_CONTRACT.md](../R1_7_CONTRACT.md) §7.2〜§7.5）。D3 の確認ページの元になります。
> `REVIEW.md` に節を足さず、別のファイルにしました。1.6.1 の D2（枝 `r161-w-d2`）が `REVIEW.md` の終わりに §29 を足すので、同じ所を 2 つの枝が書くと取り込みでぶつかるためです。1.7 の承認の後に `REVIEW.md` の §30 として移すかどうかは、D2 の直しの役が決めます。

- **書いた人**: D2 の役 A（新機能の文の 13 のファイル・審査メモ・SUPPORT 日英）、役 W（規約類の下書き [docs/legal17/SMALL_FIX_1_7.md](../legal17/SMALL_FIX_1_7.md)）。枝 `r17-w-text`（`r17-plan` c8445fe から）。手元だけ（push していない）。
- **逆翻訳。元を見ない逆翻訳ではありません**: 書いた同じ役が、自分の訳を日本語に訳し戻しました（役 X）。元の日本語を知ったまま訳し戻したので、ずれを見落としている事があります。
- **判定**: 同じ役が、意味・アプリの語・事実（契約 §3）で判定しました（役 R）。
- **2026-12-25 の足し（枝 `r17-w-d2`、手元だけ）**: 本人の依頼の 2 つ（作った後の予定のカレンダーの変更、広い範囲の消しゴム）が 1.7 に入ったので、新機能の文に点 6・7 を足し、前の点 6（K-8）を点 8 にしました。点 1〜5 と 8 は 1 字も替えていません。書いた人は D2 の足しの役（text）。§1.1〜§1.10 の点 6・7 の逆翻訳と判定も同じ役で、**元を見ない逆翻訳ではありません**。どこを替えたかは §5.2。
- **母語の人の確認ではありません。** 店の文の最後の行（訳は AI が作った、の 1 行）は 1.5.1 からの各フォルダの字のまま。
- **en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し**（`locales.json` の `copyOf`）。es-ES と es-MX は、点 7 の最後の 1 文（es-ES「ya se ha corregido」、es-MX「ya se corrigió」）と最後の訳の 1 行（1.5.1 からの各フォルダの字）だけが違い、ほかは 1 字も同じ。pt-PT は pt-PT の言い方（fotografia・fototeca・ecrã・programador・「Toque … e mantenha o dedo」）で書き、アプリの語は pt-BR の字（アプリに pt-PT の字は無い）。

## 1. 新機能の文（8 つの点）

ja の元（`docs/store/ja/whatsnew.txt`。source-ja は同じ 8 つの点 → 空の行 → 訳についての 1 行）:

1. 日・週・月のページに、写真を貼れるようになりました。ツールバーの「貼る」から、アルバムの写真を選びます。アルバム全体へのアクセスの許可は求めません。貼った写真の上にも、Apple Pencil で書けます。
2. PDF も貼れます。紙には PDF の 1 ページ目が写真のように出て、角に全部のページの数が出ます。紙の上の PDF を押すと、全部のページを読めます。紙に出すページは、あとで替えられます。画像のファイル（JPEG・PNG など）も、写真として貼れます。
3. 打った文を、付箋のような「文字の札」にして貼れます。色は 5 つ、字の大きさは 3 つから選べます。札を押すと、文を直せます。
4. 貼った物は、指で長押しすると持ち上がり、そのまま動かせます（「指でも書く」がオンのときは、少し長めに押します）。四隅の丸で大きさを変えたり、メニューから消したりもできます。動かす・大きさを変える・消すの後は、画面の下に出る「取り消す」で戻せます。年のページには貼れません。
5. 写真・PDF・文字の札は、あなたの端末と iCloud にだけ保存し、iCloud の容量を使います。開発者は見られません。写真の撮影場所などの情報は、外して保存します。
6. 作った後の予定も、カレンダー（仕事・家族など）を変えられるようになりました。予定を開いて「カレンダー」の行で選び、「保存」を押します。繰り返しの予定では、すべての回のカレンダーが変わります。
7. 消しゴムで広い範囲を一度に消したとき、消えた線が戻ってしまうことがあったのを直しました。
8. iPad と iPhone の両方をこの版にしてください。前の版の端末では、貼った物は見えません（消えはしません）。その端末で見えないまま上に書くと、この版では、その字が写真などに重なって見えます。

契約 §7.2 の骨との対応: 骨 1 → 点 1、骨 2 → 点 2、骨 3 → 点 3、骨 4 → 点 4、骨 5 → 点 5、骨 6（K-8）→ 点 8。点 6・7 は骨に無い（2026-12-25 の本人の依頼。§5.2）。骨に無くて足した事: 点 1 の「許可は求めない」（§7.3 と同じ事実）、点 2 の「角に全部のページの数」「出すページは替えられる」「画像のファイルも」（§3 の働き）、点 3 の「色 5 つ・字の大きさ 3 つ・押すと直せる」、点 4 の「指でも書く」の時の長め・「取り消す」・年のページ、点 5 の「iCloud の容量を使う」「撮影場所などの情報を外す」、点 8 の「見えないまま上に書くと重なって見える」（契約 §3 の古い版との組み合わせ）。書かなかった事: 数の上限（写真 10 枚・1 ページ 30 個・PDF 20 MB・画像 50 MB）。値は契約で「仮」の所があるので、店の文には書かず SUPPORT にだけ書いた（§6 の 2）。

### 1.1 en-US（en-GB・en-AU・en-CA も）

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 日・週・月のページに写真を挿入できるようになりました。ツールバーの「Insert」を押し、ライブラリから写真を選びます。アプリはライブラリ全体へのアクセスを求めません。挿入した写真の上に Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、その角にページの数が出ます。紙の上の PDF を押すと、全部のページを読めます。紙に出すページは後で変えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文を、付箋のように見える「Text Label」として挿入できます。5 つの色と 3 つの字の大きさから選びます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で長押しすると持ち上がり、動かせます（「Use Finger」がオンの時は少し長く押す）。四隅の取っ手（handles）で大きさを変えるか、メニューから消します。動かす・大きさを変える・消すの後、画面の下の「Undo」を押すと戻ります。年のページには挿入できません。 | ○（ja の「丸」を handles にした。§6 の 5） |
| 5 | 写真・PDF・文字のラベルは、あなたの端末とあなたの iCloud にだけ保存され、iCloud の容量を使います。開発者は見られません。写真の場所などの情報は、保存の前に外されます。 | ○ |
| 6 | 予定を作った後で、そのカレンダーを変えられるようになりました（例えば仕事や家族）。予定を開き、「Calendar」の行でカレンダーを選び、「Save」を押します。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 広い所を消しゴムで一度になぞって消すと、消した線が時々戻って来ていました。直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版にしてください。前の版の端末は挿入した物を出しません（消えてはいません）。見ないままそこで書くと、この版では、その字が写真などの上に出ます。 | ○ |

### 1.2 de-DE

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 日・週・月のページで、写真を挿入できるようになりました。ツールバーの「Einfügen（挿入）」を押し、メディアライブラリから写真を選んでください。アプリはメディアライブラリ全体へのアクセスを求めません。挿入した写真にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。紙にどのページを出すかは後で変えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文を、付箋のように見える「Textetikett（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で押したままにすると持ち上がり、動かせます（「Fingereingabe（指の入力）」がオンなら少し長く押す）。四隅の Aktivpunkte（つまみ）で大きさを変え、メニューから消します。動かす・大きさを変える・消すの後、画面の下の「Widerrufen（取り消す）」を押すと元に戻ります。年のページには何も挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、端末と自分の iCloud にだけ保存され、iCloud の容量を使います。開発者は見られません。写真の撮影場所などの情報は保存の前に外されます。 | ○ |
| 6 | 予定のカレンダー（例えば仕事や家族）を、作った後でも変えられるようになりました。予定を開き、「Kalender」の行でカレンダーを選び、「Sichern」を押します。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所を一度に消すと、消した線が時々また出ていました。この不具合は直っています。 | ○ |
| 8 | iPad と iPhone の両方をこの版に更新してください。前の版の端末では挿入した物は出ません（消されません）。見ないままそこで書くと、この版では字が写真などの上に重なります。 | ○ |

### 1.3 fr-FR（fr-CA も）

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | これからは日・週・月のページに写真を挿入できます。ツールバーの「Insérer（挿入）」を押し、フォトライブラリから写真を選びます。アプリはフォトライブラリ全体へのアクセスを求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。紙に出すページは後で変えられます。画像ファイル（JPEG・PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文は、付箋に似た「Étiquette de texte（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物に指を置いたままにすると持ち上がり、動かせます（「Écrire au doigt（指で書く）」がオンの時は少し長く）。四隅の poignées（つまみ）で大きさを変え、メニューから消せます。動かす・大きさを変える・消すの後、画面の下の「Annuler（取り消す）」を押すと戻ります。年のページには何も挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、端末と自分の iCloud にだけ保存され、iCloud の容量を占めます。開発者は見られません。写真の撮影場所などの情報は、保存の前に外されます。 | ○ |
| 6 | これからは、予定を作った後で、そのカレンダーを変えられます（例えば仕事や家族）。予定を開き、「Calendrier」の行でカレンダーを選び、それから「Enregistrer」を押します。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所をひとなぞりで消すと、消した線が時々また出ていました。この問題は直っています。 | ○ |
| 8 | iPad と iPhone の両方をこの版にしてください。前の版の端末では挿入した物は出ません（消されません）。見ないままそこで書くと、この版では字が写真などの上に出ます。 | ○ |

- « » の内側は U+00A0（12 か所。点 6 で 4 か所増えた）。1.6 までの fr-FR と同じ組み方。

### 1.4 it

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 今は、日・週・月のページに写真を挿入できます。ツールバーの「Inserisci（挿入）」を押し、ライブラリから写真を選んでください。アプリはライブラリ全体へのアクセスを求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。紙に出すページは後で変えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文は、付箋に似た「Etichetta di testo（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で押したままにすると持ち上がり、動かします（「Scrivi con il dito（指で書く）」がオンの時は少し長く）。四隅の punti di trascinamento（つまみ）で大きさを変え、メニューから消せます。動かす・大きさを変える・消すの後、画面の下の「Annulla（取り消す）」を押すと戻ります。年のページには何も挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、端末とあなたの iCloud にだけ保存され、iCloud の容量を占めます。開発者は見られません。写真の撮影場所などの情報は保存の前に外されます。 | ○ |
| 6 | 今は、予定を作った後でも、そのカレンダーを変えられます（例えば仕事や家族）。予定を開き、「Calendario」の行でカレンダーを選び、「Salva」を押してください。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所をひとなぞりで消すと、消した線が時々また出ていました。問題は解決しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版にしてください。前の版の端末では挿入した物は出ません（消されません）。見ないままその上に書くと、この版では字が写真などの上に出ます。 | ○ |

### 1.5 es-ES・es-MX（点 7 の最後の 1 文のほかは同じ字）

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 今は、日・週・月のページに写真を挿入できます。ツールバーの「Insertar（挿入）」を押し、フォトライブラリから写真を選びます。アプリはフォトライブラリ全体へのアクセスを求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF のファイルも挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。後で、紙に出すページを変えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | キーボードで打った文は、付箋に似た「Etiqueta de texto（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で押したままにすると持ち上がり、それから動かします（「Usar el dedo（指を使う）」がオンの時は少し長く押す）。四隅の puntos de selección（つまみ）で大きさを変え、メニューから消せます。動かす・大きさを変える・消すの後、画面の下の「Deshacer（取り消す）」を押すと戻ります。年のページには何も挿入できません。 | ○（es-MX の言い方は §6 の 6） |
| 5 | 写真・PDF・文字のラベルは、端末と自分の iCloud にだけ保存され、iCloud の容量を使います。開発者は見られません。写真の場所などの情報は保存の前に外されます。 | ○ |
| 6 | 今は、予定を作った後で、そのカレンダーを変えられます（例えば仕事や家族）。予定を開き、「Calendario」の行でカレンダーを選び、「Guardar」を押してください。繰り返す予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所をひとなぞりで消すと、消した線が時々また出ていました。この問題はもう直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版にしてください。前の版の端末では挿入した物は出ません（消されません）。見ないままそこで書くと、この版では書いた物が写真などの上に出ます。 | ○ |

### 1.6 pt-BR

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 今は、日・週・月のページに写真を挿入できます。ツールバーの「Inserir（挿入）」を押し、ライブラリから写真を選びます。アプリはライブラリ全体へのアクセスを求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。後で、紙に出るページを替えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文は、付箋に似た「Etiqueta de texto（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で押したままにすると持ち上がり、それから動かします（「Usar o dedo（指を使う）」がオンの時は少し長く押す）。四隅の puxadores（つまみ）で大きさを変え、その物のメニューから消せます。動かす・大きさを変える・消すの後、画面の下の「Desfazer（取り消す）」を押すと戻ります。年のページには何も挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、端末と自分の iCloud にだけ保存され、iCloud の容量を使います。開発者は見られません。写真の場所などの情報は、保存の前に外されます。 | ○ |
| 6 | 今は、予定を作った後で、そのカレンダーを変えられます（例えば仕事や家族）。予定を開き、「Calendário」の行でカレンダーを選び、「Salvar」を押してください。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所を一度に消すと、消した線が時々また出ていました。この問題は直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版に更新してください。前の版の端末では挿入した物は出ません（消されません）。見ないままそこで書くと、この版では書いた物が写真などの上に出ます。 | ○ |

### 1.7 pt-PT

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | これからは日・週・月のページに写真を挿入できます。ツールバーの「Inserir（挿入）」を押し、フォトライブラリから写真を選びます。アプリはフォトライブラリ全体へのアクセスを求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。PDF の 1 ページ目が写真のように紙に出て、角にページの数があります。紙の上の PDF を押すと全部のページを読めます。後で、紙に出るページを替えられます。画像ファイル（JPEG や PNG など）も写真として挿入できます。 | ○ |
| 3 | キーボードで打った文は、付箋に似た「Etiqueta de texto（文字のラベル）」として挿入できます。5 つの色と 3 つの字の大きさから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物に触れて指を置いたままにすると持ち上がり、それから動かします（「Usar o dedo（指を使う）」がオンの時は少し長く指を置く）。四隅の pontas de seleção（つまみ）で大きさを変え、その物のメニューから消せます。動かす・大きさを変える・消すの後、画面の下の「Desfazer（取り消す）」を押すと戻ります。年のページには何も挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、端末と自分の iCloud にだけ保存され、iCloud の容量を使います。開発者（programador）は見られません。写真の場所などの情報は、保存の前に外されます。 | ○ |
| 6 | 今は、予定を作った後で、そのカレンダーを変えられます（例えば仕事や家族）。予定を開き、「Calendário」の行でカレンダーを選び、「Salvar」を押してください。繰り返しの予定では、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所を一度に消すと、時々、消した線がまた出ていました。この問題は直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版にしてください。前の版の端末では挿入した物は出ません（消されません）。見ないままそこで書くと、この版では書いた物が写真などの上に出ます。 | ○ |

### 1.8 ko

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | これで日・週・月のページに写真を挿入できます。ツールバーの「삽입（挿入）」を押して、写真の保管庫から写真を選びます。アプリは写真の保管庫全体へのアクセスの権限を求めません。挿入した写真の上にも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。紙には PDF の最初のページが写真のように出て、角に全部のページの数が出ます。紙の上の PDF を押すと、全部のページを読めます。紙に見せるページは後で替えられます。画像ファイル（JPEG・PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文を、付箋のような「텍스트 라벨（テキストのラベル）」として挿入できます。色は 5 つ、字の大きさは 3 つから選べます。ラベルを押すと文を直せます。 | ○ |
| 4 | 挿入した物を指で長く押すと浮き上がり、そのまま動かせます（「손가락으로 쓰기（指で書く）」がオンの時は少し長めに押す）。四隅の 선택 포인트（選択のポイント）で大きさを変えたり、メニューから消したりもできます。動かす・大きさの変更・消すの後は、画面の下に出る「실행 취소（取り消す）」で戻せます。年のページには挿入できません。 | ○ |
| 5 | 写真・PDF・テキストのラベルは、使う人の端末と iCloud にだけ保存し、iCloud の容量を使います。開発者は見られません。写真の撮影場所などの情報は外してから保存します。 | ○ |
| 6 | これで、予定を作った後でも、その予定のカレンダー（職場、家族など）を変えられます。予定を開き、「캘린더」の行でカレンダーを選んでから「저장」を押します。繰り返しの予定は、繰り返すすべての予定のカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い所を一度に消すと、消した線が時々また現れていた問題を解決しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版に更新してください。前の版の端末では挿入した物が見えません（消えはしません）。その端末で見えないまま上に書くと、この版ではその字が写真などと重なって見えます。 | ○ |

- 「연 페이지（年のページ）」はアプリの ko の字（「연 페이지(%@)」）と同じ語。

### 1.9 zh-Hans

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 今は日・週・月のページに写真を挿入できます。ツールバーの「插入（挿入）」を軽く押し、それから写真のライブラリから写真を選びます。App はあなたの写真のライブラリ全体へのアクセスを求めません。挿入した写真の上でも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。紙の上に写真のように PDF の第 1 ページが出て、角に全部のページの数が出ます。紙の上の PDF を軽く押すと全部のページを読めます。紙に出すページは後で替えられます。画像ファイル（JPEG・PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文字を、付箋のような「文字标签（文字のラベル）」にして挿入できます。色は 5 種、字の大きさは 3 種から選べます。ラベルを軽く押すと文字を直せます。 | ○ |
| 4 | 挿入した物を指で長押しすると浮き上がり、そのまま動かせます（「用手指书写（指で書く）」をオンにしている時は少し長めに押してください）。四つの角の抓取点（つまみ）で大きさを変えられ、メニューから消すこともできます。動かす・大きさを変える・消すの後、画面の下に出る「撤销（取り消す）」を軽く押すと戻ります。年のページには挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、あなたの端末とあなた自身の iCloud にだけ保存され、あなたの iCloud の容量を使います。開発者は見られません。写真の撮影場所などの情報は保存の前に外します。 | ○ |
| 6 | 今は、予定を作った後でも、それが入っているカレンダーを変えられます（例えば仕事、家庭）。予定を開き、「日历」の行でカレンダーを選び、それから「保存」を軽く押します。繰り返しの予定なら、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い区域を一度に消した後、消した線が時々また現れる問題を直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版に更新してください。古い版の端末では、挿入した物は出ません（消されません）。その端末で見えない時に上に書くと、この版では、その手書きが写真などと重なって出ます。 | ○ |

### 1.10 zh-Hant

| 点 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | 今は日・週・月のページに写真を挿入できます。ツールバーの「插入（挿入）」を一度押し、それから写真のライブラリから写真を選びます。App はあなたの写真のライブラリ全体の利用を求めません。挿入した写真の上でも Apple Pencil で書けます。 | ○ |
| 2 | PDF も挿入できます。紙の上に写真のように PDF の第 1 ページが出て、角に全部のページの数が出ます。紙の上の PDF を一度押すと全部のページを読めます。紙に出すページは後で替えられます。画像ファイル（JPEG・PNG など）も写真として挿入できます。 | ○ |
| 3 | 打った文字を、付箋のような「文字標籤（文字のラベル）」にして挿入できます。色は 5 種、字の大きさは 3 種から選べます。ラベルを一度押すと文字を直せます。 | ○ |
| 4 | 挿入した物を指で長押しすると浮き上がり、そのまま動かせます（「用手指書寫（指で書く）」をオンにしている時は少し長めに押してください）。四つの角の抓取點（つまみ）で大きさを変えられ、メニューから消すこともできます。動かす・大きさを変える・消すの後、画面の下に出る「還原（取り消す）」を一度押すと戻ります。年のページには挿入できません。 | ○ |
| 5 | 写真・PDF・文字のラベルは、あなたの端末とあなた自身の iCloud にだけ保存され、あなたの iCloud の容量を使います。開発者は見られません。写真の撮影場所などの情報は保存の前に外します。 | ○ |
| 6 | 今は、予定を作った後でも、それが入っているカレンダーを変えられます（例えば仕事、家庭）。予定を開き、「行事曆」の行でカレンダーを選び、それから「儲存」を一度押します。繰り返しの予定なら、一連の予定すべてのカレンダーが変わります。 | ○ |
| 7 | 消しゴムで広い区域を一度に消した後、消した線が時々また現れる問題を直しました。 | ○ |
| 8 | iPad と iPhone の両方をこの版に更新してください。古い版の端末では、挿入した物は出ません（消されません）。その端末で見えない時に上に書くと、この版では、その手書きが写真などと重なって出ます。 | ○ |

### 1.11 まとめ

| 対象 | 行 | 判定 |
| --- | ---: | --- |
| en-US（en-GB・en-AU・en-CA も） | 8 | ○ 8（点 4 の「丸」→ handles は §6 の 5） |
| de-DE・fr-FR（fr-CA も）・it・es-ES／es-MX・pt-BR・pt-PT・ko・zh-Hans・zh-Hant | 72 | ○ 72 |
| 訳についての 1 行（10 の訳と en-US） | — | —（1.5.1 と 1 字も同じ） |
| **計** | **80** | **○ 80・× 0**（書いた人と同じ役の判定。母語の人の確認ではない） |

## 2. アプリの新しい字の案（店の文と SUPPORT が引く物）

契約 §7.1 の新しいキーの字は D2 でアプリの字として決まります。この枝はアプリの字に触れていない（`Localizable.xcstrings` と `tools/l10n` は替えていない）ので、店の文は下の **案** の字を引用符で囲みました。アプリの字が違う字に決まったら、店の文と SUPPORT の字をアプリの字に合わせます（whatsnew17 の `APP_TERMS` が、引用符の中の字とアプリの字が同じかを見る）。

| 案のキー | ja | en | de | fr | es | it | pt-BR | ko | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `toolbar.paste`（ツールバーのボタン） | 貼る | Insert | Einfügen | Insérer | Insertar | Inserisci | Inserir | 삽입 | 插入 | 插入 |
| `paste.label`（メニューの項目と札の名前） | 文字の札 | Text Label | Textetikett | Étiquette de texte | Etiqueta de texto | Etichetta di testo | Etiqueta de texto | 텍스트 라벨 | 文字标签 | 文字標籤 |

- 語を選んだわけ: 「貼る」の en を Paste にすると、iOS の「ペースト」（クリップボード）と取り違える。Insert はファイルの中に物を入れる時の iOS・iPadOS の言い方（Pages・Notes の「挿入」）。ほかの言語もその言語の「挿入」の字。札は「付箋」の字を避けた（メモの付箋の働きと思われないため）。
- SUPPORT の日英だけが引く字（ja / en。10 言語の字は D2 のアプリの字で決まる）: メニューの「写真」/ “Photo”、「ファイル」/ “File”、札の画面の決めのボタン「貼る」/ “Insert”、長押しのメニュー「開く」/ “Open”・「表示するページ」/ “Page to Show”・「削除」/ “Delete”、設定の節「写真と PDF」/ “Photos and PDFs”、ボタン「写真と PDF を書き出す」/ “Export Photos and PDFs”、届いていない時の「まだ届いていません」/ “Not downloaded yet”、元が無い時の「元の写真が iCloud にありません」/ “The original photo is not in iCloud”（PDF は「元の PDF が iCloud にありません」/ “The original PDF is not in iCloud”。D2 の X2）、PDF の角の「PDF・12」/ “PDF · 12”。
- 今あるアプリの字（確かめ済み）: 「指でも書く」`toolbar.fingerToggle`（Use Finger ほか 9 言語）、「取り消す」`toast.event.undo`（Undo ほか）、「元に戻す」`toolbar.undo`、「今すぐ同期」`settings.sync.now`（Sync Now）、設定の「同期」`settings.sync.header`・「データ」`settings.data.header`、「このページを PDF」`export.pdf.title`（This Page as PDF）、「この端末の手書きを全て消す」`settings.data.eraseAll`、「手書きを書き出す」`settings.data.export`。

## 3. 審査メモ（`docs/store/review-note.txt`、3,967 B。2026-12-25 の足しの前は 3,895 B、見直しの前は 3,980 B）

替えた所: 「What is new in 1.6」の段を「What is new in 1.7」の 4 つの点に替えた。記録（「記録」の画面）の段の中身の並びに「item kinds and counts」を足した（`NOTE_EDITS`、§6 の 4）。最後の日本語の要約を 1.7 の物にした（終わりの「データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」は 1.6 と同じ字）。ほかの段は 1 字も替えていない。2026-12-22 の見直しで、点 2 の PDF の誤りを直し、上限 4,000 B までの余裕を 105 B にした（点 1・3 と要約を短くした。§5.1）。下の表は見直しの後の字。

| 行 | 逆翻訳 | 判定 |
| --- | --- | --- |
| 1 | ツールバーの新しいボタン「Insert」で、日・週・月のページに物を置ける: 「Photo」（PhotosPicker。写真のライブラリの許可は無い）、「File」（「ファイル」で選んだ PDF か画像）、「Text Label」（打った付箋）。PDF は 1 ページを出し、Quick Look で開く。物を指で長押しすると動かせ、角のつまみで大きさが変わり、メニューで消える。 | ○（見直しの後の字。「Apple Pencil は書くだけ」は外した: あいまいで、上限までの余裕のため。§5.1） |
| 2 | 写真と画像は描き直し、場所などの情報を外す。PDF は選んだまま保つ。どれも端末と、利用者本人の iCloud のプライベートデータベースにだけ置く。開発者は読めない。新しい権限・entitlement・Info.plist の文は無い。App Privacy は「データの収集なし」のまま。 | ○（見直しの後の字。前の字「写真と PDF は描き直して保存し（場所などの情報は無い）」は、最初の判定で ○ にしたが、PDF について事実でなかった: 契約 §3.9 では元の PDF をそのまま本体（`kind` ＝ `pdf`）として保存し、描くのは表示ページの絵だけ。PDF の作成者などの情報は残る。§5.1） |
| 3 | 確かめ方（写真は要らない）: 月のページで「Insert」>「Text Label」を押し、言葉を打ち、「Insert」を押し、それから札を長押しして動かす。 | ○ |
| 4 | 予定の画面の「Calendar」の行で、もうある予定のカレンダーも変えられるようになった（カレンダーが 2 つ要る）。 | ○（2026-12-25 に足した。行が押せるのは、入れられるカレンダーが 2 つ以上ある時（`EventCalendarRow`）なので、試す人のために書いた） |
| 5 | 前の版: 1.6.1 は（予定の）画面の日付と時刻の行を作り直した。1.6 は繰り返しの予定を足した。 | ○（前の行 4。1.6.1 の段の字が D2 の 1.6.1 の物と食い違わないように、短くした。上の行が event editor と言うので “the event editor's” を “the editor's” に） |
| 試し方（To test） | …1.3 の分: 週のページを横に動かし（iPad は 1 本、iPhone は 2 本の指）、2 つの週の境目をまたいで線を書く。 | ○（2026-12-25 に短くした。外した字: 境目が土曜から日曜か日曜から月曜かの説明と「try Settings > Pages」。どちらも 1.3 の働きの細かい所で、1.7 の審査に要る事ではない） |
| 記録 | …カレンダーの種類・数・変更、繰り返しの種類、この回か以降すべてかの選び、項目の種類と数だけが入る… | ○（2026-12-25 に「changes」を足した。予定のカレンダーを変えると、記録に `event calendar move …`（系列か 1 つか・ほかの欄も替えたか・同じアカウントか）か `event calendar fail …`（番号か言葉）の行が書かれるため。名前・日・題は書かれない） |
| 要約 | 「貼る」で日・週・月のページに写真・PDF・画像・文字の札を貼れる（写真の許可は不要）。写真と PDF は端末と本人の iCloud だけに置き、開発者は読めない。予定のカレンダーも後から変えられる。… | ○（日本語のまま。見直しの後に短くした。§5.1。カレンダーの 1 文は 2026-12-25） |

- 審査メモはほかのサービスの名前を書いてよい所だが、1.7 の新しい字には無い。

## 4. SUPPORT（日英）

- 新しい節: 「写真・PDF・文字の札を貼るには？」/ “How do I insert photos, PDFs and text labels?”。置き場所は「手書きを書き出すには？」の後、「ツールバーをしまうには？」の前（1.6.1 の D2 が新しい節を足すのは「予定を繰り返すには？」の前なので、違う所にした）。中身は契約 §7.4 の並び（貼り方・動かす／大きさ／消す／取り消す・開く・PDF の表示するページ・年のページ・30 個・同期（自分の iCloud・縮小版が先・省データモード）・iCloud の容量（写真と PDF の送りを先に止める・合計は 設定 › 写真と PDF）・zip の書き出し・古い版では見えない（消えない）・全て消すで消える）に、契約 §3 の働き（10 枚まで・20 MB／50 MB・パスワードの PDF・Live Photos・選んだ形が 10 秒ほどで消える・指でも書くの時のなぞる／押す・予定が上・2 本の指・投げなわと消しゴム・VoiceOver・閲覧専用）を足した。
- 今の節への足し: 「無料試用が終わったら」に閲覧専用の時の 1 文、「自分のデータを全部消すには？」に 1 つの箇条（写真・PDF・札も消える・通信が無い時・ほかの端末・古い版の端末で押した時は、30 日ほどたってから 1.7 以上の端末を開いた時に消す。§5.1）、「手書きを書き出すには？」に JSON の取り込みで写真と PDF は戻らない事と zip を残す事（契約 §7.4 の太字の 1 文）・ページの PDF に貼った物も入る事、「iPad と iPhone で版が違うと？」に 1.7 の段、「既知の制限」に 1 行。
- 英語の節は日本語の節と同じ箇条を同じ順に並べた（新しい節の箇条の数は日英とも 30。今の節への足しの 6 か所も同じ）。en の字の逆翻訳は ja の字と同じ意味（○）。違いは 1 つ: ja の見出しは「貼るには」、en は “insert”（アプリの字の案に合わせた）。
- SUPPORT に書いた数（10 枚・20 MB・50 MB・30 個・10 秒ほど・0.3〜1 MB・30 日ほど）は契約 §3 の値で、§3.17 の「仮」の値を含む（§6 の 2）。「最終更新」は替えていない（D5 で公開の日に）。
- ほかのサービスの名前は、足した字には無い（今の節にある所は替えていない）。

## 5. 確かめの結果（2026-12-22、`r17-w-text` の作業の木で）

| 確かめ | 結果 |
| --- | --- |
| Emoji=Yes の字（emoji-data 16.0、sha256 f1365a51… を確かめて読んだ）・U+1F000 から上・異体字セレクタ・幅の無い字・BOM・制御の字・私用の字・Cf／Zl／Zp／Cn／Cs／Co・U+034F・ハングルの埋め字・U+FFFC／U+FFFD・U+0020 でない空白（U+00A0 は fr-FR と写しの fr-CA だけ）・↶ U+21B6・U+20E3 | 13 のファイルと写しの 4 ロケール・審査メモとも 0 |
| NFC | 全部 NFC |
| 長さ（Connect の上限: 新機能の文 4,000 字、審査メモ 4,000 B） | 新機能の文は 581〜2,041 字（最も長いのは fr-FR）。審査メモは 3,895 B（3,659 字。見直しの前は 3,980 B・3,714 字） |
| 禁じた語（ほかのサービスの名前・秒・「数字＋回」の回数） | 新機能の文 13 のファイル・写し 4 で 0。審査メモ・SUPPORT の足した字・規約の下書き・この文書・locales.json と README の足した字にほかのサービスの名前は 0 |
| 点の数・形 | 13 のファイルとも 6 つの点。ja は「・」、ほかは「• 」。ja に訳の行は無い。ほかは空の行の後に 1.5.1 からの訳の 1 行（1 字も同じ）。ファイルの終わりは改行 1 つ |
| source-ja | ja の 6 つの点で始まる |
| es-ES と es-MX | 6 つの点が同じ字 |
| 今あるアプリの字 | 「指でも書く」（ja と 11 のフォルダ）と「取り消す」（en-US と 10 の訳）が、各言語のアプリの字と同じ字で引用符の中にある（pt-PT は pt-BR、es は es） |
| `tools/l10n/lint.py --only L-9` | ok（12 ロケール） |
| 持ち主の名前・メール・手元の道の字 | 0 |

確かめの道具は手元のスクラッチパッドの `check17.py`（repo には入れていない。whatsnew16 の規則を写して独立に書いた物。whatsnew17 ができたら、そちらで確かめ直す）。

## 5.1 見直し（2026-12-22）の直し

D2 の文の見直し（別の役。保存された出力と契約で確かめた物）の must 1・should 2・nit 5 のうち、正しかった物をこの枝の新しい commit に入れた。契約は第 4 版（`r17-plan` ff7e723）で確かめた。

| 見直し | 直した所 | 扱い |
| --- | --- | --- |
| must: 審査メモの点 2「Photos and PDFs are re-encoded (no location or other metadata)」は PDF について事実でない | `review-note.txt` の点 2 を「Photos and images are re-encoded without location or other metadata; PDFs are kept as picked. All stay only on the device and …」にした。§3 の行 2 の判定を直した | 見直しの案のとおり（画像のファイルも写真の道で描き直すので「Photos and images」にした。契約 §3.8 の画像のファイル） |
| should: 審査メモの余裕が 20 B しかない | 点 1 の「 Apple Pencil only writes.」を外し、「the system」「from the system file picker」を「PhotosPicker」「picked in Files」に、「typed text on a sticky note」を「a typed sticky note」に、点 3 の「;」を「,」に、日本語の要約の頭を短くした。3,980 B → **3,895 B**（余裕 105 B） | 「no photo library permission」と「(no photo needed)」は残した（契約 §7.3 の太字の事と、写真の無い試し方） |
| should: 規約の下書き P4「30 日の後に消します」は言い切りすぎ | `SMALL_FIX_1_7.md` の P4（日英）を「1.7 以上の端末を開いたときに、30 日以上たったものから消します」／ “… when it is opened, once 30 days have passed” に。§1 の表・§7 の逆翻訳・§8 の 5 も。SUPPORT 日英の 2 か所の「30 日ほど後に」も同じ補い（「30 日ほどたってから、1.7 以上の端末を開いたときに」） | 契約 §3.7 の掃除（4 条件・前面に戻った時・1 日 1 回まで）。契約 §7.5 の箇条の字に同じ補いをするかは契約の役へ（`SMALL_FIX_1_7.md` §8 の 5） |
| nit: SUPPORT の「設定 › 写真と PDF（貼った物があるときだけ出ます）」は契約 §3.1 の 21 と違う | **替えない** | 契約 第 4 版 §3.11 は「この端末に本体か**項目**が 1 つも無い時は節ごと出さない」で、文字の札だけでも出る（`r17-w-int` の `MediaSettingsModel.hasMedia` も「Any body or item」）。§0.1 の本人向けの字も「貼った物がある時だけ」。§3.1 の 21 の「1 つ以上ある時だけ」は何が 1 つかを書いていないので、§3.11 の字に合わせるかを契約の役へ |
| nit: 無料試用の括弧に「大きさを変える・文字の札を直す」が無い | SUPPORT 日英の「無料試用が終わったら」の括弧と、新しい節の閲覧専用の箇条に、大きさ・札の直しと「PDF の表示するページを替える」を足した | 「表示するページ」は契約 §3.14 で `.moveSelection`（止まる）。見直しの「下の節では全部書いています」は表示ページが無かったので両方に足した |
| nit: 画像の 1 億画素・PDF は選んだまま | SUPPORT 日英の「ファイル」の箇条に「写真も画像のファイルも 1 億画素まで」（契約 §3.8。1 億画素の限りは `.picker` と `.file` の両方）、「同期と iCloud の容量」の箇条と規約の下書き P3（日英・逆翻訳）に「PDF は選んだファイルのまま保存（作成者など、ファイルの中の情報も残る）」 | 契約 §3.9 |
| nit: 審査メモの「Apple Pencil only writes.」はあいまい | 外した（should の余裕と同じ直し） | 見直しのすすめのとおり |
| nit: 訳の「つまみ」の語（it punti di trascinamento・es puntos de selección・pt-PT pontas de seleção・ko 선택 포인트・zh 抓取点／點）と es-MX の Mantenga pulsado | **替えない** | GLOSSARY §9 の字のまま。母語の人の確認で見る（§6 の 5・6 と同じ扱い。見る語は左の欄の it・es・pt-PT・ko・zh の 5 つと es-MX の言い方） |
| nit: アプリの字「元の写真が iCloud にありません」（`item.missingInCloud`、キーは 1 つ）は PDF にも出る | **この枝では替えない**（アプリの字は役 X の `r17-w-x`） | 「元の写真や PDF が iCloud にありません」にするかを D2 で決める。替えたら SUPPORT 日英の「手書きを書き出すには？」の引用の字（「元の写真が iCloud にありません」/ “The original photo is not in iCloud”）も合わせる |

- 見直しが確かめた事（Emoji=Yes の字 0・NFC・長さ・アプリの字・SUPPORT の 30 の箇条と並び・規約の下書きと §7.5 の P1〜P5・T1〜T4・「開発者は見られない」「取り消すは画面の下」）は、直した後も替わらない（直した字に Emoji=Yes の字・NFC でない字・ほかのサービスの名前・持ち主の名前と道の字は 0。審査メモは 3,895 B・3,659 字、NFC）。新しい節の箇条の数は日英とも 30 のまま（箇条の中に字を足しただけ）。
- 規約の「小さな直し」「軽微な変更」と読んだ事（`SMALL_FIX_1_7.md` §8 の 1・2）は法律の判断で、この見直しでも確かめていない（本人か専門家の分）。

## 5.2 予定のカレンダーの変更と、広い範囲の消しゴム（2026-12-25、枝 `r17-w-d2`。手元だけ）

> 書いた人は D2 の足しの役（text）。土台は `r17-w-fc` 3a3e2ff0。事実は、コード（`r17-w-fc` 3a3e2ff0・`r17-w-fe` 049a5a31・`r17-w-fix7` 05731898）と、作った役の記録で確かめた。

| 文 | 足した・替えた所 | わけ |
| --- | --- | --- |
| 新機能の文（13 のファイル、16 ロケール） | 点 6（作った後の予定のカレンダーを変えられる）・点 7（広い範囲の消しゴムの直し）を、点 5 の後に | 本人の依頼（2026-12-25）。「仕事・家族など」は、何のカレンダーかが分かるように足した例（アプリの字ではないので引用符で囲まない）。引用符の中は、各言語のアプリの字（`event.calendar`・`event.save`）。書かなかった事: 購読のカレンダー・招待された予定・出席者のいる予定では変えられない事と、前に「以降すべて」で分けた繰り返しは分かれた所ごとに変える事（SUPPORT にある）。回数を書かない決まり（契約 §7.2）のため「1 回で」は「一度に」にした |
| 新機能の文の点 1〜5・8 | 替えていない | 点 2 の「角に全部のページの数が出ます」は、直しの回（`r17-w-fix7`）の後は、紙で小さく見えている時は書類の印だけか、何も出ない。貼ったばかりの大きさと、広げた時は数が出るので、そのままにした（SUPPORT には書いた）。替えるかはリードへ |
| 審査メモ | 点 4 を足し（前の点 4 は 5）、記録の段に「changes」、要約に 1 文。試し方の 1.3 の文を短く。3,895 B → **3,967 B**（余裕 33 B。改行を除くと 34 B） | §3 の表 |
| SUPPORT 日英「予定を繰り返すには？」の 2 か所 | 「（iPhone では、画面を下まで動かすと見えます）」→「（1.7 からは、画面がそこまで自動で動きます。1.6.1 までの版の iPhone では、画面を下まで動かすと見えます）」/ “(from version 1.7, the screen moves there by itself; on an iPhone with version 1.6.1 or earlier, scroll down to see it)” | カレンダーの変更と一緒に、断られた保存の赤い字が、自分で見える所に出るようになった（`EventEditorSheet` の `refusals`） |
| SUPPORT 日英「写真・PDF・文字の札を貼るには？」の PDF の行 | 数の後に「（紙で小さく見えているときは、小さな書類の印だけになるか、何も出ません。紙を広げると、数が出ます）」/ “(when the PDF looks small on the paper, only a small document mark or nothing is shown; zoom in to see the number)” | 直しの回の `PaperItemDrawing.screenBadge` |
| SUPPORT の消しゴムの所・「予定のカレンダーを変えるには？」 | 替えていない | 読み直して、食い違いは見つからなかった。消しゴムの直しは、使い方が替わらないので SUPPORT に足さない |
| 規約・プライバシーポリシー・`SMALL_FIX_1_7.md` | 替えていない | 予定は今までどおり、本人が選んだカレンダーに EventKit で書くだけ。プライバシーポリシー §3 の「あなたが編集・削除した予定を反映するため」に入る |
| GLOSSARY | 替えていない | 新しい語は使っていない（予定・カレンダー・繰り返しの予定・一連の予定・消しゴム・線は、今ある行とアプリの字） |

- 足した字だけの逆翻訳（en。SUPPORT の 2 つ）: 「（1.7 からは、画面が自分でそこへ動く。1.6.1 以前の iPhone では、下へ動かすと見える）」○、「（PDF が紙で小さく見える時は、小さな書類の印だけか、何も出ない。広げると数が見える）」○。
- 機械の確かめ（店の道具 whatsnew17 の規則に、点 8・アプリの字 6 つ・審査メモの替えを、道具を替えずに手元で渡して回した）: 問題 0。初めの形では es-ES と es-MX の点が全部同じで断られた（6 つの点の時から同じ字だった）ので、点 7 の最後の 1 文を、それぞれの国の言い方にした。`tools/l10n/lint.py`（全部の検査）と `build.py --check` は ok（アプリの字は替えていない）。
- 確かめていない事: 母語の人の確認、元を見ない逆翻訳（別の役がこの後に行う）、契約 §7.2・§7.3 の字との照らし（契約はまだ 6 つの点の骨）。

## 6. 開いている点

1. **アプリの新しい字が未定**: 「貼る」「文字の札」の 10 言語の字（§2）は案。D2 でアプリの字が決まったら、店の文 13 のファイル・SUPPORT・規約の下書きの字を合わせる。合わせない限り whatsnew17 の `APP_TERMS` は通らない。
2. **数の値と、入れない働き**: SUPPORT の 10 枚・20 MB・50 MB・30 個・10 秒ほど・0.3〜1 MB・30 日ほどは契約 §3 の値（§3.17 の「仮」を含む）。D1 の試しで替わったら合わせる。「既知の制限」の行のほかのアプリからのドラッグは契約 §1 の既定（入れない）で書いた。MP-11 で入れる事になったら、その行を直す。店の文には数の上限を書いていない（色 5・字の大きさ 3 と「1 ページ目」だけ）。
3. **1.6.1 の D2 との取り込み**: 枝 `r161-w-d2` も 13 の whatsnew・`locales.json` の 2 行・`docs/store/README.md` の表・`review-note.txt`・SUPPORT 日英（「予定を繰り返すには？」の前に新しい節）・`REVIEW.md` の §29 を書く。1.6.1 の公開の後に `r17` を main から作り直して取り込むと、whatsnew の 13 のファイル・locales.json の 2 行・review-note.txt はぶつかる（中身は 1.7 の物を取る。ただし審査メモの「Earlier:」の行は 1.6.1 の本当の字に合わせて直す）。SUPPORT は節の場所を離した（今の `r161-w-d2` の SUPPORT の足しは「予定を繰り返すには？」の前の 1 か所だけで、この枝の足しとは重ならない。1.6.1 が後で「iPad と iPhone で版が違うと？」の終わりや「既知の制限」の表に足したら、ぶつかった所は両方を残す）。README の表の行も両方を残す。2026-12-22 に `git merge-tree`（書き込みなし）で `r17-w-text` と `r161-w-d2` を合わせてみた結果: ぶつかるのは 16 のファイル（whatsnew の 13・`locales.json`・`docs/store/README.md`・`review-note.txt`）。SUPPORT 日英はぶつからずに合わさる。
4. **記録の段**: 審査メモの「記録」の画面の中身に「item kinds and counts」を足した（契約 0q-48「記録の行は種類と数だけ」）。D1 で記録の行（契約 §3.16）が決まったら、字を合わせる（契約 §7.3 の `NOTE_EDITS`）。
5. **「四隅の丸」と handles**: ja は「丸」、訳は GLOSSARY §9 の handles の語（Aktivpunkte・poignées など）にした。アプリの VoiceOver の字が決まったら、合わせるかどうかを見る。
6. **es-MX の「Mantenga pulsado」**: GLOSSARY §9 の es の語（mantener pulsado）にしたが、中南米では「mantener presionado」が多い。アプリの es は 1 つなので、店の文もアプリと同じ語のままにした。母語の人の確認の時に見る。
7. **DESIGN.md の「全て消すの後に取り込む」手順**（契約 §7.4 の「その手順の所にも一文」）: DESIGN.md はこの役の文書ではない（設計書）ので、この枝では替えていない。D2 の直しの役か D1 の記録の役が、SUPPORT の「手書きを書き出すには？」に足した 1 文と同じ事を DESIGN.md に足す。
8. **逆翻訳は元を見ない物ではなく、書いた同じ役が判定した**。D2 の独立の見直し（別の役）で、母語の目に近い読みをしてもらうのが良い。

## 7. アプリの新しい字（契約 §7.1。役 X、2026-12-22）

> **元を見ない逆翻訳は、まだです（別の役が D2 で行う）。** 下の逆翻訳は、訳を書いた同じ役 X が、元の日本語を知ったまま訳し戻した物で、判定も同じ役です。ずれを見落としている事があります。§1〜§4 と同じく、母語の人の確認でもありません。

- **何を**: 契約 §7.1 の新しいキー（リードの決め L287 の 13: M の 11・P の 3 を含む）を `tools/l10n/source/*.json` に足し、9 言語の訳（`tools/l10n/translations/<言語>.json`、jaSha1 つき）と `Localizable.xcstrings`（`build.py` で作り直し）を足した。**61 キー・66 行**（複数形 5 組）。`app-S.json` 36 行・`app-U.json` 14 行・`app-P.json` 16 行。今のキーの字は 1 字も替えていない（契約 §5.3。元と訳の差は足した行だけ、`Localizable.xcstrings` の今の 512 キーも同じ中身）。
- **枝**: `r17-w-x`（`r17-w-text` f6d9e5b から）。commit 474cd3a（足す）・3294602（2 つの訳の言い回し）。手元だけ（push していない）。
- **ja の元**: 契約 §7.1・§3 に字がある物はその字（§7.12 の読み替えを除く）。店の文・SUPPORT が引く語は §2 の案（「貼る」= Insert、「文字の札」= Text Label など）と SUPPORT 日英の引用符の中の字。字の無い物（札のシートの見出し・脚注など）はこの役が書いた。
- **lint**（`tools/l10n/lint.py`、全部の検査）: この枝で L-2 **643 キー**（577 ＋ 66）、L-4 **24 組**の複数形（19 ＋ 5）、L-6 **5,616 訳**（5,022 ＋ 9 × 66）、L-10 ok、L-1・L-3・L-5・L-7・L-9・L-11〜L-14 ok。L-8 はこの枝では 66 行とも「コードが使っていない」（この枝にコードが無いため）。`r17-w-int`（K・M・P）と `git merge-tree` で合わせた木（ぶつかりなし）では、M と P の 14 行は見つかり（「どの元にも無いキー」は 0）、残りの **52 行（49 キー）が G のコード待ち**（G は並んで作っている。§7.13）。

### 7.1 ja・引数・使う所

| キー | 元 | ja | 引数 | 使う所（コードがまだの物は契約 §2 の予定のファイル） |
| --- | --- | --- | --- | --- |
| `toolbar.paste` | app-S | 貼る | — | `Views/PasteMenuButton.swift`（まだ） |
| `toolbar.paste.hint` | app-S | 写真・ファイル・文字の札を貼ります | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.photo` | app-S | 写真 | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.file` | app-S | ファイル | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.label` | app-S | 文字の札 | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.yearRefused` | app-S | 年のページには貼れません。日・週・月のページで貼ってください | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.full` | app-S | このページにはこれ以上貼れません（30 個まで） | — | `Views/PasteMenuButton.swift`（まだ） |
| `paste.someSkipped`（.one・.other） | app-S | %@ 枚は貼りませんでした（1 ページ 30 個まで） | 貼らなかった写真の枚数 | `Views/PasteMenuButton.swift`（まだ） |
| `paste.pageChanged`（.one・.other） | app-S | %@ 枚は貼りませんでした（ページが変わったため） | 貼らなかった写真の枚数 | `Views/PasteMenuButton.swift`（まだ） |
| `import.photoFailed` | app-S | この写真は貼れません | — | `Views/PasteMenuButton.swift`（まだ） |
| `import.imageTooLarge` | app-S | この画像は大きすぎて貼れません | — | `Views/PasteMenuButton.swift`（まだ） |
| `import.pdfTooLarge` | app-S | 大きすぎて貼れません（20 MB まで） | — | `Views/PasteMenuButton.swift`（まだ） |
| `import.pdfRefused` | app-S | この PDF は貼れません | — | `Views/PasteMenuButton.swift`（まだ） |
| `preview.notArrived` | app-S | まだ届いていません | — | `Views/ItemPreview.swift`（まだ） |
| `preview.lowData` | app-S | 省データモードのため、元の写真を取っていません | — | `Views/ItemPreview.swift`（まだ） |
| `preview.lowData.pdf` | app-S | 省データモードのため、元の PDF を取っていません | — | `Views/ItemPreview.swift`（PDF の時。D2 の X2） |
| `label.sheet.title` | app-S | 文字の札 | — | `Views/LabelSheet.swift`（まだ） |
| `label.sheet.placeholder` | app-S | 文字を入力 | — | `Views/LabelSheet.swift`（まだ） |
| `label.sheet.add` | app-S | 貼る | — | `Views/LabelSheet.swift`（まだ） |
| `label.sheet.done` | app-S | 完了 | — | `Views/LabelSheet.swift`（まだ） |
| `label.sheet.color` | app-S | 色 | — | `Views/LabelSheet.swift`（まだ） |
| `label.sheet.size` | app-S | 字の大きさ | — | `Views/LabelSheet.swift`（まだ） |
| `label.color.yellow` | app-S | 黄 | — | `Views/LabelSheet.swift`（まだ） |
| `label.color.rose` | app-S | ピンク | — | `Views/LabelSheet.swift`（まだ） |
| `label.color.sage` | app-S | 緑 | — | `Views/LabelSheet.swift`（まだ） |
| `label.color.sky` | app-S | 水色 | — | `Views/LabelSheet.swift`（まだ） |
| `label.color.stone` | app-S | グレー | — | `Views/LabelSheet.swift`（まだ） |
| `label.size.small` | app-S | 小 | — | `Views/LabelSheet.swift`（まだ） |
| `label.size.medium` | app-S | 中 | — | `Views/LabelSheet.swift`（まだ） |
| `label.size.large` | app-S | 大 | — | `Views/LabelSheet.swift`（まだ） |
| `pdf.pages.title` | app-S | 表示するページ | — | `Views/PDFPageChooser.swift`（まだ） |
| `pdf.pages.page` | app-S | %@ ページ | ページの番号 | `Views/PDFPageChooser.swift`（まだ） |
| `export.media.done` | app-S | 写真と PDF を書き出しました | — | `Media/MediaExport.swift` |
| `export.media.missing`（.one・.other） | app-S | まだ届いていない %@ 個は入っていません | 入らなかった数 | `Media/MediaExport.swift` |
| `item.menu.open` | app-U | 開く | — | `Views/PaperItemMenu.swift`（まだ） |
| `item.menu.pages` | app-U | 表示するページ | — | `Views/PaperItemMenu.swift`（まだ） |
| `item.menu.delete` | app-U | 削除 | — | `Views/PaperItemMenu.swift`（まだ） |
| `toast.item.moved` | app-U | 移動しました | — | `Views/PaperItemDragController.swift`（まだ） |
| `toast.item.resized` | app-U | 大きさを変えました | — | `Views/PaperItemDragController.swift`（まだ） |
| `toast.item.deleted` | app-U | 削除しました | — | `Views/PaperItemDragController.swift`（まだ） |
| `settings.media.header` | app-U | 写真と PDF | — | `Views/MediaSettingsSection.swift` |
| `settings.media.total` | app-U | この端末: 写真 %1$@・PDF %2$@、合計 %3$@ | 写真の数・PDF の数・合計の大きさ（48 MB） | `Views/MediaSettingsSection.swift` |
| `settings.media.unsent`（.one・.other） | app-U | 送っていない: %@ | 送っていない数 | `Views/MediaSettingsSection.swift` |
| `settings.media.quota` | app-U | iCloud の容量が足りないため、写真と PDF を送っていません。 | — | `Views/MediaSettingsSection.swift` |
| `settings.media.export` | app-U | 写真と PDF を書き出す | — | `Views/MediaSettingsSection.swift` |
| `settings.media.footer` | app-U | 「写真と PDF を書き出す」は、この端末にある写真と PDF を 1 つの zip ファイルにします。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入りません。 | — | `Views/MediaSettingsSection.swift` |
| `settings.data.erase.media` | app-U | 貼った写真・PDF・文字の札も、この端末と iCloud から消えます。 | — | `Views/MediaSettingsSection.swift`・`Views/SettingsScreen.swift` |
| `settings.data.erase.media.local` | app-U | 貼った写真・PDF・文字の札も、この端末から消えます。 | — | `Views/MediaSettingsSection.swift`・`Views/SettingsScreen.swift`（iCloud の分が消えない時。D2 の X2） |
| `item.notArrived` | app-P | まだ届いていません | — | `Paper/PaperItemsLayer.swift` |
| `item.missingInCloud` | app-P | 元の写真が iCloud にありません | — | `Paper/PaperItemsLayer.swift` |
| `item.missingInCloud.pdf` | app-P | 元の PDF が iCloud にありません | — | `Paper/PaperItemsLayer.swift`・`Views/ItemPreview.swift`（PDF の時。D2 の X2） |
| `item.pdfBadge` | app-P | PDF・%@ | 全部のページ数 | `Paper/PaperItemsLayer.swift` |
| `spoken.item.photo` | app-P | 写真 | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.pdf`（.one・.other） | app-P | PDF、%1$@、%2$@ ページ | PDF の名前・全部のページ数 | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.label` | app-P | 文字の札、%@ | 札の文の頭 100 字 | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.notArrived` | app-P | 、まだ届いていません | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.pdfPage` | app-P | %@ ページ目を表示 | ページの番号 | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.up` | app-P | 上へ動かす | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.down` | app-P | 下へ動かす | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.left` | app-P | 左へ動かす | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.right` | app-P | 右へ動かす | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.bigger` | app-P | 大きくする | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.smaller` | app-P | 小さくする | — | `Views/ItemAccessibility.swift`（まだ） |
| `spoken.item.delete` | app-P | 削除 | — | `Views/ItemAccessibility.swift`（まだ） |

訳の注（`comment`）は契約 §7.1 のとおり、`label.color.*` に「色の名（短く。札のシートの丸の下に出る）」、`item.pdfBadge` に「紙の上の小さな札（6 字まで）」を書いた。

### 7.2 en（en-GB・en-AU・en-CA の画面も）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Insert | 挿入する | ○ |
| `toolbar.paste.hint` | Inserts photos, files or text labels | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Photo | 写真 | ○ |
| `paste.file` | File | ファイル | ○ |
| `paste.label` | Text Label | 文字のラベル | ○ |
| `paste.yearRefused` | You cannot insert anything on the year page. Use a day, week or month page | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | You cannot insert any more on this page (up to 30 items) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: %@ photo was not inserted (up to 30 items per page) ／ other: %@ photos were not inserted (up to 30 items per page) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: %@ photo was not inserted because the page changed ／ other: %@ photos were not inserted because the page changed | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | This photo cannot be inserted | この写真は挿入できません | ○ |
| `import.imageTooLarge` | This image is too large to insert | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | This PDF is too large to insert (up to 20 MB) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | This PDF cannot be inserted | この PDF は挿入できません | ○ |
| `preview.notArrived` | Not downloaded yet | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | The original photo was not downloaded because Low Data Mode is on | 省データモードがオンなので、元の写真はダウンロードされていません | ○ |
| `preview.lowData.pdf` | The original PDF was not downloaded because Low Data Mode is on | 省データモードがオンなので、元の PDF はダウンロードされていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Text Label | 文字のラベル | ○ |
| `label.sheet.placeholder` | Enter text | 文字を入力 | ○ |
| `label.sheet.add` | Insert | 挿入する | ○ |
| `label.sheet.done` | Done | 完了 | ○ |
| `label.sheet.color` | Color | 色 | ○ |
| `label.sheet.size` | Text Size | 文字の大きさ | ○ |
| `label.color.yellow` | Yellow | 黄色 | ○ |
| `label.color.rose` | Pink | ピンク | ○ |
| `label.color.sage` | Green | 緑 | ○ |
| `label.color.sky` | Light blue | 水色（薄い青） | ○ |
| `label.color.stone` | Gray | 灰色 | ○ |
| `label.size.small` | Small | 小 | ○ |
| `label.size.medium` | Medium | 中 | ○ |
| `label.size.large` | Large | 大 | ○ |
| `pdf.pages.title` | Page to Show | 表示するページ | ○ |
| `pdf.pages.page` | Page %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Photos and PDFs exported | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: %@ item that has not been downloaded yet is not included ／ other: %@ items that have not been downloaded yet are not included | まだダウンロードされていない %@ 個は入っていません | ○ |
| `item.menu.open` | Open | 開く | ○ |
| `item.menu.pages` | Page to Show | 表示するページ | ○ |
| `item.menu.delete` | Delete | 削除 | ○ |
| `toast.item.moved` | Moved | 移動した | ○ |
| `toast.item.resized` | Size changed | 大きさを変えた | ○ |
| `toast.item.deleted` | Deleted | 削除した | ○ |
| `settings.media.header` | Photos and PDFs | 写真と PDF | ○ |
| `settings.media.total` | This device: Photos %1$@ · PDFs %2$@ · Total %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | Not sent yet: %@ | まだ送っていない: %@ | ○（単複で同じ形（「名前: 数」）） |
| `settings.media.quota` | Photos and PDFs are not being sent because there is not enough iCloud storage. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Export Photos and PDFs | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | “Export Photos and PDFs” puts the photos and PDFs on this device into one zip file. The data file from “Export Handwriting” does not contain the photos and PDFs themselves. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | The photos, PDFs and text labels you inserted are also erased from this device and iCloud. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | The photos, PDFs and text labels you inserted are also erased from this device. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Not downloaded yet | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | The original photo is not in iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | The original PDF is not in iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Photo | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ page ／ other: PDF, %1$@, %2$@ pages | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Text label, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , not downloaded yet | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Showing page %@ | %@ ページ目を表示中 | ○ |
| `spoken.item.up` | Move Up | 上へ動かす | ○ |
| `spoken.item.down` | Move Down | 下へ動かす | ○ |
| `spoken.item.left` | Move Left | 左へ動かす | ○ |
| `spoken.item.right` | Move Right | 右へ動かす | ○ |
| `spoken.item.bigger` | Make Larger | 大きくする | ○ |
| `spoken.item.smaller` | Make Smaller | 小さくする | ○ |
| `spoken.item.delete` | Delete | 削除 | ○ |

### 7.3 de

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Einfügen | 挿入する | ○ |
| `toolbar.paste.hint` | Fügt Fotos, Dateien oder Textetiketten ein | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Foto | 写真 | ○ |
| `paste.file` | Datei | ファイル | ○ |
| `paste.label` | Textetikett | 文字のラベル | ○ |
| `paste.yearRefused` | Auf der Jahresseite kann nichts eingefügt werden. Verwenden Sie eine Tages-, Wochen- oder Monatsseite | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | Auf dieser Seite kann nichts mehr eingefügt werden (bis zu 30 Elemente) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: %@ Foto wurde nicht eingefügt (bis zu 30 Elemente pro Seite) ／ other: %@ Fotos wurden nicht eingefügt (bis zu 30 Elemente pro Seite) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: %@ Foto wurde nicht eingefügt, weil sich die Seite geändert hat ／ other: %@ Fotos wurden nicht eingefügt, weil sich die Seite geändert hat | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | Dieses Foto kann nicht eingefügt werden | この写真は挿入できません | ○ |
| `import.imageTooLarge` | Dieses Bild ist zu groß zum Einfügen | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | Dieses PDF ist zu groß zum Einfügen (bis zu 20 MB) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | Dieses PDF kann nicht eingefügt werden | この PDF は挿入できません | ○ |
| `preview.notArrived` | Noch nicht geladen | まだ読み込まれていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | Das Originalfoto wurde nicht geladen, weil der Datensparmodus aktiv ist | 省データモードが有効なので、元の写真は読み込まれていません | ○ |
| `preview.lowData.pdf` | Das Original-PDF wurde nicht geladen, weil der Datensparmodus aktiv ist | 省データモードが有効なので、元の PDF は読み込まれていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Textetikett | 文字のラベル | ○ |
| `label.sheet.placeholder` | Text eingeben | 文字を入力 | ○ |
| `label.sheet.add` | Einfügen | 挿入する | ○ |
| `label.sheet.done` | Fertig | 完了 | ○ |
| `label.sheet.color` | Farbe | 色 | ○ |
| `label.sheet.size` | Schriftgröße | 書体の大きさ | ○ |
| `label.color.yellow` | Gelb | 黄色 | ○ |
| `label.color.rose` | Rosa | ピンク | ○ |
| `label.color.sage` | Grün | 緑 | ○ |
| `label.color.sky` | Hellblau | 水色（薄い青） | ○ |
| `label.color.stone` | Grau | 灰色 | ○ |
| `label.size.small` | Klein | 小 | ○ |
| `label.size.medium` | Mittel | 中 | ○ |
| `label.size.large` | Groß | 大 | ○ |
| `pdf.pages.title` | Angezeigte Seite | 表示されるページ | ○ |
| `pdf.pages.page` | Seite %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Fotos und PDFs exportiert | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: %@ noch nicht geladenes Element ist nicht enthalten ／ other: %@ noch nicht geladene Elemente sind nicht enthalten | まだ読み込まれていない %@ 個は入っていません | ○ |
| `item.menu.open` | Öffnen | 開く | ○ |
| `item.menu.pages` | Angezeigte Seite | 表示されるページ | ○ |
| `item.menu.delete` | Löschen | 削除 | ○ |
| `toast.item.moved` | Verschoben | 移動した | ○ |
| `toast.item.resized` | Größe geändert | 大きさを変えた | ○ |
| `toast.item.deleted` | Gelöscht | 削除した | ○ |
| `settings.media.header` | Fotos und PDFs | 写真と PDF | ○ |
| `settings.media.total` | Dieses Gerät: Fotos %1$@ · PDFs %2$@ · Gesamt %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | Noch nicht gesendet: %@ | まだ送っていない: %@ | ○（単複で同じ形（「名前: 数」）） |
| `settings.media.quota` | Fotos und PDFs werden nicht gesendet, weil der iCloud-Speicher nicht ausreicht. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Fotos und PDFs exportieren | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | „Fotos und PDFs exportieren“ fasst die Fotos und PDFs auf diesem Gerät in einer ZIP-Datei zusammen. Die Datendatei von „Handschrift exportieren“ enthält die Fotos und PDFs selbst nicht. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | Eingefügte Fotos, PDFs und Textetiketten werden ebenfalls von diesem Gerät und aus iCloud gelöscht. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | Eingefügte Fotos, PDFs und Textetiketten werden ebenfalls von diesem Gerät gelöscht. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Noch nicht geladen | まだ読み込まれていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | Das Originalfoto ist nicht in iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | Das Original-PDF ist nicht in iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Foto | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ Seite ／ other: PDF, %1$@, %2$@ Seiten | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Textetikett, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , noch nicht geladen | 、まだ読み込まれていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Seite %@ wird angezeigt | %@ ページ目が表示されている | ○ |
| `spoken.item.up` | Nach oben verschieben | 上へ動かす | ○ |
| `spoken.item.down` | Nach unten verschieben | 下へ動かす | ○ |
| `spoken.item.left` | Nach links verschieben | 左へ動かす | ○ |
| `spoken.item.right` | Nach rechts verschieben | 右へ動かす | ○ |
| `spoken.item.bigger` | Vergrößern | 大きくする | ○ |
| `spoken.item.smaller` | Verkleinern | 小さくする | ○ |
| `spoken.item.delete` | Löschen | 削除 | ○ |

### 7.4 fr（fr-CA の画面も）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Insérer | 挿入する | ○ |
| `toolbar.paste.hint` | Insère des photos, des fichiers ou des étiquettes de texte | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Photo | 写真 | ○ |
| `paste.file` | Fichier | ファイル | ○ |
| `paste.label` | Étiquette de texte | 文字のラベル | ○ |
| `paste.yearRefused` | Rien ne peut être inséré sur la page de l’année. Utilisez une page du jour, de la semaine ou du mois | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | Impossible d’insérer davantage sur cette page (30 éléments au maximum) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: %@ photo n’a pas été insérée (30 éléments au maximum par page) ／ other: %@ photos n’ont pas été insérées (30 éléments au maximum par page) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: %@ photo n’a pas été insérée, car la page a changé ／ other: %@ photos n’ont pas été insérées, car la page a changé | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | Impossible d’insérer cette photo | この写真は挿入できません | ○ |
| `import.imageTooLarge` | Cette image est trop grande pour être insérée | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | Ce PDF est trop volumineux pour être inséré (20 MB au maximum) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | Impossible d’insérer ce PDF | この PDF は挿入できません | ○ |
| `preview.notArrived` | Pas encore téléchargé | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | La photo d’origine n’a pas été téléchargée, car le mode Faibles données est activé | 省データモードがオンなので、元の写真はダウンロードされていません | ○ |
| `preview.lowData.pdf` | Le PDF d’origine n’a pas été téléchargé, car le mode Faibles données est activé | 省データモードがオンなので、元の PDF はダウンロードされていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Étiquette de texte | 文字のラベル | ○ |
| `label.sheet.placeholder` | Saisissez du texte | 文字を入力してください | ○ |
| `label.sheet.add` | Insérer | 挿入する | ○ |
| `label.sheet.done` | OK | OK | ○（アプリの settings.done と同じ OK） |
| `label.sheet.color` | Couleur | 色 | ○ |
| `label.sheet.size` | Taille du texte | 文字の大きさ | ○ |
| `label.color.yellow` | Jaune | 黄色 | ○ |
| `label.color.rose` | Rose | ピンク | ○ |
| `label.color.sage` | Vert | 緑 | ○ |
| `label.color.sky` | Bleu clair | 水色（薄い青） | ○ |
| `label.color.stone` | Gris | 灰色 | ○ |
| `label.size.small` | Petit | 小 | ○ |
| `label.size.medium` | Moyen | 中 | ○ |
| `label.size.large` | Grand | 大 | ○ |
| `pdf.pages.title` | Page à afficher | 表示するページ | ○ |
| `pdf.pages.page` | Page %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Photos et PDF exportés | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: %@ élément pas encore téléchargé n’est pas inclus ／ other: %@ éléments pas encore téléchargés ne sont pas inclus | まだダウンロードされていない %@ 個は入っていません | ○ |
| `item.menu.open` | Ouvrir | 開く | ○ |
| `item.menu.pages` | Page à afficher | 表示するページ | ○ |
| `item.menu.delete` | Supprimer | 削除 | ○ |
| `toast.item.moved` | Déplacé | 移動した | ○ |
| `toast.item.resized` | Taille modifiée | 大きさを変えた | ○ |
| `toast.item.deleted` | Supprimé | 削除した | ○ |
| `settings.media.header` | Photos et PDF | 写真と PDF | ○ |
| `settings.media.total` | Cet appareil : photos %1$@ · PDF %2$@ · total %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | one: Pas encore envoyé : %@ ／ other: Pas encore envoyés : %@ | まだ送っていない: %@ | ○ |
| `settings.media.quota` | Les photos et PDF ne sont pas envoyés, car votre stockage iCloud est insuffisant. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Exporter les photos et PDF | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | « Exporter les photos et PDF » réunit les photos et PDF de cet appareil dans un seul fichier zip. Le fichier de données de « Exporter l’écriture manuscrite » ne contient pas les photos et PDF eux-mêmes. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | Les photos, PDF et étiquettes de texte insérés sont aussi effacés de cet appareil et d’iCloud. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | Les photos, PDF et étiquettes de texte insérés sont aussi effacés de cet appareil. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Pas encore téléchargé | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | La photo d’origine n’est pas dans iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | Le PDF d’origine n’est pas dans iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Photo | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ page ／ other: PDF, %1$@, %2$@ pages | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Étiquette de texte, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , pas encore téléchargé | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Page %@ affichée | %@ ページ目が表示されている | ○ |
| `spoken.item.up` | Déplacer vers le haut | 上へ動かす | ○ |
| `spoken.item.down` | Déplacer vers le bas | 下へ動かす | ○ |
| `spoken.item.left` | Déplacer vers la gauche | 左へ動かす | ○ |
| `spoken.item.right` | Déplacer vers la droite | 右へ動かす | ○ |
| `spoken.item.bigger` | Agrandir | 大きくする | ○ |
| `spoken.item.smaller` | Réduire | 小さくする | ○ |
| `spoken.item.delete` | Supprimer | 削除 | ○ |

### 7.5 es（スペインと中南米の画面）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Insertar | 挿入する | ○ |
| `toolbar.paste.hint` | Inserta fotos, archivos o etiquetas de texto | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Foto | 写真 | ○ |
| `paste.file` | Archivo | ファイル | ○ |
| `paste.label` | Etiqueta de texto | 文字のラベル | ○ |
| `paste.yearRefused` | No se puede insertar nada en la página del año. Use una página del día, de la semana o del mes | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | No se puede insertar más en esta página (hasta 30 elementos) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: No se ha insertado %@ foto (hasta 30 elementos por página) ／ other: No se han insertado %@ fotos (hasta 30 elementos por página) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: No se ha insertado %@ foto porque la página ha cambiado ／ other: No se han insertado %@ fotos porque la página ha cambiado | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | Esta foto no se puede insertar | この写真は挿入できません | ○ |
| `import.imageTooLarge` | Esta imagen es demasiado grande para insertarla | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | Este PDF es demasiado grande para insertarlo (hasta 20 MB) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | Este PDF no se puede insertar | この PDF は挿入できません | ○ |
| `preview.notArrived` | Aún no descargado | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | La foto original no se ha descargado porque el modo de datos reducidos está activado | 省データモードがオンなので、元の写真はダウンロードされていません | ○ |
| `preview.lowData.pdf` | El PDF original no se ha descargado porque el modo de datos reducidos está activado | 省データモードがオンなので、元の PDF はダウンロードされていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Etiqueta de texto | 文字のラベル | ○ |
| `label.sheet.placeholder` | Escriba un texto | 文字を書いてください | ○ |
| `label.sheet.add` | Insertar | 挿入する | ○ |
| `label.sheet.done` | Listo | できた（完了） | ○ |
| `label.sheet.color` | Color | 色 | ○ |
| `label.sheet.size` | Tamaño del texto | 文字の大きさ | ○ |
| `label.color.yellow` | Amarillo | 黄色 | ○ |
| `label.color.rose` | Rosa | ピンク | ○ |
| `label.color.sage` | Verde | 緑 | ○ |
| `label.color.sky` | Azul claro | 水色（薄い青） | ○ |
| `label.color.stone` | Gris | 灰色 | ○ |
| `label.size.small` | Pequeño | 小 | ○ |
| `label.size.medium` | Mediano | 中 | ○ |
| `label.size.large` | Grande | 大 | ○ |
| `pdf.pages.title` | Página que se muestra | 表示されるページ | ○ |
| `pdf.pages.page` | Página %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Fotos y PDF exportados | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: No se incluye %@ elemento que aún no se ha descargado ／ other: No se incluyen %@ elementos que aún no se han descargado | まだダウンロードされていない %@ 個は入っていません | ○ |
| `item.menu.open` | Abrir | 開く | ○ |
| `item.menu.pages` | Página que se muestra | 表示されるページ | ○ |
| `item.menu.delete` | Eliminar | 削除 | ○ |
| `toast.item.moved` | Movido | 移動した | ○ |
| `toast.item.resized` | Tamaño cambiado | 大きさを変えた | ○ |
| `toast.item.deleted` | Eliminado | 削除した | ○ |
| `settings.media.header` | Fotos y PDF | 写真と PDF | ○ |
| `settings.media.total` | Este dispositivo: fotos %1$@ · PDF %2$@ · total %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | Sin enviar: %@ | 未送信: %@ | ○（Sin enviar（未送信）。単複で形が替わらない） |
| `settings.media.quota` | Las fotos y los PDF no se envían porque no hay suficiente almacenamiento de iCloud. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Exportar fotos y PDF | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | “Exportar fotos y PDF” reúne las fotos y los PDF de este dispositivo en un archivo zip. El archivo de datos de “Exportar escritura a mano” no contiene las fotos ni los PDF en sí. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | Las fotos, los PDF y las etiquetas de texto insertados también se borran de este dispositivo y de iCloud. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | Las fotos, los PDF y las etiquetas de texto insertados también se borran de este dispositivo. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Aún no descargado | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | La foto original no está en iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | El PDF original no está en iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Foto | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ página ／ other: PDF, %1$@, %2$@ páginas | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Etiqueta de texto, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , aún no descargado | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Se muestra la página %@ | %@ ページ目が表示されている | ○ |
| `spoken.item.up` | Mover hacia arriba | 上へ動かす | ○ |
| `spoken.item.down` | Mover hacia abajo | 下へ動かす | ○ |
| `spoken.item.left` | Mover a la izquierda | 左へ動かす | ○ |
| `spoken.item.right` | Mover a la derecha | 右へ動かす | ○ |
| `spoken.item.bigger` | Agrandar | 大きくする | ○ |
| `spoken.item.smaller` | Reducir | 小さくする | ○ |
| `spoken.item.delete` | Eliminar | 削除 | ○ |

### 7.6 it

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Inserisci | 挿入する | ○ |
| `toolbar.paste.hint` | Inserisce foto, file o etichette di testo | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Foto | 写真 | ○ |
| `paste.file` | File | ファイル | ○ |
| `paste.label` | Etichetta di testo | 文字のラベル | ○ |
| `paste.yearRefused` | Nella pagina dell’anno non si può inserire nulla. Usi una pagina del giorno, della settimana o del mese | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | Non si può inserire altro in questa pagina (fino a 30 elementi) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: %@ foto non è stata inserita (fino a 30 elementi per pagina) ／ other: %@ foto non sono state inserite (fino a 30 elementi per pagina) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: %@ foto non è stata inserita perché la pagina è cambiata ／ other: %@ foto non sono state inserite perché la pagina è cambiata | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | Questa foto non può essere inserita | この写真は挿入できません | ○ |
| `import.imageTooLarge` | Questa immagine è troppo grande per essere inserita | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | Questo PDF è troppo grande per essere inserito (fino a 20 MB) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | Questo PDF non può essere inserito | この PDF は挿入できません | ○ |
| `preview.notArrived` | Non ancora scaricato | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | La foto originale non è stata scaricata perché è attiva la modalità Consumo limitato di dati | 省データモードがオンなので、元の写真はダウンロードされていません | ○ |
| `preview.lowData.pdf` | Il PDF originale non è stato scaricato perché è attiva la modalità Consumo limitato di dati | 省データモードがオンなので、元の PDF はダウンロードされていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Etichetta di testo | 文字のラベル | ○ |
| `label.sheet.placeholder` | Scriva un testo | 文字を書いてください | ○ |
| `label.sheet.add` | Inserisci | 挿入する | ○ |
| `label.sheet.done` | Fine | 終わり（完了） | ○ |
| `label.sheet.color` | Colore | 色 | ○ |
| `label.sheet.size` | Dimensione del testo | 文字の大きさ | ○ |
| `label.color.yellow` | Giallo | 黄色 | ○ |
| `label.color.rose` | Rosa | ピンク | ○ |
| `label.color.sage` | Verde | 緑 | ○ |
| `label.color.sky` | Azzurro | 水色（薄い青） | ○（Azzurro（淡い青）。toolbar.color.lightBlue と同じ） |
| `label.color.stone` | Grigio | 灰色 | ○ |
| `label.size.small` | Piccolo | 小 | ○ |
| `label.size.medium` | Medio | 中 | ○ |
| `label.size.large` | Grande | 大 | ○ |
| `pdf.pages.title` | Pagina da mostrare | 表示するページ | ○ |
| `pdf.pages.page` | Pagina %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Foto e PDF esportati | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: %@ elemento non ancora scaricato non è incluso ／ other: %@ elementi non ancora scaricati non sono inclusi | まだダウンロードされていない %@ 個は入っていません | ○ |
| `item.menu.open` | Apri | 開く | ○ |
| `item.menu.pages` | Pagina da mostrare | 表示するページ | ○ |
| `item.menu.delete` | Elimina | 削除 | ○ |
| `toast.item.moved` | Spostato | 移動した | ○ |
| `toast.item.resized` | Dimensione modificata | 大きさを変えた | ○ |
| `toast.item.deleted` | Eliminato | 削除した | ○ |
| `settings.media.header` | Foto e PDF | 写真と PDF | ○ |
| `settings.media.total` | Questo dispositivo: foto %1$@ · PDF %2$@ · totale %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | one: Non ancora inviato: %@ ／ other: Non ancora inviati: %@ | まだ送っていない: %@ | ○ |
| `settings.media.quota` | Foto e PDF non vengono inviati perché lo spazio iCloud non è sufficiente. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Esporta foto e PDF | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | “Esporta foto e PDF” riunisce le foto e i PDF di questo dispositivo in un file zip. Il file di dati di “Esporta scrittura a mano” non contiene le foto e i PDF stessi. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | Anche le foto, i PDF e le etichette di testo inseriti vengono cancellati da questo dispositivo e da iCloud. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | Anche le foto, i PDF e le etichette di testo inseriti vengono cancellati da questo dispositivo. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Non ancora scaricato | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | La foto originale non è in iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | Il PDF originale non è in iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Foto | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ pagina ／ other: PDF, %1$@, %2$@ pagine | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Etichetta di testo, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , non ancora scaricato | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Pagina %@ visualizzata | %@ ページ目が表示されている | ○ |
| `spoken.item.up` | Sposta in alto | 上へ動かす | ○ |
| `spoken.item.down` | Sposta in basso | 下へ動かす | ○ |
| `spoken.item.left` | Sposta a sinistra | 左へ動かす | ○ |
| `spoken.item.right` | Sposta a destra | 右へ動かす | ○ |
| `spoken.item.bigger` | Ingrandisci | 大きくする | ○ |
| `spoken.item.smaller` | Rimpicciolisci | 小さくする | ○ |
| `spoken.item.delete` | Elimina | 削除 | ○ |

### 7.7 pt-BR（pt-PT の画面も）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | Inserir | 挿入する | ○ |
| `toolbar.paste.hint` | Insere fotos, arquivos ou etiquetas de texto | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | Foto | 写真 | ○ |
| `paste.file` | Arquivo | ファイル | ○ |
| `paste.label` | Etiqueta de texto | 文字のラベル | ○ |
| `paste.yearRefused` | Não é possível inserir nada na página do ano. Use uma página do dia, da semana ou do mês | 年のページには何も挿入できません。日・週・月のページを使ってください | ○（2 つ目の文は「日・週・月のページを使ってください」の形（目的語の無い「貼って」がこの言語で不自然なため）） |
| `paste.full` | Não é possível inserir mais nesta página (até 30 itens) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | one: %@ foto não foi inserida (até 30 itens por página) ／ other: %@ fotos não foram inseridas (até 30 itens por página) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | one: %@ foto não foi inserida porque a página mudou ／ other: %@ fotos não foram inseridas porque a página mudou | ページが変わったため %@ 枚の写真は挿入されませんでした | ○ |
| `import.photoFailed` | Não é possível inserir esta foto | この写真は挿入できません | ○ |
| `import.imageTooLarge` | Esta imagem é grande demais para inserir | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | Este PDF é grande demais para inserir (até 20 MB) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | Não é possível inserir este PDF | この PDF は挿入できません | ○ |
| `preview.notArrived` | Ainda não baixado | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | A foto original não foi baixada porque o Modo de Economia de Dados está ativado | 省データモードがオンなので、元の写真はダウンロードされていません | ○ |
| `preview.lowData.pdf` | O PDF original não foi baixado porque o Modo de Economia de Dados está ativado | 省データモードがオンなので、元の PDF はダウンロードされていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | Etiqueta de texto | 文字のラベル | ○ |
| `label.sheet.placeholder` | Digite um texto | 文字を入力してください | ○ |
| `label.sheet.add` | Inserir | 挿入する | ○ |
| `label.sheet.done` | OK | OK | ○（アプリの settings.done と同じ OK） |
| `label.sheet.color` | Cor | 色 | ○ |
| `label.sheet.size` | Tamanho do texto | 文字の大きさ | ○ |
| `label.color.yellow` | Amarelo | 黄色 | ○ |
| `label.color.rose` | Rosa | ピンク | ○ |
| `label.color.sage` | Verde | 緑 | ○ |
| `label.color.sky` | Azul-claro | 水色（薄い青） | ○ |
| `label.color.stone` | Cinza | 灰色 | ○ |
| `label.size.small` | Pequeno | 小 | ○ |
| `label.size.medium` | Médio | 中 | ○ |
| `label.size.large` | Grande | 大 | ○ |
| `pdf.pages.title` | Página exibida | 表示されるページ | ○ |
| `pdf.pages.page` | Página %@ | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | Fotos e PDFs exportados | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | one: %@ item ainda não baixado não foi incluído ／ other: %@ itens ainda não baixados não foram incluídos | まだダウンロードされていない %@ 個は入りませんでした | ○ |
| `item.menu.open` | Abrir | 開く | ○ |
| `item.menu.pages` | Página exibida | 表示されるページ | ○ |
| `item.menu.delete` | Apagar | 削除 | ○ |
| `toast.item.moved` | Movido | 移動した | ○ |
| `toast.item.resized` | Tamanho alterado | 大きさを変えた | ○ |
| `toast.item.deleted` | Apagado | 削除した | ○ |
| `settings.media.header` | Fotos e PDFs | 写真と PDF | ○ |
| `settings.media.total` | Este dispositivo: fotos %1$@ · PDFs %2$@ · total %3$@ | この端末: 写真 %1$@・PDF %2$@・合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | one: Ainda não enviado: %@ ／ other: Ainda não enviados: %@ | まだ送っていない: %@ | ○ |
| `settings.media.quota` | As fotos e os PDFs não estão sendo enviados porque o armazenamento do iCloud é insuficiente. | iCloud の容量が足りないため、写真と PDF は送られていません。 | ○ |
| `settings.media.export` | Exportar fotos e PDFs | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | “Exportar fotos e PDFs” reúne as fotos e os PDFs deste dispositivo em um arquivo zip. O arquivo de dados de “Exportar escrita à mão” não contém as fotos e os PDFs em si. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | As fotos, os PDFs e as etiquetas de texto inseridos também são apagados deste dispositivo e do iCloud. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | As fotos, os PDFs e as etiquetas de texto inseridos também são apagados deste dispositivo. | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | Ainda não baixado | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | A foto original não está no iCloud | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | O PDF original não está no iCloud | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | Foto | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | one: PDF, %1$@, %2$@ página ／ other: PDF, %1$@, %2$@ páginas | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | Etiqueta de texto, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , ainda não baixado | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | Exibindo a página %@ | %@ ページ目を表示中 | ○ |
| `spoken.item.up` | Mover para cima | 上へ動かす | ○ |
| `spoken.item.down` | Mover para baixo | 下へ動かす | ○ |
| `spoken.item.left` | Mover para a esquerda | 左へ動かす | ○ |
| `spoken.item.right` | Mover para a direita | 右へ動かす | ○ |
| `spoken.item.bigger` | Aumentar | 大きくする | ○ |
| `spoken.item.smaller` | Diminuir | 小さくする | ○ |
| `spoken.item.delete` | Apagar | 削除 | ○ |

### 7.8 ko

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | 삽입 | 挿入 | ○ |
| `toolbar.paste.hint` | 사진, 파일, 텍스트 라벨을 삽입해요 | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | 사진 | 写真 | ○ |
| `paste.file` | 파일 | ファイル | ○ |
| `paste.label` | 텍스트 라벨 | 文字のラベル | ○ |
| `paste.yearRefused` | 연 페이지에는 삽입할 수 없어요. 일, 주, 월 페이지에서 삽입해 주세요 | 年のページには挿入できません。日・週・月のページで挿入してください | ○ |
| `paste.full` | 이 페이지에는 더 이상 삽입할 수 없어요(30개까지) | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | 사진 %@장은 삽입하지 않았어요(페이지당 30개까지) | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | 페이지가 바뀌어서 사진 %@장은 삽입하지 않았어요 | ページが変わったので写真 %@ 枚は挿入しませんでした | ○ |
| `import.photoFailed` | 이 사진은 삽입할 수 없어요 | この写真は挿入できません | ○ |
| `import.imageTooLarge` | 이 이미지는 너무 커서 삽입할 수 없어요 | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | 이 PDF는 너무 커서 삽입할 수 없어요(20MB까지) | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | 이 PDF는 삽입할 수 없어요 | この PDF は挿入できません | ○ |
| `preview.notArrived` | 아직 도착하지 않았어요 | まだ届いていません | ○ |
| `preview.lowData` | 저데이터 모드가 켜져 있어서 원본 사진을 받지 않았어요 | 省データモードがオンなので、元の写真を受け取っていません | ○ |
| `preview.lowData.pdf` | 저데이터 모드가 켜져 있어서 원본 PDF를 받지 않았어요 | 省データモードがオンなので、元の PDF を受け取っていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | 텍스트 라벨 | 文字のラベル | ○ |
| `label.sheet.placeholder` | 텍스트 입력 | 文字の入力 | ○ |
| `label.sheet.add` | 삽입 | 挿入 | ○ |
| `label.sheet.done` | 완료 | 完了 | ○ |
| `label.sheet.color` | 색상 | 色 | ○ |
| `label.sheet.size` | 글자 크기 | 字の大きさ | ○ |
| `label.color.yellow` | 노랑 | 黄 | ○ |
| `label.color.rose` | 분홍 | ピンク | ○ |
| `label.color.sage` | 초록 | 緑 | ○ |
| `label.color.sky` | 하늘색 | 空色 | ○ |
| `label.color.stone` | 회색 | 灰色 | ○ |
| `label.size.small` | 작게 | 小さく | ○（toolbar.width.* と同じ副詞の形） |
| `label.size.medium` | 보통 | ふつう | ○（toolbar.width.medium と同じ 보통） |
| `label.size.large` | 크게 | 大きく | ○（toolbar.width.* と同じ副詞の形） |
| `pdf.pages.title` | 표시할 페이지 | 表示するページ | ○ |
| `pdf.pages.page` | %@페이지 | %@ ページ | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | 사진과 PDF를 내보냈어요 | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | 아직 도착하지 않은 %@개는 들어 있지 않아요 | まだ届いていない %@ 個は入っていません | ○ |
| `item.menu.open` | 열기 | 開く | ○ |
| `item.menu.pages` | 표시할 페이지 | 表示するページ | ○ |
| `item.menu.delete` | 삭제 | 削除 | ○ |
| `toast.item.moved` | 옮겼어요 | 移動しました | ○ |
| `toast.item.resized` | 크기를 바꿨어요 | 大きさを変えました | ○ |
| `toast.item.deleted` | 삭제했어요 | 削除しました | ○ |
| `settings.media.header` | 사진 및 PDF | 写真と PDF | ○ |
| `settings.media.total` | 이 기기: 사진 %1$@ · PDF %2$@, 합계 %3$@ | この端末: 写真 %1$@・PDF %2$@、合計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | 아직 보내지 않은 항목: %@ | まだ送っていない項目: %@ | ○ |
| `settings.media.quota` | iCloud 저장 공간이 부족해서 사진과 PDF를 보내지 않고 있어요. | iCloud の容量が足りないので、写真と PDF を送らずにいます。 | ○ |
| `settings.media.export` | 사진 및 PDF 내보내기 | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | ‘사진 및 PDF 내보내기’는 이 기기에 있는 사진과 PDF를 zip 파일 1개로 만들어요. ‘손글씨 내보내기’의 데이터 파일에는 사진과 PDF 자체는 들어가지 않아요. | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | 삽입한 사진, PDF, 텍스트 라벨도 이 기기와 iCloud에서 지워져요. | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消えます。 | ○ |
| `settings.data.erase.media.local` | 삽입한 사진, PDF, 텍스트 라벨도 이 기기에서 지워져요. | 挿入した写真・PDF・文字のラベルも、この端末から消えます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | 아직 도착하지 않았어요 | まだ届いていません | ○ |
| `item.missingInCloud` | 원본 사진이 iCloud에 없어요 | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | 원본 PDF가 iCloud에 없어요 | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | 사진 | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | PDF, %1$@, %2$@페이지 | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | 텍스트 라벨, %@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | , 아직 도착하지 않았어요 | 、まだ届いていません | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | %@페이지 표시 중 | %@ ページ目を表示中 | ○ |
| `spoken.item.up` | 위로 옮기기 | 上へ動かす | ○ |
| `spoken.item.down` | 아래로 옮기기 | 下へ動かす | ○ |
| `spoken.item.left` | 왼쪽으로 옮기기 | 左へ動かす | ○ |
| `spoken.item.right` | 오른쪽으로 옮기기 | 右へ動かす | ○ |
| `spoken.item.bigger` | 크게 하기 | 大きくする | ○ |
| `spoken.item.smaller` | 작게 하기 | 小さくする | ○ |
| `spoken.item.delete` | 삭제 | 削除 | ○ |

### 7.9 zh-Hans

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | 插入 | 挿入 | ○ |
| `toolbar.paste.hint` | 插入照片、文件或文字标签 | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | 照片 | 写真 | ○ |
| `paste.file` | 文件 | ファイル | ○ |
| `paste.label` | 文字标签 | 文字のラベル | ○ |
| `paste.yearRefused` | 年页面无法插入。请在日、周或月页面中插入 | 年のページは挿入できません。日・週・月のページで挿入してください | ○ |
| `paste.full` | 此页面无法再插入（最多 30 个） | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | 有 %@ 张照片未插入（每页最多 30 个） | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | 页面已切换，有 %@ 张照片未插入 | ページが切り替わり、%@ 枚の写真が挿入されませんでした | ○ |
| `import.photoFailed` | 无法插入此照片 | この写真は挿入できません | ○ |
| `import.imageTooLarge` | 此图像太大，无法插入 | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | 此 PDF 太大，无法插入（最多 20 MB） | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | 无法插入此 PDF | この PDF は挿入できません | ○ |
| `preview.notArrived` | 尚未下载 | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | 由于低数据模式已开启，未下载原始照片 | 省データモードがオンなので、元の写真をダウンロードしていません | ○ |
| `preview.lowData.pdf` | 由于低数据模式已开启，未下载原始 PDF | 省データモードがオンなので、元の PDF をダウンロードしていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | 文字标签 | 文字のラベル | ○ |
| `label.sheet.placeholder` | 输入文字 | 文字を入力 | ○ |
| `label.sheet.add` | 插入 | 挿入 | ○ |
| `label.sheet.done` | 完成 | 完了 | ○ |
| `label.sheet.color` | 颜色 | 色 | ○ |
| `label.sheet.size` | 文字大小 | 文字の大きさ | ○ |
| `label.color.yellow` | 黄色 | 黄色 | ○ |
| `label.color.rose` | 粉色 | ピンク | ○ |
| `label.color.sage` | 绿色 | 緑 | ○ |
| `label.color.sky` | 浅蓝色 | 水色（薄い青） | ○ |
| `label.color.stone` | 灰色 | 灰色 | ○ |
| `label.size.small` | 小 | 小 | ○ |
| `label.size.medium` | 中 | 中 | ○ |
| `label.size.large` | 大 | 大 | ○ |
| `pdf.pages.title` | 显示的页面 | 表示されるページ | ○ |
| `pdf.pages.page` | 第 %@ 页 | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | 已导出照片和 PDF | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | 尚未下载的 %@ 个项目未包含在内 | まだダウンロードされていない %@ 個の項目は含まれていません | ○ |
| `item.menu.open` | 打开 | 開く | ○ |
| `item.menu.pages` | 显示的页面 | 表示されるページ | ○ |
| `item.menu.delete` | 删除 | 削除 | ○ |
| `toast.item.moved` | 已移动 | 移動しました | ○ |
| `toast.item.resized` | 已更改大小 | 大きさを変えました | ○ |
| `toast.item.deleted` | 已删除 | 削除しました | ○ |
| `settings.media.header` | 照片和 PDF | 写真と PDF | ○ |
| `settings.media.total` | 此设备：照片 %1$@ · PDF %2$@，共 %3$@ | この端末: 写真 %1$@・PDF %2$@、計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | 尚未发送：%@ | まだ送っていない: %@ | ○ |
| `settings.media.quota` | iCloud 储存空间不足，照片和 PDF 暂未发送。 | iCloud の容量が足りず、写真と PDF はまだ送っていません。 | ○ |
| `settings.media.export` | 导出照片和 PDF | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | “导出照片和 PDF”可将此设备上的照片和 PDF 合并为一个 zip 文件。“导出手写内容”的数据文件不包含照片和 PDF 本身。 | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | 插入的照片、PDF 和文字标签也会从此设备和 iCloud 中抹掉。 | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | 插入的照片、PDF 和文字标签也会从此设备中抹掉。 | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | 尚未下载 | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | 原始照片不在 iCloud 中 | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | 原始 PDF 不在 iCloud 中 | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | 照片 | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | PDF，%1$@，%2$@ 页 | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | 文字标签，%@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | ，尚未下载 | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | 显示第 %@ 页 | %@ ページ目を表示 | ○ |
| `spoken.item.up` | 向上移动 | 上へ動かす | ○ |
| `spoken.item.down` | 向下移动 | 下へ動かす | ○ |
| `spoken.item.left` | 向左移动 | 左へ動かす | ○ |
| `spoken.item.right` | 向右移动 | 右へ動かす | ○ |
| `spoken.item.bigger` | 放大 | 大きくする | ○ |
| `spoken.item.smaller` | 缩小 | 小さくする | ○ |
| `spoken.item.delete` | 删除 | 削除 | ○ |

### 7.10 zh-Hant

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `toolbar.paste` | 插入 | 挿入 | ○ |
| `toolbar.paste.hint` | 插入照片、檔案或文字標籤 | 写真・ファイル・文字のラベルを挿入します | ○ |
| `paste.photo` | 照片 | 写真 | ○ |
| `paste.file` | 檔案 | ファイル | ○ |
| `paste.label` | 文字標籤 | 文字のラベル | ○ |
| `paste.yearRefused` | 年頁面無法插入。請在日、週或月頁面中插入 | 年のページは挿入できません。日・週・月のページで挿入してください | ○ |
| `paste.full` | 此頁面無法再插入（最多 30 個） | このページにはこれ以上挿入できません（30 個まで） | ○ |
| `paste.someSkipped`（.one・.other） | 有 %@ 張照片未插入（每頁最多 30 個） | %@ 枚の写真は挿入されませんでした（1 ページ 30 個まで） | ○ |
| `paste.pageChanged`（.one・.other） | 頁面已切換，有 %@ 張照片未插入 | ページが切り替わり、%@ 枚の写真が挿入されませんでした | ○ |
| `import.photoFailed` | 無法插入此照片 | この写真は挿入できません | ○ |
| `import.imageTooLarge` | 此影像太大，無法插入 | この画像は大きすぎて挿入できません | ○ |
| `import.pdfTooLarge` | 此 PDF 太大，無法插入（最多 20 MB） | この PDF は大きすぎて挿入できません（20 MB まで） | ○（主語「この PDF は」を補った（キーが PDF の物。注で許した）） |
| `import.pdfRefused` | 無法插入此 PDF | この PDF は挿入できません | ○ |
| `preview.notArrived` | 尚未下載 | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `preview.lowData` | 由於低數據模式已開啟，未下載原始照片 | 省データモードがオンなので、元の写真をダウンロードしていません | ○ |
| `preview.lowData.pdf` | 由於低數據模式已開啟，未下載原始 PDF | 省データモードがオンなので、元の PDF をダウンロードしていません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `label.sheet.title` | 文字標籤 | 文字のラベル | ○ |
| `label.sheet.placeholder` | 輸入文字 | 文字を入力 | ○ |
| `label.sheet.add` | 插入 | 挿入 | ○ |
| `label.sheet.done` | 完成 | 完了 | ○ |
| `label.sheet.color` | 顏色 | 色 | ○ |
| `label.sheet.size` | 文字大小 | 文字の大きさ | ○ |
| `label.color.yellow` | 黃色 | 黄色 | ○ |
| `label.color.rose` | 粉紅色 | ピンク | ○ |
| `label.color.sage` | 綠色 | 緑 | ○ |
| `label.color.sky` | 淺藍色 | 水色（薄い青） | ○ |
| `label.color.stone` | 灰色 | 灰色 | ○ |
| `label.size.small` | 小 | 小 | ○ |
| `label.size.medium` | 中 | 中 | ○ |
| `label.size.large` | 大 | 大 | ○ |
| `pdf.pages.title` | 顯示的頁面 | 表示されるページ | ○ |
| `pdf.pages.page` | 第 %@ 頁 | %@ ページ目 | ○（何ページ目かの番号として訳した（注のとおり）） |
| `export.media.done` | 已匯出照片和 PDF | 写真と PDF を書き出しました | ○ |
| `export.media.missing`（.one・.other） | 尚未下載的 %@ 個項目未包含在內 | まだダウンロードされていない %@ 個の項目は含まれていません | ○ |
| `item.menu.open` | 打開 | 開く | ○ |
| `item.menu.pages` | 顯示的頁面 | 表示されるページ | ○ |
| `item.menu.delete` | 刪除 | 削除 | ○ |
| `toast.item.moved` | 已移動 | 移動しました | ○ |
| `toast.item.resized` | 已更改大小 | 大きさを変えました | ○ |
| `toast.item.deleted` | 已刪除 | 削除しました | ○ |
| `settings.media.header` | 照片和 PDF | 写真と PDF | ○ |
| `settings.media.total` | 這部裝置：照片 %1$@ · PDF %2$@，共 %3$@ | この端末: 写真 %1$@・PDF %2$@、計 %3$@ | ○（区切りは「 · 」（ja の「・」「、」の代わり）。「名前 数」の形で数の単複を避けた） |
| `settings.media.unsent`（.one・.other） | 尚未傳送：%@ | まだ送っていない: %@ | ○ |
| `settings.media.quota` | iCloud 儲存空間不足，照片和 PDF 暫未傳送。 | iCloud の容量が足りず、写真と PDF はまだ送っていません。 | ○ |
| `settings.media.export` | 匯出照片和 PDF | 写真と PDF を書き出す | ○ |
| `settings.media.footer` | 「匯出照片和 PDF」可將這部裝置上的照片和 PDF 合併為一個 zip 檔案。「匯出手寫內容」的資料檔案不包含照片和 PDF 本身。 | 「写真と PDF を書き出す」は、この端末の写真と PDF を 1 つの zip ファイルにまとめます。「手書きを書き出す」のデータファイルには、写真と PDF そのものは入っていません。 | ○ |
| `settings.data.erase.media` | 插入的照片、PDF 和文字標籤也會從這部裝置和 iCloud 中清除。 | 挿入した写真・PDF・文字のラベルも、この端末と iCloud から消されます。 | ○ |
| `settings.data.erase.media.local` | 插入的照片、PDF 和文字標籤也會從這部裝置中清除。 | 挿入した写真・PDF・文字のラベルも、この端末から消されます。 | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.notArrived` | 尚未下載 | まだダウンロードされていない | ○（「届いて」を「ダウンロード」で（REVIEW_1_7 §2 の案の en と同じ）） |
| `item.missingInCloud` | 原始照片不在 iCloud 中 | 元の写真が iCloud にありません | ○ |
| `item.missingInCloud.pdf` | 原始 PDF 不在 iCloud 中 | 元の PDF が iCloud にありません | ○（D2 の X2 が足した行。訳し戻しと判定も X2） |
| `item.pdfBadge` | PDF · %@ | PDF・%@ | ○（「PDF · 」は 6 字（§7.12 の 4）） |
| `spoken.item.photo` | 照片 | 写真 | ○ |
| `spoken.item.pdf`（.one・.other） | PDF，%1$@，%2$@ 頁 | PDF、%1$@、%2$@ ページ | ○ |
| `spoken.item.label` | 文字標籤，%@ | 文字のラベル、%@ | ○ |
| `spoken.item.notArrived` | ，尚未下載 | 、まだダウンロードされていない | ○（値の頭の区切りまで含めて名前につなぐ字（§7.12 の 5）） |
| `spoken.item.pdfPage` | 顯示第 %@ 頁 | %@ ページ目を表示 | ○ |
| `spoken.item.up` | 向上移動 | 上へ動かす | ○ |
| `spoken.item.down` | 向下移動 | 下へ動かす | ○ |
| `spoken.item.left` | 向左移動 | 左へ動かす | ○ |
| `spoken.item.right` | 向右移動 | 右へ動かす | ○ |
| `spoken.item.bigger` | 放大 | 大きくする | ○ |
| `spoken.item.smaller` | 縮小 | 小さくする | ○ |
| `spoken.item.delete` | 刪除 | 削除 | ○ |

### 7.11 まとめ

| 対象 | 行 | 判定（X） |
| --- | ---: | --- |
| 9 言語 × 61 キー（複数形の組は 1 行） | 549 | ○ 549・× 0（書いた人と同じ役の判定。元を見ない逆翻訳はまだ） |
| D2 の X2 で足した 9 言語 × 3 キー（§7.14） | 27 | ○ 27・× 0（書いた X2 と同じ役の判定。元を見ない逆翻訳はまだ） |
| **計**（9 言語 × 64 キー） | **576** | **○ 576・× 0** |

### 7.12 決めた事と開いている点（役 X）

1. **店の文と SUPPORT が引く語**: §2 の案のままにした（`toolbar.paste`・`label.sheet.add` = 「貼る」/ Insert ほか、`paste.label`・`label.sheet.title` = 「文字の札」/ Text Label ほか、`item.menu.open` = 開く / Open、`item.menu.pages`・`pdf.pages.title` = 表示するページ / Page to Show、`settings.media.header` = 写真と PDF、`settings.media.export` = 写真と PDF を書き出す、`item.notArrived`・`preview.notArrived` = まだ届いていません / Not downloaded yet、`item.missingInCloud` = 元の写真が iCloud にありません、`item.pdfBadge` = PDF・12 / PDF · 12）。§6 の 1 のとおり、D2 で字を替えるなら、店の文 13 のファイル・SUPPORT と一緒にこのキーも替える（ja を替えると jaSha1 が替わり、L-6 が 9 言語の訳の直しを求める）。
2. **札の色の名（`label.color.*`）**: 契約 §3.13 の見込みは「黄」「桃」「緑」「水色」「灰」で「D2 で決める」。ペンの色の名（`toolbar.color.*`: 黄・ピンク・緑・水色・グレー）にそろえ、rose =「ピンク」、stone =「グレー」にした（同じ画面の中で同じ色の名が 2 通りにならないため。訳もペンの色と同じ字）。D2 で「桃」「灰」に決めるなら ja 2 行と訳 18 行を直す。
3. **「省データモード」**: 契約 §3.6 の本文の「低データモード」は、iOS の日本語の設定の名前（GLOSSARY §10）に合わせて「省データモード」にした（`preview.lowData`）。訳も各言語の iOS の名前（GLOSSARY §10）。
4. **`item.pdfBadge` の「6 字まで」**: 「PDF・」の 4 字（訳は「PDF · 」の 6 字）に数字が付く。数字を入れて数えると、ja の「PDF・12」は 6 字、訳の「PDF · 12」は 8 字。注には「%@ のページ数を除いた字の数」と書いた。札の幅は描く側（P）が測る。6 字を数字込みで読むなら、訳は「PDF·12」（空白なし）にする案がある。
5. **`spoken.item.notArrived` は名前の後ろにつなぐ字**: 契約 §3.13 は「まだ届いていない時は『、まだ届いていません』を足す」。値の頭に区切り（ja「、」、en「, 」、zh「，」）を入れ、G は `spoken.item.photo` か `spoken.item.pdf` の後ろにそのまま足す（`L.format` の引数にしない）。`census.legacyNote`・`kit.holiday.estimatedSuffix` と同じ扱い。
6. **`paste.pageChanged` の「変わった」**: 契約 §7.1 の ed.2 の字は「替わった」。アプリの画面の字の「変わる」（`settings.*` の「変わります」など）にそろえた。
7. **`item.missingInCloud` は PDF の時も「元の写真」**: 契約 §7.1 の字のまま（P のコードは写真と PDF の両方の枠でこのキーを使う）。PDF の枠で「写真」と出るのが気になるなら、D2 で「元のファイルが iCloud にありません」にするか、PDF 用のキーを足す（P のコードの直しが要る）。 → **D2 の X2 で決めた**: PDF 用のキー `item.missingInCloud.pdf`（「元の PDF が iCloud にありません」）を足し、紙と大きく見る画面が項目の種類で選ぶ（§7.14 の (e)）。
8. **`paste.file` は「ファイル」**: 契約 §3.1 の 3 は「ファイル（PDF・画像）」と書くが、§7.1 と SUPPORT は「ファイル」。メニューの字は短い「ファイル」にした。
9. **`settings.media.quota` の字**: M のコードの注の例は「iCloud の空きが足りません」。設定の同期の節の字（`sync.status.quota`・`sync.footer.quota` の「容量」）にそろえ、何が止まっているかまで書いた。M のテストは字を見ない（数と条件だけ）。
10. **`%d` は `%@`**: 契約 §7.1 の「PDF・%d」「%d ページ」「%d ページ目を表示」は、lint L-5（`%@` と `%n$@` だけ）に合わせて `%@` にし、数は `L.count` で作った字を渡す。
11. **30・20 MB の数**: `paste.full`・`paste.someSkipped` の「30」と `import.pdfTooLarge` の「20 MB」は字に書いた（契約 §3.17 の「仮」の値）。D1 で替わったら ja と 9 言語の訳を直す（引数にはしていない）。
12. **字の無い失敗**: `PhotoImport.Failure.writeFailed`・`PDFImport.Failure.writeFailed`（この端末に書けない）に当たるキーは §7.1 に無い。G が `import.photoFailed`・`import.pdfRefused` を使うか、キーを足すか（足すなら X の仕事）。
13. **GLOSSARY**: 1.7 の語（貼る・文字の札・表示するページ・省データモードの使い方）は GLOSSARY にまだ無い。§13 として足すのは D2（字が決まった後）。
14. **逆翻訳**: §7.2〜§7.10 の逆翻訳と判定は、訳を書いた同じ役 X の物。**元を見ない逆翻訳（別の役）は、まだ**。

### 7.13 G のコードがまだのキー（lint L-8）

`r17-w-int`（2523a11）と合わせた木で、L-8 が「コードが使っていない」と言うのは次の **52 行（49 キー）**。G（貼る・札のシート・メニュー・読み上げ）が並んで作っているので、G の取り込みの後に L-8 が通るはず。

- `Views/PasteMenuButton.swift`（予定）: `toolbar.paste`、`toolbar.paste.hint`、`paste.photo`、`paste.file`、`paste.label`、`paste.yearRefused`、`paste.full`、`paste.someSkipped`（.one・.other）、`paste.pageChanged`（.one・.other）、`import.photoFailed`、`import.imageTooLarge`、`import.pdfTooLarge`、`import.pdfRefused`
- `Views/ItemPreview.swift`（予定）: `preview.notArrived`、`preview.lowData`
- `Views/LabelSheet.swift`（予定）: `label.sheet.title`、`label.sheet.placeholder`、`label.sheet.add`、`label.sheet.done`、`label.sheet.color`、`label.sheet.size`、`label.color.yellow`、`label.color.rose`、`label.color.sage`、`label.color.sky`、`label.color.stone`、`label.size.small`、`label.size.medium`、`label.size.large`
- `Views/PDFPageChooser.swift`（予定）: `pdf.pages.title`、`pdf.pages.page`
- `Views/PaperItemMenu.swift`（予定）: `item.menu.open`、`item.menu.pages`、`item.menu.delete`
- `Views/PaperItemDragController.swift`（予定）: `toast.item.moved`、`toast.item.resized`、`toast.item.deleted`
- `Views/ItemAccessibility.swift`（予定）: `spoken.item.photo`、`spoken.item.pdf`（.one・.other）、`spoken.item.label`、`spoken.item.notArrived`、`spoken.item.pdfPage`、`spoken.item.up`、`spoken.item.down`、`spoken.item.left`、`spoken.item.right`、`spoken.item.bigger`、`spoken.item.smaller`、`spoken.item.delete`

G への継ぎ目: `paste.someSkipped`・`paste.pageChanged`・`export.media.missing`・`settings.media.unsent`・`spoken.item.pdf` は `L.plural`（数は `L.count`）、`spoken.item.notArrived` は名前の後ろにつなぐ、取り消しのボタンは今の `toast.event.undo` を使う、メニューは `event.menu.*` ではなく `item.menu.*` を使う。

### 7.14 D2 の X2 の直し（2026-12-22、枝 `r17-w-x2`。手元だけ）

> 書いた人は役 X2（リードの書き付けの「開いている点 4」の 5 つ）。逆翻訳と判定も同じ X2（元を見ない逆翻訳ではない）。契約は第 5 版（`r17-plan` 1587428）で読んだ。

| # | 開いていた点 | 決め | 直した所 |
| --- | --- | --- | --- |
| (a) | `preview.lowData` が PDF の時も「元の写真」 | PDF 用のキー `preview.lowData.pdf`（「省データモードのため、元の PDF を取っていません」/ “The original PDF was not downloaded because Low Data Mode is on”）を足した。写真の字は契約 §3.6 の字のまま | `Views/ItemPreview.swift` に `kind` と `message(_:kind:)`、`Views/PaperItemHooks.swift` の呼びに `kind: item.kind`。テスト `ItemPreviewTests.testAPDFsWordsNameThePDF`・`ItemViewWiringTests.testTheBigViewKnowsTheKind` |
| (b) | 全て消すの一文が、iCloud を使っていない時も iCloud と言う | 手書きの確かめの文と同じ選び（`SettingsScreen.erasesCloud(status)`: この端末のみ・アカウントが違う時は iCloud の分を消さない）で、iCloud の分が消えない時はキー `settings.data.erase.media.local`（「貼った写真・PDF・文字の札も、この端末から消えます。」/ “… are also erased from this device.”） | `MediaSettingsModel.eraseSentence(hasMedia:erasesCloud:)`・`SettingsScreen.eraseWarning(_:hasMedia:erasesCloud:)`。テスト `MediaSettingsTests.testTheEraseSentenceNamesICloudOnlyWhenTheEraseReachesIt`・`ItemViewWiringTests.testTheEraseSentenceOnlyWithMedia` |
| (c) | 規約の P4 の字（30 日の掃除） | 契約 §3.7 の掃除（(2) 使われなくなったと知った時から 30 日・(3) レコードも 30 日より前・前面に戻った時に 1 日 1 回まで・通信できる時だけ）に合わせ、「1.7 以上の端末が、それらが使われなくなったことを知ってから 30 日たった後に、その端末を開いたとき（通信できるとき）に消します」にした。プライバシーポリシー日英の契約 §7.5 の行（P1〜P4）を `docs/PRIVACY.md`・`docs/PRIVACY.en.md` に入れた（P5 の最終更新は D5。P6・P7 は契約の行に無いので入れていない） | `docs/PRIVACY*.md`、`docs/legal17/SMALL_FIX_1_7.md`（P4 の日英・§1 の表・§7 の逆翻訳・§8 の 5・頭の注）、SUPPORT 日英の 2 か所ずつ（同じ補い） |
| (d) | 契約 §3.1 の 21（「1 つ以上ある時だけ」）と §3.11（「本体か項目が 1 つも無い時は出さない」）。文字の札だけの時 | **作りは替えない**。今の作りは、表（`state.json`）の行がある時だけ節を出す。行は写真・PDF の本体か、それを指す項目からだけでき、文字の札は行を作らない（`MediaSync.uses(in:)`）ので、**文字の札だけの時は節は出ない**（節の中身は写真と PDF の数と大きさだけなので、出せば「写真 0・PDF 0」になる）。リードの書き付けの「文字の札だけでも出る」は作りの事実ではなかった（契約 §3.11 の字の読み）。字を作りに合わせた: SUPPORT 日英「（写真か PDF があるときだけ出ます。文字の札だけのときは出ません）」 | テスト `MediaSettingsTests.testTextLabelsAloneShowNoSection`、`MediaSettingsSection.swift` の注。契約の字の直しの案はリードへ（契約の役） |
| (e) | `item.missingInCloud` が PDF の時も「元の写真」 | PDF 用のキー `item.missingInCloud.pdf`（「元の PDF が iCloud にありません」/ “The original PDF is not in iCloud”）を足した。紙の枠（PDF の時は表示ページの絵が無い時）と大きく見る画面（元の PDF が無い時）の両方で、項目の種類で選ぶ | `Paper/PaperItemsLayer.swift` の `PaperItemDrawing.placeholderWords(_:status:)`（描く所はこれを呼ぶ）、`ItemPreview.message(_:kind:)`。テスト `PaperItemsDrawTests.testPlaceholderWordsNameThePDF`・`ItemPreviewTests.testAPDFsWordsNameThePDF`。SUPPORT 日英の「手書きを書き出すには？」の引用も 2 つの字に |

- **数**（`tools/l10n/lint.py`、全部の検査 ok）: L-2 **646 キー**（643 ＋ 3）、L-4 **24 組**（替わらない。足したキーは複数形でない）、L-6 **5,643 訳**（5,616 ＋ 9 × 3）、L-8 724 の使い（720 ＋ 4）。1.7 の新しいキーは **64・行 69**（契約 §7.1 の 61・66 ＋ 3）。L-12 の注意は 58 のまま（足したキーに `maxEm` は無い）。
- 足したキーの元: `preview.lowData.pdf` は app-S、`item.missingInCloud.pdf` は app-P、`settings.data.erase.media.local` は app-U（同じ並びの今のキーと同じファイル）。今のキー（1.6.1 まで）の行は 1 字も替えていない。1.7 のキー `preview.lowData`・`item.missingInCloud`・`settings.data.erase.media` の ja は替えず、注（`comment`）と `item.missingInCloud` の `where` だけを、PDF・この端末のみの時のキーを指す字にした（jaSha1 は替わらない）。
- 字の選び方: 訳は今の対のキー（`preview.lowData`・`item.missingInCloud`・`settings.data.erase.media`）の字から「写真」を「PDF」に、「この端末と iCloud」を「この端末」に替えただけ（語・言い回しは対のキーと同じ。ko の助詞は PDF の読みに合わせて 가・를、de は Original-PDF、fr・es・it・pt-BR は PDF を男性名詞で受ける）。
- 確かめていない事: 母語の人の確認、元を見ない逆翻訳（§7.12 の 14 と同じ）。

### 7.15 予定のカレンダーを後から変える（2026-12-25、枝 `r17-w-fc`。手元だけ）

> 書いた人・逆翻訳・判定とも、この部分を作った同じ役（元を見ない逆翻訳ではない）。**母語の人の確認ではない**。

足したキーは 4 つ（どれも app-S。複数形・引数・`maxEm` は無い）。今までのキーの字は 1 字も替えていない。

| キー | ja | 出る所 |
| --- | --- | --- |
| `recurrence.message.calendar` | カレンダーは、前の回も含めて、すべての回で変わります。 | 繰り返しの予定の保存の問い（カレンダーだけを変えた時）と、カレンダーの行の下の注記 |
| `recurrence.message.calendarAndMore` | カレンダーは、前の回も含めて、すべての回で変わります。ほかの変更は、どこまで反映しますか？ | 繰り返しの予定の保存の問い（題なども一緒に変えた時） |
| `recurrence.allEvents` | すべての回を移す | 上の 1 つ目の問いのボタン |
| `event.error.calendarAlone` | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すときは、カレンダーだけを変えて保存してください。ほかの変更は、そのあとで保存できます。 | 保存できない時の赤い字（繰り返しの予定を、別のアカウントのカレンダーへ、ほかの変更と一緒に移そうとした時。「繰り返し」の行の下、カレンダーの行のすぐ上） |

| 言語 | キー | 訳 | 逆翻訳 | 判定 |
| --- | --- | --- | --- | --- |
| en | `recurrence.message.calendar` | The calendar changes for all events in the series, including earlier ones. | カレンダーは、前のものも含めて、一連の予定すべてで変わります。 | ○ |
| en | `recurrence.message.calendarAndMore` | The calendar changes for all events in the series, including earlier ones. Which events should your other changes apply to? | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| en | `recurrence.allEvents` | Change for All Events | すべての予定について変える | ○（“Move” は「日時を動かす」と読めるので使わない。ほかの言語と同じ形） |
| en | `event.error.calendarAlone` | Not saved yet. To move a repeating event to a calendar in another account, change only the calendar and save. You can save your other changes after that. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。ほかの変更は、そのあとで保存できます。 | ○ |
| de | `recurrence.message.calendar` | Der Kalender ändert sich für alle Termine der Serie, auch für die früheren. | カレンダーは、一連の予定すべてで変わります。前のものも同じです。 | ○ |
| de | `recurrence.message.calendarAndMore` | Der Kalender ändert sich für alle Termine der Serie, auch für die früheren. Für welche Termine sollen Ihre anderen Änderungen gelten? | （1 文目は上と同じ）ほかの変更は、どの予定に効かせますか？ | ○ |
| de | `recurrence.allEvents` | Für alle Termine ändern | すべての予定について変える | ○（„verschieben“ は「日をずらす」と読めるので使わない） |
| de | `event.error.calendarAlone` | Noch nicht gesichert. Um einen wiederkehrenden Termin in den Kalender eines anderen Accounts zu bewegen, ändern Sie nur den Kalender und sichern Sie den Termin. Ihre anderen Änderungen können Sie danach sichern. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ動かすには、カレンダーだけを変えて、予定を保存してください。ほかの変更は、そのあとで保存できます。 | ○ |
| fr | `recurrence.message.calendar` | Le calendrier change pour tous les évènements de la série, y compris les précédents. | カレンダーは、前のものも含めて、一連の予定すべてで変わります。 | ○ |
| fr | `recurrence.message.calendarAndMore` | Le calendrier change pour tous les évènements de la série, y compris les précédents. À quels évènements appliquer vos autres modifications ? | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| fr | `recurrence.allEvents` | Changer pour tous | すべてについて変える | ○ |
| fr | `event.error.calendarAlone` | Pas encore enregistré. Pour déplacer un évènement périodique vers un calendrier d’un autre compte, modifiez seulement le calendrier, puis enregistrez. Vous pourrez ensuite enregistrer vos autres modifications. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ動かすには、カレンダーだけを変え、それから保存してください。そのあとで、ほかの変更を保存できます。 | ○ |
| es | `recurrence.message.calendar` | El calendario cambia para todos los eventos de la serie, incluidos los anteriores. | カレンダーは、前のものも含めて、一連の予定すべてで変わります。 | ○ |
| es | `recurrence.message.calendarAndMore` | El calendario cambia para todos los eventos de la serie, incluidos los anteriores. ¿A qué eventos se aplican los demás cambios? | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| es | `recurrence.allEvents` | Cambiar en todos los eventos | すべての予定で変える | ○ |
| es | `event.error.calendarAlone` | Aún no se ha guardado. Para pasar un evento que se repite a un calendario de otra cuenta, cambie solo el calendario y guarde. Después podrá guardar los demás cambios. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。そのあとで、ほかの変更を保存できます。 | ○ |
| it | `recurrence.message.calendar` | Il calendario cambia per tutti gli eventi della serie, compresi quelli precedenti. | カレンダーは、前のものも含めて、一連の予定すべてで変わります。 | ○ |
| it | `recurrence.message.calendarAndMore` | Il calendario cambia per tutti gli eventi della serie, compresi quelli precedenti. A quali eventi applicare le altre modifiche? | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| it | `recurrence.allEvents` | Cambia per tutti gli eventi | すべての予定について変える | ○ |
| it | `event.error.calendarAlone` | Non ancora salvato. Per passare un evento ripetuto a un calendario di un altro account, modifichi solo il calendario e salvi. Dopo potrà salvare le altre modifiche. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。そのあとで、ほかの変更を保存できます。 | ○ |
| pt-BR | `recurrence.message.calendar` | O calendário muda para todos os eventos da série, inclusive os anteriores. | カレンダーは、前のものも含めて、一連の予定すべてで変わります。 | ○ |
| pt-BR | `recurrence.message.calendarAndMore` | O calendário muda para todos os eventos da série, inclusive os anteriores. A quais eventos as outras alterações se aplicam? | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| pt-BR | `recurrence.allEvents` | Alterar em todos os eventos | すべての予定で変える | ○ |
| pt-BR | `event.error.calendarAlone` | Ainda não salvo. Para passar um evento repetido para um calendário de outra conta, altere só o calendário e salve. Depois você poderá salvar as outras alterações. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。そのあとで、ほかの変更を保存できます。 | ○ |
| ko | `recurrence.message.calendar` | 캘린더는 이전 일정을 포함해 반복되는 모든 일정에서 변경돼요. | カレンダーは、前の予定を含めて、繰り返すすべての予定で変わります。 | ○ |
| ko | `recurrence.message.calendarAndMore` | 캘린더는 이전 일정을 포함해 반복되는 모든 일정에서 변경돼요. 다른 변경 사항은 어느 일정까지 적용할까요? | （1 文目は上と同じ）ほかの変更は、どの予定まで反映しますか？ | ○ |
| ko | `recurrence.allEvents` | 모든 일정에 적용 | すべての予定に反映 | ○（今の「이번만」「이후 모두」は名詞の形。ここは道が 1 つなので「反映」まで書いた） |
| ko | `event.error.calendarAlone` | 아직 저장하지 않았어요. 반복 일정을 다른 계정의 캘린더로 옮기려면 캘린더만 변경하고 저장해 주세요. 다른 변경 사항은 그다음에 저장할 수 있어요. | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。ほかの変更は、その次に保存できます。 | ○ |
| zh-Hans | `recurrence.message.calendar` | 整个系列的日历都会更改，包括之前的日程。 | 一連の予定すべてのカレンダーが変わります。前の予定も含みます。 | ○ |
| zh-Hans | `recurrence.message.calendarAndMore` | 整个系列的日历都会更改，包括之前的日程。其他更改要应用到哪些日程？ | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| zh-Hans | `recurrence.allEvents` | 应用到全部日程 | すべての予定に反映 | ○（今の「仅此次」は「この回だけ」。ここは道が 1 つなので「应用到」まで書いた） |
| zh-Hans | `event.error.calendarAlone` | 尚未保存。要将重复日程移到其他账户的日历，请只更改日历并保存。其他更改可以在那之后保存。 | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。ほかの変更は、そのあとで保存できます。 | ○ |
| zh-Hant | `recurrence.message.calendar` | 整個系列的行事曆都會更改，包括之前的行程。 | 一連の予定すべてのカレンダーが変わります。前の予定も含みます。 | ○ |
| zh-Hant | `recurrence.message.calendarAndMore` | 整個系列的行事曆都會更改，包括之前的行程。其他更改要套用到哪些行程？ | （1 文目は上と同じ）ほかの変更は、どの予定に当てはめますか？ | ○ |
| zh-Hant | `recurrence.allEvents` | 套用到全部行程 | すべての予定に反映 | ○（zh-Hans と同じ） |
| zh-Hant | `event.error.calendarAlone` | 尚未儲存。要將重複行程移到其他帳號的行事曆，請只更改行事曆並儲存。其他更改可以在那之後儲存。 | まだ保存していません。繰り返しの予定を別のアカウントのカレンダーへ移すには、カレンダーだけを変えて保存してください。ほかの変更は、そのあとで保存できます。 | ○ |

- 語: 「すべての回」は、今の `recurrence.message.*` の訳の語（events in the series・Serie・série ほか）に合わせた。「移す」は、日時を動かすと読める語（reschedule・verschieben・déplacer・mover・spostare）をボタンに使わない。敬体・呼び方は各言語の今の `recurrence.*`・`event.error.*` と同じ。
- 1 文目の 2 つのキーで同じ字にしてある（片方だけを直さない）。
- 初めて使う人の目の見直しの後で直した字（同じ日）: en の `recurrence.allEvents`（“Move All Events” → “Change for All Events”）と、`event.error.calendarAlone`（ja と 9 つの訳。「まだ保存していません。」と「繰り返しの予定を」を足した。「保存」を押すとすぐ、問いの前に出る）。
- **数**（`tools/l10n/lint.py`、全部の検査 ok）: L-2 **650 キー**（646 ＋ 4）、L-4 **24 組**（替わらない）、L-6 **5,679 訳**（5,643 ＋ 9 × 4）、L-8 **735 の使い**（`event.error.calendarAlone` を 2 つの file で使う）。1.7 の新しいキーは **68・行 73**（§7.14 の 64・69 ＋ 4）。
- 確かめていない事: 母語の人の確認、元を見ない逆翻訳。

### 7.16 繰り返しの予定を「以降すべて」で終日に（終日から）切り替えられない時（2026-12-26、枝 `r17-w-dys`。手元だけ）

> 書いた人・逆翻訳・判定とも、この部分を作った同じ役（元を見ない逆翻訳ではない）。**母語の人の確認ではない**。

足したキーは 1 つ（app-S。複数形・引数・`maxEm` は無い）。今までのキーの字は 1 字も替えていない。

| キー | ja | 出る所 |
| --- | --- | --- |
| `event.error.repeatFutureBlocked` | 何も変えていません。この繰り返しで「以降すべて」を選ぶと、ほかの回が消えたり二重になったりすることがあります。「この回だけ」を選んでください。 | 保存できない時の赤い字（時刻と終日を切り替えて「以降すべて」を選んだが、iOS のカレンダーがほかの回を消すか二重にする時。保存を決める前に止める） |

| 言語 | 訳 | 逆翻訳 | 判定 |
| --- | --- | --- | --- |
| en | Nothing was changed. With “This and Future Events”, other events in this series could be lost or appear twice. Choose “This Event Only” instead. | 何も変えていません。「以降すべて」だと、この一連のほかの予定が失われたり、2 度出たりすることがあります。代わりに「この回だけ」を選んでください。 | ○ |
| de | Es wurde nichts geändert. Mit „Dieser und alle folgenden“ könnten andere Termine dieser Serie verloren gehen oder doppelt erscheinen. Wählen Sie „Nur dieser Termin“. | 何も変えていません。「以降すべて」だと、この一連のほかの予定が失われたり二重に出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| fr | Rien n’a été modifié. Avec « Celui-ci et les suivants », d’autres évènements de cette série pourraient disparaître ou apparaître deux fois. Choisissez « Celui-ci seulement ». | 何も変えていません。「以降すべて」だと、この一連のほかの予定が消えたり 2 度出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| es | No se ha cambiado nada. Con “Este y los siguientes”, otros eventos de esta serie podrían perderse o aparecer dos veces. Elija “Solo este evento”. | 何も変えていません。「以降すべて」だと、この一連のほかの予定が失われたり 2 度出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| it | Non è stato modificato nulla. Con “Questo e i successivi”, altri eventi di questa serie potrebbero andare persi o comparire due volte. Scelga “Solo questo evento”. | 何も変えていません。「以降すべて」だと、この一連のほかの予定が失われたり 2 度出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| pt-BR | Nada foi alterado. Com “Este e os seguintes”, outros eventos desta série podem se perder ou aparecer duas vezes. Escolha “Só este evento”. | 何も変えていません。「以降すべて」だと、この一連のほかの予定が失われたり 2 度出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| ko | 아무것도 변경하지 않았어요. ‘이후 모두’를 선택하면 이 반복의 다른 일정이 없어지거나 두 번 나타날 수 있어요. ‘이번만’을 선택해 주세요. | 何も変えていません。「以降すべて」を選ぶと、この繰り返しのほかの予定が無くなったり 2 度出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| zh-Hans | 未做任何更改。如果选择“此次及以后”，此重复中的其他日程可能会丢失或重复出现。请选择“仅此次”。 | 何も変えていません。「以降すべて」を選ぶと、この繰り返しのほかの予定が失われたり重ねて出たりすることがあります。「この回だけ」を選んでください。 | ○ |
| zh-Hant | 未做任何更改。如果選擇「此次及之後」，此重複中的其他行程可能會遺失或重複出現。請選擇「僅此次」。 | 何も変えていません。「以降すべて」を選ぶと、この繰り返しのほかの予定が失われたり重ねて出たりすることがあります。「この回だけ」を選んでください。 | ○ |

- 語: ボタンの字は、今の `recurrence.futureEvents`・`recurrence.thisEvent` の各言語の字と同じ。敬体・呼び方・引用符は、各言語の今の `event.error.*` と同じ。
- **数**（`tools/l10n/lint.py`、全部の検査 ok）: L-2 **651 キー**（650 ＋ 1）、L-4 **24 組**（替わらない）、L-6 **5,688 訳**（5,679 ＋ 9）、L-8 **736 の使い**。1.7 の新しいキーは **69・行 74**（§7.15 の 68・73 ＋ 1）。
- 確かめていない事: 母語の人の確認、元を見ない逆翻訳。
