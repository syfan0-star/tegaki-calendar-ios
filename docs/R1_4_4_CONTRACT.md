# 1.4.4 実装契約（月と年に手書きしても枠を広げない）

> **第 1 版（2026-11-30）**: 本人の 11/30 12:14〜12:2x の依頼を受けて、1.4.3 を審査に出している間（11/30 07:52 提出・手動公開）に前倒しで書いた最初の版です。
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§0.4 の 8 つの問いに答えていただけると確定します（答えが無ければ既定で進めます）。§9 の確かめ表は、TestFlight のビルドが届いたときに Claude が番号を書いて改めて渡します（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.4.4 の作業はこの文書に従います。元は本人の 2026-11-30 の 3 つの言葉（§1.2）、調べ役の案（scratchpad の `nogrow/options-result.txt`: おすすめの案 A、8 つの問いと既定、版 1.4.4、作り方 Y、確かめ表の行。その数は `nogrow/options/sim-output.txt`・`nogrow/mechanism/sim-output.txt` の写しの計算）、[M7_PLAN.md](M7_PLAN.md)（1.4.4 の枠と「1.0 の端末の手書きを動かさない・消さない」）、[DESIGN.md](DESIGN.md) §2.2・§3.4（:416-418 の「紙の仕様として受け入れます」をこの版で取り消す）、[R1_4_3_CONTRACT.md](R1_4_3_CONTRACT.md)（節の形・CI・写真・出し方の前例）と [R1_4_3.md](R1_4_3.md)（記録、リードの決め 7〜9、J-4、揺れの読み方）です。**食い違う所はこの文書が優先**です。結果と前もっての宣言は `docs/R1_4_4.md` に書きます（§13 は契約の版の記録だけ）。節の形は小さな版の [R1_4_2_CONTRACT.md](R1_4_2_CONTRACT.md) にそろえました。
>
> **材料と行番号**: 行番号は枝 `r143` の 994d296（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.4.3 の確かめた commit ebf8e8b と 1 バイトも同じ。`git diff --stat ebf8e8b 994d296 -- Sources TegakiKit Tests tools .github project.yml` が空【事実】）。この契約の書き手が 2026-11-30 に主な行をコードで読み直した（§12.2）。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。印: 【事実】はコードか記録で確かめた事、【推定】は事実から考えた事、【未確認】は確かめられなかった事、【計算】は数で出した事（調べ役が r143 の計算部品をそのまま写して動かした結果を含む。画面の部品は通していない）。決定の番号は **0h-1〜0h-36**（§11。1.4.3 の 0g-n の続き）。

---

## 0. まとめ（本人向け）

### 0.1 1.4.4 ですること

11/30 のお言葉「月、年カレンダーにてがきしても、枠が拡大しないよう仕様変更してください」のとおりに、**月と年のページでは、手書きでマス（行）の高さが広がらないようにする**版です。

**今（1.4.3 まで）**
- マスの下の方まで書くと、ペンを離して 0.3 秒後に、その週の行（年なら 12 か月分の、その日付の行）が下へ広がります。
- 字の一部（下の画）が下のマスに入っていると、その部分だけが下の行と一緒に下がり、字が割れて見えます。たとえば 10 月 8 日のマスの下に「土」を速く書くと、下の横棒だけが iPad で約 3〜6 mm 下がります。これが「文字がずれる」です。
- 1.4.3 の横つなぎでは、となりの月のいちばん下の行や、となりの年の同じ日付の行も一緒に動きます。

**1.4.4 では**
- 書いても行は広がりません。何も動かないので、字は書いたその場所から動きません。
- マスからはみ出した所は、書いたとおりに見えます。下のマス（次の週、年なら次の日付）や、日付の数字・予定の帯の上に重なります（おすすめの案 A）。
- 横につないだ月と年でも同じです。書いても、となりの月・年の行やメモ欄の区切りの線は動きません。
- 予定（終日・時刻）が多い日は、今までどおり行が広がります（予定が全部見えるように。§0.4 の問い 2）。
- 月のいちばん下のメモ欄は今のままです（最初から下へ長く開いています）。
- 月のいちばん下の週からメモ欄へはみ出した字も、PDF に入るようにします（問い 5）。
- iPad も iPhone も同じ決まりです。

### 0.2 変わらないこと

- 書いた線の保存の形・iCloud の記録・書き出しの形は変えません。**今までの手書きのデータは 1 本も変わりません**（行の高さは保存しておらず、開くたびに計算しているため）。
- 週と日のページ（下の「自由メモ」が伸びるのを含む）、横につなげる設定、等倍、「‹ 今日 ›」、利き手、ツールバー、ペンの色、メモ欄の紙は、そのままです。
- iOS 17 以上の iPad・iPhone で使えるのも同じです。データは集めません。広告もありません。値段も同じです。
- **見え方が変わる所が 1 つあります**: 前の版で 1 つのマスに何行も書いて行が広がっていた所は、1.4.4 では行が広がらないので、2 行目から下が次の週の行やメモ欄の上に重なって見えます（例: 11 月 25 日に 3 行書いた所は、2 行目が次の週の上、3 行目がメモ欄の上）。消えてはいません。気になる字は、投げなわで囲んで上へ動かせます（問い 3）。年の 31 日の行の下の方に深く書いた字は、紙の下の端より下になり、見えにくくなる見込みです【推定】。

### 0.3 版の番号・順番・目安の日

- 版の番号は **1.4.4** です（問い 7）。1.4.3 の公開の後、1.5（指で予定）の前の小さな版です。ほかの版の番号は変えません。
- 1.4.3 は 11/30 07:52 に審査に出してあり、「1.4.3 を公開して良い」「まとめて良い」もいただいています。**1.4.3 は今の形のまま出します**（取り下げて混ぜると、確かめ表を最初からやり直すことになるため）。
- この約束と作る準備は、今から前倒しで進めます（1.4.3 と同じコードの上で作れます）。**審査に出すのは 1.4.3 が公開された後**です（1 つのアプリで審査に出せる版は 1 つずつのため【推定】）。
- 年末の前（12/18 めど）の提出をねらいます。12/18 までに出せなかったときは、1.3・1.4.3 と同じく、年末年始（12/19〜1/4）は審査に出さず、1/5 から出します。

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 11/30 | この約束（第 1 版）と記録の骨組み | このまとめを読む。8 つの問いに答える（答えが無ければ既定） |
| 11/30〜12/1 | 自動の確かめの準備（版の番号・比べる元の写真・1.4.3 のテストの守り） | なし |
| 12/1〜12/2 | 直す（画面側の 2 か所と PDF）・テスト・写真 | なし |
| 12/2〜12/3 | 新機能の文（16 の言葉）・サポートページ（日本語・英語）・審査メモ | なし |
| 12/3〜12/4 | TestFlight 1.4.4（ビルド 34 以上）と確認ページ | 確かめ表（§9）、「この内容で入れてよい」 |
| 1.4.3 が公開され、確かめ表が全部 ○ になった後 | 審査に提出（手動公開） | 「1.4.4 を審査に提出して良い」 |
| 審査が通った後 | 公開 → 本流にまとめる | 「1.4.4 を公開して良い」「まとめて良い」 |
| 12/18 | 年末の前の最後の提出日の目安（12/19〜1/4 は審査が遅れることがある。確かな話ではありません） | — |

- 自動の確かめは 1 回に 1 時間半〜2 時間かかり、1 日に回せるのは数回です。直しが要れば、日が 1 日ほどずれます。進められる所は前倒しします。

### 0.4 本人にお願いすること（言葉と操作の一覧。ほかの節はここを指します）

- **8 つの問い**（「全部既定で」の一言でも、「1 は A、ほかは既定」のようにでも構いません）。12/3 ごろの最後の自動の確かめを始める前までにお答えが無ければ、既定で作ります。その後でも替えられます（作り直しと、確かめ表の一部のやり直しになります）。B・C・D を選ぶと作り方が大きく変わるので、約束を作り直して日が延びます。
  1. はみ出した字は、**A そのまま見せる**（下のマスに重なる）と、B マスで切って見せない、のどちらにしますか。**既定: A**（B は切り口で「土」が割れて見え、ずれが残ります）。
  2. 予定（終日・時刻）で行が広がるのは、今のままでよいですか。**既定: 今のまま**（店の説明「終日の予定は省略せずに全部表示します」と、利用規約の「終日の予定が増えてマスが大きくなっても、書いた場所についていきます」を守るため）。
  3. 今ある、広がった行に書いた字は、新しい版でそのまま下のマスに重ねて見せてよいですか。**既定: そのまま**（データは変えません。気になる字は投げなわで動かせます）。
  4. 月のいちばん下のメモ欄は、今のまま（最初から下へ長く開いていて、下に動く物が無い）でよいですか。**既定: 今のまま**。
  5. PDF で、月のいちばん下の週からメモ欄へはみ出した字も入れますか。**既定: 入れる**（範囲を広げます）。年の 31 日の下（紙の外）へはみ出した分は、画面でも PDF でも出ないままです。
  6. 設定で元の動き（書くと広がる）に戻せるようにしますか。**既定: 付けない**。
  7. 版は 1.4.4（1.4.3 の公開の後、1.5 の前の小さな版）でよいですか。**既定: 1.4.4**。
  8. ずれを見たのは、確かめ表の行 2 の場面（境目をまたいだ字の下だけが下がる、または書いた所から下が全部下がる）と同じですか。**既定: 同じとみなして進めます**。写真か一言があれば確定できます（確かめ表の行 2 で、お手元の古い版の iPad mini でも確かめていただきます）。
- **確認ページ 1 回（12/3〜12/4 ごろ）**: 直す前と後の写真（月と年、iPad と iPhone、横につないだ所、PDF）、新機能の文（16 の言葉）、サポートページの変わる所（日本語・英語）、審査メモを 1 つのページで見せます。「**この内容で入れてよい**」の言葉をください。アプリの画面の字（設定や案内の文）は変わりません。
- **TestFlight 1.4.4 の確かめ表**（§9）。**本人の端末でしか確かめられません。** iPhone Duo の行は「—」で構いません。
- **できれば: iPad mini を、確かめ表の行 15 まで 1.4.4 にしないでください**（古い版での見え方を見るため。1.4.2 でも 1.4.3 でも構いません。1.4.3 の公開で App Store から 1.4.3 が入るのは構いません）。TestFlight の 1.4.4 の知らせが来ても、行 15 まで「インストール」を押さないでください。TestFlight のアプリで、てがきカレンダーに「自動アップデート」のスイッチがあれば、オフにしてください（無ければそのままで大丈夫です）。1.4.4 が入ってしまったときは、行 2 と行 15 は「—」で構いません（自動の確かめで見ます）。（この 1 行は、TestFlight のビルドをお送りするときにも、もう一度書きます。）
- **言葉**: 「**この内容で入れてよい**」「**1.4.4 を審査に提出して良い**」「**1.4.4 を公開して良い**」「**まとめて良い**」（1.4.4 を本流にまとめること）。前もってまとめてもらっても構いません（1.4.3 の 11/30 07:08 と同じ）。**本人がご自分の端末で確かめていない版は出しません。** 審査で戻されてアプリを直したときは、前にもらった公開の言葉は使いません。
- **年齢区分の新しい問いが App Store Connect に出たときだけ、お聞きします**（答えは本人の言葉でいただきます）。

### 0.5 本人が決めなくてよいこと

- 作り方（計算の部品はそのままにして、画面に渡す手書きの深さを月と年だけ変える）、テスト、写真、訳の手順、提出の道具。どれも既定で決め、理由を §11 に書きました。
- 1.4.3 を取り下げずに、今の形で出すこと（§0.3）。
- 前にお答えいただいたことは、そのとおりです。もう一度お聞きすることはありません: 月の並べ方は ア（11/28）、iPhone 横の年は上限あり（11/18）、一覧より縮めない（11/7）、はじくと隣で止まる（11/18）。
- **言っていただければ替えられること**（問いにはしません）: はみ出した字の上に、日付の数字や予定の帯を重ねて描く（今は字が上。§3.6）。

### 0.6 知っておいてほしいこと

- **狭いマスに書くとき**は、2 本指で広げて小さめに書くと、マスに収まりやすくなります。年のマスはとくに小さく、iPad Pro 13 の縦の一覧で高さ約 37 pt（約 7 mm）です【計算】。
- はみ出した所の線は、**線の真ん中が入ったマスに保存されます**（今までと同じ決まり）。字の下の画が、下の日のマスのものになることがあります。そのとき、下の行が予定で広がると、その画だけが下がります（予定でずれることがあるのは今のままです。サポートページの「既知の制限」に書いてあります）。
- 予定で広がった行の下の方に書いた字は、予定を消して行が縮むと、下の行に重なって見えます（1.4.3 までは、手書きの分だけ行が残りました）。横につないだ月で、となりの月の予定が多いためにのびたいちばん下の行も同じです。
- 投げなわで囲んで「予定にする」と、今までどおり、囲んだ所の真ん中のマスの日になります。はみ出した所だけを囲むと、下の日になることがあります。
- 月をいちばん小さくしたときの大きさは、書いても変わらなくなります（行が広がらないため）。
- **古い版（1.0〜1.4.3）の端末では**、同じページを開くと、今までどおり行が広がり、字が割れて見えます。1.4.4 で境目を越えて書いた字も、古い版では行を広げます。データは同じです。iPad と iPhone の両方を 1.4.4 にすると、そろいます。Web 版は手書きを同期しないので関係ありません。
- 1.4.3 の「月の並べ方 ア」で、となりの月より予定が少ない月のいちばん下の行がのびるのは、今のままです（のびる理由が予定だけになります）。

---

## 1. 土台・決定・範囲

### 1.1 土台のコード

- 枝 `r144`。**前倒しで `r143` の頭（994d296。コードは ebf8e8b と同じ）から切る**。1.4.3 を main へ `--no-ff` でまとめた後に、main を `r144` へ `--no-ff` で入れ、`git diff ebf8e8b <r144 の頭> -- Sources TegakiKit Tests tools .github project.yml` が 1.4.4 で変えた物だけであることをリードが確かめて記録する（0h-1）。
- 基準のビルドは **ebf8e8b（ビルド 33、1.4.3 の審査に出したビルド）**、基準の通しの run は **46262872069**（ebf8e8b、attempt 2 で success。`docs/R1_4_3.md` の V）、同じコードの Duo の run は 46283062048【事実】。1.4.3 が審査で戻されてコードが変わったら、基準を替えて D0 からやり直す（§8.5）。
- 版は `MARKETING_VERSION "1.4.4"`（今は `project.yml:23` で "1.4.3"【事実】）。配る先は iOS 17.0 のまま（`project.yml:21`）、`TARGETED_DEVICE_FAMILY "1,2"`（`project.yml:22`）も変えない。ビルドの番号は testflight.yml の run 番号（`CURRENT_PROJECT_VERSION="${{ github.run_number }}"`、`testflight.yml:295`）で、1.4.3 が 33 を使ったので **34 以上**。
- この Mac には Xcode もシミュレータも無い（Command Line Tools だけ）。TegakiKit は `swift build` と KitChecks、アプリは `tools/typecheck/typecheck.sh`（`TYPECHECK_DEFINES=DEBUG` で `#if DEBUG` も見る）まで。**iOS の本当のビルド・単体テスト・UI テスト・写真は GitHub Actions の CI だけ**。作る人は commit の前に typecheck を DEBUG あり・なしの 2 回通す。Xcode 27.2（27B52）・XcodeGen 2.46.0 は 1.4.3 と同じで、道具は替えない。

### 1.2 本人の依頼と決定

**本人の言葉（2026-11-30、そのまま。時刻はリードの記録）**:
1. 12:14「次回から仕様変更を依頼します。現行では、月、年カレンダーにてがきした場合、枠が拡大します。この場合、文字がずれます。月、年カレンダーにてがきしても、枠が拡大しないよう仕様変更してください。」
2. 12:15「こうした方が、月、年カレンダーの美観もよいです。」
3. 12:2x「横に繋げると、その美観は無視出来ません。」

**この契約での読み方**:
- 「枠が拡大します」は、月の週の行と年の日付の行が手書きの下端 ＋ 12 lu まで伸びること（§3.1）と読む【推定。強い裏づけ: 月・年で手書きで大きさが変わる所はこれだけ】。メモ欄（月のいちばん下）は最初から 6,000 lu 開いていて、5,950 lu を超える線でしか伸びず、その下に動く物が無いので、依頼の「枠」には当たらないと読む（問い 4 の既定）。
- 「文字がずれます」は、行が伸びたときに、境目をまたいだ字のうち下のマスに属した画だけが下がる場面（§3.1 の 5）と読む（問い 8 の既定。確かめ表の行 2 で確かめる）。
- 「横に繋げると、その美観は無視出来ません」は、1.4.3 の横つなぎで、書いたことが隣の月・年の行のそろえ直しまで動かすこと（§3.1 の 6）を含めて止める、と読む。
- 「次回から」は、今の 1.4.3（審査中）を替えずに、次の版で、と読む（問い 7 の既定 1.4.4）。
- **この依頼は DESIGN.md:416-418 の決め**（行をまたぐ線のずれを「紙の仕様として受け入れます」）**を取り消す**。予定の数による行の伸びは残す（問い 2 の既定）ので、予定によるずれの受け入れ（同じ行の前半）は残る。

**前からの決まり（R1_4_3_CONTRACT §1.2 と同じ）**:
- 進め方: 「予定に拘らず進める」（11/13）、「どんどん進めて」（11/20）、進められる物は前倒し（11/8）、「計画に囚われることはありません。／どんどん進めていきましょう。」（11/29 18:54）。途中で許可を取らず、既定で決めて記録し、最後にまとめて報告する。
- 本人の言葉が要るのは、確認ページ・提出・公開・main へまとめる の 4 つと、本人が選ぶこと（§0.4 の 8 つの問い）と、実機の確かめだけ。
- **本人が自分の端末で確かめていない版は出さない**。Duo の行は「—」。
- Web 版は変えない（ほかの Pages は出さない約束）。公開の日に出すのは SUPPORT の 2 ページだけ。
- 本人の端末: iPad Pro 13・iPad Air 11・iPad mini（今は 1.4.2）・iPhone（18 Pro Max）。Duo は持っていない。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 版 1.4.4、CI の枝の配線（`r144*`）、J-4 の基準を ebf8e8b に、1.4.3 のテストの守りの表 `TESTS_1_4_3` | 0h-1・0h-14・0h-19・0h-30 | C | D0 |
| 2 | 画面側で、月と年のレイアウトに渡す手書きの深さを替える（月はメモ欄だけ、年は無し）。1 か所の関数 `FixedRows` と、それを呼ぶ 2 か所（`CalendarRootScreen.makePaper`・`SpanSession.monthInput`/`yearInput`） | 0h-2・0h-3・0h-6 | S | D1 |
| 3 | 月の PDF の範囲を、いちばん下の週からメモ欄へはみ出した線まで広げる | 0h-7 | P | D1 |
| 4 | 1.4.3 のテストのうち、手書きで行を高くして確かめていた 18 本の書き直し（行の高さは予定で作る） | 0h-15 | S・Z・P | D1（W1s・W1z・W1p） |
| 5 | 新しいテスト（単体・UI）、写真モードのはみ出しの見本、はみ出しの写真 | 0h-17・0h-31 | S・P・Z・U・C | D1 |
| 6 | 変異・Duo の確かめ | 0h-31 | 各役・C・U | D1c |
| 7 | 新機能の文（16 ロケール）・審査メモ・SUPPORT（日英）・文書 | 0h-22〜0h-25 | A・X・R・W・リード | D2 |
| 8 | 道具の移し（`asc143` → `asc144`、`confirm143` → `confirm144`。写真の入れ替えは無し） | 0h-29 | リード | T0 |

### 1.4 範囲外（1.4.4 ではしない。0h-11・0h-12・0h-20・0h-21）

- レイアウトの計算の部品（`MonthLayoutEngine`・`YearLayoutEngine`・`PaperGrowth`・`SpanAlign`・`SpanLayout`）の式の替え（作り方 X。§3.2 の比べ）。
- 凍結のデータのコード（`tools/compat10/DATA_1_1.sha256` の 20 行。`InkLedger.needsMoreRoom` を含む）の替え。書くたびの「同じ形になるだけの並べ直し」は残す（§3.3）。
- マスで切って見せる（案 B）、押したときだけ広げる（案 C）、設定で元に戻す（案 D）。本人が選んだときだけ、契約を作り直して扱う（§8.5）。
- 予定による行の伸び（問い 2 の既定で残す）、月のメモ欄の伸び（問い 4 の既定で残す）。
- 年の紙を 31 日の行より下へ広げること（§3.5）。
- はみ出した字の上に、日付の数字や予定の帯を重ねて描くこと（今は紙の上に手書きが重なる。§3.6。言えば替えられる、§0.5）。
- App Store の写真の撮り直し（§6.6）、アプリの画面の字の替え（§7.1）。
- 1.5（指で予定）・1.6 から後の物。

### 1.5 1.4.3 から送られたもの

| 残り（元） | 1.4.4 で | 役 | 確かめ |
| --- | --- | --- | --- |
| 1.4.3 の審査・公開・main へのまとめ・main の CI・日本の App Store の表示（`docs/R1_4_3.md` の D4 の次） | 1.4.3 の記録で行う。1.4.4 の D4 の前に、1.4.3 が READY_FOR_SALE で main にまとまっていることを確かめる | リード | 記録 |
| `StoreKitSessionTests.testExpiringMakesItReadOnly` の揺れの見張り（R1_4_3_CONTRACT §1.5） | 同じ形で 2 回続けて落ちたら本当の落ちとして直す。それまで記録だけ | リード | 単体テスト |
| span-shots (1.3 app) の「Shots on four devices」が上限 100 分に近づく（V で 83.43/100、止まりの回は 89.88、`docs/R1_4_3.md` の V） | 見張り。1.4.4 はこのジョブを変えない。止まりで落ちたら揺れの読み方で回し直す | C・リード | CI の長さ |
| 決め 7（弱い差）・決め 8（ガラスの部品の縁）・決め 9（iPhone の状態バーの帯の中のシステムの形）（`docs/R1_4_3.md`） | 1.4.4 でもそのまま使う | リード | J-4・写真 |
| CRA の見直しと、EU で 2026-12-09 より後に出す版の新しい製造物責任指令（R1_4_3_CONTRACT §1.5） | 1.4.4 はデータの扱いを変えないので、記録だけ。1.4.4 は 12/9 の前後どちらにも出うるので、S0 でリードが 1.4.3 の記録（`docs/R1_4_3.md` の「EU の新しい製造物責任指令と CRA」の節）を読み直し、要ることがあれば `docs/R1_4_4.md` に書く【未確認】 | リード | — |

---

## 2. 構成とファイル所有

1 つのファイルの持ち主は 1 つの役。commit は `git add <ファイル名>` で、持ち主のファイルだけを入れる。役の表は §8.3。**役 K（Kit）・L（台帳）・Y（同期）は作らない**: TegakiKit と、保存・merge・同期・墓標・台帳の行に触れる直しが要ると分かったら止めて、契約を直す。

```
project.yml                                          C  MARKETING_VERSION "1.4.4"（だけ）
.github/workflows/build.yml                          C  r144 の配線（§6.1）、TESTS_1_4_3 の段、速い道の組の正規表現（:799）、
                                                        ui-tests の grep（:2203）に新しい UI テストのログの頭、はみ出しの写真の置き場所と数の行
.github/workflows/ja-baseline.yml                    C  基準のファイルを 1.4.4 に（:128 の FILE=）
.github/workflows/duo.yml                            C  枝 r144-duo*（:45 の並びに足す）
tools/l10n/ja-baseline-ref-1.4.4.txt                 C  新しい。ebf8e8b4fa2a61298c033ec269632043e3154776 の 1 行
tools/span/TESTS_1_4_3.sha256                        C（D0 の 15 行）・S・Z・P（W1s・W1z・W1p で自分のファイルの行を足す）
Sources/TegakiCalendar/Paper/FixedRows.swift         S  新しい。月・年のレイアウトに渡す手書きの深さ（1 か所。置き場所は S が決めて記録してよい）
Sources/TegakiCalendar/Views/CalendarRootScreen.swift  S  makePaper の .month（:1998）と .year（:2017）の inkBottoms の 2 か所と注（署名は変えない）
Sources/TegakiCalendar/Span/SpanSession.swift        S  monthInput（:810）と yearInput（:819）の inkBottoms の 2 か所と注
Sources/TegakiCalendar/Export/PDFPageRenderer.swift  P  paperRect の .month（:89-99）に、格子の線のメモ欄へのはみ出し（問い 5）
Sources/TegakiCalendar/Support/ScreenshotMode.swift  S  新しい引数 --screenshot-overflow（既定オフ）とその見本、古くなる注（:1101-1106 の month-tall、
                                                        :973-976 の tall-year）の直し
Tests/TegakiCalendarTests/（新しい）                 各役  §5.4
Tests/TegakiCalendarTests/SpanSessionMonthYearTests.swift  S  W1s（§5.2）
Tests/TegakiCalendarTests/InkCanvasMonthYearTests.swift    Z  W1z（§5.2）
Tests/TegakiCalendarTests/PDFMonthYearTests.swift・PaperSpanMonthYearTests.swift  P  W1p（§5.2）
Tests/TegakiCalendarUITests/（新しい）                U  §5.5・§6.5
docs/store/*/whatsnew.txt・review-note.txt・README.md の表の行・PROPOSALS_1_4_4.md  A（訳は X、逆翻訳は R）
docs/i18n/REVIEW.md・docs/i18n/back/*.json           R  新しい節（店と Web の文）と元を見ない逆翻訳
docs/SUPPORT.md・SUPPORT.en.md                       W  §7.4
docs/R1_4_4.md・docs/M7_PLAN.md・docs/DESIGN.md・README.md  リード  記録・§7.5
```

- **変えないもの**: TegakiKit の全部（`Sources`・`Tests`・KitChecks・fixture。§3.2）。凍結の表の全部の行（`tools/compat10/DATA_1_1.sha256` 20 行・`TegakiKit/Tests/Compat10/FROZEN.sha256` 11 行・`tools/span/TESTS_1_2_3` 8・`TESTS_1_3` 29・`TESTS_1_4_1` 16・`TESTS_1_4_2` 15・`FIXTURES_1_3` 37・`FIXTURES_1_4_3` 9。合わせて 145 行【事実: wc -l】）。`tools/l10n/` のアプリの文（`source/*.json`・`translations/*.json`・`ja-baseline.tsv`・`lint-skip.txt`）、`Localizable.xcstrings`。`tools/duo/idiom-allow.txt`。`store-shots.yml`。
- **画面の字で守られた所**（ピン留めのテストがソースの字を読む。R1_4_3_CONTRACT §8.6 の一覧）は、平らにした形で 1 字も変えない。とくに `CalendarRootScreen.makePaper(kind:focus:events:inkBottoms:now:holidays:weekStart:)` の署名（凍結の `CalendarRootScreenTests.swift:600` が呼ぶ）、`WeekLayoutInput(` の呼び出しは `CalendarRootScreen.swift` と `SpanSession.swift` の 2 か所だけ（凍結の `WeekMemoSpanTests.swift:250-267` が数える）、`SpanPlan(` の呼び出しは `SpanSession.swift` にちょうど 2 つ・`ScreenshotMode.swift` にちょうど 1 つ（凍結の `ScreenPathsSpanTests` の `testEveryJoinedPlanCarriesTheCap`）。`FixedRows` はどれも呼ばない。

### 2.1 接点（宣言）

```swift
// Sources/TegakiCalendar/Paper/FixedRows.swift（役 S、新しい）
/// 1.4.4（本人 2026-11-30、docs/R1_4_4_CONTRACT.md §3.2、0h-2・0h-3・0h-6）: 月と年の行は手書きでは伸びない。
/// レイアウトの計算の部品（MonthLayoutEngine・YearLayoutEngine）は 1.4.3 までの式のまま（古い版の見え方）にして、
/// 画面がそこへ渡す手書きの深さだけを替える。
enum FixedRows {
    /// 月: メモ欄（`.memo`）の深さだけ（メモ欄は今までどおり 5,950 lu を超えた線で伸びる、`PaperGrowth.tailHeight`）。
    /// 年: 空（年にはメモ欄が無い）。週・日: そのまま（自由メモの伸びは今までどおり）。
    static func inkBottoms(_ kind: PageKind, _ bottoms: [CellKey: CGFloat]) -> [CellKey: CGFloat]
}

// Views/CalendarRootScreen.swift の makePaper（役 S。署名と、エンジンを呼ぶ所は残す）
//   case .month: MonthLayoutInput(…, inkBottoms: FixedRows.inkBottoms(.month, inkBottoms), …)   // :1998
//   case .year:  YearLayoutInput(…, inkBottoms: FixedRows.inkBottoms(.year, inkBottoms), …)     // :2017
//   case .week / .day は 1 字も変えない（WeekMemoSpanTests の字の数え、:2009-2015）

// Span/SpanSession.swift（役 S）
//   monthInput(index:pageId:inkBottoms:)（:806-812）: inkBottoms: FixedRows.inkBottoms(.month, inkBottoms)
//   yearInput(index:pageId:inkBottoms:)（:816-821）:  inkBottoms: FixedRows.inkBottoms(.year, inkBottoms)
//   layoutPages・alignedMonths・alignedYears・alignedChange・relayoutPages の形は変えない（自然な数が予定とメモ欄だけから来るようになる）

// Export/PDFPageRenderer.swift（役 P。問い 5）
//   paperRect(_:page:neighborInk:) の .month（:89-99）: このページの格子のマス（.day）の線のうち、紙の y で memo.minY より下へ届く物の
//   いちばん深い所（memo.minY からの深さ b）を、メモ欄の手書きと同じに数える（tail = PaperGrowth.exportTailHeight(max(メモ欄の深さ, 隣の深さ, b))）。
//   どの線も memo.minY に届かなければ 1.4.3 と同じ矩形（バイトも同じ）。.week・.day・.year は変えない。形は P が決めて記録

// Support/ScreenshotMode.swift（役 S）。Config に既定値つきで足す（今までの引数の Config は同じ値）
//   var overflow: Bool = false   // --screenshot-overflow: 焦点の月の demo に、10/8 と 10/15 の境目をまたぐ「土」の 3 画（§3.1 の 5 の M1 と同じ形）と、
//                                // 最後の週からメモ欄へはみ出す 1 画、焦点の年の demo に、10/07 から 10/08 へはみ出す字（§3.1 の Y2 と同じ形）を足す。
//                                // id は "demo-stroke-overflow-…"。引数なしの demo は 1 バイトも変えない
```

---

## 3. しくみ

### 3.1 今のしくみ（1.4.3 まで）【事実】

1. **行の高さの式**: 月の週の行 = `min(1200, max(175, 28 ＋ レーン × 25 ＋ チップの最大 × 20 ＋ 40, 手書きの下端 ＋ 12))`（`TegakiKit/Sources/Layout/MonthLayoutEngine.swift:9-21`）。週の 7 日のうちいちばん深い手書きで行が決まり（:83-88）、7 つのマスが同じ高さになる（:126-128）。年の日付の行 = `min(400, max(60, 16 ＋ レーン × 18 ＋ 8, 手書きの下端 ＋ 12))`（`YearLayoutEngine.swift:287-293`）で、12 か月の同じ日付のうちいちばん深い手書きが行全体を決める（:337-354、マス :366-373）。数は `PaperSpec.swift:14-15`・:23（月 175・1,200・余白 12）、:96-97（年 60・400）。
2. **伸び始める所**: 線の下端（ペン先の太さの半分を含む、`TegakiKit/Sources/InkModel/InkStroke.swift:224-231`）＋ 12 がマスの高さを越えると「もっと場所が要る」（`TegakiKit/Sources/Layout/PaperGrowth.swift:46-54`）。何も無い行では、月はマスの上から 163 lu、年は 48 lu を越えたとき。台帳はこれを `InkLedger.needsMoreRoom`（`Ink/InkLedger.swift:454-466`）で読み、月・年のマスはどれも `growsWithInk` が真（`TegakiKit/Sources/Layout/MonthPageLayout.swift:227-229`、`YearLayoutEngine.swift:174-176`、`SpanLayout.swift:196-199`）。
3. **1 ページの道**: キャンバスがペンを離して 0.3 秒後（`Ink/InkCanvasView.swift:263` の `settleDelay`）に、場所の要る線を見つけると持ち主へ知らせ（:2136-2141 → `onInkBoundsChanged`）、画面が次のターンに並べ直す（`Views/CalendarRootScreen.swift:2151-2157` → `relayout()` :2023-2026 → `makePaper` :1992-2021 に `onePage.page.inkBottoms()`）。起動の最初の紙も同じ `makePaper`（:564-565）。キャンバスは形が変わったときだけ描き直す（`InkCanvasView.swift:943-948` の `sameGeometry`、:1072-1114、:1129-1144 で一覧の下限とスクロールの補正）。
4. **横の道**: キャンバスが場所の要る線を見つけると（`InkCanvasView.swift:2938-2947` の `needsRelayout`）、次のターンにセッションが並べ直す（:2949-2960 → `SpanSession.relayoutPages` :831-841 → `compose` :646-657 → `layoutPages` :671-693 → `alignedMonths` :704-720・`alignedYears` :730-745 → `monthInput` :806-812・`yearInput` :816-821 に各ページの `inkBottoms()`、:673）。窓の自然な数から 1.4.3 のそろえ（月のア・年の行）の下限が決まるので、ある月に書くと窓の全部の月のいちばん下の行と区切りの線が、ある年に書くと窓の全部の年のその行が動く。キャンバスは形が変わると絵を作り直す（:3016-3111、`setWindowDrawing` :3071）。
5. **字が割れるわけ**: 線は 1 画ごとに、外接矩形の真ん中が入ったマスに属し、そのマスの左上からの相対で保存される（`InkLedger.swift:737-757`。マスを決めるのは :742、点は :755）。描くときは、そのマスの左上へ平行移動して置くだけで、マスの形で切らない（:125 の平行移動、:127 の `mask: nil`、`drawing()` :282-300）。だから境目をまたいだ字のうち、下のマスに属した画だけが下の行と一緒に下がる。
   - 【計算。`nogrow/mechanism/sim-output.txt` の M1】2026 年 10 月（月曜始まり、予定なし）で、10/8（2 行目）と 10/15（3 行目）の境目をまたいで「土」を速く書くと、縦棒（10/8 に属す。下端 201.75）が行を 175 → 213.75 に伸ばし、10/15 に属した下の横棒だけが 38.75 lu 下がる。iPad の月の一覧の倍率（Pro 13 縦 0.7371・Air 11 縦 0.5857・mini 縦 0.5314、R1_4_3_CONTRACT §6.3）で約 28.6・22.7・20.6 pt、公称の画素密度（132・132・163 pt/inch）で約 5.5・4.4・3.2 mm【計算】。2 画目の後で 0.3 秒以上止まると、3 画目の前に行が伸び、下の横棒も 10/8 に入って割れない（M1b）。ずれたり、ずれなかったりするのはこのため。
   - 【計算。Y1・Y2】年の 10/07 に「歯医者」を少し低く書くと（y 380〜414、マス 360〜420）、12 か月の 7 日の行が 67.75 になり、8 日より下が 7.75 下がる。下の部分が 10/08 に入る字は、その部分だけ 25.75 下がる。
6. **横つなぎ（1.4.3）**: 【計算。J1・J2】10 月と 11 月を並べて 10 月に「土」を書くと、ア の下限で 11 月の 6 行目も 213.75 にのび、区切りの線が 1,088.75 へ下がる。2026 年と 2027 年を並べて 2026 年に書くと、2027 年の 7 日の行も 67.75 になる。
7. **設計書の決め**: `docs/DESIGN.md:416-418`「行をまたぐ線（上下）: 中心のある行と一緒に動く。隣の行の予定の数が変わると、はみ出した部分が隣の行の内容と少しずれます。これは 紙の仕様として受け入れます」。SUPPORT の既知の制限は、ずれの原因として予定だけを挙げている（`docs/SUPPORT.md:268`）。

### 3.2 直し方（作り方 Y。0h-3）

- **計算の部品（TegakiKit）は 1.4.3 のまま**にし、それを「1.4.3 までの端末の見え方」として残す。**画面側の 2 か所で、月と年のレイアウトに渡す手書きの深さを替える**:
  1. `CalendarRootScreen.makePaper` の `.month`（:1998）と `.year`（:2017）に `FixedRows.inkBottoms(kind, inkBottoms)` を渡す。1 ページの道の 2 つの呼び手（:564 の最初の紙、:2024 の `relayout()`）は両方ともここを通る【事実: `grep` で `makePaper(` の呼び手はこの 2 つと凍結のテストだけ】。
  2. `SpanSession.monthInput`（:810）と `yearInput`（:819）に同じ物を渡す。`pageLayout` の月・年（:797-800）と `alignedMonths`・`alignedYears` は両方ともここを通る。
- **アプリで月・年のレイアウトを作る所はこの 2 か所だけ**【事実: `grep -rn 'MonthLayoutInput(\|YearLayoutInput(\|MonthLayoutEngine.layout(\|YearLayoutEngine.layout(' Sources` が `CalendarRootScreen.swift:1998`・:2017 と `SpanSession.swift:719`・:743・:798・:800・:809・:819 だけで、:719・:743・:798・:800 は :809・:819 の入力を使う】。手書きの深さ（`InkPage.inkBottoms()`）をレイアウトへ渡す所も、`CalendarRootScreen.swift:564`・:2024 と `SpanSession.swift:673` だけ（ほかは PDF の `PDFPageRenderer.swift:94`・:97・:104・:115 のメモ欄・自由メモの深さと、`SpanSession.swift:839` の自由メモの深さ）【事実: `grep`】。
- **月はメモ欄（`.memo`）の深さだけ残す**: メモ欄は最初から 6,000 lu 開いていて（`PaperGrowth.swift:32-35`）、5,950 lu を超えた線だけが下へ伸ばす。メモ欄の下に動く物は無いので、字が割れる原因にならない（問い 4 の既定）。`.memo` まで外すと、1.0 の端末や投げなわで 6,000 lu より下へ届いた線が紙の外になる。
- **年は何も渡さない**（年にはメモ欄が無い、`PaperGrowth.swift:95-104` で年の `tail` は nil）。
- これで、月・年の行は予定（とメモ欄）だけで決まる。1 ページの道と横の道で同じ答えになり、横の道の窓のそろえ（月のア・年の行）は予定の差だけで動く。
- **作り方 X（採らない）**: 計算の部品の式から手書きの項を消す。凍結のテストの作り直しが要る（`TESTS_1_2_3` の `InkLedgerTests` 2 本・`InkCanvasViewTests` 約 12 か所・`ScreenshotModeTests` 1 か所、`TESTS_1_4_1` の 2 ファイル。§5.1）が、`TESTS_1_2_3` には例外が無いと決まっている（M7C_CONTRACT.md:872、R1_4_3_CONTRACT.md:707-709）。調べ役が写した木で式から手書きの項を消すと、KitChecks の 42,389 件のうち 146 件が落ち、互換の見本 12・13 を作るコード（`TegakiKit/Tests/CompatSpan143Fixtures/CompatSpan143Fixtures.swift:332`）で止まった【事実: `nogrow/compat/kit-base.log`・`kit-nogrow.log`・`kit-nogrow2.log`】。互換の確かめ（`TegakiKit/Sources/KitChecks/CompatSpan143Checks.swift:63-77`・:203-224）は「古い版の見え方」に今の計算の部品を使っているので、X では凍結した写しが要る。Y ならどれも正しいまま。

### 3.3 残る「同じ形になるだけの並べ直し」（0h-12）

- キャンバスの台帳は今のまま、月・年のマスで深い線を「場所が要る」と言う（`InkLedger.swift:463-466`。`InkLedger.swift` と `InkCanvasView.swift` は凍結のデータのコード、`DATA_1_1.sha256` の 1・2 行目）。だから書くたびに、画面かセッションが並べ直しを頼まれる。
- **1 ページの道**: `relayout()` が `makePaper` を呼び直し、同じ形のレイアウトが返る。キャンバスは形が同じなら何もしない（`InkCanvasView.swift:946-948` で `pendingGeometry` が立たず、:1062 で戻る）【事実】。費用は月・年のレイアウトの計算 1 回【推定: 軽い】。
- **横の道**: `relayoutPages` が窓を組み直し（`SpanComposer.compose`）、2 回並べて同じ形の窓を返し、`windowVersion` が 1 つ進む（`SpanSession.swift:646-657`）。キャンバスは窓を受け取るが、形が同じなので絵を作り直さず（`InkCanvasView.swift:3058`・:3070-3076）、同じ紙を入れても描き直さない（:3133-3135、`Paper/PaperView.swift:193-197`）【事実】。**1.4.3 の同じ線より軽い**（1.4.3 はここで形が変わり、絵を全部作り直していた）【推定】。
- これを止めるには凍結のコードかテストに触れるので、1.4.4 では止めない。重さは新しい単体テストのログで測る（§5.4 の `SpanSessionFixedRowsTests`。合否には数えない）。
- 年では、手書きで自然な行が下がることが無くなるので、横の道の `.inkShrank`（`SpanSession.swift:756-765`）は手書きからは起きない。月はメモ欄の線を消したときだけ起きる【推定】。コードは変えない。

### 3.4 はみ出した線のマス（今までと同じ規則）

- 新しい線のマスは、今までどおり外接矩形の真ん中が入ったマス（§3.1 の 5）。行が伸びないので、マスの下の線より真ん中が下にある画は、下のマス（月は次の週の同じ曜日、年は次の日付）のものになる。1.4.3 までは、先に書いた画で行が伸びた後なら、同じ高さに書いた画が上のマスに入ることがあった（M1b）。
- 【計算。A1】「土」の 3 画は、上の横棒と縦棒が 10/8、下の横棒が 10/15。どれも動きは 0。古い版の端末で同じページを開くと、下の横棒だけが 38.75 lu 下がる。
- 【計算。A3】年の 10/07 に 2 行書き、2 行目（y 425〜455）がマスの下（420）を越えると、2 行目は 10/08 のもの。1.4.4 では動きは 0。古い版では 3.75 下がる。
- 投げなわの「予定にする」は、選んだ範囲の真ん中のマスの日（`TegakiKit/Sources/Layout/MonthPageLayout.swift:262-265`、年は `YearLayoutEngine.swift:270-278`）で、規則は変えない。
- 予定で下の行が広がると、下のマスに属した画はその行と一緒に下がる（予定によるずれ。今のまま、問い 2）。予定を消して行が縮むと、その行の深い所に書いた線は下の行に重なる（1.4.3 までは手書きの下端で行が残った、`docs/DESIGN.md:174`）。

### 3.5 紙の外

- 月: いちばん下の週の線はメモ欄（最初から 6,000 lu）に重なって見える。ほかの週の線は次の週に重なる。
- 年: 31 日の行の下の端が紙の下の端。紙より下は見えない（キャンバスの範囲は紙の大きさ、`InkCanvasView.swift:1094`・:1109 の `contentSize`。入れ物は `clipsToBounds`、:331）。新しい線で真ん中が紙の外にある物は今までどおり捨てる（`PaperGrowth.drop` の `outsidePaper`、`PaperGrowth.swift:73-90`）。**前の版で 31 日の行を伸ばして深く書いた線は、1.4.4 では一部か全部が紙の外になる見込み**【推定・未確認。紙の外の線が机の色の余白に描かれるかは、PencilKit の描き方しだい】。データは残る（古い版では見える）。年の紙は広げない（0h-11）。

### 3.6 描く順（今のまま）

- 手書きは紙の上のキャンバスに描かれるので、はみ出した字は下のマスの日付の数字・予定の帯・チップの上に重なる（紙の部品の描き方は変えない）。日付や予定を字の上にする形は、言っていただければ後の版で考える（§0.5）。

### 3.7 今ある手書きと古い版の端末【計算・推定】

- 【計算。A4】1.4.3 までに、11 月 25 日（4 行目）に 3 行書いて（いちばん下の行はマスの上から 370）行が 389.75 に伸びていたページは、1.4.4 では 4 行目が 175 のまま、区切りの線は 1,050 のまま。1 行目は 4 行目の中、2 行目（マスの上から 215）は 5 行目（11/30〜12/6）の上、3 行目（370）はメモ欄の上に重なる。データは変わらない。
- 【計算。A5】10 月と 11 月を横につないで 10 月に「土」を書いても、両方の月の 6 行がどれも 175、区切りの線は 1,050 のまま。
- 古い版（1.0〜1.4.3）の端末は、同じページで今までどおり行が伸びる（計算の部品が古い版の式のため。互換の fixture 12・13 が本物の古いコードで示している、`TegakiKit/Sources/KitChecks/CompatSpan143Checks.swift:203-224`）。1.4.4 で境目を越えて書いた線も、古い版では行を伸ばす。iCloud に送る記録は `schema`・`updatedAt`・`strokeCount`・`doc`・`app` の 5 つで、行の高さは入っていない（`Sync/InkPageRecord.swift:22-28`）【事実】。

### 3.8 iPhone と iPad

- 月・年のレイアウトの入力に端末の種類は入らない（`MonthLayoutInput`・`YearLayoutInput`、`TegakiKit/Sources/Layout/LayoutEvent.swift:43-100`、`YearLayoutEngine.swift:6-40`）【事実】ので、同じ決まり。iPhone は表示が小さく（iPhone 17 の縦の月のマスは約 57×50 pt【計算: 200・175 lu × 0.2871】）、指で書くと字が大きくなりやすいので、はみ出しが増える【推定】。

### 3.9 PDF（問い 5。0h-7）

- 今の月の PDF は、メモ欄に手書きが無ければ 1,400 × `memo.minY`（6 行目の下）で切れる（`Export/PDFPageRenderer.swift:89-92`、`TegakiKit/Sources/Layout/ZoomPolicy.swift:79-82`）【事実】。だから 6 行目からメモ欄へはみ出した分は PDF に出ない【計算。A6: 6 行目の線が y 1,090 まで届いても矩形は 1,050】。
- 1.4.4 では、このページの格子のマス（`.day`）の線で、紙の y が `memo.minY` より下へ届く物があれば、その深さをメモ欄の手書きと同じに数え、矩形を `memo.minY ＋ PaperGrowth.exportTailHeight(深さ)` まで広げる（メモ欄の柄はその上の端から描かれる。1.1.1 の決まりと同じ形）。届く物が無ければ 1.4.3 と同じ矩形（1 ページの道と横の道の PDF のバイトも同じ）。形は P が決めて記録する。
- 年の PDF は今のまま紙の全部（`PDFPageRenderer.swift:121-122`）。31 日より下へはみ出した分は出ない（§3.5）。
- PDF の線は画面と同じ置き場所（「今の紙のまま、並べ直さない」、`PDFPageRenderer.swift:5-12`）。

---

## 4. データ互換

### 4.1 保存の形（変えない）

- 新しいページ id・マス名・線の項目・保存の形を作らない。`v` と書き出し `tegaki-app-export` v1 を上げない（K-5）。行の高さは保存しない（今まで通り毎回計算。`PaperGrowth.swift:9` の注「nothing here is stored」）。移行は無い。
- 新しい鍵（UserDefaults）も無い。App Privacy（データの収集なし）は変わらない。

### 4.2 K-1〜K-11 とこの版での当てはめ

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3（:96-119）。

| 規則 | 1.4.4 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前を作らない |
| K-2 同じ id の線を別のマスへ付け替えない | 付け替えない。はみ出した線のマスは書いたときに 1 回だけ決まる（今まで通り、§3.4） |
| K-3 1 つのページに 2 枚のキャンバスで書かない | 変えない |
| K-4 マスの意味を変えない | 変えない。動くのはマスの位置と大きさだけ（今回は、手書きでは動かなくなる） |
| K-5 線に項目を足さない、`v`・v1 を上げない | 足さない・上げない。InkModel の 9 ファイルは 1 バイトも変えない |
| K-6 伸びる欄は一覧から外す | 月の一覧は `memo.minY`、年は紙の全部（`ZoomPolicy.swift:79-89`）のまま。手書きで変わらなくなる |
| K-7 互換テストは古い版の本物のコードで | 相手（1.0・<1.1.1>・1.2.3・1.3）はそのまま。新しい fixture は作らない（§4.3） |
| K-8 古い端末での見え方を新機能の文に | 新機能の文の最後の点に、古い版では行が広がり字がずれて見えることを書く（§7.2）。SUPPORT の「版が違うと？」に 1 文（§7.4） |
| K-9 線の予算は持ち主のページで | 変えない |
| K-10 名前に `\|` と `~` を使わない | 新しい名前が無い（写真モードの見本の id は "demo-stroke-overflow-…"） |
| K-11 週の始まりとページ | 変えない（月の表の最初の日は週の始まりで決まる。日曜始まりでも同じ規則。§5.4 のテストで両方の始まりを見る） |

### 4.3 互換の相手と fixture（変えない。0h-16）

- 相手は足さない: 1.4.4 は凍結のデータのコード（`DATA_1_1` の 20 行）にも TegakiKit にも触れない。保存される物の形も変わらない。
- 新しい fixture は作らない: 「行より深い所に書いた線を古い版がどう見せるか」は、1.4.3 の fixture 12（`y-2026.row-floor.json`、年の行の上から 350 lu）と 13（`m1-2026-11.last-row.json`、6 行目の上から 600 lu）が、本物の 1.0・<1.1.1>・1.2.3・1.3 で示している（`tools/span/FIXTURES_1_4_3.sha256`、`CompatSpan143Checks.swift:203-224`）。1.4.4 で境目を越えて書いた線は、それと同じ形の普通の線。
- 1.4.4 の端末でこの 2 つを開くと、線は行に収まらず下に重なる（§3.7。データは同じ）。KitChecks のこの確かめは「古い版の見え方」として正しいまま（今の計算の部品を古い版の代わりに使っている。§3.2）。
- 1.4.3 の V の数（compat-v1.0 の数の行 131 行、`docs/R1_4_3.md` の V）: compat10 750、compat-span real 750（`EXPECTED_MIN` 718）、span-compat（compat-span-143）150/150/150/166、span-compat（compat-span）274/274/278/310、Real10/Real123/Real13 4/4/5【事実: `docs/R1_4_3.md:494`・:772-】。1.4.4 で 1 つも変わらない見込み【推定】。

### 4.4 凍結のデータのコード（`tools/compat10/DATA_1_1.sha256`、20 行）

- **1.4.4 で変えてよい行は無い**。1 行目 `Ink/InkCanvasView.swift`・2 行目 `Ink/InkLedger.swift` を含めて 1 バイトも変えない（`build.yml:497` の段「Data code frozen (re-based in 1.4.1 and 1.4.3)」の `shasum -c`）。R3 のような作り直しはしない。
- 直しの途中で、ここに触れないと直せないと分かったら止めて、契約を直す（§8.5）。

### 4.5 保存のバイト（関門 2）

- `InkLedgerTests.testLedgerWritesTheCompatShapes`・`ScreenshotModeTests.testDemoPagesMatchCompatFixtures`・`SpanSessionTests.testSpanSessionWritesTheCompatSpanShapes` が、作り直さずに今の fixture と 1 バイトも同じ（R1_4_3_CONTRACT §8.7 と同じ 3 つ）。`SpanSessionTests` の月・年の形（`SpanSessionTests.swift:439-460`）は、線を書いた後に並べ直さずに保存するので、1.4.4 でも同じ【推定】。D0・D1・V の通しの run で見る。違えば止める。

---

## 5. テスト

新しいテストは新しいファイル。時間を待つテストは `TestSleeper`。新しい UI テストの待ち方は「期限の後にもう 1 回読む・回数で数える」形（R1_4_2_CONTRACT §1.5）。結果と run の番号を `docs/R1_4_4.md` に書く。

### 5.1 凍結のテストの表（道 Y では 1 字も直さない。0h-13）

| 表 | 行 | 月・年の手書きで行が伸びることに触れる所 | どう作っているか | 道 Y で |
| --- | --- | --- | --- | --- |
| `TESTS_1_2_3` | 8 | `InkLedgerTests.swift:193-198`（月の 1 行目が手書き 288 で 300）・:355（年のマスが `growsWithInk`）・:376-379（年 3/16 の手書き 100 で行 112）・:821-822・:837-838（月・年のマスで `needsMoreRoom` が真）。`InkCanvasViewTests.swift:85-91`（年 1,400 × 2,600）・:490-494（月の 1 行が 400）・:1210-1219（行が伸びて描き直す）。`ScreenshotModeTests.swift:538-539`（`--screenshot-tall-year` の紙が約 2,600） | 計算の部品を直接呼ぶ（`InkCanvasViewTests.swift:60-63`・:80-83 の `makeMonth`・`makeYear`、`ScreenshotModeTests.swift:538` の `YearLayoutEngine.layout`、`InkLedgerTests` の `makeLayout`・`makeYearLayout`）か、凍結の `InkLedger.needsMoreRoom` を呼ぶ | そのまま通る【推定】 |
| `TESTS_1_3` | 29 | `SpanSessionTests` の `relayoutPages`（:699-721・:1501・:1515・:1552・:1580）は日と週だけ。`InkCanvasSpanTests.swift:803-835` は日の自由メモ。KitChecks `SpanChecks.swift:554-558`・:770-772 は計算の部品を直接 | — | そのまま |
| `TESTS_1_4_1` | 16 | `InkCanvasZoomResetTests.swift:324-326`・`InkCanvasWidthCentreTests.swift:218-228`（月の 1 行が 400 で一覧 1,275） | `makeMonth` が計算の部品を直接（`InkCanvasZoomResetTests.swift:64-68`、`InkCanvasWidthCentreTests.swift:33-37`） | そのまま |
| `TESTS_1_4_2` | 15 | `MemoPaperDrawTests` は `memo.minY` を読むだけ | — | そのまま |
| `FIXTURES_1_3`・`FIXTURES_1_4_3` | 37・9 | fixture 12・13（§4.3） | データ | 変えない |
| `DATA_1_1`・Compat10 の `FROZEN` | 20・11 | コード（§4.4） | — | 変えない |

- **ソースの字を数える凍結のテスト**（§2 の「画面の字で守られた所」）: `makePaper` の署名・`WeekLayoutInput(` の 2 か所・`SpanPlan(` の数は、道 Y で変わらない。
- **`makePaper` を呼ぶテスト**: 凍結の `CalendarRootScreenTests.swift:600` は `inkBottoms: [:]`、`WeekMemoSpanTests.swift:64` は週。1.4.3 の `MonthPaperLineTests.swift:228`・`PaperSpanMonthYearTests.swift:312`・:339 も `[:]`。どれも答えは変わらない【事実: `grep -rn 'makePaper(' Tests`】。
- **落ちたら**: 凍結のテストが 1 つでも落ちたら、テストは直さずコードを直す。直せなければ止めて、契約を直す（例外 (d) は 1.4.4 では作らない）。

### 5.2 書き直す 1.4.3 のテスト（18 本、4 ファイル。0h-15）

1.4.3 の新しいテストはまだ凍結していない（`tools/span/` に `TESTS_1_4_3.sha256` は無い【事実】）。次の 18 本は、保存した線や書いた線で月・年の行を高くして、そろえ・ずらし・倍率・PDF を確かめている。道 Y では手書きで行が高くならないので落ちる【推定（コードの読み。CI で確かめる）】:

| ファイル | テスト（行） | 手書きで行を高くしている所 |
| --- | --- | --- |
| `SpanSessionMonthYearTests.swift`（S） | 月: `testTheMonthsLineUpTheirSeparatorLine`（:132）、`testInkInTheGridLengthensTheOtherMonthsLastRow`（:214）、`testATallMonthThatLeftTheWindowKeepsTheFloors`（:250）、`testAfterItLittleInkKeepsTheFloorsAndAnEraseLowersThem`（:277）、`testTheFloorsComeDownWhenTheWindowIsDecidedAnew`（:306）。年: `testTheYearsLineUpTheirRows`（:468）、`testATallYearThatLeftTheWindowKeepsItsRows`（:491）、`testAfterItLittleInkKeepsTheRowsAndAnEraseLowersThem`（:516）、`testTheRowsComeDownWhenDecidedAnewAndRiseWithTheAllDayEventsRead`（:542）、`testWhatAYearSavesIsCellRelativeWhateverTheRows`（:583） | 保存した線（:133・:251・:278・:307 の 11/11 の 400 lu、:469-471、:492、:517、:543、:584）と書いた線（:218、:290、:527） |
| 同（落ちないが目的を失う） | `testWhatIsSavedIsCellRelativeWhateverTheFloors`（:375） | :376 の 11 月の背の高い行が手書きで作れなくなり、「下限がかかっていても」の前提が立たない（断言は通る） |
| `InkCanvasMonthYearTests.swift`（Z） | `testAShiftKeepsTheLinesOnScreenAcrossMonthsOfOtherRows`（:525）、`testTheLowestZoomStaysThroughAShiftAndThePrefetchAfterIt`（:602）、`testALongerSixthRowMovesTheSeparatorAndRedrawsThePaper`（:654）、`testAShiftKeepsTheLinesOnScreenAcrossYearsOfOtherRows`（:1006）、`testTheLowestZoomStaysThroughAShiftToYearsOfLowerRows`（:1096）、`testALongerYearRowMovesTheRowsBelowOnEveryYearAndRedrawsThePaper`（:1151） | 保存した線（:528 の 384.25、:605-606、:1008-1011、:1098）と書いた線（:668、:1166） |
| `PDFMonthYearTests.swift`（P） | `testAJoinedMonthsPDFDrawsTheMemoStrokesComingInFromItsNeighbours`（:165） | :186 の線で 11 月の 3 行目が 413.75 になる前提（:200） |
| `PaperSpanMonthYearTests.swift`（P） | `testAYearWindowLinesUpItsRowsAndARowFloorRedrawsThePaper`（:212） | :217 の線で年の 16 行目が伸びる前提（:228・:238） |

**書き直しの決まり**（1.4.3 の例外 (d) の形にそろえる。凍結のテストではないが、守りを黙って弱めないため）:
- 作り直してよいのは、上の表に名前を挙げたテストだけ。**消さない**。同じテストの名前のまま、行を高くする手段を **予定（終日の予定のレーン、時刻のチップ）** に替え、そろえ・ずらし・倍率・保存のバイトの確かめを同じ数だけ残す。名前が 1.4.4 の答えと逆になるテスト（`testInkInTheGridLengthensTheOtherMonthsLastRow` など）だけは名前を替えてよく、前と後の名前を記録する。
- 予定を読み直しても月・年の下限は下がらない（`.redecide` は `.shift` と読む、`SpanSession.swift:756-765`）ので、「消して下がる（`.inkShrank`）」の確かめは、月はメモ欄の線を消す形で残し、年は「手書きでは上がりも下がりもしない」確かめに置き換える。置き換えた数を記録する。
- **確かめを足す**: どのテストにも「同じ所に手書きを足しても、行・区切りの線・下限が変わらない」を 1 つ以上足す。
- 自分の commit（`W1s`＝S の 1 ファイル、`W1z`＝Z、`W1p`＝P の 2 ファイル）に、そのテストのファイルと `TESTS_1_4_3.sha256` の行の足しだけを入れる（機能の commit とは別）。表の行はその commit の blob から作る（M7D_CONTRACT §5.5 の printf の形）。
- 作る役は書き直しの前に、自分のファイルを `grep -n` で読み、手書きで行を高くしている所を全部挙げて `docs/R1_4_4.md` に書く（上の表に漏れがあれば足し、足した行も記録する）。
- リードが diff を 1 行ずつ見て、記録に「リードの決定」と書く。

### 5.3 1.4.3 のテストの守りの表 `tools/span/TESTS_1_4_3.sha256`（0h-14）

- 候補は 1.4.3 で足したテスト 19（`git diff --name-status 57ffd0f ebf8e8b -- Tests TegakiKit/Tests TegakiKit/Sources/KitChecks` の新しいファイル【事実】）: 単体 13（`EventStoreModelYearTests`・`InkCanvasMonthYearTests`・`MonthPaperLineTests`・`PDFMonthYearTests`・`PaperSpanMonthYearTests`・`ScreenPathsMonthYearTests`・`ScreenshotModeMonthYearTests`・`SpanGuideMonthYearTests`・`SpanKindsTests`・`SpanSessionMonthYearTests`・`SpanWeightLogTests`・`StickyHeaderMonthYearTests`・`ZoomResetMonthYearTests`）、UI 2（`SpanMonthYearShotsUITests`・`SpanMonthYearUITests`）、Kit 4（`TegakiKit/Sources/KitChecks/SpanMonthYearChecks.swift`・`CompatSpan143Checks.swift`、`TegakiKit/Tests/CompatSpan143Tests/CompatSpan143Tests.swift`・`TegakiKit/Tests/CompatSpan143Fixtures/CompatSpan143Fixtures.swift`）。
- **D0**: §5.2 の 4 ファイルを除いた **15 行**を ebf8e8b の blob から作る（C）。build.yml の `TESTS_1_4_2` の段（:543-546）の後に、同じ形の段「1.4.3 tests frozen (1.4.4)」。C が D0 で 1 つずつ確かめ、1.4.4 で書き直すと分かったファイルがあれば除いて記録する（とくに `SpanMonthYearUITests`、§5.5）。
- **W1s・W1z・W1p**: 書き直した 4 ファイルの行を足して **19 行**。V の時に 19 行。
- 理由: 1.4.3 の月・年の横つなぎ・等倍・PDF・見出しの確かめを、1.4.4 の作る人がうっかり弱めないようにする。凍結の OK は 145 → D0 で 160 → W1 の後 164【計算】。

### 5.4 新しいテスト（単体）

| 役 | ファイル（新しい） | テスト | 直しが無いと（変異） |
| --- | --- | --- | --- |
| S | `FixedRowsTests.swift` | `FixedRows.inkBottoms`: 月は `.memo` だけ残す、年は空、週・日はそのまま（キーの数と値）。`CalendarRootScreen.makePaper` の月・年: 格子のマスに深い手書き（月 400、年 300）があっても、手書きなしと行・セル・`memo.minY`・紙の大きさが `==`。メモ欄の 6,948 lu の線では月のメモ欄が 7,000 に伸びる（今まで通り）。予定（終日 3 件）では行が伸びる。週・日は今の答え（凍結の `WeekMemoSpanTests` と同じ）。月曜・日曜の始まりの両方 | MF1・MF2・MF3・MF4 |
| S | `SpanSessionFixedRowsTests.swift` | 月と年の窓（`SessionTestBed`・`JoinedLedgerStandIn`）: 「土」の 3 画（§3.1 の 5 の M1 の座標）を続けて書き、`relayoutPages` の後、3 画のマス（10/8・10/8・10/15）と窓のセルの矩形が書く前と同じ、`floors` が同じ、`windowVersion` は進む。メモ欄の 5,950 lu を超えた線では月のメモ欄が伸び、窓でそろう（ア）。予定ではそろえが今まで通り動く。1 ページの道（`makePaper`）と横の道で月・年の行が同じ。並べ直し 1 回の時間を `fixed rows weight:` の行で出す（合否に数えない） | MS1・MS2・MF3 |
| Z | `InkCanvasFixedRowsTests.swift`（凍結の `InkCanvasViewTests` と `InkCanvasMonthYearTests` の rig の形を写す。凍結のキャンバスには触れない） | 1 ページの道の月: 「土」の 3 画を間を置かずに描き、0.3 秒を待ち、画面が `makePaper` で作り直した紙を渡しても、`setDrawingCount` が増えない・3 画の画面の矩形が 0.5 pt 以内で同じ・一覧の下限（`minimumZoomScale`）が同じ。年も同じ。横の道の月・年: 同じ線で、`setDrawingCount` が増えない・紙（`PaperSpan`）が `==`・区切りの線と行が同じ・倍率が同じ | MF1・MF2・MS1・MS2 |
| P | `PDFFixedRowsTests.swift` | 月の PDF: メモ欄が空で 6 行目の線が `memo.minY` より 40 lu 下まで届くと、矩形が `memo.minY ＋ exportTailHeight(40 ＋ 太さの半分)` まで。届かなければ 1.4.3 と同じ矩形とバイト（凍結の `ExportBuilderTests` と同じ demo の月）。横の道の月も同じ。年の PDF は紙の全部のまま | MP5 |
| S | `ScreenshotModeOverflowTests.swift` | `--screenshot-overflow` を読む。今までの引数の Config は同じ値。引数なしの demo は 1.4.3 と `==`（凍結の `ScreenshotModeTests` の demo と同じ）。見本の線のマスが §2.1 のとおり（10/8・10/8・10/15、最後の週の線、年の 10/07 と 10/08）。1.4.4 の紙では行が伸びず、計算の部品に全部の手書きを渡すと伸びる（「古い版の見え方」） | — |

### 5.5 UI テスト（U）

| ファイル（新しい） | 道 | テスト |
| --- | --- | --- |
| `FixedRowsUITests.swift` | ui-tests（iPhone 17）。ログ `fixed-rows UI:` | 月のページ（`--screenshot-probe`、`-allowFingerDrawing YES`）で、指 1 本で、あるマスの下の線をまたいで縦に線を引き、1 秒待つ。probe の `ph`（紙の高さ）と、`--screenshot-span on` の道では `span.state` の行の高さに関わる値が、書く前と同じ。年でも同じ。1 ページの道（`--screenshot-span off`）と横の道の両方。手順の細部は U が決めて記録 |
| `FixedRowsShotsUITests.swift` | §6.5 の写真のジョブ | §6.5 の写真 |

- 既存の UI テストは、写真モードの demo の線が伸びない位置にあるので、答えは変わらない見込み（`YearTapUITests` の 16 日の行は予定で 36 lu 伸びる、`Tests/TegakiCalendarUITests/YearTapUITests.swift:18`）【推定】。`SpanMonthYearUITests` は年の 20 日の行に線を引く（`SpanMonthYearUITests.swift:34-46`）。その後の確かめが伸びた行を前提にしていないかを U が D1 の前に読んで記録する【未確認】。前提にしていれば `TESTS_1_4_3` から外して書き直す（§5.2 の決まり）。

### 5.6 そのまま通すテスト（変えない）

- 凍結の表の全部（§5.1）と、`TESTS_1_4_3` の D0 の 15 ファイル。KitChecks（42,389、閾値 42,330）、Kit のテスト 369、compat-v1.0 の全部、保存のバイトの関門 2。
- 1.4.3 の V の数（基準。`docs/R1_4_3.md` の V、run 46262872069）: 単体 **1,106**（飛ばし 2・失敗 0）、Kit のテスト **369**、UI tests (iPhone) **95**（飛ばし 36・失敗 0）、iPad 13 の Palette UI の段 **6**（飛ばし 1）、同期の繰り返し **4,000**、凍結 OK **145**、lint L-2 **532** keys・L-6 **4,617**【事実】。1.4.4 の新しいテストの分だけ増える（数は run で書く）。

### 5.7 変異（`r144-q-m1`。取り込まない）

- 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。**落ちたテストが表とちょうど同じなら ○**。表を書く前に、変異した関数を読むテストを `grep -rn` で洗い出して足し、足した理由を頭に書く。UI テストは速い道で走らないので、変異は単体テストで捕まる物にする。1.4.3 の D1c と同じく、全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは記録して受け入れる。

| 変異 | 中身（場所と書き換え） | 落ちるはずのテスト（少なくとも） |
| --- | --- | --- |
| MF1 | `FixedRows.inkBottoms` の月で、受け取った物をそのまま返す | `FixedRowsTests`・`SpanSessionFixedRowsTests`・`InkCanvasFixedRowsTests`・W1s・W1z の「手書きでは変わらない」確かめ |
| MF2 | 年で、受け取った物をそのまま返す | 同上の年 |
| MF3 | 月で `.memo` も外す | `FixedRowsTests`・`SpanSessionFixedRowsTests`・W1s の `testTheMemoGrowsWithInkAndComesBackWhenErased`（:184） |
| MF4 | `makePaper` の `.month` が `FixedRows` を通さない | `FixedRowsTests`・`InkCanvasFixedRowsTests`（1 ページの道） |
| MS1 | `SpanSession.monthInput` が `FixedRows` を通さない | `SpanSessionFixedRowsTests`・`InkCanvasFixedRowsTests`（横の道）・W1s・W1z の月 |
| MS2 | `SpanSession.yearInput` が `FixedRows` を通さない | 同上の年 |
| MP5 | `PDFPageRenderer.paperRect` の月が格子のはみ出しを見ない | `PDFFixedRowsTests` |

- Kit の変異は無い（TegakiKit を変えない）。
- 表と違うテストが落ちたら理由を書く（R1_4_2_CONTRACT §6.4 と同じ形）。

---

## 6. CI と写真

### 6.1 CI の道（0h-30）

- **枝の配線（D0、C）**: `r144` の名前を、`r143` を足したのと同じ所に足す。`branches-ignore` に `r144-duo*`（`build.yml:118-119`）、速い道 `QUICK` に `r144-quick`・`r144-q-*`・**`r144-w-*`**（:177-179）、`MUTATIONS` に `r144-q-m1`（:185-186）、ジョブの `if:` の速い道の字（:1851・:2781・:3362・:3950・:4852 ほか、`r143` の字がある所の全部）、compat-v1.0 の `if:`（:2319）は形が違うので `(startsWith(github.ref_name, 'r144-q-') && github.ref_name != 'r144-q-m1')` の形で足す、言語の写真の段に `r144`（:4651-4653・:4740）、`duo.yml` に `r144-duo*`（:45）、`ja-baseline.yml` の `FILE=`（:128）。`r13`〜`r143` の名前は残す。C は `grep -n 'r143' .github/workflows/*.yml` で全部を挙げ、`r144` を足した所を記録する。
- **写真を撮る枝に `q-` を付けない**: `r144-q-*` と `r144-w-*` は速い道で、写真の段とジョブが走らない。直す前の写真の枝は `r144-alt`（§6.5）。
- 速い道の単体テストの組（`build.yml:799` の `grep -E` の正規表現）の 2 つ目の並び `^(…)$` に、§5.4 の新しいクラス（`FixedRowsTests`・`SpanSessionFixedRowsTests`・`InkCanvasFixedRowsTests`・`PDFFixedRowsTests`・`ScreenshotModeOverflowTests`）を 1 つずつ名前で足す。書き直す 4 クラスが速い道に入っていなければ足す（C が確かめて記録）。
- ui-tests（iPhone 17）に `FixedRowsUITests`。ログの grep（:2203）に `fixed-rows UI:` を足す。
- D0 で `TESTS_1_4_3` の段。
- 新しい写真（§6.5）は、今のジョブに足すか新しいジョブにするかを C が決めて記録する。守ること: 通しの run の時間を 1.4.3 の V（attempt 1 は 108.72 分）より 30 分より多く延ばさない、どのジョブも上限に 10 分以上の余りを残す（1.4.3 の V で span-shots-my は 72〜93 分 / 160、`docs/R1_4_3.md:501`）。

### 6.2 J-4 の基準と違ってよい所（0h-19）

- 新しい基準 `tools/l10n/ja-baseline-ref-1.4.4.txt` = `ebf8e8b4fa2a61298c033ec269632043e3154776`（ビルド 33）。`ja-baseline.yml` の `FILE=` をこれに。前のファイルは記録として残す。
- 合否は、同じ UTC の日に撮り、2 つの env.txt の Xcode と実行環境の版が同じ組でだけ決める（R1_4_3_CONTRACT §12.2）。決め 7・8・9 の読み方を使う（§1.5）。
- **D0**: 違ってよい強い差は `ipad13-portrait-sheet-info.png` の版の字（「1.4.3 (1)」→「1.4.4 (1)」）だけ。除く行は 1.4.3 の宣言の **1568–1670**（`docs/R1_4_3.md` の S0 の宣言 3。字は y 1607–1637）。S0' で 1.4.3 の V の `screenshots` で測り直して書く。
- **機能の commit（D1〜D2）**: 違ってよい所は **無い**。J-4 の写真の demo の線は、どれも行の伸び始める所より上にある（月の 14 日の波は下端 160.75 で 163 より上、`Support/ScreenshotMode.swift:894-896`・:1257-1265。年の丸は下端 25.75、2/30 の線は約 35、:966-969。どれも 48 より上）【計算】ので、1.4.4 の紙は 1.4.3 と同じ。メモ欄の写真（`--screenshot-grown`、:906-910）はメモ欄なので同じ。**ほかの強い差が出たら止める**。
- 新しい写真（§6.5）は `screenshots` に入れない（片側だけの写真で `compare_shots` が落ちる、R1_4_2_CONTRACT §7.1）。

### 6.3 関門 3（紙の領域）

- 既定の写真の `toolbar: paperArea=` の値の組（14 行）、span-shots-app の状態の行 71 本、span-shots-my の帯 22 行（same=no 0）、`header room:` の UI 4 行・Blank 10 行、`zoom: reset` 36 行が、**基準の run 46262872069** と同じ【事実: 基準の数は `docs/R1_4_3.md` の V】。書き直す 1.4.3 のテストが `zoom: reset` の行を出していれば、その行の替わりを D1 の前に宣言する。

### 6.4 変わる写真と変わらない写真（0h-17）

| 写真 | 1.4.4 で | わけ |
| --- | --- | --- |
| J-4（`screenshots` 77 枚） | D0 の版の字だけ | §6.2 |
| blank-paper（43 枚） | **4 枚が変わる**: `ipad13`・`ipad11`・`ipadmini`・`iphone69` の `-portrait-expanded-tall-year.png`。ほかの 39 枚は同じ | `--screenshot-tall-year` は 1 月の各行の下の方（マスの上から 68.6）に線を引いて紙を約 2,600 lu にする見本（`ScreenshotMode.swift:973-984`、`Tests/TegakiCalendarUITests/BlankPaperShotsUITests.swift:23-24`・:52-53）。1.4.4 では行が伸びず紙は 1,860（31 × 60）、線は次の日付の行に重なる。probe の `ph` も 2,600 → 1,860【計算】。このジョブは合否を見ない（`BlankPaperShotsUITests.swift:16`）。凍結の `ScreenshotModeTests.swift:538-539` は計算の部品を直接呼ぶので 2,600 のまま通る。見本の注（:973-976「A year that grew」）は S が直してよい（凍結ではない） |
| span-shots-my（46 枚・PDF 1） | 同じ | 通しの run が撮る 10 本（`build.yml:5140-5149`）は手書きの見本で行を伸ばさない（月は demo、年のまたぐ線は下端 45.75 で 48 より上、`ScreenshotMode.swift:1125-1133`）。`--screenshot-month-tall` を使う `testMonthForms`・`testMonthZoom`（`SpanMonthYearShotsUITests.swift:11-21`・:125）は見本の枝 `r143-alt` だけで、通しの run では撮らない【事実】 |
| 店の写真（store-shots） | 撮らない・変わらない | 店の手書き（`--screenshot-store-ink`）は月で 163・年で 48 より上に置いてある（`Support/ScreenshotStoreInk.swift:14-25`、凍結の `ScreenshotModeTests` が確かめる） |
| Duo（16 枚）・l10n（80）・palette（33）・memo-paper（16・PDF 1）・span-shots-app（64・PDF 1）・言語の写真（60） | 同じ | demo の線が伸びない位置。週・日は変えない |

- `--screenshot-month-tall`（`ScreenshotMode.swift:1098-1113`）の 25 日の 3 行は、1.4.4 では行を伸ばさず下に重なる。見本の注（:1101-1106「its row is about 390 lu」）は古くなるので S が直す。見本そのものは作り直さない（1.4.4 の通しの run では撮らない。後の版で月の並べ方の見本を撮り直すときに予定で作り直す。0h-18）。

### 6.5 新しい写真（J-4 の組の外）と、直す前の写真

- **はみ出しの写真**（`FixedRowsShotsUITests`、`--screenshot-overflow`）: `ipad13` と `iphone69` の縦で、月の 1 ページ（`--screenshot-span off`）・月の横つなぎの一覧（`--screenshot-span on`）・年の 1 ページ・年の横つなぎの一覧の 8 枚と、月の PDF 1 枚（最後の週からメモ欄へのはみ出し）。数は D1 の前に C が `docs/R1_4_4.md` に書き、ジョブの「N expected」の行に。リードが目で、字が割れていない・行が伸びていないことを確かめる（自動では落とさない。`ok=no` は警告）。
- **直す前の写真**（確認ページの「前と後」のため）: 使い捨ての枝 `r144-alt`（取り込まない。名前に `q-` を付けない）で、`FixedRows.inkBottoms` を受け取った物をそのまま返す形（1.4.3 の動き）にして、同じ 8 枚と PDF を撮る。`r144-alt` の `build.yml` は、この写真のジョブだけが走る形にする（1.4.3 の `r143-alt` と同じ）。ほかの通しの run と重ねない。その run は関門の合否に数えない。
- 確認ページと見本に使う写真は、リードが目で見て、仕込んだ線が写っていることを確かめる（R1_4_3_CONTRACT §1.5）。

### 6.6 店の写真（撮り直さない。0h-20）

- 1.4.4 は店の写真を撮り直さない（§6.4）。Connect の新しい版は前の版（1.4.3）の写真を引き継ぐ。D4 の `submit144.py check` で、全部のロケールの写真が 1.4.3 と同じ数であることを読み戻す。

### 6.7 控え（S0'）

- 1.4.3 の V の run 46262872069（11/29 12:33Z に起きた）の成果物（`screenshots`・`span-shots-my` 15315099725・`blank-paper`・`l10n-screenshots`・`span-shots-app`・`span-shots-app-languages`・`palette-shots`・`memo-paper-shots`・env）と、Duo の run 46283062048 の `duo-shots` は、**7 日の保存で 12/6 ごろに消える見込み**【推定: 1.4.2 の V の成果物が 7 日で消えた、`docs/R1_4_3.md` の S0'】。**D0 の前（遅くとも 12/5）に** `~/.local/share/tegaki-backup/<日付>/r144-base/` へ控え、`unzip -t` で確かめる。関門 3・§6.2 の行の測り・確認ページの「前」に使う。

---

## 7. 文字・訳・App Store

### 7.1 アプリの文（変えない。0h-21）

- アプリの画面の字は変えない（新しいキー 0、ja の字の替え 0、comment の替え 0）。手書きで行が伸びることを言う字は、アプリの文に無い【事実: `tools/l10n/source/app-U.json`・`app-P.json` の ja に「伸び」「広が」「のび」は無く、「高さ」は 1.4.2 のメモ欄の紙の comment だけ】。lint の数（L-2 532・L-6 4,617）は変わらない。`Localizable.xcstrings` も変わらない。

### 7.2 新機能の文（16 ロケール。0h-22）

**案**（D2 で訳と逆翻訳。確認ページで全部の行を見せ、「この内容で入れてよい」は全部の組み合わせに効く）:

> ・月と年のページで、手書きしてもマス（行）の高さが広がらないようにしました。字が後から動いて割れて見えることが無くなります。マスからはみ出して書いた所は、書いたとおりに下のマスに重なって見えます。
> ・予定が多い日は、これまでどおり行が広がって、予定が全部見えます。
> ・iPad と iPhone の両方をこの版にしてください。古い版では、マスからはみ出して書いた所に合わせて行が広がり、字の一部がずれて見えることがあります（書いたものは変わりません）。

- 3 つ目の点は K-8 の文（1.4.4 の形）。
- ja は `docs/store/ja/whatsnew.txt`、ほかは `docs/store/source-ja/whatsnew.txt` から 11 の訳、en-GB・en-AU・en-CA は en-US の、fr-CA は fr-FR の写し（`docs/store/README.md` の新機能の文の組み立て）。ja 以外は最後の行が AI の訳の断り（1.4.3 と同じ字）。4,000 字まで。アプリの語（「マス」「予定」）はその言語のアプリの訳と同じ字（X が `docs/i18n/GLOSSARY.md` から写す）。
- プロモーションテキストは新しい版で空になるので、今の文を入れ直して読み戻す。`docs/store/README.md` の新機能の文の表に 1.4.4 の行を足す。字の選びは `docs/store/PROPOSALS_1_4_4.md` にまとめる。
- 本人が B〜D や問い 2・4・5 で既定と違う形を選んだら、文を作り直す（§8.5）。

### 7.3 審査メモ（`docs/store/review-note.txt`。英語が主で日本語の要約、4,000 バイトまで。0h-23）

- 今は 3,789 バイト【事実: `wc -c`、11/30】。「What is new in 1.4.3」の段（:3-）を「What is new in 1.4.4」に入れ替え、日本語の要約（`--- 日本語の要約 ---`、:28）の 1.4.3 の文を 1.4.4 の物に入れ替える。**ほかの段は 1 バイトも替えない**。
- 書くこと（英語）:
  1. On month and year pages, handwriting no longer makes a row taller. Writing that goes past the bottom of a cell stays exactly where it was written and overlaps the cell below; nothing moves afterwards. Rows still grow for events, so every all-day event stays visible.
  2. To check: open a month page, write a large character across the bottom line of a day cell, lift the pencil (or finger) and wait a second: the row keeps its height and the character keeps its shape.
  3. Unchanged: data (App Privacy stays "Data Not Collected"), handwriting storage, purchases and the age rating.
- 入れ替えた後のバイト数を `docs/R1_4_4.md` に書く。英語の新しい文は元を見ずに逆翻訳する。

### 7.4 SUPPORT（日本語・英語。W。公開の日に Web へ。承認は確認ページの 1 回。0h-24）

- 最終更新の日（`docs/SUPPORT.md:7`・`SUPPORT.en.md` の同じ行。公開の日に、リードの段）。
- 「**月と年のページで、となりのページへ続けて書くには？**」（`SUPPORT.md:149-167`）の :159: 「となりの月より予定や書き込みが少なく」→「となりの月より予定が少なく」。最後の文「1 ページずつの表示（設定でオフにしたときや、1.4.2 までの端末）では、書いたものに合わせて、その行がのびて見えます」を、1.4.4 の形（1 ページずつの表示では、のびた所に書いたものは下のメモ欄に重なって見える。1.4.3 までの端末では、その行がのびて見える）に（W が字を決める）。
- **新しい FAQ 1 つ**「**月と年のページで、マスからはみ出して書くと？**」（W が置き場所を決める）: 1.4.4 から、手書きではマスの高さは変わらない。はみ出した所は書いたとおりに下のマスに重なって見える。線は真ん中のあるマスに保存される。2 本指で広げると小さく書きやすい。投げなわで動かせる。予定が多い日は今までどおり行が広がる。予定を消して行が縮むと、その行の下の方に書いた線は下のマスに重なる。年の 31 日の下（紙の外）は見えない。古い版では行が広がり、字の一部がずれて見えることがある。iPad と iPhone の両方を最新の版に。
- 「**iPad と iPhone で版が違うと？**」（:211-217）に 1 文: 1.4.4 で、月と年のマスからはみ出して書いた線は、1.4.3 までの端末では、行を広げて表示され、字の一部がずれて見えることがある（データは同じ）。
- 既知の制限「**マスをまたぐ手書き**」（:268）に 1 文: 1.4.4 から、月と年のページでは手書きでマスの高さは変わらない（予定が増えて境界をまたいだ線がずれて見えることがあるのは今までどおり）。
- 英語の `SUPPORT.en.md`（:154・:164・:216 ほか同じ所）も同じ。新しい英文は元を見ずに逆翻訳する。
- `docs/TERMS.md:26`（「終日の予定が増えてマスが大きくなっても、書いた場所についていきます」）は 1.4.4 でも正しい（予定で伸びるのは残す）ので変えない【事実】。
- Web: 手元の枝 `r144-legal` を、1.4.3 の公開の日に SUPPORT を出した後の Web main から作り（D2）、公開の日に早送りで送る（1.4.3 の `r143-legal` と同じ形）。公開の道具の確かめに「Web の SUPPORT 2 ページが新しい文になっている」を入れる。

### 7.5 文書（リード）

- `docs/DESIGN.md`: §2.2 の「行が伸びる」（:135「紙の高さは…予定の数と手書きの量で決まります」、:174 の「手書きの下端」の項）と §3.4 の :418（「紙の仕様として受け入れます」）を、1.4.4 の形に直す（月・年の行は予定で伸びる。手書きでは伸びない。計算の部品の手書きの項は古い版の見え方として残る。はみ出した線は下のマスに重なる）。**この依頼で :418 の決めを取り消したことを、本人の 11/30 の言葉とともに書く**。
- `README.md:69`（「月の行と年の行は、予定が多いときと手書きがはみ出したときだけ伸びます」）を直す。新しいファイル（`FixedRows.swift`）を足す。
- `docs/M7_PLAN.md` §4: S0 でリードが 1.4.4 の行を 1.4.3 の行の後に足し、この契約を指す（「年が遅れたら 1.4.4」の字は、1.4.3 に年が入ったので記録として残す）。頭に第 8 版の注。

---

## 8. 段取り・役・出し方

### 8.1 段と目安の日（2026-11-30 時点。`docs/R1_4_4.md` に実績を書いて直す）

CI の時間の見込み: build.yml は 1 回 100〜120 分（1.4.3 の V は 108.72 分）。**通しの run を 2 つ同時に走らせない**。

| 段 | 目安 | 中身 | 関門 |
| --- | --- | --- | --- |
| S0 | 11/30 | この契約。`docs/R1_4_4.md` の骨組みと前もっての宣言（基準の数を 1.4.3 の V の run 46262872069 から写す、J-4 の違ってよい所、`TESTS_1_4_3` の候補、書き直す 18 本、写真の変わる所と数）。`docs/M7_PLAN.md` §4 に 1.4.4 の行。本人に §0 と 8 つの問いを平たく伝える | リードが契約を読む。記録がある |
| S0' | D0 の前（遅くとも 12/5） | §6.7 の控え。§6.2 の行を控えで測る | 控えの数と大きさを記録 |
| D0 | 11/30〜12/1（前倒し。1.4.3 の公開を待たない） | CI だけの commit（`r144`）: 枝の配線、J-4 の基準のファイル、`MARKETING_VERSION "1.4.4"`、`TESTS_1_4_3`（15 行）と段。`Sources`・`TegakiKit`・`Tests` は ebf8e8b と同じ | 下の D0 の関門 1〜8 |
| D1 | 12/1〜12/2 | S: `FixedRows` と 2 か所（§3.2）、写真モードの `--screenshot-overflow`、注の直し、`FixedRowsTests`・`SpanSessionFixedRowsTests`・`ScreenshotModeOverflowTests`、W1s。P: PDF（§3.9）、`PDFFixedRowsTests`、W1p。Z: `InkCanvasFixedRowsTests`、W1z。U: `FixedRowsUITests`・`FixedRowsShotsUITests`。C: 写真の置き場所と数、速い道の組 | **作る役の commit の後に 2 つの目（型とテスト／契約と本人の言葉）で見直し、must を 0 にしてから `r144` へ取り込む**。指摘と決めたことを記録。typecheck（DEBUG あり・なし）、速い道が緑。通しの run で: 新しいテストと書き直した 18 本が緑、凍結の表は `TESTS_1_4_3` の足しの外が 1 字も同じ、KitChecks 42,389、compat の数が同じ、関門 2・3 が同じ、J-4 は D0 と同じ、blank-paper は宣言の 4 枚だけ変わる、span-shots-my は同じ、はみ出しの写真をリードが目で確かめる |
| D1c | 12/2 | 変異（`r144-q-m1`、§5.7）と Duo（`duo.yml` を `r144-duo1`） | 落ちたテストが表とちょうど同じ。`DuoLayoutUITests` と `shot_checks` が緑、16 枚が `r143-duo4` と強い差 0（決め 8 のガラスの縁を除く） |
| P | D1 の後（12/2〜12/3） | `r144-alt` で直す前の写真（§6.5） | リードが目で、直す前は字が割れ、直した後は割れていないことを確かめる |
| D2 | 12/1〜12/3 | 文（§7）: 新機能の文の ja と訳・逆翻訳・判定（`docs/i18n/REVIEW.md` の新しい節）、審査メモ、SUPPORT の日英と `r144-legal`、PROPOSALS、文書 | 確認ページの材料がそろう。REVIEW の × が 0 |
| T0 | 12/2〜12/3 | 道具の移し: `asc143` → `asc144`（ver・whatsnew・enter・submit・release・web support。写真の入れ替えは無し、§6.6）、`confirm143` → `confirm144`。guard を 1.4.4 の字と承認した commit に結ぶ。控えは `~/.local/share/tegaki-backup/<日付>/asc144`・`confirm144` | 偽の Connect の試験とオフラインの試しが失敗 0。試験の数を記録 |
| V | 12/3（D2 の後。本人の 8 つの答えを入れた後） | 通しの run 1 回。この run の commit を **「確かめた commit」** と呼び、run の番号とともに記録。同じコードの Duo の run も（V の build.yml の run が終わってから） | 全部のジョブが緑（揺れの読み方どおり）、関門 2・3、同じ UTC の日・同じ版の J-4（宣言の行の外で強い差 0）、写真の数と宣言の差、Duo の run も緑。この後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を変えたら V をやり直す |
| D3 | 12/3〜12/4 | TestFlight 1.4.4（ビルド 34 以上。**確かめた commit からコードの差が空の commit で作る**。アーカイブの確かめ `iphoneos27.2`・`17.0`・`1, 2`、Connect で VALID）【未確認: 1.4.3 が審査中・公開待ちの間に 1.4.4 のビルドを TestFlight へ上げられるか。§12.1】。確認ページは**非公開の Artifact 1 つ**（1.4.3 の `JnertRW4YgF3Ft7N3vdyCz` と同じ形。§0.4 の中身、確かめ表、前と後の写真）。下書きは `.page.txt` で作り、作業の中で .html のファイルは書かない（書きかけの HTML は本人の画面に開く）。最初の画面の頭に対象の版とビルド番号。**下書きは、本人・事実・写真の 3 つの目で見直してから渡す**。TestFlight の知らせにも §0.4 の iPad mini の 1 行を書く | 本人の「この内容で入れてよい」。8 つの答えが既定と違えば、このビルドに入っている |
| D4 | **1.4.3 が公開された後**、本人の言葉の後（12/18 まで） | 1.4.3 が READY_FOR_SALE で main にまとまっていることを確かめる。本人の確かめ表が全部 ○ にそろい（Duo と古い版の行は「—」でもよい）、「1.4.4 を審査に提出して良い」をもらい、確かめた commit とのコードの差が空なら、Connect に版を作って提出（手動公開）。**`submit144.py check` が READY**（ビルド VALID、16 ロケールの新機能の文、プロモーションテキスト、審査メモ、写真の引き継ぎ、年齢区分 4+・新しい問い 0）。新しい問いが出たら止めて本人に聞く | そろって、check が READY |
| D5 | 審査の後 | 審査が通り、「1.4.4 を公開して良い」「まとめて良い」の後に公開 → 公開の日に SUPPORT を Web へ → main へ `--no-ff` → main の CI を見て、run の番号と結果を記録 → 日本の App Store の表示を記録 → 本人の手元の main を `pull --ff-only` | 記録がある |
| 前ぶれ | 12/12 | D3 が渡せていなければ本人に知らせる | — |
| 決まり | 12/18 | 年末の前の最後の提出日の目安。過ぎたら年末年始（12/19〜1/4）は出さず、1/5 から | — |

**D0 の関門**（全部そろって D1 へ。R1_4_3_CONTRACT §14.1 の関門 1〜8 を、基準のビルド ebf8e8b と基準の run 46262872069 に読み替えた）:
1. 全部のジョブが緑で、数が基準の run と同じ: KitChecks 42,389（閾値 42,330）、Kit のテスト 369、単体 1,106（飛ばし 2・失敗 0）、同期の繰り返し 4,000、UI tests (iPhone) 95（飛ばし 36・失敗 0）、iPad 13 の Palette UI の段 6（飛ばし 1）、compat-v1.0 の数の行 131 行、lint L-2 532・L-6 4,617、写真の数（span-shots-my 46・PDF 1、blank-paper 43、memo 16・PDF 1、palette 33、span-shots-app 64・PDF 1、言語の写真 60、l10n 80）。凍結の段が全部緑（OK は 145 ＋ `TESTS_1_4_3` の 15 ＝ 160）。
2. 保存のバイト（§4.5 の 3 つ）が作り直さずに同じ。
3. 関門 3（§6.3）が基準の run と同じ。
4. J-4: 強い差は `ipad13-portrait-sheet-info.png` の版の字だけ。
5. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が ebf8e8b と同じ（`git diff ebf8e8b -- Sources TegakiKit/Sources Tests` が空）。
6. env.txt が Xcode 27.2（27B52）・XcodeGen 2.46.0・iOS 27.2（24B8117）。実行環境の版を書く。
7. 速い道（`r144-quick`・`r144-q-*`・`r144-w-*`）で速い道の組だけが走る（1 回）。
8. duo.yml が `r144-duo*` で起きる（D1c の前に 1 回。合否は D1c で読む）。

**実行機の揺れの読み方**（1.4.3 と同じ、R1_4_3_CONTRACT §14.1）: 落ちた段は `gh run rerun --failed` で回し直す。「attempt 3 まで」は落ちた段ごとの回し直しの数。落ちたテストが attempt ごとに違い、どれも別の attempt か前の run で通っているなら揺れ。同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す。打ち切り（renewjob timed out など）は数えない。J-4 の撮り直し（状態バーの帯の中だけ）は数えない。回し直しを使い切ったら新しい通しの run を起こす（commit の本文に CI を飛ばす印の字を書かない）。

- 作業の木はスクラッチパッドにあり、毎日 0:00 の掃除で古いファイルが消えうる（worktree の `.git` も消えたことがある）。こまめに commit し、リードが `r144` を GitHub に上げて控えを残す。消えたら `git worktree repair` で戻す。
- Claude の週の使える量が 95% に届いたら、その週は止まる（本人の 11/30 の知らせ「週間リセット12/16期限切れあり」、`docs/R1_4_3.md`）。進み具合を記録に残す。

### 8.2 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| D0（CI の配線・基準・版・守りの表） | 0.05 | 1.4.3 の D0 の実績 |
| 画面側の 2 か所・PDF・写真モードの見本と新しいテスト | 0.15〜0.2 | 変える行は 10 行ほど。テストが大半 |
| 1.4.3 のテスト 18 本の書き直し | 0.1〜0.15 | 予定で行を高くする rig の替え |
| 変異・Duo・写真（はみ出し・直す前） | 0.05〜0.1 | 1.4.3 の実績 |
| 文（新機能の文 16 ロケール・審査メモ・SUPPORT）・確認ページ・道具 | 0.15〜0.2 | 1.4.2 の実績（アプリの文と店の写真が無い分を引く） |
| **合計** | **0.5〜0.7** | 調べ役の見込み 0.5〜1 里程（1〜1.5 週）の下の方。1.4.3 の実績はずっと速い。日程は CI と本人の確かめと 1.4.3 の審査が律速 |

### 8.3 役

| 役 | 仕事 | 持ち物 |
| --- | --- | --- |
| C | CI・版・J-4 の基準・道の配線・守りの表（D0 の 15 行）・写真のジョブ | §2 の C の行 |
| S | `FixedRows` と 2 か所・写真モードの見本と注・その単体テスト・W1s | §2 の S の行 |
| P | PDF の範囲・その単体テスト・W1p | §2 の P の行 |
| Z | `InkCanvasFixedRowsTests`・W1z（凍結のキャンバスには触れない） | §2 の Z の行 |
| U | UI テスト（`FixedRowsUITests`・`FixedRowsShotsUITests`）と `SpanMonthYearUITests` の読み（§5.5） | §2 の U の行 |
| A・X・R・W | 新機能の文・審査メモ／訳／元を見ない逆翻訳／SUPPORT | `docs/store/`・`docs/i18n/`・`docs/SUPPORT*.md` |
| リード | 順番・確かめ・`docs/R1_4_4.md`・前と後の写真と確認ページ・Connect・本人への知らせ・W1 の 1 行ずつの見直し | — |

- 作る役の枝は `r144-w-<名前>`（速い道）。作る役は push しない。リードがまとめの枝へ取り込んでから上げる。

### 8.4 出し方（本人の言葉が要る所。一覧は §0.4）

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | リード | §0 と 8 つの問いを本人へ | 8 つの答え（無ければ既定） |
| 2 | 各役・リード | D0・D1・D1c・P・D2・T0 を経て V（確かめた commit）。CI が全部緑 | 不要 |
| 3 | リード | 確認ページ（§8.1 の D3） | 「**この内容で入れてよい**」 |
| 4 | リード | testflight.yml を確かめた commit から走らせ、TestFlight 1.4.4 を内部のテストに配る。確かめ表（§9）を番号付きで渡す（3 と同時でよい） | 不要 |
| 5 | 本人 | 確かめ表 | 「全部○」か × の所 |
| 6 | 本人 → リード | 提出のお願い | 「**1.4.4 を審査に提出して良い**」 |
| 7 | リード | 1.4.3 が公開済みで main にまとまっていることを確かめる。`git diff <確かめた commit> -- Sources TegakiKit Tests tools .github project.yml` が空を確かめ、Connect に版 1.4.4 を作り、16 ロケールの新機能の文・プロモーションテキスト・審査メモ・ビルドを入れて読み戻す。手動公開で提出 | — |
| 8 | 本人 → リード | 審査に通ったら公開。同じお願いで、main へまとめてよいか | 「**1.4.4 を公開して良い**」と「**まとめて良い**」 |
| 9 | リード | 公開の日に Web の SUPPORT 2 ページ、日本の App Store の表示が 1.4.4 になったことを記録。`r144` を main へ `--no-ff`、main の CI を見て run の番号と結果を書く。本人の手元の main を `pull --ff-only` | — |

- **本人の言葉の受け方**: 本人の言葉は、そのまま・時刻つきで `docs/R1_4_4.md` の「本人の言葉と選び」に写す。時刻は書く前に `date` で読む（推測で書かない）。全角の数字や空白の違いは同じ言葉と読み、道具の `--owner` には決まった形を渡す。言葉はチャットの本人の発言からだけ取る。確かめ表の答えに無い行があれば、その行だけ聞き直す（提出は進め、公開はその行の ○ の後）。
- 公開は、本人の確かめ（5）と本人の言葉（8）の後だけ。言葉は前もってもらってもよい。**本人が自分の端末で確かめていない版は出さない**。
- × が出たら、直してビルドし直し、確かめ表の触れた行と行 1 をやり直してもらう（提出の後なら審査から取り下げる）。

### 8.5 うまくいかなかったとき・本人が既定と違う形を選んだとき

| 起きたこと | すること |
| --- | --- |
| 1.4.3 が審査で断られた | 1.4.3 の直しを先にする（1.4.3 の契約の決まり）。1.4.3 のコードが変わったら、`r144` に新しい `r143` を入れ、基準（J-4 のファイル・関門 3 の run・`TESTS_1_4_3` の blob）を 1.4.3 の新しい確かめた commit とその run に替え、D0 の関門から通しの run をやり直す。日程を本人に知らせる |
| 1.4.4 の V の後に main が動いた（1.4.3 の直しの版などで） | 提出しない。基準を替え、D0 の関門からやり直す。新しいビルドで確かめ表を全部やり直してもらう |
| 凍結のテストが落ちた・凍結のコードに触れないと直せない | テストは直さずコードを直す。直せなければ止めて、契約を直す（第 2 版）。本人に知らせる |
| 問い 1 で B（マスで切る） | 止めて契約を作り直す。描くときにマスの形で切るには凍結のデータのコード（`InkLedger.swift:127` の `mask: nil`、PDF の `InkSnapshot`、`DATA_1_1` の 2・4 行目）を直すことになり、消しゴムが線を見分ける所にも触れるおそれがある。版の範囲と日程が大きく変わる（調べ役の見込みで「大」） |
| 問い 6 で設定を付ける（案 D） | 契約を作り直す（第 2 版）。設定の画面の字と節の数は凍結されている（R1_4_2_CONTRACT §5.6、`tools/span/TESTS_1_3.sha256` の `SettingsPageSectionTests.swift`）ので、新しい例外の決めと、10 の言語の文・訳・設定の写真が要る。既定はオフ（案 A の見え方） |
| 押したときだけ広げる（案 C）を望まれた | 契約を作り直す。2 台でそろえるには広げた高さを保存・同期する新しい項目が要り、K-5 に当たる。端末の中だけに覚えると 2 台で違って見える |
| 問い 2 で、予定でも広げない | 店の説明（`docs/store/source-ja/description.txt:8`「終日の予定は省略せずに全部表示します」）と利用規約（`docs/TERMS.md:26`）の替えが要る。予定の帯を切るか縮める描き方が要る。契約を作り直す |
| 問い 4 で、メモ欄も広げない | `FixedRows` の月で `.memo` も外す（変異 MF3 の形）。6,000 lu より下へ届いた線（1.0 の端末・投げなわ）は紙の外になる。§0.2・§7 の文を替え、V をやり直す |
| 問い 5 で、PDF は今のまま | §3.9 の直しをしない（P の commit を外す）。V をやり直す |
| 問い 7 で、1.4.3 に入れたい | 1.4.3 を審査から取り下げ、1.4.3 の V・TestFlight・確かめ表をやり直す（大きなやり直し。本人に日程を伝えて決めていただく） |
| 問い 8 で、ずれの場面が違った | 写真か説明で場面を確かめ、案 A で止まらない場面なら、調べ直して契約を直す |
| 公開の後に重い不具合が見つかった | App Store では前の版に戻せない。直した版をできるだけ早く出す（版の番号は 1.4.5）。流れは同じ |

**本人が既定と違う形を選んだとき、やり直してもらう確かめ表の行**: いつも行 1（版）。問い 5 を替えたとき: 行 9。問い 4 を替えたとき: 行 4・7・9。直しが凍結のファイルや保存・同期に触れたときは、全部の行。

---

## 9. 本人の確かめ表（TestFlight 1.4.4）

**対象の版: 1.4.4（TestFlight のビルド 34 以上。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。**上から順に**試して、○ か × を付けてください（前の行の終わりの形が、次の行の始まりになるように並べました）。× のときは画面の写真を送ってください。

**準備**:
- iPad Pro 13・iPad Air 11・iPhone 18 Pro Max に、TestFlight で 1.4.4 を入れてください。**iPad mini は、行 15 で入れるまで 1.4.2 か 1.4.3 のまま**にしてください（TestFlight の知らせが来ても「インストール」を押さない。TestFlight のアプリで、てがきカレンダーに「自動アップデート」のスイッチがあればオフに。1.4.4 が入ってしまったら行 2 と行 15 は「—」）。TestFlight で「閲覧専用」と出たら、TestFlight の中で購読し直してください（無料）。**「全て消す」と Apple アカウントの切り替えはお願いしません。** iPhone Duo の行は「—」にしてください。
- 始める前の形（4 台とも）:
  - 端末の画面表示は「ライト」。端末は縦で始めます。画面の向きのロックはオフに。
  - ツールバーは**開いて下**。丸ボタンだけ（しまってある）なら、丸ボタンを**長押し**して「ツールバーをいつも出す」を押してください。iPad で、開いたツールバーが上・左・右にあれば「動かす」→「下へ移す」。
  - ペンは 黒・中（「ペン」を押し、黒の丸が光っていなければ黒の丸を押し、「中」を押す）。
  - 設定 › ページ の「前後のページを横につなげる」は「オン」（最初のまま）。iPad の「指でも書く」は「オフ」（iPhone は最初のまま「オン」）。
  - 試しに使う月: **予定の少ない月（例: 2026 年 12 月）**。書く日: その月の 2 週目のどれか 1 日（予定の無い日）。
  - （この準備の字は、確認ページの最初の画面にも同じ字で書きます。）
- 試しに書いた線は、終わった後に消しても残しても構いません（同期されます）。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 |
| --- | --- | --- | --- |
| 1 | 全部（iPad mini は行 15 の後） | 設定 › 情報 で「バージョン」を見る | 1.4.4（Claude が知らせた番号） |
| 2 | iPad mini（1.4.2 か 1.4.3 のまま） | 月のページで準備の月を開く。2 本の指で広げて、マスを大きく見る。準備の日のマスの下の方に「土」を大きめに書く（下の横棒が、マスの下の線より下＝次の週のマスに入るように。3 画を止まらずに続けて書く）。ペンを離して 1 秒待つ | **古い版の動き**: その週の行（7 日分）が縦に伸び、下の週とメモ欄が下がる。「土」の下の横棒だけが下がり、縦棒との間にすき間ができる。**11/30 にご覧になった「ずれ」と同じなら ○**（違えば × と写真。問い 8）。（画ごとに止まって書くと割れないことがあります） |
| 3 | iPad Pro 13 | 月のページで、行 2 と同じ月を開く（「保存済み」の印が出てから）。行 2 の「土」を見る | 行は伸びていない。行 2 の「土」は割れずに、書いたとおりの形で見える（下の横棒は次の週のマスに重なる）。下の週とメモ欄は動いていない |
| 4 | iPad Pro 13 | 同じ月で、行 2 の日のとなりの日のマスに、行 2 と同じ書き方で「土」を書き、1 秒待つ。次に「‹ 今日 ›」の ▶ で次の月へ移って ◀ で戻る。アプリを完全に閉じて開き直し（下の端から上へゆっくり指を動かして止め、てがきカレンダーの絵を上へ払う）、同じ月を開く | 書いても行は伸びず、下の週もメモ欄も動かない。「土」は書いたとおりの形（下の横棒は次の週のマスに重なる）。月を移って戻っても、開き直しても、同じ |
| 5 | iPad Pro 13 | 同じ月の、別の日のマスに、3 行のメモを書く（1 行書くたびに少し止まる。2 行目と 3 行目は、マスの下の線を越えて次の週のマスへ入る） | 何も動かない。2 行目から下は次の週のマスに重なって見える |
| 6 | iPad Pro 13 | **Pencil で**消しゴムを使い、行 4 の「土」の下の横棒を消す。↶ を押す。**Pencil で**投げなわを使い、行 5 のメモを囲んで上へ動かす。↶ を押す。最後に「ペン」を押し、黒・中に戻す | 消える。↶ で戻る。投げなわで動く。↶ で元に戻る。そのどれでも行は伸び縮みしない。ペンは黒・中 |
| 7 | iPad Pro 13 | 縦の月の一覧（いちばん小さい形）。指 1 本で紙を左へすべらせ、準備の月と次の月の境目を画面の真ん中に。準備の月の**いちばん下の週**のマスに、下の線を越えてメモ欄へ入るように字を書く。1 秒待つ | となりの月のいちばん下の行も、メモ欄の区切りの線も動かない（1.4.3 では動いた）。はみ出した所はメモ欄に重なって見える |
| 8 | iPad Pro 13 | 年のページ（縦の一覧）。2 本の指で広げる。12 月のある日（例: 12 月 10 日）のマスに字を書く（下の部分が 11 日の行に入るように）。1 秒待つ。指で横にすべらせて、となりの年を見る | 12 か月分の行が伸びない。下の行は動かない。となりの年の行も動かない。字は書いたとおり（下の部分は 11 日の行に重なる） |
| 9 | iPad Pro 13 | 月のページで行 7 の月を開き、「このページを PDF」で書き出す。年のページで行 8 の年を PDF にする | 月の PDF に、行 7 の字のメモ欄へはみ出した部分も出る（問い 5）。年の PDF に、行 8 の字が書いたとおりに出る |
| 10 | iPad Pro 13 | 予定の多い週（終日の予定が 2 件以上ある週）のある月を開く | その週の行は今までどおり高く、予定が全部見える（問い 2） |
| 11 | iPad Pro 13 | 前の版で、1 つのマスに何行も書いて行が広がっていたページ（覚えがあれば）を開く | 行は広がらず、2 行目から下が次の週の行やメモ欄に重なって見える。字は欠けていない（年の 31 日の下を除く）。投げなわで動かせる（問い 3）。覚えが無ければ「—」 |
| 12 | iPad Air 11 | 月のページを開き、端末を横にする。2 本の指でいちばん小さくする。準備の日のマスの下の線を越えて書く。1 秒待つ。縦に戻す | 書いても行は伸びず、いちばん小さくした大きさも変わらない（紙が縮んだり動いたりしない） |
| 13 | iPad Air 11 | 設定 › ページ の「前後のページを横につなげる」をオフにする。月と年のページで、マスの下の線を越えて書く。オンに戻す | オフ（1 ページずつ）でも、行は伸びない。オンに戻しても同じ |
| 14 | iPhone | 縦で、月のページを開く。指で（「指でも書く」はオン）、準備の日のマスの下の線を越えて字を書く。年のページでも同じに書く | 行は伸びない。字は書いたとおり（下のマスに重なる） |
| 15 | iPad mini | TestFlight で 1.4.4 を入れる。行 2 の月を開く | 行 2 の「土」が割れずに、書いたとおりの形で見える（行は伸びていない） |
| 16 | iPad Pro 13 | 1.4.3 のくり返し。縦の月の一覧で、指でゆっくり横にすべらせ、境目を真ん中に。**Pencil で**メモ欄に境目をまたいで 1 本書く。年の一覧で 12 月から次の年の 1 月へ 1 本書く。等倍（虫めがねに「1」）を押し、2 本の指でいちばん小さくする | 1.4.3 と同じ（となりの月・年が続いて出る、またいで書ける、等倍で幅にちょうど、小さくすると一覧に戻る） |
| 17 | iPad Air 11 と iPhone | 1.4.1・1.4.2 のくり返し。週のページで等倍を押す。「‹ 今日 ›」を押す。ペンの光っている丸を押して色の板を開き、「紺」で書き、もう一度板を開いて「最初の色に戻す」 | 前と同じ動き（1 週の幅が画面にちょうど、今日へ戻る、紺で書ける、黒に戻る） |
| 18 | どれか 1 台 | 機内モードにして月と年に書く → 機内モードを切る。アプリを完全に閉じて開き直し、手書きのあるページ（月・年・週・日）を順に開く | 書いている間は「オフライン」、戻すと「保存済み」。開き直しても書いた線が全部見える |
| 19 | iPhone Duo | — | 「—」（Duo はお持ちでないので、自動の確かめだけで見ます） |

- 試し終わった後の等倍や設定は、お好きな形のまま使って構いません。

---

## 10. 危険と減らし方

| 危険 | 減らし方 |
| --- | --- |
| 本人が見た「ずれ」が、行が伸びて下の画が下がる場面と違う | 問い 8 と確かめ表の行 2（古い版の iPad mini で同じ書き方を再現）。違えば調べ直す（§8.5） |
| はみ出した字が下のマスの日付・予定と重なり、読みにくい | 本人に先に伝える（§0.1・§0.6）。2 本指で広げて小さく書く、投げなわで動かす。描く順の替え（日付を上に）は言えば後の版で考える（§0.5）。確認ページの前と後の写真で見ていただく |
| 今ある、広がった行に書いた字が重なって見え、本人が「字が動いた」と感じる | §0.2 で先に伝える（データは同じ、投げなわで動かせる）。確かめ表の行 11。問い 3 |
| 年の 31 日の行の下へ深く書いた字が紙の外になり、見えなくなる | まれと見込む【推定】（31 日の行で、しかも行を伸ばすほど深く書いた字）。§0.2 で伝える。データは残る（古い版で見える）。年の紙は広げない（0h-11）。【未確認】の項目に書く |
| 予定を消して行が縮むと、その行の深い所に書いた字が下の行に重なる（1.4.3 までは手書きで行が残った） | §0.6 で伝える。SUPPORT の新しい FAQ と既知の制限に書く（§7.4）。案 A の決まり（行は予定だけで決まる）からの帰結 |
| 書くたびの「同じ形になるだけの並べ直し」が重い | 1 ページの道は計算 1 回、横の道は組み直しと計算 2 回で、絵は作り直さない（§3.3）。1.4.3 の同じ線より軽い【推定】。`SpanSessionFixedRowsTests` のログで測る。止めるには凍結のコードに触れるので 1.4.4 では止めない |
| 道 Y の 2 か所のどちらかを漏らし、1 ページの道と横の道で行が違う | 1 か所の関数 `FixedRows` から引く。`FixedRowsTests`・`SpanSessionFixedRowsTests`（1 ページと横の道で同じ）・変異 MF4・MS1・MS2 |
| 1.4.3 のテストの書き直しで守りを弱める | 名前を挙げた 18 本だけ、消さず、行を予定で作って確かめの数を減らさず、手書きで変わらない確かめを足し、自分の commit で、リードが 1 行ずつ見る（§5.2）。その後に `TESTS_1_4_3` で凍結 |
| 凍結のテストが道 Y で落ちる（読みの漏れ） | §5.1 の読み。落ちたらテストは直さずコードを直す。直せなければ止めて契約を直す |
| 1.4.3 の審査が長引く・断られる | 1.4.4 は前倒しで作り、提出だけ待つ。断られたら §8.5 |
| 1.4.3 が審査中の間に、1.4.4 のビルドを TestFlight に上げられない | 【未確認】。上げられなければ、TestFlight と確認ページを 1.4.3 の公開の後にずらす（1 日ほど）。本人に知らせる |
| 古い版の端末で、1.4.4 で書いた字が行を広げてずれて見える | 新機能の文と SUPPORT で両方の端末を 1.4.4 にするよう伝える（K-8）。確かめ表の行 2・15 |
| 店の写真や J-4 の写真が宣言の外で変わる | demo と店の手書きは伸び始める所より上（§6.2・§6.4）。J-4 で「宣言の外の強い差 0」を示す |
| 確認ページの写真の「前」が実物と違う | `r144-alt` で、1.4.4 の木の `FixedRows` だけを替えて撮る（ほかは同じ）。リードが目で、割れていることを確かめる |
| 年末: 12/19〜1/4 は審査が遅れることがある【未確認】 | 12/18 の目安と 12/12 の前ぶれ |
| 作業の木が夜中の掃除で消える | こまめに commit、リードが GitHub に上げる、`worktree repair` |

---

## 11. 決めどころ（既定と理由。番号は 0h-n）

| # | 決めどころ | 既定 | 理由（参照） |
| --- | --- | --- | --- |
| 0h-1 | 版・枝・番号 | **1.4.4**（`project.yml:23`）、ビルド 34 以上。枝 `r144` を `r143` の 994d296 から前倒しで切り、1.4.3 を main にまとめた後に main を入れる。結果は `docs/R1_4_4.md` | 問い 7 の既定。1.5 から後の番号を本人が覚えた形のまま保つ。1.4.3 が 33 を使った。コードは ebf8e8b と同じなので、待たずに作れる |
| 0h-2 | 案 | **A**（手書きでは行を広げない。はみ出しは書いたとおりに描き、下のマスに重ねる） | 問い 1 の既定。本人の「文字がずれます」にいちばんまっすぐ応える【計算: A1 の 3 画の動きが 0】。B は切り口で割れて見え、C は押したときにずれ、どちらも本人の言葉に合わない（調べ役の案 §2） |
| 0h-3 | 作り方 | **道 Y**: 計算の部品はそのまま、画面側の 2 か所（`makePaper`・`SpanSession.monthInput`/`yearInput`）で渡す手書きの深さを替える（1 か所の関数 `FixedRows`） | 凍結の表を 1 行も変えずに済む（§5.1）。KitChecks と互換の確かめが「古い版の見え方」として正しいまま（§3.2）。道 X は凍結のテストの作り直しと新しい例外が要り、KitChecks 146 件と互換の見本のコードが落ちる |
| 0h-4 | 予定で伸びる | 残す | 問い 2 の既定。店の説明（`docs/store/source-ja/description.txt:8`）と利用規約（`docs/TERMS.md:26`）を守る |
| 0h-5 | 今ある手書き | そのまま描く（重なる）。データは変えない | 問い 3 の既定。データを替えると「1.0 の端末の手書きを動かさない・消さない」（`docs/M7_PLAN.md:47`）に反する。投げなわで本人が動かせる |
| 0h-6 | 月のメモ欄 | 今のまま（`.memo` の深さは渡す） | 問い 4 の既定。最初から 6,000 lu 開いていて、下に動く物が無い（§3.2）。外すと 6,000 lu より下の線が紙の外になる |
| 0h-7 | PDF | 月の矩形を、格子の線のメモ欄へのはみ出しまで広げる（形は P） | 問い 5 の既定。画面に見える物が PDF に出ないのは本人に分かりにくい。届かなければ 1.4.3 と同じバイト |
| 0h-8 | 設定 | 付けない | 問い 6 の既定。設定の画面は凍結（§8.5）、10 の言語の文と写真も要る |
| 0h-9 | 時期 | 1.4.3 の公開の後に提出。契約と作る準備は前倒し。12/18 の目安、過ぎたら 1/5 | 問い 7。1 つの版ずつ審査（【推定】）。前倒しの決まり（11/8・11/29） |
| 0h-10 | 本人の「ずれ」の読み | 行が伸びて下の画が下がる場面（§3.1 の 5） | 問い 8 の既定。確かめ表の行 2 で古い版で再現して確かめる |
| 0h-11 | 年の紙 | 31 日の行より下へは広げない | 年の紙の高さは一覧の矩形（K-6）。広げると「枠を広げない」に反する。まれ【推定】 |
| 0h-12 | 書くたびの並べ直し | 残す（凍結の `InkLedger.needsMoreRoom` に触れない） | 形は変わらず絵も作り直さないので、1.4.3 より軽い（§3.3）。止めるには凍結のコードかテストに触れる |
| 0h-13 | 凍結のテスト | 1 字も直さない。例外を作らない | §5.1 の読み（どれも計算の部品を直接呼ぶ） |
| 0h-14 | 1.4.3 のテストの守り | 新しい表 `TESTS_1_4_3`（候補 19。D0 で書き直す 4 ファイルを除く 15 行、W1 で 19 行）と段 | 1.4.2 の `TESTS_1_4_2` と同じ考え。書き直す物は書き直した後に凍結する |
| 0h-15 | 1.4.3 のテストの書き直し | §5.2 の 18 本（4 ファイル）を、名前を挙げて、消さず、行を予定で作り、手書きで変わらない確かめを足し、自分の commit で、リードが 1 行ずつ見る | 手書きで行を高くする手段が無くなる。守りを黙って弱めない（1.4.3 の例外 (d) と同じ形） |
| 0h-16 | 互換 | 相手も fixture も足さない | データのコードに触れない（K-7 の注）。fixture 12・13 が「行より深い線」を古い版で示している（§4.3） |
| 0h-17 | 写真 | はみ出しの見本 `--screenshot-overflow`（既定オフ）と 8 枚・PDF 1、直す前の写真は `r144-alt`。blank-paper の 4 枚が変わる（宣言）。ほかは同じ | 本人に前と後を見せる。引数なしの写真は 1 バイトも変えない |
| 0h-18 | `--screenshot-month-tall` | 作り直さない。注だけ直す | 1.4.4 の通しの run では撮らない（`build.yml:5140-5149`）。後の版で月の並べ方の見本を撮るときに予定で作る |
| 0h-19 | J-4 | 基準 `ja-baseline-ref-1.4.4.txt` = ebf8e8b。D0 は版の字だけ、D1〜D2 は違ってよい所なし | demo の線は伸び始める所より上（§6.2） |
| 0h-20 | 店の写真 | 撮り直さない | 店の手書きは伸び始める所より上（`ScreenshotStoreInk.swift:14-25`） |
| 0h-21 | アプリの文 | 変えない | 手書きで行が伸びることを言う字がアプリに無い（§7.1） |
| 0h-22 | 新機能の文 | 3 つの点（行を広げない・予定では広がる・K-8 の文） | 1.4.3 の形。古い版との違いを知らせる（K-8） |
| 0h-23 | 審査メモ | 「What is new in 1.4.4」の段と日本語の要約だけを入れ替える | 1.4.3 の形 |
| 0h-24 | SUPPORT | 月の横つなぎの FAQ の 2 文、新しい FAQ 1 つ、版が違うときの 1 文、既知の制限の 1 文。利用規約は変えない | 今の字が「書き込みで行がのびる」と言う（`docs/SUPPORT.md:159`） |
| 0h-25 | 設計書 | DESIGN.md §2.2・§3.4 と README を直し、:418 の決めを取り消したことを書く | 本人の言葉で設計の決めが変わった |
| 0h-26 | 試作の TestFlight | 作らない | 小さな版。確認ページの前と後の写真と本物の TestFlight で見る |
| 0h-27 | 古い版の端末 | できれば iPad mini を行 15 まで 1.4.2 か 1.4.3 のまま | 古い版の見え方（行 2）と、本人の「ずれ」の場面の確かめ（問い 8）。1.4.3 と同じ前例（R1_4_3_CONTRACT.md:90） |
| 0h-28 | 確かめ表の形 | 表の頭に版とビルド番号。各行の 1 文目に始まりの形。前の行の終わりが次の行の始まり。Pencil の行と指の行を分ける | 1.4.3 と同じ |
| 0h-29 | 道具の移し | `asc144`（写真の入れ替え無し）・`confirm144`。偽の Connect の試験を通してから使う | 1.4.1 で、道具を移した後に契約が変わり、提出の直前に道具が止まった（`docs/R1_4_1.md:641`） |
| 0h-30 | CI の道 | `r144*` の配線、作る役の枝は速い道、写真の枝に `q-` を付けない、`TESTS_1_4_3` の段 | 1.4.3 の形（R1_4_3_CONTRACT 0g-40） |
| 0h-31 | 変異 | `r144-q-m1` の 7 つ（§5.7）。Kit の変異は無い | 新しいテストが直しを捕まえることを示す |
| 0h-32 | 確かめた commit（V）と確認ページ | D2 の文の commit の後、本人の 8 つの答えを入れた後に通しの run を 1 回。Duo の run はその後。TestFlight は確かめた commit とコードの差が空の commit から | 1.4.3 の形 |
| 0h-33 | 1.4.3 との関係 | 1.4.3 は取り下げない。1.4.4 は 1.4.3 の公開の後に提出 | 1.4.3 は確かめ表が全部 ○ で、公開の言葉もある。混ぜると確かめ表を全部やり直す |
| 0h-34 | 本人が既定と違う形を選んだとき | §8.5 の表（B・C・D と問い 2 は契約を作り直す。問い 4・5 は値と commit の替えで V をやり直す） | 選びの重さで分ける |
| 0h-35 | iPhone | 同じ決まり | レイアウトの入力に端末の種類が入らない（§3.8） |
| 0h-36 | Web 版 | 変えない。SUPPORT の 2 ページだけ公開の日に出す | ほかの Pages は出さない約束。Web 版は手書きを同期しない（`docs/SUPPORT.md:269`） |

---

## 12. 確かめていないこと・出典

### 12.1 確かめていないこと【未確認】

1. 道 Y で、凍結のテストが 1 字も直さずに通ること（§5.1 はコードの読み。この Mac には XCTest が無い。D0・D1 の通しの run で見る）。
2. §5.2 の 18 本が道 Y でちょうど落ち、ほかの 1.4.3 のテストが通ること（コードの読み）。とくに `SpanMonthYearUITests` の年の 20 日の行の線の後の確かめ（§5.5）。
3. 書くたびの「同じ形になるだけの並べ直し」の重さ（§3.3。1.4.3 より軽い見込み）。
4. 年の 31 日の行の下へ深く書いた線が、1.4.4 で見えなくなるか、紙の下の余白に描かれるか（PencilKit の描き方。§3.5）。
5. 本人が見た「ずれ」の場面（問い 8。確かめ表の行 2）。
6. はみ出した字が下のマスの日付・予定と重なったときの読みやすさ（本人の目で。確認ページと確かめ表）。
7. 1.4.3 が審査中・公開待ちの間に、1.4.4 のビルドを TestFlight に上げられること（App Store Connect の決まり）と、1 つのアプリで審査に出せる版が 1 つずつであること。
8. 1.4.3 の V の成果物が消える日（12/6 ごろの見込み。§6.7）。
9. 新しい写真のジョブを足した後の通しの run の時間（§6.1）。
10. mm の目安（§0.1・§0.6）は公称の画素密度（iPad Pro 13・Air 11 は 132 pt/inch、mini は 163 pt/inch）から出した。実物の定規では測っていない。
11. EU の新しい製造物責任指令（2026-12-09 より後）で 1.4.4 にすることがあるか（S0 で 1.4.3 の記録を読み直す）。
12. 年末の審査の遅れ（12/19〜1/4）。
13. 本人の端末の今の版（iPad mini は 1.4.2 と記録にある。1.4.3 の公開で App Store から 1.4.3 になるか）。

### 12.2 出典

**調べ役の案**（2026-11-30 12:40 時点。r143 の計算部品を写して計算しただけで、git の作業の木には何も書いていない）: `nogrow/options-result.txt`（案 A〜D、おすすめ、8 つの問い、版、確かめ表の行、作る側のメモ、根拠の行）、`nogrow/options/sim-output.txt`（A1〜A6）、`nogrow/mechanism/sim-output.txt`（M0〜M4・Y0〜Y2・J1・J2）、`nogrow/compat/kit-base.log`・`kit-nogrow.log`・`kit-nogrow2.log`（道 X を写した木の KitChecks）。

**この契約の書き手がコードで読み直した行**（`r143` 994d296、11/30）: `TegakiKit/Sources/Layout/MonthLayoutEngine.swift:1-200`、`YearLayoutEngine.swift:1-60`・:140-176・:270-380、`PaperGrowth.swift:1-125`、`PaperSpec.swift:1-40`・:85-120・:163・:216、`LayoutEvent.swift:30-100`、`MonthPageLayout.swift:227-229`・:250-265、`SpanLayout.swift:196-199`、`ZoomPolicy.swift:76-84`、`TegakiKit/Sources/InkModel/InkStroke.swift:218-235`、`Sources/TegakiCalendar/Ink/InkLedger.swift:38-135`・:275-305・:440-475・:725-763、`Ink/InkCanvasView.swift:120-130`・:263・:328-333・:920-1160・:2120-2145・:2935-3136・:3600-3625、`Views/CalendarRootScreen.swift:555-566`・:1375-1392・:1975-2040・:2145-2171・:3185-3197、`Span/SpanSession.swift:625-841`、`Span/SpanKinds.swift:10-14`、`Export/PDFPageRenderer.swift:1-135`、`Paper/PaperView.swift:193-197`、`Support/ScreenshotMode.swift:30-50`・:105-112・:885-1000・:1080-1160・:1257-1270、`Support/ScreenshotStoreInk.swift:1-40`、`Sync/InkPageRecord.swift:20-30`、`Persistence/AppSettings.swift:115-125`、`TegakiKit/Sources/KitChecks/CompatSpan143Checks.swift:55-230`、`TegakiKit/Tests/CompatFixtures/CompatFixtures.swift:191-197`、`TegakiKit/Tests/Compat10/LayoutFactsV10.swift:1-30`。テスト: `Tests/TegakiCalendarTests/SpanSessionMonthYearTests.swift`（全部）、`InkCanvasMonthYearTests.swift:490-700`・:996-1170、`PDFMonthYearTests.swift:165-225`・:385-435、`PaperSpanMonthYearTests.swift:205-262`、`ScreenshotModeMonthYearTests.swift`（`monthTall` の所）、`ScreenPathsMonthYearTests.swift:1405-1416`・:1482-1515、`SpanWeightLogTests.swift`（断言の行）、`InkLedgerTests.swift:188-200`・:350-381・:815-840、`InkCanvasViewTests.swift:60-92`・:486-496・:1206-1222、`InkCanvasZoomResetTests.swift:64-68`・:320-328、`InkCanvasWidthCentreTests.swift:33-37`・:214-230、`ScreenshotModeTests.swift:515-550`、`SpanSessionTests.swift:425-470`・:696-722・:1490-1585、`InkCanvasSpanTests.swift:800-835`、`CalendarRootScreenTests.swift:585-601`、`WeekMemoSpanTests.swift:245-280`、`ExportBuilderTests.swift:60-80`・:340-360・:388-420、`Tests/TegakiCalendarUITests/BlankPaperShotsUITests.swift:1-70`、`SpanMonthYearShotsUITests.swift:1-140`、`SpanMonthYearUITests.swift:28-70`。CI: `.github/workflows/build.yml`（`r143` の字の所、:497・:530・:543・:575・:799・:2203・:5140-5149）、`duo.yml:45`、`ja-baseline.yml:128`、`testflight.yml:290-298`。表: `tools/span/*.sha256`・`tools/compat10/DATA_1_1.sha256`・`TegakiKit/Tests/Compat10/FROZEN.sha256`（`wc -l`）。文書: `docs/DESIGN.md:120-176`・:394-425、`docs/M7_PLAN.md:1-60`・:96-119・:511-552、`docs/SUPPORT.md:1-12`・:149-167・:205-218・:259-278、`docs/TERMS.md:26`、`docs/store/source-ja/description.txt:1-12`、`docs/store/ja/whatsnew.txt`、`docs/store/review-note.txt:1-40`、`docs/R1_4_3_CONTRACT.md`（全部）、`docs/R1_4_2_CONTRACT.md:1-140`、`docs/R1_4_3.md:1-160`・:494-592・:749-832。

---

## 13. 記録

- 2026-11-30 **第 1 版**（契約の書き手。リードの指示で、調べ役の案 `nogrow/options-result.txt` と 3 つの写しの計算、R1_4_3_CONTRACT・R1_4_3・R1_4_2_CONTRACT・M7_PLAN・DESIGN を読み、`r143` 994d296 のコードで主な行を読み直して書いた。枝 `r144-w-c`、手元だけ）。
  - **調べ役の案から確かめて書いた事**: 作り方 Y の 2 か所が、アプリで月・年のレイアウトを作る所の全部であること（§3.2 の `grep`）。凍結の表で手書きの伸びに触れるテストは、どれも計算の部品を直接呼ぶこと（§5.1）。span-shots-my・J-4・店・Duo の写真の demo の線が伸び始める所より上にあること（§6.2・§6.4）。
  - **調べ役の案と違えた所・足した所**: (1) 1.4.3 のテストで道 Y で落ちるのは、調べ役の挙げた `SpanSessionMonthYearTests`・`InkCanvasMonthYearTests` の該当行に加えて、`PDFMonthYearTests.swift:165`・`PaperSpanMonthYearTests.swift:212` の 2 本もあり、合わせて 18 本（§5.2）。(2) blank-paper の `-tall-year` の 4 枚が変わる（調べ役の「年が伸びた見本の写真」はこれ）。`--screenshot-month-tall` の写真は 1.4.4 の通しの run では撮らないので、作り直さず注だけ直す（0h-18。調べ役は撮り直しを見込んでいた）。(3) アプリの文は変えない（調べ役の「新しい版の文（10 の言語）」は、店の新機能の文 16 ロケールと読み替えた）。(4) 予定を消して行が縮むと、その行の深い所に書いた字が下に重なる帰結（§3.4・§0.6）を足した。(5) 書くたびの並べ直しは、1 ページの道でも横の道でも絵を作り直さないことをコードで確かめた（§3.3）。(6) 問い 8 の確かめを、古い版の iPad mini で行 2 として再現する形にした。
  - `docs/M7_PLAN.md` の 1.4.4 の行と、DESIGN・README の直しは、リードが S0・D2 で行う（この版では文書を変えていない）。

（結果は `docs/R1_4_4.md` に書く。ここは契約の版の記録だけ。）
