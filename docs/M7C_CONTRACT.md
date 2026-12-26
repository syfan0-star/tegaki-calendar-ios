# M7c 実装契約（1.3「横につなげる B-1」: 土台 ＋ 週・日、段 0、週の下のメモ）

> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§11.3 の確かめ表は、TestFlight のビルドが届いたときに Claude が番号を書いて改めて渡します（今は開かなくて大丈夫です）。§1〜§10 と §12 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.3 の作業はこの文書に従います。設計の元は [B_DESIGN.md](B_DESIGN.md)（2026-11-01 の第 2 版）ですが、**食い違う所はこの文書が優先**です（版の番号・行番号・その後に入った変更を、ここで今に合わせました。§1.2）。結果は [M7C.md](M7C.md) に書きます（この文書の §18 は契約の版の記録だけ）。

---

## 0. まとめ（本人向け）

### 0.1 1.3 でできるようになること

- **週と日のページが、前後のページと横につながります。** 指で横にすべらせると、となりの週（日）が続いて出てきます。
- **境目をまたいで、そのまま Apple Pencil で書けます。** たとえば日曜の夜から月曜の朝へ、1 本の線で書けます。時刻は今までどおり上から下なので、夜中をまたぐ線は斜めになります。
- 日のページの 24 時の下の「自由メモ」は、となりの日と横に 1 本の帯になります。
- **週のページにも、24 時の下に「自由メモ」が付きます。** これは 1.3 の最後に作る部品です。横につなげる本体が 1 月 15 日までにできていなければ、メモは 1.3 に入れず、後の小さな版に回します。
- iPhone（「指でも書く」がオン）では、横に動かすのは 2 本指です。
- 指ではじくと、となりのページでぴたりと止まります。ゆっくり動かせば、好きな所で止まります。
- ◀ ▶ は今までどおり 1 ページずつ動きます。「今日」も今までどおりです（iPhone を横にして一番縮めたときだけ、今日のページで押すと、今の時刻が見えていなければ今の時刻の 1 時間前あたりまで上下に動きます。§0.6）。
- Apple Pencil で書いている間と、離してから 0.5 秒は、手のひらが触れても紙が横に動かないようにします。
- 設定に新しい欄「ページ」ができます。「前後のページを横につなげる」でオンとオフを選べます（ふだんはオン）。オフにすると、今と同じ 1 ページずつに戻ります。
- 更新して初めて週（日）を開いたとき、使い方の小さな札が 8 秒だけ出ます。

### 0.2 変わらないこと

- **月と年のページは、1.3 では今のまま**（1 ページずつ）です。月は 1.7、年は 1.8 で横につなげます。
- 書いた線の保存の形・iCloud の記録の形・書き出しの形は変えません。またいで書いた線は、線の真ん中があるページに 1 本で保存します。
- **今までに書いた手書きは 1 本も動きません。**
- 今の画面の日本語の文は変えません（新しい文が足されるだけです）。
- データは集めません。広告もありません。値段も同じです。

### 0.3 古い版の端末と Web 版

- 古い版（1.2.3 まで）の端末では、またいだ線は、保存された側のページにだけ出ます。**消えてはいません。**
- 古い版でその線を消すと、新しい版でも消えます（正しい動きです）。
- 週の自由メモは、古い版では見えません（消えてはいません）。
- 古い版の iPad で、はみ出した部分が紙の横の余白に見えるか、紙の端で切れるかは、まだ確かめていません【未確認】。1 月の確かめ（古い版のままの iPad Pro 13、§11.3 の 18）で確かめてから、新機能の文に書きます。
- Web 版は変えません。
- ですから、**iPad と iPhone の両方を 1.3 にしてください**（新機能の文にも書きます）。

### 0.4 段取りと目安の日

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 11/11 | この契約 | このまとめを読む（返事は要りません） |
| 11/12〜11/19 | 見えない土台の部品と、段 0（手書きを壊さない約束とその確かめ） | なし |
| 11/16〜11/20 | Apple の年齢区分の新しい 2 問に、版を出さずに答えられるか試す（§9） | 試せないときだけ、App Store Connect の画面で 1 回操作をお願いすることがあります（§0.5） |
| 11/20 まで | 試作を入れない端末の準備（§4.6 の手順 0） | iPad Pro 13 と iPad mini で、TestFlight の自動アップデートをオフにする |
| 11/20 ごろ | 見本の画像（1 枚の確認ページ） | 見て、気になる所があれば教えてください |
| 11/21 ごろ | 試作版を TestFlight に出す（設定 › 情報 の一番下の「横につなげる試作」） | 11/21〜11/23 の連休のどこかで、手順のとおりに触ってください（手順は試作と一緒に送ります） |
| 11/27〜12 月 | 本体を作る（試作が届いた後の最初の土日の、次の水曜までに感想が無ければ、おすすめのまま進めます。11/21 に届けば 11/25） | なし |
| 11/27 | 年齢区分の 2 問に、版を出さずに答えられなかったときだけ: 小さな版 1.2.4 を作るかを決める（§9.1） | 知らせるだけ |
| 12/9 | 12 月に出すか、1 月に出すかを決めて知らせる | 知らせるだけ |
| 1/15 | 週のメモを 1.3 に入れるかの関門 | 知らせるだけ |
| 1 月下旬（早ければ 12 月中旬） | TestFlight 1.3 → 確かめ表 | 確かめ表（§11.3） |
| その後 | 提出 → 公開 → まとめる | §0.5 の言葉 |
| 2/15 | ここまでに出せなければ、iPhone Duo の版を先に出す | 知らせるだけ |

- 12 月中旬に出すのは、12/9 までに本体が全部の自動の確かめ（CI）を通ったときだけです。年末年始（12/19〜1/4）は Apple の審査が遅れることがあるので【未確認】、その間は審査に出しません。
- 年齢区分の 2 問がそれまでに片づいていなくて、12/9 に「12 月に出す」と決めたのに 12/16 までに出せなかったときは、すぐ小さな版 1.2.4 を作って 12/18 までに出します。間に合わなければ 1/5〜1/8 に出します（期限は 1/12）。
- Claude の 1 週間の使える量が 95% に届いたら、その週の作業は止まります。止まっても間に合うように、1/15 と 2/15 の関門の前には 1 週以上の余裕を置いています。年齢区分の 2 問は、11 月のうちに片づける段取りにしました（§9.1）。

### 0.5 本人にお願いすること（言葉と操作の一覧。ほかの節はここを指します）

- **見るだけ（答えが無くても進めます）**: 見本の画像（11/20 ごろ）、試作版（11/21 ごろ、§4.6 の手順）。
- **11/20 まで**: iPad Pro 13 と iPad mini で、TestFlight の自動アップデートをオフにする（§4.6 の手順 0）。
- **年齢区分の 2 問（§9.1）**: Claude の手順で答えられなかったときだけ、App Store Connect の画面で 1 回操作をして「押した」と返事（11 月か、提出のとき）。
- **取り寄せの了承**: 中国の 2027 年の祝日のデータを入れるために外からデータを取り寄せるとき、そのときに聞きます（§9.3）。
- **確認ページ 1 回**: 新しい文・App Store の文と写真・サポートページ（日本語・英語の全文）を 1 つのページで見せます。「**この内容で入れてよい**」の言葉をください。サポートページの「はい」もこれに含めます（公開の日に改めて聞きません）。
- **TestFlight 1.3 の確かめ表**（§11.3）。**ここは本人の端末でしか確かめられません。**
- **言葉**: 「**1.3 を審査に提出して良い**」「**1.3 を公開して良い**」「**まとめて良い**」（1.3 を本流にまとめること）。公開の言葉は前もってもらっても構いません（1.2.3 と同じ）。
- **小さな版 1.2.4 を作るときだけ**（§9.1）: TestFlight で 1.2.4 の版の番号を見る（コードを変えないとき）、「**1.2.4 を審査に提出して良い**」「**1.2.4 を公開して良い**」「**まとめて良い**」。米国の年齢の法律の直しを 1.2.4 に入れるときは、1.2.4 用の確かめ表も加わります（§9.2）。

### 0.6 「全部おすすめで」（11/7）で決めたこと

- はじいたとき: となりのページで止まる（P-B5 ア）。
- iPhone を横にして一番縮めたとき: 11/18 の試作の感想で「上限あり」（P-B6 イ）にしました。横に並ぶのは週 3 ページ・日 5 ページまでで、約 2 倍の大きさになり、24 時間の半分ほどが入り、残りは上下に動かして見ます。今日のページは、今の時刻の 1 時間前あたりが上に来るように開きます（ほかの日は 0 時が上）。iPad と iPhone の縦は変わりません。
- 一覧よりさらに縮めない（P-B10 ア）。月の並べ方（P-B3）は月の版（1.7）の見本で見てもらいます。
- 週のメモの形: 罫線だけの白紙（見本の画像で最終確認）。
- App Store の写真の先頭に、週の境目をまたいで書いた見本を 1 枚足します（16 の言語すべて）。
- App Store の「主な言語」を日本語から英語に替えます。日本では今までどおり日本語で出る見込みです（Apple の決まりによる見込み【未確認】。公開の後に日本の App Store の表示で確かめます）。訳の無い国（オランダ・スウェーデンなど）では、日本語ではなく英語が出る見込みです【未確認】。ただし EU ではまだ売っていないので、オランダ・スウェーデンは売り始めた後の話です。もし日本で英語が出てしまったら、次の版で日本語に戻し、それまでの期間をお知らせします（§8.6）。
- 「B-1 を作り始める前に見本と試作を見る」というお答えは、画面に出る部分に当てはめました。画面に出ない部品のうち、土台の計算は 11/12 から、台帳は試作を出した後から先に作ります（§15 の 4）。試作のふつうの画面は、今の版のままです。困るときは言ってください。
- そのほかの細かい決めごとは §15 にまとめました。見本や試作を見て「違う」と思ったら、いつでも変えられます。

### 0.7 本人でないと決められないこと

- 今、決めてほしいことはありません。
- 本人の言葉と操作が要る所は、§0.5 の一覧がすべてです。

### 0.8 今の版（1.2.3）で見つかった穴

コードを読んで見つけました。実際に起きたかは【未確認】です（知らせはありません）。どれも 1.3 で直します（早くて 12 月中旬、ふつうは 2 月初め）。

- **H1**: ほかの端末で「手書きを全て消す」をしたとき、この端末に残っていた手書きが、次の保存で iCloud に戻ってしまうことがありえます。
- **H2**: iCloud のアカウントが替わったときに「消して始める」を選ぶと、その数秒の間に、前のアカウントのページが新しいアカウントへ送られることがありえます。
- **H3**: 「全て消す」「消して始める」の後も ↶（取り消し）が残っていて、押すと消した線が戻って送られることがありえます。

小さな版 1.2.4（§9.1）では直しません。1.2.4 は「コードを変えない軽い版」にして、審査と確かめを軽くするためです。また、この 3 つは横につなげる仕組みと同じ所なので、一緒に確かめます。**早く直したいときは言ってください。**

---

## 1. 土台・決定・範囲

### 1.1 土台のコード

- ブランチ `r13`。main の **43fe366**（2026-11-10、公開中の 1.2.3 ＝ ビルド 23 を main にまとめた commit）から切り、db816ba（`docs/B_DESIGN.md` を中身そのままで入れた）と a663781（1.2.3 の記録）を足した。`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 43fe366 と 1 バイトも違わない。
- **コードの行番号は 43fe366 のもの。** `docs/B_DESIGN.md` の行番号はこのリポジトリの写しのもの（先頭に 3 行の注があるので、元の控えより 3 行下。2 行目の空行を、この文書を指す 1 行に置き換えたので行数は変わらない）。B_DESIGN の **中で** 引いているコードの行は m7a ffb645e のもので、今の行は §1.2 の表で読み替える。
- `docs/M7_PLAN.md` はこの文書と同じ commit で書き直した（B_DESIGN §13 の差し替え）。M7_PLAN を行番号で引くときは、書き直す前の a663781 の行で、節の名前を添える。
- 版は `MARKETING_VERSION "1.3"`（今は `project.yml:23` で "1.2.3"）。配る先は iOS 17.0 のまま（`project.yml:8, :21`）。
- この Mac には Xcode もシミュレータも無い。TegakiKit は `swift build` と KitChecks、アプリは `tools/typecheck/typecheck.sh`（Mac Catalyst での型の確かめ）まで。PencilKit・キャンバス・画面の確かめは GitHub Actions の CI だけ（M7B.md:1426）。

### 1.2 読み替えの表（B_DESIGN と古い計画 → 今）

**版の番号**（本人の答え 2026-11-01 と 2026-11-07。M7_PLAN §5 の「本人の答え（2026-11-07）」に「§4 の表と食い違う所はこちらが優先」とある）

| B_DESIGN の書き方 | M7_PLAN 第 3 版・M7B 0-27 の書き方 | 今（この文書） |
| --- | --- | --- |
| B-1 土台＋週・日 = 1.5 | 1.3 | **1.3** |
| B-2 年 = 1.6 | 1.7 | **1.8** |
| B-3 月 = 1.7 | 1.6 | **1.7** |
| 指で予定 1.3・1.3.1 | 1.5・1.5.1 | 1.5・1.5.1 |
| Duo と Xcode 27 = 1.4 | 1.4 | 1.4（2/15 の決まりで 1.3 と入れ替わりうる、§12.4） |
| 重点欄 = 1.8 | 1.8 | **1.9** |
| 書ける終日欄（`wb-`/`db-`）= 1.9 | 1.9 | **1.10** |
| — | — | 1.4.1 ペンの色・メモ欄の紙、1.6 写真と文字の札 |
| 「1.1 のままの道」 | 「1.2 のままの道」（M7B_CONTRACT.md:1093） | **「1.2.3 のままの道」**（この文書では「1 ページの道」） |
| 見本の画像と試作版は「1.4 の頃」「1.4 から分けたブランチ」「2027 年 3 月」（B_DESIGN.md:567, :587, :593） | 1.2 の後・B-1 を作り始める前 | 同じ。**`r13` の中で、`SPAN_PROTOTYPE` の条件つき**（D12） |
| 古い道を消すかは「1.8 の契約」（:145） | — | 月・年がそろった後（1.8 の後）の版の契約 |
| 「1.3 の `isDraggingEvent`」（:148） | — | 1.5（今のコードに予定のドラッグは無い） |

- この作業の指示の文にある「月 1.6・年 1.7」は 11/7 より前の番号なので使わない（§15 の 1）。

**コードの行**（ffb645e → 43fe366。主な所だけ。B_DESIGN 付録 A のほかの行も同じ考えで読み替える）

| B_DESIGN の行（ffb645e） | 今（43fe366） |
| --- | --- |
| `CalendarRootScreen` `.id(pageId)` :842 | `.id(canvasIdentity)` :1028。`canvasIdentity = "\(pageId)\|\(weekStart.rawValue)"` :473（1.2 から週の始まりを含む） |
| `pageBinding` :959-969（門 :963） | :1145-1162（門 :1149）。1.2.1 の評価の印 :1156-1160 |
| `sync.onRemoteUpdate = { applyRemote($0) }` :996 | :1190（代入はアプリでここ 1 か所） |
| 裏へ回る・非アクティブの保存 :1028-1031 | `scenePhaseChanged` :1245-1262（saveNow :1248、`applicationDidEnterBackground` :1253） |
| `show(kind:focus:)` :1091-1127 | :1325-1377（訪問の印 :1328-1331、saveNow :1334、`sync.load` :1361、`pageOpened` :1364、`BandMigration` :1368、`model.load` :1375、`noticeHiddenInk` :1377） |
| `move(by:)` :1129、`goToday` :1133 | :1382-1387、:1392-1397（`remember` :1400-1406） |
| `applyRemote` :1191-1202（門 :1192） | :1581-1592（門 :1582） |
| `eraseAllInk` :1476 | :1869-1889 |
| `openExport` :1618 | :2019-2020（`runExport` :2032-2068、PDF に渡す :2048） |
| アカウントの「残す」:1722 | `chooseAccount` :2130-2142、`reloadShownPage` :2147-2160 |
| `scheduleSave`/`saveNow` :1917-1938 | :2520-2527 / :2531-2541 |
| `newEventPlan` :1330 | :1722-1727 |
| ページの状態 :131-206 | `page` :154、`paper` :156、`capNoticedPageId` :188、`inkChangedThisVisit` :211、`lastInkChangeAt` :213、`selection` :247、`saveTask`/`pageDirty` :272-273、`viewport` :281 |
| `InkCanvasView` :499/:503 | :626 `alwaysBounceHorizontal = false` / :630 `isDirectionalLockEnabled = true` |
| `detach` :541-550 | :758-778 |
| pageId の門 :590、別 id で作り直す :599-610 | :588-590 と :836、:845-857 |
| `PageSignature` :274-286 | :305-317 |
| `requestApply` :693-696 | :948-951（`isUsingTool`/`isSettling` :408-409） |
| 軽い道 :737-768 | `applyPending` :953-1070（tailOnly :992-993、軽い道 :998-1016） |
| `publishPage` :1181-1189、`deliver` :1201-1209 | :1478-1486、:1498-1508 |
| 描き変わりの門・PencilKit の ↶ 止め :1415-1418 | `applyCanvasDrawing` :1889-1958（門 :1890、↶ 止め :1895） |
| ⑦ `isTail` :1473、`budgetCount` :1453/:1514 | :1952、:1926/:1994 |
| `screenNewStrokes` :1499-1535（drop :1506） | :1979-2017（drop :1986） |
| scroll の delegate :1547-1600 | :2033-2120（DidScroll・DidZoom・WillBeginZooming・DidEndZooming・viewForZooming だけ） |
| 投げなわの候補 :1642-1656、`overlay.pageSize` :531/:749/:764 | :2129-2147、:664/:1006/:1021 |
| `InkLedger.needsMoreRoom` :345-347 | :346-349（このファイルは ffb645e から注記 1 行だけ違う） |
| `SyncEngine` `onRemoteUpdate` :68、`workEpoch` :93、save :136-158、`pageOpened` :160-175、記録の削除 :605-617、`mergeRemote` :625、push :690-727 | :72、:102、:161-182、:185-203（G2 の門 :196）、:759-772、:779-806、:848-913 |
| `PaperGrowth` drop :66-77、tail :81-110 | :77-89、:92-121（`tailHeight = max(6000, b+50)` :23-34） |
| `growsWithInk` 日 :100-102・週 :96・月 :223・年 :155 | 日 `DayLayoutEngine.swift:106-108`（:100-103 は今は `inkCell`）・週 `WeekLayoutEngine.swift:105-107`・月 `MonthPageLayout.swift:227-229`・年 `YearLayoutEngine.swift:161-163` |
| `ZoomPolicy.overviewSize` :63-71 | :77-85（:63-70 は 1.1.1 の `baseSize`、`bounds` :135-146、`centeringInsets` :180-189） |
| `PDFPageRenderer` isMemo/isExtra :59/:63、render :119-161 | :60/:65、:122-165（clip :150、`InkSnapshot.image` :159） |
| `ScreenshotMode.demoPage` :349、月の見本の id :379/:383/:387 | :473-491、:510/:514/:518 |
| `StickyHeaderView` の `PaperRow` :292-333 | :359-400 |
| `SettingsScreen` の節 :150-155 | :171-184（カレンダー → 週の始まり → 祝日 → 入力 → 同期 → データ → 購入 → 情報） |

**その後の変更で前提が変わった所**

- 1.1.1: 月のメモ欄と日の自由メモは最初から 6,000 lu（`PaperGrowth.swift:23-34`、`DayLayoutEngine.swift:187-189`）。日の紙は 1000 × 8400 lu。B_DESIGN の「隣の長い日の分だけ白紙が続く」（:40, :310）と V2Probe §1 の数字（:160, :883）は 1.1 の 400 lu 刻みの話。今、下の端のそろえが効くのは、線の下端が 5,950 lu を超えたときだけ。台帳の変更 4（前置を外して `needsMoreRoom`）は正しさのために要る。
- 1.1.1: 開く倍率（`baseSize` の fitAll）と下限（`overview` の fitAll）が分かれた（`ZoomPolicy.swift:135-146`）。週と日は同じ大きさなので窓の表（B_DESIGN.md:496-513）は変わらない見込み【推論】。KitChecks で計算し直して固定する（§10.1）。
- 1.1（a535074）: ページが替わった後、絵を作り直すまでは画面と台帳を比べない守り（`resetScroll`、`InkCanvasView.swift:1890, :1733`）。B_DESIGN §2.1 の「門は 3 層」に無い 4 つ目。窓のずらしでもそのまま要る（§3.6）。
- 1.2: 週の始まり（K-11）。`w-` は月曜か日曜。`canvasIdentity` に週の始まり。10 言語（画面の新しい文は全部キーにする、lint L-1〜L-14）。データのコードの凍結（`tools/compat10/DATA_1_1.sha256`）。
- 1.2.1・1.2.2: 評価の依頼と年齢の確かめの印が 1 ページの道に結び付いている（`CalendarRootScreen.swift:901-915, :1156-1160, :1328-1331, :1382-1387, :2389-2447`）。
- 1.2.3: SyncEngine の G1〜G3（アカウントの確かめ）、`enqueue`/`spawn` だけで仕事を足す決まり、同期のテストの 20 回くり返し（R1_2_3.md:73-120, :155-169）。
- Layout は InkModel を import できない（`TegakiKit/Package.swift:38-52`。`CellKey` は Layout の `PaperSpec.swift:132`）。B_DESIGN §2.3 の「`InkModel/SpanName.swift`」と「`Layout/SpanLayout.swift` が前置を外す」はそのままでは組めない（D4 で置き場所を決めた）。
- KitChecks の数は 29,982 件、閾値 29,932（`.github/workflows/build.yml:108-126`）。B_DESIGN §11.1 の「24,446 件」は古い。
- 互換の fixture の置き場は `TegakiKit/Tests/Fixtures/compat11`（16 ファイル）。B_DESIGN §11.2 の「`Tests/Fixtures/compat-span/`」は `TegakiKit/Tests/Fixtures/compat-span/` と読む。本物の古い版は、今の CI では 1.0（a21e469）と <1.1.1>（9cbc3c9）。
- 0-38（英語の規約のページ）は 1.2.1 で済んだ（`TegakiKit/Sources/Access/LegalLinks.swift:10`、R1_2_1.md:17, :245-261）。M7_PLAN の 1.3 の注の「0-38」は古い。
- 週の下のメモ（PLAN_WEEK_MEMO.md）で、B_DESIGN の「1 ページの道への変更は 3 つだけ」（:144）と「週はそろえる物が無い」（:297-304）が変わる（§5）。

### 1.3 本人の決定（確定。再検討しない）

- P-9 = **B**（2026-11-01）。「Bでお願いします。これは紙のカレンダーを超える部分です。」（B_DESIGN.md:76）。手書きの安全（K-1〜K-11）は一切ゆるめない。
- P-B11 = ア（月はこの形でよい）、P-B1 = **ウ**（週・日を一番先に）、P-B2 = **月**（B_DESIGN.md:907-913）。
- 段 0 は 1.3 の中。見本の画像と試作版は 1.2 の後、B-1 を作り始める前に本人に見てもらう（B_DESIGN.md:913）。
- 2027-02-15 までに B-1 を提出できなければ、Xcode 27・iPhone Duo の版を先に出す（M7_PLAN §4「順の決まり」）。
- 2026-11-07「全部おすすめで」: 版の番号を 1 つずつ下げる（1.6 写真と文字の札、1.7 月、1.8 年、1.9 重点欄、1.10 書ける終日欄）、週の下のメモは 1.3 の最後の部品（1/15 の決まり）、形は罫線だけの白紙（PLAN_WEEK_MEMO.md:5, :11-12）。1.3 以降の案は全部おすすめ。
- 立てつけの決まり: 途中で許可を取らず、既定で決めて記録し、最後にまとめて報告する。本人の言葉が要るのは、実機の確かめ・提出・公開・main へまとめることだけ。

### 1.4 リードの決定（D1〜D26）

**D1 版の番号は 11/7 のもの。** 1.3 = B-1、1.7 = 月、1.8 = 年。理由: M7_PLAN §5 に「食い違う所はこちらが優先。表の書き直しは 1.3 の契約で」とある。

**D2 新しい道を通るのは「週・日、かつ設定オン」だけ。** 月・年・設定オフは 1.2.3 の 1 ページの道（`.id(canvasIdentity)`・`pageBinding`・単独の `InkLedger`）。理由: 設定オフが本物の安全弁になる（B_DESIGN.md:139-145）。

**D3 1 ページの道に入れる変更は、この 7 つだけ。** (1) 記録の削除（他の端末の「全て消す」）を画面に合わせる（§6.6 の H1）、(2) 保存の入口の `SpanGuard`（1 ページの道では前置名が無いので何もしない）、(3) 設定の「ページ」の節、(4) 週の下のメモ（紙の形だけ。台帳とキャンバスの道は同じ）、(5) 「消して始める」は `await` の前に画面を閉じ、読み直すまで保存を止める（H2）、(6) 「全て消す」「消して始める」の後に ↶ を捨てる（H3）、(7) 1 ページ分の状態（`page`・`pageDirty`・`saveTask`・`capNoticedPageId`）と `applyRemote`・全て消す・消して始める・保存の予約を、`Span/OnePageSession.swift`（役 S。1 枚の `PageSlot` を持つ小さなセッション）へ移す。View はそれを呼ぶだけ。**動きは (1)・(5)・(6) のほか変えない**（テストで動かせるようにするため。今の `CalendarRootScreen` の `private` の関数はテストから呼べず、`CalendarRootScreenTests` は `static` の関数しか呼んでいない）。どれも線を新しく消す道を増やさない（H1 で消える範囲は §6.6 に書いた）。

**D4 新しいファイルの置き場所。** Layout に `SpanPlan`・`SpanLayout`・`SpanAlign`・`SpanName`（`CellKey` と文字列の前置・分割・外す）。InkModel に `SpanGuard`（`InkPage` を確かめる）・`SpanComposer`・`PageDelta`。InkModel の既存の 7 ファイルは 1 バイトも変えない。理由: Layout は InkModel を import できず、InkModel は Layout を使える（`Package.swift:38-52`）。

**D5 `SyncEngine` に足すのは 2 つの口だけ。** `pagesOpened(_:)`（窓のページをまとめて 1 回の取得）と `onRemoteDelete`（記録の削除の知らせ）。今の関数は変えない。1.2.3 の約束（G2・epoch・`enqueue`/`spawn`）を全部守る（§7）。理由: 「空のページでファイルが無い」から画面で見分ける案もあるが、推し量りより明示の口の方が壊れにくい。窓は最大 15 ページ（iPhone 横の日）（P-B6 イの後は iPhone 横の日も 9 ページ。上限の無い iPad では終日帯のレーンが多いと窓が広がり、iPad mini 横の日は帯 80 pt で 11 ページ。S1 のリードの決定 1）で、1 ページずつの取得は費用が大きい。

**D6 隣のページは、B-1 では主スレッドで 1 ページずつ読む。** 焦点のページを先に、隣は近い順に、1 ターンに 1 ページ（`Task.yield` を挟む）。読むのは `sync.load`（写真モードと何もしないエンジンの分かれ道を通る、`SyncEngine.swift:151-154`）。理由: `InkPageStore.load` は読めないファイルを `.bak` に移すので主スレッドの外で使うと順番の危険がある（`InkPageStore.swift:65-78, :113-125`）。P-B9 の答え（いちばん線の多いページ 1016 本、M7B.md:1937）なら 1 ページは軽い。試作版で 1 ページの読み込みが 16 ms を超えたら、外へ出す道（読むだけの道と世代）を 1.3 の中で足す（§4.6）。**主スレッドで読んでも、割り込みは起きる**: 1 ページごとに `Task.yield` を挟むので、その間に main で待っているエンジンの仕事（取得 → `mergeRemote` → `onRemoteUpdate`）が走る。さらに `SyncEngine.save` 自身が、ファイルに画面の知らない線があると同じ呼び出しの中で `onRemoteUpdate` を呼ぶ（`SyncEngine.swift:165-168`）。そこで **`SpanSession` は、`saveAll`・ずらし・先読みの手順の間に届いた `remoteUpdated` と `remoteDeleted` を受け箱（`pendingRemote`）に溜め、手順の終わりに 1 回で当てる**（同じページの更新は `InkPage.merge` でまとめ、削除はその後の更新より前に当てた順を記録で保つ）。テストは §10.2。

**D7 画面の番号（`SpanSession.epoch`、1 ページの道では `OnePageSession.epoch`）はエンジンの `workEpoch` と別に持つ。** 進めるのは、この端末の「全て消す」と「消して始める」と、表示中のページの記録の削除（H1。1 ページの道ではキャンバスの識別子だけを進める）のときだけ。**取り込みでは進めない**（取り込みは和集合の merge なので捨てる理由が無い。`saveAll()` で受け箱を空にし、キャンバスを外した後に新しいセッションを作るだけ。番号を進めると、受け箱に入ったばかりの本人の線が「古い番号」として捨てられる）。理由: エンジンの epoch は裏からの戻りや `.CKAccountChanged` でも進む（`SyncEngine.swift:264, :281, :662`）ので、結び付けると保存していない線を捨ててしまう。

**D8 保存の予約はセッションに 1 本**（1.5 秒、今の `scheduleSave` と同じ）。`saveAll()` は決まった順で保存する（線を足したページが先、ページをまたぐ移動では行き先が先）。行き先の保存に失敗したら、組になっている元のページ（墓標の側）は保存しない（失うより二重に残る方を選ぶ）。理由: 眠りから起きる順番は決まらない（R1_2_3.md:151）。

**D9 凍結の表の作り直し。** ファイル名 `tools/compat10/DATA_1_1.sha256` は変えない（`build.yml:182` が名前で読む）。変えてよいファイルを §6.4 に列挙し、そのファイルを変える commit で同じ表の行も書き直す。行の書き直しは自分で自分を認めるだけなので、**別の 2 つの守りを足す**: (a) 1 ページの道を見張る 1.2.3 の既存のテストのファイルを 43fe366 から 1 バイトも変えない表 `tools/span/TESTS_1_2_3.sha256`（新しいテストは新しいファイルへ。§6.4）、(b) 表のファイルの中の「1 ページの道の分岐（`span == nil`）」は 43fe366 と同じという、リードの diff の確かめの記録の形（§6.4）。最後に、提出する commit の中身から表を作り直し、新しい InkModel のファイル（`SpanGuard.swift`・`SpanComposer.swift`）を足す。CI の段の名前は「Data code frozen (re-based in 1.3)」にする。

**D10 互換（K-7）の fixture は `TegakiKit/Tests/Fixtures/compat-span/` に置き、1.3 の本物の保存の道で作る**（XCTest `testSpanSessionWritesTheCompatSpanShapes` が作って 1 バイトずつ比べる。§6.3）。月曜の形の fixture は、CI で compat11 の一時フォルダに写して 1.0 の写し・本物の 1.0・`Real10LedgerTests` に読ませる。**全部の fixture（月曜も日曜も）**を、新しい `tools/span-compat/` の Probe で本物の 1.0・<1.1.1>・**1.2.3（43fe366）** の Kit に読ませ、1.2.3 のアプリの台帳のテストにも通す（§6.3）。日曜の形の fixture は新しいターゲット `CompatSpanTests` でも読む。compat11・Compat10・`tools/compat10/EXPECTED_MIN`（225）は 1 バイトも変えない。本物の 1.0 が新しい fixture を読んだことは、`tools/compat-span/EXPECTED_MIN`（新しい）で見る（§10.4）。

**D11 B-1 の写真は新しいジョブ `span-shots` で撮る。** build-and-test の 120 分を守るため（1.2.3 の CI は 72〜82 分、R1_2_3.md:326, :342）。ずらす前と後の比べは、このジョブで落とす（§10.5）。

**D12 試作版は `r13` の中に、コンパイルの条件 `SPAN_PROTOTYPE` つきで置く。ふつうの画面とデータのコードは 43fe366 のまま。** `testflight.yml` の入力 `span_prototype` だけで付ける（1.2.2 の `age_force` と同じ形）。`project.yml` に入っていたら build.yml が落とす。試作の画面の文は ja だけのキー（L-2 の `jaOnly`）にする。**試作のために台帳とキャンバスに要る手直しは、凍結の表のファイルに入れず、`#if SPAN_PROTOTYPE` の中の `Span/SpanPrototypeLedger.swift`・`SpanPrototypeCanvas.swift`（`InkLedger`・`InkCanvasView` の試作専用の写し。日本語の文字列は入れない（L-1）、L-7・L-13 は通す）に置く。** B-1 の本体ができたら（S6）消す。試作を上げる commit は、凍結の 18 ファイルが 43fe366 と同じバイトであること（`testflight.yml` で `span_prototype` が true のとき `git show 43fe366:tools/compat10/DATA_1_1.sha256 | shasum -a 256 -c` が通らなければ落とす）と、`git diff 43fe366 -- Sources/TegakiCalendar` が「`Span/SpanPrototype*.swift`・`SettingsScreen.swift` の `#if SPAN_PROTOTYPE` の入口・生成された文の表の試作のキーの行」だけであること（S3 の関門、§12.2）を機械で確かめる。理由: 別のブランチだと土台の部品（TegakiKit の Span）が二重になる。試作は 43fe366 ＋ Kit の部品 ＋ 写しだけで組める。枝だけの lint の例外は作らない。

**D13 試作版のエンジンは、`SyncEngine` を変えずに作る。** 一時フォルダ（`FileManager.default.temporaryDirectory` の下に試作ごとに作る）の `InkPageStore(directory: <一時フォルダ>)`・**`SyncStateStore(fileURL: <一時フォルダ>/state.json)`**（引数を省くと本物の `ink/state.json` を指す、`SyncStateStore.swift:10`。今 `start()` しないので書かないのは `stateLoaded` による偶然で、`SyncEngine.swift:1066-1073`、それに頼らない）・`InMemoryCloudDatabase` で `SyncEngine` を作り、`start()` しない（`SyncEngine.swift:134-146, :186, :449`）。B_DESIGN.md:584 の「工場の関数に `store` の引数を足す」は要らない。

**D14 `SpanGuard` は `SyncEngine` の中ではなく、画面の保存の 1 か所（`PageSlot.persist`）で働かせる。** 1 ページの道の保存（`OnePageSession` の `PageSlot`）もここを通す。取り込み・書き出しの入口と、PDF に渡す本物の `InkPage`（焦点のページ）にも置く（隣から入る線は `InkPage` ではない別の引数で渡すので、そこにはかけない。D17）。試作は自分専用の `SpanGuard.prototype`（`proto-` の id だけを通す）を使う。理由: エンジンを変える所を 2 つの口に限るため。保存に渡るのは画面の 1 か所だけ（`sync.save` を呼ぶのは画面の保存と、`show` の移し替えの保存だけ）。

**D15 線の持ち主は、外接矩形の中心の x が入るページ**（半開区間、境目ちょうどは右）。書いた端末が書いたときに 1 回だけ決める。点は切らない。帯の外に中心がある新しい線は捨てる（今の M4C-25 と同じ）。

**D16 日の自由メモと週のメモの「下の端をそろえる」は、`SpanAlign` の下限で作る。** 今はどの日も 6,000 lu あるので、効くのは 5,950 lu を超えた線のときだけ。部品は小さいが、週のメモと同じ部品なので 1.3 で作る（B_DESIGN §3.3）。

**D17 PDF は、隣のページから入ってくる線の紙の中の部分も描く**（P-B8 は既定）。`PDFPageRenderer.render(_:page:title:)`（`PDFPageRenderer.swift:122-165`。今は `InkPage` 1 つと `paper.layout.cells` だけを受ける）に、新しい入力 `neighborInk: [SpanPDFInk] = []` を足す。`SpanPDFInk` は「前置を外した線」と「その持ち主のマスの、焦点のページの座標に直した矩形」の組で、`InkPage` でも保存の型でもない包み（保存・同期・書き出しに渡す口が無い）。描くのは凍結の `InkSnapshot.image(strokes:cells:…)` で、`InkSnapshot` は変えない。`SpanGuard.checkForTransfer` は `page:`（焦点の本物のページ）にだけかける。日の自由メモ（と週のメモ）を PDF に入れるかの判定は、そのページの紙の上にある線（入ってくる線を含む）で決める（§3.11）。

**D18 窓の線の上限は、口と段 2（その種類だけ 1 ページの道に戻して 1 回案内する）まで。** 最初の数は iPad 20,000 本・iPhone 12,000 本。試作版で測って決め直し、`SpanPlan` の定数と KitChecks で固定する。P-B9 の答えでは、本人のいちばん多いページは 1016 本なので、ふだんは届かない（§3.15）。

**D19 決めた数字**（§3.16 の表）は KitChecks か XCTest で固定する。試作版で測ってから変えるものは、その印を付ける。

**D20 評価の依頼（1.2.1）の「訪問」は、新しい道では焦点のページで数える。** 焦点が別のページに替わり、止まったときを「ページを離れた」とする（今の ◀ ▶ と同じ意味）。差分に足した線があれば `inkChangedThisVisit`・`lastInkChangeAt`・`noteReviewInk` を立てる（今の `pageBinding` :1156-1160 と同じ）。年齢の確かめの `penDown`（:910）はそのまま。

**D21 線の予算（K-9）と「メモ欄はここまでです」は、持ち主のページで数えて、ページ id 付きで知らせる。** 今のキャンバスの知らせ `onStrokeBudget`・`onGrowthCapReached`（`InkCanvasView.swift:199-208`）にはページが入っていないので、引数にページ id を足す（1 ページの道では今のページ id）。

**D22 今の 1.2.3 の穴 H1〜H3 は 1.3 で 2 本の道の両方を直す**（画面の側だけ。凍結の Ink の行は §6.4 の範囲で書き直す）。理由: B の安全網の merge と取り合いになる所なので、B と一緒に確かめる（§6.6）。

**D23 段 0 の予定の 2 つは、1.3 では「口」と「印」だけ作る。** 予定の行き先を「ページ・マス」で受ける純粋な関数（`SpanLayout.eventTarget`）を作り、今の予定ツールと「予定にする」はこれを通す（同じページの中だけ）。取り消しの組は、台帳の履歴の 1 歩に「触れたページ id」と「組の印」の場所を作り、`pruneHistory` が組を一緒に捨てられるようにする。予定のドラッグと予定の ↶ は 1.5（今のコードに無い）。

**D24 年齢区分の 2 問（期限 2027-01-12）は、版を作らずに答えるのを先に試し、だめなら 12/9 に決めて、1.3 か小さな版 1.2.4 で答える**（§9）。

**D25 0-37 の 6 件は、全部例外のまま。理由の字だけ直す**（`tools/l10n/ja-exceptions.txt:11-16`）。`InkCanvasView.swift:679`「手書きの紙」は `--screenshot-probe` のときだけの読み上げ（`InkCanvasView.swift:674-679`。UI テストの印で、利用者には出ない）なので、理由は「UI テストの印（写真モードの probe だけ）。利用者には出ない」。`InkTrace.swift` の 5 件は「TestFlight と審査のビルドだけの記録のシート。日本語のまま（審査メモに書いてある）」。`InkTrace.swift` は変えない。理由: キーに移すと、利用者に出ない字に 9 言語の訳と逆翻訳がかかる。また lint は 1.3 から `InkCanvasView.swift` を読む（§6.4 の手順 1）が、例外の表に残せば L-1 も L-8 も今のまま通る。

**D26 1.3 の App Store の写真は、先頭に「週の境目をまたいで書いた見本」を 1 枚足す**（B_DESIGN §9.4。全 16 ロケール。ja も新しく撮る）。今の写真は残す。

### 1.5 範囲

| # | 何をする | どこ（役） |
| --- | --- | --- |
| 1 | TegakiKit の純粋な部品: `SpanPlan`・`SpanLayout`・`SpanAlign`・`SpanName`（Layout）、`SpanGuard`・`SpanComposer`・`PageDelta`（InkModel）と KitChecks | K |
| 2 | 台帳の 5 か所（§3.3）と履歴の組の印（§4.4） | L |
| 3 | キャンバスの窓・ずらし・はじき・見張り・削除の守り・手のひら（§3.6） | L |
| 4 | `SpanSession`・`PageSlot`・受け箱・安全網・`saveAll`/`cancelAll`/番号・予定のページごと・題名・◀ ▶・今日（§3.5、§3.7） | S |
| 5 | 2 本の道と切り替え（設定・種類・週の始まり）（§3.1、§3.9） | S |
| 6 | 紙・固定見出し・終日帯（窓のページを並べる、レーンを窓でまとめて詰める）（§3.8） | P |
| 7 | `SyncEngine` の 2 つの口（§7） | Y |
| 8 | PDF（隣から入る線）・写真モード（§3.11、§3.12） | P・U |
| 9 | 設定「ページ」・初めての案内・窓の上限の口と段 2（§3.14、§3.15） | U |
| 10 | 段 0: 紙の外の点を切らない約束・はみ出す線の fixture・予定の口・取り消しの組・見本の画像・試作版（§4） | K・C・L・T・リード |
| 11 | 今ある穴 H1〜H3 の直しと、1 ページ分の状態を `OnePageSession` へ移すこと（§6.6、D3 の 7） | S |
| 12 | 互換（K-7）・凍結の表の作り直し・lint の読む範囲（§6.4 の手順 1）・CI・写真（§6.3、§6.4、§10） | C |
| 13 | 新しい文の 9 言語の訳と逆翻訳、16 ロケールの新機能の文、審査メモ、App Store の写真、SUPPORT（§8） | X・R・A・W |
| 14 | 週の下のメモ（最後の部品。1/15 の関門）（§5） | K・P・C |
| 15 | M7_PLAN の差し替え（B_DESIGN §13）と B_DESIGN の頭の 1 行（この commit で済み） | リード |
| 16 | 中国の 2027 年の祝日のデータ（1.2.4 を作らないとき、または 1.2.4 に入れられなかったときだけ。取り寄せはそのときに本人の了承を聞く。祝日のデータのファイルとその確かめだけで、アプリのコードは変えない。§9.3） | C |
| 17 | iPhone 横の一覧の上限（P-B6 イ。11/18 の本人の答え）: Kit の規則と倍率の上限・窓の大きさ・キャンバスと画面の倍率・上限ありの一覧で今日のページを開く高さと「今日」（§3.6） | K・A |

### 1.6 範囲外（1.3 ではしない）

- 月の横つなぎ（1.7）、年の横つなぎ（1.8）、その重さの対策（平行移動のずらし・照合の速い道・見るだけの段 1・保存を外へ出す直列の actor・年の予定の計測。B_DESIGN.md:523-526）。月・年は 1.3 では 1 ページの道のまま。
- 指で予定（予定のドラッグ・長押し・予定の ↶）は 1.5。1.3 では段 0 の口と印だけ。
- 重点欄（1.9）、書ける終日欄・週の重点（1.10）、写真と文字の札（1.6）、ペンの色・メモ欄の紙（1.4.1）。
- Xcode 27・iPhone Duo（1.4）。B-1 は今の Xcode 26.6 で作り、1.4 で確かめ直す（§14 にその分の見積もり）。
- 一覧よりさらに縮める形（P-B10 イ）。iPhone 横の大きさの上限（P-B6 イ）は 11/18 の本人の答えで範囲に入れた（§1.5 の 17）。
- 古い道（1 ページの道）を消すこと。
- 1.2 から持ち越した細かい訳の直し（M7B.md:61, :903, :1638-1649, :1952, :1958）。2/15 を守るため 1.3 には入れない。
- Web 版の変更。

### 1.7 決めどころの決着（番号は 0c-n。M7B の 0-n と区別する）

| # | 決めどころ | 決着 |
| --- | --- | --- |
| 0c-1 | 版の番号 | 11/7 の番号（D1） |
| 0c-2 | 新しい道の範囲 | 週・日で設定オン（D2） |
| 0c-3 | 1 ページの道への変更 | 7 つ（D3） |
| 0c-4 | Span の部品のモジュール | D4 |
| 0c-5 | `SyncEngine` の変更 | 2 つの口だけ（D5、§7） |
| 0c-6 | 隣のページの読み方 | 主スレッドで 1 ページずつ（D6） |
| 0c-7 | 画面の番号 | エンジンの epoch と別（D7） |
| 0c-8 | 保存の予約と順番 | セッションに 1 本、決まった順（D8） |
| 0c-9 | 凍結の表 | 名前はそのまま、行を同じ commit で書き直し、最後に作り直す（D9、§6.4） |
| 0c-10 | 互換の fixture の置き場と読む相手 | D10、§6.3 |
| 0c-11 | 写真のジョブ | 新しい `span-shots`（D11） |
| 0c-12 | 試作版の置き場 | `r13` の中、`SPAN_PROTOTYPE`。凍結の表のファイルとふつうの画面は 43fe366 のまま、台帳とキャンバスの手直しは試作専用の写し（D12） |
| 0c-13 | 試作の文の lint | ja だけのキー（D12） |
| 0c-14 | 試作のエンジン | `SyncEngine` を変えずに一時フォルダで（D13） |
| 0c-15 | `SpanGuard` の場所 | 画面の保存の 1 か所（違反した項目だけを直す）と、取り込み・書き出しの入口、PDF の `page:`（D14、§6.1） |
| 0c-16 | 先読みを主スレッドの外へ出す条件 | 試作で 1 ページの読み込みが 16 ms を超えたとき（D6） |
| 0c-17 | はじき（P-B5） | ア（隣で止まる）。試作の感想で変えうる |
| 0c-18 | iPhone 横（P-B6） | イ（上限あり。11/18 の本人の答え。週 3・日 5 ページまで、窓は週 7・日 9。§3.6） |
| 0c-19 | さらに縮める（P-B10） | ア（しない） |
| 0c-20 | 見本の画像の範囲 | 週・日、iPhone 横、古い版の見え方、案内の札、週のメモの形。月の 3 通り（P-B3）と年は 1.7・1.8 の契約で（§4.5） |
| 0c-21 | PDF（P-B8） | 隣から入る線も描く（D17） |
| 0c-22 | 評価の依頼の「訪問」 | 焦点のページ（D20） |
| 0c-23 | 予算と上限の案内 | 持ち主のページ、ページ id 付き（D21） |
| 0c-24 | H1〜H3 | 1.3 で直す（D22） |
| 0c-25 | 段 0 の予定の 2 つ | 口と印だけ（D23） |
| 0c-26 | 年齢区分の 2 問 | D24、§9 |
| 0c-27 | 0-37（凍結した Ink の日本語 6 件） | 6 件とも例外のまま、理由の字だけ直す（D25） |
| 0c-28 | 0-38（英語の規約のページ） | 1.2.1 で済み。1.3 では L-9 が緑のままであることだけ確かめる |
| 0c-29 | App Store の写真 | 先頭に 1 枚足す（D26） |
| 0c-30 | 主言語を en-US に | 替える。1.3 の提出のときだけ（1.2.4 では替えない）。日本で英語が出たら次の版で戻す（§8.6） |
| 0c-31 | nl-NL・sv | 足さない（主言語が en-US なら英語が出る）（§8.6） |
| 0c-32 | CRA | 1.3 では当たらない。申し送りだけ（§8.6） |
| 0c-33 | 古い本物の版の相手 | 1.0・<1.1.1>・**1.2.3（43fe366）**。凍結の 18 ファイルは SyncEngine を除き <1.1.1> と同じだが、古い端末で線を描き・選び・縮めるのは凍結の外の Layout（`WeekLayoutEngine`・`PageNavigation`・`PaperGrowth`・`LassoGeometry` など）と画面。TegakiKit/Sources では 9cbc3c9..43fe366 で 31 ファイルが変わった（KitChecks を除く。`WeekLayoutEngine`・`DayLayoutEngine`・`PageNavigation`・`AppExport` を含む。`PaperGrowth`・`LassoGeometry` は同じ）。日曜の週を開いて描けるのも 1.2.x だけ（§6.3） |
| 0c-34 | KitChecks の閾値 | 1.3 の新しい数 − 50（§10.1） |
| 0c-35 | J-4（日本語の写真の基準） | 1.2.3（43fe366）を基準にした別のファイル `tools/l10n/ja-baseline-ref-1.3.txt`。`ja-baseline-ref.txt`（<1.1.1>、compat-v1.0 と共用）は変えない（§10.5） |
| 0c-36 | 1.4 の確かめ直しの里程 | 0.2〜0.3 里程（§14） |
| 0c-37 | 1/15 の関門の「CI を通る」の意味 | §1.5 の表の 1〜11 と、12 のうち提出の commit での表の作り直し（§6.4 の手順 4）を除く分が `r13` に入り、全部のジョブが緑（§5.1） |
| 0c-38 | 12 月に出すかの判断 | 12/9（§12.2） |

---

## 2. 構成とファイル所有

1 つのファイルの持ち主は 1 つの役。commit は `git add <ファイル名>` で、持ち主のファイルだけを入れる。役の表は §12.1。

```
TegakiKit/Sources/Layout/
  SpanPlan.swift            K  新しい。番号と id の往復（weekStart を受ける）・原点・半開区間・焦点・窓・ずらし量・はじき・見積もり・定数・一覧の上限（P-B6 イ、`overviewCap`）
  SpanLayout.swift          K  新しい。合成レイアウト（PageLayout に従う）・eventTarget（段 0）
  SpanAlign.swift           K  新しい。下の端の下限（日の extra・週の extra）
  SpanName.swift            K  新しい。前置・分割・外す（CellKey と文字列）
  PaperGrowth.swift         K  週の extra を tail に足す（§5。週のメモの段だけ）
  WeekLayoutEngine.swift    K  週の extra（§5）・下限の入力（省けば今と同じ）
  DayLayoutEngine.swift     K  下限の入力（省けば今と同じ）
  ZoomPolicy.swift          K  週の一覧は 24 時間（1,920 lu）に（§5）・`cappedBounds`（P-B6 イ。今の `bounds` は変えない）
  AllDayBand.swift          K  日の並びを受ける口（今の week(firstDay:weekStart:) は残す）
TegakiKit/Sources/InkModel/
  SpanGuard.swift           K  新しい。仮想の名前・前置名・書く形の確かめ（Release でも）
  SpanComposer.swift        K  新しい。仮想ページ・PageDelta・安全網の範囲・別名
  （既存の 7 ファイル）      —  1 バイトも変えない
TegakiKit/Sources/KitChecks/
  SpanChecks.swift          K  新しい。§10.1 の節
  OverviewCapChecks.swift   K  新しい。§10.1 の節「overview cap (1.3)」（P-B6 イ）
  main.swift                K  節を呼ぶ 1 行
Sources/TegakiCalendar/Ink/
  InkLedger.swift           L  台帳の 5 か所・履歴の組の印（§3.3、§4.4。S4 より後）
  InkCanvasView.swift       L  窓・ずらし・はじき・見張り・受け箱・削除の守り・手のひら・知らせにページ id・倍率の上限（P-B6 イ。役 A、§3.6）
  InkOverlayView.swift      L  投げなわの帯（要るときだけ。§6.4 の表）
  （ほかの 5 ファイル）      —  変えない
Sources/TegakiCalendar/Span/
  SpanSession.swift         S  新しい。PageSlot・受け箱 SpanInbox・pendingRemote・saveAll/cancelAll/closeWithoutSaving/epoch・先読み・予定のページごと・一覧の上限の印（P-B6 イ。役 A）
  OnePageSession.swift      S  新しい。1 ページの道の状態と保存・applyRemote・全て消す・消して始める（D3 の 7）
  SpanPrototype*.swift      T  新しい。#if SPAN_PROTOTYPE の中だけ（画面・台帳とキャンバスの写し、D12）。S6 で消す
Sources/TegakiCalendar/Views/
  CalendarRootScreen.swift  S  2 本の道・呼び口の置き換え・H1〜H3・題名と remember・評価の印
  SettingsScreen.swift      U  節「ページ」・試作の入口（#if SPAN_PROTOTYPE）
  StickyHeaderView.swift    P  窓のページの列を並べる
  AllDayBandView.swift      P  窓の日の並びのレーン
  SpanGuideView.swift       U  新しい。初めての案内の札
Sources/TegakiCalendar/Sync/
  SyncEngine.swift          Y  pagesOpened(_:)・onRemoteDelete を足すだけ
Sources/TegakiCalendar/Paper/       P  週の紙の色と線を 24 時で止める（§5）
Sources/TegakiCalendar/Export/      P  PDF に隣から入る線（neighborInk、D17）・SpanGuard の入口
Sources/TegakiCalendar/Support/     U  写真モードの 6 つの引数（§3.12、S5）と試作だけの --screenshot-prototype（T、§4.5）
Sources/TegakiCalendar/Persistence/AppSettings.swift  U  キー page.span（端末ごと、既定 true）
Tests/TegakiCalendarTests/          L・S・Y・T・U  §10.2 の表（ファイルごとの持ち主もそこ）。1.2.3 の既存のファイルは変えない（§6.4）
Tests/TegakiCalendarUITests/         U  span UI: のテスト（既存の UI テストのファイルは、span をオンにして 2 回目を走らせる引数だけ。§10.3）
TegakiKit/Tests/Fixtures/compat-span/  C  新しい。§6.3（中身は testSpanSessionWritesTheCompatSpanShapes が作る）
TegakiKit/Tests/CompatSpanTests/        C  新しい。日曜の形を含む全部の compat-span を読む
tools/span-compat/                  C  新しい。v10・v11・v123 の Probe（compat-span を本物の Kit で読む）・run.sh（§6.3）
tools/compat-span/EXPECTED_MIN      C  新しい。本物の 1.0 が読む fixture の数の下限（§10.4）
tools/span/TESTS_1_2_3.sha256       C  新しい。1.2.3 の既存のテストのファイルが 43fe366 のままであること（§6.4）
tools/compat10/DATA_1_1.sha256      C  §6.4 の手順でだけ書き直す
tools/l10n/lint.py・lint-skip.txt   C  lint が読まない凍結のファイルの一覧を分ける（§6.4 の手順 1）
tools/l10n/                         X・R・C  訳・逆翻訳・ja-exceptions の理由の字・ja-baseline-ref-1.3.txt
.github/workflows/build.yml         C  §10.6
.github/workflows/testflight.yml    C  入力 span_prototype
.github/workflows/ja-baseline.yml   C  基準の写し直し（§10.5）
.github/workflows/store-shots.yml   C  ja の組と、またぐ見本の 1 枚
docs/store/                          A  16 ロケールの新機能の文・審査メモ
docs/SUPPORT.md・SUPPORT.en.md       W  またいで書く・週のメモの FAQ（公開の日に Web へ）
project.yml                          C  MARKETING_VERSION "1.3"
docs/M7C.md                          リード  記録
```

### 2.1 接点（宣言。新しい引数には既定値を付け、省けば 1.2.3 と同じ動き）

```swift
// Layout/SpanName.swift
public enum SpanName {
    public static let separator: Character = "|"
    public static func prefixed(_ cell: CellKey, page: String) -> CellKey      // "<page>|<cell>"
    public static func prefixed(id: String, page: String) -> String
    public static func split(_ name: String) -> (page: String, local: String)? // 最初の | で分ける
    public static func strip(_ cell: CellKey) -> CellKey                         // 前置が無ければそのまま
    public static func isPrefixed(_ name: String) -> Bool
    public static let virtualPrefix = "span~"                                    // span~<kind>~<n>
}

// Layout/SpanPlan.swift
public struct SpanPlan: Sendable, Equatable {
    public init(kind: PageKind, weekStart: WeekStart, deviceClass: SpanDeviceClass, orientation: SpanOrientation,
                overviewCap: Bool = false)               // P-B6 イ（§3.6）。省けば上限なし（今の数。試作と KitChecks の窓の表はこちら）
    public let overviewCap: Bool                         // Equatable に入る（上限ありと無しの窓は別の plan）
    public func index(of pageId: String) -> Int?        // 日 = 日の通し番号、週 = ⌊first.dayNumber ÷ 7⌋
    public func pageId(at index: Int) -> String          // 週の逆: n × 7 + (月曜 4 / 日曜 3) の日
    public func origin(of index: Int, around focus: Int) -> CGFloat
    public func owner(ofCenterX x: CGFloat) -> Int       // 半開区間 [X_i, X_i + W)、ちょうどは右
    public func focus(midX: CGFloat, previous: Int) -> Int   // ヒステリシス 6 %
    public var radius: Int { get }                       // R = ⌈(V − 0.05)/2 + 1⌉
    public func shiftAmount(pages: Int, zoom: CGFloat) -> CGFloat
    public func flingTarget(offsetX: CGFloat, velocity: CGFloat, zoom: CGFloat) -> CGFloat
    public static func estimatedStrokes(fileBytes: Int) -> Int   // 1 本 0.25 KB で割る（多めに数える）
    public static let windowStrokeCap: (iPad: Int, iPhone: Int)  // 20_000 / 12_000（試作で決め直す）
    // 一覧の上限（P-B6 イ、§3.6・§3.16）
    public static func overviewCapPages(_ kind: PageKind, deviceClass: SpanDeviceClass, orientation: SpanOrientation) -> CGFloat?
                                                         // iPhone 横だけ: 週 3・日 5・年 3（1.3 では年を横につながない）、月は nil。ほかの機種と向きは nil
    public func maxVisiblePages(viewport: CGSize) -> CGFloat?    // overviewCap が true で、紙の領域の幅と高さが有限で 0 より大きいときだけ。
                                                         // 向きは plan の orientation ではなく紙の領域の形（幅 ＞ 高さで横）で決める
    public func zoomBounds(overview: CGSize, viewport: CGSize) -> ZoomPolicy.Bounds   // 横の道の倍率は全部これ（キャンバス 2 か所・画面 3 か所）
    public func visiblePages(viewport: CGSize) -> CGFloat        // min(測った V, 上限)。上限が無ければ測った V（SpanSession.windowRadius もこれ）
}

// Layout/ZoomPolicy.swift（足すだけ。今の bounds(_:overview:viewport:) は 1 バイトも変えない）
public static func cappedBounds(_ kind: PageKind, overview: CGSize, viewport: CGSize, maxVisiblePages: CGFloat?) -> Bounds
    // nil・有限でない・0 以下・幅が使えないときは bounds と ==。上限の倍率（幅 ÷ (ページ数 × 紙の幅)）が min より大きいときだけ
    // min = 上限、open と max を上限以上に。fit は変えない

// Layout/SpanLayout.swift
public struct SpanLayout: PageLayout {
    public init(pages: [any PageLayout], plan: SpanPlan, firstIndex: Int, floors: SpanAlign.Floors = .none)
    public var pageId: String { get }                    // span~<kind>~<セッションの番号>。ずらしても変えない
    public func drop(center: CGPoint) -> SpanDrop        // .keep(page, cell) / .outsidePaper / .belowCap / .viewOnly
    public func onlyTailHeightChanged(from old: SpanLayout) -> Bool
    public func eventTarget(at point: CGPoint) -> (pageId: String, local: CGPoint)?   // 段 0（D23）
    public func page(containing name: CellKey) -> Int?
}

// InkModel/SpanGuard.swift
public enum SpanGuard {
    public enum Mode: Sendable { case release, prototype }
    public enum SaveCheck: Sendable, Equatable {
        case ok                                                  // そのまま保存してよい
        case repaired(InkPage, stripped: [String], dropped: [String])   // 違反した項目だけを直したページを保存する
        case refused                                             // ページ id が書く形でない（これだけはページごと断る）
    }
    public static func checkForSave(_ page: InkPage, added: Set<String> = [], mode: Mode = .release) -> SaveCheck
        // 鍵と cell は前置名の形と span~ だけを見る。| を広く禁じるのは added（このセッションで作った線の id）だけ（§6.1）
    public static func checkForTransfer(_ page: InkPage) -> Bool                     // 取り込み・書き出し・PDF の page: だけ。span~ と前置名だけ
}

// InkModel/SpanComposer.swift
public struct PageDelta: Sendable, Equatable {
    public let pageId: String; public let added: [InkStroke]; public let removed: [String]
    public let at: Int; public let epoch: Int; public let group: UUID?    // 組の印（§4.4）
}
public struct SpanVirtualPage: Sendable, Equatable {     // JSON も Codable も持たない包み（下の注）
    @_spi(SpanLedger) public let ledgerPage: InkPage    // 台帳が編むページ（id は仮想の span~…）。@_spi(SpanLedger) import InkModel と書くファイルだけが見る
    public let aliases: SpanAliases                      // セッションの別名の表。deltas・unroutedNames・次の compose に渡す
    // ほかに plan・session・pageIds・migratedPageIds・skippedPageIds と with(ledgerPage:)（台帳の今のページを包み直す）
}
public enum SpanComposer {
    public static func compose(_ pages: [InkPage], plan: SpanPlan, session: Int = 0, aliases: SpanAliases = .empty) -> SpanVirtualPage
        // セッションは窓を組み直すたびに前の窓の aliases を渡す（ずらしても別名が変わらない）
    public static func deltas(from journal: [SpanJournalEntry], epoch: Int, aliases: SpanAliases) -> [PageDelta]
        // aliases は既定値なし（空の表を渡し間違えると、別名の線の追加と削除が差分から抜ける）
    public static func unroutedNames(in journal: [SpanJournalEntry], aliases: SpanAliases) -> [String]
        // 差分から抜けた名前（ページを言わない id・表に無い別名・span~）。台帳が全部の id を ownerId で作れば空（§3.3 の 1、§3.4 (d)）
    public static func apply(_ delta: PageDelta, to page: InkPage) -> InkPage
    public static func extract(pageId: String, from virtual: SpanVirtualPage) -> InkPage   // 安全網。pageId は必ず本物
}

// Sources/TegakiCalendar/Ink/InkLedger.swift（変える所だけ）
var makeId: () -> String = { InkStroke.newId() }                       // 今のまま（:166）。型も変えない（1.2.3 のテストの種がそのまま通る）
var ownerId: ((CellKey) -> String)? = nil                              // 新しい道だけ。持ち主のページを前置した id。nil なら makeId。台帳が id を作る 3 か所（:422・:511・:550）の全部で使う（§3.3 の 1）
var journal: [SpanJournalEntry]                                          // 生きていた id の削除だけ
func pruneHistory(touching pageIds: Set<String>)
func applyCanvasChange(_ drawing: PKDrawingLike, allowRemovals: Bool = true) -> CanvasChangeResult

// Sources/TegakiCalendar/Sync/SyncEngine.swift（足すだけ）
var onRemoteDelete: ((String) -> Void)?             // 記録の削除の後、onRemoteUpdate(空) の後に呼ぶ
func pagesOpened(_ pageIds: [String])               // pageOpened と同じ門。1 回の fetchRecords

// Sources/TegakiCalendar/Span/SpanSession.swift
@MainActor final class SpanSession {
    init(kind: PageKind, weekStart: WeekStart, focus: DayKey, sync: SyncEngine, guardMode: SpanGuard.Mode = .release,
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
         clock: @escaping () -> Date = Date.init)   // SyncEngine.init と同じ形（SyncEngine.swift:139）。テストは TestSleeper
         // P-B6 イ: overviewCap: Bool = false を足す（radius: の後）。自分の plan を作る 2 か所（init と redecide）で SpanPlan に渡す。
         // 本物の窓を作るただ 1 つの所 ScreenPaths.makeSession が true を渡す。省けば上限なし（既存のテストの数）
    let id: String                      // .id(...) に使う。種類＋週の始まり＋開き直した回数
    private(set) var epoch: Int
    func deliver(_ deltas: [PageDelta], unrouted: [String])   // 受け箱から。古い epoch・窓に無いページは捨てて記録。unrouted（同じ日誌の
                                        // SpanComposer.unroutedNames）が空でなければ記録し、Debug では止める（§3.4 (d)）。既定値なし
    func saveAll() -> [String]          // 保存できなかったページ id
    func cancelAll()                    // 予約を止め、受け箱を捨て、epoch を進める
    func closeWithoutSaving()           // 消して始める（H2）: PageSlot と受け箱を捨て、以後の saveAll・保存の予約を空振りにする
    func remoteUpdated(_ page: InkPage) // applyRemote の振り分け。手順の途中なら pendingRemote に溜める（D6）
    func remoteDeleted(_ pageId: String)
}

// Sources/TegakiCalendar/Span/OnePageSession.swift（1 ページの道。D3 の 7）
@MainActor final class OnePageSession {
    init(sync: SyncEngine, sleep: …, clock: …)   // 同じ形
    private(set) var slot: PageSlot              // 今の page・paper・pageDirty・capNoticedPageId
    private(set) var epoch: Int                  // canvasIdentity に足す（D7、H1・H3）
    func scheduleSave(); func saveNow()          // 今の :2520-2541 と同じ動き。savePaused の間は何もしない
    func applyRemote(_ page: InkPage)            // 今の :1581-1592 と同じ動き
    func remoteDeleted(_ pageId: String)         // H1
    func eraseAll()                              // H3
    func beginEraseAndStart(); func endEraseAndStart()   // H2: await の前と、reloadShownPage の後
}

// Sources/TegakiCalendar/Ink/InkCanvasView.swift（判定だけの純粋な関数。XCTest で固定）
static func horizontalPanMayBegin(pencilsDown: Int, lastPencilUp: Date?, now: Date) -> Bool   // 手のひら（§3.6）
```

- 見出しの「既定値を付ける」は、今ある関数に足す引数のこと。新しい関数の引数のうち `SpanComposer.deltas` の `aliases:` と `SpanSession.deliver` の `unrouted:` は、渡し忘れが線を黙って失う道になるので、既定値を付けない。
- キャンバスへの新しい入力（`InkCanvasView`）: `span: SpanSession?`（nil なら今の 1 ページの道）、`inbox: SpanInbox?`、見張りのタイマーの `sleep:`・`clock:`（既定は本物）。知らせ `onStrokeBudget(pageId:event:)`・`onGrowthCapReached(pageId:)`（D21）。
- `SpanVirtualPage` は JSON も `Codable` も持たない包みで、保存・同期・書き出し・PDF の型には変換しない。ただし台帳が編むのは `InkPage` なので、中のページ（`ledgerPage`）は型だけでは閉じ込められない。そこで `ledgerPage` は `@_spi(SpanLedger)` にし、`@_spi(SpanLedger) import InkModel` と書くファイル（台帳とキャンバス、試作ではその写し）だけが見る。画面・保存・書き出し・PDF のファイルはこの import を書かない。それでも漏れたものは、実行時に `SpanGuard` が止める（仮想の id `span~…` と前置名を、保存・取り込み・書き出し・PDF の `page:` で。Release でも、§6.1）。PDF の隣の線は `SpanPDFInk`（D17）。
- 1 ページの道の `pageBinding` は、キャンバスを作ったときの識別子（`canvasIdentity` ＋ 画面の番号）を閉じ込め、今の識別子と同じときだけ書き込みを受ける（今の門 :1149 はページ id だけを見る。作り直す前のキャンバスが次のターンに回した `publishPage`、`InkCanvasView.swift:1478-1508`、を捨てるため。§6.6）。

---

## 3. 設計（B_DESIGN §2〜§3 を今のコードに当てた形）

### 3.1 2 本の道

- 新しい道: 週・日で、設定「前後のページを横につなげる」がオン（`AppSettings` の `page.span`、既定 true、端末ごと、iCloud に送らない）。画面は `SpanSession` を作り、キャンバスは `.id(session.id)`。窓のずらしでは作り直さない。
- 1 ページの道: 月・年と、設定オフの週・日。1.2.3 のまま（`.id(canvasIdentity)`・`pageBinding`・単独の台帳）。1.1 からのテスト（`PaperGrowthTests`・`InkCanvasViewTests`・`InkLedgerTests` など）はこの道で今のまま走る。
- 道を替えるとき（設定の切り替え・種類の切り替え・週の始まりの切り替え）は、今の道の全ページを保存してから開き直す（新しい道は `saveAll()`、1 ページの道は `saveNow()`）。同じページを 2 つの道で同時に開かない（K-3）。
- 開き直す（新しいセッション。キャンバスを作り直す）のは: 種類の切り替え、日付のタップ・ダブルタップ、遠い「今日」、設定の切り替え、週の始まりの切り替え、全て消す、消して始める、取り込み。
- 段 2（§3.15）で窓が重すぎるときは、その種類だけ 1 ページの道に戻す。

### 3.2 TegakiKit の部品

- `SpanPlan`（B_DESIGN.md:172-174、M7B_CONTRACT.md:1669）: 番号は日 = 日の通し番号、週 = `⌊first.dayNumber ÷ 7⌋`（月曜も日曜も同じ式で、逆は `n × 7 + 4`（月曜）か `+ 3`（日曜）。1970-01-01 は木曜）。`weekStart` を必ず受ける（L-13 に `SpanPlan(` を足す）。1 つの `SpanPlan` は 1 つの形だけ。
- `SpanLayout`（B_DESIGN.md:183-189）: `cells` は `<pageId>|<マス>` で x に原点を足したもの。`inkCell` は中心の x で持ち主のページを選び（ちょうどは右）、局所座標でそのページの `inkCell`。帯の右端は今の単独ページの規則のまま。`hit`・`dayAt`・`eventRange`・`snapRect`・`growsWithInk` は前置を外して点の下のページへ。`drop` は点の下のページの局所座標でそのページの `PaperGrowth.drop`、帯の外は `.outsidePaper`。型で決め打ちしている所（`ZoomPolicy.overviewSize` :77-85、`PageNavigation.initialScrollX/Y` :150-183、`DateTap.target`、`newEventPlan` :1722-1727）は、点の下のページに振り分けてから呼ぶ。窓 1 ページの `SpanLayout` は今のレイアウトと同じ答え（KitChecks で固定。古い道を消す日のため）。
- `SpanAlign`（D16）: 窓の中の日（週）の extra の高さを、一番長いものにそろえる下限。横に動いても下げず、消して縮むときは下げる（B_DESIGN.md:288）。入力を省けば今の出力と `==`。
- `SpanName`・`SpanGuard`（D4、D14）: 前置は最初の `|` で分ける（ページ id に `|` は無い。K-10）。128 バイトを超える id は端末の中だけの別名 `<pageId>|span~a~<n>` にし（前置を外しても局所の部分が `span~` で始まるので、元の id に戻す対応表の抜けで漏れても `SpanGuard` の `span~` の規則で必ず止まる。`~<n>` だけだとページやセッションをまたいで重なり、merge の `pickStroke` で別の線が 1 本に潰れる）、差分と墓標で必ず元の id に戻す（`InkPage.add`・`remove` は 128 バイト超を黙って無視する、`InkPage.swift:114-143`、`InkStroke.swift:134-137`）。
- `SpanComposer`（B_DESIGN.md:190-193）: 読んだ本物のページに **ページごとに `BandMigration.migrate`** をかけてからまとめる（前置名では `isBandCell` が false、`BandMigration.swift:17-19`）。中身が変わったら、そのページを保存する（今の `show` :1366-1373 と同じ）。`v`・`updatedAt`・知らない最上位の項目は `PageSlot` に残す。

### 3.3 台帳の 5 か所と、前置名が届く所

台帳（`InkLedger`、UIKit を import しない、:7-8）の変更は次の 5 つだけ（B_DESIGN.md:149-155）。

1. `makeId: () -> String`（:166）は型も中身も変えない。新しい道だけの `ownerId: ((CellKey) -> String)?` を足し、新しい道では持ち主のページを前置した id を返す（nil なら `makeId`）。1 ページの道は今と同じ UUID。`testLedgerWritesTheCompatShapes` の種（`InkLedgerTests.swift:1060, :1120` の `makeId = { … }`）はそのまま通り、テストのファイルは変えない（§6.4 の `TESTS_1_2_3.sha256`）。作る JSON は compat11 と 1 バイトも違わないこと（§6.3）。
   **新しい道では、台帳が id を作る 3 か所の全部が `ownerId` を使う**（`makeId` を残す所は無い）: 新しい線（`makeInkStroke` :550。渡すマスは `layout.inkCell` の答え）、投げなわの移動の写し（`moveStrokes` :511。行き先のマス `newCell`）、↶ の写し（`perform` の `.add` :422。その線の `cell`）。`SpanComposer` は線も墓標も名前（前置か別名）だけでページに戻すので、前置の無い id（`makeId` の UUID）の線はどのページにも届かない（差分にも安全網にも入らない。マスのページに送ると、墓標にはマスが無いので、消した線がページに戻ってしまう）。そのような線は画面には出ていても、Release では知らせも無く失われ、窓を組み直すと消える。見つける口は `SpanComposer.unroutedNames`（§3.4 (d)）。試作の台帳の写し（T、D12）も同じ。
2. `journal`: `applyCanvasChange`・`perform`（:414-441）・`removeStrokes`（:478-487）・`moveStrokes`（:495-522）の 4 か所で記録を足す。**削除を記録するのは、その時点で仮想ページで生きていた id だけ。**
3. `pruneHistory(touching:)`: 出るページにかかわる ↶ ↷ と、それより古い操作を捨てる。組の印が同じものは一緒に捨てる（§4.4）。
4. `needsMoreRoom`（:346-349）: 前置を外してから `PaperGrowth.needsMoreRoom` を呼ぶ。
5. `applyCanvasChange(_:allowRemovals:)`（:289-337。墓標 :306-318）: 消しゴムでないとき、または 1 回の変化で消える線が多すぎるとき（§3.16）、墓標にせず「作り直しが要る」を返す。1 ページの道は今どおり（常に許す）。

そのほか（`drawing()` の F1 :225-243、指紋、↶ を新しい id の写しで戻す規則、投げなわの移動）の規則はそのまま。変わるのは、新しい道で写しの id を `ownerId` で作ることだけ（1）。

**前置した名前が、名前で判断する関数に届く所**（B_DESIGN.md:158-169 を今の行に直した。新しい道での扱いを守る）

| 所（今の行） | 今の判定 | 前置名が届くと | 新しい道での扱い |
| --- | --- | --- | --- |
| `InkLedger.needsMoreRoom` :346-349 | `growsWithInk`・`PaperGrowth.needsMoreRoom`（`isTail` = memo・extra、`PaperGrowth.swift:11-13`） | 伸びが効かない（1.1.1 からは b > 5,950 lu のときだけの差） | 変更 4 |
| キャンバスの ⑦ `InkCanvasView.swift:1952` | `PaperGrowth.isTail && reachesCap` | 常に false。「メモ欄はここまでです」が出ない | 前置を外してから |
| 軽い道 :992-1016 | `onlyTailHeightChanged`・`tail(of:)` | 常に false（遅いだけ） | `SpanLayout.onlyTailHeightChanged` |
| `screenNewStrokes` の drop :1986 | `tail(of: layout)` | 上限より下の線を捨てない | `SpanLayout.drop` |
| `layout.growsWithInk`（§1.2 の表の行） | 素の名前 | false | 前置を外してページへ |
| `layout.cells[…]`（台帳、投げなわ :2131） | 名前で引く | 前置名の鍵で引ける | 変えない |
| `ledger.page.budgetCount` :1926, :1994 | ページ全体 | 窓全体を数える | 持ち主のページごと（K-9、D21） |
| `BandMigration.isBandCell` :17-18 | 素の名前 | false | まとめる前にページごと |
| `inkCell`・`hit`・`dayAt`・`eventRange`・`snapRect`・`DateTap.target` | 局所座標・素の名前 | — | 点の下のページへ振り分け |
| 紙・PDF（`PDFPageRenderer` :60, :65）・`InkSnapshot`・`StrokeCensus` | 本物のページ | 届かない作り | 本物のページだけ渡す。PDF の隣の線は前置を外して `SpanPDFInk`（マスの矩形つき）で渡す（D17） |
| `InkPage.merge` の `pickPageId`（`InkPage.swift:236-240`） | 辞書順で小さい id | `span~…` は `w-`・`y-` より小さいので、本物の id が仮想の id に化ける | 安全網の範囲は必ず本物の id で作る。merge の後に id が変わっていないことを確かめる |
| `compareStrokes` のマス名（`InkPage.swift:207-229`、F4） | 大きいマス名が勝つ | `w-…\|grid` > `grid` なので、漏れた方が全端末で勝ち、どの版でも描かれない（戻らない） | `SpanGuard` で保存の前に止める（§6.1） |

### 3.4 差分・受け箱・安全網・削除の守り

B_DESIGN §2.4 の 5〜6（:203-215）をそのまま約束にする。

- **差分**: キャンバスは台帳の日誌を `PageDelta` にして出す。画面は `PageSlot.page` に `InkPage.add`/`remove` を当てて dirty にする。**ページを丸ごと書き戻すことは無い。**
- **(a) ためない**: 台帳を変えた同じターンで受け箱 `SpanInbox`（SwiftUI の状態ではない参照型）に入れる。`deliver` で 1 回だけ空にする予約。画面は bounds の変化・ずらし・保存・裏へ回る・開き直し・全て消すの入口で、まず受け箱を空にする。`detach()`（:758-778）で delegate を外す前に日誌を出し切る。
- **(b) 間引かない**: 差分には `publishPage` の superseded（:1478-1486）を使わない。
- **(c) 安全網**: 保存とずらしのたびに、台帳の仮想ページからそのページの範囲を取り出し（**pageId は本物**）、`InkPage.merge` で `PageSlot` に混ぜる。`contentDiffers` のときだけ置き換えて dirty にし、「安全網で回収した」を記録（Debug では止める）。merge の後に pageId が本物のままかを確かめる（§3.3 の表の `pickPageId`）。
- **(d) 差分はそれを出したセッションにだけ当てる。** セッションは受け箱を空にして `saveAll()` し終えるまで閉じない。窓に無いページへの差分と古い epoch の差分は当てずに記録（Debug では止める）。**ページに戻らない名前も記録する**: 日誌を差分にする所（キャンバス）は、同じ日誌と同じ別名の表で `SpanComposer.unroutedNames(in:aliases:)` も呼び、答えを差分と一緒に受け箱に入れる。`SpanSession.deliver(_:unrouted:)` は、配るたびにそれを見て、空でなければ記録し、Debug では止める（§3.3 の 1。その線は差分でも安全網でもどのページにも届かない）。
- **削除の守り**: (a) 日誌の削除は生きていた id だけ、(b) 消しゴム以外で線が減ったら作り直し、1 回に多すぎる削除も同じ（§3.16。1.7 から、消しゴムの通った所の線は断らない。[R1_7_CONTRACT.md](R1_7_CONTRACT.md) §3.21）、(c) 窓に無いページへ差分を当てる道は作らない。

### 3.5 `SpanSession` と `PageSlot`、1 ページ分の呼び口の置き換え

- `PageSlot` = 今の `page`・`paper`・`pageDirty`・`capNoticedPageId`（`CalendarRootScreen.swift:154, :156, :188, :273`）をページごとに。保存の予約は **セッションに 1 本**（D8）。
- `saveAll()`: 受け箱を空にする → 各ページに安全網の merge → dirty なページを決まった順に `PageSlot.persist`（`SpanGuard` → `sync.save`）。失敗したページは dirty のまま、まとめて 1 回案内（今の「手書きを保存できませんでした」）。途中で届いた外からの更新・削除は `pendingRemote` に溜め、終わりに当てる（D6）。
- `cancelAll()`: 予約を止め、受け箱を捨て、epoch を進める（全て消す）。
- `closeWithoutSaving()`: 消して始める（H2）。`PageSlot` と受け箱を捨て、セッションに「閉じた」印を立てる。以後の `saveAll()`・保存の予約・受け箱の `deliver` は何もしない。キャンバスは外す。
- 1 ページの道は `OnePageSession`（D3 の 7）。保存の予約・`saveNow`・`applyRemote` は今の動きのまま移す。`savePaused` の印が立っている間（消して始めるの `await` から `reloadShownPage` まで）は `saveNow`・`scheduleSave` が何もしない。
- 先読み: D6。読むたびに `PageSlot` を作り、`BandMigration` をかけ、予定を読む。`sync.pagesOpened` は窓が決まったときに 1 回。
- 外から来た更新（`applyRemote` :1581-1592）: 窓のどのページでも `SpanSession.remoteUpdated` に振り分け、`PageSlot` に merge。この端末にしか無い線があれば dirty。キャンバスには「外から来た版」の数で知らせ、台帳を `reload(keepHistory: true)`。窓に無いページの更新は何もしない（次に入るときに読む）。

| 今の呼び口（1 ページ分） | 新しい道 |
| --- | --- |
| 裏へ回る・非アクティブ `scenePhaseChanged` :1245-1256（`applicationDidEnterBackground` :1253 より前） | `saveAll()` |
| `show` :1334 | `saveAll()` → 新しいセッション |
| 書き出しの前 `openExport` :2019-2020 | `saveAll()` |
| アカウントの「残す」 `chooseAccount` :2130-2132 | `saveAll()` |
| 全て消す :1869-1889 | `cancelAll()` → 新しいセッション（H3）。1 ページの道は `OnePageSession.eraseAll()`（番号を進めてキャンバスを作り直す） |
| 消して始める :2130-2141 | `await` より前に `closeWithoutSaving()`（H2）→ `reloadShownPage` の後で新しいセッション。1 ページの道は `await` の前に `beginEraseAndStart()`（`page = .empty`・`pageDirty = false`・保存の予約を止める・番号を進めてキャンバスを作り直し ↶ を捨てる・`savePaused` を立てる）、後で `endEraseAndStart()` |
| アカウントの答えの後の読み直し `reloadShownPage` :2147-2160 | 新しいセッション |
| 取り込み | 前に `saveAll()`（受け箱を空にする）、キャンバスを外した後に新しいセッション。**番号は進めない**（D7） |
| 週の始まりの切り替え `switchWeekStart` :1466-1480 | `saveAll()` → 形を替える → 新しいセッション（`weekStartSwitch` :1459-1464 の順のまま） |
| `runWeekStartCheck` の dirty なページ :1507 | `saveAll()` の後に確かめる（dirty は 0 のはず） |
| PDF `runExport` :2048 | 焦点のページの本物のページ（`page:`）と、隣から入る線（`neighborInk:`、D17） |
| `sync.onRemoteUpdate` :1190 | 1 本のまま。中で道を振り分ける |

### 3.6 キャンバス（窓・ずらし・はじき・手のひら）

- 窓 = 焦点の前後 R ページ。B-1 の窓（週/日のページ数。B_DESIGN.md:496-513）: iPad 11 縦 5/7・横 7/9、13 縦 5/7・横 7/9、mini 縦 5/5・横 7/9、iPhone 縦 5/5・横 7/9（P-B6 イ。上限なしなら 9/15）、Duo 内側 5/7（1.4 で確かめる）。
- `contentSize` = 帯 × 倍率。紙が画面より狭い今の中央寄せ（`applyInsets` :1280-1289）は、帯では左右の余白を出さない（帯が画面より広い）。`alwaysBounceHorizontal`（:626）は新しい道では true。
- **ずらす条件**: ペンが離れて落ち着いた後（`isUsingTool`・`isSettling` :408-409）、指が離れ、慣性も止まり、ピンチ中でなく、投げなわの選択が無く、シートが出ていないとき。scroll の delegate に `scrollViewWillBeginDragging`・`WillEndDragging`・`DidEndDragging`・`DidEndDecelerating`・`DidEndScrollingAnimation` を足す（今は無い）。止まりの取りこぼしに備えて 0.5 秒の見張りのタイマー。
- **ずらしの手順**（B_DESIGN.md:194-201）: 受け箱を空にする → 出るページの安全網と保存（**失敗したらずらさない**）→ `pruneHistory` → `SpanComposer` で入るページを足す → `ledger.reload(keepHistory: true)` → `relayout`（B-1 は全部作り直す）→ `contentOffset.x` を「ページ数 × W × 倍率」だけ戻す（11 インチ縦の一覧で週 696 pt・日 396 pt）→ 版つきの `PaperViewport` を同じターンで見出しへ → 入るページの予定と `pagesOpened` → 手順の間に溜めた `pendingRemote` を当てる（D6。出るページの保存の `sync.save` が同じ呼び出しの中で `onRemoteUpdate` を呼びうる、`SyncEngine.swift:165-168`）。
- **今の守りを残す**: page と layout の id の門（:836）、`resetScroll` の間は画面と台帳を比べない（:1890、:1733）。ずらしでは `resetScroll` を立てない代わりに、ずらしの間は `isApplyingDrawing` を立てて、古い絵と新しい台帳を比べない（`testAPageChangeDuringTheSettleWaitCopiesNothingIntoTheNewPage`、`InkCanvasViewTests.swift:2570` と同じ考えのテストを足す）。
- **はじき**（P-B5 ア）: `scrollViewWillEndDragging` で、一覧の倍率では隣のページの境目に行き先をそろえる。ゆっくりなら止まった所。止まった所がページの端から画面の幅の 6% 以内ならそろえる。
- ◀ ▶: ちょうど 1 ページすべる（境目を真ん中にしていたら、真ん中のまま 1 ページ）。「今日」: 窓の中ならすべる、遠ければ開き直す（今の `revealRect` :1392-1397 を使う）。
- **手のひら**（B_DESIGN.md:354-360）: Pencil が触れている間と離してから 0.5 秒は、`gestureRecognizerShouldBegin` で横の動きの始まりを断る（`InkTouchObserver` の Pencil の数を使う、:1795-1833）。判定は純粋な関数 `horizontalPanMayBegin(pencilsDown:lastPencilUp:now:)`（§2.1）にして XCTest で固定する（XCTest では Pencil の触れを作れないため）。見張りのタイマー（0.5 秒）も `sleep:`・`clock:` を受け、テストでは `TestSleeper` で進める（本物の sleep は 1.2.2 の CI の揺れの元だった、`build.yml:364-368`、R1_2_3 §4）。一覧では動き出しに約 24 pt 要る。`majorRadius` の大きい接触を数えない案は【推論】なので、試作で確かめてから入れる。
- 回転・Split View では、止まったときに窓を決め直し、焦点のページを保つ。
- **iPhone 横の一覧の上限**（P-B6 イ、11/18）: 横の道の iPhone 横で、一番縮めた倍率と開いたときの倍率は、横に並ぶのが週 3・日 5 ページまで（`SpanPlan.zoomBounds`。窓は週 7・日 9、終日帯のレーンが多くても広げない）。向きは紙の領域の形で決めるので、回転の配置で先に倍率が変わり、窓は止まった後に決め直す（倍率はもう跳ばない）。高さ 0 の最初の 1 こま（まだ測っていない紙の領域）には上限を付けない。上限の倍率が横の道の「一覧」（`zoomedIn`・紙の領域を測った後の見出しと終日帯の倍率・24 pt の動き出し・はじき）。iPad・iPhone 縦・1 ページの道は変えない。
  - **開く高さ**（リードの決定、11/18）: 上限ありの一覧には 1 日（24 時間）が入らない（約 12 時間）。そこで、上限ありの一覧で**今日のページを開くときは、拡大したページと同じく今の 1 時間前から**開く（`PageNavigation.initialScrollY` を `initialPaperOffset` の y に渡す。凍結の行は増やさない）。ほかのページは今までどおり 0:00 が上。
  - **「今日」**（同じ決定）: 今日のページがもう焦点のとき、今の線が見えている所の外なら y だけを今の 1 時間前へ動かし（`.reveal`）、見えていれば何もしない。「見えている所」は画面の上の端から下の余白（丸いボタンの分、`bottomClearance`）の上まで。画面は紙の y を知らないので、画面は「今の 1 時間前と今の線」の頼み（x の無い矩形、`InkCanvasView.nowLineRevealRect`）を渡し、横の道のキャンバスが自分の y で決める（凍結の行は横の道の中だけ。1.1.1 の「いちばん少なく動かす」reveal には任せない。見直しの PB6-RV-I1）。紙がまだ動いている間（はじいた後の吸い付き、◀ ▶ のすべり）は何もしない（吸い付きをページの間で止めないため。PB6-RV-I2）。窓の中で焦点でなければ横にすべり、遠ければ開き直す（上の開く高さで）のは今のまま。見直しの J7（一覧の倍率で今日のページが焦点のときの「今日」は何もしない）は一覧に 1 日が全部入る前提だった（M7C.md）ので、上限ありではこの形にする。試作（0:00 から開き、「今日」は無かった）と違うので、§11.3 の行 14 で本人に開く高さと「今日」の感じを聞く。

### 3.7 画面（題名・remember・評価の印）

- 焦点 = 画面の真ん中の x を含むページ。境目を 6% 越えてから切り替える（§3.16）。題名は今の `PageNavigation.title`（:110-140、`weekStart` を受ける）。`remember()`（:1400-1406）は止まったときの焦点。
- 評価の依頼（1.2.1）: D20。年齢の確かめ（1.2.2）の `ageRangePenDownAt`（:910）と `ageRangeInkIsRecent`（:2401-2407）は、差分の時刻で `lastInkChangeAt` を立てれば今のまま働く。
- 線の予算と上限の案内: D21。ページ id ごとに 1 回（今の `strokeBudgetReached` :933-950、:952-957 の考え方）。

### 3.8 週・日の紙、固定見出し、終日帯

- 週（B_DESIGN.md:297-304）: どの週も 1,400 × 1,920 lu（週のメモが入れば 24 時の下に extra。§5）。見出しは「その週の最初の日の月」。夜中をまたぐ線は斜め。
- 日（B_DESIGN.md:306-312）: 自由メモ extra は窓でそろえる（D16）。上限 6,000 lu はページごと。ダブルタップは何もしない（今のまま）。
- 固定見出し: `PaperRow`（`StickyHeaderView.swift:359-400`）に窓のページの列を原点付きで並べる。
- 終日帯: `AllDayBandEngine` に「日の並び」を受ける口を足し、窓の全部の日をまとめてレーンを詰める（週ごとに詰めると、週をまたぐ予定のレーンが境目で入れ替わる）。レーンの数は横に動いている間は変えず、セッション中は減らさない。
- 予定はページごとに読む（`[pageId: [LayoutEvent]]`、1 回の述語は 4 年未満、焦点を先に、`EKEventStoreChanged` では焦点から順に読み直す。`EventStoreModel` :105-147、`EventKitService` :126-170）。

### 3.9 週の始まり（M7B_CONTRACT §10.6 の 6 行）

1. `SpanPlan` は `weekStart` を受け、番号と id の往復を両方の形で確かめる。
2. `SpanGuard` の書く形の `w-` は月曜と日曜の両方。
3. 見出しは「その週の最初の日の月」。日曜始まりの境目は土曜 → 日曜（並びは「土 │ 日 月 … 土」）。
4. 週の始まりを切り替えるときは `saveAll()` してから新しいセッション。`SpanSession` は形ごとで、**1 つの窓に 2 つの形を混ぜない**（K-11 の 6）。セッションの id にも週の始まりを入れる（今の `canvasIdentity` と同じ）。
5. 古い端末の表に K-11 の行（§6.5）。
6. 週の帯の fixture を日曜でも 1 組（§6.3）。月は 1.3 では 1 ページの道なので、月の帯の fixture は 1.7。

### 3.10 取り消し・投げなわ・消しゴム・予定

- ↶ は窓全体で 1 本の履歴（今の 200 歩、`InkLedger.swift:152`）。ページが窓から出るときは `pruneHistory`。全て消す・消して始める・取り込み・開き直しでは新しいセッション（履歴は捨てる。番号を進めるのは全て消す・消して始めるだけ、D7）。
- 投げなわ: 帯の上で選べ、ページをまたいで動かせる（元に墓標・行き先に新しい id、K-2）。**選んでいる間はずらさない。** 動かせる範囲（`LassoGeometry.clampedMoveDelta`、:194-206）は帯の端まで。
- ページをまたぐ操作（投げなわの移動、↶ の写し）は、行き先のページを先に保存する（D8）。
- 消しゴム（.vector）: 隣のページの線も消せる。⑥ の数え方（:1931-1944）・日付のタップの `undoEraserTap`（:1562-1578）・指の点消し `recentAdds`（:1599-1646）は窓全体の台帳で働く。
- 予定ツール・「予定にする」（:1691-1767）: 行き先は `SpanLayout.eventTarget` で決める（段 0）。予定を作った後に線を消すのは、`EventEditorRequest.pageId` が窓の中のページのとき（今は表示中のページと同じとき、:9-19, :1837）。

### 3.11 PDF・書き出し・取り込み

- PDF（「このページ」）: 焦点のページの本物のページの線（`page:`）と、隣のページから入ってくる線（`neighborInk: [SpanPDFInk]`。前置を外した線と、焦点のページの座標に直した持ち主のマスの矩形。紙の中の部分だけ描く）を描く（D17）。日の自由メモ（`paperRect` :57-73 の判定）は、入ってくる線も数える。仮想ページは渡さない。`SpanGuard.checkForTransfer` は `page:` にだけかける（隣の線は `InkPage` でも保存の型でもないので、保存・同期・書き出しに渡る口が無い）。
- 書き出し（JSON v1）: `saveAll()` の後に store から読む（今と同じ）。形は変えない。入口で `SpanGuard.checkForTransfer`。
- 取り込み: 前に `saveAll()`、後で新しいセッション（番号は進めない、D7）。入口で `SpanGuard.checkForTransfer`（前置名と `span~` を断る。F2 の「知らないページ id も運ぶ」を壊さないため、書く形の確かめはしない）。

### 3.12 写真モード

- 引数を付けなければ、今の写真と compat11 の `screenshot-*.json` は 1 バイトも変えない（K-7）。
- 写真モードの既定は「オフ」（1 ページの道）のまま。利用者の既定は「オン」なので、UI テストと写真は新しい道でも回す（§10.3、§10.5）。
- 新しい引数は S5 で作る（11/20 の見本の画像は試作の画面から撮る、§4.5）。B_DESIGN.md:468 の 6 つ: `--screenshot-span on|off`、`--screenshot-offset-x <ページ数>`（例 −0.5 で境目を真ん中に）、`--screenshot-span-shift`（ずらす前と後の組）、`--screenshot-single-page`（古い版の見え方）、`--screenshot-span-guide`（初めての案内の札）、`--screenshot-week-memo`（週のメモの形）。
- 窓の隣のページの見本は、ページごとに違う id にする（今は週・月・日・年とも、ページに関係なく同じ id、`ScreenshotMode.swift:510-577`）。焦点のページの見本は今と同じ（`testDemoPageIdsMatchTheNavigation`、`ScreenshotModeTests.swift:52` は残す）。
- 写真モードのエンジンは今どおり何もしない版（`SyncEngine.swift:19-30, :58-63`）。

### 3.13 iPhone と iPad

- iPhone の「指でも書く」は既定でオン（`CalendarRootScreen.swift:1172-1176`）。指 1 本で書き、横は 2 本指（PencilKit の `.anyInput`、`InkCanvasView.swift:635, :864-867`）。iPad はオフが既定で、指 1 本で横に動く。
- iPhone の初めて開くページは週（:421）なので、iPhone では初めての案内が一番大事。
- 幅 600 pt 未満の 2 段の見出し（:307, :611-620）は、焦点のページの題名で今のまま。
- アプリは窓 1 つのまま（`UIApplicationSupportsMultipleScenes` を入れない。入れると K-3 が破れうる。`project.yml:88-110`）。

### 3.14 設定「ページ」と初めての案内

- 設定の節の並び（`SettingsScreen.swift:171-184`）で、`inputSections`（:180）と `syncSection`（:181）の間に節「ページ」。1 行「前後のページを横につなげる」（既定オン）。脚注は §8.1 の文。
- 初めての案内（B_DESIGN.md:290-295）: 横につないだ種類を更新後に初めて開いたとき（端末ごと・種類ごとに 1 回）、紙の上の端（終日帯のすぐ下）に札。8 秒で消える。触れても消える。写真モードと設定オフでは出さない。文は §8.1。

### 3.15 重さの守り（B-1 の分）

- ずらしは止まった後だけ。書いている手は止めない。
- 読む前にファイルの大きさから本数を見積もる（`SpanPlan.estimatedStrokes`）。読んだら実数に置き換える。
- 窓の線の合計が上限（D18）を超えたら、段 2: その種類だけ 1 ページの道に戻し、1 回だけ案内（§8.1 の文）。段 1（見るだけの外側）は 1.8 で。
- 試作版で測る（§4.6）。

### 3.16 決めた数字（KitChecks か XCTest で固定）

| 数 | 値 | 元 | 固定する所 | 試作で変えうる |
| --- | --- | --- | --- | --- |
| 焦点の切り替えのヒステリシス | ページの幅の 6% | B_DESIGN.md:181（5〜8%） | KitChecks（SpanPlan） | はい |
| はじきでそろえる近さ | 画面の幅の 6% | :276 | KitChecks | はい |
| 手のひらで横の動きを断る時間 | Pencil を離してから 0.5 秒 | :355 | XCTest（`horizontalPanMayBegin`） | はい |
| 一覧での動き出し | 約 24 pt | :356 | XCTest | はい |
| 初めての案内 | 8 秒 | :291 | XCTest | いいえ |
| 多すぎる削除 | 1 回に 50 本を超える、または窓のあるページの生きている線の半分以上かつ 20 本以上（数えるのは 1.7 からも変化の全部。断るのは、消しゴムの通った所に無い線だけ） | :213 | XCTest | はい（試作で測る） |
| 窓の線の上限 | iPad 20,000 本、iPhone 12,000 本 | :522、P-B9（1016 本） | KitChecks | はい（試作で測る） |
| 本数の見積もり | ファイルの大きさ ÷ 0.25 KB | :519 | KitChecks | いいえ |
| 保存の予約 | 1.5 秒（今と同じ） | `CalendarRootScreen.swift:2520-2527` | XCTest | いいえ |
| 見張りのタイマー | 0.5 秒 | この契約 | XCTest | いいえ |
| 先読みを外へ出す条件 | 1 ページの読み込みが 16 ms を超える | D6 | 試作の計測 | — |
| iPhone 横の一覧の上限 | 週 3・日 5 ページ（年 3。1.8 で決め直す） | B_DESIGN §3.1・§6.2、本人 11/18 | KitChecks | いいえ |
| 上限ありの一覧で今日のページを開く高さ・「今日」で動く先 | 今の 1 時間前（`PageNavigation.initialScrollY`。拡大したページと同じ）。ほかのページは 0:00 | リードの決定 11/18（§3.6） | XCTest（役 A） | はい（§11.3 の行 14 の感想で） |

- 試作で数を変えたら、M7C.md に元の数と測った値を書き、KitChecks とテストの数を同じ commit で直す。
- 時間の数（1.5 秒・0.5 秒・8 秒）を固定する XCTest は、本物の sleep を使わない。`SpanSession`・`OnePageSession`・`InkCanvasView` の新しいタイマーと `SpanGuideView` の 8 秒は、`SyncEngine.init` と同じ `sleep:`・`clock:` の引数を取り（既定は本物）、テストは `TestSleeper`（R1_2_3.md:157-162 の注意を守る）で進める。

---

## 4. 段 0（B-1 を作り始める前の分）

段 0 は B_DESIGN.md:604 と :913 のとおり 1.3 の中。今の木には予定のドラッグも予定の ↶ も無い（`isDraggingEvent`・予定の取り消しは grep で 0 件）ので、予定の 2 つは「口」と「印」だけ（D23）。

### 4.1 紙の外の点を切らない・捨てない約束（1.3 から全部の版）

- 紙の外の点を持つ線を、**読み込み・merge・書き戻し・投げなわ・取り込みのどこでも捨てない・切らない**（B_DESIGN.md:420）。座標の上限 ±100,000 lu（`InkStroke.swift:25`）の中なら、点は持ち主のマスからの相対のまま残す。
- 捨ててよいのは、今と同じく「その端末で新しく書いた、中心が帯（1 ページの道では紙）の外の線」だけ（M4C-25、`InkCanvasView.swift:1979-2017`）。
- 古い端末の投げなわは、紙の外の枠を内向きにしか動かさない（`LassoGeometry.swift:191-206`）ので、押し戻しや切り取りは起きない（【コード】）。

### 4.2 はみ出す線の fixture（§6.3 で読む）

- 週は左へ 300 lu（日曜の夜 → 前の週へ）、日は右へ 300 lu と extra の帯（自由メモ）、1.3 では使わないが後の版のために月（右へ 250 と memo）、年（12 月から右へ 288、1 月の x < 0）も同じ commit で入れる（B_DESIGN.md:405, :686）。1.3 から後のどの版でも緑であること。
- S1 では、TegakiKit の部品の道（`SpanComposer` → `PageDelta` → `InkPage.add`/`remove`）を通す KitChecks のコードで作る。S5 で `testSpanSessionWritesTheCompatSpanShapes`（§6.3）がアプリの保存の道（`PageSlot.persist` まで）で作り直し、1 バイトずつ比べる。違ったら、その commit で fixture を置き換えて理由を M7C.md に書く（どちらの道が正しいかをリードが確かめる）。

### 4.3 予定の行き先を「ページ・マス」で受ける口

- `SpanLayout.eventTarget(at:)` は、点の下のページ id と局所座標を返す純粋な関数（TegakiKit、S1）。窓 1 ページのときは、今の `layout.eventRange`（週 `WeekLayoutEngine.swift:151-157`）と同じ答え（KitChecks）。
- 1.3 では、予定ツール（`eventRectFinished` → `newEventPlan`、`CalendarRootScreen.swift:1691-1727`）と「予定にする」（`convertSelection` :1757-1767）が、新しい道でこの口を通す。境目をまたいで予定ツールで描いた枠は、枠の中心のページの日で作る。**画面へのつなぎ込みは S5**（試作を上げた後。ふつうの画面のコードは試作のビルドまで変えない、D12）。
- 1.5（指で予定）は、予定のドラッグの行き先をこの口で受ける（別のページでもよい形）。

### 4.4 取り消しの組の印（S4 から。試作を上げた後）

- 台帳の履歴の 1 歩に「触れたページ id の組」と「組の印（`group: UUID?`）」の場所を作る。`pruneHistory(touching:)` は、触れたページが窓から出る歩と、それと同じ組の歩を一緒に捨てる。
- `InkLedger.swift` は凍結の表のファイルなので、試作のビルドを TestFlight に上げた後（S4）に始める（D12。試作のビルドに入る台帳は 43fe366 のバイトのまま）。
- 1.3 で印を付ける操作は、ページをまたぐ投げなわの移動だけ（元と行き先の 2 ページ）。1.5 で予定の取り消しと手書きの組に使う。
- 1.5.1 の「予定と一緒に動く手書き」は台帳の `moveStrokes`（:495-522）を通す約束を、M7_PLAN §4.4 に書いた（行き先が別のページでもよい形）。

### 4.5 見本の画像（11/20 ごろ。本人に 1 枚の確認ページで）

- **撮る画面は試作の画面**（`#if SPAN_PROTOTYPE`）。ふつうの画面には 11/20 の時点で帯の描画が無い（B-1 の本体は S5 から）。`span-shots` のジョブで `SPAN_PROTOTYPE` 付きのビルドを別の DerivedData で作り、試作のビルドだけの新しい引数 `--screenshot-prototype <場面>` で撮る。§3.12 の 6 つの引数は S5 で作り、1.3 の写真（§10.5）はそれで撮り直す。
- 撮るもの:
  - 週と日の帯で、境目を真ん中にした写真（またぐ見本の線つき）: iPad 11 縦、mini 縦、13 縦、iPhone 縦・横。**iPad の横は CI では撮れない**（iPadOS は向きの要求を無視するので iPad の写真は縦だけ、`build.yml:462-465`）。iPad の横の窓の大きさ（V と R、§3.6）は KitChecks で固定し、見た目は試作と §11.3 の本人の確かめで見る。
  - 日曜始まりの週の帯 1 枚。
  - iPhone 横の一番縮めた形（P-B6 ア、今のまま）と、比べのための「上限あり」。
  - 一覧（P-B10 ア、今の 1 ページまで）。
  - 古い版の見え方（試作の「1 ページずつ」の切り替え、iPhone と iPad）。→ §6.5 と新機能の文の 1 文の根拠。
  - 初めての案内の札。
  - 週のメモの形（罫線だけ／日の自由メモと同じ方眼の 2 つを並べて。既定は罫線だけ）。
- 月の 3 通り（P-B3）と年のそろえは、1.7・1.8 の契約の前に撮る（0c-20）。
- 確認ページは全部の写真がそろってから 1 回で書き、頭に「見本の画像（1.3 の前）・commit」を書く（書きかけの HTML は本人の画面に開くため）。iPad の横が無いことも書く。
- 本人の答えが無くても進める（おすすめのまま）。

### 4.6 試作版（11/21 ごろ。TestFlight の内部テストだけ）

> **記録（S6、2026-11-19）**: 試作は 11/12 に TestFlight へ上げた（ビルド 24、M7C.md の S3）。S6 で試作のソース（`Span/SpanPrototype*.swift`・設定 › 情報 の入口・`prototype.*` の文）、そのテスト（`PrototypeIsolationTests`・`SpanPrototypeInteractionTests`）、CI のジョブ span-shots (1.3 prototype)、`testflight.yml` の入力 `span_prototype` とその関門（`tools/span/prototype_gate.py` ほか）を消した（§11.1 の 4）。この節と D12、試作のビルド・テスト・ジョブを書いたほかの所（§4.5 の撮る画面と `--screenshot-prototype`、§10.2 の T の行と `PrototypeIsolationTests` の走らせ方、§10.5 の段の (1)、§10.6 の build-and-test の `SPAN_PROTOTYPE` の検査・span-shots の行・testflight.yml の行、§12.2 の S3、§13 の試作の行）は記録で、もう作れない。作り直すときはタグ `r13-proto-1` から作る。

- 中身: 週の帯（窓・ずらし・はじき・境目の書き込み・手のひらの手当て）と重さの計測（数を画面の隅に出す）。週のメモの欄も入れる。iPhone 横の「今のまま／上限あり」の切り替え。台帳とキャンバスは試作専用の写し（`SpanPrototypeLedger.swift`・`SpanPrototypeCanvas.swift`、D12）で、凍結の表のファイルは 43fe366 のまま。
- 測ること（B_DESIGN.md:581 に足した）: 窓 2,500・10,000・25,000 本の差し替えの時間・ちらつき・メモリ、最大倍率 × 一番広い窓（iPhone 横の日、紙の高さ 8,400 lu × 15 ページ）の描画とメモリ、ずらした瞬間のメモリの山、ペンを離すたびの主スレッドの止まり、消しゴムの 1 回の変化で消える線の数、1 ページの読み込みの時間（D6 の 16 ms）。
- **本人のデータと iCloud から作りで切り離す**（B_DESIGN.md:582-586、D13）:
  - (a) 保存するページ id は `proto-` で始まるものだけ（`SpanGuard.prototype` が `proto-` 以外を断る）。ただし **窓は本物の id で組む**: Kit の `SpanPlan`・`SpanComposer`・`SpanLayout` は本物の形の id（`w-…`）しか読まないので、試作は (b) の一時フォルダの `proto-<id>` のページを `<id>` として窓に入れ、試作の `PageSlot` が保存のときに `proto-<id>` に戻す。そのため `SpanGuard.prototype` は、`proto-<id>` のページでは `<id>|` をそのページ自身の前置として外し（`proto-<id>|` と同じ扱い）、ほかのページの前置（本物の id も `proto-` も）は落とす（KitChecks で固定）。試作が読み書きするのは (b) の一時フォルダだけなので、本物の id で組んでも本物のページには触れない。試作の台帳の写しも、id を作る 3 か所の全部で持ち主の前置つきの id を作る（§3.3 の 1）。
  - (b) 一時フォルダの `InkPageStore(directory: <一時>)`・`SyncStateStore(fileURL: <一時>/state.json)`・`InMemoryCloudDatabase` で作り、`start()` しない `SyncEngine`。試作の画面からは `SyncEngine.shared` と本物の `InkPageStore` が見えない作り（引数で渡す）。予定は写真モードの見本の予定だけで、EventKit に書かない。
  - (c) `sync.onRemoteUpdate` には触らない（1 本だけの差し替え式、`CalendarRootScreen.swift:1190`）。
  - XCTest `PrototypeIsolationTests`（4 本）: 試作を開いて書いて閉じた前後で、**本物の ink フォルダの全部のファイル（ページのファイルと `state.json`）の名前と SHA-256 が同じ**・`shared` の `save` と `pageOpened` が呼ばれない・`shared.onRemoteUpdate` が同じまま・`SpanGuard.prototype` が本物の id を断る。中身は `#if SPAN_PROTOTYPE` の中だけなので、ふつうのビルドでは 0 本になる。そこで `span-shots` のジョブで `SPAN_PROTOTYPE` 付きの宿主を別の DerivedData で作って `-only-testing:TegakiCalendarTests/PrototypeIsolationTests` を走らせ、**走ったテストの数が 4 以上で失敗 0** を確かめる（§10.6）。
- コンパイルの条件 `SPAN_PROTOTYPE`（D12）。入口は 設定 › 情報 の一番下の「横につなげる試作」（試作のビルドだけ）。ふつうの画面とデータのコードは 43fe366 と同じ。それを S3 の関門で機械で確かめる（§12.2）: 凍結の 18 ファイルの `shasum -c`（43fe366 の表で）、`git diff 43fe366 -- Sources/TegakiCalendar` の範囲、J-4 の日本語の写真が 43fe366 と同じ。結果は M7C.md に書く。
- 版は 1.3、ビルドは次の run（今の見込みは 24）。後で本物の 1.3 を出すときに取り違えないよう、試作のビルドの番号を M7C.md に書き、提出のスクリプトは版に付けるビルドが試作の番号でないことを確かめる。試作のビルドは、次のふつうのビルドが TestFlight で使えるようになって（VALID）から期限切れにする（先に切ると本人のアプリが開けなくなる、R1_2_2.md:925）。
- **本人の手順**（試作を渡すときにこのまま送る）:
  0. **11/20 までに**: iPad Pro 13 と iPad mini で、TestFlight を開き、てがきカレンダー › 「自動アップデート」をオフにしてください。この 2 台には試作を入れません（Pro 13 は 1 月の確かめで「古い版の端末」として使います）。
  1. 試作を入れるのは **iPad Air 11 と iPhone の 2 台だけ**です。TestFlight の自動アップデートがオンなら、試作は自動で入り、ふだんのアプリと入れ替わります。オフなら TestFlight で「アップデート」を押します。
  2. 試作のふつうの画面は、今の版（1.2.3）と同じ動きです。いつもの手書きと iCloud をそのまま使い、ふだんどおり書いてかまいません。
  3. 設定 › 情報 のいちばん下の「横につなげる試作」を開きます。見本の週が出ます。ここで書いたものは、どこにも保存されず、iCloud にも送られません。
  4. 試してください: ① 指で横にすべらせる・はじく（となりの週で止まるか）② Apple Pencil で書きながら手のひらを紙に置く（紙が横にも上下にも動かないか。一覧でも、拡大しても）③ 境目をまたいで書く ④ 右上の「線の数」で 2,500・10,000・25,000 本を選んで、横に動かしたときの引っかかりやちらつき ⑤ iPhone を横にして一番縮める（「今のまま」と「上限あり」を切り替えて）⑥ 週の下へすべらせて、メモ欄に書く（手のひらを置いても紙が上下に動かないか）。
  5. 気になったことがあれば教えてください（はじいたときの好み、手のひらで紙が動いたか、重さ、「今のまま」と「上限あり」のどちらがよいか）。**試作が届いた後の最初の土日の、次の水曜まで**（11/21 に届けば 11/25）に答えが無ければ、おすすめのまま進めます。
  6. 戻し方: 次の TestFlight のビルド（ふつうの版）が届くと、自動で入れ替わります。App Store の版に戻したいときは言ってください（戻し方はそのときにお送りします。アプリを消さずに戻せるかは【未確認】なので、自分で消さないでください）。
- だめなとき（ちらつく・重い）は、B_DESIGN §6.3 の「固定の座標」の案に寄せてから B-1 の本体に入る。その判断は M7C.md に書き、§0 のまとめの日にちを直して本人に知らせる。

---

## 5. 週の下のメモ（1.3 の最後の部品）

### 5.1 関門（1/15）

- 横につなげる本体（§1.5 の表の 1〜11 と、12 のうち提出の commit での凍結の表の作り直し（§6.4 の手順 4）を除く分。手順 4 は関門の後の S6 なので、入れると関門は決して満たせない）が 2027-01-15 までに `r13` で全部のジョブ緑にならなければ、週のメモは作り始めず、1.4 の後の小さな版（1.4.1。ペンの色・メモ欄の紙と同じ版）へ回す（PLAN_WEEK_MEMO.md:11-12, :50-51）。
- 1/15 にメモを始めた後で 1.3 が 2/15 に間に合わなくても、メモは横つなぎと一緒に出る。
- 試作版と見本の画像には、関門の前でもメモを入れる（形を選んでもらうため）。試作は `proto-` の中だけなので、本人のデータに週のメモは残らない。

### 5.2 中身（PLAN_WEEK_MEMO.md:29-61）

- 新しいページは作らず、`w-` のページの中のマス `extra`（K-1 の安全な名前）。線・`v`・書き出し v1 は変えない。凍結の InkModel は変えない。
- `PaperGrowth.tail` に週を足す（:92-121）。`WeekLayoutEngine` に extra（高さ = `PaperGrowth.tailHeight`、空でも 6,000 lu）。週の紙は 1,400 × 約 7,920 lu。
- 週の一覧は 24 時間（1,920 lu）に直す（K-6。直さないと一覧がとても小さくなる）。
- `WeekPaper` の今日・土日の色と時刻の列の線は 24 時で止める。形は罫線だけの白紙（Q2 A）。**罫線は日の自由メモと同じ関数で描く**（`DayPaper.swift:83-118` の `drawExtra` の罫線の部分を、週と日で使う共通の部品に出す。PLAN_MEMO_PAPER.md:102 と §5.2 の共通の部品。1.4.1 で紙の柄を切り替えるとき 1 か所で済む）。
- メモの中では予定を作らない（日の自由メモと同じ守り）。
- PDF は、メモに手書きがあるときだけメモを含める（隣から入る線も数える、D17）。
- **2 本の道の両方で作る**（設定オフでも週の紙の形は 1.2.3 と変わる。台帳とキャンバスの道は同じ）。新しい道では窓の中で下の端をそろえる（D16、日と同じ部品）。
- 週の始まりの形ごとに別のメモになる（K-11 の 6。切り替えて戻すとまた出る）。
- 1.2 までに投げなわで 24 時の下へ動かした週の `grid` の線（あれば）は、メモ欄の上に見えるようになる（線は時間の欄のまま。消えない）【未確認】。互換の fixture に 1 本足す（§6.3）。（注 11/18、週のメモの段: 閉じた。1.0〜1.2.3 の投げなわは、選んだ線の枠を紙 1,400 × 1,920 の中に留める（`LassoGeometry.clampedMoveDelta`）ので、投げなわで 24 時の下へ動かした週の線は無い。24 時の下にかかる週の `grid` の線は、24 時をまたいで書いた線（中心は 24 時より上）と、Web 版の取り込みか手で直したファイルの線だけ。どちらもメモ欄の上に見え、消えない（互換の fixture 4 の、24 時をまたいで書いた `grid` の線 (e) と、中心まで 24 時の下にある手で書いた `grid` の線 (a) で確かめた。記号は `TegakiKit/Tests/CompatSpanFixtures/CompatSpanFixtures.swift` の 4 の注のもの。閉じた理由は [M7C.md](M7C.md)「週のメモ（§5）の計画」）。）
- 文: 画面の新しい文は要らない見込み（「自由メモ」と予定を作れないお知らせは 10 言語の訳がある）。SUPPORT（日本語・英語）の「日のページの 24 時の下の自由メモ」の 2 段落を「日と週のページの」に直し、英語は逆翻訳で確かめる。`tools/l10n/source/app-U.json` の comment（:2271, :2287）の「日のページの」を直す。新機能の文に 1 行。（注 11/18、週のメモの段で直した: app-U.json の `toast.eventBelowDay`・`toast.growthCap` と app-P.json の `paper.freeMemo` の comment。行は今は :2365・:2381。`paper.freeMemo` の `where` も、字を読む `Paper/FreeMemoPaper.swift` に直した（週のメモの見直し）。）

---

## 6. データ互換

### 6.1 保存の形（変えない）

- 新しいページ id・マス名・線の項目を作らない。`v` と書き出し `tegaki-app-export` v1 を上げない（K-5）。週のメモの `extra` は K-1 の一覧にある名前。
- またいだ線は、外接矩形の中心の x が入るページ（半開区間、ちょうどは右）に 1 本で保存（D15）。点は持ち主のマスからの相対で、切らない（§4.1）。
- **仮想の名前（`span~…`・`<pageId>|…`）は端末のメモリの中だけ。** 保存（`PageSlot.persist`）・取り込み・書き出しの入口と、PDF の `page:` で `SpanGuard`（Release でも）。
- **保存で違反を見つけたときも、ページ丸ごとは断らない**（断ると、そのページにその後書いた線がアプリの終わりに全部消え、見張りが線を失う道になる）。違反した項目だけを直して残りを保存する: 前置がそのページ自身なら前置を外す（`stripped`）、ほかのページの前置名と `span~` の項目は落とす（`dropped`。正しい持ち主へは差分と安全網で届く）。直したことは記録し、Debug では止める。ページごと断るのは、ページ id が書く形でないときだけ（今の「手書きを保存できませんでした」）。
- 守る理由（契約に書く）: 前置名のマスが同じ id のまま本物のページに漏れると、F4（`InkPage.swift:207-229`）で「マス名が辞書順で大きい方」が勝つ。`w-…|grid` > `grid`、`m1-…|2026-11-01` > `2026-11-01`、`y-…|01-20` > `01-20` なので、漏れた方が merge で全端末に勝ち、どの版のレイアウトにも無いマスなので描かれない（F1）。merge では元に戻らない。仮想の id が `PageSlot` に混ざると、`pickPageId`（:236-240）で `w-`・`y-` のページの id が `span~…` に化ける（`'s' < 'w', 'y'`）。
- 書く形（`SpanGuard.checkForSave`）: ページ id が `^(d-\d{4}-\d{2}-\d{2}|w-\d{4}-\d{2}-\d{2}|m1-\d{4}-\d{2}|y-\d{4})$` に合い、`w-` の日が月曜か日曜。`strokes`・`deleted`・`unknownStrokes` の鍵と `cell` は、**前置名の形 `^(?:[dw]-\d{4}-\d{2}-\d{2}|m1-\d{4}-\d{2}|y-\d{4})\|` に当たらず、`span~` で始まらないこと**（B_DESIGN.md:248 のとおり。実在の形 20 個で 0 件、前置名 7 個は全部引っかかる【実測、V2Probe §5】）。`|` を広く禁じるのは、このセッションで作った線（差分の `added` の id とそのマス名）だけ（K-10 は 1.3 から作る名前の規則で、すでにあるデータは保証できない。取り込み・Web の線・新しい版の知らない道具の項目・手で直した JSON に `|` がありうる）。取り込みで通ったものは、保存でも必ず通る（KitChecks で固定）。

### 6.2 K-1〜K-11 とこの版での当てはめ

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3。

| 規則 | 1.3 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前は無い。週のメモは `extra`（安全な名前）。KitChecks で `BandMigration.isBandCell(extra) == false` を固定 |
| K-2 同じ id の線を付け替えない | ページをまたぐ投げなわの移動は、行き先に新しい id、元に墓標。仮想の id（前置した id）は保存の前に外し、同じ生の id が 2 ページにあれば 2 本として扱う |
| K-3 1 つのページに 2 枚のキャンバスで書かない | 窓の各ページは 1 つのセッションにだけ属す。書き戻しはページごとの差分で、丸ごと上書きしない。2 本の道で同じページを同時に開かない。窓は 1 つ（シーンは 1 つ） |
| K-4 マスの意味を変えない | 変えない。日・週の extra のそろえは位置と高さだけ |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。InkModel の既存の 7 ファイルは 1 バイトも変えない |
| K-6 伸びる紙の一覧は固定部分 | 帯の一覧も伸びる欄を除いた高さ（日 2,400、週 1,920（週のメモが入ったら）） |
| K-7 互換テストは 1.0 のコードで | **必須**（§6.3） |
| K-8 古い端末での見え方を新機能の文に | §6.5 を新機能の文と SUPPORT に（§8.3） |
| K-9 線の予算 | **持ち主のページで数える**（窓全体ではない）。15,000 本の案内・19,000 本の拒否は、そのページの id で出す（D21） |
| **K-10 名前の文字（1.3 で足す）** | 新しいページ id とマス名に `\|` と `~` を使わない。線の id に `\|` を使わない（Web の線の id には `~w1` の付いたものがあるので、線の id の `~` は禁じない）。仮想 id `span~…` と前置した名前 `<pageId>\|…` は端末のメモリの中だけで、Release でも保存・取り込み・書き出し・PDF の入口で確かめる。KitChecks で固定（`PageNavigation.pageId`・`CellKey` の作り方が `\|` と `~` を作らない） |
| K-11 週の始まりとページ | §3.9。1 つの窓に 2 つの形を混ぜない。週のメモも形ごとに別 |

### 6.3 K-7 の互換テスト（必須）

- 新しいフォルダ `TegakiKit/Tests/Fixtures/compat-span/` に次を置く:
  1. はみ出す線 4 種（§4.2）。
  2. ページをまたぐ移動（元に墓標・行き先に新しい id）。
  3. 日の extra の帯をまたぐ線（自由メモ）。
  4. 週のメモの `extra` の線（週のメモの段で）と、投げなわで 24 時の下へ動かした週の `grid` の線。（注 11/18: 投げなわでは 24 時の下へ動かせない（§5.2 の注）ので、`grid` の線は「24 時をまたいで書いた線」(e) と「取り込みの形の線（中心まで 24 時の下）」(a) にした（記号は `CompatSpanFixtures.swift` の 4 の注のもの）。fixture 4 は 3 ファイル（月曜 12-14・12-21、日曜 12-20）で、`EXPECTED_MIN` は 599。）
  5. 日曜始まりの週の帯のはみ出す線（`w-<日曜>`）。
  6. 月の重なる日の 2 つのマス（後の版のために今入れる）。
  7. **写真・文字の札の形の、知らない道具の項目**（`"tool":"photo"` で `rect`・`img` を持つ項目と、`"tool":"text"` の項目。前置した鍵のページの隣に置く。PLAN_PHOTO_TEXT.md:41, :46, :192。今の fixture は `crayon`・`tape` だけ）。横の道でも消えない・動かないこと。
- **書くのは 1.3 の本物の保存の道**: XCTest `testSpanSessionWritesTheCompatSpanShapes`（役 S、`SpanSessionTests.swift`）が、`makeId`/`ownerId`・時刻・`deviceId` を種で固定し、`SpanSession` と `SpanLayout` で 1〜6 の操作（境目をまたぐ線、ページをまたぐ投げなわの移動、日の extra をまたぐ線、週のメモ、日曜の週）をし、`SpanSession → PageDelta → InkPage.add/remove → PageSlot.persist` で一時の `InkPageStore` に書いて、compat-span の各ファイルと 1 バイトずつ比べる。違えば `TEGAKI_FIXTURE_OUT` に書いて落ちる（compat11 の `testLedgerWritesTheCompatShapes` と同じ仕組み、`build.yml:313-330`）。7 は今のアプリに作る道が無いので手で書き、1〜6 のページに混ぜて同じテストで保存の道に通す（保存の後も項目が 1 バイトも変わらないこと）。手で書いた JSON だけで緑になる道は作らない。
- 読むもの:
  - 1.0 の写し（`TegakiKit/Tests/Compat10`。`drawnIds`・`lassoCandidates`・merge・`BandMigration`・書き出しの往復）: 線の数・座標・マス名・墓標・知らない項目が変わらない。1.0 が書き戻すバイトは同じ。
  - **本物の 1.0・<1.1.1>・1.2.3 の Kit**: 新しいフォルダ `tools/span-compat/`（役 C）の `v10`・`v11`・`v123` の Probe。Probe は `TegakiKit/Tests/Fixtures/compat-span/*.json` を**全部**（月曜も日曜も）読み、線の数・墓標・書き戻しのバイト・**その版のレイアウトでの描く対象の選び方（`drawnIds`）と投げなわの候補（`lassoCandidates`）**・書き出しの往復を確かめる。v10・v11 は今の `tools/weekstart-compat` と同じ取り出し方、v123 は `git archive 43fe366 TegakiKit` で取り出す（`swift build` だけで xcodebuild は要らない。数分）。今の weekstart-compat の Probe は fixture を読まずに中でページを作る作り（`tools/weekstart-compat/v10/run/Sources/Probe/main.swift`）なので、そのままは使わない。
  - **本物の 1.2.3 のアプリの台帳**: `Real10LedgerTests`（`tools/compat10/AppTests/Real10LedgerTests.swift`）と同じ形のテストを 43fe366 のアプリで、はみ出す線・週のメモ・日曜の週の fixture にかける（`PaperGrowth.needsMoreRoom`・`resetScroll` の守り・6,000 lu の extra を持つ、今配っている台帳。日曜の週は 1.2.x だけが開いて描く）。
  - 月曜の形の fixture（1〜4、6、7。4 の日曜のファイル `w-2026-12-20` は除く）: CI で compat11 の一時フォルダに写して、`RunReal`・`RunFrozen`・`Real10LedgerTests` に読ませる（`Compat10Checks` はフォルダの `*.json` を全部読む、`Compat10Checks.swift:73-121`）。写した後に、`compat-span/MANIFEST` の月曜の行が全部一時フォルダにあることを確かめる。
  - 日曜の形の fixture（5 と、4 の日曜のファイル `w-2026-12-20`。どちらも MANIFEST の形は `sunday`）: `Real10LedgerTests` は `w-` に月曜のレイアウトを作る（`tools/compat10/AppTests/Real10LedgerTests.swift:73-91`）ので、同じフォルダに置かない。新しいターゲット `CompatSpanTests`（`Compat12Tests` の形）と `tools/span-compat` の Probe で読む。
- compat11・Compat10・Compat10Tests・CompatFixtures・`tools/compat10/EXPECTED_MIN`（225）は 1 バイトも変えない。本物の 1.0 が新しい fixture を読んだことは、`run.sh` の出力の `real N=` が「1.2.3 の N（M7C.md に記録）＋ compat-span の月曜の分の数」以上であることで見る。その下限は `tools/compat10` の外の新しいファイル `tools/compat-span/EXPECTED_MIN` に置く（§10.4）。新しい fixture が欠けたことは `CompatSpanTests` が自分の一覧（`compat-span/MANIFEST`）でも見つける。
- 1 ページの道が変わっていない証拠: `InkLedgerTests.testLedgerWritesTheCompatShapes` の `ledger-*.json` と、写真モードの `screenshot-*.json` が、作り直さずに compat11 と同じ（`build.yml:321-330`、`Compat10FixtureTests.swift:10-31`）。テストのファイル自体も 43fe366 のまま（§6.4 の `TESTS_1_2_3.sha256`）。
- 書き出し → 取り込みの往復で `==`。

### 6.4 凍結の表の作り直し（`tools/compat10/DATA_1_1.sha256`）

- **前の基準**: 43fe366 の 18 行（17 行は 1.1.1 のバイト、`Sync/SyncEngine.swift` の行だけ 1.2.3 のバイト。R1_2_3.md:134-136）。r13 で `shasum -a 256 -c` は 18 行とも OK。
- **試作のビルドまで（S3 まで）は、表のファイルを 1 バイトも変えない**（D12。試作の手直しは写しのファイルへ）。表のファイルを変え始めるのは S4（試作を上げた後）から。
- **1.3 で変えてよいファイル**（この表に無いものは 1 バイトも変えない）:

| ファイル | 変えてよい所 |
| --- | --- |
| `Sources/TegakiCalendar/Ink/InkLedger.swift` | §3.3 の 5 か所と履歴の組の印 |
| `Sources/TegakiCalendar/Ink/InkCanvasView.swift` | §3.6・§3.4・D21・知らせの引数・`horizontalPanMayBegin`・タイマーの `sleep:`/`clock:`。lint が読み始めて見つけた所の直し（手順 1）・P-B6 イの倍率の上限と上限ありの「今日」の今の線（`containerDidLayout` の 1 行と横の道の中。§3.6） |
| `Sources/TegakiCalendar/Sync/SyncEngine.swift` | 2 つの口を足すだけ（§7）。今の関数の中は、`onRemoteDelete` を呼ぶ 1 行のほかは変えない |
| `Sources/TegakiCalendar/Ink/InkOverlayView.swift` | 帯の上の投げなわに要るときだけ（動かせる範囲の口） |

- **変えないもの**: InkModel の 7 ファイル、`Persistence/InkPageStore.swift`、`Sync/InkPageRecord.swift`、`Ink/InkSnapshot.swift`、`Ink/InkTools.swift`、`Ink/InkTouchObserver.swift`、`Ink/InkTrace.swift`、`Ink/PencilInteraction.swift`。
- **自分で自分を認めるだけにしない守り**（D9）:
  - **1.2.3 の既存のテストのファイルは 43fe366 から 1 バイトも変えない**: `InkLedgerTests.swift`・`InkCanvasViewTests.swift`・`SyncEngineTests.swift`・`ScreenshotModeTests.swift`・`WeekStartLedgerTests.swift`・`CalendarRootScreenTests.swift`（`Tests/TegakiCalendarTests/`）、`PaperGrowthTests.swift`（`TegakiKit/Tests/LayoutTests/`）、`Compat10FixtureTests.swift`（`TegakiKit/Tests/Compat10Tests/`）。新しい表 `tools/span/TESTS_1_2_3.sha256`（43fe366 のバイトの SHA-256）を置き、build-and-test で `shasum -a 256 -c` する（例外は無い。`ownerId` を別の口にしたので、`testLedgerWritesTheCompatShapes` の種も変えずに済む、§3.3 の 1）。新しいテストは新しいファイル（`InkLedgerSpanTests.swift`・`InkCanvasSpanTests.swift`・`SyncEngineSpanTests.swift`・`ScreenshotModeSpanTests.swift` など、§10.2）。
  - **1 ページの道の分岐（`span == nil`）の中は 43fe366 と同じ**: 表のファイルを変える commit では、1 ページの道が通る行（`span == nil` の枝と、両方の道が通る行）の diff を、リードが 1 行ずつ見る。M7C.md に「commit・ファイル・1 ページの道に触れた行の数・触れた理由（H1〜H3・D21 の引数・タイマーの引数・P-B6 イ（§3.6）のどれか）・既存のテストの名前」を 1 行で書く。触れた行が 0 でないときは、その行を通る既存のテストの名前を挙げる。
- **手順**:
  1. **lint の読む範囲**: 今の `lint.py` は L-7・L-8・L-13・L-14 で凍結の表の全部のファイルを読まない（`tools/l10n/lint.py:51, :663-679` の `frozen_paths`・`read_code`）。1.3 で変える 4 つのファイルに入る新しいコード（たとえば `PageNavigation.pageId(` や `SpanPlan(` を `weekStart:` なしで呼ぶと、日曜始まりの人の隣のページの id が月曜の形になる、K-11）を見張るため、**lint が読まないファイルの一覧を別のファイル `tools/l10n/lint-skip.txt` に分け、そこから 4 つのファイルを外す**（`frozen_paths` はこの一覧を読む。役 C）。最初の commit（S4 の始め）で、43fe366 のバイトのままの 4 つのファイルを lint に読ませ、見つかった所があれば同じ commit で直して M7C.md に書く。
  2. 上の表のファイルを変える commit で、そのファイルの行も同じ commit で書き直す（CI を緑に保つ。ほかの行は `shasum -c` が守る）。
  3. 書き直すたびに、リードが diff を見て、許した所だけが変わったことを確かめる（上の記録の形で M7C.md に 1 行）。
  4. 提出する commit で、その commit の git の中身から、根からのパス・辞書順・注記の行なしで表を作り直す。新しい `TegakiKit/Sources/InkModel/SpanGuard.swift`・`SpanComposer.swift` を足す（20 行）。`lint-skip.txt` も同じ commit で表に合わせる（作り直した後は 20 ファイルとも 1.4 では凍結なので、lint は読まなくてよい）。1.4 はこの表で守る。
  5. CI の段の名前を「Data code frozen (re-based in 1.3)」にし、`build.yml:175-178` の注記を直す。基準の commit は M7C.md に書く。
- **1.4 から後の互換の相手**: 作り直した後の 1.3 のデータのコード（`InkLedger`・`InkCanvasView`・`SyncEngine`）は 1.1.1 と同じバイトではない。そこで、1.4 以後の手書きのデータに触れる版は、**本物の 1.3（作り直した表の基準の commit）を互換の相手に足す**（`tools/span-compat` の Probe と、アプリの台帳のテストの両方）。M7_PLAN の K-7 にも書いた。
- 2/15 の決まりで Duo の版が先になったら、この作り直しはその版の上でやり直す。1.2.4（§9）を main に入れたら、`r13` に main を取り込み、表の基準が変わっていないことを確かめる（1.2.4 は `DATA_1_1.sha256` の SyncEngine の行（11 行目）を変える。`r13` もこの行を書き直している（Y の 2 つの口と H4・G4 の直し）ので、main を取り込むときは、合わせた `SyncEngine.swift` の中身でこの行を計算し直す（M7C.md の H4 の節）。P-B6 イが書き直す InkCanvasView の行（1 行目）とは離れている。`SyncEngineTests.swift` は origin/r124 と `r13` で同じバイト（H4 の直しの後の物）なので、`TESTS_1_2_3` の行は変わらない）。
- 1.4.1（ペンの色、PLAN_PEN_COLORS.md:103 の `PencilInteraction`）は、この表を作り直した後に、その版の契約で変えてよいファイルを足す。

### 6.5 古い端末と Web 版での見え方（許す範囲）

| 変わること | 古い版（1.0〜1.2.3）の端末で | 気をつけること |
| --- | --- | --- |
| ページをまたいで書いた線 | 保存されたページにだけ出る。もう一方のページには入ってくる部分も出ない。iPhone の一覧では紙の端の先は画面の外で切れて見える。iPad の一覧で余白の上に出るか切れるかは【未確認】（§4.5 の写真で確かめる）。古い版の PDF では紙の端で切れる | 消えない・壊れない・動かない（1.0・<1.1.1>・1.2.3 の本物の Kit と台帳で確かめる、§6.3）。古い版で消すと新しい版でも消える（墓標）。古い版で投げなわで動かすと、動いた先に 1 本だけ |
| 週の下のメモ（`w-` の `extra`） | 見えない・残る（F1）。PDF に出ない。「全て消す」では消える | K-8 |
| 日曜始まりの週の帯 | 1.0・1.1.x: 日曜のページは開かない・運ぶ（F2）。1.2.x: 開いて、またいだ線は保存されたページにだけ出る | K-11。1.2.x で描く・選ぶのは 1.2.3 の本物の Kit と台帳で確かめる（§6.3） |
| 設定オフの端末（1.3） | ページは 1 ページずつ（古い版と同じ）。週のメモは見える（古い版には無い）（注 11/18、週のメモの段で直した。週のメモの計画の決めどころ 27） | 1 ページずつになることは、新機能の文の 3 つ目の点（オフにできる）と設定の脚注（§8.1 の N-3）に書く。週のメモがオフでも出ることは新機能の文には足さず、SUPPORT の「iPad と iPhone で版が違うと？」の括弧（SUPPORT.md:159・SUPPORT.en.md:164）に書いた（週のメモの計画の決めどころ 27） |

- Web 版はアプリの線を読まない（B_DESIGN.md:413。Web のリポジトリはこの作業場所に無く【未確認】）。Web からの取り込み（4 種、`WebImport.swift`）も変わらない。Web 版は変えない。

### 6.6 今ある穴 H1〜H3（1.2.3 のコードを読んで見つけた。実測はしていない）

- **H1 他の端末の「全て消す」が戻ってくる**: 記録の削除が届くとエンジンはファイルを消して `onRemoteUpdate(InkPage.empty)` を呼ぶ（`SyncEngine.swift:759-771`）が、画面は `merge(page, 空) == page` で早く帰る（`CalendarRootScreen.swift:1581-1592`）。メモリのページは線を持ったまま残り、次の保存でページ丸ごとが iCloud へ戻る。**直し（2 本の道）**: `onRemoteDelete` で、そのページを空にし、そのページの保存の予約を取り消し、↶ のそのページの分を捨てる。
  - 1 ページの道: 表示中のページなら、`OnePageSession` の番号を進めてキャンバスの識別子を変え、キャンバスを作り直す（D7）。今の `update(from:)` は同じページでは `keepHistory: true` で読み直す（`InkCanvasView.swift:857-861`）ので、作り直さないと ↶ が、同じ id のままの線を空になったページへ戻して送る（墓標の無いページでは `perform` の `.add` が id を変えない、`InkLedger.swift:417-427`）。作り直す前のキャンバスが次のターンに回した `publishPage`（`deliver`、`InkCanvasView.swift:1478-1508`）は、`pageBinding` の識別子の門（§2.1 の最後）で捨てる。
  - 新しい道: キャンバスがそのページを空にしたと確かめるまで、そのページに安全網の merge をかけない（外から来た版の数で順を守る）。
  - **この直しで失う範囲（意図した動き）**: 他の端末が全て消した後、その知らせが届くまでの間にこの端末で書いて、まだ送っていない線も消える。他の端末の「全て消す」は「全部の端末の手書きを消す」操作なので、その後に届いた知らせに従う。§15 にも書いた。
- **H2 「消して始める」の間に前のアカウントの線が送られうる**: `resolveAccountChange(.eraseInk)` は、最初の `await` の前に `store.removeAll()` を済ませて新しいアカウントを state に入れる（`SyncEngine.swift:321-333`）。その後の `await enqueueCycle()` の間（ネットワークの往復で数秒）、画面には前のアカウントのページが残り、`pageDirty` も true のまま。ここで (1) 裏へ回る（`scenePhaseChanged` → `saveNow`、:1248）、(2) ◀ ▶ でページを移る（`show` → `saveNow`、:1334）、(3) 書き出す（:2020）、(4) 本人がそのまま書く（`pageBinding` → `scheduleSave`。台帳はページ丸ごとを出すので古い線も一緒）、(5) 1.5 秒の保存の予約が走る、のどれかが起きると、前のアカウントの線が空になった store に書かれ、dirty の印が付いて新しいアカウントへ送られる。G1〜G3 で守っている「2 つのアカウントのデータを混ぜない」が画面の側から破れる。**直し: `await` の前に画面を閉じる**。1 ページの道は `beginEraseAndStart()`: `page = .empty`・`pageDirty = false`・保存の予約を止める・番号を進めてキャンバスを作り直す（↶ も捨てる）・`savePaused` を立てる（`reloadShownPage` の後の `endEraseAndStart()` まで `saveNow`・`scheduleSave` は何もしない）。新しい道は `closeWithoutSaving()`（`PageSlot` と受け箱を捨て、以後の `saveAll` と予約を空振りにする。§3.5）。
- **H3 「全て消す」「消して始める」の後も ↶ が残る**: キャンバスの識別子は変わらず、`update(from:)` は `keepHistory: true` で読み直す（`InkCanvasView.swift:857-861`、`InkLedger.swift:417-427`）。空のページには墓標が無いので、↶ で消した線が同じ id で戻り、送られる。**直し**: 1 ページの道は `canvasIdentity` に画面の番号（D7）を足してキャンバスを作り直す。新しい道は新しいセッション。
- テスト: §10.2 の `ScreenEraseTests`（`OnePageSession` と `SpanSession` を、一時フォルダの `InkPageStore` と `InMemoryCloudDatabase` の上の live のエンジンで動かす）。**H1〜H3 の各テストは、直しを外すと落ちること（43fe366 の動きで穴が再現すること）を確かめて M7C.md に記録する。** 再現しなかった穴は新機能の文に書かない（§8.3）。

---

## 7. 同期（1.2.3 の約束を守る）

- 記録の形・`InkPageStore`・`InkPageRecord`・`state.json` の形は変えない。
- `pagesOpened(_ pageIds:)`: `pageOpened`（:185-203）と同じ門を持つ。呼んだときと走るときの両方で `!needsAccountCheck`（G2、:196, :812）、ページごとの 30 秒の冷却、epoch を要求の前に取り後で確かめる（`checkEpoch` :513-515）、裏にいる間は `checkStillFresh`。仕事は `enqueue` か `spawn` を通す（素の `Task` は使わない。`waitUntilIdle` が数えるため、:424-426）。`fetchRecords` は名前をまとめて 1 回（無い記録は結果に入らないだけ、`CloudKitDatabase.swift:172-210`）。結果は今の `mergeRemote`（:779-806）に 1 件ずつ渡す。
- `onRemoteDelete`: 記録の削除の扱い（:759-772）で、今の `onRemoteUpdate(empty)` の **後に** 呼ぶ。今の `onRemoteUpdate(empty)` は残す（`test11DeletedNamesRemoveTheFile`、`SyncEngineTests.swift:341-356` は緑のまま）。削除を起こすのは今も `cloudErase` だけ（:952-990）。
- 何もしないエンジン（写真モード・テストの宿主、:19-30）では、2 つの口とも何もしない。
- 新しいテストは M4_CONTRACT §8.2 の表の **54 番から**（§10.2）。置き場は新しいファイル `SyncEngineSpanTests.swift`（`SyncEngineTests.swift` は 43fe366 のまま、§6.4）。20 回くり返しの段（`build.yml:364-389`）の `-only-testing` に `SyncEngineSpanTests`・`SpanSessionTests`・`ScreenEraseTests` を足して一緒に回す（§10.6）。`TestSleeper` の注意（2 本以上の sleep を止めたまま pause しない、`advance` を 2 つのタスクから同時に呼ばない。R1_2_3.md:157-162）を守る。
- 1.2.3 のテスト（M4_CONTRACT §8.2 の 37〜53）と、本人の確かめ（R1_2_3 §9 の 2〜6）は 1.3 でも全部通す（§11.3 の 23〜27 に入れた）。

---

## 8. 文字・訳・App Store

### 8.1 新しい日本語の文（固定。キーは各持ち主の元に。今の日本語の文は 1 字も変えない、L-3）

| # | 場所 | 日本語（固定） | 持ち主 |
| --- | --- | --- | --- |
| N-1 | 設定の節の題 | ページ | U |
| N-2 | 設定の行 | 前後のページを横につなげる | U |
| N-3 | 設定の脚注 | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | U |
| N-4 | 初めての案内（週・「指でも書く」オフ） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | U |
| N-5 | 初めての案内（週・「指でも書く」オン） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | U |
| N-6 | 初めての案内（日・オフ） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | U |
| N-7 | 初めての案内（日・オン） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | U |
| N-8 | 段 2 の案内（1 回） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | U |

- 保存に失敗したときは今の文（「手書きを保存できませんでした」）をそのまま使う。
- 「手書きの紙」（`InkCanvasView.swift:679`）はキーにしない（UI テストの印で利用者に出ない。例外のまま、D25）。
- 試作の文（「横につなげる試作」・「線の数」など）は ja だけのキー（`jaOnly`、L-2）。訳さない。
- 週のメモの分は新しい文なし（§5.2）。

### 8.2 訳と逆翻訳（X・R）

- 流れ: リードがキーを固める宣言 → 9 言語の訳（X、`docs/i18n/GLOSSARY.md` に従う）→ 元を見ない逆翻訳（R、`docs/i18n/back`）→ `REVIEW.md` の × を 0 に → `lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` が全部緑。
- 量の見込み: 画面の文 8 キー × 9 言語 ＝ 72 件と、店の文（§8.3、§8.4）。M7B-18 の「はい」は 1.2 の分だけなので、店に入れる前に言語ごとの確認表を本人に見せて「この内容で入れてよい」をもらう（M7B_CONTRACT.md:1089）。確認表は 15 ロケール（ja を除く）で、全部そろってから 1 回で書く（§0.5 の確認ページ 1 回の中）。
- 日本語の基準（J-1）は **516 のまま**（R1_2_3.md:18）。`ja-baseline.tsv` は `baseline.py` が <1.1.1> の commit から作る 1.1 の文字の表で、`--check` は手で書き換えると落ちる（`tools/l10n/baseline.py` の頭）。新しい文はこの表の行にならず、`was` の無いキーとして L-2・L-8 で見る。

### 8.3 新機能の文（16 ロケール。ja はこの文、ほかは訳。最後の行は AI の訳の断り（ja 以外））

> ・週と日のページが、前後のページと横につながりました。指で横にすべらせると、となりの週（日）が続いて出てきます。境目をまたいで、そのまま書けます（「指でも書く」がオンのときは、2 本指で横に動かします）。
> ・週のページにも、24 時の下に自由メモができました。（週のメモが入ったときだけ）
> ・設定の「ページ」で、横につなげるのをオフにできます。
> ・1.2.4 の直しに続いて、ほかの端末で手書きを全て消したあと、この端末の画面に残っていた手書きが iCloud に戻ってしまうことがありうる問題も直しました。（`ScreenEraseTests` の H1 のテストが、直しを外すと落ちる＝43fe366 の動きで再現すると確かめたときだけ載せる。再現しなければこの行を外し、M7C.md にだけ記録する。§6.6。**2026-11-19 に文を替えた**: 前の文（「ほかの端末で手書きを全て消したとき、この端末に残っていた手書きが iCloud に戻ってしまうことがありうる問題を直しました。」）と同じ文と訳を 1.2.4 が H4 の直しの点として出したので、1.2.4 の公開の後に一度外した（R1_2_4.md §4）。1.2.4 に H1 の直しは入っていないので、リードの決定 (a) で、1.2.4 の文と食い違わないこの文にして戻した。新しい文の 11 組の訳は、11/19 に元を見ない逆翻訳（§8.2）を通し、11 ロケールとも ○（docs/i18n/REVIEW.md の「1.3 の H1 の点の新しい文と審査メモの直し」）。M7C.md の「main（1.2.4）の取り込みと新機能の文の H1 の点」）
> ・iPad と iPhone の両方をこの版にしてください。古い版では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。古い版でその線を消すと、こちらでも消えます。（ここに iPad での見え方の 1 文を、§4.5 の写真の後に足す）

- 無い改善は書かない（R1_2_2.md:694）。4,000 字まで。en-GB・en-AU・en-CA は en-US の写し、fr-CA は fr-FR の写し（`docs/store/locales.json`）。
- プロモーションテキストは新しい版で空になるので、今の文を入れ直して読み戻す（`docs/store/README.md:12`）。

### 8.4 審査メモ（`docs/store/review-note.txt`。英語が主で日本語の要約、4,000 バイトまで）

- 書くこと: 週と日のページで、横にすべらせると前後のページが続き、境目をまたいで書けること。確かめ方（週のページを開き、指で横にすべらせる。日曜と月曜の境目をまたいで Apple Pencil か指で書く。設定 › ページ で切り替える）。データの扱い（収集なし）・手書きの保存先（端末と本人の iCloud）・購入・年齢区分は変わらないこと。「記録」のシートは TestFlight と審査のビルドだけで日本語のまま（今の文のまま）。

### 8.5 App Store の写真（D26）

- 先頭に「週の境目をまたいで書いた見本」を 1 枚（`--screenshot-span on --screenshot-offset-x -0.5`、`--screenshot-store-ink` の見本の字）。3 つの枠（13 インチ・6.9 インチ・6.3 インチ）× 16 ロケール。
- `store-shots.yml` に ja の組を足す（今は ja を撮らない、`store-shots.yml:12-17`）。今の写真は残す。価格と Apple の商標は入れない（M6.md §4.6）。
- 本人に確認ページで見てもらってから入れる（§8.2 の確認表と同じページ）。

### 8.6 M7_PLAN の注の各項目（既定の決定）

| 項目 | 既定 | 理由 |
| --- | --- | --- |
| 主言語を en-US に替える案（M7B_CONTRACT §11.2） | **替える。ただし 1.3 の提出のときだけ**（1.2.4 と、§9.1 の 2.5 で作る入れ物では替えない）。公開の後、日本・米国の App Store の表示を読んで確かめる。**戻し方**: 日本で英語が出たら、次の版（1.3 の後の最初の版。小さな版を作ってもよい）で日本語に戻し、それまでの期間を本人に知らせる | 訳の無い国で日本語ではなく英語が出る見込み【未確認】（EU のオランダ・スウェーデンなどは、売り始めた後の話）。日本は ja の訳があるので変わらない見込み【未確認】。1.2 で en-US は承認済み。1.2.4 で替えると、日本で英語が出たときに戻せるのが 1 月末の 1.3 になるので、替えるのは 1.3 だけにした |
| nl-NL・sv（M7B_CONTRACT §11.2） | **足さない** | 主言語を en-US にすれば英語が出る。足すと 2 ロケール分の確認と維持が増える。ロシアの店頭の結果は記録に無い（M7B.md:2012） |
| 0-37 凍結した Ink の日本語 6 件 | D25（1 件はキーへ、5 件は例外のまま、理由の字を直す） | `InkCanvasView.swift` は 1.3 で変わる。`InkTrace.swift` は変えずに済む |
| 0-38 英語の規約のページ | **済み**（1.2.1、`LegalLinks.swift:10`）。1.3 では L-9 が緑のままであることだけ | M7_PLAN の注は古かった |
| P-B9 の答え（1016 本・年 152 本、M7B.md:1937） | 窓の線の上限の目安（D18）。もう 1 台の本数と、古い版のまま使う期間は、TestFlight の確かめ表の最後に「分かれば」で聞く（答えが無くても進める） | 答えは本人のいつもの端末の 1 台分だけ |
| CRA（M7B_CONTRACT §11.6） | 1.3 では当たらない（本体は 2027-12-11 から、それより前に出した製品は実質的な変更をしなければ当たらない）。報告の義務（2026-09-11 から）は続く。EU で売り始めた後に 2026-12-09 より後に出す版は、新しい製造物責任指令の対象になる（データの破損も損害、規約で制限できない。M7B_CONTRACT.md:2015-2018）。見直しは 2027 年 12 月より前の版の契約で | EU は 2026-11-09 の時点でまだ売っていない（R1_2_2.md:955） |
| 1.2 から持ち越した細かい訳の直し | 1.3 には入れない（§1.6） | 2/15 を守る |

### 8.7 SUPPORT（日本語・英語。W。公開の日に Web へ。承認は §12.3 の 4 の確認ページで 1 回）

- 「マスをまたぐ手書き」（`docs/SUPPORT.md:210` あたり）に、週と日のページの横つなぎ・古い版での見え方・設定のオフを足す。
- 「自由メモ」（:155, :159 あたり）の 2 段落を「日と週のページの」に（週のメモが入ったとき）。
- 日曜始まりの古い端末の案内（M7B.md:1958 の持ち越し）は 1.3 では足さない。
- 英語は逆翻訳で確かめる。Web 版のアプリは変えない（サポートのページの文だけ）。
- 承認: §12.3 の 4 の確認ページで、日本語・英語の**全文**（差分だけでなく）を見せ、「この内容で入れてよい」を 1 回もらう。公開の日に改めて「はい」は聞かない（公開の言葉を前もってもらうと、審査が通った時点で公開の手順が動き、待つ場所が無い）。
- 公開のスクリプトの確かめ（1.2.x の release の形）に「Web の SUPPORT 2 ページ（日本語・英語）が新しい文になっている」を足す。

---

## 9. 年齢区分の 2 問と、年末までの期限

### 9.1 年齢区分の新しい 2 問（期限 2027-01-12）

- Apple が 2026-11-16 から足す 2 問（Shared Location・Dating and Relationships）に、**2 問とも「いいえ」**。1.2.1〜1.2.3 では API に無く、答えていない（R1_2_3.md:258-263, :334）。1.3 は早くても 12 月中旬、ふつうは 1 月下旬に提出なので、1.3 だけでは期限に間に合わないおそれがある。**12 月の 1 週の作業の止まりや、早い道のつまずきに引きずられないよう、11 月のうちに片づける**。
- 手順:
  1. **11/16〜11/20**: 版を作らずに、Connect の API で、公開中の App 情報の年齢区分に 2 問を「いいえ」で入れられるか試す。入れられたら読み戻して 4+ のままかを確かめ、M7C.md に記録して終わり。
  2. **（1 がだめなら、同じ週に）版の入れ物だけを作る**: Connect に版 1.3 の入れ物だけを作り（ビルドを付けず、提出しない）、それと一緒にできる「直せる App 情報」（1.2.3 で版を作ったときにできた、R1_2_3.md:330）の `ageRatingDeclaration` に 2 問とも「いいえ」を入れて読み戻す。これで Apple が「答えた」と数えるかは【未確認】（公開中の App 情報に反映されるのは、その版が公開されたときかもしれない）。読み戻しで、公開中の App 情報の側に答えが見えれば終わり。入れ物の版の名前は、提出の前なら 1.2.4 に変えられる見込み【未確認】。API に 2 問が無ければ、本人に Connect の画面でこの入れ物の上の 1 回の操作をお願いする（R1_2_3 §8 の手順。画面の言葉は【未確認】で、その時の画面に合わせて書き直して渡す。§0.5）。
  3. **11/27 に決める（2 で公開中の App 情報に答えが見えなかったとき）**: 提出が要るとみなし、**小さな版 1.2.4** を main から作る（ブランチ `r124`。アプリのコードは 1.2.3 と同じで、版の番号だけ。入れ物があればその名前を 1.2.4 に変えて使う）。**12/4 までに提出**する（12/19 の年末の前に 2 週、期限の 1/12 の前に 5 週以上の余裕）。新機能の文は正直に書く（「App Store の情報を更新しました」程度。無い改善は書かない）。主言語は替えない（§8.6）。
  4. **12/9 の判断のとき**: 1.2.4 をまだ提出できていなければ（週の使える量で止まったときなど）、1.3 を 12/16 までに出せる見込み（§12.2 の早い道）なら 1.3 で答え、そうでなければ 1.2.4 を 12/16 までに提出する。**早い道を選んでも 12/16 までに 1.3 を提出できなかったら、すぐ 1.2.4 を作って 12/18 までに提出する。それも無理なら 1/5〜1/8 に提出する**（期限の 1/12 より前）。
- 1.2.4 の本人の言葉と操作は §0.5 の一覧（TestFlight で版の番号を見る・「1.2.4 を審査に提出して良い」「1.2.4 を公開して良い」「まとめて良い」）。TestFlight の確かめは版の番号を見るだけ（コードが同じため。§9.2 の直しを入れるときは別）。
- 1.2.4 を main に入れたら、`r13` に main を取り込む（凍結の表のファイルは変わらないので、表の基準は同じ）。1.3 の版の番号は 1.3 のまま。

### 9.2 米国の年齢の法律（2027-01-01、カリフォルニア州・アラバマ州）

- 1.2.2 の約束どおり、12 月に Apple の発表を見直す（R1_2_2.md:12, :758）。要らなければ M7C.md に「見直した」と記録する。
- 直しが要れば、その大きさで、1.2.4（まだ出していなければ）か、別の小さな版（1.2.5）に入れるかを決める。**直しを入れた版は「コードを変える版」になる**: 自分の確かめ表と本人の言葉が要り（§0.5 に足して知らせる）、TestFlight の確かめは版の番号だけでは済まない。そのときは、H1〜H3（§6.6）の直しを一緒に入れるかを同じ日に決める（入れるなら、1.3 の `OnePageSession` を待たずに 1 ページの道だけの直しになる。決めた理由を M7C.md に書く）。

### 9.3 中国の 2027 年の祝日データ

- 通知は 2026-11-05 に出た。データに入るのは `python-holidays` の次の版を取り寄せた後で、取り寄せは毎回本人の了承が要る（M7B_CONTRACT.md:2251、M7B.md:1522, :1590）。
- 既定: 1.2.4 を作るとき、その時点で `python-holidays` の新しい版に 2027 年の中国の祝日が入っていれば、本人に取り寄せの了承を聞いて 1.2.4 に入れる（祝日のデータだけで、アプリのコードは変えない）。**1.2.4 を作らないとき、または 1.2.4 に入れられなかったときは 1.3 に入れる**（§1.5 の 16。了承はそのときに聞く。1.3 の公開まで、中国の人には 2027 年の祝日が「発表前の推定」と出る）。確かめは CI の祝日のデータのテストで行い、本人の確かめ表には入れない（祝日を中国にしている人だけに出る所で、データだけの変更のため）。

### 9.4 Apple の年末の審査

- 年末年始は審査が遅れることがある【未確認】。12/19〜1/4 には審査を待つ工程を置かない。本人のサポートの休み（2026-12-29〜2027-01-03、`docs/SUPPORT.md:215`）にも頼らない。

---

## 10. テスト・CI・写真

### 10.1 KitChecks（K。この Mac の `swift run KitChecks` と CI）

- 新しい節「span (1.3)」を「compat with 1.0 (K-7)」の節の後に足す（`SpanChecks.swift`）:
  - `SpanPlan`: 4 種の番号と id の往復（年・月・週の境目、年をまたぐ週と日、**月曜と日曜の両方の週**）、半開区間とちょうど、焦点のヒステリシス（6%）、窓の大きさ V と R（§3.6 の表の全部の行。iPad の横を含む。iPad の横は CI の写真で撮れないので、ここが唯一の自動の確かめ。1.1.1 の倍率で計算し直した値）、ずらし量（11 インチ縦の週で 696 pt、日で 396 pt）、はじきの行き先（6%）、本数の見積もり、窓の線の上限の定数。
  - `SpanLayout`: 週・日 × 境目の左・右・ちょうど・ガター・帯の外での `inkCell` と `drop`、`hit`・`dayAt`・`eventRange`・`snapRect`・`growsWithInk` の振り分け（前置名で呼んでも素の名前と同じ答え）、`onlyTailHeightChanged` のページごと、**窓 1 ページは今のレイアウトと同じ答え**、`eventTarget`（窓 1 ページで `eventRange` と同じ）。
  - `SpanName`・`SpanGuard`: 実在の名前（Web の `~w1` の id、`allday:`・`band:`・`focus:`・`plan:`、各ページ id、日曜の `w-`）は引っかからず、前置名と `span~` は必ず引っかかる。前置を外した名前で `isTail`・`needsMoreRoom`・`growsWithInk` が素の名前と同じ答え。`proto-` の扱い（`.prototype` だけが通す）。**`|` を含む既存の id（取り込み・Web・知らない道具の項目・手で直した JSON の形）を持つページが保存で通る**こと、**`checkForTransfer` で通ったページは必ず `checkForSave` でも通る**こと（無作為のページ 300 以上）、違反した項目だけが直り（前置が自分のページなら外す・ほかは落とす）残りは 1 バイトも変わらないこと、`added` の id の `|` だけが断られること。128 バイトを超える id の別名 `<pageId>|span~a~<n>` が、前置を外した後も保存の入口で断られ、差分と墓標では元の id に戻ること。
  - `SpanAlign`: 入力を省けば今の出力と `==`。下限の下げ方（ずらしでは下げず、消して縮むときは下げる）。
  - `SpanComposer` と `PageDelta`: 無作為の編集 300 回以上（新しい線・消す・ページをまたぐ移動・↶ の写し）で、差分を当てた本物のページ ＝ 直接編集した結果（JSON まで）。順番を入れ替えても、2 回当てても `==`。差分を 1 つ落としても安全網の merge で同じ中身に戻る。編集しないページはバイト単位で同じ。同じ生の id が 2 ページにあっても 2 本。128 バイトを超える id の別名。`BandMigration` はまとめる前。**安全網の範囲の pageId は本物**（`w-`・`y-` で仮想 id を merge しても id が変わらない）。**写真・文字の札の形の知らない道具の項目（compat-span の 7）が、`PageDelta`・安全網の merge・Compat10 の写しを通っても 1 バイトも変わらない**（PLAN_PHOTO_TEXT.md:41, :46）。
  - K-10: `PageNavigation.pageId` と `CellKey` の作り方が `|` と `~` を作らない。
  - 週のメモの段: `PaperGrowth.tail` の週、週の一覧が 1,920 lu、`isBandCell(extra) == false`。
- 一覧の上限の節「overview cap (1.3)」（`OverviewCapChecks.swift`。P-B6 イ）: 規則・上限ありの窓の表・倍率・レーン・紙の領域の向き（高さ 0 と、終日帯が伸びた iPhone 縦の横長の領域を含む）・iPad・`cappedBounds`（§3.6、§3.16）。期待は手で出した字で書く（PLAN_PB6 §2.3・§2.5）。
- CI の閾値は、1.3 の新しい数 − 50（N − 50 の規則、`build.yml:108-126`）。数と内訳を `build.yml` の注記と M7C.md に書く。

### 10.2 XCTest（名前は固定。持ち主の役）

**1.2.3 の既存のテストのファイルは変えない**（§6.4 の `TESTS_1_2_3.sha256`）。新しいテストは全部、新しいファイルに置く。時間を待つテストは `TestSleeper` で進め、本物の sleep を使わない（§3.16）。`SpanSession`・`OnePageSession` を動かすテストのエンジンは、一時フォルダの `InkPageStore` と `InMemoryCloudDatabase` の上の live の `SyncEngine`（何もしないエンジンでは `onRemoteUpdate` の割り込みが起きないため）。

| 役 | ファイル | テスト |
| --- | --- | --- |
| L | `InkLedgerSpanTests.swift`（新しい） | `testOwnerIdGetsTheOwnerCell`、`testEveryIdOfTheJoinedPathIsAnOwnerId`（新しい線・投げなわの移動の写し・↶ の写しの id が全部、持ち主のページの前置つきで、同じ日誌の `SpanComposer.unroutedNames` が空。§3.3 の 1）、`testJournalRecordsOnlyLiveRemovals`、`testJournalDeltasEqualThePageDifference`、`testPruneHistoryDropsTouchingStepsAndTheirGroup`、`testNeedsMoreRoomStripsThePrefix`、`testCanvasRemovalWithoutEraserRebuilds`、`testTooManyRemovalsAtOnceRebuild`。既存の `InkLedgerTests.swift`（`testLedgerWritesTheCompatShapes` の JSON が compat11 と同じ・`testReloadOrRelayoutWithAnotherPageIsIgnored` :670 など）は 1 ページの道でそのまま走る |
| L | `InkCanvasSpanTests.swift`（新しい） | `testShiftKeepsVisibleStrokesInPlace`（0.5 pt 以内）、`testNoShiftWhileDrawingSettlingFlingingPinchingSelectingOrSheet`、`testShiftNeverComparesTheOldDrawingWithTheNewLedger`（`InkCanvasViewTests.swift:2570` の考えを広げる）、`testFlingStopsAtTheNextPage`、`testNewStrokeOwnerIsTheCenterPage`、`testBudgetCountsTheOwnerPage`、`testStrokeOutsideTheBandIsDropped`、`testInboxTakesTwoUndosInOneTurn`、`testInboxTakesTheLastStrokeBeforeDetach`、`testHorizontalPanMayBeginRules`（`horizontalPanMayBegin` の純粋な判定: Pencil の数・離してから 0.5 秒の前後）、`testWatchTimerFiresAfterHalfASecond`（TestSleeper）、`testGrowthTestsThroughOneAndThreePageSessions`（`PaperGrowthTests` とメモ欄・自由メモ・⑦ の既存のテストと同じ入力を、窓 1 ページと 3 ページで） |
| S | `SpanSessionTests.swift`（新しい） | `testSpanSessionWritesTheCompatSpanShapes`（§6.3。compat-span を作って 1 バイトずつ比べる）、`testSaveOrderAddsFirstAndDestinationFirst`、`testInboxDrainsBeforeRelayout`、`testSafetyNetRecoversADroppedDelta`、`testSafetyNetKeepsTheRealPageId`、`testFailedSaveStopsTheShift`、`testBackgroundSavesEveryDirtyPage`、`testExportSavesEveryPageFirst`、`testOldEpochDeltaAfterEraseAllIsDropped`、`testImportDoesNotAdvanceTheEpoch`（受け箱の線が取り込みで捨てられない）、`testRemoteUpdateReachesAnyWindowPage`、`testRemoteDeleteEmptiesThePageAndItsUndo`、`testRemoteUpdateFromSaveDuringShiftIsAppliedAfterTheShift`、`testRemoteUpdateBetweenPrefetchStepsIsKept`、`testRemoteDeleteDuringSaveAllIsNotSavedBack`、`testPagesOpenedOnceForTheWindow`、`testFocusHysteresisAndRemember`、`testEventsArePerPageUnderFourYears`、`testArrowsMoveOnePage`、`testTodayNearSlidesFarReopens`、`testVirtualNamesNeverReachSaveImportOrExport`、`testPDFDrawsNeighborInkWithoutPrefixedNamesInThePage`、`testGuardRepairsOnlyTheBadItems`（違反した項目だけを直して残りを保存。ページ丸ごとは断らない）、`testPathSwitchSavesThenReopens`、`testWeekStartSwitchSavesThenReopensAndNeverMixes`、`testReviewVisitFollowsTheFocus`、`testStageTwoFallsBackToOnePage`、`testSaveTimerIsOnePerSession`（1.5 秒、TestSleeper） |
| S | `ScreenEraseTests.swift`（新しい） | `OnePageSession` と `SpanSession` の両方で: `testRemoteEraseIsNotUndoneByTheNextSave`（H1）、`testUndoAfterRemoteEraseDoesNotBringStrokesBack`（H1、1 ページの道。記録の削除の後の ↶）、`testLatePublishFromTheOldCanvasIsDropped`（H1・H3、1 ページの道。作り直す前のキャンバスの遅れた publish を `pageBinding` の識別子の門で捨てる）、`testEraseAndStartClosesTheScreenBeforeAwait`（H2。`await` の間に、裏へ回る・ページの移動・書き出し・新しい線・1.5 秒の予約のそれぞれが来ても `sync.save` が呼ばれず、新しいアカウントの store に前の線が無い）、`testUndoIsEmptyAfterEraseAllAndEraseAndStart`（H3）。各テストは、直しを外すと落ちることを確かめて M7C.md に記録する（§6.6） |
| Y | `SyncEngineSpanTests.swift`（新しい） | M4_CONTRACT §8.2 の 54 番から: `testPagesOpenedWaitsForTheAccountCheck`、`testPagesOpenedHonorsTheCooldownAndEpoch`、`testPagesOpenedFetchesOnceAndMergesEach`、`testPagesOpenedIsCountedByWaitUntilIdle`、`testRemoteDeleteCallsBothHooksInOrder`、`testInactiveEngineIgnoresBothHooks`。既存の `SyncEngineTests.swift`（`test11DeletedNamesRemoveTheFile` :341-356 を含む）は 43fe366 のまま緑 |
| T | `PrototypeIsolationTests.swift`（新しい。中身は `#if SPAN_PROTOTYPE` の中だけ） | `testPrototypeLeavesTheRealInkFolderByteForByte`（本物の ink フォルダの全ファイル、`state.json` を含む、の名前と SHA-256 を前後で比べる）、`testPrototypeNeverCallsSharedSaveOrPageOpened`、`testPrototypeLeavesOnRemoteUpdateAlone`、`testPrototypeGuardRejectsRealIds`。走らせ方は下 |
| U | `ScreenshotModeSpanTests.swift`（新しい） | `testNeighborDemoIdsDifferPerPage`、`testSpanArgumentsOffKeepTheOldShots`。既存の `ScreenshotModeTests.swift`（`testDemoPageIdsMatchTheNavigation` :52）はそのまま |
| U | `SettingsPageSectionTests.swift`（新しい） | `testPageSectionSitsBetweenInputAndSync`、`testSpanToggleDefaultsOnPerDevice`、`testGuideDisappearsAfterEightSeconds`（TestSleeper） |
| A | `InkCanvasSpanTests`・`SpanSessionTests`・`ScreenPathsSpanTests`・`PaperSpanTests`（1.3 のファイルに足す） | P-B6 イの 16 本（PLAN_PB6 §7.2: 開く・ピンチの終わり・はじき・回転（1 段・2 段・選択中・UI-1 の 4 形）・iPad と縦・窓・画面・見出しの形）。上限ありの一覧で今日のページを開く高さ（今の 1 時間前、ほかのページは 0:00）と、今日のページが焦点のときの「今日」（今の線が見えていなければ y だけ今の 1 時間前へ、見えていれば何もしない。キャンバスで、上の 1 時間が切れている形と今の線が下の端の近くにある形も。紙が動いている間は何もしない。前の窓の頼みが残っても新しい窓は動かない）も固定する（§3.6、§3.16） |
| C | `CompatSpanTests`（TegakiKit の新しいターゲット） | `testEveryCompatSpanFixtureIsPresent`、`testOverhangingStrokesSurviveTheFrozenCopy`、`testSundayWeekOverhangSurvives`、`testUnknownToolItemsSurvive`（compat-span の 7） |

- **`PrototypeIsolationTests` の走らせ方**: ふつうのビルド（build-and-test）では中身が空のテストになる（0 本）。`span-shots` のジョブで、`SPAN_PROTOTYPE` 付きのアプリとテストの宿主を別の DerivedData（`build/ProtoData`）で作り、`-only-testing:TegakiCalendarTests/PrototypeIsolationTests` を走らせ、**走ったテストの数が 4 以上・失敗 0** でなければジョブを落とす。同じビルドで試作の写真（§4.5）も撮る。宿主に条件を付けると写真・UI テスト・J-4 に使うふつうの Debug ビルドに試作の入口が入るので、同じビルドでは走らせない。

### 10.3 UI テスト（U。iPhone 17、「指でも書く」オン。印は `span UI:`）

- `SpanUITests`: 指 1 本で日曜から月曜へ境目をまたいで引く → 保存されたページで `w-…` の `grid` に x < 0 の点がある。2 本指で横に動かすと題名が 1 回だけ変わる。◀ ▶ で 1 週すべり、キャンバスの識別子が変わらない。設定をオフにすると 1 ページの道になり、オンに戻すとまたいだ線がつながって見える。
- **既存の UI テストを新しい道でももう 1 回**: 利用者の既定は「オン」なのに、写真モードの既定は「オフ」で、今の UI テストは全部 `--screenshot-mode` で起動する（`EraserAndBelowDayUITests.swift:317-323`、`YearTapUITests.swift:67-74`、`HeaderAndPaperUITests.swift:112`）。そのままでは消しゴムと日の自由メモ・年 → 日・見出しと紙の UI テストが、利用者の使わない 1 ページの道しか通らない。そこで、この 3 つのファイルに起動の引数をまとめる 1 か所（`extraArguments`、既定は空）を足し、新しいファイル `SpanRerunUITests.swift` に、それを `--screenshot-span on` にした子クラスを作る（XCTest は親のテストを子クラスでもう 1 回走らせる）。`YearTapUITests` は日・週へ移る分だけ、`HeaderAndPaperUITests` は週・日の分だけを子クラスで走らせる。子クラスの印は `span UI:`。
- `build.yml:897` の grep に `span UI:` を足す。

### 10.4 互換（K-7）

- §6.3 のとおり。compat-v1.0 のジョブ（`build.yml:994-1150`、上限 45 分）に次の段を足す:
  - compat-span の月曜の fixture を compat11 の一時フォルダへ写す段。写した後に `compat-span/MANIFEST` の月曜の行が全部一時フォルダにあることを確かめる。`run.sh` の出力の `real N=` が `tools/compat-span/EXPECTED_MIN`（1.2.3 の N ＋ compat-span の月曜の分の数。M7C.md に記録）以上であることを確かめる（`tools/compat10/EXPECTED_MIN` の 225 は変えない）。
  - `tools/span-compat/run.sh`: v10・v11・v123 の Probe で compat-span の全ファイルを読む（v123 は `git archive 43fe366 TegakiKit`）。
  - 43fe366 のアプリの台帳のテスト（`Real10LedgerTests` と同じ形、はみ出す線・週のメモ・日曜の週の fixture）。43fe366 のアプリをシミュレータ向けに作る分の時間がかかる。
- 上限は 45 分から 65 分にする（v123 の取り出し数分・43fe366 のアプリの作りとテスト約 12〜15 分の見込み【推定】）。実測を M7C.md に書き、余れば戻す。

### 10.5 写真モードと CI の写真（新しいジョブ `span-shots`）

- 段の順: (1) `SPAN_PROTOTYPE` 付きのビルド（別の DerivedData）で `PrototypeIsolationTests` と試作の写真（§4.5。S2〜S4 の間はこれだけ）、(2) S5 から、ふつうのビルドで §3.12 の引数の写真。
- 撮るもの（S5 から）: 週と日の帯（iPad 11 縦・mini 縦・13 縦・iPhone 縦と横。**iPad の横は撮らない**: iPadOS は向きの要求を無視する、`build.yml:462-465`。窓の表の横の行は KitChecks で固定し、見た目は試作と §11.3 の本人の確かめで見る）、ずらす前と後の組（`--screenshot-span-shift`。見出しを除いた 2 枚の差がほぼ 0 でなければジョブを落とす）、古い版の見え方（`--screenshot-single-page`、iPhone と iPad 11 と mini）、隣の線を重ねた PDF、App Store の見本の 1 枚。iPad 11 インチと mini を必ず入れる。
- **10 言語の新しい画面**: 案内の札（N-4〜N-7）・設定の「ページ」の節（N-1〜N-3）・段 2 の案内（N-8）を、iPhone で 10 言語撮る（L-12 は警告だけなので、写真で見る）。`l10n-shots` に入れると上限 75 分を超えうるので、`span-shots` に入れる。
- 既存の写真は `--screenshot-span` を付けなければ変わらない（J-4）。
- **J-4（日本語の写真の基準）**: 1.3 の日本語の写真は、`--screenshot-span` を付けない限り 1.2.3 と同じであること。基準は新しいファイル `tools/l10n/ja-baseline-ref-1.3.txt`（43fe366）。`ja-baseline-ref.txt`（<1.1.1>）は compat-v1.0 の weekstart-compat と共用なので変えない（`build.yml:1059-1083`）。`ja-baseline.yml` の写真の段を基準の `build.yml` から写し直す。違ってよい写真（設定のシートの新しい節・週のメモが写る週・blank-paper の週）を前もって M7C.md に並べる。S3 の関門（試作のビルド）では、違ってよい写真は 0 枚（ふつうの画面は 43fe366 と同じ）。
- 成果物は 7 日で消える（`build.yml:973-980`）。本人の確認ページはその間に作る。

### 10.6 CI の変更

| 場所 | 変更 |
| --- | --- |
| build-and-test | KitChecks の閾値（§10.1）、「Data code frozen (re-based in 1.3)」（§6.4）、`tools/span/TESTS_1_2_3.sha256` の `shasum -c`（§6.4）、`SPAN_PROTOTYPE` が `project.yml` に無いことの検査（`AGE_FORCE` の検査 :169-173 と同じ形）、新しい単体テスト、UI テストの grep、上限 120 分のまま（`SpanRerunUITests` で UI テストが約 1.5 倍になる分を M7C.md で測る。120 分に近づいたら UI テストを別のジョブに分ける） |
| Sync engine tests, repeated (1.2.3) | `-only-testing` に `SyncEngineSpanTests`・`SpanSessionTests`・`ScreenEraseTests` を足す（20 回）。上限の 9 分（`build.yml:371`）は、足したテストの 1 回の時間 × 20 を測って直す（目安 15 分。M7C.md に書く） |
| compat-v1-0 | §10.4（上限 65 分） |
| span-shots（新しい） | §10.5。needs なし。`SPAN_PROTOTYPE` 付きのビルドで `PrototypeIsolationTests`（4 本以上・失敗 0） |
| l10n-shots・blank-paper | そのまま（新しい節・週のメモの写真が増える分だけ） |
| testflight.yml | 入力 `span_prototype`（`age_force` :31-35, :190-203 と同じ形。アーカイブの中身の確かめも）。`span_prototype` が true のとき、`git show 43fe366:tools/compat10/DATA_1_1.sha256 \| shasum -a 256 -c` が通らなければ落とす（D12） |
| ja-baseline.yml・store-shots.yml | §10.5、§8.5 |
| **速い確かめの道** | ブランチ `r13-quick` への push では、build と `-only-testing` の Span 系のテスト（`*SpanTests`・`SpanSessionTests`・`ScreenEraseTests`・`OnePageSession` のテスト）と KitChecks だけを走らせる（約 20 分の見込み【推定】）。ほかのジョブは `if: github.ref_name != 'r13-quick'` で走らせない。S5 の間は `r13-quick` で回し、関門の前（12/9・1/15・TestFlight の前）だけ `r13` で全部を回す。1 回の全部の実行は 72〜82 分で、途中の push は前の実行を止める（`cancel-in-progress`、`build.yml:57`）。回数の見積もりは §14 |

---

## 11. 完了の定義

### 11.1 完了の条件（全部そろって「1.3 を提出してよい状態」）

1. §1.5 の表の 1〜13（と、入れるときは 16）が `r13` に入り、CI の全部のジョブ（build-and-test・「Sync engine tests, repeated (1.2.3)」の段・compat-v1-0・l10n-shots・blank-paper・span-shots）が緑。週のメモは 1/15 の関門で入れたときだけ（§5.1）。span-shots は、S6 で試作のジョブ span-shots (1.3 prototype) を消した後は、ふつうのビルドの写真のジョブ span-shots-app（「span-shots (1.3 app)」、§10.5 の (2)）と読む。
2. KitChecks の数と閾値（§10.1）、`CompatSpanTests`、§10.2 の XCTest の全部、`span UI:` の UI テストが緑。
3. 1 ページの道が変わっていない: `ledger-*.json` と `screenshot-*.json` が compat11 と同じ。`TESTS_1_2_3.sha256` が通る（1.2.3 の既存のテストのファイルが 43fe366 のまま）。J-4 の日本語の写真が、違ってよい一覧の外で 1.2.3 と同じ。M7C.md に、表のファイルの 1 ページの道に触れた行の確かめの記録がある（§6.4）。
4. 凍結の表を §6.4 の手順で作り直し、基準の commit と diff の確かめを M7C.md に書いた。`lint-skip.txt` を表に合わせた。試作専用の写し（`SpanPrototypeLedger.swift`・`SpanPrototypeCanvas.swift`）を消した。
5. lint L-1〜L-14・`build.py --check`・`baseline.py --check` が緑。`REVIEW.md` の × が 0。
6. 新機能の文（16 ロケール）・審査メモ・App Store の写真・SUPPORT の全文（日本語・英語）を本人の確認ページで 1 回で見せ、「この内容で入れてよい」をもらった。H1 の行は、そのテストが直しを外すと落ちると確かめたときだけ（§6.6）。
7. 本人の TestFlight の確かめ表（§11.3）が全部○（×があれば直して出し直した）。
8. `MARKETING_VERSION "1.3"`。版に付けるビルドが試作のビルドでない（§4.6）。
9. 年齢区分の 2 問が答え済み（§9.1。1.3 で答えるなら提出のとき）。

### 11.2 写真（CI の `span-shots`。本人の確認ページにも使う）

| 写真 | 見えていなければならないもの |
| --- | --- |
| 週の帯（iPad 11 縦、mini 縦、13 縦、iPhone 縦・横。iPad の横は CI で撮れないので、§11.3 で本人が見る） | 境目が真ん中で、日曜から月曜へまたぐ見本の線が 1 本につながっている。見出しの日付が線の下の日と合っている |
| 日の帯（同じ機種） | 前の日の自由メモから次の日へ続く見本の線。下の端がそろっている |
| 日曜始まりの週の帯 | 境目が土曜 → 日曜。見出しは「その週の最初の日の月」 |
| ずらす前と後の組 | 見出しを除いた 2 枚の差がほぼ 0 |
| iPhone 横の一番縮めた形 | 横に並ぶのは週 3 ページ・日 5 ページ（約 2 倍の大きさ）。24 時間の半分ほどが入り、境目の左右に前後の週・日が見える |
| 古い版の見え方（`--screenshot-single-page`） | 保存されたページにだけ線が出る。iPad の余白の上か、紙の端で切れるか（どちらかを記録） |
| 初めての案内の札 | 紙の上の端（終日帯のすぐ下）。日の自由メモを隠さない |
| 設定のシート | 「入力」と「同期」の間に「ページ」 |
| 10 言語の案内の札・設定の「ページ」の節・段 2 の案内（iPhone） | 字が切れず、札が日の自由メモを隠さない |
| PDF | 隣から入る線の紙の中の部分が出る |
| 週のメモ（`<端末>-portrait-week-memo-single.png`・`-band.png`、iPad Air 11 と iPhone 17。6.9 インチの iPhone の縦の週の写真（`iphone69-portrait-week.png`・`store/iphone69/01-week.jpg`）では紙の下にメモの頭が見える。iPhone 17 の縦の週では、一番下の 1 画素の列に 24 時の線が出るだけ） | 24 時の下に罫線の白紙と見出し「自由メモ」（帯ではページごと）。今日・土日の色と時刻の列の線は 24 時で止まる。見本のメモの線。帯では罫線が境目で切れ、24 時の強い線はつながる（日と同じ） |
| App Store の見本（16 ロケール × 3 枠） | 週の境目をまたいで書いた見本。価格と Apple の商標が無い |

### 11.3 本人の確かめ表（TestFlight 1.3）

**対象の版: 1.3（TestFlight。ビルドの番号は Claude が渡すときに書きます）**。試作のビルドではありません。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。上から順に○か×。×のときは画面の写真を送ってください。

**準備**: iPad Pro 13 は「古い版の端末」として、行 29 まで 1.3 を入れずにおきます。Pro 13 と iPad mini の TestFlight の自動アップデートは、11/20 までにオフにしてもらっています（§4.6 の手順 0）。まだオフでなければ、TestFlight › てがきカレンダー › 「自動アップデート」をオフにしてください。1.3 を入れるのは iPad Air 11・iPad mini・iPhone です（mini は自動アップデートがオフなので、TestFlight で「アップデート」を押してください）。

| # | 端末 | すること | こうなれば合格 |
| --- | --- | --- | --- |
| 0 | iPad Pro 13 | 設定 › 情報 で「バージョン」を見る | 1.2.3 か 1.2.4（1.3 ではない） |
| 1 | 1.3 の端末（Air 11・mini・iPhone） | 設定 › 情報 で「バージョン」を見る | 1.3（括弧の中は Claude が知らせたビルドの番号） |
| 2 | iPad Air 11 | 週のページで、指で横にすべらせる | となりの週が続いて出てくる。上の題名が変わる |
| 3 | iPad Air 11 | Apple Pencil で、日曜の夜から月曜の朝へ 1 本の線を書く | 途中で切れない。ペンを離しても線が動かない |
| 4 | iPad Air 11 と iPad mini | Apple Pencil で書きながら、手のひらを紙に置く（縮めたときと、拡大したときの両方） | 紙が横に動かない。上下は動くことがあります（1.3 から週のページにも 24 時の下のメモがあるため。日のページと同じ）。上下に動いて書きにくければ、×にして「上下に動く」と書いてください |
| 5 | iPad Air 11 | 指で横にはじく。次に、ゆっくり動かして止める | はじくと、となりの週でぴたりと止まる。ゆっくりなら止めた所で止まる。止まった後に見た目が動かない |
| 6 | iPad Air 11 | 指を斜めに動かす | 紙は上下か左右のどちらかにだけ動く |
| 7 | iPad Air 11 | ◀ ▶ と「今日」を押す。上の日付をタップする | 1 週ずつ動く。「今日」で今週に戻る。日付のタップで、その日のページが開く |
| 8 | iPad Air 11 | iPad を横にする。また縦に戻す | 横でも前後の週が横につながっている。回しても、真ん中のページのまま |
| 9 | iPad mini | 縦と横の両方で、週と日のページを指で横にすべらせ、境目をまたいで書く | 2・3 と同じ |
| 10 | iPad Air 11 | 日のページの 24 時の下（自由メモ）で、前の日から次の日へ続けて書く | 続けて書ける |
| 11 | iPad Air 11 | 週のページで 24 時の下へすべらせて書く。手のひらを紙に置いて書く | 罫線の白紙と「自由メモ」の見出しがあり、書ける。手のひらを置いたとき紙が上下に動くことがあります（4 と同じ）。書きにくければ×にして「上下に動く」と書いてください |
| 11b | iPhone | 週のページを縦で開き、2 本指で下へすべらせる。24 時の下に指で書く | 罫線の白紙と「自由メモ」の見出しがあり、書ける。2 本指で前後の週へすべらせても、メモの下の端がそろっている（メモの一番下まで書いた週が無ければ、どの週も同じ長さ） |
| 12 | iPad Air 11 | 設定 › 入力 で「指でも書く」をオンにする → 指 1 本で書く → 2 本指で横に動かす → 「指でも書く」をオフに戻す | 指 1 本で書ける。2 本指で、となりの週が出てくる |
| 13 | iPhone | 指 1 本で書く。2 本指で横に動かす | 指 1 本では書ける。2 本指で、となりの週が出てくる |
| 14 | iPhone | 週のページで、横にして、2 本指でいちばん縮める。日のページでも同じようにする。横のまま、週のページの上の日付の並びで今日の所をタップして、今日の日のページを開く。2 本指で上下に動かして今の時刻を画面の外へ出してから「今日」を押す | 週は 3 週、日は 5 日が横に並び、それより小さくならない。24 時間の半分ほどが見え、2 本指で上下に動かすと残りが見える。2 本指で横に動く。縦に戻すと今までと同じ見え方。今日の日のページは、今の時刻の 1 時間前あたりが上に来て開く（今日でないページは 0 時が上）。「今日」を押すと、今の時刻の 1 時間前あたりまで上下に動く（今の時刻が見えているときは動かない）。開いたときの高さと「今日」の動きが使いやすいかを感想に |
| 14b | iPhone | 日のページを開き、横向きと縦向きを何回か回す。◀ ▶ で 1 日動かして、また回す。週のページでも同じようにする。最後に、投げなわで線を選んだまま指で 1 日すべらせ、回してから選択を外す | どの回転の後も、上の日付と画面の真ん中の日が、回す前と同じ |
| 15 | iPad Air 11 | 消しゴムで、となりの週の線を消す。投げなわで、線をとなりの週へ動かす。↶ を押す | 消せる。動かせる。↶ で元に戻る |
| 16 | iPad Air 11 | 投げなわで線を選んだまま、指で横に動かす | 選んだ線が外れない |
| 17 | iPad Air 11 | となりの週に書いて、すぐにアプリを完全に閉じ、開き直す | 書いた線が残っている |
| 18 | 1.3 の iPad と iPad Pro 13 | 1.3 でまたいで書いた線を、Pro 13 で見る | 片方の週にだけ出る（消えていない）。1.3 の端末ではつながって見える。Pro 13 では、はみ出した部分が紙の端で切れ、まわりの余白に線が出ていない（投げなわで動かしている間だけは余白に見えることがある） |
| 18b | 1.3 の iPad と iPad Pro 13 | 1.3 の iPad で、週のページの 24 時の下（自由メモ）に書く → Pro 13 で同じ週を見る | Pro 13 には出ない（古い版は週のメモを描かない。消えてはいない。29 で確かめる） |
| 19 | iPad Pro 13 と 1.3 の iPad | Pro 13 で、18 の線を消しゴムで消す（別の線を投げなわで動かしてもよい）→ 1.3 の iPad で見る | 1.3 でも消えている（動かした線は、動いた先に 1 本だけ） |
| 20 | iPad Air 11 | 設定 › ページ の「前後のページを横につなげる」をオフにする。オンに戻す前に 20b をする。その後、またオンに戻す | オフで 1 ページずつになる。オンに戻すと、またいだ線がつながって見える |
| 20b | iPad Air 11 | 20 のオフの間（オンに戻す前）に、週のページを 24 時の下へすべらせる | オフでも 24 時の下に週のメモがあり、書ける |
| 21 | iPad Air 11 | 週のページの PDF を書き出す | となりの週から入ってくる線の、紙の中の部分が出る |
| 21b | iPad Air 11 | 18b でメモに書いた週と、メモに何も書いておらず、となりの週のメモから線も入っていない週の PDF を書き出す | メモに書いた週は、24 時の下のメモと手書きも出る。書いていない週は 24 時まで |
| 22 | iPad Air 11 | 設定で週の始まりを日曜にする。また月曜に戻す | 日曜始まりで横につながる。月曜に戻すと前の線が見える |
| 23 | 1.3 の iPad と iPhone | 片方で書き足し、もう片方を開く | 書き足した線が届く。上の印は「保存済み」 |
| 24 | 1.3 の iPad と iPhone | 片方でホーム画面に戻って 1 分置き、また開いて書き足す。もう片方を開く | 届く。「停止中」や「別の iCloud アカウントです」は出ない |
| 25 | どれか 1 台（1.3） | 設定 › 同期 の「今すぐ同期」を押す | 「同期済み」になる |
| 26 | どれか 1 台（1.3） | 機内モードにして書く → 機内モードを切って開き直す | 書いている間は「オフライン」、戻すと「保存済み」。もう片方にも届く |
| 27 | どれか 1 台（1.3） | アプリを完全に閉じて（下の端から上へゆっくり指を動かして止め、てがきカレンダーの絵を上へ払う）、開き直す | いつものページが出て、書いた線が全部残っている。「別の iCloud アカウントです」は出ない |
| 28 | 1.3 の端末 | 月と年のページで、いつもどおり書く・動かす | 今までと同じ（1 ページずつ） |
| 29 | iPad Pro 13 | TestFlight で 1.3 を入れて、18 の線と 18b のメモを見る | 18 の線がつながって見える。18b でメモに書いた線も出る |
| 30 | iPad Pro 13 と iPad mini | TestFlight › てがきカレンダー › 「自動アップデート」をオンに戻す | オンになっている |
| 31 | （分かれば） | もう 1 台の 設定 › 情報 の 2 行の本数と、古い版のまま使う期間 | 答えが無くても進めます |

---

## 12. 段取り・役・出し方

### 12.1 役

| 役 | 仕事 | 持ち物 |
| --- | --- | --- |
| K | TegakiKit の Span の部品と KitChecks、週のメモの Layout | §2 の TegakiKit の行 |
| L | 台帳とキャンバス（凍結の表の行を同じ commit で書き直す） | `Ink/InkLedger.swift`・`Ink/InkCanvasView.swift`・`Ink/InkOverlayView.swift` |
| S | `SpanSession`・`OnePageSession` と画面、H1〜H3 | `Span/SpanSession.swift`・`Span/OnePageSession.swift`・`Views/CalendarRootScreen.swift`・`SpanSessionTests.swift`・`ScreenEraseTests.swift` |
| Y | `SyncEngine` の 2 つの口とテスト | `Sync/SyncEngine.swift`・`SyncEngineSpanTests.swift`（`SyncEngineTests.swift` は変えない） |
| P | 紙・見出し・終日帯・PDF | `Paper/`・`StickyHeaderView`・`AllDayBandView`・`Export/` |
| U | 設定・案内・写真モード・UI テスト | §2 の U の行 |
| T | 試作版 | `Span/SpanPrototype*.swift`（台帳とキャンバスの写しを含む）・`PrototypeIsolationTests.swift`・試作だけの写真の引数 |
| C | CI・互換・凍結の表・lint の読む範囲・版 | §2 の C の行（`tools/span-compat`・`tools/compat-span`・`tools/span/TESTS_1_2_3.sha256`・`tools/l10n/lint.py`・`lint-skip.txt` を含む） |
| X・R | 訳・元を見ない逆翻訳 | `tools/l10n` の訳と `docs/i18n` |
| A・W | 店の文・SUPPORT | `docs/store/`・`docs/SUPPORT*.md` |
| リード | 順番・確かめ・本人への知らせ・提出・M7C.md | — |

### 12.2 段と目安の日（2026-11-11 時点。M7C.md に実績を書いて直す）

| 段 | 目安 | 中身 | 関門 |
| --- | --- | --- | --- |
| S0 | 11/11 | この契約 | 本人がまとめを読む（返事は要らない） |
| S1 | 11/12〜11/19 | K の Span の部品（TegakiKit だけ）と KitChecks、段 0 の約束（§4.1）と fixture（§4.2）と `SpanLayout.eventTarget`（§4.3 の Kit の分）、試作の写し（T）、凍結の表の手順の準備。**凍結の表のファイルとふつうの画面は変えない**（§4.4 の台帳の組の印と §4.3 の画面のつなぎ込みは S4・S5） | この Mac の KitChecks が緑 |
| S1' | 11/16〜11/20 | 年齢区分の 2 問を版を出さずに（§9.1 の 1・2） | — |
| S2 | 〜11/20 | 見本の画像（span-shots の最初の形。試作の画面から、§4.5）と確認ページ | 全部そろってから 1 回で書く |
| S3 | 〜11/21 | 試作版を TestFlight へ（`span_prototype`）。ふつうの画面とデータのコードは 43fe366 のまま | 機械で確かめ、結果を M7C.md に書く: (1) 凍結の 18 ファイルが 43fe366 の表で `shasum -c` OK（testflight.yml の段）、(2) `git diff 43fe366 -- Sources/TegakiCalendar` が `Span/SpanPrototype*.swift`・`SettingsScreen.swift` の `#if SPAN_PROTOTYPE` の入口・生成された文の表の試作のキーの行だけ、(3) span-shots の `PrototypeIsolationTests` が 4 本以上・失敗 0、(4) J-4 の日本語の写真が 43fe366 と同じ（違ってよい写真は 0 枚） |
| S4 | 11/21〜（感想の期日まで） | 本人が試作を触る（連休 11/21〜23）。待つ間に L の台帳（§3.3）と組の印（§4.4）と lint の読む範囲（§6.4 の手順 1）を始める（画面に出ない部品） | **試作が届いた後の最初の土日の、次の水曜まで**（11/21 に届けば 11/25）に感想が無ければおすすめのまま |
| 判断 | **11/27** | 年齢区分の 2 問が公開中の App 情報に見えないなら、1.2.4 を作る（§9.1 の 3）→ 12/4 までに提出 | 本人に知らせる |
| S5 | 11/27〜12 月 | B-1 の本体（L のキャンバス・S・Y・P・U・C、§3.12 の写真の引数）。キーが固まったら X・R・A を並べて進める。ふだんは `r13-quick` で速く回す（§10.6） | — |
| 判断 | **12/9** | 本体（§1.5 の 1〜11 と、12 のうち §6.4 の手順 4 を除く分）が全部のジョブで緑か。緑なら早い道、そうでなければふつうの道。1.2.4 をまだ出していなければ、年齢区分の 2 問を 1.3 で答えるか 1.2.4 で答えるか（§9.1 の 4） | 本人に知らせる |
| 早い道 | 12/10〜12/16 | 週のメモ（〜12/11）→ TestFlight 1.3 → 確かめ表（12/12〜13 の週末）→ 確認ページ →「提出して良い」→ 12/16 までに提出 | 12/16 までに出せなければふつうの道へ。**年齢区分の 2 問がまだなら、すぐ 1.2.4 を作って 12/18 までに提出。無理なら 1/5〜1/8 に提出**（§9.1 の 4） |
| ふつうの道 | 12/10〜1/15 | 本体を仕上げる。12/19〜1/4 は審査を待つ工程を置かない | **1/15**: 本体（12/9 と同じ意味）が緑なら週のメモを始める。緑でなければ週のメモは 1.4.1 へ |
| S6 | 1/16〜1/22 | 週のメモ（入れるとき）・凍結の表の作り直し（§6.4 の手順 4）・試作の写しを消す・店の文の仕上げ → TestFlight 1.3 | — |
| S7 | 1/23〜1/24 | 本人の確かめ表（週末） | — |
| S8 | 1/25〜1/29 | 「1.3 を審査に提出して良い」→ 提出 | — |
| S9 | 2/1 ごろ | 審査に通ったら「1.3 を公開して良い」→ 公開 →「まとめて良い」→ main へ | — |
| 前ぶれ | **2/5** | 本人の確かめがまだ始まっていなければ知らせる | — |
| 決まり | **2/15** | B-1 を提出できなければ、Xcode 27・Duo の版を先に（§12.4） | — |

- Claude の週の使える量が 95% に届いたら、その週は止まる。1/15 と 2/15 の関門の前には 1 週以上の余裕を置いた（1/15 の前に 12/19〜1/4 の作業、2/15 の前に 2/1〜2/14）。年齢区分の 2 問は 11 月中に片づけ（1.2.4 なら 12/4 に提出）、12 月の止まりに引きずられないようにした。進み具合は M7C.md に残し、止まっても再開できるようにする。
- 作業の木はスクラッチパッド（`/private/tmp` の下）にあり、毎日 0:00 の掃除で古いファイルが消えうる。実装が始まったらこまめに commit し、リードが `r13` を GitHub に上げて控えを残す（このワークフローの外の仕事）。

### 12.3 出し方（本人の言葉が要る所。一覧は §0.5）

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | 各役 | この契約のとおりに作り、`r13` に commit | 不要 |
| 2 | リード | `r13` を GitHub に上げ、CI が全部緑 | 不要 |
| 3 | リード | 見本の画像の確認ページ、試作版の TestFlight と手順（手順 0 は 11/20 までに先に送る） | 答えは任意。手順 0 の操作 |
| 4 | リード | 新しい文・店の文・写真・SUPPORT の全文（日本語・英語）の確認ページ（1 回） | 「**この内容で入れてよい**」（SUPPORT の承認もこれに含む） |
| 5 | リード | testflight.yml を `r13` で走らせ、TestFlight 1.3 を上げる。確かめ表（§11.3）を番号付きで渡す | 不要 |
| 6 | 本人 | 確かめ表 | 「全部○」か×の所 |
| 7 | 本人 → リード | 提出のお願い | 「**1.3 を審査に提出して良い**」 |
| 8 | リード | Connect に版 1.3 を作り（§9.1 の 2 の入れ物が 1.3 のまま残っていればそれを使う）、16 ロケールの新機能の文・プロモーションテキスト・審査メモ・写真・ビルド（試作の番号でないことを確かめる）を入れて読み戻す。主言語を en-US に（§8.6）と年齢区分の 2 問（まだなら）。手動公開で提出（提出のスクリプト） | 2 問が API に無いときだけ「押した」の返事（§0.5） |
| 9 | 本人 → リード | 審査に通ったら公開。同じお願いで、main へまとめてよいか | 「**1.3 を公開して良い**」と「**まとめて良い**」 |
| 10 | リード | 公開の後、日本の App Store の表示が 1.3 になったら M7C.md に記録。公開のスクリプトの確かめで、Web の SUPPORT 2 ページが新しい文になっていることも見る（§8.7）。`r13` を main に `git merge --no-ff`、main の CI を見る。試作のビルドを期限切れに | — |

- 公開は、本人の確かめ（6）と本人の言葉（9）の後だけ。公開の言葉は前もってもらってもよい（1.2.3 と同じ、R1_2_3.md:333-339）。
- 提出のボタンは、本人の言葉の後にリードがスクリプトで押す（M7_PLAN §4「どの版にも共通」の「ボタンは本人」は、1.2 からこの形）。

### 12.4 2/15 の決まり

- 2027-02-15 までに 1.3（B-1）を提出できなければ、Xcode 27・iPhone Duo の版を先に出す。そのとき Duo の版が 1.3、横につなげる版が 1.4 になる（入れ替わるのはこの 2 つだけ）。本人への知らせは中身の名前で書く。
- 入れ替わったら、横につなげる版は Xcode 27 で作り、Duo の幅でも確かめる。凍結の表の作り直しと互換の fixture の基準は、先に出た版の上でやり直す。
- Duo の版は遅くとも 2027-03-15 に提出（2027 年 4 月から Duo の写真が要る見込み、M7_PLAN §4.5）。

---

## 13. 危険と減らし方

| 危険 | 減らし方 |
| --- | --- |
| 仮想の名前（`span~`・前置名）が保存・同期に漏れ、F4 で全端末に勝って線が見えなくなる | `SpanGuard`（Release でも、保存・取り込み・書き出し・PDF）、包み `SpanVirtualPage` と SPI の `ledgerPage`（台帳とキャンバスだけが見る、§2.1）、KitChecks と `testVirtualNamesNeverReachSaveImportOrExport`・`testPDFDrawsNeighborInkWithoutPrefixedNamesInThePage`（§6.1） |
| 見張り（`SpanGuard`）が強すぎて、`\|` を含む既存の id のページが保存できず線を失う | 鍵と cell は前置名の形と `span~` だけを見る。違反した項目だけを直して残りを保存（§6.1）。KitChecks で「取り込みで通れば保存でも通る」 |
| 割り込んだ外からの更新（`save` の中の `onRemoteUpdate`、先読みの間）で窓と台帳がずれる | `pendingRemote` に溜めて手順の終わりに当てる（D6）。テスト 3 本 |
| 「消して始める」の数秒の間に前のアカウントの線が送られる（H2） | `await` の前に画面を閉じ、保存を止める（§6.6）。4 つの割り込みのテスト |
| 安全網の merge で本物のページ id が `span~` に化ける（`pickPageId`） | 範囲は本物の id で作る。merge の後に確かめる。`testSafetyNetKeepsTheRealPageId` |
| 差分の取りこぼしで線が消える | 受け箱・間引かない・安全網・セッションに限る（§3.4）。回収が起きたら記録し Debug で止める |
| 墓標の取り違いで、画面に出ていないページの線が全端末から消える | 削除の守り (a)〜(c)、多すぎる削除は作り直し（§3.4、§3.16） |
| 古い絵と新しい台帳を比べて線を写す | `resetScroll` の守りを残し、ずらしの間も比べない（§3.6） |
| 出るページの保存に失敗して線が消える | 失敗したらずらさない（§3.6） |
| 他の端末の「全て消す」が戻る（H1）、アカウントの切り替えで前の線が送られる（H2・H3） | §6.6 の直しとテスト |
| 同期の確かめ（G1〜G3）を新しい口が素通りする | `pagesOpened` は `pageOpened` と同じ門、`enqueue`/`spawn`、テスト 54〜（§7） |
| 週の始まりの 2 つの形が 1 つの窓に混ざる | `SpanSession` は形ごと、切り替えは `saveAll` の後に新しいセッション（§3.9） |
| 手のひら・指で紙が横にずれる | Pencil の間と 0.5 秒は横の動きを断る。本人の実機（試作と確かめ表の 4）。だめなら設定のオフが最後の手段 |
| 見出しが 1 フレームずれる・ちらつく | 版つきの `PaperViewport` を同じターンで（§3.6）。span-shots のずらす前後の比べ |
| 重さ（線の多いページ、iPhone 横の日の広い帯（P-B6 イで窓は 9 ページ）） | 試作で測る。窓の上限と段 2（§3.15）。P-B9 では本人のいちばん多いページは 1016 本 |
| 中心の機能に気づかれない | 初めての案内（§3.14）、新機能の文、App Store の写真 |
| 古い版の端末との組み合わせで「線が消えた」と思われる | 新機能の文と SUPPORT に許す範囲を書く（§6.5）。確かめ表の 13 |
| 凍結の表のファイルを許していない所まで変える・1 ページの道が変わる | §6.4 の表、`TESTS_1_2_3.sha256`（1.2.3 の既存のテストのファイルを変えない）、1 ページの道に触れた行のリードの記録、lint が 4 つのファイルを読む（`lint-skip.txt`） |
| 試作が本人のデータに触れる（試作のビルドは本人のふだんのアプリと入れ替わる） | 試作のビルドの凍結のファイルとふつうの画面は 43fe366 のまま（testflight.yml の `shasum -c` と S3 の diff の確かめ）、§4.6 の 3 つの作り、`SyncStateStore(fileURL:)` を一時フォルダに、`PrototypeIsolationTests`（試作の宿主で 4 本以上、本物の ink フォルダのバイトを比べる）、入れるのは 2 台だけ、`SPAN_PROTOTYPE` は App Store のビルドに入らない検査 |
| 試作のビルドと本物の 1.3 の取り違え | 番号を M7C.md に書き、提出のスクリプトで照らす。期限切れは次のビルドが VALID になってから |
| 実機でしか分からないこと（PencilKit の大きな帯、手のひら、iOS 27） | 試作と確かめ表。CI のシミュレータは iOS 26.4、本人の端末は 27.2（M7A.md:494、R1_2_2.md:929） |
| 年末年始の審査の遅れ・本人の休み | 12/19〜1/4 に審査を待つ工程を置かない（§9.4） |
| 2/15 に間に合わない | 1/15 の関門で週のメモを外す。2/5 の前ぶれ。§12.4 |
| 年齢区分の期限（1/12）を過ぎる | §9.1 の 3 段（版なし → 画面 → 12/9 に 1.3 か 1.2.4） |
| Claude の週の使える量の上限 | 関門の前に 1 週以上の余裕。M7C.md に進み具合 |
| 作業の木が夜中の掃除で消える | こまめに commit、リードが GitHub に上げる |

---

## 14. 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| 段 0（約束と fixture・予定の口と組の印 0.1〜0.2、見本の画像 0.1〜0.15、試作版 0.4〜0.5（台帳とキャンバスの写しと、試作の宿主のテストの分を足した）） | 0.6〜0.85 | B_DESIGN.md:661 |
| B-1 土台 ＋ 週・日（Span と KitChecks 0.55、台帳 0.2、キャンバス 0.9〜1.0、SpanSession 0.9〜1.0、2 本の道 0.15〜0.2、紙・見出し・終日帯 0.4〜0.45、PDF・写真モード・CI・互換 0.4、設定・案内・手のひら 0.2、SyncEngine の 2 つの口 0.1、App Store 0.05） | 3.8〜4.2 | B_DESIGN.md:662（先読みを主スレッドに残す D6 で約 0.05 減るが、試作の計測しだいで戻るので数えない） |
| 週の下のメモ | 0.4〜0.5 | PLAN_WEEK_MEMO.md:48 |
| H1〜H3 の直しと `OnePageSession` | 0.15〜0.2 | この契約（1 ページの道の状態を移す分と、2 本の道の割り込みのテスト） |
| 互換の本物の 1.2.3（`tools/span-compat`・43fe366 の台帳のテスト）・`TESTS_1_2_3`・lint の読む範囲・速い道 | 0.1〜0.15 | この契約 |
| 訳・逆翻訳・16 ロケールの文・確認表・ja の店の写真 | 0.2〜0.3【推定】 | 1.2 は時間を測っていない（M7B.md:1563-1572） |
| **1.3 の合計** | **5.25〜6.2** | — |
| （1.2.4 を作るとき、別の版） | 0.1 | §9.1 |
| （1.4 に入れる、1.3 を Xcode 27 と Duo の幅で確かめ直す分） | 0.2〜0.3 | M7_PLAN §4.5（1.3 の契約で入れる約束）。窓の表の Duo の行・span-shots と UI テストを Xcode 27 で回す・本人の確かめの 2〜6 と 9〜10 をもう一度 |

- 本人向けの目安（1 里程 ≈ 1.5 週）では約 8〜9.5 週。これまでの実績はずっと速い（1.1 の約 1.5 里程は契約から main まで約 19 時間、1.2 は契約から公開まで約 6 日。git log の b4f7271 → e7b4d2f、M7B.md）。日程（§12.2）は、本人の確かめ・CI の 1 回 80 分ほど・審査・週の使える量の上限が律速になる前提で組んだ。
- CI の回数の見積もり【推定】: キャンバスと `SpanSession`（約 1.8〜2.0 里程）は CI でしか確かめられない。S5 の間は `r13-quick`（約 20 分）を 1 日 4〜8 回、全部のジョブ（72〜82 分。span-shots と互換の 1.2.3 の分で 90 分前後になる見込み）は関門の前と週に 2〜3 回。途中の push は前の実行を止めるので、全部を回している間は `r13` に push しない。

---

## 15. 既定で決めたこと（本人に報告する）

1. 版の番号は 11/7 の答えのもの（月 1.7・年 1.8）。作業の指示の文の「月 1.6・年 1.7」は 11/7 より前の番号なので使わなかった（M7_PLAN §5 に「こちらが優先」）。
2. はじき・さらに縮める・月の並べ方は、全部おすすめ（P-B5 ア・P-B10 ア・P-B3 ア）。iPhone 横は 11/18 の本人の答えで P-B6 イ。月の 3 通りの見本は月の版の前に撮る。
3. 試作と見本は、答えが無くても、試作が届いた後の最初の土日の次の水曜（11/21 に届けば 11/25）から先へ進める。
4. 「B-1 を作り始める前に見てもらう」は、ふつうの画面に出る部分（キャンバス・画面）を指すと読み、画面に出ない部品（TegakiKit の Span）は 11/12 から、台帳は試作を上げた後（S4）から先に作る（§0.6 に書いた）。
5. 隣のページは主スレッドで 1 ページずつ読む（D6）。
6. `SyncEngine` には 2 つの口だけ足す（D5）。試作のエンジンは変えずに作る（D13）。
7. 凍結の表の名前は変えず、同じ commit で行を書き直す（D9）。
8. 0-37: 6 件とも日本語のまま例外に残し、理由の字だけ直す（D25。「手書きの紙」は UI テストの印で利用者に出ない）。
9. 主言語を en-US に替える（1.3 の提出のときだけ。日本で英語が出たら次の版で戻す）。nl-NL・sv は足さない（§8.6）。
10. App Store の写真の先頭に 1 枚足す（D26）。ja も撮る。
11. 今ある穴 H1〜H3 を 1.3 で直す（D22）。H1 の直しでは、他の端末が全て消した後、その知らせが届くまでにこの端末で書いて送っていない線も消える（他の端末の「全て消す」に従う、§6.6）。新機能の文の H1 の 1 行は、テストで穴が再現したときだけ「ありうる問題を直しました」の形で書く（§8.3）。§0.8 で本人に知らせた。
12. 年齢区分の 2 問: 版なしで試す → 版の入れ物で試す → 11/27 に 1.2.4（12/4 までに提出）→ それでも残れば 12/9 に 1.3 か 1.2.4、早い道でつまずいたら 12/18、だめなら 1/5〜1/8（§9.1）。1.2.4 はコードを変えない（米国の直しを入れるときは別、§9.2）。
13. 中国の 2027 年の祝日は、1.2.4 を作るならそこに、作らない（入れられない）なら 1.3 に、そのときに了承を聞いて入れる（§9.3、§1.5 の 16）。
14. 12/19〜1/4 は審査に出さない（§9.4）。
15. 週のメモの形は罫線だけ（見本で最終確認）。1/15 の関門は「本体が全部のジョブで緑」。
16. 評価の依頼の「訪問」は焦点のページで数える（D20）。
17. 線の予算と「メモ欄はここまでです」は持ち主のページ（D21）。
18. PDF は隣から入る線も描き、自由メモを含めるかの判定にも数える（D17）。
19. 予定の 2 つは口と印だけ（D23）。
20. 互換の本物の相手は 1.0・<1.1.1>・1.2.3。`tools/compat10/EXPECTED_MIN` は変えず、新しい下限 `tools/compat-span/EXPECTED_MIN` を置く（D10）。compat-span は 1.3 の本物の保存の道で作る。
21. 日本語の写真の基準は新しいファイル（0c-35）。
22. B-1 の写真は新しいジョブ（D11）。
23. 確かめ表では、もう 1 台の本数と古い版の期間を「分かれば」で聞く（P-B9 の残り）。
24. 1.2 から持ち越した細かい訳の直しは 1.3 に入れない。
25. 1.4 の確かめ直しは 0.2〜0.3 里程と見積もった。
26. 試作は 43fe366 のふつうの画面とデータのコードに、Kit の部品と試作専用の写しを足して作る（D12）。入れるのは iPad Air 11 と iPhone の 2 台。Pro 13 と mini は TestFlight の自動アップデートをオフにしてもらう（§4.6 の手順 0）。
27. 見本の画像は試作の画面から撮る。iPad の横は CI で撮れないので、窓の表は KitChecks で固定し、見た目は試作と確かめ表で見る（§4.5）。
28. 保存の見張りは、違反した項目だけを直して残りを保存する（ページ丸ごとは断らない）。`|` を広く禁じるのは、このセッションで作った線だけ（§6.1）。
29. 1 ページの道の状態を `OnePageSession` に移す（動きは H1〜H3 のほか変えない）。テストで動かせるようにするため（D3 の 7）。
30. 1.2.3 の既存のテストのファイルは変えず、新しいテストは新しいファイルに置く。`makeId` の型は変えず、新しい道だけの `ownerId` を足す（§3.3、§6.4）。
31. lint は 1.3 で変える 4 つのファイルも読む（`lint-skip.txt` に分ける。§6.4 の手順 1）。
32. 取り込みでは画面の番号を進めない（D7）。
33. 外からの更新は、保存・ずらし・先読みの手順の間は溜めて、終わりに当てる（D6）。
34. 主言語の切り替えは 1.3 だけ（1.2.4 では替えない）。サポートページの承認は確認ページの 1 回にまとめた（§8.6、§8.7）。
35. 確かめ表は端末を「iPad Air 11」「iPad mini」「iPad Pro 13（古い版）」と分け、iPad の横・指でも書く・斜め・回転・日付のタップ・投げなわ中の横の動き・古い版で消す・古い端末を 1.3 にする・自動アップデートを戻す、の行を足した（§11.3）。

---

## 16. 確かめていないこと

- PencilKit が、iPhone 横の日の帯（最大倍率 × 15 ページ（P-B6 イの後は 9 ページ） × 紙の高さ 8,400 lu）でちらつかず、メモリに収まるか（試作で測る）。
- 手のひらで紙が横に動かないか（本人の実機だけ）。`majorRadius` で手のひらを見分けられるか【推論】。
- 古い版の iPad で、紙の外の点が余白に描かれるか切れるか（§4.5 の写真で確かめる）。
- 1.1.1 の倍率の後も、週・日の窓の表（V と R）が B_DESIGN と同じか（KitChecks で計算し直す）。
- 年齢区分の 2 問を版を作らずに答えられるか（11/16 より後でないと試せない）。画面の言葉。期限を過ぎたときに何が起きるか。
- 主言語を en-US にしても、日本の App Store で日本語が出るか（公開の後に確かめる）。
- Apple の年末の審査の予定。
- 中国の 2027 年の祝日が `python-holidays` の新しい版に入る時期。
- 1.2 を出した日のロシアの店頭の結果（記録に無い、M7B.md:2012）と、EU の届け出の結果（2026-11-09 の時点で審査中）。
- 今ある穴 H1〜H3 はコードを読んで見つけた。実際に起きたという知らせは無く、実測もしていない（`ScreenEraseTests` で、直しを外すと落ちることを確かめる、§6.6）。
- 試作のビルドを入れた端末を、アプリを消さずに App Store の版へ戻せるか。
- 年齢区分の 2 問を、版の入れ物の「直せる App 情報」で答えたとき、Apple が「答えた」と数えるか。入れ物の版の名前を提出の前に 1.2.4 に変えられるか（§9.1 の 2）。
- `SpanRerunUITests` と互換の 1.2.3 の分で、build-and-test・compat-v1-0 がそれぞれの上限に収まるか（§10.6）。
- 週のメモで、1.2 までに投げなわで 24 時の下へ動かした線がメモ欄の上に見えるようになるか。→ 11/18 に閉じた（§5.2 の注。投げなわでは 24 時の下へ動かせない）。
- Web 版がアプリの線を読まないこと（Web のリポジトリはこの作業場所に無い）。
- GitHub の macOS のランナーが同時にいくつ走れるか。`macos-26` のイメージに Xcode 26.6 が 2027 年 2 月まで残るか（無くなると既定の Xcode で走り、J-4 の env.txt で気づく）。
- fr・de の直した文が元を見ない逆翻訳を通ったか（M7B_CONTRACT.md:2268 #41、M7B.md:1470）。1.3 の訳の流れで、その 2 か所ももう一度逆翻訳に通す。
- 本人の iPad は 3 台（mini・Air 11・Pro 13、M7A.md:494）。B_DESIGN は 11 インチを「本人の iPad」と書き、P-B9 の答えの文脈は mini（M7B.md:1937）。写真と確かめ表では 11 インチと mini の両方を見る（§11.3 で端末を分けて書いた）。

---

## 17. 採らなかった案と、読み手の指摘の扱い

| 案・指摘 | 扱い | 理由 |
| --- | --- | --- |
| 先読みを主スレッドの外で（B_DESIGN §2.4 の 10） | B-1 では採らない（D6）。試作で 16 ms を超えたら 1.3 の中で足す | `InkPageStore.load` は `.bak` に移すので読むだけではない。1 ページは軽い（P-B9） |
| 記録の削除を画面で見分ける（「空のページでファイルが無い」） | 採らない（D5） | 推し量りより明示の口 |
| 試作のために `SyncEngine` の工場に `store` の引数を足す（B_DESIGN.md:584） | 採らない（D13） | 今の `init` で作れる。凍結の行を増やさない |
| 試作を別のブランチに | 採らない（D12） | 土台の部品が二重になる。代わりに、試作のビルドでは凍結のファイルとふつうの画面が 43fe366 のままであることを機械で確かめる |
| 試作のために凍結の表の `InkLedger`・`InkCanvasView` を手直しする | 採らない（D12。批評の指摘） | 試作のビルドは本人のふだんのアプリと入れ替わり、本人の手書きが確かめていない台帳を通る。手直しは試作専用の写しへ |
| 保存の見張りで `\|` を鍵と cell の全部で禁じ、違反したらページごと断る | 採らない（§6.1。批評の指摘） | すでにあるデータの `\|` で、そのページが二度と保存できず線を失う |
| iPad の横を写真モードの「横の大きさの入れ物」で撮る（`--screenshot-canvas-size`） | 採らない（§4.5） | 本物の横ではない写真が増えるだけ。窓の表は KitChecks で、見た目は本人の実機で見る |
| 中国の祝日を 1.3 に入れない | 採らない（§9.3） | 1.2.4 を作らないと、春節（2027 年 2 月）を推定のまま迎える。データだけの変更で、確かめは CI |
| 凍結の表の名前を変える（`DATA_1_3` など） | 採らない（D9） | `build.yml:182` が名前で読む。lint の読む範囲は、名前ではなく別の一覧 `lint-skip.txt` で決める（§6.4 の手順 1） |
| 互換の相手に本物の 1.2.3（43fe366）を足す | **採った**（0c-33。第 1 版の前の見直しで変えた） | 凍結の外の Layout と画面が 1.1.1 から変わっており、日曜の週を開いて描くのは 1.2.x だけ |
| `EXPECTED_MIN` を上げる | 採らない（D10） | `tools/compat10` を変えない約束（M7B_CONTRACT.md:503）。欠けは `CompatSpanTests` の一覧で見つける |
| nl-NL・sv を足す | 採らない（§8.6） | 主言語を en-US にすれば要らない |
| 0-37 の 6 件をキーに（全部、または「手書きの紙」だけ） | 採らない（D25） | どれも利用者に出ない（記録のシートは TestFlight と審査のビルドだけ、「手書きの紙」は UI テストの印）。訳と逆翻訳をかける意味が無い |
| 月の 3 通りの見本を 1.3 の前に | 採らない（0c-20） | 1.7 で決めること。1.3 の見本を小さくして早く見てもらう |
| 日の自由メモのそろえを作らない（1.1.1 で 6,000 lu になったので） | 採らない（D16） | 週のメモと同じ部品で、5,950 lu を超えた線では要る |
| H1〜H3 を 1.2.4 で直す | 採らない（D22、§9.1）。ただし米国の直しで 1.2.4 がコードを変える版になるときは、同じ日に決め直す（§9.2） | 1.2.4 はコードを変えない版にして、審査と確かめを軽くする。B の安全網と合わせて確かめる。本人には §0.8 で知らせ、早く直したいときは言ってもらう |
| 週のメモを 1.3 の前の別の版で | 採らない | 本人の答え（11/7、1.3 の最後の部品） |

---

## 18. 記録

- 2026-11-11 契約の第 1 版（読み手 5・批評 3 の見直しの後）
- 2026-11-12 S1 の Kit の直し（`r13` の 55f11a6）に文を合わせた: §2.1（`deltas` の `aliases:` は既定値なし・`unroutedNames(in:aliases:)`・`compose` の `session:`・`aliases:`・`SpanVirtualPage.ledgerPage` は `@_spi(SpanLedger)` で、漏れは実行時に `SpanGuard` が止める・`deliver(_:unrouted:)`）、§3.3 の 1（新しい道では台帳が id を作る 3 か所の全部が `ownerId`）、§3.4 (d)（ページに戻らない名前の記録）、§4.6 (a)（試作の窓は本物の id で組み、`proto-<id>` で保存する）、§10.2（L のテスト 1 本）、§13 の 1 行。契約からのずれとして M7C.md にも書く
- 2026-11-18 P-B6 イ（iPhone 横の一覧の上限。本人の試作の感想、11/18）を範囲に入れた: §0.1（「今日」）、§0.6、D5、§1.5 の 17、§1.6、0c-18、§2、§2.1、§3.6（窓の表と新しい点。上限ありの一覧で今日のページを開く高さと「今日」はリードの決定）、§3.16、§6.4（InkCanvasView の行・D9 の理由・1.2.4 の行）、§10.1、§10.2、§11.2、§11.3 の行 14、§13、§15 の 2、§16。作り方は計画 PLAN_PB6（第 2 版。リポジトリの外で、骨組みは M7C.md に書く）、結果は M7C.md
- 2026-11-19 S6 で試作を消した（§11.1 の 4）。§4.6 の頭に記録の注を足した（D12・§10.6 の試作の作り方は記録として残す。作り方はタグ `r13-proto-1`）
- 2026-11-19 S6 の直しの段（見直し S6-RM-3）: §4.6 の注が記録として覆う所を、§4.5・§10.2 の T・§10.5 の (1)・§10.6 の試作の行・§12.2 の S3・§13 の試作の行まで広げた。§11.1 の 1 の span-shots に、S6 からは span-shots-app と読む 1 文を足した

（結果は [M7C.md](M7C.md) に書く。ここは契約の版の記録だけ。）
