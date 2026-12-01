# 12/2 の店の文の字の選び（プロモーションテキストと 1.5 の ja の説明の下書き。本人の確認ページで見せる）

**対象の版: 公開中の版のプロモーションテキスト（1.4.4 を公開した後に、そのとき公開中の版へ入れる。審査は要らない欄）と、1.5 の ja の説明（下書き。1.5 の版と一緒に入れる）**。契約は無い（リードの決定、2026-12-02）。ここにある字は、どれもまだ Connect にも Web にも入れていない。プロモーションテキストは、16 ロケールの元を見ない逆翻訳の表を本人に見せ、本人の「この内容で入れてよい」をもらってから入れる（1.4.3 の ja のときと同じく、公開中の版の ja の欄を PATCH して読み戻し、`docs/store/*/promo.txt` を同じ字にする。[R1_4_3.md](../R1_4_3.md) の 54 行・184 行）。説明の下書きは、1.5 の機能の行を足してから 1.5 の確認ページで見せる。

**選ぶもの**（既定はファイルに入れた字）:

1. ja のプロモーションテキストの 3 案（§1.2。既定は案 ア）。
2. ほかの 15 ロケールの元（`source-ja/promo.txt`）の中身（§2。既定は Apple Pencil・14 日間無料・等倍のボタンを入れない形。ラテン文字の言語が 170 字に入らないため）。
3. 自由メモの場所を「時間の欄の下」と書くか、アプリと同じ「24 時の下」と書くか（§1.3。既定は「時間の欄の下」）。
4. 説明の下書きの「（時間の欄の 2 倍以上の長さ）」を残すか（§4.2。既定は残す）。

§0 は本人の言葉とリードの決定、§1 は ja のプロモーションテキスト、§2 は `source-ja` のプロモーションテキスト、§3 は言い分と出どころ、§4 は ja の説明の下書き、§5 は 15 ロケール（X の訳・R の逆翻訳・C の判定）、§6 は答えが違うときに替わる字、§7 は確かめたことと、まだのこと。書いた人は役 A（日本語の書き手。2026-12-02、枝 `r15-w-storetext`（ab07342 から）、手元だけで commit していない）。語の決まりは [GLOSSARY.md](../i18n/GLOSSARY.md) §2（拡大・縮小、自由メモ）・§5（等倍）・§6・§7（メモ欄、下のメモ欄）。

## 0. 本人の言葉とリードの決定

- **本人の言葉（2026-12-02）**: 店の文で、日と週のページの 23 時の下に「自由メモ」があることを見せたい（書く所が少ないと思われないように。リードの記録の要約）。そして、原文のまま: 「また拡大、縮小出来ることも書いておく方が良いかもしれません。」
- **リードの決定**:
  1. 16 ロケールのプロモーションテキスト（170 字。審査なしで替えられる）を新しくする。日・週のページの下の大きな自由メモ（と月のメモ欄）と、2 本の指で拡大・縮小できること（ボタン 1 つで画面の幅に合う大きさに戻せること）を言い、今の中心の言い分（カレンダーの予定の上にそのまま手書き・今使っている所では 2027 年の手帳の時期の一言・iPad と iPhone の iCloud の同期・入るなら 14 日間無料）を残す。1.4.4 の公開の後に、本人の「この内容で入れてよい」の後で公開中の版に入れる。
  2. ja の説明（Connect では今も 1.0／1.2 の字）は日本語の下書きだけを作り、1.5 と一緒に入れる（1.5 の行（予定を指で動かす・長押しで予定を作る）はそのときに足す）。説明の訳は今は作らない。
- **言い分はどれも今のアプリ（1.4.4）で正しいこと**。§3 に Sources の path:line を書いた。1.5 の機能はプロモーションテキストに書いていない。
- **「23 時」の字は使わない**: ページの時刻の字は「0:00」〜「23:00」で（`Sources/TegakiCalendar/Paper/TimeGridPaper.swift:40-51`）、自由メモは字の無い 24 時の線から始まる（`Sources/TegakiCalendar/Paper/FreeMemoPaper.swift:18`）。アプリの言い方は「24 時の下の自由メモ欄」（`toast.eventBelowDay`、`Localizable.xcstrings:26338`）。「23 時の下」と書くと、23 時から 24 時の 1 時間の欄と重なって正しくないので、時刻を書かない「時間の欄の下」にした（§1.3）。

## 1. ja のプロモーションテキスト（`ja/promo.txt`）

### 1.1 今の字と新しい字

字数は L-9 の数え方（ファイルの末尾の改行 1 つを除いた字の数。`tools/l10n/lint.py` の `store_text`）、バイトは `wc -c`（末尾の改行を含む）。機械で数えた。

| | 字 | バイト | 字 |
| --- | ---: | ---: | --- |
| 今（Connect。本人の 11/28 の「この内容で入れてよい」の字） | 148 | 339 | 2027年の手帳を、いつものカレンダーの上に。iPad の「カレンダー」の予定（iCloud・Google）の上に、Apple Pencil でそのまま書き込めます。書いた所を囲むと、その日の予定を作れます。手書きは iCloud で iPhone とも同期。14 日間無料でお試しいただけます。 |
| **新（案 ア。ファイルに入れた字）** | **168** | **409** | 2027年の手帳を、いつものカレンダーの上に。予定の上に Apple Pencil や指でそのまま書き込めます。日・週のページは時間の欄の下に広い「自由メモ」、月は下にメモ欄。2 本の指で拡大・縮小、ボタン 1 つで画面の幅に戻せます。手書きは iCloud で iPad と iPhone に同期。14 日間無料でお試しいただけます。 |

170 字まで 2 字残る。

| 所 | 今の字 | 入れた字 | 理由 |
| --- | --- | --- | --- |
| 1 文目 | 2027年の手帳を、いつものカレンダーの上に。 | （同じ） | 2027 年の手帳の時期の一言（リードの決定 1）。本人の 11/28 の字のまま |
| 2 文目 | iPad の「カレンダー」の予定（iCloud・Google）の上に、Apple Pencil でそのまま書き込めます。 | 予定の上に Apple Pencil や指でそのまま書き込めます。 | iPhone でも書ける（指。iPhone は「指でも書く」が最初からオン、`AppSettings.swift:32`）ので「iPad の」を外し「や指で」を足した。「そのまま書き込めます」は今の字。「いつものカレンダー」が 1 文目にあるので「「カレンダー」の」を外した。「（iCloud・Google）」は字数のために外した（案 イ に残した） |
| 3 文目 | 書いた所を囲むと、その日の予定を作れます。 | （外した） | 字数のため。投げなわで予定を作ることは説明に残る（§4）。案 ウ に残した |
| 新しい文 1 | — | 日・週のページは時間の欄の下に広い「自由メモ」、月は下にメモ欄。 | 本人の言葉。「自由メモ」は紙に描かれる見出しの字（`paper.freeMemo`）なので「」で引いた。月の欄の見出しは「メモ」だが、見出しを引かず場所で言う決まり（GLOSSARY §7）に合わせ、アプリの `toast.growthCap`（「メモ欄はここまでです」）の語の「メモ欄」にした。「広い」は、最初から 6,000 lu あり時間の欄の 2.5 倍（日）・3.1 倍（週）だから（§3 の 4）。長さには限りがあるので「どこまでも」「無限」とは書かない。「月は」は「月のページは」の短い形（170 字に入れるため。「月のページは」にすると 172 字） |
| 新しい文 2 | — | 2 本の指で拡大・縮小、ボタン 1 つで画面の幅に戻せます。 | 本人の言葉（拡大・縮小）とリードの決定（ボタン 1 つで画面の幅に合う大きさ）。「2 本の指で」はアプリの案内（`toast.pinchHint` の「2 本の指を広げると拡大、つまむと縮小します」）と同じ動き。ボタンには見える字が無い（虫めがねに「1」の印だけ）ので、名前を「」で引かない。「等倍」の語は、店で読む人には「100 %」と読まれやすく、ボタンの働き（1 ページを画面の幅にちょうど合わせる）と違うので使わない（GLOSSARY §5） |
| 4 文目 | 手書きは iCloud で iPhone とも同期。 | 手書きは iCloud で iPad と iPhone に同期。 | iPad だけの書き方をやめ、リードの決定 1 の「iPad と iPhone の iCloud の同期」の字にした |
| 5 文目 | 14 日間無料でお試しいただけます。 | （同じ） | 今の字のまま |

- 書き方は今の ja の字にそろえた: 「2027年」は今の字のまま空白なし、ほかの数字と英字の前後は半角の空白（「2 本」「1 つ」「14 日間」「Apple Pencil や」「iCloud で」）。感嘆符・比べる言い方・約束は無い。
- プロモーションテキストでは製品の名前（Apple Pencil・iPad・iPhone・iCloud）と「無料」を書いてよい（README の「欄の決まり」。今の字もそう）。

### 1.2 3 つの案

どれも 170 字以内（機械で数えた）。どれも 2027 年の一言・予定の上に手書き・自由メモと月のメモ欄・2 本の指の拡大・縮小とボタン・iPad と iPhone の iCloud の同期・14 日間無料を持つ。違いは「残すもう 1 つ」と言い方だけ。

| 案 | 字 | バイト | 字 | 違い |
| --- | ---: | ---: | --- | --- |
| **ア（既定。ファイルの字）** | 168 | 409 | （§1.1 の新） | 今の字にいちばん近い（「そのまま書き込めます」「14 日間無料でお試しいただけます」の丁寧な字を残す） |
| イ | 168 | 379 | 2027年の手帳を、いつものカレンダーの上に。予定（iCloud・Google）の上に Apple Pencil や指で書けます。日・週は時間の欄の下に、その 2 倍以上ある「自由メモ」。月は下にメモ欄。2 本の指で拡大・縮小、ボタン 1 つで画面の幅に。手書きは iCloud で iPad と iPhone に同期。14 日間無料。 | Google の予定にも書けることを残す。自由メモの大きさを数で言う（日 2.5 倍・週 3.1 倍なので「2 倍以上」は正しい。§3 の 4）。ただし店の文の「比べる言い方をしない」（README の「欄の決まり」、§6.1 の 7）に当たると読まれるおそれがある（アプリの中の大きさの比べで、ほかの製品とは比べていない）。「14 日間無料。」は短い形 |
| ウ | 165 | 400 | 2027年の手帳を、いつものカレンダーの上に。予定の上に Apple Pencil や指で書け、囲むとその日の予定にできます。日・週のページは時間の欄の下に広い「自由メモ」、月は下にメモ欄。2 本の指で拡大・縮小、ボタン 1 つで画面の幅に戻せます。手書きは iCloud で iPad と iPhone に同期。14 日間無料。 | 今の字の「囲むと、その日の予定」（投げなわ › 「予定にする」）を残す。「14 日間無料。」は短い形 |

### 1.3 「時間の欄の下」か「24 時の下」か

- 既定は「時間の欄の下」（時刻を書かない）。日・週のページの見え方（左に 0:00〜23:00 の字、その下に自由メモ）をそのまま言う。
- アプリと SUPPORT の言い方は「24 時の下」（`toast.eventBelowDay`、`docs/SUPPORT.md:222`・`:226`）。そろえるなら「時間の欄の下に」→「24 時の下に」（どちらも 7 字。空白も 1 字）で、案 ア は 168 字のまま。本人は「23 時の下」と言ったので、ページに出ない「24 時」の字は本人には違って見えるおそれがあり、既定にしなかった。
- 「23 時の下」は使わない（§0 の最後の点）。

## 2. ほかの 15 ロケールの元（`source-ja/promo.txt`）

### 2.1 今の字と新しい字

| | 字 | バイト | 字 |
| --- | ---: | ---: | --- |
| 今（1.2 の字） | 81 | 198 | Apple Pencil や指で、カレンダーの予定の上にそのまま手書きできます。月・週・日・年のページ。iCloud で同期。14 日間無料でお試しいただけます。 |
| **新（S-ア。ファイルに入れた字）** | **75** | **208** | カレンダーの予定の上に、そのまま手書きできます。日・週・月のページは、下に広いメモ欄があります。2 本の指で拡大・縮小できます。iCloud で同期。 |

- **中身**: 予定の上にそのまま手書き（中心の言い分）・日と週と月のページの下の広いメモ欄・2 本の指の拡大・縮小・iCloud の同期の 4 つ。
- **外したもの**: 「Apple Pencil や指で」「月・週・日・年のページ。」「14 日間無料でお試しいただけます。」。**足さなかったもの**: 等倍のボタン。
- **理由（ラテン文字の言語の 170 字）**: 今の訳はもう 161〜169 字（fr-FR と it は 169、de-DE 165、en-US 164、es-MX・es-ES 166、pt-BR 162、pt-PT 161）。メモ欄と拡大・縮小を足すには、ほかを外すしかない。リードの決定 1 の「残す」の並び（予定の上に手書き・iCloud の同期・入るなら 14 日間無料）に Apple Pencil は無いので、Apple Pencil・14 日間無料・ボタンを外して 4 つにした。下の A の試しでは、6 つの言語とも 170 字に入る（いちばん長い pt-BR で 167）。
- **ja との違い**: 2027 年の一言は ja だけ（今と同じ）。3 つの欄を 1 つの語「メモ欄」で言う（アプリの `toast.growthCap` が月のメモ欄にも日と週の自由メモにも出す語。`Localizable.xcstrings:26404` の注）。訳で「自由メモ」の見出しを引くと字が増えるため。「iPad と iPhone」は字数のため書かない（今の字と同じ「iCloud で同期」）。
- **「下に」**: 日と週は時間の欄の下、月は日付のマスの下。どれもページのいちばん下の欄なので、GLOSSARY §7 の 7 行目の「下のメモ欄」（en the notes area at the bottom、zh 下方的备忘栏・備忘欄、ko 아래쪽 메모 칸、fr la zone de notes du bas、de der Notizbereich unten、es la zona de notas de abajo、it l’area delle note in basso、pt a área de notas na parte de baixo）の位置の語で訳せる。年のページにはメモ欄が無いので「日・週・月」と書いた（「どのページにも」とは書かない）。

**A の長さの試し（訳ではない。X が本当の訳を書く。字数の見込みだけ）**:

| 元 | en | fr | de | it | es | pt-BR |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| S-ア（ファイルの字） | 164 | 156 | 163 | 158 | 162 | 167 |
| S-ア ＋「ボタン 1 つでズームを戻せます」（「下に」の語を外した形でも） | 161※ | 175 | 173 | 173 | 177 | 170 |
| S-イ（Apple Pencil を残す。下の表） | 153 | 169 | 170 | 174 | 174 | 172 |

※ en はほかの文を短くした形（"Zoom with two fingers; one tap resets the zoom."）。S-ア の試しの字（参考）: en “Write by hand right over your calendar events. Day, week and month pages have a large notes area at the bottom. Zoom in and out with two fingers. Syncs with iCloud.”、fr « Écrivez à la main sur les évènements de votre calendrier. Grandes zones de notes en bas des pages jour, semaine et mois. Zoom à deux doigts. Synchro iCloud. »。

### 2.2 元の別案（リードが選ぶ）

| 案 | 字 | バイト | 字 | 違い |
| --- | ---: | ---: | --- | --- |
| **S-ア（既定）** | 75 | 208 | （§2.1 の新） | 4 つの中身。ラテン文字の言語に余裕がある |
| S-イ | 78 | 191 | Apple Pencil や指で、カレンダーの予定に手書きできます。日・週・月のページには広いメモ欄。2 本の指で拡大・縮小できます。iCloud で同期。 | Apple Pencil と指を残し、「そのまま」と「下に」を外す。A の試しでは it・es・pt-BR が 172〜174 字で入らず、X が字を詰める必要がある |
| S-ウ（zh-Hans・zh-Hant・ko だけに使う 2 つ目の元） | 124 | 317 | Apple Pencil や指で、カレンダーの予定の上にそのまま手書きできます。日・週・月のページは、下に広いメモ欄があります。2 本の指で拡大・縮小でき、ボタン 1 つでズームを戻せます。iCloud で同期。14 日間無料でお試しいただけます。 | 漢字とハングルの 3 つは今 65〜94 字で余裕があるので、Apple Pencil・ボタン・14 日間無料も入る。ただし元が 2 つになり、言語で中身が違う（今は 15 とも同じ中身）。採るなら `source-ja` に別のファイルを置くかをリードが決める。「ズームを戻す」は読み上げ（`header.zoomReset.spoken`）と 1.4.1 からの店の文の動詞（GLOSSARY §5） |

### 2.3 訳の語（X が訳すときにそろえる語）

| ja の語 | 選ぶ語（どの語にそろえるか） |
| --- | --- |
| 予定の上に、そのまま手書きできます | 今の各言語の promo の 1 文目の語（en right over the events、zh 直接在…日程上手写・行程上手寫、ko 일정 위에 바로、fr sur les évènements（évènement の綴り）、de direkt auf die Termine、it sugli eventi、es sobre los eventos、pt sobre os eventos）。「Apple Pencil や指で」は S-ア では訳さない |
| 日・週・月のページ | 今の promo の「月・週・日・年のページ」の語から年を除いた形（en day, week and month pages、fr pages jour, semaine et mois、de Tages-, Wochen- und Monatsseiten など） |
| 下に…メモ欄 | GLOSSARY §6 の「メモ欄」（`toast.growthCap`。en notes area、zh 备忘栏・備忘欄、ko 메모 칸、fr zone de notes、de Notizbereich、es zona de notas、it area delle note、pt área de notas）と §7 の 7 行目の「下の」の語。3 つの欄なので複数でよい。欄の見出し「メモ」（Notes など）は引かない（GLOSSARY §7） |
| 広い | アプリの字に無い。en large など「大きい・広い」の語。unlimited・endless・grows にあたる語は使わない（長さに限りがある。`PaperGrowth.swift:79-90`、`toast.growthCap`） |
| 2 本の指で拡大・縮小できます | GLOSSARY §2 の「2 本の指を広げる（拡大）・つまむ（縮小）」の行の動詞（`toast.pinchHint`）。字が足りない言語は「2 本の指でズーム」の名詞の形でよい（fr・de の zoom・Zoom は GLOSSARY §5 の決めたことの語） |
| iCloud で同期 | 今の各言語の promo の字（en Syncs with iCloud、zh 通过 iCloud 同步・透過 iCloud 同步、ko iCloud로 동기화、fr Synchro iCloud、de Sync über iCloud、it Sincronizzazione iCloud、pt-BR Sincronização pelo iCloud、pt-PT Sincroniza com o iCloud、es Sincroniza con iCloud） |

- ja 以外は価格・通貨の記号とコード・「4 か月分」にあたる語を書かない（S-ア には無い）。敬語は GLOSSARY §1（en、zh 你、ko 해요체、fr vous、de Sie、es usted、it Lei、pt-BR você）。
- en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`）。es-ES は es-MX から直し、pt-PT は別に書く。

## 3. 言い分と出どころ（1.4.4 のコード。枝 `r15-w-storetext`、ab07342）

`TegakiKit/Sources/` のパスは Kit、`Localizable.xcstrings` は `Sources/TegakiCalendar/Resources/Localizable.xcstrings`。

| # | 言い分（ja の字） | 出どころ（path:line） | 注 |
| --- | --- | --- | --- |
| 1 | 2027年の手帳を、いつものカレンダーの上に | 今の字（本人の 11/28 の言葉、[R1_4_3.md](../R1_4_3.md) の 54 行） | 変えていない |
| 2 | 予定の上に…そのまま書き込めます | `Sources/TegakiCalendar/Calendar/EventKitService.swift:2`（端末の「カレンダー」の予定を EventKit で読む） | 1.0 からの言い分 |
| 3 | Apple Pencil や指で | `Sources/TegakiCalendar/Persistence/AppSettings.swift:32-33`（「指でも書く」は iPad でオフ、iPhone と Mac でオン）、`toolbar.fingerToggle`（`Localizable.xcstrings:28978`） | iPad の指は「指でも書く」をオンにしたとき。今の source-ja と en の字にもある言い分 |
| 4 | 日・週のページは時間の欄の下に広い「自由メモ」 | 日: `TegakiKit/Sources/Layout/DayLayoutEngine.swift:191-195`。週: `TegakiKit/Sources/Layout/WeekLayoutEngine.swift:234-239`、横につながる時も 1 ページずつの時も `freeMemo: true`（`Sources/TegakiCalendar/Span/SpanSession.swift:797`、`Sources/TegakiCalendar/Views/CalendarRootScreen.swift:2013`）。描画と見出し: `Sources/TegakiCalendar/Paper/FreeMemoPaper.swift:4`・`:16`、`DayPaper.swift:107`、`WeekPaper.swift:67`、`paper.freeMemo`（`Localizable.xcstrings:12676`）。大きさ: `TegakiKit/Sources/Layout/PaperGrowth.swift:32-35`（最初から max(6,000, 線の下 + 50) lu）、`TegakiKit/Sources/Layout/PaperSpec.swift:34`（6,000）・`:74`（日の時間の欄 2,400）・`:56`（週の時間の欄 1,920） | 幅はページの幅全部（日 1,000 lu・週 1,400 lu）。高さは日で時間の欄の 2.5 倍、週で 3.1 倍。書いても伸びない（最初から開いている）。限りがある: 真ん中が 6,000 lu より下の線は捨てる（`PaperGrowth.swift:79-90`）、「メモ欄はここまでです」（`toast.growthCap`、`Localizable.xcstrings:26404`）。日のページの右の「メモ」の欄はどの端末にもある（`DayLayoutEngine.swift:191`） |
| 5 | 時間の欄の下 | `Sources/TegakiCalendar/Paper/TimeGridPaper.swift:40-51`（字は 0:00〜23:00）、`FreeMemoPaper.swift:18`（24 時から下） | §0 の最後の点、§1.3 |
| 6 | 月は下にメモ欄 | `TegakiKit/Sources/Layout/MonthLayoutEngine.swift:23-27`（`PaperGrowth.tailHeight`、最初から 6,000 lu）、`Sources/TegakiCalendar/Paper/MonthPaper.swift:63-70`、`PaperSpec.swift:12`・`:14`（6 行 × 175 = 1,050 lu） | 日付のマスの 5.7 倍の高さ。横につながる時は月をまたぐ 1 本の帯になり、境目をまたいで書ける（`settings.page.span.footer`、`Localizable.xcstrings:20596`） |
| 7 | 2 本の指で拡大・縮小 | `toast.pinchHint`（`Localizable.xcstrings:26470`、「2 本の指を広げると拡大、つまむと縮小します」）、`Sources/TegakiCalendar/Ink/InkCanvasView.swift:1234-1235`（拡大の下限と上限）、`TegakiKit/Sources/Layout/ZoomPolicy.swift:108`（上限は max(4 × 幅に合う大きさ, 2 × 読める大きさ)） | 日・週・月・年の 4 つとも、iPad と iPhone。「指でも書く」がオンでもオフでも 2 本の指。閲覧専用でも使える（`settings.purchase.footer.readOnly`、`Localizable.xcstrings:20794` の「拡大」）。上限の数は端末で違うので書かない |
| 8 | ボタン 1 つで画面の幅に戻せます | `Sources/TegakiCalendar/Views/PageHeaderView.swift:103`（印 `1.magnifyingglass`）・`:266`（ボタン）、`CalendarRootScreen.swift:1106`（`onZoomReset` → `resetZoom`）、`InkCanvasView.swift:1488-1494`（`ZoomReset.target`）、`Sources/TegakiCalendar/Views/ZoomReset.swift:17-19`・`:25-27`（横につなぐ種類は幅に合う大きさ）、`Sources/TegakiCalendar/Span/SpanKinds.swift:12`（週・日・月・年の 4 つ） | 1 ページの幅が画面の幅にちょうど合う。見える字は無く、読み上げは「等倍に戻す」（`header.zoomReset.spoken`、`Localizable.xcstrings:8650`）。場所は広い画面で右上の「‹ 今日 ›」のとなり、狭い画面で 2 段目の右、左手の設定で左右逆（`Sources/TegakiCalendar/Views/HeaderOrder.swift:57-67`）。もう幅がちょうどの所（縦の iPad の月など）では見た目がほとんど変わらない（`docs/SUPPORT.md:186`） |
| 9 | 手書きは iCloud で iPad と iPhone に同期 | `Sources/TegakiCalendar/Sync/CloudKitDatabase.swift:4`・`:46`（自分の iCloud の private database）、`docs/SUPPORT.md:123` | 同じ Apple Account のとき |
| 10 | 14 日間無料でお試しいただけます | `TegakiKit/Sources/Access/Plan.swift:38`（`trialDays = 14`）、`docs/DESIGN.md:826-827`（Connect の試用 2 週間） | 今の字と同じ |
| イ | 予定（iCloud・Google） | `docs/SUPPORT.md:47-53`（端末に Google アカウントを足すと「カレンダー」に出て、アプリはそれを出す） | 今の字と同じ |
| イ | その 2 倍以上ある「自由メモ」 | 4 と同じ（6,000 ÷ 2,400 = 2.5、6,000 ÷ 1,920 = 3.1） | 比べる言い方の決まり（§1.2） |
| ウ | 囲むとその日の予定にできます | `CalendarRootScreen.swift:2357-2369`（投げなわ › 「予定にする」で、書いた場所の日と時刻の新しい予定の画面を開く）、`selection.makeEvent`（`Localizable.xcstrings:15382`） | 字を読み取る機能ではない（手書きの絵が予定の画面に付く）。24 時の下の自由メモでは作れない（`CalendarRootScreen.swift:2361-2364`） |

**書かなかったこと**: どこまでも書ける・書くと伸びる（長さに限りがあり、最初から開いている）、字を読み取る、拡大の上限の数、iPhone のツールバーを動かす（iPad の広い窓だけ）、1.5 の機能（予定を指で動かす・長押しで予定を作る）。

## 4. ja の説明の下書き（1.5。`source-ja/description-1.5-draft.txt`）

**ja の主の言語の説明の下書きで、ほかの言語の訳の元ではない**（置き場所はリードの指示。X は訳さない）。Connect には入れていない。1.5 の版を作るときに、【1.5 で足す】の行を 1.5 の機能の字に替えてから、1.5 の確認ページで見せる。

### 4.1 元にした字と数

- 元: Connect の今の ja の説明 = [M6.md](../M6.md) の 228〜248 行（1.0 の字、998 字）の 1 行を 1.2 で替えた字（[M7B.md](../M7B.md) の 1980 行。「月曜始まり、日本の祝日に対応」→「週の始まりは月曜・日曜から選べます。世界の国と地域の祝日に対応」、1,015 字）。機械で組み立てて差を取った。
- 形は今の ja の説明の「■ できること」「■ Google カレンダーを使うには」「※ 商標」「価格の 4 行」を残し、「■ 書く所と、拡大・縮小」「■ ペンとツールバー」「■ 保存と書き出し」を足した（`source-ja/description.txt` の節の分け方を参考にした）。
- 字数（L-9 の数え方）: **1,761 字**（【1.5 で足す】の 1 行を除くと 1,699 字）。4,000 字まで 2,239 字残る。`wc -c` は 4,266 バイト。

### 4.2 今の ja の説明から替えたこと

| 所 | 今の字 | 下書きの字 | 理由 |
| --- | --- | --- | --- |
| 1 行目 | てがきカレンダーは、iPad と Apple Pencil で、カレンダーの上にそのまま手書きできる手帳アプリです。 | てがきカレンダーは、カレンダーの予定の上に、そのまま手書きできる手帳アプリです。iPad では Apple Pencil で、iPhone では指で書けます。 | iPad だけの字をやめた（`source-ja/description.txt` の 1 行目と同じ形） |
| 予定を出す行 | iPad の「カレンダー」に入っている予定… | 端末の「カレンダー」に入っている予定… | 同じ |
| 予定を作る行の下 | — | 【1.5 で足す】予定を指で動かす・長押しで予定を作る（…） | リードの決定 2。1.5 の字が決まってから「・」の行に替える |
| 新しい節「■ 書く所と、拡大・縮小」 | — | 日と週の 24 時間の欄の下の広い「自由メモ」（時間の欄の 2 倍以上の長さ）と日の右の「メモ」・月の日付のマスの下のメモ欄・横つなぎ（週・日・月・年、月は下のメモ欄でまたぐ、設定 › ページ でオフ）・2 本の指で拡大と縮小（拡大すると小さなマスにも細かく書ける）・虫めがねに「1」の印のボタンで 1 ページが画面の幅にちょうど合う大きさ・設定 › メモ欄の紙（罫線・ドット方眼・無地） | 本人の言葉と 1.1〜1.4.4 で足した機能。「2 倍以上の長さ」は §3 の 4（日 2.5 倍・週 3.1 倍）。比べる言い方の決まりに当たると読むなら外す（選ぶもの 4）。「細かく書ける」はペンの太さが紙の単位（`Sources/TegakiCalendar/Ink/InkTools.swift:45-53`）で、`docs/SUPPORT.md:174` の「2 本の指で広げてから、小さめに書く」と同じ事。ボタンの場所は「画面の上の」（右上とは限らない。左手の設定と狭い画面） |
| 新しい節「■ ペンとツールバー」 | ・Apple Pencil のダブルタップでペンと消しゴムを切り替え | ペン 6 色・太さ 3 つ・マーカー 4 色・消しゴム、色の丸をもう一度押すと 12 色や「その他の色…」・iPhone は指（「指でも書く」）、iPad もオンで指・ダブルタップやスクイーズ（iPad の「設定」の「Apple Pencil」で選んだ動作どおり）・設定 › 利き手 で「左手」・iPad の「動かす」で上・下・左・右の端（窓の大きさによる） | `InkTools.swift:49-53`、`Sources/TegakiCalendar/Views/ColorPanelView.swift:4-10`、`toolbar.colorPanel.hint`（`Localizable.xcstrings:28516`）・`toolbar.colorPanel.otherColor`（`:28582`）、`AppSettings.swift:32`、`Sources/TegakiCalendar/Ink/PencilInteraction.swift:45-53`、`settings.hand.header`（`:17692`）・`HeaderOrder.swift:64-67`、`toolbar.move.title`（`:29572`）・`Sources/TegakiCalendar/Views/ToolbarLogic.swift:421-432`（iPad の広い窓だけ、左右は列の幅による）・`Sources/TegakiCalendar/Views/PaletteMoveButton.swift:4-7` |
| 保存の行 | ・手書きは iPad の中とご自身の iCloud に保存され（iPhone とも同期）、開発者のサーバーには送られません | ・手書きは端末の中とご自身の iCloud に保存され（iPad と iPhone で同期）、開発者のサーバーには送られません。アカウントの登録はありません | `source-ja/description.txt:13` と同じ字。「■ 保存と書き出し」の節に移した |
| Google の節 | iPad の「設定」→「アプリ」→「カレンダー」→「アカウント」… iPad のカレンダー機能… | 「設定」→「アプリ」→「カレンダー」→「カレンダーアカウント」…（iOS・iPadOS 17 では「設定」→「カレンダー」→「アカウント」）… 端末のカレンダー機能… | アプリの案内（`settings.calendar.google.howTo`、`Localizable.xcstrings:16174`）と SUPPORT（`docs/SUPPORT.md:51`）の今の道 |

- **1 字も替えていない行**（機械で照らした）: 「・月・週・日・年のページに…」「・手書きを投げなわで囲んで「予定にする」と…」「・予定をタップして編集・削除…」「・終日の予定は省略せず全件表示。週の始まりは…世界の国と地域の祝日に対応」「・手書きは 設定 › データ › 「手書きを書き出す」で…」、「※ Google カレンダーは Google LLC の商標です。…」、価格の 4 行（「価格: 月額 300 円／年額 2,400 円（税込）。14 日間無料。サブスクリプションは自動更新です。」・利用規約（EULA）・サービス規約・プライバシーポリシーの URL）。価格の行は、1.5 を入れる前に Connect の今の値と照らす（ja の説明には額を書いてよい。README の「欄の決まり」）。
- 文の終わりは今の ja の説明と同じく、「・」の行は句点を付けない。
- 書かなかったこと: 1.5 の機能（【1.5 で足す】の所だけ）、メモ欄が「どこまでも」書けること、字の読み取り、iPhone のツールバーを動かすこと、10 の言語（ja の店で読む人には要らないので、今の ja の説明と同じく書かない）。

## 5. 15 ロケールのプロモーションテキスト

- **訳**: 役 X が `source-ja/promo.txt`（§2 の S-ア）から 11 のフォルダの `promo.txt` を書いた（2026-12-02。en-US も今回は X が書いた。README の分け方では A の欄）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し（`locales.json` の `copyOf`。フォルダは無い）。es-ES は es-MX と 1 字も同じ（中南米だけの語もスペインだけの語も無い。今の promo も同じ字）。pt-PT は pt-BR と「embaixo」→「em baixo」だけが違う。
- **元を見ない逆翻訳**: 役 R が、日本語の元・この文書・GLOSSARY・アプリの字を開かずに訳し戻した。11 の `docs/i18n/back/store-<ロケール>.md` の最後の節「プロモーション用テキストの新しい文（2026-12-02）」、id は `promo.1202.<ロケール>.<1〜4>`（1 文ずつ）。前の文の行（`promo.1`）は記録として残した。R が読んだもの・先に目に入ったものと、11 のロケールをまたぐ気づき 10 個は `store-en-US.md` の節にだけある。
- **判定**: 確かめの役 C（この節を書いた Claude）。(1) 意味: 逆翻訳と訳の字を S-ア の 4 つの文と照らした。(2) 語: アプリの字（`tools/l10n/translations/<言語>.json` の `toast.growthCap`・`toast.pinchHint`・`header.zoomReset.spoken`）と GLOSSARY §1・§2・§7 と照らした。(3) 事実: §3 の 1・2・4・6・7・9 の path:line を開いて照らした（日 `DayLayoutEngine.swift:192-195`、週 `WeekLayoutEngine.swift:237-239` と `freeMemo: true` の 2 か所 `SpanSession.swift:797`・`CalendarRootScreen.swift:2013`、月 `MonthLayoutEngine.swift:26-27`・`MonthPaper.swift:65`、6,000 lu `PaperGrowth.swift:32-35`・`PaperSpec.swift:34`、拡大の下限と上限 `InkCanvasView.swift:1234-1235`・`ZoomPolicy.swift:142-143`、iCloud `CloudKitDatabase.swift:4`・`:46`、予定 `EventKitService.swift:2`）。(4) 決まり: 価格・通貨・「無料」の語・「4 か月分」の語・感嘆符・比べる言い方・限りの無いことを言う語が無いことを、機械で照らした（どれも 0）。
- **結果: 11 とも ○（× 0・△ 0）。指摘は nit 9（下の §5.1）。訳の字は 1 字も替えていない**（直しは 0。だから R の 2 回目は要らない）。**母語の人の確認ではありません。**

字数は L-9 の数え方（末尾の改行 1 つを除く。UTF-16 の数も同じ）、バイトは `wc -c`（末尾の改行を含む）。機械で数えた。

| ロケール | 今の字数 | 新しい字 | 字数 | バイト | 逆翻訳（R、元を見ない） | 判定 |
| --- | ---: | --- | ---: | ---: | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | 164 | Write by hand right over your calendar events. Day, week and month pages each have a large notes area at the bottom. Zoom in and out with two fingers. Syncs with iCloud. | 169 | 170 | あなたのカレンダーの予定の上に、じかに手で書いてください。日・週・月のページには、それぞれいちばん下に大きなメモの領域（notes area）があります。2 本の指で、拡大と縮小をしてください。iCloud と同期します。 | ○（4 つの中身がそろう。「each」で 3 種のページのどれにもある。notes area は `toast.growthCap` の語） |
| zh-Hans | 65 | 直接在日历的日程上手写。日、周、月页面的下方都有宽敞的备忘栏。双指即可放大或缩小。通过 iCloud 同步。 | 54 | 147 | カレンダー（日历）の予定（日程）の上に、直接手書きします。日・週・月のページの下のほうには、どれにも広々としたメモ欄（备忘栏）があります。2 本の指だけで、拡大または縮小できます。iCloud を通じて同期します。 | ○（nit N6・N7） |
| zh-Hant | 66 | 直接在行事曆的行程上手寫。日、週、月頁面的下方都有寬敞的備忘欄。兩指即可放大或縮小。透過 iCloud 同步。 | 55 | 150 | カレンダー（行事曆）の予定（行程）の上に、直接手書きします。日・週・月のページの下のほうには、どれにも広々としたメモ欄（備忘欄）があります。2 本の指だけで、拡大または縮小できます。iCloud を通して同期します。 | ○（nit N6・N7） |
| ko | 94 | 캘린더의 일정 위에 바로 손글씨를 쓸 수 있어요. 일, 주, 월 페이지 아래쪽에는 넓은 메모 칸이 있어요. 두 손가락으로 확대·축소할 수 있어요. iCloud로 동기화. | 94 | 212 | カレンダーの予定の上に、そのまま手書きの字を書けます。日・週・月のページの下側には、広いメモ欄（메모 칸）があります。2 本の指で拡大・縮小できます。iCloud で同期。 | ○（nit N7・N8） |
| fr-FR（fr-CA も） | 169 | Écrivez à la main sur les évènements de votre calendrier. Grande zone de notes en bas des pages jour, semaine et mois. Zoomez et dézoomez à deux doigts. Synchro iCloud. | 168 | 175 | あなたのカレンダーの予定（évènements）の上に、手で書いてください。日・週・月のページの下の部分に、大きなメモの区域（zone de notes）。2 本の指で、ズームイン・ズームアウトしてください。iCloud 同期。 | ○（nit N2・N3。zoomer／dézoomer は `toast.pinchHint` の語） |
| de-DE | 165 | Schreiben Sie von Hand auf die Termine im Kalender. Tages-, Wochen- und Monatsseiten haben unten einen großen Notizbereich. Mit zwei Fingern zoomen. Sync über iCloud. | 166 | 169 | カレンダーの中の予定（Termine）の上に、手で書いてください。日・週・月のページには、下に大きなメモ領域（Notizbereich）があります。2 本の指でズーム（する）。iCloud 経由で同期。 | ○（nit N1・N2） |
| it | 169 | Scriva a mano sugli eventi del calendario. Le pagine di giorno, settimana e mese hanno un’ampia area delle note in basso. Zoom con due dita. Sincronizzazione iCloud. | 165 | 168 | カレンダーの予定（eventi）の上に、手で書いてください。日・週・月のページには、下に広いメモのエリア（area delle note）があります。2 本の指でズーム。iCloud 同期。 | ○（nit N1・N2・N3・N9） |
| pt-BR | 162 | Escreva à mão sobre os eventos do calendário. Páginas de dia, semana e mês com uma grande área de notas embaixo. Amplie e reduza com dois dedos. Sincroniza com o iCloud. | 169 | 176 | カレンダーの予定の上に、手で書いてください。下に大きなメモのエリア（área de notas）がある、日・週・月のページ。2 本の指で、拡大と縮小をしてください。iCloud と同期します。 | ○（nit N2・N3・N4） |
| pt-PT | 161 | Escreva à mão sobre os eventos do calendário. Páginas de dia, semana e mês com uma grande área de notas em baixo. Amplie e reduza com dois dedos. Sincroniza com o iCloud. | 170 | 177 | （pt-BR と同じ。字の違いは「em baixo」だけ） | ○（nit N2・N3・N4・N5。上限ちょうど） |
| es-MX | 166 | Escriba a mano sobre los eventos de su calendario. Páginas de día, semana y mes con una gran zona de notas abajo. Amplíe y reduzca con dos dedos. Sincroniza con iCloud. | 168 | 172 | あなた（usted）のカレンダーの予定の上に、手で書いてください。下に大きなメモのゾーン（zona de notas）がある、日・週・月のページ。2 本の指で、拡大と縮小をしてください。iCloud と同期します。 | ○（nit N2・N3・N4） |
| es-ES | 166 | （es-MX と 1 字も同じ） | 168 | 172 | （es-MX と同じ） | ○（nit N2・N3・N4） |

- **S-ア の 4 つの中身**（予定の上に手書き／日・週・月の下の広いメモ欄／2 本の指で拡大・縮小／iCloud の同期）は、11 の訳のどれにも、同じ順で入っている（逆翻訳で確かめた）。
- **語**: メモ欄は 9 言語とも `toast.growthCap` の語（notes area・备忘栏・備忘欄・메모 칸・zone de notes・Notizbereich・area delle note・área de notas・zona de notas）。拡大・縮小は en・zh・ko・fr・es・pt が `toast.pinchHint` の動詞（zoom in／out・放大／缩小・縮小・확대·축소・zoomer／dézoomer・ampliar／reducir・ampliar／reduzir）。de・it は zoom の語（N1）。見出しの「自由メモ」（Free Notes など）は引いていない（GLOSSARY §7、§2.1 の「ja との違い」）。敬語は GLOSSARY §1 のとおり（fr vous・de Sie・es usted・it Lei・pt-BR você・ko 해요체）。
- **事実**: 11 の訳の言い分は 4 つとも 1.4.4 のコードで正しい（上の「判定」の (3)）。年のページは書いていない（年にはメモ欄が無い）。「どこまでも」「書くと伸びる」にあたる語は無い。1.5 の機能は無い。

### 5.1 指摘（nit 9。どれも訳の字は替えていない）

| # | 所 | 中身 | 扱い |
| --- | --- | --- | --- |
| N1 | de-DE・it の 3 文目 | 「Mit zwei Fingern zoomen.」「Zoom con due dita.」は zoom の語だけで、縮小を言う語が無い。逆翻訳は「2 本の指でズーム」で、本人の言葉「拡大、縮小」の片方だけに読まれるおそれがある（R の気づき 3） | **替えない**。§2.3 で A が「字が足りない言語は「2 本の指でズーム」の名詞の形でよい（fr・de の zoom は GLOSSARY §5 の語）」と決めている。de の zoomen は拡大にも縮小にも使う動詞（アプリの de の `onboarding.pen.text` も「zoomen (zwei Finger)」）。両方を書く形は入らない（試した字: de「…Mit zwei Fingern vergrößern und verkleinern…」175 字・「…hinein- und herauszoomen…」173 字、it「Ingrandisca e rimpicciolisca con due dita」184 字・「Zoom avanti e indietro con due dita」178 字。どれも 2 文目を短くした上で）。**de だけは、ほかの 3 文も替える形なら入る**（168 字・170 バイト）: 「Schreiben Sie von Hand auf Ihre Kalendertermine. Großer Notizbereich unten auf Tages-, Wochen- und Monatsseiten. Mit zwei Fingern hinein- und herauszoomen. iCloud-Sync.」（Kalendertermine はアプリの de の `NSCalendarsFullAccessUsageDescription` の語。「Sync über iCloud」は「iCloud-Sync」になる）。採るかはリード（§5.2）。採るなら R の 2 回目が要る |
| N2 | fr-FR・de-DE・it・pt・es の 1 文目 | 元の「そのまま」（directement・direkt など）が無い（R の気づき 4）。de は今の promo の「direkt」が消えた | **替えない**。字数のため（de は +7 字で 173）。「sur・auf・sugli・sobre」で予定の上に書くことは言えている。fr・it・es・pt は今の promo（1.2 から本人の確認を通った字）にも無い |
| N3 | fr-FR・it・pt・es の 1 文目 | 「sur・sugli・sobre」は「予定について書く」とも読める（R の気づき 5） | **替えない**。「à la main・a mano・à mão」と並ぶので上に書くと読むのが自然（R も同じ）。1.2 からの今の promo と同じ形。pt・es の「por cima dos／encima de los」は +3〜4 字で pt-BR・pt-PT・es は入らない |
| N4 | pt-BR・pt-PT・es の 2 文目 | 「embaixo／em baixo／abajo」は「下に」だけで、ページの中の下か外かがはっきりしない（R の気づき 6） | **替えない**。元の「下に」と同じ幅の語。GLOSSARY §7 の「na parte de baixo」「de abajo」は字数のため外した（X の報告の 3） |
| N5 | pt-PT | 170 字ちょうどで残り 0 字 | **替えない**。L-9 は ok。Connect は NFC の字で数えると見られる（1.2 で入れた fr-FR の promo（HEAD の字）は NFC で 169 字・NFD で 174 字で、受け付けられた。Connect では確かめていない）。もし拒まれたら「com uma grande área」→「com grande área」（166 字・173 バイト。逆翻訳は同じ）に替える |
| N6 | zh-Hans・zh-Hant の 2 文目 | 「宽敞／寬敞」は部屋や場所の広さに使う語で、欄に使うのは少し比喩的（意味は通る。R も「広々とした」と読んだ） | **替えない** |
| N7 | zh-Hans・zh-Hant・ko（R の逆翻訳） | R は役への指示の文で本人の言葉（23:00 の下の自由メモ）とリードの決めを、README の grep でアプリの語「メモ欄・自由メモ」を先に知っていた（`store-en-US.md` に R が書いている）。「メモ欄」と訳し戻した所は、元を見ない逆翻訳として弱い | **替えない**。判定は訳の字そのもの（备忘栏・備忘欄・메모 칸 は `toast.growthCap` の字と同じ）で ○。やり直しは要らない |
| N8 | ko の 1 文目 | 「손글씨」は「手書きの字」の意味が強く、絵や線を含みにくい（R の気づき 10） | **替えない**。GLOSSARY §2 の「手書き」の ko の語で、アプリも同じ語 |
| N9 | it の 2 文目 | 「area delle note」は少し硬い（R の気づき 8） | **替えない**。アプリの `toast.growthCap`（「L’area delle note finisce qui」）の語 |

### 5.2 リードが決める物

1. **リードの決定 1 のうち、15 ロケールの字に無い物**: ボタン 1 つで画面の幅に合う大きさに戻すこと・iCloud の同期が iPad と iPhone の間であること・14 日間無料（「入るなら」）・Apple Pencil と指。S-ア が外した（§2.1 の理由）ので、11 の訳のどれにも無い（R の気づき 2 も同じ）。ラテン文字の言語は入らない（en-US にボタンの一言「; one button resets it」を足すだけで 191 字）。漢字とハングルの 3 つは S-ウ なら入る（下の §5.3）。
2. N1 の de を 168 字の形にするか（既定は替えない）。
3. 判定を [REVIEW.md](../i18n/REVIEW.md) の新しい節に写すか（この節に置いた。REVIEW.md は書いていない）。

### 5.3 S-ウ を zh・ko に使うときの字（X の字。ファイルには入れていない。R の逆翻訳はまだ）

§2.2 の S-ウ（Apple Pencil・ボタン・14 日間無料を足した 2 つ目の元）から X が書いた字。ボタンの動詞は読み上げ `header.zoomReset.spoken`（重置缩放・重置縮放・확대·축소 재설정）、タップの語は zh-Hans 轻点・zh-Hant 點一下。採るときは、`source-ja` に 2 つ目の元を置き（§6）、R に元を見ずに訳し戻してもらう。

| ロケール | 字数 | バイト | 字 |
| --- | ---: | ---: | --- |
| zh-Hans | 97 | 240 | 用 Apple Pencil 或手指，直接在日历的日程上手写。日、周、月页面的下方都有宽敞的备忘栏。双指即可放大或缩小，轻点一个按钮即可重置缩放。通过 iCloud 同步。可免费试用 14 天。 |
| zh-Hant | 97 | 240 | 用 Apple Pencil 或手指，直接在行事曆的行程上手寫。日、週、月頁面的下方都有寬敞的備忘欄。兩指即可放大或縮小，點一下按鈕即可重置縮放。透過 iCloud 同步。可免費試用 14 天。 |
| ko | 162 | 355 | Apple Pencil이나 손가락으로 캘린더의 일정 위에 바로 손글씨를 쓸 수 있어요. 일, 주, 월 페이지 아래쪽에는 넓은 메모 칸이 있어요. 두 손가락으로 확대·축소할 수 있고, 버튼 하나로 확대·축소를 재설정할 수 있어요. iCloud로 동기화. 14일 동안 무료로 체험할 수 있어요. |

## 6. 答えが違うときに替わる字

| 答え | 替わる字 |
| --- | --- |
| ja で案 イ か ウ を選ぶ | `ja/promo.txt` だけ（§1.2 の字）。15 ロケールは替わらない |
| 「24 時の下」にそろえる | `ja/promo.txt` の「時間の欄の下に」→「24 時の下に」（同じ 7 字なので、案 ア 168 字・案 ウ 165 字のまま）。案 イ は「時間の欄の下に、その 2 倍以上ある」→「24 時の下に、時間の欄の 2 倍以上の」に組み直す（170 字。「ある」のままだと 171 字で入らない）。説明の下書きの「24 時間の欄の下」も「24 時の下」に |
| 元で S-イ を選ぶ | `source-ja/promo.txt` を §2.2 の S-イ に。it・es・pt-BR は X が字を詰める（A の試しで 172〜174 字） |
| zh・ko だけ S-ウ を使う | `source-ja` に 2 つ目の元のファイルを置き、zh-Hans・zh-Hant・ko はそこから訳す。README の「何がどこにあるか」に 1 行足す |
| 説明の「2 倍以上の長さ」を外す | `source-ja/description-1.5-draft.txt` の括弧「（時間の欄の 2 倍以上の長さ）」を消す（−16 字） |

## 7. 確かめたことと、まだのこと

**機械で照らしたこと（A、2026-12-02）**:

- 字数とバイト: `ja/promo.txt` 168 字・409 バイト、`source-ja/promo.txt` 75 字・208 バイト、案 イ 168 字・案 ウ 165 字、S-イ 78 字、S-ウ 124 字、説明の下書き 1,761 字・4,266 バイト。どれも L-9 の数え方（ファイルの末尾の改行 1 つを除く）。
- `python3 -I tools/l10n/lint.py --only L-9`: 「L-9: ok: 12 locales, the URLs on the English side」。`python3 -I tools/l10n/lint.py`（L-1〜L-14）も ok（L-12 は前からのアプリの字の幅の警告だけ）。`source-ja` は L-9 の表に無いので、`source-ja/promo.txt` の 170 字と説明の 4,000 字は手で数えた（上の数）。
- 説明の下書きの「1 字も替えていない行」（§4.2）は、今の ja の説明（M6 §4.5 の字に 1.2 の 1 行の替えを機械で当てた字）と行ごとに同じ。
- §3 の path:line は、この枝（ab07342、コードは 1.4.4）で開いて読んだ。

**まだのこと**:

- リードが選ぶ: ja の案（§1.2）、元の中身（§2.2）、「時間の欄の下」か「24 時の下」か（§1.3）、説明の「2 倍以上の長さ」（§4.2）。
- ~~役 X の 11 のフォルダの訳、役 R の元を見ない逆翻訳、判定（§5）。~~ 済み（2026-12-02。11 とも ○、訳の直しは 0。§5）。残りは §5.2 の 3 つ（リードが決める）。
- 本人の確認ページ（16 ロケールの逆翻訳の表）と「この内容で入れてよい」。入れるのは 1.4.4 の公開の後に、公開中の版の 16 ロケールの欄。入れた後に読み戻し、`docs/store/*/promo.txt` と同じ字かを確かめる。
- **README の 1 行**: `docs/store/README.md` の `ja/` の行は「`promo.txt` は Connect の今の値の写し（変えない）」と書いている。この枝の `ja/promo.txt` は、入れる前の案の字で、今の Connect とは違う。新しい字を Connect に入れるまでは、この枝の `docs/store/*/promo.txt` を、版を出す道具が照らす commit（1.4.4 の承認の commit。1.4.3 の決め方は [R1_4_3.md](../R1_4_3.md) の 619 行）に入れない。入れた日に README の行を直す（リード）。
- 説明の下書きの【1.5 で足す】の行と、1.5 の確認ページ。
