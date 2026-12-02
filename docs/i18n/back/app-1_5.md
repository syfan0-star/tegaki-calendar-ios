# アプリの文 1.5 の逆翻訳（D2: 1.4.4 から持ち越した pt-BR の 3 キー。新しい 18 キーは後で）

R が日本語の元を見ずに訳し戻した表です（2026-12-02 04:30〜 JST に書いた）。母語の人の確認ではありません。判定は [REVIEW.md](../REVIEW.md) の 22（2026-12-02。3 行とも ○、判定の後に替えた字は無い）。1.5 の新しい 18 キーは、この D2 ではまだ足していないので、このファイルには無い（足した後に、このファイルへ節を足す）。

- **対象**: `tools/l10n/translations/pt-BR.json` の次の 3 キー（3 行）。この枝で 2865745 から字が替わったのは、この 3 キーだけ（機械で照らした）。
  - 設定のページの節の注: `settings.page.span.footer`
  - 月の案内のカード: `span.guide.month.oneFinger`・`span.guide.month.twoFingers`
- **R が読んだ物**: 枝 `r15-w-d2` の 3addb37 の `tools/l10n/translations/pt-BR.json` の、上のキーの `text` と `jaSha1`（`git diff 2865745 HEAD -- tools/l10n/translations/pt-BR.json` で、前の字も見た）。ファイルの頭の数行（`language`・`strings` の形を見るため。前からの字）。書式は `back/app-1_4_3.md` と `back/app-1_4_2.md` に倣った。
- **読んでいない物**: 日本語の元（`tools/l10n/source/*.json` の `ja` と comment）・`Localizable.xcstrings`・ほかの言語の訳・`back/pt-BR.json`・GLOSSARY・契約・記録・REVIEW.md・ほかの役の報告。
- **先に知っていた意味（元を見ない逆翻訳として弱い所）**: この役への指示の文（英語）に、この 3 キーの替わり方（pt-BR の「na área de notas de baixo」を 3 つのキーに）が書いてあった。また `git log` の件名（f1e7998、英語と日本語の字「設定 › ページ」）にも同じことがあった。そして `app-1_4_3.md`（1.4.3 の R の逆翻訳。形を見るため）で、この 3 キーの前の版の意味を知っていた。逆翻訳は訳の字から 1 語ずつ書いたが、「メモ欄」「継ぎ目」などの語は、そこで知っていた訳し方に寄っているかもしれない。
- **写し方**: 訳の字の列は 3addb37 の `translations/pt-BR.json` から機械で写した（1 字も変えていない）。逆翻訳の列は R が書いた。
- **`jaSha1`**: 3 キーとも 2865745 から替わっていない（`settings.page.span.footer` 9df942725d・`span.guide.month.oneFinger` bd151700f0・`span.guide.month.twoFingers` eeebc6085c。1.4.3 の `app-1_4_3.md` に書いてある値と同じ）。日本語の元は替わらず、pt-BR の訳だけを替えたと読める。
- **`back/pt-BR.json` は替えていない**。この 3 キーの新しい字の逆翻訳はこのファイルだけにある。

## 1. pt-BR の 3 キー（3 行）

| 言語 | キー | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- | --- |
| pt-BR | `settings.page.span.footer` | Nas páginas da semana, do dia, do mês e do ano, as páginas anterior e seguinte ficam unidas na horizontal, e você pode escrever atravessando a emenda (nas páginas do mês, na área de notas de baixo). Quando desativado, as páginas aparecem uma por vez, como antes. Em um dispositivo com o ajuste desativado, os traços escritos de uma página para a outra aparecem só em uma das duas (não são apagados). | 週・日・月・年のページでは、前のページと次のページが横につながっていて、継ぎ目（emenda）をまたいで（横切って）書けます（月のページでは、下のメモの区域で）。オフにすると、前と同じように、ページは 1 枚ずつ出ます。設定をオフにした端末では、1 つのページから次のページへまたいで書いた線は、2 つのうち 1 つのページにだけ出ます（消されてはいません）。 | 「Quando desativado（オフにされると）」は何がオフかを書いていない（この設定の注なので、この設定と読める）。traços は「線（筆の跡）」 |
| pt-BR | `span.guide.month.oneFinger` | Os meses anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o mês ao lado. Na área de notas de baixo, você pode escrever direto atravessando a emenda entre dois meses. | 前の月と次の月は、今は横につながっています。隣の月を見るには、指を横に滑らせてください。下のメモの区域では、2 つの月の間の継ぎ目をまたいで、そのまま書けます。 | 「direto」は「そのまま・まっすぐ」 |
| pt-BR | `span.guide.month.twoFingers` | Os meses anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o mês ao lado. Na área de notas de baixo, você pode escrever direto atravessando a emenda entre dois meses. | 前の月と次の月は、今は横につながっています。隣の月を見るには、2 本の指を横に滑らせてください。下のメモの区域では、2 つの月の間の継ぎ目をまたいで、そのまま書けます。 | oneFinger との違いは「o dedo（指）」と「dois dedos（2 本の指）」だけ |

## 2. 替わった所（3 キーとも同じ 1 か所）

| 前の字（2865745） | 新しい字（3addb37） | 前の字の逆翻訳 | 新しい字の逆翻訳 |
| --- | --- | --- | --- |
| na área de notas na parte de baixo | na área de notas de baixo | 下の部分にあるメモの区域で（の中で） | 下のメモの区域で（の中で） |

`settings.page.span.footer` は括弧の中（「nas páginas do mês, na área de notas …」）、`span.guide.month.*` は 3 文目の頭（「Na área de notas …」）。ほかの字は 1 字も替わっていない（機械で照らした）。意味は替わらず、言い方が短くなった。

## R の気づき（リードへ。直していない）

1. **店の文とそろった**: 新しい字「na área de notas de baixo」は、この枝の pt-BR と pt-PT の App Store の説明の新しい行（[store-1_5.md](store-1_5.md) の 1.5.D4.pt-BR・1.5.D4.pt-PT）と同じ言い方になった。この 3 キーのほかに、`translations/pt-BR.json` の中で「área de notas」が出るのは、「área de notas termina aqui」で始まる 1 か所だけ（機械で数えた。どのキーかは見ていない）。そこは「下の」の語が無いので、そろえる対象ではないと読める。
2. **「de baixo」の読み**: 「área de notas de baixo」は「下のメモの区域」と読むのが自然だが、字だけでは「下から（来る）メモの区域」とも読める余地がわずかにある。前の「na parte de baixo（下の部分に）」の方が、場所がはっきりしていた。月のページのメモの区域はページの下に 1 つだけなので、取り違えは起きにくい。
3. **月の案内のカードの 2 つ**: oneFinger と twoFingers の違いは「o dedo（指）」と「dois dedos（2 本の指）」だけで、3 文目は 2 つとも 1 字も同じ（機械で照らした）。
