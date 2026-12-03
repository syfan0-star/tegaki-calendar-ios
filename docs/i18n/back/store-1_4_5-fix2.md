# 1.4.5 の英語の直し 2 の逆翻訳（G1 の並べ替えの後: SUPPORT.en の 4、審査メモの 2）

- **だれ**: R3（新しく呼ばれた、元を見ない逆翻訳の役）。母語の人の確認ではありません。
- **いつ**: 2026-12-03 16:30（日本時間。`TZ=Asia/Tokyo date` で確かめた）。
- **見た物**: 枝 r145-w-text の 26c8378 の上で、`git diff HEAD~3..HEAD -- docs/SUPPORT.en.md docs/store/review-note.txt` の英語の行だけを見ました。替わった行は 2 つです（`docs/SUPPORT.en.md` の 77 行目＝4、`docs/store/review-note.txt` の 5 行目＝2）。
- **最初に見た物**: 【事実】依頼の文です。依頼の文には、この 2 行の英語の旧と新（OLD/NEW）と、W3 の報告（日本語の部分は欠けていて、英語の切れ端だけ）が入っていました。報告の切れ端には「"…, and on a Mac"」「cloud button」の語がありました。次の節の名前（「G1 の並べ替え」）と、比べる先（契約の §7.3、`ForegroundPacer.swift`）の名前も依頼の文で見ました。
- **見ていない物**: 日本語の元（`docs/SUPPORT.md`、`docs/store/ja`、`docs/store/source-ja`、審査メモの日本語の要約）、契約、PROPOSALS、GLOSSARY、`docs/R1_4_5.md`、REVIEW.md、直近 3 つの commit の件名。同じ版の前の逆翻訳（`store-1_4_5.md`・`store-1_4_5-en.md`・`store-1_4_5-fix.md`）も開いていません。書式は `store-1_4_1-fix.md` の頭だけを見て合わせました。
- 【事実】審査メモの差分の中の替わっていない行（4）にも、かなと漢字は 0 字でした（字を数えただけで、読んでいない）。

## 逆翻訳（字どおり）

| 所 | 新しい英語（R3 が読んだ字） | 元を見ない逆翻訳 |
| --- | --- | --- |
| `docs/SUPPORT.en.md` の 4（77 行目） | 4. Are both devices connected to the internet? Sync can take from a few seconds to a few minutes. From version 1.4.5, while the App is open, it also checks for handwriting written on your other devices every 30 seconds to 1 minute (on a Mac, in Low Power Mode, in Low Data Mode or when the device is hot, it does not check every 30 seconds to 1 minute; tap the cloud button to sync). To bring in the changes right away, tap the cloud button (☁) at the top of the screen on the receiving device (“Sync Now” in the App's Settings > Sync does the same). On version 1.4.4 or earlier, tap “Sync Now” in the App's Settings > Sync, or switch to another app and come back. | 4. 両方の端末がインターネットにつながっていますか？ 同期には数秒から数分かかることがあります。バージョン 1.4.5 からは、アプリを開いている間、ほかの端末で書かれた手書きも 30 秒から 1 分ごとに確かめます（Mac では、低電力モードでは、低データモードでは、または端末が熱いときは、30 秒から 1 分ごとには確かめません。同期するにはクラウドのボタンをタップしてください）。変更をすぐに取り込むには、受け取る側の端末で、画面上部のクラウドのボタン（☁）をタップしてください（アプリの設定 > 同期 の「今すぐ同期」でも同じです）。バージョン 1.4.4 以前では、アプリの設定 > 同期 の「今すぐ同期」をタップするか、別のアプリに切り替えて戻ってきてください。 |
| `docs/store/review-note.txt` の 2（5 行目） | 2. While open, it checks iCloud for changes every 30 s (60 s on cellular or a hotspot), except on a Mac, in Low Power or Low Data Mode or when the device is hot, and syncs a few seconds after it becomes active and when the network returns after a failed sync. | 2. 開いている間は、iCloud の変更を 30 秒ごと（モバイル通信かホットスポットでは 60 秒ごと）に確かめます。ただし、Mac では、低電力モードか低データモードでは、または端末が熱いときは除きます。そして、アクティブになってから数秒後と、同期に失敗したあとでネットワークが戻ったときに同期します。 |

## 読んで気づいたこと（元を見る前）

1. 【事実】旧と新の違いは 2 行とも同じ形です。「Mac」を列の頭へ移し、列のつなぎを「and on a Mac」から「or when the device is hot」に替えています。
2. 【推定】旧の「when the device is hot and on a Mac」は「端末が熱く、かつ Mac のとき」（両方そろったとき）とも読めました。新ではその読みは無くなりました。新は「Mac／低電力モード／低データモード／熱いとき」の 4 つ（審査メモは 3 つ）のどれか 1 つで、30 秒ごとの確認をしない、と読めます。
3. 【推定】新の SUPPORT.en は「on a Mac,」が頭に来たので、「Mac では、（Mac が）低電力モードなどのときは」と、Mac だけの話の前置きとも読めなくはありません。ただ、「in …」が 3 つ並んで最後が「or」なので、列と読むのが自然です。逆翻訳も列のまま「Mac では、低電力モードでは、…」と訳しました。
4. 【推定】審査メモの 2 の「except …」は、カンマで区切られているので、30 秒ごとの確認だけにかかると読みました。後ろの「and syncs a few seconds after it becomes active and when the network returns」（アクティブになった数秒後と、ネットワークが戻ったときの同期）は、Mac や低電力モードでも行う、と読めます。ここが中身と合うかは、元とコードを見てから確かめます。
5. 【事実】SUPPORT.en の 4 では、30 秒から 1 分ごとの確認をしないときの手当てとして「tap the cloud button to sync」と書き、その後ろで「the cloud button (☁)」と同じ呼び名を使っています。呼び名の揺れはありません。
