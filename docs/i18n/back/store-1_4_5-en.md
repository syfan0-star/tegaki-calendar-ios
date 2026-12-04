# ストア 1.4.5 の逆翻訳（en：新機能の文・審査メモの 1.4.5 の段・SUPPORT.en.md の新しい文と替わった文）

D2 の R（元を見ない逆翻訳の役の Claude）が、日本語の元を見ずに訳し戻した表です（2026-12-03 14:54〜 JST に書いた）。R は逆翻訳を書き終えるまで、日本語の元を一度も開いていません。元との照らし合わせ（○・△・×）は、このファイルを書き終えて commit の前に、同じ R が [REVIEW.md](../REVIEW.md) の 24 で行いました（このファイルの表と気づきは、元を開く前に書いたまま。元を開いた後には 1 字も替えていない）。母語の人の確認ではありません。10 の訳の新機能の文は [store-1_4_5.md](store-1_4_5.md) です。

- **R が読んだもの**（逆翻訳を書く前。どれも枝 `r145-w-text` の aa0f10a）: `docs/store/en-US/whatsnew.txt` を丸ごと。`docs/store/review-note.txt` の b82a01e（1.4.4 の公開の commit）からの差分（ひらがな・カタカナ・漢字を含む行は機械で伏せて読んだ。伏せた行は 3。最後の日本語の要約の行の替わった所。英語で替わったのは「What is new in 1.4.5」の段だけ）。`docs/SUPPORT.en.md` の b82a01e からの差分（日本語の字を含む行は機械で伏せて読んだ。伏せた行は 0）と、見出しの一覧と、替わった所のまわりの英語の段落（「Events do not appear」「Handwriting does not sync with my other device」の全部、「How much can I write on one page?」「What if my iPad and iPhone have different versions?」の全部、既知の制限の表の頭の 2 行）。替わった段落は前の英語と文ごとに照らし、新しい文と替わった文だけを訳し戻した（同じ字の文は訳していない）。
- **読んでいないもの**（逆翻訳を書き終えるまで）: 日本語の元（`docs/store/source-ja`・`docs/store/ja`、`docs/SUPPORT.md`、審査メモの日本語の要約）、契約 `docs/R1_4_5_CONTRACT.md`（どの節も開いていない）、`docs/i18n/GLOSSARY.md`、`docs/store/PROPOSALS_1_4_5.md`、この枝の `docs/store/README.md` と `docs/store/locales.json`、記録 `docs/R1_4_5.md`、`docs/i18n/REVIEW.md`、アプリの字（`tools/l10n`・`Localizable.xcstrings`。日本語も en の訳も）、W・A・X の報告。
- **先に目に入ったもの**: [store-1_4_5.md](store-1_4_5.md) の頭の 1〜5 と同じです。とくに、指示の文の「☁ のタップ：A＝すぐ同期（既定）、B＝前のように設定を開く」と、`git log` の件名の「開いている間は 30 秒〜1 分ごとに取りに行く」「雲のボタンですぐ同期」「1.4.4 以前でのすること」「書いた端末についての新しい 5」「雲のボタンと今すぐ同期は iOS に予定も頼む」「版の FAQ に 1 文」、D1 の件名の「☁ のタップで「同期済み」が出て設定は開かない」。英語の字からも同じに読めるので、表は字だけから訳し戻しましたが、これらにあたる所は、元を見ない逆翻訳として少し弱い物です。とくに RN145.4a の「Synced」は、アプリの日本語の字「同期済み」を先に見ていたので、（）の訳がそれに寄っています。
- アプリの語（引用符つきの名前と、設定の道の名前）は、英語の字のあとに R の訳を（）で添えました。アプリの字を見ていないので、（）の中はアプリの ja の字と違ってかまいません。
- 文は 1 つずつ訳し戻し、文の数と順を英語と同じにしました。handwriting は「手書き」、sync は「同期」、cloud button / cloud icon は「雲のボタン／雲のアイコン」、gear は「歯車」、Home Screen は「ホーム画面」、App Switcher は「App スイッチャー（アプリの切り替えの画面）」、Low Power Mode は「低電力モード」、Low Data Mode は「省データモード」、event は「予定」と訳し戻しました。
- en-GB・en-AU・en-CA の店の文は en-US と同じ字と R は聞いている（前の README の決まり。この枝の locales.json は見ていない）。

## 新機能の文（`docs/store/en-US/whatsnew.txt`）

1.4.4 の 3 つの点（月と年で手書きで行が伸びない・予定では今も伸びる・iPad と iPhone の両方を）のうち、3 つ目の点の 1 文目のほかは全部替わり、3 つの点のまま。訳の 1 行は 1.4.4（b82a01e）と 1 字も同じ（機械で照らした。字の数は訳の 1 行も入れて 1,062）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| 1.4.5.W1.en-US | • Handwriting now syncs faster. Even if you go back to the Home Screen right after writing, the app keeps sending your handwriting for as long as iOS or iPadOS allows. While the app is open, it also checks from time to time for handwriting written on your other devices (less often in Low Power Mode or Low Data Mode), and whatever could not sync because the connection was lost syncs as soon as you are connected again. | ・手書きが、今は前より速く同期します。書いた直後にホーム画面に戻っても、iOS か iPadOS が許す限り、アプリはあなたの手書きを送り続けます。アプリが開いている間は、ほかの端末で書かれた手書きがないかも、ときどき確かめ（低電力モードか省データモードでは、前より少ない回数で）、接続が切れたために同期できなかったものは、また接続されるとすぐに同期します。 | 「from time to time（ときどき）」の間隔は書いていない（SUPPORT.en は「30 秒〜1 分ごと」、審査メモは「30 秒（携帯の回線では 60 秒）ごと」）。3 文目の後ろ半分が「開いている間」に掛かるかは、字からは決めにくい（store-1_4_5.md の気づきの 2）。Mac と端末が熱いとき（審査メモの RN145.2）のことは書いていない |
| 1.4.5.W2.en-US | • When you sync with iCloud, tapping the cloud button at the top of the screen now syncs right away (it used to open Settings; Settings now opens from the gear button). The cloud button and “Sync Now” in the “Sync” section of Settings also reload the events from your calendars. | ・iCloud で同期しているときは、画面の上の雲のボタンをタップすると、今はすぐに同期します（前は設定が開きました。設定は今は歯車のボタンから開きます）。雲のボタンと、設定の「Sync」（同期）の欄の「Sync Now」（今すぐ同期）も、あなたのカレンダーから予定を読み込み直します。 | 「Settings」は iOS の設定の App と同じ字（store-1_4_5.md の気づきの 1）。2 文目に iCloud の条件は繰り返されていない（同じく気づきの 4）。「reload」が、端末の中のカレンダーを読み直すことか、Google などから取ってくることかは書いていない（SUPPORT.en の S.l.sync は「iOS に取ってくるよう頼む。取ってくるかは iOS が決める」） |
| 1.4.5.W3.en-US ＊ | • Please update both your iPad and your iPhone to this version. On devices with an older version, if you close the app right after writing, your handwriting may not be sent until the app is opened again on that device (what you wrote is not lost). | ・iPad と iPhone の両方を、この版に更新してください。古い版の端末では、書いた直後にアプリを閉じると、その端末でアプリがまた開かれるまで、手書きが送られないことがあります（書いたものは失われません）。 | 1 文目は 1.4.4 の最後の点の 1 文目と 1 字も同じ（＊ は store-1_4_5.md と同じわけ）。「古い版」がどの版までか（SUPPORT.en では 1.4.4 以前）は書いていない。「close（閉じる）」が何をすることか（ホーム画面に戻る・App スイッチャーで上へはらう）は書いていない |
| 1.4.5.AI.en-US | Translations were made with AI and have not yet been reviewed by native speakers. Please tell us about mistakes. | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | 1.4.4（b82a01e）と 1 字も同じ。参考 |

## 審査メモ（`review-note.txt` の「What is new in 1.4.5」）

見出し「What is new in 1.4.5」は「1.4.5 の新しいこと」。1.4.4 の 3 つの項は全部外れ、5 つの項になった。文ごとに分けました（a・b…は R が付けた印で、ファイルには無い）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| RN145.1a | 1. Handwriting is now sent as soon as the app leaves the screen (Home, another app or the app switcher). | 1. 手書きは今、アプリが画面からいなくなるとすぐに送られます（ホーム、ほかのアプリ、または App スイッチャー）。 | 「leaves the screen」は、前に出ていなくなること（バックグラウンドへ行くこと）と読んだ |
| RN145.1b | While it finishes, the app asks iOS for a short background time with UIApplication.beginBackgroundTask and ends it when the upload is done or the time runs out. | それ（送ること）が終わるまでの間、アプリは UIApplication.beginBackgroundTask で iOS に短いバックグラウンドの時間を求め、送り終えたとき、または時間が尽きたときに、それ（その時間）を終えます。 | 「it」が 1 文の中で 2 回出て、1 つ目は送ること、2 つ目はバックグラウンドの時間と読んだ。iPadOS の名前は無い（審査の人には iOS で足りると読める） |
| RN145.1c | No new background modes are added. | 新しいバックグラウンドモードは足していません。 | Info.plist の UIBackgroundModes のことと読める |
| RN145.2 | 2. While open, it checks iCloud for changes every 30 s (60 s on cellular or a hotspot), except in Low Power or Low Data Mode, when the device is hot and on a Mac, and syncs a few seconds after it becomes active and when the network returns after a failed sync. | 2. 開いている間は、iCloud に変わりがないかを 30 秒ごとに確かめ（携帯の回線かテザリング（hotspot）では 60 秒ごと）、ただし、低電力モードか省データモードのとき、端末が熱いとき、Mac の上では除き、また、アクティブになって数秒後と、同期に失敗した後にネットワークが戻ったときに同期します。 | 主語の「it」はアプリ。「except」の後の 3 つ（2 つのモード・熱いとき・Mac）は、30 秒ごとの確かめだけに掛かり、「数秒後の同期」「ネットワークが戻ったときの同期」には掛からないと読んだ。新機能の文の「回数が減る」、SUPPORT.en の「30 秒〜1 分ごとには確かめない」と、言い方が 3 つとも違う（store-1_4_5.md の気づきの 3）。「端末が熱いとき」は SUPPORT.en にも新機能の文にも無い |
| RN145.3a | 3. Tapping the cloud icon at the top now syncs at once (it used to open Settings; Settings is the gear next to it). | 3. 上の雲のアイコンをタップすると、今はすぐに同期します（前は設定を開きました。設定はその隣の歯車です）。 | この項には「iCloud にサインインしているとき」の条件は無い（4b に「iCloud が無いと前のように設定を開く」とある） |
| RN145.3b | The cloud icon and Settings > Sync > Sync Now also ask iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary). | 雲のアイコンと、Settings > Sync > Sync Now（設定 > 同期 > 今すぐ同期）も、カレンダーを新しくするよう iOS に頼みます（EKEventStore.refreshSourcesIfNecessary）。 | 新機能の文の「reload」より、SUPPORT.en の S.l.sync に近い言い方（頼む） |
| RN145.4a | 4. To check (signed in to iCloud): tap the cloud icon at the top; a "Synced" or "Syncing…" message appears and Settings does not open. | 4. 確かめ方（iCloud にサインインした状態で）: 上の雲のアイコンをタップしてください。「Synced」（同期済み）か「Syncing…」（同期中…）の知らせが出て、設定は開きません。 | 「Synced」の（）の訳は、先に見たアプリの日本語の字「同期済み」に寄っている（頭の先に目に入ったもの）。「Synced」「Syncing…」がアプリの en の字と同じかは、R には分からない |
| RN145.4b | Without iCloud the cloud icon opens Settings as before, which shows why. | iCloud が無いときは、雲のアイコンは前と同じように設定を開き、そこにそのわけ（同期できないわけ）が出ます。 | 「which shows why」の which は設定（の画面）と読んだ。何のわけかは字に無いが、同期しないわけと読める |
| RN145.5 | 5. Unchanged: data (App Privacy stays "Data Not Collected"; the sync times in the log sheet stay on the device), handwriting storage, purchases and the age rating. | 5. 変わらないもの: データ（App のプライバシーは「データの収集なし」のまま。ログのシートの同期の時刻は、端末の中にとどまります）、手書きの保存、購入、年齢区分。 | 1.4.4 の 3 に「; the sync times in the log sheet stay on the device」を足し、番号を 5 にしたもの（ほかは 1 字も同じ。機械で照らした）。「log sheet（ログのシート）」が何か、どこで開くかは、審査メモのほかの所にも、新機能の文にも、SUPPORT.en の差分にも無い（下の気づきの 2） |

## SUPPORT.en.md

### Handwriting does not sync with my other device（ほかの端末と手書きが同期しない）の 4 と、新しい 5

4 は 1 文目と 2 文目が前の字のまま、前の 3 文目（「Opening the page again brings in the changes.（ページをもう一度開くと、変わったところが入ります）」）を外し、3 文を足した。5 は新しい項（5 文）。前の 5 は 6 になった（字は 1 字も同じ。機械で照らした）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.s4c | From version 1.4.5, while the App is open, it also checks for handwriting written on your other devices every 30 seconds to 1 minute (in Low Power Mode, in Low Data Mode and on a Mac, it does not check every 30 seconds to 1 minute; tap the cloud button to sync). | バージョン 1.4.5 から、App が開いている間は、ほかの端末で書かれた手書きがないかを、30 秒から 1 分ごとにも確かめます（低電力モード、省データモード、Mac では、30 秒から 1 分ごとには確かめません。雲のボタンをタップして同期してください）。 | 括弧は「30 秒〜1 分ごとには確かめない」とだけ言い、ほかの時（アクティブになったとき・ネットワークが戻ったとき）に確かめるかは書いていない。審査メモ（RN145.2）の「端末が熱いとき」は無い。「cloud button」はこの文で初めて出て、☁ の印は次の文で付く |
| S.s4d | To bring in the changes right away, tap the cloud button (☁) at the top of the screen on the receiving device (“Sync Now” in the App's Settings > Sync does the same). | 変わったところをすぐに取り込むには、受け取る側の端末で、画面の上の雲のボタン（☁）をタップしてください（App の Settings > Sync（設定 > 同期）の “Sync Now”（今すぐ同期）も同じです）。 | 「the App's Settings」で、iOS の設定ではなく App の中の設定と分かる（新機能の文の「Settings」にはこの区別が無い） |
| S.s4e | On version 1.4.4 or earlier, tap “Sync Now” in the App's Settings > Sync, or switch to another app and come back. | バージョン 1.4.4 以前では、App の Settings > Sync の “Sync Now”（今すぐ同期）をタップするか、ほかのアプリに切り替えて戻ってきてください。 | 1.4.4 以前では雲のボタンは設定を開く（新機能の文の 2 つ目の点）ので、「今すぐ同期」の道を書いている、と読める。前の「ページをもう一度開くと入る」は、この文に置き替わったと読める |
| S.s5a | If the device you wrote on has version 1.4.4 or earlier, wait a few seconds after you finish writing before you close the App. | 書いた端末がバージョン 1.4.4 以前なら、書き終えてから数秒待って、App を閉じてください。 | なし |
| S.s5b | If you close it right away, your handwriting may not be sent until you open the App again on that device (nothing you wrote is lost). | すぐに閉じると、その端末で App をまた開くまで、手書きが送られないことがあります（書いたものは何も失われません）。 | 新機能の文の 3 つ目の点の 2 文目と同じ中身 |
| S.s5c | From version 1.4.5, even if you go back to the Home Screen right after writing, the App keeps sending for as long as iOS and iPadOS allow. | バージョン 1.4.5 からは、書いた直後にホーム画面に戻っても、iOS と iPadOS が許す限り、App は送り続けます。 | 「iOS and iPadOS」（新機能の文は「iOS or iPadOS」）。意味は同じに読める |
| S.s5d | If you close the App by swiping it up in the App Switcher, it may send your handwriting the next time you open it. | App スイッチャーで App を上へはらって閉じると、App は、次に開いたときに手書きを送ることがあります。 | 「may send … the next time（次のときに送ることがある）」は、「それまで送られないことがある」という意味と読めるが、字だけでは「次に開いたときに送るかもしれない（送らないかもしれない）」とも読める。S.s5b の「may not be sent until」の形の方が取り違えにくい（下の気づきの 4）。1.4.5 でも、と読める |
| S.s5e | A device where you closed the App that way also gets no notices from iCloud until you open the App again. | そのようにして App を閉じた端末は、App をまた開くまで、iCloud からの知らせも受け取りません。 | 「notices from iCloud」は、ほかの端末の変わりを知らせる iCloud の知らせ（画面に出ない物）と読んだが、画面に出る通知と読む人もいるかもしれない（下の気づきの 5） |

### What if my iPad and iPhone have different versions?（iPad と iPhone の版が違うときは？）の最後の段落の足した 1 文

1.4.4 の段落（2 文）の後ろに足した（前の 2 文は 1 字も同じ。機械で照らした）。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.v.3 | On a device with version 1.4.4 or earlier, if you close the App right after writing, your handwriting may not be sent until you open the App again on that device (nothing you wrote is lost; from version 1.4.5, the App keeps sending even if you go back to the Home Screen right away, for as long as iOS and iPadOS allow). | バージョン 1.4.4 以前の端末では、書いた直後に App を閉じると、その端末で App をまた開くまで、手書きが送られないことがあります（書いたものは何も失われません。バージョン 1.4.5 からは、すぐにホーム画面に戻っても、iOS と iPadOS が許す限り、App は送り続けます）。 | S.s5a〜5c をまとめた中身。App スイッチャーで閉じたとき（S.s5d）のことは無い |

### Known limitations（既知の制限）の「Sync interval」（同期の間隔）の行の足した 1 文

Google の予定が端末に届く間隔の行（前の 3 文は 1 字も同じ。機械で照らした）の最後に足した。

| id | 訳（R が読んだ字） | 元を見ない逆翻訳 | R の注 |
| --- | --- | --- | --- |
| S.l.sync | From version 1.4.5, while your handwriting syncs with iCloud, tapping the cloud button (☁) at the top of the screen or “Sync Now” in the App's Settings > Sync asks iOS and iPadOS to fetch events before reading them again (iOS and iPadOS decide whether to fetch, so changes may not arrive right away). | バージョン 1.4.5 から、手書きを iCloud で同期している間は、画面の上の雲のボタン（☁）か、App の Settings > Sync の “Sync Now”（今すぐ同期）をタップすると、予定を読み込み直す前に、iOS と iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかは iOS と iPadOS が決めるので、変わったところがすぐには届かないことがあります）。 | 「while your handwriting syncs with iCloud」の条件が付いている（新機能の文の 2 つ目の点の 2 文目には無い）。iCloud を使わないとき、「今すぐ同期」で予定を取ってくるよう頼むかは書いていない |

## R の気づき（逆翻訳を書いたときに書いた。元を開く前）

1. **低電力モード・省データモード・Mac・熱いとき**: 3 つの文で言い方が違う。新機能の文は「回数が減る」、SUPPORT.en（S.s4c）は「30 秒〜1 分ごとには確かめない」（Mac も）、審査メモ（RN145.2）は「除く」（Mac と端末が熱いときも）。どれもうそではないと読めるが、日本語の元の言い方とそろっているかを照らしてほしい。
2. **審査メモの「log sheet」**: 5 の「ログのシートの同期の時刻は端末の中にとどまる」は、審査の人には、そのシートが何で、どこで開くかが分からない（審査メモのほかの所に無い）。プライバシーの答え（データの収集なし）に関わる所なので、開き方を書くか、書かないなら今の形でよいかを、契約と照らしてほしい。
3. **審査メモの「Synced」「Syncing…」**: アプリの en の字と同じかを、アプリの字で照らしてほしい（R は見ていない）。
4. **S.s5d の「may send」**: 「次に開いたときに送ることがある」は、「次に開くまで送られないことがある」（S.s5b・S.v.3・新機能の文の 3 つ目の点の形）と同じ意味のつもりと読めるが、字だけでは弱く読める。同じ形にそろえるかを、元と照らしてほしい。
5. **S.s5e の「notices from iCloud」**: 画面に出ない、変わりの知らせのことと読んだ。読む人が画面の通知と取り違えないか。
6. **新機能の文の「Settings」**: SUPPORT.en は「the App's Settings」と書いて iOS の設定と分けているが、新機能の文の 2 つ目の点は「Settings」だけ（10 の訳も iOS の設定の App の字。store-1_4_5.md の気づきの 1）。
7. **新機能の文の「reload」**: 2 つ目の点の「予定を読み込み直す」は、SUPPORT.en の S.l.sync（「iOS に取ってくるよう頼む。すぐ届かないことがある」）と審査メモの RN145.3b（「頼む」）より強く読めるかもしれない。
8. **外した 1 文**: 4 の前の 3 文目「ページをもう一度開くと、変わったところが入ります」を外した。1.4.5 でページを開き直しても変わりが入らなくなったのか、言わなくてよくなっただけか、字からは分からない。
