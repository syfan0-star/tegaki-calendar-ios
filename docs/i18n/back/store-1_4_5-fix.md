# ストア 1.4.5 の直しの逆翻訳（W2 の直しの後: SUPPORT.en の 2 文、審査メモの 1・日本語の要約、新機能の文 5 か国語）

- **だれ**: R2（役 R2。新しく呼ばれた、元を見ない訳し戻し役。前の R とは別）。母語の人の確認ではありません。
- **いつ**: 2026-12-03 16:08（JST、`TZ=Asia/Tokyo date` で読んだ）に書き始めた。
- **比べた範囲**: r145-w-text の 9661e58..3ee1fe2 で替わった行。判定は [REVIEW.md](../REVIEW.md) の §24.1 です（このファイルの commit の後に、元を開いて書く）。

## 書く前に見た物

- `git diff 9661e58..HEAD` を、ja の道を外して見た（`docs/SUPPORT.en.md`・`docs/store/review-note.txt`・11 のロケールの `docs/store/<ロケール>/`）。替わったのは SUPPORT.en の 2 行、審査メモの 2 行、`whatsnew.txt` の 5 つ（es-MX・fr-FR・it・pt-BR・pt-PT）。
- 前後の字を読むために、`docs/SUPPORT.en.md` の 70〜82 行（同期の節）と `docs/store/review-note.txt` の全部（1〜30 行）を開いた。
- 【事実】審査メモの 30 行は日本語の要約で、diff に出たので読んだ（日本語の行なので、逆翻訳はしない。下の表では英語の 1.4.5 の節と意味が合うかだけを書いた）。
- 【事実】`docs/store/locales.json` の替わった行（ja の `whatsnewSource`）を、diff の頭 400 字まで見た。ja の新機能の文の直しの説明の一部（低電力モード・低データモードの時の書き方）が目に入った。そこで止め、残りは読んでいない。
- 書き方を合わせるため、古い `store-1_4_1-fix.md` の頭 14 行を見た。
- **開いていない物**: `docs/SUPPORT.md`、`docs/store/ja/*`、`docs/store/source-ja/*`、契約、`PROPOSALS_1_4_5.md`、GLOSSARY、W2 の報告、`docs/R1_4_5.md`、`docs/store/README.md`、前の R の `store-1_4_5.md`・`store-1_4_5-en.md`。

## 英語（`docs/SUPPORT.en.md` と `docs/store/review-note.txt`）

替わった文だけを訳した。字は commit のファイルからそのまま写した。

| 所 | 訳（R2 が読んだ字） | 元を見ない逆翻訳 | 読んで迷った所 |
| --- | --- | --- | --- |
| SUPPORT.en 同期の 4 の 3 文目 | From version 1.4.5, while the App is open, it also checks for handwriting written on your other devices every 30 seconds to 1 minute (in Low Power Mode, in Low Data Mode, when the device is hot and on a Mac, it does not check every 30 seconds to 1 minute; tap the cloud button to sync). | バージョン 1.4.5 からは、本アプリが開いている間、ほかの端末で書かれた手書きも 30 秒から 1 分ごとに確かめます（低電力モードのとき、低データモードのとき、端末が熱くなっているとき、そして Mac では、30 秒から 1 分ごとには確かめません。同期するにはクラウドのボタンをタップしてください）。 | 「when the device is hot and on a Mac」は、続けて読むと「端末が熱く、かつ Mac 上にあるとき」の 1 つの条件にも読める。前後の並び（in … , in … ,）から 4 つの並びと取った。 |
| SUPPORT.en 同期の 5 の 4 文目 | If you close the App by swiping it up in the App Switcher before it finishes sending, your handwriting may not be sent until you open the App again. | 送り終わる前に App スイッチャーで本アプリを上にスワイプして閉じると、もう一度本アプリを開くまで、手書きが送られないことがあります。 | 「open the App again」がどの端末かは書いていないが、前の文（on that device）から書いた端末と取った。 |
| 審査メモ 7 行（What is new in 1.4.5 の 4 の 1 文目） | 4. To check (signed in to iCloud): tap the cloud icon at the top; a message such as "Synced" or "Syncing…" appears and Settings does not open. | 4. 確かめ方（iCloud にサインインした状態で）: 上にあるクラウドのアイコンをタップします。"Synced"（同期済み）や "Syncing…"（同期中…）のようなメッセージが出て、設定は開きません。 | 迷いなし。 |
| 審査メモ 30 行（日本語の要約） | 手書きの同期を速くしました（離れる時にすぐ送る・開いている間も取る・☁ で今すぐ同期）。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。 | （日本語の行なので逆翻訳なし。英語の 1.4.5 の節の 1〜3・5 と照らすと、「離れる時にすぐ送る」＝1、「開いている間も取る」＝2、「☁ で今すぐ同期」＝3、「データ・購入・年齢区分は同じ」＝5 で、意味は合う。） | 「開いている間も取る」は何を取るかが書いていない（英語の 2 は iCloud の変更を確かめる）。要約なので短さを優先した字と取った。 |

## 新機能の文（`docs/store/<ロケール>/whatsnew.txt` の 1 行目の 3 文目）

5 つとも替わったのは 3 文目のかっこの中（モードの名前）だけ。3 文目を全部訳した。モードの名前は、字のとおりの意味をかぎかっこで添えた。

| ロケール | 訳（R2 が読んだ字） | 元を見ない逆翻訳 |
| --- | --- | --- |
| es-MX | Mientras la app está abierta, también busca de vez en cuando lo que haya escrito a mano en sus otros dispositivos (con menos frecuencia en el modo Ahorrar batería o en el modo Ahorrar datos), y lo que no se pudo sincronizar porque se cortó la conexión se sincroniza en cuanto vuelve la conexión. | アプリが開いている間は、ほかの端末で手書きしたものも時々探します（「バッテリーを節約する」モードや「データを節約する」モードの時は、その回数が少なくなります）。また、接続が切れたために同期できなかったものは、接続が戻るとすぐに同期されます。 |
| fr-FR | Lorsque l’app est ouverte, elle va aussi chercher de temps en temps ce que vous avez écrit à la main sur vos autres appareils (moins souvent en mode Économie d’énergie ou en mode Faibles données), et ce qui n’a pas pu être synchronisé à cause d’une coupure de connexion se synchronise dès que la connexion revient. | アプリが開いている時は、ほかの端末で手書きしたものも時々取りに行きます（「省エネルギー」モードや「少ないデータ」モードの時は、回数が少なくなります）。また、接続が途切れたために同期できなかったものは、接続が戻り次第同期されます。 |
| it | Mentre l’app è aperta, recupera anche, di tanto in tanto, ciò che ha scritto a mano sugli altri Suoi dispositivi (meno spesso in modalità Risparmio energetico o in modalità Consumo limitato di dati), e ciò che non è stato possibile sincronizzare per un’interruzione della connessione viene sincronizzato non appena la connessione torna. | アプリが開いている間は、ほかの端末で手書きしたものも時々取ってきます（「省エネルギー」モードや「データの使用を制限」モードの時は、回数が少なくなります）。また、接続が途切れたために同期できなかったものは、接続が戻るとすぐに同期されます。 |
| pt-BR | Com o app aberto, ele também busca de vez em quando o que você escreveu à mão nos seus outros dispositivos (com menos frequência no Modo Pouca Energia ou no Modo de Economia de Dados), e o que não pôde ser sincronizado porque a conexão caiu é sincronizado assim que a conexão volta. | アプリが開いている時は、ほかの端末で手書きしたものも時々取りに行きます（「少ない電力」モードや「データ節約」モードの時は、回数が少なくなります）。また、接続が落ちたために同期できなかったものは、接続が戻るとすぐに同期されます。 |
| pt-PT | Com a aplicação aberta, também vai buscar de vez em quando o que escreveu à mão nos seus outros dispositivos (com menos frequência no Modo de baixo consumo ou no Modo de dados reduzidos), e o que não foi possível sincronizar porque a ligação caiu é sincronizado assim que a ligação volta. | アプリが開いている時は、ほかの端末で手書きしたものも時々取りに行きます（「低消費」モードや「データ削減」モードの時は、回数が少なくなります）。また、接続が落ちたために同期できなかったものは、接続が戻るとすぐに同期されます。 |

【事実】5 つとも、かっこの中は「省電力のモード」と「データを減らすモード」の 2 つで、「その時は回数が減る（止まるとは言っていない）」の意味。熱い時と Mac のことは、5 つとも書いていない。
【推定】モードの名前が Apple の各国語の画面の名前と同じかは、この表では見ていない（字の意味だけを訳した）。
