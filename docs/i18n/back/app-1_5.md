# アプリの文 1.5 の逆翻訳（D2: 1.4.4 から持ち越した pt-BR の 3 キーと、新しい 18 キー）

> **18 キーの追記（2026-12-02 10:4x）**: 1.5 の新しい 18 キーの逆翻訳を、節 3（9 言語・162 行）と「R の気づき（節 3 の 18 キー）」に足しました。書いたのは節 1・2 とは別の R（元を見ない役）です。下の頭の文（「このファイルには無い」）と節 1・2・前の気づきは、前の R の字のままです。

> **判定の追記（2026-12-02 11 時台、REVIEW 22 の直しの役）**: 節 3 の 162 行は、判定の 2 役（J1・J2）が日本語の元と照らして 2 役とも ○ にしました（× 0。J2 はキーごとの判定で、`toast.event.changedElsewhere` と `toast.event.cannotMove` に △ の注。どちらも訳の誤りではない）。判定の後に替えた訳は無いので、節 3 の「訳」の列は今の `translations/*.json` と 1 字も違わず（機械で照らした）、2 回目の逆翻訳は要りません。上の題の「新しい 18 キーは後で」は「と、新しい 18 キー」に直しました。判定の中身は [REVIEW.md](../REVIEW.md) の 22 です。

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

## 3. 1.5 の新しい 18 キー（9 言語・162 行。2026-12-02 10:3x〜 JST に、節 1・2 とは別の R が書いた）

R（この節を書いた、元を見ない逆翻訳の役の Claude。節 1・2 を書いた R とは別の役）が、日本語の元を見ずに訳し戻した表です。母語の人の確認ではありません。元との照らし合わせ（○・△・×）は R の仕事に入れていないので、ここにはありません（判定はリードが [REVIEW.md](../REVIEW.md) の 22 で行う）。

- **対象**: `tools/l10n/translations/` の en・zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR の 9 ファイルの、次の 18 キー（キーの名で探した）。
  - メニュー: `event.menu.open`・`event.menu.duplicate`
  - 下に出る知らせ: `toast.event.moved`・`toast.event.resized`・`toast.event.duplicated`・`toast.event.undo`・`toast.event.undone`・`toast.event.changedElsewhere`・`toast.event.cannotMove`・`toast.event.useEditor`
  - 作る・繰り返し: `event.createHere`・`event.drag.recurring`
  - 読み上げ: `event.spoken.timed`・`event.spoken.allDay`
  - VoiceOver の動作: `event.action.earlier`・`event.action.later`・`event.action.previousDay`・`event.action.nextDay`
- **R が読んだ物**（どれも枝 `r15-w-x` の 8aead49。e328a9b と a1ded10 を合わせた commit）:
  - 上の 9 ファイルの 18 キーの `text` と `jaSha1`（`jaSha1` はキーごとに 9 言語で同じ。下の各表の見出しに書いた）。
  - 言葉のそろいを見るため、同じ 9 ファイルのほかのキーの訳の字（`event.title.edit`・`toolbar.undo`・`event.delete`、fr と it の `event.cancel`）と、語の数（「予定」の語・「製作」・終日の語。気づきの 9）。
  - `docs/SUPPORT.en.md` の「slight」「finger」を含む行（S.m.1 を探すため。下の「先に知っていた意味」）。
  - このファイルの頭と節 1・2（形を見るため。前の R の pt-BR の逆翻訳）と、[store-1_5-en.md](store-1_5-en.md) の頭と最後の 2 節（S.m.1 の第 3 回の形を見るため。S.m.1 の逆翻訳を書いた後に読んだ）。
- **読んでいない物**: 日本語の元（`tools/l10n/source/*.json` の `ja` と comment）・`Localizable.xcstrings`・GLOSSARY・契約・`docs/R1_5.md`・PROPOSALS・REVIEW.md・訳した役（X）の報告・`docs/SUPPORT.md`・`back/*.json`・git の件名と本文（`git log` は hash だけを出した）。
- **先に知っていた意味（元を見ない逆翻訳として弱い所）**: この役への指示の文（英語）に、18 キーの名前と、訳が GLOSSARY §9.2 の仮の訳から来たことが書いてあった。S.m.1 を探すために `SUPPORT.en.md` を grep したとき、指で予定を動かす FAQ の英語（メニューの「Open」「Duplicate」「Delete」、VoiceOver の動作の名前、「Change this event on the Edit Event screen」が出る場合、繰り返しの予定の「This Event Only」、読み上げの例「10:00 to 11:00, Meeting」など）が目に入った。英語の字からも同じに読めるので、表は訳の字だけから 1 語ずつ書いたが、キーがどこで出るか（知らせ・メニュー・VoiceOver）の見当は、この英語とキーの名から付けている。
- **写し方と機械で確かめたこと**: 「訳」の列は 8aead49 のファイルから機械で写した（1 字も変えていない）。逆翻訳と注は R が書いた。18 キーとも 9 言語にあり、`jaSha1` はキーごとに 9 言語で同じ。置き換えの印（`%1$@`・`%2$@`・`%3$@`・`%@`）は 9 言語とも en と同じ組で、逆翻訳の列にも同じ組を残した（機械で照らした）。
- **訳し戻し方**: event・évènement・Termin・evento・日程・行程・일정 は「予定」。語ごとの違いが分かるよう、別の読みを（）で添えた所がある。過去分詞だけの短い形（Event moved など）は「〜された」、中国語の「已…」と韓国語の「…었어요」は「〜しました」、韓国語の「-기」の形は「〜すること」とした。

### 3.1 `event.menu.open`（`jaSha1` 119daf93ee）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Open | 開く | メニューの項目。動詞の原形 |
| zh-Hans | 打开 | 開く（開ける） |  |
| zh-Hant | 打開 | 開く（開ける） |  |
| ko | 열기 | 開くこと（開く） | 名詞の形（-기）。メニューの項目によくある形 |
| fr | Ouvrir | 開く | 不定詞 |
| de | Öffnen | 開く | 名詞にした不定詞 |
| es | Abrir | 開く | 不定詞 |
| it | Apri | 開いて（開け） | 2 人称単数（tu）の命令形 |
| pt-BR | Abrir | 開く | 不定詞 |

### 3.2 `event.menu.duplicate`（`jaSha1` 5f89683940）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Duplicate | 複製する |  |
| zh-Hans | 复制 | 複製する（コピーする） | 「复制」は「コピー（写す）」の意味でもふつうに使う語 |
| zh-Hant | 複製 | 複製する |  |
| ko | 복제 | 複製 | 名詞 |
| fr | Dupliquer | 複製する | 不定詞 |
| de | Duplizieren | 複製する | 名詞にした不定詞 |
| es | Duplicar | 複製する | 不定詞 |
| it | Duplica | 複製して | 命令形（tu） |
| pt-BR | Duplicar | 複製する | 不定詞 |

### 3.3 `toast.event.moved`（`jaSha1` 00fec4a3b9）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Event moved | 予定が移動された | 過去分詞だけの短い形。誰が動かしたかは書いていない |
| zh-Hans | 已移动日程 | 予定を移動しました | 「日程」は予定（スケジュールの 1 件） |
| zh-Hant | 已移動行程 | 予定を移動しました | 「行程」は予定（行程表の 1 件） |
| ko | 일정을 옮겼어요 | 予定を移しました |  |
| fr | Évènement déplacé | 予定が移動された |  |
| de | Termin verschoben | 予定がずらされた（移された） | 「verschoben」は「延期された」とも読める語。前にも後にも動くので「ずらされた」と読んだ |
| es | Evento movido | 予定が動かされた |  |
| it | Evento spostato | 予定が移された |  |
| pt-BR | Evento movido | 予定が動かされた |  |

### 3.4 `toast.event.resized`（`jaSha1` 8ac64e53fb）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Event time changed | 予定の時間が変えられた（変わった） | 「長さ」とは言っていない。どの時刻（始め・終わり）かも書いていない |
| zh-Hans | 已更改日程时间 | 予定の時間を変更しました |  |
| zh-Hant | 已更改行程時間 | 予定の時間を変更しました |  |
| ko | 일정 시간을 변경했어요 | 予定の時間を変更しました |  |
| fr | Horaire de l’évènement modifié | 予定の時刻（時間帯）が変更された | 「horaire」は「時刻・時間割」 |
| de | Terminzeit geändert | 予定の時刻が変えられた | 「Terminzeit」は「予定の時刻」の 1 語 |
| es | Horario del evento cambiado | 予定の時間帯（時刻）が変えられた |  |
| it | Orario dell’evento modificato | 予定の時刻（時間帯）が変更された |  |
| pt-BR | Horário do evento alterado | 予定の時刻（時間帯）が変更された |  |

### 3.5 `toast.event.duplicated`（`jaSha1` d5ece88008）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Event duplicated | 予定が複製された |  |
| zh-Hans | 已复制日程 | 予定を複製しました |  |
| zh-Hant | 已複製行程 | 予定を複製しました |  |
| ko | 일정을 복제했어요 | 予定を複製しました |  |
| fr | Évènement dupliqué | 予定が複製された |  |
| de | Termin dupliziert | 予定が複製された |  |
| es | Evento duplicado | 予定が複製された |  |
| it | Evento duplicato | 予定が複製された |  |
| pt-BR | Evento duplicado | 予定が複製された |  |

### 3.6 `toast.event.undo`（`jaSha1` f62457575c）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Undo | 取り消す（元に戻す） |  |
| zh-Hans | 撤销 | 取り消す（撤回する） |  |
| zh-Hant | 還原 | 元に戻す（復元する） |  |
| ko | 실행 취소 | 実行の取り消し | 名詞 |
| fr | Annuler | 取り消す | 「Annuler」は「キャンセル」と同じ語（この言語の `event.cancel` も「Annuler」） |
| de | Widerrufen | 取り消す（撤回する） |  |
| es | Deshacer | 元に戻す（しなかったことにする） |  |
| it | Annulla | 取り消して | 命令形。「Annulla」は「キャンセル」と同じ語（この言語の `event.cancel` も「Annulla」） |
| pt-BR | Desfazer | 元に戻す（しなかったことにする） |  |

### 3.7 `toast.event.undone`（`jaSha1` 20fdd74c82）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Change undone | 変更が取り消された（元に戻された） |  |
| zh-Hans | 已撤销更改 | 変更を取り消しました |  |
| zh-Hant | 已還原更改 | 変更を元に戻しました |  |
| ko | 원래대로 되돌렸어요 | 元どおりに戻しました | 「変更」の語は無い |
| fr | Modification annulée | 変更が取り消された |  |
| de | Änderung rückgängig gemacht | 変更が元に戻された |  |
| es | Cambio deshecho | 変更が取り消された（元に戻された） |  |
| it | Modifica annullata | 変更が取り消された |  |
| pt-BR | Alteração desfeita | 変更が取り消された（元に戻された） |  |

### 3.8 `toast.event.changedElsewhere`（`jaSha1` e8e6e75a93）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | The event was updated elsewhere, so nothing was changed | 予定はほかの所で更新されたので、何も変更されなかった | 過去形（was updated）。ほかの言語の多くは「更新されていた」（過去完了）。何も変えなかったのが誰かは書いていない（受け身） |
| zh-Hans | 日程已在其他地方更新，因此未做任何更改 | 予定はすでにほかの所で更新されているので、何の変更も行いませんでした | 「已」は「すでに」 |
| zh-Hant | 行程已在其他地方更新，因此未做任何更改 | 予定はすでにほかの所で更新されているので、何の変更も行いませんでした |  |
| ko | 다른 곳에서 일정이 바뀌어 있어서 변경하지 않았어요 | ほかの所で予定が変わっていたので、変更しませんでした | 主語は書いていない（アプリが変えなかったと読める） |
| fr | L’évènement avait été modifié ailleurs, rien n’a donc été changé | 予定はほかの所で変更されていた。したがって何も変えられなかった | コンマでつないだ 1 文 |
| de | Der Termin wurde anderswo bearbeitet, daher wurde nichts geändert | 予定はほかの所で編集された。そのため何も変えられなかった | 「bearbeitet」は「編集された」。コンマでつないだ 1 文 |
| es | El evento se había modificado en otro lugar, así que no se ha cambiado nada | 予定はほかの場所で変更されていたので、何も変えられていない | 後ろは現在完了 |
| it | L’evento era stato modificato altrove, quindi non è stato cambiato nulla | 予定はほかの所で変更されていたので、何も変えられなかった |  |
| pt-BR | O evento tinha sido alterado em outro lugar, então nada foi mudado | 予定はほかの場所で変更されていたので、何も変えられなかった |  |

### 3.9 `toast.event.cannotMove`（`jaSha1` e26f58296e）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | This event cannot be changed | この予定は変えられません | キーの名は「動かせない（cannotMove）」だが、字は「変えられない（changed）」 |
| zh-Hans | 无法更改此日程 | この予定は変更できません |  |
| zh-Hant | 無法更改此行程 | この予定は変更できません |  |
| ko | 이 일정은 변경할 수 없어요 | この予定は変更できません |  |
| fr | Cet évènement ne peut pas être modifié | この予定は変更されえません（変更できません） |  |
| de | Dieser Termin kann nicht geändert werden | この予定は変更できません |  |
| es | Este evento no se puede cambiar | この予定は変えられません |  |
| it | Questo evento non può essere modificato | この予定は変更できません |  |
| pt-BR | Este evento não pode ser alterado | この予定は変更できません |  |

### 3.10 `toast.event.useEditor`（`jaSha1` f951a999d6）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Change this event on the Edit Event screen | この予定は、Edit Event（予定を編集）の画面で変えてください | 命令形。画面の名前に引用符が無い（頭の大文字で名前と分かる） |
| zh-Hans | 请在“编辑日程”屏幕中更改此日程 | 「予定を編集」の画面で、この予定を変更してください | 「请」で丁寧に頼む形 |
| zh-Hant | 請在「編輯行程」畫面中更改此行程 | 「予定を編集」の画面で、この予定を変更してください | 「請」で丁寧に頼む形 |
| ko | 이 일정은 ‘일정 편집’ 화면에서 변경해 주세요 | この予定は「予定の編集」の画面で変更してください |  |
| fr | Pour cet évènement, passez par l’écran « Modifier l’évènement » | この予定については、「予定を変更」の画面を通ってください（経由してください） | 「変えてください」とは言わず、「その画面を通ってください」 |
| de | Ändern Sie diesen Termin auf dem Bildschirm „Termin bearbeiten“ | この予定は「予定を編集」の画面で変更してください | Sie に向けた丁寧な命令 |
| es | Cambie este evento en la pantalla “Editar evento” | この予定は「予定を編集」の画面で変えてください | usted に向けた命令 |
| it | Per questo evento, usi la schermata “Modifica evento” | この予定については、「予定を変更」の画面を使ってください | Lei に向けた命令。「変えてください」とは言わず、「その画面を使ってください」 |
| pt-BR | Altere este evento na tela “Editar evento” | この予定は「予定を編集」の画面で変更してください |  |

### 3.11 `event.createHere`（`jaSha1` 9d41ede4f7）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Create Event Here | ここに予定を作る | 単語の頭が大文字のボタンの形 |
| zh-Hans | 在此创建日程 | ここで予定を作成する |  |
| zh-Hant | 在此製作行程 | ここで予定を作る（こしらえる） | 「製作」はこのファイルで「作る」にいつも使う字（機械で数えた。下の気づきの 9） |
| ko | 여기에 일정 만들기 | ここに予定を作ること（作る） | 名詞の形（-기） |
| fr | Créer un évènement ici | ここで予定を（1 つ）作成する |  |
| de | Termin hier erstellen | 予定をここで作成する |  |
| es | Crear evento aquí | ここで予定を作る |  |
| it | Crea evento qui | ここで予定を作って | 命令形（tu） |
| pt-BR | Criar evento aqui | ここで予定を作る |  |

### 3.12 `event.drag.recurring`（`jaSha1` 40504b34fb）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Only this event will be moved. You can change the rest of the series on the Edit Event screen. | この予定だけが移動されます。シリーズの残りは、Edit Event（予定を編集）の画面で変えられます。 | 画面の名前に引用符が無い |
| zh-Hans | 只会移动此次日程。其余各次可在“编辑日程”屏幕中更改。 | 今回の予定だけを移動します。残りの各回は「予定を編集」の画面で変更できます。 | 「此次」は「今回（この回）」、「其余各次」は「残りの各回」 |
| zh-Hant | 只會移動此次行程。其餘各次可在「編輯行程」畫面中更改。 | 今回の予定だけを移動します。残りの各回は「予定を編集」の画面で変更できます。 |  |
| ko | 이번 일정만 옮겨요. 나머지 반복 일정은 ‘일정 편집’ 화면에서 변경할 수 있어요. | 今回の予定だけ移します。残りの繰り返しの予定は「予定の編集」の画面で変更できます。 |  |
| fr | Seul cet évènement sera déplacé. Vous pouvez modifier les autres occurrences dans l’écran « Modifier l’évènement ». | この予定だけが移動されます。ほかの回（繰り返しの回）は「予定を変更」の画面で変更できます。 | 「occurrences」は「（繰り返しの）回」 |
| de | Nur dieser Termin wird verschoben. Die anderen Termine der Serie können Sie auf dem Bildschirm „Termin bearbeiten“ ändern. | この予定だけがずらされます（移されます）。シリーズのほかの予定は、「予定を編集」の画面で変更できます。 |  |
| es | Solo se moverá este evento. Puede cambiar los demás en la pantalla “Editar evento”. | この予定だけが動かされます。ほかのもの（ほかの予定）は「予定を編集」の画面で変えられます。 | 「los demás（ほかのもの）」は、何のほかかを書いていない（気づきの 4） |
| it | Verrà spostato solo questo evento. Può modificare gli altri nella schermata “Modifica evento”. | この予定だけが移されます。ほかのもの（ほかの予定）は「予定を変更」の画面で変更できます。 | 「gli altri」も同じ（気づきの 4） |
| pt-BR | Só este evento será movido. Você pode alterar os outros na tela “Editar evento”. | この予定だけが動かされます。ほかのもの（ほかの予定）は「予定を編集」の画面で変えられます。 | 「os outros」も同じ（気づきの 4） |

### 3.13 `event.spoken.timed`（`jaSha1` 41c8288e7d）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | %1$@ to %2$@, %3$@ | %1$@ から %2$@ まで、%3$@ |  |
| zh-Hans | %1$@至%2$@，%3$@ | %1$@ から %2$@ まで、%3$@ | 「至」は「〜まで」。区切りは全角の「，」 |
| zh-Hant | %1$@至%2$@，%3$@ | %1$@ から %2$@ まで、%3$@ | 同上 |
| ko | %1$@부터 %2$@까지, %3$@ | %1$@ から %2$@ まで、%3$@ |  |
| fr | De %1$@ à %2$@, %3$@ | %1$@ から %2$@ まで、%3$@ |  |
| de | Von %1$@ bis %2$@, %3$@ | %1$@ から %2$@ まで、%3$@ |  |
| es | De %1$@ a %2$@, %3$@ | %1$@ から %2$@ まで、%3$@ |  |
| it | Dalle ore %1$@ alle ore %2$@, %3$@ | %1$@ 時から %2$@ 時まで、%3$@ | 「dalle ore / alle ore」は時刻の前に置く語（「ore」は「時」）（気づきの 5） |
| pt-BR | De %1$@ a %2$@, %3$@ | %1$@ から %2$@ まで、%3$@ |  |

### 3.14 `event.spoken.allDay`（`jaSha1` eb9d3610b3）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | All-day, %@ | 終日、%@ |  |
| zh-Hans | 全天，%@ | 終日（一日中）、%@ |  |
| zh-Hant | 整天，%@ | 一日中、%@ |  |
| ko | 하루 종일, %@ | 一日中、%@ |  |
| fr | Journée entière, %@ | 丸一日、%@ |  |
| de | Ganztägig, %@ | 終日の、%@ | 形容詞（ganztägig） |
| es | Todo el día, %@ | 一日中、%@ |  |
| it | Tutto il giorno, %@ | 一日中、%@ |  |
| pt-BR | Dia inteiro, %@ | 丸一日、%@ |  |

### 3.15 `event.action.earlier`（`jaSha1` 6f1773212b）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Move 15 Minutes Earlier | 15 分早く動かす |  |
| zh-Hans | 提前 15 分钟 | 15 分早める（繰り上げる） |  |
| zh-Hant | 提前 15 分鐘 | 15 分早める（繰り上げる） |  |
| ko | 15분 앞당기기 | 15 分繰り上げること | 名詞の形（-기） |
| fr | Déplacer 15 minutes plus tôt | 15 分早く移動する |  |
| de | 15 Minuten früher | 15 分早く | 動詞が無い（気づきの 6） |
| es | Mover 15 minutos antes | 15 分前に動かす |  |
| it | Sposta 15 minuti prima | 15 分前に移して | 命令形（tu） |
| pt-BR | Mover 15 minutos antes | 15 分前に動かす |  |

### 3.16 `event.action.later`（`jaSha1` fb2432437a）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Move 15 Minutes Later | 15 分遅く動かす |  |
| zh-Hans | 推迟 15 分钟 | 15 分遅らせる（延期する） |  |
| zh-Hant | 延後 15 分鐘 | 15 分遅らせる（後ろへ延ばす） |  |
| ko | 15분 미루기 | 15 分遅らせること（先へ延ばすこと） | 名詞の形（-기） |
| fr | Déplacer 15 minutes plus tard | 15 分遅く移動する |  |
| de | 15 Minuten später | 15 分遅く | 動詞が無い（気づきの 6） |
| es | Mover 15 minutos después | 15 分後に動かす |  |
| it | Sposta 15 minuti dopo | 15 分後に移して | 命令形（tu） |
| pt-BR | Mover 15 minutos depois | 15 分後に動かす |  |

### 3.17 `event.action.previousDay`（`jaSha1` 1009fec560）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Move to Previous Day | 前の日へ動かす |  |
| zh-Hans | 移到前一天 | 前の日へ移す |  |
| zh-Hant | 移到前一天 | 前の日へ移す |  |
| ko | 전날로 옮기기 | 前日へ移すこと | 名詞の形（-기） |
| fr | Déplacer au jour précédent | 前の日へ移動する |  |
| de | Auf den vorherigen Tag | 前の日へ | 動詞が無い（気づきの 6） |
| es | Mover al día anterior | 前の日へ動かす |  |
| it | Sposta al giorno precedente | 前の日へ移して | 命令形（tu） |
| pt-BR | Mover para o dia anterior | 前の日へ動かす |  |

### 3.18 `event.action.nextDay`（`jaSha1` cadbbc3fdf）

| 言語 | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| en | Move to Next Day | 次の日へ動かす |  |
| zh-Hans | 移到后一天 | 後の日（翌日）へ移す | 「后一天」は「後の 1 日」 |
| zh-Hant | 移到後一天 | 後の日（翌日）へ移す |  |
| ko | 다음 날로 옮기기 | 次の日へ移すこと | 名詞の形（-기） |
| fr | Déplacer au jour suivant | 次の日へ移動する |  |
| de | Auf den nächsten Tag | 次の日へ | 動詞が無い（気づきの 6） |
| es | Mover al día siguiente | 次の日へ動かす |  |
| it | Sposta al giorno successivo | 次の日へ移して | 命令形（tu） |
| pt-BR | Mover para o dia seguinte | 次の日へ動かす |  |

## R の気づき（節 3 の 18 キー。リードへ。直していない）

1. **`toast.event.cannotMove` の字は、どの言語も「変えられない」**: キーの名は「動かせない」だが、9 言語とも「この予定は変更できない（変えられない）」で、「動かせない」と書いた言語は無い。9 言語の間ではそろっている。どの場面で出るか（読むだけのカレンダーの予定など）によっては「変更できない」の方が合う。キーの名と字のどちらが意図かはリードの判断。
2. **`toast.event.resized` は、9 言語とも「時間（時刻）を変えた」**: 「長さ」や「終わりの時刻」とは言っていない。fr・es・it・pt-BR は「horaire／horario／orario／horário（時刻・時間帯）」、de は「Terminzeit（予定の時刻）」。9 言語の間ではそろっている。
3. **画面の名前**: `toast.event.useEditor` と `event.drag.recurring` の引用符の中の画面の名前は、どの言語も、同じファイルの `event.title.edit` の字と 1 字も同じ（機械で照らした。en「Edit Event」・zh-Hans「编辑日程」・zh-Hant「編輯行程」・ko「일정 편집」・fr「Modifier l’évènement」・de「Termin bearbeiten」・es と pt-BR「Editar evento」・it「Modifica evento」）。引用符は en だけ無く、ほかはその言語の引用符（“”・「」・‘’・« »・„“）。その画面がアプリの中で本当にこの名前で出るかは、R は確かめていない。fr の `useEditor` は「その画面を通ってください（passez par）」、it は「その画面を使ってください（usi）」で、「変えてください」の動詞が無い。何をする画面かは画面の名前から分かるので、意味は通る。
4. **`event.drag.recurring` の「残り」**: en「the rest of the series」・de「die anderen Termine der Serie」・fr「les autres occurrences」・zh「其余各次（残りの各回）」・ko「나머지 반복 일정（残りの繰り返しの予定）」は、繰り返しのほかの回だと字に出ている。es「los demás」・it「gli altri」・pt-BR「os outros」は「ほかのもの」だけで、何のほかかは書いていない。1 文目の「この予定だけ」と、繰り返しの予定を動かしたときに出る文という場から「ほかの回」と読めるが、字だけでは「ほかの予定（一般）」とも読める余地がある。es・it・pt-BR の 3 つの間ではそろっている。
5. **`event.spoken.timed`**: 置き換えの印 3 つは、9 言語とも同じ順（%1$@ → %2$@ → %3$@）。it の「Dalle ore %1$@ alle ore %2$@」の「ore（時）」は、%1$@・%2$@ が「10:00」のような時刻だけなら自然だが、日付や「午前・午後」の付いた字が入ると、語が重なって見えるかもしれない（何が入るかは R は見ていない）。zh の区切りは全角の「，」、ほかは「,」。
6. **VoiceOver の動作の名前（`event.action.*`）**: de の 4 つは「15 Minuten früher（15 分早く）」「Auf den vorherigen Tag（前の日へ）」のように動詞が無い。ほかの言語は「Move／Déplacer／Mover／Sposta」か、それにあたる語（zh「提前・推迟・移到」、ko「앞당기기・미루기・옮기기」）がある。動作の一覧の中で読み上げるなら、de の形でも意味は通る。zh と ko の「提前／推迟」「앞당기기／미루기」は「繰り上げる／遅らせる（延期する）」で、予定ごと時刻をずらす意味として読める。
7. **it の命令形**: ボタン・メニューの短い字（Apri・Duplica・Annulla・Crea・Sposta）は tu の命令形、文（`useEditor` の usi、`drag.recurring` の Può）は Lei の形。短い項目と文で形を分けるのは UI でよくある形で、18 キーの中ではそろっている。
8. **取り消しの語**: `toast.event.undo` は、9 言語とも同じファイルの `toolbar.undo` の字と同じ（機械で照らした）。fr「Annuler」と it「Annulla」は、同じファイルの `event.cancel`（キャンセル）とも同じ字なので、知らせの中のボタンだけを見ると「やめる（閉じる）」とも読める。アプリのほかの所と同じ語なので、取り違えは起きにくいと R は読む。
9. **言葉のそろい（機械で数えた。新しいキーも入れた数）**: 新しいキーの「予定」の語は、それぞれのファイルのほかのキーと同じ語（fr「évènement」54・「événement」0、zh-Hans「日程」59・「事件」0、zh-Hant「行程」59・「事件」0、de「Termin」61・「Ereignis」0）。zh-Hant の `event.createHere` の「製作」も、このファイルで「作る」に使う字（「製作」18・「建立」0・「新增」0）。終日の語（`event.spoken.allDay`）も、ほかのキーにある語と同じ（zh-Hans「全天」・zh-Hant「整天」・fr「Journée entière」・de「Ganztägig」・ko「하루 종일」・es「Todo el día」・it「Tutto il giorno」・pt-BR「Dia inteiro」）。
10. **`toast.event.changedElsewhere`**: 9 言語とも「ほかの所で予定が変わっていたので、何も変えなかった」と読める。「ほかの所」が何か（別の端末・カレンダーのアプリなど）は、どの言語も書いていない。en だけ過去形（was updated）で、ほかの多くは過去完了（avait été・se había・era stato・tinha sido）だが、意味の違いは無い。de は「bearbeitet（編集された）」、en は「updated（更新された）」、ほかは「変更された」。
