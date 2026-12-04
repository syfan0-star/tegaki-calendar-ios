# ストア 1.5 の逆翻訳（en：審査メモの 1.5 の段・SUPPORT.en.md の新しい FAQ と足した文）

> **判定の後の追記（2026-12-02）**: 判定（J1・J2）の後に、直しの役が審査メモの 3 文（RN15.1d・2a・2c）と SUPPORT.en の 3 文（S.h.5b・S.r.1a・S.p.1a）を替えました。替えた文の 2 回目の逆翻訳は、このファイルの最後の節「2 回目」です（直しの役が書いた弱い形。判定は [REVIEW.md](../REVIEW.md) の 23）。下の 1 回目の表は替える前の字のままです。審査メモは今 3,980 バイトです。

> **リードの決めの後の追記（2026-12-02 05:2x。05:4x に id だけの形に縮めた）**: リードの決め（05:1x）で、直しの役が SUPPORT.en の 2 文 S.m.1 と S.h.6b を替えました（[PROPOSALS_1_5.md](../../store/PROPOSALS_1_5.md) §7 の 1・4）。2 文の元を見ない逆翻訳は、このファイルの最後の節「第 2 回」（R2）です。下の 1 回目の表は替える前の字のままです。審査メモは英語を替えず、日本語の要約だけを替えたので、今は 3,992 バイトです（上の追記の 3,980 から +12）。05:2x の字は新しい日本語の元を言い換えていたので、判定 J3 の nit（[REVIEW.md](../REVIEW.md) の 23 の H5）で id だけにしました（前の字は 47bbcae。R2 はその字を目の前にして第 2 回を書いた）。

> **判定 J3 の後の追記（2026-12-02 05:4x）**: 判定 J3 の should（REVIEW 23 の H1）で、直しの役が S.m.1 の括弧をまた替えました。**今の S.m.1 の字の元を見ない逆翻訳はまだです**（REVIEW 23 にあるのは、直しの役が書いた又聞きの形だけ）。次の逆翻訳の役に渡すのは、id（S.m.1）と今の `docs/SUPPORT.en.md` の 78 行目の字だけです。

D2 の R（元を見ない逆翻訳の役の Claude）が、日本語の元を見ずに訳し戻した表です（2026-12-02 04:30〜 JST に書いた）。R はこの仕事の間、日本語の元を一度も開いていません。元との照らし合わせ（○・△・×）は R の仕事に入れていないので、このファイルにはありません（判定はリードが [REVIEW.md](../REVIEW.md) の 1.5 の節で行う）。母語の人の確認ではありません。店の文（en-US の新機能の文と説明の新しい行も含む 11 のロケール）は [store-1_5.md](store-1_5.md)、アプリの pt-BR の 3 キーは [app-1_5.md](app-1_5.md) です。

- **R が読んだもの**（逆翻訳を書く前。どれも枝 `r15-w-d2` の 3addb37）:
  - `docs/store/review-note.txt` の 2865745 からの差分。ひらがな・カタカナ・漢字を含む行は機械で伏せて読んだ（伏せた行は 3。最後の日本語の要約の消した行と足した行と、差分の文脈の 1 行と読める）。英語で替わったのは「What is new in 1.4.4」の段が「What is new in 1.5」の段に替わった所だけ。
  - `docs/SUPPORT.en.md` の 2865745 からの差分（同じく伏せて読んだ。伏せた行は 0）と、見出しの一覧（新しい FAQ の場所を書くため）と、「What if my iPad and iPhone have different versions?」の段落の頭（足した段落の場所を見るため。前からの英語）。
- **読んでいないもの**: [store-1_5.md](store-1_5.md) の頭と同じ（日本語の元、契約、GLOSSARY、PROPOSALS、この枝の README と locales.json、記録、REVIEW.md、アプリの字、ほかの役の報告）。審査メモの日本語の要約の行は、伏せたので読んでいない。
- **先に目に入ったもの**: [store-1_5.md](store-1_5.md) の頭の 1〜3 と同じです。とくに、この役への指示の文（英語）に 1.5 の働きの一覧と、本人の 3 つの問いの既定と、言い過ぎを避ける決まり（手のひらは「設計されている」、空いた時間の長押しは画面を開くだけ、保存を押すまで何も保存されない）がありました。英語の字からも同じに読めるので、表は字だけから訳し戻しましたが、これにあたる所は少し弱い物です。FAQ の見出しの逆翻訳は、`git log` の件名で日本語の見出し（「予定を指で動かすには？」）を先に見ていたので、とくに弱い物です（R の訳は「指で予定を動かすには？」とした）。
- **機械で照らしたこと**（逆翻訳の中身ではない）: 表の「訳」の列の英語は、どれもファイルの字と 1 字も同じ（機械で確かめた）。審査メモと SUPPORT.en の足した英語の行は、表の文で全部覆われている（見出しのほか、残りが無いことを機械で確かめた）。審査メモの全体は 3,724 字・3,970 バイト（日本語の要約の行も入る。2865745 では 3,478 字・3,766 バイト）。「What is new in 1.5」の段は 1,085 字・1,087 バイト（1.4.4 の段は 826 字・826 バイト。英語の段で ASCII でない字は ↶ だけ）。上限との照らし合わせは README と契約 §7.5 を見ていないので、R はしていない（4,000 に近いので、リードが照らしてほしい）。SUPPORT.en の News の節には、この差分で足した行は無い。
- アプリの語（引用符つきの名前と、設定の道の名前）は、英語の字のあとに R の訳を（）で添えました。アプリの字を見ていないので、（）の中はアプリの ja の字と違ってかまいません。2 回目以降は英語の字だけにした所があります。
- 文は 1 つずつ訳し戻し、文の数と順を英語と同じにしました。event は「予定」、timed event は「時刻のある予定」、touch and hold は「タッチしたまま押さえる」、pick up は「持ち上がる・持ち上げる」、handle は「ハンドル」、paper は「紙」、invitees は「招待した人」、View Only は「見るだけ」と訳し戻しました。

> **2026-12-04 の追記（↶ を外した。id だけ）**: 記号の直しの役が、審査メモの RN15.1c の括弧を外しました（わけは [PROPOSALS_1_5.md](../../store/PROPOSALS_1_5.md) §8）。**元を見ない逆翻訳はまだです**。次の逆翻訳の役に渡すのは、id（RN15.1c）と、今の `docs/store/review-note.txt` の 4 行目の 3 文目の字だけです。直しの役の又聞きの形は [REVIEW.md](../REVIEW.md) の「23 の追記 3」にあります。審査メモは今 3,993 バイト（`wc -c`）です（上の追記の 3,992 の後、D1 の c7b97ce で 3,999、この追記で −6）。下の 1 回目の表の RN15.1c は替える前の字のままです。

## 審査メモ（`review-note.txt` の「What is new in 1.5」）

見出し「What is new in 1.5」は「1.5 の新しいこと」。1.4.4 の段（3 つの項）は全部外れ、1.5 の 3 つの項になった。文ごとに分けました（a・b…は R が付けた印で、ファイルには無い）。セミコロン「;」でつないだ所は 1 文のまま「；」で残した。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| RN15.1a | 1. Events move with a finger. | 1. 予定が指で動きます。 | なし |
| RN15.1b | On week and day pages, touch and hold a timed event (0.5 s; 0.7 s with "Use Finger" on) and drag it up or down to change the time in 15-minute steps, or sideways to another day. | 週と日のページで、時刻のある予定にタッチしたまま押さえ（0.5 秒。"Use Finger"（指を使う）がオンなら 0.7 秒）、時刻を 15 分きざみで変えるには上か下へ、別の日へは横へ、ドラッグしてください。 | 「timed event（時刻のある予定）」と、動かせる予定を限っている（店の新機能の文には「時刻のある」の語は無い） |
| RN15.1c | It is saved once, when the finger lifts; "Undo" in the message or the toolbar's undo button (↶) puts it back. | 指が離れたときに、1 回だけ保存されます；メッセージの "Undo"（取り消す）か、ツールバーの取り消しのボタン（↶）で、元に戻ります。 | 「saved once」は「動かしている途中では保存せず、最後に 1 回」と読んだ。繰り返しの予定では、指を離した後に「This Event Only」を選ぶまで保存されないはず（SUPPORT.en の S.r.1b）だが、ここには無い。↶ の条件（1 回・10 分以内など）も無い |
| RN15.1d | Holding without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. | 動かさずに押さえていると、Open（開く）・Duplicate（複製）・Delete（削除）（Delete は先に確かめます）と、長さのためのハンドルが出ます。 | 「Holding without moving shows」は、押さえている間に出るとも読める。SUPPORT.en（S.h.1）と店の新機能の文（W2）は「動かさずに指を離すと出る」（下の気づきの 3） |
| RN15.1e | With "Use Finger" off, holding an empty time slot opens the Add Event screen at that time (nothing is saved until Save); with it on, tap "Create Event Here" after the hold. | "Use Finger" がオフなら、空いた時間帯を押さえると、その時刻で予定を足す画面（Add Event screen）が開きます（Save（保存）までは何も保存されません）；オンなら、押さえた後に "Create Event Here"（ここに予定を作る）をタップしてください。 | 「at that time」は「その時刻の入った画面」と読んだ。SUPPORT.en の「1 時間の枠が出て、押さえたまま動かすと終わりの時刻が変わる」（S.c.1a・1b）はここには無い |
| RN15.2a | 2. Apple Pencil still only writes; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. | 2. Apple Pencil は今も書くだけです；アプリは、Pencil が書いている間とその後 1.5 秒は、手のひらを無視するように設計されています。 | 「still only writes」は、SUPPORT.en の既知の制限の「終日の欄のメニューは Apple Pencil で長押ししても開く」（S.l.c）と少しぶつかる（下の気づきの 2） |
| RN15.2b | Handwriting stays where it was written. | 手書きは、書かれた所にとどまります。 | 予定を動かしても手書きは動かない、と読める（主語の文脈は前の文） |
| RN15.2c | Events change only after the user's own touch, within the full access already requested. | 予定は、使う人自身のタッチの後にだけ、すでに求めているフルアクセスの範囲の中で、変わります。 | 「within the full access already requested」は、カレンダーのフルアクセスの許可を新しく求めない、という意味と読んだが、字は短く、何のフルアクセスかは書いていない（下の気づきの 4） |
| RN15.3a | 3. To check (trial or subscription; in View Only, moving shows the purchase screen): add a timed event in the Calendar app, open its week page, hold it with one finger and drag it down. | 3. 確かめ方（お試しか購読で。View Only（見るだけ）では、動かすと購入の画面が出ます）: カレンダーのアプリで時刻のある予定を足し、その週のページを開き、1 本の指で押さえて、下へドラッグしてください。 | 「View Only では動かすと購入の画面が出る」は、SUPPORT.en（S.r.6）の「View Only では予定は動かせない（Open は使える）」と、言っている所が違う（矛盾ではない。下の気づきの 5）。「Use Finger」がオンのときの長押しの長さ（0.7 秒）は 1b にある |
| RN15.3b | App Privacy stays "Data Not Collected". | App のプライバシーは「データの収集なし」のままです。 | 1.4.4 の項 3 にあった「手書きの保存・購入・年齢区分は変わらない」は、1.5 の段には無い（下の気づきの 6） |

## SUPPORT.en.md

### How do I move an event with my finger?（指で予定を動かすには？）

新しい FAQ です（「Events do not appear」の後、「Handwriting does not sync with my other device」の前）。頭の段落の 5 文（S.m.0a〜0e）と、5 つの小見出しの下の点。小見出しは英語の字のあとに R の訳を書いた。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.m.0a | From version 1.5, you can move timed events with your finger on week and day pages. | バージョン 1.5 から、週と日のページで、時刻のある予定を指で動かせます。 | なし |
| S.m.0b | Touch and hold an event with your finger (a little longer when “Use Finger” is on), and the event is picked up, with its time shown next to your finger. | 予定に指でタッチしたまま押さえる（「Use Finger」（指を使う）がオンのときは少し長く）と、予定が持ち上がり、指の横にその時刻が出ます。 | 「picked up（持ち上がる）」は、この FAQ の中で何度も出る語（下の気づきの 8） |
| S.m.0c | Then move it up or down to change the time, or sideways to change the day. | それから、時刻を変えるには上か下へ、日を変えるには横へ動かしてください。 | なし |
| S.m.0d | The time changes in 15-minute steps, and the length stays the same. | 時刻は 15 分きざみで変わり、長さは同じままです。 | なし |
| S.m.0e | When you lift your finger, the change is saved. | 指を離すと、変更が保存されます。 | 繰り返しの予定では、指を離した後に選ぶ（S.r.1b） |
| S.m.H1 | When you move an event: | 予定を動かすとき： | 小見出し |
| S.m.1 | A small movement of less than 15 minutes changes nothing. | 15 分に満たない小さな動きでは、何も変わりません。 | なし |
| S.m.2a | On pages joined sideways, you can also carry the event to the neighboring week or day. | 横につないだページでは、予定を隣の週や日へ運ぶこともできます。 | なし |
| S.m.2b | When “Join Neighboring Pages Sideways” is turned off in the App's Settings > Pages, the event stays within the current page. | App の Settings > Pages（設定 > ページ）で「Join Neighboring Pages Sideways」（隣のページと横につなぐ）がオフのときは、予定は今のページの中にとどまります。 | 週のページで横に動かすと、その週の中の日へだけ動く、日のページでは別の日へは動かない、と読める（日のページで横に動かしたときに何が起きるかは書いていない） |
| S.m.3 | Move your finger near the edge of the paper, and the paper scrolls. | 指を紙の端の近くへ動かすと、紙がスクロールします。 | なし |
| S.m.4 | On iPhone, spreading two fingers to zoom in first makes events easier to press and to move in small steps. | iPhone では、先に 2 本の指を広げて拡大しておくと、予定を押しやすく、小さなきざみで動かしやすくなります。 | なし |
| S.m.5a | After you move an event, “Event moved” and “Undo” appear at the bottom of the screen for 10 seconds. | 予定を動かした後、画面の下に「Event moved」（予定を動かしました）と「Undo」（取り消す）が 10 秒間出ます。 | なし |
| S.m.5b | Tap “Undo” to put the event back. | 予定を戻すには「Undo」をタップしてください。 | なし |
| S.m.5c | You can also put it back once with ↶ in the toolbar (on the round button when the toolbar is hidden), if you have not written anything since you moved it, within 10 minutes of moving it (after you change the page or switch to another app, ↶ may no longer put it back). | 動かしてから何も書いていなければ、動かしてから 10 分以内に、ツールバーの ↶（ツールバーを隠しているときは丸いボタンの上の ↶）で、1 回戻すこともできます（ページを変えたり、ほかのアプリに切り替えたりした後は、↶ で戻せなくなることがあります）。 | 「once」は「1 回だけ」と読んだ（「一度、いったん」とも読めるが、条件の並びから「1 回だけ」）。条件が 3 つ重なり、英語として長い |
| S.h.H | Menu and handles: | メニューとハンドル： | 小見出し |
| S.h.1 | If you touch and hold an event and lift your finger without moving it, a menu with “Open”, “Duplicate” and “Delete” appears, with round handles above and below the event. | 予定にタッチしたまま押さえ、動かさずに指を離すと、「Open」（開く）・「Duplicate」（複製）・「Delete」（削除）のメニューが、予定の上と下の丸いハンドルと一緒に出ます。 | なし |
| S.h.2a | Drag a handle to change the length in 15-minute steps (15 minutes at the shortest). | ハンドルをドラッグして、長さを 15 分きざみで変えてください（いちばん短くて 15 分）。 | なし |
| S.h.2b | After that, “Event time changed” and “Undo” appear. | その後、「Event time changed」（予定の時刻を変えました）と「Undo」が出ます。 | 長さを変えたのに「time changed（時刻を変えた）」と出る。終わりの時刻が変わるので合うが、読む人には少し意外かもしれない |
| S.h.3a | While the menu and the handles are shown, you can move the event with your finger without touching and holding it first. | メニューとハンドルが出ている間は、先にタッチしたまま押さえなくても、予定を指で動かせます。 | なし |
| S.h.3b | Tap elsewhere on the paper to close them (that tap does nothing else). | それらを閉じるには、紙のほかの所をタップしてください（そのタップは、ほかには何もしません）。 | なし |
| S.h.4 | “Open” opens the same screen as when you tap the event. | 「Open」は、予定をタップしたときと同じ画面を開きます。 | なし |
| S.h.5a | “Duplicate” makes a copy at the same time in the same calendar. | 「Duplicate」は、同じカレンダーの同じ時刻に写しを作ります。 | なし |
| S.h.5b | You can move the copy with your finger right away. | 写しは、すぐに指で動かせます。 | なし |
| S.h.5c | Tap “Undo” to delete the copy. | 写しを消すには「Undo」をタップしてください。 | なし |
| S.h.5d | A copy of one event in a repeating series is a single event that does not repeat. | 繰り返しの一続きの中の 1 つの予定の写しは、繰り返さない 1 つだけの予定です。 | なし |
| S.h.5e | Invitees are not copied. | 招待した人（invitees）は写されません。 | なし |
| S.h.5f | After you save or delete the copy on the Edit Event screen, “Undo” and ↶ no longer delete it. | 予定を編集する画面（Edit Event screen）で写しを保存するか消した後は、「Undo」と ↶ では、もう写しは消えません。 | 「delete the copy on the Edit Event screen」の後に「Undo と ↶ では消えない」は、もう消えている物について言うので少し不思議（保存した後のことが主と読める） |
| S.h.6a | “Delete” asks you first (for a repeating event, you choose “This Event Only” or “This and Future Events”). | 「Delete」は先に確かめます（繰り返しの予定では、「This Event Only」（この予定だけ）か「This and Future Events」（これと今後の予定）を選びます）。 | なし |
| S.h.6b | A deleted event cannot be brought back with “Undo”. | 消した予定は「Undo」では戻せません。 | ↶ で戻せるかは書いていない（「Undo」だけ） |
| S.c.H | When you create an event: | 予定を作るとき： | 小見出し |
| S.c.1a | When “Use Finger” is off (the starting setting on iPad), touch and hold an empty time slot on a week or day page, and a one-hour frame appears. | 「Use Finger」がオフのとき（iPad の始めの設定）、週か日のページの空いた時間帯にタッチしたまま押さえると、1 時間の枠が出ます。 | 「the starting setting」は「始めの設定（既定）」と読んだ |
| S.c.1b | Keep holding and move up or down to change the end time. | 押さえたまま、終わりの時刻を変えるには上か下へ動かしてください。 | なし |
| S.c.1c | When you lift your finger, the Add Event screen opens with that time filled in. | 指を離すと、その時刻が入った状態で、予定を足す画面（Add Event screen）が開きます。 | なし |
| S.c.1d | No event is created until you tap “Save” on that screen. | その画面で「Save」（保存）をタップするまで、予定は作られません。 | なし |
| S.c.2a | When “Use Finger” is on (the starting setting on iPhone), touching and holding an empty time slot still just writes, as before. | 「Use Finger」がオンのとき（iPhone の始めの設定）は、空いた時間帯にタッチしたまま押さえても、今までどおり、今も書くだけです。 | なし |
| S.c.2b | If you lift your finger after the hold without moving it, a small “Create Event Here” button appears. | 押さえた後に動かさずに指を離すと、小さな「Create Event Here」（ここに予定を作る）のボタンが出ます。 | なし |
| S.c.2c | Tap it, and the dot you wrote is erased and the Add Event screen opens. | それをタップすると、書いた点が消され、予定を足す画面が開きます。 | 「the dot you wrote」は、長押しの間に指が書いた点と読める |
| S.c.2d | If you do not tap it, the dot stays. | タップしなければ、点は残ります。 | なし |
| S.r.H | Repeating events and events that cannot be moved: | 繰り返しの予定と、動かせない予定： | 小見出し |
| S.r.1a | A repeating event is moved for “This Event Only”. | 繰り返しの予定は、「This Event Only」（この予定だけ）として動きます。 | 店の新機能の文（W4）と同じ言い方（「moved for」は少し不思議な英語。store-1_5.md の気づきの 14） |
| S.r.1b | When you lift your finger, “This Is a Repeating Event” appears; tap “This Event Only” (tap “Cancel” to put the event back). | 指を離すと、「This Is a Repeating Event」（これは繰り返しの予定です）が出ます；「This Event Only」をタップしてください（予定を戻すには「Cancel」（キャンセル）をタップ）。 | 選べるのは「This Event Only」と「Cancel」だけと読める |
| S.r.1c | The same goes for changes made with the handles or with the VoiceOver actions. | ハンドルや VoiceOver のアクションでした変更も同じです。 | なし |
| S.r.1d | To change “This and Future Events” together, use the Edit Event screen. | 「This and Future Events」（これと今後の予定）をまとめて変えるには、予定を編集する画面を使ってください。 | なし |
| S.r.2a | Events in calendars you subscribe to or in the Birthdays calendar, and events you were invited to, are not picked up, and “This event cannot be changed” appears. | 購読しているカレンダーや誕生日のカレンダーの予定と、招待された予定は、持ち上がらず、「This event cannot be changed」（この予定は変えられません）が出ます。 | 招待された予定は「変えられない」。店の新機能の文（W4）の「編集の画面で変えて」と合うかは store-1_5.md の気づきの 1 |
| S.r.2b | Their menu has only “Open”. | それらのメニューには「Open」だけがあります。 | なし |
| S.r.3a | Events that span more than one day, and events whose start and end are at the same time, cannot be moved with your finger. | 2 日以上にまたがる予定と、始まりと終わりが同じ時刻の予定は、指では動かせません。 | なし |
| S.r.3b | “Change this event on the Edit Event screen” appears (“Open”, “Duplicate” and “Delete” in the menu still work). | 「Change this event on the Edit Event screen」（この予定は予定を編集する画面で変えてください）が出ます（メニューの「Open」・「Duplicate」・「Delete」は今も使えます）。 | なし |
| S.r.4a | Events with invitees (events you sent invitations for) cannot be moved with your finger either, because changing the time can send a notice of the change to the invitees. | 招待した人のいる予定（あなたが招待を送った予定）も、時刻を変えると招待した人に変更の知らせが送られることがあるので、指では動かせません。 | なし |
| S.r.4b | “Change this event on the Edit Event screen” appears, and the menu has “Open” and “Duplicate”. | 「Change this event on the Edit Event screen」が出て、メニューには「Open」と「Duplicate」があります。 | 「Delete」が無い理由は書いていない |
| S.r.5a | Events on month and year pages, and events in the all-day area at the top of week and day pages, cannot be moved with your finger. | 月と年のページの予定と、週と日のページの上の終日の欄の予定は、指では動かせません。 | なし |
| S.r.5b | Touch and hold them to show the menu. | メニューを出すには、それらにタッチしたまま押さえてください。 | なし |
| S.r.6 | In View Only, events cannot be moved (“Open” still works). | View Only（見るだけ）では、予定は動かせません（「Open」は今も使えます）。 | 審査メモ（RN15.3a）では「動かすと購入の画面が出る」 |
| S.p.H | Apple Pencil, palm and more: | Apple Pencil・手のひら・その他： | 小見出し |
| S.p.1a | Apple Pencil is still only for writing. | Apple Pencil は、今も書くためだけのものです。 | 既知の制限の S.l.c と少しぶつかる（下の気づきの 2） |
| S.p.1b | Pressing an event with Apple Pencil does not move it. | Apple Pencil で予定を押しても、予定は動きません。 | なし |
| S.p.2a | While you are writing with Apple Pencil, and for a short time after, the App is designed so that an event is not picked up even if your palm touches it. | Apple Pencil で書いている間と、その後の短い間は、手のひらが予定に触れても予定が持ち上がらないように、App が設計されています。 | 「a short time」の長さは書いていない（審査メモは 1.5 秒） |
| S.p.2b | It is also designed not to pick up an event with a large touch, such as a palm, or while another finger is touching the paper. | また、手のひらのような大きな触れ方のときや、ほかの指が紙に触れている間は、予定を持ち上げないようにも設計されています。 | なし |
| S.p.3 | When you move an event, handwriting written over it stays at the original time. | 予定を動かすとき、その上に書いた手書きは、元の時刻に残ります。 | なし |
| S.p.4a | When “Use Finger” is on, if you rest your finger on an event without moving it, the dot it started to write disappears and the event is picked up. | 「Use Finger」がオンのとき、予定の上に指を動かさずに置いておくと、指が書き始めた点が消え、予定が持ち上がります。 | 「it started to write」の it は指 |
| S.p.4b | To write over an event with your finger, start writing without pausing. | 指で予定の上に書くには、止まらずに書き始めてください。 | なし |
| S.p.4c | When “Use Finger” is on and the eraser is chosen, your finger erases first, and events are not picked up. | 「Use Finger」がオンで消しゴムを選んでいるときは、指はまず消し、予定は持ち上がりません。 | 「erases first」は「消すことが先（優先）」と読んだ |
| S.p.5a | With VoiceOver, the events on the paper are read out (for example, “10:00 to 11:00, Meeting”). | VoiceOver では、紙の上の予定が読み上げられます（たとえば「10:00 から 11:00、Meeting（会議）」）。 | なし |
| S.p.5b | For events on week and day pages that you can move with your finger, you can choose “Open”, “Move 15 Minutes Earlier”, “Move 15 Minutes Later”, “Move to Previous Day”, “Move to Next Day” and “Delete” from the VoiceOver actions (swipe up or down to choose one). | 週と日のページの、指で動かせる予定では、VoiceOver のアクションから「Open」・「Move 15 Minutes Earlier」（15 分早める）・「Move 15 Minutes Later」（15 分遅らせる）・「Move to Previous Day」（前の日へ動かす）・「Move to Next Day」（次の日へ動かす）・「Delete」を選べます（上か下へスワイプして 1 つを選ぶ）。 | 店の新機能の文（W7）は「時刻を変えられる」だけで、日を変える・消すことは書いていない（省いていると読める） |
| S.p.5c | “Delete” asks you first. | 「Delete」は先に確かめます。 | なし |
| S.p.6 | You cannot move events with a mouse or trackpad (connected to an iPad). | （iPad につないだ）マウスやトラックパッドでは、予定を動かせません。 | なし |
| S.p.7a | On iPhone, the device vibrates slightly, for example when an event is picked up. | iPhone では、たとえば予定が持ち上がったときに、端末が少し震えます。 | なし |
| S.p.7b | iPad does not vibrate (it has no part that vibrates). | iPad は震えません（震える部品がありません）。 | なし |
| S.p.8a | Changes to events are saved in the Calendar app on your device. | 予定の変更は、端末のカレンダーのアプリに保存されます。 | なし |
| S.p.8b | They also reach your other devices and Google Calendar, and, for a shared calendar, the devices of the people you share it with (they may get a notification). | 変更は、ほかの端末と Google カレンダーにも届き、共有のカレンダーなら、共有している相手の端末にも届きます（相手に通知が届くことがあります）。 | 店の新機能の文（W8）には、共有の相手に通知が届くことは無い |
| S.p.9 | Whether you are moving an event or tapping “Undo”, if the event has already been changed elsewhere (in Google Calendar or on another device), nothing is changed, so that the other change is not overwritten (“The event had been changed elsewhere, so nothing was changed” appears). | 予定を動かしているときでも、「Undo」をタップしているときでも、その予定がすでにほかの所で（Google カレンダーやほかの端末で）変えられていたら、ほかの変更を上書きしないように、何も変えません（「The event had been changed elsewhere, so nothing was changed」（予定がほかの所で変えられていたので、何も変えませんでした）が出ます）。 | なし |

### What if my iPad and iPhone have different versions?（iPad と iPhone の版が違うときは？）の足した 1 段落

1.4.4 の段落の後に足した 1 段落（ほかの段落は前の字のまま）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.v.3 | An event moved with your finger in version 1.5 is saved in the Calendar app on your device, so a device with an earlier version also shows it at its new time (handwriting does not change). | バージョン 1.5 で指で動かした予定は、端末のカレンダーのアプリに保存されるので、前のバージョンの端末でも、新しい時刻に出ます（手書きは変わりません）。 | 「handwriting does not change」は、どちらの端末でも、手書きは元の時刻のまま、と読める |

### Known limitations（既知の制限）の足した行「Moving events with your finger」（指で予定を動かす）

「Calendar permission」の行と「iCloud needed」の行の間に足した 1 行（8 文）。ほかの行は前の字のまま（「Handwriting across cells」の行も替わっていない。差分で確かめた）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.l.a | From version 1.5, you can move timed events on week and day pages with your finger. | バージョン 1.5 から、週と日のページの時刻のある予定を、指で動かせます。 | なし |
| S.l.b | Events on month and year pages, and events in the all-day area at the top of week and day pages, cannot be moved with your finger (touching and holding them only shows a menu). | 月と年のページの予定と、週と日のページの上の終日の欄の予定は、指では動かせません（タッチしたまま押さえても、メニューが出るだけです）。 | なし |
| S.l.c | The menu in the all-day area also opens when you touch and hold with Apple Pencil. | 終日の欄のメニューは、Apple Pencil でタッチしたまま押さえても開きます。 | FAQ の「Apple Pencil は今も書くためだけ」（S.p.1a）、審査メモの「Apple Pencil still only writes」（RN15.2a）、店の新機能の文（W5）の「今までどおり書くため」と少しぶつかる（下の気づきの 2） |
| S.l.d | When you move an event, handwriting written over it stays at the original time. | 予定を動かすとき、その上に書いた手書きは、元の時刻に残ります。 | S.p.3 と 1 字も同じ |
| S.l.e | Events cannot be moved with a mouse or trackpad. | マウスやトラックパッドでは、予定を動かせません。 | なし |
| S.l.f | Events you were invited to and events with invitees cannot be moved with your finger. | 招待された予定と、招待した人のいる予定は、指では動かせません。 | なし |
| S.l.g | If only your palm rests on an event first and stays still, the event may, in rare cases, be picked up. | 手のひらだけが先に予定の上に置かれて、じっとしていると、まれに、予定が持ち上がることがあります。 | 店の新機能の文の「動かないように設計されている」の「設計されている」の裏の話と読める |
| S.l.h | If it is picked up and moved, put it back with “Undo” or ↶. | 持ち上がって動いてしまったら、「Undo」か ↶ で戻してください。 | なし |

## R の気づき（リードへ。直していない）

1. **招待された予定**: SUPPORT.en は、招待された予定は持ち上がらず「This event cannot be changed」と出て、メニューは「Open」だけ（S.r.2a・2b）。店の新機能の文（11 のロケールとも W4）は、招待された予定も「編集の画面で変えて」とまとめて案内している。詳しくは [store-1_5.md](store-1_5.md) の気づきの 1。既知の制限の行（S.l.f）は「指では動かせない」だけで、ぶつからない。
2. **Apple Pencil は「書くだけ」か**: FAQ（S.p.1a「今も書くためだけ」）、審査メモ（RN15.2a「still only writes」）、店の新機能の文（W5「今までどおり書くため」）は、Apple Pencil は書くだけと読める。けれども既知の制限の行（S.l.c）は「終日の欄のメニューは、Apple Pencil で長押ししても開く」。月と年のページのメニューを Apple Pencil で開けるかは書いていない。どちらが中身どおりかを照らし、FAQ と審査メモの言い切りを弱めるか、S.l.c をそのままにするかを判定で見てほしい（審査の人が Pencil で終日の欄を長押ししてメニューが出ると、「only writes」と違って見えるかもしれない）。
3. **メニューが出るとき**: 審査メモ（RN15.1d）は「動かさずに押さえていると（Holding without moving）メニューとハンドルが出る」で、押さえている間に出るとも読める。SUPPORT.en（S.h.1）と店の新機能の文（W2）は「動かさずに指を離すと出る」。審査の人の確かめ方に効くので、どちらかにそろえるかを見てほしい。
4. **審査メモの「within the full access already requested」（RN15.2c）**: 短く、何のフルアクセスか（カレンダー）と、新しい許可を求めないことが字に出ていない。審査の人がこの文をどう読むかを、判定で見てほしい（R の読みは「カレンダーのフルアクセスの許可の範囲で、新しい許可は求めない」）。
5. **View Only**: 審査メモ（RN15.3a）は「View Only では、動かすと購入の画面が出る」、SUPPORT.en（S.r.6）は「View Only では予定は動かせない（Open は使える）」。矛盾ではないが、SUPPORT.en には購入の画面のことが無い。
6. **審査メモの「変わらないもの」**: 1.4.4 の段の項 3（データ・手書きの保存・購入・年齢区分は変わらない）が、1.5 の段では「App Privacy は Data Not Collected のまま」だけになった（RN15.3b）。バイトを詰めるために外したのかもしれない。年齢区分と購入が変わらないことを審査の人に言わなくてよいかは、リードが契約 §7.5 と照らしてほしい。
7. **審査メモのバイト数**: 全体で 3,970 バイト（3,724 字）。2865745 より 204 バイト増えた。上限（R は README を見ていない）に近いと読めるので、リードが機械で照らしてほしい。
8. **「picked up（持ち上がる）」の語**: SUPPORT.en の新しい FAQ と既知の制限の行で 9 回出る新しい語（S.m.0b・S.r.2a・S.p.2a・2b・4a・4c・7a・S.l.g・S.l.h。2865745 の SUPPORT.en には 0 回。機械で数えた）。店の文は「move（動かす）」だけを使う。アプリの 18 のキーのメッセージ（VoiceOver の読み上げなど）でこの語を使うなら、そろっているかを後で見てほしい。
9. **読みにくい所（英語）**: S.h.5f「編集の画面で写しを保存するか消した後は、Undo と ↶ ではもう消えない」は、消した後の写しについて言うのが少し不思議。S.h.2b は長さを変えたのに「Event time changed（時刻を変えた）」と出る（終わりの時刻が変わるので合うが、少し意外）。S.r.1a「is moved for “This Event Only”」の「for」は少し不思議な英語（[store-1_5.md](store-1_5.md) の気づきの 14）。S.m.5c は条件が 3 つ重なって長い。
10. **書いていない所**: S.h.6b は「消した予定は Undo では戻せない」だけで、↶ で戻せるかは書いていない。S.m.2b は横つなぎがオフのとき「今のページの中にとどまる」で、日のページで横に動かしたときに何が起きるかは書いていない。審査メモ（RN15.1c）の「指が離れたときに 1 回保存」は、繰り返しの予定で「This Event Only」を選ぶまで保存されない（S.r.1b）ことと少し違って読める。
11. **News**: SUPPORT.en の News の節に、この差分で足した行は無い（R は News の節を開いていない）。1.5 の News を出すときに足す決まりかどうかは、リードが見てほしい。

## 2 回目（判定の後に替えた文。直しの役が訳し戻した弱い形、2026-12-02）

**この節は、元を見ない逆翻訳として 1 回目の R より弱い物です。** 書いたのは、判定の後に字を直した Claude（直しの役）で、直す前に日本語の元（`docs/SUPPORT.md`・審査メモの日本語の要約）・契約・GLOSSARY・1 回目の逆翻訳・判定の指摘を読み、替えた訳も自分で書いています。訳し戻すときは、替えた後の字だけを見て 1 語ずつ書きましたが、元の意味を知っているので、意味の誤りを見つける力は弱い物です（REVIEW 21 の 2 回目と同じ形。この作業の場には別の Claude を立てる道具がありませんでした）。「訳」の列は、替えた後のファイルから機械で写しました（替えた文だけ。ほかの文は 1 回目の表のまま）。

| id | 訳（替えた後の字） | 逆翻訳（2 回目） | 注 |
| --- | --- | --- | --- |
| RN15.1d | Lifting without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. | 動かさずに（指を）離すと、Open（開く）・Duplicate（複製）・Delete（削除）（Delete は先に確かめます）と、長さのためのハンドルが出ます。 | 1 回目の「Holding（押さえていると）」が「Lifting（離すと）」になり、押さえている間に出るとは読めなくなった。何を離すかは書いていないが、前の文の「when the finger lifts」から指と読める |
| RN15.2a | 2. Apple Pencil never moves events; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. | 2. Apple Pencil で予定が動くことはありません；アプリは、Pencil が書いている間とその後 1.5 秒は、手のひらを無視するように設計されています。 | 1 回目の「still only writes（今も書くだけ）」が無くなり、終日の欄のメニューが Apple Pencil の長押しでも開くこと（S.l.c）とぶつからなくなった |
| RN15.2c | Events change only after the user's own touch, within the full calendar access already requested. | 予定は、使う人自身のタッチの後にだけ、すでに求めているカレンダーのフルアクセスの範囲の中で変わります。 | 何のフルアクセスか（カレンダー）が字に出た |
| S.h.5b | A copy of a timed event can be moved with your finger right away. | 時刻のある予定の写しは、すぐに指で動かせます。 | 1 回目の「写しは、すぐに指で動かせます」に「時刻のある予定の」が付いた（終日の予定の写しは動かせない） |
| S.r.1a | For a repeating event, only that occurrence is moved (“This Event Only”). | 繰り返しの予定では、その回だけが動きます（「This Event Only」（この予定だけ））。 | 新機能の文の en-US の 4 つ目の点の 2 文目と同じ字（機械で照らした） |
| S.p.1a | Apple Pencil is still for writing, as before. | Apple Pencil は、今までどおり、今も書くためのものです。 | 1 回目の「書くためだけ（only）」が無くなり、新機能の文の en-US の 5 つ目の点の 1 文目と同じ字になった（機械で照らした） |

## 第 2 回（12/2、別の役）

R2（新しく入った別の役。日本語の元・SUPPORT.md・PROPOSALS・契約・REVIEW.md・書き手の報告は見ていない）が、`git diff d58da73 HEAD`（`docs/SUPPORT.en.md`）と Web の `git diff caf1695 HEAD`（`app/en/support.html`）で替わった英語の文だけを読んで、字どおりに日本語へ戻しました。

- 替わった英語は 2 か所: 「How do I move an event with my finger?」の「When you move an event:」の 1 行目（S.m.1）と、メニューの段の「“Delete”」の行の 2 文目（S.h.6b）。同じ行の 1 文目（S.h.6a）は替わっていない。
- Web の `app/en/support.html` の 2 行は、`SUPPORT.en.md` の 2 行と字が同じ（R2 が文字列で照らした）。逆翻訳も同じなので行は分けない。
- 審査メモ（`review-note.txt`）の差分は 1 行だけで、英語の行ではなかった。英語の「What is new in 1.5」は替わっていないので行はない。R2 はその差分を開いたときに日本語の 1 行を目にした（下の 2 行とは別の話。逆翻訳には使っていない）。審査メモは今 3,992 バイト（上限 4,000）。

| id | ロケール | 訳（R2 が読んだ字） | 元を見ない逆翻訳（R2） | R2 の注 |
| --- | --- | --- | --- | --- |
| S.m.1 | en（SUPPORT.en.md・Web en） | A slight movement of your finger changes nothing (the move snaps to the nearest 15 minutes). | 指をわずかに動かしただけでは何も変わりません（動きはいちばん近い 15 分に吸い付きます）。 | 気づきの 1・2。 |
| S.h.6b | en（SUPPORT.en.md・Web en） | A deleted event cannot be brought back with “Undo” or ↶. | 削除した予定は、「Undo」でも ↶ でも戻せません。 | 「cannot … A or B」で「どちらでも戻せない」と一つにしか読めない。第 1 回の気づきの 10（↶ のことが書いていない）は埋まった。 |

### R2 の気づき（第 2 回。リードへ。直していない）

1. **S.m.1 の「the nearest 15 minutes」の読み方**: R2 は最初「時計の 15 分の目盛り（:00・:15・:30・:45）のうち、いちばん近いもの」と読んだ。その読みだと、10:05 のように半端な時刻の予定は、指が少し動いただけで 10:00 にそろってしまい、「何も変わらない」と合わない。同じ段の「The time changes in 15-minute steps」と合わせて「元の時刻から 15 分ずつ」と読むこともできる。どちらの動きかをアプリと照らして、必要なら「the nearest 15-minute step」などで一つに決めるかはリードの判断。
2. **S.m.1 のしきい値が替わった**: 前の字は「15 分より小さい動きでは何も変わらない」、新しい字は「いちばん近い 15 分にそろう」なので、読み手は「半分の 7 分半より小さい動きなら戻る、それを超えると次の 15 分へ進む」と受け取る。新しい字がアプリの動きに合っているかの確かめは R2 にはできない。
3. 「slight」は量を言わないので、どれくらいまでが「わずか」かは括弧の中から読み取ることになる。英語として不自然ではない。
4. S.h.6b の「“Undo”」（下に出る知らせの中のボタン）と「↶」（道具の列のボタン）の使い分けは、S.h.5f・S.l.h と同じでそろっている。

## 第 3 回（12/2、元を見ない役）

R3（この回の元を見ない逆翻訳の役の Claude。第 1 回の R・第 2 回の R2 とは別の役。日本語の元・`docs/SUPPORT.md`・GLOSSARY・PROPOSALS・契約・`docs/R1_5.md`・REVIEW.md・直しの役と訳した役の報告・git の件名と本文は見ていない）が、枝 `r15-w-x` の 8aead49 の `docs/SUPPORT.en.md` の 78 行目（S.m.1）の英語だけを訳し戻しました（2026-12-02 10:3x〜 JST）。母語の人の確認ではありません。

- R3 は S.m.1 を探すときに、`SUPPORT.en.md` の「slight」「finger」を含む行（指で予定を動かす FAQ の多くの行）を目にした。S.m.1 の前の 74 行目（「The time changes in 15-minute steps, and the length stays the same.」など）も読んでいる。
- **逆翻訳を書いた後で**、このファイルの頭の 3 つの追記と、最後の 2 節（「2 回目」と「第 2 回」）を、この節の形を見るために読んだ。第 2 回の R2 の逆翻訳と気づき（前の字の S.m.1）は、そこで初めて見た。下の逆翻訳の列は、それを読む前に書き置いた字のまま 1 字も変えていない。気づきの 1・2 は、R2 の気づきを読んだ後に書いた。
- この節を書いた R3 は、同じ時にアプリの 18 キーの逆翻訳（[app-1_5.md](app-1_5.md) の節 3）も書いた。
- Web の `app/en/support.html` は、この枝に無いので照らしていない。

| id | ロケール | 訳（R3 が読んだ字） | 元を見ない逆翻訳（R3） | R3 の注 |
| --- | --- | --- | --- | --- |
| S.m.1 | en（SUPPORT.en.md の 78 行目） | A slight movement of your finger changes nothing (the distance you move it is rounded to the nearest 15-minute step). | 指のわずかな動きは、何も変えません（指を動かした距離は、いちばん近い 15 分の刻みに丸められます）。 | 「it」は直前の「your finger」と読んだ（74 行目の「move it up or down」の「it」は予定なので、予定と読む余地もあるが、どちらでも「動かした距離」で意味は同じ）。「step」は「刻み（段）」。気づきの 1〜3。 |

### R3 の気づき（第 3 回。リードへ。直していない）

1. **丸めるのは距離**: 新しい括弧は「動かした距離」を「いちばん近い 15 分の刻み」に丸めると言っているので、元の時刻から 15 分ずつ数える読みになる。時計の目盛り（:00・:15・:30・:45）にそろえる読みは、この字からは出てこない（第 2 回の R2 の気づきの 1 の読み分かれは、この字では起きにくい）。
2. **しきい値**: 「いちばん近い刻みに丸める」ので、読み手は「刻みの半分（7 分半ぶん）より小さい動きなら元のまま、半分を超えると次の 15 分へ進む」と受け取る。「slight（わずか）」は量を言わないが、括弧の中から「刻みの半分より小さい」と読める。この読みがアプリの動きと合っているかの確かめは、R3 にはできない。
3. 「distance（距離）」と「15-minute step（15 分の刻み）」は、紙の上の長さと時間をつないでいる。距離が時間に置き換わることは、同じ段の 74 行目（上下に動かすと時刻が変わる・15 分ずつ）から読めるので、英語として不自然ではない。

## 22 の判定の後（12/2、S.p.9 の引用をアプリの字に合わせた。直しの役）

判定 J1・J2（[REVIEW.md](../REVIEW.md) の 22 の J1-1・J2-1、重さ x）で、直しの役（REVIEW 22 を書いた Claude。日本語の元・判定の報告・この表の前の行を読んでいる）が、`docs/SUPPORT.en.md` の 117 行目（S.p.9）の引用符の中だけを、アプリの今の字（`toast.event.changedElsewhere` の en。8aead49 で X が替えた字）に替えました。行のほかの字は 1 字も替えていません（機械で照らした）。

- **逆翻訳の出どころ**: 引用符の中の字は、アプリのキーの en と 1 字も同じで、その元を見ない逆翻訳は [app-1_5.md](app-1_5.md) の 3.8 の en の行（R3、f918b63）にあります。行のほかの字の逆翻訳は、この表の第 1 回の R の S.p.9 の行のままです。下の行は、その 2 つを直しの役が機械で組み合わせた物です。**2 つとも元を見ない逆翻訳ですが、組み合わせたのは日本語の元を読んだ直しの役なので、行の全体としては又聞きの形です**（新しい字の 1 行を別の役に渡すときは、id S.p.9 と 117 行目の字だけで足ります）。
- Web の `app/en/support.html` の 138 行目（Web の枝 `r15-legal` の c776f8f）にも前の字が残っています。この枝に無く、直しの役は .html を書かないので、同じ字にするのはリードの段です（REVIEW 22 の「リードが決める物」）。

| id | 訳（新しい字） | 逆翻訳（組み合わせ。上の断りのとおり又聞きの形） | 注 |
| --- | --- | --- | --- |
| S.p.9 | Whether you are moving an event or tapping “Undo”, if the event has already been changed elsewhere (in Google Calendar or on another device), nothing is changed, so that the other change is not overwritten (“The event was updated elsewhere, so nothing was changed” appears). | 予定を動かしているときでも、「Undo」をタップしているときでも、その予定がすでにほかの所で（Google カレンダーやほかの端末で）変えられていたら、ほかの変更を上書きしないように、何も変えません（「The event was updated elsewhere, so nothing was changed」（予定はほかの所で更新されたので、何も変更されなかった）が出ます）。 | 替えたのは引用符の中だけ（前の字 “The event had been changed elsewhere, so nothing was changed”）。引用符の中の逆翻訳は app-1_5.md の 3.8 の en の行の R3 の字、ほかは第 1 回の R の字 |
