# 1.5 実装契約（指で予定を動かす・第 1 段）

> **第 2 版（2026-12-02）**: 1.4.4 を審査に出している間（12/1 20:37 提出・手動公開）に、本人の言葉「進められるところはどんどん進めていきましょう。」を受けて前倒しで書いた第 1 版に、3 つの目（コードの事実・カレンダーの安全・段取りと本人）の見直しの指摘 55 件を入れた版です。計画の目安（2027 年 4〜5 月）から、年末の前の提出をねらう形に前倒ししました（§0.3・0i-40）。見直しの記録は §13。
>
> **第 3 版の追記（2026-12-02）**: 第 2 版の後にリードが `docs/R1_5.md` に書いた決めを、**§14** にまとめました。前の節の字は記録として残し、書き替えていません。**食い違う所は §14 が優先**です（「リードの決め待ち」と書いた項は除きます）。
>
> **第 4 版の追記（2026-12-04）**: 1.4.5（手書きの同期を速くする版。約束は [R1_4_5_CONTRACT.md](R1_4_5_CONTRACT.md)）を **1.5 の前に**出すことになりました（1.4.5 の契約 0j-25）。1.5 の TestFlight には 1.4.5 の中身を入れます。そのため、1.4.5 の確かめた commit を `r15` に入れました（取り込み 1。1.4.5 の契約 §8.6）。それに合わせた日付・順番・確かめ表の 2 行・V の数を **§15** にまとめました。前の節の字は記録として残し、日付が替わる所には新しい日と §15 の指しを書き足しました。**食い違う所は §15 が優先**です（§14 よりも）。
>
> **本人の方へ**: §0 を読むときは、§14 の次の項の「本人向けの字」も合わせて読んでください。§0 の替わる文の後ろには「（第 3 版の追記 §14 の n を見る）」と書き足しました。
> - §14.1 指が少し動いたときの字（いちばん大きな替わりです）
> - §14.2 新機能の文の 4 つ目の点
> - §14.3 App Store の説明の 1.5 の行
> - §14.12 「取り消す」の訳（日本語のほかの 9 つの言葉）
> - §14.13 韓国語・中国語の月の札（1.5 では替えません）
> - §14.19 もともと 15 分より短い予定のつまみ
> - §14.21 閲覧専用のとき
> - §14.22 読み上げ（VoiceOver）の「前の日へ」「次の日へ」
> - §14.26 消した予定
> - §14.30 店の写真と宣伝文の確認ページ（1.5 の確認ページより前に 1 回）
> - §14.32 確かめ表の替わり（手のひらと指を見分ける数を 32 から 68 に直したため。行 3 の字、表の最後の 3 行 34〜36、× のときに「記録」を送っていただく 1 文）
> - §14.33 確かめ表の行 37（iPad で予定を指で長押しして離したとき、Apple の「すべてを選択」「空白を挿入」のメニューが出ないこと）
> - §15.1 日付（1.4.5 を先に出すので、TestFlight 1.5 は 12/5〜12/6 ごろから。第 4 版）
> - §15.2 間に合わない所を決める日（1 回目は 1.5 の最後の自動の確かめの前の 12/5 朝ごろ、2 回目は 12/8 朝ごろ。第 4 版）
> - §15.4 確かめ表の行 38・39（1.4.5 のくり返し。第 4 版）
>
> **本人が読む所**: すぐ下の §0（まとめ）だけで足ります。§0.4 の 3 つの問いに答えていただけると確定します（答えが無ければ既定で進めます）。§9 の確かめ表は、TestFlight のビルドが届いたときに Claude が番号を書いて改めて渡します（今は開かなくて大丈夫です）。§1 から後は、作る人のための約束です。
>
> **この文書の決まり**: 1.5 の作業はこの文書に従います。元は [M7_PLAN.md](M7_PLAN.md) §2.9（2.9.1〜2.9.10。項目 11「指で予定」の全仕様）・§3・§4.3（1.5 の行と節）・§5 の本人の答え（**P-1 A**・**P-2 A**・**P-3 D**・**P-11 A**、2026-10-31 と 11-07）、1.3 の約束の「1.5 のための口」（[M7C_CONTRACT.md](M7C_CONTRACT.md) §4.3 `SpanLayout.eventTarget`・§4.4 取り消しの組の印、[B_DESIGN.md](B_DESIGN.md) :148・:304・§5.2）、節の形・CI・出し方の前例の [R1_4_4_CONTRACT.md](R1_4_4_CONTRACT.md)・[R1_4_3_CONTRACT.md](R1_4_3_CONTRACT.md)（アプリの文・訳・アクセシビリティ・凍結の作り直し R3・ピン留めの字）、記録の [R1_4_4.md](R1_4_4.md)・[R1_4_3.md](R1_4_3.md)（リードの決め・揺れの読み方・CI の長さ）です。**M7_PLAN §2.9 の行番号は 1.0 の頃のままで古い**ので、この文書の行番号を使います（§1.6）。**食い違う所はこの文書が優先**です。結果と前もっての宣言は `docs/R1_5.md` に書きます（§13 は契約の版の記録だけ）。
>
> **材料と行番号**: 行番号は枝 `r15` の ab07342（`r144` の頭。`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 1.4.4 の確かめた commit b12b648 と 1 バイトも同じ。`git diff b12b648 ab07342 -- Sources TegakiKit Tests tools .github project.yml` が空【事実】）。4 人の調べ役（予定の扱い・入力の取り合い・取り消しと読み上げ・段取り）の地図を、この契約の書き手が 2026-12-02 にコードで読み直した（§12.2）。パスは断りが無ければ `Sources/TegakiCalendar/` からの相対、テストは `Tests/` の下。印: 【事実】はコードか記録で確かめた事、【推定】は事実から考えた事、【未確認】は確かめられなかった事、【計算】は数で出した事。決定の番号は **0i-1〜0i-64**（§11。1.4.4 の 0h-n の続き。0i- は 1.5 が初めて。0i-53〜0i-64 は第 2 版で足した）。

---

## 0. まとめ（本人向け）

### 0.1 1.5 ですること

本人が「いま一番進めたい」とおっしゃった「Apple 純正のカレンダーのように、指で予定を追加・変更・削除する」（項目 11）の第 1 段です。お答えいただいた形（P-2 は A、P-3 は D、P-11 は A）で作ります。

**週と日のページ（時刻のある予定）**
- 予定を**指で長押し**（約 0.5 秒。「指でも書く」がオンのときは約 0.7 秒）すると、予定が浮き上がります（指の横に「10:15〜11:30」のように時刻が大きく出ます。iPhone では小さく震えます。iPad には震える部品が無いので震えません）。
- そのまま**上下に動かすと時刻**が 15 分ずつ、**左右に動かすと日**が変わります。長さはそのままです。指を離すと保存されます（15 分に満たない小さな動きなら、何も変えません）。（第 3 版の追記 §14 の 1 を見る）
- 横につないだページでは、**となりの週・となりの日へも運べます**（つながって読み込まれている前後のページまで。問い 1）。紙の上下・左右の端に指を寄せると、紙が自動で流れます。
- 動かした後は、画面の下に「予定を移動しました」と「**取り消す**」が 10 秒出ます。ツールバーの **↶** でも 1 回戻せます（手書きより後に動かした予定のとき。動かしてから 10 分の間）。
- 長押しして**動かさずに離す**と、「**開く**」「**複製**」「**削除**」のメニューと、予定の上下に丸い**つまみ**が出ます。つまみを動かすと長さが変わります（15 分ごと、最短 15 分）。（第 3 版の追記 §14 の 19 を見る）予定をもう一度指で動かすこともできます（このときは長押しは要りません）。削除は必ず確かめてから消します。
- **空いている時間を長押し**すると（「指でも書く」がオフのとき）、そこに 1 時間の仮の枠が出て、押したまま上下で終わりの時刻を決められます。指を離すと、時刻の入った作成の画面が開きます（保存するまでは作りません）。
- **「指でも書く」がオンのとき**（iPhone の最初の設定）は、空いた所の長押しはふつうに書く操作のままです。長押しして指を離すと、小さな「**ここに予定を作る**」が出て、押したときだけ作成の画面が開きます（押さなければ、書いた点はそのまま残ります。押すと点は消えます。P-3 の D）。

**月・年のページと、週・日の上の終日の欄**
- 予定を長押しすると「開く」「複製」「削除」のメニューが出ます。指で動かすのは、月は次の版（1.5.1）、終日の欄は 1.10 です。

**どのページでも**
- **Apple Pencil は今までどおり書くためだけ**です。Pencil で予定を押しても動きません。Pencil で書いている間と書き終えて約 1.5 秒は、手のひらが予定に触れても予定は持ち上がりません。手のひらの大きな触れ方や、ほかの指が触れているときも持ち上がらないようにしています（手のひらの見分けは確かめ表の結果で直します）。
- **繰り返しの予定**は、指で動かすと「この回だけ」動かします（問い 2）。「以降すべて」を変えるのは今までどおり編集の画面で。
- **変えられない予定**（購読しているカレンダーの予定、ほかの人から招待された予定）は持ち上がらず、「この予定は変更できません」と出ます（iPhone では短く震えます）。メニューは「開く」だけです。**日をまたぐ予定**も指では動かせません（「この予定は、編集画面で変えてください」と出ます。メニューの「開く」「複製」「削除」は使えます）。
- **出席者のいる予定**（ご自分が会議の招待を送った予定）も、指では動かしません。時刻を変えると、出席者の方へ変更の知らせ（メール）が届くことがあるためです。「この予定は、編集画面で変えてください」と出て、メニューは「開く」「複製」です（言っていただければ替えられます。§0.5）。
- **閲覧専用**のときは、予定は動かず、今までどおり購読のご案内が出ます（「開く」は使えます）。（第 3 版の追記 §14 の 21 を見る）
- **VoiceOver**（画面の読み上げ）で、紙の上の予定が読み上げられるようになります（例「10:00から11:00、会議」）。週・日の予定は、読み上げの操作で「15分早く」「15分遅く」「前の日へ」「次の日へ」も選べます（操作の並びは指のメニューと同じ決まり。「削除」は必ず確かめの画面を通します）。（第 3 版の追記 §14 の 22 を見る）

### 0.2 変わらないこと

- **手書き**: 書いた線の保存の形・iCloud の記録・書き出しの形は変えません。今までの手書きは 1 本も変わりません。**予定を動かしても、その上に書いた手書きは元の時刻に残ります**（P-11 の A のとおり、予定と一緒に動くのは 1.5.1 から）。
- **予定**: 保存先はこれまでどおり端末の「カレンダー」です（てがきカレンダーは自分では予定を持ちません）。新しい許可は要りません（今のフルアクセスの許可のまま。許可の説明の文も変えません）。予定の中身を外へ送ることもありません。
- タップで編集画面が開く・ダブルタップで日のページへ・＋予定・予定ツール・投げなわの「予定にする」・編集の画面は、今までどおりです。
- 横につなげる設定、等倍、「‹ 今日 ›」、利き手、ツールバー、ペンの色、メモ欄の紙、月と年の行が手書きで広がらないこと（1.4.4）は、そのままです。
- iOS 17 以上の iPad・iPhone で使えるのも同じです。データは集めません。広告もありません。値段も同じです。
- **見え方が少し変わる所**:
  - 「指でも書く」がオンの iPhone で、予定の上に指を置いて約 0.7 秒じっとしていると、書き始めの点は消え、予定が浮きます（今は点が残り、指を離すと編集画面が開きます）。予定の上に指で書くときは、止まらずに書き始めてください。
  - 消しゴムを選んでいて「指でも書く」がオンのときは、指は消す方を優先し、予定は持ち上がりません（指で消している途中に予定が動かないように）。

### 0.3 版の番号・順番・目安の日

- 版の番号は **1.5** です（前からのお約束どおり。月で動かすのが 1.5.1、写真と文字の札が 1.6）。
- **1.4.4 の公開の後に審査に出します**（1 つのアプリで審査に出せる版は 1 つずつのため【推定】）。**第 4 版: 1.4.4 の次に 1.4.5（同期を速くする版）を出すので、1.5 は 1.4.5 の公開の後に出します（§15.5）。**作る準備は今から前倒しで進めます（1.4.4 と同じコードの上で作れます）。
- 計画では 2027 年 4〜5 月の版でしたが、**年末の前（12/18 めど）の提出をねらいます**。12/18 までに出せなかったときは、これまでと同じく、年末年始（12/19〜1/4）は審査に出さず、1/5 から出します。
- これまでの版よりずっと大きな版です（1.4.3 のおよそ 1.5 倍）。指と Pencil と手のひらの取り合いは、本人の端末でしか確かめられないので、**TestFlight で 1 回直すこと**を日程に入れてあります。

| いつ（目安） | すること | 本人にお願いすること |
| --- | --- | --- |
| 12/2 | この約束と記録の骨組み。自動の確かめの準備。「指でも書く」で長押ししたときに点が残らない作り方の先の試し | このまとめを読む。3 つの問いに答える（答えが無ければ既定） |
| 12/2〜12/5 | 作る（予定を動かす口・長押し・メニュー・つまみ・取り消し・手のひら・読み上げ）とテスト | なし |
| 12/3〜12/6 | 画面の新しい文（10 の言葉）・新機能の文と App Store の説明の書き直し（16 の言葉）・サポートページ（日本語・英語）・審査メモ | なし |
| 12/4〜12/7（第 4 版で足した行。§15.1） | 1.4.5（同期を速くする版）の TestFlight・確かめ表・審査・公開（1.4.5 の約束の §0.3） | 1.4.5 の確かめ表と言葉（1.4.5 の確認ページで） |
| 12/6 朝 → **12/5 朝ごろ。最後の自動の確かめが早まれば、その前**（第 4 版。§15.2） | 間に合っていない所を決める日・1 回目（問い 3。自動の確かめで緑になっていない部分を、最後の自動の確かめの前に外す） | なし（答えがあればそれで） |
| 12/6〜12/7 → **12/4〜12/5 ごろ**（第 4 版。1.4.5 の中身を入れた後。§15.1） | 最後の自動の確かめ | なし |
| 12/7〜12/8 → **12/5〜12/6 ごろ**（第 4 版。1.4.5 の確かめ表の後。§15.1） | TestFlight 1.5（ビルド 35 以上。第 4 版で 36 以上、§15.5）と確認ページ | 確かめ表（§9）、「この内容で入れてよい」 |
| 12/8〜12/10 → **12/6〜12/8 ごろ**（第 4 版。§15.1） | 確かめ表の × を直して、もう一度 TestFlight（要るとき） | × の行だけもう一度 |
| 12/10 → **12/8 朝ごろ**（第 4 版。§15.2） | 間に合わない所を決める日・2 回目（確かめ表で × のまま直りそうにない部分だけ） | 外したときは、新しいビルドで行 1 と触れた行をもう一度、替えた文で「この内容で入れてよい」をもう一度 |
| 1.4.4 が公開され、確かめ表が全部 ○ になった後（第 4 版: **1.4.5 が公開され**、確かめ表が全部 ○ になった後。12/7〜12/9 ごろ。§15.1・§15.5） | 審査に提出（手動公開） | 「1.5 を審査に提出して良い」 |
| 審査が通った後 | 公開 → 本流にまとめる | 「1.5 を公開して良い」「まとめて良い」 |
| 12/12 → **12/10**（第 4 版。§15.3） | TestFlight が渡せていなければ、お知らせします | — |
| 12/18 | 年末の前の最後の提出日の目安（確かな話ではありません） | — |

- 自動の確かめは 1 回に 2 時間ほどかかり、1 日に回せるのは数回です。直しが要れば、日が 1 日ほどずれます。進められる所は前倒しします。
- 問い 3 で一部を 1.5.1 へ回したときの見え方: (1) を回すと、予定は今のページの中だけで動きます。(2) を回すと、iPhone で空いた所を長押ししても「ここに予定を作る」は出ず、ふつうに書くだけです（新しい予定は「＋予定」から）。(3) を回すと、読み上げでは予定の名前を読み、「開く」「削除」だけが選べます。**(4) を回すと、iPhone（「指でも書く」がオン）では予定は指で動かせず、紙の上の予定の長押しのメニューも出ません**（週・日の上の終日の欄のメニューは出ます。iPad と、「指でも書く」をオフにした iPhone では動かせます）。

### 0.4 本人にお願いすること（言葉と操作の一覧。ほかの節はここを指します）

- **3 つの問い**（「全部既定で」の一言でも、「1 は既定、2 は B」のようにでも構いません）。12/6 ごろの最後の自動の確かめ（第 4 版: 12/4〜12/5 ごろ。§15.1）を始める前までにお答えが無ければ、既定で作ります。その後でも替えられます（作り直しと、確かめ表の一部のやり直しになります）。
  1. 横につないだ週・日のページで、予定を**となりの週・となりの日へ指で運べる**ようにしますか。**既定: 運べる**（つながって読み込まれている前後のページまで。端に寄せると紙が流れます）。B: 1 つのページの中だけ（週なら週の端の列で止まり、ほかの週へは編集の画面で）。
  2. 繰り返しの予定を指で動かすときは、**「この回だけ」に限って**よいですか。**既定: 限る**（「以降すべて」をまとめて動かすのは編集の画面で。指で動かしたときに、ほかの回を思わぬ形で変えないため。取り消しも「この回だけ」なら確実にできます）。B: 指で動かした後に「この回だけ」「以降すべて」「キャンセル」を選ぶ（「以降すべて」のときは「取り消す」と ↶ は出ません）。
  3. 年末（12/18）までに一部が間に合わないときは、**その部分を 1.5.1 へ回して、先に 1.5 を出し**ますか。回すかもしれない部分は次の 4 つです: (1) となりの週・日へ運ぶ（ページの中だけになります）、(2) iPhone の「ここに予定を作る」（空いた所の長押しは、ふつうに書くだけになります）、(3) 読み上げで時刻を変える操作（読み上げの「開く」「削除」は残ります）、(4) **iPhone（「指でも書く」がオン）で指で予定を動かす操作そのもの**（長押しした点が残らない作りが間に合わないとき。iPad と、「指でも書く」をオフにした iPhone では動かせます。iPhone では月・年のページの長押しのメニューも出ません）。**既定: 回して先に出す**（決めるのは 2 回: 12/6 の朝に自動の確かめで緑になっていない部分を、12/10 に確かめ表で × のまま直りそうにない部分を（第 4 版: 12/5 の朝ごろと 12/8 の朝ごろ。§15.2）。回した部分は確認ページでお知らせします。手のひら対策・指の点が残らないこと・取り消し・繰り返しと変えられない予定の守りは、回さずに必ず入れます）。B: 全部そろうまで待つ（1/5 からの提出になりえます）。C: 「(4) だけは回さず待つ」（(1)〜(3) は既定どおり回してよい）。
- **確認ページ 1 回（12/7〜12/8 ごろ。第 4 版: 12/5〜12/6 ごろ、1.4.5 の確かめ表の後。§15.1）**: 予定を持ち上げた所・つまみとメニュー・「取り消す」・iPhone の「ここに予定を作る」の写真（iPad と iPhone）、新しい画面の字（10 の言葉）、**今ある字の替え**（ポルトガル語（ブラジル）の設定の脚注と月の案内の札の訳の前と後、韓国語・中国語の横つなぎの月の札の写真の前と後。替えたときだけ）、新機能の文と App Store の説明の書き直し（16 の言葉）、サポートページの変わる所（日本語・英語）、審査メモを 1 つのページで見せます。（第 3 版の追記 §14 の 13・30 を見る）「**この内容で入れてよい**」の言葉をください。12/10（第 4 版: 12/8 ごろ。§15.2）に一部を回したときは、替えた所を見せて、もう一度この言葉をいただきます。
- **TestFlight 1.5 の確かめ表**（§9）。**本人の端末でしか確かめられません**（とくに、Pencil で書きながら・書く前に手のひらが予定に触れても動かないこと、「指でも書く」で長押しした後に点が残らないこと）。試しに使う予定は、カレンダーのアプリで作っていただく**共有していない新しいカレンダー「てがきテスト」**の中に作り、最後にカレンダーごと消していただきます（先の月の週で。お使いの予定と、ご家族と共有のカレンダーは動かしません）。iPhone Duo の行と、お持ちでない物が要る行（招待された予定など）は「—」で構いません。
- **言葉**: 「**この内容で入れてよい**」「**1.5 を審査に提出して良い**」「**1.5 を公開して良い**」「**まとめて良い**」（1.5 を本流にまとめること）。前もってまとめてもらっても構いません。**本人がご自分の端末で確かめていない版は出しません。** 審査で戻されてアプリを直したときは、前にもらった公開の言葉は使いません。
- **年齢区分の新しい問いが App Store Connect に出たときだけ、お聞きします**（答えは本人の言葉でいただきます）。
- 1.4.4 と違い、**古い版の端末を残しておく必要はありません**（予定はカレンダーに保存されるので、古い版の端末にもそのまま届きます。手書きは変わりません）。

### 0.5 本人が決めなくてよいこと

- 作り方、テスト、写真、訳の手順、提出の道具、長押しの時間（0.5 秒・0.7 秒）や手のひらの見分け方の細かい数。どれも既定で決め、理由を §11 に書きました。長押しの時間と手のひらの数は、確かめ表の結果で直します。
- 前にお答えいただいたことは、そのとおりです。もう一度お聞きすることはありません: P-1 は A（1.1 で小さな改善、1.5 で指で予定）、P-2 は A（週・日の時間軸と、全部のページの長押しメニュー。月は 1.5.1、終日の欄は 1.10）、P-3 は D（「指でも書く」がオンのときは「ここに予定を作る」）、P-11 は A（予定の上の手書きは 1.5.1 から一緒に動く）。月の並べ方は ア、iPhone 横の年は上限あり、など 1.4.4 までの答えも同じです。
- **言っていただければ替えられること**（問いにはしません）: 長押しの時間を短く・長く。動かした後も選んだままにする（Apple 純正と同じ。既定は、手のひらで動かないように選びを解く）。「取り消す」の出ている長さ（既定 10 秒）と ↶ で戻せる長さ（既定 10 分）。招待された予定も動かせるようにする（既定は動かさない。主催者の方の予定を変えてしまうため）。出席者のいる予定も動かせるようにする（既定は動かさない。出席者の方へ変更の知らせが届くことがあるため。動かせるようにするときは、保存の前に「出席者に知らせが届きます」と確かめる形にします）。設定に「指で予定を動かす」のオン・オフを足す（既定は足さない。0i-63）。

### 0.6 知っておいてほしいこと

- **予定を動かすと、カレンダーの予定そのものが変わります**（iPhone の「カレンダー」、Google カレンダー、ほかの端末、家族と共有のカレンダーなら家族の端末にも届き、通知が出ることもあります）。間違えたら「取り消す」か ↶ で戻してください。動かす時も「取り消す」の時も、ほかの所（Google カレンダーやほかの端末）でその予定がもう変えられていたときは、上書きしないように何も変えません（そのときは「ほかの所で予定が変わっていたため、変更しませんでした」とお知らせします）。
- 「複製」でできた写しを、編集の画面で保存したり消したりした後は、「取り消す」と ↶ で写しを消すことはしません（書き足した中身を消さないため）。
- 繰り返しの予定を「この回だけ」動かして取り消すと、時刻は元に戻りますが、カレンダーの中ではその回が「1 回だけ変えた回」として残ります（見た目は同じです）。
- 削除は「取り消す」では戻せません（必ず確かめの画面が出ます）。（第 3 版の追記 §14 の 26 を見る）
- **マウスやトラックパッド**（iPad に付けたもの）では、予定は動かせません（指で操作してください）。
- 30 分くらいより短い予定は、iPhone の一覧（いちばん小さくした形）では細いので、持ち上げた間だけ大きく見せます。2 本指で広げると、もっと楽に動かせます。
- 予定を動かした後は、選びが解けます（次に紙をスクロールした指で、予定が動かないように）。
- 震える（振動）のは iPhone だけです（iPad には震える部品がありません）。
- 「指でも書く」をオンにした iPad は iPhone と同じ動きに、オフにした iPhone（と、ふだんの iPhone Duo）は iPad と同じ動きになります（決まるのは端末の種類ではなく、「指でも書く」の設定です）。

---

## 1. 土台・決定・範囲

### 1.1 土台のコード

- 枝 `r15`。**`r144` の頭 ab07342 から切った**（コードは 1.4.4 の確かめた commit b12b648 と同じ【事実】）。1.4.4 を main へ `--no-ff` でまとめた後に、main を `r15` へ `--no-ff` で入れ、`git diff b12b648 <r15 の頭> -- Sources TegakiKit Tests tools .github project.yml` が 1.5 で変えた物だけであることをリードが確かめて記録する（0i-1）。
- **main を入れるのは V の前でも後でもよい**（0h-39 と同じ形）。main が 1.4.4 のまとめだけで動いた（`git diff b12b648 origin/main -- Sources TegakiKit Tests tools .github project.yml` が空）なら、入れた後も `git diff <確かめた commit> HEAD -- …` は空のはずで、**空なら V も確かめ表もやり直さない**。main のコードが b12b648 から変わった（1.4.4 が審査で戻されて直した、など）ときだけ §8.5。
- main を入れるとき docs がぶつかりうる（1.4.4 の公開の commit は SUPPORT の最終更新の行や `docs/M7_PLAN.md` を直す。`r15` の S0 も M7_PLAN §4 の 1.5 の行を直す）。docs のぶつかりはリードが解き、解いた行を `docs/R1_5.md` に記録する。
- 基準のビルドは **b12b648（ビルド 34、1.4.4 の審査に出したビルド）**、基準の通しの run は **46435922519**（b12b648。写真の 3 つのジョブは撮り直しの attempt で読んだ、`docs/R1_4_4.md:442-517`）、同じコードの Duo の run は 46492587976【事実】。1.4.4 が審査で戻されてコードが変わったら、基準を替えて D0 からやり直す（§8.5）。
- 版は `MARKETING_VERSION "1.5"`（今は `project.yml:23` で "1.4.4"【事実】）。配る先は iOS 17.0 のまま（`project.yml:21`）、`TARGETED_DEVICE_FAMILY "1,2"`（`project.yml:22`）も変えない。ビルドの番号は testflight.yml の run 番号（`CURRENT_PROJECT_VERSION="${{ github.run_number }}"`、`testflight.yml:295`）で、1.4.4 が 34 を使ったので **35 以上**。
- この Mac には Xcode もシミュレータも無い（Command Line Tools だけ）。TegakiKit は `swift build` と KitChecks、アプリは `tools/typecheck/typecheck.sh`（`TYPECHECK_DEFINES=DEBUG` で `#if DEBUG` も見る）まで。**iOS の本当のビルド・単体テスト・UI テスト・写真は GitHub Actions の CI だけ**。作る人は commit の前に typecheck を DEBUG あり・なしの 2 回通す。Xcode 27.2（27B52）・XcodeGen 2.46.0 は 1.4.4 と同じで、道具は替えない。
- **1.5 の純粋な計算は TegakiKit に置く**（§2・§5.4）。この Mac の `swift build` と KitChecks で、CI を待たずに確かめられるため（0i-38）。

### 1.2 本人の依頼と決定

**本人の言葉（そのまま。時刻はリードの記録）**:
1. 2026-10-31「このアイディアを付け加えて進めたい」（項目 11「Apple 純正カレンダーのように、タッチ操作で予定を追加・変更・削除」。`docs/M7_PLAN.md:7`）。
2. 2026-10-31 P-1「A」、2026-11-07「全部おすすめで」→ P-2 **A**・P-3 **D**・P-11 **A**（`docs/M7_PLAN.md:679`・:685）。
3. 2026-12-01 の夜（リードへの依頼の元。リードが 23:56 に時計を読む前に届いた。それより細かい時刻はチャットに無い）「進められるところはどんどん進めていきましょう。」
4. 2026-12-02 00:13 ごろ（チャット。原文のまま）「中国の祝日確認しました。」「指で予定を動かす」「指の長押しで予定を作る。」「これらはアップル純正カレンダーの機能なので、てがきカレンダーでも取り入れたいです。」— 1.5 の中身（指で動かす・空いた所の長押しで作る）の本人の確かめ。P-2 A・P-3 D と食い違わない。
5. 2026-12-02 00:2x（チャット。原文のまま）「写真に日、週カレンダーに、下にメモ機能があることを写真で見せるのが良いのでは？書けるところが少ないと、誤解される可能性がありませんか？」— 店の写真の週と日を、23 時の下の自由メモが見える画面に撮り直す（1.5 とは別に、1.4.4 の公開の後に PPO の道で店のページへ。枝 `r15-w-memoshots`。§6.6）。
6. 2026-12-02 00:3x（チャット。原文のまま）「また拡大、縮小出来ることも書いておく方が良いかもしれません。」— 宣伝文（16 ロケール）は 1.4.4 の公開の後に替える（枝 `r15-w-storetext`、`docs/store/PROPOSALS_STORE_1202.md`）。説明は 1.5 の版で書き直す（§7.4.1）。

**この契約での読み方**:
- P-2 A は「週・日の時間軸のドラッグと、全部のページの長押しメニュー（開く・複製・削除）。月のドラッグは 1.5.1、終日の欄のドラッグは 1.10（計画の今の番号）」（`docs/M7_PLAN.md:707`。§5 の本文の「1.9」は第 4 版の注で 1.10 と読む、`docs/M7_PLAN.md:10`）。
- P-3 D は「A（予定の上で 0.7 秒止めたら持ち上げる。空いた所の長押しはふつうに書く）＋ 空いた時間を長押しして離すと「ここに予定を作る」の小さなボタンが出て、押したときだけ作る（書いている途中なら出ない。押さなければ点は残る）」（`docs/M7_PLAN.md:713-717`）。**決まるのは「指でも書く」の設定で、端末の種類ではない**（§3.15。0i-10）。
- P-11 A は「1.5 では手書きは元の時刻に残り、1.5.1 から予定の箱の中の手書きが一緒に動く」（`docs/M7_PLAN.md:774-777`）。1.5 は手書きを動かさない。
- 「どんどん進めて」は、計画の時期（2027 年 4〜5 月、`docs/M7_PLAN.md:530`）を前倒しして、1.4.4 の次に作り始め、年末の前の提出をねらうことと読む（0i-40）。

**前からの決まり（R1_4_4_CONTRACT §1.2 と同じ）**:
- 進め方: 「予定に拘らず進める」（11/13）、「どんどん進めて」（11/20）、進められる物は前倒し（11/8）、「計画に囚われることはありません。／どんどん進めていきましょう。」（11/29 18:54）。途中で許可を取らず、既定で決めて記録し、最後にまとめて報告する。
- 本人の言葉が要るのは、確認ページ・提出・公開・main へまとめる の 4 つと、本人が選ぶこと（§0.4 の 3 つの問い）と、実機の確かめだけ。
- **本人が自分の端末で確かめていない版は出さない**。Duo の行は「—」。
- Web 版は変えない（ほかの Pages は出さない約束）。公開の日に出すのは SUPPORT の 2 ページだけ。
- 本人の端末: iPad Pro 13・iPad Air 11・iPad mini・iPhone（18 Pro Max）。Duo は持っていない。

### 1.3 範囲

| # | 何をする | 決定 | 役 | 段 |
| --- | --- | --- | --- | --- |
| 1 | 版 1.5、CI の枝の配線（`r15*`）、J-4 の基準を b12b648 に、1.4.4 のテストの守りの表 `TESTS_1_4_4`、CI の段の上限の直しと Localized の撮り直しの守り | 0i-1・0i-25・0i-26・0i-28 | C | D0 |
| 2 | 純粋な計算（吸着・動かした先・長さ・持ち上げてよいか・自動スクロールの速さ）を TegakiKit に | 0i-5・0i-50 | K | D1a |
| 3 | 予定を書く新しい口（`move`・`duplicate`）・主催者と出席者の判定・保存の前の読み直しと比べ・写真モードの書ける見本 | 0i-12・0i-14・0i-15・0i-23・0i-24・0i-53・0i-55・0i-56 | E | D1a |
| 4 | キャンバスの長押し・持ち上げ・つまみのドラッグ・自動スクロール・手のひら・描きかけの線・選んでいる間の `.pencilOnly`・窓と並べ直しの待ち（凍結の 1 行目の作り直し R4）。読み上げの型（`EventSpokenItem`）も最初の型の commit に | 0i-3・0i-6・0i-7・0i-8・0i-18・0i-22・0i-49・0i-58・0i-59・0i-64 | Z | D1b |
| 5 | 画面: 浮かせた箱・時刻の札・つまみ・メニュー・「ここに予定を作る」・「取り消す」付きのトースト・↶ の予定の枠・繰り返しの問い・閲覧専用の止め・振動・横つなぎの行き先 | 0i-4・0i-9〜0i-13・0i-16・0i-17・0i-19・0i-20 | S | D1c |
| 6 | 読み上げ（VoiceOver）の要素と操作 | 0i-21 | V | D1v |
| 7 | 新しいテスト（Kit・単体・UI）、写真モードの `--screenshot-drag`、予定の操作の写真 | 0i-24・0i-26 | K・E・Z・S・V・U・C | D1 |
| 8 | 変異（D1m）・Duo の確かめ（D1 の通しの run の後に `r15-duo1` で見込みを読み、V の後に同じコードで `r15-duo2`） | 0i-36 | 各役・C・U | D1m・V |
| 9 | 画面の新しい文 18 キー（10 の言葉）と 1.4.4 から送られた文の 3 件・新機能の文（16 ロケール）・App Store の説明の書き直し（16 ロケール、§7.4.1）・審査メモ・SUPPORT（日英）・文書 | 0i-29〜0i-34・0i-62 | S・V（仮の訳）・A・X・R・W・リード | D2 |
| 10 | 道具の写し（`asc144` を写して `asc15`、`confirm144` を写して `confirm15`。元は 1.4.4 の D5 の記録まで 1 字も変えない） | 0i-37 | リード | T0 |

### 1.4 範囲外（1.5 ではしない）

- **月のページで予定を動かすこと**と、月の空いたマスの長押しで終日の予定を作ること（**1.5.1**。P-2 A）。1.5 の月は長押しのメニューだけ。
- **予定の上の手書きを予定と一緒に動かすこと**（**1.5.1**。P-11 A）。1.5 では手書きは元の時刻に残る。台帳の `moveStrokes` と組の印（`Ink/InkLedger.swift:147-157`・:682-721）は 1.5 では使わない。
- **週・日の上の終日の欄（帯）のドラッグ**（**1.10**。帯を UIKit で作り直す項目 1 と一緒、`docs/M7_PLAN.md:496`）。1.5 の帯は SwiftUI の `.contextMenu` のメニューだけ。
- 年のページでの移動（チップが細いので、メニューだけ。`docs/M7_PLAN.md:405`）。
- 日をまたぐ予定・24 時間を超える予定・終日の予定を時間軸で動かすこと（持ち上げない。編集の画面で）。
- 指の操作での「以降すべて」（問い 2 の既定。編集の画面では今までどおり選べる）。
- 招待された予定（主催者が自分でない）と、出席者のいる予定（主催者が自分でも）を指で動かすこと（0i-12・0i-53。メニューの「削除」も出さない。出席者のいる予定の「複製」は出す（写しに出席者は写さない））。**今の編集の画面で招待された予定の時刻を変えられてしまう穴**（主催者を見ていない、`organizer` は grep で 0 件【事実】）は、1.5 では直さない（1.5.1 へ残す、§11.1）。
- 「コピー → 別の時刻を長押しで貼り付け」（Apple 純正の操作。`docs/M7_PLAN.md:364`）。1.5 の「複製」は同じ時刻に写しを作り、それを動かす形。
- マウス・トラックパッド（`.indirectPointer`）での移動（0i-42）。
- 許可の説明の文（`NSCalendarsFullAccessUsageDescription`、`project.yml:92`）の替え（0i-34。審査メモに 1 文を入れる）。
- 「指で予定を動かす」のオン・オフの設定（0i-63）。
- App Store の宣伝文（プロモーションテキスト）の替え（0i-62。版を待たずに替えられるので、言っていただいたときに）。
- App Store の写真の撮り直し（0i-35）。
- 1.6 から後の物。

### 1.5 1.4.4 から送られたもの

| 残り（元） | 1.5 で | 役 | 確かめ |
| --- | --- | --- | --- |
| 1.4.4 の審査・公開・main へのまとめ・main の CI・日本の App Store の表示（`docs/R1_4_4.md:4-16`） | 1.4.4 の記録で行う。1.5 の D4 の前に、1.4.4 が READY_FOR_SALE で main にまとまっていることを確かめる | リード | 記録 |
| 韓国語・中国語の数字だけの月の札「10」が「10일」「10日」とも読める（0h-37、`docs/R1_4_3.md:832`） | **する（条件つき）**: 札の数字だけの形の後ろに、その言語の月の字（「월」「月」）を付ける（`PageNavigation.title` の月の部分の作り方を使い、新しい文は作らない。R1_4_3_CONTRACT.md:490-494）。**ただし**、凍結の `StickyHeaderMonthYearTests`（`TESTS_1_4_3`）が ko・zh の数字だけの形を断言していたら、例外 (d) は作らず 1.5.1 へ送る（0i-30） | P 役は置かないので S が持つ（`Views/StickyHeaderView.swift`） | D0 で S が `grep` で読み、記録。する場合は ko・zh の横つなぎの月の写真（言語の写真・l10n）が変わると宣言 |
| pt-BR の札の「na … na」（0h-37） | する。訳だけの替え（`tools/l10n/translations/pt-BR.json:1438` の `settings.page.span.footer`、:1574・:1578 の `span.guide.month.*`）。ja は同じなので jaSha1 も同じ | X（訳）・R（逆翻訳） | D2。pt-BR の設定の写真（言語の写真）が変わると宣言 |
| 設定 › ページ の脚注の comment の「（承認の後、日付をここに書く）」（`tools/l10n/source/app-U.json:1839`・`Localizable.xcstrings:20597`。本人の承認は 2026-11-30 07:08、`docs/R1_4_3.md:826`） | する。comment だけの替え（jaSha1 は同じ。訳し直さない） | X | D2（V より前。`tools/`・`Sources` の中なので） |
| CI の通しの長さ（§6.1 の決まり）を数で言い切れない（`docs/R1_4_4.md:516-517`。リードの決め「1.4.5 の契約で写真のジョブの並べ方を見直す」） | 1.5 が受け継ぐ。§6.1 を「D1 の C の設計の宣言、V で測って記録」に書き直し、測り方を決める（0i-26） | C・リード | §6.1 |
| UI tests の「Failed to terminate」・「Timed out while evaluating UI query」の揺れと、リードが字の外で読んだ揺れ（`docs/R1_4_4.md:435-440`・:458・:499） | 揺れの読み方に「同じ形」の定義と実行機の型の一覧を書く。1.5 の新しい指の UI テストには厳しく（0i-27） | リード | §8.1 |
| Localized の写真の段に、span-shots-my にある「シミュレータの止まりの一覧」と「端末の再起動の撮り直し」が無い（`docs/R1_4_4.md:498`） | D0 で足す（0i-26） | C | D0 |
| CRA の見直しと、EU で 2026-12-09 より後に出す版の新しい製造物責任指令（R1_4_3_CONTRACT §1.5、`docs/M7_PLAN.md:544`。データの破損も損害になり、規約で制限できない、`docs/R1_4_3.md:204`） | 1.5 は 12/9 より後に出る見込み。（第 4 版: 提出を 12/7〜12/9 に見たので、公開が 12/9 の前になることもある【推定】。S0 の読み直しで要るとした事は、12/9 より後に出す形のまま守る（安全な側）。§15.1）予定を書き換える機能は「実質的な変更」に当たりうる【推定】ので、S0 でリードが `docs/R1_4_3.md` の該当の節を読み直し、要ることを `docs/R1_5.md` に書く【未確認】 | リード | **D4 の関門**（§8.1）: S0 の読み直しで要るとした事が済んでいる |
| `StoreKitSessionTests.testExpiringMakesItReadOnly` の揺れの見張り（R1_4_3_CONTRACT §1.5） | 同じ形で 2 回続けて落ちたら本当の落ちとして直す。それまで記録だけ | リード | 単体テスト |

### 1.6 M7_PLAN §2.9 との違い（計画を書いた後に変わった事実）

- **キャンバスはページごとでなくなった**: §2.9 は 1.0 の「1 ページ ＝ 1 枚のキャンバス」の前提で、「前の週・次の週へのドラッグはしない（ページごとにキャンバスを作り直すので、ドラッグ中にページをまたげない）」（`docs/M7_PLAN.md:411`）と書いた。1.3 から、横つなぎ（設定 › ページ、既定オン。`Persistence/AppSettings.swift:221-224`、4 種類とも `Span/SpanKinds.swift:12`）では 1 枚のキャンバスに前後のページが入っている。1.3 の約束は「1.5 は行き先を `SpanLayout.eventTarget` で受ける（別のページでもよい形）」（`docs/M7C_CONTRACT.md:731-735`、`docs/B_DESIGN.md:304`、`TegakiKit/Sources/Layout/SpanLayout.swift:131-141`）。**この契約は横つなぎでは運べる形を既定にする**（問い 1、0i-4）。設定オフの 1 ページの道は §2.9.5 のとおりページの中だけ。
- **道が 2 つある**: 横つなぎ（`joinedCanvas`・`joinedTap`、`Views/CalendarRootScreen.swift:3186`・:3401）と、設定オフの 1 ページの道（`handleTap`、:1372・:2235）。両方に作る。
- **手のひらの決まりがもう 1 つある**: 横つなぎの帯の横のパンは、Pencil を離して 0.5 秒（`palmHold`、`Ink/InkCanvasView.swift:2546`、`horizontalPanMayBegin` :2564-2572）。§2.9.4 の 1.5 秒は予定の長押しだけの数として並べて置く（0i-6）。最後に Pencil を離した時刻は横つなぎの状態にしか無い（`bandTouchObserved`、:3533-3536）ので、1 ページの道にも持たせる。
- **24 時の下にメモ欄がある**: 週のメモ（1.3、`WeekPageLayout` の `extra`、`TegakiKit/Sources/Layout/WeekLayoutEngine.swift:69-77`）と日の `extra`。移動先は 0〜24 時に収める（0i-5）。
- **閲覧専用の止め方がずれている**: `GatedAction.deleteEvent` は作ってあるが、どこからも使われていない（シートの削除は `.editEvent`、`Views/CalendarRootScreen.swift:2458`）【事実】。止まり方は同じ（`blocked` は種類で分けず、購読の案内かトースト、:2807-2814）。メニューの削除は `.deleteEvent` で止め、シートは今のまま（0i-19）。
- **計画の行番号を引き直した**（この契約で使う今の行）:

| 計画（1.0 の行） | 今（ab07342） |
| --- | --- |
| `EventKitService.swift:193-217`（update・delete） | `Calendar/EventKitService.swift:206-230` |
| `:238-258`（`apply`） | :251-272 |
| `:276-280`（予定の id） | :287-293 |
| `:196`（`allowsContentModifications`） | :209（update）・:223（delete） |
| `InkCanvasView.swift:640-652`（待ちの条件） | `Ink/InkCanvasView.swift:1035-1038`（`requestApply`）、`isUsingTool` :474 |
| `:1174-1179`（同時認識の delegate） | :1866-1875 |
| `:1116-1150`（指の点の消去） | :1702-1832（`fingerTapped` :1717-1725、`removeDots`） |
| `AllDayBandView.swift:142`（帯のバー） | `Views/AllDayBandView.swift:204-227`（`Button`）、読み上げ :257-259 |
| `EventEditorSheet.swift:175, 218-228`（削除の確かめ） | `Views/EventEditorSheet.swift:236-239`、繰り返しの問い :399-402・:408-418 |
| `CalendarRootScreen.swift:24-40`（`GatedAction`） | `Views/CalendarRootScreen.swift:27-44` |

---

## 2. 構成とファイル所有

1 つのファイルの持ち主は 1 つの役。commit は `git add <ファイル名>` で、持ち主のファイルだけを入れる。役の表は §8.3。**役 L（台帳）・Y（同期）は作らない**: 保存・merge・同期・墓標・台帳（`Ink/InkLedger.swift`、`DATA_1_1` の 2 行目）に触れる直しが要ると分かったら止めて、§4.5 の R4-L の条件に当たるかをリードが決める（当たらなければ契約を直す）。

```
project.yml                                            C  MARKETING_VERSION "1.5"（だけ）
.github/workflows/build.yml                            C  r15 の配線（§6.1）、TESTS_1_4_4 の段、速い道の組の正規表現（:841）、ui-tests の grep（:2284）に
                                                          `event-drag UI:`、fixed-rows-shots に iPad 13 の `EventDragUITests` の段と予定の写真の段、段とジョブの上限、
                                                          Localized の止まりの一覧と再起動の撮り直し、凍結の段の名前（:515）
.github/workflows/ja-baseline.yml                      C  基準のファイルを 1.5 に（FILE=）
.github/workflows/duo.yml                              C  枝 r15-duo*
tools/l10n/ja-baseline-ref-1.5.txt                     C  新しい。b12b64846220f0f90087751c81a0c31201373e9b の 1 行
tools/span/TESTS_1_4_4.sha256                          C  新しい。7 行（§5.3）
tools/compat10/DATA_1_1.sha256                         Z  1 行目だけ。R4 と同じ commit で書き直す（§4.5。1.4.1・1.4.3 の前例どおり、作り直す役が持つ）
TegakiKit/Sources/Layout/EventDrag.swift               K  新しい。吸着・動かした先・長さ・持ち上げてよいか・自動スクロールの速さ・横つなぎの行き先（§2.1）
TegakiKit/Sources/KitChecks/EventDragChecks.swift      K  新しい。KitChecks の表のテスト（§5.4）
TegakiKit/Sources/KitChecks/main.swift                 K  EventDragChecks を呼ぶ 1 行
Sources/TegakiCalendar/Calendar/EventKitService.swift  E  move・duplicate・facts・引き直し（§3.10）。create・update・delete・apply は 1 字も変えない
Sources/TegakiCalendar/Calendar/EventStoreModel.swift  E  move・duplicate・facts・引き直しの口、写真モードの書ける見本へのつなぎ
Sources/TegakiCalendar/Calendar/EventMoveRules.swift   E  新しい。canDrag（§3.9）、書く前の比べ mayWrite・id の一致（§3.10）、取り消しの比べ（§3.11）の純粋な関数、
                                                          EventMoveError（changedElsewhere）
Sources/TegakiCalendar/Calendar/DemoEventBook.swift    E  新しい。写真モードだけの、メモリの中の書ける見本（§5.6。EventKit を呼ばない）
Sources/TegakiCalendar/Support/ScreenshotMode.swift    E  新しい引数 --screenshot-event-writes・--screenshot-drag（既定オフ。§2.1）。引数なしの demo は 1 バイトも変えない。
                                                          `SpanPlan(` はこのファイルに 1 つのまま（ScreenPathsSpanTests が数える）
Sources/TegakiCalendar/Ink/InkCanvasView.swift         Z  R4 の行だけ（§4.5 の表）。凍結の 1 行目
Sources/TegakiCalendar/Ink/EventPress.swift            Z  新しい。長押しの数・pressAllowed・認識器の子のクラス 2 つ・押した指の状態の手伝い（EventPressTracker）・
                                                          EventGesture・描きかけの線の見分け（pressStrokeIds）・自動スクロールの時計、
                                                          **読み上げの型 EventSpokenAction・EventSpokenItem**（V の型だが、キャンバスの引数が使うので Z の最初の
                                                          「型だけ」の commit に置く。0i-64）
Sources/TegakiCalendar/Views/CalendarRootScreen.swift  S  つなぎの行だけ（§2 の「画面の字で守られた所」を守る。新しい引数は 2 つの InkCanvasView( の最後に足す）。
                                                          シートの保存・削除で予定の取り消しの枠を捨てる行（handleSubmit、§3.11）。
                                                          読み上げの 2 つの引数（eventSpoken・makeEventElements）のつなぎも S が書く（V は触れない。§8.3）
Sources/TegakiCalendar/Views/EventDragController.swift S  新しい。予定の操作の状態（浮いた・選んだ・作る）・書く順番・↶ の予定の枠・手書きの数え
Sources/TegakiCalendar/Views/EventDragOverlay.swift    S  新しい。浮かせた箱・時刻の札・元の場所の覆い・つまみ・メニュー・「ここに予定を作る」
                                                          ・写真モードの `events.state` の要素（`--screenshot-event-writes` のときだけ。§5.6）
Sources/TegakiCalendar/Views/EventHaptics.swift        S  新しい。振動（§3.13）
Sources/TegakiCalendar/Views/ToastView.swift           S  「取り消す」のボタン（ToastAction）と 10 秒。今の 3 秒・6 秒・3 行は変えない
Sources/TegakiCalendar/Views/AllDayBandView.swift      S  帯のバーに .contextMenu（開く・複製・削除）。タップ・読み上げの字は変えない
Sources/TegakiCalendar/Views/StickyHeaderView.swift    S  ko・zh の月の札（§1.5。条件つき）
Sources/TegakiCalendar/Span/ScreenPaths.swift          S  横つなぎの「押した所の予定」（tapTarget と同じ答え）と行き先（eventTarget）
Sources/TegakiCalendar/Paper/EventAccessibility.swift  V  新しい。読み上げの要素・名前・操作（§3.14）。型は Z の EventPress.swift のものを使う
tools/l10n/source/app-P.json・translations/*.json      V  6 キー（ja と 9 の言葉の仮の訳。§7.1）。V が先（§8.3）。D2 で X が訳し直す
tools/l10n/source/app-U.json・translations/*.json      S  12 キー（同じ）。V の後に S（同じファイルの translations/*.json に触れるので枝の順番、§8.3）
tools/l10n/source/app-S.json                           S  使い回す今のキー（event.delete・event.cancel・event.deleteConfirm・recurrence.*・event.error.*）の
                                                          `where` に新しいファイルを足す（V が使う分も、V のファイル名で S がまとめて足す。ja・jaSha1 は同じ）
Sources/TegakiCalendar/Resources/Localizable.xcstrings  キーを足す役が build.py で作り直す（V → S の順）。D2 は X
TegakiKit/Tests・Tests/TegakiCalendarTests/（新しい）  各役  §5
Tests/TegakiCalendarUITests/（新しい）                 U  §5.6・§6.5
docs/store/*/whatsnew.txt・review-note.txt・README.md の表の行・PROPOSALS_1_5.md  A（訳は X、逆翻訳は R）
docs/i18n/GLOSSARY.md・translations の訳し直し       X  §7
docs/i18n/REVIEW.md・docs/i18n/back/*                  R  新しい節 22（アプリ）・23（店と Web）と元を見ない逆翻訳
docs/SUPPORT.md・SUPPORT.en.md                         W  §7.6
docs/R1_5.md・docs/M7_PLAN.md・docs/DESIGN.md・README.md  リード  記録・§7.8
```

- **キーを足す役の外れ**（1.4.1・1.4.3 の前例、R1_4_3_CONTRACT.md:956）: 速い道の lint L-2 は 10 の言葉がそろうことを求めるので、V と S は自分のキーの ja と 9 の言葉の**仮の訳**を足し、`Localizable.xcstrings` を作り直す。これは「1 つのファイルの持ち主は 1 つの役」の外れとして記録する。今あるキーを新しいファイルから使うとき（§7.1 の「使い回す」）は、そのキーの `where` に新しいファイルを足す（ja と jaSha1 は同じ。訳し直さない）。`where` は lint も `build.py` の確かめも中身を読まない（`build.py:127` は形だけ）ので、足すのは S が D1c の 1 つの commit でまとめて行い（app-U.json の `event.menu.open` を V が使う分も）、V は `where` に触れない。
- **CalendarRootScreen.swift の外れ**: 読み上げの 2 つの引数のつなぎは V の仕事だが、ファイルの持ち主の S が、V を S の枝に取り込んだ後の commit で書く（§8.3）。
- **アプリの全部のソースを読むテスト**（ファイル名を限らずに `Sources/TegakiCalendar` を全部読む。新しいファイルも数えられる。1.5 は例外 (d) を作らないので、当たると作り直しになる）: `SnapshotScaleTests`（凍結の 20 ファイルの外で `InkSnapshot.render(` は `CalendarRootScreen.swift` に 2 つだけ、`Tests/TegakiCalendarTests/SnapshotScaleTests.swift:20-38`）、`ScreenPathsSpanTests.testEveryJoinedPlanCarriesTheCap`（`SpanPlan(` は `SpanSession.swift` に 2 つ・`ScreenshotMode.swift` に 1 つ、`SpanSession(` は `ScreenPaths.swift` に 1 つ、`ScreenPaths.swift` に `ZoomPolicy.bounds(` は 0、`ScreenPathsSpanTests.swift:1503-1537`）、`WeekMemoSpanTests`（`WeekLayoutInput(` は `CalendarRootScreen.swift` と `SpanSession.swift` の 2 つ、`WeekMemoSpanTests.swift:251-263`）。**新しいファイル（`EventDragController`・`EventDragOverlay`・`DemoEventBook`・`EventAccessibility`・`EventPress` など）では `InkSnapshot.render(`・`SpanPlan(`・`SpanSession(`・`WeekLayoutInput(` の 4 つを呼ばない**（`ScreenPaths.swift`（S）は `ZoomPolicy.bounds(` も呼ばない。`ScreenshotMode.swift`（E）は `SpanPlan(` を増やさない）。浮かせた箱の絵は `InkSnapshot` を使わずに SwiftUI で描く。
- **変えないもの**:
  - TegakiKit の `InkModel`（9 ファイル）・`Layout` の今のファイルの全部（`EventDrag.swift` は新しいファイル。`SpanLayout.eventTarget`・`WeekPageLayout.hit`・`dayAt` は使うだけ）。
  - 凍結の表の全部の行（`tools/compat10/DATA_1_1.sha256` 20 行のうち 2〜20 行目・`TegakiKit/Tests/Compat10/FROZEN.sha256` 11 行・`tools/span/TESTS_1_2_3` 8・`TESTS_1_3` 29・`TESTS_1_4_1` 16・`TESTS_1_4_2` 15・`TESTS_1_4_3` 19・`FIXTURES_1_3` 37・`FIXTURES_1_4_3` 9。合わせて 164 行【事実: wc -l】のうち、R4 で書き直す 1 行だけが変わる）。
  - `EventKitService` の `create`・`update`・`delete`・`apply`（`Calendar/EventKitService.swift:186-272`）、`EventEditorSheet`・`RecurrenceScopeDialog` の動き（編集の画面は 1.4.4 と同じ）。`NSCalendarsFullAccessUsageDescription`（`project.yml:92`）と `Resources/InfoPlist.xcstrings`。`store-shots.yml`。`tools/duo/idiom-allow.txt`。
  - **凍結のテストが読む型の形**: `GatedAction` の 19 の種類（凍結の `CalendarRootScreenTests.swift:77` が数える。種類は増やさない）、`ToastView.duration == 3`・`errorDuration`・`lineLimit == 3`・`ToastMessage(text:)`・`ToastMessage(text:isError:)`（`CalendarRootScreenTests.swift:346-347`、`StageTwoNoticeSpanTests.swift:54-60`）、`EventStoreModel(defaults:screenshot:)`（`EventStoreModelSpanTests.swift:90`・:124・:132）、`ScreenshotMode.Sheet.allCases.count == 11`（新しい画面を `Sheet` の種類にしない、R1_4_3_CONTRACT.md:739）、`probeValue()` の今の鍵（新しい鍵を足すなら最後に足し、今の鍵の字と順は変えない。0i-24 の既定は足さない）。
- **画面の字で守られた所**（ピン留めのテストがソースの字を読む。R1_4_3_CONTRACT §8.6・R1_4_4_CONTRACT §2 の一覧）は、平らにした形で 1 字も変えない。`CalendarRootScreen.swift` を名前で読むテストは 10 ファイル（上の全部のソースを読むテストのほかに。`ColorPanelWiringTests`・`HeaderTitleTests`・`OnePageRevealTests`・`PageHeaderRoomTests`・`PaletteMoveButtonTests`・`PencilPhoneTests`・`ScreenPathsMonthYearTests`・`ScreenPathsSpanTests`・`SpanGuideSeenSpanTests`・`ZoomFitWiringTests`）【事実: grep】。とくに:
  - `guide.close()` はちょうど 3 つ（`SpanGuideSeenSpanTests.swift:268`）、`onPenDown: { guide.close() penDown() }` と `func joinedTap(at point: CGPoint, zoom: CGFloat, smallScreen: Bool) { reviewTask?.cancel() guide.close()` の字（:264-266）。**予定の長押しでは案内のカードを閉じない**（新しい `guide.close()` を足さない。0i-49）。
  - `joinedCanvas` の中の ` revealRect: paths.revealRect(revealRect, for: span), ` と、ファイル全体で ` revealRect: revealRect,` がちょうど 1 つ（`ScreenPathsSpanTests.swift:1994-2001`）。
  - `allowFinger: allowFingerBinding,` 2 つ、`ToolbarView(` 1 つ、`sheetIsUp` の本体、`colorPanel: ColorPanelHook(openSlot: $colorPanelSlot), axis: axis, move: paletteMoveButton )` 1 つ、`makePaper(kind:focus:events:inkBottoms:now:holidays:weekStart:)` の署名、`WeekLayoutInput(` は `CalendarRootScreen.swift` と `SpanSession.swift` の 2 か所だけ、`SpanPlan(` は `SpanSession.swift` に 2 つ・`ScreenshotMode.swift` に 1 つ。
  - **新しい引数は、2 つの `InkCanvasView(` の呼び出し（`CalendarRootScreen.swift:1372`・:3186）の今の引数の後ろに足す**。S は commit の前に上の 10 ファイルのテストが読む字を `grep` で挙げ、変わっていないことを `docs/R1_5.md` に書く。

### 2.1 接点（宣言。新しい引数には既定値を付け、省けば 1.4.4 と同じ動き・同じ答え）

```swift
// TegakiKit/Sources/Layout/EventDrag.swift（役 K、新しい）。形は K が決めて記録してよい。式の約束は §3.4
public enum EventDrag {
    public static let snapMinutes = 15          // 動かす・つまみの吸着（差を 15 分に丸める。0i-54）
    public static let minimumMinutes = 15       // 最短の長さ
    public static let edgeBand: CGFloat = 44    // 自動スクロールの端（pt）
    public enum Liftable: Equatable, Sendable { case yes, allDay, multiDay, zeroLength }
    /// 時間軸で持ち上げてよいか: 終日でない、かつ end > start（長さ 0 は .zeroLength）、かつ 開始の日 == (終了 − 1 秒) の日
    /// （23:00〜24:00 は同じ日）、かつ 長さ ≤ 24 時間。
    public static func liftable(start: Date, end: Date, allDay: Bool, calendar: Calendar) -> Liftable
    /// 縦の差を分に直した `deltaMinutes` を 15 分に丸めた差 `snapped`（round15）。`snapped == 0` かつ `day` が元の日なら nil（動いていない。書かない）。
    /// そうでなければ、開始 = `day` の壁時計の (元の開始の分 + snapped)（元の分の端数は保つ: 10:07 を 15 分下げると 10:22）、長さは元の秒数のまま。
    /// 0:00 ≤ 開始、終了 ≤ その日の 24:00 に収める（はみ出す分は開始を前へ）。夏時間の日も壁時計で
    /// （`EventRange.date(_:minute:calendar:)`、`TegakiKit/Sources/Layout/EventRange.swift:41`。internal で同じ Layout の中から使える）。
    public static func moved(start: Date, end: Date, toDay day: DayKey, deltaMinutes: Double, calendar: Calendar) -> (start: Date, end: Date)?
    public enum Edge: Equatable, Sendable { case start, end }
    /// つまみ: 動かす端に round15(deltaMinutes) を足す（0 なら nil。書かない）。最短 15 分、0:00〜24:00、反対の端は動かさない。
    public static func resized(start: Date, end: Date, edge: Edge, deltaMinutes: Double, calendar: Calendar) -> (start: Date, end: Date)?
    /// 空いた所の長押しの仮の枠（§3.6）: 開始 = 押した分を 15 分に切り下げ、終了 = 指の今の分を 15 分に丸めた時刻（最短 15 分、24:00 まで。
    /// 指が開始より上なら開始と終了を入れ替える）。指を動かす前は 開始 ＋ 60 分。
    public static func draft(day: DayKey, pressMinute: Double, fingerMinute: Double?, calendar: Calendar) -> (start: Date, end: Date)
    /// 時間軸のページの点の日と分（週: x の列。紙の左右の外は端の列に。日: そのページの日。y はその種類の 1 時間の高さで、0〜1440 に収める）。
    public static func day(in layout: any PageLayout, atX x: CGFloat) -> DayKey?
    public static func minute(in layout: any PageLayout, atY y: CGFloat) -> Double?
    /// 横つなぎの行き先: `span.eventTarget(at:)` のページと、そのページの日と分。窓の外の点は窓の端のページに留める（`slot(atX:)` の形）。
    public static func target(in span: SpanLayout, at point: CGPoint) -> (pageId: String, day: DayKey, minute: Double)?
    /// 端から `distance` pt の指の速さ（pt/秒）: 44 以上で 0、端で最大。
    public static func autoScrollSpeed(distanceToEdge distance: CGFloat) -> CGFloat
}

// Calendar/EventKitService.swift（役 E。今の create・update・delete・apply は変えない）
struct EventFacts: Equatable {          // 持ち上げる前と保存の前に読む（EventMoveRules.swift に置いてよい）
    var layoutId: String; var calendarItemIdentifier: String
    var occurrence: Date?               // occurrenceDate（繰り返しの回のとき。繰り返しでなければ nil）
    var start: Date; var end: Date; var allDay: Bool
    var writable: Bool                  // calendar.allowsContentModifications
    var organizerIsSomeoneElse: Bool    // organizer != nil && !organizer.isCurrentUser
    var hasAttendees: Bool              // attendees が空でない（0i-53）
    var recurring: Bool                 // hasRecurrenceRules || isDetached（今の isRecurring と同じ）
    var title: String; var location: String?; var notes: String?; var url: URL?; var calendarId: String  // 複製の取り消しの比べ（§3.11）
}
func facts(eventId: String) -> EventFacts?
/// 指の操作の保存（§3.10）。**いつも `.thisEvent`**（span の引数は無い。問い 2 の既定。0i-56）。`fetched` のオブジェクトは使わず、
/// ストアから新しく読んだオブジェクトに書く（id がちょうど同じ物が 1 つのときだけ）。refresh() の後、`EventMoveRules.mayWrite` で
/// 持ち上げた時の `expected` と比べ、違えば書かずに `EventMoveError.changedElsewhere`。startDate と endDate だけを書き、保存は 1 回。
/// 失敗したら rollback() して投げる。返すのは書いた後の id（§3.10 の 7）。
func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String
// 問い 2 で B のときだけ: func moveFollowing(eventId:expected:start:end:) throws -> String（`.futureEvents`、取り消しの枠を作らない）
static func setTimes(_ event: EKEvent, start: Date, end: Date)           // テストの口（保存しない EKEvent に当てる）
/// 同じカレンダー・同じ時刻に写しを作る（題名・場所・メモ・URL・通知（EKAlarm は写しを作って付ける）・終日・時間帯。出席者・主催者・繰り返しは写さない）。
func duplicate(eventId: String) throws -> (id: String, written: EventFacts)
static func copyFields(from source: EKEvent, to copy: EKEvent)           // テストの口
/// 引き直し: `calendarItemIdentifier` のカレンダーの [near − 1 日, near + 1 日] を読み、layout id が `id` と**ちょうど同じ物**を返す（0 件・2 件以上は nil）。
func find(id: String, near: Date) -> EventFacts?

// Calendar/EventMoveRules.swift（役 E、新しい）
enum EventMoveRules {
    enum Refusal: Equatable { case readOnlyCalendar, invited, hasAttendees, allDay, multiDay, zeroLength, notFound }
    static func canDrag(_ facts: EventFacts, calendar: Calendar) -> Refusal?   // nil = 動かせる
    static func menu(for refusal: Refusal?, readOnly: Bool) -> [EventMenuItem] // 指のメニュー・読み上げ・帯の .contextMenu が同じ答えを使う（§3.5）
    /// 書く前の比べ: 今の値が持ち上げた時の値と同じか（calendarItemIdentifier、occurrence（繰り返しのとき）、開始・終了を秒で）。
    static func mayWrite(current: EventFacts?, expected: EventFacts) -> Bool
    /// 取り消しの比べ: 移動・長さは今の開始・終了が「自分が書いた値」と同じとき。複製は、加えて題名・場所・メモ・URL・カレンダー・終日も同じとき。
    static func mayRestore(current: EventFacts?, written: EventFacts, kind: UndoKind) -> Bool
    /// 新しく読んだ候補から、layout id がちょうど同じ物を 1 つ選ぶ（0 件・2 件以上は nil。0i-55）。
    static func exactMatch(_ candidates: [EventFacts], id: String) -> EventFacts?
}
enum EventMoveError: Error, Equatable { case changedElsewhere }   // トースト toast.event.changedElsewhere（§7.1）
enum EventMenuItem: Equatable { case open, duplicate, delete }

// Calendar/EventStoreModel.swift（役 E）: 書いた後は今の create と同じく reload()。写真モードは
// `--screenshot-event-writes` のときだけ DemoEventBook に書き、**写真モードの 2 つの読み**（reload() の :134-139 と
// events(from:to:allDayOnly:) の :170-175。横つなぎの窓は後の方を読む）とも DemoEventBook から読む（無ければ今と同じく何もしない）。EventKit は呼ばない。
func facts(eventId: String) -> EventFacts?
func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String
func duplicate(eventId: String) throws -> (id: String, written: EventFacts)
func find(id: String, near: Date) -> EventFacts?
// delete(eventId:span:) は今の口をそのまま使う

// Support/ScreenshotMode.swift（役 E）。Config に既定値つきで足す（今までの引数の Config は同じ値）
var eventWrites: Bool = false   // --screenshot-event-writes: 見本の予定を DemoEventBook で動かせる（UI テストだけが渡す）
var drag: DragShot? = nil       // --screenshot-drag lifted|selected|undo|create|create-here|day-lifted|month-menu（写真。§6.5。selected はつまみとメニュー）

// Ink/EventPress.swift（役 Z、新しい）。最初の「型だけ」の commit で、下の型と EventSpokenAction・EventSpokenItem を出す（0i-64）
enum EventPress {
    static let duration: TimeInterval = 0.5            // 「指でも書く」オフ
    static let durationWithFinger: TimeInterval = 0.7  // オン
    static let allowableMovement: CGFloat = 10         // pt
    static let palmHold: TimeInterval = 1.5            // Pencil を離してから（帯の横のパンの 0.5 秒とは別の数）
    static let palmRadius: CGFloat = 32                // majorRadius（pt）がこれより大きい触れ方は受けない（仮の数。§3.3）（§14.32 で 68 pt）
    /// otherTouches = その触れ方の `event.allTouches` のうち、この触れ方を除いた `.direct` と `.pencil` の数（順番に頼らない。§3.3）。
    static func pressAllowed(touchRadius: CGFloat, pencilsDown: Int, otherTouches: Int, lastPencilUp: Date?, now: Date) -> Bool
    /// 長押しの指の線（§3.6・§3.7 の (b)）: 指が触れた時刻から ±0.1 秒に作られ、最初の点が触れた点から 10 pt（画面）以内の 1 本だけ。（§14.34 で触れた時刻の 0.1 秒前から 0.5 秒後）
    /// その長押しの間に Pencil が 1 度でも紙に触れていたら空（Pencil の線を外さない・消さない）。
    static func pressStrokeIds(_ candidates: [PressStrokeCandidate], touchDownAt: Date, touchDownPoint: CGPoint, zoom: CGFloat,
                               pencilTouched: Bool) -> [String]
}
struct PressStrokeCandidate: Equatable { var id: String; var createdAt: Date; var firstPoint: CGPoint }   // PKStroke の path.creationDate と最初の点（画面）
final class EventPressRecognizer: UILongPressGestureRecognizer {}     // touchesBegan で pressAllowed、touchesMoved で majorRadius（§3.3）（§14.32 で 68 pt）
final class EventSelectionPanRecognizer: UIPanGestureRecognizer {}    // 同じ手のひらの守り（§3.2・§3.3）
struct EventPressTracker {}   // 押した指の状態（触れた時刻・点・Pencil が触れたか）と、1 つの began にちょうど 1 つの ended か cancelled（純粋。表でテスト）
struct EventHit: Equatable { var eventId: String; var paperRect: CGRect; var kind: Kind; enum Kind { case timedBox, monthItem, yearChip } }
enum EventPressMode: Equatable {    // 画面が決めてキャンバスへ（§3.2 の止める条件は画面が見る。シートが開いている間は .off。両方の道）
    case off
    case on(duration: TimeInterval, edgeInsets: UIEdgeInsets)   // edgeInsets: 自動スクロールの端から除く、隠れた所（pt）
}
struct EventOverlayGeometry: Equatable {   // 紙 → 画面の写し（そのときの倍率と、紙の原点の画面の位置）と、元の箱の画面の矩形
    var zoom: CGFloat; var paperOrigin: CGPoint; var originalRect: CGRect?
}
enum EventGesture: Equatable {      // キャンバスから画面へ。キャンバスは EventKit を知らない
    case pressBegan(EventHit?, paper: CGPoint, screen: CGPoint, zoom: CGFloat)   // nil = 空いた所
    case moved(paper: CGPoint, screen: CGPoint)                                  // 指の動きと、自動スクロールの 1 こま
    case ended(paper: CGPoint, screen: CGPoint, moved: Bool)
    case pressStrokes([String])     // 空いた所の長押しを動かさずに離した後、その指の線が台帳に入った時に 1 回（§3.6。来ないこともある）
    case handle(EventDrag.Edge, phase: Phase, paper: CGPoint, screen: CGPoint)   // 選んだ予定のつまみ
    case selectedDrag(phase: Phase, paper: CGPoint, screen: CGPoint)             // 選んだ予定を長押し無しで動かす
    case cancelled(Cancel)          // .secondFinger・.pencil・.palm・.scroll・.inactive・.sheet・.tool・.window
    case overlay(EventOverlayGeometry)  // 選んだ・浮いた元の箱の画面の矩形（スクロールと倍率のたびに。投げなわの viewRect と同じ形）
    case paperApplied               // holdForEvent が偽に戻った後、待っていた紙を当てた（次の turn に。§3.10・§3.12）
    case palmRefused                // 手のひらと見て受けなかった（振動もしない。記録だけ）
    enum Phase: Equatable { case began, changed, ended, cancelled }
    enum Cancel: Equatable { case secondFinger, pencil, palm, scroll, inactive, sheet, tool, window }
}
enum EventSpokenAction: String, CaseIterable { case open, earlier, later, previousDay, nextDay, delete }   // 置き場所はここ（0i-64）
struct EventSpokenItem: Equatable { var eventId: String; var paperRect: CGRect; var label: String; var actions: [EventSpokenAction] }

// Ink/InkCanvasView.swift（役 Z。凍結の 1 行目。R4 の行だけ）。InkCanvasView に足す引数（どれも既定値つき。
// 今の最後の引数 `onZoomFitChange`（:260）の後に宣言する。memberwise init なので呼び出しの順も最後）:
var eventAt: (CGPoint, CGFloat) -> EventHit? = { _, _ in nil }   // 紙の点（横つなぎは窓の lu）と倍率 → その下の予定（タップと同じ答え）
var eventPressMode: EventPressMode = .off       // .off・.on(duration:) を画面が決める（§3.2 の止める条件）
var onEventGesture: (EventGesture) -> Void = { _ in }
var eventSelection: CGRect? = nil               // 選んだ予定の紙の矩形（つまみと、長押し無しのドラッグの当たり）
var holdForEvent: Bool = false                  // 浮いている・つまみか長押し無しのドラッグの最中・問いの間・保存の途中だけ（選んでいるだけの間は偽。0i-58）
var eventSpoken: [EventSpokenItem] = []         // 読み上げの要素の元（写真モードでは画面が空で渡す。0i-24）
var makeEventElements: ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement] = { _, _, _ in [] }
                                                // 要素を作る閉包（画面が `EventAccessibility.elements` と操作の口をつないで渡す。キャンバスは V の関数名を呼ばない）

// Views/ToastView.swift（役 S）
struct ToastAction: Equatable { var title: String; var id: UUID = UUID() }
//   ToastMessage に `var action: ToastAction? = nil`（既定 nil。今の init はそのまま）
//   ToastView に `static let actionDuration: TimeInterval = 10`。action があるときだけ、ボタンを別の読み上げの要素にする
//   （今の .accessibilityElement(children: .combine) は action が無いときのまま）

// Paper/EventAccessibility.swift（役 V、新しい）。型は EventPress.swift のもの
enum EventAccessibility {
    static func label(title: String, start: Date, end: Date, allDay: Bool, language: UILanguage) -> String   // 「10:00から11:00、会議」
    /// 操作の並びは `EventMoveRules.menu(for:readOnly:)` と同じ決まりから作る（動かせる時刻の予定は 6 つ、招待・書けないカレンダーは「開く」だけ、など。§3.14）
    static func items(for layout: any PageLayout, events: [LayoutEvent], refusal: (String) -> EventMoveRules.Refusal?) -> [EventSpokenItem]
    static func items(for span: SpanLayout, events: [String: [LayoutEvent]], refusal: (String) -> EventMoveRules.Refusal?) -> [EventSpokenItem]
    static func elements(_ items: [EventSpokenItem], zoom: CGFloat, container: UIView,
                         perform: @escaping (String, EventSpokenAction) -> Bool) -> [UIAccessibilityElement]
}
```

- **キャンバスは EventKit を知らない**: 予定の id と紙の矩形と指の動きを画面に知らせるだけ。書く・確かめる・取り消すは画面（`EventDragController`）とモデル（`EventStoreModel`）。
- **1 つの `pressBegan` に、ちょうど 1 つの `ended` か `cancelled`**。`selectedDrag` と `handle` も `began` に `ended` か `cancelled` が 1 つ（`EventPressTracker` の表のテストで数える、§5.5）。キャンバスが消える時（`dismantleUIView` → `detach()`）に押した指の操作が残っていれば、`.cancelled(.window)` を次の turn に送る（R4-14）。画面は、紙の外のボタン（「‹ 今日 ›」・◀ ▶・等倍・見出し・ツールバー・シート・設定・種類の替え）で自分から操作を取り消し（§3.12）、その後に届いた `.cancelled` は捨てる。
- **記録**（`probeNote` → `InkTrace`。TestFlight と審査のビルドの「記録」シートに出る。`Ink/InkTrace.swift:7-10` と審査メモの約束は「日付・id・個人の情報を含まない」）: 1.5 の記録は短い印だけ（例 `EP`（持ち上げ）・`EPx`（取り消し）・`EM`（離した）・`EPp`（手のひら））。**予定の id・題名・時刻・分・日付は書かない**。見直しの目が `grep -n 'probeNote(' ` で新しい行を確かめる。

---

## 3. しくみ

### 3.1 今のしくみ（1.4.4 まで）【事実】

1. **予定の読み込み**: `EventKitService.events(from:to:calendars:allDayOnly:keepingEarlier:)`（`Calendar/EventKitService.swift:138-173`）が表示中のカレンダーで読み、`LayoutEvent` に変える（:296-321）。断った招待は出さない（:338-344）。予定の id は `calendarItemIdentifier@occurrenceDate`（無ければ startDate、:287-293）。読んだ `EKEvent` はメモリの `fetched`（:34）に置き、1 ページの読みでは置き換え、窓の読みでは足す（:163-167）。ディスクには置かない。
2. **読み直し**: `.EKEventStoreChanged` を 1 秒まとめて `reload()`（`Calendar/EventStoreModel.swift:85-90`）。自分の書き込みの後は通知を待たずにすぐ `reload()`（:237-253）なので、読み直しは 2 回になる。画面は `.onChange(of: model.events) { relayout() }`（`Views/CalendarRootScreen.swift:878`）と `.onChange(of: model.revision) { paths.eventsChanged(…) }`（:3512 → `Span/ScreenPaths.swift:1022` → `SpanSession.reloadEvents`、`Span/SpanSession.swift:622`）で受ける。**写真モードでは書き込みが何もしない**（`EventStoreModel.swift:238`・:244・:250）。
3. **並べ方**: 週・日の時間軸は `TimedEventEngine.layout`（`TegakiKit/Sources/Layout/TimedEventEngine.swift:69-114`）。1 時間の高さは週 80 lu・日 100 lu（`TegakiKit/Sources/Layout/PaperSpec.swift:53`・:71）。箱の見た目は最短 15 分で、日ごとに切る（`TimedEventEngine.swift:44-61`）。箱の分（`TimedEventBox.startMinute`/`endMinute`）は見た目で、本当の開始・終了とは違いうる（`PageLayout.swift:69-89`）。箱は紙の中に CoreGraphics で描く（`Paper/WeekPaper.swift:71`、`Paper/DayPaper.swift:89`）。**予定ごとの view は無い**。当たりは `WeekPageLayout.hit`（`WeekLayoutEngine.swift:140-146`）・`dayAt`（:153-157）、`DayPageLayout.hit`（`DayLayoutEngine.swift:116-122`）。週・日の終日の帯は紙の外の SwiftUI で、バーは `Button`（`Views/AllDayBandView.swift:211-227`）。月はバーとチップ（`MonthPageLayout.swift:146-153`）、年はチップ（`YearLayoutEngine.swift:179-183`）。
4. **書く口は 3 つだけ**: `create`（`EventKitService.swift:186-202`、`.thisEvent`・`commit: true`）、`update`（:206-217）、`delete`（:220-230）。3 つとも主スレッドで同期して保存する。`update` は `apply`（:251-272）を通し、題名を trim・場所が空なら nil・メモの末尾の空白を削る・`isAllDay` を書き直す。**時刻だけを変えたくても、ほかの欄を書き直してしまう**（M7_PLAN の「`move` は `apply` を通さない」が要るわけ）。書けるかは `allowsContentModifications`（:209・:223）だけで、**主催者は見ていない**（`organizer` は grep で 0 件）。
5. **画面の入口**: タップ（1 ページの道 `handleTap` :2235-2247、横つなぎ `joinedTap` :3401-3413）→ `tapTarget`（:2217-2221、`DateTap`）→ バー・チップ・箱は `openEdit`（:2398-2422）、「+n件」・日付は日のページ。週・月・年のタップはダブルタップの失敗を約 0.3 秒待つ（`Ink/InkCanvasView.swift:718`）。保存と削除は `handleSubmit`（:2428-2467）で、繰り返しの予定で span が無いときは `.thisEvent`、成功するとトースト、失敗はシートの下に赤字（`Views/EventEditorSheet.swift:420-432`）。繰り返しの問い（`Views/RecurrenceScopeDialog.swift:11-24`）はシートの中で聞く。
6. **キャンバスの認識器**（`Ink/InkCanvasView.swift`）: 指のタップ `tapRecognizer`（`.direct` だけ、:396-401）・ダブルタップ（:409）・閲覧専用の Pencil の `blockedInputRecognizer`（:447-455）・PencilKit の描画（`drawingPolicy` は作るとき :708 と、SwiftUI の更新のたびに :954-957 で `allowFinger ? .anyInput : .pencilOnly`）・スクロールとピンチ・重ね描きの道具の `fingerRecognizer`・`pencilOverlayRecognizer`・触れ方を数える `touchObserver`（`pencilsDown`・`fingersDown`、:1984-2016）・横つなぎの `InkBandPanGate`。同時に動いてよい組は `touchObserver`・`pencilOverlayRecognizer`・`blockedInputRecognizer` とすべて、タップとダブルタップは描画とだけ（:1866-1875）。凍結のテスト `testFingerTapGraphOnAnIPhoneYearPage`（`Tests/TegakiCalendarTests/InkCanvasViewTests.swift:731`、TESTS_1_2_3）は canvas の子のビューの認識器とタップの関係を固定している（:741）。**予定への長押しはどこにも無い**。アプリ全体の長押しは、閲覧専用の Pencil・ツールバーの色の丸（`Views/ToolbarView.swift:799`）・ドックの `.contextMenu`（`Views/ToolbarDock.swift:37`）・設定 › 情報 の「バージョン」の行（TestFlight と審査のビルドで「記録」を開く、`Views/SettingsScreen.swift:747`）だけ。
7. **今、予定の箱を指で長押しすると**: 「指でも書く」オフ（iPad の既定、`Support/PencilPhone.swift:73`）では見た目も振動も無く、動かさずに離すと単タップになれば編集の画面が開く【推定: UIKit のタップの長さの上限は公開されていない】。オン（iPhone の既定）では、指が触れた瞬間に PencilKit が線を書き始め（`onPenDown` でツールバーが畳まれ、横つなぎでは案内が閉じる、:1884・`CalendarRootScreen.swift:3238`）、離すとその点が台帳に入る。予定を開くタップでは点は消さない（`tapLeavesPage` が偽、`InkCanvasView.swift:1717-1725`）。
8. **窓のずらしと並べ直しの待ち**: `requestApply`（:1035-1038）は `isUsingTool`・`isSettling` の間は待つ。横つなぎの窓は `isAtRest`（:3344-3352。`isBandMoving` :3336-3339 を含む）のときだけずらす。
9. **手のひら**: 横つなぎの帯の横のパンは、Pencil が触れている間と離して 0.5 秒は始めない（`palmHold` :2546、`horizontalPanMayBegin` :2564-2572）。最後に Pencil を離した時刻は横つなぎの状態にだけある（`bandTouchObserved` :3533-3536）。`majorRadius` を読む所は無い（grep 0 件）。振動の API もアプリに無い。
10. **↶**: ツールバーと丸ボタンの ↶ は `undo()`（`CalendarRootScreen.swift:1270-1273`）→ `undoTrigger` → キャンバスの台帳の `undo()`（`Ink/InkLedger.swift:471-478`）。台帳の履歴は手書きの操作（`InkOp`）だけで、メモリの中だけ（200 歩まで）。ボタンが押せるかは `canUndo && !readOnly`（`CalendarRootScreen.swift:816`・:1243）。画面には「本人の手書きの操作」の知らせが 2 つある: 1 ページの道の `pageBinding` の書き手（:1565-1573。「書く・消す・↶ ↷・投げなわの移動と削除だけがここに来る」と注）と、横つなぎの `paths.onOwnInk`（:1608-1612）。
11. **トースト**: 字だけで、押せる物が無い（`Views/ToastView.swift:4-11`）。長さは 3 秒・6 秒（:18-19）。読み上げはひとまとめ（:44）。新しいトーストが来ると古いものは消える。
12. **読み上げ**: 紙の上の予定には要素が無い（キャンバスの入れ物が要素になるのは UI テストの probe のときだけ、`InkCanvasView.swift:748-754`）。帯のバーの読み上げは「題名（予定を編集）」（`AllDayBandView.swift:257-259`）。

### 3.2 入口: 指の長押し（R4。0i-3・0i-49・0i-59）

- **認識器**: `Coordinator` に `eventPressRecognizer`（`EventPressRecognizer`、`UILongPressGestureRecognizer` の子のクラス。`allowedTouchTypes = [.direct]`、指 1 本、`allowableMovement` 10 pt、`minimumPressDuration` は「指でも書く」オフで 0.5 秒・オンで 0.7 秒）を足し、`canvas` に付ける（`tapRecognizer` と同じ。`location(in: canvas)` は紙の座標 × 倍率、:1702）。子のクラスと型と数と純粋な判定は `Ink/EventPress.swift`（凍結の外）、凍結の 1 行目には付ける行・delegate の行・状態の行だけ（§4.5）。
- **押した所の予定**: 画面が渡す `eventAt(point, zoom)`。中身はタップと同じ答え（1 ページの道は `Self.tapTarget`、横つなぎは `ScreenPaths.tapTarget`。`.allDayBar(id)`・`.timedChip(id)`・`.timedBox(id)` なら予定、それ以外は nil）。iPhone の 44 pt の的（`DateTap`）も同じ。
- **有効・無効**（`syncRecognizers()`、:860-903 に足す。画面は `eventPressMode` で渡す）: 次のときは無効 — 投げなわ・予定ツール（`tool.isOverlayTool`）、投げなわの選びがある、シート・設定・繰り返しの問い・アカウントの問いが開いている、**消しゴムで「指でも書く」がオン**（指が消す方を優先。§0.2）。**シートの止めは画面が `eventPressMode = .off` で渡す**（1 ページの道の `InkCanvasView(` は `isSheetOpen` を渡していない、`CalendarRootScreen.swift:1372-1441`。横つなぎだけが渡す、:3249-3250。どちらの道でも `sheetIsUp` などから画面が決める）。閲覧専用のときは有効（メニューの「開く」は使える。動かす・作るは止める、§3.9）。
- **同時に動く組**（delegate :1845-1875 に足す。0i-59）: 長押しは、`canvas.drawingGestureRecognizer` と、**canvas の子のビューにある指を取る認識器のすべて**（PencilKit の描画の 2 本目・クリックの表示 ×2・副クリック。クリックの表示の 1 つは自分の側で同時を「いいえ」と答える、`docs/R1_0_1.md:118-128`。どちらか一方が「はい」なら同時になる）と同時に動ける、と長押しの側で答える。**canvas 本体の `panGestureRecognizer`・`pinchGestureRecognizer` とは同時にしない**（スクロールとは取り合う）。`touchObserver`・`pencilOverlayRecognizer`・`blockedInputRecognizer` は今のまますべてと同時。**タップとダブルタップの答えは変えない**（凍結のテストの答え）。長押しが始まったら、`tapRecognizer` と `doubleTapRecognizer` を `isEnabled = false → true` で取り消す（その指で編集の画面や日のページが開かないように）。本当に取り合わないかは、iPhone（「指でも書く」YES）の `EventDragUITests` の通しの run で見る（§5.6。単体テストは delegate の答えと「finger-press graph」のログまで、§5.5）。（§14.33: PencilKit の長押しとタップは、長押しの失敗を待つ。答えるのは長押しの子のクラス）
- **スクロール・ピンチ**: 指が先に 10 pt 動けば長押しは不成立でスクロールが勝つ（今のまま）。長押しが成立したら、離すまで `canvas.panGestureRecognizer` を止める（`isEnabled = false`、離したら戻す）。
- **取り消し（浮いている・つまみ・長押し無しのドラッグの最中のどれでも同じ）**: 2 本目の指（`touchObserver` の `fingersDown` ≥ 2、または認識器の `numberOfTouches` ≥ 2）→ `.cancelled(.secondFinger)`。Pencil が紙に触れている（`pencilsDown` > 0。触れ始めの知らせ `touchObserved(.down(.pencil))`、:1984-1991 と、その時の数の両方で見る）→ `.cancelled(.pencil)`、選びも解く。指の触れ方の大きさが手のひらの数を超えた（§3.3）→ `.cancelled(.palm)`。UIKit が触れ方を取り消した（アプリが後ろへ・通知・コントロールセンター・下の端のシステムの身ぶり。認識器が `.cancelled`）→ `.cancelled(.inactive)`。**どれも書かずに、箱は元へ戻る**。認識器の `.ended` と `.cancelled` を同じ「離した」として扱わない（`EventPressTracker` の表のテスト、§5.5）。
- **Pencil**: 長押しの認識器は指だけなので取り合わない。選んでいる間（指が離れている間）に Pencil が紙に触れたら選びを解く。**新しい Pencil 専用の認識器は足さない**（M7_PLAN §2.9.7 の案より小さい形。`InkOverlayView` の「Pencil が指に勝つ」前例 :192-201 と同じ考え）。
- **長押し無しのドラッグ（選んでいる間だけ）**: `eventSelectionPan`（`EventSelectionPanRecognizer`、`UIPanGestureRecognizer` の子のクラス、`.direct`、指 1 本）を `canvas` に付ける。受けるのは、`eventSelection`（選んだ予定の紙の矩形）があり、指がその矩形か上下のつまみ（画面で 44 pt の的）に入り、**長押しと同じ手のひらの守り（`pressAllowed`）を通ったときだけ**（§3.3）。**スクロールより先に取る形**: UIKit には掛けた `require(toFail:)` を外す口が無いので、「選んでいる間だけ掛ける」形は採らない。`gestureRecognizer(_:shouldBeRequiredToFailBy:)` で「`eventSelectionPan` が受けている触れ方のときだけ、canvas の `panGestureRecognizer` はその失敗を待つ」と答える形（または、ずっと掛けた `require(toFail:)` と、選びの外では触れ方を受けない形）のどちらかを Z が選んで記録する。「選んだ予定は長押し無しで動き、その外ではスクロールする」ことは `EventDragUITests` の手順で確かめる（§5.6）。
- **紙の外のボタン**: 「‹ 今日 ›」・◀ ▶・等倍・見出しの日付・ツールバー・＋予定・設定・種類の替えは紙の外の SwiftUI で、その触れ方は `touchObserver`（紙の入れ物に付く、`InkCanvasView.swift:730`）にも長押しの `numberOfTouches` にも数えられない。そこで**画面（`EventDragController`）が、これらの動き（`show`・`slide`・等倍・シート・設定・種類の替え・キャンバスの id の替わり）の入口で、浮いている・つまみ・ドラッグ・問いの操作を自分で取り消し（書かずに元へ）、選びを解いてから今どおり動かす**。1 ページの道の `show` は `.id(canvasIdentity)`（`CalendarRootScreen.swift:1442`）でキャンバスを作り直し、横つなぎは `.id(span.id)`（:3264）で作り直すので、キャンバスの `detach()` も、押した指の操作が残っていれば `.cancelled(.window)` を送る（R4-14。画面はもう取り消した後なら捨てる）。
- **ダブルタップ**: 長押しが成立したらダブルタップは失敗扱い（上の取り消し）。年の日付の単タップ（日へ）とチップの長押し（メニュー）は時間の長さで分かれる。
- **ポインタ**: `.indirectPointer`（トラックパッド・マウス、Mac）は `.direct` の認識器に届かない（`project.yml:100` の `UIApplicationSupportsIndirectInputEvents`）。1.5 では受け入れて、SUPPORT に書く（0i-42）。

### 3.3 手のひら（0i-6・0i-59）

- **触れた時**: `EventPressRecognizer` と `EventSelectionPanRecognizer` は、自分の `touchesBegan` で `EventPress.pressAllowed(touchRadius:pencilsDown:otherTouches:lastPencilUp:now:)` を当て、偽なら自分を失敗にする（その指は長押しにもドラッグにも入らない。スクロールやタップは今どおり）。`otherTouches` は**その触れ方の `event.allTouches` から、この触れ方を除いた指と Pencil の数**で作る（`touchObserver` の `fingersDown` は入れ物の `touchesBegan` で数えるので、この時にもう数えられているかが順番しだいになる、`Ink/InkTouchObserver.swift:42-50`。それに頼らない）。偽になるのは:
  1. Pencil が紙に触れている（`pencilsDown` > 0）。
  2. 最後に Pencil を離してから 1.5 秒より前（`0 ≤ now − lastPencilUp < 1.5`。時計が戻ったとき（負）は止めない。帯の `horizontalPanMayBegin` と同じ形）。
  3. 触れ方の大きさ `touch.majorRadius` が 32 pt より大きい（**仮の数**【未確認】。手のひらは指より大きく出る見込み）。（§14.32 で 68 pt）
  4. ほかの指・Pencil（または手のひら）がもう紙に触れている（`otherTouches` ≥ 1。手のひらは何か所も触れることが多い【推定】）。
- **成立する時にもう一度**（長押しが `.possible` から `.began` になる時、delegate の `gestureRecognizerShouldBegin`。R4-7）: その時の `pencilsDown`・`lastPencilUpAt`・ほかの触れ方の数・今の `majorRadius` で `pressAllowed` を当て直し、さらに**指が触れてから成立するまでに Pencil が 1 度でも紙に触れていたら**（`EventPressTracker.pencilTouched`）偽にする。ふつうの書き方（先に手のひらを置き、0.1〜0.3 秒後に Pencil を下ろす）では、手のひらが触れた瞬間は 1〜4 のどれにも当たらないことがあるので、この当て直しで止める。
- **動いている間**: `touchesMoved` で `majorRadius` が 32 pt を超えたら、浮いている・つまみ・ドラッグの最中なら `.cancelled(.palm)`（書かない）、成立の前なら失敗にする。`pencilsDown` > 0 になったら `.cancelled(.pencil)`（§3.2）。（§14.32 で 68 pt）
- **描きかけの線の切り替え（§3.7 の (a)）は `pencilsDown` > 0 の間はしない**（書いている Pencil の線を消さないため）。
- 手のひらと見て受けなかった時は `.palmRefused`（振動しない。記録は短い印だけ、§2.1）。
- **最後に Pencil を離した時刻を両方の道に持たせる**: 今は横つなぎの `bandTouchObserved`（:3533-3536）だけ。Coordinator の `touchObserved(.up(.pencil))` で `lastPencilUpAt` を書く（R4）。帯の横のパンの 0.5 秒（`palmHold` :2546）はそのまま。**2 つの数は別の物として並べて置く**（帯は「紙が横に流れない」、予定は「予定が持ち上がらない」。予定の方が書き手の止まり方に近いので長い）。
- **移動を保存したら選びを解く**（§3.5）。次にスクロールした指や手のひらで動かないように。
- 残る危険: Pencil を離して 1.5 秒より後に、手のひらだけを先に予定へ置き、小さな触れ方のまま 0.5 秒以上じっとしていると、1〜4 のどれにも当たらず予定が浮きうる。そのときは浮いた所に時刻の札が出て、指（手のひら）を離すと保存されるが、「取り消す」と ↶ で戻せる。確かめ表の行 10・11（§9）で本人の書き方で見る。（§14.32 で 68 pt）
- 32 pt と 1.5 秒は、確かめ表の手のひらの行（§9 の 9〜14）で × なら直す。直すと確かめ表の手のひらの組（行 1・3・9〜14・23）をやり直す（§8.5）。（§14.32 で 68 pt）

### 3.4 持ち上げ・移動（週と日の時間軸。0i-4・0i-5・0i-50・0i-54）

- **持ち上げ**: `pressBegan(hit)` で `hit.kind == .timedBox` のとき、画面は `model.facts(eventId)` を読み、`EventMoveRules.canDrag` を当てる（§3.9）。動かせて閲覧専用でなければ持ち上げる: 中くらいの振動（iPhone だけ、§3.13）、浮かせた箱（予定の色と題名、影、少し大きく）を指の位置に、指の左上に時刻の札「10:15〜11:30」（箱の `timeText` と同じ形）、元の箱の上に薄い覆い（紙は描き直さない。元の箱は紙に残る）、`holdForEvent = true`。
- **吸着と長さ**（0i-54）: 縦の動き（紙の y の差）を分に直し（週 80 lu・日 100 lu で 1 時間）、**その差を 15 分に丸める**（`EventDrag.moved`）。丸めた差が 0 で日も同じなら「動いていない」とみなし、書かない（指が 1〜3 pt 震えて離しても、15 分の目盛りに乗っていない予定（10:07・10:50・取り込んだ 10:35 の便など）が丸められて書き換わらないように）。差があれば、開始は元の分 ＋ 丸めた差（元の分の端数は保つ: 10:07 を 15 分下げると 10:22）、横だけ動いて縦の差が 0 なら元の時刻のまま日だけ替わる。長さは元のまま。開始は壁時計で決め（`EventRange.date(_:minute:calendar:)`、`TegakiKit/Sources/Layout/EventRange.swift:41`、夏時間の日も目盛りどおり）、長さは元の秒数を足す。15 分より短い予定や、箱の見た目（最短 15 分）と本当の時刻が違う予定も、**ずらした量を本当の開始・終了に足す**（見た目の分から作り直さない）。丸めた差か日が替わるたびに軽い振動（iPhone）。
- **その日の 0:00〜24:00 に収める**: 開始が 0:00 より前にならない、終了が 24:00 を越えない（越える分は開始を前へ）。24 時の下のメモ欄（週の `extra`、日の `extra`、`WeekLayoutEngine.swift:69-77`）の上で離しても、24:00 で終わる位置に置く（取り消しにはしない）。
- **持ち上げない予定**（`EventDrag.liftable` と `EventMoveRules.canDrag`）: 終日（時間軸に無い）、日をまたぐ（開始の日と「終了 − 1 秒」の日が違う。23:00〜24:00 は同じ日）、24 時間を超える、**長さ 0**（開始 ＝ 終了。取り込んだ予定やほかのアプリで作った予定にある、`Calendar/EventKitService.swift:308`）、**出席者がいる**（0i-53）。トースト「この予定は、編集画面で変えてください」（`toast.event.useEditor`）と拒みの振動（iPhone）。メニューは出す（日をまたぐ・長さ 0 は開く・複製・削除、出席者がいるは開く・複製。§3.9）。
- **横（日）**:
  - **1 ページの道（設定オフ）**: 週は指の下の列の日（`EventDrag.day`、`dayAt` の形。紙の左右の外は端の列に留める）。週の始まりが日曜なら端の列は土曜（K-11）。日は縦だけ。
  - **横つなぎ（既定。問い 1 の既定）**: 指の下の点を `SpanLayout.eventTarget(at:)`（`TegakiKit/Sources/Layout/SpanLayout.swift:137-141`）でページと局所の点にし、そのページの列の日（週）・そのページの日（日）にする（`EventDrag.target`）。**窓の外へは運ばない**: 窓は持ち上げている間ずらさない（§3.12）ので、行き先は窓のページまで。窓の外の点は窓の端のページに留める（`slot(atX:)` :108-112 の形）。日のページで右の 660〜1,000 lu（メモの列）の上で離したら、そのページの日（そのページが持つ所なので）。
  - **問い 1 で B（ページの中だけ）なら**: 横つなぎでも行き先を元のページに留める（`EventDrag.target` の結果のページが元と違えば、元のページの端の列に）。§8.5。
- **自動スクロール**（`EventDrag.autoScrollSpeed`、キャンバスの時計で動かす。R4）: 浮いている・つまみ・長押し無しのドラッグの間、指が紙の見えている所の上下の端から 44 pt 以内に入ったら縦に流す（端に近いほど速く）。紙が画面より広いとき（週を広げた・横つなぎ）は左右の端でも横に流す。**端は、しまった丸ボタン・のぞくバー・開いたツールバーに隠れた所を除いた矩形**で数える（画面が `eventPressMode` に添えて渡す。のぞくバーの所は `CalendarRootScreen.swift:1164-1166`）。紙の端・窓の端で止まる。流れたこまごとに `.moved` を送り、浮かせた箱は指の下に留まる。
- **離す**（`.ended(moved: true)`）: `EventDrag.moved` が nil（丸めた差が 0 で日も同じ）か、新しい開始・終了が元と同じなら書かずに置く。違えば、繰り返しの予定なら問い（§3.9）、そうでなければすぐ `model.move`（§3.10）。書けたら軽い振動（iPhone）、トースト「予定を移動しました」＋「取り消す」（§3.11）、浮かせた箱は新しい場所の紙が当たるまで残す（`.paperApplied` が来たら消す。1 秒たっても来なければ消す。ちらつかせない、§3.12）。失敗したら拒みの振動とエラーのトースト（`EventWriteError` の今の字。ほかの所で変わっていた `EventMoveError.changedElsewhere` は `toast.event.changedElsewhere`）、箱は元へ戻る。
- **取り消し（書かない）**: `.cancelled(…)`（2 本目の指・Pencil・手のひら・UIKit の触れ方の取り消し（アプリが後ろへ・システムの身ぶり）・シート・道具の替え・閲覧専用になった・窓が開き直された）と、画面が自分で取り消した時（紙の外のボタン、§3.2）。箱は元へ。下の端の自動スクロールの帯（44 pt）は、ホームの身ぶりの所とぶつかりやすいので、取り消されても書かないことを単体テストで確かめる（§5.5）。
- **iPhone の細い箱**: 画面の高さが 12 pt より低い箱は、浮いている間だけ 44 pt の高さで見せる（見た目だけ。`docs/M7_PLAN.md:430`）。

### 3.5 選ぶ・メニュー・つまみ（0i-8・0i-11・0i-17）

- **長押しして動かさずに離す**（`.ended(moved: false)`）→ **選んだ状態**（動かせる予定で、閲覧専用でないとき）とメニュー。メニューは投げなわのメニュー（`Views/SelectionMenuView.swift`）と同じ見た目の小さな横並びで、箱のすぐ上（画面の上に近ければ下）に出す: 「開く」「複製」「削除」。並びは `EventMoveRules.menu(for:readOnly:)` の 1 つの決まり（指のメニュー・読み上げの操作・帯の `.contextMenu` が同じ答えを使う）: 招待された予定・書けないカレンダーは「開く」だけ、出席者のいる予定は「開く」「複製」、日をまたぐ・長さ 0 は 3 つ（選んだ状態にはしない）。閲覧専用は並びをそのまま出し、「複製」「削除」は止める（§3.9）。
- **選んでいる間**: 箱の上下の真ん中に小さな丸い つまみ（見た目は小さく、当たりは画面で 44 pt）。つまみを動かすと長さ（`EventDrag.resized`。動かした差を 15 分に丸めて端に足す。丸めた差が 0 なら書かない。最短 15 分、0:00〜24:00、反対の端は動かさない）、離すと保存（繰り返しなら問い）→ トースト「予定の時間を変えました」＋「取り消す」。箱を長押し無しで動かすと移動（§3.4 と同じ）。つまみとドラッグの最中も、2 本目の指・Pencil・手のひらで取り消す（§3.2・§3.3）。箱をタップすると編集の画面（今の `openEdit`）。
- **選んでいる間の紙**: 選んでいるだけの間は `holdForEvent` を偽にする（0i-58。紙の当て直し・手書きの ↶・命令を待たせない）。選んだ枠とつまみは、画面の今の並べ方（`layout`、横つなぎは `paths.span?.layout`）から予定の id で作り直す（並べ直しや窓のずらしの後も付いて来る。その予定が窓を出たら選びを解く）。選んでいる間に ↶ が押されたら、先に選びを解いてから §3.11 のとおり。
- **選んでいる間の指は書かない**: `drawingPolicy` の式（:954）を `parent.allowFinger && parent.eventSelection == nil ? .anyInput : .pencilOnly` にする（R4）。ほかの所で `.pencilOnly` にしても、スクロールのたびの更新（`onViewportChange` → 状態の書き換え、`CalendarRootScreen.swift:1396`・:3207）で戻されるので、この 1 か所の式に入れる。
- **選びを解く時**: 保存した後（移動・長さの後。複製は「写しを選ぶ」ので写しが選ばれる。写しの箱は、新しい紙が当たる（`.paperApplied`）まで浮かせた箱で見せる）、紙のほかの所を指でタップ（**そのタップは選びを解くだけで、ほかのことはしない**。Apple 純正と同じ）、Pencil が紙に触れる、10 秒触らない、ページ・種類の替え、シート、閲覧専用になる、アカウントの切り替え、全て消す、取り込み。
- **「複製」**: 予定の写しを同じカレンダー・同じ時刻に作り（§3.10）、写しを選んだ状態にする（そのまま動かせる）。トースト「予定を複製しました」＋「取り消す」（取り消す ＝ 写しを消す）。終日の予定の写しも同じ日に。
- **「削除」**: 必ず確かめる（今の字 `event.deleteConfirm`「この予定を削除しますか？」と `event.delete`・`event.cancel`。読み上げの「削除」も同じ確かめを通す、§3.14）。繰り返しの予定は今の `RecurrenceScopeDialog` の削除の問い（この回だけ／以降すべて、`recurrence.message.delete`）。消したらトースト「予定を削除しました」（今の字）。**取り消しは無い**。
- **「開く」**: 今の `openEdit`（書けない予定・閲覧専用は今どおり見るだけのシート、`CalendarRootScreen.swift:2400-2405`）。

### 3.6 空いた所の長押しで作る（0i-9・0i-10）

- **「指でも書く」オフ**（iPad の既定）: 週・日の時間軸（0:00〜24:00。メモ欄の上は何もしない）の空いた所で `pressBegan(nil)` → 閲覧専用なら `blocked(.createEvent)` だけ。そうでなければ 1 時間の仮の枠（開始 = 指の分を 15 分に切り下げ、終了 = 開始 ＋ 60 分。24:00 を越えない）を出し、押したまま上下に動かすと**終わり ＝ 指の今の分を 15 分に丸めた時刻**（最短 15 分、24:00 まで。指が開始より上へ行ったら、その時刻が始まりで、押した所が終わり。`EventDrag.draft`）。離すと、その時刻の入った作成の画面（今の `openCreate(range:…)`、:2372-2396）。**作成の画面で保存するまで、何も書かない**。2 本目の指・Pencil・手のひらで取り消し。横つなぎでは行き先のページの日（§3.4 と同じ）。
- **「指でも書く」オン**（P-3 の D）: 空いた所の長押しは、ふつうに書く操作のまま（点が描かれる）。**指を動かさずに離したら**（`.ended(moved: false)`、長押しの時間 0.7 秒を過ぎていた）、指の所に小さな「**ここに予定を作る**」を出す。書いている途中（10 pt より動いた）なら出さない。
  - 消す線の id: `.ended` の時点では、その指の線がまだ台帳に入っていないことがある（線は PencilKit が確定した後の `canvasViewDrawingDidChange` → `applyCanvasChange` で入る、`InkCanvasView.swift:2063-2108`。長押しの認識器の `touchesEnded` とは別の順で届く）。そこでキャンバスは、その線が台帳に入った時（1 ページの道のふるい・横つなぎのふるいの後、R4-9）に `EventPress.pressStrokeIds`（指が触れた時刻から ±0.1 秒に作られ、最初の点が触れた点から 10 pt 以内の 1 本だけ。その間に Pencil が触れていたら空）で選んだ id を `.pressStrokes(ids)` で 1 回送る。画面はボタンにその id を持たせる。（§14.34 で ±0.1 秒は触れた時刻の 0.1 秒前から 0.5 秒後）
  - 押すと: 持っている id（`.pressStrokes` の答え）を `send(.removeStrokes(ids))`（今の「予定にする」で線を消すのと同じ命令、`CalendarRootScreen.swift:2444`。手書きの ↶ の 1 歩になり、↶ で点は戻る。今の形の墓標が付く）で消し、作成の画面（開始 = 押した所の分を 15 分に切り下げ、1 時間）を開く。id がまだ届いていなければ 0.5 秒待ち、それでも無ければ点を消さずに作成の画面を開く（点は ↶ で消せる。記録の印 `EHx`）。
  - 押さなければ: 点はそのまま残る。ボタンは 5 秒たつか、紙・ツールバー・見出しのどこかに触れると消える。
  - 閲覧専用では指で書けない（今の `blocked`）ので、ボタンも出さない。
- **決まるのは「指でも書く」の設定**（端末の種類ではない。0i-10）。iPad でオンにした人・Duo を開いた人（PencilPhone がオフにしないとき）も同じ。

### 3.7 「指でも書く」の描きかけの線（0i-7）

- **課題**: オンのとき、PencilKit は指が触れた瞬間に線を書き始め、離したときに線を確定する【事実（コードの読み）: 描画の認識器は `.anyInput`、:954-957】。予定の長押し（0.7 秒）は、その線の途中で成立する。何もしないと、ドラッグの軌跡が 1 本の線として台帳に入り、保存・同期され、↶ の対象になる。今の点の消去（`removeDots`、1 秒以内・画面で 16 pt 以内）はページを移るタップだけ（:1717-1725）。（§14.34: 負荷の下では、書き始めが指の触れた時から 109 ms 遅れた）
- **直し方（順に試し、効いた物を Z が記録する）**:
  - **(a) 確定させない**: `pressBegan` が予定の上（`hit` が nil でない）のとき、`canvas.drawingGestureRecognizer.isEnabled = false → true` で描きかけの線を取り消す（M7_PLAN §2.9.7 の ②）。台帳には何も入らず、保存も墓標も無い【未確認: PencilKit が捨てるか】。**Pencil が紙に触れている間（`pencilsDown` > 0）はしない**（書いている Pencil の線を消さない。§3.3）。**(a) が効くかは D1b の前に、取り込まない試しの枝で先に確かめる**（S0''、§8.1。0i-61）。
  - **(b) 台帳に入る前に外す**: (a) で線が届いてしまうとき、キャンバスが新しい線を台帳へ渡す前のふるいで、**その長押しの指の線 1 本だけ**（`EventPress.pressStrokeIds` と同じ決まり: 指が触れた時刻から ±0.1 秒に作られ、最初の点が触れた点から 10 pt 以内。**その長押しの間に Pencil が 1 度でも触れていたら外さない**）を、履歴の歩を作らずにキャンバスから外す。同じ時間に書いた Pencil の線・ほかの指の線は外さない。ふるいは `EventPress.swift` の 1 つの関数にし、**2 つの道の両方**から呼ぶ（R4-9）: 1 ページの道の `screenNewStrokes`（`InkCanvasView.swift:2087`。台帳の `applyCanvasChange` を呼ぶ :2097 より前）と、横つなぎの `screenNewStrokesInBand`（:3649。`applyBandDrawing` :3568-3580 の中で台帳より前。窓のずらし・決め直しの `applyCanvasDrawing`（:3381・:3412）も `applyBandDrawing` を通り、窓を閉じる `detachSpan`（:2823-2827）も `screenNewStrokesInBand` を呼ぶので、この 2 か所で全部の入口が通る）。横つなぎは既定オンで、iPhone の既定は「指でも書く」オンなので、いちばん多く通るのは横つなぎの道。（§14.34 で ±0.1 秒は触れた時刻の 0.1 秒前から 0.5 秒後）
  - **(c) 最後の手**: (a) も (b) も効かないと D1b の CI で分かったときだけ、台帳（`DATA_1_1` の 2 行目）に「直前に足した線を、履歴を残さず墓標にする」関数を足す R4-L（§4.5）。リードが決めて記録する。(c) では墓標が保存・同期される（K-5 の今の形。M7_PLAN :136 の「点を消す墓標」は、この場合と、「ここに予定を作る」を押した時（§3.6。今の `removeStrokes` と同じ形で、↶ で戻る）のこと）。
- **確かめ**: UI テスト（iPhone 17、`-allowFingerDrawing YES`、`--screenshot-probe`・`--screenshot-event-writes`、`--screenshot-span on` と `off` の両方）で、見本の予定を 0.9 秒押して動かして離し、probe の trace に指の離れ（`Uf`）と道具の使い終わり（`E`）が出た後に、1 秒後と、さらに 2 秒後の 2 回 `pk`（PencilKit の線の数）と `ink`（台帳の生きている線の数）を読み、**2 回とも押す前と同じ**（`InkCanvasView.swift:796-816`。遅い実行機で台帳に入る前に読んで通ってしまわないように。R1_4_2_CONTRACT §1.5 の「期限の後にもう 1 回読む」形）。動かさずに離した時（メニュー）も。空いた所の長押し（P-3 D）では点が 1 本増え、「ここに予定を作る」を押すと元に戻る。(b) を入れたときは、単体テストで「外してはいけない物」（ふるいの時間の中に書いた Pencil の線・ほかの指の線は台帳に残る）を 2 つの道の両方で見る（§5.5）。確かめ表の行 23（本人の iPhone）。
- **触れた瞬間の `onPenDown`**（ツールバーが畳まれる、横つなぎの案内が閉じる）は今のまま（指が紙に書く触れ方の扱い）。

### 3.8 月・年・終日の欄（メニューだけ。0i-11・0i-48）

- **月・年**: `pressBegan(hit)` で `hit.kind` が `.monthItem`（月のバーとチップ）・`.yearChip`（年のチップで、タップが予定を開く物）のとき、持ち上げず、軽い振動（iPhone）、離すとメニュー（並びは §3.5 の `EventMoveRules.menu` の決まり。終日の予定は時間軸の決まり（`.allDay`）を当てずに、書けるか・主催者・出席者だけで決める: 書ける自分の予定は開く・複製・削除、招待・書けないカレンダーは「開く」だけ、出席者がいれば開く・複製）。「+n件」・日付・年の細いチップ（タップで日のページへ行く物、`YearLayoutEngine.swift:179-183`）・空いた所は何もしない（「指でも書く」オンならふつうに書く）。
- **週・日の上の終日の欄**: バー（`Button`、`AllDayBandView.swift:211-227`）に SwiftUI の `.contextMenu` を付ける。並びは月・年と同じ決まり（招待・書けないカレンダーは「開く」だけ。招待された予定を消すと、主催者に辞退が知らされうる【推定】ため）。タップは今のまま編集の画面。**既知の制限**: `.contextMenu` は触れ方を選べないので、Pencil の長押しでも開く（1.5 では帯は書けない場所なので受け入れる。1.10 で帯を UIKit で作り直すときに、指だけの長押しに替える。`docs/M7_PLAN.md:412`）。帯の空いた列のタップ・ダブルタップは今のまま。
- 終日の予定の「複製」は同じ日に写し、選びは無い（帯・月・年には選んだ状態が無い）。

### 3.9 動かせない予定・繰り返し・閲覧専用（0i-12・0i-13・0i-19）

- **動かせるか**（`EventMoveRules.canDrag`、表でテスト）:

| 予定 | 答え | 画面 |
| --- | --- | --- |
| 書けるカレンダー・主催者なし（自分で作った予定） | 動かせる | — |
| 書けるカレンダー・主催者が自分・出席者なし | 動かせる | — |
| 書けるカレンダー・**出席者がいる**（主催者が自分でも） | `.hasAttendees` | 拒みの振動、トースト「この予定は、編集画面で変えてください」、メニューは「開く」「複製」（0i-53） |
| 書けるカレンダー・主催者がほかの人（招待された予定） | `.invited` | 拒みの振動、トースト「この予定は変更できません」、メニューは「開く」だけ |
| 書けないカレンダー（購読・誕生日など、`allowsContentModifications` が偽） | `.readOnlyCalendar` | 同上 |
| 終日（時間軸で） | `.allDay` | 時間軸には出ない（帯・月・年はメニューだけ） |
| 日をまたぐ・24 時間を超える | `.multiDay` | トースト「この予定は、編集画面で変えてください」、メニューは 3 つ |
| 長さ 0（開始 ＝ 終了） | `.zeroLength` | 同上 |
| 読んだ後に消えた | `.notFound` | 今の `event.error.eventNotFound` の字 |

  - 答えの順（1 つの予定に 2 つ以上当たるとき）: `.notFound` → `.readOnlyCalendar` → `.invited` → `.hasAttendees` → `.allDay` → `.multiDay` → `.zeroLength`。拒みの振動は iPhone だけ（§3.13）。

  - 主催者は `EKEvent.organizer`（`EKParticipant.isCurrentUser`）、出席者は `EKEvent.attendees`（今は断った招待を見分けるのに読んでいる、`Calendar/EventKitService.swift:338-344`）。`EventFacts.organizerIsSomeoneElse`・`hasAttendees` を `facts` で読む。**出席者のいる予定は、主催者が自分でも指で書かない**: 時刻を EventKit で保存すると、iCloud・Exchange・Google のサーバーから出席者へ変更の知らせ（メール）が飛びうる【推定】。指が触れただけ・手のひら・取り消しのたびに、ほかの人へ知らせが届き、カレンダーは戻せても知らせは戻せないため（0i-53）。**編集の画面の穴**（招待された予定・出席者のいる予定の時刻をシートで変えられる）は 1.5 では直さない（§1.4）。
- **繰り返しの予定**（`hasRecurrenceRules || isDetached`、今の `isRecurring`、`EventKitService.swift:232-236`）: 指で離した後（移動・つまみ・読み上げの「15分早く」など）、新しい問いを出す: 題 `recurrence.title`「繰り返しの予定です」、文 `event.drag.recurring`（新しい、§7.1）、ボタン「この回だけ」（`recurrence.thisEvent`）・「キャンセル」（`event.cancel`）。問いは S が新しく作る（今の `RecurrenceScopeDialog` はシートのためのもので、キャンセルが空の `{}`、`Views/RecurrenceScopeDialog.swift:15`。そのまま使わない）。問いの間は箱を離した所に浮かせたまま（`holdForEvent` も真のまま）。「この回だけ」→ `.thisEvent` で書く。**「この回だけ」を選んだ時のほかの閉じ方は全部キャンセル**（「キャンセル」・外をタップ・アプリが後ろへ・シート・閲覧専用になる・ページの替え）: 書かずに元へ戻し、`holdForEvent` を偽にする。`isPresented` が偽になった時に、答えが「この回だけ」でなければ必ずこの後片付けを走らせる（`EventDragControllerTests` で「問いが答え無しで閉じた → move 0 回・hold が偽」）。
  - **問い 2 で B** なら「以降すべて」（`recurrence.futureEvents`）も出し、別の口 `moveFollowing`（`.futureEvents`）で書く（既定の作りでは `move` に span の引数が無く、いつも `.thisEvent`。0i-56）。そのときは「取り消す」と ↶ の枠を作らない（ほかの回を壊すおそれ、`docs/M7_PLAN.md:423`）。§8.5。
  - 「この回だけ」で動かすと、その回は EventKit の中で切り離された回になる（`isDetached`）。取り消しで時刻を戻しても、切り離されたまま残る（§0.6）【推定】。
  - id: 「この回だけ」は occurrenceDate が元のまま（繰り返しの回の元の日時）なので、id は変わらない見込み【推定。CI では確かめられない（写真モードは EventKit を呼ばない）。単体テストは保存しない EKEvent で `layoutId` の作り方だけ】。繰り返しでない予定は、動かすと id が変わる（:287-293）。書いた後の id の決め方は §3.10 の 7。
- **閲覧専用**（M5。`GatedAction` の種類は増やさない、19 のまま）:

| 操作 | 止め | 画面 |
| --- | --- | --- |
| 持ち上げ（長押しの後に指が動いた）・つまみ・長押し無しのドラッグ・読み上げの「15分早く」など | `.editEvent` | `blocked`（購読の案内を 1 回、その後はトースト「閲覧専用です…」、`CalendarRootScreen.swift:2807-2814`）。箱は動かない |
| 空いた所の長押し（作る）・メニューの「複製」 | `.createEvent` | 同上 |
| メニューの「削除」・読み上げの「削除」 | `.deleteEvent`（今まで使われていなかった種類） | 同上。シートの削除は今のまま `.editEvent`（:2458。止まり方は同じ） |
| 「開く」 | 止めない（`.viewEvent` は許す種類） | 見るだけのシート（今のまま） |
| 「取り消す」・↶ の予定の戻し | `.editEvent`（↶ は今のまま `.undoRedo` も） | 閲覧専用になったら予定の取り消しの枠を捨てる |

### 3.10 保存（move・duplicate）と読み直し・id の引き直し（0i-14・0i-15・0i-18・0i-55・0i-56）

- **`EventKitService.move(eventId:expected:start:end:)`**（新しい。`expected` は持ち上げた時に読んだ `EventFacts`）:
  1. 読む許可（今の 3 つの口と同じ `accessState.canRead`）。
  2. **新しく読んだオブジェクトに書く**: `fetched[eventId]` は編集の画面と同じオブジェクトで（`EventKitService.swift:34`・:176-178）、今の `update` は保存に失敗しても手元の値を戻さない（`apply` で書き換えたまま残る、:206-217）。それに `save` を掛けると、失敗した編集の題名やメモを黙って一緒に保存しうる【推定】。そこで `fetched` のオブジェクトは使わず、`calendarItemIdentifier` のカレンダーの [書く開始 − 1 日, 書く終了 ＋ 1 日] と [expected.start − 1 日, expected.end ＋ 1 日] を `store.events(matching:)` で読み直し、**layout id が `eventId` とちょうど同じ物**（`calendarItemIdentifier` と、`occurrenceDate ?? startDate` の秒が両方同じ。`EventMoveRules.exactMatch`）を使う。0 件・2 件以上なら書かずに `.eventNotFound`（毎日の繰り返しは前後 1 日に同じ `calendarItemIdentifier` の回が 3 つあるので、最初に見つかった回は使わない）。読み直したオブジェクトが `fetched` の物と同じ（`===`）なら、先に `rollback()` で手元のまだ保存していない値を捨てる【推定: `events(matching:)` は保存されている値の新しいオブジェクトを返す。E が記録する】。
  3. **`event.refresh()`**（偽なら消えたとして `.eventNotFound`）。
  4. **書く前の比べ**（`EventMoveRules.mayWrite(current:expected:)`、表でテスト）: 今の `calendarItemIdentifier`・`occurrenceDate`（繰り返しのとき）・開始・終了（秒）が、持ち上げた時の `expected` と同じか。違えば書かずに `EventMoveError.changedElsewhere`（トースト「ほかの所で予定が変わっていたため、変更しませんでした」）。選んでいる間・繰り返しの問いの間・浮いている間に、ほかの端末や家族が時刻を変えていたら、古い位置の箱を少し動かしただけでその変更を上書きしないため（refresh した最新に古い値を書くだけでは上書きは防げない）。繰り返しの回の `refresh()` が別の回や親の値に変わったとき【未確認】も、ここで止まる。
  5. 書けるか・主催者・出席者・`end > start` をもう一度見る（偽なら書かずに投げる）。
  6. **`startDate` と `endDate` だけ**を書く（`setTimes`。`apply` を通さない。題名・場所・メモ・カレンダー・通知・出席者・URL・繰り返しの規則・時間帯は触らない）。`store.save(event, span: .thisEvent, commit: true)` を **1 回**（**span はいつも `.thisEvent`**。引数に無いので、ほかの所から `.futureEvents` が渡ることは型で起きない。0i-56）。投げたら `event.rollback()` で手元の値を戻し【推定: EKObject の rollback】、`.failed` で投げる。
  7. **書いた後の id を返す**: 繰り返しの回なら `calendarItemIdentifier@<occurrenceDate の秒>`（元の回の日時のまま）、繰り返しでなければ `calendarItemIdentifier@<書いた開始の秒>`（次の読み直しの答えと同じ形。読み込んで保存した EKEvent の `occurrenceDate` は保存の直後に古い開始のままでありうる【推定】ので、`layoutId(for:)` を保存の直後に呼んで返さない）。`fetched` はこの id で置き直す。【未確認: 保存の後の読み直しの id がこれと同じか。§12.1】**1.7 の直し**: 繰り返しの回は、動かすと別の項目（別の `calendarItemIdentifier`。`occurrenceDate` は元のまま）になる【事実: シミュレーターの本物の保存先、iOS 27.2・27.3】。元の項目の id を返すと次の読み直しに見つからず、「取り消す」が断られたので、繰り返しの回では保存した物の `layoutId(for:)` を返す（`EventKitService.idAfterSave`。繰り返しでない予定は上のまま）。
- **`duplicate(eventId:)`**（新しい）: 元の予定を 2 と同じ形で新しく読み、そのカレンダーが新しい予定を受けるか（今の `acceptsNewEvents`、:99-101）を見て、`EKEvent(eventStore:)` に `copyFields`（題名・場所・メモ・URL・終日・開始・終了・時間帯・カレンダー・**通知は写しを作って付ける**（`source.alarms?.map { $0.copy() as! EKAlarm }`。EKAlarm は 1 つの予定にしか属せないので、元の物をそのまま足さない【推定】）。**出席者・主催者・繰り返しは写さない**）、`.thisEvent`・`commit: true` で 1 回保存。繰り返しの 1 回を複製すると、繰り返さない 1 件になる。返すのは写しの id と、書いた値（`EventFacts`。取り消しの比べに使う、§3.11）。
- **`find(id:near:)`**（取り消しと選びの引き直し）: 2 と同じ読み直しと `exactMatch`（0 件・2 件以上は nil）。
- **`EventStoreModel.move`・`duplicate`**: 今の `update` と同じく、書いた後にすぐ `reload()`（:237-253）。写真モードは `--screenshot-event-writes` のときだけ `DemoEventBook`（メモリの中）に書いて `reload()`。**写真モードの読みは 2 か所あり、どちらも `--screenshot-event-writes` のときは `DemoEventBook` から読む**: 1 ページの道の `reload()`（`Calendar/EventStoreModel.swift:134-139`）と、横つなぎの窓が読む `events(from:to:allDayOnly:)`（:170-175、`SpanSession.eventSource`）。片方だけだと、横つなぎ（UI テストは `--screenshot-span on` も走らせる）で動かした予定が窓の紙に出ない。それ以外の写真モードは今と同じく何もしない。**写真モードは EventKit を一度も呼ばない**（今と同じ。許可も求めない、`ScreenshotMode.swift:8`）。
- **引き直し**: 書いた後、画面は返った新しい id で、選び・取り消しの枠・浮かせた箱の行き先を置き直す。横つなぎでは `model.revision` が進んで窓の予定も読み直される（`ScreenPaths.eventsChanged`）。ほかの端末で消されていたら、選びを解く。`fetched` に無い id（見ているページの `reload()` が `fetched` を置き換えた後に、窓にだけ出ていた予定、`EventKitService.swift:163-166`。窓の読みは `keepingEarlier` で足すだけ）も、2 の読み直しで引ける。
- **ちらつかせない**: 書けたら、浮かせた箱を新しい場所に置いたまま残し、`holdForEvent` を偽にする。キャンバスが待っていた紙を当てたら `.paperApplied` を送る（R4-6）ので、それを受けて消す（1 秒たっても来なければ消す）。1 秒後に来る `EKEventStoreChanged` の読み直しは同じ答えなので、見た目は変わらない。

### 3.11 取り消し（「取り消す」と ↶。0i-16・0i-57）

- **予定の取り消しの枠**（`EventDragController` が 1 つだけ持つ。メモリの中だけ）: 種類（移動・長さ・複製）、**書いた後の id**（引き直しはこの id とちょうど同じ物だけ。§3.10 の `exactMatch`）、元の開始・終了、**書いた値**（`EventFacts`。複製は題名・場所・メモ・URL・カレンダー・終日も）、書いた時の「手書きの数え」、作った時刻。
- **「取り消す」（トーストのボタン、10 秒）**: 押すと、その予定を引き直し（`find(id:near:)`）、**今の値が自分の書いた値のままのときだけ**（`EventMoveRules.mayRestore`: 移動・長さは開始・終了を秒で、複製は加えて題名・場所・メモ・URL・カレンダー・終日も）元の開始・終了で `move`（`expected` は書いた値。`.thisEvent`）。複製は写しを消す。違う・消えていた・書けなくなった・閲覧専用になったときは、書かずに枠を捨て、トースト「ほかの所で予定が変わっていたため、変更しませんでした」（`toast.event.changedElsewhere`）。戻せたらトースト「元に戻しました」。
- **ツールバーの ↶**（と丸ボタンの ↶）: **枠があり、枠を作った後に本人の手書きの操作が無い**（「手書きの数え」が同じ）ときは、予定を戻す（上と同じ比べ）。そうでなければ今どおり手書きを戻す。**手書きの数え**は、画面が今受けている「本人の手書きの操作」の知らせ 2 つ（1 ページの道の `pageBinding` の書き手 :1565-1573、横つなぎの `paths.onOwnInk` :1608-1612）で 1 つずつ進める。**台帳には触れない**（`InkLedger` に予定の歩を足す案 B は採らない。台帳の `perform` に失敗の道が無く、台帳は UIKit も EventKit も読まない決まり、`Ink/InkLedger.swift:7-8`）。
  - ボタンが押せるか: `(canUndo || 予定の枠が ↶ で戻せる) && !readOnly` を、今の 2 か所（`CalendarRootScreen.swift:816`・:1243）に。
  - **↷ は予定をやり直さない**。予定を動かしても台帳の ↷ の積みは空にならないので、予定を戻した後の ↷ は、前に ↶ した手書きをやり直すことがある（今の台帳のまま。受け入れて記録する、0i-16）。
  - 長押しが始められるのはキャンバスが落ち着いている時（並べ直しの待ちが無い）だけなので、手書きの知らせは予定の操作より前に届いている見込み【推定】。単体テストで「書いた直後に長押し → ↶ は予定を戻す」「予定を動かした後に書く → ↶ は手書きを戻す」を確かめる（§5.5）。
- **枠を捨てる時**: 戻した後、新しい予定の操作（枠は 1 つ）、**編集の画面でその予定（id か `calendarItemIdentifier` が同じ）を保存・削除した**（`handleSubmit`、`CalendarRootScreen.swift:2428-2467` に S が 1 行足す。複製 → 写しを編集の画面で書き換えて保存 → 後で ↶、で本人の入れた中身ごと写しを消さないため）、**枠を作って 10 分たった**、**アプリが後ろへ行った**、1 ページの道のページの替え、横つなぎでその予定の日のページが窓を出た、種類の替え、閲覧専用、アカウントの切り替え、全て消す、取り込み、アプリの終わり。トーストの「取り消す」は、トーストが出ている 10 秒の間は、間に手書きがあっても使える（はっきりその予定を指すボタンなので）。
- **削除は取り消せない**（必ず確かめる）。「予定にする」・＋予定・作成の画面で作った予定も、今どおり取り消しの枠を作らない。
- **トースト**: 「取り消す」付きのトーストは 10 秒（`ToastView.actionDuration`）。後から来たトーストに消されたら、トーストの「取り消す」は無くなるが、↶ の枠は残る。読み上げではボタンを別の要素にし、出た時に文を読み上げる（§3.14）。

### 3.12 窓のずらし・並べ直し・EventKit の読み直しとドラッグ（0i-18・0i-58）

- **`holdForEvent`**（画面が渡す）が真になるのは、**浮いている・つまみか長押し無しのドラッグの最中・繰り返しの問いの間・保存の途中だけ**。選んでいるだけの間（指が離れている間）は偽（§3.5。複製の写しを選んだ後に、写しの箱が出た紙を待たせないため。手書きの ↶（`pendingHistory`）と命令（`pendingCommands`）も、選んでいる間は今どおり当たる）。真の間、キャンバスは:
  - 待っていた紙・命令・↶ を当てない。**待つ所は `applyPending()` の頭**（`InkCanvasView.swift:1040`。R4-6）: `requestApply`（:1035-1037）だけでなく、Pencil や指が離れた後の落ち着き待ちの Task が `applyPending()` を直接呼ぶ（`penDidLift` :1910-1931 の :1929、`endSettleWaitForTesting` :2774）。「指でも書く」オンの長押しでは、(a) が描画の認識器を切ると PencilKit の End → `penDidLift` と進み、0.3 秒後に `applyPending` が走る（横つなぎでは `applyPendingSpan` が窓の組み直しを取り込む）ので、`requestApply` だけに待ちを入れても止まらない（`docs/M7_PLAN.md:422` の「applyPending の待ちの条件」）。
  - 横つなぎの窓をずらさない（`isAtRest`、:3344-3352 に足す。`isBandMoving` :3336-3339 にも要るかは Z が読んで決め、記録する。`docs/B_DESIGN.md:148` の約束）。
  - **偽に戻った時**: `update(from:)` で真 → 偽を見たら `requestApply()` を 1 回呼び（待っていた仕事を当てる道。今の :1013-1014 は待ちの印があるときだけ呼ぶので、窓の待ち `pendingWindow` も含めて確実にする）、その後に最初に走った `applyPending()` の終わりで `.paperApplied` を次の turn に送る（R4-6）。
- ドラッグ中に EventKit が変わっても（ほかの端末・Google の同期）、箱を指の下から動かさない。画面の `relayout()`・`SpanSession.reloadEvents` は今どおり走り、キャンバスはその紙を待つ。離した時の保存は、持ち上げた時の値と比べてから（`mayWrite`、§3.10 の 4。変わっていれば書かない）。浮かせていた予定がその間に消えていたら、`.eventNotFound` のトーストで終わる。
- 「‹ 今日 ›」・◀ ▶・等倍・見出しの日付・ツールバー・シート・設定・種類の替えは紙の外のボタンで、2 本目の指としては数えられない（§3.2）。**画面がそれらの入口で、浮いている・つまみ・ドラッグ・問いの操作を自分で取り消し（書かない）、選びを解いてから今どおり動かす**。紙の上のタップ・ダブルタップは、浮いている間は 2 本目の指（取り消し）、選んでいる間は選びを解くだけ（§3.5）。

### 3.13 振動（0i-20）

- `Views/EventHaptics.swift`（新しい）: 持ち上げ ＝ 中（`UIImpactFeedbackGenerator(style: .medium)`）、吸着の替わり目 ＝ 選びの振動（`UISelectionFeedbackGenerator`）、置いた時 ＝ 軽（`.light`）、拒み ＝ エラー（`UINotificationFeedbackGenerator`、`.error`）。長押しが始まった時に `prepare()`。写真モードでは鳴らさない。新しい許可は要らない（端末の「システムの触覚」の設定に従う【推定】）。
- **震えるのは iPhone だけ**: iPad には振動の部品が無く、これらの API は iPad では何もしない（Apple Pencil Pro の触覚は Pencil の操作のためで、指の長押しには使えない）。本人への字（§0.1・§0.6・SUPPORT）と確かめ表は、iPad では振動を合格の条件にしない（「浮く・時刻が出る」「トーストが出る」で見る）。iPhone の振動は確かめ表の行 23 で見る。

### 3.14 読み上げ（VoiceOver。0i-21）

- **要素**: キャンバスに予定の読み上げの要素を足す（`Paper/EventAccessibility.swift` が作る。画面が `makeEventElements` の閉包で `EventAccessibility.elements` と操作の口をつないでキャンバスへ渡し、凍結の 1 行目は `canvas.accessibilityElements = parent.makeEventElements(…)` の行だけ。キャンバスは V の関数名を呼ばない、0i-64）。**写真モード（`--screenshot-mode`）では画面が `eventSpoken` を空で渡し、キャンバスは空なら `accessibilityElements` に触れない**（写真と UI テストの XCUI の木を 1.4.4 と同じ大きさに保つ。1.4.4 で「木を時間内に読めない」止まりが出た、`docs/R1_4_4.md:498`。VoiceOver は単体テストで確かめる。0i-24）。週・日の時間軸の箱（日をまたいで切られた箱は日ごとに 1 つ）、月のバーとチップ、年のチップ。帯のバーは今のボタンのまま（字も変えない）。
- **名前**: 時刻のある予定「10:00から11:00、会議」（`event.spoken.timed`。時刻はアプリの言葉の短い時刻の形）、終日「終日、会議」（`event.spoken.allDay`）。`docs/M7_PLAN.md:449` の「帯の `barLabel` と同じ形」は、今の `barLabel` が時刻を言わない（「題名（予定を編集）」、`AllDayBandView.swift:257-259`）ので採らず、この形にする。
- **操作**（`accessibilityCustomActions`）: 並びは指のメニューと同じ決まり（`EventMoveRules.menu(for:readOnly:)`、§3.5。`items` は書けるかだけでなく `canDrag` の答えを受ける）。週・日の動かせる予定は「開く」「15分早く」「15分遅く」「前の日へ」「次の日へ」「削除」。招待された予定・書けないカレンダーは「開く」だけ。出席者のいる予定は「開く」だけ（読み上げに「複製」の操作は無い）。日をまたぐ・長さ 0 の予定と、月・年の書ける自分の予定は「開く」「削除」。月・年で日を動かす操作は 1.5.1。動かす操作は指の移動と同じ道（`EventDragController`、§3.10・§3.11。繰り返しの問い・閲覧専用の止め・「取り消す」付きのトースト）。**「削除」は、メニューと同じ確かめの画面（`event.deleteConfirm`）と、繰り返しなら `RecurrenceScopeDialog` の削除の問いを必ず通す**（読み上げで 1 回押しただけで、取り消せない削除にしない。E-1）。
- **枠**: `accessibilityFrameInContainerSpace` を「紙の矩形 × 倍率」で、入れ物は `canvas`（スクロールの bounds の座標なので、縦にスクロールしても付いて来る【推定。V が単体テストで確かめる】）。倍率か予定が変わったら作り直す。**入れ物（container）には付けない**（UI テストの probe では container 自身が要素になり、子を隠すため、:749-754）。
- **数**: 横つなぎの窓は 5〜7 ページで要素が多くなる。読み上げは画面に近い順に並べる（並べ方は V が決めて記録）。
- **トースト**: 「取り消す」付きのトーストはボタンを別の要素にし（action が無いトーストは今のひとまとめのまま）、出た時に文を読み上げの知らせ（announcement）で読む。メニューのボタンは SwiftUI のボタン（読める）。つまみは要素にしない（操作で代える）。

### 3.15 iPhone・iPad・Duo・横向き（0i-10・0i-42）

- **決まるのは「指でも書く」**（`@AppStorage(AppSettings.allowFingerKey)`、`CalendarRootScreen.swift:204`）: オフなら 0.5 秒・空いた所の長押しで作る、オンなら 0.7 秒・「ここに予定を作る」。iPhone の既定はオン、iPad はオフ（`PencilPhone.swift:73`）。Duo はふだんオフ（Pencil か蝶番でアプリがオフにする、`PencilPhone.swift:4-20`）。長押しの途中で設定が替わっても、その長押しは始まった時の時間のまま。
- iPhone の一覧では 1 時間 ≈ 22 pt（週 0.2812 × 80 lu、日 0.2233 × 100 lu、`docs/M7_PLAN.md:430`）、15 分 ≈ 5.6 pt【計算】なので、浮かぶ時刻の札を頼りにする。
- 横向き・左利きの設定・ツールバーの位置（上・左・右・しまった丸ボタン）でも同じ。自動スクロールの端は、隠れた所を除いて数える（§3.4）。

---

## 4. データ互換

### 4.1 保存の形（手書きは変えない）

- 新しいページ id・マス名・線の項目・保存の形を作らない。`v` と書き出し `tegaki-app-export` v1 を上げない（K-5）。移行は無い。
- 新しい鍵（UserDefaults）も無い（予定の取り消しの枠・選び・手書きの数えはメモリの中だけ）。App Privacy（データの収集なし）は変わらない。
- 予定の変更は端末の「カレンダー」（EventKit）に入り、アプリの保存には入らない。手書きを予定の id に結び付けて保存する所は無い（`Persistence`・`InkModel` に eventId は 0 件【事実: grep】）。
- 「指でも書く」の描きかけの線は、(a)(b)（§3.7）なら台帳に入らないので保存も墓標も無い。墓標（今と同じ形、`InkPage.deleted`、`TegakiKit/Sources/InkModel/InkPage.swift:127-142`）が付くのは、「ここに予定を作る」を押して点を消した時（今の `.removeStrokes` と同じ形で、↶ で戻る。§3.6）と、(c) の R4-L のときだけ。

### 4.2 K-1〜K-11 とこの版での当てはめ

規則の正文は [M7_PLAN.md](M7_PLAN.md) §1.3（:96-127）。

| 規則 | 1.5 での当てはめ |
| --- | --- |
| K-1 `allday` で始まる名前を使わない | 新しい名前を作らない |
| K-2 同じ id の線を別のマスへ付け替えない | 1.5 は手書きを動かさない（予定の上の手書きは元の時刻に残る）。1.5.1 で効く（新しい id ＋ 墓標、投げなわ移動と同じ） |
| K-3 1 つのページに 2 枚のキャンバスで書かない | 浮かせた箱・つまみ・メニューは書く物ではない（SwiftUI の重ね）。キャンバスは 1 枚のまま |
| K-4 マスの意味を変えない | 変えない |
| K-5 線に項目を足さない、`v`・v1 を上げない | **効く**。予定の取り消しはメモリの中だけ。墓標が出るのは「ここに予定を作る」を押した時（今の `removeStrokes` と同じ形、↶ で戻る、§3.6）と §3.7 の (c) のときだけで、どちらも今の形 |
| K-6 伸びる欄は一覧から外す | 変えない |
| K-7 互換テストは古い版の本物のコードで | **効く**。凍結の `InkCanvasView`（と R4-L のときの `InkLedger`）を変えるので、関門 2（保存のバイト、§4.6）と互換の相手の数（§4.4）で、手書きのバイトが変わらないことを示す。新しい fixture は作らない |
| K-8 古い端末での見え方を新機能の文に | **効く（文だけ）**。予定の変更は EventKit 経由でどの版の端末にも届く。手書きは元の時刻に残る、と新機能の文に書く（§7.4） |
| K-9 線の予算は持ち主のページで | 線は増えない（P-3 D の点は今も書いている点） |
| K-10 名前に `\|` と `~` を使わない | 写真モードの見本の予定 id（`DemoEventBook` の写しの id）にも使わない（例 `demo-7-copy-1`） |
| K-11 週の始まりとページ | **効く**。横に動かす日は列から決める（`dayAt` の形）。1 ページの道の端の列は、月曜始まりなら日曜、日曜始まりなら土曜。横つなぎの週の境目も週の始まりで変わる。テストは両方の始まりで（§5.4・§5.5） |

### 4.3 カレンダーのデータの安全の決まり（E-1〜E-10。0i-23）

予定は本人の本物のカレンダー（iCloud・Google・家族と共有）で、ほかの端末と人にも届く。次の決まりを、作る役・見直しの目・変異の全部で守る。

- **E-1 はっきりした操作の後だけ書く**: 書くのは、指を離した（移動・つまみ）・メニューを選んだ（複製・削除の確かめの後）・繰り返しの問いで「この回だけ」を選んだ・読み上げの操作を実行した（「削除」は確かめの画面で「削除」を押した後）・「取り消す」か ↶ を押した、の後だけ。持ち上げただけ・動かしている途中・メニューを開いただけ・2 本目の指や Pencil や手のひらで取り消した・UIKit が触れ方を取り消した（アプリが後ろへ・システムの身ぶり）・紙の外のボタンで画面が取り消した・問いが答え無しで閉じた、では書かない。
- **E-2 1 つの操作で保存は 1 回**（`commit: true`）。丸めた差が 0 で日も同じ（`EventDrag.moved`・`resized` が nil）か、新しい位置が元と同じなら書かない。
- **E-3 時刻だけを書く**: 移動とつまみは `startDate`・`endDate` だけ（`apply` を通さない）。題名・場所・メモ・カレンダー・通知・出席者・URL・繰り返しの規則・時間帯は 1 字も変えない（単体テストで、保存しない `EKEvent` のほかの項目を前後で比べる）。
- **E-4 書く前に最新を読み、持ち上げた時と比べる**: 編集の画面と同じ `fetched` のオブジェクトは使わず、ストアから新しく読んだ、layout id がちょうど同じ 1 件に書く（0 件・2 件以上なら書かない）。`event.refresh()`。偽（消えた）なら書かない。`calendarItemIdentifier`・`occurrenceDate`（繰り返しのとき）・開始・終了が持ち上げた時の値と同じでなければ書かない（`EventMoveRules.mayWrite`。ほかの端末や家族の変更を古い値で上書きしない）。書けるか（`allowsContentModifications`）と主催者と出席者を、保存の直前にもう一度見る（§3.10）。
- **E-5 失敗したら手元を戻す**: 保存が投げたら `event.rollback()`、箱は元の場所へ（画面の上だけ）、エラーのトースト。`EKEventStore.reset()` は呼ばない（ほかの変更を捨てないため）。失敗した編集の画面の値（今の `update` は戻さない）を、指の操作の保存が一緒に書かないことは E-4 の「新しく読んだオブジェクト」で守る。
- **E-6 自動のテストは本物のカレンダーに書かない**: UI テストと写真は写真モード（`--screenshot-mode`）だけで走り、写真モードは EventKit を一度も呼ばない（許可も求めない）。書き込みは `--screenshot-event-writes` のメモリの見本（`DemoEventBook`）だけ。単体テストは保存しない `EKEvent`（`EKEvent(eventStore:)` に `save` を呼ばない）と、純粋な関数・偽の口だけ。**`EKEventStore.save`・`remove` をテストから呼ぶコードを作らない**（見直しの目が `grep` で確かめる）。
- **E-7 取り消しが書くのは「元の開始・終了」だけ**、しかも今の値が自分の書いた値のままのとき（`mayRestore`）。違えば書かない。複製の取り消しは写しを消す（写しの時刻・題名・場所・メモ・URL・カレンダー・終日が書いた値のままのときだけ。編集の画面でその写しを保存・削除したら枠を捨てる）。予定の枠は 10 分かアプリが後ろへ行った時に捨てる。削除の取り消しは無い。指の操作では「以降すべて」を使わない（問い 2 の既定。`move` に span の引数が無く、いつも `.thisEvent`。0i-56）。
- **E-8 書けない時は書かない**: 閲覧専用・読む許可が無い・書けるカレンダーが無い・主催者が自分でない・出席者がいる・終日・日をまたぐ・長さ 0、では書かない（今の 3 つの口の確かめに、主催者・出席者と時間軸の決まりを足す）。
- **E-9 ドラッグの途中の読み直し**: ドラッグ中に EventKit が変わっても書かない（E-1）。離した後の保存は、持ち上げた時の値と比べて同じときだけ（E-4）。
- **E-10 本人の確かめは試しの予定で**: 確かめ表（§9）は、本人にカレンダーのアプリで作っていただく**共有していない新しいカレンダー「てがきテスト」**（iCloud）の中に作った試しの予定だけを、先の月（例: 2027 年 6 月）の週で動かし、最後の行でカレンダーごと消していただく。お使いの予定と、ご家族と共有のカレンダーは動かさない（作る・動かす・消すたびに家族の端末へ知らせが届くため）。招待された予定・購読の予定の行は、長押しして**動かさずに離す**だけにする（離した位置が元と同じなら書かない）。繰り返しの試しの予定には終わりの日を付ける。動かしてしまったら「取り消す」か ↶。

### 4.4 互換の相手と fixture（変えない）

- 相手は足さない（1.0・<1.1.1>・1.2.3・1.3・1.4.3 の fixture のまま）。新しい fixture は作らない: 1.5 は手書きの保存の形を変えず、新しい線の形も作らない。
- 1.4.4 の V の数（compat-v1.0 の数の行 **131** 行: compat10 750、compat-span real 750（`EXPECTED_MIN` 718）、span-compat（compat-span-143）150/150/150/166、span-compat（compat-span）274/274/278/310、Real10/Real123/Real13 4/4/5【事実: `docs/R1_4_4.md` の基準の表】）が 1 つも変わらない。

### 4.5 凍結のデータのコード（`tools/compat10/DATA_1_1.sha256`、20 行）と R4（0i-22）

**1.5 で変えてよい行は 1 行目（`Sources/TegakiCalendar/Ink/InkCanvasView.swift`）だけ**（R4）。2〜20 行目は 1 バイトも変えない。**ただし 2 行目（`Ink/InkLedger.swift`）は R4-L の条件のときだけ**（§3.7 の (c)。リードが決めて記録する）。3 行目 `InkOverlayView`・6 行目 `InkTouchObserver`・8 行目 `PencilInteraction` は触らない設計にした（浮かせた絵とメニューは画面の SwiftUI、Pencil は今の `touchObserved` で受ける）。前例: 1.4.1 は 1 行目を 2 回、1.4.3 は 1 回作り直した（R1_4_1_CONTRACT §5.4・§16.4、R1_4_3_CONTRACT §8.4）。

**R4 の許す行の全部**（ab07342 の行番号。新しい型と純粋な部分は `Ink/EventPress.swift` に置き、1 行目には「つなぐ行」だけを書く）:

| # | 場所 | 足す・替える | 中身 |
| --- | --- | --- | --- |
| R4-1 | `InkCanvasView` の引数（今の最後の引数 `onZoomFitChange`（:260）の後。memberwise init なので、宣言の順が呼び出しの引数の順になる。2 つの呼び出しはどちらも `onZoomFitChange` で終わる、`CalendarRootScreen.swift:1437-1441`・:3259-3263） | 足す | §2.1 の 7 つ（どれも既定値つき） |
| R4-2 | `Coordinator` の状態（:385-600 の並び） | 足す | `eventPressRecognizer`・`eventSelectionPan`（`private(set)`）、`EventPressTracker`、`lastPencilUpAt`、`holdForEvent` の前の値と紙の知らせの印（`eventPaperWaiting`） |
| R4-3 | `attach`（:684-760）の認識器を付ける所（:713-725 の後） | 足す | 2 つの認識器（`EventPress.swift` の子のクラス）を `canvas` に付け、delegate を Coordinator に。認識器が手のひらの守りに使う Pencil の状態（`pencilsDown`・`lastPencilUpAt`）を読む閉包を渡す |
| R4-4 | `syncRecognizers()`（:860-903） | 足す | 2 つの `isEnabled`（§3.2 の止める条件） |
| R4-5 | `update` の `drawingPolicy`（:954） | 替える（1 行） | `parent.allowFinger && parent.eventSelection == nil ? .anyInput : .pencilOnly` |
| R4-6 | `applyPending()` の頭（:1040、`if spanState != nil { applyPendingSpan(); return }` の前） | 足す（2 行） | `if parent.holdForEvent { return }`（待ちの印は消さずに残す。`requestApply` からも、`penDidLift` の落ち着き待ちの Task（:1929）・`endSettleWaitForTesting`（:2774）の直接の呼び出しからも、ここで止まる）と、`defer` で `eventPaperWaiting` なら `.paperApplied` を次の turn に送る（`deliverNextTurn`、:1580） |
| R4-6b | `update(from:)`（:1013-1014 の近く） | 足す（1〜2 行） | `holdForEvent` が真 → 偽になったら `eventPaperWaiting = true` と `requestApply()` |
| R4-7 | delegate（:1845-1875） | 足す | `gestureRecognizerShouldBegin`（長押しが成立する時の当て直し、§3.3。ほかの認識器には今と同じ真）、`shouldRecognizeSimultaneously` で長押しと `canvas.drawingGestureRecognizer` と canvas の子のビューの指を取る認識器のすべて（canvas 本体の pan・pinch は除く、§3.2）、`shouldBeRequiredToFailBy`（または `shouldReceive`）で `eventSelectionPan` とスクロール（§3.2）。名前を挙げる: `eventPressRecognizer` と `eventSelectionPan` の両方に手のひらの守り。**今の行の答えは 1 つも変えない** |
| R4-8 | `touchObserved`（:1984-2016） | 足す | `.up(.pencil)` で `lastPencilUpAt`、`.down(.pencil)` で `EventPressTracker.pencilTouched` と予定の操作の取り消し、2 本目の指で予定の操作を取り消す |
| R4-9 | 新しい線のふるい: 1 ページの道（`screenNewStrokes` の所、:2063-2097。:2087 の後・:2097 の前）と**横つなぎの道**（`applyBandDrawing` :3568-3580 の `screenNewStrokesInBand` の後・`applyCanvasChange` の前。窓のずらし・決め直し :3381・:3412 もここを通る）、**窓を閉じる `detachSpan`**（:2823-2827 の `screenNewStrokesInBand` の後） | 足す | 1 つの関数（`EventPress.pressStrokeIds` を使う）を 3 か所から呼ぶ: §3.7 の (b)（その長押しの指の線 1 本だけを、履歴を作らずにキャンバスから外す。(a) で足りると分かれば外す行は足さない）と、§3.6 の `.pressStrokes(ids)` を送る行（こちらは (a)(b) に関わらず足す） |
| R4-10 | スクロール・倍率の知らせ（`onViewportChange`・`onSelectionChange` を送る所） | 足す | 浮いている・選んでいる間の `.overlay(EventOverlayGeometry)`（縦だけのスクロールでも送る） |
| R4-11 | `isAtRest`（:3344-3352）（`isBandMoving` :3336-3339 は Z が読んで要れば） | 替える（1 行） | `parent.holdForEvent` の間は偽 |
| R4-12 | 自動スクロールの時計 | 足す | `CADisplayLink` を始める・止める行（速さと次のこまは `EventPress.swift` と `EventDrag.autoScrollSpeed`） |
| R4-13 | 読み上げ | 足す | `eventSpoken` か倍率が変わったら `canvas.accessibilityElements = parent.makeEventElements(parent.eventSpoken, zoom, canvas)`。`eventSpoken` が空のとき（写真モード）と probe のとき（:748-754）は触れない |
| R4-14 | `detach()`（:832-850） | 足す（1〜2 行） | 押した指の操作（浮いている・つまみ・ドラッグ）が残っていれば `.cancelled(.window)` を次の turn に送り、`EventPressTracker` を空にする |

- **触らない**: 保存・merge・同期・墓標・台帳の行、`applyPending` の R4-6 の頭の 2 行の外・`applyPendingSpan`・y の補正、等倍の行、`paperSpan(for:focus:)`、`fingerTapped`・`removeDots`、`tapRecognizer`・`doubleTapRecognizer` の作り（:396-411）と関係（:718・:725）、`blockedInputRecognizer`、`probeValue()`（0i-24）、帯の手のひらとゲート（:2473-2572）。
- **R4-L（条件つき）**: §3.7 の (a)(b) が S0'' の試し（§8.1）か D1 の通しの run で効かないと分かったときだけ。`InkLedger.swift` に「直前に `applyCanvasChange` で足した線の id を渡すと、履歴の歩を作らずに墓標にする」関数を 1 つ足す（`removeStrokes` の形を写し、`push(undo:)` を呼ばない）。呼ぶのは R4-9 だけ。2 行目の書き直しは R4 と同じ手順。R4-L を入れたら確かめ表の全部の行をやり直す（§8.5）。

**手順**（R1_4_3_CONTRACT §8.4 の 1〜6 と同じ形。D1b の Z の 1 つの commit）:
1. 同じ commit で表の 1 行目（R4-L のときは 2 行目も）を書き直す。新しい値は commit で決まり、記録に書く。
2. 手元で `tools/l10n/lint-skip.txt` から `InkCanvasView.swift` を一時的に外して `python3 -I tools/l10n/lint.py` が OK、元の 20 行に戻す（`git diff` が空）。**新しい文のキーを凍結のファイルの中だけで使わない**（lint の L-8 から見えないため。読み上げの字は `Paper/EventAccessibility.swift`、トーストとメニューの字は画面のファイルで使う）。
3. `docs/R1_5.md` の D1b に: commit、替えた行の全部（実際の行番号）、1 ページの道と横の道のどちらが通るか、その行を通る今のテストの名前。
4. **行の見直しの前に緑**（役の枝の速い道で見られる物と、通しの run でしか見られない物を分ける。`compat-v1.0` は `r15-w-*` では走らない、`build.yml:2401` の形）:
   - **D1b（Z の枝の速い道、Build and test）**: 凍結の表の段（`TESTS_1_2_3` 8・`TESTS_1_3` 29・`TESTS_1_4_1` 16・`TESTS_1_4_2` 15・`TESTS_1_4_3` 19・`FIXTURES_1_3` 37・`FIXTURES_1_4_3` 9 が 1 字も同じ）、関門 2（§4.6 の 3 つの単体テスト）、ピン留めの `InkCanvasViewTests`（`testTapRecognizersAllowSimultaneousDrawing` :589-600・`testFingerTapGraphOnAnIPhoneYearPage` :731 を含む）・`InkCanvasSpanTests`・`InkCanvasWidthCentreTests`・`InkCanvasSpanZoomResetTests`（凍結の表）と `DuoFoldTests`（凍結の表には無いが、キャンバスを読むので同じく）がそのまま緑。
   - **D1 の通しの run**: 互換の相手（§4.4。compat-v1.0 の数の行 131 が 1 つも変わらない）と、UI テスト。
5. リードが diff を 1 行ずつ見て、記録に「リードの決定」として書く。本人には最後の報告で知らせる。
6. `build.yml:515` の段の名前を「Data code frozen (re-based in 1.4.1, 1.4.3 and 1.5)」に直す（C。同じ commit でなくてよい）。

- ピン留めのテストが 1 つでも結果を変えたら、テストは直さず R4 の行を直す。直せなければ止めて契約を直す（**1.5 では例外 (d) を作らない**、0i-22）。

### 4.6 保存のバイト（関門 2）

- `InkLedgerTests.testLedgerWritesTheCompatShapes`（`Tests/TegakiCalendarTests/InkLedgerTests.swift:1054`）・`ScreenshotModeTests.testDemoPagesMatchCompatFixtures`（`ScreenshotModeTests.swift:646`）・`SpanSessionTests.testSpanSessionWritesTheCompatSpanShapes` が、作り直さずに今の fixture と 1 バイトも同じ（1.4.4 と同じ 3 つ）。`--screenshot-event-writes` と `--screenshot-drag` は既定オフで、引数なしの demo は 1 バイトも変えない。D0・D1・V の通しの run で見る。違えば止める。

---

## 5. テスト

新しいテストは新しいファイル。時間を待つテストは `TestSleeper`（差し替えられる時計、`InkCanvasView.swift:228-230` の `clock`・`sleep`）。新しい UI テストの待ち方は「期限の後にもう 1 回読む・回数で数える」形（R1_4_2_CONTRACT §1.5）。2 本指の UI テストは作らない（R1_4_3_CONTRACT.md:1326）。結果と run の番号を `docs/R1_5.md` に書く。

### 5.1 凍結のテストの表（1 字も直さない。0i-22）

| 表 | 行 | 1.5 が触れる所に近いテスト | 1.5 で |
| --- | --- | --- | --- |
| `TESTS_1_2_3` | 8 | `InkCanvasViewTests`: タップと描画の関係（:589-600）、finger-tap graph（:731。canvas の子のビューの認識器だけを調べる、:741）、`probeValue` の字（:2531-2643）。`CalendarRootScreenTests`: `GatedAction` 19（:77）、`ToastView.duration == 3`（:346-347）。`ScreenshotModeTests`: demo の比べ（:646） | そのまま通る【推定】。新しい認識器は canvas 本体に付き、タップの関係は変えない。`GatedAction` の種類・トーストの数・demo は変えない |
| `TESTS_1_3` | 29 | `InkCanvasSpanTests`（帯のゲート :763-764）、`ScreenPathsSpanTests`（画面の字 :1994-2001）、`SpanGuideSeenSpanTests`（`guide.close()` 3 つ、:264-268）、`StageTwoNoticeSpanTests`（`ToastMessage` の行の数 :54-60）、`EventStoreModelSpanTests`（`EventStoreModel(defaults:screenshot:)`、:90-132） | そのまま。新しい引数は最後に、`guide.close()` は足さない、`ToastMessage` の今の init と値は変えない |
| `TESTS_1_4_1` | 16 | `InkCanvasWidthCentreTests`・`InkCanvasZoomResetTests`・`InkCanvasSpanZoomResetTests`・`ZoomFitWiringTests` ほか（`DuoFoldTests` はどの凍結の表にも無い。§4.5 の手順 4 で別にそのまま緑を見る） | そのまま |
| `TESTS_1_4_2` | 15 | `ColorPanelWiringTests`（画面の字） | そのまま |
| `TESTS_1_4_3` | 19 | `StickyHeaderMonthYearTests`（月の札。§1.5 の ko・zh の条件）・`SpanSessionMonthYearTests` ほか | そのまま（ko・zh の札が断言されていたら、札は 1.5 で替えない） |
| `FIXTURES_1_3`・`FIXTURES_1_4_3` | 37・9 | — | 変えない |
| `DATA_1_1`・Compat10 の `FROZEN` | 20・11 | コード（§4.5） | 1 行目だけ R4（R4-L のとき 2 行目も） |

- **落ちたら**: 凍結のテストが 1 つでも落ちたら、テストは直さずコードを直す。直せなければ止めて、契約を直す（例外 (d) は 1.5 では作らない）。

### 5.2 凍結していないテストの書き直し（0i-25）

- 1.5 で書き直す必要のある凍結していないテストは、**今は見つかっていない**【推定（コードの読み）】。作る役は、自分の変える型を読むテストを `grep -rn` で洗い出し（例: `drawingPolicy`・`ToastMessage`・`ToastView`・`EventStoreModel`・`EventKitService`・`AllDayBandView`・`StickyHeaderView`・`syncRecognizers`・`isAtRest`・`requestApply`）、落ちる見込みの物を D1 の前に `docs/R1_5.md` に挙げる。
- 書き直すときの決まり（R1_4_4_CONTRACT §5.2 の形）: 名前を挙げたテストだけ、**消さない**、確かめの数を減らさない、1.5 の確かめを足す、自分の commit、リードが 1 行ずつ見る。書き直した物は 1.5.1 の守りの表に入れる。

### 5.3 1.4.4 のテストの守りの表 `tools/span/TESTS_1_4_4.sha256`（0i-25）

- **D0**: 1.4.4 で足した 7 ファイル（`git diff --name-status ebf8e8b b12b648 -- Tests TegakiKit/Tests TegakiKit/Sources/KitChecks` の新しいファイル【事実】）を b12b648 の blob から作る（C）: 単体 5（`FixedRowsTests`・`InkCanvasFixedRowsTests`・`PDFFixedRowsTests`・`ScreenshotModeOverflowTests`・`SpanSessionFixedRowsTests`）、UI 2（`FixedRowsUITests`・`FixedRowsShotsUITests`）。1.4.4 で書き直した 4 ファイル（`SpanSessionMonthYearTests`・`InkCanvasMonthYearTests`・`PDFMonthYearTests`・`PaperSpanMonthYearTests`）は、もう `TESTS_1_4_3` の 19 行に入っている。
- build.yml の `TESTS_1_4_3` の段（:578）の後に、同じ形の段「1.4.4 tests frozen (1.5)」。凍結の OK は 164 → **171**【計算】。
- `FixedRowsShotsUITests` を凍結しても、1.5 の予定の写真はこのファイルに足さない（新しいファイル `EventShotsUITests`、§6.5）。

### 5.4 Kit（`TegakiKit/Sources/KitChecks/EventDragChecks.swift`、新しい。役 K）

- KitChecks の表のテスト。この Mac の `swift build` と KitChecks で、CI の前に通す。
- **`moved`**（差を丸める形、0i-54）: 9:00〜10:00 を 37 分下へ → 9:30〜10:30、**10:07〜11:07 を 3 分下へ → nil（動いていない）**、**10:07〜11:07 を 15 分下へ → 10:22〜11:22（端数を保つ）**、**10:07 の月曜を火曜へ（縦の差 0）→ 火曜の 10:07**、月曜を 7 分下へ・同じ日 → nil、23:30〜24:00 を下へ → 動かない（24:00 を越えない）、0:10〜0:20（10 分の予定）を 15 分上へ → 0:00〜0:10（長さは元の 10 分）、月曜 → 水曜（日を替えて時刻は同じ）、夏時間の日（例: 2027-03-28 の Europe/Berlin、2027-03-14 の America/New_York）の 1:30〜3:30 の動き（開始は壁時計、長さは秒）、`deltaMinutes` が NaN・無限（nil）。
- **`resized`**: 終わりを 15 分単位の差で、**10:07〜11:07 の終わりを 2 分 → nil**、最短 15 分、0:00〜24:00、反対の端は動かない、開始を終わりより後へ引いても最短 15 分で止まる。
- **`draft`**: 15:07 を押す → 15:00〜16:00、指を 16:31 へ → 15:00〜16:30、指を 14:10 へ（上）→ 14:15〜15:00 の形（入れ替え）、23:40 を押す → 23:30〜24:00、最短 15 分。
- **`liftable`**: 終日、23:00〜24:00（持ち上げる）、23:00〜翌 1:00（持ち上げない）、24 時間ちょうど・超える、**長さ 0（10:00〜10:00 → `.zeroLength`）**。
- **`day`・`minute`**: 週の列（月曜始まり・日曜始まり。K-11）、紙の左右の外は端の列、時刻の列（x < 64）は 1 列目、24 時の下（週のメモ）は 1440、日のページは x に関わらずその日。
- **`target`**: 窓 1 ページのとき今の `eventRange` と同じ日（`SpanChecks.swift:811-833` の形）、窓の境目の左右、窓の外は端のページ、週と日の両方、日曜始まりの窓。
- **`autoScrollSpeed`**: 44 で 0、0 で最大、負の距離（指が端の外）も最大、単調。
- KitChecks の数は D1a の後に増える（基準 42,389、閾値 42,330 は 1.4.4 のまま。新しい数と閾値を D1a の前に C が宣言する）。

### 5.5 新しい単体テスト（アプリ）

**単体テストで確かめられる物の限り**（0i-59）: `StandInTouch`（`InkCanvasViewTests.swift:2447-2468`）は自作の `InkTouchObserver` に送るための物で、認識器の `touchesBegan` を直接呼んでも UIKit の gesture environment は動かず、`UILongPressGestureRecognizer` の時間による成立も、認識器どうしの勝ち負け（失敗の要求・同時）も起きない（凍結のテスト自身が「private な待ちはここでは見えない。本物は UI テストで」と書く、:725-727）。そこで単体テストは、(1) 純粋な関数（`pressAllowed`・`pressStrokeIds`・`EventPressTracker`）の表、(2) delegate の答え（`shouldRecognizeSimultaneously`・`shouldBeRequiredToFailBy`・`gestureRecognizerShouldBegin`）を直接聞くこと、(3) 認識器の子のクラスの `admits(_:otherTouches:)`（`touchesBegan` が呼ぶ判定）と、Coordinator のハンドラを直接呼ぶこと、に限る。「選んだ予定を長押し無しで動かす／その外ではスクロールする」「1 つの `pressBegan` に 1 つの `ended` か `cancelled`（本物の触れ方で）」「長押しが PencilKit の部品と取り合わない」は `EventDragUITests`（§5.6）で見る。

| 役 | ファイル（新しい） | テスト | 直しが無いと（変異、§5.8） |
| --- | --- | --- | --- |
| E | `EventKitServiceMoveTests.swift` | 保存しない `EKEvent` に `setTimes` を当て、`startDate`・`endDate` だけが変わる（題名の前後の空白・空の場所の字・メモの末尾の空白・URL・終日・カレンダーが前後で同じ。`apply` の trim が当たらない）。`copyFields` が題名・場所・メモ・URL・終日・時刻・時間帯を写し、**通知は写しの別のオブジェクト**（`copy.alarms?.first !== source.alarms?.first`、相対の秒は同じ）、出席者・繰り返しを写さない。`layoutId` の作り方。書いた後の id の決め方（繰り返しでなければ `calendarItemIdentifier@<書いた開始の秒>`、繰り返しの回なら `occurrenceDate` の秒） | ME1 |
| E | `EventMoveRulesTests.swift` | `canDrag` の表（§3.9 の 9 行と答えの順。`EventFacts` を作って当てる。出席者のいる自分の予定 → `.hasAttendees`、長さ 0 → `.zeroLength`）、`menu(for:readOnly:)` の表（招待・書けない → 開くだけ、出席者 → 開く・複製、日をまたぐ → 3 つ）、`mayWrite`（同じ・開始が 1 秒違い・終了が違い・`occurrenceDate` が違う・`calendarItemIdentifier` が違う・nil）、`mayRestore`（移動: 同じ秒・1 秒違い・消えた・nil。複製: 時刻が同じで題名かメモが違う → 偽）、`exactMatch`（毎日の繰り返しの見本で前後 1 日に 3 回ある → id がちょうど同じ回だけ、0 件・2 件 → nil） | ME2・ME3・ME5・ME7・ME8・ME9 |
| E | `EventStoreModelMoveTests.swift` | 写真モード（`screenshot: true`）で `--screenshot-event-writes` 相当の見本: `move`・`duplicate`・`delete` が見本を替え、`reload` の後の `events` と `revision` に出る。**`events(from:to:allDayOnly:)`（横つなぎの窓の読み）の答えにも出る**。見本の無い写真モードは今と同じく何もしない。**どの道でも `EventKitService` の書く口を呼ばない**（写真モードの道は `service` に触れない形にし、`#if DEBUG` だけの書き込みの数え（static）が 0 のままであることを確かめる。`EventKitService` は final class で差し替えの口が無い、`EventKitService.swift:15`。形は E が決めて記録） | ME4・ME6 |
| E | `DemoEventBookTests.swift` | 写しの id（K-10 の字を含まない）、元の demo は 1 バイトも同じ（`demoEvents(for:)`） | — |
| Z | `EventPressTests.swift` | `pressAllowed` の表（Pencil が触れている、離して 1.0 秒・1.6 秒、時計が戻った、`majorRadius` 31・33、**`otherTouches` 0 と 1**）。`EventPress` の数（0.5・0.7・10・1.5・32）。`pressStrokeIds` の表（触れた時刻から 0.05 秒・0.2 秒、触れた点から 8 pt・14 pt、Pencil が触れていた → 空、2 本の候補 → 決まりに合う 1 本だけ）。**`EventPressTracker` の表**: 手のひらが触れる → 0.2 秒で Pencil → 0.6 秒たって成立の時 → `pressBegan` 0（`pencilTouched`）、成立の時に Pencil が下りたまま → 0、成立の後に `majorRadius` が 33 → `.cancelled(.palm)`、認識器が `.cancelled`（UIKit の取り消し）→ `.cancelled(.inactive)` が 1 回・`.ended` は 0 回、`began` のたびにちょうど 1 つの `ended` か `cancelled`、`detach` → `.cancelled(.window)`（§14.32 で 68 pt）（§14.34 で 0.2 秒は取る側。行を足した） | MZ1・MZ8・MZ9 |
| Z | `InkCanvasEventPressTests.swift`（凍結の `InkCanvasViewTests` の rig の形を写す。凍結のテストには触れない） | 2 つの認識器が `canvas` に付き、canvas の子のビューには無い（finger-tap graph の調べの外）。**「finger-press graph」**: 凍結の finger-tap graph と同じ形で、canvas と子のビューの指を取る認識器と長押しの「同時」の答えをログ（`finger-press graph:`）に出し、子のビューの指を取る認識器と `drawingGestureRecognizer` のすべてと同時、canvas 本体の pan・pinch とは同時でない、と断言する。タップ・ダブルタップの答えが今と同じ（`testTapRecognizersAllowSimultaneousDrawing` の 6 つを新しい rig でも）。`syncRecognizers` で無効になる時（重ね描きの道具・投げなわの選び・`eventPressMode == .off`・消しゴムで指でも書く）。**手のひらの配線**: `eventPressRecognizer` と `eventSelectionPan` の `admits`（`touchesBegan` が呼ぶ判定）が、Pencil が触れている／離して 1.0 秒／`majorRadius` 33／もう 1 本の触れ方があるときは偽、ふつうの指 1 本なら真。`gestureRecognizerShouldBegin` が成立の時に当て直す（Pencil が下りた後 → 偽）。`eventSelection` がある間 `drawingPolicy == .pencilOnly`、無ければ今の値。**`holdForEvent` の間**: `requestApply` も、「指でも書く」オンで End の後の落ち着き待ちの終わり（`endSettleWaitForTesting`）も紙を当てない（待ちの印は残る）、偽に戻すと当てて `.paperApplied` が 1 回、`isAtRest` が偽。1 ページの道でも `lastPencilUpAt` が書かれる。Pencil が触れると `.cancelled(.pencil)`。選んだ予定の `selectedDrag`・`handle` の最中に 2 本目の指・Pencil → `.cancelled`。`detach()` で押した操作が残っていれば `.cancelled(.window)`。**ハンドラを直接呼んで**（状態は `UIGestureRecognizerSubclass` で置く）`began` に `ended` か `cancelled` が 1 つ。`.pressStrokes` が、線が台帳に入った後に 1 回だけ、1 ページの道と横つなぎの両方で来る。(b) を入れたときは、長押しの指の線が台帳に入らず `ledger.canUndo` が変わらないことと、**外してはいけない物**（ふるいの時間の中に書いた Pencil の線・ほかの指の線は台帳に残る）を、**1 ページの道と横つなぎの両方**で（§14.32 で 68 pt）（§14.33 で 1 本足す） | MZ2・MZ3・MZ4・MZ5・MZ6・MZ7 |
| S | `EventDragControllerTests.swift` | 偽のモデルで: 持ち上げ → 動かす → 離すで `move` がちょうど 1 回、同じ所・丸めた差 0 で離すと 0 回、**2 本目の指・Pencil・手のひら・`.cancelled(.inactive)`・`.cancelled(.window)` で 0 回**、**選んだ予定の `selectedDrag`・`handle` の最中に 2 本目の指 → 0 回**、**浮かせた後に画面の `show`（紙の外のボタン）→ `.cancelled` の扱いがちょうど 1 つ・書き込み 0・`holdForEvent` が偽**。繰り返し → 問い →「この回だけ」で 1 回（`.thisEvent` しか無い）・「キャンセル」で 0 回・**問いが答え無しで閉じた → 0 回・hold が偽**。動かせない予定（§3.9 の表）でメニューの並び。閲覧専用の止め（§3.9 の表の 5 行、`GatedAction` の種類で。**移動も複製も**）。**保存の後に選びが解ける**。`holdForEvent` が真なのは浮いている・ドラッグの最中・問い・保存の途中だけで、選んでいるだけの間は偽。取り消しの枠: 「取り消す」で `mayRestore` が真なら元へ 1 回、偽なら 0 回とトースト。↶ の順: 書いた後に予定 → ↶ は予定、予定の後に書いた → ↶ は手書き（手書きの数え）。枠を捨てる時（§3.11。**10 分**・アプリが後ろへ・**編集の画面でその予定を保存・削除**）。**複製 → 写しを編集の画面で保存 → ↶ で削除 0 回**。複製の取り消しは写しの削除。削除は枠を作らない。選んでいる間の ↶ は先に選びを解く。「ここに予定を作る」: 「指でも書く」オンで動かさずに離した時だけ出る、`.pressStrokes(ids)` の id を持ち、押すと `.removeStrokes(ids)` と作成の画面（開始は 15 分に切り下げ、1 時間）、id が来ないときは 0.5 秒待って点を消さずに開く。「指でも書く」オフの空いた所: 仮の枠（`EventDrag.draft`）、離すと作成の画面で、書き込みは 0 回。**問い 3 の切り替えの定数（`EventFeatures`、§8.5）から期待を引く** | MS1・MS2・MS3・MS5・MS6・MS7・MS8・MS9・MS10 |
| S | `ToastActionTests.swift` | `ToastView.duration == 3`・`errorDuration == 6`・`actionDuration == 10`・`lineLimit == 3`（今の値のまま）、`ToastMessage(text:)` の `action` は nil、action のあるトーストだけボタンが別の要素 | MS4 |
| S | `ScreenPathsEventTests.swift` | 横つなぎの `eventAt` が `ScreenPaths.tapTarget` と同じ答え（予定の id。日付・「+n件」は nil）。行き先が `eventTarget` のページと列、窓の端で留まる、問い 1 で B のとき（と落とし所 1 を回したとき）は元のページに留まる。月曜・日曜始まり | MK4 |
| S | `AllDayBandMenuTests.swift` | 帯のバーのメニューの並び（書ける自分の予定は 3 つ、**招待された予定・書けないカレンダーは「開く」だけ、出席者のいる予定は「開く」「複製」**）、閲覧専用の止め、タップは今のまま `onBarTap`、読み上げの字（`barLabel`）は今のまま | — |
| S | `StickyHeaderKoZhTests.swift`（ko・zh の札を替えたときだけ） | ko「10월」・zh-Hans/zh-Hant「10月」、ほかの言葉は今の答え | — |
| V | `EventAccessibilityTests.swift` | 名前（ja・en・de の時刻のある予定と終日）、週・日・月・年のレイアウトから要素の数と矩形（紙の矩形 × 倍率）、操作の並び（動かせる時刻の予定は 6、**招待された予定・書けないカレンダーは「開く」だけ、出席者のいる予定は「開く」だけ**、日をまたぐ・月・年の書ける自分の予定は「開く」「削除」）、要素の入れ物が canvas（container でない）、操作がつながる口を呼ぶ、**「削除」の操作は確かめの画面を開くだけで、削除の口を直接呼ばない** | MV1・MV2・MV3 |

- 速い道の単体テストの組（`build.yml:841` の正規表現）に、上の新しいクラスを 1 つずつ名前で足す（C）。

### 5.6 UI テスト（U）

| ファイル（新しい） | 道 | テスト |
| --- | --- | --- |
| `EventDragUITests.swift` | ui-tests の iPhone 17（「指でも書く」YES）と、**fixed-rows-shots のジョブの iPad 13**（NO。iPad 13 をもう起こしているジョブに置く、§6.1。0i-26）。ログ `event-drag UI:` | `--screenshot-mode --screenshot-page week --screenshot-event-writes --screenshot-probe`（`--screenshot-span on` と `off` の両方）。見本の予定を `press(forDuration:thenDragTo:)`（`EraserAndBelowDayUITests.swift:489-499` の前例）で 1 時間下へ → 状態の要素 `events.state`（`--screenshot-event-writes` のときだけ出る、予定の id と時刻の並び）が新しい時刻、トーストの「取り消す」がある → 押すと元へ → もう一度動かして ↶ → 元へ。動かさずに離す → 「開く」「複製」「削除」→ 複製で 2 件 → 写しを削除（確かめを押す）。つまみで長さ。**選んだ予定を長押し無しで動かす（`press(forDuration: 0.05, thenDragTo:)`）→ 動く／選んだ予定の外から同じ指の動き → 紙がスクロールし、予定は動かない**（スクロールより先に取る形の本当の確かめ、§3.2）。**iPhone: 動かした後と、動かさずに離した後に、probe の `pk` と `ink` が押す前と同じ**（`Uf` と `E` の後に 1 秒後とさらに 2 秒後の 2 回読む、§3.7）。iPhone の通しの run で、長押しが PencilKit の部品と取り合わずに成立すること（`press` で浮いて `events.state` が替わる）。iPhone の空いた所の長押し → 「ここに予定を作る」→ 押すと作成の画面と `pk` が元へ。押さないと 5 秒で消え、`pk` は 1 増えたまま。iPad の空いた所の長押し → 作成の画面に時刻。iPad 13 縦の一覧で右にのぞく次の週へ運ぶ（問い 1 の既定。`--screenshot-span on`）。日のページで縦。月のページで長押し → メニュー、動かない。帯のバーの長押し → メニュー。閲覧専用（`--screenshot-readonly`）で動かない・案内かトースト（確かめ表には入れない。§9 の表の後）。日曜始まり（`--screenshot-week-start sunday`）で 1 本。**問い 3 の切り替えの定数から期待を引く**（回した部分のテストは、定数がオフなら「出ない」を確かめる形）（§14.33: つまみの前に PencilKit のメニューが無いこと） |
| `EventShotsUITests.swift` | §6.5 の写真のジョブ（fixed-rows-shots の新しい段） | §6.5 の写真（`--screenshot-drag` の状態で開いて撮る） |

- 写真モードの書き込みは `DemoEventBook` だけ（E-6）。Pencil・手のひら・2 本指・トラックパッドは XCUITest で作れないので、本人の確かめ表に残す（§9 の手のひらの行 9〜14・23・24・27、`docs/M7_PLAN.md:446`）。
- 既存の UI テストは、長押しをしないので答えは変わらない見込み【推定】。長押しの時間（0.5 秒）より長く押して離す既存のテスト（`press(forDuration:)`）があれば、U が `grep` で挙げ、答えが変わるかを D1 の前に記録する。
- 写真モードでは読み上げの要素を作らない（§3.14）ので、既存の UI テストと写真の XCUI の木は 1.4.4 と同じ大きさ。

### 5.7 そのまま通すテストと基準の数

- 凍結の表の全部（§5.1）と `TESTS_1_4_4` の 7 ファイル。KitChecks（1.4.4: 42,389、閾値 42,330。1.5 で増えた後の数を宣言）、Kit のテスト 369、compat-v1.0 の全部、関門 2。
- 1.4.4 の V の数（基準。`docs/R1_4_4.md` の V の節、run 46435922519）: 単体 **1,135**（飛ばし 2・失敗 0）、Kit のテスト **369**、UI tests (iPhone) **101**、iPad 13 の Palette UI の段 **6**（飛ばし 1）、同期の繰り返し **4,000**、凍結 OK **164**、lint L-2 **532** keys・L-6 **4,617**。1.5 の新しいテストと新しいキーの分だけ増える（L-2 は 18 増えて **550** keys、L-6 は 18 × 9 ＝ 162 増えて **4,779** の見込み【推定】。C が D1 の前に lint の数え方で確かめて宣言する。1.4.4 から送られた comment と pt-BR の替えは数を変えない見込み）。数は D1 の前に宣言し、run で書く。

### 5.8 変異（`r15-q-m1`。取り込まない。0i-36）

- 落ちるはずのテストの表 `tools/mutations/m1-expected.tsv`（変異の枝にだけ置く）を run の前に書き、頭に変異ごとの場所（ファイル:行）と書き換える字を書く。**落ちたテストが表とちょうど同じなら ○**。表を書く前に、変異した関数を読むテストを `grep -rn` で洗い出して足す。UI テストは速い道で走らないので、`r15-q-m1` の変異は単体テストか KitChecks で捕まる物にする（UI の変異は下の MU1 を別の枝で）。全部を 1 つの枝に入れると先に落ちる物が後の物を隠すので、その組み合わせは記録して受け入れる（1.4.3・1.4.4 と同じ）。

| 変異 | 中身 | 落ちるはずの物（少なくとも） |
| --- | --- | --- |
| MK1 | `EventDrag.moved` が差を 15 分に丸めない | `EventDragChecks`（KitChecks） |
| MK2 | `moved` が 24:00 を越える | `EventDragChecks` |
| MK3 | `liftable` が 23:00〜24:00 を日をまたぐと言う | `EventDragChecks` |
| MK4 | `EventDrag.target` が窓の行き先のページを見ない（元のページのまま） | `EventDragChecks`・`ScreenPathsEventTests` |
| MK5 | `moved` が差でなく、動かした後の絶対の時刻を 15 分に丸める（10:07 を 3 分 → 10:00） | `EventDragChecks` |
| MK6 | `liftable` が長さ 0 を `.yes` と言う | `EventDragChecks` |
| ME1 | `setTimes` が `apply` も通す（題名を trim） | `EventKitServiceMoveTests` |
| ME2 | `canDrag` が主催者を見ない | `EventMoveRulesTests` |
| ME3 | `mayRestore` がいつも真 | `EventMoveRulesTests`・`EventDragControllerTests` |
| ME4 | 写真モードの `move` が見本に書かない | `EventStoreModelMoveTests` |
| ME5 | `canDrag` が出席者を見ない | `EventMoveRulesTests` |
| ME6 | 写真モードの `move` が `EventKitService` の書く口も呼ぶ（書き込みの数え） | `EventStoreModelMoveTests` |
| ME7 | `mayWrite` がいつも真 | `EventMoveRulesTests` |
| ME8 | `exactMatch` が最初の候補を返す（同じ `calendarItemIdentifier` の別の回） | `EventMoveRulesTests` |
| ME9 | 複製の `mayRestore` が時刻だけを比べる | `EventMoveRulesTests` |
| MZ1 | `pressAllowed` が Pencil を離した後の 1.5 秒を見ない | `EventPressTests` |
| MZ2 | `drawingPolicy` が `eventSelection` を見ない | `InkCanvasEventPressTests` |
| MZ3 | `applyPending` の頭の待ち（R4-6）を外す（`requestApply` の道と、落ち着き待ちの道の両方） | `InkCanvasEventPressTests` |
| MZ4 | `isAtRest` が `holdForEvent` を見ない | `InkCanvasEventPressTests` |
| MZ5 | (b) のふるいを外す（(b) を入れたときだけ。1 ページの道と横つなぎの両方） | `InkCanvasEventPressTests` |
| MZ6 | `eventSelectionPan` が `pressAllowed` を見ない | `InkCanvasEventPressTests` |
| MZ7 | `eventPressRecognizer` の `touchesBegan` が `pressAllowed` を呼ばない | `InkCanvasEventPressTests` |
| MZ8 | 成立の時の当て直しが `pencilTouched` を見ない | `EventPressTests`・`InkCanvasEventPressTests` |
| MZ9 | `EventPressTracker` が認識器の `.cancelled` を `.ended` として扱う | `EventPressTests` |
| MZ10・MZ12〜MZ14 | 手のひらの数と大きさの判定（§14.32 で 68 pt。変異は §14.32 の 8） | §14.32 の 8 の表 |
| MS1 | ↶ が手書きの数えを見ない（いつも予定を先に戻す） | `EventDragControllerTests` |
| MS2 | 繰り返しの予定を問い無しで書く | `EventDragControllerTests` |
| MS3 | 閲覧専用で「複製」を止めない | `EventDragControllerTests` |
| MS4 | `actionDuration` が 3 | `ToastActionTests` |
| MS5 | 閲覧専用で「移動」を止めない | `EventDragControllerTests` |
| MS6 | `.cancelled(.secondFinger)` で `move` を呼ぶ | `EventDragControllerTests` |
| MS7 | 保存の後に選びを解かない | `EventDragControllerTests` |
| MS8 | 選んだ予定のドラッグの最中の 2 本目の指で取り消さない | `EventDragControllerTests` |
| MS9 | 編集の画面の保存で取り消しの枠を捨てない | `EventDragControllerTests` |
| MS10 | 問いが答え無しで閉じた時に後片付けをしない（hold が真のまま） | `EventDragControllerTests` |
| MV1 | 読み上げの名前が時刻を言わない | `EventAccessibilityTests` |
| MV2 | 要素を container に付ける | `EventAccessibilityTests` |
| MV3 | 読み上げの「削除」が確かめを通さずに削除の口を呼ぶ | `EventAccessibilityTests` |

- **UI の変異 MU1**（`r14-duo-m1` の前例、`build.yml:124`）: 取り込まない枝 `r15-alt-mu1`（名前に `q-` も `w-` も入れず、その枝の build.yml で ui-tests のほかのジョブを外す。`r144-alt` の形、`build.yml:5625`）で、§3.7 の (a) の `drawingGestureRecognizer` の切り直し（と (b) を入れたときはふるい）を外し、`EventDragUITests` の iPhone の `pk`・`ink` の確かめが落ちることを 1 回の run で記録する。D1m の中で、通しの run と重ならない時に。
- 表と違うテストが落ちたら理由を書く（R1_4_2_CONTRACT §6.4 と同じ形）。変異は合わせて 38（`r15-q-m1` の 37 と MU1）。

---

## 6. CI と写真

### 6.1 CI の道（0i-26）

- **枝の配線（D0、C）**: `r15` の名前を、`r144` を足したのと同じ所に足す（`grep -n 'r144' .github/workflows/*.yml` で 30 か所【事実】。C は全部を挙げ、`r15` を足した所を記録する）。`branches-ignore` に `r15-duo*`、速い道 `QUICK` に `r15-quick`・`r15-q-*`・`r15-w-*`、`MUTATIONS` に `r15-q-m1`、ジョブの `if:` の速い道の字（`r144` の字がある所の全部）、compat-v1.0 の `if:` は形が違うので `(startsWith(github.ref_name, 'r15-q-') && github.ref_name != 'r15-q-m1')` の形（R1_4_4_CONTRACT.md:460）、言語の写真の段の枝の並び（:4734 の近く）に `r15`、`duo.yml` に `r15-duo*`、`ja-baseline.yml` の `FILE=`。`r13`〜`r144` の名前は残す。どの字も `r15-` で始まる形（`startsWith(github.ref_name, 'r15-q-')` など）か `== 'r15'`・`== 'r15-quick'` で書く（`'r15'` だけを `startsWith` の頭にすると、後の版の `r150` などにも当たるため）。C は配線の後に、枝の名前の表（`r15`・`r15-quick`・`r15-q-m1`・`r15-q-x`・`r15-w-s`・`r15-alt-a`・`r15-alt-mu1`・`r15-duo1`・`r15-duo2`・`r144`）で、どのジョブが走るかを確かめて記録する（`r15-alt-*` は速い道でなく、その枝の build.yml でほかのジョブを外して ui-tests だけを走らせる。`r144-alt` の形、`build.yml:5625`。外すときは `needs` も外す、`docs/R1_4_4.md:242`）。
- **写真を撮る枝に `q-` を付けない**: `r15-q-*` と `r15-w-*` は速い道で、写真の段とジョブが走らない。
- 速い道の単体テストの組（`build.yml:841` の正規表現）の 2 つ目の並び `^(…)$` に、§5.5 の新しいクラスを 1 つずつ名前で足す。
- **ui-tests**（:1922、上限 80 分、段 :2261 は 65 分）: iPhone 17 に `EventDragUITests` を足す。ログの grep（:2284）に `event-drag UI:` を足す。**iPad 13 の行き先は ui-tests に足さない**（ui-tests が延びると、その終わりを待って始まる compat-v1.0 と、その後の span-shots-my・fixed-rows-shots が同じだけ遅れ、通しが延びる。1.4.4 の V では compat-v1.0 は UI tests の終わりの約 5 分後に始まった、`docs/R1_4_4.md:516`）。
- **fixed-rows-shots**（:5627、上限 95 分、1.4.4 の V で 33.4 分。compat-v1.0 の後に走り、iPad 13 をもう起こしている）に 2 つの段を足す: 「Event drag UI on an iPad (1.5)」（`EventDragUITests` を iPad 13 で。iPad の予定の操作（「指でも書く」オフ・空いた所の長押し・のぞく次の週へ運ぶ）は iPad でしか見られないため）と「Event shots (1.5)」（§6.5）。9 つ目のジョブは作らない（compat-v1.0 の後に並ぶ待ちを増やさないため）。ジョブの上限は 120 分に上げる見込み（下の見込み）。
- D0 で `TESTS_1_4_4` の段（§5.3）。凍結の段の名前（:515）は R4 の後に（§4.5 の 6）。
- **段の上限の直し（D0、C。V で `.github` を替えずに済むように）**: 1.4.4 の V で余りが 10 分を切った段（`docs/R1_4_4.md:514` の Blank の Memo paper shots 22.08 / 30 分、Localized の撮る段 52.05 / 55 分、Localized XCUI の余り 8.93 分、Palette の余り 9.68 分）の上限を、完了した attempt の長さ ＋ 15 分以上に上げる。1.5 で増える見込みの段（ui-tests の段 :2261 と job :1927、fixed-rows-shots）も、下の見込みで上げる。上げた数と理由を `docs/R1_5.md` に書く。
- **Localized の撮り直しの守り（D0、C）**: span-shots-my の「シミュレータの止まりの一覧」と「端末を再起動して撮り直す」形（span-shots-my の撮る段にある物）を、Localized の撮る段にも足す（1.4.4 で無かったため 2 回余計に回した、`docs/R1_4_4.md:498`）。足しても写真の数（l10n 80）と名前は同じ。

**CI の長さの決まり（§6.1 の書き直し。1.4.4 の V の読み `docs/R1_4_4.md:516-517` を受け継ぐ）**:
- この決まりは **C が D1 の前に宣言する作りの決まり**で、V で測って記録する。V の関門ではない。超えたら記録とリードの決めで扱い、黙って V をやり直さない。
- **測り方**: ジョブごとに「終わりまで走った attempt の長さ」（打ち切られた attempt は数えない）と、その attempt の待ちの始まり。通しの長さの見込みは「compat-v1.0 の後に並ぶジョブの、待ちの始まり ＋ 終わりまで走った長さ」のいちばん遅い物。基準は 1.4.4 の V（run 46435922519）の、各ジョブの終わりまで走った attempt（Blank 120.7・span-shots (1.3 app) 114.6・Localized 69.9（撮り直しの attempt 6・7 は 69.1・63.35）・Build and test 61.7・span-shots-my 70.07〜107.5・UI tests 34.8・fixed-rows-shots 33.4・compat-v1.0 20.0 分）。
- **守ること**: (1) どのジョブも、終わりまで走った attempt が上限より 10 分以上短い。(2) 通しの長さの見込みが 1.4.4 の見込み ＋ 30 分を超えない。
- **1.5 の見込み**【推定】（「compat-v1.0 の始まり ＋ 後ろのジョブの長さ」で数える）: Build and test は新しい単体テスト（約 180 本）と KitChecks の分で ＋5〜10 分（約 70 分 / 160）。UI tests は iPhone の `EventDragUITests` 約 12 本で ＋10 分（約 45 分 / 80。段は 65 → 70 に上げる見込み）。compat-v1.0 は UI tests の終わりを待って始まるので、その始まりが約 10 分遅れる。fixed-rows-shots は iPad の `EventDragUITests` 約 10 本（＋15〜20 分）と予定の写真の段（＋10〜15 分）で約 60〜70 分（上限 95 → 120）。いちばん遅いのは今と同じく compat-v1.0 の後の写真のジョブ（span-shots-my 70〜107 分、Blank）で、通しは 1.4.4 の見込みより約 10 分長い見込み（決まり (2) の ＋30 分の中）。fixed-rows-shots が 70 分を超えると、span-shots-my より後に終わりうるので、V で測って記録する。
- **通しの run を 2 つ同時に走らせない**。macOS のジョブは同時に 5 つまで（`build.yml:4899` の注）。**D1・V の通しの run の間は、役の速い道（`r15-w-*`・`r15-q-*`・`r15-quick`）を push しない**（5 つの枠を取り合い、通しの写真のジョブの始まりが遅れるため）。`r15-alt-*`・Duo・変異も、通しの run の後に。

### 6.2 J-4 の基準と違ってよい所（0i-28）

- 新しい基準 `tools/l10n/ja-baseline-ref-1.5.txt` = `b12b64846220f0f90087751c81a0c31201373e9b`（ビルド 34）。`ja-baseline.yml` の `FILE=` をこれに。前のファイルは記録として残す。
- 合否は、同じ UTC の日に撮り、2 つの env.txt の Xcode と実行環境の版が同じ組でだけ決める（R1_4_3_CONTRACT §12.2）。決め 7・8・9 の読み方を使う（`docs/R1_4_3.md`）。
- **D0**: 違ってよい強い差は `ipad13-portrait-sheet-info.png` の版の字（「1.4.4 (1)」→「1.5 (1)」）だけ。除く行は **1568–1670**（1.4.3・1.4.4 の宣言と同じ。字は y 1607–1637）。「1.5 (1)」は「1.4.4 (1)」より短いので、字の右の端が変わる（行は同じ）。S0' で 1.4.4 の V の `screenshots` で測り直して書く。
- **機能の commit（D1〜D2）**: 違ってよい所は **無い**。J-4 の 77 枚は、どれも長押しをしない止まった画面で、1.5 の新しい物（浮かせた箱・つまみ・メニュー・ボタン・トーストのボタン）は出ない（引数なしの写真モードは 1.4.4 と同じ）。ツールバーの ↶ の押せる・押せないも、予定の枠が無ければ今と同じ。**ほかの強い差が出たら止める**。
- 新しい写真（§6.5）は `screenshots` に入れない（片側だけの写真で `compare_shots` が落ちる、R1_4_2_CONTRACT §7.1）。

### 6.3 関門 3（紙の領域）

- 既定の写真の `toolbar: paperArea=` の値の組（14 行）、span-shots-app の状態の行 71 本、span-shots-my の帯 22 行（same=no 0）、`header room:` の UI 8 行・Blank 10 行、`zoom: reset` 36 行が、**基準の run 46435922519** と同じ（`docs/R1_4_4.md` の V の節）。

### 6.4 変わる写真と変わらない写真

| 写真 | 1.5 で | わけ |
| --- | --- | --- |
| J-4（`screenshots` 77 枚） | D0 の版の字だけ | §6.2 |
| l10n（80 枚）・言語の写真（60 枚） | **ko・zh の月の札を替えたとき**（§1.5）、ko・zh-Hans・zh-Hant の横つなぎの月の写真が変わる。**pt-BR の訳の替え**で、pt-BR の設定 › ページ の写真（脚注）と月の案内の札の写真が変わる。数は同じ。C が D1 の前に、変わる写真の名前を挙げて宣言する | §1.5 の 1.4.4 から送られた物 |
| fixed-rows-shots（8 枚・PDF 1） | 同じ。**新しい予定の写真（§6.5）が足される** | §6.5 |
| blank-paper（43）・span-shots-my（46・PDF 1）・memo-paper（16・PDF 1）・palette（33）・span-shots-app（64・PDF 1）・Duo（16） | 同じ | 止まった画面は変えない |
| 店の写真（store-shots） | 撮らない・変わらない（0i-35） | 止まった画面は変えない |

### 6.5 新しい写真（J-4 の組の外）

- **予定の操作の写真**（`EventShotsUITests`、`--screenshot-drag`。fixed-rows-shots の新しい段「Event shots (1.5)」）: `ipad13` と `iphone69` の縦で、
  - 週の予定を持ち上げた所（浮かせた箱・時刻の札・元の場所の覆い）: 両方。
  - 選んだ所（つまみとメニュー「開く」「複製」「削除」）: 両方。
  - 移動の後の「予定を移動しました」＋「取り消す」: 両方。
  - iPad の空いた所の長押しの仮の枠: `ipad13`。
  - iPhone の「ここに予定を作る」: `iphone69`。
  - 日のページで持ち上げた所: `iphone69`。
  - 月のページの長押しのメニュー: `ipad13`。
  - 合わせて **10 枚**（持ち上げ 2・選び 2・トースト 2・iPad の仮の枠 1・iPhone の「ここに予定を作る」1・日の持ち上げ 1・月のメニュー 1。数と名前は D1 の前に C が `docs/R1_5.md` に書き、段の「N expected」の行に）。**写真は `--screenshot-drag` の状態で開いて撮る形だけ**（XCUITest の `press(forDuration:thenDragTo:)` は 1 回の呼び出しで最後まで送り、押している途中では返らないので、長押しの途中で止めて撮ることはできない。0i-24）。リードが目で、浮かせた箱・つまみ・メニューの字が写っていることを確かめる（自動では落とさない。`ok=no` は警告）。問い 3 で回した部分の写真は撮らない（数を宣言し直す）。
- **「前」の写真は撮らない**（新しい操作なので、前は今の画面そのもの。「前」の写真のための `r15-alt` は作らない。`r15-alt-a`・`r15-alt-mu1` は試しと UI の変異のための取り込まない枝で、写真は確認ページに使わない）。
- **確認ページの写真の出どころ**（1.4.3・1.4.4 の D3 の決まり）: 確かめた run（V）と、同じコードの Duo の run の物だけ。

### 6.6 店の写真（1.5 では撮り直さない。週と日は 1.5 の前に撮り直す。0i-35）

- 1.5 の機能のためには店の写真を撮り直さない（止まった画面は同じ。長押しの途中の画面を店の写真にするかは、言っていただければ後の版で考える）。
- ただし本人の 12/2 の言葉（§1.2 の 5）で、**週と日の写真を、23 時の下の自由メモが見える画面に撮り直す**。これは 1.5 を待たず、枝 `r15-w-memoshots`（写真モードの見本の手書きと `store-shots.yml` の週・日の撮り方だけ。使う人の画面は変わらない）で撮り、確認ページで本人に見せ、1.4.4 の公開の後に 11/25 と同じ PPO の道（`asc-ppo/ppo141.py` を 1.4.4 向けに直した道具。本人の言葉 3 つ）で店のページに当てる。`r15-w-memoshots` は D0 の前か D1 の前に `r15` へ `--no-ff` で入れ、1.5 の `store-shots.yml` も同じ撮り方にする。
- Connect の新しい版 1.5 は、その時の店のページ（新しい週・日の写真）を引き継ぐ。D4 の `submit15.py check` で、全部のロケールの写真が、その時の公開中の版と同じ数・同じ checksum であることを読み戻す。

### 6.7 控え（S0'）

- 1.4.4 の V の run 46435922519 の成果物（`screenshots`・`span-shots-my`・`blank-paper`・`l10n-screenshots`・`span-shots-app`・`span-shots-app-languages`・`palette-shots`・`memo-paper-shots`・`fixed-rows-shots`・env。撮り直した attempt の物を含む）と、Duo の run 46492587976 の `duo-shots`、`r144-alt` の run 46500762923 は、**上げた時から 7 日で消える**（`retention-days: 7`）。12/7〜12/8 ごろに消える見込み【推定】。S0' で `gh api` で各成果物の `expires_at` を読み、いちばん早い日を `docs/R1_5.md` に書く。**D0 の run を読む前に** `~/.local/share/tegaki-backup/<日付>/r15-base/` へ控え、`unzip -t` で確かめる。関門 3・§6.2 の行の測り・§6.4 の比べに使う。

---

## 7. 文字・訳・App Store

### 7.1 アプリの文（新しい 18 キー。0i-29）

**新しい文（`app-U.json`、12 キー。足す役 S）**:

| キー | ja | 注 |
| --- | --- | --- |
| `event.menu.open` | 開く | 長押しのメニュー・読み上げの操作 |
| `event.menu.duplicate` | 複製 | 長押しのメニュー |
| `toast.event.moved` | 予定を移動しました | 「取り消す」付き |
| `toast.event.resized` | 予定の時間を変えました | 「取り消す」付き |
| `toast.event.duplicated` | 予定を複製しました | 「取り消す」付き |
| `toast.event.undo` | 取り消す | トーストのボタン（↶ の「元に戻す」`toolbar.undo` とは別の字。GLOSSARY §9 で訳を分ける） |
| `toast.event.undone` | 元に戻しました | 取り消しの後 |
| `toast.event.changedElsewhere` | ほかの所で予定が変わっていたため、変更しませんでした | 移動の前の比べ（§3.10 の 4）と取り消しの比べ（§3.11）の両方 |
| `toast.event.cannotMove` | この予定は変更できません | 書けないカレンダー・招待された予定 |
| `toast.event.useEditor` | この予定は、編集画面で変えてください | 日をまたぐ・長さ 0・出席者のいる予定（§3.4・§3.9。1 つのキーで 3 つを言う） |
| `event.createHere` | ここに予定を作る | P-3 D のボタン |
| `event.drag.recurring` | この回だけ動かします。ほかの回は、編集画面で変えられます。 | 指で動かした繰り返しの予定の問いの文（題は今の `recurrence.title`）。問い 2 で B なら「この回だけ動かしますか？ 以降すべてに適用しますか？」に替え、今の `recurrence.message.save` を使い回してこのキーは作らない |

**新しい文（`app-P.json`、6 キー。足す役 V。V が S より先に足す、§8.3）**:

| キー | ja | 注 |
| --- | --- | --- |
| `event.spoken.timed` | %1$@から%2$@、%3$@ | 読み上げの名前。%1 %2 は時刻、%3 は題名 |
| `event.spoken.allDay` | 終日、%@ | 読み上げの名前 |
| `event.action.earlier` | 15分早く | 読み上げの操作 |
| `event.action.later` | 15分遅く | 同 |
| `event.action.previousDay` | 前の日へ | 同 |
| `event.action.nextDay` | 次の日へ | 同 |

**使い回す今の文**（ja・jaSha1 は同じ。新しいファイルから使うときは `where` に足す）: `event.delete`「削除」（メニュー・読み上げ）、`event.cancel`「キャンセル」、`event.deleteConfirm`「この予定を削除しますか？」、`recurrence.title`「繰り返しの予定です」、`recurrence.thisEvent`「この回だけ」、`recurrence.futureEvents`「以降すべて」（問い 2 で B のとき）、`recurrence.message.delete`、`toast.event.deleted`「予定を削除しました」、`toast.readOnly`、`event.error.*`（失敗のトースト）。

- 足す時: V は D1v、S は D1c（V を取り込んだ後の commit）で、ja と 9 の言葉の**仮の訳**を書いて足し、`build.py` で `Localizable.xcstrings` を作り直す（§2 の外れ）。D2 で X が GLOSSARY に照らして訳し直す（**アプリのキーの訳し直しは、V と S をまとめの枝に取り込んだ後に始める**。`translations/*.json` に 3 つの役が触れるので、時期を重ねない。§8.1）。
- 問い 3 で一部を回したときも、キーは消さない（回した部分のコードは 1 つの定数で切り、キーを読むコードは残るので、L-8 の「使われないキー」に当たらない。§8.5）。
- **アプリのコードに日本語の字を書かない**（L-1）。時刻の字は `DateFormatter`（アプリの言葉の短い時刻の形）で作り、新しいキーにしない。浮かぶ時刻の札「10:15〜11:30」は箱の `timeText` と同じ作り（新しい文は無い）。
- **凍結のファイルの中だけでキーを使わない**（§4.5 の手順 2。L-8 から見えない）。
- 新しいキーの字の幅: de・fr・pseudo（2 倍の字）でメニューとトーストのボタンが切れないこと（L-12 は警告だけなので、`ToastActionTests` と写真で見る）。

### 7.2 1.4.4 から送られた文の 3 件（0i-30。§1.5）

1. ko・zh の月の札: 新しいキーは無い（`PageNavigation.title` の月の部分の作り方）。条件は §1.5。
2. pt-BR の「na … na」: `tools/l10n/translations/pt-BR.json:1438`（`settings.page.span.footer`）、:1574・:1578（`span.guide.month.*`）の訳だけ。X が直し、R が元を見ずに逆翻訳、判定の 2 役。
3. 設定 › ページ の脚注の comment: `app-U.json:1839` の「（承認の後、日付をここに書く）」を「本人が 2026-11-30 07:08 に確認ページで承認（1.4.3）」に。`Localizable.xcstrings:20597` は `build.py` で作り直す。comment だけなので訳し直さない（jaSha1 は同じ、R1_4_3_CONTRACT.md:969-972）。
- どれも `tools/` と `Sources` の中なので **V より前に**入れる。

### 7.3 訳と逆翻訳（X・R）

- GLOSSARY を先に直す（X）: 新しい **§9「1.5 の語」**（今の最後は §8、`docs/i18n/GLOSSARY.md:397`）: 長押し・持ち上げる・つまみ・複製・取り消す（↶ の「元に戻す」と分ける）・この回だけ・変更できない予定・ここに予定を作る・読み上げの操作の名前（15分早く など）。その言語の Apple のカレンダーの語に近づける（例 en「Duplicate」「Undo」）。
- 9 言語の訳（X）→ 元を見ない逆翻訳（R、`docs/i18n/back/app-1_5.md`・`store-1_5.md`・`store-1_5-en.md`）→ 判定の 2 役 → `docs/i18n/REVIEW.md` の**新しい節 22（アプリ）・23（店と Web）**（今の最後は §21、`docs/i18n/REVIEW.md:3838`）を作り、× を 0 に。
- 確かめ: `lint.py`（L-1〜L-14）、`build.py --check`、`baseline.py --check`、CI の「Localized bundle check」（`build.yml:699`）、testflight の「Every word of the app in ten languages」（`testflight.yml:106`）。**確かめた run（V）より前に**済ませる。
- 今あるキーの ja を替えない（替えると jaSha1 が替わり 9 言語の訳し直し、L-6）。

### 7.4 新機能の文（16 ロケール。0i-31）

**案**（D2 で訳と逆翻訳。確認ページで全部の行を見せ、「この内容で入れてよい」は全部の組み合わせに効く。M7_PLAN §4.3 の案（`docs/M7_PLAN.md:597-604`）を P-3 D・P-11 A・問いの既定に合わせて直した）:

> ・カレンダーの予定を指で動かせるようになりました。週・日のページで予定を指で長押しし、そのまま上下に動かすと時刻を、左右に動かすと日を変えられます（横につないだページでは、となりの週や日へも運べます）。
> ・予定を長押しして指を離すと、「開く」「複製」「削除」を選べます。上下の丸い つまみ で長さも変えられます。月・年のページと、週・日の上の終日の欄でも、長押しで「開く」「複製」「削除」を選べます。
> ・空いている時間を指で長押しすると、その時間の入った予定の作成画面が開きます（「指でも書く」がオンのときは、指を離すと出る「ここに予定を作る」を押します）。
> ・動かした予定は、すぐ下に出る「取り消す」か、ツールバーの ↶ で元に戻せます。繰り返しの予定は「この回だけ」動かします。招待された予定や出席者のいる予定は、指では動かさず、編集画面で変えます。
> ・Apple Pencil は今までどおり書くためのものです。Pencil で書いているときと書き終えてすぐは、手のひらが予定に触れても予定が動かないようにしています。
> ・予定を動かしても、その上に書いた手書きは元の時刻に残ります。
> ・VoiceOver で、紙の上の予定を読み上げて、時刻を変えられるようになりました。
> ・予定の変更はカレンダーに保存されるので、ほかの端末やカレンダーのアプリにも届きます。手書きのデータは変わりません。

- 最後の点は K-8 の文（1.5 の形。手書きは変わらないので「両方の端末を新しい版に」は書かない）。
- **言い過ぎをしない**（R1_4_3_CONTRACT.md:1003・0e-28）: 手のひらの見分けは仮の数に頼るので「動きません」と言い切らず「動かないようにしています」。空いた所の長押しは作成の画面を開くだけで、保存するまで作らない。
- 問いの答えで替える所: 問い 1 で B なら 1 つ目の括弧を消す。問い 2 で B なら 4 つ目の後半を「繰り返しの予定は「この回だけ」か「以降すべて」を選べます」に。問い 3 で一部を 1.5.1 へ回したら、その文を消す（12/10 の決めの後に 1 通りだけ書く）。
- ja は `docs/store/ja/whatsnew.txt`、ほかは `docs/store/source-ja/whatsnew.txt`（ja ＋ 空行 ＋ AI の訳の断りの行）から 11 の訳（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）、en-GB・en-AU・en-CA は en-US の、fr-CA は fr-FR の写し（`docs/store/README.md:60-64`）。AI の訳の断りの行は今と同じ字。4,000 字まで（:30）。アプリの語（「指でも書く」「開く」「複製」「削除」「取り消す」「ここに予定を作る」「この回だけ」）は、その言語のアプリの訳と同じ字（X が GLOSSARY から写す）。契約の `>` の行を機械で写す。
- プロモーションテキストは、版を作った後に 16 ロケールとも読み戻し、空なら今の文を入れ直す（1.5 では文を替えない。版を待たずに替えられるので、言っていただいたときに。0i-62）。`docs/store/README.md` の新機能の文の表に 1.5 の行を足す。字の選びは `docs/store/PROPOSALS_1_5.md` にまとめる。

### 7.4.1 App Store の説明（16 ロケール。0i-62。第 2 版の後にリードが直した）

> **リードの直し（12/2）**: 本人の 12/2 の言葉（§1.2 の 5・6）で、説明は「1 行だけ」ではなく書き直す。ja は今 Connect にある 1.0/1.2 の字（`docs/store/ja/` に説明のファイルは無い。下の「ja は `docs/store/ja/description.txt`」は誤り）を、`r15-w-storetext` の `docs/store/source-ja/description-1.5-draft.txt`（自由メモ・メモ欄・2 本指の拡大と縮小・等倍のボタン・横つなぎ・iPhone の指・ペンの色・メモ欄の紙・利き手・ツールバーを足した下書き）に、下の 1.5 の 1 行を【1.5 で足す】の所に入れた字にする。ほかの 15 ロケールは `source-ja/description.txt` に同じ中身の行（自由メモ・拡大と縮小・横つなぎ・指で動かす）を足して X が訳し、R が逆翻訳する。宣伝文は 1.5 では替えない（1.4.4 の公開の後に `r15-w-storetext` の字で替える）。下の元の字は第 2 版の記録として残す。

- 説明（`description.txt`）は版を出す時にしか替えられない。今の ja の 7 行目は「・予定をタップして編集・削除できます。「＋予定」やなぞり書きで新しい予定を作れます。」（`docs/store/source-ja/description.txt:7`）で、1.5 の目玉の「指で予定を動かす」が載らない。**この 1 行だけ**を次に替える:

> ・予定をタップして編集・削除できます。指で長押しして、時刻や日、長さを変えることもできます。「＋予定」やなぞり書きで新しい予定を作れます。

- ja は `docs/store/ja/description.txt`、ほかは `source-ja/description.txt` の同じ行を X が 11 の訳にし（en-GB・en-AU・en-CA・fr-CA は今の写しの決まり、`docs/store/README.md:60-64`）、R が元を見ずに逆翻訳、REVIEW 23 で判定。**ほかの行は 1 バイトも替えない**（機械で比べる）。4,000 字・L-9 の決まり（`docs/store/README.md:20-40`）。確認ページで替わる 1 行を見せ、「この内容で入れてよい」に含める。D4 で Connect の版 1.5 の説明に入れて読み戻す（`asc15` の写し）。

### 7.5 審査メモ（`docs/store/review-note.txt`。英語が主で日本語の要約、4,000 バイトまで。0i-32）

- 今は **3,766 バイト**【事実: `wc -c`、12/2】。「What is new in 1.4.4」の段（828 バイト【計算】）を「What is new in 1.5」に入れ替え、日本語の要約（`--- 日本語の要約 ---` の下、434 バイト）の 1.4.4 の文を 1.5 の物に入れ替える。**ほかの段は 1 バイトも替えない**（機械で比べる）。
- 書くこと（英語。「What is new in 1.5」の段は 1,070 バイト、日本語の要約は 350 バイトで、入れ替えた後の全体は **3,951 バイト**【計算: 12/2 に今の `review-note.txt` の 2 つの段を下の字に入れ替えて `len(utf-8)` で数えた】。余りは 49 バイトしか無いので、アプリの en の字（"Use Finger"・"Undo"・"Create Event Here"）が D2 の訳で長くなったら、1 の「(Delete asks first)」の外の字から削る。アプリの en の字は D2 の訳に合わせる）:
  1. Events move with a finger. On week and day pages, touch and hold a timed event (0.5 s; 0.7 s with "Use Finger" on) and drag it up or down to change the time in 15-minute steps, or sideways to another day. It is saved once, when the finger lifts; "Undo" in the message or the toolbar's undo puts it back. Holding without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. With "Use Finger" off, holding an empty time opens the new-event sheet at that time (nothing is saved until Save); with it on, tap "Create Event Here" after the hold.
  2. Apple Pencil still only writes; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. Handwriting stays where it was written. Events change only after the user's own touch, within the full access already requested.
  3. To check (trial or subscription; in View Only, moving shows the purchase screen): add a timed event in the Calendar app, open its week page, hold it with one finger and drag it down. App Privacy stays "Data Not Collected".
- 2 の最後の文は、許可の説明の文を替えない（0i-34）代わりに、予定を書き換えるのは本人のはっきりした操作の後だけで、フルアクセスの許可の中のことだと審査の人に伝える 1 文。3 の括弧は、閲覧専用では「開く」だけが使え、動かすと購入の画面が出ること（`docs/store/review-note.txt:12` の閲覧専用と試用の説明と同じ）。
- 日本語の要約の案: 「指で予定を動かせるようになりました（週・日のページで長押しして時刻・日・長さを変える。開く・複製・削除のメニュー。取り消せる。Apple Pencil は書くだけ）。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」
- 入れ替えた後のバイト数を `docs/R1_5.md` に書く。4,000 を超えたら英語の 1 を短くする（ほかの段は替えない）。英語の新しい文は元を見ずに逆翻訳する。言い過ぎ（「X だけが変わった」の形、手のひらで「決して動かない」と言い切る形、空いた所の長押しで「予定を作る」と言う形）をしない（1.4.1 の 0e-28、R1_4_3_CONTRACT.md:1003）。
- 審査の人が予定を作れることは、今の「To test」の段（Calendar のアプリで予定を 2〜3 件）で足りる。

### 7.6 SUPPORT（日本語・英語。W。公開の日に Web へ。承認は確認ページの 1 回。0i-33）

- 最終更新の日（`docs/SUPPORT.md:7`・`SUPPORT.en.md` の同じ行。公開の日に、リードの段）。
- **新しい FAQ「予定を指で動かすには？」**（「Google カレンダーの予定を表示するには？」（`SUPPORT.md:47`）の近く。W が置き場所を決める）: 指で長押し（「指でも書く」オンは少し長め）、上下で時刻・左右で日（15 分ずつ、長さはそのまま。15 分に満たない動きでは変わらない。横につないだページではとなりの週・日へ）、端で紙が流れる、離すと保存、「取り消す」（10 秒）と ↶（動かしてから 10 分の間）、動かさずに離すとメニューとつまみ、複製・削除（削除は確かめてから）、空いた時間の長押しで作成の画面（「指でも書く」オンは「ここに予定を作る」）、繰り返しは「この回だけ」（「以降すべて」は編集画面で）、変えられない予定（購読・誕生日のカレンダー、招待された予定）、編集画面で変える予定（日をまたぐ予定、出席者のいる予定。出席者のいる予定は時刻を変えると出席者に知らせが届くことがあるため）、月・年・終日の欄はメニューだけ、Apple Pencil では動かない・手のひらで動かないようにしている（書き終えて少しの間は持ち上がらない）、予定の上の手書きは元の時刻に残る、VoiceOver の操作、マウス・トラックパッドでは動かせない、iPhone では持ち上げた時などに小さく震える（iPad は震えない）、予定の変更はカレンダーに保存されほかの端末・Google カレンダー・共有のカレンダーの相手にも届く、ほかの所で変えられていた予定は、動かす時も取り消す時も上書きしない。
- 既知の制限（:274 の節）に: 月のページ・終日の欄の予定は指で動かせない（メニューだけ）。終日の欄のメニューは Apple Pencil の長押しでも開く。予定を動かしても手書きは元の時刻に残る。マウス・トラックパッドでは動かせない。招待された予定と出席者のいる予定は指で動かせない。手のひらだけを先に予定に置いてじっとしていると、まれに予定が持ち上がることがある（そのときは「取り消す」か ↶）。
- 「**iPad と iPhone で版が違うと？**」（:224）に 1 文: 1.5 で動かした予定はカレンダーに保存されるので、古い版の端末にも動いた後の時刻で出る（手書きは変わらない）。
- 英語の `SUPPORT.en.md` も同じ所。新しい英文は元を見ずに逆翻訳する。
- `docs/PRIVACY.md:41`（「あなたが編集・削除した予定を反映するため」）と :42（「操作していないときに、勝手に予定を作ったり変えたりしない」）は 1.5 でも正しい（予定を動かすのは本人の指の操作の後だけ、§4.3 の E-1）ので変えない【事実（字の読み）】。`docs/TERMS.md` も変えない。
- Web: 手元の枝 `r15-legal` を、**1.4.4 の `r144-legal` の頭（b7e1261）から切る**（D2。1.4.4 の公開を待たない。`docs/R1_4_4.md:13`）。確認ページの SUPPORT の差は、1.4.4 の字（b7e1261）との差で見せる。**D4 の前に**、1.4.4 の `release144.py web` の後の Web main を読み、`r15-legal` をその上に載せ直して（違いは 1.4.4 の公開の日付の行だけのはず。違えばリードが解いて記録する）、Web main から早送りできることを確かめる。公開の日に早送りで送る。

### 7.7 許可の説明の文（変えない。0i-34）

- `NSCalendarsFullAccessUsageDescription`（`project.yml:92`、10 か国語は `Resources/InfoPlist.xcstrings:70`）は「表示し、手書きから予定を作るために使います…」で、「変更」には触れていない。1.5 は新しい許可も新しい説明の文も要らない（フルアクセスで、編集・削除は 1.0 から審査を通っている。`docs/PRIVACY.md:41`）。替えると 10 か国語・DESIGN §4.1・PRIVACY 付録 B（`docs/PRIVACY.md:129`、`project.yml:89-91` の「同じ文にしておく」約束）と、PRIVACY §3 の「何に使うか」（:38-41。複製と、手書きからでない作成に触れていない）をそろえて直し、プライバシーポリシーの Web のページも出し直すことになる（「公開の日に出すのは SUPPORT の 2 ページだけ」の約束に当たる）。そこで 1.5 では替えず、**審査メモの 2 に「予定を書き換えるのは本人の操作の後だけで、フルアクセスの許可の中のこと」と 1 文を入れる**（§7.5。指針 5.1.1(ii) は用途をはっきり書くことを求めるので、審査で目玉の「予定を動かせる」を強く言う版では指摘の見込みが上がる【推定】。戻されると 12/18 を越えうる）。審査で指摘されたら、そのときに替える（§8.5）。PRIVACY §3 の一覧に複製を足すかは 1.5.1 の契約で考える（§11.1）。

### 7.8 文書（リード）

- `docs/DESIGN.md`: §2.1（Pencil は書く、指は動かす・タップ）に「指の長押しで予定を動かす（1.5）」、§4（予定）に `move`・`duplicate`・主催者・取り消しの枠、E-1〜E-10 の要約。
- `README.md`: 新しいファイル（`EventDrag.swift`・`EventPress.swift`・`EventDragController.swift`・`EventDragOverlay.swift`・`EventHaptics.swift`・`EventAccessibility.swift`・`EventMoveRules.swift`・`DemoEventBook.swift`）と、指で予定を動かす操作の 1 行。
- `docs/M7_PLAN.md` §4: S0 でリードが 1.5 の行（規模・時期・契約を指す）を直し、頭に第 9 版の注（1.5 の時期の前倒し、§2.9.5 の「前後の週へは動かさない」を横つなぎでは運べる形にしたこと、§2.9 の古い行番号はこの契約の §1.6 を見ること）。

---

## 8. 段取り・役・出し方

### 8.1 段と目安の日（2026-12-02 00:00 JST 時点。`docs/R1_5.md` に実績を書いて直す）

**第 4 版（2026-12-04）**: 1.4.5 を先に出すため、この表の落とし所 1 から後の日（落とし所 1・V・D3・本人・直し・落とし所 2・D4・前ぶれ）は §15.1・§15.2・§15.3 の日で読む。1.4.5 の確かめた commit を V の前に入れる（取り込み 1）、CI の順は §15.7、V の数は §15.10。

CI の時間の見込み: build.yml は 1 回 2 時間前後（1.4.4 の V は attempt 1 で 120.78 分、終わりまで走った attempt で約 132〜170 分、`docs/R1_4_4.md:516`）。**通しの run を 2 つ同時に走らせない**。

**1.4.4 の公開との CI の順番**（0i-41。0h-39 と同じ形）:
- 1.4.4 を main にまとめる push（D5）で、main の build.yml の通しの run が起きる。1.4.4 が審査で戻されたときの `r144` の run も同じ。**1.4.4 の run が先**: それが走っている間は、`r15` の通しの run・Duo（`r15-duo*`）・変異（`r15-q-m1`）を起こさない。速い道（`r15-w-*`・`r15-quick`・`r15-q-*` の変異でない物）は Build and test だけなので起こしてよい。
- build.yml は ref ごとに `cancel-in-progress: true`（`build.yml:136-138`）。`r15` の通しの run が走っている間に `r15` へ push する記録の commit には、件名に `[skip ci]` を付ける。通しの run を起こしたいときは、push の頭をコードの commit（取り込みの commit）にする。

| 段 | 目安 | 中身 | 関門 |
| --- | --- | --- | --- |
| S0 | 12/2 午前 | この契約（3 つの目で見直して第 2 版）。`docs/R1_5.md` の骨組みと前もっての宣言（基準の数を 1.4.4 の V の run 46435922519 から写す、J-4 の違ってよい所、`TESTS_1_4_4` の 7 行、写真の変わる所と数、KitChecks・単体・UI・lint の増える数の見込み）。`docs/M7_PLAN.md` §4 の 1.5 の行。EU の決まりの読み直し（§1.5）。本人に §0 と 3 つの問いを平たく伝える | リードが契約を読む。記録がある |
| S0' | D0 の run を読む前（成果物は 12/7〜12/8 ごろ消える） | §6.7 の控え。`expires_at` を読む。§6.2 の行を控えで測る | 控えの数と大きさ、いちばん早く消える日を記録 |
| D0 | 12/2（1.4.4 の公開を待たない） | CI だけの commit（`r15`）: 枝の配線、J-4 の基準のファイル、`MARKETING_VERSION "1.5"`、`TESTS_1_4_4`（7 行）と段、段の上限の直し、Localized の撮り直しの守り。`Sources`・`TegakiKit`・`Tests` は b12b648 と同じ | 下の D0 の関門 1〜8 |
| S0'' | 12/2〜12/3（D0 の後、D1b の前） | **(a) の先の試し**（0i-61）: 取り込まない枝 `r15-alt-a`（D0 の上。名前に `q-` も `w-` も入れず、その枝の build.yml でほかのジョブを外して ui-tests だけを走らせる、`r144-alt` の形）に、(a) の最小の行（長押しの `.began` で `drawingGestureRecognizer` を切って入れ直す。予定の当たりは写真モードの見本の 1 件に決め打ちでよい）と UI テスト 1 本（iPhone 17、`-allowFingerDrawing YES`、`--screenshot-probe`。見本の予定を 0.9 秒押して動かして離し、`pk`・`ink` を `Uf`・`E` の後に 2 回読む）。1.4.4 の run が走っていない時に 1 回 | (a) で `pk`・`ink` が押す前と同じか（同じなら D1b は (a)、違えば (b) で作る、と D1b の前にリードが決めて記録）。(b) でも足りない見込みなら、この時点で R4-L をリードに上げる |
| D1a | 12/2〜12/3 | K（`r15-w-k`）: `EventDrag` と `EventDragChecks`（この Mac の KitChecks で緑にしてから）。E（`r15-w-e`、**K の最初の commit の上**。`canDrag` が `EventDrag.liftable` を使うため）: `move`・`duplicate`・`facts`・`find`・`EventMoveRules`・`DemoEventBook`・写真モードの 2 つの引数と、その単体テスト | 各役の枝の速い道が緑（または宣言した落ちだけ）。typecheck（DEBUG あり・なし） |
| D1b | 12/3〜12/4 | Z（`r15-w-z`、K・E をまとめた木の上）: 最初の commit は `Ink/EventPress.swift` の型だけ（凍結に触れない。`EventSpokenAction`・`EventSpokenItem` を含む。S と V がこの型の上で作れるように、0i-64）。次に R4（§4.5、1 つの commit）と `InkCanvasEventPressTests`・`EventPressTests`。(a) か (b) は S0'' の結果のとおり | **速い道の Build and test が緑**（R4 の手順 4 の「D1b」の段: 凍結の表の段・関門 2 の単体テスト・ピン留めのキャンバスのテスト）、リードの 1 行ずつの見直し。互換の相手と UI テストは D1 の通しの run で見る |
| D1v | 12/4 | V（`r15-w-v`、Z の型の commit の上）: `EventAccessibility`・6 キー（仮の訳。V が先）・`EventAccessibilityTests`。`CalendarRootScreen.swift` には触れない | typecheck（DEBUG あり・なし）。速い道 |
| D1c | 12/3〜12/5 | S（`r15-w-s`）: Z の型の commit の上で作り始める（`EventDragController`・`EventDragOverlay`・`EventHaptics`・`ToastView` の「取り消す」・帯のメニュー・`ScreenPaths` の行き先・ko・zh の札（条件つき）と単体テスト）。**画面のつなぎ（2 つの `InkCanvasView(` の新しい引数と、読み上げの 2 つの引数）・`handleSubmit` の 1 行・12 キー（仮の訳）・`where` の書き足しは、Z の R4 と V を S の枝に取り込んだ後の commit** | 画面の字で守られた所と全部のソースを読むテストの数が同じ（§2）。typecheck |
| D1u | 12/4〜12/5 | U: `EventDragUITests`・`EventShotsUITests`。C: fixed-rows-shots の iPad 13 の `EventDragUITests` の段、予定の写真の段と数 | まとめの枝で UI テストの名前と数を宣言 |
| D1 | 12/5 | リードが K・E・Z・V・S・U・C をまとめの枝（`r15-w-all`、速い道）に `--no-ff` で入れ、速い道が全部緑になってから `r15` へ。**通しの run を 1 回**（指の UI テストと写真の落ちを、D2 を待たずに見つけるため。1.4.4 のように V と分けない形は採らない。0i-38）。この run の後に、同じコードで Duo の run を `r15-duo1` で 1 回（見込みを読む。1.4.4 は D1c で回した、R1_4_4_CONTRACT.md:573） | **作る役の commit の後に 2 つの目（型とテスト／契約と本人の言葉・E の決まり）で見直し、must を 0 にしてから取り込む**。指摘と決めたことを記録。通しの run で: 新しいテストが緑（新しいテストの値の落ちは下の「厳しく」の読み方）、凍結の表は `TESTS_1_4_4` の足しと R4 の 1 行の外が 1 字も同じ、KitChecks が宣言の数、compat の数が同じ（R4 の手順 4 の「D1」の段）、関門 2・3 が同じ、J-4 は D0 と同じ、l10n・言語の写真は宣言の物だけ変わる、予定の写真 10 枚をリードが目で確かめる |
| D1m | D1 の後（12/5〜12/6） | 変異（`r15-q-m1`、§5.8）と UI の変異 MU1（`r15-alt-mu1`）。どちらも通しの run と重ねない | 落ちたテストが表とちょうど同じ。MU1 で `pk`・`ink` の確かめが落ちる |
| 落とし所 1 | **12/6 09:00 JST**（V の前。第 4 版: 12/5 09:00 ごろ、§15.2） | 問い 3 の既定（と答え）で、**D1 の通しの run・D1m で緑になっていない部分を切る**（0i-60。§8.5 の表の 1〜4 を 1 つの定数 `EventFeatures` で切る）。V と TestFlight には、そろった物だけを入れる | 決めと理由と、替えた物（§8.5 の表）を記録。確認ページ（1 回目）にそのまま載せる |
| D2 | 12/3〜12/6 | 文（§7）: **12/3 から**: GLOSSARY §9、新機能の文と説明（§7.4.1）の ja と訳・逆翻訳・判定（REVIEW 23）、審査メモ、SUPPORT の日英と `r15-legal`、PROPOSALS、文書、1.4.4 から送られた 3 件（pt-BR の訳・comment。ko・zh の札は S）。**V と S をまとめの枝に取り込んだ後（12/5 ごろ）から**: 新しい 18 キーの訳し直し・逆翻訳・判定（REVIEW 22。`translations/*.json` に V・S・X の 3 役が触れるので時期を重ねない）。本人の 3 つの答え（無ければ既定）と、落とし所 1 の決めを入れる | 確認ページの材料がそろう。REVIEW の × が 0。lint・`build.py --check`・`baseline.py --check` が緑 |
| T0 | 12/5〜12/6 | 道具の**写し**: `asc144` を写して `asc15`（ver・whatsnew・enter・submit・release・web support。写真の入れ替えは無し）、`confirm144` を写して `confirm15`。**`asc144`・`confirm144`・`release144`・1.4.4 の審査の見張り（`d4watch144`）は、1.4.4 の D5 を記録するまで 1 字も変えない・名前も替えない**。guard を 1.5 の字と承認した commit に結ぶ。控えは `~/.local/share/tegaki-backup/<日付>/asc15`・`confirm15` | 偽の Connect の試験とオフラインの試しが失敗 0。**`asc15` の guard が 1.4.4 の版（とその提出）に書き込まないこと**を偽の Connect の試験に入れる。試験の数を記録 |
| V | 12/6〜12/7（D1・D1m・D2・落とし所 1 の後。本人の答えを入れた後） | 通しの run 1 回。この run の commit を **「確かめた commit」** と呼び、run の番号とともに記録。同じコードの Duo の run も（V の build.yml の run が終わってから。`duo.yml` を `r15-duo2`） | 全部のジョブが緑（揺れの読み方どおり）、関門 2・3、同じ UTC の日・同じ版の J-4（宣言の行の外で強い差 0）、写真の数と宣言の差、Duo の run も緑（16 枚が `r144-duo1` と強い差 0、決め 8 のガラスの縁を除く）、CI の長さを §6.1 の測り方で記録。この後に `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` を変えたら V をやり直す（docs・store・SUPPORT の字は V に入らない、`docs/R1_4_4.md:428`） |
| D3 | 12/7〜12/8（第 4 版: 12/5〜12/6 ごろ、1.4.5 の確かめ表の後。§15.1） | TestFlight 1.5（ビルド 35 以上。第 4 版で 36 以上、§15.5。**確かめた commit からコードの差が空のタグで作る**。アーカイブの確かめ `iphoneos27.2`・`17.0`・`1, 2`、Connect で VALID）。確認ページは**非公開の Artifact 1 つ**（1.4.4 の `QZDuZwkLacA7pWwB8jiZbg` と同じ形。§0.4 の中身、確かめ表、予定の操作の写真、新しい画面の字の 10 の言葉、**今ある字の替えの節**（pt-BR の 3 キーの前と後、ko・zh-Hans・zh-Hant の横つなぎの月の写真の前と後。替えたときだけ。1.4.3 の脚注の 10 の言葉と同じく「この内容で入れてよい」はアプリの画面の字にも効く）、新機能の文と説明の替わる 1 行の 16 の言葉、落とし所 1 で回した部分）。下書きは `.page.txt` で作り、作業の中で .html のファイルは書かない（書きかけの HTML は本人の画面に開く）。最初の画面の頭に対象の版とビルド番号。**写真は確かめた run と同じコードの Duo の run の物だけ**。**下書きは本人・事実・写真の 3 つの目で見直してから渡す**。`confirm15` の偽の試験を V の後・渡す前に通す。確認ページの最初の画面に、§9 の準備の字を同じ字で書く。**TestFlight を配る前に、日本語で本人に知らせる**（1.4.4 では配った後で、しかも最初は英語で送ってしまった、`docs/R1_4_4.md:11`） | 本人の「この内容で入れてよい」。3 つの答えが既定と違えば、このビルドに入っている |
| 本人 | 12/8〜12/9 | 確かめ表（§9） | 全部 ○（「—」でよい行は §9 の表の後） |
| 直し | 12/9〜12/11（× が出たとき） | × の行を直し、V をやり直し、新しいビルドで TestFlight。本人には触れた行と行 1 だけ | §8.5 |
| 落とし所 2 | **12/10 09:00 JST**（第 4 版: 12/8 09:00 ごろ、§15.2） | **確かめ表で × のまま直りそうにない部分だけ**を、問い 3 の既定（と答え）で切る（0i-60） | 切ったら: 定数を替えて V をやり直し、新しいビルドで確かめ表の行 1 と §8.5 の表の行をもう一度、替えた文（新機能の文・SUPPORT・審査メモ・確認ページ）を確認ページ（版 2）で見せて「この内容で入れてよい」をもらい直す |
| D4 | **1.4.4 が公開された後**、本人の言葉の後（12/18 まで）（第 4 版: **1.4.5 が公開され、main が `r15` に入った後**。§15.5） | 1.4.4 が READY_FOR_SALE で main にまとまっていることを確かめ、main を `r15` へ入れる（§1.1。コードの差が空なら V と確かめ表はそのまま）。`r15-legal` を 1.4.4 の公開の後の Web main の上に載せ直す（§7.6）。確かめ表が全部 ○（「—」でよい行は名前で）にそろい、「1.5 を審査に提出して良い」をもらい、確かめた commit とのコードの差が空なら、Connect に版を作って提出（手動公開）。**`submit15.py check` が READY**（ビルド VALID、16 ロケールの新機能の文、プロモーションテキスト、審査メモ、写真の引き継ぎ、年齢区分 4+・新しい問い 0）。新しい問いが出たら止めて本人に聞く | そろって、check が READY。**S0 の EU の読み直し（§1.5）で要るとした事が済んでいる** |
| D5 | 審査の後 | 審査が通り、「1.5 を公開して良い」「まとめて良い」の後に公開 → 公開の日に SUPPORT を Web へ → main へ `--no-ff` → main の CI を見て、run の番号と結果を記録（main の run が揺れで落ち続けたら、同じコードの run で代えてよい。1.4.2 の前例、`docs/R1_4_3.md:175-180`）→ 日本の App Store の表示を記録 → 本人の手元の 2 つのフォルダを `pull --ff-only` | 記録がある |
| 前ぶれ | 12/12（第 4 版: 12/10、§15.3） | D3 が渡せていなければ本人に知らせる | — |
| 決まり | 12/18 | 年末の前の最後の提出日の目安。過ぎたら年末年始（12/19〜1/4）は出さず、1/5 から | — |

**D0 の関門**（全部そろって D1 へ。R1_4_4_CONTRACT §8.1 の関門 1〜8 を、基準のビルド b12b648 と基準の run 46435922519 に読み替えた）:
1. 全部のジョブが緑で、数が基準の run と同じ: KitChecks 42,389（閾値 42,330）、Kit のテスト 369、単体 1,135（飛ばし 2・失敗 0）、同期の繰り返し 4,000、UI tests (iPhone) 101、iPad 13 の Palette UI の段 6（飛ばし 1）、compat-v1.0 の数の行 131 行、lint L-2 532・L-6 4,617、写真の数（span-shots-my 46・PDF 1、blank-paper 43、memo 16・PDF 1、palette 33、span-shots-app 64・PDF 1、言語の写真 60、l10n 80、J-4 77、fixed-rows 8・PDF 1）。凍結の段が全部緑（OK は 164 ＋ `TESTS_1_4_4` の 7 ＝ **171**）。
2. 保存のバイト（§4.6 の 3 つ）が作り直さずに同じ。
3. 関門 3（§6.3）が基準の run と同じ。
4. J-4: 強い差は `ipad13-portrait-sheet-info.png` の版の字だけ。
5. D0 の木の `Sources`・`TegakiKit/Sources`・`Tests` が b12b648 と同じ（`git diff b12b648 -- Sources TegakiKit/Sources Tests` が空）。
6. env.txt が Xcode 27.2（27B52）・XcodeGen 2.46.0・iOS 27.2。実行環境の版を書く（1.4.4 の V は runner image 20261123.0387.2）。
7. 速い道（`r15-quick`・`r15-q-*`・`r15-w-*`）で速い道の組だけが走る（1 回）。
8. duo.yml が `r15-duo*` で起きる（起きることは D1 の通しの run の後の `r15-duo1` で確かめ、見込みを読む。合否は V の後の同じコードの `r15-duo2` で読む）。

**実行機の揺れの読み方**（R1_4_3_CONTRACT §14.1・R1_4_4_CONTRACT §8.1 に、1.4.4 のリードの読みを字にして足した。0i-27）:
- 落ちた段は `gh run rerun --failed` で回し直す。「attempt 3 まで」は落ちた段ごとの回し直しの数。回し直しを使い切ったら新しい通しの run を起こす（commit の本文に CI を飛ばす印の字を書かない）。打ち切り（renewjob timed out・Cancellation/Shutdown など）は数えない。J-4 の撮り直し（状態バーの帯の中だけ）は数えない。写真が欠けたジョブは `gh run rerun --job` で 1 つずつ撮り直してよく、`.github` は替えない（1.4.4 のリードの決め、`docs/R1_4_4.md:459`）。
- **「同じ形」**は「同じファイルの同じ行で、同じ失敗の文」。同じテストが 2 回続けて同じ形で落ちたら本当の落ちとして直す。
- **実行機の型の失敗**（落ちたテストが attempt ごとに違い、どれも別の attempt か前の run で通っているなら揺れと読む）: 「Failed to terminate」「Timed out while evaluating UI query」「background assertion」「Timed out while launching」「the canvas never settled」。1.4.4 の V の UI tests は 3 回とも違うテストのこの形で落ち、リードが ○ と読んだ（`docs/R1_4_4.md:435-440`）。1.5 では、この読みを字の決まりとする。
- **1.5 の新しい指の UI テスト（`EventDragUITests`・`EventShotsUITests`）には厳しく**（0i-27）: 落ちのうち **XCTAssert の値の違い（`pk`・`ink`・`events.state` の値など）は、実行機の型の 5 つの文でない限り、後で通っても本当の落ち**として扱い、原因を記録に書くまで D1・V を ○ にしない（点や線が時々残る不具合は「1 回落ちて次は通る」形で出るため）。実行機の型の文の落ちは、同じコードで 1 回通るまで本当の落ちと読む。
- 作業の木はスクラッチパッドにあり、毎日 0:00 の掃除で古いファイルが消えうる（worktree の `.git` も消えたことがある）。こまめに commit し、リードが `r15` を GitHub に上げて控えを残す。消えたら `git worktree repair` で戻す。
- Claude の週の使える量が 90% で本人に一言、95% に届いたら止まる。進み具合を記録に残す。

### 8.2 規模

| 部分 | 里程 | 元 |
| --- | --- | --- |
| D0（CI の配線・基準・版・守りの表・段の上限） | 0.05 | 1.4.4 の D0 の実績 |
| Kit の純粋な計算・保存の口・主催者と出席者・書く前の比べ・写真モードの見本 | 0.35 | M7_PLAN §2.9.10 の「保存の新しい口」0.2 ＋ 見本 ＋ 第 2 版の比べ（mayWrite・exactMatch） |
| キャンバス（長押し・選んだ予定のドラッグ・自動スクロール・手のひら（成立の時の当て直し）・描きかけの線（2 つの道）・待ちと紙の知らせ。凍結の作り直し R4）と (a) の先の試し | 0.7〜0.8 | §2.9.10 の「週・日の時間軸」1.5 の約半分 ＋ R4 の手間（1.4.3 の R3 の実績）＋ 第 2 版の足し |
| 画面（浮かせた箱・つまみ・メニュー・作る・P-3 D・取り消し・繰り返し・閲覧専用・振動・帯のメニュー） | 0.6〜0.7 | §2.9.10 の残り ＋ メニュー 0.3 ＋ P-3 D 0.1 |
| 読み上げ | 0.3 | §2.9.10 |
| UI テストと写真 | 0.15〜0.2 | 1.4.4 の実績 |
| 変異・Duo | 0.05〜0.1 | 1.4.4 の実績 |
| アプリの文 18 キー（10 の言葉）と送られた 3 件 | 0.15 | 1.4.3 の 4 キーの実績から |
| 新機能の文 16・審査メモ・SUPPORT・確認ページ・道具 | 0.2 | 1.4.4 の実績 |
| 本人の確かめの後の直し 1 回 | 0.1〜0.2 | 見込み |
| **合計** | **2.8〜3.2** | 計画の 2.4 ＋ 凍結の作り直し・新しい文・写真モードの見本・直し 1 回・第 2 版の守り（手のひら・書く前の比べ・2 つの道）と説明の 1 行。1.4.3（1.65〜2.15）は契約から提出まで約 2.5 日、1.4.4（0.5〜0.7）は約 32 時間。1.5 は作るのに 4〜5 日、CI と本人の確かめと 1.4.4 の審査が律速 |

### 8.3 役

| 役 | 仕事 | 持ち物 |
| --- | --- | --- |
| C | CI・版・J-4 の基準・道の配線・守りの表（持ち主は C だけ。DATA_1_1 の 1 行目は R4 の commit で Z）・写真の段・段の上限・CI の長さの宣言 | §2 の C の行 |
| K | `EventDrag`・`EventDragChecks`（TegakiKit） | §2 の K の行 |
| E | EventKit の口・`EventMoveRules`・`DemoEventBook`・写真モードの引数・その単体テスト | §2 の E の行 |
| Z | 凍結のキャンバスの R4・`EventPress`・その単体テスト | §2 の Z の行 |
| S | 画面・`EventDragController`・重ね・振動・トースト・帯のメニュー・`ScreenPaths`・月の札・12 キー・その単体テスト | §2 の S の行 |
| V | 読み上げ・6 キー・その単体テスト | §2 の V の行 |
| U | UI テスト（`EventDragUITests`・`EventShotsUITests`） | §2 の U の行 |
| A・X・R・W | 新機能の文・審査メモ／訳と GLOSSARY／元を見ない逆翻訳／SUPPORT | `docs/store/`・`docs/i18n/`・`docs/SUPPORT*.md` |
| リード | 順番・確かめ・`docs/R1_5.md`・確認ページ・Connect・本人への知らせ・R4 の 1 行ずつの見直し・R4-L の決め・落とし所の決め | — |

- **枝の順番**（0i-38・0i-64。どの commit も、その枝の木だけで typecheck（DEBUG あり・なし）が通る順にする。§1.1）: (1) K（`r15-w-k`）を `r15` の D0 の上に。E（`r15-w-e`）は **K の最初の commit（`EventDrag.swift`）の上に**（`canDrag` が `EventDrag.liftable` を使うため）。(2) Z は K・E をまとめた木の上に `r15-w-z`。最初の commit で `EventPress.swift` の型だけ（`EventSpokenAction`・`EventSpokenItem` を含む）を出す。次に R4 の 1 つの commit（キャンバスの新しい 7 つの引数は、型が Z の木にそろっているので通る。読み上げの要素は `makeEventElements` の閉包で受け、V の関数名を呼ばない）。(3) V は Z の型の commit の上に `r15-w-v`（`translations/*.json` と `Localizable.xcstrings` を S より先に）。(4) S は Z の型の commit の上に `r15-w-s` を切って作り始め、**画面のつなぎ（`CalendarRootScreen.swift` の 2 つの `InkCanvasView(` に 7 つの引数。読み上げの 2 つも）・12 キー・`where` は、Z の R4 の commit と V を S の枝に取り込んだ後の commit にする**（取り込む前のつなぎは型が合わない）。(5) U は Z・V・S をまとめた木の上に `r15-w-u`。(6) リードが `r15-w-all` に `--no-ff` で入れ、**速い道が全部緑**になってから `r15` へ。各役の枝の速い道は、自分より後の役の物が無いことで落ちるテストを名前で宣言した物だけ落ちてよい（ほかが落ちたら止める）。役ごとの速い道は省いてよく、関門は「まとめの枝の速い道が全部緑」（1.4.4 のリードの決め、`docs/R1_4_4.md:383-387`）。
- 作る役は push しない。リードがまとめの枝へ取り込んでから上げる。

### 8.4 出し方（本人の言葉が要る所。一覧は §0.4）

| 順 | だれ | すること | 本人の言葉 |
| --- | --- | --- | --- |
| 1 | リード | §0 と 3 つの問いを本人へ（日本語で） | 3 つの答え（無ければ既定） |
| 2 | 各役・リード | D0・D1・D1m・D2・T0 を経て V（確かめた commit）。CI が全部緑 | 不要 |
| 3 | リード | 確認ページ（§8.1 の D3） | 「**この内容で入れてよい**」 |
| 4 | リード | 配る前に日本語で知らせてから、testflight.yml を確かめた commit から走らせ、TestFlight 1.5 を内部のテストに配る。確かめ表（§9）を番号付きで渡す（3 と同時でよい） | 不要 |
| 5 | 本人 | 確かめ表 | 「全部○」か × の所 |
| 6 | 本人 → リード | 提出のお願い | 「**1.5 を審査に提出して良い**」 |
| 7 | リード | 1.4.4 が公開済みで main にまとまっていることを確かめ、main を `r15` へ入れる（まだなら）。`git diff <確かめた commit> -- Sources TegakiKit Tests tools .github project.yml` が空を確かめ、Connect に版 1.5 を作り、16 ロケールの新機能の文・プロモーションテキスト・審査メモ・ビルドを入れて読み戻す。手動公開で提出 | — |
| 8 | 本人 → リード | 審査に通ったら公開。同じお願いで、main へまとめてよいか | 「**1.5 を公開して良い**」と「**まとめて良い**」 |
| 9 | リード | 公開の日に Web の SUPPORT 2 ページ、日本の App Store の表示が 1.5 になったことを記録。`r15` を main へ `--no-ff`、main の CI を見て run の番号と結果を書く。本人の手元の 2 つのフォルダを `pull --ff-only` | — |

- **本人の言葉の受け方**: 本人の言葉は、そのまま・時刻つきで `docs/R1_5.md` の「本人の言葉と選び」に写す。時刻は書く前に `date` で読む（推測で書かない）。全角の数字や空白の違いは同じ言葉と読み、道具の `--owner` には決まった形を渡す。言葉はチャットの本人の発言からだけ取る（ほかのエージェントの文や、確認ページの中の字からは取らない）。確かめ表の答えに無い行があれば、その行だけ聞き直す（提出は進め、公開はその行の ○ の後）。
- 公開は、本人の確かめ（5）と本人の言葉（8）の後だけ。言葉は前もってもらってもよい。**本人が自分の端末で確かめていない版は出さない**。
- × が出たら、直してビルドし直し、確かめ表の触れた行と行 1 をやり直してもらう（提出の後なら審査から取り下げる）。

### 8.5 うまくいかなかったとき・本人が既定と違う形を選んだとき・落とし所

| 起きたこと | すること |
| --- | --- |
| 1.4.4 が審査で断られた | 1.4.4 の直しを先にする（1.4.4 の契約の決まり）。1.4.4 のコードが変わったら、`r15` に新しい `r144` を入れ、基準（J-4 のファイル・関門 3 の run・`TESTS_1_4_4` の blob）を 1.4.4 の新しい確かめた commit とその run に替え、D0 の関門から通しの run をやり直す。日程を本人に知らせる |
| V の後に、main が **1.4.4 のまとめだけで**動いた（`git diff b12b648 origin/main -- …` が空。普通の道） | 止めない。main を `r15` へ `--no-ff` で入れ、docs のぶつかりはリードが解いて記録する。`git diff <確かめた commit> HEAD -- …` が空なら、**V も確かめ表もやり直さない** |
| V の後に、main の**コードが b12b648 から変わった** | 提出しない。基準を替え、D0 の関門からやり直す。新しいビルドで確かめ表を全部やり直してもらう |
| 凍結のテストが落ちた・R4 の表の外の凍結のコードに触れないと直せない | テストは直さずコードを直す。直せなければ止めて、契約を直す（第 3 版）。本人に知らせる |
| §3.7 の (a)(b) で描きかけの線が消えない | S0'' の試し（§8.1）で分かれば、その時にリードが R4-L（§4.5）を決める。D1 の後に分かったときも同じ。入れたら確かめ表の全部の行をやり直す。R4-L でも消えなければ、落とし所の 4 |
| 手のひらの行（§9 の 9〜14）が × | `EventPress.palmRadius`・`palmHold`・「ほかの触れ方がある」の条件・成立の時の当て直しを直す（Pencil を離した後の時間を 2.0 秒にする、など。理由を記録）。手のひらの組（行 1・3・9〜14・23）をやり直す。12/15 までに ○ にならなければ、1.5 を出さず 1/5 から（手のひらは削れない）（§14.32 で 68 pt） |
| 問い 1 で B | `EventFeatures.carryAcrossPages` を偽にする（`EventDrag.target` の行き先を元のページに留める、§3.4。落とし所 1 と同じ定数）。新機能の文・SUPPORT の「となりの週」を消す。V をやり直す。確かめ表の行 5・20 を括弧の形（ページの中で止まる）で見る |
| 問い 2 で B | 繰り返しの問いに「以降すべて」を足し（`moveFollowing`・`.futureEvents`、取り消しの枠を作らない）、`event.drag.recurring` を作らず `recurrence.message.save` を使い回す（キーが 1 つ減り、訳し直しも減る）。新機能の文・SUPPORT を替える。V をやり直す。確かめ表の行 16 に「以降すべて」の手順を足す |
| 問い 3 で B | 落とし所で削らない。12/18 に間に合わなければ 1/5 から |
| 問い 3 で C（「(4) だけは回さず待つ」） | 落とし所の 1〜3 は既定どおり回してよい。4 に当たるときは 12/18 を待たずに 1/5 からの提出にする |
| **落とし所 1**（12/6 09:00 JST、V の前。問い 3 の既定。第 4 版: 12/5 09:00 ごろ、§15.2） | D1 の通しの run・D1m で緑になっていない部分を、下の「切る物と替える物」の表の順に `EventFeatures` の定数で切る。V と TestFlight にはそろった物だけを入れ、確認ページ（1 回目）で回した部分を知らせる。本人の確かめ表は、切った後の形で 1 回だけ |
| **落とし所 2**（12/10 09:00 JST。問い 3 の既定。第 4 版: 12/8 09:00 ごろ、§15.2） | 確かめ表で × のまま直りそうにない部分だけを、同じ表の順に切る。切ったら: 定数を替えて V をやり直し、新しいビルドで確かめ表の行 1 と、表の「やり直す行」を本人にもう一度。替えた文（新機能の文・説明の 1 行・SUPPORT・審査メモ）を確認ページ（版 2）で見せて「**この内容で入れてよい**」をもらい直す（1.4.3 の前例、R1_4_3_CONTRACT.md:1129）。**削らない**: 手のひら、描きかけの線が残らないこと（4 で守る）、取り消しと ↶、繰り返し・変えられない予定・出席者のいる予定・閲覧専用の守り、E-1〜E-10 |
| 12/18 を過ぎた | 年末年始（12/19〜1/4）は出さず、1/5 から。作った物と確かめ表は残す（1/5 の前に main が動いたら上の行で） |
| 審査で、許可の説明の文（予定を「変更」すると書いていない）を言われた | `NSCalendarsFullAccessUsageDescription` を 10 か国語で直し、DESIGN §4.1・PRIVACY 付録 B（`docs/PRIVACY.md:129`）をそろえる（`project.yml:89-91` の約束）。新しいビルドで、確かめ表の行 1 をやり直す（許可の画面はもう許可した端末には出ないので、字は確認ページで見ていただく） |
| 公開の後に重い不具合が見つかった | App Store では前の版に戻せない。直した版をできるだけ早く出す（版の番号は 1.5.1。そのときは月で動かす版を 1.5.2 にする。番号は出す順）。流れは同じ |

**本人が既定と違う形を選んだとき、やり直してもらう確かめ表の行**: いつも行 1（版）。問い 1: 行 5・20・28。問い 2: 行 16。手のひらの数を替えたとき: 行 3・9〜14・23（§14.32 で 68 pt。行 1・34〜36 も。§14.33 で行 37 も）。R4-L を入れたとき・直しが保存・同期に触れたとき: 全部の行。

**落とし所で切る物と替える物**（0i-60。1〜4 は 1 つの定数 `EventFeatures`（`Views/EventDragController.swift`、S）の 4 つの真偽で切れる作りにし、新しいテストは定数から期待を引く。1.4.3 の `SpanKinds.joined` の形、R1_4_3_CONTRACT.md:376-377。コードとキーは消さない（キーを読むコードが残るので L-8 に当たらない））:

| # | 切る物（定数） | 切った後の動き | 替えるテスト・変異 | 替える写真・字 | 確かめ表 |
| --- | --- | --- | --- | --- | --- |
| 1 | となりの週・日へ運ぶ（`carryAcrossPages`） | 横つなぎでも行き先を元のページに留める（問い 1 の B と同じ形） | `ScreenPathsEventTests` の行き先、`EventDragUITests` の「のぞく次の週へ運ぶ」（定数がオフなら「元のページで止まる」を確かめる）、MK4 は `EventDragChecks` だけで見る | 新機能の文の 1 つ目の括弧・SUPPORT の「となりの週」を消す | 行 5・20 を括弧の形 |
| 2 | 「ここに予定を作る」（`createHere`） | 「指でも書く」オンでは、空いた所の長押しはふつうに書くだけ（P-3 の A の形。新しい予定は＋予定から）。`.pressStrokes` は送っても使わない | `EventDragControllerTests` の「ここに予定を作る」、`EventDragUITests` の iPhone の空いた所の長押し（「出ない」を確かめる形に） | 写真 `create-here` を撮らない（9 枚）。新機能の文の 3 つ目の括弧・SUPPORT・審査メモ 1 の最後の句を消す。キー `event.createHere` は残す | 行 26 を「—」 |
| 3 | 読み上げの時刻を変える操作（`spokenMoves`） | 読み上げの名前と「開く」「削除」だけ | `EventAccessibilityTests` の操作の並び（6 → 2） | 新機能の文の VoiceOver の点を「読み上げられるように」に。キー `event.action.*` は残す | 行 29 を名前と「開く」だけで見る |
| 4 | 「指でも書く」オンの長押し全部（`fingerDrawingPress`） | 長押しは「指でも書く」オフ（iPad の既定・Duo）だけで効く。オンでは月・年・終日の欄のメニューも出ない（帯の `.contextMenu` は残る） | `InkCanvasEventPressTests` の「指でも書く」オンの行、`EventDragUITests` の iPhone（「浮かない・点が書ける」を確かめる形に）、MU1 は行わない | 写真 `iphone69` の 5 枚（持ち上げ・選び・トースト・日・ここに予定を作る）を撮らない（5 枚）。新機能の文・SUPPORT に「iPhone で『指でも書く』がオンのときは、次の版から」の 1 文 | 行 23・25・26 を「—」、行 24 はそのまま（指で書ける） |

---

## 9. 本人の確かめ表（TestFlight 1.5）

**対象の版: 1.5（TestFlight のビルド 35 以上。第 4 版で 36 以上、§15.5。番号は Claude が渡すときに書きます）**。この表は、ビルドが本人の端末に届いた後に、番号を書いて改めて渡します。**上から順に**試して、○ か × を付けてください（前の行の終わりの形が、次の行の始まりになるように並べました）。× のときは画面の写真を送ってください。

**準備**:
- iPad Pro 13・iPad Air 11・iPhone 18 Pro Max に、TestFlight で 1.5 を入れてください（iPad mini は入れても入れなくても構いません。今回は古い版を残す必要はありません）。TestFlight で「閲覧専用」と出たら、TestFlight の中で購読し直してください（無料）。**「全て消す」と Apple アカウントの切り替えはお願いしません。** iPhone Duo の行は「—」にしてください。
- **試しのカレンダーを 1 つ作ってください**: iPhone の「カレンダー」のアプリで、下の「カレンダー」→「カレンダーを追加」→「カレンダーを追加」で、**iCloud** の新しいカレンダー「**てがきテスト**」を作ります（だれとも共有しないでください）。試しの予定は全部このカレンダーに作り、最後の行でカレンダーごと消します。ご家族と共有のカレンダーや、お使いの予定は使いません（作る・動かす・消すたびに、ご家族の端末へ知らせが届くため）。
- てがきカレンダーで「＋予定」から予定を作るときは、画面の「カレンダー」を「てがきテスト」にしてください。
- 始める前の形（3 台とも）:
  - 端末の画面表示は「ライト」。端末は縦で始めます。画面の向きのロックはオフに。
  - ツールバーは**開いて下**。丸ボタンだけ（しまってある）なら、丸ボタンを**長押し**して「ツールバーをいつも出す」を押してください。iPad で、開いたツールバーが上・左・右にあれば「動かす」→「下へ移す」。
  - ペンは 黒・中（「ペン」を押し、黒の丸が光っていなければ黒の丸を押し、「中」を押す。光っている丸を押すと色の板が開くので、開いたら画面の上の見出しの何もない所に触れて閉じてください）。
  - 設定 › ページ の「前後のページを横につなげる」は「オン」（最初のまま）。iPad の「指でも書く」は「オフ」、iPhone は「オン」（どちらも最初のまま）。
  - **試しに使う週（表では「準備の週」）: 2027 年 6 月 9 日（水）を含む週**。「準備の日」: 2027 年 6 月 9 日。お使いの予定を動かさないため、先の週にしました。
  - 「指で長押し」は、指 1 本で押したまま動かさずに約 1 秒待つことです（「指でも書く」がオンの iPhone は、少し長めに）。
  - 「取り消す」は 10 秒で消えます。間に合わなかったときは、ツールバーの ↶ で戻せます（間に字を書いていなければ）。
  - 震える（振動）のは iPhone だけです。iPad は震えません。
  - （この準備の字は、確認ページの最初の画面にも同じ字で書きます。）

**記録を送っていただく時**: 行 3・23・36（指の行）と、手のひらの行（9〜14・34・35）で × になったときは、その場で 設定 › 情報 の「バージョン」を長押し →「記録」→〔コピー〕で写して送ってください（操作の短い印と、触れ方の大きさ・時間だけで、書いた字や予定の中身は入っていません）。行 34〜37 は表の最後にありますが、行 32 の後片付けの前に試してください。行 38・39（1.4.5 のくり返し。第 4 版 §15.4）も同じです。

| # | 端末 | すること（1 文目は始まりの形） | こうなれば合格 |
| --- | --- | --- | --- |
| 1 | 全部 | 設定 › 情報 で「バージョン」を見る | 1.5（Claude が知らせた番号） |
| 2 | iPad Pro 13 | 「＋予定」で、準備の日の 10:00〜11:00 に「テスト1」を「てがきテスト」のカレンダーに作る。週のページで準備の週を開き、2 本の指で広げて 10 時ごろが画面の真ん中に来るようにする | 準備の日の 10:00〜11:00 に「テスト1」が出る |
| 3 | iPad Pro 13 | **指の腹で**「テスト1」を長押しする。浮いたら、そのまま下へ 1 時間分ほど動かして離す | 長押しで予定が浮き、指のそばに時刻が出る。15 分ずつ止まりながら動く。離すと 11:00〜12:00 に移り、下に「予定を移動しました」と「取り消す」が出る。上下の丸いつまみは出ていない（選びは解けている） |
| 4 | iPad Pro 13 | 10 秒以内に「取り消す」を押す。次に、もう一度「テスト1」を長押しして、右のとなりの日（木曜）へ動かして離す。ツールバーの ↶ を押す | 「取り消す」で 10:00〜11:00 に戻り「元に戻しました」。木曜へ動かした後、↶ で水曜の 10:00〜11:00 に戻る |
| 5 | iPad Pro 13 | 2 本の指でつまんで、いちばん小さくする（右に次の週が少しのぞく）。「テスト1」を長押しして、画面の右の端まで動かし、指を止めて待つ。次の週が出てきたら、次の週の月曜の 10 時あたりで離す。「取り消す」を押す | 右の端で紙が流れ、次の週の月曜の 10:00〜11:00 に移る。「取り消す」で準備の日の 10:00 に戻る（問い 1 で B を選んだときは: 週の最後の列で止まり、次の週へは行かない） |
| 6 | iPad Pro 13 | 2 本の指で広げて 10 時ごろを真ん中に戻す。「テスト1」を長押しして、**動かさずに**離す。出てきた下の丸いつまみを、指で下へ 30 分ほど動かして離す。「取り消す」を押す | 動かさずに離すと「開く」「複製」「削除」と上下の丸いつまみが出る。つまみで 10:00〜11:30 になり「予定の時間を変えました」。「取り消す」で 10:00〜11:00 |
| 7 | iPad Pro 13 | 「テスト1」を長押しして離し、「複製」を押す。できた写し（選ばれている）を、指でそのまま 14:00 あたりへ動かして離す。写しを長押しして離し、「削除」→ 確かめの「削除」 | 「複製」で同じ時刻にもう 1 件でき、選ばれたまま動かせる。「削除」の前に確かめが出て、写しだけが消え「予定を削除しました」。「テスト1」は 10:00〜11:00 のまま |
| 8 | iPad Pro 13 | 準備の日の、何も無い 15:00 あたりを**指で**長押しする。押したまま下へ 16:30 あたりまで動かして離す。出た画面で題に「テスト2」と入れ、カレンダーが「てがきテスト」になっているのを見て保存する | 長押しで 1 時間の仮の枠が出て、押したまま動かすと終わりが 15 分ずつ伸びる。離すと作成の画面に 15:00〜16:30 が入っている。保存すると 15:00〜16:30 に「テスト2」 |
| 9 | iPad Pro 13 | **Apple Pencil で**、「テスト1」の**すぐ上（9 時台の何も無い所）**に、ゆっくり 3 文字ほど書く（2〜3 秒）。書くときは、ふだんどおり手のひらを紙に置き、手のひらが「テスト1」の上に乗る形で。書き終えたら、手のひらをそのまま 2 秒置いてから離す | 予定は浮かない・動かない。メニューも出ない。書いた字はそのまま残る。「テスト1」は 10:00〜11:00 のまま |
| 10 | iPad Pro 13 | Apple Pencil を持ったまま、**書かずに**、手のひらだけを「テスト1」の上に 3 秒置く。手のひらを少しずらしてから離す | 予定は浮かない・動かない（浮いてしまったら × にして、「取り消す」で戻してください） |
| 11 | iPad Pro 13 | Pencil で何か 1 文字書き、書き終えて 3 秒待ってから、手のひらを「テスト1」の上に置き直して 3 秒じっとする。手のひらを少しずらしてから離す | 予定は浮かない・動かない（浮いてしまったら × にして、「取り消す」で戻してください） |
| 12 | iPad Pro 13 | **Apple Pencil で**「テスト1」を 1 秒押したままにして離す（↶ で、できた点を消す）。次に**指で**「テスト1」を長押しして浮かせ、そのまま、もう 1 本の指を紙に置く。もう一度、指で浮かせて、そのまま Apple Pencil の先を紙に触れる | Pencil の長押しでは予定は浮かない（点が書けるだけ）。2 本目の指でも、Pencil が触れても、予定は元の 10:00〜11:00 に戻る（動かない） |
| 13 | iPad Pro 13 | 「テスト1」を長押しして、**動かさずに**離す（つまみとメニューが出る）。すぐに、Apple Pencil を持った手の手のひらを「テスト1」の上に先に置き、少しずらしてから離す。紙の何も無い所を指でタップしてメニューを閉じる | 手のひらでは予定は動かない（10:00〜11:00 のまま） |
| 14 | iPad Pro 13 | 「テスト1」を長押しして、**動かさずに**離す。そのまま「テスト1」の上から 2 本の指で広げる・つまむ | 紙が大きく・小さくなるだけで、「テスト1」の時刻は変わらない |
| 15 | iPad Pro 13 | 2 本の指で、10 時が画面の上の方に来るようにする。「テスト1」を長押しして、画面の下の端（ツールバーのすぐ上）まで動かし、指を止めて待つ。18 時あたりが見えたら離す。「取り消す」を押す | 下の端で紙が上へ流れ、18 時台に移る。「取り消す」で 10:00〜11:00 に戻る |
| 16 | iPad Pro 13 | iPhone の「カレンダー」のアプリで、準備の週の**月曜** 9:00〜10:00 に「テスト毎週」を、「てがきテスト」のカレンダーに、**毎週の繰り返し**で、**繰り返しの終わりを 2027 年 6 月 30 日**にして作る。iPad のてがきカレンダーで、2 本の指でいちばん小さくして（右に次の週がのぞく）、その月曜の「テスト毎週」を長押しして 10:00 へ動かして離す。出た問いで「この回だけ」。右にのぞく次の週の月曜を見る。ツールバーの ↶ を押す | 問い（「繰り返しの予定です」「この回だけ」「キャンセル」）が出る。「この回だけ」で、その月曜だけ 10:00 に移り、次の週の月曜は 9:00 のまま。↶ で 9:00 に戻る（問い 2 で B を選んだときは「以降すべて」も出る） |
| 17 | iPad Pro 13 と iPhone | iPad で週のページを広げて 10 時ごろを真ん中に戻し、「テスト1」を 11:00 へ動かす。1 分ほど待って、iPhone の「カレンダー」のアプリで準備の日を見る。iPad に戻り、ツールバーの ↶ を押し、もう一度 iPhone を見る | iPhone の「カレンダー」でも 11:00〜12:00 になり、↶ の後は 10:00〜11:00 に戻る（Google カレンダーへの届き方も見たいときは任意で: Google のカレンダーに「テストG」を作って同じことをし、Google カレンダーのアプリで見て、済んだら長押しのメニューで消す。見なければ「—」） |
| 18 | iPad Pro 13 | ほかの人から招待された予定か、購読しているカレンダー（例: カレンダーのアプリで購読した祝日）の、時刻のある予定があれば、週のページで長押しして、**動かさずに**離す | 浮かない。「この予定は変更できません」。メニューは「開く」だけ。そういう予定が無ければ「—」（予定は動かさないでください） |
| 19 | iPad Pro 13 | 「＋予定」で、準備の日の 23:00 から次の日の 1:00 までの予定「テスト4」を「てがきテスト」に作る。週のページで「テスト4」を長押しして、**動かさずに**離す。紙の何も無い所をタップしてメニューを閉じる | 浮かない。「この予定は、編集画面で変えてください」。メニューは「開く」「複製」「削除」 |
| 20 | iPad Pro 13 | 日のページで準備の日を開く。「テスト1」を長押しして下へ 30 分動かして離す。「取り消す」。もう一度長押しして、右のとなりの日（6 月 10 日）の上へ動かして離す。↶ を押す | 日のページでも上下で時刻が変わり、「取り消す」で戻る。右のとなりの日へ運べて、↶ で戻る（問い 1 で B を選んだときは: 右へは行かない） |
| 21 | iPad Pro 13 | 「＋予定」で準備の日に終日の予定「テスト3」を「てがきテスト」に作る。月のページで 2027 年 6 月を開き、9 日の「テスト1」を長押しして、指を少し動かしてから離す。メニューの「開く」→ 編集の画面を閉じる。年のページで 2027 年の 6 月 9 日の「テスト3」を長押しして離し、メニューを見たら紙の何もない所をタップして閉じる。週のページに戻り、上の終日の欄の「テスト3」のバーを長押しする | 月のページの長押しでは予定は動かず、メニュー「開く」「複製」「削除」が出る。「開く」で編集の画面。年のページでもメニュー。週の上の終日の欄でもメニューが出る（Apple Pencil で長押ししても出ます。1.5 ではそのままです） |
| 22 | iPad Pro 13 | 週のページで「テスト1」を指で 11:00 へ動かす。続けて Apple Pencil で、紙の何も無い所に字を 1 つ書く。ツールバーの ↶ を 1 回押す。最後に「テスト1」を指で 10:00 へ戻す | ↶ で字だけが消え、「テスト1」は 11:00〜12:00 のまま（予定より後に書いた字が先に戻る）。最後に 10:00〜11:00 に戻せる |
| 23 | iPhone | 週のページで準備の週を開き、2 本の指で広げる。**指で**「テスト1」を長押しし（少し長め）、浮いたら下へ動かして離す。「取り消す」を押す。もう一度長押しして、動かさずに離す。紙の何も無い所をタップしてメニューを閉じる | 浮く時に小さく震える。浮いて動き、離すと移る。**紙に点や線が残っていない**（長押しの所にも、動かした跡にも）。「取り消す」で戻る。動かさずに離すとメニューが出て、そのときも点が残っていない |
| 24 | iPhone | 「テスト1」の上に、**指で止まらずに書き始めて**、字を 1 つ書く。↶ で消す | 字が書ける（予定は浮かない）。↶ で字が消える |
| 25 | iPhone | ツールバーで消しゴムを選ぶ。「テスト1」を指で長押しして離す。ツールバーでペンに戻す | 消しゴムのときは予定は浮かない（メニューも出ない） |
| 26 | iPhone | 準備の日の、何も無い 18:00 あたりを指で長押しして、**動かさずに**離す。出た「ここに予定を作る」を押す。作成の画面で「キャンセル」。もう一度同じ所を長押しして離し、今度はボタンを押さずに 5 秒待つ。↶ を押す | 離すと点が 1 つと小さな「ここに予定を作る」。押すと作成の画面に 18:00〜19:00、点は消えている。押さずに待つとボタンは消え、点は残る。↶ で点が消える |
| 27 | iPad Pro 13 | 週のページで、「テスト1」を長押しして少し下へ動かして離す。すぐに、**「テスト1」の上から指 1 本で**紙を上下にすべらせる。「取り消す」か ↶ を押す | 紙が流れるだけで、予定は動かない（離した後は選びが解けている）。「取り消す」か ↶ で 10:00〜11:00 に戻る |
| 28 | iPad Air 11 | 設定 › ページ の「前後のページを横につなげる」をオフにする。週のページで準備の週を開き、「テスト1」を長押しして、画面の右の端まで動かして離す。「取り消す」。設定をオンに戻す | オフ（1 ページずつ）では、週の最後の列（日曜。日曜始まりなら土曜）で止まり、次の週へは行かない。「取り消す」で戻る |
| 29 | iPad Air 11（任意） | 設定 › アクセシビリティ › VoiceOver をオンにする。週のページで「テスト1」に触れる。上か下に 1 本指でスワイプして「15分遅く」を選び、2 回タップ。もう一度触れて名前を聞く。VoiceOver をオフにする（VoiceOver では、オフにするのもスワイプと 2 回タップです。不安なら「—」で構いません） | 「10:00から11:00、テスト1」と読む。「15分遅く」で 10:15〜11:15 になり、「予定を移動しました」も読む。VoiceOver をお使いにならなければ「—」 |
| 30 | iPad Pro 13 | 前の版のくり返し。月のページで準備の月を開き、**Apple Pencil で**マスの下の線を越えて字を書く（1.4.4）。2 本の指でいちばん小さくし、指で横にすべらせてとなりの月を見る（1.4.3）。等倍（虫めがねに「1」）を押す。「‹ 今日 ›」を押す | 行は伸びない。となりの月が続いて出る。等倍で幅にちょうど。今日へ戻る（前の版と同じ） |
| 31 | どれか 1 台 | 機内モードにして、週のページで「テスト1」を 1 時間動かす。手書きも 1 本書く。機内モードを切る。しばらくして、ほかの端末のカレンダーのアプリで「テスト1」を見る | 機内モードでも予定は動き、手書きは「オフライン」、戻すと「保存済み」。機内モードを切った後、ほかの端末でも動いた時刻になる |
| 32 | iPhone | （先に行 34〜37 を試してから）後片付け。「カレンダー」のアプリで、下の「カレンダー」→「てがきテスト」の ⓘ →「カレンダーを削除」。行 17 で「テストG」を作っていたら、それも消す | 準備の週に、試しの予定（テスト1〜4・テスト毎週）が残っていない（試しに書いた字は、消しても残しても構いません） |
| 33 | iPhone Duo | — | 「—」（Duo はお持ちでないので、自動の確かめだけで見ます） |
| 34 | iPad Pro 13 | （行 31 の後、行 32 の後片付けの前に）週のページで準備の週を開き、2 本の指で広げて 15 時ごろが画面の真ん中に来るようにする。Apple Pencil を持った手を、木曜（準備の日の右のとなり）の予定の無い時間（例: 15:00 のあたり）に 2 秒置いてから離す | 仮の枠も、作成の画面も出ない（出てしまったら × にして、作成の画面は「キャンセル」で閉じてください） |
| 35 | iPad Pro 13 | 2 本の指で 10 時ごろが画面の真ん中に来るようにする。「テスト1」を指で長押しして、**動かさずに**離す（つまみとメニューが出る）。そのまま、Apple Pencil を持った手の側面で「テスト1」の上を速くこする。紙の何も無い所を指でタップしてメニューを閉じる | 予定は動かない（「テスト1」の時刻は変わらない。動いてしまったら × にして、「取り消す」で戻してください） |
| 36 | iPhone | 週のページで準備の週を開き、2 本の指で広げる。**親指の腹で**「テスト1」を長押しし（少し長め）、浮いたら**動かさずに**離す。紙の何も無い所をタップしてメニューを閉じる | 長押しで予定が浮く（持ち上がる。小さく震える）。動かさずに離すとメニューが出る。紙に点が残っていない |
| 37 | iPad Pro 13 | 週のページで準備の週を開き、2 本の指で 10 時ごろが画面の真ん中に来るようにする。**指で**「テスト1」を長押しして、**動かさずに**離す。そのまま 3 秒待つ。紙の何も無い所を指でタップしてメニューを閉じる | 「開く」「複製」「削除」と上下の丸いつまみだけが出る。3 秒待っても、「すべてを選択」「空白を挿入」と書いた小さな横長のメニューは出ない |
| 38 | iPad Pro 13 で書く・iPhone で見る | 1.4.5 のくり返し（第 4 版 §15.4）。2 台とも iCloud にサインインし、Wi-Fi につなぎ、低電力モードと省データモードはオフ。この行の間は iPhone の 設定 › 画面表示と明るさ › 自動ロック を「なし」に（終わったら元に）。iPhone は月のページで 2027 年 6 月を開いたまま触らない。iPad Pro 13 の月のページで、2027 年 6 月のまだ何も書いていない日のマスに **Apple Pencil で**短い線を 1 本書き、**ペンを離してすぐ（1 秒以内）ホーム画面に戻る**。見終わったら iPad でてがきカレンダーを開き、2027 年 6 月の月のページを開く（次の行の始まりの形） | 40 秒ほどで iPhone に線が出る（1.4.5 の行 3。1.4.4 では、iPad をもう一度開くまで出ないことがありました）。40 秒を過ぎたら、iPad でてがきカレンダーを開き、別の日のマスでもう 1 回だけ同じように試してください。2 回とも過ぎたら ×（かかった秒を書いてください）。1 回目だけ過ぎたら ○ に秒を添えてください |
| 39 | iPhone | 1.4.5 のくり返し（第 4 版 §15.4）。iPad Pro 13 で、2027 年 6 月の、まだ線の無い別の日のマスに 1 本書き、10 秒待つ。iPhone で画面の上の ☁ を押す。続けて、☁ の隣の ⚙ を押し、設定を閉じる | ☁ を押すと iPad の線が出て、「同期済み」と出る。設定は開かない（☁ を押す前に線が出ていても ○。「同期中…」と出たときは、そう書き添えてください）。⚙ を押すと設定が開く（1.4.5 の行 8） |

- **「—」でよい行**: 17 の Google の分、18、29、33。問い 1・2 で B を選んだときの行 5・16・20・28 は、表の括弧の形で見ます。落とし所で一部を回したときは、§8.5 の表の行を「—」か括弧の形で見ます（そのときは番号を書いてお知らせします）。
- **閲覧専用（購読していないとき）の動き**（動かそうとすると購読のご案内が出る、「開く」は使える）は、自動の確かめ（`EventDragUITests` の `--screenshot-readonly`）で見ます。本人の端末で購読を外していただく手間を省くため、この表には入れません（`docs/M7_PLAN.md:591` の行）。
- 試し終わった後の等倍や設定は、お好きな形のまま使って構いません。

---

## 10. 危険と減らし方

| 危険 | 減らし方 |
| --- | --- |
| 手のひらや、書き終えた後に置いた手で予定が動き、本人の本物のカレンダーが変わる（`docs/PRIVACY.md:42` の約束に反して見える） | Pencil が触れている間と離して 1.5 秒は受けない・大きな触れ方とほかの触れ方がある触れ方は受けない（§3.3）。**長押しが成立する時にも当て直し、指が触れてから Pencil が 1 度でも下りたら成立させない**（先に手のひらを置いてから Pencil を下ろす、ふつうの書き方）。選んだ予定のドラッグ（`eventSelectionPan`）にも同じ守り。動いている途中の大きな触れ方・Pencil で取り消す。保存したら選びを解く。「取り消す」と ↶。確かめ表の行 9〜14・27。× なら数を直し、直らなければ出さない（§8.5）。残る危険（手のひらだけを先に置いてじっとしている）は §3.3 と SUPPORT の既知の制限に書く |
| 「指でも書く」の描きかけの線が台帳に入り、保存・同期され、↶ で戻る | §3.7 の (a)→(b)→(c)。**(a) が効くかを D1b の前に取り込まない枝で先に確かめる**（S0''）。(b) は 1 ページの道と横つなぎの両方のふるいに入れ、長押しの指の線 1 本だけを外す。UI テストで probe の `pk`・`ink` を 2 回読む（CI で見られる）。UI の変異 MU1。確かめ表の行 23。だめなら落とし所の 4 |
| 凍結のキャンバスの作り直しで、タップ・描画・スクロール・帯の手のひら・窓のずらしの今の動きを壊す | R4 の行を表で決め（§4.5）、新しい型と判定は新しいファイルへ。凍結のテスト（タップの関係・finger-tap graph）をそのまま緑に。リードが 1 行ずつ見る。`InkCanvasEventPressTests` で関係を確かめる |
| ほかの端末・Google での変更を、古い値で上書きする | 保存の前に新しく読み、`refresh()` の後に持ち上げた時の値と比べ、違えば書かない（`mayWrite`、E-4）。取り消しは「今の値が自分の書いた値のままのときだけ」（E-7）。変異 ME7 |
| 指で動かしただけで、題名・メモの空白などが黙って変わる | `move` は時刻だけを書き、`apply` を通さない（E-3）。編集の画面と同じ `fetched` のオブジェクトに書かない（失敗した編集の値を一緒に保存しない、E-4・E-5）。単体テストで前後のほかの項目を比べる。変異 ME1 |
| 招待された予定を動かして、主催者の予定と食い違う | 主催者がほかの人の予定は持ち上げない（§3.9）。メニュー・読み上げ・帯にも「削除」を出さない。編集の画面の同じ穴は 1.5.1（§11.1） |
| 自分が主催で出席者のいる予定を動かして、出席者へ変更の知らせ（メール）が飛ぶ（取り消しでもう 1 通） | 出席者のいる予定は指で動かさない（`.hasAttendees`、0i-53）。メニューは「開く」「複製」。変異 ME5。SUPPORT と新機能の文に書く |
| 繰り返しの予定で、別の回を動かす・取り消す（前後 1 日に同じ `calendarItemIdentifier` の回が並ぶ） | layout id がちょうど同じ 1 件だけを使い、0 件・2 件以上なら書かない（`exactMatch`、§3.10）。変異 ME8 |
| 複製の取り消しで、本人が編集の画面で書き足した写しを消す | 編集の画面の保存・削除で枠を捨てる、題名・メモなども比べる、枠は 10 分で捨てる（§3.11）。変異 ME9・MS9 |
| 15 分の目盛りに乗っていない予定が、指が少し震えただけで丸められて書き換わる | 差を 15 分に丸め、0 なら書かない（0i-54）。変異 MK5 |
| 繰り返しの予定の「以降すべて」をドラッグで変えて、ほかの回を思わぬ形で変える | 指の操作は「この回だけ」に限る（問い 2 の既定）。取り消しで戻しても切り離された回は残る（§0.6） |
| 予定の id が動かすと変わり、選び・取り消しが `eventNotFound` になる | `move` が新しい id を返し、画面が置き直す。`fetched` に無いときは id の `calendarItemIdentifier` と日で引き直す（§3.10） |
| ↶ が予定と手書きのどちらを戻すかが、本人の思いと違う | 「枠を作った後に本人の手書きの操作が無いときだけ予定」（手書きの数え、§3.11）。単体テストで順番を確かめる。↷ は予定をやり直さない（記録） |
| ドラッグ中に窓がずれる・紙が描き直されて箱が指の下からずれる | `holdForEvent` で並べ直しと窓のずらしを待つ。待つ所は `applyPending()` の頭（落ち着き待ちの Task の直接の呼び出しも止める、§3.12）。浮かせた箱は画面の重ねで、紙を描き直さない（0i-46）。変異 MZ3 |
| 紙の外のボタン（「‹ 今日 ›」・◀ ▶・等倍など）で、浮いたままキャンバスが作り直され、取り消しが来ない | 画面がそれらの入口で自分で取り消す。キャンバスの `detach()` も `.cancelled(.window)` を送る（§3.2、R4-14） |
| 横つなぎで隣の週へ運ぶ時に、窓の外へ出る・週の始まりで列を取り違える | 窓をずらさず、行き先は窓のページまで（`slot(atX:)` の形）。KitChecks と単体テストで、月曜・日曜の始まりの両方（K-11） |
| 新しい UI（浮かせた箱・つまみ・メニュー・ボタン・トーストのボタン・振動・読み上げ）が多く、見積もりより大きくなる | 役を分け（K・E・Z・S・V・U）、純粋な計算は Kit で先に固める。12/10 の落とし所（問い 3）で、削ってよい物の順を決めておく（§8.5） |
| CI では指と Pencil の取り合いを確かめられない | 写真モードの書ける見本で、移動・複製・取り消し・点が残らないこと・選んだ予定とスクロールの取り合いは UI テストで見る（E-6）。単体テストは純粋な関数と delegate の答えまで（§5.5）。Pencil・手のひら・2 本指は本人の確かめ表（§9）。TestFlight の後の直し 1 回を日程に入れた |
| 自動のテストが本人の本物のカレンダーに書く | 写真モードは EventKit を呼ばない。書くのはメモリの見本だけ。`EKEventStore.save`・`remove` をテストから呼ばない（E-6。見直しの目が grep で確かめる） |
| 読み上げの要素が多く・ずれて、VoiceOver が使いにくくなる | 要素の矩形は canvas の座標で作り、倍率で作り直す（§3.14）。単体テストで矩形と数。確かめ表の行 29（任意）。写真モードでは作らない（XCUI の木を大きくしない） |
| 読み上げの 1 回の操作で、取り消せない削除をする・招待された予定を消す | 「削除」は確かめの画面を必ず通す。操作の並びは指のメニューと同じ決まり（§3.14）。変異 MV3 |
| CI の通しの長さが延び、写真のジョブが compat-v1.0 の後に並んで待つ | ジョブを足さない（予定の写真と iPad の UI テストは fixed-rows-shots に。ui-tests を延ばして compat-v1.0 の始まりを遅らせない）。段の上限を D0 で直す。通しの run の間は役の速い道を push しない。§6.1 の測り方で V に記録（関門ではない） |
| 1.4.4 の審査・公開・main の CI と 1.5 の CI が重なる | 1.4.4 の run が先（§8.1）。main を入れても、コードの差が空なら V は有効 |
| 年末の審査の遅れ（12/19〜1/4）【未確認】 | 12/6 と 12/10 の落とし所、12/12 の前ぶれ、12/18 の決まり。過ぎたら 1/5（第 4 版: 落とし所は 12/5・12/8 ごろ、前ぶれは 12/10。§15.2・§15.3） |
| 許可の説明の文が「変更」に触れず、審査で 5.1.1(ii) を言われて 12/18 を越える | 審査メモに「本人の操作の後だけ・フルアクセスの中」の 1 文（§7.5・§7.7）。言われたら §8.5 の行 |
| 公開の後に重い不具合が見つかっても、前の版に戻せず、指の操作を切る設定も無い | 設定のオン・オフは作らない（0i-63）。E-1〜E-10・取り消し・手のひらの守りで減らし、見つかったら 1.5.1 を急ぐ（§8.5）。本人が言えば設定を足す（§0.5） |
| 作業の木が夜中の掃除で消える | こまめに commit、リードが GitHub に上げる、`worktree repair` |

---

## 11. 決めどころ（既定と理由。番号は 0i-n）

| # | 決めどころ | 既定 | 理由（参照） |
| --- | --- | --- | --- |
| 0i-1 | 版・枝・番号 | **1.5**、ビルド 35 以上。枝 `r15` を `r144` の頭 ab07342 から前倒しで切り、1.4.4 を main にまとめた後に main を入れる（V の前でも後でもよい）。結果は `docs/R1_5.md` | 前からの番号（`docs/M7_PLAN.md:530`）。1.4.4 が 34 を使った。コードは b12b648 と同じなので待たずに作れる |
| 0i-2 | 範囲 | P-2 A: 週・日の時間軸のドラッグ・つまみ・作る、全部のページの長押しメニュー、読み上げ、手のひら対策、取り消し。月のドラッグと月の空きマスで作るのは 1.5.1、終日の欄のドラッグは 1.10 | 本人の答え P-2 A（`docs/M7_PLAN.md:679`・:707）。帯は項目 1 と一緒に 1 回で作り直す（:496） |
| 0i-3 | 入口 | 指の長押し（`.direct`、1 本、10 pt）。0.5 秒、「指でも書く」オンは 0.7 秒。canvas に付け、タップとダブルタップの関係は変えない（始まったら取り消すだけ） | M7_PLAN §2.9.4（:390）。凍結のテストのタップの関係（`InkCanvasViewTests.swift:589-600`）を守る |
| 0i-4 | となりの週・日へ運ぶ（問い 1） | **運べる**（横つなぎで、窓の中まで。窓はドラッグ中ずらさない）。設定オフは今のページの中だけ | 1.3 の約束（`docs/M7C_CONTRACT.md:731-735`、`docs/B_DESIGN.md:304`、`SpanLayout.eventTarget`）。M7_PLAN :411 の「運ばない」はページごとのキャンバスの前提で、1.3 から当てはまらない（§1.6） |
| 0i-5 | 吸着・長さ・範囲 | 縦の差を 15 分に丸めて元の開始に足す（0i-54）、長さは元の秒数、その日の 0:00〜24:00 に収める（メモ欄の上で離しても 24:00 で終わる位置）、終日・日をまたぐ・24 時間を超える・長さ 0 の予定は持ち上げない（メニューは出す） | §2.9.5・§2.9.6（:406・:410）。見た目の分と本当の時刻の違い（`PageLayout.swift:69-89`）。週のメモ・日の extra（1.3・1.1）は計画の後にできた。長さ 0 は `move` の `end > start` で必ず失敗するので、持ち上げない（`EventKitService.swift:308`） |
| 0i-6 | 手のひら | Pencil が触れている間と離して 1.5 秒・`majorRadius` 32 pt 超・ほかの触れ方があるときは受けない（触れた時と成立する時の 2 回、0i-59）。1 ページの道にも最後に Pencil を離した時刻を持たせる。帯の 0.5 秒は別の数として残す | §2.9.4（:391）。帯の `palmHold`（`InkCanvasView.swift:2546`）は紙が流れない用。32 pt は仮で、確かめ表の手のひらの行（9〜14）で直す（§14.32 で 68 pt） |
| 0i-7 | 描きかけの線 | (a) 描画の認識器を切って入れ直す → (b) 台帳の前で外す（R4-9）→ (c) R4-L（リードの決め） | §2.9.7 の ②（:437）。(a)(b) は凍結の 1 行目だけで済み、墓標を作らない。UI テストの probe（`pk`・`ink`）で CI で確かめられる |
| 0i-8 | 選ぶ・つまみ | 動かさずに離すと選んでメニューとつまみ。選んでいる間は長押し無しで動かせる。選んでいる間は `.pencilOnly`（:954 の式）。保存・タップ・Pencil・10 秒・ページの替えなどで解く。ほかの所のタップは解くだけ | §2.9.4（:395-397）。式に入れないとスクロールの更新で戻される（:954-957、`CalendarRootScreen.swift:1396`・:3207） |
| 0i-9 | 空いた所で作る（「指でも書く」オフ） | 1 時間の仮の枠（15 分に切り下げ）→ 押したまま終わりを決める → 離すと作成の画面。保存まで書かない | §2.9.5（:407）。今の `openCreate` を使う |
| 0i-10 | P-3 D と、決まる物 | 「指でも書く」オンでは、空いた所の長押しはふつうに書き、動かさずに離すと「ここに予定を作る」（5 秒、押すと点を消して作成の画面）。決まるのは「指でも書く」の設定で、端末の種類ではない | 本人の答え P-3 D（`docs/M7_PLAN.md:716`）。点を消すのは今の `.removeStrokes`（`CalendarRootScreen.swift:2444`）で、↶ で戻る |
| 0i-11 | 月・年・帯 | メニューだけ（開く・複製・削除）。帯は SwiftUI の `.contextMenu` | P-2 A。帯は 1.10 で UIKit に（`docs/M7_PLAN.md:412`） |
| 0i-12 | 動かせない予定 | 書けないカレンダー・主催者がほかの人・出席者がいる（0i-53）・終日（時間軸）・日をまたぐ・長さ 0。拒みの振動（iPhone）とトースト、メニューは「開く」（出席者は「開く」「複製」、日をまたぐ・長さ 0 は 3 つ）。メニュー・読み上げ・帯は `EventMoveRules.menu` の 1 つの決まり | §2.9.6 の `canDrag`（:418）。主催者の判定は今どこにも無い（`organizer` 0 件）。招待を消すと主催者に辞退が知らされうる【推定】ので、招待された予定のメニュー・帯・読み上げに「削除」を出さない |
| 0i-13 | 繰り返し（問い 2） | 指の操作は「この回だけ」と「キャンセル」だけ。「以降すべて」は編集の画面 | EventKit の「以降すべて」で曜日を替えたときの答えを確かめていない。取り消しを確実にする（E-7）。§2.9.6（:417）の「以降すべて」は問い 2 の B で残す |
| 0i-14 | 保存の口 | `EventKitService.move`（新しく読んだ 1 件に、持ち上げた時と比べてから（0i-55）、`startDate`・`endDate` だけ、`refresh()`、`.thisEvent` で 1 回の保存（0i-56）、失敗で `rollback()`）と `duplicate`（出席者・主催者・繰り返しは写さない。通知は写しを作って付ける）。今の create・update・delete・apply は変えない | §2.9.6（:420）。`apply` は題名・場所・メモを書き直す（`EventKitService.swift:251-272`） |
| 0i-15 | id の引き直し | `move` が書いた後の id を返す（繰り返しでなければ `calendarItemIdentifier@<書いた開始の秒>`、繰り返しの回なら元の `occurrenceDate` の秒）。引き直しは読み直した中から layout id がちょうど同じ 1 件だけ（0i-55） | §2.9.6（:421）。見ているページの `reload()` が `fetched` を置き換え、窓にだけ出ていた予定が `fetched` から消える（`EventKitService.swift:163-166`。窓の読みは足すだけ）。保存の直後の `occurrenceDate` は古い開始のままでありうる【推定】 |
| 0i-16 | 取り消し | 「取り消す」10 秒と ↶ 1 回（枠は 10 分かアプリが後ろへ行くまで、0i-57）。↶ は「手書きの数え」が同じときだけ予定を戻す（台帳に触れない）。どちらも今の値が書いた値のままのときだけ戻す。↷ は予定をやり直さない（台帳の ↷ の積みは予定で空にならない。受け入れる）。削除は取り消さない | §2.9.6（:423）。台帳に予定の歩を足す案は、`perform` に失敗の道が無く、台帳が UIKit・EventKit を読まない決まり（`InkLedger.swift:7-8`）に合わない。画面は本人の手書きの知らせを 2 つ受けている（`CalendarRootScreen.swift:1565-1573`・:1608-1612） |
| 0i-17 | メニュー | 開く・複製（同じ時刻、写しを選ぶ）・削除（必ず確かめ、繰り返しは今の問い、取り消し無し） | §2.9.4（:398）・§2.9.6（:423） |
| 0i-18 | 待ち | 浮いている・つまみかドラッグの最中・問い・保存の間（`holdForEvent`。選んでいるだけの間は偽、0i-58）は、紙の当て直し（`applyPending` の頭）と窓のずらし（`isAtRest`）を待つ。書いた後は新しい紙が当たる（`.paperApplied`）まで浮かせた箱を残す | §2.9.6（:422）、`docs/B_DESIGN.md:148`。:1035-1040・:1910-1931・:3344-3352 |
| 0i-19 | 閲覧専用 | 動かす・つまみ・読み上げの移動 → `.editEvent`、作る・複製 → `.createEvent`、メニューと読み上げの削除 → `.deleteEvent`、開く → 止めない。`GatedAction` の種類は増やさない。シートの削除は今のまま `.editEvent` | §2.9.6（:419）。`GatedAction` は凍結のテストが 19 と数える（`CalendarRootScreenTests.swift:77`）。止まり方は種類で変わらない（:2807-2814） |
| 0i-20 | 振動 | 持ち上げ中・吸着の替わり目・置いた時は軽・拒みはエラー。**iPhone だけ**（iPad には振動の部品が無く、API は何もしない）。写真モードは鳴らさない。確かめ表の iPad の行は振動を合格の条件にしない | §2.9.6（:416）。新しい許可は要らない。本人の iPad（Pro 13・Air 11・mini）で「震えない」で × を付けて、要らない直しの回を招かないため |
| 0i-21 | 読み上げ | 週・日の箱、月のバーとチップ、年のチップに要素。名前「10:00から11:00、会議」。操作の並びは指のメニューと同じ決まり（時刻の予定は 6 つ、招待・書けない・出席者は「開く」だけ）。「削除」は確かめの画面を通す。要素は canvas に付け、閉包で受ける（0i-64）。写真モードでは作らない | §2.9.8（:449）。今の `barLabel` は時刻を言わない。probe のときの container の要素（:749-754）に隠されないため。読み上げで 1 回押しただけの取り消せない削除をしない（E-1） |
| 0i-22 | 凍結の作り直し | R4: `DATA_1_1` の 1 行目だけ、§4.5 の表の行だけ。2 行目は R4-L の条件のときだけ。3・6・8 行目は触らない。1.5 では例外 (d) を作らない | 1.4.1・1.4.3 の前例（R1_4_3_CONTRACT §8.4）。浮かせた絵とメニューを画面に、Pencil を今の `touchObserved` で受ければ 3・6・8 行目は要らない |
| 0i-23 | カレンダーの安全 | E-1〜E-10（§4.3） | 予定は本人の本物のカレンダーで、ほかの端末と人に届く |
| 0i-24 | 写真モードの見本 | `--screenshot-event-writes` のときだけ、メモリの `DemoEventBook` に書き、写真モードの 2 つの読み（`reload()` と `events(from:to:)`）とも見本から読む。`events.state` の要素で UI テストに見せる。`probeValue()` の鍵は足さない。引数なしの demo は 1 バイトも同じ。写真モードでは読み上げの要素を作らない。予定の写真は `--screenshot-drag` の状態で開いて撮るだけ | 今の写真モードは書き込みが何もしない（`EventStoreModel.swift:238`・:244・:250）。probe の字は凍結のテストが読む（`InkCanvasViewTests.swift:2531`）。XCUITest は押している途中で写真を撮れない。XCUI の木を大きくしない（`docs/R1_4_4.md:498`） |
| 0i-25 | テストの守り | D0 で `TESTS_1_4_4`（7 行、b12b648 の blob）。凍結していないテストの書き直しは今は無い見込みで、出たら名前を挙げて 1.4.4 の §5.2 の形 | 1.4.4 の新しいテストを、作る人がうっかり弱めないため |
| 0i-26 | CI | `r15*` の配線（`r15-alt-*` は ui-tests だけ）、ui-tests は iPhone の `EventDragUITests` だけ、**iPad の `EventDragUITests` と予定の写真は fixed-rows-shots に**、段の上限を D0 で、Localized に止まりの一覧と再起動、§6.1 は C の宣言で V に記録（関門ではない）、測り方は終わりまで走った attempt。通しの run の間は役の速い道を push しない | 1.4.4 の V の読み（`docs/R1_4_4.md:514-517`・:498）。ui-tests が延びると compat-v1.0 と後ろのジョブが同じだけ遅れる。fixed-rows-shots は compat-v1.0 の後で iPad 13 を起こしている |
| 0i-27 | 揺れの読み方 | 「同じ形」＝同じファイル:行と同じ文。実行機の型の 5 つの文。**新しい指の UI テストの値の落ち（XCTAssert）は、実行機の型の文でない限り、後で通っても本当の落ち**（原因を書くまで ○ にしない）。`pk`・`ink` は 2 回読む | 1.4.4 のリードの字の外の読み（`docs/R1_4_4.md:435-440`・:458・:499）を字にする。点や線が時々残る不具合は「1 回落ちて次は通る」形で出る |
| 0i-28 | J-4 | 基準 `ja-baseline-ref-1.5.txt` = b12b648。D0 は版の字だけ、D1〜D2 は違ってよい所なし | 止まった画面は変えない（§6.2） |
| 0i-29 | アプリの文 | 18 キー（U 12・P 6）と使い回し。足す役が仮の訳、D2 で X。GLOSSARY §9、REVIEW 22・23 | 1.4.3 の形（R1_4_3_CONTRACT §13.1-13.2） |
| 0i-30 | 1.4.4 から送られた 3 件 | ko・zh の月の札（凍結のテストが断言していなければ）、pt-BR の訳、脚注の comment。どれも V の前 | 0h-37。1.5 でアプリの文を替えるので一緒にする約束 |
| 0i-31 | 新機能の文 | §7.4 の 8 つの点（最後は K-8 の 1.5 の形） | M7_PLAN §4.3 の案（:597-604）を P-3 D・P-11 A・問いの既定に合わせた |
| 0i-32 | 審査メモ | 「What is new in 1.5」の段と日本語の要約だけを入れ替える。約 3,855 バイト | 1.4.4 の形。4,000 バイトまで |
| 0i-33 | SUPPORT | 新しい FAQ 1 つ、既知の制限、版が違うときの 1 文。`r15-legal` は `r144-legal` の頭から | 1.4.4 の形（0h-36） |
| 0i-34 | 許可の説明の文 | 変えない。代わりに審査メモの 2 に「予定を書き換えるのは本人の操作の後だけで、フルアクセスの許可の中のこと」の 1 文（§7.5、全体 3,951 バイト） | 新しい許可は要らない。替えると 10 か国語と DESIGN・PRIVACY 付録 B・PRIVACY §3 をそろえ、プライバシーポリシーの Web のページも出し直すことになる（「SUPPORT の 2 ページだけ」の約束、`project.yml:89-91`）。指針 5.1.1(ii) の指摘の見込みを審査メモで下げる |
| 0i-35 | 店の写真 | 1.5 の機能のためには撮り直さない。週と日は本人の 12/2 の言葉で 1.5 の前に撮り直し（`r15-w-memoshots`、PPO）、1.5 はそれを引き継ぐ | 止まった画面は変わらない（§6.4）。自由メモが写っていないと「書ける所が少ない」と誤解される（本人） |
| 0i-36 | 変異 | `r15-q-m1` の 37 の変異と、UI の変異 MU1（`r15-alt-mu1`）。合わせて 38（§5.8） | 新しいテストが直しを捕まえることを示す。描きかけの線の (a) は UI テストでしか捕まらないので、UI の変異を 1 つ（`r14-duo-m1` の前例、`build.yml:124`） |
| 0i-37 | 道具の写し | `asc144`・`confirm144` を写して `asc15`・`confirm15`。元と 1.4.4 の見張りは 1.4.4 の D5 の記録まで 1 字も変えない。`asc15` が 1.4.4 の版に書かない guard を偽の試験に | 1.4.1 の教訓（`docs/R1_4_1.md:641`）、0h-29 |
| 0i-38 | 作り方の順 | 純粋な計算は TegakiKit（この Mac で確かめる）。K → E（K の上）→ Z（型の commit が先、読み上げの型も）→ V（Z の型の上）→ S（Z の R4 と V を取り込んでから画面のつなぎ）→ U。どの commit もその枝の木だけで typecheck が通る順。まとめの枝の速い道が全部緑で `r15` へ。D1 の通しの run を V と分けて 1 回 | Kit は CI を待たずに KitChecks で確かめられる。型の依存の向きに合わせないと、役の枝が commit の前の typecheck を通せない。大きな版なので、指の UI テストの落ちを D2 の前に見つける（1.4.4 は V と D1 を 1 つにしたが、小さな版だった、`docs/R1_4_4.md:395-397`） |
| 0i-39 | 落とし所（問い 3） | 2 段（0i-60）: 12/6 09:00（第 4 版: 12/5 09:00 ごろ、§15.2）に D1 で緑になっていない物、12/10 09:00（第 4 版: 12/8 09:00 ごろ）に確かめ表で × のまま直りそうにない物を、順に 1.5.1 へ（となりの週・ここに予定を作る・読み上げの移動・「指でも書く」オンの長押し）。手のひら・点・取り消し・安全の決まりは削らない | 0g-3 の形（R1_4_3_CONTRACT.md:1042）。本人の「進められるところは進める」 |
| 0i-40 | 時期 | 1.4.4 の公開の後に提出。12/18 まで、過ぎたら 1/5 から | 1 つの版ずつ審査【推定】。年末年始の決まり（1.4.4 と同じ） |
| 0i-41 | 1.4.4 との CI の順番 | 1.4.4 の main の run（と戻されたときの `r144` の run）が先。その間は `r15` の通しの run・Duo・変異を起こさない | 0h-39 の形。`cancel-in-progress`（`build.yml:136-138`）と、macOS 5 つまで |
| 0i-42 | ポインタ | トラックパッド・マウスでは動かせない（SUPPORT に書く） | `.direct` だけの認識器（`project.yml:100`）。Pencil を指と分ける今の作りを変えない |
| 0i-43 | M7_PLAN との違い | §1.6 の表の今の行を使う。§2.9.5 の「前後の週へは動かさない」は横つなぎでは採らない | 計画は 1.0 の行番号と、ページごとのキャンバスの前提 |
| 0i-44 | 試作の TestFlight | 作らない。本物の TestFlight の後の直し 1 回を日程に入れる | 1.4.4 の形（0h-26）。試作と本物を 2 回確かめていただくより、1 回の直しの方が本人の手間が少ない |
| 0i-45 | 予定の上の手書き | 元の時刻に残す（1.5）。新機能の文・SUPPORT に書く | 本人の答え P-11 A（1.5.1 から一緒に動く） |
| 0i-46 | 浮かせた箱 | 画面の SwiftUI の重ね（キャンバスが画面の矩形を知らせる）。元の箱は紙に残し、薄い覆いを重ねる（紙を描き直さない） | 箱は紙の絵の一部で、予定ごとの view が無い（§3.1 の 3）。紙から 1 件除くと重なりの列が組み直されて、ほかの箱が動く。凍結の 3 行目（`InkOverlayView`）に触れない |
| 0i-47 | Pencil 専用の認識器 | 足さない。今の `touchObserved(.down(.pencil))` で取り消す | M7_PLAN §2.9.7（:444）の案より小さい。いつも届いている（`InkCanvasView.swift:1984-1991`） |
| 0i-48 | 帯の `.contextMenu` | Pencil の長押しでも開くのを受け入れる | §2.9.5 の既知の制限（`docs/M7_PLAN.md:412`）。帯は書けない場所 |
| 0i-49 | 長押しを止める時・案内 | 投げなわ・予定ツール・投げなわの選び・シート・消しゴムで「指でも書く」オンのときは止める。長押しでは横つなぎの案内のカードを閉じない | 消しゴムの指が先に消すため（§0.2）。`guide.close()` はピン留めで 3 つ（`SpanGuideSeenSpanTests.swift:268`） |
| 0i-50 | 自動スクロール | 上下（紙が広いときは左右も）の端 44 pt、端に近いほど速く、隠れた所を除いた矩形で数える、紙と窓の端で止まる | §2.9.6（:415）。しまった丸ボタン・のぞくバーと重なる（`CalendarRootScreen.swift:1164-1166`） |
| 0i-51 | 古い版の端末 | 残してもらわない（確かめ表に古い版の行は無い） | 手書きの形は変わらず、予定は EventKit でどの版にも届く（K-8） |
| 0i-52 | 編集の画面の主催者 | 1.5 では編集の画面に主催者の判定を入れない（指の操作だけ） | 編集の画面は 1.4.4 と同じにする（§1.4）。招待された予定を編集の画面で変えられる穴は 1.5.1 で考える |
| 0i-53 | 出席者のいる予定 | 主催者が自分でも、出席者がいれば指で動かさない（`.hasAttendees`）。トースト「この予定は、編集画面で変えてください」、メニューは「開く」「複製」（写しに出席者は写さない）。読み上げは「開く」だけ。言っていただければ「保存の前に確かめる」形で動かせるようにする（§0.5） | 出席者のいる予定の時刻を EventKit で保存すると、iCloud・Exchange・Google のサーバーから出席者へ変更の知らせが飛びうる【推定】。手のひらや取り消しのたびに知らせが届き、知らせは戻せない。本人は家族に届くことしか知らされていなかった |
| 0i-54 | 吸着の形 | 縦の差を 15 分に丸め、丸めた差が 0 で日も同じなら書かない。差があれば元の開始に足す（端数は保つ）。横だけなら元の時刻のまま。つまみも同じ（差 0 なら書かない） | 絶対の時刻を丸めると、10:07 などの予定を持ち上げて指が 1〜3 pt 震えただけで書き換わり、E-2 を通らない |
| 0i-55 | 書く前の確かめ | `fetched` のオブジェクトに書かず、ストアから新しく読んだ、layout id がちょうど同じ 1 件に書く（0 件・2 件以上は書かない）。`refresh()` の後、持ち上げた時の `calendarItemIdentifier`・`occurrenceDate`・開始・終了と比べ（`mayWrite`）、違えば `changedElsewhere`（トースト `toast.event.changedElsewhere`。取り消しの「変わっていた」と同じキー） | 編集の画面の失敗した値を一緒に保存しない（`update` は rollback しない、`EventKitService.swift:206-217`）。選び・問いの間のほかの端末の変更を上書きしない（refresh だけでは防げない）。繰り返しの回の取り違えと、`refresh()` の働きの【未確認】を比べで止める |
| 0i-56 | 指の操作の span | `move` に span の引数を持たせず、いつも `.thisEvent`。問い 2 で B のときだけ別の口 `moveFollowing` | 既定でも、どこかで `span ?? …` を写した書き方から `.futureEvents` が渡ると全部の回を書き換え、取り消しはこの回しか戻さない。型で起きないようにする |
| 0i-57 | 取り消しの枠の守り | 枠は 10 分かアプリが後ろへ行った時に捨てる。編集の画面でその予定を保存・削除したら捨てる。複製の取り消しは時刻に加えて題名・場所・メモ・URL・カレンダー・終日が書いた値のままのときだけ写しを消す | 複製 → 写しを編集の画面で書き換えて保存 → 後で ↶、で本人の入れた中身ごと写しが消え、削除は取り消せない。何時間も後の ↶ が予定を戻すのも思いと違う |
| 0i-58 | 待ちの範囲と紙の知らせ | `holdForEvent` は浮いている・つまみかドラッグの最中・問い・保存の途中だけ（選んでいるだけの間は偽）。待つ所は `applyPending()` の頭（R4-6）。偽に戻ったら `requestApply()` し、紙を当てたら `.paperApplied` を送る | 選んでいる間も待つと、複製の写しの紙・手書きの ↶・命令が最長 10 秒待たされ、選んだ枠（画面の並べ方から作る）と紙が食い違う。`requestApply` だけに待ちを入れても、落ち着き待ちの Task が `applyPending` を直接呼ぶ（:1929） |
| 0i-59 | 手のひらと認識器 | 長押しと選んだ予定のドラッグを `EventPress.swift` の子のクラスにし、触れた時（`event.allTouches` からほかの触れ方を数える）と成立の時（`gestureRecognizerShouldBegin`。その間に Pencil が下りたら失敗）に `pressAllowed`。動いている途中の大きな触れ方・Pencil・2 本目の指で取り消す（浮いている・つまみ・ドラッグの全部）。長押しは canvas の子のビューの指を取る認識器のすべてと同時（canvas 本体の pan・pinch とは別）。選んだ予定のドラッグとスクロールは `shouldBeRequiredToFailBy` などで（`require(toFail:)` の付け外しはしない）。取り合いの本当の確かめは UI テスト | 先に手のひらを置き、0.1〜0.3 秒後に Pencil を下ろす書き方では、触れた瞬間だけの判定は通ってしまう。`fingersDown` は入れ物の順番しだい。PencilKit のクリックの表示の部品は自分の側で同時を「いいえ」と答える（`docs/R1_0_1.md:118-128`）。UIKit には掛けた失敗の要求を外す口が無い。単体テストでは gesture environment が動かない（`InkCanvasViewTests.swift:725-727`） |
| 0i-60 | 落とし所を 2 段に | 12/6 09:00（V の前。第 4 版: 12/5 09:00 ごろ、§15.2）に D1 で緑でない物を切り、V と TestFlight にはそろった物だけ。12/10 09:00（第 4 版: 12/8 09:00 ごろ）は確かめ表で × のまま直りそうにない物だけで、切ったら新しいビルドで行 1 と触れた行、替えた文で「この内容で入れてよい」をもらい直す。1〜4 は 1 つの定数 `EventFeatures` で切り、テストは定数から期待を引く。問い 3 に 4 を平たく書き、「(4) だけは回さず待つ」（C）を選べるようにする | 1.4.3 は決めを V と TestFlight の前に置き、遅い場合のもらい直し・やり直す行・替える物の一覧・1 か所の切り替えまで決めていた（R1_4_3_CONTRACT.md:1042・:1129・:376-377）。4 は iPhone の既定（「指でも書く」オン）で機能そのものが入らない形なので、本人が知らないうちに同意したことにしない |
| 0i-61 | (a) の先の試し | D0 の後・D1b の前（12/2〜12/3）に、取り込まない枝 `r15-alt-a`（ui-tests だけ）で (a) の最小の行と UI テスト 1 本を走らせ、(a) か (b) かを D1b の前に決める | (a) が効くかは UI テストでしか分からず、UI テストは速い道で走らない。D1 の通しの run（12/5）まで待つと、(b)・(c) と進むたびに 2〜5 時間の run が重なり、12/10 と 12/18 に当たる |
| 0i-62 | App Store の説明と宣伝文 | （12/2 にリードが直した）説明を書き直す: ja は `description-1.5-draft.txt` ＋ 指で動かす行、ほかの 15 ロケールは自由メモ・拡大と縮小・横つなぎ・指で動かす の行を足す（§7.4.1）。宣伝文は 1.4.4 の公開の後に `r15-w-storetext` の字で替え、1.5 では替えない | 説明は版を出す時にしか替えられず、今の説明には本人がいちばん進めたかった機能が載らない。宣伝文は版を待たずに替えられるので、言っていただいたときに |
| 0i-63 | 「指で予定を動かす」の設定 | 1.5 では作らない（§0.5 の「言っていただければ替えられること」に入れる） | 設定 › 入力 に足すと、写真の `settings` の画面（J-4・l10n・言語の写真、`ScreenshotMode.Sheet.settings`）が変わり、D1〜D2 で違ってよい所が無い決まり（§6.2）と新しい鍵（§4.1）に当たる。指の長押しは 0.5 秒のはっきりした操作で、手のひら・書く前の比べ・取り消し・↶ で守る。公開の後の重い不具合は 1.5.1 を急ぐ（§8.5）。B_DESIGN の「設定のオフが本物の安全弁」（:143）の前例は、新しい道を足した時の物 |
| 0i-64 | 型の置き場所 | `EventSpokenAction`・`EventSpokenItem` は Z の `EventPress.swift`（最初の型の commit）。キャンバスは読み上げの要素を閉包 `makeEventElements` で受け、V の関数名を呼ばない。読み上げの引数のつなぎは S が `CalendarRootScreen.swift` に書く | R4 は 1 つの commit で `DATA_1_1` の 1 行目を書き直す決まりなので、その commit が最後に作る V のファイルの型や関数を使うと、Z の枝で typecheck が通らない。`CalendarRootScreen.swift` の持ち主は S だけ |

### 11.1 1.5.1 へ残すこと

- 月のページで予定を指で動かす（別の日へ。時刻と期間を保つ。メモ欄の上で離すと取り消し）と、月の空いたマスの長押しで終日の予定を作る（P-2 A、`docs/M7_PLAN.md:607`）。
- 予定の箱の中に収まった手書きを予定と一緒に動かす（P-11 A。台帳の `moveStrokes` と組の印 `group`、`Ink/InkLedger.swift:147-157`・:682-721、M7C_CONTRACT §4.4）。**1 ページの道（設定オフ）の `moveStrokes` には組の印が付かない**（:714 の条件。2 ページ以上の窓の道だけ）ので、条件を変えるか別のしくみが要る。`pruneHistory` が「捨てた組」を返す口も要る（`docs/B_DESIGN.md` §5.2）。予定と手書きを ↶ で一緒に戻す。
- 1.5 の取り消しの枠（画面の 1 枠）を、手書きと組にする形へ広げる。
- 編集の画面の主催者の判定（招待された予定・出席者のいる予定の時刻を変えられる穴、0i-52）。出席者のいる予定を指で動かすなら、保存の前に「出席者に知らせが届きます」と確かめる形（0i-53）。
- `docs/PRIVACY.md` §3 の「何に使うか」（:38-41）に、複製と、手書きからでない作成を足すか（0i-34）。許可の説明の文の替え（審査で言われなかったとき）。
- 1.5 の落とし所で回した物（あれば）。
- ko・zh の月の札（凍結のテストが断言していて 1.5 で替えなかったとき）。

---

## 12. 確かめていないこと・出典

### 12.1 確かめていないこと【未確認】

1. 長押しの始まりで描画の認識器を切って入れ直すと、PencilKit が描きかけの線を確定せずに捨てるか（§3.7 の (a)。S0'' の取り込まない枝 `r15-alt-a` の UI テストで、D1b の前に見る）。
2. `touch.majorRadius` で手のひらと指を分ける境目（仮に 32 pt）と、Pencil を離してから 1.5 秒・成立の時の当て直しが、本人の書き方に合うか（確かめ表の行 9〜14）。手のひらだけを先に置いてじっとしている場合は、仮の数と「ほかの触れ方」だけが守る（§3.3 の残る危険）。（§14.32 で 68 pt）
3. 長押しが PencilKit の中の部品（クリックの表示など、`docs/R1_0_1.md:118-128`）と取り合わないか（長押しの側で同時を「はい」と答える形。iPhone の `EventDragUITests` の通しの run で見る）。UIKit のタップの長さの上限（非公開）と 0.5 秒の境目。（§14.33: iPad の PencilKit の編集メニュー）
4. 選んでいる間の長押し無しのドラッグと、canvas のスクロールの先取りの形（`shouldBeRequiredToFailBy` か、ずっと掛けた `require(toFail:)` と `shouldReceive` か、§3.2）。`shouldReceive` で触れ方を受けない認識器を、スクロールが待たないこと【推定】。`EventDragUITests` で見る。
5. `EKEvent.refresh()`・`rollback()` の働き（保存の前の最新の読み、失敗の後の手元の戻し）、繰り返しの回に `refresh()` したときに同じ回の値が保たれるか（違えば `mayWrite` で止まる）、`store.events(matching:)` が `fetched` と別の新しいオブジェクトを返すか、保存の後の読み直しの id が §3.10 の 7 の形と同じか、「この回だけ」で動かした後の id が変わらないこと、取り消しで戻しても切り離された回が残ること（写真モードは EventKit を呼ばないので CI では見られない。確かめ表の行 16・17）。
6. 「以降すべて」で曜日を替えたときの EventKit の答え（問い 2 の B を選んだときだけ要る）。
7. 予定の変更が Google カレンダーへ届く速さ（アカウントの同期しだい。確かめ表の行 17 の任意の分・31）。
8. 読み上げの要素の `accessibilityFrameInContainerSpace` が、canvas の縦のスクロールに付いて来るか（§3.14）。canvas に `accessibilityElements` を入れて、PencilKit の読み上げの今の動きを壊さないか。
9. 書いた直後に予定を長押ししたとき、手書きの知らせ（`pageBinding`・`onOwnInk`）が予定の操作より前に届くか（§3.11）。
10. 1.4.4 が審査中・公開待ちの間に、1.5 のビルドを TestFlight へ上げられること（1.4.4 のビルド 34 は 1.4.3 の公開の後に上げたので、同じ形の前例は無い【推定】）と、1 つのアプリで審査に出せる版が 1 つずつであること。
11. 新しい写真の段と iPad の行き先を足した後の CI の長さ（§6.1）。
12. EU の新しい製造物責任指令（2026-12-09 より後）と CRA で 1.5 にすることがあるか（S0 で読み直す）。
13. 年末の審査の遅れ（12/19〜1/4）。
14. 本人の 12/1〜12/2 の言葉の正確な時刻（§1.2 の 3。リードがチャットの記録から埋める）。
15. ko・zh の月の札を、凍結の `StickyHeaderMonthYearTests` が断言しているか（D0 で S が読む）。
16. 出席者のいる予定の時刻を EventKit で保存したときに、サーバーが出席者へ変更の知らせを送るか（iCloud・Exchange・Google でそれぞれ。1.5 では動かさないので確かめない。0i-53）。招待された予定を消すと主催者に辞退が知らされるか。
17. 元の予定の `EKAlarm` をそのまま写しに足すと例外になるか（1.5 では写しを作って付けるので確かめない）。
18. iPad で `UIImpactFeedbackGenerator` などが何もしないこと（Apple の説明どおりの見込み。確かめ表の iPad の行では振動を見ない）。

### 12.2 出典

**調べ役の地図**（2026-12-02。r15 の ab07342 を読んだだけ）: 予定の扱い（読み込み・書く口・許可・予定の種類・タップ・計画との違い・リスク 13）、入力の取り合い（認識器の一覧と関係・指と Pencil の振り分け・置き場所・今の長押しの動き・UI テストの手がかり・リスク 15）、取り消しと読み上げ（↶ のしくみ・`eventTarget` と組の印・保存データ・K-1〜K-11・読み上げ・リスク 11）、段取り（節の形・関門・本人の言葉・CI の数・店と訳の務め・教訓）。

**この契約の書き手がコードと記録で読み直した行**（`r15` ab07342、2026-12-02）: `Sources/TegakiCalendar/Calendar/EventKitService.swift:99-101`・:180-345、`Calendar/EventStoreModel.swift:25-180`・:230-265、`Views/ToastView.swift:1-47`、`Views/CalendarRootScreen.swift:20-50`・:200-212・:302・:816・:878・:1160-1170・:1243・:1262-1276・:1372・:1396・:1404・:1565-1575・:1605-1614・:2217-2260・:2268-2282・:2372・:2398-2470・:2798-2820・:3186・:3207・:3218・:3401-3415・:3512、`Views/AllDayBandView.swift:200-266`、`Ink/InkCanvasView.swift:144-150`・:396-455・:713-725・:742-820・:860-905・:950-962・:1030-1040・:1675-1683・:1700-1730・:1845-1880・:1984-2000・:2063-2097・:2540-2575・:3330-3355・:3530-3540、`Ink/InkLedger.swift:140-160`・:466-535、`Support/ScreenshotMode.swift:1-80`・:122-136・:749-780、`Support/PencilPhone.swift:61-94`、`Persistence/AppSettings.swift:115-125`・:219-226、`TegakiKit/Sources/Layout/SpanLayout.swift:104-145`・`WeekLayoutEngine.swift:136-160`・`EventRange.swift:30-115`・`PageLayout.swift:65-95`・`PaperSpec.swift:53`・:71、`Tests/TegakiCalendarTests/InkCanvasViewTests.swift:586-602`・:731-741、`ScreenPathsSpanTests.swift:1985-2005`、`SpanGuideSeenSpanTests.swift:255-272`、`CalendarRootScreenTests.swift:77`・:346-347、`StageTwoNoticeSpanTests.swift:54-60`、`EventStoreModelSpanTests.swift:90-132`、`StickyHeaderMonthYearTests.swift`（ko・zh の字の grep）。CI: `.github/workflows/build.yml` のジョブの行と上限（:142・:1922・:1927・:2262・:2393・:2859・:3442・:3626・:3747・:3803・:4030・:4932・:5627）、:515・:548・:561・:578、:699、:841、:2284、`r144` の字（30 か所）、`testflight.yml:106`・:290-298。表: `tools/span/*.sha256`・`tools/compat10/DATA_1_1.sha256`・`TegakiKit/Tests/Compat10/FROZEN.sha256`（`wc -l`、合わせて 164）。`git diff --name-status ebf8e8b b12b648 -- Tests TegakiKit/Tests TegakiKit/Sources/KitChecks`、`git diff --stat b12b648 ab07342 -- Sources TegakiKit Tests tools .github project.yml`（空）。文字: `tools/l10n/source/app-U.json`・`app-P.json`・`app-S.json` のキー（`event.*`・`recurrence.*`・`toast.event.*`・`toolbar.undo`・`allday.*`）。文書: `docs/M7_PLAN.md:1-152`・:361-512・:584-617・:665-793、`docs/B_DESIGN.md:140-152`・:296-310・:430-450、`docs/M7C_CONTRACT.md:722-745`、`docs/R1_4_4_CONTRACT.md`（全部）、`docs/R1_4_3_CONTRACT.md:677-790`・:945-1025、`docs/R1_4_4.md:1-90`・:383-420・:435-517、`docs/R1_4_3.md:806-834`、`docs/PRIVACY.md:38-44`、`docs/SUPPORT.md` の節の頭、`docs/store/review-note.txt`（全部、`wc -c`）、`docs/store/ja/whatsnew.txt`・`source-ja/whatsnew.txt`、`docs/i18n/GLOSSARY.md`・`REVIEW.md` の節の頭、`project.yml:21-23`・:92。

---

## 13. 記録

- 2026-12-02 **第 1 版**（契約の書き手。リードの指示で、4 人の調べ役の地図と M7_PLAN §2.9・§3・§4.3・§5、B_DESIGN・M7C_CONTRACT の 1.5 の口、R1_4_4_CONTRACT・R1_4_3_CONTRACT・R1_4_4.md・R1_4_3.md を読み、`r15` ab07342 のコードで主な行を読み直して書いた。手元の `docs/R1_5_CONTRACT.md` だけ。commit・push はしていない）。
  - **地図から確かめて書いた事**: 書く口が 3 つで主催者を見ていないこと、`apply` が時刻以外も書き直すこと、写真モードは書き込みが何もしないこと、`drawingPolicy` が更新のたびに入れ直されること、最後に Pencil を離した時刻が横つなぎの状態にしか無いこと、`GatedAction.deleteEvent` が使われていないこと、トーストに押せる物が無く 3 秒・6 秒であること、↶ が台帳だけで画面が本人の手書きの知らせを 2 つ受けていること、`eventTarget` が返すのはページと局所の点であること、凍結のテストが読む型と字（`GatedAction` 19・トーストの数・`guide.close()` 3 つ・`revealRect` の字・probe の字）。
  - **地図と違えた所・足した所**: (1) ↶ の順番は、台帳に通し番号を足す案（台帳＝凍結の 2 行目に触れる）ではなく、画面が今受けている手書きの知らせで数える形にした（2 行目に触れずに済む。0i-16）。(2) Pencil 専用の新しい認識器は足さず、今の `touchObserved` で受ける（0i-47）。(3) 浮かせた箱・つまみ・メニューは画面の重ねにし、元の箱は紙に残す（紙から 1 件除くと重なりの列が組み直されるため。0i-46）。(4) 消しゴムで「指でも書く」オンのときは長押しを止める（指が先に消すため。0i-49）。(5) 審査メモの 1.5 の段を英語が主の形で書き、バイト数を計算した（M7_PLAN の案は日本語だけだった）。(6) 自動のテストが本物のカレンダーに書かない決まり（E-6）と、写真モードの書ける見本で UI テストに移動と点が残らないことを見せる形（0i-24）。(7) 本人への問いは 3 つ（となりの週へ運ぶ・繰り返しは「この回だけ」・落とし所）に絞り、ほかは既定と「言っていただければ替えられること」にした。
  - 第 2 版は、見直しの指摘を入れて書く（S0）。
- 2026-12-02 **第 2 版**（直し役。3 つの目（コードの事実・カレンダーの安全・段取りと本人）の指摘 55 件を、`r15` ab07342 のコードと記録で 1 件ずつ確かめて入れた。手元の `docs/R1_5_CONTRACT.md` だけ。commit・push はしていない）。
  - **型と順番**: 読み上げの型を Z の最初の型の commit に移し、キャンバスは要素を閉包で受ける。E は K の上、V は Z の型の上、S は Z の R4 と V を取り込んでから画面をつなぐ（0i-38・0i-64）。R4-1 の置き場所を `onZoomFitChange`（:260）の後に。
  - **キャンバス**: 待ちを `applyPending()` の頭に（落ち着き待ちの Task が直接呼ぶ :1929）、偽に戻った時の `requestApply` と `.paperApplied`（R4-6・R4-6b）。`holdForEvent` は選んでいるだけの間は偽（0i-58）。(b) のふるいと `.pressStrokes` を横つなぎの道（`screenNewStrokesInBand`・`detachSpan`）にも、外すのは長押しの指の線 1 本だけ（R4-9）。`detach()` で `.cancelled(.window)`（R4-14）。長押しは canvas の子のビューの指を取る認識器のすべてと同時。`require(toFail:)` の付け外しはしない。単体テストで確かめられる物の限り（§5.5）。
  - **手のひら**: 認識器を子のクラスにし、触れた時（`event.allTouches` でほかの触れ方を数える）と成立の時（Pencil が下りたら失敗）に当てる。選んだ予定のドラッグにも。動いている途中の大きな触れ方・Pencil・2 本目の指で、つまみとドラッグも取り消す（0i-59）。
  - **カレンダーの安全**: 出席者のいる予定は動かさない（0i-53）。吸着は差を丸める（0i-54）。新しく読んだ 1 件に、持ち上げた時と比べてから書く・id の一致・書いた後の id（0i-55）。`move` に span を持たせない（0i-56）。取り消しの枠の期限・編集の画面の保存で捨てる・複製の比べ（0i-57）。長さ 0 の予定・通知の写し・繰り返しの問いの閉じ方・UIKit の取り消し・読み上げの削除の確かめ・招待された予定のメニュー・記録の中身。
  - **段取り**: 落とし所を 2 段（12/6・12/10）と 1 つの定数に、問い 3 に (4) を書いて C を足す（0i-60）。(a) の先の試し S0''（0i-61）。iPad の UI テストを fixed-rows-shots に、通しの run の間は速い道を push しない。新しい UI テストの値の落ちは後で通っても本当の落ち、`pk`・`ink` は 2 回読む。Duo は D1 の後と V の後。D2 のアプリのキーの訳し直しは V と S の後。D4 の関門に EU の読み直し。説明の 1 行（0i-62）、安全弁の設定は作らない（0i-63）、確認ページに今ある字の替え。
  - **本人の確かめ表**: 共有していない「てがきテスト」のカレンダーで、最後にカレンダーごと消す。手のひらの行を 9〜14 に（先に手のひら・書く前・選んだ後）、振動は iPhone だけ、「取り消す」の 10 秒に合わせて ↶ に、日をまたぐ予定・消しゴム・手書きの後の ↶ の行を足し、iPhone の 2 本指の行を iPad の指 1 本の行に替えた（26 → 33 行）。閲覧専用は自動の確かめで見る。
  - **事実の直し**: `EventRange.date`（`EventGeometry.date` は無い）、窓の読みは `fetched` を置き換えない（置き換えるのは見ているページの `reload()`）、`DuoFoldTests` は凍結の表に無い、全部のソースを読むテスト 3 つ、設定の版の行の長押し、1 ページの道は `isSheetOpen` を渡していない、審査メモの言い過ぎ（3,951 バイト）、写真は 10 枚で `--screenshot-drag` の状態だけ、K-5 の当てはめ（「ここに予定を作る」の墓標）。
  - 本人への問いは 3 つのまま（問い 1 の既定の字を「つながって読み込まれている前後のページまで」に、問い 3 に (4) と C を足した）。
- 2026-12-02 14:08 **第 3 版の追記**（書き手。リードの指示で、第 2 版の後に `docs/R1_5.md` に書かれたリードの決めのうち、この契約の字と食い違う物・字を細かくする物を、新しい §14 にまとめた。頭の注にも 1 段を足した。コードの事実は、まとめの枝 `r15-w-all` の頭 a9741af を `git show`・`grep` で読んで確かめた。前の節は書き替えていない。枝 `r15-w-k3`（`r15` ae89410 の上）、手元だけ。push はしていない）。
  - **リードの指示の一覧の物**（§14.1〜§14.14）: 小さな動きの字（§0.1・§7.6。`docs/R1_5.md` の D1a のリードの決め 3 が「§13 に書く」とした物）、新機能の文の 2 か所（§7.4）、説明の 1.5 の行の「時刻のある予定」（§7.4.1）、審査メモの日本語の要約（§7.5）、キャンバスの中の予定の当たり（§3.2）、id がちょうど同じ予定が無い時（§3.10 の 2）、「Localized の撮る段」は XCUI の段（§6.1。D0 のリードの決め (a) が「§13 の注は第 3 版で」とした物）、`store-shots.yml`（§2 と §6.6 の食い違い）、`.withEvents`（§2・§2.1・R4-1）、R4 の commit の数（§4.5・§8.1 の D1b）、変異の場所 MV3・ME8・MZ4（§5.8・R4-11）、「取り消す」の訳（§7.1・§7.3）、韓国語・中国語の月の札（§1.5・§7.2 の 1・§5.5・§6.4・§0.4・§11.1・0i-30）、読み上げの道・探りの印・選びの無いメニュー・(a) の確かめ（§2.1・§3.5・§3.7・§3.8・§3.14・§5.8・§12.1）。
  - **書き手が見つけた物**（§14.15〜§14.29）: §6.1 の段の上限の決まりと数、速い道の組の新しいクラスを D0 で、KitChecks の閾値を上げる時、役ごとの速い道を省くこと、§2.1 の形の細部（`resized` の最短ほか）、E の見直しの直しの記録、閲覧専用を先に止める順、読み上げの細部、狭い幅のメニュー、浮かせた箱と置いた箱、審査メモの英語の字とバイト数、SUPPORT の削除の字、J-4 の版の字の位置、読み上げの枠の単体テスト、1.5.1 へ残すことの足し。
  - **【未確認】のまま**: `store-shots.yml` について、§2 と §6.6 のどちらを採るかのリードの字（§14.8。見直しの直しで「リードの決め待ち」にした。書き手の読みは【推定】で、前の節を替えない）。
  - **リードが決めた**（14:35）: 上の `store-shots.yml` の項は、リードが §14.8 の書き手の読みを採った（§14.8 の終わりの「リードの決め」）。
  - V に入る物（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml`）は変えていない。
- 2026-12-02 14:34 **第 3 版の追記の見直しの直し**（直す役。2 つの目の見直しの指摘を、`docs/R1_5.md`・この契約・`r15-w-all` a9741af で 1 件ずつ確かめて、§14 と頭の注と §0 の指す 1 行に入れた。枝 `r15-w-k3`、手元だけ。push はしていない）。
  - **must**: §14.22。読み上げの「前の日へ」「次の日へ」は、1 ページの道（「前後のページを横につなげる」がオフ）ではページの外へも動かせる（指と違う）【事実: `spokenMoveIsInReach`・`testSpokenDayMovesOnOnePage`】。本人向けの字も直し、「落とし所 1」を「§8.5 の表の 1」にした。
  - **should**: §14.11 の MV3 で `EventAccessibilityTests` は落ちない（【未確認】を【事実】に。§5.5 の V・S の行と §10 の行を指した）。§14.2・§14.3 のわけは記録（`docs/store/PROPOSALS_1_5.md`・`docs/i18n/REVIEW.md` §23）にあった（【推定】を【事実】に。§14.3 に日をまたぐ予定を足した）。§14.8 を「リードの決め待ち」にし、前の節を替えないと書いた。§14.1 に、ほんの少し動かして離した時の形・§9 の行 27 の読み方・§10 と 0i-54 の守り（丸めと留め金）を足した。頭の注に「本人向けの字」の項の一覧、§0 の替わる文の後ろに §14 を指す 1 行（6 か所）。§14.13 に §2・§5.1・§8.1・§12.1 の 15 を足した。新しい §14.30（店の写真と宣伝文の確認ページ）と §14.31（選んだ予定のドラッグの先取りの形）は、見直しの目が見つけた物。
  - **nit**: §14.8 の枝の頭を 0a064ee に。前の字の一覧の足し（§14.8・§14.9・§14.10・§14.18・§14.19）。この §13 の節の一覧を §14 の見出しにそろえた。§14.23 の `ToastView.swift` の字、§14.18 の手順 4 の順、§14.1 の「10 pt 以上」、§14.19 の `liftable` の答え、§14.21 の字。
  - 採らなかった指摘は無い。V に入る物は変えていない。

- 2026-12-04 02:1x **第 4 版の追記**（取り込みの役。リードの指示で、1.4.5 の契約 §8.6 の「`r15` の `docs/R1_5_CONTRACT.md` にリードが足す追記」の 10 項を、新しい §15 にまとめた。1.4.5 の確かめた commit 9788e79 を `r15` へ入れる取り込み 1 の commit 6d38c84（枝 `r15-w-m145`、`r15-w-ch` fadd204 の上）の次の commit。頭の注と §0.3・§0.4・§8.1・§8.5・§9・§10・0i-39・0i-60 は、字を替えずに新しい日と §15 の指しを書き足した。§9 に行 38・39 を足した。追記 1〜3 の日は、1.4.5 の契約を書いた時（12/3）の見込みの日だったので、今の進み（1.4.5 の V は 12/3 23:11 に始まった）から数え直して【推定】とした。V の数（追記 10）は、両方の木を同じ数え方で数え、数えられない物は「V の前に数える」とした。手元だけ。push はしていない）。
  - V に入る物（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml`）は、この版の commit では変えていない（取り込み 1 の commit で 1.4.5 の物が入った）。

- 2026-12-04 02:38 **第 4 版の追記の見直しの直し**（直す役。2 つの目（取り込みの安全・事実）の見直しの must と should を、この契約・`docs/R1_5.md`・1.4.5 の契約（6d38c84 の木と `r145` 94b93ea）・確認ページの道具 `confirm15` の `build_page15.py` で確かめて入れた。枝 `r15-w-m145` の、第 4 版の追記の commit（e31058b）の次の commit。手元だけ。push はしていない）。
  - **must**: §0.4 の確認ページの点の最後の 1 文に、落とし所 2 の新しい日（12/8 ごろ。§15.2）を書き足した（12/10 だけが残っていた）。
  - **should**: §9 の行 38 に、1.4.5 の §9 の頭の「長くて」の決まり（40 秒を過ぎたら別の日のマスでもう 1 回だけ。2 回とも過ぎたら ×）を書き、「開き直す」を すること の欄へ移して、次の行の始まりの形（2027 年 6 月の月のページ）を書いた。行 39 は、まだ線の無い別の日のマスに書き、合格に「iPad の線が出る」と「同期中…」の書き添えを入れた（1.4.5 の行 8 と、1.4.5 の契約 §13 の 00:57 の注のとおり）。§15.4 の要約もそろえた。§0.3 の落とし所 1 の行と §15.1 の同じ行に「最後の自動の確かめが早まれば、その前」（日より順が先。§15.2）。§1.5 の EU の行に、公開が 12/9 の前になりうることと、守りは 12/9 より後の形のままであること。§15 の「日付について」に、1.4.5 の契約 0j-25 の「12/10 ごろから」も使わないことと、守りは順であること。§15.4 の `confirm15` の点を事実に合わせた（守りは §9 の行 1〜33 と、版の頭の注・§13 の項・節の番号。D3 の前に教える。§15.9 を待たない）。§15.10 の速い道の行の内わけ（新しい 9 と、1.4.5 が替えた `CloudKitDatabaseMapTests` と、凍結の 3）。
  - 安全の目の should（本人の締めが早まったことを、次の報告で本人に一言そえる）は、リードの仕事なので `docs/R1_5.md` の「この後」に書いた。
  - **nit** は入れていない。ただし安全の目の N5 の「`docs/R1_5.md` の「この後」に、`confirm15` に第 4 版を教えると書く」は、事実の目の S1 と同じ事なので入れた。残りの nit は `docs/R1_5.md` の「2 つの見直しと直し」に一覧した。
  - V に入る物は変えていない（docs の 2 ファイルだけ）。

（結果は `docs/R1_5.md` に書く。ここは契約の版の記録だけ。）

---

## 14. 第 3 版の追記（2026-12-02）

- **この節の決まり**: 第 2 版の後に、リードが `docs/R1_5.md` に書いた決め（「リードの決め」）のうち、この契約の字と食い違う物と、字を細かくする物をまとめる。前の節は記録として残し、書き替えない。**食い違う所は、この節が優先**。
- **確かめ方**: 決めとわけは `docs/R1_5.md`（`r15` ae89410 の物）で読んだ。コードの事実は、まとめの枝 `r15-w-all` の頭 a9741af を `git show`・`grep` で読んだ。行番号は断りが無ければ a9741af の行。パスは頭の注と同じく `Sources/TegakiCalendar/` からの相対。印（【事実】【推定】【未確認】【計算】）も頭の注と同じ。
- **出どころ**: 「`docs/R1_5.md`「…」」は、その記録の節の見出しの頭。
- **書き手が見つけた**: リードの指示の一覧に無く、書き手が `docs/R1_5.md` を読んで見つけた物（§14.15〜§14.29）。
- **見直しで見つけた**: 書き手の一覧に無く、見直しの目が見つけ、直す役が記録とコードで確かめた物（§14.30・§14.31）。
- **リードの決め待ち**: 食い違いを決めたリードの字が記録に無い項（§14.8）。その項の読みは、リードが `docs/R1_5.md` に決めを書くまで前の節の字を替えない（上の「この節が優先」を当てない）。
- この節は docs だけ。V に入る物（`Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml`）は変えていない。

### 14.1 小さな動きの字（§0.1・§7.6。本人向け）

- **直す所**: §0.1 の「週と日のページ」の 2 つ目の点の括弧と、§7.6 の FAQ の「15 分に満たない動きでは変わらない」。
- **前の字**: §0.1「指を離すと保存されます（15 分に満たない小さな動きなら、何も変えません）。」。§7.6「15 分に満たない動きでは変わらない」。
- **新しい字**: 「指が少し動いたくらいでは、何も変わりません（動かした量は、近い 15 分の目盛りに合わせます）。」【事実: `r15-w-all` の `docs/SUPPORT.md:73`。英語は `docs/SUPPORT.en.md:78` の "A slight movement of your finger changes nothing (the distance you move it is rounded to the nearest 15-minute step)."】
- **本人向けの字**（§0.1 の括弧の替わり）: 指を離すと保存されます。指が少し動いたくらいでは、何も変わりません（動かした量は、近い 15 分の目盛りに合わせます）。ほんの少しだけ動かして離したときは、予定は動かず、「動かさずに離す」と同じようにメニューとつまみが出ることがあります。
- **わけ**: 作りは、縦の差を近い 15 分に丸める（`EventDrag.snappedDelta`。ちょうど半分は 0 から遠い方。§3.4・0i-54）。7.5 分の動きで 15 分動くので、「15 分に満たない動きでは変わらない」は作りに合わない。小さな揺れで書かないのは、丸めではなく**指の遊びの留め金**の働き: 画面で 10 pt 以上動くまでは（`EventDrag.touchSlop`、`isPastSlop(from:to:zoom:)`。10 pt ちょうどで真）、元の日と差 0 を渡し、書かない【事実: `TegakiKit/Sources/Layout/EventDrag.swift:30-32`・:74-79・:99-103、画面の留め金は `Views/EventDragController.swift` の `pastSlop`（:457 ほか）】。作りは替えない。
- **離した時**【事実: `Views/EventDragController.swift` の `pressEnded`（:704-713）と `letGo`（:862-868）】: 長押しで持ち上げた予定を、留め金が偽のまま離すと、「動かさずに離す」と同じ（選んで、メニューとつまみが出る）。留め金が真でも、丸めた差が 0 で日も同じなら、何も書かずに浮かせた箱を消す（選びもメニューも出ない）。
- **§3.4 の字も細かくする**: §3.4 の「指が 1〜3 pt 震えて離しても…書き換わらないように」を守るのは、丸めではなく留め金。iPhone の週の等倍（倍率 0.28）では 3 pt の揺れが約 8 分になり【計算: 3 ÷ 0.28 ＝ 10.7 lu、週は 80 lu で 1 時間】、丸めると 15 分動いてしまうため。留め金は、持ち上げた時（とつまみ・選んだ箱に触れた時）から 1 つ。偽の間は `moved`・`resized` が nil で書かない。自動スクロールも留め金が真になってから始める。キャンバスの `.ended(moved:)` の moved も同じ決まり。
- **§10・0i-54 の字も細かくする**: §10 の危険の行「15 分の目盛りに乗っていない予定が、指が少し震えただけで丸められて書き換わる」（減らし方「差を 15 分に丸め、0 なら書かない（0i-54）。変異 MK5」）と、0i-54 のわけ（「指が 1〜3 pt 震えただけで書き換わり」）の守りは、差の丸めと留め金（`EventDrag.isPastSlop`、画面の `pastSlop`）の 2 つ。MK5 は丸めの側の変異。留め金を見るのは、KitChecks の `eventDragSlopChecks`（`TegakiKit/Sources/KitChecks/EventDragChecks.swift:1011`）と `EventDragControllerTests.testNoWriteWithoutAMove`（`Tests/TegakiCalendarTests/EventDragControllerTests.swift:414`）【事実】。§5.8 の変異の表に、留め金を壊す行は無い【事実】。
- **§9 の確かめ表の行 27 の読み方**: 行 27 の「「テスト1」を長押しして少し下へ動かして離す」は、「はっきり（1 時間ほど）下へ動かして離す」と読む。ほんの少しだと、上の「離した時」のとおり、予定が動かないか、選ばれたままになる。選ばれた予定の上の指 1 本は予定を動かす（§14.31）ので、「紙が流れるだけで、予定は動かない」が × に見えることがある。行の字は、ビルドの番号を書いて表を渡す時に替える。
- **出どころ**: `docs/R1_5.md`「D1a（K・E…）」のリードの決め 2・3、「D2 の前半」のリードの決め（05:1x）(1)。作り: K 07fe0be（`touchSlop`・`isPastSlop`）、S 905e9c7（画面の留め金）。字: 47bbcae（`r15-w-d2`。今は `r15-w-all` に入っている）。

### 14.2 新機能の文の 2 か所（§7.4。本人向け）

- **直す所**: §7.4 の案の 4 つ目の点の 2 か所。ほかの 7 つの点は案と 1 字も同じ【事実: `r15-w-all` の `docs/store/ja/whatsnew.txt` と案の `>` の行を `diff`】。
- **前の字**: 「動かした予定は、すぐ下に出る「取り消す」か、…」と「招待された予定や出席者のいる予定は、指では動かさず、編集画面で変えます。」
- **新しい字**: 「・動かした予定は、画面の下にすぐ出る「取り消す」か、ツールバーの ↶ で元に戻せます。繰り返しの予定は「この回だけ」動かします。招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。」【事実: 同じファイルの 4 行目】
- **本人向けの字**: 新機能の文の 4 つ目の点は、上の字になります。「取り消す」が画面の下に出ることと、編集画面で変えるのは出席者のいる予定であることを、はっきり書きました。
- **わけ**【事実: 記録。`r15-w-all` の `docs/store/PROPOSALS_1_5.md` §1.1 の (a)・(b)、`docs/i18n/REVIEW.md` §23 の F4・G4（nit）と F1・G1（should）。リードは 05:1x に了承】: (a)「すぐ下に出る」は、ja だけを読むと「予定のすぐ下」とも読める。トーストは画面の下に出る（§0.1）。11 の訳は前から「画面の下にすぐ出る」の意味なので、訳は替えていない。(b) 前の字は、招待された予定も編集画面へ案内していた。アプリは招待された予定に「この予定は変更できません」と出し、メニューは「開く」だけ（§0.1・§3.9）。編集画面で時刻を変えられるのは、契約が 1.5 では直さないとした「編集の画面の穴」（§3.9）で、店の文がそこへ案内する形だった。11 の訳は、この 1 文を訳し直した。
- **出どころ**: `docs/R1_5.md`「D2 の前半」のリードの決め（05:1x）の「判定の should の直し（招待された予定は「指では動かせません」、…ja の「画面の下にすぐ出る「取り消す」」など）も了承」と、同じ節の「残り」の「§7.4 の 2 か所…は第 3 版で今の字に合わせる」。commit 437ab8e（案の字のままだった 43a683e との違いはこの 2 か所だけ【事実: `diff`】）。ほかの 15 ロケールは X の訳。

### 14.3 App Store の説明の 1.5 の行（§7.4.1。本人向け）

- **直す所**: §7.4.1 の 1.5 の行（第 2 版の記録の字と、リードの直し（12/2）の「1.5 の 1 行」）。
- **前の字**（第 2 版の記録）: 「・予定をタップして編集・削除できます。指で長押しして、時刻や日、長さを変えることもできます。…」
- **新しい字**（ja、`docs/store/ja/description.txt` の 8 行目。ja の説明の点は句点なし、`source-ja` は句点つき）: 「・週・日のページでは、時刻のある予定を指で長押しして、時刻や日、長さを変えることもできます」。「時刻のある予定を」に限るのは 16 ロケールとも【事実: 47bbcae は 13 のファイル（ja・source-ja と 11 の訳）の 8 行目だけを替えた。en-GB・en-AU・en-CA・fr-CA は写しの決まり（§7.4）】。
- **本人向けの字**: App Store の説明では、指で動かせるのは「時刻のある予定」と書きます（終日の予定や日をまたぐ予定は、指では動かせないため）。新機能の文の 1 つ目の点（「週・日のページで予定を指で長押しし」）は替えていません。
- **わけ**【事実: 記録。`r15-w-all` の `docs/store/PROPOSALS_1_5.md` §2.1 の表の「時刻のある」の行と §7 の 2、`docs/i18n/REVIEW.md` §23 の F10・G6（nit。判定は「直さない、記録だけ」だったのを、リードが 05:1x に替えると決めた）】: 「予定を」だけでは、週・日のページの終日の欄の予定や日をまたぐ予定も動かせると読める（§3.4・§3.8）。SUPPORT の FAQ の 1 文目「時刻のある予定を指で動かせます」と同じ語。語は GLOSSARY §9.1 の 27 行目「時刻のある予定」（8aead49）。
- **新機能の文は替えない**【事実】: 判定 F10・G6 もリードの決め (2) も、説明の 1.5 の行だけの話。新機能の文の 1 つ目の点「週・日のページで予定を指で長押しし」（`docs/store/ja/whatsnew.txt` の 1 行目）は §7.4 の案のまま。
- **出どころ**: `docs/R1_5.md`「D2 の前半」のリードの決め（05:1x）(2)。commit 47bbcae（本文は「docs/store/PROPOSALS_1_5.md §7」を指す）。

### 14.4 審査メモの日本語の要約（§7.5）

- **前の字**: 「…開く・複製・削除のメニュー。取り消せる。Apple Pencil は書くだけ）。…」
- **新しい字**: 「…開く・複製・削除のメニュー。取り消せる。Apple Pencil では予定は動かない）。…」【事実: `r15-w-all` の `docs/store/review-note.txt:28`】
- **わけ**: 英語の 2 の頭 "Apple Pencil never moves events" とそろえる（記録の字）。
- **出どころ**: `docs/R1_5.md`「D2 の前半」のリードの決め（05:1x）(3)。commit 47bbcae（commit の本文で 3,980 → 3,992 バイト）。英語の段の替わりとバイト数は §14.25。

### 14.5 キャンバスの中の予定の当たり（§3.2）

- **直す所**: §3.2 の「押した所の予定」に注を足す。前の字（「画面が渡す `eventAt(point, zoom)`」）は替えない。**字を細かくする物で、食い違いではない**。
- **新しい決まり**: キャンバスの中で予定の当たりを見るときは、`appliedLayout` を使わない。画面が渡す当たり（`parent.eventAt`。中身は画面の今の配置）か `parent.layout` を使う。
- **わけ**: `appliedLayout` は形（kind・page・大きさ・セル）が替わったときだけ替わり、最初の配置の後に読み込まれた予定を持たない。S0'' の 1 回目（run 46710136378）は、試しの行が `appliedLayout.hit(at:)` を聞いていたので、予定の上でも「当たり無し」（`Hn`）になり、答えにならなかった。`parent.layout.hit(at:)` に直した e4c11dd（`r15-alt-a`）の 2 回目（run 46714477690）は緑【事実: 記録と e4c11dd の差】。
- **コード**【事実】: 本番のキャンバスは `parent.eventAt(paper, zoom)` で当たりを見る（`Ink/InkCanvasView.swift:1957`）。(a) の切り替えは、この当たりの予定の上で、Pencil が紙に無い時だけ（`EventPress.dropsFingerStroke`、:2030）。`appliedLayout.hit` は 0 件。画面の `eventAt` は 2 つの道ともタップと同じ答え（1 ページの道は `Self.tapTarget(layout: layout, …)`、`Views/CalendarRootScreen.swift:1473-1476`。横つなぎは `paths.span` の当たり、:3340 から）。
- **出どころ**: `docs/R1_5.md`「S0''（`r15-alt-a`…）」の run 46710136378 の「わかったこと 2」と「リードの決め（03:40）」、「D1c の後半・D1u と C」のリードの 1 行ずつの見直し。

### 14.6 id がちょうど同じ予定が無い時（§3.10 の 2）

- **前の字**: §3.10 の 2「0 件・2 件以上なら書かずに `.eventNotFound`」。
- **新しい決まり**: 0 件・2 件以上のとき、その項目（`calendarItemIdentifier`）がカレンダーにまだあれば `EventMoveError.changedElsewhere`（トースト「ほかの所で予定が変わっていたため、変更しませんでした」）、無ければ `.eventNotFound`。どちらも書かない（E-4 は同じ）。
- **わけ**: 繰り返しでない予定は、ほかの所で時刻が替わると id（`calendarItemIdentifier@<開始の秒>`）も替わるので、ちょうど同じ id は見つからない。そのまま `.eventNotFound` にすると、§0.6 の本人への約束（「ほかの所で予定が変わっていたため、変更しませんでした」）と違う字が出る。
- **コード**【事実】: `EventMoveRules.noExactMatchError(itemExists:)`（`Calendar/EventMoveRules.swift:157-158`）を、`EventKitService` の `move`（`Calendar/EventKitService.swift:327`）と写真モードの見本（`Calendar/DemoEventBook.swift:95`）が呼ぶ。
- **出どころ**: `docs/R1_5.md`「D1a（K・E…）」の「見直しの直しで替わったこと（記録）」(1)。E 397f2ba。

### 14.7 「Localized の撮る段」は XCUI の段（§6.1）

- **直す所**: §6.1 の「Localized の撮り直しの守り」の点の「Localized の撮る段にも足す」。
- **新しい読み**: 撮り直しの守り（シミュレータの止まりの一覧・端末を起こし直して 1 回だけ撮り直す）を置く「Localized の撮る段」は、**Localized の XCUI の段**（「Localized XCUI shots (iPhone 17, 1.4.2)」）。simctl で撮る「Shots (13-inch iPad and iPhone 17)」には置かない（その段の余りは上限 55 → 70 で取る）。同じ §6.1 の「段の上限の直し」の括弧の「Localized の撮る段 52.05 / 55 分」は、simctl の段のことでそのまま。
- **一覧の字**（リードの決め (b)。同じ §6.1 の点を細かくする）: XCUI の段の一覧（span-shots-my と同じ 8 つ）に、§8.1 の実行機の型の文から「Timed out while evaluating UI query」「Failed to terminate」の 2 つを足す。ほかのジョブの一覧は替えない。
- **わけ**: simctl の段は xcodebuild を走らせないので、一覧の字（XCTest・xcodebuild の失敗の字）が出る所が無い。1.4.4 で撮り直しを 2 回使わせた止まりは、XCUI の段の「Timed out while evaluating UI query」（`docs/R1_4_4.md:497-498`）。
- **コード**【事実】: `r15-w-all` の build.yml の XCUI の段（:3346、上限 60）の一覧に 2 つの字がある。simctl の段（:3135、上限 70）には一覧が無い。
- **出どころ**: `docs/R1_5.md`「リードの決め（D0 の push の前。2026-12-02 03:04 JST）」(a)(b)。D0 3d8461e、見直しの直し ecf1457。

### 14.8 `store-shots.yml`（§2 と §6.6 の食い違い。リードが決めた）

- **食い違い**【事実】: §2 の「変えないもの」に `store-shots.yml` がある（「…`Resources/InfoPlist.xcstrings`。`store-shots.yml`。`tools/duo/idiom-allow.txt`。」）。一方 §6.6（第 2 版の後にリードが入れた字）は「`r15-w-memoshots` は D0 の前か D1 の前に `r15` へ `--no-ff` で入れ、1.5 の `store-shots.yml` も同じ撮り方にする」。`r15-w-memoshots`（12/2 14 時の頭は 0a064ee。b38b235 の上に `tools/shots/ink_ref.tsv` の 33 行を足した commit）は `store-shots.yml` を替える（ab07342 から ＋71/−9。週・日の起動に `--screenshot-store-memo` と `--screenshot-offset`）。`docs/R1_5.md` の D0 の宣言は「`store-shots.yml` は契約 §2 で変えない」と書く（:66。枝の名前の行を足さないわけとして）。
- **書き手の読み**【推定。リードの決め待ち】: §2 の `store-shots.yml` は「**1.5 の機能のためには変えない**（店の写真は撮り直さない、§6.6・0i-35）」と読み、§6.6 の週・日の撮り方（`r15-w-memoshots`）は入る。§6.6 の字の方が後で、本人の 12/2 の言葉（§1.2 の 5）から来ているため。D0 で枝の名前の行を足さなかったことは、この読みと食い違わない（`store-shots.yml` は `gh workflow run store-shots.yml --ref <枝>` で起こし、枝の名前で走り方を決める行が無い）。
- **この項は前の節を替えない**: リードが `docs/R1_5.md` にどちらを採るかを書くまで、§2 の字（`store-shots.yml` を変えない）がそのまま効く。この項には、§14 の頭の「食い違う所は、この節が優先」を当てない。
- **同じ向きの字**: §1.4 の「App Store の写真の撮り直し（0i-35）」と、§6.4 の表の「店の写真（store-shots） | 撮らない・変わらない（0i-35）」も、上の読みなら「1.5 の機能のためには」の意味になる。
- **入れる時**: §6.6 の「D0 の前」は、D0 の commit ができたので使えない。`docs/R1_5.md` の D0 の見直しの 1 の決まりは「D0 の通しの run の関門 1〜8 を読んだ後、D1 の前」（D0 の run を読む前に入れると、関門 1 の単体 1,135 と関門 5 の `git diff b12b648 -- Sources …` の空が崩れるため）。その枝の最初の push の前に `r15` をその枝へ merge する（rebase しない）。これは直す役の決まりで、リードは 03:04 に 6 件を読んだ（了承の字があるのは見直しの 3 の 4 つだけ）【事実: 記録】。
- **今の状態**【事実: `git merge-base`、12/2 14 時】: `r15-w-memoshots` は `r15`（ae89410）にも `r15-w-all`（a9741af）にも入っていない。
- 【未確認】§2 と §6.6 のどちらを採るかの、リードの字。`docs/R1_5.md` を `store-shots` で grep すると :66・:133 だけで、この食い違いを決めた字は無い。
- **出どころ**: `docs/R1_5.md`「本人の言葉（2026-12-02）」の 00:2x のリードの決め、「D0 の前もっての宣言」（:66）、「D0 の見直し（6 件）…」の 1。
- **リードの決め（2026-12-02 14:35 JST。`docs/R1_5.md` の「契約の第 3 版の追記」の節）**: 書き手の読みを採る。§2 の「`store-shots.yml` を変えない」は「1.5 の機能（予定を動かす・作る）のためには変えない」の意味で、本人の 12/2 の言葉（§1.2 の 5）から来た §6.6 の週・日の撮り方（`r15-w-memoshots` の `store-shots.yml` の ＋71/−9 と `tools/shots/ink_ref.tsv`）は入る。それ以外の `store-shots.yml` の替わりは 1.5 では入れない。§1.4・§6.4 の「店の写真は撮らない・変わらない（0i-35）」も同じく「1.5 の機能のためには」と読む（1.5 の機能の画面で店の写真を撮り直さない）。入れる時は上の「入れる時」のとおり（D0 の関門の後、D1 の前、`r15` をその枝へ merge してから `--no-ff`）。これでこの項は §14 の頭の「食い違う所は §14 が優先」に入る。

### 14.9 新しい引数は `.withEvents(…)` で渡す（§2・§2.1・R4-1）

- **前の字**: §2 の `CalendarRootScreen.swift` の行「新しい引数は 2 つの InkCanvasView( の最後に足す」、§2 の「画面の字で守られた所」の最後の点「新しい引数は、2 つの `InkCanvasView(` の呼び出し…の今の引数の後ろに足す」、§2.1 の「memberwise init なので呼び出しの順も最後」、R4-1、§8.1 の D1c の行「画面のつなぎ（2 つの `InkCanvasView(` の新しい引数と、読み上げの 2 つの引数）」、§8.3 の (4)「`CalendarRootScreen.swift` の 2 つの `InkCanvasView(` に 7 つの引数」。
- **新しい決まり**: 7 つの引数の宣言は R4-1 のとおり `onZoomFitChange` の後（既定値つき。`Ink/InkCanvasView.swift:269-275`）。呼び出しには足さず、2 つの `InkCanvasView(` の呼び出しの直後に `.withEvents(eventAt:eventPressMode:onEventGesture:eventSelection:holdForEvent:eventSpoken:makeEventElements:)` を付ける（`Views/CalendarRootScreen.swift:1473`・:3340）。`withEvents` は同じファイルの小さな `extension InkCanvasView`（:4245-4264）で、7 つの `var` を置いた写しを返すだけ。付けなければ既定値（1.4.4 のキャンバス）のまま【事実】。
- **わけ**: 凍結の `ZoomFitWiringTests`（`TESTS_1_4_1`）は、平らにした字で「`zoomResetTrigger: zoomResetTrigger, initialFit: currentFit, onZoomFitChange: { fit in guard !ScreenshotMode.isActive else { return } AppSettings.setZoomFit(fit, for: kind) } )`」が 2 つと数える（`Tests/TegakiCalendarTests/ZoomFitWiringTests.swift:258-260`）。引数を呼び出しの最後に足すと 0 になり、凍結のテストが落ちる（1.5 は例外 (d) を作らない、0i-22）。
- **出どころ**: `docs/R1_5.md`「D1c の後半・D1u と C」のリードの決め（`.withEvents`）。S d2a0790。

### 14.10 R4 の commit の数（§4.5・§8.1 の D1b）

- **前の字**: §4.5 の手順の頭「D1b の Z の 1 つの commit」、§8.1 の D1b の行「次に R4（§4.5、1 つの commit）」、§8.3 の (2)「次に R4 の 1 つの commit」。
- **新しい決まり**: R4 は 3 つの commit になった。5bd9c20（R4。1 行目 `79cf7b2eb0fa…`）→ 6d9de75（見直しの直し。`23a815ed9b5f…`）→ d06097c（リードの決め 3。`cbb0c4b34454…`）。どの commit も `Ink/InkCanvasView.swift` と `tools/compat10/DATA_1_1.sha256` の 1 行目を一緒に替え【事実: `git show --stat`】、どの commit でも凍結の段は OK（171）【事実: 記録】。決まりは「1 行目が替わるたびに、同じ commit で作り直す」（§4.5 の手順 1）と読む。
- **今の値**【事実】: `cbb0c4b34454bc23a8053363965a02fe34d2e7cfc60b7392bab99d2d321ccf4d`。`r15-w-all` の 1 行目と、a9741af の `InkCanvasView.swift` の `shasum -a 256` が同じ。その後の f11b285（テストの rig の直し）はキャンバスを替えていない（`git diff d06097c a9741af -- Sources/TegakiCalendar/Ink/InkCanvasView.swift tools/compat10/DATA_1_1.sha256` が空）。
- D1 の通しの run の宣言には最後の値を書く。リードの 1 行ずつの見直し（§4.5 の手順 5）は b2b5627..d06097c の全部（＋351/−3、must なし）。
- **出どころ**: `docs/R1_5.md`「D1b・D1v・D1c の前半」のリードの決め（R4 の commit の数）、「D1c の後半・D1u と C」の Z d06097c とリードの決めと、リードの 1 行ずつの見直し。

### 14.11 変異の場所 MV3・ME8・MZ4（§5.8・R4-11）

- **MV3**: 前の字は、§5.8 の表の「読み上げの「削除」が確かめを通さずに削除の口を呼ぶ」→ `EventAccessibilityTests`。**場所は `EventDragController.perform(_:eventId:)` の `.delete` の行**（`Views/EventDragController.swift:1503-1504`、`choose(.delete, eventId: eventId, context: .timed)`）【事実】。落ちるのは S の `EventDragControllerTests` だけ: `testSpokenDeleteOnlyOpensTheConfirmation`（`Tests/TegakiCalendarTests/EventDragControllerTests.swift:1185`）と、変異の字によっては同じクラスの `testReadOnlyStops` の読み上げの行（:729）【事実】。`EventAccessibilityTests` は落ちない【事実: そのクラスは自分の偽の `Screen`（:370）で `perform` を受け、`EventDragController` は頭の注（:15）に名前が出るだけ。頭の注（:15-18）も、MV3 の変異はその `perform` の `.delete` で、S のテストが捕まえると書く】。そこで `tools/mutations/m1-expected.tsv` の MV3 の行には `EventDragControllerTests` を書き、`EventAccessibilityTests` は書かない。わけ: 読み上げの道 (b)（§14.14 の 1）で、V の要素は操作を画面の `perform` へ渡すだけになり、削除の確かめは画面にある。
- **§5.5・§10 の MV3**: §5.5 の V の行の「「削除」の操作は確かめの画面を開くだけで、削除の口を直接呼ばない」は、「「削除」は画面の `perform` に `.delete` を 1 回だけ頼み、ほかの操作は `.delete` を頼まない」（`EventAccessibilityTests.testDeleteOnlyAsksTheScreenForItsConfirmation`、:434）と読み、V の行の変異の列から MV3 を外す。S の行（`EventDragControllerTests.swift`）の変異の列に MV3 を足し、`testSpokenDeleteOnlyOpensTheConfirmation` が確かめの画面を通すことを見る。§10 の危険の行（読み上げの 1 回の操作で取り消せない削除）の「変異 MV3」も、この場所の変異と読む。
- **ME8**: **場所は `EventMoveRules.exactMatchIndex(_:id:)`**（`Calendar/EventMoveRules.swift:143-150`）【事実】。`exactMatch` もこれを通り、本物（`Calendar/EventKitService.swift:478`）と見本（`Calendar/DemoEventBook.swift:160`）が直に呼ぶ。落ちるはずの物は §5.8 のまま `EventMoveRulesTests`。
- **MZ4**: 前の字は「`isAtRest` が `holdForEvent` を見ない」と、R4-11 の「`isAtRest`（:3344-3352）（`isBandMoving` は Z が読んで要れば）」。**R4-11 の行は `isBandMoving` の戻りの行**（`Ink/InkCanvasView.swift:3685` の `|| parent.holdForEvent`。`isAtRest` は :3697 で `isBandMoving` を通して偽になる）【事実】。MZ4 の場所はこの `|| parent.holdForEvent`。`docs/R1_5.md` の「:3665」は d06097c の前の行番号（6d9de75・dfc27a5 では :3665、d06097c から :3685）【事実】。契約が許す形（R4-11 の括弧）。
- **出どころ**: MV3 は `docs/R1_5.md`「D1b・D1v・D1c の前半」のリードの決め 1、ME8 は「D1a（K・E…）」の見直しの直し (4)、MZ4 は「D1b・D1v・D1c の前半」の Z の R4-11 の行。

### 14.12 「取り消す」の訳（§7.1 の注・§7.3。本人向け）

- **前の字**: §7.1 の `toast.event.undo` の注「トーストのボタン（↶ の「元に戻す」`toolbar.undo` とは別の字。GLOSSARY §9 で訳を分ける）」、§7.3 の「取り消す（↶ の「元に戻す」と分ける）」。
- **新しい決まり**: 字で分けるのは ja だけ（「取り消す」と「元に戻す」）。ほかの 9 つの言葉は `toolbar.undo` と同じ語: en「Undo」・zh-Hans「撤销」・zh-Hant「還原」・ko「실행 취소」・fr「Annuler」・de「Widerrufen」・es「Deshacer」・it「Annulla」・pt-BR「Desfazer」【事実: `r15-w-all` の `tools/l10n/translations/*.json` で、9 つとも `toast.event.undo` と `toolbar.undo` が同じ字】。
- **わけ**: どちらも同じ移動を戻す。GLOSSARY §9 の決め（その言語の Apple の語に近づける、§7.3 の例 en「Undo」）。
- **本人向けの字**: 日本語では、画面の下のボタンは「取り消す」、ツールバーの ↶ は「元に戻す」と、字を分けます。ほかの 9 つの言葉では、どちらも同じ語です（英語なら Undo）。どちらも同じ移動を戻すためです。
- **出どころ**: `docs/R1_5.md`「D1 のまとめの枝の最初の速い道と、D2 の後半」のリードの決め（11:0x）1。X 8aead49。

### 14.13 韓国語・中国語の月の札は 1.5.1 へ（§1.5・§7.2 の 1・§5.5・§6.4・§0.4・§11.1・0i-30・§2・§5.1・§8.1・§12.1。本人向け）

- **前の字**: §1.5 の表の 2 行目「する（条件つき）…凍結の `StickyHeaderMonthYearTests`（`TESTS_1_4_3`）が ko・zh の数字だけの形を断言していたら…1.5.1 へ送る」、§7.2 の 1、§5.5 の `StickyHeaderKoZhTests` の行、§6.4 の l10n・言語の写真の行、§0.4 の確認ページの「韓国語・中国語の横つなぎの月の札の写真の前と後。替えたときだけ」、§11.1 の最後の点、0i-30。見直しで足した所: §2 の `StickyHeaderView.swift` の行「ko・zh の月の札（§1.5。条件つき）」、§5.1 の `TESTS_1_4_3` の行の「（ko・zh の札が断言されていたら、札は 1.5 で替えない）」、§8.1 の D1c の行「ko・zh の札（条件つき）」・D2 の行「ko・zh の札は S」・D3 の行の確認ページの「ko・zh-Hans・zh-Hant の横つなぎの月の写真の前と後。替えたときだけ」、§12.1 の 15。
- **新しい決まり**: 1.5 では替えない。凍結のテストの条件にかかわらず、1.5.1 へ回す。`Views/StickyHeaderView.swift` は b12b648 と 1 バイトも同じ、`StickyHeaderKoZhTests` は無く、速い道の組からも外した【事実: `git diff b12b648 a9741af -- Sources/TegakiCalendar/Views/StickyHeaderView.swift` が空、`Tests` に 0 件、b73c546】。この件で ko・zh-Hans・zh-Hant の写真は変わらない（pt-BR の替えは §6.4 のまま）。§12.1 の 15（凍結の `StickyHeaderMonthYearTests` が ko・zh の数字だけの形を断言しているか）は、もう確かめなくてよい（凍結のテストの答えにかかわらず、札は替えない）。
- **わけ**: 「10월」「10月」の形にすると、iPhone の縦の横つなぎの月（列 57.4 pt）では数字の形も入らず、札が消える（今は「10」が出る）。札が消えるよりは今の形のままがよい。
- **本人向けの字**: 韓国語・中国語の月の札（「10」だけで「10日」とも読める件）は、1.5 では替えず、次の版（1.5.1）で考えます。替えると、iPhone の縦の画面で札そのものが出なくなるためです。確認ページに、この札の前と後の写真は出ません。
- **出どころ**: `docs/R1_5.md`「D1b・D1v・D1c の前半」のリードの決め 5。S 5b44e04（戻し）、C b73c546。

### 14.14 読み上げの道・探りの印・選びの無いメニュー・(a) の確かめ（§2.1・§3.5・§3.7・§3.8・§3.14・§5.8・§12.1）

それぞれ、契約の字を替えるか・細かくするかを書く。

1. **読み上げの操作の道 (b)**（**字を細かくする**。食い違いではない）: §2.1 の `EventAccessibility.elements(…, perform:)` の `perform` を、画面の `EventDragController.perform(_:eventId:)`（`Views/EventDragController.swift:1497`）につなぐ（`Views/CalendarRootScreen.swift:4139-4146`）。メニューと同じ確かめの画面・閲覧専用の止め・繰り返しの問い・トーストを通る。V の `EventSpokenPorts` は外した（cf44733。a9741af で 0 件）【事実】。§3.14 の「動かす操作は指の移動と同じ道（`EventDragController`）」と同じ向きで、削除も同じ道に決めた。替わるのは変異 MV3 の場所（§14.11）。`elements` には既定値つきの引数 `openName:` が足された（`Paper/EventAccessibility.swift:174`。形の細部）。出どころ: 「D1b・D1v・D1c の前半」のリードの決め 1。
2. **探りの印の表**（**前の字を直す**）: §2.1 の「記録」の例は「`EP`（持ち上げ）」と書くが、今の印では `EP` は長押しの始まり（予定の上と空いた所の両方）で、持ち上げは画面の `EL`。キャンバス（手の事実）= `EP`・`ED`（ドラッグの始まり）・`EM`（指が離れた。書いたかは言わない）・`EPx`（取り消し）・`EPp`（手のひらで断った）・`EH<n>`（長押しの線）・`Ea`（(a) の切り替えが走った）。画面 = `EL`（持ち上げ）・`EW`（書いた）・`EX`（画面が戻した）・`EHx`【事実: a9741af の `probeNote(`・`trace(` の字】。予定の id・題名・時刻・日付を書かない決まりは同じ。出どころ: 同じ節のリードの決め 2。
3. **選びの無いメニューとスクロール**（**新しい決まりを足す**）: 月・年・断った予定・閲覧専用のメニュー（選びが無い物）は、ジェスチャーの終わりの後の最初のスクロール（か倍率の替わり）で閉じる。キャンバスはそのとき `.overlay`（元の箱なし）を次の turn に 1 回送り、画面がそれで閉じる。§2.1 の口は替えない。R4-10 の「浮いている・選んでいる間の `.overlay`」に、この 1 回が足される（Z d06097c。1 行目の 3 回目の作り直し、§14.10）。わけ: Apple の文脈メニューもスクロールで閉じる。紙について来ないメニューが残らないように。出どころ: 同じ節のリードの決め 3、「D1c の後半・D1u と C」の Z。
4. **(a) の作り方の確かめ**（**前の字を替える**）: §3.7 の (a) の【未確認: PencilKit が捨てるか】と §12.1 の 1 は、S0'' の 2 回目（run 46714477690、緑）で答えが出た。A・B（見本の予定の上）とも PencilKit の Begin が切り替えより前にあり、切り替えの直後に End が来て、線は台帳に入らずに落ちた（1 秒・3 秒とも `pk` ＋0・`ink` ＋0）。対照の C（空いた 17:30）は ＋1【事実: CI の XCUITest の、止まった長押しと「6 pt 動いてから 1 秒止める」形で】。リードは D1b を (a) で作ると決め（03:40）、(b) は作らない、R4-L は上げない。そこで R4-9 の「外す行」は足さない（`.pressStrokes` を送る行は R4-9 のとおり足す）。変異 MZ5 は行わない（§5.8 の「(b) を入れたときだけ」）ので、§5.8 の「合わせて 38（`r15-q-m1` の 37 と MU1）」は 37（36 と MU1）になる【計算】。S0'' は 1 ページの道だけで試した（リードが了承）。横つなぎの道と、指の揺れの大きい本物の触れ方は、`EventDragUITests`（`--screenshot-span on`、§3.7・§5.6）と確かめ表の行 23 で見る。§12.1 の 3 にも、S0'' で長押しが PencilKit の線と一緒に成立した（1 回目の run で、どの手でも Begin の約 0.68 秒後）ことが足される（本番の認識器での確かめは `EventDragUITests` のまま）。出どころ: 「S0''（`r15-alt-a`…）」の run 46710136378・46714477690 とリードの決め（03:40）。

### 14.15 §6.1 の段の上限の決まりと数（書き手が見つけた）

- **前の字**: §6.1「1.4.4 の V で余りが 10 分を切った段（…の 4 つ）の上限を、完了した attempt の長さ ＋ 15 分以上に上げる」。ui-tests「上限 80 分、段 :2261 は 65 分」と「段は 65 → 70 に上げる見込み」。fixed-rows-shots「ジョブの上限は 120 分に上げる見込み」。
- **新しい決まり**: 括弧の 4 つは例で、決まりの字は「余りが 10 分を切った段」と読む（リードの決め (c)）。そこで Blank の「Shots on four devices」も 80 → 95、Blank のジョブは 140 → 175。D0 と D1 の C が上げた数【事実: `r15-w-all` の build.yml の `timeout-minutes`】: Localized の simctl の段 55 → 70・XCUI の段 30 → 60・ジョブ 110 → 155、Blank の Palette 25 → 35・Memo 30 → 40、ui-tests の段 65 → 70・ジョブ 80 → 85、fixed-rows-shots のジョブ 95 → 120（D0）→ **190**（C 8ba1f2e。新しい段「Event drag UI on an iPad (1.5)」45 分・「Event shots (1.5)」50 分）。
- **わけ**: Blank の撮る段は 1.4.4 の V の attempt 1 で 78.97 / 80 分（余り 1.03）。fixed-rows-shots の 190 は C の決め（§6.1 は「見込み」。`docs/R1_5.md` の D0 の表は「2 つの段の上限は D1 の C が決め」）。
- **出どころ**: `docs/R1_5.md`「リードの決め（D0 の push の前…）」(c)、「D0 の前もっての宣言」の「段とジョブの上限」の表、「D1c の後半・D1u と C」の C 8ba1f2e。

### 14.16 速い道の組の新しいクラスを D0 で（§8.1 の D0 の行・§5.5。書き手が見つけた）

- **前の字**: §8.1 の D0 の行に、速い道の組のクラスは無い。§5.5「速い道の単体テストの組…に、上の新しいクラスを 1 つずつ名前で足す（C）」。
- **新しい決まり**: 12 クラスと `ScreenshotModeStoreMemoTests` を D0 で前倒しで足した（リードの決め (d)。名前だけで当たり、まだ無いクラスは走らないので、D0 の組は 66 クラスのまま）。D1 で `StickyHeaderKoZhTests` を外した（b73c546、§14.13）。
- **出どころ**: `docs/R1_5.md`「リードの決め（D0 の push の前…）」(d)。D0 3d8461e・ecf1457。

### 14.17 KitChecks の閾値を上げる時（§5.4 の最後の点・§5.7。書き手が見つけた）

- **前の字**: §5.4「新しい数と閾値を D1a の前に C が宣言する」（基準 42,389、閾値 42,330 は 1.4.4 のまま）。
- **新しい決まり**: D0 では閾値 42,330 のまま（D0 の関門 1 の 42,389 のため）。K を `r15` に入れる D1 のまとめの枝で、C が 43,084（K の数 43,134 − 50。build.yml の注の決まり）に上げた【事実: 8ba1f2e、`r15-w-all` の build.yml :419-421】。
- **出どころ**: `docs/R1_5.md`「D1a（K・E…）」のリードの決め 1。

### 14.18 役ごとの速い道を省く（§8.1 の D1a・D1b の関門・§4.5 の手順 4。書き手が見つけた）

- **前の字**: §8.1 の D1a「各役の枝の速い道が緑」、D1b「速い道の Build and test が緑（R4 の手順 4 の「D1b」の段…）」、D1v の関門の「速い道」、§4.5 の手順 4「D1b（Z の枝の速い道、Build and test）」。
- **新しい決まり**: K・E・Z・V・S・U・C の枝ごとの速い道は走らせず、まとめの枝 `r15-w-all` の速い道が全部緑で代える。手順 4 の「D1b」の段（凍結の表の段・関門 2 の 3 本・ピン留めのキャンバスのテスト・`DuoFoldTests`）も、まとめの枝の速い道で読む。§8.3 の「役ごとの速い道は省いてよく」と同じ向き。
- **わけ**: macOS の枠。役ごとには、この Mac で typecheck・KitChecks・lint・凍結を確かめた。
- **今の状態**【事実: 記録】: 1 回目の速い道 run 46785936973（e328a9b）は新しいテスト 2 本で落ち、どちらもテストの誤りとして直した（20b1980・ef012f0・f11b285）。a9741af で 2 回目へ。
- **手順 4 の順**【事実: 記録】: §4.5 の手順 4 は「行の見直しの前に緑」だが、リードの 1 行ずつの見直し（D1b の関門、12/2 10:1x に読んだ）は、まとめの枝の速い道の最初の push（10:16、上の run。落ちた）より前だった。この順は守れていない。緑は、a9741af の 2 回目の速い道を待っている。
- **出どころ**: `docs/R1_5.md`「D1c の後半・D1u と C」のリードの決め（役ごとの速い道）、「D1 のまとめの枝の最初の速い道…」、「速い道の 2 本の落ちの原因と直し…」。

### 14.19 §2.1 の形の細部（K の足し・E の決め。本人向けの 1 文あり。書き手が見つけた）

- **K**（§2.1 は「形は K が決めて記録してよい」）: `snappedDelta`（近い 15 分、ちょうど半分は 0 から遠い方）、`autoScrollMaxSpeed = 600` pt/秒（仮。曲線は max × t²）、`touchSlop`・`isPastSlop`（§14.1）、`target(…, keepingPage:)`、`moved`・`resized` は元と同じ結果・持ち上げてはいけない予定・その日に入らない長さで nil、夏時間の抜けた時刻は抜けの終わり（2:00〜2:59 → 3:00）、秒は保つ、`liftable` の答えは重ならない（長さ 0 を先に見る。§3.9 の答えの順 `.allDay` → `.multiDay` → `.zeroLength` は替わらない）、`day`・`minute` は `SpanLayout` も受ける。
- **`resized` の最短は min(15 分, 元の長さ)**【事実: `TegakiKit/Sources/Layout/EventDrag.swift:168`】。§0.1・§2.1・§3.5・§5.4 の「最短 15 分」は、元が 15 分以上の予定の話と読む。もともと 15 分より短い予定は、つまみで元の長さより短くならない。
- **本人向けの字**: もともと 15 分より短い予定は、つまみで元の長さより短くはなりません（15 分以上の予定は、今までの約束どおり最短 15 分です）。
- **E**（リードが了承した決め 1〜15 のうち、§2.1 の字と違う物）: `canDrag` は `EventFacts?` を受ける（nil は `.notFound`。`Calendar/EventMoveRules.swift:73`）、`UndoKind` は `EventMoveRules.UndoKind`（:66）、`DemoEventBook` は struct、`EventStoreModel.init(…, demoBook:)` を最後に既定値つきで足す（凍結のテストが読む `EventStoreModel(defaults:screenshot:)` の呼び方は同じ）。
- **出どころ**: `docs/R1_5.md`「D1a（K・E…）」の「K の足し（了承）」と「E の決め 1〜15 は了承」。K 07fe0be ほか、E 9e40fc4 ほか。

### 14.20 E の見直しの直しの記録（§5.5 の E の行・§5.6 の `events.state`・§5.8 の ME6。書き手が見つけた）

- 写真モードの見本の id は、動かすと「<項目>@<開始の秒>」になり、元の時刻に戻すと元の id に戻る（EventKit と同じ）。U は `events.state` の行を、項目（「@」の前）か時刻で読む（§5.6 の「`events.state` が新しい時刻」の読み方を細かくする）。
- 書ける見本は `--screenshot-event-writes` のときだけ（`--screenshot-drag` だけでは作らない）。
- ME6 の書き込みの数えが見るのは、`move`・`duplicate` に入らないことだけ。`create`・`update`・`delete` は本体を替えない決まり（§2）で数えを足せないので、写真モードの道はコードを読んで確かめる（§5.5 の `EventStoreModelMoveTests` の行の「どの道でも `EventKitService` の書く口を呼ばない」を細かくする）。
- E-6: 書く口に入るテストは `EventKitServiceMoveTests.testWithoutAccessNothingIsRead` の 1 本だけで、`XCTSkipIf` と `.noAccess` の守りで `store.save` には届かない。
- **出どころ**: `docs/R1_5.md`「D1a（K・E…）」の「見直しの直しで替わったこと（記録）」(2)(3)(5)(6)。E の見直しの直し 397f2ba〜2cb832c。

### 14.21 閲覧専用を先に止める（§3.9。本人向け。書き手が見つけた）

- **前の字**: §3.9 の答えの順と閲覧専用の表（閲覧専用の止めと断りのトーストのどちらが先かは書いていない）。
- **新しい決まり**: 閲覧専用のときは、どの予定の長押しでも、断り（「この予定は変更できません」など）より先に閲覧専用の止めを当てる。持ち上げない。指が動いたら `.editEvent`（購読の案内、その後はトースト）。動かさずに離せば、その予定のメニュー（その予定に出る並び。「開く」など）が出る。断りの振動とトーストは出さない【事実: `Views/EventDragController.swift:634-640`】。
- **わけ**: §0.1 の約束「閲覧専用のときは、予定は動かず、今までどおり購読のご案内が出ます」。断りのトーストが先に出る所があった。
- **本人向けの字**: 閲覧専用のときは、どの予定でも、長押しして指を動かすと、今までどおり購読のご案内が出ます（招待された予定などでも、「この予定は変更できません」より先に）。動かさずに離すと「開く」などのメニューが出ます。
- **出どころ**: `docs/R1_5.md`「D1 のまとめの枝の最初の速い道と、D2 の後半」のリードの決め（11:0x）3。S 0f4d468。

### 14.22 読み上げの細部（§3.14。本人向け。書き手が見つけた）

- 「前の日へ」「次の日へ」が断る（書かない）のは 2 つだけ: 横つなぎの道で窓の外へ出るとき（指の「窓の外へは運ばない」と同じ）と、§8.5 の表の 1（`carryAcrossPages` が偽。問い 1 の B と、落とし所でその行を切った時）で予定のページの外へ出るとき【事実: `spokenMoveIsInReach`、`Views/EventDragController.swift:1544-1554`。S 8dec1c5。記録のリードの決め 4 もこの 2 つだけを挙げる】。
- **1 ページの道（「前後のページを横につなげる」がオフ）では、指と違う**: `carryAcrossPages` が真なら、となりの日・週へも動かせる（週の最後の日の「次の日へ」はページの外へ出る。取り消しの枠は残る）。指は、週では最後の列で止まり、日のページでは縦だけ（§3.4、§9 の行 28）【事実: `spokenMoveIsInReach` の注（:1541-1542）と `EventDragControllerTests.testSpokenDayMovesOnOnePage`】。
- 読み上げの操作が失敗したとき（ほかの所で変わっていた・書けない・断り）は、そのトーストの字を読み上げる（S 34a3f81）。
- 記録だけ（替えない）: 「15分早く」「15分遅く」は 0:00〜24:00 の内に収めるので、真夜中の近くでは 15 分より少なく動くことがある（例 23:50–23:59 → 23:51–24:00）。もう端にある予定は動かない。
- **本人向けの字**: 読み上げの「前の日へ」「次の日へ」で動かせる所は、横につないだページでは、つながって読み込まれている前後のページまでです。「前後のページを横につなげる」をオフにして 1 ページずつ見ているときは、となりの日・週へも動かせます（ここは指と違います。1 ページずつのときは、指ではページの外へ運べません）。問い 1 で B を選んだとき（や、となりへ運ぶ所を 1.5.1 へ回したとき）は、どちらでも今のページの中だけです。真夜中の近くでは、「15分早く」「15分遅く」が 15 分より少なく動くことがあります。うまくいかなかったときは、そのわけを読み上げます。
- **出どころ**: `docs/R1_5.md`「D1b・D1v・D1c の前半」のリードの決め 4、「D1 のまとめの枝の最初の速い道と、D2 の後半」のリードの決め（11:0x）4・5。

### 14.23 狭い幅のメニュー（§7.1 の最後の点。書き手が見つけた）

- **前の字**: §7.1「新しいキーの字の幅: de・fr・pseudo（2 倍の字）でメニューとトーストのボタンが切れないこと（L-12 は警告だけなので、`ToastActionTests` と写真で見る）」。
- **新しい決まり**: 長押しのメニューと「ここに予定を作る」は、狭い幅（倍の長さの疑似の言語の iPhone 縦、de・fr の iPad の Slide Over）では `ViewThatFits` で縦並びなどに折る。幅の単体テスト 4 本。ja の見た目は変わらない【事実: `Views/EventDragOverlay.swift:362` からと :382・:484 の `ViewThatFits`】。トーストのボタンも同じに見た（この直しでは `ToastView.swift` は替えていない。1.5 の「取り消す」のボタンは 905e9c7 で足した）。
- **出どころ**: `docs/R1_5.md`「D1 のまとめの枝…D2 の後半」のリードの決め（11:0x）2、「速い道の 2 本の落ちの原因と直し、S の 3 つの直し」。S 9537eb1。

### 14.24 浮かせた箱・置いた箱・選んだ予定のドラッグ（§3.4・§3.10。書き手が見つけた）

- 浮かせた箱は、自動スクロールの間も指の下に留まる（e1e9b6e）。
- 置いた箱は、新しい紙と画面の配置の両方がそろうまで消さない（最長 1 秒。b87652a）。§3.4・§3.10 の「`.paperApplied` が来たら消す。1 秒たっても来なければ消す」を細かくする。
- 選んだ予定のドラッグは、画面がキャンバスの倍率をまだ知らなければ持ち上げない（434b381）。
- **出どころ**: `docs/R1_5.md`「D1b・D1v・D1c の前半」のリードの決め 6。

### 14.25 審査メモの英語の字とバイト数（§7.5・0i-32・0i-34。書き手が見つけた）

- **前の字**: §7.5 の 1・2 の英語と「入れ替えた後の全体は 3,951 バイト」、0i-32「約 3,855 バイト」、0i-34「全体 3,951 バイト」。
- **今の字**【事実: `r15-w-all` の `docs/store/review-note.txt`、`wc -c` で **3,992 バイト**（余り 8）】: 1 は "the toolbar's undo button (↶) puts it back"、"Lifting without moving shows Open, Duplicate and Delete …"、"holding an empty time slot opens the Add Event screen at that time"。2 は "Apple Pencil never moves events; …" と "within the full calendar access already requested"。3 は案のまま。
- **わけ**: 判定の役（J1・J2）の should と nit を、リードが 05:1x に了承した。
- **出どころ**: `docs/R1_5.md`「D2 の前半」（審査メモ 3,992 バイト、判定の should の直し）。437ab8e・47bbcae。

### 14.26 SUPPORT の削除の字（§7.6・§0.6。本人向け。書き手が見つけた）

- **新しい字**: SUPPORT の 1.5 の FAQ の削除の点は「消した予定は、「取り消す」か ↶ では戻せません。」（前は「「取り消す」では戻せません」）【事実: 47bbcae の `docs/SUPPORT.md` の差】。§3.11 の「削除は取り消せない」のとおり。§0.6 の「削除は「取り消す」では戻せません」も、↶ を含めて読む。
- **本人向けの字**: 消した予定は、「取り消す」でも ↶ でも戻せません（消す前に、必ず確かめの画面が出ます）。
- **出どころ**: `docs/R1_5.md`「D2 の前半」のリードの決め（05:1x）(4)。

### 14.27 J-4 の版の字の位置（§6.2。書き手が見つけた）

- **前の字**: §6.2「除く行は 1568–1670（…字は y 1607–1637）」。
- **測った字**【事実: 記録】: S0' で 1.4.3 の V と 1.4.4 の V の `ipad13-portrait-sheet-info.png` を比べると、状態バーの帯（y 20–47）を除いて違うのは y 1607–1632・x 1422–1489 の 517 px だけ。除く行 1568–1670 は替えない（この字を含む）。
- **出どころ**: `docs/R1_5.md`「S0'（1.4.4 の V の成果物の控え…）」。

### 14.28 読み上げの枠の単体テスト（§3.14 の枠・§12.1 の 8。書き手が見つけた）

- 単体テストのホスト（シミュレータ）では UIAccessibility の実行時が読み込まれず、`accessibilityFrame` は `accessibilityFrameInContainerSpace` から計算されずに 0 を返す【事実: 記録】。そこで `EventAccessibilityTests.testElementFramesFollowTheCanvasScroll` は、同じ 2 回の座標の変換を自分で行い、実行時が有るときは突き合わせる形にした（20b1980・ef012f0。製品のコードは替えない）。
- §3.14 の「縦にスクロールしても付いて来る【推定。V が単体テストで確かめる】」は、単体テストでは変換の式まで。本物の VoiceOver での付いて来方は、確かめ表の行 29（任意）で見る。§12.1 の 8 は残る。
- **出どころ**: `docs/R1_5.md`「速い道の 2 本の落ちの原因と直し…」。

### 14.29 1.5.1 へ残すことの足し（§11.1。書き手が見つけた）

- 韓国語・中国語の月の札（§14.13。凍結のテストの条件ではなく、札が消えるため）。
- つまみで長さを変えた繰り返しの予定の問いの字（今は指で動かした時と同じ `event.drag.recurring`「この回だけ動かします。…」。1.5 ではそのまま）。
- 記録だけで 1.5.1 へは送らない物: 招待された予定の「この予定は変更できません」の字はそのまま。読み上げの真夜中の近くの動き（§14.22）。
- **出どころ**: `docs/R1_5.md`「D1 のまとめの枝の最初の速い道と、D2 の後半」のリードの決め（11:0x）5、「D1b・D1v・D1c の前半」のリードの決め 5。

### 14.30 店の写真と宣伝文の確認ページ（§0.4・§6.6。本人向け。見直しで見つけた）

- **前の字**: §0.4 は本人の言葉と操作の一覧（「ほかの節はここを指します」）だが、確認ページは 1.5 の 1 回（12/7〜12/8 ごろ）しか書いていない。§6.6 は、週・日の店の写真を「確認ページで本人に見せ」「本人の言葉 3 つ」で店のページに当てると書くが、宣伝文は書いていない。§1.2 の 6 は、宣伝文を「1.4.4 の公開の後に替える」とだけ書く。
- **新しい決まり**【事実: 記録】: 週・日の店の写真（`r15-w-memoshots`）と宣伝文の案（`r15-w-storetext` の字、16 ロケール）は、1 つの確認ページで見せ、「この内容で入れてよい」を 1 回もらう（00:3x のリードの決め）。そのページは 1.4.4 の公開の後で、1.5 の確認ページより先（「D2 の前半」の「宣伝文は、1.4.4 の公開の後の店の写真の確認ページで先に見せる」）。店のページに当てる時の言葉は、§6.6 の「本人の言葉 3 つ」のまま。
- **本人向けの字**: 1.4.4 の公開の後、1.5 の確認ページより前に、週・日の店の写真と宣伝文（16 の言葉）の確認ページを 1 回お見せします。「この内容で入れてよい」と、店のページに当てるための言葉をいただきます。
- **出どころ**: `docs/R1_5.md`「本人の言葉（2026-12-02）」の 00:2x・00:3x のリードの決め、「D2 の前半」の最後の点。

### 14.31 選んだ予定のドラッグとスクロールの先取りの形（§3.2・§12.1 の 4。見直しで見つけた）

- **前の字**: §12.1 の 4「選んでいる間の長押し無しのドラッグと、canvas のスクロールの先取りの形（`shouldBeRequiredToFailBy` か、ずっと掛けた `require(toFail:)` と `shouldReceive` か、§3.2）」【未確認】。
- **決まった形**【事実】: Z は `shouldBeRequiredToFailBy` を選んだ。canvas のスクロール（`panGestureRecognizer`）は、選んだ予定のドラッグ（`eventSelectionPan`）の失敗を待つ。そのドラッグは予定を選んでいる間だけ有効で、選んだ予定とつまみの外ではすぐに失敗する（`Ink/InkCanvasView.swift:2208-2212`）。リードの 1 行ずつの見直し（D1b の関門）も「選んだ予定のドラッグはキャンバスの pan に先に失敗を求める（スクロールより先に取る）」と書く。
- **残ること**: §12.1 の 4 の後半（触れ方を受けない認識器を、スクロールが待たないこと【推定】）は、今までどおり `EventDragUITests` と確かめ表で見る。
- **出どころ**: `docs/R1_5.md`「D1c の後半・D1u と C」のリードの 1 行ずつの見直し。

### 14.32 手のひらの数 32 → 68 pt と、決め手の大きさの記録（§2.1・§3.3・§5.5・§5.8・§7.5・§8.5・§9・0i-6・§12.1 の 2。本人向け。D1 の iPad の落ちで、リードが決めた）

- **出どころ**: `docs/R1_5.md`「D1 の通しの run の読み（46870975458）」と「手のひらの数の決め（D1 の後）」。リードの決め（2026-12-02 23:5x JST）。作りは枝 `r15-w-palm`（`r15` 239e42b から）の c7b97ce（コードとテスト）。行番号は断りが無ければ c7b97ce の物。作りの後の 2 つの見直し（`docs/R1_5.md`「作りの後の 2 つの見直し」）の直しは e5ec71a（コードとテスト）と、この節を直した commit。e5ec71a で替わった行は「e5ec71a の :n」と書いた。
- **前の字**: §2 のコードの写し（:386・:395）、§3.3 の 3（:493）・動いている間（:496）・残る危険（:501）・直す時（:502）、§5.5 の Z の 2 行（:791・:792）、§5.8 の表（MZ9 の行 :847）、§8.5 の手のひらの行（:1166）、0i-6（:1294）、§12.1 の 2（:1371）。どの行も字は替えず、末尾に「（§14.32 で 68 pt）」を足した。ここの行番号は 239e42b の契約の物で、この節を足した commit の後は :387・:396・:494・:497・:502・:503・:792・:793・:848・:1167・:1300・:1377（上の「本人の方へ」の 1 行と §9 の 5 行の分ずれる）。
  - 見直しの後: §5.8 の指しは MZ9 の「捕まえる」の欄から出し、MZ9 の後の 1 行（:849。「MZ10・MZ12〜MZ14」の指しの行）にした。§8.5 のやり直してもらう行（:1179）にも指しを足した。今の行番号は :387・:396・:494・:497・:502・:503・:792・:793・:849・:1168・:1179・:1301・:1378。

1. **事実**【事実】
   - D1 の通しの run 46870975458（`r15` 239e42b）で、「Event drag UI on an iPad (1.5)」は 1 passed・1 skipped・10 failed。キャンバスの押しは、どれも `EPp`（手のひらとして断った）しか残さなかった。
   - 診断の run 46895704366（枝 `r15-alt-ipad1`、b21a4ef・9dc9c92。取り込まない）: 断られた触れ方はどれも、触れた時の `palmSized`。`majorRadius` 37.15 pt、`majorRadiusTolerance` 0.00（iPad Pro 13-inch (M5)、iOS 27.2）。iPhone 17 のシミュレーターの触れ方は 32 以下で通る。
   - 判定は `Ink/EventPress.swift:87-89`（`isPalmSized`、`!(radius <= palmRadius)`）。数は :49 の 1 か所だけ。
2. **推定**【推定】
   - 公開の測りでは、触れ方の大きさは約 2 mm の段で出る。132 pt/inch の iPad（本人の Pro 13・Air 11）では、段は 10.4・20.9・31.3・41.8・52.2・62.6・73.1・83.5・93.9 pt。
   - 32 は 8 mm（41.8）から上を断る。指の腹（8〜10 mm）を断るので、行 3 は実機でも × になりうる。CI だけの問題ではない。
   - 68 は 62.6（12 mm）と 73.1（14 mm）の真ん中。書く手の側面は約 93.9（18 mm）から。
   - どれも古い端末の測りからの推定。M5 の段の幅と、iPhone の約 153 pt/inch は確かめていない。本当の確かめは本人の行 3・9〜14・23・34〜36。
3. **決め**: `EventPress.palmRadius` を **68** にする（`Ink/EventPress.swift:49`。iPad と iPhone で 1 つの数）。
4. **採らなかった案とわけ**:
   - 40: 実機の段では 32 と同じ動きになる（CI だけの直し）。
   - 56・57: iPhone（約 153 pt/inch）の 10 mm の指（約 60.2）を断る。
   - 端末ごと・道ごとの数: コードが増える。下の 9 の「用意した直し」に残す。
   - 写真モードだけの試しの口: iPad の UI テストが、出荷の判定を通らなくなる。実機の危険も残る。
5. **替えない守り**: 断る順（§3.3 の 1〜4）、`palmHold` 1.5 秒、`pencilTouched`、ほかの触れ方、成立の時の当て直し（`refusalNow` は今の大きさを読む。:730・:855）、`touchesMoved` の大きさ、`allowableMovement` 10、0.5・0.7 秒。替えないファイル: `Ink/InkCanvasView.swift`（`DATA_1_1` の 1 行目 120322c4… のまま）、`Ink/InkTrace.swift`、`Views/SettingsScreen.swift`、`Support/ScreenshotMode.swift`、UI テスト、build.yml、凍結の表のファイル（`tools/**/*.sha256` と `TegakiKit/Tests/Compat10/*.sha256` のどれにも、替えた 4 ファイルは無い。grep で確かめた）。
6. **記録の印**（§2.1 の記録の約束に足す。§14.14 の 2 の探りの印の表にも足す）:
   - 大きさが決めた時だけ、短い印を `InkTrace` に書く。TestFlight の「記録」だけで、UI テストの探り（probe）には出ない。書き手は `Ink/EventPress.swift`（`InkTrace.note(` で直接書く。`probeNote(` を通らない）。§2.1 の見直しの grep に `grep -n 'InkTrace.note('` を足す。
   - 長押し: `EPd`（触れた時に `.palmSized` で断った時だけ。:761）、`EPb`（成立の時の当て直し `admitsNow`。断った時は理由の字、受けた時は字なし。:739）、`EPg`（動いている間に数を超え、それで断るか取り消す時だけ。e5ec71a の :782・:785）。選んだ予定のドラッグ: `ESd`（:888）・`ESb`（:863）・`ESg`（e5ec71a の :911・:914）。
   - `EPg`・`ESg` は `touchesMoved` の `switch state` の `.possible` と `.began`・`.changed` の中で書く（e5ec71a）。UIKit が同じ呼び出しの中で認識器をもう終えていたら（`allowableMovement` を超えた長押しの失敗、ドラッグの当て直しの `ESb…s` の後など）、大きさは決めていないので書かない。1 つの決めに 1 行。
   - 形: 印の名前＋大きさ（小数 1 桁、`String(format: "%.1f")`。有限でなければ `?`）＋理由の 1 字。`s` 手のひらの大きさ、`p` Pencil が触れている、`h` Pencil を離して 1.5 秒より前、`o` ほかの触れ方、`t` 触れてから Pencil が触れた。`t` は今のコードでは出ない（`refusal` は `.pencilTouched` を返さない。`pencilTouched` は `EPb` を書いた後の `mayBegin` で見る。:482-484）。`pencilTouched` で断ったかは、下の読み方の決まりで分ける。純粋な関数 `EventPress.sizeMark`（:96）が作る。どの印も正規表現 `^E[PS][dbg]([0-9]+\.[0-9]|\?)[sphot]?$` に合う。id・題名・時刻・日付・点は入らない。
   - Pencil やほかの触れ方の理由で、**触れた時に**断った触れ方は書かない。書いている間の手のひらで、64 行の記録が流れない。触れた後、成立の時の当て直しまで残った指（Pencil より先に触れた指や、初めは小さい手のひら。Pencil は印を付けるだけで取り消さない: :482-484、`Ink/InkCanvasView.swift:2346`）は、当て直しで理由の字の `EPb`（`p`・`h`・`o`）を書く。触れ方ごとに 1 行（:739。`EventPressTests` の `EPb52.2o`）。スクロールの指は長押しの成立の前に失敗するので、`EPb` を書かない。
   - 選んだ予定のドラッグは、キャンバスが `onRefused` をつないでいない（`Ink/InkCanvasView.swift:483-491`）。`ESd`・`ESb`・`ESg` が、記録に残るこのドラッグの印のすべて。
   - **記録の読み方の決まり**: 押しが受けられたと数えるのは、字の無い `EPb` の後、その押しの終わり（探りの `EM`・`EPx`）か次の大きさの印（`EPb`・`ESb`・`EPd`・`ESd`）より前に、探りの `EP` か `ED` がある時だけ（ドラッグは、字の無い `ESb` の後の同じ間の `ED`）。間にほかの印（触れ方や PencilKit の印）が入ってもよい。`EPb` だけでは、その後に `pencilTouched` か `isActive`（`EventPressTracker.mayBegin`）で断られていることがある。
   - `Ink/InkTrace.swift:4-11` の頭の注は、記録の中身の一覧に触れ方の大きさを載せていない。このファイルは替えない（上の 5）ので、古い注が残る。中身の一覧は `Ink/EventPress.swift` の `sizeMark` の注（:91-95）とこの節が正。
   - 審査メモ（`docs/store/review-note.txt:14`）: "touch types and elapsed times" → "touch types, sizes and elapsed times"。`wc -c` で **3,999** バイト、`tools/l10n/lint.py` の数え方（最後の改行を除く。lint.py:926-933）で **3,998** バイト。上限 4,000（lint.py:880）。§14.25 の 3,992 から +7 で、余りは wc で 1。D2 の後に審査メモを替える時は、どこかを削る。
   - §7.5 の逆翻訳: 新しい英語の 1 語（sizes）は、D2 で逆翻訳の役（R、`docs/i18n/back/`）に見てもらう。今の repo に逆翻訳の道具は無いので、今はしない。
7. **テスト**（§5.5 の Z の 2 行の替わり。凍結していない 1.5 のファイルだけ）:
   - :791 `EventPressTests`（**15 → 17 本**）: 「`majorRadius` 31・33」は、67・68（受ける）・69（受けない）と、37.15（13 インチの iPad の XCUITest の指、run 46895704366）・52.2・62.6（受ける）・73.1・93.9・∞・NaN（受けない）に替わる（`EventPressTests.swift:59-68`）。`EventPress` の数は（0.5・0.7・10・1.5・**68**）（:35）。順番の 3 行と手のひらの見本は 40 → 120、33 → 69（:71-74・:416・:438）。足した 2 本: `testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves`（:447。52.2 で受けた触れ方が 68 では受けたまま、93.9 で `.palmSized` と記録の最後が `EPg93.9s`。選んだ予定のドラッグも同じで `ESg93.9s`）、`testTheDecidingSizesGoToTheRecordOnly`（:511。`sizeMark` の表、印の正規表現、`EPd120.0s`・`ESd120.0s`・`EPb52.2`・`EPb52.2o`、Pencil の理由では書かない）。
   - :792 `InkCanvasEventPressTests`（**20 → 21 本**）: 「`majorRadius` 33」は 67・37.15（受ける）・69（受けない）に替わる（`InkCanvasEventPressTests.swift:499-501`）。手のひらの見本は 40 → 120（:527・:545）。足した 1 本: `testTheSecondAskingReadsTheFingersSizeNow`（:623。52.2 の指で `gestureRecognizerShouldBegin` が真、同じ触れ方が 93.9 になると偽。記録は `EPb52.2` → `EPb93.9s`、ドラッグは `ESb52.2` → `ESb93.9s`）。
   - 役 Z は 35 → **38** 本。新しい 12 クラスは 148 → **151** 本。
   - 読むのは目に見える結果だけ（`onRefused` の記録、`InkTrace.entries.last`、`pressTouch`・`dragTouch`、`gestureRecognizerShouldBegin` の答え）。認識器の `state` を外から置かない（UIKit の配達の外では保たれない。`EventPressTests.swift:13-16`、凍結の `InkCanvasViewTests.swift:2477-2478`）。
   - 「書かない」は、先に目印の行（`InkTrace.note("Z-sentinel")`）を書き、後も `entries.last` がその目印かで読む。数では比べない（記録は 64 行の輪で、満ちていることがある）。
   - 見直しで足した行（e5ec71a）: `testTheDecidingSizesGoToTheRecordOnly` に、ほかの触れ方で断った小さい触れ方の 2 行（長押しとドラッグ。`event.allTouches` にもう 1 本の指がある代わりの出来事 `CrowdedEvent`。`onRefused` は `.otherTouches`、記録は目印のまま）。Pencil の 2 つの理由だけを書かない形の変異（ほかの触れ方で `EPd10.0o` を書く）を、この 2 行だけが捕まえる（手元で確かめた）。テストの関数は増えない（17 本のまま）。
   - **単体テストで作れない道**: 成立の後（`.began`）に触れ方が大きくなって `.cancelled(.palm)` になる道は、単体テストでは作れない（`state` を `.began` に置けないため）。UI テストでも手のひらは作れない（`EventDragUITests.swift:79`）。本人の確かめ表と、記録の `EPg` で見る。
   - 手元の確かめ: この Mac の Mac Catalyst の道具（`r15-q-m1` の道具の写し。scratchpad の `r15-palm-harness`）で、2 クラスの 38 本が全部通った（c7b97ce の木）。e5ec71a の木でも 38 本が全部通った（scratchpad の `r15-qm2b-harness`）。
8. **変異**（§5.8 の表に足す。§5.8 の MZ9 の行に指しを足した）:

| 印 | 変異 | 捕まえる（見込み） |
| --- | --- | --- |
| MZ10 | `palmRadius` を 32 に戻す | `EventPressTests`: `testTheNumbers`・`testPressAllowedTable`・`testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves`・`testTheDecidingSizesGoToTheRecordOnly`。`InkCanvasEventPressTests`: `testThePalmRuleReadsTheCanvasPencil`・`testTheSecondAskingReadsTheFingersSizeNow` |
| MZ12 | 長押しの `touchesMoved` の大きさの判定を外す | `EventPressTests.testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves` |
| MZ13 | `refusalNow` が今の大きさの代わりに 0 を読む（2 つの認識器とも） | `InkCanvasEventPressTests.testTheSecondAskingReadsTheFingersSizeNow` |
| MZ14 | 選んだ予定のドラッグの `touchesMoved` の大きさの判定を外す | `EventPressTests.testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves` |

   - MZ11 は置かない（番号は空ける）。UI テストは「捕まえる」の列に入れない（変異の速い道では UI テストは走らない）。
   - 置き場所: 新しい手元の枝 `r15-q-m2`（`r15-w-palm` の最後の commit から。`r15-q-m1` は 36 の変異のまま替えない）。印は `// MUTATION MZxx`。表は `tools/mutations/m2-expected.tsv`（`m1-expected.tsv` と同じ形）。手元の Mac Catalyst の道具で、1 つずつと全部を走らせて作る。**上の表の列は見込み**。手元の run と違えば、変異の役がこの表と `m2-expected.tsv` を直す。手元の run で確かめた【事実】: c7c2639 の木で `r15-q-m2` の 40bdf65（`m2-expected.tsv`）、e5ec71a の木で `r15-w-palm` を `r15-q-m2` へ取り込んだ（merge）後の表。どちらも、1 つずつ置くと列のとおりのテストだけが落ち、ほかのクラスは base と同じ（落ちるのは合わせて 6 本）。
   - 隠し合い【事実: 手元の run。1 つを外した木も、どのクラスも走らせた】: 4 つを全部置くと、MZ10 が 52.2 の指を触れた時に断るので（`pressTouch`・`dragTouch` が残らない）、MZ12・MZ13・MZ14 は自分の落ちを何も見せない。3 つのどれを外した木でも、同じ 6 本が同じ行で同じ数だけ落ちる（37 の断言）。`testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves` の MZ12 の :475 と MZ14 の :500 は、全部を置くと通る（触れた時の断りで `.palmSized` がもう記録にある）。MZ10 だけを外すと 2 本（:475・:476・:500・:501 と、`InkCanvasEventPressTests.swift` の :639・:640・:652・:653）が落ち、3 つの 1 つずつの run の和と同じ（3 つは隠し合わない）。だから CI の `r15-q-m2` の run は MZ10 だけを確かめる。MZ12〜MZ14 は手元の 1 つずつの run で確かめた。CI で見るには MZ10 の無い枝が要る（作っていない。リードが決める）。
   - CI【事実: build.yml を読んだ】: build.yml:228 の `MUTATIONS` は `r15-q-m1` の名前だけ。`r15-q-m2` は `QUICK`（:219、`startsWith(github.ref_name, 'r15-q-')`）の速い道として走る。速い道の正規表現（:897）に `EventPressTests` と `InkCanvasEventPressTests` が入っているので、2 クラスとも走る。見込み【推定】: 「Run unit tests on the simulator」が赤になり、落ちるテストは 4 つを全部置いた時の表の行だけ（手元でも 6 本: `EventPressTests` 4・`InkCanvasEventPressTests` 2。手元の断言の数は 37 で、CI の「with N failures」は参考）。KitChecks 43,134・凍結 171 OK は同じ（`EventPress.swift` はどの凍結の表にも無い）。UI テストと写真は走らない。
9. **用意した直し（本人の × のとき。本人には問わない）**:
   - 比べは端末ごとに、mm で（iPad Pro 13・Air 11 は約 132 pt/inch、iPhone は約 153 pt/inch【推定】）。iPad と iPhone の pt を混ぜない。
   - F = その端末の指の長押しで受けた大きさの最大。送られた記録の中の、その端末の受けた `EPb`・`ESb`（上の読み方の決まりで受けた物）の大きさの最大。行の番号は問わない（その端末のどの指の長押しでもよい。行 35 の最初の長押しも入る）。P = その端末の手のひらの行（9〜14・34・35）で受けてしまった大きさの最小（同じ決まり）。
   - F' = × になった指の行（行 3・23・36）の記録で、断られた指の大きさの最大（その行の `s` の付いた `EPd`・`EPb`・`EPg`・`ESd`・`ESb`・`ESg` の大きさ）。受けた `EPb` の大きさはいつも 68 以下（`isPalmSized`、:87-89）なので、「指が大きすぎて断られた」は F ではなく F' で読む（見直しの指摘。仕様の字の F のままでは、下の 78 の決まりが決して当たらなかった）。
   - F が記録に無い（64 行の輪から流れた。× の行はその場で写すので、後の行の長押しはまだ記録に無い）ときは、F をその端末の 10 mm の段と見なす（iPad 52.2・iPhone 約 60.2【推定】）。
   - 行 3・23・36 のどれかが × で、その行の F' > 68 → その端末の数を **78**。このとき端末ごとの数が要る: `palmRadius` を端末の種類（idiom）ごとの値にするコードの直しになる（§5.8 の変異も足す）。× の行に `s` の印が無い（F' が無い）ときは、大きさの × ではない。記録の字（`p`・`h`・`o`、`EPp` の前の印）で理由を読み、大きさの数は替えない。
   - 手のひらの行が × で、P ≤ 68 かつ F < P → P > 57 ならその端末で **57**。P ≤ 57 なら、57 では P の手のひらを受けたままなので、F と P の真ん中にする。どれも 47 より下にはしない（CI の 37.15 との間を保つ。真ん中が 47 より下なら 47）。P ≤ 47 なら、47 でも手のひらを受けるので、下の F ≥ P と同じ道へ。
   - F ≥ P → 大きさでは分けられない。大きさに頼らない守りを使う（今用意しておく）: Apple Pencil が浮いている（ホバー）間と、その後 `palmHold` の間は受けない（キャンバスはもう Pencil のホバーを見ている: `Ink/InkCanvasView.swift:2231`、`Views/CalendarRootScreen.swift:930`）。または iPad の長押しを長くする（0.8 秒）。
   - 直した後にやり直す行: 1・3・9〜14・23・34〜36。期限は §8.5 のとおり 12/15（○ にならなければ、1.5 を出さず 1/5 から）。
10. **本人向けの字**（§9。本人はまだ何も確かめていないので、やり直してもらう行は無い）:
   - 表の前に 1 文を足した（「記録を送っていただく時」）。道はコードで確かめた: 設定 › 情報 の「バージョン」の長押し（`Views/SettingsScreen.swift:744-747`）で、題が「記録」の画面（`Ink/InkTrace.swift:61`）が開き、〔コピー〕（:68）で写せる。
   - 見直しの後、表の前の 1 文から契約の指し「（§14.32）」を外した（本人向けの字に契約の番号を入れない）。
   - 行 3 の「**指で**」を「**指の腹で**」にした。
   - 表の最後に行 34〜36 を足した（番号は替えない）。34・35 は手のひらの行、36 は指の行。行 32 の後片付けの前に試す、と行 34 と表の前の 1 文に書いた。見直しの後、行 32 の「すること」の頭にも「（先に行 34〜36 を試してから）」を足した（上から順に進める本人が、行 32 で気づくように）。
   - 行 34 は、準備の日の 15:00 に行 8 の「テスト2」（15:00〜16:30）があるので、木曜（準備の日の右のとなり）の 15:00 にした。
   - 本人への平易な 1 行（問いにはしない）: 「手のひらと指を見分ける数を、試しの機械の結果を見て 32 から 68 に直しました。確かめ表は、行 3 を『指の腹で』にしたこと、最後に 3 行（34〜36）を足したこと、× のときに記録を送っていただく 1 文が増えたことだけです。」
   - 確認ページ: confirm15 の `build_page15.py` は、§9 の行が 1〜33 であること（:1632-1633）と、「**準備**:」と表の間が「- 」の並びだけであること（:1622-1623）を守りにしている。行 34〜36 と「**記録を送っていただく時**」の段落で、どちらも止まる（止まるので害は無い）。D3 の前に、行 34〜36（と、行 31 → 34〜36 → 32 の順）と表の前の 1 文を教える（`docs/R1_5.md` の第 3 版の追記の「この後」の、§14 の本人向けの字を教えるのと同じ時）。
11. **残ること**【未確認】
   - 止まったまま広がる手のひらで、UIKit が `touchesMoved` を届けるのか、`UITouch.majorRadius` をその場で替えるのかは確かめていない。成立の時の当て直しが古い大きさを読めば、置いたまま広がる手のひらを見逃す（行 10・11）。記録の `EPb` の大きさで分かる。
   - 68 にして残る危険が広がる所は、空いた所の手のひら（行 34。空いた所では仮の枠と作成の画面、月・年ではメニュー）と、選んだ予定の上の速いかすり（行 35。ドラッグには長押しの待ちが無い）。守りは、ほかの触れ方・成立の時の当て直し・`touchesMoved`・「取り消す」・↶・移動の後に選びが解けること。× なら 9 の決め方で直す。

### 14.33 PencilKit の編集メニュー「すべてを選択」「空白を挿入」と指の長押し（§3.2・§5.5・§5.6・§9・§12.1 の 3。本人向け。iPad の診断の run の落ちで、リードが決めた）

- **出どころ**: `docs/R1_5.md`「PencilKit の編集メニューと指の長押し（D1' の前）」。リードの決め（2026-12-03 02:50 JST の仕様）と、作る役の調べ（Mac Catalyst の調べ・動画・ログ）。作りは枝 `r15-w-palm` の d4c5c47（コードとテスト）。作りの後の 2 つの見直しの直しは ccfaedb（テストだけ）と、その記録の commit（`docs/R1_5.md` の同じ節の「見直しの直し」）。コードとテストの行番号は、断りが無ければ d4c5c47 の物。契約の行番号は、この節を足した commit 3bac75f の物（見直しの直しは、この節より前の行を増やしも減らしもしていないので、今の木でも同じ）。
- **前の字**: §3.2 の「同時に動く組」（:481）、§5.5 の `InkCanvasEventPressTests` の行（:794）、§5.6 の `EventDragUITests` の行（:808）、§12.1 の 3（:1381）。どの行も字は替えず、末尾に §14.33 の指しを足した。頭の注の「本人の方へ」に 1 行（:19）。§9 は表の前の 1 文（:1212）と行 32（:1247）の「34〜36」を「34〜37」にし、表の最後に行 37（:1252）を足した。
  - 見直しの後: 行 37 の「こうなれば合格」から色の言葉を外した（:1252）。§8.5 のやり直してもらう行（:1180）の末尾に「§14.33 で行 37 も」を足した。

1. **事実**【事実】
   - 診断の run 46932076951（枝 `r15-alt-ipad2`。`r15-w-palm` の木と `EventDragUITests` を 13 インチの iPad で。「指でも書く」オフ。取り込まない）: 10 passed・1 skipped・1 failed。落ちは `testAHandleChangesTheLength` の「the bottom handle 80 lu down did not make 歯科 14:00–16:00」（5f97794 の `EventDragUITests.swift:330`）。
   - その押しの探りは `Df@7195 EP@7684 Ea@7684 Uf@7948 EM@7962` で終わる。つまみのドラッグの触れ方（423.4, 334.4）は、キャンバスに届いていない（`Df` が無い）。
   - 落ちの写真では、歯科の箱（水曜 10/7 の 14:00〜15:00、画面の y 約 289〜336）の下、y 約 336〜376 pt・x 約 316〜543 pt に、UIKit の編集メニュー「すべてを選択」「空白を挿入」がある。PencilKit のキャンバスのメニュー（AX の木の `_UIEditMenuListViewCell`）。つまみの触れ方は、このメニューの上に落ちた。
   - 動画（変わった時だけ絵が替わる）では、このメニューは私たちのメニュー（「開く」「複製」「削除」とつまみ）の約 1.3 秒後に出た。app の出力でも、17:22:24.8 の AX の木には無く、17:22:25.7 の木にある。ドラッグの合成はその後（17:22:26.0）に始まった（時刻はログの字のまま）。
   - 同じ run で、動かさずに 0.8 秒押したどの押しの後にも、このメニューが出た（つまみ・選び 2 回・月・閲覧専用・メニューの試し）。押して動かした時と、0.05 秒のドラッグの後には出なかった。D1 の run 46870975458 の iPad（どの押しも、触れた時に手のひらとして断られた）でも出た。その成果物の app の出力には「空白を挿入」を含む行が 70 行あるが、これは出た回数ではない。70 行は 13:22:19〜13:22:23 の約 4 秒に固まった AX の木の写しで、要素は 2 つ（MenuItem と StaticText）だけ。同じ 1 つのメニューを何度も写した物。長押しが断られた押しの後でも出たことは、この 1 回で言える。だから、私たちの長押しや (a) の切り替えではなく、指をじっと置いて離したことへの PencilKit の答え。
   - この Mac の Mac Catalyst（macOS SDK 27.2 の iOSSupport）の調べ: キャンバスの中の `PKSelectionGestureView` に、`PKSelectionInteraction` を delegate にする `UILongPressGestureRecognizer` 2 つ（0.5 秒・10 pt）・`UITapGestureRecognizer` 2 つ・`UIPanGestureRecognizer` 3 つ・`UITapAndAHalfRecognizer` 1 つ。`UIEditMenuInteraction` は `PKTiledView` にある。Pencil の `PKLongPressGestureRecognizer` と描画の `PKDrawingGestureRecognizer` は、`UIGestureRecognizer` の直の子のクラス（長押しやタップの子ではない）。
   - このメニューを止める公開の口は見つからない。この Mac の PencilKit の公開ヘッダー（macOS SDK 27.2 の iOSSupport の `PencilKit.framework/Headers`）には、大文字小文字を問わず `menu`・`insertSpace`・`selectAll` の字が無い（grep）。開発者の掲示板に答えが無かったことは作る役の調べで、出どころを控えていない【推定】。`canvas.canPerformAction` は `selectAll:`・`paste:`・`insertSpace:` で偽（Mac の調べ。キャンバスの応答の動きから出ていない）。
   - 認識器 1 つを 1 回の触れ方だけ止める公開の形は、失敗の要求。ビューの木をまたいで置け（UIGestureRecognizer.h:102-107）、待たれる方が始まれば待つ方は失敗する（:69-70）。子のクラスの答えは delegate の答えと同じに扱われる（UIGestureRecognizerSubclass.h:41-43）。
2. **推定**【推定】
   - メニューを開くのは、`PKSelectionInteraction` の長押しかタップのどれか。どれかは iPadOS で測っていない（この Mac には Xcode もシミュレーターも無い）。だから両方の種類を待たせる。
   - Mac では、これらは触れ方を何も取らない（`allowedTouchTypes` が空）。iPadOS では「指でも書く」オフ（`.pencilOnly`）のときだけ指を取る見込み（オンの iPhone の finger-press graph のログにも出ない）。メニューが「指でも書く」オフでだけ出たことと合う。
   - 本当の iPad でも 2 つのメニューが一緒に出て、PencilKit の方が下のつまみを覆う → 本当の不具合。「指でも書く」オフの iPhone でも同じ。
3. **決め**（リードの決め 1〜3。形は作る役の調べで細かくした）
   - 長押し（`EventPressRecognizer`）が、子のクラスの `shouldBeRequiredToFail(by:)` で答える（`Ink/EventPress.swift:793-795`）。中身は新しい関数 `EventPress.waitsForPress`（:204-217）。
   - 長押しの失敗を待たせる物: `UILongPressGestureRecognizer` か `UITapGestureRecognizer` で、キャンバスか、その中のビューに付いている物。
   - 待たせない物: 長押し自身とほかの `EventPressRecognizer`。私たちの物（長押しと同じ delegate を持つ物。Coordinator の認識器は、どれも delegate が Coordinator: `Ink/InkCanvasView.swift:414`・`:425`・`:434`・`:446`・`:454`・`:468`・`:476`・`:486`）。`canvas.drawingGestureRecognizer`。スクロールの pan と pinch。もう長押しを待たせている物（その物の子のクラスか delegate が `shouldBeRequiredToFail(by: 長押し)` に真と答える。待ち合いの輪を作らない）。
   - 見分けは公開の事実だけ（種類・`view`・`delegate`）。private なクラスの名前は使わない。
   - **delegate ではなく子のクラスにしたわけ**: リードの決め 3（`Ink/InkCanvasView.swift` の外に置けるなら、そちら）。`InkCanvasView.swift` は 1 字も替えない。`DATA_1_1` の 1 行目（120322c4…）もそのまま。凍結の表は何も替わらない（`EventPress.swift` と 2 つのテストのファイルは、どの `*.sha256` にも無い。grep で確かめた）。決め 1 の字（Coordinator の delegate が答える）とは置き場所だけが違う。delegate の `shouldBeRequiredToFailBy`（`Ink/InkCanvasView.swift:2221-2223`）は今までどおり、選んだ予定のドラッグとスクロールだけに答える。
   - 選んだ予定のドラッグ（`eventSelectionPan`）には足さない: iPad の run で、ドラッグの後にメニューが出たことは無い。ドラッグが有効な時は長押しもいつも有効（`Ink/InkCanvasView.swift:950-951`）なので、選んだ箱の上でじっとした指は長押しが取る。ゆっくりしたドラッグで残る隙は 7 に書いた。
   - **決め 1 の最後の文と違う所**（見直しで分かった。リードが決める）: 決め 1 は、長押しが失敗する所（予定が無く作る所でもない所・手のひら・2 本目の指）では、PencilKit のメニューは 1.4.4 のまま、とした。ところが、長押しは予定や作る所が無いことでは失敗しない。何の上でも始まる（下の 4 の 2 つ目。`Ink/EventPress.swift:514-516`）。始まった後に何もしない所もある（月・年の空いた所、週・日の時間軸の外: `Views/EventDragController.swift:662-663`）。だから、そうした所と閲覧専用のページでも、指で長押しして離した後に「すべてを選択」「空白を挿入」は出ない。指の長押しでは「すべてを選択」と「空白を挿入」が使えなくなる（Pencil の道は 4 のとおり）。
     - 今の形のままにして、この違いを認める（a）か、触れた所に予定も作る所も無いときは長押しを失敗させ、PencilKit を待たせない形に狭める（b）かは、リードが決める。（b）は長押しの意味と今のテストを替えるので、見直しの直しでは作っていない。今の木は（a）。
4. **これで替わること**（本人向けの字は下の 6）
   - 長押しが有効な所では、長押しが始まった時に、PencilKit の長押しとタップは失敗する。だから「空白を挿入」のメニューは出ない。週と日の時間軸では、予定が浮くか、「指でも書く」オフの空いた所では仮の枠が出る（長押しが取る）。
   - 長押しは、予定の上だけでなく、受けたどの押しでも始まる（`EventPressTracker.mayBegin` は何の上かを見ない: `Ink/EventPress.swift:514-516`。何の上かは始まった後に読む: `Ink/InkCanvasView.swift:1968`）。画面は、週・日・月・年のどのページでも、閲覧専用でも長押しを有効にする（`Views/EventDragController.swift:1955-1960`・`Views/CalendarRootScreen.swift:4108-4115`）。だから空いた所・月・年・閲覧専用でも、長押しが取った押しの後には出ない【推定】。
   - 長押しが失敗する時（触れた時の手のひら、2 本目の指、触れてから Pencil、成立の時の当て直し）は、PencilKit の長押しがすぐ続き、メニューは 1.4.4 と同じ。長押しが無効な時（シート・投げなわ・予定ツール・投げなわの選び・「指でも書く」オンの消しゴム）も 1.4.4 と同じ。
   - Apple Pencil の道は替わらない見込み: 長押しは Pencil を取らない（指だけ: `Ink/EventPress.swift:732`）【事実】。Pencil の `PKLongPressGestureRecognizer` と描画の認識器は、Mac では長押しやタップの種類ではないので待たない【事実: Mac の調べ】。iPadOS でも同じ種類かは測っていない【推定】（7）。
   - 指のタップ: PencilKit のタップも長押しの失敗を待つ。指を 0.5 秒より前に離せば、長押しは離した時に失敗するので、待ちは目に見えない【推定】。私たちのタップ・ダブルタップの答えは替わらない。
5. **テスト**（凍結していない 2 ファイルだけ）
   - 単体 `InkCanvasEventPressTests.testPencilKitsOwnLongPressesAndTapsWaitForThePress`（:490）: 週・「指でも書く」オフ（`.pencilOnly`）。長押しの答えが、キャンバスに付けた長押しの代わり・中のビューの長押しの代わり・そこのタップの代わりで真（:518）。中のビューの pan の代わり、入れ物の長押しの代わり、長押し自身、選んだ予定のドラッグ、`blockedInputRecognizer`、タップ・ダブルタップ、`fingerRecognizer`・`pencilOverlayRecognizer`・`touchObserver`、`drawingGestureRecognizer`、スクロールの pan・pinch で偽（:531）。delegate の答えは今までどおり（:534-535）。本物の認識器は `press-wait graph:` のログに出し、断言しない。目に見える答えだけで、認識器の状態は置かない。前の断言（`testFingerPressGraphOnAnIPhoneYearPage` の :387-391）はそのまま。
   - 数（grep で数えた）: `InkCanvasEventPressTests` は 21 → 22 本、役 Z は 38 → 39 本、新しい 12 クラスは 151 → 152 本、アプリの単体テストは 1,286 → 1,287 本、速い道は 785 → 786 本。見直しの直し（ccfaedb）は同じテストの中に断言を足しただけで、数は替わらない。
   - 見直しの直し（ccfaedb。行はその commit の物）: 同じテストの最後に、待ち合いの輪の行を足した（:559-579）。中のビューの長押しの代わりで、delegate が長押しを待たせる物（`ThePressWaitsForIt`）と、子のクラスが待たせる物（`LongPressThePressWaitsFor`、:582-595）。代わりが本当に長押しを待たせることを先に確かめ（:572-574）、長押しの答えが偽であることを見る（:575-578）。輪を避ける 1 行（`Ink/EventPress.swift:213-215`）を消すと、:575・:577 の 2 つが落ちる（手元の Mac Catalyst で 1 回だけ確かめた。§5.8 の変異には足していない）。
   - 描画の認識器とスクロールの pan・pinch の偽の行は、`waitsForPress` の種類の決まり（長押しかタップだけ: `Ink/EventPress.swift:206`）で先に偽になる。それぞれの除く行（:209-212）には届かない（`PKDrawingGestureRecognizer` は Mac では長押しでもタップでもない。スクロールのは pan と pinch）。除く行は守りとして残し、テストの注（:561-564）にそう書いた。
   - 決め 2 の字は「delegate が答える」。子のクラスの形なので、単体テストは長押し自身に聞く（`press.shouldBeRequiredToFail(by:)`）。
   - 手元の Mac Catalyst のログ【事実】: `PKSelectionGestureView` の長押し 2 つとタップ 2 つが待つ（`waits=true`）。どれも長押しを待たせていない（`theirBeRequired=nil`・`subclassBeRequired=false`）。pan 3 つ・`UITapAndAHalfRecognizer`・描画の 2 つ・Pencil の長押し・ホバー・クリックの表示・副クリックは待たない。クリックの表示の 1 つ（`_UIRelationshipGestureRecognizer`）は、前から長押しを待たせている（`theirBeRequired=true`。長押しやタップの種類ではないので、輪にならない）。iOS のシミュレーターの答えは CI のログで読む。
   - UI `EventDragUITests.testAHandleChangesTheLength`（:329）: 動かさずに離した押しと、つまみのドラッグの間に、3 秒、PencilKit のメニューの行が無いことを見る（`noPencilKitMenu`、:1076-1089。d4c5c47 では「空白を挿入」と英語の "Insert Space"。見直しの直しで 4 つの字。下）。落ちの字は PencilKit のメニューを名前で言い、写真を残す。ほかのテストの期待は替えない。
     - 探し方: `app.menuItems` ではなく、全部の要素から字（label）で探す（同じファイルの `textElement` と同じ形）。XCTest はこの行を MenuItem と読む（D1 の iPad の app の出力）が、どの種類の要素でも当たる。手元の型の確かめの XCTest の代わり（`tools/typecheck/XCTestStandIn.swift`）に `menuItems` が無いので、道具を替えずに済むこの形にした。
     - 見直しの直し（ccfaedb。行はその commit の物）: 探す字を 4 つにした（「すべてを選択」「空白を挿入」「Select All」「Insert Space」、:1084-1085）。UIKit の横長の編集メニューは、場所が足りないと行をめくる形になり、「すべてを選択」と矢印だけが出ることがあるため。アプリの字（ソースと訳の表）には、この 4 つのどれも無い（grep）。探した時間もログに出す（:1086-1094。待ちの最後の写しが 3 秒を越えることがあり、選びは離してから 10 秒で解けるため: `Views/EventDragController.swift:232`）。落ちの字は、見つけた行の字とかかった秒を足した（頭の「PencilKit's own menu 「すべてを選択」「空白を挿入」 came after the press let go in place (§14.33」は同じ）。
     - 3 秒: メニューは離してから約 1〜2.5 秒後に出た。選びは 10 秒もつ（:325 の注）。3 秒は替えない（見直しの案の 2.5 秒にはしない）。離してからつまみに触れるまでは、押しの合成の残り（落ちの run のログで、0.8 秒の押しの合成に 1.71 秒）・3 秒の待ち・ドラッグの合成の前の待ち（同じログで約 1.2 秒: 17:22:24.8 → 26.0）で、約 5 秒。10 秒までの余りは約 5 秒【推定】（見直しの見積もりは 3〜5 秒）。遅い実行機で選びが先に解けたかは、上の秒のログで分かる。
     - `press`・`waitForMenu` には足さない: 1 回 3 秒かかり（押しは 10 回ほど）、ほかのテストの期待が増える（決め 2 の「ほかのテストの期待を替えない」）。
     - iPhone（「指でも書く」オン）では出ない見込みなので、3 秒待って通る。iPhone のこのテストが約 3 秒長くなる。
6. **本人向けの字**（§9）
   - 表の最後に行 37 を足した（番号は替えない）。iPad Pro 13 で「テスト1」を指で長押しして**動かさずに**離し、3 秒待つ。「開く」「複製」「削除」とつまみだけが出て、「すべてを選択」「空白を挿入」は出ない。
   - 行 37 も「テスト1」が要るので、行 32 の後片付けの前に試す。表の前の 1 文と行 32 の頭を「34〜37」にした。行 37 の × は大きさの × ではないので、「記録を送っていただく時」の行には入れない（画面の写真で足りる）。
   - 確認ページ: §14.32 の 10 の `build_page15.py` の守り（§9 の行が 1〜33）は、行 37 でも止まる（止まるので害は無い）。D3 の前に、行 34〜37 を教える。
   - 行 37 の「こうなれば合格」は、色で見分けない。落ちの写真のメニューは白っぽい横長の形で、本人は画面表示「ライト」で試す。だから「3 秒待っても、『すべてを選択』『空白を挿入』と書いた小さな横長のメニューは出ない」と、字で見分ける形にした（見直しで「黒い」を外した）。
   - 手のひらの数を替えたとき（§14.32 の 9、§8.5 のやり直してもらう行）は、行 37 もやり直す。行 37 は、長押しが本人の指を受けることが前提の行で、指が手のひらとして断られると PencilKit のメニューが戻るため。
   - 本人への平易な 1 行（問いにはしない）: 「自動の確かめで、iPad で予定を指で長押しして離すと、Apple の『すべてを選択』『空白を挿入』の小さなメニューも出て、下のつまみを隠していました。予定を長押ししたときは、離した後も出ないように直しました。確かめ表の最後に 1 行（37）を足しました。」（見直しで直した。前の字の「長押しの間は」は、離した後に出ていた動きと合わず、「隠していました」は本当の iPad で起きたことのように読めた）
7. **残ること**【未確認】
   - メニューを開く認識器がどれか（長押しかタップか、ほかの種類か）。iPadOS の PencilKit が長押し・タップ以外の種類でメニューを開くなら、この決まりは当たらない。そのときは UI テストの新しい断言が目に見えて落ちる（本当の落ち。直し方はその時に決める）。
   - iPadOS の PencilKit の答え（待ち合いの輪が無いこと）。Mac では無い。単体テストのログ（`press-wait graph:`）で CI の答えを読む。
   - 避けているのは 2 つの間の輪だけ（見直しで分かった）。3 つ以上の輪は見ていない。iOS では、長押しは前から `PKTiledView` の `_UIRelationshipGestureRecognizer`（`_UIClickPresentationInteraction` の物）の失敗を待つ（`r15-q-m2` 5454419 の run 46932070349 の「Build and test (iOS Simulator)」のジョブの finger-press graph に `theirFail=true` の 1 行）。その物がさらに PencilKit の長押しを待てば、長押し → それ → PencilKit の長押し → 長押し の輪になり、指を離すまでどれも始まらない見込み【推定】。目に見える形は「長押しが始まらない」（iPad の押しのテストに `EP` が無い）。D1' の読み（`docs/R1_5.md` の前もっての読み）で見る。
   - 選んだ予定のドラッグのゆっくりした動き（見直しで分かった）: 予定を選んでいる間は、長押しとドラッグの両方が有効。指が 0.5 秒と 10 pt より前にドラッグの始まりの幅を越えると、ドラッグが始まり、一緒に動かない長押しは失敗する。そのとき PencilKit の長押しは、まだ自分の 10 pt の中なら待ちから放たれ、ゆっくりつまみを動かした後にメニューを開くかもしれない【推定】。iPad の run の 0.05 秒のドラッグの後には出なかった。ゆっくりしたドラッグは試していない。直すなら、`EventSelectionPanRecognizer` の `shouldBeRequiredToFail(by:)` にも同じ答えを足す（リードが決める）。
   - Apple Pencil の長押し（`PKLongPressGestureRecognizer`）と描画の認識器の種類は、Mac の調べだけ。iPadOS で長押しやタップの子のクラスなら、それも長押しを待つ（長押しは Pencil の触れ方を受けないので、その触れ方では待つ相手にならず、Pencil の動きは替わらない見込み【推定】）。CI の `press-wait graph:` の行で読む。
   - スクロールの線（`_UIScrollViewScrollIndicator`）の `_UIPointerInteractionPressGestureRecognizer` は、`UILongPressGestureRecognizer` の子のクラス（Mac の調べ）。iOS ではキャンバスの中にあって指を取る（`r15-q-m2` 5454419 の run 46932070349 の「Build and test (iOS Simulator)」のジョブの finger-press graph）。これも長押しを待つ。3 pt の線の上に指を置いた時だけの違い。
   - 長押しが無効な所（「指でも書く」オフの投げなわの選び・シート）では、1.4.4 と同じく「空白を挿入」が出うる。閲覧専用で「空白を挿入」がインクを替えうるかは確かめていない（直しの後は、閲覧専用でも長押しが取る）。
   - 私たちの認識器の見分けは「長押しと同じ delegate」。後で Coordinator 以外を delegate にする長押しかタップをキャンバスに足すと、それも長押しを待つ。
   - 変異は置かない（§5.8 に足していない）。置くかはリードが決める。

### 14.34 「ここに予定を作る」の点と、押しの線の時刻の決まり ±0.1 秒 → 触れた時刻の 0.1 秒前から 0.5 秒後（§2・§3.6・§3.7・§5.5。D1'' の iPhone の落ちで、リードの指示で作る役が書いた。リードが確かめる）

- **出どころ**: `docs/R1_5.md`「D1'' の通しの run の読み（47005343720）と「ここに予定を作る」の直し」。読みは作る役の調べと、その確かめ（Workflow の確かめ役。分類は real に同意）。作りは枝 `r15-w-ch`（`r15` e1bfc07 から）の d503403（コードとテスト）。行番号は、断りが無ければ d503403 の物。e1bfc07 の行は「e1bfc07 の :n」と書く。
- **前の字**: §2 のコードの写し（:391）、§3.6 の「消す線の id」（:536）、§3.7 の課題（:544）と (b)（:547）、§5.5 の Z の `EventPressTests.swift` の行（:793）。どの行も字は替えず、末尾に §14.34 の指しを足した。

1. **事実**【事実】
   - D1'' の通しの run 47005343720（`r15` e1bfc07）の UI tests (iPhone) で、`EventDragUITests.testOnAPhoneALongPressOnAnEmptySlotOffersCreateHere` の 1 ページの 1 回目の押しが 2 か所で落ちた: :814「create here (one page): the button took the dot away (pk 2 → 3, ink 2 → 3)」と :1233「… the canvas noted EH1 (Df@9326 B@9435 EP@10038 Uf@10261 EM@10262 E@10263 C+1-0s@10389)」。作成の画面は 17:00–18:00 で出た。同じ run のつなぎの道は `EH1` で通った。
   - その押しでは、PencilKit の書き始め `B` が指の下ろし `Df` の **109 ms 後**だった。同じテストが通った 16 回（D1・D1'・D1''・試しの e・f・g）は −44〜+37 ms。触れた時と離した時はふだんどおり（`Uf`−`Df` 935 ms は通った回の 928〜1009 の中、`EP`−`Df` 712 ms は 688〜742 の中）。外れたのは `B` だけ。
   - 点が台帳に入ったのは押しの終わりの 127 ms 後（`C+1`−`EM`）。通った 16 回も 108〜149 ms 後で、その順はコードが待つ形（`pendingStrokes` は `.ended` の後も残る。e1bfc07 の `Ink/EventPress.swift:618-631`・:679-684）。**台帳に入るのが遅かったのではない**。
   - 押しの線を選ぶ決まりは `EventPress.pressStrokeIds`（e1bfc07 の :154-170）: 線の `PKStroke.path.creationDate` が触れた時刻（`parent.clock()`、`Ink/InkCanvasView.swift:1976`）から **±0.1 秒**（:53）、最初の点が 10 pt 以内の 1 本。外れると `strokesLanded` は何も送らず待ち続ける（:658-669）。呼ぶのは `strokesLanded` だけ（grep）。
   - ボタンは id を持たないと 0.5 秒待ち、`EHx` を書いて点を消さずに作成の画面を開く（`Views/EventDragController.swift:1441-1471`）。`EHx` は `InkTrace` だけに行き、UI テストの探りには出ない（`Views/CalendarRootScreen.swift:4215-4216`）。
2. **推定**【推定】
   - `creationDate` は PencilKit が線を始めた時（`B` の頃）に付く。だから触れた時刻との差が 0.1 秒を超え、決まりで外れた。Apple の文書には値の付け方が無く、手元でも測っていない（下の 7 の印で測る）。
   - 本当の端末でも起きうる。触れた直後に main が 0.1 秒以上ふさがる時（起動の直後、ページの取り込み・並べ直し、古い機種）。起きると「ここに予定を作る」で作成の画面は開くが、押した所の点が 1 つ残る（↶ で消せる。データは失わない）。§3.6 の逃げ道（`EHx`）と同じ見え方だが、逃げ道は id がまだ届かない時の物で、届いた線を決まりが落とすのは決まりの穴。分類は **real**（0i-27 の値の落ち）。
   - 契約 §3.7 の課題の「PencilKit は指が触れた瞬間に線を書き始め」は、負荷の下では当たらない（D1'' で 109 ms 遅れた）。
3. **決め**
   - 押しの線の時刻の決まりを、**触れた時刻の 0.1 秒前（`EventPress.strokeTimeWindow`、今のまま）から 0.5 秒後（新しい `EventPress.strokeTimeAfter` ＝ `EventPress.duration`）**にする（`Ink/EventPress.swift:54-59`・:166）。近さの順（時刻の差の絶対値 → 距離 → id）、10 pt、1 本だけ、Pencil が触れていたら空、は替わらない。
   - 0.5 秒にしたわけ: 押しはどれも触れてから 0.5 秒（「指でも書く」オンは 0.7 秒）たって成り、指はその後に離れる。だから決まりの中の線は、どれも指が下りている間に始まった線。その間に 10 pt 以内で始まる線は、押しの決まりで指の線しかありえない（2 本目の指は押しの前なら失敗、後なら `.secondFinger` で取り消して `pendingStrokes` が残らない。Pencil は `pencilTouched` で空）。離した後に始まった線（Pencil の線など）は入らない。
   - 前の側（0.1 秒）は替えない。押しの直前に書いた短い点を取る危うさは今と同じ。
   - `Ink/InkCanvasView.swift` は 1 字も替えない（`DATA_1_1` の 1 行目 120322c4… もそのまま。凍結の段 OK 171）。替えたのは `EventPress.swift` と、凍結していない 4 つのテストのファイル（どの `*.sha256` にも無い。grep）。
4. **採らなかった案とわけ**
   - ボタンを押した時に探し直す: 同じ ±0.1 秒で探せばまた外れる。キャンバス（凍結）に手が要る。
   - 遅れて入った線を探し直す: もうある（`pendingStrokes` は `.ended` の後も残り、後の束でも呼ぶ）。D1'' は線が入った時に決まりで落とした。
   - 両側を ±0.3 秒などに広げる: 前の側が広がり、押しの直前の点を取りうる。
   - 後ろの上限を「`.ended` を受けた時刻」にする（構造の上の上限）: 時刻を tracker に渡すにはキャンバス（凍結）の行が要る。
5. **テスト**（凍結していないファイルだけ）
   - `EventPressTests.testPressStrokeIdsTable`（:87）: 0.2 秒後の行は「別の線」から「取る」に替えた。足した行: +0.109（D1''）・+0.2・+0.5（端）は取る、+0.51 は取らない、−0.09 は取る、−0.11 は取らない（前の側は今のまま）。「2 本の候補 → 決まりに合う 1 本だけ」の行は、Pencil の線を 0.3 → 0.8 秒にした（0.3 秒は今は決まりの中）。両方が決まりに合う時は時刻の近い方、の行を足した。
   - `EventPressTests.testTheNumbers`（:31）: `strokeTimeWindow` 0.1・`strokeTimeAfter` ＝ `duration`・`strokeReach` 10。
   - 足した `EventPressTests.testAStrokePencilKitBeganLateThatLandsAfterTheEndIsThePresss`（:291）: D1'' の順（触れる → 押し → 離す → 触れた 0.109 秒後に作られた点が `.ended` の後に台帳へ）で `.pressStrokes(["dot"])` が 1 回。離した後に始まった線（0.75 秒）と、触れる 0.15 秒前の点は取らない。
   - 足した `EventPressTests.testThePressStrokeNote`（:316）: 下の 7 の印の字。
   - `InkCanvasEventPressTests.testThePressStrokeComesOnceOnBothPaths`（:1049）の `check` に 3 つ目の場面（:1095-1108）: 1 ページとつなぎの両方で、触れた 0.109 秒後に作られた点を `.ended` の後に台帳へ入れると `.pressStrokes([id])`。
   - `EventDragControllerTests.testCreateHere`（:1010）: 点の id が押しの終わりの 1.3 秒後に届き、ボタンを押さずに 5 秒たった時、点は残る（`.removeStrokes` が無い）、を足した。
   - 手元の Mac Catalyst の試し（`docs/R1_5.md` の同じ節）: 直しの前（e1bfc07 の `EventPress.swift`）では、足した・替えた行で 3 本が落ち、直しの後は 3 クラス 83 本が全部通る。直しの 2 行だけを e1bfc07 の形に戻すと、同じ 3 本が落ちる。
   - UI テストの断言は替えない。`EventDragUITests.createHere` には、落ちた時の読みの手がかりだけを足した（`docs/R1_5.md` の同じ節）。テストの関数の数は替わらない。
6. **本人向けの字**
   - 確かめ表（§9）は替えない。行 26（「ここに予定を作る」を押すと点が消える）の「こうなれば合格」のまま。
   - 本人への平易な 1 行（問いにはしない）: 「自動の確かめで、『ここに予定を作る』を押しても、押した所の点がまれに消えずに残ることが見つかりました（機械が混んでいて、点を書き始めるのが少し遅れた時）。点を見分ける時間の幅を広げて直しました。確かめ表は変わりません。」
7. **残ること**【未確認】と、次に出た時の印
   - 触れた直後に main が 0.5 秒より長く止まると、線の始まりが決まりの後ろに外れ、また点が残りうる（D1' の試し f では 4,774 ms の止まりがあった）。構造の上の上限（離した時刻）にするにはキャンバスの行が要る。
   - `creationDate` が PencilKit の書き始めでなく触れた時（`UITouch` の時刻）から付くなら、時刻の窓で外れることは無く、D1'' の原因は id の引き当てか距離になり、この直しは効かない。逆に、触れた事の配りが遅れて触れた時刻が後ろにずれた時は、0.1 秒前より前に外れうる（前の側は替えていない）。17 回で一度も無い。
   - **印**: `--screenshot-probe`（UI テスト）の時だけ、`strokesLanded` が読んだ物をアプリの出力に 1 行書く（`EventPress.pressStrokeNote`、`Ink/EventPress.swift:186`・:699）。「event press: the press's stroke found among N landed (+109 ms 0.0 pt *; the rule -100..+500 ms, 10 pt)」か「event press: no stroke of the press among N landed (…)」。候補ごとに触れた時刻からの ms（符号つき）と距離（画面の pt）、取った物に `*`、4 つまで。id・時刻・点は書かない（§2.1）。UI tests (iPhone) のジョブは、アプリの出力を成果物の `shots/ui-tests/ui-tests-app-output.txt` に残す（build.yml の「Export the UI test's screenshots」の段）。通った押しでも 1 行出るので、同じ押しの探りの `B`−`Df` と比べて、`creationDate` が `B` に付くかを測れる。
   - **テストからは読めない**: UI テストが読むのはキャンバスの探り（`probeNote`、凍結の `Ink/InkCanvasView.swift`）だけで、`EventPress.swift` から探りに書く道は無い。だから印はアプリの出力にだけ出る（キャンバスを替えずに、テストから読める所へは出せない）。UI テストは探りの側（`B`−`Df`・`C+1`−`EM`）を、点が残った時か `EH1` が無い時に 1 行書く。
   - 変異は置かない（§5.8 に足していない）。置くかはリードが決める。

---

## 15. 第 4 版の追記（2026-12-04。1.4.5 の取り込み 1）

- **この節の決まり**: 1.4.5（手書きの同期を速くする版）を、1.5 の前に出すことになった（1.4.5 の契約 `docs/R1_4_5_CONTRACT.md` の 0j-25。本人の 2026-12-03 の言葉「同期方法の改善は、前倒しした方が良いかもしれません。」）。1.5 の TestFlight には 1.4.5 の中身を入れる。そのため、1.4.5 の確かめた commit を `r15` へ入れた（取り込み 1）。1.4.5 の契約 §8.6 が「`r15` の `docs/R1_5_CONTRACT.md` にリードが足す追記」とした 10 項を、ここにまとめる。前の節は記録として残し、字は替えない。日付が替わる所には、新しい日と §15 の指しを書き足した。**食い違う所は、この節が優先**（§14 よりも）。
- **出どころ**: 1.4.5 の契約 §8.6（取り込み 1 でこの木にも入った）。取り込み 1 の commit は 6d38c84（`r15-w-ch` fadd204 に 1.4.5 の確かめた commit 9788e79 を `--no-ff`）。解いた行の一覧と確かめは `docs/R1_5.md` の「1.4.5 の取り込み 1」。
- **日付について**: 1.4.5 の契約 §8.6 の追記 1〜3 の日は、その契約を書いた時（12/3 の朝）の見込みの日だった。そのころは 1.4.5 の V を 12/6、TestFlight 1.4.5 を 12/6〜12/7 と見ていた（1.4.5 の契約 §8.1 の V・D3 の行）。1.4.5 は前倒しで進み、V の run 47123898969 は 12/3 23:11 JST に始まった（リードの知らせ）。1.5 も D1''' まで進んでいる（`docs/R1_5.md` の最後の節）。だから、今の進みから日を数え直した。**この節の日は、どれも【推定】**。1.4.5 の契約 0j-25 の「1.5 の TestFlight・確認ページ・確かめ表は 12/10 ごろから」も、同じわけで使わない。0j-25 の守り（1.5 の TestFlight に 1.4.5 のコードを入れる・取り込み 1 の前に 1.5 の V を走らせない）と、1.4.5 の契約 §8.1 の D3 の行の「1.5 のビルドは、1.4.5 の確かめ表が終わるまで TestFlight に上げない」は、日付でなく順で守る（§15.1・§15.5・§15.7）。

### 15.1 日付（本人向け。1.4.5 の契約 §8.6 の追記 1）

| いつ（目安） | すること | 前の目安（§0.3・§8.1） |
| --- | --- | --- |
| 12/4 未明（3:30 ごろ） | 1.4.5 の最後の自動の確かめ（V）が終わる | — |
| 12/4 朝 | TestFlight 1.4.5（ビルド 35 以上）と、1.4.5 の確認ページ | — |
| 12/4 | 1.5 の D1''' と取り込み 1 の通しの run（1.4.5 の TestFlight を渡した後。CI の順は §15.7） | — |
| 12/4〜12/5 | 本人の 1.4.5 の確かめ表 | — |
| 12/4〜12/5 | 1.5 の最後の自動の確かめ（V）。取り込み 1 の後の木で、落とし所 1 の後 | 12/6〜12/7 |
| 12/5 朝ごろ | 落とし所 1（§15.2。V を始める前。V が 12/5 の朝より早まれば、その前） | 12/6 09:00 |
| 12/5〜12/7 | 1.4.5 の審査と公開（1.4.5 の契約 §8.1 の D4・D5） | — |
| 12/5〜12/6 | TestFlight 1.5（ビルド 36 以上、§15.5）と確認ページ。**1.4.5 の確かめ表が終わってから**（1.4.5 の契約 §8.1 の D3 の行） | 12/7〜12/8 |
| 12/6〜12/7 | 本人の 1.5 の確かめ表（§9） | 12/8〜12/9 |
| 12/6〜12/8 | × の行の直しと、もう一度 TestFlight（要るとき） | 12/8〜12/10（§8.1 の「直し」は 12/9〜12/11） |
| 12/8 朝ごろ | 落とし所 2（§15.2） | 12/10 09:00 |
| 12/7〜12/9 | 1.5 を審査に提出（手動公開）。**1.4.5 の公開の後**、かつ 1.5 の確かめ表が全部 ○ の後（§15.5） | 1.4.4 の公開の後 |
| 12/10 | 前ぶれ（§15.3） | 12/12 |
| 12/18 | 年末の前の最後の提出日の目安（替わらない） | 12/18 |

- 1.5 の TestFlight は、1.4.5 の確かめ表が終わるまで上げない（1.4.5 の契約 §8.1 の D3 の行）。本人に 2 つの確かめ表を同時に頼まないため【推定: わけ】。
- 自動の確かめは 1 回 2 時間ほど。揺れで回し直すと、半日ほどずれる。進められる所は前倒しする（前の字のまま）。
- 前の字の日（§0.3 の表、§0.4、§8.1 の表）は、後ろに新しい日を書き足した。§8.1 の表の S0'・D1m・D2・T0 の日は、もう過ぎたか、`docs/R1_5.md` に実績がある。

### 15.2 落とし所の日（1.4.5 の契約 §8.6 の追記 2）

- **1 回目**: 「1.5 の V の前」の約束は替えない。日は 12/6 09:00 → **12/5 09:00 ごろ**。日より順が先: V を 12/5 の朝より前に起こせる時は、V を起こす前に決める。切る物は §8.5 の表のまま（D1 の通しの run・D1m で緑になっていない物）。
- **2 回目**: 12/10 09:00 → **12/8 09:00 ごろ**（TestFlight 1.5 の確かめ表の後）。切った時のやり直し（V・行 1 と触れた行・「この内容で入れてよい」のもらい直し）は §8.5 のまま。
- 同じ字にそろえた所: §0.3・§0.4・§8.1（落とし所 1・2 の行）・§8.5（落とし所 1・2 の行）・§10（年末の行）・0i-39・0i-60。どれも前の字の後ろに新しい日と §15.2 の指しを足した。
- 1.4.5 の契約 §8.6 の字は「1 回目は 12/8 09:00 ごろ、2 回目は 12/13 09:00 ごろ」だった。これは 1.5 の V を 12/8〜12/9 と見ていた時の日で、今は V が先に来るので使わない。

### 15.3 前ぶれ（1.4.5 の契約 §8.6 の追記 3）

- 「TestFlight が渡せていなければ、お知らせします」は 12/12 → **12/10**。TestFlight 1.5 の目安（12/5〜12/6）の 4 日ほど後で、前の字（12/7〜12/8 の目安と 12/12）と同じ間にした。§0.3・§8.1・§10 に書き足した。
- 1.4.5 の契約 §8.6 の字（12/14）は、TestFlight 1.5 を 12/10 ごろからと見ていた時の日で、使わない。

### 15.4 確かめ表の行 38・39（本人向け。1.4.5 の契約 §8.6 の追記 4）

- 1.4.4 の行 30（前の版のくり返し）と同じ形で、1.4.5 の 2 つの行を §9 の表の最後に足した。
  - **行 38**: 1.4.5 の行 3。iPad Pro 13 で書いて、すぐホーム画面に戻る → iPhone に線が出る。
  - **行 39**: 1.4.5 の行 8。iPhone で ☁ を押す → iPad の線が出て、「同期済み」と出る。設定は開かない。⚙ で設定が開く。
- 1.4.5 の §9 の頭の「長くて」の決まり（秒を過ぎたら同じ行をもう 1 回だけ。2 回とも過ぎたら ×。1 回目だけなら ○ に秒を添える）は、1.5 の表に「長くて」の欄が無いので、行 38 の合格の欄に書いた（見直しの事実の目の S3）。
- 1.4.5 の問い 1 は、本人の答えで A（2026-12-03 20:42 JST。`docs/R1_4_5.md` の「今の状態」の 20:45 の行）。だから行 39 は「—」にならない（1.4.5 の契約 §8.6 の字は「問い 1 で B なら「—」」）。
- 字は、1.4.5 の確認ページの言い直しに合わせた: 待つのは 10 秒、☁ を押す前に線が出ていても ○、「同期中…」と出たら書き添える、線はまだ線の無い日のマスに書く、iOS の設定の名前は Apple の字の「省データモード」（1.4.5 の契約の本文の字は「低データモード」）。出どころは 1.4.5 の契約 §13 の 2026-12-04 00:57 の注。この注は `r145` の 67b1166・94b93ea にあり、取り込み 1（9788e79）には入っていない。取り込み 2 で入る。
- 準備の足しは行の中に書いた: 2 台とも iCloud にサインインと Wi-Fi、低電力モードと省データモードはオフ。行 38 の間は iPhone の自動ロックを「なし」にする。画面が消えると、アプリに戻った時の同期で線が出てしまい、新しい送りを確かめられないため（1.4.5 の §9 の準備と同じわけ）。
- 行 38・39 も、行 32 の後片付けの前に試す（§9 の「記録を送っていただく時」の段に 1 文を足した）。
- 確認ページの道具 `confirm15` の `build_page15.py` は、§9 の行が 1〜33 であることと、契約の版（第 3 版まで）を守りにしている（§14.32 の 10、§14.33、`docs/R1_5.md` の T0 と第 3 版の追記の「この後」）。版の守りは、頭の注・§13 の記録の項・節の番号（0〜14）を見る。D3 の前に、第 4 版（頭の注・§13 の記録の項・§15。本人向けの字は §15.1・§15.2・§15.4）、§9 の行 34〜39、§9 の「記録を送っていただく時」の段の足しを教える。前の版の結び直し（§15.9）は 1.4.5 の公開の後で、D3 の後になることもあるので、それを待たない。

### 15.5 提出の順・ビルド番号・取り込み 2（1.4.5 の契約 §8.6 の追記 5）

- §0.3 の「1.4.4 の公開の後に審査に出します」は、「**1.4.5 の公開の後**」と読む（1.4.5 の契約 0j-25。1 つのアプリで審査に出せる版は 1 つずつ【推定】）。§8.1 の D4 の「1.4.4 が公開された後」も同じ。
- 1.5 のビルド番号は **36 以上**の見込み（1.4.5 が 35 以上を使う。1.4.5 の契約 §8.1 の D3）。
- **1.4.5 のコードの無い 1.5 のビルドは TestFlight に上げない**。上げる 1.5 のビルドは、取り込み 1 の後の `r15` の V の確かめた commit から作る（1.4.5 の契約 §8.1 の D3・0j-25）。1.4.5 の V をやり直したら、新しいタグでもう一度入れ、1.5 の V もやり直す（1.4.5 の契約 §8.6）。
- **取り込み 2**: 1.4.5 の公開の後に、main（1.4.5）を `r15` へ `--no-ff`（1.4.5 の契約 §8.1 の D5）。`git diff r145-v-<確かめた commit> main -- Sources TegakiKit Tests tools .github project.yml` が空なら、1.5 の V と確かめ表はやり直さない（1.4.5 の契約 §8.6）。§8.1 の D4 の「main を `r15` へ入れる」は、この取り込み 2 で済む。§8.5 の「V の後に、main が 1.4.4 のまとめだけで動いた」の行は、1.4.5 と読む。
- 1.4.5 は Connect に 1.5 の版が無いことを確かめてから提出する（1.4.5 の契約 §8.1 の D4）。だから 1.5 の版は、1.4.5 の提出の前に Connect に作らない。

### 15.6 SUPPORT と文の数（1.4.5 の契約 §8.6 の追記 6）

- `SUPPORT.md` の「ページを開き直すと取り込まれます」の直しは、1.5 の D2 から 1.4.5 の D2 へ移った（1.4.5 の契約 0j-19。`docs/REVIEWS.md` の決めたこと 3）。取り込み 1 で、1.4.5 の直した字がこの木に入った（6d38c84 の `docs/SUPPORT.md:119-121`、英 `docs/SUPPORT.en.md:124-126`）【事実】。1.5 の D2 では直さない。
- 1.5 の文の数（lint）は替わらない: L-2 550 keys・L-6 4,779（取り込み 1 の後の木で `tools/l10n/lint.py` を走らせた）【事実】。1.4.5 はアプリの文のキーを足していない（1.4.5 の契約 §7.1）。
- SUPPORT の 1.5 の足し（予定を指で動かす節ほか）と 1.4.5 の直しは、取り込みで自動にまとまった（ぶつかり無し）。最終更新の行（`SUPPORT.md:7`、英 :11）は、どちらの側も 2026-12-02 のまま【事実】。公開の日に、出す版の日に替える（§7.6）。

### 15.7 CI の順（1.4.5 の契約 §8.6 の追記 7）

- 通しの build.yml の run を `r145` と `r15` で 2 つ同時に走らせない。Duo・変異・store-shots も、通しの run と重ねない。macOS のジョブは合わせて 5 つまで。**1.4.5 の TestFlight を渡すまでは、CI の枠は 1.4.5 が先**（1.4.5 の契約 §6.2。順の表は `docs/R1_4_5.md` の「CI の順」）。
- §8.1 の「1.4.4 の公開との CI の順番」（0i-41）は、1.4.5 と読む（1.4.5 を main にまとめる push の run も先）。
- 取り込み 1 の push で、`r15` の通しの run が起きる（1.4.5 の「CI の順」の表の行 9）。この run は 1.5 の V ではない。1.5 の V は、この run を読んだ後に起こす（1.4.5 の契約 §6.2: 1.5 の V は取り込み 1 の後だけ）。

### 15.8 `TESTS_1_4_5`（1.4.5 の契約 §8.6 の追記 8）

- 1.4.5 の新しいテストの守りの表 `TESTS_1_4_5` は、1.5 では作らない。1.5 の次の版の D0 で作る（1.4.5 の契約 0j-22）。1.5 の凍結の段は 10 段・171 OK のまま（§5.3、§8.1 の D0 の関門 1）。
- 1.4.5 が足したテストのファイル（単体 10・UI 1）と替えた 1 ファイル（`CloudKitDatabaseMapTests.swift`）は、取り込み 1 の後も 9788e79 と 1 バイトも同じ（`git diff 9788e79 6d38c84 -- <その 12 ファイル>` が空）【事実】。1.5 は同期に触れない（§2 の頭: 役 Y は作らない）ので、1.5 の作業でこれらを替える理由は無い【推定】。

### 15.9 道具の結び直し（1.4.5 の契約 §8.6 の追記 9）

- 1.5 の道具 `asc15`・`confirm15`・`web15` は、「前の版 = 公開中の版」を guard に持つ。1.4.5 の公開の後（1.4.5 の D5）に、前の版を 1.4.5 に結び直して、偽の試験を通し直す（1.4.5 の契約 0j-37。§8.1 の T0 のやり直し）。結び直す前に 1.5 を提出しない（この順が守りにもなる）。

### 15.10 V の数の宣言のし直し（1.4.5 の契約 §8.6 の追記 10）

- **数えた木**: 取り込み 1 の後の `r15-w-m145` 6d38c84。数え方は `docs/R1_5.md` の D1' と D1''' の宣言と同じ: `func test` を grep で数える。速い道は build.yml の「Run unit tests on the simulator」の `CLASSES=` の正規表現を、同じ木の `Tests/TegakiCalendarTests` に当てる。
- **数え方の確かめ**【事実】: 同じ数え方で、5583b0e（1.4.4 の V と同じテスト）は 1,135、9788e79（1.4.5 の確かめた commit）は 1,228、`r15` e1bfc07 は 1,287・速い道 786（78 クラス）、`r15-w-ch` fadd204 は 1,289・788 が出る。どれも、その run の「Executed」の数か、`docs/R1_5.md` の宣言と同じ。
- **1.4.5 の V の数**（リードの知らせ。run 47123898969 の読めたジョブの数）: 単体 1,228（飛ばし 2）、同期の繰り返し 5,600（13 クラス）、UI tests (iPhone) 103（飛ばし 38）、KitChecks 42,389。どれも 1.4.5 の D1 の run 47062001422 と同じ数（`docs/R1_4_5.md:811`・:813・:817・:822）。

| 物 | 取り込み 1 の後（1.5 の V の宣言の元） | `r15` の D1''' の宣言（fadd204） | 1.4.5（9788e79） | 1.4.4 の V（基準） | 出し方 |
| --- | --- | --- | --- | --- | --- |
| アプリの単体テスト | **1,382**（飛ばし 2・失敗 0） | 1,289（飛ばし 2） | 1,228（飛ばし 2） | 1,135（飛ばし 2） | 【事実: 数えた】1,289 ＋ 93（1.4.5 の新しい単体テスト。1,228 − 1,135）。飛ばしは 2 のまま【推定: 1.4.5 は単体テストに `XCTSkip` の行を足していない（5583b0e と 9788e79 で 14 行）】 |
| 同期の繰り返し | **5,600**（13 クラス × 20 回。`-skip-testing` の 1 本を除く） | 4,000（7 クラス） | 5,600 | 4,000 | 【事実: 数えた】13 クラスの `func test` は 281（1 本は飛ばし）。`r15` は前からの 7 クラスに触れていない（クラスごとの数が 9788e79 と同じ） |
| UI テストの関数 | **120** | 118 | 106 | 104 | 【事実: 数えた】＋2（`SyncTapUITests`） |
| UI tests (iPhone) | **117**（飛ばし **42**・失敗 0） | 115（飛ばし 42） | 103（飛ばし 38） | 101（飛ばし 38） | 【計算】120 − 3（`#if DUO_HINGE` の 3 本）。飛ばしは 42 のまま【推定: `SyncTapUITests` の 2 本は iPhone で走る（1.4.5 の D1 で 2 本とも passed、`docs/R1_4_5.md:816`）。1.4.5 は UI テストに `XCTSkip` を足していない（69 行のまま）】 |
| 速い道 | **975**（91 クラス） | 788（78 クラス） | 821（79 クラス） | — | 【事実: 数えた】1.4.5 の 13 クラス（新しい 9、1.4.5 が替えた `CloudKitDatabaseMapTests`、凍結の同期のテスト 3）が足された |
| KitChecks | **43,134**（閾値 43,084） | 43,134 | 42,389 | 42,389 | 【事実】1.4.5 は `TegakiKit` に触れていない（`git diff fadd204 6d38c84 -- TegakiKit` が空） |
| Kit のテスト | **369** | 369 | 369 | 369 | 【推定】同じわけ |
| 凍結 OK | **171** | 171 | 164 | 164 | 【事実】手元で 10 段を走らせた |
| lint | L-2 **550**・L-6 **4,779** | 同じ | 532・4,617 | 532・4,617 | 【事実】手元。L-1 は 161 Swift ファイル（fadd204 は 153。1.4.5 の新しい 8 ファイル） |
| iPad 13 の段 | event-drag UI 12 本・飛ばし 1、Palette UI 6 本・飛ばし 1 | 同じ | Palette UI 6・飛ばし 1 | Palette UI 6・飛ばし 1 | 【推定】1.4.5 は iPad の UI テストを足していない |
| compat-v1.0 | 数の行 131 | 131 | 131 | 131 | 【推定】1.4.5 の D1 で D0 と diff 0（`docs/R1_4_5.md:825`） |

- **V の前に数える物**（取り込み 1 の通しの run で読み、`docs/R1_5.md` に写す）: 写真の数と一覧、J-4 の強い差の行（版の字は 1.5 のまま）、関門 3 の行。1.4.5 の D1 では、写真の数と一覧が 1.4.4 と同じだった（`docs/R1_4_5.md:826-834`）ので、替わる見込みは無い【推定】。同期の繰り返しのクラスごとの 13 行と段の長さ（1.4.5 の D1 で 8.88 分。`r15` の D0 の遅い実行機の比なら 13 分ほど【推定】。段の上限 20 分）。Build and test のジョブの長さ（上限 160 分）。UI tests の段の長さ（`SyncTapUITests` で約 31 秒増える、`docs/R1_4_5.md:939`）。
- 1.4.5 の V の run（47123898969）の読みが終わったら、その数を `docs/R1_5.md` に写し、上の表の「1.4.5」の列と同じかを書く。
- §5.7 の基準の数（1.4.4 の V）と §8.1 の D0 の関門 1 は、D0 の物なので替えない。1.5 の V の関門の数は、この表の「取り込み 1 の後」の列で読む。

### 15.11 審査メモの記録の段の 2 つ目の形（同期の時間、2026-12-05）

- **出どころ**: リードの決め L24・L25（2026-12-05。`docs/R1_5.md` の「審査メモの記録の段の同期の時間と道具の直し・リードの決め L24〜L28」）。1.4.5 の取り込み 1 の「表の外の判断」4（`docs/R1_5.md`）で 1.5 の D2 に回した宿題「1.5 の審査メモの記録の段に、1.4.5 の同期の時間（`Sync/SyncTimeLog.swift`。「記録」の「--- sync ---」の下）が書かれていない」への案（scratchpad の `ci15m3/d2/review-note.proposed.txt`）を、そのまま採った。
- **替え**（公開中の 1.4.5 の審査メモ f253227 から数えた形。§14.32 の 6 と同じ書き方）:
   - 審査メモ（`docs/store/review-note.txt:14`）: "touch types and elapsed times" → "touch types, sizes, elapsed and sync times"
- **1.5 の前の字からの替え**: 14 行目の "touch types, sizes and elapsed times" を "touch types, sizes, elapsed and sync times" にする 1 か所だけ（+6 バイト）。審査メモのほかのバイトは 1 つも替えない（案の全文と `cmp` で同じ）。"elapsed times and sync times" を "elapsed and sync times" と短く言ったので、ほかの語を削らずに入った。日本語の要約は記録に触れないので替えない。
- **バイト数**【事実】: `wc -c` で 3,993 → **3,999** バイト。`tools/l10n/lint.py` の L-9 と `asc15` の whatsnew15 の数え方（最後の改行を除く）で 3,992 → **3,998** バイト。字数（最後の改行を除く）は 3,740 → 3,746。上限 4,000 まで、`wc -c` で 1 バイト（L-9 の数え方で 2 バイト）残る。
- **§14.32 の 6 は替えない**: §14.32 の 6 の替え（"sizes" を足した形）は、大きさの段の記録として残す。審査メモの記録の段は、この節の形にする（§15 の決まり: 食い違う所は §15 が優先）。
- **元を見ない逆翻訳**: 新しい句 "elapsed and sync times" の元を見ない逆翻訳と判定は、`docs/i18n/REVIEW.md` の 23 の追記 6。
- **これから審査メモを長くするとき**: 余りはほとんど無い。審査メモに字を足す直しは、先にどこかのバイトを削ってから入れる。削る所は §7.5 のとおり英語の 1 を短くする（ほかの段は替えない）。
- **一覧の残り（知っている nit）**: 「It holds only」の後の一覧は、記録の中身のすべてではない（同期の行のページの数 pull・del・echo・dirty、回線の種類と省データ、失敗の種類の語、きっかけの名前 via …、events refresh / events changed、state …KB）。どれも書いた字や個人の情報ではないので、括弧の約束と「nothing is sent automatically」は正しいまま。余りが 1 バイトなので足さない（L24）。記録は `docs/i18n/REVIEW.md` の 23 の追記 6 と `docs/store/PROPOSALS_1_5.md` §3.2。
- **道具**: 確認ページの道具 `confirm15` の `build_page15.py` は、この節の見出しを 1 バイトも違えずに持ち、上の替えの行をちょうど 1 回書いていることを確かめる（§14.32 の 6 を NOTE_EDITS で確かめるのと同じ）。審査メモの記録の段が 2 つ目の形になってよいのは、この節がある時だけ（この節があるのに §14.32 の 6 の形のままでも止まる）。`asc15` の whatsnew15 の NOTE_EDITS_SYNC と `build_page15.py` の NOTE_EDITS_SYNC は、この替えと同じ。

### 15.12 確認ページで替える字（確かめ表の 6 行と §0.1 の 2 か所、2026-12-06）

- **出どころ**: TestFlight 1.5（ビルド 36）の確認ページを本人に渡す前の、3 つの目（本人・事実・写真）の見直し（2026-12-06）と、リードの決め（2026-12-06 02:3x JST）。
- **この項の決まり**: §14.1 の行 27 と同じ形。§9 と §0.1 の字は記録として残し、書き替えない。下の字は、ビルドの番号を書いて表を渡す時（確認ページ）に替えて読む。確認ページは、替えた所に色を付け、替えたわけを書く。
- **§9 の確かめ表の行 3**: 合格の欄の「指のそばに時刻が出る。」は、「指のそばに時刻が出る（iPad では、時刻の札が浮いた予定の左上に少し重なり、題名の頭が隠れることがあります。札が題名にかかって読みにくければ、答えに（ ）で書き添えてください）。」と読む。わけ: V の写真 `ipad13-portrait-event-lifted` で、札「16:00〜17:00」が浮いた箱の左上にかかり、題名「歯科」の頭を隠している（iPhone の 2 枚では重ならない）。`docs/R1_5.md` で、リードはこれを「本人の確かめ表の指の行で見てもらう」とした。行 3 は iPad の指の行なので、本人が答える所をここに作る。
- **行 8**: することの欄の「カレンダーが「てがきテスト」になっているのを見て保存する」は、「カレンダーが「てがきテスト」になっていなければ「てがきテスト」に替えて保存する」と読む。
- **行 16**: 端末の欄の「iPad Pro 13」は、「iPhone と iPad Pro 13」と読む。わけ: 初めの操作は iPhone の「カレンダー」のアプリでする（行 17 の端末の欄と同じ形）。
- **行 17**: することの欄の「1 分ほど待って、iPhone の「カレンダー」のアプリで準備の日を見る。」は、「1 分ほど待って、iPhone の「カレンダー」のアプリで準備の日を見る（出ないときは、下の「カレンダー」を押し、出た一覧を下へ引いて更新する）。」と読む。合格の欄の「Google のカレンダーに「テストG」を作って」は、「ご家族と共有していない Google のカレンダーがあるときだけ、てがきカレンダーの「＋予定」で、準備の日の 13:00〜14:00 に、画面の「カレンダー」をその Google のカレンダーにして「テストG」を作って」と読む。わけ: 準備の「ご家族と共有のカレンダーや、お使いの予定は使いません」に合わせ、どのアプリでどこに作るかを書く。
- **行 18**: することの欄の「購読しているカレンダー（例: カレンダーのアプリで購読した祝日）の、時刻のある予定があれば、」は、「購読しているカレンダーの、時刻のある予定があれば（祝日は終日の予定なので当たりません）、」と読む。わけ: 祝日は終日の予定で、行の条件（時刻のある予定）に当たらない。週・日の上の終日の欄で長押しすると、メニューが開くだけ（§3.8）で、「この予定は変更できません」は出ない（それが出るのは時間軸の予定を押した時。§3.9）。例のとおりに祝日を長押しすると、正しく動いていても × に見える。
- **行 29**: することの欄の「オフにするのもスワイプと 2 回タップです。不安なら」は、「オフにするのもスワイプと 2 回タップです。困ったら Siri に「VoiceOver をオフにして」と頼めば切れます。不安なら」と読む。わけ: VoiceOver に慣れていないと、オンのまま操作に詰まるおそれがある。確かな抜け道を 1 つ書く。
- **§0.1 の頭**: 「お答えいただいた形（P-2 は A、P-3 は D、P-11 は A）で作ります。」は、「お答えいただいた形（P-2 は A、P-3 は D、P-11 は A）で作りました。」と読む（確認ページは、作ったビルドを渡す時に見せるため）。
- **§0.1 の「月・年のページと、週・日の上の終日の欄」**: 「終日の欄は 1.10 です。」は、「終日の欄は 1.10（1.9 の次）です。」と読む（版の番号を「1.1」と読み違えないため）。
- **替えない物**: 確かめ表の行の番号・並び・合格の決まり（何が ○ か）、行 27・32・38・39 の前からの替え（§14.1・§15.4 と確認ページの言い直し）、§14.32〜§14.34 の本人へのお知らせの字。新機能の文・説明・SUPPORT・審査メモは、この項では替えない。
- **道具**: 確認ページの道具 `confirm15` の `build_page15.py` は、この項の見出しと上の替えの字を 1 バイトも違えずに持ち、§9 の行と §0.1 に前の字がちょうど 1 回ずつあることを確かめてから替える（§14.1 の行 27 と同じ）。この項が無い契約や、ほかの見出しの §15.12、§15.13 のある契約では止まる。
