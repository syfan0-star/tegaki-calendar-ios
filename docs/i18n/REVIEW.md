# 訳の照らし合わせ（1.2「世界対応」）

訳は Claude（X）が書き、別の Claude（R）が日本語の元を見ずに訳し戻して照らしました（[M7B_CONTRACT.md](../M7B_CONTRACT.md) §6.1 の 3）。**各言語を母語とする人の確認はありません。** 本人は日本語しか読めません。誤りはサポートのメールで受け、次の版で直します（§6.1 の 8）。

**R へ**: 訳し戻しを書くまで、このファイルを読まないでください（読むと訳し戻しが元に引きずられます）。2 回目は `m7b-impl/R/work/changed.py` が出すキーだけを、`tools/l10n/translations/<言語>.json` の値とキーの `comment` だけから訳し戻します。

判定: **○** 同じ意味 ／ **△** 言い回しの差（理由を書く）／ **×** 意味の違い（直して R がもう一度訳し戻す）。逆翻訳の全文は `docs/i18n/back/` にあります。

## 1. 結果

| 言語 | ○ | △ | × |
| --- | --- | --- | --- |
| en | 434 | 42 | 0 |
| zh-Hans | 440 | 36 | 0 |
| zh-Hant | 439 | 37 | 0 |
| ko | 439 | 37 | 0 |
| fr | 410 | 66 | 0 |
| de | 416 | 60 | 0 |
| es | 407 | 69 | 0 |
| it | 413 | 63 | 0 |
| pt-BR | 409 | 67 | 0 |
| 合計（476 キー × 9 言語） | 3807 | 477 | 0 |

- **アプリの文字列**: × は 0 件です（1 回目の × は 2 の表のとおり直し、R の 2 回目で確かめました）。
- **ストアの文（11 組と審査メモ）**: × は 0 件（4）。「か月分」にあたる語は 0 件です。
- **英語の 3 文書（§11.3 の文を含む）**: × は 0 件（5）。
- **検証の後に FIX が変えた訳とストアの字**は 10 にあります。FIX の逆翻訳は元を見て書いたものなので、2026-11-05 に別の Claude が元を見ずに 33 件を訳し戻し、判定しました（○ 12・△ 19・× 2）。× の 2 件（de の `toast.weekStart.otherForm.*`）は直し、直した字を含む 6 件をもう一度元を見ずに訳し戻しました（R4。○ 0・△ 6・× 0）。その後の直しも R5 で元を見ずに訳し戻しました。**今、元を見ない逆翻訳を通っていないのは FIX4 の pt-BR の見本の語 `Chope` 1 件だけです**（10）。
- **審査メモの TestFlight と審査のビルドの段落**は R の 2 回目で訳し戻し、○ と判定しました（6）。

## 2. × と直した訳

| キー | 言語 | 元の日本語 | 逆翻訳（1 回目） | 判定 | 意味の違い | 直した訳 | 逆翻訳（2 回目） |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `settings.weekStart.confirm.message.sunday` | fr | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、月曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（何も削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Les pages de semaine sont séparées pour les semaines qui commencent le lundi et celles qui commencent le dimanche. L’écriture manuscrite déjà présente sur vos pages de semaine reste masquée jusqu’au retour au lundi (elle n’est pas supprimée). L’écriture des pages de mois passe dans la case de la même date. Toutefois, une partie de ce qui est écrit dans les cases des jours du mois précédent ou suivant peut rester masquée jusqu’au retour (rien n’est supprimé). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。あなたの週のページにすでにある手書きは、月曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れたままのことがあります（何も削除されません）。 |
| `settings.weekStart.confirm.message.sunday` | es | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、月曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Las páginas de semana son distintas para las semanas que empiezan en lunes y las que empiezan en domingo. La escritura a mano que ya tiene en las páginas de semana queda oculta hasta que vuelva a lunes (no se elimina). La escritura de las páginas de mes pasa a la casilla de la misma fecha. Sin embargo, parte de lo escrito en casillas de días del mes anterior o siguiente puede quedar oculta hasta que vuelva (no se elimina). | 週のページは、月曜に始まる週と日曜に始まる週とで別のものです。週のページにすでにある手書きは、月曜に戻るまで隠れます（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れることがあります（削除されません）。 |
| `settings.weekStart.confirm.message.sunday` | it | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、月曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Le pagine della settimana sono separate per le settimane che iniziano di lunedì e quelle che iniziano di domenica. La scrittura a mano già presente nelle pagine della settimana resta nascosta finché non torna a lunedì (non viene eliminata). La scrittura delle pagine del mese passa nella casella con la stessa data. Tuttavia, parte di ciò che è scritto nelle caselle dei giorni del mese precedente o successivo può restare nascosta finché non torna indietro (non viene eliminata). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、月曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、元に戻るまで隠れたままのことがあります（削除されません）。 |
| `settings.weekStart.confirm.message.sunday` | pt-BR | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、月曜に戻すまで隠れたままです（消えません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（消えません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | As páginas da semana são separadas para semanas que começam na segunda-feira e semanas que começam no domingo. A escrita à mão que você já tem nas páginas da semana fica oculta até você voltar para segunda-feira (ela não é apagada). A escrita das páginas do mês passa para a célula da mesma data. No entanto, parte do que foi escrito em células de dias do mês anterior ou seguinte pode ficar oculta até você voltar (não é apagada). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、月曜に戻るまで隠れます（消されません）。月のページに書いたものは、同じ日付のセルに移ります。ただし、前の月か次の月の日のセルに書かれたものの一部は、戻るまで隠れることがあります（消されません）。 |
| `settings.weekStart.confirm.message.sunday` | ko | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜始まりと日曜始まりで別のページです。今書いた週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは同じ日付のマスへ移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 | ○（2 回目） | 「いま書いてある」が「たった今書いた」（지금 쓴）になり、さっき書いた分だけと読める | 주 페이지는 월요일 시작과 일요일 시작이 서로 다른 페이지예요. 지금까지 쓴 주 손글씨는 월요일 시작으로 되돌릴 때까지 보이지 않아요(지워지지 않아요). 월 페이지의 손글씨는 같은 날짜의 칸으로 옮겨져요. 다만 앞뒤 달의 날짜 칸에 쓴 것은 일부가 되돌릴 때까지 보이지 않을 수 있어요(지워지지 않아요). | 週のページは、月曜始まりと日曜始まりが互いに別のページです。これまでに書いた週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 |
| `settings.weekStart.confirm.message.monday` | fr | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、日曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（何も削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Les pages de semaine sont séparées pour les semaines qui commencent le lundi et celles qui commencent le dimanche. L’écriture manuscrite déjà présente sur vos pages de semaine reste masquée jusqu’au retour au dimanche (elle n’est pas supprimée). L’écriture des pages de mois passe dans la case de la même date. Toutefois, une partie de ce qui est écrit dans les cases des jours du mois précédent ou suivant peut rester masquée jusqu’au retour (rien n’est supprimé). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。あなたの週のページにすでにある手書きは、日曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れたままのことがあります（何も削除されません）。 |
| `settings.weekStart.confirm.message.monday` | es | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、日曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Las páginas de semana son distintas para las semanas que empiezan en lunes y las que empiezan en domingo. La escritura a mano que ya tiene en las páginas de semana queda oculta hasta que vuelva a domingo (no se elimina). La escritura de las páginas de mes pasa a la casilla de la misma fecha. Sin embargo, parte de lo escrito en casillas de días del mes anterior o siguiente puede quedar oculta hasta que vuelva (no se elimina). | 週のページは、月曜に始まる週と日曜に始まる週とで別のものです。週のページにすでにある手書きは、日曜に戻るまで隠れます（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れることがあります（削除されません）。 |
| `settings.weekStart.confirm.message.monday` | it | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、日曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | Le pagine della settimana sono separate per le settimane che iniziano di lunedì e quelle che iniziano di domenica. La scrittura a mano già presente nelle pagine della settimana resta nascosta finché non torna a domenica (non viene eliminata). La scrittura delle pagine del mese passa nella casella con la stessa data. Tuttavia, parte di ciò che è scritto nelle caselle dei giorni del mese precedente o successivo può restare nascosta finché non torna indietro (non viene eliminata). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、日曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、元に戻るまで隠れたままのことがあります（削除されません）。 |
| `settings.weekStart.confirm.message.monday` | pt-BR | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週の手書きは、日曜に戻すまで隠れたままです（消えません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスに書いたものの一部は、戻すまで隠れたままのことがあります（消えません）。 | ○（2 回目） | 「いま書いてある週の手書き（全部の週）」が「今の週の手書き」になり、今週の分だけと読める。切り替えの文で、隠れる物を取り違えるのは危ない | As páginas da semana são separadas para semanas que começam na segunda-feira e semanas que começam no domingo. A escrita à mão que você já tem nas páginas da semana fica oculta até você voltar para domingo (ela não é apagada). A escrita das páginas do mês passa para a célula da mesma data. No entanto, parte do que foi escrito em células de dias do mês anterior ou seguinte pode ficar oculta até você voltar (não é apagada). | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、日曜に戻るまで隠れます（消されません）。月のページに書いたものは、同じ日付のセルに移ります。ただし、前の月か次の月の日のセルに書かれたものの一部は、戻るまで隠れることがあります（消されません）。 |
| `settings.weekStart.confirm.message.monday` | ko | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | 週のページは、月曜始まりと日曜始まりで別のページです。今書いた週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは同じ日付のマスへ移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 | ○（2 回目） | 「いま書いてある」が「たった今書いた」（지금 쓴）になり、さっき書いた分だけと読める | 주 페이지는 월요일 시작과 일요일 시작이 서로 다른 페이지예요. 지금까지 쓴 주 손글씨는 일요일 시작으로 되돌릴 때까지 보이지 않아요(지워지지 않아요). 월 페이지의 손글씨는 같은 날짜의 칸으로 옮겨져요. 다만 앞뒤 달의 날짜 칸에 쓴 것은 일부가 되돌릴 때까지 보이지 않을 수 있어요(지워지지 않아요). | 週のページは、月曜始まりと日曜始まりが互いに別のページです。これまでに書いた週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 |
| `toast.weekStart.otherForm.one` | fr | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ の週のページはもう一方の最初の日（%1$@）で、削除されていません。設定 > 週の最初の日。 | △（R4） | 文が「設定 > 週の最初の日」で終わり、「切り替えると見える」が落ちていた（3 行に入れるための短縮が行きすぎ） | %2$@ page de semaine (1er jour : %1$@), non supprimée. Pour la voir : Réglages > Premier jour de la semaine. | 週ページ %2$@ ページ（1日目：%1$@）、削除はされていません。それを見るには：設定 > 週の最初の日。 |
| `toast.weekStart.otherForm.one` | it | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ の週のページはもう一方の最初の日（%1$@）を使っていて、削除されていません。設定 > 週の最初の日 を見てください。 | △（2 回目） | 文が「設定 > 週の最初の日 を見てください」で終わり、「切り替えると見える」が落ちていた | %2$@ pagina settimanale (inizio: %1$@), non eliminata. Per vederla: Impostazioni > Primo giorno della settimana. | 週ページ %2$@ ページ（始まり：%1$@）、削除はされていません。それを見るには：設定 > 週の最初の日。 |
| `toast.weekStart.otherForm.other` | fr | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ の週のページはもう一方の最初の日（%1$@）で、削除されていません。設定 > 週の最初の日。 | △（R4） | 文が「設定 > 週の最初の日」で終わり、「切り替えると見える」が落ちていた（3 行に入れるための短縮が行きすぎ） | %2$@ pages de semaine (1er jour : %1$@), non supprimées. Pour les voir : Réglages > Premier jour de la semaine. | 週ページ %2$@ ページ（1日目：%1$@）、削除はされていません。それらを見るには：設定 > 週の最初の日。 |
| `toast.weekStart.otherForm.other` | it | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ の週のページはもう一方の最初の日（%1$@）を使っていて、削除されていません。設定 > 週の最初の日 を見てください。 | △（2 回目） | 文が「設定 > 週の最初の日 を見てください」で終わり、「切り替えると見える」が落ちていた | %2$@ pagine settimanali (inizio: %1$@), non eliminate. Per vederle: Impostazioni > Primo giorno della settimana. | 週ページ %2$@ ページ（始まり：%1$@）、削除はされていません。それらを見るには：設定 > 週の最初の日。 |
| `onboarding.dayPageTap` | en | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには、年のページで日付か左端の数字（今月のその日）をタップするか、月のページで日付の数字をタップするか、週・月・年のページのマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | To open a day page with your finger, tap a date or the number on the left edge (that day of this month) on the year page, tap a date number on the month page, or double-tap a cell on the week, month or year page. | 指で日のページを開くには、年のページで日付か左端の数字（今月のその日）をタップするか、月のページで日付の数字をタップするか、週・月・年のページでセルをダブルタップします。 |
| `onboarding.dayPageTap` | fr | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）をタップ、月のページで日付の数字をタップ、週・月・年のページでマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | Pour ouvrir une page du jour avec le doigt : sur la page de l’année, touchez une date ou le chiffre du bord gauche (ce jour du mois en cours) ; sur la page du mois, touchez le chiffre d’une date ; sur les pages de semaine, de mois et d’année, touchez deux fois une case. | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、マスを 2 回タップしてください。 |
| `onboarding.dayPageTap` | de | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）をタップする、月のページで日付の数字をタップする、または週・月・年のページでマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | So öffnen Sie eine Tagesseite mit dem Finger: Tippen Sie auf der Jahresseite auf ein Datum oder die Zahl am linken Rand (dieser Tag im aktuellen Monat), tippen Sie auf der Monatsseite auf eine Datumszahl, oder tippen Sie auf Wochen-, Monats- und Jahresseiten doppelt auf ein Feld. | 指で日のページを開くには次のとおりです: 年のページで日付か左端の数字（今の月のその日）をタップするか、月のページで日付の数字をタップするか、週・月・年のページで枠（Feld）をダブルタップしてください。 |
| `onboarding.dayPageTap` | es | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）をタップ、月のページで日付の数字をタップ、週・月・年のページでマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | Para abrir una página del día con el dedo: en la página del año, toque una fecha o el número del borde izquierdo (ese día del mes actual); en la página del mes, toque el número de una fecha; en las páginas de semana, mes y año, toque dos veces una casilla. | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、マスを 2 回タップしてください。 |
| `onboarding.dayPageTap` | it | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）をタップ、月のページで日付の数字をタップ、週・月・年のページでマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | Per aprire una pagina del giorno con il dito: nella pagina dell’anno tocchi una data o il numero sul bordo sinistro (quel giorno del mese corrente); nella pagina del mese tocchi il numero di una data; nelle pagine di settimana, mese e anno tocchi due volte una casella. | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、マスを 2 回タップしてください。 |
| `onboarding.dayPageTap` | pt-BR | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）をタップ、月のページで日付の数字をタップ、週・月・年のページでマスを指でダブルタップします。 | ○（2 回目） | 「指で」が最後のダブルタップにしか掛からず、日付のタップは Apple Pencil でもよいと読める。元は 3 つとも指 | Para abrir uma página do dia com o dedo: na página do ano, toque em uma data ou no número da borda esquerda (esse dia do mês atual); na página do mês, toque no número de uma data; nas páginas de semana, mês e ano, toque duas vezes em uma célula. | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、セルを 2 回タップしてください。 |
| `demo.event.morningMeeting` | de | 朝会 | 朝（「明日」とも読める語） | △（2 回目） | Morgen は「朝」のほかに「明日」とも読め、朝会と読めない（ストアの写真に出る） | Daily | デイリー（Daily。毎日の短い打ち合わせを指す英語の借用語。「朝」にあたる語は入っていない） |
| `demo.event.dentalCheck` | de | 歯科 | 歯（歯科） | △（2 回目） | Zahn は「歯」だけで、歯科の予定と読めない | Zahncheck | 歯のチェック（Zahncheck。歯の検診のくだけた言い方） |
| `demo.event.payday` | es | 給料日 | 支払い（給料日の意味にも読める） | △（2 回目） | Pago は「支払い」で、払う方の予定とも読める | Nómina | 給与（Nómina。給与・給与明細の意。「日」にあたる語は入っていない） |
| `demo.event.farewell` | it | 送別会 | あいさつ（お別れ） | △（2 回目） | Saluti は「あいさつ」が先に読まれ、送別と読みにくい | Addio | 別れ（Addio。「さようなら」の意の語で、長い別れ・最後の別れの響きがある。「会」や「集まり」にあたる語は入っていない） |

測り直し: `toast.weekStart.otherForm.*` の直しの後、Mac Catalyst の字で `ToolbarFitTests`・`PaperFitTests`・`WeekStartChoiceTests` を走らせて 38 本すべて通りました（`testWeekStartToastsFitThreeLines` は 402 pt で 3 行以内。375 pt で 4 行になっていた de・it・pt-BR の文は、検証の後に FIX が短くして、この Mac では 3 行に入ります。10）。本当の判定は CI-0 のシミュレータです。見本の語の幅（10 pt）: Daily 25.0、Zahncheck 55.3（5.7 em まで）、Nómina 38.0（4.2 em まで）、Addio 28.9（5.7 em まで）。

it の `toast.weekStart.otherForm.*` の判定と「逆翻訳（2 回目）」は、FIX が短くした今の字を 2026-11-05 に別の Claude が元を見ずに訳し戻したものです（10）。「もう一方の」が無いので ○ から △ に変えました。

fr の同じキーの「直した訳」は、311 pt の 3 行に入れるために短くした後、R4 が直した今の字です（10 の R4 の表）。「逆翻訳（2 回目）」は R5 が元を見ずに書いたものです（10 の R5 の表）。「もう一方の」が無いので ○ から △ に変えました。

## 3. §6.1 で特に見ること

### `toast.pinchHint` の向き（広げる = 拡大、つまむ = 縮小）

元の日本語: 2 本の指を広げると拡大、つまむと縮小します

| 言語 | 訳 | 逆翻訳 | 向き |
| --- | --- | --- | --- |
| en | Spread two fingers to zoom in, pinch to zoom out | 2 本の指を広げると拡大、つまむと縮小します | ○ |
| zh-Hans | 双指张开可放大，双指捏合可缩小 | 2 本の指を開くと拡大、2 本の指でつまむと縮小します | ○ |
| zh-Hant | 兩指張開可放大，兩指捏合可縮小 | 2 本の指を開くと拡大、2 本の指でつまむと縮小します | ○ |
| ko | 두 손가락을 벌리면 확대, 오므리면 축소돼요 | 2 本の指を広げると拡大、すぼめると縮小します | ○ |
| fr | Écartez deux doigts pour zoomer, pincez pour dézoomer | 2 本の指を広げると拡大、つまむと縮小します | ○ |
| de | Zwei Finger spreizen zum Vergrößern, zusammenziehen zum Verkleinern | 2 本の指を広げると拡大、寄せると縮小します | ○ |
| es | Separe dos dedos para ampliar y júntelos para reducir | 2 本の指を離すと拡大、寄せると縮小します | ○ |
| it | Allarghi due dita per ingrandire, le avvicini per rimpicciolire | 2 本の指を広げると拡大、近づけると縮小します | ○ |
| pt-BR | Afaste dois dedos para ampliar e aproxime-os para reduzir | 2 本の指を離すと拡大、近づけると縮小します | ○ |

9 言語とも、指を広げる = 拡大、指を寄せる（つまむ）= 縮小です。R は §6.2 の用語集（この文の日本語と英語の対応）を読んだ後で訳し戻しているので（M7B.md の R の節）、逆翻訳だけに頼らず、X2 が 9 言語の訳の字も直接読んで同じ向きを確かめました。

### 切り替えの文（`settings.weekStart.confirm.message.*`）

- **向き**: `.sunday`（日曜にする）は「月曜に戻すまで」、`.monday`（月曜にする）は「日曜に戻すまで」。9 言語とも元と同じです。
- **消えないこと**: 週の手書きと、前後の月の日のマスの手書きの 2 か所とも、9 言語で「消えない」と言っています。
- **何が隠れるか**: 1 回目の fr・es・it・pt-BR は「今の週の手書き」と読め、ko は「さっき書いた手書き」と読めたので × にして直しました（2）。en・de・zh は「いまある手書き」と読めます。
- 月のページの手書きが同じ日付のマスへ移ることも、9 言語で元と同じです。

### 週の始まりの文の向き

- `toast.weekStart.regionChanged.monday`: 月曜にした → 日曜始まりの手書きは消えていない。`.sunday` はその逆。9 言語とも元と同じです。
- `toast.weekStart.adopted.*`・`import.otherWeekStart.*`・`settings.weekStart.confirm.title.*`・`.ok.*`: キーの曜日と文の曜日が 9 言語で合っています。

### §10.4 の 23 キー

契約 §10.4 の表のキーと日本語の値を、元のファイルと機械で照らしました。23 キーとも持ち主（U 21・S 2）と日本語が同じで、9 言語の訳と逆翻訳があります。`weekStart`・`otherWeekStart` を名前に持つキーはこの 23 だけです。`toast.pinchHint` の日本語は `<1.1.1>`（今は仮の 31d243c）の `CalendarRootScreen.pinchHintToast` と同じです。

### 入力の脚注（§6.3）

- `settings.input.eraserAutoReturn.footer.pad`: 9 言語とも「Apple Pencil のダブルタップやスクイーズで選んだ消しゴムでも同じ」と読めます。
- `settings.input.eraserAutoReturn.footer.phone`: 9 言語とも Apple Pencil と iPad の語がありません。

### ストアの「か月分」（§6.6）

`docs/store/` の 11 組の `*.txt` と `subscriptions/*.json` に、月数の語（months・mois・Monate・meses・mesi・个月・個月・개월・か月 ＋ 数字）は 0 件です。`docs/i18n/back/store-*.md`・`store-review-note.md`・`legal-en.md` に「か月分」は 0 件です（`legal-en.md` の「か月」は TERMS の「1 か月あたり 200 円」と責任の上限の「直前の 12 か月」の 2 か所で、値引きの文ではありません）。アプリの `kit.plan.savings.*` にはありますが、購入の画面の札で、価格から計算します（§6.6 の禁止の外）。

## 4. ストアの文（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES と審査メモ）

逆翻訳は `docs/i18n/back/store-<ロケール>.md`、元は `docs/store/source-ja/` です。en-GB・en-AU・en-CA・fr-CA は同じ文です（`locales.json`）。**× は 0 件です。** アプリの画面の語（「予定にする」「手書きを書き出す」「表示する祝日」「週の始まり」「なし」）が各ロケールの文とアプリの訳で同じことを機械でも照らしました（0 件の違い）。

| 欄 | 判定 | △ の理由・見たこと |
| --- | --- | --- |
| `name.txt` 第 1 案 | ○ | 11 組とも「Tegaki ＋ 手書きカレンダー」の語 |
| `name.txt` 退き先 2 つ | △ | 重複で拒まれたときの候補で、各言語の自然な語にした。it・pt-BR・es は「手で書いた手帳」、fr-FR・it は「手帳の上のインク」のように元と語が少し違う。どれも Apple の商標を含まない |
| `subtitle.txt` | △ | fr・de・it・es・pt は 30 字に入れるため「予定の上にそのまま」を落とした（README の指定）。zh・ko は残した |
| `promo.txt` | △ | fr・it・es・pt は 170 字に入れるため「そのまま」を落とした言語がある。14 日間の無料は全ロケールにあり、価格も月数の語も無い |
| `keywords.txt` | △ | 訳ではなく、その言語の検索語を選んだ（名前とサブタイトルの語を避けた、README）。元の語の意味の範囲に入っている |
| `description.txt` の本文 | △ | fr・de・it・es・pt は箇条書きが動詞の原形や命令の形（「書く」「見る」）で、元の「書けます」と形が違う。各言語の店頭の普通の形で、できることの中身は同じ |
| `description.txt`「週の始まり」の行 | ○ | 月曜・日曜から選べること、24 時間の表示。11 組とも元と同じ |
| `description.txt` の利用規約の行 | ○ | Apple 標準 EULA の URL と今の日本語の `app/terms.html`（0-38） |
| `description.txt` の最後の 1 文 | ○ | 11 組とも「訳は AI、母語の人の確認はまだ、誤りを知らせてほしい」（§6.1） |
| `pt-PT/description.txt` の 10 行目 | △ | 元に無い行。「アプリの画面のポルトガル語はブラジルのもの」（§11.2 の指定） |
| `whatsnew.txt` の 5 点 | ○ | 言語・言語の戻し方・祝日・週の始まり（元に戻すまで見えないが消えない、古い版の端末の注）・端末ごとの設定。11 組とも元と同じ。pt-PT の「ポルトガル語（ブラジル）」は §11.2 の指定。de-DE は全文を 2026-11-05 に元を見ずに訳し戻した（R4、10。アプリ内の設定の 2 か所を「in Tegaki」に直した） |
| `en-US/whatsnew.txt` の 6・8 行目 | ○ | ホーム画面の名前と日本語の段落（§6.3 の指定で en-US だけ） |
| `whatsnew.txt` の最後の 1 文 | ○ | `description.txt` と同じ |
| `subscriptions/*.json` の表示名 | ○ | 「Tegaki ＋ 月額／年額」の語。価格なし |
| `subscriptions/*.json` の説明 | △ | 45 字に入れるため「〜が使える月額プラン」を「手書き、予定の作成、iCloud 同期」の形にした。fr・de・it・pt は「予定の作成」を「予定」に、es は iCloud を落とした。年額は「同じ機能を年ごとの請求で」。価格なし |
| `review-note.txt` | ○ | 言語・祝日・週の始まり・購入の流れ・復元・規約の場所・サインイン不要。EU の文は無い（§6.6）。6 の段落も ○ |

### 1.3 の新機能の文と審査メモ（2026-11-13）

元は `docs/store/source-ja/whatsnew.txt`（ja と同じ 4 つの点 → 訳についての 1 行。[M7C_CONTRACT.md](../M7C_CONTRACT.md) §8.3 の文から、1.3 に入らない週のメモの行を外し、最後の点に iPad での見え方の 1 文を足したもの。この 1 文は後でリードが外した。下の「決まっていないこと」）と、審査メモ `docs/store/review-note.txt` の日本語の要約と契約 §8.4 です。訳した 11 組（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・es-MX・es-ES・pt-PT）の `whatsnew.txt` の全文と、審査メモの英語の部分（日本語の要約より上）だけを別の Claude（R）に渡し、日本語の元を見ずに訳し戻してもらいました。判定は、訳とメモを書いた Claude とも R とも別の Claude が、逆翻訳と日本語の元を照らしたものです。母語の人の確認ではありません。逆翻訳の全文は `docs/i18n/back/store-<ロケール>.md` と `store-review-note.md` の「1.3」の節にあります。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しです（`locales.json` の `copyOf`）。

**× は 1 回目から 0 件でした。直した字はありません。** 新機能の文は 11 組 × 5 つ（4 つの点と訳についての 1 行）＝ 55 件で ○ 49・△ 6・× 0、審査メモは 12 の段で ○ 11・△ 1・× 0 です。抜けた事実も、元に無い事実もありませんでした。

アプリの画面の語は機械で照らしました（違いは 0 件）。11 組の文の「指でも書く」（`toolbar.fingerToggle`）と「設定」（`settings.title`）は origin/r13 の訳と、節の名前「ページ」（`settings.page.header`、N-1）は X の枝 r13-w-s5x（7c49b02）の訳と同じ語です（pt-PT はアプリの pt-BR の語、§11.2）。審査メモの Draw with Finger・Erase All・Erase and Start・Input・Purchase・Restore Purchases・Version・Pages も en の訳と同じです。月数の語（「か月分」にあたる語）は 0 件です。

新機能の文（判定の並びは en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・es-MX・es-ES・pt-PT）:

| 点 | 元の日本語 | en-US | zh-Hans | zh-Hant | ko | fr-FR | de-DE | it | pt-BR | es-MX | es-ES | pt-PT | △ の理由・見たこと |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 週と日のページが、前後のページと横につながりました。指で横にすべらせると、となりの週（日）が続いて出てきます。境目をまたいで、そのまま書けます（「指でも書く」がオンのときは、2 本指で横に動かします）。 | △ | ○ | ○ | ○ | △ | △ | △ | ○ | △ | △ | ○ | en-US・fr-FR・it・es-MX・es-ES は「続いて」が抜けた（逆翻訳は「隣の週（または日）が出てきます」「現れます」。bring in・faire apparaître・compare・aparecerá）。となりの週（日）が出てくることは同じ。de-DE・it は 2 本指で動かすものに「ページを」が付いた（die Seiten・le pagine）。指の数と向きは同じ。ko の「指で横に押す」は 밀다（韓国語の画面で、すべらせる操作の普通の語）。「（日）」は 11 組とも「（または日）」「（日）」で、日のページでは日と読める |
| 2 | 設定の「ページ」で、横につなげるのをオフにできます。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 11 組とも「設定の『ページ』（の項目）で、横のつながりをオフにできる」 |
| 3 | ほかの端末で手書きを全て消したとき、この端末に残っていた手書きが iCloud に戻ってしまうことがありうる問題を直しました。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 逆翻訳の多くは「消したあと」「戻ってしまうことがある」。訳はどれも可能の形（could・可能・수 있는・pouvait・konnte・poteva・podia・podía）で、起こりうる穴を直したという元の意味と同じ（起きたとは書いていない）。fr-FR の「送り返される」、de-DE の「再び iCloud に入る」も、手書きが iCloud に戻ること |
| 4 | iPad と iPhone の両方をこの版にしてください。古い版では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。古い版でその線を消すと、こちらでも消えます。この版の iPad では、縦でも横でも、前後のページが横につながって見えます。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 両方を更新する・古い版では片方のページにだけ出る（削除ではない）・古い版で消すとこの版でも消える、の 3 つが 11 組とも同じ。最後の文は、zh-Hans・zh-Hant・ko が元とほぼ同じ文に、ほかの 8 組が「iPad では、この版は縦でも横でも前後のページを横につなげる」と版を主語にした形に戻った（つながって見える、と同じこと）。**最後の文はリードの確認を待っている案**（下の「決まっていないこと」） |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 1.2.3 と同じ字（変えていない）。11 組とも「AI の訳・母語の人の確認はまだ・誤りを知らせてほしい」 |

審査メモ（`docs/store/review-note.txt`。3,935 バイト）:

| 段 | 判定 | △ の理由・見たこと |
| --- | --- | --- |
| サインイン不要 | ○ | 1.2.3 と同じ字 |
| What is new in 1.3 の 1 | ○ | 週と日のページが前後と横につながる・横にすべらせると隣の週や日・境目をまたいで書ける・またいだ線は中心のページに 1 本で保存（契約 D15）・ファイルと iCloud のレコードの形は同じ・古い版ではそのページにだけ出る・月と年は 1 ページずつ。日本語の要約の「保存の形は同じ。古い版では、またいだ線が片方のページにだけ出ます」と同じ |
| 同 2 | ○ | 設定の新しい節「ページ」にスイッチ 1 つ、既定はオン、端末ごと（契約 §3.14、`page.span`）。オフで 1.2.3 と同じ週と日のページ。要約の「設定 › ページ で切り替え」と同じ |
| 同 3 | ○ | 横につないだページを初めて開いたときの札、8 秒、端末ごと・種類ごとに 1 回（契約 §3.14） |
| 同 4 | ○ | 「全て消す」（この端末でもほかの端末でも）・「消して始める」で消した手書きが、開いているページ・取り消し・ページの取得から戻って iCloud へ送られることはもう無い。要約の「全て消した手書きが iCloud に戻りうる穴を直しました」と同じ |
| Unchanged の行 | △ | データ（データの収集なし）・購入・年齢区分・1.2.2 の年齢層の確認は同じ。handwriting storage が「手書きの保存方法」と読まれた（契約 §8.4 は「手書きの保存先（端末と本人の iCloud）」）。保存先は同じメモのサーバー無しの段に書いてあり、どちらの読みでも「変わらない」で意味は通る |
| 言語 | ○ | 1.2.3 と同じ字 |
| To test | ○ | 1.2.3 の字の後ろに 1.3 の確かめ方を足した。週のページを横にすべらせる（iPad は 1 本指、iPhone は 2 本指。iPhone は「指でも書く」が既定でオン、契約 §3.13）・2 つの週の境目をまたいで書く・設定 › ページ を試す（§8.4）。§8.4 の「日曜と月曜の境目」は、週の始まりが日曜の端末では週の境目が土曜と日曜になるので、両方を書いてある（書いた Claude の判断。§8.4 と同じ確かめ） |
| 購読 | ○ | 1.2.3 と同じ字 |
| TestFlight と審査のビルド | ○ | 1.2.3 と同じ字（1.2 の 6 で ○）。今回は題の「記録」を伏せずに渡した |
| サーバー無し | ○ | 1.2.3 と同じ字 |
| 6 つの URL | ○ | 1.2.3 と同じ字 |

決まっていないこと（判定には入れていない）:

- **4 つ目の点の最後の文**（「この版の iPad では、縦でも横でも、前後のページが横につながって見えます。」）は、**リードが外しました（2026-11-13）**。契約 §8.3 の「iPad での見え方の 1 文」は、古い版の iPad で、ページをまたいだ線のはみ出した部分が余白に見えるか紙の端で切れるか（§4.5、§6.5）のことで、この版の iPad の見え方の文ではありませんでした。また、iPad の横は CI の写真に無く、§11.3 の 8・9 の本人の確かめの前です。上の表の 4 の判定（○）は外す前の文のもので、外した後の 4 つ目の点は、残った 3 つの文の判定のままです。古い版の iPad の見え方が確かめられたら、その 1 文を足し、11 組を訳して、その文だけ元を見ない逆翻訳をします。
- **節の名前「ページ」**は、ストアの文と X の訳（`settings.page.header`）が今は同じ語です。どちらかを変えるときは両方を一緒に変えます。

### 1.3 の週のメモの文（新機能の文の 2 つ目の点と K-8 の句の案、2026-11-18）

元は `docs/store/source-ja/whatsnew.txt` の 2 つ目の点（[M7C_CONTRACT.md](../M7C_CONTRACT.md) §8.3 の固定の行「・週のページにも、24 時の下に自由メモができました。」。ja と同じ字）と、その行に K-8（契約 §6.2・§6.5 の「週の下のメモ」の行）の句を足した案（`docs/store/PROPOSALS_1_3.md` の 4「・週のページにも、24 時の下に自由メモができました（古い版の端末では見えませんが、消えてはいません）。」。本人の確認ページで選んでもらう）です。11 組（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・es-MX・es-ES・pt-PT）の訳は、文の書き手の Claude が書きました（14074ba）。R には各ロケールの訳の 2 つの文だけを渡し、日本語の元を見ずに訳し戻してもらいました。判定は、書き手とも R とも別の Claude です（1 回目と 2 回目は、また別の Claude）。母語の人の確認ではありません。逆翻訳の全文と R の注は `docs/i18n/back/store-<ロケール>.md` の「1.3 の週のメモの文」にあります。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しです（`locales.json` の `copyOf`）。

判定は 1.2 と同じ **○**（同じ意味）／**△**（言い回しの差。意味は同じ）／**×**（意味の違い、または元に無い読みを招く。直す）です。

**1 回目**: 2 つ目の点は 11 組とも ○。K-8 の案は ○ 7・△ 1（fr-FR）・× 3（ko・zh-Hans・zh-Hant）。× の 3 件は、括弧の「古い版の端末」の訳（이전 버전의 기기・旧版本的设备・舊版本的裝置）が「古い型の端末（機種）」とも読めることでした（R の注）。そう読むと「古い機種では見えない」という元に無い事実になるので、3 件を「古い版を使う端末」（이전 버전을 쓰는 기기・使用旧版本的设备・使用舊版本的裝置）に直しました（6ac0d1c）。

**2 回目**（直した 3 件の今の字だけを R にもう 1 回渡した。R は 1 回目の字・逆翻訳・日本語の元を見ていない）: ko は ○。zh-Hans・zh-Hant は、括弧は「旧バージョンを使っている端末」と読まれ、古い型の読みは出ませんでした（○）。ただ、括弧の前の「24 点以下」「24 點以下」を、R が 1 回目に続いてもう一度、位置の「下」より数の「24 時以下（24 時まで）」と読まれやすく、紙の下側という意味が伝わりにくいと挙げ、誤解の無い語として「24 点下方」を示しました。**最後の判定で、この点を × とし、zh-Hans・zh-Hant の 2 つ目の点（今の `whatsnew.txt`）と K-8 の案の両方を「24 点下方」「24 點下方」に直しました。** 最後の回なので、直した字は元を見ない逆翻訳を通していません（下の「決まっていないこと」）。**その後、リードが 11/18 に 3 回目として、直した 4 文（2 つ目の点と K-8 の案の zh-Hans・zh-Hant）だけを別の Claude に元を渡さずに訳し戻してもらい、4 文とも「24 時の下に」と読まれました（○。逆翻訳と注は `docs/i18n/back/store-zh-*.md` の「3 回目」の行）。**

1 回目の判定は、この点を ○ にしていました。アプリのトースト（`toast.eventBelowDay`「24 点以下的自由备忘栏不能创建日程」、1.2 で ○）が同じ字を使うことと、時刻はどれも 24 時以下なので時刻の幅として読むと意味をなさないことが理由で、母語の人に見てもらうときの候補にとどめていました。2 回目は別の R が別に読んで、同じ点を「読まれやすい」とより強く挙げました。新機能の文は「何が・どこに」できたかを伝える 1 行で、その「どこ」が「24 時までの欄」と読まれると元に無い事実になります。直しは 2 字（以下 → 下方）で、指すものは変わらず、どちらの読みでも元と同じ意味になる形です。案と今の 2 つ目の点は、括弧の前が 1 字も違わない形のままです。

2 つ目の点（今の `whatsnew.txt`）:

| ロケール | 1 回目 | 最後 | 理由・見たこと |
| --- | --- | --- | --- |
| en-US | ○ | ○ | 「」と「欄」が付いた（Free Notes area）。アプリの見出し（`paper.freeMemo`）と SUPPORT の言い方（the “Free Notes” area）に合わせた形で、指すものは同じ |
| zh-Hans | ○ | **直した**（24 点以下 → 24 点下方） | 「新しく加わりました」は「できました」と同じ意味。「24 点以下」は上のとおり、2 回目の判定で直した。「现在也在……新增了」が少しくどい（R の注）のは言い回しで、意味は同じなので変えていない |
| zh-Hant | ○ | **直した**（24 點以下 → 24 點下方） | zh-Hans と同じ |
| ko | ○ | ○ | 元と同じ。자유 메모 칸はアプリのトーストと同じ語 |
| fr-FR | ○ | ○ | 「sous 24:00」はアプリのトースト（1.2 で ○）と同じ字。「24 時未満」とも取れる・「24 h」が普通という R の注は、母語の人に見てもらうときの候補 |
| de-DE | ○ | ○ | 「unter 24:00」はアプリのトーストと同じ字。「24 時前」とも読める・「24:00 Uhr」が普通という R の注は、母語の人に見てもらうときの候補 |
| it | ○ | ○ | 「sotto le 24:00」はアプリのトーストと同じ字 |
| pt-BR | ○ | ○ | 「abaixo de 24:00」はアプリのトーストと同じ字（pt-PT は das）。「das」の方が自然という R の注は、母語の人に見てもらうときの候補 |
| es-MX | ○ | ○ | 元と同じ |
| es-ES | ○ | ○ | 元と同じ（es-MX と同じ字） |
| pt-PT | ○ | ○ | 「加わりました」（passam também a ter）は「できました」と同じ意味 |

K-8 の句を足した案（`PROPOSALS_1_3.md` の 4。括弧の前は上の 2 つ目の点と同じ字）:

| ロケール | 1 回目 | 2 回目 | 最後 | 理由・見たこと |
| --- | --- | --- | --- | --- |
| en-US | ○ | — | ○ | 古い版の端末では見えない・消えていない、が同じ。older version がアプリか OS か、消えていないのが欄か中身か、のあいまいさ（R の注）は、元の「古い版の端末」「消えてはいません」にも同じだけある。新機能の文の中なので、version はアプリの版と読める |
| de-DE | ○ | — | ○ | en と同じ。unter 24:00 は今の 2 つ目の点の字のまま |
| es-MX | ○ | — | ○ | no se eliminó は 5 つ目の点（no se eliminaron）と同じ形 |
| es-ES | ○ | — | ○ | no se ha eliminado は 5 つ目の点と同じ形 |
| fr-FR | △ | — | △ | restés（のまま）が足された。古い版の端末は、まだ新しくしていない端末のことなので同じ（11 の still と同じ扱い） |
| it | ○ | — | ○ | 元と同じ |
| ko | ×（이전 버전의 기기） | ○ | ○ | 1 回目: 「古い型の機器」とも読める（元に無い読み）ので「이전 버전을 쓰는 기기」に直した。2 回目: 「以前のバージョンを使っている端末」と読まれた。주 페이지の「주」が単独では「主」とも読めるという R の注は、24시・메모と並ぶ文の中では週と読め、今の 2 つ目の点・1 つ目の点（주 페이지와 일 페이지）・アプリの訳（주 페이지）と同じ語なので変えていない |
| pt-BR | ○ | — | ○ | 元と同じ。abaixo de 24:00 は今の 2 つ目の点の字のまま |
| pt-PT | ○ | — | ○ | 元と同じ |
| zh-Hans | ×（旧版本的设备） | 括弧は ○、「24 点以下」は × | **直した**（24 点以下 → 24 点下方） | 1 回目: 「古い型の端末」とも読めるので「使用旧版本的设备」に直した。2 回目: 括弧は「旧バージョンを使っている端末」と読まれた。「24 点以下」は上のとおり最後の判定で直した（今の 2 つ目の点も同じ直し） |
| zh-Hant | ×（舊版本的裝置） | 括弧は ○、「24 點以下」は × | **直した**（24 點以下 → 24 點下方） | zh-Hans と同じ（使用舊版本的裝置、24 點下方） |

決まっていないこと（判定には入れていない）:

- **zh-Hans・zh-Hant の「24 点下方」「24 點下方」**は、最後の判定で直した字です。リードが 11/18 に 3 回目の元を見ない逆翻訳に通し、4 文とも意味が合いました（○）。そのときの注（「24 点」より「24:00」が普通、K-8 の括弧の主語）は、母語の人に見てもらうときの候補です。
- **アプリのトーストの「24 点以下」「24 點以下」**（`toast.eventBelowDay`、`tools/l10n/translations/zh-Hans.json`・`zh-Hant.json`）は、この段の文の持ち物でないので変えていません。新機能の文と同じ読みのおそれがあるので、直すかはリードが決めます（直すなら訳のファイルと `build.py`、L10nTests）。リードの決定（11/18）: 今はそろえない。トーストは予定を作ろうとしたその場で出るので位置は取り違えにくい。母語の人に見てもらうときの候補に足す（[M7C.md](../M7C.md)「週のメモの作る段のリードの決定」の 4）。
- **fr・de・it・pt-BR の「sous・unter・sotto le・abaixo de 24:00」**も、1 回目の R が「24 時前・24 時未満とも読める」と挙げました（2 回目には回していない）。アプリのトースト（1.2 で ○）と同じ字で、判定は ○ のままです。zh と同じ考えで直すかは、母語の人の確認かリードの判断を待ちます。
- 新機能の文の **2 つ目の点に K-8 の句を足すか**は、本人の確認ページで選んでもらいます（週のメモの計画の決めどころ 8）。どちらを選んでも、上の判定の字のまま入れられます。

### 1.3 の H1 の点の新しい文と審査メモの直し（2026-11-19）

元は 2 つです。(1) `docs/store/source-ja/whatsnew.txt` の 4 つ目の点（ja と同じ字。[M7C_CONTRACT.md](../M7C_CONTRACT.md) §8.3 の H1 の行の文）「・1.2.4 の直しに続いて、ほかの端末で手書きを全て消したあと、この端末の画面に残っていた手書きが iCloud に戻ってしまうことがありうる問題も直しました。」。1.2.4（2026-11-19 公開）の 2 つ目の点が、1.3 の前の H1 の点（上の「1.3 の新機能の文と審査メモ」の 3）と同じ文と訳だった（1.2.4 では H4 の直しの点）ので 1.2.4 の公開の後に外し（92caae1）、1.2.4 に H1 の直しは入っていないので、リードの決定 (a)（[M7C.md](../M7C.md) の「main（1.2.4）の取り込みと新機能の文の H1 の点」）で、1.2.4 の文と食い違わない新しい文にして戻したものです（2c1fdf6）。(2) 審査メモ `docs/store/review-note.txt` の「What is new in 1.3」の直した 4 つの文（確認ページの文の仕事、M7C.md の「週のメモの見直しのリードの決定」の 4）について書き手が書いた日本語の意味と、日本語の要約です。

R には、11 組（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・es-MX・es-ES・pt-PT）の新しい点の 1 文と、審査メモの直した英語の 4 文だけを渡し、日本語の元を見ずに訳し戻してもらいました（前後の文は渡していない）。判定は、文を書いた Claude とも R とも別の Claude が、逆翻訳と日本語の元を照らしたものです。母語の人の確認ではありません。逆翻訳の全文と R の注は `docs/i18n/back/store-<ロケール>.md` の「1.3 の H1 の点の新しい文」と `store-review-note.md` の「1.3 の直し（2026-11-19）」にあります。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しです（`locales.json` の `copyOf`）。

判定は上と同じ ○／△／× です。とくに、(i) 1.2.4 で出した直しを 1.3 の新しい直しのように言っていないか、(ii) 手書きが消える（失われる）と読めないか、を見ました。

**× は 1 回目から 0 件でした。直した字はありません。** 新機能の文の新しい点は 11 組とも ○、審査メモの直した 4 つの文は ○ 2・△ 2 です。抜けた事実も、元に無い事実もありませんでした。(i) と (ii) に当たる読みは、どの文にもありませんでした。

機械で照らしたこと:

- 11 組とも、新しい点は「1.2.4 の直し」と「〜も」（also・auch・también・également・anche・도・也）を持ち、1.2.4 の直しに続く別の直しと読める形です。
- 「手書きを全て消した」の動詞は、92caae1 で外した前の H1 の点（上の 3 で ○）と同じ語で、アプリの「全て消す」（`settings.data.erase.all`）の訳の動詞とも同じです（erase・löschen・borrar・effacer・cancellare・지우다・apagar・抹掉・清除）。「手書き」の語も前の点と同じです。it は前の「dopo la cancellazione di」を「una volta cancellata」に、ko は「지웠을 때（消したとき）」を「지운 뒤（消したあと）」にしました（元の「消したとき」→「消したあと」と同じ替え方）。
- 新しい点で前の点から増えた語は、「1.2.4 の直しに続いて」「も」と「画面に」（on the screen・auf dem Bildschirm・en la pantalla・à l’écran・sullo schermo・화면에・na tela・no ecrã・屏幕上・螢幕上）だけです（de-DE などの語順の入れ替えと、上の it・ko の替え方を除く）。
- 審査メモの Erase All・Erase and Start・Undo・Free Notes は en の訳（`tools/l10n/translations/en.json`）と同じ語です。審査メモは 3,683 字・3,993 バイト（最後の改行を除く。`docs/store/README.md` の数え方）で、L-9 は ok です。

新機能の文の新しい点（4 つ目の点）:

| ロケール | 判定 | 理由・見たこと |
| --- | --- | --- |
| en-US | ○ | 逆翻訳は元とほぼ同じ字。Following が時の「後」とも「続き」とも読める（R の注）のは、元の「続いて」にも両方の読みがある。「iCloud に戻る」で何が困るか伝わりにくい（R の注）のは元と同じ書き方で、前の H1 の点と同じ（上の 3 で ○）。also で、1.2.4 の直しに足した直しと読める |
| de-DE | ○ | 元と同じ意味。landen（行き着く）・alle Handschrift・löschen と nachdem 節を文末に置く形（R の注）は、前の H1 の点と同じ字（上の 3 で ○。「再び iCloud に入る」も、手書きが iCloud に戻ること）。löschen はアプリの「全て消す」（Alles löschen）と同じ動詞 |
| es-MX | ○ | 元と同じ意味。「de la versión 1.2.4」が「バージョン 1.2.4 そのものを直したこと」とも読める（R の注）のは、元の「1.2.4 の直し」の「の」にも同じだけある。también があるので、どちらの読みでも「1.2.4 に続く別の直し」で、1.2.4 の直しを新しいとは言っていない。volver a iCloud と escritura a mano の繰り返しは前の H1 の点と同じ字 |
| es-ES | ○ | es-MX と同じ（se ha corregido） |
| fr-FR | ○ | 元と同じ意味。Dans la continuité de（〜の延長として）は、元の「続いて」の「続き」の意味。renvoyer vers iCloud（送り返す）と、文末の après… の形は前の H1 の点と同じ字。après… のかかり先（R の注）はどちらでも同じ意味 |
| it | ○ | 元と同じ意味。Dopo と una volta で「後」が 2 回（R の注）は、元の「続いて」「あと」と同じ数で言い回しの差。「バージョン 1.2.4 自体が直された後」の読みは es-MX と同じ扱い（anche） |
| ko | ○ | 元とほぼ同じ字。해요체（R の注）は 1〜3・5 つ目の点と同じ文体 |
| pt-BR | ○ | 元と同じ意味。Após と depois que（R の注）は it と同じ扱い。「バージョン自体の修正」の読みは es-MX と同じ扱い（também）。escrita à mão の繰り返しは前の H1 の点と同じ字 |
| pt-PT | ○ | pt-BR と同じ。noutro・ecrã は本国の語 |
| zh-Hans | ○ | 元とほぼ同じ字（继…之后＝「続いて」、也＝「も」）。「回到 iCloud」（R の注）は前の H1 の点と同じ字 |
| zh-Hant | ○ | zh-Hans と同じ（繼…之後、也、清除・這部裝置・螢幕） |

審査メモの直した文（`docs/store/review-note.txt` の「What is new in 1.3」）:

| 文 | 判定 | 理由・見たこと |
| --- | --- | --- |
| 1 の 2 つ目の文「It is saved whole on the page holding its center (same file and iCloud record format); older versions show it on that page only.」 | △ | 中心のあるページにまるごと保存される・ファイルと iCloud のレコードの形は同じ・古い版ではそのページにだけ出る、の 3 つが元と同じ。主語が「そのような線は」（前の字は Such a stroke）から It になった（4,000 バイトに入れるため詰めた）。メモの中では直前の節の a stroke（線は境目をまたげる）を指し、「中心を持つページにまるごと保存される」は線にしか当たらないので、ほかのものと取り違える読みは出にくい（R は前後を見ずに読んだので「何を指すか分からない」と書いた）。same … format が何と同じか書いていない（R の注）のは、元の「形は同じ」と前の字（in the same … format）も同じで、前と同じ形と読む |
| 2 の 2 つ目の文「Off shows one page at a time as before.」 | ○ | オフにすると、前のとおり 1 ページずつ表示する。元と同じ。Off が主語の短い文（R の注）は、同じ段の前の文の one switch を受ける（前の字 Off gives … も同じ形）。「前のとおり」は 1 ページずつ出ることを言い、スイッチがオフでも出る週のメモ（4）と食い違わない |
| 4「Week pages now also have Free Notes below 24:00, like day pages since 1.1, even with the switch off.」 | △ | 週のページにも、日のページ（1.1 から）と同じく 24 時の下に自由メモができた・スイッチがオフでも出る、が元と同じ。the switch は 2 のスイッチ（R は前後を見ていない）。even with the switch off が day pages since 1.1 にかかるとも読める（R の注）が、like day pages since 1.1 は前後のコンマで挟んだ挿入句で、普通の読みでは文の本体（週のページにある）にかかる。日のページにかけて読んでも、日の自由メモもスイッチに関わらず出るので、元に無い事実にはならない |
| 5「Screen-side fixes after 1.2.4's sync fixes: handwriting erased with Erase All (on any device) or Erase and Start can no longer come back via the open page or Undo and be sent to iCloud again.」 | ○ | 1.2.4 の同期の直しに続く画面の側の直し・「全て消す」（どの端末でも）と「消して始める」・開いているページと取り消しから戻って iCloud へもう一度送られることはなくなった、が元と同じ。1.2.4 で直したページの取得（H4）は挙げていない（(i)）。Erase and Start が何か分からない（R の注）のはアプリのボタンの名前で、en の訳と同じ語。(on any device) が Erase All だけにかかる読みは、元の（どの端末でも）の位置と同じ。「戻ってから送られる」一連の流れと読む読みも元と同じ |

日本語の要約（R には渡していない。英語の段と照らした）: 1 つ目の文の「（古い版では片方のページにだけ出ます）」は、「、またいだ線が」を外したので主語が書いていないが、すぐ前の「境目をまたいで書けます」から、またいで書いた線のことと読める（英語の 1 と同じ）。「週にも 24 時の下の自由メモ。」は 4 と、「1.2.4 に続き、全て消した手書きが画面から iCloud に戻りうる穴を直しました。」は 5 と同じ（要約なので「消して始める」と取り消しは省いた）。どれも (i) と (ii) に当たる読みは無い。

決まっていないこと（判定には入れていない）:

- 新しい点の R の注の言い回し（de-DE の landen・alle Handschrift、es・it・pt の語や「後」の繰り返し、zh の「回到 iCloud」で何が困るか）は、母語の人に見てもらうときの候補です。どれも前の H1 の点（上の 3 で ○）と同じ字のところです。
- 審査メモの 1 の It（前の字は Such a stroke）は、バイトの余り（今 7 バイト）が 9 バイト以上になったら戻す候補です。4 は、バイトの変わらない語順の替え（even with the switch off を 24:00 の後へ）が、次に審査メモを直すときの候補です。

`lint.py`（L-1〜L-14。L-9 は 12 ロケールで ok）・`build.py --check`・`baseline.py --check` は、この記録の後の字で 3 つとも終了 0 です。

### 1.4 の店の文（新機能の文の行・審査メモの 1.4 の段・SUPPORT の Duo の文、2026-11-20）

元は 3 つです。(1) 新機能の文の 5 つの行（[M7D_CONTRACT.md](../M7D_CONTRACT.md) §8.1 の行 1 案 A・行 1 案 B・行 2・行 3・行 4。条件で使う行を選び、この順に並べる）と、その 11 組の訳（役 X、`docs/store/PROPOSALS_1_4.md` §1、10c504a）。(2) 審査メモ `docs/store/review-note.txt` の「What is new in 1.4」の段と、条件で替わる英語の文（(2) の案 B、確かめ方の任意の案、(3) の 2 つ目の文の替え文。役 N、`PROPOSALS_1_4.md` §3、e123b4c）。日本語の元は契約 §8.3 と、審査メモの日本語の要約です。(3) `docs/SUPPORT.en.md` の Duo の文（案 A・案 B）と Apple Pencil の文（条件が満ちたときだけ入れる。まだ入れていない）。日本語の元は契約 §8.4 と `docs/SUPPORT.md` の同じ文です。

R には、訳の字（`PROPOSALS_1_4.md` §1 の「訳」の欄の 11 組 × 5 行）と N の英語の文だけを渡し、日本語の元・§1.0 の訳の決まり・行の条件・このファイルを見ずに訳し戻してもらいました。判定は、訳を書いた Claude（X・N）とも R とも別の Claude（J）が、逆翻訳と日本語の元を照らしたものです。母語の人の確認ではありません。逆翻訳の全文と R の注は `docs/i18n/back/store-1_4.md` にあります（行ごとに作った文なので、ロケールごとのファイルに節を足さず、1 つにまとめました）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しです（`locales.json` の `copyOf`）。訳についての 1 行は 1.3 と同じ字（上の「1.3 の新機能の文と審査メモ」で ○）なので、R に渡していません。

判定は 1.3 と同じ **○**（同じ意味）／**△**（言い回しの差。意味は同じ）／**×**（意味の違い、または元に無い読みを招く。直す）です。とくに、(i) 無い改善や確かめていない動きを言っていないか（契約 §8.1、R1_2_2.md:694）、(ii) K-8 の句（古い版の端末での見え方。契約 §5.2 で 1.4 は入れない）が無いか、(iii)「指でも書く」がアプリの `toolbar.fingerToggle` の訳と同じ字か、を見ました。

**1 回目は × 6 件でした。** どれも行 1 案 A の 2 つ目の文で、es-ES・es-MX・fr-FR・it・pt-BR・pt-PT です。「中断なく」（sin interrupciones・sans interruption・senza interruzioni・sem interrupção。R の注でも、元に無い語として挙がった）が、開閉の間も書くことが途切れないと読めます。元の「そのまま書き続けられます」は、開いても閉じても同じページと線のまま続けて書けることで、書きながら閉じたときに書きかけの 1 本が消えることがある（契約 §4.9 の 3、確かめ表の行 25）のと食い違いません。「中断なく」はそれと食い違い、(i) の無い改善を言うことになるので × にしました。pt-BR・pt-PT は、加えて「Ao abrir ou fechar o dispositivo」（開いたり閉じたりするとき）が開閉の最中と読まれました。6 件は J が直し（下の「× と直した訳」）、直した字だけを 2 回目の R に渡しました。**2 回目は 6 件とも ○ で、× は残っていません**（下の「2 回目」）。ほかの行と、審査メモ・SUPPORT の文は 1 回目から × 0 で、直した字はありません。(ii) と (iii) に当たる字は、1 回目から 0 件です。

結果（1 回目）:

| 言語 | ○ | △ | × |
| --- | --- | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | 4 | 1 | 0 |
| de-DE | 4 | 1 | 0 |
| es-ES | 3 | 1 | 1 |
| es-MX | 3 | 1 | 1 |
| fr-FR（fr-CA も） | 3 | 1 | 1 |
| it | 3 | 1 | 1 |
| ko | 4 | 1 | 0 |
| pt-BR | 3 | 1 | 1 |
| pt-PT | 3 | 1 | 1 |
| zh-Hans | 4 | 1 | 0 |
| zh-Hant | 3 | 2 | 0 |
| 新機能の文の計（11 組 × 5 行） | 37 | 12 | 6 |
| en の審査メモ（1.4 の段 5 つと、条件で替わる文 3 つ） | 5 | 3 | 0 |
| en の SUPPORT（Duo の文の 2 案と Apple Pencil の文） | 3 | 0 | 0 |

結果（2 回目の後。最後）:

| 言語 | ○ | △ | × |
| --- | --- | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | 4 | 1 | 0 |
| de-DE | 4 | 1 | 0 |
| es-ES | 4 | 1 | 0 |
| es-MX | 4 | 1 | 0 |
| fr-FR（fr-CA も） | 4 | 1 | 0 |
| it | 4 | 1 | 0 |
| ko | 4 | 1 | 0 |
| pt-BR | 4 | 1 | 0 |
| pt-PT | 4 | 1 | 0 |
| zh-Hans | 4 | 1 | 0 |
| zh-Hant | 3 | 2 | 0 |
| 新機能の文の計（11 組 × 5 行） | 43 | 12 | 0 |
| en の審査メモ（1.4 の段 5 つと、条件で替わる文 3 つ） | 5 | 3 | 0 |
| en の SUPPORT（Duo の文の 2 案と Apple Pencil の文） | 3 | 0 | 0 |

機械で照らしたこと（J。直した後の字で。2 回目の後にもう一度照らし、同じ結果）:

- 行 2 の「指でも書く」は、11 組ともアプリの `toolbar.fingerToggle` の訳と同じ字です（`tools/l10n/translations/<言語>.json`。pt-PT はアプリの pt-BR の語。`PROPOSALS_1_4.md` §2.3 の表）。審査メモと `SUPPORT.en.md` の Draw with Finger は en の訳と、`SUPPORT.md` の「指でも書く」は ja と同じ字です。
- K-8 の句（older version・ältere・versión anterior・version précédente・versione precedente・versão anterior・이전 버전・旧版・舊版、not deleted などの「消えていない」の語）は、11 組の 5 行のどれにもありません。審査メモの 1.4 の段と SUPPORT の新しい文にもありません。
- 「中断なく」の語（interrup・unterbrech・중단・中断・不间断 など）は、直した後の字にありません。
- 字数: 直した 6 つで、いちばん長い組み合わせ（案 A ＋ 行 2 ＋ 行 3 ＋ 行 4）が es-ES 694 → 683、es-MX 685 → 674、fr-FR 723 → 716、it 672 → 667、pt-BR 656 → 658、pt-PT 671 → 673 になりました（`PROPOSALS_1_4.md` §2.2。数え方は L-9 と同じ）。どれも 4,000 字に入ります。既定（案 B ＋ 行 3）の字は変わりません。

新機能の文の 1 回目の判定（判定の並びは `PROPOSALS_1_4.md` の表の順。en-US・de-DE・es-ES・es-MX・fr-FR・it・ko・pt-BR・pt-PT・zh-Hans・zh-Hant。行 1 案 A の × の 6 つは、直した字が下の「2 回目」で ○）:

| 行 | 元の日本語 | en-US | de-DE | es-ES | es-MX | fr-FR | it | ko | pt-BR | pt-PT | zh-Hans | zh-Hant | 理由・見たこと |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 行 1 案 A | ・iPhone Duo の大きな画面いっぱいに表示されるようになりました。開いても閉じても、そのまま書き続けられます。 | ○ | ○ | × | × | × | × | ○ | × | × | ○ | ○ | ○ の 5 組は「大きな画面いっぱい（全体・全画面）に表示・開いても閉じてもそのまま書き続けられる」が元と同じ。en の it は iPhone Duo と読むのが自然（R の注。アプリと読む余地は少しあるが、開いて閉じるのは端末で、閉じたのに書き続けられるとは読みにくい）。just keep writing・einfach weiterschreiben・그대로 계속・直接继续书写 は元の「そのまま」。ko の 쓰다 が「使う」とも読める（R の注）のは、どちらの読みでも開閉の後に続けられることで、元に無い事実にはならない。× の 6 組は上のとおり「中断なく」（pt-BR・pt-PT は「開いたり閉じたりするときも」も）。1 つ目の文は 11 組とも元と同じ。閉じたとき（外側の画面）の見え方を言っていない（R の全体の注）のは、元も同じ |
| 行 1 案 B | ・iPhone Duo の大きな画面に合わせて表示するようにしました。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 11 組とも「iPhone Duo の大きな画面に合わせて表示（レイアウト）を調整する」。de・es・fr・it・pt は主語が「表示」（Darstellung・visualización・affichage・visualizzazione・exibição・apresentação）、en は「アプリがレイアウトを」で、どちらも元の「表示するようにしました」と同じこと。pt-PT の passa a（〜するようになる）の現在形は、1.3 の passam também a ter と同じ扱い |
| 行 2 | ・iPhone Duo では iPad と同じように、Apple Pencil で書き、指で紙を動かします（iOS 27.2 以降）。指でも書きたいときは、ツールバーの「指でも書く」をオンにしてください。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | 11 組とも元と同じ。en・de・es・pt で本文の「書く」と切り替えの名前の動詞が違う（Draw・zeichnen・Dibujar・Traçar。R の注）のは、アプリの `toolbar.fingerToggle` の訳の字そのもので（契約 §8.1 の指定。画面に出る名前と同じ）、2 つ目の文もアプリの初めての案内（`onboarding.pen.text`）の訳の字。it の切り替えの名前 Scrivi（tu の命令形）と本文の Lei の違い（R の注）も同じ理由。es・it・pt-PT の主語の無い 3 人称は丁寧の形（GLOSSARY §1）で、R も人が書くと読んだ。「（iOS 27.2 以降）」が 2 つ目の文にもかかるか分からない（R の全体の注）のは、元の括弧の位置と同じ |
| 行 3 | ・iOS 27 の新しい開発環境に移りました。iPad とほかの iPhone での使い方は変わりません。 | △ | △ | △ | △ | △ | △ | △ | △ | △ | △ | △ | 11 組とも「ほかの iPhone」が「ほかの iPhone の機種」（models・Modelle・modelos・modèles・modelli・모델・机型・機型）に戻った。Duo でない iPhone のことだと分かるように X が足した語（`PROPOSALS_1_4.md` §1.0）で、元の「ほかの iPhone」が指すものと同じ。en・de の「iOS 27 向け」（for）、de の受け身、es-MX の単純過去は言い回し。ko・zh が何を移したか書いていない（R の注）のは元も同じ |
| 行 4 | ・中国の 2027 年の祝日を、発表された休みに合わせました。 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | △ | 11 組とも「中国の 2027 年の祝日を、発表された休み（の日・日程）に合わせた」。en の updated to match は「合わせて更新」で同じこと。zh の 放假安排 は政府の休みの日程（振替を含む。R の注）で、元の「発表された休み」と同じ。zh-Hant の 假日 は「休日」とも読める広い語（R の注）だが、用語集（GLOSSARY §2）の zh-Hant の「祝日」の語で、アプリの「表示する祝日」（顯示的假日）と同じ字なので △ |

× と直した訳（行 1 案 A。1 つ目の文は変えていない）:

| ロケール | 前の字（1 回目に R が読んだ字） | 今の字（J が直した字。2 回目で ○） | 1 回目の逆翻訳（2 つ目の文） | 直した所 |
| --- | --- | --- | --- | --- |
| es-ES・es-MX | • Ahora la app ocupa toda la pantalla grande del iPhone Duo. Tanto si lo abre como si lo cierra, puede seguir escribiendo sin interrupciones. | • Ahora la app ocupa toda la pantalla grande del iPhone Duo. Tanto si lo abre como si lo cierra, puede seguir escribiendo sin más. | それを開いても閉じても、途切れることなく書き続けられます。 | sin interrupciones（中断なく）→ sin más（そのまま・それだけで）。en の just と同じ「そのまま」の語 |
| fr-FR（fr-CA も） | • L’app occupe désormais tout le grand écran de l’iPhone Duo. Que vous l’ouvriez ou le fermiez, vous pouvez continuer à écrire sans interruption. | • L’app occupe désormais tout le grand écran de l’iPhone Duo. Que vous l’ouvriez ou le fermiez, vous pouvez simplement continuer à écrire. | それを開いても閉じても、中断せずに書き続けられます。 | sans interruption を外し、simplement（そのまま）を動詞の前に |
| it | • Ora l’app occupa tutto il grande schermo di iPhone Duo. Che lo apra o lo chiuda, può continuare a scrivere senza interruzioni. | • Ora l’app occupa tutto il grande schermo di iPhone Duo. Che lo apra o lo chiuda, può semplicemente continuare a scrivere. | それを開いても閉じても、中断なく書き続けられます。 | senza interruzioni を外し、semplicemente（そのまま）を動詞の前に |
| pt-BR | • Agora o app ocupa toda a tela grande do iPhone Duo. Ao abrir ou fechar o dispositivo, você pode continuar escrevendo sem interrupção. | • Agora o app ocupa toda a tela grande do iPhone Duo. Mesmo que você abra ou feche o dispositivo, pode simplesmente continuar escrevendo. | デバイスを開いたり閉じたりするときも、中断なく書き続けられます。 | sem interrupção を外し simplesmente に。Ao abrir ou fechar（開いたり閉じたりするとき）を Mesmo que … abra ou feche（開いても閉じても）に |
| pt-PT | • A aplicação passa a ocupar todo o ecrã grande do iPhone Duo. Ao abrir ou fechar o dispositivo, pode continuar a escrever sem interrupção. | • A aplicação passa a ocupar todo o ecrã grande do iPhone Duo. Mesmo que abra ou feche o dispositivo, pode simplesmente continuar a escrever. | デバイスを開いたり閉じたりするときも、中断なく書き続けられます。 | pt-BR と同じ直し（você は書かない。pt-PT の 1.3 の文と同じ） |

2 回目（直した 6 つの字だけ、2026-11-20）: 上の「今の字」の 6 つ（行 1 案 A の全文。fr-CA は fr-FR と同じ字）だけを、id と訳だけで R に渡しました。前の字・1 回目の逆翻訳・日本語の元・ほかの行・このファイルは渡していません。逆翻訳の全文と R の注は `docs/i18n/back/store-1_4.md` の「2 回目」です。**6 つとも ○ で、× は残っていません。** 1 回目の × の理由だった「中断なく」と、開閉の最中（開いたり閉じたりするとき）の読みは、どれにも出ませんでした。(i) の無い改善と (ii) の K-8 の句も、どれにもありません。6 つに共通する R の注「閉じたときにどの画面で書くのかは書かれていない」は、元も書いていない（1 回目の R の全体の注と同じ。閉じたときの見え方は審査メモ (2) と SUPPORT の Duo の文が言う）ので、元と同じです。

| ロケール | 2 回目の逆翻訳（元を見ない） | 判定 | 理由・見たこと |
| --- | --- | --- | --- |
| es-ES | • これからは、アプリが iPhone Duo の大きな画面全体に表示されます。開いても閉じても、そのまま書き続けられます。 | ○ | 元とほぼ同じ字。「これからは」（Ahora。R の注で「前より変わったこと」）は元の「表示されるようになりました」、「画面全体」は「画面いっぱい」。sin más は「そのまま」と読まれた（R の注「特に何もせず、そのまま」）。lo は端末（iPhone Duo）と読まれた。usted は GLOSSARY §1 の丁寧さ |
| es-MX | • これからは、アプリが iPhone Duo の大きな画面全体に表示されます。開いても閉じても、そのまま書き続けられます。 | ○ | es-ES と同じ字・同じ逆翻訳。メキシコ向けとしても不自然でない（R の注） |
| fr-FR（fr-CA も） | • アプリは今後、iPhone Duo の大きな画面全体を使うようになりました。開いても閉じても、そのまま書き続けることができます。 | ○ | 元と同じ意味。désormais と「使うようになりました」は元の「ようになりました」。simplement は「そのまま」。l’ が文法上アプリとも取れる（R の注）が、le fermiez の男性形から端末と読まれた（1 回目の R の読みと同じ） |
| it | • これで、アプリが iPhone Duo の大きな画面全体を使うようになりました。開いても閉じても、ただそのまま書き続けられます。 | ○ | 元と同じ意味。semplicemente の「ただそのまま」は、en の just（1 回目で ○。R は「ただ書き続ければよい」とも読めると書いた）と同じ扱いで、無い改善は言っていない。lo が schermo（画面）も指せる（R の注）が、Duo では画面を開け閉めするのは端末を開け閉めするのと同じ動きなので、どちらの読みでも元に無い事実にはならない。Lei は 1 回目と同じ |
| pt-BR | • これからは、アプリが iPhone Duo の大きな画面全体に表示されます。端末を開いても閉じても、そのまま書き続けられます。 | ○ | 元と同じ意味。Mesmo que は「開いても閉じても」と読まれ（R の注「たとえ〜しても」の譲歩）、1 回目の「開いたり閉じたりするときも」の読みは出なかった。o dispositivo で開け閉めするものがはっきりしている。simplesmente は「そのまま」 |
| pt-PT | • アプリは、iPhone Duo の大きな画面全体を使うようになります。端末を開いても閉じても、そのまま書き続けられます。 | ○ | 元と同じ意味。passa a の現在形は「使うようになります」と読まれ、すでに変わったともこれから変わるとも読める（R の注）。新機能の文の中なのでこの版での変化と読め、行 1 案 B の pt-PT（1 回目で ○）と 1.3 の passam também a ter と同じ扱い。Mesmo que と simplesmente は pt-BR と同じ。ecrã・aplicação は本国の語（R の注） |

審査メモ（en。`docs/store/review-note.txt` の「What is new in 1.4」と `PROPOSALS_1_4.md` §3 の条件で替わる文。元は契約 §8.3 の (1)〜(4)）:

| 段 | 判定 | 理由・見たこと |
| --- | --- | --- |
| 見出し What is new in 1.4 | ○ | 「1.4 の新しい点」。1.3 の見出しと同じ形 |
| (1) | ○ | Xcode 27.2（iOS 27.2 SDK）で作った・対応する最小の iOS は 17.0 のまま、が §8.3 (1) と日本語の要約と同じ |
| (2) 案 A（今のファイル） | ○ | 端末の種類でなく窓の大きさで決める・Duo では内側でも外側でも画面いっぱい・開閉に追う・ページと手書きはそのまま・確かめ方（週のページを開き、開いて閉じる）が §8.3 (2) と同じ。何が調整されるか書いていない（R の注）のは、前の文の layout を受ける。the page … stay the same の 2 つの読み（R の注）は、元の「ページと手書きはそのまま」にも同じだけある。確かめ方に「iPhone Duo で」が無いのは、同じ段の Duo の話の中で the device が Duo と読めるため |
| (3) | △ | §8.3 (3) の中身（Duo では iPad と同じ・Apple Pencil（USB-C、iOS 27.2 以降）で書き指で紙を動かす・Pencil の触れか折り目で Draw with Finger をオフ・1.3 から更新した端末は Pencil の触れだけ・機種名も窓の大きさも読まない・ツールバーのスイッチで戻せる）が全部ある。first（初めて）は §8.3 の字に無い語だが、§4.8 の決め方の表（オフへ（1 回））のとおりで、一度だけの動きという R の読みは本当の動きと同じ。Pencil が「書く」と道具が主語の形は言い回し。USB-C と iOS 27.2 以降のかかり先（R の注）は §8.3 の括弧と同じ。折り目の句が `PencilPhone.usesHinge` に左右されることは下の「決まっていないこと」 |
| (4) | △ | 新しい画面の文は無い・データ（データの収集なし）・手書きの保存・購入・年齢区分（新しい 2 問はどちらも No）は変わらない、が §8.3 (4) と同じ。handwriting storage が「手書きの保存」と読まれ、契約の「保存先」とまでは言っていない（1.3 の Unchanged の行と同じ △。保存先は同じメモのサーバー無しの段にある）。4+ は契約 §9.5 のとおり（4+ のまま）。2 問の名前の and が重なって区切りが読みにくい（R の注）のは言い回しで、both new questions から 2 つと読まれた |
| (2) 案 B（§3.2） | ○ | §8.3 の「案 B のときは (2) の『開閉に追う』を『幅に合わせる』に」のとおり。its width は画面の幅と読まれた（R の注）。「いっぱい」と「幅に合わせる」の重なり（R の注）は、案 B の日本語の要約（画面いっぱいに出て幅に合わせます）にも同じだけある。確かめ方が今も開閉を求める（R の注）のは訳の違いではなく、§8.3 のとおりに句だけ替えたため（N が §3.2 にリードの決めることとして書いた。下の「決まっていないこと」） |
| 確かめ方の任意の案（§3.2） | ○ | 「内側の画面と外側の画面で週のページを開く」。§3.2 の日本語の説明と同じで、開閉の操作を言わない（R の読みのとおり）。契約に無い文なので、使うかはリードが決める |
| (3) の 2 つ目の文の替え文（§3.4） | △ | Apple Pencil の触れを見たら Draw with Finger をオフにする、が §8.3 (3) から折り目を外した形と同じ。first は (3) と同じ扱い。that iPhone は (3) の 1 つ目の文の iPhone Duo を受ける（R は前後を見ずに読んだので「この文だけでは分からない」と書いた） |

日本語の要約（R には渡していない。英語の段と照らした）: 「Xcode 27.2（iOS 27.2 SDK）で作り、対応は iOS 17.0 からのまま。」は (1) と、「レイアウトは窓の大きさで決め、iPhone Duo では内側・外側の画面いっぱいに出て開閉に追います。」は (2) 案 A と、「Duo では iPad と同じく Apple Pencil で書き、指で紙を動かします。」は (3) の 1 つ目の文と、「新しい画面の文は無し。」は (4) と同じ。後ろの「データ・購入・年齢区分は同じ。…」は 1.3 の字のまま。案 B の要約の「幅に合わせます」は (2) 案 B と同じ。(i) の無い改善と (ii) の K-8 の句は、英語にも要約にも無い。

SUPPORT（en。`docs/SUPPORT.en.md` の「Can I use it on iPhone or Mac?」に足す文）:

| 文 | 元の日本語 | 渡した英語 | 逆翻訳（元を見ない） | 判定 | 理由・R の注 |
| --- | --- | --- | --- | --- | --- |
| Duo の文 案 A（今のファイル） | iPhone Duo では、開いた大きな画面いっぱいに、閉じたときは外側の画面に合わせて表示します（1.4 から）。 | On iPhone Duo, the App fills the large screen when the device is open, and fits the outer screen when it is closed (from version 1.4). | iPhone Duo では、デバイスを開いているときは、本アプリは大きな画面いっぱいに表示されます。閉じているときは外側の画面に合わせます（バージョン 1.4 から）。 | ○ | 開いたときは大きな画面いっぱい・閉じたときは外側の画面に合わせる・1.4 から、が同じ。「バージョン」は from version 1.4 の読みで、1.3 の SUPPORT の「1.3 から」（11 で ○）と同じ形。the App は規約で決めた語「本アプリ」と読まれた（R の注。同じ文書の書き方） |
| Duo の文 案 B（§3.2） | iPhone Duo では、画面の幅に合わせて表示します（1.4 から）。 | On iPhone Duo, the App fits the width of the screen (from version 1.4). | iPhone Duo では、本アプリは画面の幅に合わせます（バージョン 1.4 から）。 | ○ | 同じ。内側・外側のどちらの画面か言わない（R の注）のは元も同じ |
| Apple Pencil の文（§3.3。まだ入れていない） | iPhone Duo では iPad と同じように、Apple Pencil（USB-C、iOS 27.2 以降）で書き、指で紙を動かします。指でも書きたいときは、ツールバーの「指でも書く」をオンにしてください。 | On iPhone Duo, as on iPad, you write with Apple Pencil (USB-C, iOS 27.2 or later) and move the paper with your finger. If you also want to write with your finger, turn on “Draw with Finger” in the toolbar. | iPhone Duo では、iPad と同じように、Apple Pencil（USB-C、iOS 27.2 以降）で書き、指で紙を動かします。指でも書きたい場合は、ツールバーの「Draw with Finger（指で描く）」をオンにしてください。 | ○ | 元と同じ。Draw with Finger はアプリの en の訳（`toolbar.fingerToggle`）と、同じ節の前の文の字（R の注の「書く」と「描く」の違いは行 2 と同じ扱い）。USB-C・iOS 27.2 以降のかかり先（R の注）は元の括弧と同じ |

決まっていないこと（判定には入れていない）:

- **審査メモ (2) の案 B の確かめ方**（「To check: open a week page, then open and close the device.」）は、案 B（開閉を確かめられなかったとき）でも開閉を審査の人に試してもらう形です（R も「今も開閉を求めています」と挙げた）。訳の違いではないので判定は ○ のままで、替えるかは N が `PROPOSALS_1_4.md` §3.2 に書いたとおりリードが決めます。替えるときの任意の案は 1 回目で ○ なので、そのまま入れられます。
- **審査メモ (3) の折り目の句**は、`PencilPhone.usesHinge` が false のまま出すと本当でなくなります（N の §3.4）。替え文は 1 回目で △（意味は同じ）なので、リードが決めればそのまま入れられます。
- 母語の人に見てもらうときの候補（直さない）: en・de・es・pt の切り替えの名前の動詞（Draw・zeichnen・Dibujar・Traçar）と本文の「書く」の違い、it の切り替えの名前（tu の命令形）と本文の Lei（どれもアプリの画面の字で、変えるならアプリの訳から）、en の行 1 案 A の it の指す先、ko の 쓰다（書く・使う）、zh-Hant の 假日、審査メモ (4) の 2 問の名前の and の重なり。2 回目の R の注から、行 1 案 A の fr の l’（文法上アプリとも取れる）と it の lo（画面とも取れる）の指す先、pt-PT の passa a の時（すでに変わったか、これから変わるか）。

`lint.py`（L-1〜L-14）は、この記録の後の字で終了 0 です（2 回目の記録の後にも走らせ、終了 0。`PROPOSALS_1_4.md` と `store-1_4.md` は L-9 の見る欄ではない。`review-note.txt` と SUPPORT の字はこの節で変えていない）。

## 5. 英語の 3 文書（`docs/TERMS.en.md`・`PRIVACY.en.md`・`SUPPORT.en.md`）

元は日本語の 3 文書（§11.3 の T-1〜T-9・P-1〜P-4・S-1〜S-6、§10.4 の FAQ、1.1.1 の文を含む）、逆翻訳は `docs/i18n/back/legal-en.md` です。全文を節ごとに照らしました。**× は 0 件です。** 価格・試用・解約・撤回の権利（最初の契約だけ、提供が始まるとなくなることがある、手続きは Apple）・準拠法と EU の消費者の裁判所・メールの扱い（Gmail、AI）・GDPR の権利・十分性の決定の範囲は、元と同じ意味でした。

| 場所 | 判定 | 理由 |
| --- | --- | --- |
| 解約などの道（TERMS 第 5 条、PRIVACY 第 9 節、SUPPORT の FAQ） | △ | 「設定 ›「Apple Account」› …（17 は Apple ID）」を「設定 > お名前（Apple Account。17 では Apple ID と呼ぶ）> …」に。Apple の英語の記事の手順の語（GLOSSARY の 3） |
| 冒頭の「翻訳です。日本語版が優先します」、末尾の AI の英訳の 1 文 | △ | 元に無い文。§6.4・§6.1 の 6 の指定 |
| SUPPORT の連絡先「日本の 1 人の開発者。英語か日本語で。機械翻訳で数営業日」、Apple の 118428 の案内 | △ | 元に無い文。§6.4 の指定 |
| SUPPORT の「翻訳について」、python-holidays の著作権表示と許諾文 | △ | 元に無い節。§6.1・§6.4 の指定（英語のサポートページに書く） |
| SUPPORT の言語の FAQ | △ | 元の「端末の表示が英語のときは Settings › …」を、英語のページでは「日本語の端末では「設定」› …」に入れ替えた（読み手が逆なので） |
| PRIVACY の Apple のプライバシーポリシーの URL | △ | 元の日本語版の URL を、英語の版 `apple.com/legal/privacy/` に（第 6 節） |
| お知らせの「Month DD」 | △ | 日付はまだ入らない（S-5。W の `check-legal` が見る。公開の日にリードが入れる、§11.1 の順 5） |
| 画面の名前 | ○ | Import from the Web Version・Holidays to Show・Week Starts On・Draw with Finger・Page with the Most Strokes などが `translations/en.json` の値と同じ（機械で照らした） |

## 6. 審査メモの TestFlight と審査のビルドの段落

`docs/store/review-note.txt` の次の段落は、中に日本語の「記録」があるので、R の 1 回目の手順（かな・漢字を含む行を飛ばす）で飛ばされました。R の 2 回目で訳し戻しました（`docs/i18n/back/store-review-note.md` の 9。「記録」の字は伏せて読んでいます）。

> In TestFlight and App Review builds (sandbox receipt) only, touching and holding Settings > About > Version opens a log sheet titled 「記録」 (in Japanese in every language) …

**判定は ○ です。** 逆翻訳の全文を英文と日本語の要約（「審査用のビルドでは「バージョン」の長押しで、開発者に送る動作の記録（書いた中身・日付・個人の情報なし）が開きます」）に照らしました。ビルドの限定（TestFlight と審査だけ、App Store のビルドには出ない）、長押しの場所、自動では送らないこと、中身の一覧、手書きの中身と日付と個人の情報が入らないことが合っています。R は「長押し」の語が合格の条件だと知って書いているので（M7B.md の R2 の節）、語の有無でなく全文で見ました。

## 7. R が引っかかった語の判定

R が元を見ずに「訳し戻すときに引っかかった」と申し送った語です。

| キー | 言語 | 訳 | 判定 | 理由 |
| --- | --- | --- | --- | --- |
| `toolbar.tool.marker` | es・pt-BR | Marcar | △ | 幅（F-12。Marcador は 47.8 pt で上限 47.5 pt を超える）。道具の並びの中ではマーカーと読める |
| `toolbar.width.thin` | fr | Fin | △ | Moyen・Épais と並ぶので太さと読める |
| `selection.deselect` | fr・es | Annuler・Cancelar | △ | 幅（F-15）。× の印が付いていて、押すと選択が解けるので、動きとの食い違いは無い。fr は `toolbar.undo` も Annuler で、読み上げの語は同じになる |
| `toolbar.collapse.title` | de | Ablegen | △ | 幅（F-12）。読み上げは ausblenden |
| `allday.label.short` | it | 24h | △ | 幅（F-7）。正式な形は Tutto il giorno |
| `selection.makeEvent`・`toolbar.tool.event` | fr | RDV | △ | 幅。用語集に書いた略 |
| `toast.weekStart.otherForm.*` | fr | 動詞を省いた短い文 | △（R4） | 「切り替えると見える」が落ちていた。直した（it も同じ）。その後 311 pt の 3 行に入れるため `avec début %1$@` にしたが、元を見ない逆翻訳（10）で「何の始まりか書かれていない」と言われ、`(1er jour : %1$@)` に直した |
| `toast.weekStart.otherForm.*` | de | 動詞を省いた短い文 | △ | 元を見ない逆翻訳（10）で「見える」が落ちていると分かり、Wechseln（切り替え）を Ansehen（見る）に直した。直した字は R4 の元を見ない逆翻訳で「見るには」と読まれた |
| `demo.event.birthday` | de | Feier | △ | 見本。Geburtstag は 4.2 em に入らない（56.6 pt） |
| `demo.event.morningMeeting` | de | Morgen | △（2 回目） | 「明日」と読める。Daily に直した |
| `demo.event.morningMeeting` | it | Mattutina | △ | 形容詞だけで予定の名に見えにくいので、FIX が Riunione に直した（10） |
| `demo.event.camping` | it・pt-BR | Tenda | △ | 見本。Camping は 44.4 pt で 4.2 em を超える。pt-BR は FIX3（10）。ブラジルでは Barraca の方がふつうの語だが、40.7 pt で写真の 2 日の帯に切れないかが写真でしか分からず、Tenda にした |
| `demo.event.farewell` | it | Saluti | △（2 回目） | あいさつと読める。Addio に直した |
| `demo.event.farewell` | fr | Départ | △ | 見本。pot de départ の略として通じる |
| `demo.event.payday` | es | Pago | △（2 回目） | 支払いと読める。Nómina に直した |
| `demo.event.checkup` | en | Exam | △ | 見本。Checkup は 44.2 pt で 4.2 em を超える |
| `demo.event.camping` | es | Carpa | △ | 見本。前の Acampar は CI の年の写真で「Acam...」に切れたので短い語にした（FIX3、10）。Mac Catalyst の字で 31.2 pt（上限 4.2 em は 42 pt）。スペインではテントは tienda がふつうだが、見本の語なので es-ES でも同じ字 |
| `demo.event.deadline` | es・it | Plazo・Scad. | △ | 見本。前の Entrega・Termine は iPhone の週の 1 日の帯で切れたので短い語にした（FIX3、10）。it の Scad. は scadenza の略 |
| `demo.event.drinks` | pt-BR | Chope | △ | 見本。前の Happy hour は CI の iPhone の月の写真で「Happy h...」に切れたので短い語にした（FIX4、10）。Chope はブラジルの生ビールの語で、飲み会そのものの語ではない（母語の人の確認は無い。O-6）。見本の語で写真にだけ出るので、短さを取った |
| `pt-PT/description.txt` の 10 行目 | pt-PT | | △ | §11.2 の指定 |
| `en-US/whatsnew.txt` の 6・8 行目 | en-US | | ○ | §6.3 の指定 |
| `SUPPORT.en.md` の「Month DD」 | en | | △ | S-5。W の検査の対象 |

## 8. △ の理由の一覧（アプリの文字列）

| キー | 言語 | 理由 |
| --- | --- | --- |
| `CFBundleDisplayName`・`app.name`・`kit.app.name`・`paywall.title` | 全部 | 名前は全言語で Tegaki（§6.2、M7B-1） |
| `kit.export.jsonFileName` | 全部 | ファイル名の頭も Tegaki（`kit.app.name` と同じ） |
| `allday.label.short` | en・fr・de・es・it・pt-BR | 10 pt で 24 pt に入れる短い形（F-7）。it の 24h は「24 時間」、All・Jour・Tag・Día・Dia は「全部」「日」の語。正式な形は `allday.label` にある |
| `header.today` | fr | Aujourd’hui は iPhone の題名の幅を削りすぎる（F-16） |
| `header.picker.week` | fr・es・it・pt-BR | 13 pt の semibold で 44 pt に入らないので略した形（F-16） |
| `toolbar.tool.event`・`toolbar.hint.event`・`selection.makeEvent` | fr | Évènement は 10 pt で 53 pt あり上限 47.5 pt に入らない。RDV（rendez-vous）はふつうの略で、文の中は évènement（F-12・F-14・F-15） |
| `toolbar.tool.marker` | es・pt-BR | Marcador は 47.8 pt で上限 47.5 pt を超える。Marcar は動詞の形だが、道具の並びの中ではマーカーと読める。文の中は marcador（F-12） |
| `toolbar.tool.marker`・`toolbar.badge.marker` | fr | Feutre（フェルトペン）。Marqueur より短い（F-12）。用語集の語 |
| `toolbar.collapse.title` | de・fr・it | Ausblenden・Masquer・Nascondi が 38 pt を超える。Ablegen（置く）・Réduire・Riduci（縮める）で「しまう」の動きと合う（F-12） |
| `toolbar.collapse.spoken` | fr・it | 目で見る名前（Réduire・Riduci）にそろえた |
| `toolbar.collapse.title`・`toolbar.collapse.spoken` | en・ko・es・pt-BR | 「隠す」の語。英語は契約の語 Hide（§6.2）で、ほかも同じ意味 |
| `selection.makeEvent` | de | In Termin umwandeln は 3 つの合計 220 pt に入らない（F-15）。Als Termin（予定として） |
| `selection.deselect` | fr・es | Désélectionner・Deseleccionar だと 3 つの合計が 220 pt を超える（F-15）。iOS の選択の画面を抜けるボタンと同じ語。× の印が付いていて、押すと選択が解ける（`.clearSelection`）。fr は `toolbar.undo` も Annuler なので、選択中は読み上げの語が同じになる（見た目は × の印で分かる。略の Désélect. より読みやすい方を残した） |
| `toolbar.hint.eraser`・`toolbar.hint.eraser.toPen`・`toolbar.hint.eraser.toMarker` | en・fr・de・es・it・pt-BR | 12 pt で 144 pt に入らないので「まるごと」を落とした（F-14） |
| `toolbar.hint.lasso` | fr・de・es・it・pt-BR | 155 pt に入れるため「枠の中を」を落とした（F-14） |
| `toolbar.hint.event` | de・es・it・pt-BR | 155 pt に入れるため「予定を」を落とした（F-14） |
| `toolbar.fingerToggle`・`settings.input.allowFinger` | pt-BR | Desenhar com o dedo は 13 pt で 137.9 pt あり上限 136 pt を超える（F-13）。Traçar（線を引く） |
| `toolbar.width.thin` | fr | Fin（細い）は「終了」と同じ綴りだが、Moyen・Épais と並ぶので太さと読める |
| `toolbar.moveEdge.*` | de | ボタンの短い形（「左下へ」）。動きは同じ |
| `toast.weekStart.hiddenInk.*` | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | iPhone の幅に 3 行で入れる短い言い方（§10.4）。「いまの週の始まり」が「今の設定」など。消えていないこと・戻すと見えることは残した |
| `toast.weekStart.otherForm.*` | de | 3 行に入れるため 1 文にまとめた（§10.4）。「もう一方の」は曜日で分かる形に。「消えていません」と「見る（Ansehen）: 設定 > 週の最初の日」は残した。「切り替えると」は設定の名前で分かる形 |
| `toast.weekStart.otherForm.*` | fr | 幅 375 pt で 3 行に入れるため 1 文にまとめた（§10.4）。「もう一方の」は曜日で分かる形に。曜日の %1$@ は設定の行と同じ大文字の字（Lundi・Dimanche）なので、設定の値を括弧に置く形（1er jour : Dimanche）にした。「消えていません」と「見るには: 設定 > 週の最初の日」は残した |
| `toast.weekStart.otherForm.*` | it | 幅 375 pt で 3 行に入れるため 1 文にまとめた（§10.4）。「もう一方の」は曜日で分かる形に（文の中で大文字にならないよう、fr と同じ括弧の `(inizio: %1$@)`。R5）。「消えていません」と「見るには: 設定 > 週の最初の日」は残した |
| `toast.weekStart.otherForm.*` | pt-BR | 幅 375 pt で 3 行に入れるため 1 文にまとめた（§10.4）。「別の始まり（曜日）」「消えていません」「見るには: 設定 > 週の最初の日」は残した |
| `holidayPicker.subdivisions`・`holidayPicker.subdivisionHint`・`holidayPicker.subdivisions.footer` | de | 「州」にあたる語が国で違う（Bundesland はドイツとオーストリア、米国などは Bundesstaat）ので、国を問わず Regionen（地域）にした |
| `toast.weekStart.adopted.*`・`toast.weekStart.regionChanged.*` | fr・es・it・pt-BR | 3 行に入れる短い言い方（§10.4）。「週の始まりを月曜に」が「週を月曜に」（es と、pt-BR の `regionChanged` は「週は月曜に始まる」）。曜日の向きは元と同じ |
| `demo.event.*`・`demo.calendar.*` | 全部 | ストアの写真の見本の語。年のチップ 4.2 em・月のチップ 5.7 em に入れる短い語（§7.4、GLOSSARY の 4）。意味は同じ系統で、文として読む物ではない |
| `kit.plan.cancelPath`・`kit.plan.paymentPath` | 全部 | Apple の 9 言語の記事の手順の語（「設定 > 自分の名前 > …」、GLOSSARY の 3）。iOS 17 の Apple ID の時代でも同じ道になる |
| `notice.calendar.denied`・`onboarding.pen.text`・`settings.input.pencil.footer`・`sync.footer.unknown`・`toast.event.noAccess` | es | 「設定」アプリを Ajustes (Configuración) と両方書いた。スペインの iOS は Ajustes、中南米は Configuración で、es の画面は 1 つ（GLOSSARY の 3） |
| `settings.weekStart.footer` | 全部 | 「（日本は月曜）」を書かない（契約の英語のとおり。日本以外の読み手に当てはまらない） |
| `settings.data.importFooter` | 全部 | Web 版の機能名を日本語のまま置き、その言語の説明を添えた（Web 版は日本語だけ。§6.2、`allowJapanese`） |
| `settings.holidays.footer` | 全部 | 内閣府を「日本の内閣府」に（日本以外の読み手のため）。旧暦は fr・de・es・it・pt-BR で「太陰暦」（各言語で通じる語）。en は契約の文のまま |
| `kit.plan.savings.*` | zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 「お得」を「節約」に。購入の画面の札で、価格から計算した月数を出す（ストアの文ではない。§6.6 の禁止の外） |
| `settings.calendar.google.howTo` | 全部 | 「データの取得方法」は各言語の iOS の実際の名前（GLOSSARY の 3）。es は Ajustes (Configuración) と Añadir / Agregar を両方。「15 分ごと」と語の一部は TestFlight で確かめる（GLOSSARY の「確かめられなかった語」） |
| `event.scribbleNote` | ko・es・it・pt-BR | スクリブルの各言語の名前（Apple の記事の語、GLOSSARY の 3） |
| `export.json.note`・`settings.data.exportFooter`・`settings.data.import`・`import.title` | en・fr・de・es・it・pt-BR | 「Web 版の手書きを取り込む」の英語は契約の語 Import from the Web Version（§6.2）で、ほかも同じ形 |
| `kit.holiday.dayOff` | 全部 | 英語は H の指定の Day off、中国語は 休息日（M7B.md の H の節）。データの短い名前が空のときだけ出す短い語で（FIX3 で年のマスのほか日・週・月の見出しにも）、0.107 ではこの語が出る型が無い（次の版の受け皿） |
| `kit.legal.appleEULATitle` | 全部 | Apple の店頭と審査の語 Terms of Use（利用規約）に EULA を括弧で添えた。指す文書は同じ |
| `notice.calendar.notDetermined` | 全部 | 「読み取りを許可」を「アクセスを許可」に。実際に出る許可の画面はフルアクセスなので、この方が画面と合う |
| `notice.calendar.restricted` | 全部 | 「手書きだけ使えます」を「手書きは使えます」に。予定が使えないことは前の文で分かる |
| `settings.input.eraseAfterConvert` | de・es・it・pt-BR | 設定の行の短い言い方（「予定の後に手書きを消す」）。動きは同じ |
| `settings.input.eraseAfterConvert.footer` | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 「初期値」を「最初の選択」と平易に。意味は同じ |
| `settings.input.eraserAutoReturn.title` | 全部 | 行の短い言い方（「消した後にペンに戻る」）。下の脚注に消しゴムと書いてある |
| `settings.weekStart.title` | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | iOS の「言語と地域」の同じ項目の語にそろえた（「週の最初の日」、GLOSSARY の 2）。意味は同じ |

## 9. アプリの文字列の全部の表

同じ逆翻訳の言語は 1 行にまとめました。「全部」は 9 言語です。△ の理由は 8、× の理由は 2 にあります。10 の表の 25 件の逆翻訳は、2026-11-05 に別の Claude が元を見ずに書いたものです（de の `toast.weekStart.otherForm.*` と pt-BR の `toast.weekStart.regionChanged.sunday` は、同じ日のもう 1 回〔R4〕で今の字を元を見ずに訳し戻したもの。fr の `toast.weekStart.otherForm.*` だけは、R4 の後に直した字を判定した Claude が元を見て書きました）。

| キー | 元の日本語 | 言語 | 逆翻訳 | 判定 | 直した訳 |
| --- | --- | --- | --- | --- | --- |
| `CFBundleDisplayName` | てがきカレンダー | en | Tegaki（手書き。ローマ字の名前） | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Tegaki（ローマ字の名前） | △ |  |
| `NSCalendarsFullAccessUsageDescription` | カレンダーの予定を手帳のページに表示し、手書きから予定を作るために使います。iOS と iPadOS には読み取りだけの許可が無いため、フルアクセスをお願いしています。予定はこの端末の中だけで扱い、外部には送りません。 | en | カレンダーの予定を手帳のページに表示するためと、手書きから予定を作るために使います。iOS と iPadOS には読み取り専用の許可がないので、アプリは「フルアクセス」を求めます。予定はこの端末の中だけで扱われ、どこにも送られません。 | ○ |  |
|  |  | zh-Hans | 手帳のページにカレンダーの予定を表示するためと、手書きの内容から予定を作るために使います。iOS と iPadOS には読み取り専用の権限がないので、「フルアクセス」が必要です。予定はこの端末の中だけで処理され、外部に送られません。 | ○ |  |
|  |  | zh-Hant | 手帳のページにカレンダーの予定を表示するためと、手書きの内容から予定を作るために使います。iOS と iPadOS には読み取り専用の権限がないので、「フルアクセス権限」が必要です。予定はこの端末の中だけで処理され、外部に送られません。 | ○ |  |
|  |  | ko | カレンダーの予定をプランナーのページに表示し、手書きから予定を作るために使います。iOS と iPadOS には読み取り専用の権限がないので、フルアクセスの権限を求めます。予定はこの端末の中だけで扱い、外部に送りません。 | ○ |  |
|  |  | fr | カレンダーの予定を手帳のページに表示するためと、手書きの文字から予定を作るために使います。iOS と iPadOS には読み取り専用の許可がないので、アプリはフルアクセスを求めます。予定はこの端末の中だけで処理され、どこにも送られません。 | ○ |  |
|  |  | de | カレンダーの予定をプランナーのページに表示するためと、手書きから予定を作るために使います。iOS と iPadOS には読み取りだけの権限がないので、フルアクセスを求めます。予定はこの端末の中だけで処理され、外部に送られません。 | ○ |  |
|  |  | es・it | カレンダーの予定を手帳のページに表示するためと、手書きから予定を作るために使います。iOS と iPadOS には読み取り専用の許可がないので、フルアクセスを求めます。予定はこの端末の中だけで扱われ、外部に送られません。 | ○ |  |
|  |  | pt-BR | カレンダーの予定を手帳のページに表示するためと、手書きから予定を作るために使います。iOS と iPadOS には読み取り専用の許可がないので、アプリは「フルアクセス」を求めます。予定はこの端末の中だけで扱われ、外部に送られません。 | ○ |  |
| `account.cancel` | キャンセル | 全部 | キャンセル | ○ |  |
| `account.erase` | 手書きを消して使い始める | en・ko・fr・de・es・it・pt-BR | 手書きを消して始める | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を消して使い始める | ○ |  |
| `account.eraseConfirm` | 消して始める | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 消して始める | ○ |  |
|  |  | ko | 消して開始 | ○ |  |
| `account.eraseMessage` | この端末の手書きを全て消して、新しいアカウントで始めます。この操作は元に戻せません。 | en | この端末の手書きがすべて消され、新しいアカウントで始めます。元に戻せません。 | ○ |  |
|  |  | zh-Hans | この端末のすべての手書きの内容を消し、新しいアカウントで始めます。この操作は取り消せません。 | ○ |  |
|  |  | zh-Hant | この端末のすべての手書きの内容を消し、新しいアカウントで始めます。この操作は元に戻せません。 | ○ |  |
|  |  | ko | この端末の手書きをすべて消し、新しいアカウントで始めます。この操作は元に戻せません。 | ○ |  |
|  |  | fr | この端末のすべての手書きが消され、新しいアカウントで始めます。この操作は取り消せません。 | ○ |  |
|  |  | de | この端末のすべての手書きが消され、新しいアカウントで始めます。元に戻せません。 | ○ |  |
|  |  | es・pt-BR | この端末のすべての手書きが消され、新しいアカウントで始めます。この操作は元に戻せません。 | ○ |  |
|  |  | it | この端末のすべての手書きが消され、新しいアカウントで始まります。この操作は取り消せません。 | ○ |  |
| `account.eraseTitle` | 本当に消しますか？ | en | 本当に消してよいですか？ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | 本当に消しますか？ | ○ |  |
| `account.keep` | 手書きを残して使い始める | en・ko・fr・de・es・it・pt-BR | 手書きを残して始める | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を残して使い始める | ○ |  |
| `account.later` | あとで | en | あとで | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | 後で | ○ |  |
| `account.message` | この端末の手書きは、前に同期していた iCloud アカウントのものです。いまサインインしているアカウントで使い始めますか？ 手書きを残すと、新しいアカウントの iCloud に送られます。 | en | この端末の手書きは、以前に同期していた iCloud アカウントのものです。今サインインしているアカウントで使い始めますか？ 手書きを残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末の手書きの内容は、以前に同期していた iCloud アカウントのものです。今ログインしているアカウントで使い始めますか？ 手書きの内容を残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
|  |  | ko・de | この端末の手書きは、以前に同期していた iCloud アカウントのものです。今ログインしているアカウントで始めますか？ 手書きを残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
|  |  | fr | この端末の手書きは、以前に同期していた iCloud アカウントのものです。今サインインしているアカウントで始めますか？ 残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
|  |  | es・it | この端末の手書きは、以前に同期していた iCloud アカウントのものです。今サインインしているアカウントで始めますか？ 手書きを残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
|  |  | pt-BR | この端末の手書きは、以前に同期していた iCloud アカウントのものです。今接続しているアカウントで始めますか？ 手書きを残すと、新しいアカウントの iCloud に送られます。 | ○ |  |
| `account.title` | 別の iCloud アカウントです | en・fr・de・es・it・pt-BR | 別の iCloud アカウント | ○ |  |
|  |  | zh-Hans・zh-Hant | これは別の iCloud アカウントです | ○ |  |
|  |  | ko | 別の iCloud アカウントです | ○ |  |
| `alert.saveFailed.ok` | OK | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | OK | ○ |  |
|  |  | ko | 確認 | ○ |  |
| `alert.saveFailed.title` | 手書きを保存できませんでした | en・ko・de・es・pt-BR | 手書きを保存できませんでした | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を保存できません | ○ |  |
|  |  | fr・it | 手書きを保存できません | ○ |  |
| `allday.bar.spoken` | %@（予定を編集） | 全部 | %@（予定を編集） | ○ |  |
| `allday.column.spoken` | %@ の終日予定を追加 | 全部 | %@ に終日の予定を追加 | ○ |  |
| `allday.label` | 終日 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 終日 | ○ |  |
|  |  | fr | 終日（まる一日） | ○ |  |
| `allday.label.short` | 終日 | en | 終日（短い形。All） | △ |  |
|  |  | zh-Hans・zh-Hant・ko | 終日 | ○ |  |
|  |  | fr | 日（Jour） | △ |  |
|  |  | de | 日（Tag） | △ |  |
|  |  | es | 日（Día） | △ |  |
|  |  | it | 24 時間（24h） | △ |  |
|  |  | pt-BR | 日（Dia） | △ |  |
| `app.name` | てがきカレンダー | en | Tegaki（手書き。ローマ字の名前） | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Tegaki（ローマ字の名前） | △ |  |
| `census.counting` | 数えています… | en・zh-Hans・ko・fr・de・es・it・pt-BR | 数えています… | ○ |  |
|  |  | zh-Hant | 計算しています… | ○ |  |
| `census.entry` | %1$@・%2$@ | 全部 | %1$@ · %2$@ | ○ |  |
| `census.legacyNote` | （古い版の端末では一部が表示されません） | en・fr・de・es・it・pt-BR |  （古い版の端末では一部が表示されません） | ○ |  |
|  |  | zh-Hans | （古い版の入った端末では、一部の内容が表示されません） | ○ |  |
|  |  | zh-Hant | （古い版を入れた端末では、一部の内容が表示されません） | ○ |  |
|  |  | ko |  （以前の版の端末では一部が表示されません） | ○ |  |
| `census.noInk` | まだ手書きがありません | en・fr・de・es・it・pt-BR | 手書きはまだありません | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容はまだありません | ○ |  |
|  |  | ko | まだ手書きがありません | ○ |  |
| `demo.calendar.events` | 行事 | en・de | 予定 | △ |  |
|  |  | zh-Hans・zh-Hant | 行事（イベント） | △ |  |
|  |  | ko | 行事 | ○ |  |
|  |  | fr・es・it・pt-BR | 予定（イベント） | △ |  |
| `demo.calendar.family` | 家族 | en・ko・fr・de・es・it・pt-BR | 家族 | ○ |  |
|  |  | zh-Hans・zh-Hant | 家庭 | △ |  |
| `demo.calendar.personal` | 個人 | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 個人 | ○ |  |
|  |  | de | 私用 | △ |  |
| `demo.calendar.work` | 仕事 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 仕事 | ○ |  |
|  |  | ko | 業務 | △ |  |
| `demo.event.birthday` | 誕生日 | en・zh-Hans・zh-Hant・ko | 誕生日 | ○ |  |
|  |  | fr | 誕生日（略） | △ |  |
|  |  | de | お祝いの会 | △ |  |
|  |  | es | 誕生日（くだけた略） | △ |  |
|  |  | it・pt-BR | お祝い（パーティー） | △ |  |
| `demo.event.businessTrip` | 出張（大阪） | en・ko・fr・de・es・it・pt-BR | 大阪 | △ |  |
|  |  | zh-Hans・zh-Hant | 大阪出張 | △ |  |
| `demo.event.call` | 電話 | 全部 | 電話 | ○ |  |
| `demo.event.camping` | キャンプ | en・zh-Hans・zh-Hant・ko・fr | キャンプ | ○ |  |
|  |  | de | キャンプ（テント泊） | △ |  |
|  |  | es・it・pt-BR | テント | △ |  |
| `demo.event.checkup` | 健康診断 | en | 検査（試験とも読める） | △ |  |
|  |  | zh-Hans・zh-Hant・ko | 健康診断 | ○ |  |
|  |  | fr | 健康診断（検査の結果の確認） | △ |  |
|  |  | de | チェック（検査） | △ |  |
|  |  | es | 検診（チェック） | △ |  |
|  |  | it | 診察 | △ |  |
|  |  | pt-BR | 検査 | △ |  |
| `demo.event.clinic` | 通院 | en・fr・es・it・pt-BR | クリニック | △ |  |
|  |  | zh-Hans | 通院 | ○ |  |
|  |  | zh-Hant | 診察 | △ |  |
|  |  | ko | 病院 | △ |  |
|  |  | de | 医者 | △ |  |
| `demo.event.deadline` | 締切 | en・ko | 締め切り | △ |  |
|  |  | zh-Hans・zh-Hant | 締め切りの日 | △ |  |
|  |  | fr | 締め切り（期限） | △ |  |
|  |  | de・es・pt-BR | 期限 | △ |  |
|  |  | it | 期限（scadenza の略） | △ |  |
| `demo.event.dentalCheck` | 歯科 | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 歯科 | ○ |  |
|  |  | de | 歯のチェック（Zahncheck。歯の検診のくだけた言い方） | △（2 回目） |  |
| `demo.event.dentist` | 歯医者 | en・fr・de・es・it・pt-BR | 歯医者 | ○ |  |
|  |  | zh-Hans・zh-Hant | 歯医者にかかる | △ |  |
|  |  | ko | 歯科の診療 | △ |  |
| `demo.event.drinks` | 飲み会 | en | 飲み会 | ○ |  |
|  |  | zh-Hans・zh-Hant | 会食 | △ |  |
|  |  | ko | 会食（職場の飲み会） | △ |  |
|  |  | fr | アペロ（軽い飲み会） | △ |  |
|  |  | de | 仕事の後の飲み会 | △ |  |
|  |  | es | 乾杯（飲み会） | △ |  |
|  |  | it | アペリティーヴォ（軽い飲み会） | △ |  |
|  |  | pt-BR | 生ビール（飲みに行く予定） | △ |  |
| `demo.event.familyTrip` | 家族旅行 | en・fr・es・it・pt-BR | 旅行 | △ |  |
|  |  | zh-Hans・zh-Hant・ko | 家族旅行 | ○ |  |
|  |  | de | 休暇の旅行 | △ |  |
| `demo.event.farewell` | 送別会 | en・zh-Hans・zh-Hant・ko | 送別会 | ○ |  |
|  |  | fr | 出発（送別の意味にも読める） | △ |  |
|  |  | de | 別れ（送別） | △ |  |
|  |  | es・pt-BR | 送別 | △ |  |
|  |  | it | 別れ（Addio。「さようなら」の意の語で、長い別れ・最後の別れの響きがある。「会」や「集まり」にあたる語は入っていない） | △（2 回目） |  |
| `demo.event.lunch` | ランチ | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 昼食 | △ |  |
|  |  | de | 昼 | △ |  |
| `demo.event.meeting` | 打合せ | 全部 | 会議 | △ |  |
| `demo.event.morningMeeting` | 朝会 | en | 朝礼（立ったまま短くする打ち合わせ） | △ |  |
|  |  | zh-Hans・zh-Hant | 朝礼 | △ |  |
|  |  | ko | 朝の会議 | △ |  |
|  |  | fr | 朝の打ち合わせ | △ |  |
|  |  | de | デイリー（Daily。毎日の短い打ち合わせを指す英語の借用語。「朝」にあたる語は入っていない） | △（2 回目） |  |
|  |  | es・pt-BR | 朝の（会） | △ |  |
|  |  | it | 会議 | △ |  |
| `demo.event.oneOnOne` | 面談 | en | 1 対 1 の面談 | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・it | 面談 | ○ |  |
|  |  | es | 面談（面接） | △ |  |
|  |  | pt-BR | 話（面談） | △ |  |
| `demo.event.payday` | 給料日 | en・zh-Hans・zh-Hant・ko・de | 給料日 | ○ |  |
|  |  | fr・it・pt-BR | 給料 | △ |  |
|  |  | es | 給与（Nómina。給与・給与明細の意。「日」にあたる語は入っていない） | △（2 回目） |  |
| `demo.event.report` | 資料提出 | en | 報告 | △ |  |
|  |  | zh-Hans・zh-Hant | 資料を提出 | △ |  |
|  |  | ko | 資料の提出 | △ |  |
|  |  | fr・de・es・pt-BR | 報告書 | △ |  |
|  |  | it | 報告書（Report） | △ |  |
| `demo.event.reportDeadline` | 資料提出締切 | en | 報告 | △ |  |
|  |  | zh-Hans・zh-Hant | 資料の締め切り | △ |  |
|  |  | ko | 提出の締め切り | △ |  |
|  |  | fr・de・es | 報告書 | △ |  |
|  |  | it | 報告書（Report） | △ |  |
|  |  | pt-BR | 提出 | △ |  |
| `demo.event.review` | レビュー | en・ko・fr・de | レビュー | ○ |  |
|  |  | zh-Hans | レビュー（審査） | △ |  |
|  |  | zh-Hant | 審査 | △ |  |
|  |  | es | レビュー（点検） | △ |  |
|  |  | it・pt-BR | レビュー（見直し） | △ |  |
| `demo.event.sportsDay` | 運動会 | en | スポーツ（運動） | △ |  |
|  |  | zh-Hans・zh-Hant・ko | 運動会 | ○ |  |
|  |  | fr・de・es・it・pt-BR | スポーツ | △ |  |
| `demo.event.trashDay` | ゴミの日 | en・fr・de・es・it・pt-BR | ごみ | △ |  |
|  |  | zh-Hans・zh-Hant | ごみ出しの日 | △ |  |
|  |  | ko | ごみの日 | △ |  |
| `demo.event.weeklyMeeting` | 週次定例 | en・es・pt-BR | 週次 | △ |  |
|  |  | zh-Hans | 週例会議 | △ |  |
|  |  | zh-Hant | 週例会 | △ |  |
|  |  | ko | 週次の会議 | △ |  |
|  |  | fr | 週次（略） | △ |  |
|  |  | de | 定例の打ち合わせ | △ |  |
|  |  | it | 会合 | △ |  |
| `demo.source` | 見本 | en・zh-Hans・zh-Hant・ko・es | サンプル | ○ |  |
|  |  | fr・de・it・pt-BR | 例（サンプル） | ○ |  |
| `event.allDay` | 終日 | en・zh-Hans・zh-Hant・de・es・it・pt-BR | 終日 | ○ |  |
|  |  | ko | 一日中（終日） | ○ |  |
|  |  | fr | 終日（まる一日） | ○ |  |
| `event.calendar` | カレンダー | 全部 | カレンダー | ○ |  |
| `event.calendarReadOnlyNote` | このカレンダーは変更できません（読み取り専用） | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | このカレンダーは変更できません（読み取り専用） | ○ |  |
|  |  | de | このカレンダーは変更できません（書き込み禁止） | ○ |  |
| `event.cancel` | キャンセル | 全部 | キャンセル | ○ |  |
| `event.close` | 閉じる | 全部 | 閉じる | ○ |  |
| `event.delete` | 削除 | en・zh-Hans・zh-Hant・ko・fr・de・es・it | 削除 | ○ |  |
|  |  | pt-BR | 消す（削除） | ○ |  |
| `event.deleteConfirm` | この予定を削除しますか？ | en・zh-Hans・zh-Hant・ko・fr・de・es・it | この予定を削除しますか？ | ○ |  |
|  |  | pt-BR | この予定を消しますか？ | ○ |  |
| `event.end` | 終了 | 全部 | 終了 | ○ |  |
| `event.endDay` | 終了日 | 全部 | 終了日 | ○ |  |
| `event.eraseInk` | この手書きを消す | en・ko・fr・de・es・it・pt-BR | この手書きを消す | ○ |  |
|  |  | zh-Hans・zh-Hant | この手書きの部分を消す | ○ |  |
| `event.error.calendarNotFound` | 登録先のカレンダーが見つかりません | en | この予定のカレンダーが見つかりません | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・es | 追加先のカレンダーが見つかりません | ○ |  |
|  |  | ko | 予定を入れるカレンダーが見つかりません | ○ |  |
|  |  | de・it・pt-BR | 追加先のカレンダーが見つかりませんでした | ○ |  |
| `event.error.emptyTitle` | タイトルを入力してください | en・zh-Hans・zh-Hant・ko・fr・de・it・pt-BR | 題名を入力してください | ○ |  |
|  |  | es | 題名を書いてください | ○ |  |
| `event.error.endBeforeStart` | 終了は開始より後にしてください | en・ko・fr・de・es・it・pt-BR | 終了は開始より後にしてください | ○ |  |
|  |  | zh-Hans・zh-Hant | 終了時刻は開始時刻より後にしてください | ○ |  |
| `event.error.endDayBeforeStart` | 終了日は開始日以降にしてください | en・ko | 終了日は開始日以降にしてください | ○ |  |
|  |  | zh-Hans・zh-Hant・de・it・pt-BR | 終了日は開始日より前にできません | ○ |  |
|  |  | fr・es | 終了日は開始日と同じか後にしてください | ○ |  |
| `event.error.eventNotFound` | 予定が見つかりません（別の端末で削除されたかもしれません） | en・zh-Hans・zh-Hant・ko・fr・de | 予定が見つかりません（別の端末で削除された可能性があります） | ○ |  |
|  |  | es・it | 予定が見つかりません（別の端末で削除されたかもしれません） | ○ |  |
|  |  | pt-BR | 予定が見つかりません（別の端末で消されたのかもしれません） | ○ |  |
| `event.error.failed` | 保存できませんでした: %@ | en・ko・es・pt-BR | 保存できませんでした: %@ | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・de・it | 保存できません: %@ | ○ |  |
| `event.error.noAccess` | カレンダーへのアクセスが許可されていません | en・zh-Hans・ko・fr・de・es・it・pt-BR | カレンダーへのアクセスが許可されていません | ○ |  |
|  |  | zh-Hant | カレンダーの利用が許可されていません | ○ |  |
| `event.error.noWritableCalendar` | 予定を登録できるカレンダーがありません | en・de | 新しい予定を入れられるカレンダーがありません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 予定を追加できるカレンダーがありません | ○ |  |
|  |  | fr | 予定を受け入れられるカレンダーがありません | ○ |  |
|  |  | es・pt-BR | 新しい予定を受け付けるカレンダーがありません | ○ |  |
|  |  | it | 新しい予定を受け取れるカレンダーがありません | ○ |  |
| `event.error.readOnlyCalendar` | このカレンダーは変更できません | 全部 | このカレンダーは変更できません | ○ |  |
| `event.location` | 場所 | 全部 | 場所 | ○ |  |
| `event.notes` | メモ | 全部 | メモ | ○ |  |
| `event.recurringNote` | 繰り返しの予定です。保存・削除のときに「この回だけ」か「以降すべて」を選びます | en | これは繰り返しの予定です。保存や削除のときに「この予定だけ」か「これ以降の予定」を選びます | ○ |  |
|  |  | zh-Hans | これは繰り返しの予定です。保存または削除のときに「今回だけ」か「今回と以後」を選んでください | ○ |  |
|  |  | zh-Hant | これは繰り返しの予定です。保存または削除のときに「今回だけ」か「今回とこの後」を選んでください | ○ |  |
|  |  | ko | 繰り返しの予定です。保存や削除のときに「今回だけ」か「以後すべて」を選びます | ○ |  |
|  |  | fr | 繰り返しの予定です。保存や削除のときは「これだけ」か「これと以降」を選んでください | ○ |  |
|  |  | de | これは繰り返しの予定です。保存や削除のときに「この予定だけ」か「この予定とそれ以降すべて」を選びます | ○ |  |
|  |  | es | 繰り返す予定です。保存や削除のときに「この予定だけ」か「これと以降」を選んでください | ○ |  |
|  |  | it・pt-BR | 繰り返しの予定です。保存や削除のときに「この予定だけ」か「これと以降」を選んでください | ○ |  |
| `event.save` | 保存 | 全部 | 保存 | ○ |  |
| `event.saveFailed` | 保存できませんでした | en・ko・es・pt-BR | 保存できませんでした | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・de・it | 保存できません | ○ |  |
| `event.saving` | 保存中… | 全部 | 保存しています… | ○ |  |
| `event.scribbleNote` | Apple Pencil で欄の上に書くと、文字に変換されます（スクリブル） | en | 欄の上に Apple Pencil で書くと文字になります（スクリブル） | ○ |  |
|  |  | zh-Hans | Apple Pencil で欄の中に書くと、文字に変換できます（スクリブル） | ○ |  |
|  |  | zh-Hant | Apple Pencil で欄の上に書くと、文字に変換できます（スクリブル） | ○ |  |
|  |  | ko | Apple Pencil で欄の上に書くと文字に変換されます（手書き入力） | △ |  |
|  |  | fr・de | Apple Pencil で欄の上に書くと文字になります（スクリブル） | ○ |  |
|  |  | es・it | Apple Pencil で欄の上に書くと文字になります（手書き入力） | △ |  |
|  |  | pt-BR | テキストに変換するには、Apple Pencil で欄の上に書いてください（手で書く） | △ |  |
| `event.snapshotCaption` | 書いた内容 | en・fr・es・it・pt-BR | 書いたもの | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 書いた内容 | ○ |  |
|  |  | de | あなたの手書き | ○ |  |
| `event.start` | 開始 | 全部 | 開始 | ○ |  |
| `event.startDay` | 開始日 | 全部 | 開始日 | ○ |  |
| `event.subscribe` | 購読する | en・fr・de・es・it・pt-BR | 購読する | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 購読 | ○ |  |
| `event.subscriptionNote` | 予定の作成・編集は購読すると使えます。 | en・fr・es・it・pt-BR | 予定を作成・編集するには購読してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 購読すると、予定の作成と編集ができます。 | ○ |  |
|  |  | ko・de | 購読すると予定を作成・編集できます。 | ○ |  |
| `event.title.create` | 予定を追加 | 全部 | 予定を追加 | ○ |  |
| `event.title.detail` | 予定の詳細 | en・zh-Hans・fr・de・es・it・pt-BR | 予定の詳細 | ○ |  |
|  |  | zh-Hant・ko | 予定の詳細情報 | ○ |  |
| `event.title.edit` | 予定を編集 | 全部 | 予定を編集 | ○ |  |
| `event.titleHeader` | タイトル | 全部 | 題名 | ○ |  |
| `event.titlePlaceholder` | ここにペンで書くと文字になります | en・ko・fr・de・es・it | ここにペンで書くと文字になります | ○ |  |
|  |  | zh-Hans・zh-Hant | ここにペンで書くと文字に変わります | ○ |  |
|  |  | pt-BR | テキストに変換するには、ここにペンで書いてください | ○ |  |
| `event.untitled` | （無題） | 全部 | （題名なし） | ○ |  |
| `event.when.dateTime` | %1$@ %2$@ | en・zh-Hans・zh-Hant・ko・fr | %1$@ %2$@ | ○ |  |
|  |  | de・es・it・pt-BR | %1$@, %2$@ | ○ |  |
| `export.close` | 閉じる | 全部 | 閉じる | ○ |  |
| `export.done.json.one` | %1$@（%2$@ ページ・%3$@） | 全部 | %1$@（%2$@ ページ · %3$@） | ○ |  |
| `export.done.json.other` | %1$@（%2$@ ページ・%3$@） | 全部 | %1$@（%2$@ ページ · %3$@） | ○ |  |
| `export.done.pdf` | %1$@（%2$@） | en・fr・de・es・it・pt-BR | %1$@ (%2$@) | ○ |  |
|  |  | zh-Hans・zh-Hant | %1$@（%2$@） | ○ |  |
|  |  | ko | %1$@(%2$@) | ○ |  |
| `export.done.title` | 書き出しました | en・zh-Hans・zh-Hant・ko・de・es・pt-BR | 書き出しました | ○ |  |
|  |  | fr・it | 書き出しが終わりました | ○ |  |
| `export.error.closed` | ファイルは閉じられています | en | ファイルが閉じられています | ○ |  |
|  |  | zh-Hans・zh-Hant | ファイルは閉じられています | ○ |  |
|  |  | ko | ファイルが閉じています | ○ |  |
|  |  | fr・de・es・it・pt-BR | ファイルは閉じています | ○ |  |
| `export.error.createFailed` | ファイルを作成できません: %@ | en・zh-Hans・fr・de・es・it・pt-BR | ファイルを作成できません: %@ | ○ |  |
|  |  | zh-Hant・ko | ファイルを作れません: %@ | ○ |  |
| `export.failed` | 書き出せませんでした: %@ | en・ko・es・pt-BR | 書き出せませんでした: %@ | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・de・it | 書き出せません: %@ | ○ |  |
| `export.json.note` | この端末に保存されている手書きをすべて 1 つのファイルにまとめます。設定 › データ › 「Web 版の手書きを取り込む」から取り込み直せます（取り込みは購読中に行えます）。 | en | この端末に保存されているすべての手書きが 1 つのファイルに入ります。設定 > データ > 「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
|  |  | zh-Hans・zh-Hant | この端末に保存されたすべての手書きの内容を 1 つのファイルにまとめます。「設定」>「データ」>「Web 版の手書きの内容を取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | ○ |  |
|  |  | ko | この端末に保存された手書きをすべて 1 つのファイルに集めます。設定 > データ > 「Web 版の手書きを取り込む」でもう一度取り込めます（取り込みは購読中に使えます）。 | ○ |  |
|  |  | fr・de・it・pt-BR | この端末に保存されたすべての手書きを 1 つのファイルにまとめます。設定 > データ > 「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
|  |  | es | この端末に保存されたすべての手書きを 1 つのファイルに集めます。設定 > データ > 「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
| `export.json.title` | データファイル（JSON、すべてのページ） | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | データファイル（JSON、全ページ） | ○ |  |
|  |  | ko | データファイル（JSON、すべてのページ） | ○ |  |
| `export.nothing` | 書き出す手書きがありません | en・ko・fr・de・es・it・pt-BR | 書き出す手書きがありません | ○ |  |
|  |  | zh-Hans・zh-Hant | 書き出せる手書きの内容がありません | ○ |  |
| `export.pdf.building` | PDF を作っています… | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | PDF を作っています… | ○ |  |
|  |  | de | PDF を作成しています… | ○ |  |
| `export.pdf.note` | いま開いているページ（%1$@・%2$@）を 1 枚の PDF にします。紙・予定・祝日・手書きが画面のとおりに入ります。 | en | 開いているページ（%1$@ · %2$@）の 1 ページの PDF を作ります。紙・予定・祝日・手書きは画面と同じように入ります。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 今開いているページ（%1$@ · %2$@）を 1 ページの PDF にします。紙・予定・祝日・手書きの内容は画面のとおりに出ます。 | ○ |  |
|  |  | ko | 今開いているページ（%1$@ · %2$@）を PDF 1 枚にします。紙・予定・祝日・手書きが画面のとおりに入ります。 | ○ |  |
|  |  | fr・de | 開いているページ（%1$@ · %2$@）から 1 ページの PDF を作ります。紙・予定・祝日・手書きは画面と同じように出ます。 | ○ |  |
|  |  | es・it・pt-BR | 開いているページ（%1$@ · %2$@）で 1 枚の PDF を作ります。紙・予定・祝日・手書きは画面と同じように出ます。 | ○ |  |
| `export.pdf.title` | このページを PDF | en・ko・de | このページを PDF に | ○ |  |
|  |  | zh-Hans・zh-Hant | このページの PDF | ○ |  |
|  |  | fr・es・it・pt-BR | このページを PDF で | ○ |  |
| `export.progress.one` | 書き出しています… %1$@ / %2$@ ページ | en | 書き出しています… %2$@ ページ中 %1$@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de | 書き出しています… %1$@ / %2$@ ページ | ○ |  |
|  |  | es・it・pt-BR | 書き出しています… %2$@ ページ中 %1$@ | ○ |  |
| `export.progress.other` | 書き出しています… %1$@ / %2$@ ページ | en | 書き出しています… %2$@ ページ中 %1$@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de | 書き出しています… %1$@ / %2$@ ページ | ○ |  |
|  |  | es・it・pt-BR | 書き出しています… %2$@ ページ中 %1$@ | ○ |  |
| `export.renderFailed` | PDF を作れませんでした | en・ko | PDF を作れませんでした | ○ |  |
|  |  | zh-Hans・zh-Hant・fr | PDF を作れません | ○ |  |
|  |  | de・es・pt-BR | PDF を作成できませんでした | ○ |  |
|  |  | it | PDF を作成できません | ○ |  |
| `export.share` | 共有… | 全部 | 共有… | ○ |  |
| `export.title` | 手書きを書き出す | en・ko・fr・de・es・it・pt-BR | 手書きを書き出す | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を書き出す | ○ |  |
| `export.writeFailed` | ファイルを書けませんでした: %@ | en・ko・de・es・pt-BR | ファイルに書き込めませんでした: %@ | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・it | ファイルに書き込めません: %@ | ○ |  |
| `header.addEvent` | 予定 | 全部 | 予定 | ○ |  |
| `header.addEvent.spoken` | 予定を追加 | 全部 | 予定を追加 | ○ |  |
| `header.day.spoken` | %1$@（日表示へ） | 全部 | %1$@（日のページを開く） | ○ |  |
| `header.month.spoken` | %1$@（月表示へ） | 全部 | %1$@（月のページを開く） | ○ |  |
| `header.next.day` | 次の日 | en・ko・de・pt-BR | 次の日 | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・es・it | 翌日 | ○ |  |
| `header.next.month` | 次の月 | en・ko・de・pt-BR | 次の月 | ○ |  |
|  |  | zh-Hans・zh-Hant | 来月 | ○ |  |
|  |  | fr・es・it | 翌月 | ○ |  |
| `header.next.week` | 次の週 | en・zh-Hans・zh-Hant・ko・de・pt-BR | 次の週 | ○ |  |
|  |  | fr・es・it | 翌週 | ○ |  |
| `header.next.year` | 次の年 | en・zh-Hans・zh-Hant・ko・de・pt-BR | 次の年 | ○ |  |
|  |  | fr・es・it | 翌年 | ○ |  |
| `header.picker.day` | 日 | en・zh-Hans・zh-Hant・ko・it | 日 | ○ |  |
|  |  | fr | 日（Jour） | ○ |  |
|  |  | de | 日（Tag） | ○ |  |
|  |  | es | 日（Día） | ○ |  |
|  |  | pt-BR | 日（Dia） | ○ |  |
| `header.picker.month` | 月 | 全部 | 月 | ○ |  |
| `header.picker.spoken` | 表示の切替 | en・es・it・pt-BR | 表示を変える | ○ |  |
|  |  | zh-Hans・zh-Hant・de | 表示を切り替える | ○ |  |
|  |  | ko | 表示の切り替え | ○ |  |
|  |  | fr | 表示の形を変える | ○ |  |
| `header.picker.week` | 週 | en・zh-Hans・zh-Hant・ko・de | 週 | ○ |  |
|  |  | fr・es・it・pt-BR | 週（略） | △ |  |
| `header.picker.year` | 年 | 全部 | 年 | ○ |  |
| `header.pickerItem.day` | 日表示 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 日の表示 | ○ |  |
|  |  | fr | 日ごとの表示 | ○ |  |
| `header.pickerItem.month` | 月表示 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 月の表示 | ○ |  |
|  |  | fr | 月ごとの表示 | ○ |  |
| `header.pickerItem.week` | 週表示 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 週の表示 | ○ |  |
|  |  | fr | 週ごとの表示 | ○ |  |
| `header.pickerItem.year` | 年表示 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 年の表示 | ○ |  |
|  |  | fr | 年ごとの表示 | ○ |  |
| `header.previous.day` | 前の日 | en・ko・de・pt-BR | 前の日 | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・es・it | 前日 | ○ |  |
| `header.previous.month` | 前の月 | en・ko・de・pt-BR | 前の月 | ○ |  |
|  |  | zh-Hans・zh-Hant | 先月 | ○ |  |
|  |  | fr・es・it | 前月 | ○ |  |
| `header.previous.week` | 前の週 | en・zh-Hans・zh-Hant・ko・de・pt-BR | 前の週 | ○ |  |
|  |  | fr・es・it | 前週 | ○ |  |
| `header.previous.year` | 前の年 | en・zh-Hans・zh-Hant・ko・de・pt-BR | 前の年 | ○ |  |
|  |  | fr・es・it | 前年 | ○ |  |
| `header.readOnly.spoken` | 閲覧専用。購読の案内を開く | en | 閲覧のみ。購読の案内を開く | ○ |  |
|  |  | zh-Hans・zh-Hant | 閲覧のみ。購読の説明を開く | ○ |  |
|  |  | ko | 閲覧専用。購読の案内を開く | ○ |  |
|  |  | fr・es・it・pt-BR | 読み取り専用。購読の情報を開く | ○ |  |
|  |  | de | 見るだけ。購読の情報を開く | ○ |  |
| `header.settings.spoken` | 設定 | 全部 | 設定 | ○ |  |
| `header.sync.spoken` | 同期: %@ | 全部 | 同期: %@ | ○ |  |
| `header.today` | 今日 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 今日 | ○ |  |
|  |  | fr | 今日（略） | △ |  |
| `holidayPicker.auto` | 自動（この端末の地域：%@） | 全部 | 自動（この端末の地域: %@） | ○ |  |
| `holidayPicker.countries` | 国・地域 | en・fr・de・es・it・pt-BR | 国と地域 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 国または地域 | ○ |  |
| `holidayPicker.deviceRegion` | この端末の地域：%@ | 全部 | この端末の地域: %@ | ○ |  |
| `holidayPicker.localAreas` | その他の地域（市など） | en | そのほかの地域（市など） | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | その他の地域（都市など） | ○ |  |
|  |  | fr・de・es・it・pt-BR | そのほかの区域（市など） | ○ |  |
| `holidayPicker.none` | なし | 全部 | なし | ○ |  |
| `holidayPicker.search` | 国・地域を検索 | en | 国と地域を検索 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 国または地域を検索 | ○ |  |
|  |  | fr・de・es・it・pt-BR | 国や地域を検索 | ○ |  |
| `holidayPicker.subdivisionHint` | 州・地域を選ぶと、その地域の祝日が加わります | en・fr・es・it | 州や地域を選ぶと、その祝日が加わります | ○ |  |
|  |  | zh-Hans・zh-Hant | 州または地域を選ぶと、その地域の祝日が加わります | ○ |  |
|  |  | ko | 州や地域を選ぶと、その地域の祝日が加わります | ○ |  |
|  |  | de | その地域の祝日を追加するには、地域を選択してください | △ |  |
|  |  | pt-BR | 州や地域を選ぶと、そこの祝日が加わります | ○ |  |
| `holidayPicker.subdivisions` | 州・地域 | en・fr・es・it・pt-BR | 州と地域 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 州または地域 | ○ |  |
|  |  | de | 地域 | △ |  |
| `holidayPicker.subdivisions.footer` | 州・地域の名前は、データのままの表記（英語や現地の言葉）です。 | en | 州と地域の名前は、データのまま（英語か現地の言語で）表示されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 州または地域の名前はデータのまま（英語または現地の言語で）表示されます。 | ○ |  |
|  |  | ko | 州と地域の名前は、データにあるまま（英語または現地の言語で）表示します。 | ○ |  |
|  |  | fr | 州と地域の名前は、データのまま（英語または現地の言語で）表示されます。 | ○ |  |
|  |  | de | 地域の名前は、データに載っているとおりに表示されます（英語またはその国の言語で）。 | △ |  |
|  |  | es・it・pt-BR | 州と地域の名前は、データにあるまま（英語か現地の言語で）表示されます。 | ○ |  |
| `holidayPicker.title` | 表示する祝日 | 全部 | 表示する祝日 | ○ |  |
| `holidayPicker.wholeCountry` | 国全体 | en・ko・fr・de・es・it・pt-BR | 国全体 | ○ |  |
|  |  | zh-Hans・zh-Hant | 全国 | ○ |  |
| `import.close` | 閉じる | 全部 | 閉じる | ○ |  |
| `import.confirmLarge.cancel` | やめる | 全部 | キャンセル | ○ |  |
| `import.confirmLarge.import` | 取り込む | 全部 | 取り込む | ○ |  |
| `import.confirmLarge.more.one` | ほか %@ ページ | en・ko・fr・de・es・it・pt-BR | ほか %@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant | ほかに %@ ページ | ○ |  |
| `import.confirmLarge.more.other` | ほか %@ ページ | en・ko・fr・de・es・it・pt-BR | ほか %@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant | ほかに %@ ページ | ○ |  |
| `import.confirmLarge.separator` | 、 | en・ko・fr・de・es・it・pt-BR | , | ○ |  |
|  |  | zh-Hans・zh-Hant | 、 | ○ |  |
| `import.confirmLarge.text` | 取り込むと、線が %1$@ 本を超えるページがあります（%2$@）。この版では全部表示されますが、古い版の端末ではその一部が表示されません。取り込みますか？ | en | 取り込むと、%1$@ 本より多くの線があるページができます（%2$@）。この版ではすべて表示されますが、古い版の端末では一部が表示されません。それでも取り込みますか？ | ○ |  |
|  |  | zh-Hans | 取り込むと、線が %1$@ 本を超えるページができます（%2$@）。この版ではすべて表示されますが、古い版の入った端末では一部が表示されません。取り込みますか？ | ○ |  |
|  |  | zh-Hant | 取り込むと、線が %1$@ 本を超えるページができます（%2$@）。この版ではすべて表示されますが、古い版を入れた端末では一部が表示されません。取り込みますか？ | ○ |  |
|  |  | ko | 取り込むと、線が %1$@ 本を超えるページができます（%2$@）。この版ではすべて表示されますが、以前の版の端末では一部が表示されません。取り込みますか？ | ○ |  |
|  |  | fr | 取り込むと、%1$@ 本を超える線のあるページができます（%2$@）。この版ではすべて表示されますが、古い版の端末では一部しか表示されません。取り込みますか？ | ○ |  |
|  |  | de・es・it・pt-BR | 取り込むと、一部のページの線が %1$@ 本を超えます（%2$@）。この版ではすべて表示されますが、古い版の端末では一部しか表示されません。取り込みますか？ | ○ |  |
| `import.confirmLarge.title` | 線がとても多いページがあります | en・ko・fr・de | 線がとても多いページがあります | ○ |  |
|  |  | zh-Hans・zh-Hant・es・it・pt-BR | 線が非常に多いページがあります | ○ |  |
| `import.invalidJSON` | ファイルを読めませんでした | en・ko・de・es・pt-BR | ファイルを読み取れませんでした | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・it | ファイルを読み取れません | ○ |  |
| `import.notAnExport` | このファイルは手書きの書き出し（Web 版またはこのアプリ）ではありません | en | このファイルは（Web 版やこのアプリから）書き出した手書きのファイルではありません | ○ |  |
|  |  | zh-Hans・zh-Hant | このファイルは（Web 版またはこのアプリからの）手書きの内容の書き出しファイルではありません | ○ |  |
|  |  | ko | このファイルは手書きの書き出しファイル（Web 版またはこのアプリ）ではありません | ○ |  |
|  |  | fr・es・pt-BR | このファイルは（Web 版やこのアプリの）手書きの書き出しではありません | ○ |  |
|  |  | de・it | このファイルは（Web 版やこのアプリからの）手書きの書き出しではありません | ○ |  |
| `import.nothing` | 取り込むものはありませんでした（すべて取り込み済みです） | en・fr・de・es・it・pt-BR | 取り込むものがありません（すべて取り込み済みです） | ○ |  |
|  |  | zh-Hans・zh-Hant | 取り込める内容がありません（すべて取り込み済みです） | ○ |  |
|  |  | ko | 取り込むものがありません（すべて取り込みました） | ○ |  |
| `import.otherWeekStart.monday` | 取り込んだ週のページの一部は、週の始まりを月曜にすると見えます。 | en | 取り込んだ週のページの一部は、週を月曜始まりにすると表示されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 取り込んだ週のページのうち一部は、週の最初の日を月曜にすると見られます。 | ○ |  |
|  |  | ko | 取り込んだ週のページの一部は、週の最初の日を月曜にすると見えます。 | ○ |  |
|  |  | fr・de・pt-BR | 取り込んだ週のページの一部は、週が月曜に始まるときに現れます。 | ○ |  |
|  |  | es・it | 取り込んだ週のページの一部は、週が月曜に始まるときに見えます。 | ○ |  |
| `import.otherWeekStart.sunday` | 取り込んだ週のページの一部は、週の始まりを日曜にすると見えます。 | en | 取り込んだ週のページの一部は、週を日曜始まりにすると表示されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 取り込んだ週のページのうち一部は、週の最初の日を日曜にすると見られます。 | ○ |  |
|  |  | ko | 取り込んだ週のページの一部は、週の最初の日を日曜にすると見えます。 | ○ |  |
|  |  | fr・de・pt-BR | 取り込んだ週のページの一部は、週が日曜に始まるときに現れます。 | ○ |  |
|  |  | es・it | 取り込んだ週のページの一部は、週が日曜に始まるときに見えます。 | ○ |  |
| `import.progress.one` | 取り込んでいます… %1$@ / %2$@ ページ | en | 取り込んでいます… %2$@ ページ中 %1$@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de | 取り込んでいます… %1$@ / %2$@ ページ | ○ |  |
|  |  | es・it・pt-BR | 取り込んでいます… %2$@ ページ中 %1$@ | ○ |  |
| `import.progress.other` | 取り込んでいます… %1$@ / %2$@ ページ | en | 取り込んでいます… %2$@ ページ中 %1$@ ページ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de | 取り込んでいます… %1$@ / %2$@ ページ | ○ |  |
|  |  | es・it・pt-BR | 取り込んでいます… %2$@ ページ中 %1$@ | ○ |  |
| `import.progress.reading` | 取り込んでいます… | 全部 | 取り込んでいます… | ○ |  |
| `import.result.app` | 手書きを取り込みました（%1$@・%2$@） | en・ko・fr・de・es・it・pt-BR | 手書きを取り込みました（%1$@ · %2$@） | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を取り込みました（%1$@ · %2$@） | ○ |  |
| `import.result.pages.one` | %@ ページ | 全部 | %@ ページ | ○ |  |
| `import.result.pages.other` | %@ ページ | 全部 | %@ ページ | ○ |  |
| `import.result.strokes.one` | %@ 本 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 本の線 | ○ |  |
|  |  | ko | 線 %@ 本 | ○ |  |
| `import.result.strokes.other` | %@ 本 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 本の線 | ○ |  |
|  |  | ko | 線 %@ 本 | ○ |  |
| `import.result.web` | Web 版の手書きを取り込みました（%1$@・%2$@） | en・ko・fr・de・es・it・pt-BR | Web 版の手書きを取り込みました（%1$@ · %2$@） | ○ |  |
|  |  | zh-Hans・zh-Hant | Web 版の手書きの内容を取り込みました（%1$@ · %2$@） | ○ |  |
| `import.saveFailed` | 保存できませんでした: %@ | en・ko・es・pt-BR | 保存できませんでした: %@ | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・de・it | 保存できません: %@ | ○ |  |
| `import.skipped.one` | %@ ページは対象外のため飛ばしました | en | %@ ページは取り込めないため飛ばしました | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ ページを飛ばしました（取り込みの対象外） | ○ |  |
|  |  | ko | %@ ページは対象ではないので飛ばしました | ○ |  |
|  |  | fr・de・it・pt-BR | %@ ページは取り込めないので飛ばしました | ○ |  |
|  |  | es | 取り込めないので %@ ページを省きました | ○ |  |
| `import.skipped.other` | %@ ページは対象外のため飛ばしました | en | %@ ページは取り込めないため飛ばしました | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ ページを飛ばしました（取り込みの対象外） | ○ |  |
|  |  | ko | %@ ページは対象ではないので飛ばしました | ○ |  |
|  |  | fr・de・it・pt-BR | %@ ページは取り込めないので飛ばしました | ○ |  |
|  |  | es | 取り込めないので %@ ページを省きました | ○ |  |
| `import.title` | Web 版の手書きを取り込む | en・fr・de・es・it・pt-BR | Web 版から取り込む | △ |  |
|  |  | zh-Hans・zh-Hant | Web 版の手書きの内容を取り込む | ○ |  |
|  |  | ko | Web 版の手書きを取り込む | ○ |  |
| `import.unsupportedVersion` | このファイルは新しい形式です（v%@）。アプリを更新してください | en | このファイルは新しい形式（v%@）です。アプリを更新してください | ○ |  |
|  |  | zh-Hans・zh-Hant・fr | このファイルは新しい形式（v%@）を使っています。アプリを更新してください | ○ |  |
|  |  | ko | このファイルは新しい形式です（v%@）。アプリをアップデートしてください | ○ |  |
|  |  | de | このファイルは新しい形式（v%@）です。アプリをアップデートしてください | ○ |  |
|  |  | es・it・pt-BR | このファイルは新しい形式（v%@）を使っています。アプリをアップデートしてください | ○ |  |
| `info.translationNote` | このアプリの訳は AI で作り、日本語に訳し戻して確かめました。まだネイティブの確認は受けていません。誤りを見つけたら syfan0@gmail.com までお知らせください。 | en・fr・es・it・pt-BR | このアプリの訳は AI で作り、日本語に訳し戻して確かめました。母語話者の確認はまだ受けていません。誤りを見つけたら syfan0@gmail.com までお書きください。 | ○ |  |
|  |  | zh-Hans | このアプリの訳文は AI が作り、日本語に訳し戻して照合しました。今のところ母語話者の確認は受けていません。誤りを見つけたら syfan0@gmail.com までお書きください。 | ○ |  |
|  |  | zh-Hant | このアプリの訳文は AI が作り、日本語に訳し戻して照合しています。今のところ母語話者の確認は受けていません。誤りを見つけたら syfan0@gmail.com までお便りください。 | ○ |  |
|  |  | ko | このアプリの翻訳は AI で作り、日本語に訳し戻して確かめました。まだ母語話者の確認は受けていません。誤りを見つけたら syfan0@gmail.com にお知らせください。 | ○ |  |
|  |  | de | このアプリの訳は AI で作り、日本語への逆翻訳で確かめました。母語話者の確認はまだ受けていません。誤りを見つけたら syfan0@gmail.com までお書きください。 | ○ |  |
| `kit.app.name` | てがきカレンダー | en | Tegaki（手書き。ローマ字の名前） | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Tegaki（ローマ字の名前） | △ |  |
| `kit.budget.count.one` | %@ 本 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 本の線 | ○ |  |
|  |  | ko | 線 %@ 本 | ○ |  |
| `kit.budget.count.other` | %@ 本 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 本の線 | ○ |  |
|  |  | ko | 線 %@ 本 | ○ |  |
| `kit.budget.page.day` | 日のページ（%@） | 全部 | 日のページ（%@） | ○ |  |
| `kit.budget.page.month` | 月のページ（%@） | 全部 | 月のページ（%@） | ○ |  |
| `kit.budget.page.week` | 週のページ（%@） | 全部 | 週のページ（%@） | ○ |  |
| `kit.budget.page.year` | 年のページ（%@） | 全部 | 年のページ（%@） | ○ |  |
| `kit.export.jsonFileName` | てがきカレンダー 手書き %@.json | en | Tegaki の手書き %@.json | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Tegaki 手書き %@.json | △ |  |
| `kit.export.kind.day` | 日 | en・zh-Hans・zh-Hant・ko・it | 日 | ○ |  |
|  |  | fr | 日（Jour） | ○ |  |
|  |  | de | 日（Tag） | ○ |  |
|  |  | es | 日（Día） | ○ |  |
|  |  | pt-BR | 日（Dia） | ○ |  |
| `kit.export.kind.month` | 月 | 全部 | 月 | ○ |  |
| `kit.export.kind.week` | 週 | 全部 | 週 | ○ |  |
| `kit.export.kind.year` | 年 | 全部 | 年 | ○ |  |
| `kit.holiday.dayOff` | 振替の休み | en | 休み | △ |  |
|  |  | zh-Hans・zh-Hant | 休日 | △ |  |
|  |  | ko・fr・de・es・it・pt-BR | 休みの日 | △ |  |
| `kit.holiday.estimatedSuffix` | （推定） | en・ko・fr・de・es・it・pt-BR |  （推定） | ○ |  |
|  |  | zh-Hans | （推算） | ○ |  |
|  |  | zh-Hant | （推定） | ○ |  |
| `kit.layout.more.one` | +%@件 | en・fr・de・es・it・pt-BR | +ほか %@ 件 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | +%@ 件 | ○ |  |
| `kit.layout.more.other` | +%@件 | en・fr・de・es・it・pt-BR | +ほか %@ 件 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | +%@ 件 | ○ |  |
| `kit.legal.appleEULATitle` | 使用許諾契約（Apple 標準 EULA） | en・pt-BR | 利用規約（Apple の標準 EULA） | △ |  |
|  |  | zh-Hans・zh-Hant | 利用条項（Apple 標準 EULA） | △ |  |
|  |  | ko | 利用規約（Apple 標準 EULA） | △ |  |
|  |  | fr・es・it | 利用条件（Apple の標準 EULA） | △ |  |
|  |  | de | 利用条件（Apple 標準 EULA） | △ |  |
| `kit.plan.badge.readOnly` | 閲覧専用 | en・zh-Hans・zh-Hant | 閲覧のみ | ○ |  |
|  |  | ko | 閲覧専用 | ○ |  |
|  |  | fr・es・it・pt-BR | 読み取り専用 | ○ |  |
|  |  | de | 見るだけ | ○ |  |
| `kit.plan.cancelPath` | 「設定」›「Apple Account」›「サブスクリプション」 | en・fr・de・it・pt-BR | 設定 > お名前 > サブスクリプション | △ |  |
|  |  | zh-Hans・zh-Hant | 「設定」> お名前 >「サブスクリプション」 | △ |  |
|  |  | ko | 設定 > ユーザーの名前 > サブスクリプション（購読） | △ |  |
|  |  | es | 設定（Ajustes／Configuración）> お名前 > サブスクリプション | △ |  |
| `kit.plan.date.expires` | 有効期限 | en・es・it | 期限 | ○ |  |
|  |  | zh-Hans・zh-Hant・de・pt-BR | 有効期限 | ○ |  |
|  |  | ko | 満了日 | ○ |  |
|  |  | fr | 期限の日 | ○ |  |
| `kit.plan.date.graceUntil` | 猶予の期限 | 全部 | 猶予期間の終わり | ○ |  |
| `kit.plan.date.renews` | 次回更新 | en・ko・fr・es・it・pt-BR | 次の更新 | ○ |  |
|  |  | zh-Hans・zh-Hant | 次回の更新 | ○ |  |
|  |  | de | 次の延長 | ○ |  |
| `kit.plan.date.trialEnds` | 試用の終了 | en | 無料トライアルの終わり | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・es・it・pt-BR | お試しの終わり | ○ |  |
|  |  | ko | 体験の終わり | ○ |  |
|  |  | de | お試し期間の終わり | ○ |  |
| `kit.plan.date.trialEndsPaid` | 試用の終了（有料に移行） | en | 無料トライアルの終わり（その後は有料） | ○ |  |
|  |  | zh-Hans・zh-Hant | お試しの終わり（その後は有料に切り替わる） | ○ |  |
|  |  | ko | 体験の終わり（その後は有料に切り替わる） | ○ |  |
|  |  | fr・es・it・pt-BR | お試しの終わり（その後は有料） | ○ |  |
|  |  | de | お試し期間の終わり（その後は有料） | ○ |  |
| `kit.plan.monthly` | 月額 | en・fr・es・it・pt-BR | 月額 | ○ |  |
|  |  | zh-Hans | 月ごと | ○ |  |
|  |  | zh-Hant | 月払い | ○ |  |
|  |  | ko | 月間 | ○ |  |
|  |  | de | 毎月 | ○ |  |
| `kit.plan.note.billingRetry` | お支払いに問題があります。%@でお支払い方法を確認してください。 | en・fr | 支払いに問題があります。%@ で支払い方法を確かめてください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | お支払いに問題があります。%@で支払い方法を確かめてください。 | ○ |  |
|  |  | ko・de・es・it・pt-BR | お支払いに問題があります。%@ で支払い方法を確かめてください。 | ○ |  |
| `kit.plan.note.expired` | サブスクリプションの期限が切れています。 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 購読の期限が切れました。 | ○ |  |
|  |  | ko | 購読が満了しました。 | ○ |  |
| `kit.plan.note.notSubscribed` | まだ購読していません。 | 全部 | まだ購読していません。 | ○ |  |
| `kit.plan.note.revoked` | 購入が返金または取り消されました。 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 購入は返金または取り消しになりました。 | ○ |  |
|  |  | ko | 購入が返金されたか、取り消されました。 | ○ |  |
| `kit.plan.note.unknown` | 購入の状態を確認できていません。回線が戻ると自動で確認します。 | en・de | 購入を確かめられませんでした。オンラインに戻ると自動で確かめます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 今は購入の状態を確かめられません。ネットワークが戻ると自動で確かめます。 | ○ |  |
|  |  | ko | 購入の状態を確かめられませんでした。インターネットにまた接続すると自動で確かめます。 | ○ |  |
|  |  | fr | 購入の状態を確かめられませんでした。接続が戻ると自動で確かめます。 | ○ |  |
|  |  | es・it・pt-BR | 購入を確かめられませんでした。接続が戻ると自動で確かめます。 | ○ |  |
| `kit.plan.paymentPath` | 「設定」›「Apple Account」›「お支払いと配送先」 | en | 設定 > お名前 > お支払いと配送先 | △ |  |
|  |  | zh-Hans・zh-Hant | 「設定」> お名前 >「お支払いと配送先」 | △ |  |
|  |  | ko | 設定 > ユーザーの名前 > お支払いと配送 | △ |  |
|  |  | fr・pt-BR | 設定 > お名前 > 支払いと配送 | △ |  |
|  |  | de・it | 設定 > お名前 > お支払いと配送 | △ |  |
|  |  | es | 設定（Ajustes／Configuración）> お名前 > 支払いと配送 | △ |  |
| `kit.plan.perPeriod.monthly` | /月 | 全部 | /月 | ○ |  |
| `kit.plan.perPeriod.yearly` | /年 | 全部 | /年 | ○ |  |
| `kit.plan.savings.one` | %@ か月分お得 | en・de | %@ か月分お得 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・it・pt-BR | %@ か月分節約 | △ |  |
|  |  | fr | %@ か月分の節約 | △ |  |
|  |  | es | %@か月節約してください | △ |  |
| `kit.plan.savings.other` | %@ か月分お得 | en・de | %@ か月分お得 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・it・pt-BR | %@ か月分節約 | △ |  |
|  |  | fr | %@ か月分の節約 | △ |  |
|  |  | es | %@か月節約してください | △ |  |
| `kit.plan.status.billingRetry` | お支払いに問題（閲覧専用） | en | 支払いの問題（閲覧のみ） | ○ |  |
|  |  | zh-Hans・zh-Hant | 支払いに問題あり（閲覧のみ） | ○ |  |
|  |  | ko | お支払いの問題（閲覧専用） | ○ |  |
|  |  | fr・es・it・pt-BR | 支払いの問題（読み取り専用） | ○ |  |
|  |  | de | 支払いの問題（見るだけ） | ○ |  |
| `kit.plan.status.expired` | 期限切れ（閲覧専用） | en・zh-Hans・zh-Hant | 期限切れ（閲覧のみ） | ○ |  |
|  |  | ko | 満了（閲覧専用） | ○ |  |
|  |  | fr・es・it・pt-BR | 期限切れ（読み取り専用） | ○ |  |
|  |  | de | 期限切れ（見るだけ） | ○ |  |
| `kit.plan.status.notSubscribed` | 未購入（閲覧専用） | en・zh-Hans・zh-Hant | 未購入（閲覧のみ） | ○ |  |
|  |  | ko | 未購入（閲覧専用） | ○ |  |
|  |  | fr・es・it・pt-BR | 未購入（読み取り専用） | ○ |  |
|  |  | de | 未購入（見るだけ） | ○ |  |
| `kit.plan.status.revoked` | 返金済み（閲覧専用） | en・zh-Hans・zh-Hant | 返金済み（閲覧のみ） | ○ |  |
|  |  | ko | 返金済み（閲覧専用） | ○ |  |
|  |  | fr・es・it・pt-BR | 返金済み（読み取り専用） | ○ |  |
|  |  | de | 返金済み（見るだけ） | ○ |  |
| `kit.plan.status.subscribed` | %@・有効 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ · 有効 | ○ |  |
|  |  | ko | %@ · 使用中 | ○ |  |
| `kit.plan.status.subscribedGrace` | %@・請求に問題（猶予中） | en・fr・de・es・it・pt-BR | %@ · 支払いの問題（猶予期間） | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ · 支払いに問題あり（猶予期間中） | ○ |  |
|  |  | ko | %@ · お支払いの問題（猶予期間） | ○ |  |
| `kit.plan.status.trial` | %@・試用中 | en | %@ · 無料トライアル | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・es・it・pt-BR | %@ · お試し中 | ○ |  |
|  |  | ko | %@ · 体験中 | ○ |  |
|  |  | de | %@ · お試し期間 | ○ |  |
| `kit.plan.status.unknown` | 確認中（閲覧専用） | en | 確かめています（閲覧のみ） | ○ |  |
|  |  | zh-Hans・zh-Hant | 確認中（閲覧のみ） | ○ |  |
|  |  | ko | 確かめています（閲覧専用） | ○ |  |
|  |  | fr・es・it・pt-BR | 確かめています（読み取り専用） | ○ |  |
|  |  | de | 確かめています（見るだけ） | ○ |  |
| `kit.plan.yearly` | 年額 | en・fr・es・it・pt-BR | 年額 | ○ |  |
|  |  | zh-Hans | 年ごと | ○ |  |
|  |  | zh-Hant | 年払い | ○ |  |
|  |  | ko | 年間 | ○ |  |
|  |  | de | 毎年 | ○ |  |
| `license.contributors` | Contributors: %@ | en | 協力者: %@ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Contributors（協力者）: %@（英語のまま） | ○ |  |
| `license.holidayData` | 祝日データ：python-holidays（MIT ライセンス） | 全部 | 祝日のデータ: python-holidays（MIT ライセンス） | ○ |  |
| `notice.calendar.denied` | 予定を表示するには設定でカレンダーを「フルアクセス」にしてください。 | en・ko・fr・de・it・pt-BR | 予定を表示するには、設定でカレンダーを「フルアクセス」にしてください。 | ○ |  |
|  |  | zh-Hans | 予定を表示するには、「設定」でカレンダーを「フルアクセス」にしてください。 | ○ |  |
|  |  | zh-Hant | 予定を表示するには、「設定」でカレンダーを「フルアクセス権限」にしてください。 | ○ |  |
|  |  | es | 予定を表示するには、設定（Ajustes／Configuración）でカレンダーを「フルアクセス」にしてください。 | △ |  |
| `notice.calendar.denied.openSettings` | 設定を開く | 全部 | 設定を開く | ○ |  |
| `notice.calendar.notDetermined` | 予定を表示するにはカレンダーの読み取りを許可してください。 | en・zh-Hans・ko・fr・de・es・it・pt-BR | 予定を表示するには、カレンダーへのアクセスを許可してください。 | △ |  |
|  |  | zh-Hant | 予定を表示するには、カレンダーの利用を許可してください。 | △ |  |
| `notice.calendar.notDetermined.allow` | 許可する | en・fr・de・es・it・pt-BR | 許可する | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 許可 | ○ |  |
| `notice.calendar.restricted` | この端末ではカレンダーへのアクセスが制限されています。手書きだけ使えます。 | en | この端末ではカレンダーへのアクセスが制限されています。手書きはこのままできます。 | △ |  |
|  |  | zh-Hans | この端末のカレンダーへのアクセスは制限されています。手書きはこのまま使えます。 | △ |  |
|  |  | zh-Hant | この端末のカレンダーの利用権限は制限されています。手書きはこのまま使えます。 | △ |  |
|  |  | ko | この端末ではカレンダーへのアクセスが制限されています。手書きは使えます。 | △ |  |
|  |  | fr・it・pt-BR | この端末ではカレンダーへのアクセスが制限されています。それでも手書きはできます。 | △ |  |
|  |  | de | この端末ではカレンダーへのアクセスが制限されています。手書きはそれでも使えます。 | △ |  |
|  |  | es | この端末ではカレンダーへのアクセスが制限されています。手書きは続けられます。 | △ |  |
| `notice.readOnly.button` | 購読する | en・fr・de・es・it・pt-BR | 購読する | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 購読 | ○ |  |
| `notice.readOnly.text` | 閲覧専用です。手書きと予定の作成は購読すると使えます。 | en | 閲覧のみです。手書きと予定の作成には購読してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 閲覧のみ。購読すると手書きと予定の作成ができます。 | ○ |  |
|  |  | ko | 閲覧専用です。購読すると手書きと予定の作成を使えます。 | ○ |  |
|  |  | fr・es・it・pt-BR | 読み取り専用。手書きと予定の作成には購読してください。 | ○ |  |
|  |  | de | 見るだけ。手書きと予定の作成には購読してください。 | ○ |  |
| `onboarding.access.text` | 次の画面で、カレンダーへの「フルアクセス」を求めます。予定を手帳のページに表示し、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取りだけの許可が無いため、フルアクセスになります。予定はこの端末の中だけで扱い、開発者やほかの誰にも送りません。 | en | 次の画面で、アプリがカレンダーへの「フルアクセス」を求めます。手帳のページに予定を表示するためと、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の許可がないので、フルアクセスにする必要があります。予定はこの端末の中だけで扱われ、開発者にもほかの誰にも送られません。 | ○ |  |
|  |  | zh-Hans | 次の画面で、カレンダーの「フルアクセス」の権限を求めます。手帳のページに予定を表示するため、また手書きの内容から予定を作成するためです。<br><br>iOS と iPadOS には読み取り専用の権限がないため、「フルアクセス」が必要です。予定はこのデバイス上でのみ処理され、開発者やその他の誰にも送信されません。 | ○ |  |
|  |  | zh-Hant | 次の画面でカレンダーの「フルアクセス権限」を求めます。手帳のページに予定を表示するためと、手書きの内容から予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の権限がないので、「フルアクセス権限」が必要です。予定はこの端末の中だけで処理され、開発者にもほかの誰にも送られません。 | ○ |  |
|  |  | ko | 次の画面でカレンダーの「フルアクセス」を求めます。予定をプランナーのページに表示し、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の権限がないので、フルアクセスが必要です。予定はこの端末の中だけで扱い、開発者にもほかの誰にも送りません。 | ○ |  |
|  |  | fr | 次の画面でカレンダーへの「フルアクセス」を求めます。手帳のページに予定を表示するためと、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の許可がないので、フルアクセスにする必要があります。予定はこの端末の中だけで処理され、開発者にもほかの誰にも送られません。 | ○ |  |
|  |  | de | 次の画面でカレンダーへの「フルアクセス」を求めます。これで予定をプランナーのページに表示し、手書きから予定を作れます。<br><br>iOS と iPadOS には読み取りだけの権限がないので、フルアクセスが必要です。予定はこの端末の中だけで処理され、開発者にもほかの人にも送られません。 | ○ |  |
|  |  | es | 次の画面でカレンダーへの「フルアクセス」を求めます。手帳のページに予定を表示し、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の許可がないので、フルアクセスでなければなりません。予定はこの端末の中だけで扱われ、開発者にもほかの誰にも送られません。 | ○ |  |
|  |  | it | 次の画面でカレンダーへの「フルアクセス」を求めます。手帳のページに予定を表示するためと、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の許可がないので、フルアクセスでなければなりません。予定はこの端末の中だけで扱われ、開発者にもほかの人にも送られません。 | ○ |  |
|  |  | pt-BR | 次の画面で、アプリがカレンダーへの「フルアクセス」を求めます。手帳のページに予定を表示し、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の許可がないので、フルアクセスである必要があります。予定はこの端末の中だけで扱われ、開発者にもほかの誰にも送られません。 | ○ |  |
| `onboarding.access.title` | カレンダーへのアクセス | en・zh-Hans・ko・fr・de・es・it・pt-BR | カレンダーへのアクセス | ○ |  |
|  |  | zh-Hant | カレンダーの利用権限 | ○ |  |
| `onboarding.account.text` | このアプリは、この端末の「カレンダー」に入っている予定を表示します。<br><br>%@ | en | このアプリは、この端末のカレンダーアプリにある予定を表示します。<br><br>%@ | ○ |  |
|  |  | zh-Hans・zh-Hant | このアプリは、この端末の「カレンダー」の予定を表示します。<br><br>%@ | ○ |  |
|  |  | ko | このアプリは、この端末の「カレンダー」にある予定を表示します。<br><br>%@ | ○ |  |
|  |  | fr・es・it・pt-BR | このアプリは、この端末のカレンダーアプリの予定を表示します。<br><br>%@ | ○ |  |
|  |  | de | このアプリは、この端末の「カレンダー」アプリの予定を表示します。<br><br>%@ | ○ |  |
| `onboarding.account.title` | カレンダーのアカウント | 全部 | カレンダーのアカウント | ○ |  |
| `onboarding.askPermission` | 許可の画面を出す | en・fr・es・it・pt-BR | 許可の画面を出す | ○ |  |
|  |  | zh-Hans | 権限のリクエストを表示する | ○ |  |
|  |  | zh-Hant | 権限の画面を出す | ○ |  |
|  |  | ko | 権限の画面を表示 | ○ |  |
|  |  | de | 権限の確認を出す | ○ |  |
| `onboarding.dayPageTap` | 年のページは日付や左端の数字（今月のその日）、月のページは日付の数字を指でタップ、週・月・年のページはマスを指でダブルタップすると、その日のページが開きます。 | en | 指で日のページを開くには、年のページで日付か左端の数字（今月のその日）をタップするか、月のページで日付の数字をタップするか、週・月・年のページでセルをダブルタップします。 | ○（2 回目） |  |
|  |  | zh-Hans・zh-Hant | 日のページを開くには: 年のページで日付か左端の数字（今月のその日）を指でタップする、月のページで日付の数字をタップする、または週・月・年のページのマスを指でダブルタップします。 | ○ |  |
|  |  | ko | 年のページでは日付か左端の数字（今月のその日）を、月のページでは日付の数字を指でタップし、週・月・年のページではマスを指でダブルタップすると、その日のページが開きます。 | ○ |  |
|  |  | fr・es・it | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、マスを 2 回タップしてください。 | ○（2 回目） |  |
|  |  | de | 指で日のページを開くには次のとおりです: 年のページで日付か左端の数字（今の月のその日）をタップするか、月のページで日付の数字をタップするか、週・月・年のページで枠（Feld）をダブルタップしてください。 | ○（2 回目） |  |
|  |  | pt-BR | 指で日のページを開くには: 年のページでは、日付か左端の数字（今の月のその日）をタップしてください。月のページでは、日付の数字をタップしてください。週・月・年のページでは、セルを 2 回タップしてください。 | ○（2 回目） |  |
| `onboarding.icloud.text` | 手書きはこの端末と、あなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きが見られます。<br><br>iCloud にサインインしていないときは、この端末の中だけに保存します。iCloud の設定は要りません（この端末でサインインしていれば自動で使われます）。<br><br>手書きは開発者には見えません。iCloud の容量はあなたのものを使います。 | en | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。<br><br>iCloud にサインインしていなければ、この端末にだけ保存されます。iCloud の設定は要りません（この端末でサインインしていれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。あなた自身の iCloud の容量を使います。 | ○ |  |
|  |  | zh-Hans | 手書きの内容はこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きの内容を見られます。<br><br>iCloud にログインしていないときは、この端末にだけ保存されます。iCloud の設定は要りません（この端末でログインしていれば自動で使われます）。<br><br>開発者はあなたの手書きの内容を見られません。使うのはあなた自身の iCloud の容量です。 | ○ |  |
|  |  | zh-Hant | 手書きの内容はこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きの内容を見られます。<br><br>iCloud にログインしていないときは、この端末にだけ保存されます。iCloud を設定する必要はありません（この端末でログインしていれば自動で使われます）。<br><br>開発者はあなたの手書きの内容を見られません。使うのはあなた自身の iCloud の容量です。 | ○ |  |
|  |  | ko | 手書きはこの端末とユーザーの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。<br><br>iCloud にログインしていないときは、この端末の中にだけ保存します。iCloud の設定は要りません（この端末でログインしていれば自動で使われます）。<br><br>開発者は手書きを見られません。iCloud の保存容量はユーザーのものを使います。 | ○ |  |
|  |  | fr | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも見られます。<br><br>iCloud に接続していなければ、この端末にだけ保存されます。iCloud の設定は要りません（この端末で接続していれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。使われるのはあなた自身の iCloud の容量です。 | ○ |  |
|  |  | de | 手書きはこの端末とあなたの iCloud に保存されます。同じ手書きをほかの iPad や iPhone でも見られます。<br><br>iCloud にログインしていなければ、この端末にだけ保存されます。iCloud の設定は要りません（この端末でログインしていれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。使うのはあなた自身の iCloud の容量です。 | ○ |  |
|  |  | es | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。<br><br>iCloud にサインインしていなければ、この端末にだけ保存されます。iCloud を設定する必要はありません（この端末でサインインしていれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。使うのはあなた自身の iCloud の容量です。 | ○ |  |
|  |  | it | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。<br><br>iCloud にサインインしていなければ、この端末にだけ保存されます。iCloud を設定する必要はありません（この端末でサインインしていれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。使うのはあなたの iCloud の容量です。 | ○ |  |
|  |  | pt-BR | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。<br><br>iCloud に接続していなければ、この端末にだけ保存されます。iCloud を設定する必要はありません（この端末で接続していれば自動で使われます）。<br><br>開発者はあなたの手書きを見られません。使うのはあなた自身の iCloud の容量です。 | ○ |  |
| `onboarding.icloud.title` | iCloud と手書きの保存 | en・ko・fr・de・es・it | iCloud と手書きの保存 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud と手書きの内容の保存 | ○ |  |
|  |  | pt-BR | iCloud と手書きの保存のしかた | ○ |  |
| `onboarding.next` | 次へ | 全部 | 次へ | ○ |  |
| `onboarding.openSettings` | 設定アプリを開く | en・ko・fr・es・it・pt-BR | 設定アプリを開く | ○ |  |
|  |  | zh-Hans・zh-Hant・de | 「設定」アプリを開く | ○ |  |
| `onboarding.pen.text` | Apple Pencil で紙に書きます。指はスクロール・ピンチ拡大・予定のタップに使います。手のひらが触れても線は引かれません。<br><br>指でも書きたいときは、ツールバーの「指でも書く」をオンにしてください。Apple Pencil のダブルタップ／スクイーズは、iPad の「設定 › Apple Pencil」で選んだ動作どおりにペンと消しゴムを切り替えます。<br><br>%@ | en | Apple Pencil で紙に書きます。指ではスクロール、ピンチで拡大縮小、予定のタップをします。手のひらが画面に触れても線は引かれません。<br><br>指でも書くには、ツールバーの「指で描く」をオンにします。Apple Pencil のダブルタップやスクイーズで、iPad の設定 > Apple Pencil で選んだ動作に従い、ペンと消しゴムが切り替わります。<br><br>%@ | ○ |  |
|  |  | zh-Hans | Apple Pencil で紙に書きます。指はスクロール、2 本指のピンチで拡大縮小、予定のタップに使います。手のひらが画面に触れても線は引かれません。<br><br>指でも書きたいときは、ツールバーの「指で書く」をオンにします。Apple Pencil をダブルタップまたはスクイーズすると、iPad の「設定」> Apple Pencil で選んだ操作に従ってペンと消しゴムが切り替わります。<br><br>%@ | ○ |  |
|  |  | zh-Hant | Apple Pencil で紙に書きます。指はスクロール、2 本指のピンチで拡大縮小、予定のタップに使います。手のひらが画面に触れても線は引かれません。<br><br>指でも書きたいときは、ツールバーの「指で書く」をオンにします。Apple Pencil をダブルタップまたはスクイーズすると、iPad の「設定」> Apple Pencil で選んだ動作に従ってペンと消しゴムが切り替わります。<br><br>%@ | ○ |  |
|  |  | ko | Apple Pencil で紙に書きます。指はスクロール、2 本指の拡大・縮小、予定のタップに使います。手のひらが触れても線は引かれません。<br><br>指でも書きたいときは、ツールバーの「指で書く」をオンにしてください。Apple Pencil のダブルタップとスクイーズは、iPad の設定 > Apple Pencil で選んだ動作のとおりにペンと消しゴムを切り替えます。<br><br>%@ | ○ |  |
|  |  | fr | Apple Pencil で紙に書きます。指はスクロール、つまんでの拡大縮小、予定のタップに使います。手のひらが画面に触れても線は引かれません。<br><br>指でも書くには、ツールバーの「指で書く」をオンにします。Apple Pencil のダブルタップとスクイーズ（つまむ動作）は、iPad の設定 > Apple Pencil で選んだ動作に従ってペンと消しゴムを切り替えます。<br><br>%@ | ○ |  |
|  |  | de | Apple Pencil で紙に書きます。指ではスクロール、拡大縮小（2 本の指）、予定のタップをします。手のひらは画面に触れても線を引きません。<br><br>指でも書くには、ツールバーの「指で描く」をオンにします。Apple Pencil のダブルタップと押す動作（スクイーズ）は、iPad の「設定」>「Apple Pencil」で選んだ動作に応じて、ペンと消しゴムを切り替えます。<br><br>%@ | ○ |  |
|  |  | es | Apple Pencil で紙に書きます。指はスクロール、2 本の指での拡大、予定のタップに使います。手のひらは画面に触れても線を引きません。<br><br>指でも書くには、ツールバーの「指で描く」をオンにします。Apple Pencil のダブルタップとにぎる動作（スクイーズ）は、iPad の設定（Ajustes／Configuración）> Apple Pencil で選んだ動作に従って、ペンと消しゴムを切り替えます。<br><br>%@ | △ |  |
|  |  | it | Apple Pencil で紙に書きます。指はスクロール、2 本の指での拡大、予定のタップに使います。手のひらは画面に触れても線を引きません。<br><br>指でも書くには、ツールバーの「指で書く」をオンにします。Apple Pencil のダブルタップと押す動作（スクイーズ）は、iPad の設定 > Apple Pencil で選んだ動作に従って、ペンと消しゴムを切り替えます。<br><br>%@ | ○ |  |
|  |  | pt-BR | Apple Pencil で紙に書きます。指はスクロール、2 本の指での拡大、予定のタップに使います。手のひらは画面に触れても線を引きません。<br><br>指でも書くには、ツールバーの「指で線を引く」をオンにします。Apple Pencil のダブルタップとにぎる動作（スクイーズ）は、iPad の設定 > Apple Pencil で選んだ動作に従って、ペンと消しゴムを切り替えます。<br><br>%@ | ○ |  |
| `onboarding.pen.title` | ペンで書き、指で動かす | 全部 | ペンで書き、指で動かす | ○ |  |
| `paper.freeMemo` | 自由メモ | 全部 | 自由メモ | ○ |  |
| `paper.memo` | メモ | 全部 | メモ | ○ |  |
| `paywall.after.paid` | %@。自動更新です。いつでも解約できます。 | en・ko | %@。自動で更新されます。いつでも解約できます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %@。自動で更新します。いつでも解約できます。 | ○ |  |
|  |  | fr・es・it・pt-BR | %@。自動更新。いつでも解約できます。 | ○ |  |
|  |  | de | %@。自動延長。いつでも解約できます。 | ○ |  |
| `paywall.after.trial` | 試用後は %@。いつでも解約できます。 | en・de | その後は %@。いつでも解約できます。 | ○ |  |
|  |  | zh-Hans・zh-Hant・es・it・pt-BR | お試しの後は %@。いつでも解約できます。 | ○ |  |
|  |  | ko | 体験の後は %@。いつでも解約できます。 | ○ |  |
|  |  | fr | お試しの後: %@。いつでも解約できます。 | ○ |  |
| `paywall.billingRetryLead` | お支払いに問題があります。%@でお支払い方法を確認してください。 | en・fr | 支払いに問題があります。%@ で支払い方法を確かめてください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | お支払いに問題があります。%@で支払い方法を確かめてください。 | ○ |  |
|  |  | ko・de・es・it・pt-BR | お支払いに問題があります。%@ で支払い方法を確かめてください。 | ○ |  |
| `paywall.blockedLead` | 書く・消す・予定を作るには購読が必要です。 | en・fr・es・it・pt-BR | 書く・消す・予定を作るには購読してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・de | 書く・消す・予定の作成には購読が必要です。 | ○ |  |
| `paywall.blockedTrial.one` | %@ 日間無料で試せます。 | en・fr・de・es・it・pt-BR |  %@ 日間、無料で試せます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ 日間、無料で試せます。 | ○ |  |
|  |  | ko |  %@ 日間、無料で体験できます。 | ○ |  |
| `paywall.blockedTrial.other` | %@ 日間無料で試せます。 | en・fr・de・es・it・pt-BR |  %@ 日間、無料で試せます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ 日間、無料で試せます。 | ○ |  |
|  |  | ko |  %@ 日間、無料で体験できます。 | ○ |  |
| `paywall.cta.buy` | 購入する | en・zh-Hans・zh-Hant・ko | 購入 | ○ |  |
|  |  | fr・de・es・it・pt-BR | 購入する | ○ |  |
| `paywall.cta.trial.one` | %@ 日間無料で試す | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 日間無料で試す | ○ |  |
|  |  | ko | %@ 日間無料で体験 | ○ |  |
| `paywall.cta.trial.other` | %@ 日間無料で試す | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 日間無料で試す | ○ |  |
|  |  | ko | %@ 日間無料で体験 | ○ |  |
| `paywall.disclosure.paid` | サブスクリプションは自動更新です。現在の期間が終わる 24 時間前までに解約しない限り、同じ期間・同じ価格で更新され、Apple Account に請求されます。料金は購入の確認時に請求されます。解約は端末の%@からいつでもできます。解約しても、支払い済みの期間が終わるまで使えます。 | en | サブスクリプションは自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。購入を確定したときに請求されます。端末の %@ でいつでも解約できます。解約した後も、支払い済みの期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | サブスクリプションは自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、あなたの Apple アカウントに課金されます。料金は購入を確定したときに課金されます。端末の%@でいつでも解約できます。解約後も、支払い済みの期間が終わるまで使えます。 | ○ |  |
|  |  | ko | 購読は自動で更新されます。今の期間が終わる少なくとも 24 時間前までに解約しないと、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。料金は購入を確定するときに請求されます。解約は端末の %@ でいつでもできます。解約しても、支払った期間が終わるまで使えます。 | ○ |  |
|  |  | fr | 購読は自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントから引き落とされます。金額は購入の確定のときに引き落とされます。端末の %@ でいつでも解約できます。解約の後も、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | de | 購読は自動で延長されます。今の期間の終わりの 24 時間以上前に解約しない限り、同じ期間・同じ価格で延長され、Apple アカウントに請求されます。料金は購入の確定のときに請求されます。端末の %@ でいつでも解約できます。解約の後も、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | es・it | 購読は自動で更新されます。今の期間の終わりの少なくとも 24 時間前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。金額は購入の確定のときに請求されます。端末の %@ でいつでも解約できます。解約の後、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | pt-BR | 購読は自動で更新されます。今の期間の終わりの少なくとも 24 時間前に解約しない限り、同じ期間・同じ価格で更新され、金額は Apple アカウントに請求されます。金額は購入の確定のときに請求されます。端末の %@ でいつでも解約できます。解約の後、支払った期間の終わりまでアプリを使えます。 | ○ |  |
| `paywall.disclosure.trial` | サブスクリプションは自動更新です。現在の期間が終わる 24 時間前までに解約しない限り、同じ期間・同じ価格で更新され、Apple Account に請求されます。料金は無料試用の終了時に請求されます。解約は端末の%@からいつでもできます。解約しても、支払い済みの期間が終わるまで使えます。 | en | サブスクリプションは自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。無料トライアルが終わると請求されます。端末の %@ でいつでも解約できます。解約した後も、支払い済みの期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | サブスクリプションは自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、あなたの Apple アカウントに課金されます。料金は無料トライアルが終わったときに課金されます。端末の%@でいつでも解約できます。解約後も、支払い済みの期間が終わるまで使えます。 | ○ |  |
|  |  | ko | 購読は自動で更新されます。今の期間が終わる少なくとも 24 時間前までに解約しないと、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。料金は無料体験が終わるときに請求されます。解約は端末の %@ でいつでもできます。解約しても、支払った期間が終わるまで使えます。 | ○ |  |
|  |  | fr | 購読は自動で更新されます。今の期間が終わる 24 時間以上前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントから引き落とされます。金額は無料のお試しの終わりに引き落とされます。端末の %@ でいつでも解約できます。解約の後も、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | de | 購読は自動で延長されます。今の期間の終わりの 24 時間以上前に解約しない限り、同じ期間・同じ価格で延長され、Apple アカウントに請求されます。料金は無料のお試し期間の終わりに請求されます。端末の %@ でいつでも解約できます。解約の後も、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | es | 購読は自動で更新されます。今の期間の終わりの少なくとも 24 時間前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。金額は無料のお試しが終わるときに請求されます。端末の %@ でいつでも解約できます。解約の後、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | it | 購読は自動で更新されます。今の期間の終わりの少なくとも 24 時間前に解約しない限り、同じ期間・同じ価格で更新され、Apple アカウントに請求されます。金額は無料のお試しの終わりに請求されます。端末の %@ でいつでも解約できます。解約の後、支払った期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | pt-BR | 購読は自動で更新されます。今の期間の終わりの少なくとも 24 時間前に解約しない限り、同じ期間・同じ価格で更新され、金額は Apple アカウントに請求されます。金額は無料のお試しの終わりに請求されます。端末の %@ でいつでも解約できます。解約の後、支払った期間の終わりまでアプリを使えます。 | ○ |  |
| `paywall.feature.events` | 手書きから予定を作る。予定の作成・編集 | en・fr・de・es・it・pt-BR | 手書きから予定を作る。予定を作成・編集する | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容から予定を作る。予定の作成と編集 | ○ |  |
|  |  | ko | 手書きで予定を作る。予定の作成と編集 | ○ |  |
| `paywall.feature.ink` | 手書き（ペン・マーカー・消しゴム・投げなわ） | 全部 | 手書き（ペン、マーカー、消しゴム、投げなわ） | ○ |  |
| `paywall.feature.sync` | iCloud で iPad・iPhone と同期 | en・zh-Hans・zh-Hant | iCloud を通して iPad と iPhone で同期 | ○ |  |
|  |  | ko | iCloud で iPad、iPhone と同期 | ○ |  |
|  |  | fr | iPad と iPhone の iCloud 同期 | ○ |  |
|  |  | de・it | iCloud を通して iPad や iPhone と同期 | ○ |  |
|  |  | es・pt-BR | iCloud で iPad や iPhone と同期 | ○ |  |
| `paywall.intro` | iPad のカレンダーの上に、Apple Pencil で自由に書ける手帳です。 | en・fr | iPad のカレンダーの上に Apple Pencil で自由に書ける手帳です。 | ○ |  |
|  |  | zh-Hans・zh-Hant | これは手帳です。iPad のカレンダーの上に Apple Pencil で自由に書けます。 | ○ |  |
|  |  | ko | iPad のカレンダーの上に Apple Pencil で自由に書けるプランナーです。 | ○ |  |
|  |  | de | iPad のカレンダーの上に、Apple Pencil で自由に書けるプランナーです。 | ○ |  |
|  |  | es | iPad のカレンダーの上に、Apple Pencil で自由に書くための手帳です。 | ○ |  |
|  |  | it | iPad のカレンダーの上に、Apple Pencil で自由に書ける手帳です。 | ○ |  |
|  |  | pt-BR | iPad のカレンダーの上に、Apple Pencil で思いのままに書ける手帳です。 | ○ |  |
| `paywall.later` | あとで | en | あとで | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | 後で | ○ |  |
| `paywall.manage` | サブスクリプションを管理 | en・zh-Hans・zh-Hant | サブスクリプションを管理 | ○ |  |
|  |  | ko | 購読の管理 | ○ |  |
|  |  | fr・de・es・it・pt-BR | 購読を管理 | ○ |  |
| `paywall.noPriceNote` | 価格を取得できません | en・zh-Hans・zh-Hant・ko・fr・de・es・it | 価格を取得できません | ○ |  |
|  |  | pt-BR | 価格を取得できませんでした | ○ |  |
| `paywall.privacy` | プライバシーポリシー | en・zh-Hans・zh-Hant・fr・es・pt-BR | プライバシーポリシー | ○ |  |
|  |  | ko | 個人情報処理方針（プライバシーポリシー） | ○ |  |
|  |  | de・it | プライバシーについての説明（プライバシーポリシー） | ○ |  |
| `paywall.recommended` | おすすめ | 全部 | おすすめ | ○ |  |
| `paywall.reload` | 再読み込み | en・zh-Hans・zh-Hant・ko・fr・de・it・pt-BR | 再読み込み | ○ |  |
|  |  | es | もう一度読み込む | ○ |  |
| `paywall.restore` | 購入を復元 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 購入を復元 | ○ |  |
|  |  | ko | 購入の復元 | ○ |  |
| `paywall.revokedLead` | 購入が返金または取り消されました。再び使うには購読してください。 | en | 購入は返金または取り消しになりました。もう一度アプリを使うには購読してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 購入は返金または取り消しになりました。もう一度使うには購読してください。 | ○ |  |
|  |  | ko | 購入が返金されたか、取り消されました。また使うには購読してください。 | ○ |  |
|  |  | fr・de・es・it・pt-BR | 購入は返金または取り消しになりました。アプリをまた使うには購読してください。 | ○ |  |
| `paywall.terms` | 利用規約 | en | 利用規約 | ○ |  |
|  |  | zh-Hans・zh-Hant | サービス利用規約 | ○ |  |
|  |  | ko | サービス約款（利用規約） | ○ |  |
|  |  | fr・es・it | サービスの条件 | ○ |  |
|  |  | de | サービスの利用条件 | ○ |  |
|  |  | pt-BR | サービスの規約 | ○ |  |
| `paywall.title` | てがきカレンダー | en | Tegaki（手書き。ローマ字の名前） | △ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | Tegaki（ローマ字の名前） | △ |  |
| `paywall.trialIneligible` | 無料試用の対象外です（お試しは 1 つの Apple Account につき 1 回）。 | en | 無料トライアルは使えません（Apple アカウントごとに 1 回）。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 無料トライアルの条件を満たしていません（1 つの Apple アカウントにつきお試しは 1 回）。 | ○ |  |
|  |  | ko | 無料体験の対象ではありません（体験は Apple アカウントごとに 1 回）。 | ○ |  |
|  |  | fr | 無料のお試しを使う権利がありません（Apple アカウントごとに 1 回）。 | ○ |  |
|  |  | de | 無料のお試し期間はご利用になれません（Apple アカウントごとに 1 回）。 | ○ |  |
|  |  | es・it・pt-BR | 無料のお試しを使えません（Apple アカウントごとに 1 回）。 | ○ |  |
| `paywall.trialLead.one` | %@ 日間無料でお試し。 | en | %@ 日間、無料でお試しください。 | ○ |  |
|  |  | zh-Hans・zh-Hant・de | %@ 日間無料で試す。 | ○ |  |
|  |  | ko | %@ 日間の無料体験。 | ○ |  |
|  |  | fr・es・it・pt-BR | %@ 日間の無料お試し。 | ○ |  |
| `paywall.trialLead.other` | %@ 日間無料でお試し。 | en | %@ 日間、無料でお試しください。 | ○ |  |
|  |  | zh-Hans・zh-Hant・de | %@ 日間無料で試す。 | ○ |  |
|  |  | ko | %@ 日間の無料体験。 | ○ |  |
|  |  | fr・es・it・pt-BR | %@ 日間の無料お試し。 | ○ |  |
| `paywall.trialRest` | 試用期間が終わると自動的に有料になります。試用中に解約すれば料金はかかりません。 | en |  無料トライアルが終わると、自動で有料になります。無料トライアルの間に解約すれば、請求されません。 | ○ |  |
|  |  | zh-Hans・zh-Hant | お試し期間が終わると自動で有料に切り替わります。お試しの間に解約すれば課金されません。 | ○ |  |
|  |  | ko |  体験期間が終わると自動で有料になります。体験中に解約すると料金は請求されません。 | ○ |  |
|  |  | fr |  お試しが終わると、購読は自動で有料になります。お試しの間に解約すれば、何も請求されません。 | ○ |  |
|  |  | de |  お試し期間の後、購読は自動で有料になります。お試し期間中に解約すれば費用はかかりません。 | ○ |  |
|  |  | es・pt-BR |  お試しが終わると、自動で有料になります。お試しの間に解約すれば、何も請求されません。 | ○ |  |
|  |  | it |  お試しが終わると自動で有料になります。お試しの間に解約すれば、何も払いません。 | ○ |  |
| `paywall.yearlyNote.both` | 月あたり %1$@・%2$@ | en・fr・de | 1 か月あたり %1$@ · %2$@ | ○ |  |
|  |  | zh-Hans・zh-Hant | 毎月 %1$@ · %2$@ | ○ |  |
|  |  | ko | 月 %1$@ · %2$@ | ○ |  |
|  |  | es・it・pt-BR | 1 か月 %1$@ · %2$@ | ○ |  |
| `paywall.yearlyNote.perMonth` | 月あたり %@ | en・fr・de | 1 か月あたり %@ | ○ |  |
|  |  | zh-Hans・zh-Hant | 毎月 %@ | ○ |  |
|  |  | ko | 月 %@ | ○ |  |
|  |  | es・it・pt-BR | 1 か月 %@ | ○ |  |
| `recurrence.futureEvents` | 以降すべて | en | この予定とこれ以降の予定 | ○ |  |
|  |  | zh-Hans | 今回と以後 | ○ |  |
|  |  | zh-Hant | 今回とこの後 | ○ |  |
|  |  | ko | 以後すべて | ○ |  |
|  |  | fr・es・it・pt-BR | これと以降 | ○ |  |
|  |  | de | この予定とそれ以降すべて | ○ |  |
| `recurrence.message.delete` | この回だけ削除しますか？ 以降すべて削除しますか？ | en | この予定だけを削除しますか、それともこの予定とこれ以降のすべての予定を削除しますか？ | ○ |  |
|  |  | zh-Hans | 今回だけ削除しますか、それとも今回と以後のすべての予定を削除しますか？ | ○ |  |
|  |  | zh-Hant | 今回だけ削除しますか、それとも今回とこの後のすべての予定を削除しますか？ | ○ |  |
|  |  | ko | 今回だけ削除しますか？ 以後すべて削除しますか？ | ○ |  |
|  |  | fr | これだけを削除しますか、それともこれと以降のすべてを削除しますか？ | ○ |  |
|  |  | de | この予定だけを削除しますか、それともこの予定とそれ以降すべてを削除しますか？ | ○ |  |
|  |  | es・it | この予定だけを削除しますか、それともこれと以降のすべてを削除しますか？ | ○ |  |
|  |  | pt-BR | この予定だけを消しますか、それともこれと以降のすべてを消しますか？ | ○ |  |
| `recurrence.message.save` | この回だけ変更しますか？ 以降すべてに適用しますか？ | en | この予定だけを変更しますか、それともこの予定とこれ以降のすべての予定を変更しますか？ | ○ |  |
|  |  | zh-Hans | 今回だけ変更しますか、それとも今回と以後のすべての予定に適用しますか？ | ○ |  |
|  |  | zh-Hant | 今回だけ変更しますか、それとも今回とこの後のすべての予定に適用しますか？ | ○ |  |
|  |  | ko | 今回だけ変更しますか？ 以後すべてに適用しますか？ | ○ |  |
|  |  | fr | これだけを変更しますか、それともこれと以降のすべてを変更しますか？ | ○ |  |
|  |  | de | この予定だけを変更しますか、それともこの予定とそれ以降すべてを変更しますか？ | ○ |  |
|  |  | es・it・pt-BR | この予定だけを変更しますか、それともこれと以降のすべてを変更しますか？ | ○ |  |
| `recurrence.thisEvent` | この回だけ | en・de・es・it・pt-BR | この予定だけ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 今回だけ | ○ |  |
|  |  | fr | これだけ | ○ |  |
| `recurrence.title` | 繰り返しの予定です | en・zh-Hans・zh-Hant | これは繰り返しの予定です | ○ |  |
|  |  | ko・it・pt-BR | 繰り返しの予定です | ○ |  |
|  |  | fr・de | 繰り返しの予定 | ○ |  |
|  |  | es | 繰り返す予定です | ○ |  |
| `selection.delete` | 削除 | en・zh-Hans・zh-Hant・ko・fr・es・it | 削除 | ○ |  |
|  |  | de | 消す（Löschen。「削除」と同じ語） | ○ |  |
|  |  | pt-BR | 消す（削除） | ○ |  |
| `selection.deselect` | 選択解除 | en・it | 選択を解除 | ○ |  |
|  |  | zh-Hans・zh-Hant | 選択を取り消す | ○ |  |
|  |  | ko | 選択の解除 | ○ |  |
|  |  | fr | 取り消す（Annuler。「キャンセル」と同じ語で、選択の解除は語の上には出ない） | △ |  |
|  |  | de・pt-BR | 選択を外す | ○ |  |
|  |  | es | キャンセル（Cancelar。選択の解除は語の上には出ない） | △ |  |
| `selection.handwriting` | 選択した手書き | en・ko・fr・de・es・it・pt-BR | 選択した手書き | ○ |  |
|  |  | zh-Hans・zh-Hant | 選択した手書きの内容 | ○ |  |
| `selection.makeEvent` | 予定にする | en・zh-Hans・zh-Hant | 予定にする | ○ |  |
|  |  | ko・es・it・pt-BR | 予定を作る | ○ |  |
|  |  | fr | 予定（約束）を作る | △ |  |
|  |  | de | 予定として | △ |  |
| `settings.calendar.a11y.hidden` | 非表示 | en・ko・fr・de・es・it・pt-BR | 非表示 | ○ |  |
|  |  | zh-Hans・zh-Hant | 隠しています | ○ |  |
| `settings.calendar.a11y.shown` | 表示中 | en・fr・de・es・it・pt-BR | 表示 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 表示中 | ○ |  |
| `settings.calendar.access.allow` | 許可する | en・fr・de・es・it・pt-BR | 許可する | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 許可 | ○ |  |
| `settings.calendar.access.denied` | 許可されていません | en・ko・fr・de・es・it・pt-BR | 許可されていません | ○ |  |
|  |  | zh-Hans・zh-Hant | 未許可 | ○ |  |
| `settings.calendar.access.full` | 許可されています（フルアクセス） | en・zh-Hans・ko・fr・de・es・it・pt-BR | 許可済み（フルアクセス） | ○ |  |
|  |  | zh-Hant | 許可済み（フルアクセス権限） | ○ |  |
| `settings.calendar.access.notDetermined` | まだ許可していません | en・fr・de・es・it・pt-BR | まだ許可されていません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | まだ許可していません | ○ |  |
| `settings.calendar.access.restricted` | この端末では制限されています | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | この端末では制限されています | ○ |  |
|  |  | ko | この端末で制限されています | ○ |  |
| `settings.calendar.access.title` | カレンダーへのアクセス | en・zh-Hans・ko・fr・de・es・it・pt-BR | カレンダーへのアクセス | ○ |  |
|  |  | zh-Hant | カレンダーの利用権限 | ○ |  |
| `settings.calendar.access.writeOnly` | 追加のみ（予定を表示できません） | en・zh-Hans・zh-Hant・de・es | 追加のみ（予定は表示できません） | ○ |  |
|  |  | ko | 追加のみ可能（予定は表示できません） | ○ |  |
|  |  | fr | 追加のみ（予定は表示されません） | ○ |  |
|  |  | it | 追加のみ（予定は見えません） | ○ |  |
|  |  | pt-BR | 追加のみ（予定は表示しません） | ○ |  |
| `settings.calendar.default` | 予定の登録先 | en・zh-Hans・zh-Hant・de・es・it・pt-BR | 新しい予定の追加先 | ○ |  |
|  |  | ko | 新しい予定を入れるカレンダー | ○ |  |
|  |  | fr | 新しい予定のカレンダー | ○ |  |
| `settings.calendar.empty` | カレンダーがありません | 全部 | カレンダーがありません | ○ |  |
| `settings.calendar.google.howTo` | Google カレンダーの予定を出すには、「設定」アプリで Google アカウントを追加します。<br>①「設定」→「アプリ」→「カレンダー」→「カレンダーアカウント」→「アカウントを追加」→「Google」（iOS・iPadOS 17 では「設定」→「カレンダー」→「アカウント」）<br>②「カレンダー」のスイッチをオン<br>③同じ画面の「データの取得方法」で「15 分ごと」を選ぶと、予定の反映が早くなります。<br><br>iCloud カレンダーだけの人は、このままで大丈夫です。 | en | Google カレンダーの予定を表示するには、設定アプリで Google アカウントを追加します。<br>1. 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS・iPadOS 17 では 設定 > カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「データの取得方法」で「15 分ごと」を選ぶと、予定が早く更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
|  |  | zh-Hans・zh-Hant | Google カレンダーの予定を表示するには、「設定」アプリで Google アカウントを追加します。<br>①「設定」> アプリ >「カレンダー」>「カレンダーアカウント」>「アカウントを追加」> Google（iOS と iPadOS 17 は「設定」>「カレンダー」>「アカウント」）<br>②「カレンダー」のスイッチをオン<br>③ 同じ画面の「新規データの取得」で「15 分ごと」を選ぶと、予定が早く更新されます。<br><br>iCloud のカレンダーだけを使うなら、設定は要りません。 | △ |  |
|  |  | ko | Google カレンダーの予定を表示するには、設定アプリで Google アカウントを追加します。<br>① 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS および iPadOS 17: 設定 > カレンダー > アカウント）<br>② カレンダーのスイッチをオンにする<br>③ 同じ画面の「データの更新」で「15 分ごと」を選ぶと、予定がもっと早く反映されます。<br><br>iCloud のカレンダーだけを使うなら、このままで構いません。 | △ |  |
|  |  | fr | Google カレンダーの予定を表示するには、設定アプリで Google アカウントを追加します。<br>1. 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS・iPadOS 17 では 設定 > カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「新規データの取得」で「15 分ごと」を選ぶと、予定がより早く更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
|  |  | de | Google カレンダーの予定を表示するには、「設定」アプリで Google アカウントを追加します。<br>1. 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS・iPadOS 17 では 設定 > カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「データの照合」で「15 分ごと」を選ぶと、予定が早く更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
|  |  | es | Google カレンダーの予定を表示するには、設定（Ajustes／Configuración）アプリで Google アカウントを追加します。<br>1. 設定（Ajustes／Configuración）> アプリ > カレンダー > カレンダーアカウント > アカウントを追加（Añadir／Agregar）> Google（iOS・iPadOS 17 では 設定（Ajustes／Configuración）> カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「データの取得」で「15 分ごと」を選ぶと、予定が早めに更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
|  |  | it | Google カレンダーの予定を表示するには、設定アプリで Google アカウントを追加します。<br>1. 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS・iPadOS 17 では 設定 > カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「新規データをダウンロード」で「15 分ごと」を選ぶと、予定が早く更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
|  |  | pt-BR | Google カレンダーの予定を表示するには、設定アプリで Google アカウントを追加します。<br>1. 設定 > アプリ > カレンダー > カレンダーアカウント > アカウントを追加 > Google（iOS・iPadOS 17 では 設定 > カレンダー > アカウント）<br>2. カレンダーをオンにします。<br>3. 同じ画面の「新しいデータの取得」で「15 分ごと」を選ぶと、予定が早めに更新されます。<br><br>iCloud のカレンダーだけを使うなら、何もしなくて構いません。 | △ |  |
| `settings.calendar.google.title` | Google カレンダーを使うには | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | Google カレンダーを使う | ○ |  |
|  |  | ko | Google カレンダーを使うには | ○ |  |
| `settings.calendar.header` | カレンダー | 全部 | カレンダー | ○ |  |
| `settings.calendar.noAccess` | カレンダーへのアクセスを許可すると、ここに一覧が出ます | en・zh-Hans・ko | カレンダーへのアクセスを許可すると、ここに一覧が表示されます | ○ |  |
|  |  | zh-Hant | カレンダーの利用を許可すると、ここに一覧が表示されます | ○ |  |
|  |  | fr・de・es・it・pt-BR | カレンダーへのアクセスを許可すると、ここに一覧が見えます | ○ |  |
| `settings.calendar.otherSource` | その他 | 全部 | その他 | ○ |  |
| `settings.calendar.shown` | 表示するカレンダー | 全部 | 表示するカレンダー | ○ |  |
| `settings.data.erase.all` | 全て消す | 全部 | すべて消す | ○ |  |
| `settings.data.erase.cancel` | キャンセル | 全部 | キャンセル | ○ |  |
| `settings.data.erase.confirm` | 消す | en・zh-Hans・zh-Hant・ko・fr・es・it | 消す | ○ |  |
|  |  | de | 消す（Löschen。「削除」と同じ語） | ○ |  |
|  |  | pt-BR | 消す（削除） | ○ |  |
| `settings.data.erase.question.cloud` | この端末と iCloud に保存した手書きを全て消しますか？ | en・fr・de・es・it・pt-BR | この端末と iCloud に保存されたすべての手書きを消しますか？ | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末と iCloud に保存されたすべての手書きの内容を消しますか？ | ○ |  |
|  |  | ko | この端末と iCloud に保存した手書きをすべて消しますか？ | ○ |  |
| `settings.data.erase.question.local` | この端末に保存した手書きを全て消しますか？ | en・fr・de・es・it・pt-BR | この端末に保存されたすべての手書きを消しますか？ | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末に保存されたすべての手書きの内容を消しますか？ | ○ |  |
|  |  | ko | この端末に保存した手書きをすべて消しますか？ | ○ |  |
| `settings.data.erase.title` | 本当に消しますか？ | en | 本当に消してよいですか？ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | 本当に消しますか？ | ○ |  |
| `settings.data.erase.warning.cloud` | この操作は元に戻せません。ほかの iPad や iPhone の手書きも消えます。 | en・de | 元に戻せません。ほかの iPad や iPhone の手書きも消えます。 | ○ |  |
|  |  | zh-Hans | この操作は取り消せません。ほかの iPad や iPhone の手書きの内容も消えます。 | ○ |  |
|  |  | zh-Hant | この操作は元に戻せません。ほかの iPad や iPhone の手書きの内容も消えます。 | ○ |  |
|  |  | ko・es・pt-BR | この操作は元に戻せません。ほかの iPad や iPhone の手書きも消えます。 | ○ |  |
|  |  | fr・it | この操作は取り消せません。ほかの iPad や iPhone の手書きも消えます。 | ○ |  |
| `settings.data.erase.warning.local` | この操作は元に戻せません。 | en・de | 元に戻せません。 | ○ |  |
|  |  | zh-Hans・fr・it | この操作は取り消せません。 | ○ |  |
|  |  | zh-Hant・ko・es・pt-BR | この操作は元に戻せません。 | ○ |  |
| `settings.data.eraseAll` | この端末の手書きを全て消す | en・ko | この端末の手書きをすべて消す | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末のすべての手書きの内容を消す | ○ |  |
|  |  | fr・de・es・it・pt-BR | この端末のすべての手書きを消す | ○ |  |
| `settings.data.export` | 手書きを書き出す | en・ko・fr・de・es・it・pt-BR | 手書きを書き出す | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を書き出す | ○ |  |
| `settings.data.exportFooter` | 「手書きを書き出す」は、この端末に保存されている手書きを 1 つのデータファイル（JSON）にするか、いま開いているページを PDF にします。データファイルは「Web 版の手書きを取り込む」から取り込み直せます（取り込みは購読中に行えます）。 | en | 「手書きを書き出す」は、この端末に保存された手書きを 1 つのデータファイル（JSON）にするか、開いているページの PDF を作ります。データファイルは「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
|  |  | zh-Hans・zh-Hant | 「手書きの内容を書き出す」は、この端末に保存された手書きの内容を 1 つのデータファイル（JSON）にまとめるか、今開いているページを PDF にします。データファイルは「Web 版の手書きの内容を取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | ○ |  |
|  |  | ko | 「手書きを書き出す」は、この端末に保存された手書きをデータファイル（JSON）1 つにするか、今開いているページを PDF にします。データファイルは「Web 版の手書きを取り込む」でもう一度取り込めます（取り込みは購読中に使えます）。 | ○ |  |
|  |  | fr・de・it・pt-BR | 「手書きを書き出す」は、この端末に保存された手書きを 1 つのデータファイル（JSON）にまとめるか、開いているページの PDF を作ります。データファイルは「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
|  |  | es | 「手書きを書き出す」は、この端末に保存された手書きを 1 つのデータファイル（JSON）に集めるか、開いているページの PDF を作ります。データファイルは「Web 版から取り込む」でもう一度取り込めます（取り込みには購読が必要です）。 | △ |  |
| `settings.data.header` | データ | 全部 | データ | ○ |  |
| `settings.data.import` | Web 版の手書きを取り込む | en・fr・de・es・it・pt-BR | Web 版から取り込む | △ |  |
|  |  | zh-Hans・zh-Hant | Web 版の手書きの内容を取り込む | ○ |  |
|  |  | ko | Web 版の手書きを取り込む | ○ |  |
| `settings.data.importFooter` | Web 版の設定で「手書きを書き出す（iPad アプリ用）」をして、そのファイルを選びます。同じファイルを二度取り込んでも手書きは二重になりません。 | en | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（iPad アプリのために手書きを書き出す）を使い、そのファイルを選びます。同じファイルを 2 回取り込んでも、手書きは重複しません。 | △ |  |
|  |  | zh-Hans・zh-Hant | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（手書きの内容を書き出す。iPad アプリで使うためのもの）を使い、そのファイルを選んでください。同じファイルを 2 回取り込んでも、手書きの内容は重複しません。 | △ |  |
|  |  | ko | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（iPad アプリ用の手書きの書き出し）を実行してから、そのファイルを選びます。同じファイルを 2 回取り込んでも手書きは重複しません。 | △ |  |
|  |  | fr・de | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（iPad アプリ用に手書きを書き出す）を使い、そのファイルを選んでください。同じファイルを 2 回取り込んでも、手書きは 2 倍になりません。 | △ |  |
|  |  | es | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（iPad アプリのために手書きを書き出す）を使い、そのファイルを選んでください。同じファイルを 2 回取り込んでも、手書きは重複しません。 | △ |  |
|  |  | it・pt-BR | Web 版の設定で「手書きを書き出す（iPad アプリ用）」（iPad アプリ用に手書きを書き出す）を使い、そのファイルを選んでください。同じファイルを 2 回取り込んでも、手書きは重複しません。 | △ |  |
| `settings.data.lastImport` | 前回の取り込み: %@ | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 前回の取り込み: %@ | ○ |  |
|  |  | ko | 最後の取り込み: %@ | ○ |  |
| `settings.done` | 完了 | en・zh-Hans・zh-Hant・ko・de・es | 完了 | ○ |  |
|  |  | fr・pt-BR | OK | ○ |  |
|  |  | it | 終わり（Fine。「終了」と同じ語で、完了 の意味） | ○ |  |
| `settings.holidays.footer` | 日本の祝日は、このアプリが計算しています（内閣府の発表と照らし合わせて確かめています）。ほかの国の祝日は、公開されているデータ（python-holidays）にもとづきます。旧暦やイスラム暦の祝日など一部は推定で、「（推定）」と付けています。政府の最新の発表と違うことがあります。祝日の設定はこの端末だけに保存します。 | en | 日本の祝日はこのアプリが計算しています（内閣府の発表と照らして確かめています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。旧暦やイスラム暦の祝日など一部は推定で、「（推定）」の印が付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | zh-Hans | 日本の祝日はこのアプリが計算しています（日本の内閣府の公告と照合済み）。ほかの国の祝日は公開データ（python-holidays）に基づきます。旧暦やイスラム暦の祝日など一部の日付は推算で、「（推算）」の印が付きます。政府の最新の公告と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | zh-Hant | 日本の祝日はこのアプリが計算しています（日本の内閣府の公告と照合しています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。旧暦やイスラム暦の祝日など一部の日付は推定で、「（推定）」の印が付きます。政府の最新の公告と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | ko | 日本の祝日はこのアプリが計算します（日本の内閣府の発表と照らして確かめました）。ほかの国の祝日は公開データ（python-holidays）に基づきます。旧暦やイスラム暦の祝日など一部は推定で、「（推定）」と表示します。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存します。 | △ |  |
|  |  | fr | 日本の祝日はこのアプリが計算しています（日本の内閣府の発表に照らして確かめています）。ほかの国の祝日は公開データ（python-holidays）から来ています。太陰暦やイスラム暦の祝日など一部は推定で、「（推定）」の印が付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | de | 日本の祝日はこのアプリが計算しています（日本の内閣府の発表に照らして確かめています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。太陰暦やイスラム暦の祝日など一部は推定で、「（推定）」の印が付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | es | 日本の祝日はこのアプリが計算しています（日本の内閣府の発表で確かめています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。太陰暦やイスラム暦のものなど一部は推定で、「（推定）」の印が付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | it | 日本の祝日はこのアプリが計算しています（日本の内閣府の発表で確かめています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。太陰暦やイスラム暦の祝日など一部は推定で、「（推定）」と付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
|  |  | pt-BR | 日本の祝日はこのアプリが計算しています（日本の内閣の発表と照らして確かめています）。ほかの国の祝日は公開データ（python-holidays）に基づきます。太陰暦やイスラム暦の祝日など一部は推定で、「（推定）」の印が付きます。政府の最新の発表と違うことがあります。祝日の設定はこの端末にだけ保存されます。 | △ |  |
| `settings.holidays.header` | 祝日 | 全部 | 祝日 | ○ |  |
| `settings.holidays.note.beforeNotice` | %@ 年は発表前の推定 | en | %@ は発表前の推定です | ○ |  |
|  |  | zh-Hans | %@ 年は公告前の推算です | ○ |  |
|  |  | zh-Hant | %@ 年は公告前の推定です | ○ |  |
|  |  | ko | %@ 年は発表前の推定 | ○ |  |
|  |  | fr | %@: 公式の発表前の推定 | ○ |  |
|  |  | de | %@ は発表前の推定 | ○ |  |
|  |  | es・it・pt-BR | %@: 発表前の推定 | ○ |  |
| `settings.holidays.note.join` | %1$@・%2$@ | 全部 | %1$@ · %2$@ | ○ |  |
| `settings.holidays.note.nationalOnly` | 全国共通のみ | en・fr・de・es・it・pt-BR | 全国のみ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 全国共通のみ | ○ |  |
| `settings.holidays.note.nationalOnlyAuto` | 全国共通の祝日のみ | en・fr・de・es・it・pt-BR | 全国の祝日のみ | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 全国共通の祝日のみ | ○ |  |
| `settings.holidays.note.noData` | 祝日のデータがありません | en・zh-Hans・zh-Hant・fr・de | 祝日のデータがありません | ○ |  |
|  |  | ko・es・it・pt-BR | 祝日のデータなし | ○ |  |
| `settings.holidays.note.noDataFrom` | %@ 年以降のデータがありません | en・fr・de | %@ 以降のデータがありません | ○ |  |
|  |  | zh-Hans・zh-Hant | %@ 年以降のデータがありません | ○ |  |
|  |  | ko | %@ 年以降のデータなし | ○ |  |
|  |  | es・pt-BR | %@ 以降のデータなし | ○ |  |
|  |  | it | %@ からのデータなし | ○ |  |
| `settings.holidays.row` | 表示する祝日 | 全部 | 表示する祝日 | ○ |  |
| `settings.holidays.value.auto` | 自動（%@） | 全部 | 自動（%@） | ○ |  |
| `settings.holidays.value.autoNote` | 自動（%1$@・%2$@） | 全部 | 自動（%1$@ · %2$@） | ○ |  |
| `settings.holidays.value.none` | なし | 全部 | なし | ○ |  |
| `settings.holidays.value.regionNote` | %1$@（%2$@） | en・fr・de・es・it・pt-BR | %1$@ (%2$@) | ○ |  |
|  |  | zh-Hans・zh-Hant | %1$@（%2$@） | ○ |  |
|  |  | ko | %1$@(%2$@) | ○ |  |
| `settings.holidays.value.subdivision` | %1$@・%2$@ | 全部 | %1$@ · %2$@ | ○ |  |
| `settings.info.footer` | 線の数は、この端末に保存されているページを数えたものです（どこにも送りません）。1 ページに書ける線は %@ 本までです。 | en | 線の数は、この端末に保存されたページから数えています（どこにも送られません）。1 ページに %@ 本まで入ります。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 線の数は、この端末に保存されたページについて数えています（どこにも送られません）。1 ページに %@ 本まで書けます。 | ○ |  |
|  |  | ko | 線の数は、この端末に保存されたページを数えたものです（どこにも送りません）。1 ページに書ける線は %@ 本までです。 | ○ |  |
|  |  | fr・de・it・pt-BR | 線の数は、この端末に保存されたページから来ています（何も送られません）。1 ページに %@ 本まで入ります。 | ○ |  |
|  |  | es | 線の数は、この端末に保存されたページから出しています（どこにも送られません）。1 ページに %@ 本まで入ります。 | ○ |  |
| `settings.info.header` | 情報 | 全部 | 情報 | ○ |  |
| `settings.info.largestPage` | いちばん線の多いページ | 全部 | 線がいちばん多いページ | ○ |  |
| `settings.info.licenses` | オープンソースのライセンス | 全部 | オープンソースのライセンス | ○ |  |
| `settings.info.privacy` | プライバシーポリシー | en・zh-Hans・zh-Hant・fr・es・pt-BR | プライバシーポリシー | ○ |  |
|  |  | ko | 個人情報処理方針（プライバシーポリシー） | ○ |  |
|  |  | de・it | プライバシーについての説明（プライバシーポリシー） | ○ |  |
| `settings.info.support` | サポート | 全部 | サポート | ○ |  |
| `settings.info.terms` | 利用規約 | en | 利用規約 | ○ |  |
|  |  | zh-Hans・zh-Hant | サービス利用規約 | ○ |  |
|  |  | ko | サービス約款（利用規約） | ○ |  |
|  |  | fr・es・it | サービスの条件 | ○ |  |
|  |  | de | サービスの利用条件 | ○ |  |
|  |  | pt-BR | サービスの規約 | ○ |  |
| `settings.info.version` | バージョン | 全部 | バージョン | ○ |  |
| `settings.info.yearPage` | 今年の年のページ | en・zh-Hans・zh-Hant・ko・de | 今年の年のページ | ○ |  |
|  |  | fr・es・it・pt-BR | 今年のページ | ○ |  |
| `settings.input.allowFinger` | 指でも書く | en・de・es | 指で描く | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・it | 指で書く | ○ |  |
|  |  | pt-BR | 指で線を引く | △ |  |
| `settings.input.allowFinger.footer` | オンにすると指でも線が引けます。オフのときは指でスクロールとタップをします。手書きは iPad と Apple Pencil で書くのに向いています | en | オンのときは、指でも線を引けます。オフのときは、指でスクロールとタップをします。手書きは iPad と Apple Pencil でいちばんよく動きます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | オンにすると、指でも線を引けます。オフのときは、指はスクロールとタップに使います。手書きには iPad と Apple Pencil がいちばん適しています。 | ○ |  |
|  |  | ko | オンにすると指でも線を引けます。オフにすると指でスクロールとタップをします。手書きは iPad と Apple Pencil で書くのに向いています。 | ○ |  |
|  |  | fr | オンのときは指でも線を引けます。オフのときは指でスクロールとタップをします。手書きは主に iPad と Apple Pencil に向いています。 | ○ |  |
|  |  | de | オンのときは指でも線を引けます。オフのときは指でスクロールとタップをします。手書きは iPad と Apple Pencil にいちばん向いています。 | ○ |  |
|  |  | es・pt-BR | オンのときは指でも線を引けます。オフのときは指でスクロールとタップをします。手書きは iPad と Apple Pencil でいちばんよく動きます。 | ○ |  |
|  |  | it | オンのときは指でも線を引けます。オフのときは指でスクロールとタップをします。手書きは iPad と Apple Pencil が最適です。 | ○ |  |
| `settings.input.eraseAfterConvert` | 予定にした手書きを消す | en・ko | 予定にした手書きを消す | ○ |  |
|  |  | zh-Hans・zh-Hant | 予定にした手書きの内容を消す | ○ |  |
|  |  | fr | 予定に変えた手書きを消す | ○ |  |
|  |  | de・it | 予定の後に手書きを消す | △ |  |
|  |  | es | 予定を作ったときに書いたものを消す | △ |  |
|  |  | pt-BR | 予定を作った後に手書きを消す | △ |  |
| `settings.input.eraseAfterConvert.footer` | 投げなわで囲んだ手書きを予定にしたあと、その手書きを消すかどうかの初期値です | en | 投げなわで囲んだ手書きを予定にした後、消すかどうかの最初の選択です。 | △ |  |
|  |  | zh-Hans・zh-Hant | 投げなわで囲んだ手書きの内容を予定にした後、それを消すかどうかの最初の選択です。 | △ |  |
|  |  | ko | 投げなわで囲んだ手書きを予定にした後、その手書きを消すかどうかを決める既定の値です。 | ○ |  |
|  |  | fr・es・it・pt-BR | 投げなわで囲んだ手書きを予定に変えた後、消すかどうかの最初の選択です。 | △ |  |
|  |  | de | 投げなわで囲んだ手書きから予定を作った後、その手書きを消すかどうかの最初の選択です。 | △ |  |
| `settings.input.eraserAutoReturn.footer.pad` | 消しゴムで線を消して指や Apple Pencil を離すと、直前のペンかマーカーに戻ります。Apple Pencil のダブルタップやスクイーズで選んだ消しゴムも同じです。 | en | 消しゴムで線を消して指や Apple Pencil を離すと、直前に使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップやスクイーズで選んだ消しゴムでも同じです。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 消しゴムで線を消して指か Apple Pencil を離すと、さっき使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップやスクイーズで選んだ消しゴムでも同じです。 | ○ |  |
|  |  | ko | 消しゴムで線を消して指や Apple Pencil を離すと、直前のペンかマーカーに戻ります。Apple Pencil のダブルタップやスクイーズで選んだ消しゴムも同じです。 | ○ |  |
|  |  | fr | 消しゴムで線を消した後、指か Apple Pencil を離すと、道具は直前に使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップやスクイーズで選んだ消しゴムでも同じです。 | ○ |  |
|  |  | de | 線を消して指か Apple Pencil を持ち上げると、道具は直前に使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップや押す動作（スクイーズ）で選んだ消しゴムでも同じです。 | ○ |  |
|  |  | es・pt-BR | 消しゴムで線を消して指や Apple Pencil を持ち上げると、直前に使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップやにぎる動作（スクイーズ）で選んだ消しゴムでも同じです。 | ○ |  |
|  |  | it | 消しゴムで線を消して指や Apple Pencil を持ち上げると、少し前に使っていたペンかマーカーに戻ります。Apple Pencil のダブルタップや押す動作（スクイーズ）で選んだ消しゴムでも同じです。 | ○ |  |
| `settings.input.eraserAutoReturn.footer.phone` | 消しゴムで線を消して指を離すと、直前のペンかマーカーに戻ります。 | en | 消しゴムで線を消して指を離すと、直前に使っていたペンかマーカーに戻ります。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 消しゴムで線を消して指を離すと、さっき使っていたペンかマーカーに戻ります。 | ○ |  |
|  |  | ko | 消しゴムで線を消して指を離すと、直前のペンかマーカーに戻ります。 | ○ |  |
|  |  | fr | 消しゴムで線を消した後、指を離すと、道具は直前に使っていたペンかマーカーに戻ります。 | ○ |  |
|  |  | de | 線を消して指を持ち上げると、道具は直前に使っていたペンかマーカーに戻ります。 | ○ |  |
|  |  | es・pt-BR | 消しゴムで線を消して指を持ち上げると、直前に使っていたペンかマーカーに戻ります。 | ○ |  |
|  |  | it | 消しゴムで線を消して指を持ち上げると、少し前に使っていたペンかマーカーに戻ります。 | ○ |  |
| `settings.input.eraserAutoReturn.title` | 消しゴムで消したらペンに戻る | en・zh-Hans・zh-Hant・fr・de・es・pt-BR | 消した後にペンに戻る | △ |  |
|  |  | ko | 消した後ペンに戻る | △ |  |
|  |  | it | 消しゴムの後にペンに戻る | △ |  |
| `settings.input.header` | 入力 | 全部 | 入力 | ○ |  |
| `settings.input.pencil` | Apple Pencil | 全部 | Apple Pencil | ○ |  |
| `settings.input.pencil.footer` | ダブルタップ／スクイーズは、iPad の「設定 › Apple Pencil」で選んだ動作に従います | en | ダブルタップとスクイーズは、iPad の設定 > Apple Pencil で選んだ動作に従います。 | ○ |  |
|  |  | zh-Hans | ダブルタップとスクイーズは、iPad の「設定」> Apple Pencil で選んだ操作を行います | ○ |  |
|  |  | zh-Hant | ダブルタップとスクイーズは、iPad の「設定」> Apple Pencil で選んだ動作を行います | ○ |  |
|  |  | ko・fr | ダブルタップとスクイーズは、iPad の設定 > Apple Pencil で選んだ動作に従います | ○ |  |
|  |  | de | ダブルタップと押す動作（スクイーズ）は、iPad の「設定」>「Apple Pencil」で選んだ動作に従います | ○ |  |
|  |  | es | ダブルタップとにぎる動作（スクイーズ）は、iPad の設定（Ajustes／Configuración）> Apple Pencil で選んだ動作に従います | △ |  |
|  |  | it | ダブルタップと押す動作（スクイーズ）は、iPad の設定 > Apple Pencil で選んだ動作に従います | ○ |  |
|  |  | pt-BR | ダブルタップとにぎる動作（スクイーズ）は、iPad の設定 > Apple Pencil で選んだ動作に従います | ○ |  |
| `settings.openSettingsApp` | 設定アプリを開く | en・ko・fr・es・it・pt-BR | 設定アプリを開く | ○ |  |
|  |  | zh-Hans・zh-Hant・de | 「設定」アプリを開く | ○ |  |
| `settings.purchase.footer.cancel` | 解約は端末の%@から。解約しても期間の終わりまで使えます。 | en | 解約するには、端末の %@ に進みます。解約した後も、期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | zh-Hans | キャンセルするには、デバイスの%@へ移動してください。キャンセル後も、現在の周期が終わるまで引き続き使用できます。 | ○ |  |
|  |  | zh-Hant | 解約するには、端末の%@へ進んでください。解約後も、期間の終わりまで使えます。 | ○ |  |
|  |  | ko | 解約は端末の %@ でできます。解約しても、期間が終わるまで使えます。 | ○ |  |
|  |  | fr | 解約するには、端末の %@ へ行ってください。解約の後も、期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | de | 解約は端末の %@ でできます。解約の後も、期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | es・it | 解約するには、端末の %@ へ行ってください。解約の後、期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | pt-BR | 解約するには、端末の %@ を開いてください。解約の後、期間の終わりまでアプリを使えます。 | ○ |  |
| `settings.purchase.footer.grace` | お支払いに問題があります。端末の%@でお支払い方法を確認してください。猶予の期限までは使えます。 | en | 支払いに問題があります。端末の %@ で支払い方法を確かめてください。猶予期間が終わるまでアプリを使えます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | お支払いに問題があります。端末の%@で支払い方法を確かめてください。猶予期間が終わるまでは使えます。 | ○ |  |
|  |  | ko | お支払いに問題があります。端末の %@ で支払い方法を確かめてください。猶予期間が終わるまでは使えます。 | ○ |  |
|  |  | fr | 支払いに問題があります。端末の %@ で支払い方法を確かめてください。猶予期間の終わりまでアプリを使えます。 | ○ |  |
|  |  | de・es・it・pt-BR | お支払いに問題があります。端末の %@ で支払い方法を確かめてください。猶予期間の終わりまでアプリを使えます。 | ○ |  |
| `settings.purchase.footer.readOnly` | %@閲覧専用では、予定と手書きの閲覧、ページ移動、拡大、iCloud からの受信、この端末の手書きを全て消す、手書きの書き出し、設定の変更ができます。新しく書く・消す・動かす、予定の作成・編集、Web 版からの取り込みは購読すると使えます。 | en | %@ 閲覧のみでは、予定と手書きを見る、ページを移動する、拡大縮小する、iCloud から受け取る、この端末の手書きをすべて消す、手書きを書き出す、設定を変えることができます。手書きを書く・消す・動かす、予定を作成・編集する、Web 版から取り込むには購読してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %@閲覧のみのときは、予定と手書きの内容を見る、ページをめくる、拡大縮小、iCloud から受け取る、この端末のすべての手書きの内容を消す、手書きの内容を書き出す、設定を変えることができます。購読すると、手書きの内容を書く・消す・動かす、予定の作成と編集、Web 版からの取り込みができます。 | ○ |  |
|  |  | ko | %@ 閲覧専用では、予定と手書きを見る、ページの移動、拡大、iCloud から受け取る、この端末の手書きをすべて消す、手書きの書き出し、設定の変更ができます。新しく書く、消す、移す、予定の作成と編集、Web 版からの取り込みは、購読すると使えます。 | ○ |  |
|  |  | fr | %@ 読み取り専用では、予定と手書きを見る、ページを変える、拡大縮小、iCloud から受け取る、この端末のすべての手書きを消す、書き出す、設定を変えることができます。書く・消す・動かす、予定の作成や編集、Web 版からの取り込みには購読してください。 | ○ |  |
|  |  | de | %@ 「見るだけ」では、予定と手書きを見る、ページを移る、拡大縮小、iCloud から受け取る、この端末のすべての手書きを消す、手書きを書き出す、設定を変えることができます。購読すると、書く・消す・動かす、予定の作成と編集、Web 版からの取り込みができます。 | ○ |  |
|  |  | es・it・pt-BR | %@ 読み取り専用では、予定と手書きを見る、ページを変える、拡大する、iCloud から受け取る、この端末のすべての手書きを消す、書き出す、設定を変えることができます。書く・消す・動かす、予定の作成や編集、Web 版からの取り込みには購読してください。 | ○ |  |
| `settings.purchase.footer.trial` | 解約は端末の%@から。解約しても期間の終わりまで使えます。試用中に解約すれば料金はかかりません。 | en | 解約するには、端末の %@ に進みます。解約した後も、期間の終わりまでアプリを使えます。無料トライアルの間に解約すれば、請求されません。 | ○ |  |
|  |  | zh-Hans | キャンセルするには、デバイスの%@へ移動してください。キャンセル後も、現在の周期が終わるまで引き続き使用できます。試用期間中にキャンセルすると、料金はかかりません。 | ○ |  |
|  |  | zh-Hant | 解約するには、端末の%@へ進んでください。解約後も、期間の終わりまで使えます。お試しの間に解約すれば課金されません。 | ○ |  |
|  |  | ko | 解約は端末の %@ でできます。解約しても、期間が終わるまで使えます。体験中に解約すると料金は請求されません。 | ○ |  |
|  |  | fr | 解約するには、端末の %@ へ行ってください。解約の後も、期間の終わりまでアプリを使えます。お試しの間に解約すれば、何も請求されません。 | ○ |  |
|  |  | de | 解約は端末の %@ でできます。解約の後も、期間の終わりまでアプリを使えます。お試し期間中に解約すれば費用はかかりません。 | ○ |  |
|  |  | es | 解約するには、端末の %@ へ行ってください。解約の後、期間の終わりまでアプリを使えます。お試しの間に解約すれば、何も請求されません。 | ○ |  |
|  |  | it | 解約するには、端末の %@ へ行ってください。解約の後、期間の終わりまでアプリを使えます。お試しの間に解約すれば、何も払いません。 | ○ |  |
|  |  | pt-BR | 解約するには、端末の %@ を開いてください。解約の後、期間の終わりまでアプリを使えます。お試しの間に解約すれば、何も請求されません。 | ○ |  |
| `settings.purchase.header` | 購入 | 全部 | 購入 | ○ |  |
| `settings.purchase.manage` | サブスクリプションを管理 | en・zh-Hans・zh-Hant | サブスクリプションを管理 | ○ |  |
|  |  | ko | 購読の管理 | ○ |  |
|  |  | fr・de・es・it・pt-BR | 購読を管理 | ○ |  |
| `settings.purchase.plan` | 現在のプラン | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 今のプラン | ○ |  |
|  |  | de | 今の料金プラン | ○ |  |
| `settings.purchase.restore` | 購入を復元 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 購入を復元 | ○ |  |
|  |  | ko | 購入の復元 | ○ |  |
| `settings.purchase.subscribe` | 購読する | en・fr・de・es・it・pt-BR | 購読する | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 購読 | ○ |  |
| `settings.purchase.trial.one` | %@ 日間無料で試す | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 日間無料で試す | ○ |  |
|  |  | ko | %@ 日間無料で体験 | ○ |  |
| `settings.purchase.trial.other` | %@ 日間無料で試す | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | %@ 日間無料で試す | ○ |  |
|  |  | ko | %@ 日間無料で体験 | ○ |  |
| `settings.sync.header` | 同期 | 全部 | 同期 | ○ |  |
| `settings.sync.icloud` | iCloud 同期 | en・zh-Hans・zh-Hant・ko・fr・de・it | iCloud 同期 | ○ |  |
|  |  | es・pt-BR | iCloud との同期 | ○ |  |
| `settings.sync.lastSync` | 最後に同期 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 前回の同期 | ○ |  |
|  |  | ko | 最後の同期 | ○ |  |
| `settings.sync.lastSync.none` | まだありません | en・fr・de・es・it・pt-BR | まだありません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | まだなし | ○ |  |
| `settings.sync.newAccount` | 新しいアカウントで使い始める… | 全部 | 新しいアカウントで始める… | ○ |  |
| `settings.sync.now` | 今すぐ同期 | 全部 | 今すぐ同期 | ○ |  |
| `settings.title` | 設定 | 全部 | 設定 | ○ |  |
| `settings.weekStart.auto` | 自動（%@） | 全部 | 自動（%@） | ○ |  |
| `settings.weekStart.confirm.message.monday` | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | en | 週のページは、月曜始まりの週と日曜始まりの週で別々です。今ある週の手書きは、日曜に戻すまで隠れます（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスにある手書きの一部は、戻すまで隠れることがあります（削除されません）。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 月曜始まりと日曜始まりの週のページは別のページです。今書いてある週の手書きの内容は、日曜始まりに戻すまで表示されません（削除されません）。月のページの手書きの内容は同じ日付のマスへ移ります。ただし、前後の月の日付のマスに書いた内容は、一部が戻すまで表示されないことがあります（削除されません）。 | ○ |  |
|  |  | ko | 週のページは、月曜始まりと日曜始まりが互いに別のページです。これまでに書いた週の手書きは、日曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 | ○（2 回目） |  |
|  |  | fr | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。あなたの週のページにすでにある手書きは、日曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れたままのことがあります（何も削除されません）。 | ○（2 回目） |  |
|  |  | de | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週のページの手書きは、日曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスにあるものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○ |  |
|  |  | es | 週のページは、月曜に始まる週と日曜に始まる週とで別のものです。週のページにすでにある手書きは、日曜に戻るまで隠れます（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れることがあります（削除されません）。 | ○（2 回目） |  |
|  |  | it | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、日曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、元に戻るまで隠れたままのことがあります（削除されません）。 | ○（2 回目） |  |
|  |  | pt-BR | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、日曜に戻るまで隠れます（消されません）。月のページに書いたものは、同じ日付のセルに移ります。ただし、前の月か次の月の日のセルに書かれたものの一部は、戻るまで隠れることがあります（消されません）。 | ○（2 回目） |  |
| `settings.weekStart.confirm.message.sunday` | 週のページは、月曜始まりと日曜始まりで別のページになります。いま書いてある週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日のマスに書いたものは、一部が戻すまで見えなくなることがあります（消えません）。 | en | 週のページは、月曜始まりの週と日曜始まりの週で別々です。今ある週の手書きは、月曜に戻すまで隠れます（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスにある手書きの一部は、戻すまで隠れることがあります（削除されません）。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 月曜始まりと日曜始まりの週のページは別のページです。今書いてある週の手書きの内容は、月曜始まりに戻すまで表示されません（削除されません）。月のページの手書きの内容は同じ日付のマスへ移ります。ただし、前後の月の日付のマスに書いた内容は、一部が戻すまで表示されないことがあります（削除されません）。 | ○ |  |
|  |  | ko | 週のページは、月曜始まりと日曜始まりが互いに別のページです。これまでに書いた週の手書きは、月曜始まりに戻すまで見えません（消えません）。月のページの手書きは、同じ日付のマスに移ります。ただし、前後の月の日付のマスに書いたものは、一部が戻すまで見えないことがあります（消えません）。 | ○（2 回目） |  |
|  |  | fr | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。あなたの週のページにすでにある手書きは、月曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れたままのことがあります（何も削除されません）。 | ○（2 回目） |  |
|  |  | de | 週のページは、月曜に始まる週と日曜に始まる週で別々です。今の週のページの手書きは、月曜に戻すまで隠れたままです（削除されません）。月のページの手書きは、同じ日付のマスへ移ります。ただし、前後の月の日のマスにあるものの一部は、戻すまで隠れたままのことがあります（削除されません）。 | ○ |  |
|  |  | es | 週のページは、月曜に始まる週と日曜に始まる週とで別のものです。週のページにすでにある手書きは、月曜に戻るまで隠れます（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、戻るまで隠れることがあります（削除されません）。 | ○（2 回目） |  |
|  |  | it | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、月曜に戻るまで隠れたままです（削除されません）。月のページに書いたものは、同じ日付のマスに移ります。ただし、前の月か次の月の日のマスに書かれたものの一部は、元に戻るまで隠れたままのことがあります（削除されません）。 | ○（2 回目） |  |
|  |  | pt-BR | 週のページは、月曜に始まる週と日曜に始まる週とで分かれています。週のページにすでにある手書きは、月曜に戻るまで隠れます（消されません）。月のページに書いたものは、同じ日付のセルに移ります。ただし、前の月か次の月の日のセルに書かれたものの一部は、戻るまで隠れることがあります（消されません）。 | ○（2 回目） |  |
| `settings.weekStart.confirm.ok.monday` | 月曜にする | en・zh-Hans・zh-Hant | 月曜にする | ○ |  |
|  |  | ko | 月曜に設定 | ○ |  |
|  |  | fr | 月曜を選ぶ | ○ |  |
|  |  | de・es・it・pt-BR | 月曜を使う | ○ |  |
| `settings.weekStart.confirm.ok.sunday` | 日曜にする | en・zh-Hans・zh-Hant | 日曜にする | ○ |  |
|  |  | ko | 日曜に設定 | ○ |  |
|  |  | fr | 日曜を選ぶ | ○ |  |
|  |  | de・es・it・pt-BR | 日曜を使う | ○ |  |
| `settings.weekStart.confirm.title.monday` | 週の始まりを月曜にしますか？ | en | 週を月曜始まりにしますか？ | ○ |  |
|  |  | zh-Hans・zh-Hant | 週の最初の日を月曜にしますか？ | ○ |  |
|  |  | ko | 週の最初の日を月曜に設定しますか？ | ○ |  |
|  |  | fr・de・es・it・pt-BR | 週を月曜から始めますか？ | ○ |  |
| `settings.weekStart.confirm.title.sunday` | 週の始まりを日曜にしますか？ | en | 週を日曜始まりにしますか？ | ○ |  |
|  |  | zh-Hans・zh-Hant | 週の最初の日を日曜にしますか？ | ○ |  |
|  |  | ko | 週の最初の日を日曜に設定しますか？ | ○ |  |
|  |  | fr・de・es・it・pt-BR | 週を日曜から始めますか？ | ○ |  |
| `settings.weekStart.footer` | 自動は端末の地域に合わせます（日本は月曜）。この設定は端末ごとです。週の手書きをどの端末でも見られるように、同じ設定にしてください。 | en | 自動は端末の地域に従います。この設定は端末ごとです。同じ週の手書きを見るには、どの端末でも同じ設定にしてください。 | △ |  |
|  |  | zh-Hans・zh-Hant | 「自動」は端末の地域に従います。この設定は端末ごとに保存されます。どの端末でも同じ週の手書きの内容を見るには、同じ設定にしてください。 | △ |  |
|  |  | ko | 自動は端末の地域に従います。この設定は端末ごとに別々に保存します。どの端末でも同じ週の手書きを見るには、同じ設定に合わせてください。 | △ |  |
|  |  | fr | 自動は端末の地域に従います。この設定は端末ごとです。週で同じ手書きを見るには、どの端末でも同じ設定にしてください。 | △ |  |
|  |  | de | 「自動」は端末の地域に従います。この設定は端末ごとです。週のページで同じ手書きを見るには、どの端末でも同じ設定にしてください。 | △ |  |
|  |  | es・it・pt-BR | 自動は端末の地域に従います。この設定は端末ごとのものです。週で同じ手書きを見るには、どの端末でも同じ設定にしてください。 | △ |  |
| `settings.weekStart.monday` | 月曜 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 月曜 | ○ |  |
|  |  | ko | 月曜日 | ○ |  |
| `settings.weekStart.otherPages.one` | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。切り替えると見えます。 | en | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。切り替えると見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %2$@ の週のページは、もう一方の週の最初の日（%1$@）を使っています。切り替えると見られます。 | ○ |  |
|  |  | ko | もう一方の週の最初の日（%1$@）の週のページが %2$@ あります。切り替えると見えます。 | ○ |  |
|  |  | fr・es・it・pt-BR | %2$@ の週のページは、もう一方の最初の日（%1$@）を使っています。見るには設定を変えてください。 | ○ |  |
|  |  | de | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。見るには切り替えてください。 | ○ |  |
| `settings.weekStart.otherPages.other` | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。切り替えると見えます。 | en | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。切り替えると見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %2$@ の週のページは、もう一方の週の最初の日（%1$@）を使っています。切り替えると見られます。 | ○ |  |
|  |  | ko | もう一方の週の最初の日（%1$@）の週のページが %2$@ あります。切り替えると見えます。 | ○ |  |
|  |  | fr・es・it・pt-BR | %2$@ の週のページは、もう一方の最初の日（%1$@）を使っています。見るには設定を変えてください。 | ○ |  |
|  |  | de | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。見るには切り替えてください。 | ○ |  |
| `settings.weekStart.sunday` | 日曜 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 日曜 | ○ |  |
|  |  | ko | 日曜日 | ○ |  |
| `settings.weekStart.title` | 週の始まり | en | 週の始まり | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR | 週の最初の日 | △ |  |
| `store.error.productNotFound` | 商品が見つかりません | 全部 | 商品が見つかりません | ○ |  |
| `store.error.unknownPurchaseResult` | 購入の結果を解釈できません | en | 購入の結果が分かりません | ○ |  |
|  |  | zh-Hans・zh-Hant | 購入の結果を読み取れません | ○ |  |
|  |  | ko・es・it・pt-BR | 購入の結果を解釈できません | ○ |  |
|  |  | fr | 購入の結果を理解できません | ○ |  |
|  |  | de | 購入の結果を評価できません | ○ |  |
| `store.generic` | 購入できませんでした（%@） | en | 購入を完了できませんでした（%@） | ○ |  |
|  |  | zh-Hans・zh-Hant | 購入を完了できません（%@） | ○ |  |
|  |  | ko・es・pt-BR | 購入できませんでした（%@） | ○ |  |
|  |  | fr・de・it | 購入できません（%@） | ○ |  |
| `store.notAvailable` | お住まいの地域ではこのプランを購入できません | en | このプランはお住まいの地域では購入できません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | お住まいの地域ではこのプランを購入できません | ○ |  |
|  |  | de | お住まいの地域ではこの料金プランを購入できません | ○ |  |
| `store.nothingToRestore` | 復元できる購入がありません。購入したときと同じ Apple Account でサインインしているか確認してください | en・es・it | 復元する購入がありません。購入に使った Apple アカウントでサインインしているか確かめてください | ○ |  |
|  |  | zh-Hans・zh-Hant | 復元できる購入がありません。購入に使った Apple アカウントでログインしているか確かめてください | ○ |  |
|  |  | ko | 復元する購入がありません。購入のときと同じ Apple アカウントでログインしているか確かめてください | ○ |  |
|  |  | fr・pt-BR | 復元する購入がありません。購入に使った Apple アカウントで接続しているか確かめてください | ○ |  |
|  |  | de | 復元する購入がありません。購入に使った Apple アカウントでログインしているか確かめてください | ○ |  |
| `store.offline` | App Store に接続できません。回線を確認してもう一度お試しください | en・de・es・pt-BR | App Store に接続できません。接続を確かめてもう一度お試しください | ○ |  |
|  |  | zh-Hans・zh-Hant | App Store に接続できません。ネットワークを確かめてもう一度お試しください | ○ |  |
|  |  | ko | App Store に接続できません。インターネットの接続を確かめてもう一度お試しください | ○ |  |
|  |  | fr・it | App Store に接続できません。接続を確かめてやり直してください | ○ |  |
| `store.pending` | 承認待ちです。承認されると自動で使えるようになります | en・es・it | 承認を待っています。承認されると自動でアプリを使えます | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 承認を待っています。承認されると自動で使えます | ○ |  |
|  |  | fr | 承認を待っています。購入が承認されると自動でアプリを使えます | ○ |  |
|  |  | de | 承認を待っています。承認の後、アプリは自動で使えるようになります | ○ |  |
|  |  | pt-BR | 承認を待っています。承認の後、自動でアプリを使えます | ○ |  |
| `store.productsUnavailable` | App Store から価格を取得できませんでした。回線を確認して「再読み込み」を押してください | en | App Store から価格を取得できませんでした。接続を確かめて「再読み込み」をタップしてください | ○ |  |
|  |  | zh-Hans・zh-Hant | App Store から価格を取得できません。ネットワークを確かめて「再読み込み」をタップしてください | ○ |  |
|  |  | ko | App Store から価格を取得できませんでした。インターネットの接続を確かめて「再読み込み」を押してください | ○ |  |
|  |  | fr | App Store の価格を取得できません。接続を確かめて「再読み込み」をタップしてください | ○ |  |
|  |  | de | App Store から価格を読み込めませんでした。接続を確かめて「再読み込み」をタップしてください | ○ |  |
|  |  | es | App Store の価格を取得できませんでした。接続を確かめて「もう一度読み込む」をタップしてください | ○ |  |
|  |  | it | App Store から価格を取得できません。接続を確かめて「再読み込み」をタップしてください | ○ |  |
|  |  | pt-BR | App Store の価格を取得できませんでした。接続を確かめて「再読み込み」をタップしてください | ○ |  |
| `store.purchased` | 購読を開始しました。ありがとうございます | en | サブスクリプションが始まりました。ありがとうございます | ○ |  |
|  |  | zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 購読が始まりました。ありがとうございます | ○ |  |
|  |  | ko | 購読を始めました。ありがとうございます | ○ |  |
| `store.restored` | 購入を復元しました | 全部 | 購入を復元しました | ○ |  |
| `store.trialStarted.one` | %@ 日間の無料試用を開始しました | en・zh-Hans・zh-Hant | %@ 日間の無料トライアルが始まりました | ○ |  |
|  |  | ko | %@ 日の無料体験を始めました | ○ |  |
|  |  | fr・es・it・pt-BR | %@ 日間の無料お試しが始まりました | ○ |  |
|  |  | de | %@ 日間の無料のお試し期間が始まりました | ○ |  |
| `store.trialStarted.other` | %@ 日間の無料試用を開始しました | en・zh-Hans・zh-Hant | %@ 日間の無料トライアルが始まりました | ○ |  |
|  |  | ko | %@ 日の無料体験を始めました | ○ |  |
|  |  | fr・es・it・pt-BR | %@ 日間の無料お試しが始まりました | ○ |  |
|  |  | de | %@ 日間の無料のお試し期間が始まりました | ○ |  |
| `store.unverified` | 購入を確認できませんでした。しばらくしてから「購入を復元」をお試しください | en | 購入を確かめられませんでした。しばらく待ってから「購入を復元」をお試しください | ○ |  |
|  |  | zh-Hans・zh-Hant | 購入を確かめられません。しばらくしてから「購入を復元」をお試しください | ○ |  |
|  |  | ko | 購入を確かめられませんでした。しばらくしてから「購入の復元」をお試しください | ○ |  |
|  |  | fr | 購入を確かめられません。少し待ってから「購入を復元」を試してください | ○ |  |
|  |  | de | 購入を確認できませんでした。少し待ってから「購入を復元」をお試しください | ○ |  |
|  |  | es | 購入を検証できませんでした。少し待ってから「購入を復元」を試してください | ○ |  |
|  |  | it | 購入を検証できません。少し待ってから「購入を復元」を試してください | ○ |  |
|  |  | pt-BR | 購入を確かめられませんでした。少し待ってから「購入を復元」を試してください | ○ |  |
| `sync.footer.accountMismatch` | この端末の手書きは、前に同期していた iCloud アカウントのものです。「新しいアカウントで使い始める」から選んでください。 | en・ko・it | この端末の手書きは、以前に同期していた iCloud アカウントのものです。「新しいアカウントで始める」から選んでください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末の手書きの内容は、以前に同期していた iCloud アカウントのものです。「新しいアカウントで始める」から選んでください。 | ○ |  |
|  |  | fr・de・es・pt-BR | この端末の手書きは、以前に同期していた iCloud アカウントのものです。「新しいアカウントで始める」で選んでください。 | ○ |  |
| `sync.footer.noAccount` | iCloud にサインインするとほかの端末と同期できます。手書きはこの端末の中だけに保存しています。 | en・es・it | ほかの端末と同期するには iCloud にサインインしてください。手書きはこの端末にだけ保存されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud にログインすると、ほかの端末と同期できます。手書きの内容は今のところこの端末にだけ保存されています。 | ○ |  |
|  |  | ko | iCloud にログインすると、ほかの端末と同期できます。手書きは今この端末の中にだけ保存しています。 | ○ |  |
|  |  | fr | ほかの端末と同期するには iCloud に接続してください。手書きはこの端末にだけ保存されています。 | ○ |  |
|  |  | de | ほかの端末と同期するには iCloud にログインしてください。手書きはこの端末にだけ保存されます。 | ○ |  |
|  |  | pt-BR | ほかの端末と同期するには iCloud に接続してください。手書きはこの端末にだけ保存されます。 | ○ |  |
| `sync.footer.offline` | オフラインです。手書きはこの端末に保存され、接続が戻ると同期されます。 | en | オフラインです。手書きはこの端末に保存され、オンラインに戻ると同期します。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 今はオフラインです。手書きの内容はこの端末に保存され、接続が戻ると同期します。 | ○ |  |
|  |  | ko・fr・de・it・pt-BR | オフラインです。手書きはこの端末に保存され、接続が戻ると同期されます。 | ○ |  |
|  |  | es | 接続がありません。手書きはこの端末に保存され、接続が戻ると同期されます。 | ○ |  |
| `sync.footer.permission` | iCloud の設定でこのアプリの利用が許可されていません。 | en | iCloud の設定で、このアプリの iCloud の利用が許可されていません。 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud の設定で、このアプリの利用が許可されていません。 | ○ |  |
|  |  | ko | iCloud の設定で、このアプリの使用が許可されていません。 | ○ |  |
|  |  | fr | iCloud の設定がこのアプリを許可していません。 | ○ |  |
|  |  | de | iCloud の設定で、このアプリは許可されていません。 | ○ |  |
|  |  | es・it・pt-BR | iCloud の設定がこのアプリの使用を許可していません。 | ○ |  |
| `sync.footer.quota` | iCloud の容量が不足しているため、手書きを同期できません。この端末には保存されています。 | en | iCloud の容量がいっぱいなので手書きを同期できません。この端末には保存されています。 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud の容量が足りないので手書きの内容を同期できません。内容はこの端末に保存されています。 | ○ |  |
|  |  | ko | iCloud の保存容量が足りないので手書きを同期できません。この端末には保存されています。 | ○ |  |
|  |  | fr・es・it・pt-BR | iCloud の容量が足りないので同期できません。手書きはこの端末に保存されています。 | ○ |  |
|  |  | de | iCloud の容量が足りないので手書きを同期できません。この端末には保存されています。 | ○ |  |
| `sync.footer.restricted` | 手書きはこの端末の中だけに保存しています。 | en・de・es・it・pt-BR | 手書きはこの端末にだけ保存されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容はこの端末にだけ保存されます。 | ○ |  |
|  |  | ko | 手書きはこの端末の中にだけ保存しています。 | ○ |  |
|  |  | fr | 手書きはこの端末にだけ保存されています。 | ○ |  |
| `sync.footer.serverError` | 手書きの同期に失敗しました。この端末には保存されています（あとで再試行します）。<br>%@ | en | 手書きを同期できませんでした。この端末には保存されています（アプリが後でもう一度試します）。<br>%@ | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容の同期に失敗しました。内容はこの端末に保存されています（後でもう一度試します）。<br>%@ | ○ |  |
|  |  | ko | 手書きの同期に失敗しました。この端末には保存されています（後でもう一度試します）。<br>%@ | ○ |  |
|  |  | fr・it | 同期に失敗しました。手書きはこの端末に保存されています（後でもう一度試します）。<br>%@ | ○ |  |
|  |  | de | 同期に失敗しました。手書きはこの端末には保存されています（後でもう一度試します）。<br>%@ | ○ |  |
|  |  | es・pt-BR | 同期できませんでした。手書きはこの端末に保存されています（後でもう一度試します）。<br>%@ | ○ |  |
| `sync.footer.synced` | 手書きはこの端末と、あなたの iCloud に保存されています。ほかの iPad や iPhone でも同じ手書きが見られます。 | en | 手書きはこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きを見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容はこの端末とあなたの iCloud に保存されます。ほかの iPad や iPhone でも同じ手書きの内容を見られます。 | ○ |  |
|  |  | ko | 手書きはこの端末とユーザーの iCloud に保存されています。ほかの iPad や iPhone でも同じ手書きを見られます。 | ○ |  |
|  |  | fr | 手書きはこの端末とあなたの iCloud に保存されています。ほかの iPad や iPhone でも見られます。 | ○ |  |
|  |  | de | 手書きはこの端末とあなたの iCloud に保存されています。同じ手書きをほかの iPad や iPhone でも見られます。 | ○ |  |
|  |  | es・it・pt-BR | 手書きはこの端末とあなたの iCloud に保存されています。ほかの iPad や iPhone でも同じ手書きを見られます。 | ○ |  |
| `sync.footer.syncing` | 書いた手書きを iCloud へ送っています。 | en・de | 手書きを iCloud に送っています。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 手書きの内容を iCloud に送っています。 | ○ |  |
|  |  | ko | 書いた手書きを iCloud に送っています。 | ○ |  |
|  |  | fr・es・it・pt-BR | 手書きを iCloud へ送っています。 | ○ |  |
| `sync.footer.unknown` | 「設定」アプリで iCloud を確認してください。手書きはこの端末の中だけに保存しています。 | en・it・pt-BR | 設定アプリで iCloud を確かめてください。手書きはこの端末にだけ保存されます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 「設定」アプリで iCloud を確かめてください。手書きの内容は今のところこの端末にだけ保存されています。 | ○ |  |
|  |  | ko | 設定アプリで iCloud を確かめてください。手書きは今この端末の中にだけ保存しています。 | ○ |  |
|  |  | fr | 設定アプリで iCloud を確かめてください。手書きはこの端末にだけ保存されています。 | ○ |  |
|  |  | de | 「設定」アプリで iCloud を確かめてください。手書きはこの端末にだけ保存されます。 | ○ |  |
|  |  | es | 設定（Ajustes／Configuración）アプリで iCloud を確かめてください。手書きはこの端末にだけ保存されます。 | △ |  |
| `sync.header.error` | エラー | 全部 | エラー | ○ |  |
| `sync.header.localOnly` | この端末のみ | 全部 | この端末のみ | ○ |  |
| `sync.header.offline` | オフライン | en・zh-Hans・zh-Hant・ko・fr・de・it・pt-BR | オフライン | ○ |  |
|  |  | es | 接続なし | ○ |  |
| `sync.header.saved` | 保存済み | 全部 | 保存済み | ○ |  |
| `sync.header.stopped` | 停止中 | en・ko・fr・de・es・pt-BR | 停止 | ○ |  |
|  |  | zh-Hans・zh-Hant | 停止しました | ○ |  |
|  |  | it | 中断 | ○ |  |
| `sync.header.syncing` | 同期中 | en・zh-Hans・zh-Hant・ko・de・es・pt-BR | 同期中 | ○ |  |
|  |  | fr・it | 同期中（略）… | ○ |  |
| `sync.status.accountMismatch` | 別の iCloud アカウントです | en・fr・de・es・it・pt-BR | 別の iCloud アカウント | ○ |  |
|  |  | zh-Hans・zh-Hant | これは別の iCloud アカウントです | ○ |  |
|  |  | ko | 別の iCloud アカウントです | ○ |  |
| `sync.status.noAccount` | iCloud にサインインしていません | en・it | iCloud にサインインしていません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・de | iCloud にログインしていません | ○ |  |
|  |  | fr・pt-BR | iCloud に接続していません | ○ |  |
|  |  | es | iCloud のセッションなし（サインインしていない） | ○ |  |
| `sync.status.offline` | オフライン | en・zh-Hans・zh-Hant・ko・fr・de・it・pt-BR | オフライン | ○ |  |
|  |  | es | 接続なし | ○ |  |
| `sync.status.permission` | iCloud を使えません | 全部 | iCloud を使えません | ○ |  |
| `sync.status.quota` | iCloud の容量が足りません | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | iCloud の容量が足りません | ○ |  |
|  |  | ko | iCloud の保存容量が足りません | ○ |  |
| `sync.status.restricted` | この端末では iCloud が制限されています | en・ko・fr・de・es・it・pt-BR | この端末では iCloud が制限されています | ○ |  |
|  |  | zh-Hans・zh-Hant | この端末の iCloud は制限されています | ○ |  |
| `sync.status.serverError` | 同期に失敗しました | en・zh-Hans・zh-Hant・de・it | 同期に失敗しました | ○ |  |
|  |  | ko・fr・pt-BR | 同期の失敗 | ○ |  |
|  |  | es | 同期のエラー | ○ |  |
| `sync.status.synced` | 同期済み | 全部 | 同期済み | ○ |  |
| `sync.status.syncing` | 同期中… | 全部 | 同期しています… | ○ |  |
| `sync.status.unknown` | iCloud を確認できません | 全部 | iCloud を確かめられません | ○ |  |
| `toast.eraseCloudFailed` | iCloud の手書きを消せませんでした。この端末の分は消しました。回線が戻ったらもう一度お試しください | en・de | iCloud の手書きを消せませんでした。この端末の手書きは消えました。オンラインに戻ったらもう一度お試しください | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud の手書きの内容を消せません。この端末の内容は消しました。ネットワークが戻ったらもう一度お試しください | ○ |  |
|  |  | ko | iCloud の手書きを消せませんでした。この端末の手書きは消しました。インターネットにまた接続したらもう一度お試しください | ○ |  |
|  |  | fr・it | iCloud の手書きを消せません。この端末の手書きは消えました。接続が戻ったらやり直してください | ○ |  |
|  |  | es・pt-BR | iCloud の手書きを消せませんでした。この端末の手書きは消えました。接続が戻ったらもう一度お試しください | ○ |  |
| `toast.erased` | 手書きを全て消しました | en・fr・de・es・it・pt-BR | すべての手書きを消しました | ○ |  |
|  |  | zh-Hans・zh-Hant | すべての手書きの内容を消しました | ○ |  |
|  |  | ko | 手書きをすべて消しました | ○ |  |
| `toast.event.created` | 予定を登録しました | 全部 | 予定を追加しました | ○ |  |
| `toast.event.deleted` | 予定を削除しました | en・zh-Hans・zh-Hant・ko・fr・de・es・it | 予定を削除しました | ○ |  |
|  |  | pt-BR | 予定を消しました | ○ |  |
| `toast.event.noAccess` | 予定を登録するには、設定でカレンダーへのアクセスを許可してください | en・ko・fr・de・it・pt-BR | 予定を追加するには、設定でカレンダーへのアクセスを許可してください | ○ |  |
|  |  | zh-Hans | 予定を追加するには、「設定」でカレンダーへのアクセスを許可してください | ○ |  |
|  |  | zh-Hant | 予定を追加するには、「設定」でカレンダーの利用を許可してください | ○ |  |
|  |  | es | イベントを追加するには、設定（Configuración）でカレンダーへのアクセスを許可してください | △ |  |
| `toast.event.noCalendar` | 予定を登録できるカレンダーがありません | en・de | 新しい予定を入れられるカレンダーがありません | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | 予定を追加できるカレンダーがありません | ○ |  |
|  |  | fr | 予定を受け入れられるカレンダーがありません | ○ |  |
|  |  | es・pt-BR | 新しい予定を受け付けるカレンダーがありません | ○ |  |
|  |  | it | 新しい予定を受け取れるカレンダーがありません | ○ |  |
| `toast.event.updated` | 予定を更新しました | 全部 | 予定を更新しました | ○ |  |
| `toast.eventBelowDay` | 24 時の下の自由メモ欄では予定を作れません | en | 24:00 より下の自由メモの部分には予定を作れません | ○ |  |
|  |  | zh-Hans・zh-Hant | 24 時より下の自由メモの欄には予定を作れません | ○ |  |
|  |  | ko | 24 時より下の自由メモの欄では予定を作れません | ○ |  |
|  |  | fr・de・es・it・pt-BR | 24:00 より下の自由メモには予定を作れません | ○ |  |
| `toast.growthCap` | メモ欄はここまでです | en | ここがメモの部分の終わりです | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | メモの欄はここまでです | ○ |  |
|  |  | fr・de・es・it・pt-BR | メモの部分はここで終わりです | ○ |  |
| `toast.pinchHint` | 2 本の指を広げると拡大、つまむと縮小します | en・fr | 2 本の指を広げると拡大、つまむと縮小します | ○ |  |
|  |  | zh-Hans・zh-Hant | 2 本の指を開くと拡大、2 本の指でつまむと縮小します | ○ |  |
|  |  | ko | 2 本の指を広げると拡大、すぼめると縮小します | ○ |  |
|  |  | de | 2 本の指を広げると拡大、寄せると縮小します | ○ |  |
|  |  | es | 2 本の指を離すと拡大、寄せると縮小します | ○ |  |
|  |  | it | 2 本の指を広げると拡大、近づけると縮小します | ○ |  |
|  |  | pt-BR | 2 本の指を離すと拡大、近づけると縮小します | ○ |  |
| `toast.readOnly` | 閲覧専用です。書く・消す・予定を作るには購読が必要です | en | 閲覧のみです。書く・消す・予定を作るには購読してください | ○ |  |
|  |  | zh-Hans・zh-Hant | 閲覧のみ。書く・消す・予定の作成には購読が必要です | ○ |  |
|  |  | ko | 閲覧専用です。書く・消す・予定の作成には購読が必要です | ○ |  |
|  |  | fr・es・it・pt-BR | 読み取り専用。書く・消す・予定を作るには購読してください | ○ |  |
|  |  | de | 見るだけ。書く・消す・予定の作成には購読が必要です | ○ |  |
| `toast.strokeBudget.full` | このページはいっぱいです（線 %@ 本）。線を消すと、また書けます。 | en・fr・de・es・it・pt-BR | このページはいっぱいです（%@ 本）。もう一度書くには線を消してください。 | ○ |  |
|  |  | zh-Hans・zh-Hant | このページは書き尽くしました（%@ 本の線）。線をいくらか消すと続けて書けます。 | ○ |  |
|  |  | ko | このページはいっぱいです（線 %@ 本）。線を消すとまた書けます。 | ○ |  |
| `toast.strokeBudget.many` | このページに書いた線が %1$@ 本を超えました。1 ページに書ける線は %2$@ 本までです。 | en | このページの線が %1$@ 本を超えました。1 ページに %2$@ 本まで入ります。 | ○ |  |
|  |  | zh-Hans・zh-Hant | このページの線が %1$@ 本を超えました。1 ページに %2$@ 本まで書けます。 | ○ |  |
|  |  | ko | このページの線が %1$@ 本を超えました。1 ページに書ける線は %2$@ 本までです。 | ○ |  |
|  |  | fr・it・pt-BR | このページは %1$@ 本を超えました。1 ページに %2$@ 本まで入ります。 | ○ |  |
|  |  | de・es | このページの線は %1$@ 本を超えました。1 ページに %2$@ 本まで入ります。 | ○ |  |
| `toast.weekStart.adopted.monday` | iCloud の手書きに合わせて、週の始まりを月曜にしました。設定で変えられます。 | en・de | iCloud の手書きに合わせて、週の始まりを月曜にしました。設定で変えられます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud の手書きの内容に合わせて週の最初の日を月曜にしました。設定で変えられます。 | ○ |  |
|  |  | ko | iCloud の手書きに合わせて、週の最初の日を月曜に設定しました。設定で変えられます。 | ○ |  |
|  |  | fr・it・pt-BR | iCloud の手書きに合わせて、週を月曜に設定しました。設定で変えられます。 | △ |  |
|  |  | es | iCloud のあなたの手書きに従って、週は月曜日に始まります。設定で変更できます。 | △ |  |
| `toast.weekStart.adopted.sunday` | iCloud の手書きに合わせて、週の始まりを日曜にしました。設定で変えられます。 | en・de | iCloud の手書きに合わせて、週の始まりを日曜にしました。設定で変えられます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | iCloud の手書きの内容に合わせて週の最初の日を日曜にしました。設定で変えられます。 | ○ |  |
|  |  | ko | iCloud の手書きに合わせて、週の最初の日を日曜に設定しました。設定で変えられます。 | ○ |  |
|  |  | fr・it・pt-BR | iCloud の手書きに合わせて、週を日曜に設定しました。設定で変えられます。 | △ |  |
|  |  | es | iCloud のあなたの手書きに従って、週は日曜日に始まります。設定で変更できます。 | △ |  |
| `toast.weekStart.hiddenInk.one` | この月のページには、いまの週の始まりでは表示されない日に書いた線が %@ 本あります。消えていません。週の始まりを戻すと見えます。 | en | この月のページの %@ 本の線は、今の週の始まりでは隠れる日にあります。削除されていません。切り替えて戻すと見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | この月のページには、今の設定では表示されない日付に %@ 本の線があります。線は消えていません。週の最初の日を元に戻すと見られます。 | △ |  |
|  |  | ko | この月のページには、今の設定で見えない日に書いた線が %@ 本あります。消えていません。戻すと見えます。 | △ |  |
|  |  | fr | このページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。見るには設定を戻してください。 | △ |  |
|  |  | de | この月のページには、隠れた日に %@ 本の線があります。削除されていません。切り替えて戻すと現れます。 | △ |  |
|  |  | es | この月のページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。変えるとまた見えます。 | △ |  |
|  |  | it | このページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。設定を変えるとまた見えます。 | △ |  |
|  |  | pt-BR | この月のページには、今の設定で隠れている日に %@ 本の線があります。消えていません。設定を変えると戻ります。 | △ |  |
| `toast.weekStart.hiddenInk.other` | この月のページには、いまの週の始まりでは表示されない日に書いた線が %@ 本あります。消えていません。週の始まりを戻すと見えます。 | en | この月のページの %@ 本の線は、今の週の始まりでは隠れる日にあります。削除されていません。切り替えて戻すと見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | この月のページには、今の設定では表示されない日付に %@ 本の線があります。線は消えていません。週の最初の日を元に戻すと見られます。 | △ |  |
|  |  | ko | この月のページには、今の設定で見えない日に書いた線が %@ 本あります。消えていません。戻すと見えます。 | △ |  |
|  |  | fr | このページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。見るには設定を戻してください。 | △ |  |
|  |  | de | この月のページには、隠れた日に %@ 本の線があります。削除されていません。切り替えて戻すと現れます。 | △ |  |
|  |  | es | この月のページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。変えるとまた見えます。 | △ |  |
|  |  | it | このページには、今の設定で隠れている日に %@ 本の線があります。削除されていません。設定を変えるとまた見えます。 | △ |  |
|  |  | pt-BR | この月のページには、今の設定で隠れている日に %@ 本の線があります。消えていません。設定を変えると戻ります。 | △ |  |
| `toast.weekStart.otherForm.one` | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | en | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。削除されていません。設定 > 週の始まり で切り替えると見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %2$@ の週のページは、もう一方の週の最初の日（%1$@）を使っています。消えていません。「設定」> 週の最初の日 で切り替えると見られます。 | ○ |  |
|  |  | ko | もう一方の週の最初の日（%1$@）の週のページが %2$@ あります。消えていません。設定 > 週の最初の日 で切り替えると見えます。 | ○ |  |
|  |  | fr | 週のページが %2$@ ページ（最初の日: %1$@）、削除されていません。見るには：設定 > 週の最初の日。 | △ |  |
|  |  | de | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ |  |
|  |  | es | %2$@ の週のページは、もう一方の最初の日（%1$@）を使っています。削除されていません。見るには: 設定 > 週の最初の日。 | ○ |  |
|  |  | it | 開始が %1$@ の週間ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △（2 回目） |  |
|  |  | pt-BR | 別の始まり（%1$@）の週のページが %2$@ ページ、消去されていません。見るには：設定 > 週の最初の日。 | △ |  |
| `toast.weekStart.otherForm.other` | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | en | %2$@ の週のページは、もう一方の週の始まり（%1$@）を使っています。削除されていません。設定 > 週の始まり で切り替えると見られます。 | ○ |  |
|  |  | zh-Hans・zh-Hant | %2$@ の週のページは、もう一方の週の最初の日（%1$@）を使っています。消えていません。「設定」> 週の最初の日 で切り替えると見られます。 | ○ |  |
|  |  | ko | もう一方の週の最初の日（%1$@）の週のページが %2$@ あります。消えていません。設定 > 週の最初の日 で切り替えると見えます。 | ○ |  |
|  |  | fr | 週のページが %2$@ ページ（最初の日: %1$@）、削除されていません。見るには：設定 > 週の最初の日。 | △ |  |
|  |  | de | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ |  |
|  |  | es | %2$@ の週のページは、もう一方の最初の日（%1$@）を使っています。削除されていません。見るには: 設定 > 週の最初の日。 | ○ |  |
|  |  | it | 開始が %1$@ の週間ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △（2 回目） |  |
|  |  | pt-BR | 別の始まり（%1$@）の週のページが %2$@ ページ、消去されていません。見るには：設定 > 週の最初の日。 | △ |  |
| `toast.weekStart.regionChanged.monday` | 端末の地域に合わせて、週の始まりを月曜にしました。日曜始まりの週の手書きは消えていません。 | en・de | 端末の地域に合わせて、週の始まりを月曜にしました。日曜始まりの週の手書きは削除されていません。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 端末の地域に合わせて週の最初の日を月曜にしました。日曜始まりの週の手書きの内容は消えていません。 | ○ |  |
|  |  | ko | 端末の地域に合わせて、週の最初の日を月曜に設定しました。日曜始まりの週の手書きは消えていません。 | ○ |  |
|  |  | fr・it | 端末の地域に合わせて、週を月曜に設定しました。日曜の週の手書きは削除されていません。 | △ |  |
|  |  | es | デバイスの地域に従って、週は月曜日に始まります。あなたの日曜日の週の書き込みは削除されていません。 | △ |  |
|  |  | pt-BR | デバイスの地域により、週は月曜日に始まります。日曜日の週の書き込みは消去されていません。 | △ |  |
| `toast.weekStart.regionChanged.sunday` | 端末の地域に合わせて、週の始まりを日曜にしました。月曜始まりの週の手書きは消えていません。 | en・de | 端末の地域に合わせて、週の始まりを日曜にしました。月曜始まりの週の手書きは削除されていません。 | ○ |  |
|  |  | zh-Hans・zh-Hant | 端末の地域に合わせて週の最初の日を日曜にしました。月曜始まりの週の手書きの内容は消えていません。 | ○ |  |
|  |  | ko | 端末の地域に合わせて、週の最初の日を日曜に設定しました。月曜始まりの週の手書きは消えていません。 | ○ |  |
|  |  | fr・it | 端末の地域に合わせて、週を日曜に設定しました。月曜の週の手書きは削除されていません。 | △ |  |
|  |  | es | デバイスの地域に従って、週は日曜日に始まります。あなたの月曜日の週の書き込みは削除されていません。 | △ |  |
|  |  | pt-BR | デバイスの地域により、週は日曜日に始まります。月曜日の週の書いたものは消されていません。 | △ |  |
| `toolbar.badge.marker` | マーカー・%@ | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | マーカー、%@ | ○ |  |
|  |  | fr | マーカー（フェルトペン）、%@ | △ |  |
| `toolbar.badge.pen` | ペン・%@ | 全部 | ペン、%@ | ○ |  |
| `toolbar.badge.penWidth` | ペン・%1$@・%2$@ | 全部 | ペン、%1$@、%2$@ | ○ |  |
| `toolbar.collapse.spoken` | ツールバーをしまう | en・ko・es・pt-BR | ツールバーを隠す | △ |  |
|  |  | zh-Hans・zh-Hant | ツールバーをしまう | ○ |  |
|  |  | fr・it | ツールバーを小さくする | △ |  |
|  |  | de | ツールバーを隠す | ○ |  |
| `toolbar.collapse.title` | しまう | en・ko・es・pt-BR | 隠す | △ |  |
|  |  | zh-Hans・zh-Hant | しまう | ○ |  |
|  |  | fr・it | 小さくする | △ |  |
|  |  | de | 置く（下ろす・しまう） | △ |  |
| `toolbar.color.black` | 黒 | 全部 | 黒 | ○ |  |
| `toolbar.color.blue` | 青 | 全部 | 青 | ○ |  |
| `toolbar.color.green` | 緑 | 全部 | 緑 | ○ |  |
| `toolbar.color.lightBlue` | 水色 | en・zh-Hans・zh-Hant・it | 水色 | ○ |  |
|  |  | ko | 空色 | ○ |  |
|  |  | fr・de・es・pt-BR | 水色（明るい青） | ○ |  |
| `toolbar.color.orange` | オレンジ | 全部 | オレンジ | ○ |  |
| `toolbar.color.pink` | ピンク | 全部 | ピンク | ○ |  |
| `toolbar.color.purple` | 紫 | 全部 | 紫 | ○ |  |
| `toolbar.color.red` | 赤 | 全部 | 赤 | ○ |  |
| `toolbar.color.unknown` | その他の色 | en・fr・de・es・it・pt-BR | ほかの色 | ○ |  |
|  |  | zh-Hans・zh-Hant・ko | その他の色 | ○ |  |
| `toolbar.color.yellow` | 黄 | 全部 | 黄 | ○ |  |
| `toolbar.dock.hint.toLeft` | 長押しで、左下へ移すか、ツールバーをいつも出すかを選べます | en・zh-Hans・zh-Hant | 長押しで左下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | ko | 長押しすると左下へ移すか、ツールバーを常に表示できます | ○ |  |
|  |  | fr | 指を押したままにすると、左下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | de・es・it | 押したままにすると、左下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | pt-BR | タッチしたまま押し続けると、左下へ移すか、ツールバーを常に表示します | ○ |  |
| `toolbar.dock.hint.toRight` | 長押しで、右下へ移すか、ツールバーをいつも出すかを選べます | en・zh-Hans・zh-Hant | 長押しで右下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | ko | 長押しすると右下へ移すか、ツールバーを常に表示できます | ○ |  |
|  |  | fr | 指を押したままにすると、右下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | de・es・it | 押したままにすると、右下へ移すか、ツールバーを常に表示します | ○ |  |
|  |  | pt-BR | タッチしたまま押し続けると、右下へ移すか、ツールバーを常に表示します | ○ |  |
| `toolbar.dock.spoken` | ツールバーを出す | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | ツールバーを表示 | ○ |  |
|  |  | ko | ツールバーの表示 | ○ |  |
| `toolbar.fingerToggle` | 指でも書く | en・de・es | 指で描く | ○ |  |
|  |  | zh-Hans・zh-Hant・ko・fr・it | 指で書く | ○ |  |
|  |  | pt-BR | 指で線を引く | △ |  |
| `toolbar.fingerToggle.hint` | オンにすると指でも線が引けます。オフのときは指でスクロールとタップをします | en | オンのときは、指でも線を引けます。オフのときは、指でスクロールとタップをします | ○ |  |
|  |  | zh-Hans・zh-Hant | オンにすると、指でも線を引けます。オフのときは、指はスクロールとタップに使います | ○ |  |
|  |  | ko | オンにすると指でも線を引けます。オフにすると指でスクロールとタップをします | ○ |  |
|  |  | fr・de・es・it・pt-BR | オンのときは指でも線を引けます。オフのときは指でスクロールとタップをします | ○ |  |
| `toolbar.hint.eraser` | 触れた線をまるごと消します | en・fr・de・es・it・pt-BR | 触れた線を消します | △ |  |
|  |  | zh-Hans・zh-Hant | 触れた線を 1 本まるごと消します | ○ |  |
|  |  | ko | 触れた線をまるごと消します | ○ |  |
| `toolbar.hint.eraser.toMarker` | 触れた線をまるごと消します<br>（消すとマーカーに戻ります） | en・fr・es・it・pt-BR | 触れた線を消します<br>（その後マーカーに戻ります） | △ |  |
|  |  | zh-Hans・zh-Hant | 触れた線を 1 本まるごと消します<br>（消した後マーカーに戻ります） | ○ |  |
|  |  | ko | 触れた線をまるごと消します<br>（消すとマーカーに戻ります） | ○ |  |
|  |  | de | 触れた線を消します<br>（その後またマーカー） | △ |  |
| `toolbar.hint.eraser.toPen` | 触れた線をまるごと消します<br>（消すとペンに戻ります） | en・fr・es・it・pt-BR | 触れた線を消します<br>（その後ペンに戻ります） | △ |  |
|  |  | zh-Hans・zh-Hant | 触れた線を 1 本まるごと消します<br>（消した後ペンに戻ります） | ○ |  |
|  |  | ko | 触れた線をまるごと消します<br>（消すとペンに戻ります） | ○ |  |
|  |  | de | 触れた線を消します<br>（その後またペン） | △ |  |
| `toolbar.hint.event` | なぞって予定を作ります。<br>予定をタップすると編集します | en・ko | なぞると予定を作ります。<br>予定をタップすると編集します | ○ |  |
|  |  | zh-Hans・zh-Hant | なぞって予定を作ります。<br>予定をタップすると編集できます | ○ |  |
|  |  | fr | なぞると予定（約束）を作ります。<br>タップすると編集します | △ |  |
|  |  | de | なぞると予定を作ります。<br>タップで編集 | △ |  |
|  |  | es・it・pt-BR | なぞると予定を作ります。<br>タップすると編集します | △ |  |
| `toolbar.hint.lasso` | 囲んで選びます。<br>枠の中をドラッグで動かせます | en | 囲むと選択します。<br>内側をドラッグすると動かします | ○ |  |
|  |  | zh-Hans・zh-Hant | 囲んで選択します。<br>枠の中でドラッグすると動かせます | ○ |  |
|  |  | ko | 囲んで選択します。<br>枠の中をドラッグして移します | ○ |  |
|  |  | fr | 囲むと選びます。<br>ドラッグすると動かします | △ |  |
|  |  | de | 囲むと選びます。<br>ドラッグで動かす | △ |  |
|  |  | es・it・pt-BR | 囲むと選択します。<br>ドラッグすると動かします | △ |  |
| `toolbar.moveEdge.toLeft` | 左下へ移す | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 左下へ移す | ○ |  |
|  |  | de | 左下へ | △ |  |
| `toolbar.moveEdge.toRight` | 右下へ移す | en・zh-Hans・zh-Hant・ko・fr・es・it・pt-BR | 右下へ移す | ○ |  |
|  |  | de | 右下へ | △ |  |
| `toolbar.pin` | ツールバーをいつも出す | en・zh-Hans・zh-Hant・ko・fr・de | ツールバーを常に表示 | ○ |  |
|  |  | es・it・pt-BR | バーを常に表示 | ○ |  |
| `toolbar.redo` | やり直す | en・zh-Hans・zh-Hant・es・pt-BR | やり直す | ○ |  |
|  |  | ko | やり直し | ○ |  |
|  |  | fr | やり直す（元に戻す前へ戻す） | ○ |  |
|  |  | de・it | 繰り返す（やり直す） | ○ |  |
| `toolbar.tool.eraser` | 消しゴム | 全部 | 消しゴム | ○ |  |
| `toolbar.tool.event` | 予定 | en・zh-Hans・zh-Hant・ko・de・es・it・pt-BR | 予定 | ○ |  |
|  |  | fr | 予定（約束の略） | △ |  |
| `toolbar.tool.lasso` | 投げなわ | 全部 | 投げなわ | ○ |  |
| `toolbar.tool.marker` | マーカー | en・zh-Hans・zh-Hant・ko・de・it | マーカー | ○ |  |
|  |  | fr | マーカー（フェルトペン） | △ |  |
|  |  | es・pt-BR | 印を付ける（動詞の形。道具の名前「マーカー」の短い形） | △ |  |
| `toolbar.tool.pen` | ペン | 全部 | ペン | ○ |  |
| `toolbar.undo` | 元に戻す | en・zh-Hans・zh-Hant・ko・es・pt-BR | 元に戻す | ○ |  |
|  |  | fr | 取り消す（Annuler。「キャンセル」と同じ語で、元に戻す の意味） | ○ |  |
|  |  | de | 取り消す（元に戻す） | ○ |  |
|  |  | it | 取り消す（Annulla。「キャンセル」と同じ語で、元に戻す の意味） | ○ |  |
| `toolbar.width.medium` | 中 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 中 | ○ |  |
|  |  | ko | 普通 | ○ |  |
| `toolbar.width.spoken` | 太さ: %@ | 全部 | 太さ: %@ | ○ |  |
| `toolbar.width.thick` | 太 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 太 | ○ |  |
|  |  | ko | 太く | ○ |  |
| `toolbar.width.thin` | 細 | en・zh-Hans・zh-Hant・de・es・it・pt-BR | 細 | ○ |  |
|  |  | ko | 細く | ○ |  |
|  |  | fr | 細（Fin。「終了」と同じ綴りの語） | △ |  |

## 10. 検証の後に FIX が変えた字

6 観点の検証（言葉の観点）の指摘で FIX が変えた字です。次の 3 つの表の「逆翻訳（FIX）」は、FIX が日本語の元を読んで書いたものです。**2026-11-05 に、別の Claude が日本語の元と前の逆翻訳を見ずに、アプリの 25 件・ストアの 5 欄・英語の 3 文の今の字を訳し戻しました。** その逆翻訳と判定は、この節の「元を見ない逆翻訳と判定」にあります。`docs/i18n/back/<言語>.json` と `docs/i18n/back/legal-en.md` の該当の行も、今はこの逆翻訳です（de の `otherForm` と pt-BR の `regionChanged.sunday` はその後のもう 1 回〔R4〕の逆翻訳）。`docs/i18n/back/store-*.md` の行は、de-DE の `whatsnew.txt` だけが R4 の逆翻訳で、ほかは FIX の字のままです。**R4 の後に直した fr の `otherForm` の 2 件と de-DE の `whatsnew.txt` の 2 か所は、元を見ない逆翻訳を通っていません**（この節の最後の表）。

### アプリの文字列

| キー | 言語 | 前の字 | 今の字 | 逆翻訳（FIX） | 変えた理由 |
| --- | --- | --- | --- | --- | --- |
| `kit.plan.savings.one` | es | Ahorra %@ mes | Ahorre %@ mes | %@ か月分節約 | tú の命令形にも読める。§6.1 の 1 の usted にそろえた |
| `kit.plan.savings.other` | es | Ahorra %@ meses | Ahorre %@ meses | %@ か月分節約 | 同じ |
| `toast.weekStart.adopted.monday` | es | Semanas puestas en lunes según su escritura a mano de iCloud. Puede cambiarlo en Ajustes. | La semana empieza en lunes según su escritura a mano de iCloud. Puede cambiarlo en Ajustes. | iCloud の手書きに合わせて、週は月曜に始まります。設定で変えられます。 | 「週を月曜に置いた」という直訳調 |
| `toast.weekStart.adopted.sunday` | es | Semanas puestas en domingo según su escritura a mano de iCloud. Puede cambiarlo en Ajustes. | La semana empieza en domingo según su escritura a mano de iCloud. Puede cambiarlo en Ajustes. | iCloud の手書きに合わせて、週は日曜に始まります。設定で変えられます。 | 同じ |
| `toast.weekStart.regionChanged.monday` | es | Semanas puestas en lunes según la región del dispositivo. Su escritura de las semanas de domingo no se ha eliminado. | La semana empieza en lunes según la región del dispositivo. Su escritura de las semanas de domingo no se ha eliminado. | 端末の地域に合わせて、週は月曜に始まります。日曜の週の手書きは削除されていません。 | 同じ |
| `toast.weekStart.regionChanged.sunday` | es | Semanas puestas en domingo según la región del dispositivo. Su escritura de las semanas de lunes no se ha eliminado. | La semana empieza en domingo según la región del dispositivo. Su escritura de las semanas de lunes no se ha eliminado. | 端末の地域に合わせて、週は日曜に始まります。月曜の週の手書きは削除されていません。 | 同じ |
| `toast.event.noAccess` | es | Para añadir eventos, permita el acceso a los calendarios en Ajustes | Para añadir eventos, permita el acceso a los calendarios en Ajustes (Configuración) | 予定を追加するには、設定（Ajustes／Configuración）でカレンダーへのアクセスを許可してください | `notice.calendar.denied` と同じ Ajustes (Configuración) に |
| `toast.weekStart.regionChanged.monday` | pt-BR | Semanas na segunda-feira conforme a região do dispositivo. Sua escrita das semanas de domingo não foi apagada. | A semana começa na segunda-feira pela região do dispositivo. A escrita das semanas de domingo não foi apagada. | 端末の地域により、週は月曜に始まります。日曜の週の手書きは消えていません。 | 動詞が無かった |
| `toast.weekStart.regionChanged.sunday` | pt-BR | Semanas no domingo conforme a região do dispositivo. Sua escrita das semanas de segunda não foi apagada. | A semana começa no domingo pela região do dispositivo. A escrita das semanas de segunda-feira não foi apagada. | 端末の地域により、週は日曜に始まります。月曜の週の手書きは消えていません。 | 同じ。2026-11-05 に de segunda を de segunda-feira にした（単独では「第 2 の」とも読めると訳者が注をつけたため） |
| `event.scribbleNote` | pt-BR | Escreva sobre o campo com o Apple Pencil para virar texto (Escrever à Mão) | Escreva sobre o campo com o Apple Pencil para converter em texto (Escrever à Mão) | Apple Pencil で欄の上に書くと文字に変換されます（手書き入力） | para virar texto は口語 |
| `event.titlePlaceholder` | pt-BR | Escreva aqui com a caneta para virar texto | Escreva aqui com a caneta para converter em texto | ここにペンで書くと文字に変換されます | 同じ |
| `toast.weekStart.otherForm.one` | pt-BR | %2$@ página da semana usa o outro primeiro dia (%1$@). Não foi apagada. Para vê-la: Ajustes > Primeiro dia da semana. | %2$@ página da semana com outro início (%1$@), não apagada. Para vê-la: Ajustes > Primeiro dia da semana. | %2$@ の週のページは別の始まり（%1$@）で、消えていません。見るには: 設定 > 週の最初の日。 | 375 pt で 3 行に |
| `toast.weekStart.otherForm.other` | pt-BR | %2$@ páginas da semana usam o outro primeiro dia (%1$@). Não foram apagadas. Para vê-las: Ajustes > Primeiro dia da semana. | %2$@ páginas da semana com outro início (%1$@), não apagadas. Para vê-las: Ajustes > Primeiro dia da semana. | %2$@ の週のページは別の始まり（%1$@）で、消えていません。見るには: 設定 > 週の最初の日。 | 同じ（4 行で「設定の道」が切れていた） |
| `settings.purchase.footer.cancel` | zh-Hans | 如需取消，请前往设备上的%@。取消后，你仍可使用到期末。 | 如需取消，请前往设备上的%@。取消后，你仍可使用到当前周期结束。 | 解約するには、端末の%@へ進んでください。解約後も、今の期間の終わりまで使えます。 | 「到期末」は学期末のようにも読める。`paywall.disclosure.*` の「当前周期结束」にそろえた |
| `settings.purchase.footer.trial` | zh-Hans | 如需取消，请前往设备上的%@。取消后，你仍可使用到期末。在试用期间取消不会收费。 | 如需取消，请前往设备上的%@。取消后，你仍可使用到当前周期结束。在试用期间取消不会收费。 | 解約するには、端末の%@へ進んでください。解約後も、今の期間の終わりまで使えます。お試しの間に解約すれば課金されません。 | 同じ |
| `onboarding.access.text` | zh-Hans | 下一屏幕将请求日历的“完全访问”权限，用于在手帐页面上显示日程，以及根据手写内容创建日程。<br><br>iOS 和 iPadOS 没有只读权限，因此需要“完全访问”。日程只在此设备上处理，不会发送给开发者或其他任何人。 | 下一个屏幕将请求日历的“完全访问”权限，用于在手帐页面上显示日程，以及根据手写内容创建日程。<br><br>iOS 和 iPadOS 没有只读权限，因此需要“完全访问”。日程只在此设备上处理，不会发送给开发者或其他任何人。 | 次の画面でカレンダーの「フルアクセス」の権限を求めます。手帳のページに予定を表示するためと、手書きの内容から予定を作るためです。<br><br>iOS と iPadOS には読み取り専用の権限がないので、「フルアクセス」が必要です。予定はこの端末の中だけで処理され、開発者にもほかの誰にも送られません。 | 「下一屏幕」→ 普通の「下一个屏幕」。逆翻訳は同じ |
| `onboarding.askPermission` | zh-Hans | 显示权限屏幕 | 显示权限请求 | 権限の要求を出す | 「显示权限屏幕」は直訳調 |
| `holidayPicker.subdivisions` | de | Bundesländer und Regionen | Regionen | 地域 | Bundesland はドイツとオーストリアの語で、米国の州などに合わない |
| `holidayPicker.subdivisionHint` | de | Wählen Sie ein Bundesland oder eine Region, um deren Feiertage hinzuzufügen | Wählen Sie eine Region, um deren Feiertage hinzuzufügen | 地域を選ぶと、その祝日が加わります | 同じ |
| `holidayPicker.subdivisions.footer` | de | Die Namen der Bundesländer und Regionen werden so angezeigt, wie sie in den Daten stehen (auf Englisch oder in der Landessprache). | Die Namen der Regionen werden so angezeigt, wie sie in den Daten stehen (auf Englisch oder in der Landessprache). | 地域の名前は、データにあるまま（英語か現地の言語で）表示されます。 | 同じ |
| `toast.weekStart.otherForm.one` | de | %2$@ Wochenseite mit anderem Wochenstart (%1$@), nicht gelöscht. Wechseln: Einstellungen > Erster Tag der Woche. | %2$@ Wochenseite mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | %2$@ の週のページは週の始まりが %1$@ で、削除されていません。切り替え: 設定 > 週の最初の日。 | 375 pt で 3 行に。今の字は 2026-11-05 に Wechseln を Ansehen に直した後の字（この節の下の表） |
| `toast.weekStart.otherForm.other` | de | %2$@ Wochenseiten mit anderem Wochenstart (%1$@), nicht gelöscht. Wechseln: Einstellungen > Erster Tag der Woche. | %2$@ Wochenseiten mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | %2$@ の週のページは週の始まりが %1$@ で、削除されていません。切り替え: 設定 > 週の最初の日。 | 同じ（4 行で「設定の道」が切れていた） |
| `toast.weekStart.otherForm.one` | it | %2$@ pagina settimanale usa l’altro primo giorno (%1$@), non eliminata. Per vederla: Impostazioni > Primo giorno della settimana. | %2$@ pagina settimanale (inizio: %1$@), non eliminata. Per vederla: Impostazioni > Primo giorno della settimana. | 週のページ %2$@ ページは始まりが %1$@ で、削除されていません。それを見るには: 設定 > 週の最初の日。 | 同じ |
| `toast.weekStart.otherForm.other` | it | %2$@ pagine settimanali usano l’altro primo giorno (%1$@), non eliminate. Per vederle: Impostazioni > Primo giorno della settimana. | %2$@ pagine settimanali (inizio: %1$@), non eliminate. Per vederle: Impostazioni > Primo giorno della settimana. | 週のページ %2$@ ページは始まりが %1$@ で、削除されていません。それらを見るには: 設定 > 週の最初の日。 | 同じ |
| `demo.event.morningMeeting` | it | Mattutina | Riunione | 会議（Riunione。「朝」にあたる語は入っていない） | Mattutina は形容詞だけで予定の名に見えにくい。10 pt で 43.5 pt（5.7 em まで） |

**今の字の × は 0 件です。** 判定は「元を見ない逆翻訳と判定」の表に、△ の理由は 8 にもあります。

幅: Mac Catalyst の字で、週の始まりのトーストは 10 言語のどの文も幅 375 − 64 = 311 pt と 402 − 64 = 338 pt で 3 行以内です（ja は FIX の測り。数は `.one` が 1、`.other` が 99。曜日は月曜）。**2026-11-05 に、R4 の後の字で ja を除く 9 言語の 8 種類を、曜日は月曜と日曜、数は `.one` が 1、`.other` が 2・9・10・99 で測り直し、504 行とも 3 行以内でした（`m7b-impl/R4/out_all.txt`）。** 前に fr の `otherForm.other` が日曜・10 ページ以上・311 pt で 4 行になった件は、e1073ae で短くして直りました（R4 の字で最後の行は 192 pt）。本当の判定は CI のシミュレータです。`testWeekStartToastsFitThreeLines` がジョブを落とす判定は 402 pt のままです。余裕の少ない文があるので（it の `hiddenInk.other` は 311 pt で最後の行が 310 pt）、375 pt はログだけにしています。

### ストアの字

| 欄 | ロケール | 今の字 | 逆翻訳（FIX） | 変えた理由 |
| --- | --- | --- | --- | --- |
| `subtitle.txt` | de-DE | Planer zum Schreiben von Hand（29 字） | 手で書くためのプランナー | 前の Handschreiben は名詞では「手書きの書簡（要人の親書など）」を指す語で、逆翻訳では見つからない語の誤りだった |
| `name.txt` の退き先 | de-DE | Tegaki: Handschrift-Planer | Tegaki: 手書きのプランナー | 前の Planer von Hand（手による手帳）は不自然 |
| `description.txt` | de-DE | Sie müssen keinen Account anlegen. | アカウントを作る必要はありません（前と同じ） | ほかの所と画面が Account なので Konto をそろえた |
| `whatsnew.txt` | de-DE | In Ländern mit Bundesländern, Bundesstaaten oder Regionen … | 州や地域のある国では…（前と同じ） | 米国の州なども読める語に |
| `whatsnew.txt` | it | se Le viene chiesto | 聞かれたら（前と同じ） | 敬称の Le は大文字（GLOSSARY の決まり） |
| `name.txt` の退き先 | fr-FR | Tegaki : agenda manuscrit（コロンの前は普通の空白） | Tegaki: 手書きの手帳（前と同じ） | 確かめずに使う案なので、Connect が受け付けるか分からない改行しない空白をやめた |

### 英語の 3 文書（`docs/i18n/back/legal-en.md` の該当の行は、今は元を見ない逆翻訳）

| 場所 | 今の字 | 逆翻訳（FIX） | 変えた理由 |
| --- | --- | --- | --- |
| `SUPPORT.en.md` の問い合わせ窓口 | If you do send them, they are deleted once your question has been dealt with (Section 12 of the Privacy Policy). | 送られた場合は、ご質問への対応が終わったら削除します（プライバシーポリシーの第 12 節）。 | 前の「保管せず、確かめた後に削除」は、Gmail に保存し対応の間は持っている第 12 節と合わなかった |
| `PRIVACY.en.md` 第 12 節の 1 つ目 | … your email address, any name you write, the text of your email and any attachments (such as screenshots). | …メールアドレス、書かれた名前、メールの本文、添付（画面の写真など）を受け取ります。 | サポートと定型文は画面の写真を頼むのに、受け取る物に無かった |
| `PRIVACY.en.md` 第 12 節の 2 つ目 | To read emails and to write replies, … the text of your email and its attachments to an AI service … | メールを読み、返事を書くために、…メールの本文と添付を AI のサービス…に渡すことがあります。 | 添付は同じ理由。「日本語以外の」と「翻訳」は、日本語のメールを渡さないと言い切れないので外した（2026-11-05、P2。この行の逆翻訳は P2 が元を見て書いた） |

日本語の元（`docs/SUPPORT.md`・`PRIVACY.md`）も同じ意味に直しました。契約 §11.3 の P-2 の案文も今の字に直しました（2026-11-05）。

### 元を見ない逆翻訳と判定（2026-11-05）

別の Claude に渡したのは今の字と言語だけで、日本語の元と前の逆翻訳は入っていません（入力は `m7b-impl/R3/input.json`、結果は `m7b-impl/R3/back.json`）。判定は、その結果と日本語の元を、訳した Claude とは別の Claude が照らしたものです。母語の人の確認ではありません。

**33 件: ○ 12・△ 19・× 2。** ストアの表の `whatsnew.txt`（de-DE）の Bundesland の文はこの入力に入っていませんでした（後の R4 の全文の逆翻訳で通しました）。`docs/i18n/back/store-*.md` の行は、de-DE の `whatsnew.txt` を除いて FIX の字のままで、この表の逆翻訳との違いは語の言い換えだけです（「手書きのプランナー」と「手書きプランナー」、「作る」と「作成する」、「聞かれたら」と「もし求められたら」）。

| 場所 | 言語 | 元の日本語 | 逆翻訳（元を見ない） | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| `kit.plan.savings.one` | es | %@ か月分お得 | %@か月節約してください | △ | 「お得」が「節約」の命令の形に。購入の画面の年額の札なので、得になる月数と読める（英語の Save %@ month と同じ形） |
| `kit.plan.savings.other` | es | %@ か月分お得 | %@か月節約してください | △ | 同じ |
| `toast.weekStart.adopted.monday` | es | iCloud の手書きに合わせて、週の始まりを月曜にしました。設定で変えられます。 | iCloud のあなたの手書きに従って、週は月曜日に始まります。設定で変更できます。 | △ | 「週の始まりを月曜にしました」が「週は月曜に始まります」に（3 行に入れる短い言い方、§10.4）。曜日は元と同じ。en lunes は「週の始まりの曜日」の言い方で、誤りではない（`settings.weekStart.confirm.message.*` の es も同じ形） |
| `toast.weekStart.adopted.sunday` | es | iCloud の手書きに合わせて、週の始まりを日曜にしました。設定で変えられます。 | iCloud のあなたの手書きに従って、週は日曜日に始まります。設定で変更できます。 | △ | 同じ |
| `toast.weekStart.regionChanged.monday` | es | 端末の地域に合わせて、週の始まりを月曜にしました。日曜始まりの週の手書きは消えていません。 | デバイスの地域に従って、週は月曜日に始まります。あなたの日曜日の週の書き込みは削除されていません。 | △ | 同じ短い言い方。「日曜始まりの週」が「日曜の週」で「始まり」の語は無いが、前の文が週の始まりの話なので読める。向きは元と同じ |
| `toast.weekStart.regionChanged.sunday` | es | 端末の地域に合わせて、週の始まりを日曜にしました。月曜始まりの週の手書きは消えていません。 | デバイスの地域に従って、週は日曜日に始まります。あなたの月曜日の週の書き込みは削除されていません。 | △ | 同じ |
| `toast.event.noAccess` | es | 予定を登録するには、設定でカレンダーへのアクセスを許可してください | イベントを追加するには、設定（Configuración）でカレンダーへのアクセスを許可してください | △ | 「設定」を Ajustes (Configuración) と両方書いた（8、GLOSSARY の 3）。「イベント」は eventos の読みで、用語集の「予定」の語。文末に句点が無いのは元と同じ |
| `toast.weekStart.regionChanged.monday` | pt-BR | 端末の地域に合わせて、週の始まりを月曜にしました。日曜始まりの週の手書きは消えていません。 | デバイスの地域により、週は月曜日に始まります。日曜日の週の書き込みは消去されていません。 | △ | 「週の始まりを月曜にしました」が「週は月曜に始まります」、「日曜始まりの週」が「日曜の週」に（3 行に入れる短い言い方）。向きは元と同じ |
| `toast.weekStart.regionChanged.sunday` | pt-BR | 端末の地域に合わせて、週の始まりを日曜にしました。月曜始まりの週の手書きは消えていません。 | デバイスの地域により、週は日曜日に始まります。月曜日の週の書き込みは消去されていません。 | △ | 同じ。de segunda は単独では「第 2 の」「二流の」とも読めると訳者が注をつけたが、訳者自身も「月曜の週」と読んだ。曜日の話の文なので読める（この字はこの後 de segunda-feira に変えた。今の字の判定は R4 の表） |
| `event.scribbleNote` | pt-BR | Apple Pencil で欄の上に書くと、文字に変換されます（スクリブル） | テキストに変換するには、Apple Pencil で欄の上に書いてください（手で書く） | △ | 「（スクリブル）」が Escrever à Mão（直訳は「手で書く」）。Apple の pt-BR の機能名（8、GLOSSARY の 3）。「書くと変換される」が「変換するには書いて」で、中身は同じ |
| `event.titlePlaceholder` | pt-BR | ここにペンで書くと文字になります | テキストに変換するには、ここにペンで書いてください | ○ | 「書くと文字になる」と「文字にするには書いて」で同じ。元もここは「ペン」で、Apple Pencil と書き分けている |
| `toast.weekStart.otherForm.one` | pt-BR | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 別の始まり（%1$@）の週のページが %2$@ ページ、消去されていません。見るには：設定 > 週の最初の日。 | △ | 1 文にまとめた（375 pt で 3 行、§10.4）。「もう一方の」が「別の」、「切り替えると見えます」が「見るには: 設定 > 週の最初の日」。曜日・ページ数・消えていないことは残る |
| `toast.weekStart.otherForm.other` | pt-BR | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 別の始まり（%1$@）の週のページが %2$@ ページ、消去されていません。見るには：設定 > 週の最初の日。 | △ | 同じ |
| `settings.purchase.footer.cancel` | zh-Hans | 解約は端末の%@から。解約しても期間の終わりまで使えます。 | キャンセルするには、デバイスの%@へ移動してください。キャンセル後も、現在の周期が終わるまで引き続き使用できます。 | ○ | 元の「期間の終わり」が「現在の周期が終わるまで」。同じ期間を指す。你 は用語集の決まり（GLOSSARY の 1） |
| `settings.purchase.footer.trial` | zh-Hans | 解約は端末の%@から。解約しても期間の終わりまで使えます。試用中に解約すれば料金はかかりません。 | キャンセルするには、デバイスの%@へ移動してください。キャンセル後も、現在の周期が終わるまで引き続き使用できます。試用期間中にキャンセルすると、料金はかかりません。 | ○ | 同じ。試用中の解約で料金がかからないことも元と同じ |
| `onboarding.access.text` | zh-Hans | 次の画面で、カレンダーへの「フルアクセス」を求めます。予定を手帳のページに表示し、手書きから予定を作るためです。<br><br>iOS と iPadOS には読み取りだけの許可が無いため、フルアクセスになります。予定はこの端末の中だけで扱い、開発者やほかの誰にも送りません。 | 次の画面で、カレンダーの「フルアクセス」の権限を求めます。手帳のページに予定を表示するため、また手書きの内容から予定を作成するためです。<br><br>iOS と iPadOS には読み取り専用の権限がないため、「フルアクセス」が必要です。予定はこのデバイス上でのみ処理され、開発者やその他の誰にも送信されません。 | ○ | 2 段落とも元と同じ。訳者の注も無い |
| `onboarding.askPermission` | zh-Hans | 許可の画面を出す | 権限のリクエストを表示する | ○ | 「許可の画面」が「権限のリクエスト」。どちらも iOS の許可の画面を出すボタンで、動きは同じ |
| `holidayPicker.subdivisions` | de | 州・地域 | 地域 | △ | 「州」の語を落として Regionen に。国を問わない語にするため（8、GLOSSARY） |
| `holidayPicker.subdivisionHint` | de | 州・地域を選ぶと、その地域の祝日が加わります | その地域の祝日を追加するには、地域を選択してください | △ | 同じ。「選ぶと加わる」が「加えるには選んで」で、中身は同じ |
| `holidayPicker.subdivisions.footer` | de | 州・地域の名前は、データのままの表記（英語や現地の言葉）です。 | 地域の名前は、データに載っているとおりに表示されます（英語またはその国の言語で）。 | △ | 同じ。Landessprache は「その国の言語」寄りだが、元の「現地の言葉」と食い違うほどではない |
| `toast.weekStart.otherForm.one` | de | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。切り替え：設定 > 週の最初の日。 | × | **抜け。** 元の「切り替えると見えます」の「見えます」が無く、「切り替え: 設定 > …」だけで、何のために切り替えるのかが書かれていない（pt-BR・it・fr・es は「見るには」）。fr・it の 1 回目の × と同じ種類。下の表のとおり直した |
| `toast.weekStart.otherForm.other` | de | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。切り替え：設定 > 週の最初の日。 | × | 同じ |
| `toast.weekStart.otherForm.one` | it | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 開始が %1$@ の週間ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | 「もう一方の」が無い（375 pt で 3 行にするため。曜日が書いてあるので分かる）。「切り替えると見えます」が「見るには: 設定 > 週の最初の日」。**2 の表の ○（2 回目）は FIX が短くする前の読みだったので、△ に変えた** |
| `toast.weekStart.otherForm.other` | it | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | 開始が %1$@ の週間ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | 同じ |
| `demo.event.morningMeeting` | it | 朝会 | 会議 | △ | 見本の語。「朝」の語は無い（8）。ストアの写真の中の語で、文として読む物ではない |
| `subtitle.txt` | de-DE | 予定の上にそのまま手書きできる手帳 | 手で書くためのプランナー | △ | 30 字に入れるため「予定の上にそのまま」を落とした（4、README の指定） |
| `name.txt` の退き先 | de-DE | Tegaki：手書きの手帳 | Tegaki：手書きプランナー | ○ | Planer は用語集の「手帳」、Handschrift は用語集の「手書き」 |
| `description.txt` のアカウントの文 | de-DE | アカウントの登録はありません。 | アカウントを作成する必要はありません。 | ○ | 「登録はありません」と「作る必要はありません」で同じ。Account は同じ文書の Kalender-Accounts・Google-Account と同じ語 |
| `whatsnew.txt` の Le の語 | it | 聞かれたら | もし求められたら | ○ | 文の断片だけを渡したので、何を聞かれるのかは訳に出ていない。全文では同じ文の中に「端末にどの言語を使うか」とある。大文字の Le は用語集の決まり |
| `name.txt` の退き先 | fr-FR | Tegaki：手書きの手帳 | Tegaki：手書きの手帳 | ○ | 元と同じ語。「手で書かれた手帳」とも読めるのは元の「手書きの手帳」も同じ |
| `SUPPORT.en.md` の問い合わせ窓口 | en | メールに、手書きの中身や予定の中身を送る必要はありません。送っていただいた場合も、問い合わせへの対応が終わったら消します（プライバシーポリシーの第 12 節）。 | 手書きや予定の内容をメールで送る必要はありません。送った場合、それらはご質問への対応が済み次第、削除されます（プライバシーポリシー第12節）。 | ○ | 元は「消します」、訳は受け身で、同じこと。「対応が済み次第」も元の「対応が終わったら」と同じ |
| `PRIVACY.en.md` 第 12 節の 1 つ目 | en | サポートにメールを送ると、開発者はあなたのメールアドレス、メールに書かれたお名前、本文、添付（画面の写真など）を受け取ります。これはアプリが集める情報ではありません。開発者は、問い合わせに答えるためだけに使います。 | サポートにメールを送ると、開発者は、あなたのメールアドレス、あなたが書いた名前、メールの本文、添付ファイル（スクリーンショットなど）を受け取ります。これはアプリが収集する情報ではありません。開発者はこれを、ご質問に答えるためだけに使います。 | ○ | 受け取る物の 4 つと使い道が同じ。差出人の名前が入るかが書かれていないのは元も同じ |
| `PRIVACY.en.md` 第 12 節の 2 つ目 | en | メールは Google の Gmail に保存されます。メールを読むときと返事を書くときは、本文や添付を AI（Anthropic の Claude）に渡すことがあります。 | メールは Google の Gmail に保存されます。メールを読むため、また返信を書くために、開発者はあなたのメールの本文と添付ファイルを AI サービス（Anthropic の Claude）に渡すことがあります。 | ○ | 同じ。読むのが開発者か AI かがはっきりしないのは元も同じ |

### 元を見ない逆翻訳の後に直した字（2026-11-05）

| キー | 言語 | 前の字 | 今の字 | 逆翻訳（判定した Claude が元を見て書いた） | 直した理由 |
| --- | --- | --- | --- | --- | --- |
| `toast.weekStart.otherForm.one` | de | %2$@ Wochenseite mit Wochenstart %1$@, nicht gelöscht. Wechseln: Einstellungen > Erster Tag der Woche. | %2$@ Wochenseite mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見る：設定 > 週の最初の日。 | 元の「切り替えると見えます」の「見えます」を入れた。Wechseln（切り替え）を Ansehen（見る）に。「切り替える」は設定の名前で分かる |
| `toast.weekStart.otherForm.other` | de | %2$@ Wochenseiten mit Wochenstart %1$@, nicht gelöscht. Wechseln: Einstellungen > Erster Tag der Woche. | %2$@ Wochenseiten mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見る：設定 > 週の最初の日。 | 元の「切り替えると見えます」の「見えます」を入れた。Wechseln（切り替え）を Ansehen（見る）に。「切り替える」は設定の名前で分かる |

**直した字は、この節の最後の R4 の表で元を見ない逆翻訳を通しました（△、× なし。理由は 8）。** 1 字短くなる直しです。幅: Mac Catalyst の字で 311 pt・338 pt とも 3 行です（数は 1 と 99、曜日は月曜と日曜。最後の行の幅は前の字以下）。本当の判定は CI-0 のシミュレータです。

### 写真の確認の後に直した見本の語（FIX3、2026-11-05）

見本の予定の名前は写真とストアにだけ出ます。CI の 1 回目の写真で切れた語を短くしました。判定は 4 件とも前と同じ △ で、合計の数（1 の表）は変わりません。

| キー | 言語 | 前の字 | 今の字 | 逆翻訳（FIX3 が元を見て書いた） | 幅（Mac Catalyst の 10 pt semibold。上限 4.2 em は 42 pt） |
| --- | --- | --- | --- | --- | --- |
| `demo.event.camping` | es | Acampar | Carpa | テント | 46.2 → 31.2 pt |
| `demo.event.camping` | pt-BR | Acampar | Tenda | テント | 46.2 → 31.5 pt |
| `demo.event.deadline` | es | Entrega | Plazo | 期限 | 40.7 → 28.5 pt（切れずに入っている pt-BR の Prazo は 29.8 pt） |
| `demo.event.deadline` | it | Termine | Scad. | 期限（scadenza の略） | 42.0 → 29.6 pt |

この 4 件は下の R5 で元を見ない逆翻訳を通しました（全部 △）。ブラジルでテントの意味なら Barraca の方がふつうです。見本の語なので、母語の人の確認が得られるまでこのままにします。

### 2 回目の写真の確認の後に直した見本の語（FIX4、2026-11-06）

CI の写真（`store-pt-BR/iphone69/02-month.jpg`）で切れた語です。判定は前と同じ △ で、合計の数（1 の表）は変わりません。**元を見ない逆翻訳は通っていません**（Chope は R5 の後の字）。見本の語で写真にだけ出ます。

| キー | 言語 | 前の字 | 今の字 | 逆翻訳（FIX4 が元を見て書いた） | 幅（Mac Catalyst の 10 pt semibold。上限 4.2 em は 42 pt） |
| --- | --- | --- | --- | --- | --- |
| `demo.event.drinks` | pt-BR | Happy hour | Chope | 生ビール（飲みに行く予定） | 60.5 → 33.6 pt |

### 元を見ない逆翻訳と判定のもう 1 回（R4、2026-11-05）

別の Claude に渡したのは、そのときの字と言語だけで、日本語の元と前の逆翻訳は入っていません（入力は `m7b-impl/R4/input.json`、結果は `m7b-impl/R4/back.json`）。判定は、その結果と日本語の元（`tools/l10n/source/app-U.json`・`docs/store/source-ja/whatsnew.txt`）を、訳した Claude とは別の Claude が照らしたものです。母語の人の確認ではありません。

**6 件: ○ 0・△ 6・× 0。** ストアの `whatsnew.txt` は全文で 1 件で、全文の判定が △ です。下の表では 1 行ずつに分けました（○ 4・△ 2）。

| 場所 | 言語 | 元の日本語 | 渡した字 | 逆翻訳（元を見ない） | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- | --- |
| `toast.weekStart.otherForm.one` | de | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ Wochenseite mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | 「もう一方の」が無い（曜日で分かる）。「切り替えると見えます」が「見るには: 設定 > 週の最初の日」。ページ数・曜日・消えていないこと・設定の道は残る。**R3 の × の「見えます」の抜けは直っている**。it・pt-BR と同じ形。訳者の注の「動詞が無い」「Ansehen: の置き方がやや不自然」は 3 行に入れる短さの差で、意味は違わない |
| `toast.weekStart.otherForm.other` | de | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ Wochenseiten mit Wochenstart %1$@, nicht gelöscht. Ansehen: Einstellungen > Erster Tag der Woche. | 週の始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | 同じ。nicht gelöscht が何を指すかは語形で決まらないが、ページとしか読めない |
| `toast.weekStart.otherForm.one` | fr | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ page de semaine avec début %1$@, non supprimée. Pour la voir : Réglages > Premier jour de la semaine. | 始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | de と同じ短い形で、意味は違わない。ただし訳者が「avec début は何の始まりか書かれておらず不自然」と注をつけたので、下の表のとおり直した。**この判定は前の字のもの。今の字の判定も △**（下の表） |
| `toast.weekStart.otherForm.other` | fr | もう一方の週の始まり（%1$@）の週のページが %2$@ ページあります。消えていません。設定 › 週の始まり で切り替えると見えます。 | %2$@ pages de semaine avec début %1$@, non supprimées. Pour les voir : Réglages > Premier jour de la semaine. | 始まりが %1$@ の週ページが %2$@ ページ、削除されていません。見るには：設定 > 週の最初の日。 | △ | 同じ |
| `toast.weekStart.regionChanged.sunday` | pt-BR | 端末の地域に合わせて、週の始まりを日曜にしました。月曜始まりの週の手書きは消えていません。 | A semana começa no domingo pela região do dispositivo. A escrita das semanas de segunda-feira não foi apagada. | デバイスの地域により、週は日曜日に始まります。月曜日の週の書いたものは消されていません。 | △ | 「週の始まりを日曜にしました」が「週は日曜に始まります」、「月曜始まりの週」が「月曜日の週」（3 行に入れる短い言い方）。向きは元と同じ。R3 の注の de segunda は segunda-feira で消えた。訳者の注の「pela região は原因とも準拠とも読める」「A escrita は手書きと限らない」は言い回しの差で、手帳のアプリの中の文として読み違えるほどではない |
| `whatsnew.txt` の 1 行目 | de-DE | ・これまでの日本語に加えて、英語、中国語（簡体字・繁体字）、韓国語、フランス語、ドイツ語、スペイン語、イタリア語、ポルトガル語で表示できるようになりました。端末の言語に合わせて切り替わります（ほかの言語の端末では英語になります）。 | • Zusätzlich zu Japanisch kann die App jetzt auf Englisch, Chinesisch (vereinfacht und traditionell), Koreanisch, Französisch, Deutsch, Spanisch, Italienisch und Portugiesisch angezeigt werden. Sie folgt der Sprache Ihres Geräts (auf Geräten mit einer anderen Sprache erscheint sie auf Englisch). | • 日本語に加えて、アプリを英語、中国語（簡体字と繁体字）、韓国語、フランス語、ドイツ語、スペイン語、イタリア語、ポルトガル語で表示できるようになりました。アプリはお使いのデバイスの言語に従います（別の言語のデバイスでは英語で表示されます）。 | ○ | 同じ。「別の言語」が挙げた言語の外を指すと書かれていないのは元も同じ |
| `whatsnew.txt` の 2 行目 | de-DE | ・アプリだけ端末と違う言語で使いたいときは、「設定」アプリ ›「アプリ」›「Tegaki」›「言語」で選んでください（iOS・iPadOS 17 では「設定」›「Tegaki」›「優先する言語」）。項目が無いときは、「設定」›「一般」›「言語と地域」で使いたい言語を追加すると出ます（追加するときに、端末の表示をどちらの言語にするか聞かれたら、今の言語のままを選んでください）。 | • Um nur für diese App eine andere Sprache zu verwenden, wählen Sie sie in der App „Einstellungen“ > „Apps“ > „Tegaki“ > „Sprache“ (bei iOS und iPadOS 17: „Einstellungen“ > „Tegaki“ > „Bevorzugte Sprache“). Fehlt der Eintrag, erscheint er, nachdem Sie unter „Einstellungen“ > „Allgemein“ > „Sprache & Region“ die gewünschte Sprache hinzugefügt haben (wenn Sie dabei gefragt werden, welche Sprache das Gerät anzeigen soll, behalten Sie die aktuelle Sprache). | • このアプリだけ別の言語を使うには、「設定」アプリ >「アプリ」>「Tegaki」>「言語」で選びます（iOS および iPadOS 17 では「設定」>「Tegaki」>「優先する言語」）。項目がない場合は、「設定」>「一般」>「言語と地域」で希望の言語を追加すると現れます（その際に、デバイスをどの言語で表示するか尋ねられたら、現在の言語のままにしてください）。 | ○ | 道も手順も同じ。「iOS und iPadOS 17」のかかり方は元の「iOS・iPadOS 17」も同じ |
| `whatsnew.txt` の 3 行目 | de-DE | ・世界の国と地域の祝日を表示できるようになりました。アプリの設定 › 祝日 ›「表示する祝日」で、国（アメリカの州などの地域も）や「なし」を選べます。州・地域のある国は、州・地域を選ぶとその地域の祝日が加わります。日本の祝日はこれまでどおりです。これまでお使いの方は、日本の祝日のままです。 | • Die App kann jetzt die Feiertage von Ländern und Regionen weltweit anzeigen. Gehen Sie in der App zu Einstellungen > Feiertage > „Angezeigte Feiertage“, um ein Land (auch eine Region, etwa einen US-Bundesstaat) oder „Keine“ zu wählen. In Ländern mit Bundesländern, Bundesstaaten oder Regionen kommen deren Feiertage dazu, wenn Sie eines davon wählen. Japanische Feiertage funktionieren wie bisher. Wenn Sie die App schon genutzt haben, zeigt sie weiter japanische Feiertage an. | • アプリは世界の国と地域の祝日を表示できるようになりました。アプリ内で 設定 > 祝日 >「表示する祝日」へ進み、国（米国の州のような地域も）または「なし」を選んでください。連邦州、州、または地域がある国では、そのうちの一つを選ぶと、それらの祝日が加わります。日本の祝日はこれまでどおり機能します。すでにアプリを使っていた場合は、引き続き日本の祝日を表示します。 | △ | × は無い。「それらの祝日」（deren）は選んだ 1 つとも全部とも読めるが、wenn Sie eines davon wählen が続くので選んだものと読める。「日本の祝日はこれまでどおりです」が「機能します」で少し不自然。「in der App zu Einstellungen」は前の行の「in der App „Einstellungen“」（iOS の設定）と紛らわしいので下の表のとおり直した |
| `whatsnew.txt` の 4 行目 | de-DE | ・週の始まりを月曜・日曜から選べるようになりました（設定 › 週の始まり）。これまでお使いの方は月曜始まりのままです。新しく使い始める方は端末の地域に合わせます。週のページの手書きは月曜始まりと日曜始まりで別々に保存します。切り替えると、もう一方の手書きは元に戻すまで見えませんが、消えません。月のページの手書きは日付についていきます。日曜始まりで書いた週の手書きは、古い版の端末では見えません（消えてはいません）。 | • Wochen können jetzt am Montag oder am Sonntag beginnen (Einstellungen > Erster Tag der Woche). Wenn Sie die App schon genutzt haben, bleibt es beim Montag. Wenn Sie neu sind, folgt die App der Region Ihres Geräts. Handschrift auf Wochenseiten wird für Wochen mit Montagsbeginn und Wochen mit Sonntagsbeginn getrennt gesichert. Beim Wechsel bleibt die Handschrift der anderen Einstellung ausgeblendet, bis Sie zurückwechseln, sie wird aber nicht gelöscht. Handschrift auf Monatsseiten folgt ihrem Datum. Wochenhandschrift mit Sonntagsbeginn ist auf Geräten mit einer älteren Version der App nicht zu sehen (sie ist nicht gelöscht). | • 週は月曜日または日曜日に始められるようになりました（設定 > 週の最初の日）。すでにアプリを使っていた場合は、月曜日のままです。新しく使う場合は、アプリはデバイスの地域に従います。週ページの手書きは、月曜始まりの週と日曜始まりの週で別々に保存されます。切り替えると、もう一方の設定の手書きは、戻すまで隠れたままになりますが、削除はされません。月ページの手書きは、その日付に従います。日曜始まりの週の手書きは、古いバージョンのアプリのデバイスでは見えません（削除されてはいません）。 | △ | × は無い。消えないこと・戻すまで見えないこと・古い版の注は全部ある。Wenn Sie neu sind は舌足らず、Wochenhandschrift は辞書に無い造語、folgt ihrem Datum は元の「日付についていく」より短いが、どれも意味は違わない。gesichert は保存の語で、アプリの `sync.header.saved` と同じ。設定の括弧はアプリ内の設定と書かれておらず、iOS の「言語と地域」にも同じ名前の項目があるので下の表のとおり直した |
| `whatsnew.txt` の 5 行目 | de-DE | ・祝日・言語・週の始まりの設定は端末ごとです。祝日と言語を変えても、手書きは同じ位置に残ります。 | • Die Einstellungen für Feiertage, Sprache und ersten Tag der Woche gelten pro Gerät. Wenn Sie Feiertage oder Sprache ändern, bleibt Ihre Handschrift an derselben Stelle. | • 祝日、言語、週の最初の日の設定はデバイスごとに適用されます。祝日や言語を変更しても、手書きは同じ場所にとどまります。 | ○ | 同じ。und ersten Tag に冠詞が無いのは言い回し |
| `whatsnew.txt` の最後の 1 文 | de-DE | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | Die Übersetzungen wurden mit KI erstellt und noch nicht von Muttersprachlern geprüft. Bitte teilen Sie uns Fehler mit. | 翻訳は AI で作成され、まだネイティブスピーカーの確認を受けていません。誤りがあればお知らせください。 | ○ | 同じ |

### R4 の後に直した字（2026-11-05）

| 場所 | 言語 | 前の字 | 今の字 | 逆翻訳（判定した Claude が元を見て書いた） | 判定 | 直した理由 |
| --- | --- | --- | --- | --- | --- | --- |
| `toast.weekStart.otherForm.one` | fr | %2$@ page de semaine avec début %1$@, non supprimée. Pour la voir : Réglages > Premier jour de la semaine. | %2$@ page de semaine (1er jour : %1$@), non supprimée. Pour la voir : Réglages > Premier jour de la semaine. | 週のページが %2$@ ページ（最初の日: %1$@）、削除されていません。見るには：設定 > 週の最初の日。 | △ | 「何の始まりか書かれておらず不自然」の注。「1er jour」で何の始まりかが分かり、続きの設定の名前（Premier jour de la semaine）と同じ語になる。「もう一方の」が無く、「切り替えると見えます」が「見るには: 設定 > 週の最初の日」なのは de・it・pt-BR と同じ。その前の字は `a l’autre premier jour (%1$@)` で、311 pt の 4 行を直すため e1073ae で `avec début` にした |
| `toast.weekStart.otherForm.other` | fr | %2$@ pages de semaine avec début %1$@, non supprimées. Pour les voir : Réglages > Premier jour de la semaine. | %2$@ pages de semaine (1er jour : %1$@), non supprimées. Pour les voir : Réglages > Premier jour de la semaine. | 週のページが %2$@ ページ（最初の日: %1$@）、削除されていません。見るには：設定 > 週の最初の日。 | △ | 同じ |
| `whatsnew.txt` の 3 行目 | de-DE | Gehen Sie in der App zu Einstellungen > Feiertage | Gehen Sie in Tegaki zu Einstellungen > Feiertage | Tegaki で 設定 > 祝日 > へ進み | △ | 前の行の「in der App „Einstellungen“」（iOS の設定アプリ）と語がほぼ同じで、アプリ内の設定を iOS の設定と読み違えやすい。アプリの名前で分ける。1 字短くなる |
| `whatsnew.txt` の 4 行目 | de-DE | (Einstellungen > Erster Tag der Woche) | (in Tegaki: Einstellungen > Erster Tag der Woche) | （Tegaki で: 設定 > 週の最初の日） | △ | iOS の「言語と地域」にも同じ名前の項目がある（GLOSSARY の 2）。こちらはアプリ内の設定と読めるようにする。11 字増える |

この 4 か所は下の R5 で元を見ない逆翻訳を通しました（全部 △）。de-DE の `whatsnew.txt` は 2,169 字（上限 4,000 字）で、L-9 は ok です。× に当たる物（意味が違う、抜け）は無かったので、ほかの字は変えていません（`funktionieren`・`Wenn Sie neu sind`・`Wochenhandschrift`・`und ersten Tag` は言い回しのまま残しました。母語の人に見てもらうときの候補です）。

**fr の案を変えた理由**: 案は `%2$@ page de semaine débutant le %1$@`。%1$@ に入る字を見ると、呼ぶ所は `WeekStartNotice.text` の `WeekStartChoice.name(form)` で、中身は `L.text("settings.weekStart.monday")`・`.sunday`。fr は設定の行の字の **Lundi・Dimanche（大文字）** です。`L.plural` と `KitStrings.fill` は字を変えず、Kit の字（`KitStrings.generated.swift`）に fr の曜日の全名はありません。案のままだと「débutant le Dimanche」になり、文の中で曜日を大文字で書くのは fr の誤りです。小文字にするには設定の行の字か呼ぶ所のコードを変えることになるので、訳だけで済む形にしました。括弧の中に設定の値を置く形は、元の「週の始まり（%1$@）」と同じ形で、キーの `comment` の「文の中の括弧にも入る」にも合います。「débutant le dimanche」にしたければ、呼ぶ所のコードを fr だけ変える必要があります。

**幅**（`m7b-impl/FIX/measure/lines`、Mac Catalyst の字、15 pt）: 今の fr の字は、日曜と月曜、1・2・9・10・99 ページで、311 pt と 338 pt とも 3 行です。311 pt の最後の行は全部 192 pt（前の `avec début` は日曜・10 ページ以上で 276 pt）。338 pt の最後の行は 133 pt（99 ページ・日曜だけ 192 pt）。本当の判定は CI のシミュレータです。

### R4 の後の字と見本の語の、元を見ない逆翻訳（R5、2026-11-05）

R4 の後に直した字と FIX3 の見本の語を、別の Claude が日本語の元と前の逆翻訳を見ずに訳し戻しました（入力は 10 件。`m7b-impl/R5/input.json`・`back.json`）。**× は 0、△ 10** で、1 の表の合計は変わりません。読み合わせの前に、it の `toast.weekStart.otherForm.*` を fr と同じ括弧の形に直しました（`con inizio Domenica` は文の中の大文字が誤りになるため。字は 1 字短くなり、CI の `testWeekStartToastsFitThreeLines` で見ます）。ほかの字は変えていません。

| 場所 | 言語 | 逆翻訳（元を見ない） | 判定 | 言われたこと、変えなかった理由 |
| --- | --- | --- | --- | --- |
| `toast.weekStart.otherForm.one` | fr | 週ページ %2$@ ページ（1日目：%1$@）、削除はされていません。それを見るには：設定 > 週の最初の日。 | △ | 「隠れている」が無く、「削除されていない」だけなので、削除に失敗した知らせと読まれるおそれがある、と言われた。`non supprimée` の字は元の「消えていません」に当たるので変えない |
| `toast.weekStart.otherForm.other` | fr | 週ページ %2$@ ページ（1日目：%1$@）、削除はされていません。それらを見るには：設定 > 週の最初の日。 | △ | 同じ |
| `toast.weekStart.otherForm.one` | it | 週ページ %2$@ ページ（始まり：%1$@）、削除はされていません。それを見るには：設定 > 週の最初の日。 | △ | fr と同じ。「(inizio: …)」は週の始まりと読めた |
| `toast.weekStart.otherForm.other` | it | 週ページ %2$@ ページ（始まり：%1$@）、削除はされていません。それらを見るには：設定 > 週の最初の日。 | △ | 同じ |
| `demo.event.camping` | es | テント | △ | 物の名前で予定らしくない。スペインでは `tienda` の方がふつう。`Camping` は 44.4 pt で上限 42 pt を超えるので変えない（見本の語で、写真にだけ出る） |
| `demo.event.camping` | pt-BR | テント | △ | ブラジルでは `barraca` の方がふつう。`Camping`・`Acampar` は上限を超える。`Barraca` は 40.7 pt で、写真の 2 日の帯に切れないかが写真でしか分からない（7 の表）。見本の語なので変えない |
| `demo.event.deadline` | es | 期限 | △ | 通じる |
| `demo.event.deadline` | it | 期限（略語） | △ | 略語は通じるが、日付なしでは切れた字にも見える。入る語が無いので変えない |
| `whatsnew.txt` の 3 行目 | de-DE | • アプリで、世界の国や地域の祝日を表示できるようになりました。Tegaki で 設定 > 祝日 > 「表示する祝日」 へ進み、国（米国の州のような地域も可）または「なし」を選んでください。連邦州、州、または地域がある国では、そのうちの一つを選ぶと、その祝日が加わります。日本の祝日はこれまでどおり機能します。すでにアプリをお使いの場合は、引き続き日本の祝日が表示されます。 | △ | 意味は同じ。「Tegaki で 設定 > 祝日」と読めた。`funktionieren` と語の並びの硬さを言われた（R4 と同じ） |
| `whatsnew.txt` の 4 行目 | de-DE | • 週の始まりを月曜または日曜にできるようになりました（Tegaki で：設定 > 週の最初の日）。すでにアプリをお使いの場合は、月曜のままです。初めてお使いの場合は、アプリはデバイスの地域に従います。週ページの手書きは、月曜始まりの週と日曜始まりの週で別々に保存されます。切り替えると、もう一方の設定の手書きは、元に戻すまで非表示のままですが、削除はされません。月ページの手書きはその日付に従います。日曜始まりの週の手書きは、古いバージョンのアプリのデバイスでは見えません（削除はされていません）。 | △ | 意味は同じ。「Tegaki で：設定 > 週の最初の日」と読めた。`gesichert`・`Wochenhandschrift`・`Wenn Sie neu sind` と長さを言われた（母語の人に見てもらうときの候補） |

## 11. 1.3 の SUPPORT（既知の制限の「マスをまたぐ手書き」、2026-11-13）

元は `docs/SUPPORT.md` の既知の制限の表の「マスをまたぐ手書き」の行です。1.3 で、週と日のページの横つなぎ・古い版での見え方・設定のオフの 7 文を、前からある 2 文の後ろに足しました（[M7C_CONTRACT.md](../M7C_CONTRACT.md) §8.7 の 1 つ目）。英語は `docs/SUPPORT.en.md` の同じ行（Handwriting across cells）です。自由メモの 2 段落（§8.7 の 2 つ目）は、週のメモが 1.3 に入らないので変えていません。

逆翻訳は、英語の行（表の題「Known limitations」と行の題、行の全文）だけを別の Claude に渡し、日本語の元を見ずに訳し戻したものです。行の全文を 1 つの段落として渡したので、前からある 2 文も入っています。判定は、その結果と日本語の元を、英語を書いた Claude とは別の Claude が照らしたものです。母語の人の確認ではありません。逆翻訳の全文は `docs/i18n/back/legal-en.md` の同じ行にあります。

**足した 7 文: ○ 4・△ 3・× 0。** 前からある 2 文は 1.2 と同じ字で、今回も ○ でした。題の「既知の制限 > セルをまたぐ手書き」も ○ です（cell が「セル」に戻っただけで、同じもの）。抜けた事実も、元に無い事実もありませんでした（線は真ん中があるページに 1 本で保存、古い版ではそのページにだけ出て消えていない、古い版で消すと新しい版でも消える、両方を最新に、設定でオフにできる、オフの端末では片方のページにだけ出る、月と年は今までどおり）。

| 文 | 元の日本語 | 渡した英語 | 逆翻訳（元を見ない） | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| 前からの 1 文目 | 手書きは日付のマスごとに保存されます。 | Handwriting is saved for each date cell. | 手書きは日付のセルごとに保存されます。 | ○ | 1.2 と同じ字（変えていない）。cell が「マス」でなく「セル」に戻ったが、同じもの（GLOSSARY でも「前後の月の日のマス」は cells） |
| 前からの 2 文目 | 終日の予定が増えてマスの高さが変わると、マスの境界をまたいで書いた線がわずかにずれて見えることがあります。 | When the height of the cells changes because more all-day events are added, strokes written across cell borders may look slightly out of place. | 終日の予定が増えてセルの高さが変わると、セルの境目をまたいで書いた線が少しずれて見えることがあります。 | ○ | 1.2 と同じ字（変えていない）。「境界」が「境目」、「わずかに」が「少し」で、同じ意味 |
| 足した 1 文目 | 1.3 から、週と日のページで、前後のページが横につながり、境目をまたいで書けます（月と年のページは今までどおり 1 ページずつです）。 | From version 1.3, week and day pages are joined side by side with the pages before and after them, and you can write across the borders between them (month and year pages are still shown one page at a time, as before). | バージョン 1.3 からは、週と日のページが前後のページと横につながり、ページの境目をまたいで書けるようになりました（月と年のページは、これまでどおり 1 ページずつの表示です）。 | ○ | 「1.3 から」に version を足した（1.3 が版の番号だと分かるように）。「書けます」が「書けるようになりました」に戻ったのは From version 1.3 の読みで、中身は同じ。括弧の中の「今までどおり 1 ページずつ」も同じ |
| 足した 2 文目 | ページをまたいで書いた線は、線の真ん中があるページに 1 本で保存されます。 | A stroke written across pages is saved as one stroke on the page where the middle of the stroke is. | ページをまたいで書いた線は、線の真ん中があるページに 1 本の線として保存されます。 | ○ | 「1 本で」が「1 本の線として」。どちらも 2 つのページに分けずに 1 本で保存する意味 |
| 足した 3 文目 | 1.3 より前の版の端末では、その線は保存されたページにだけ出ます（消えてはいません）。 | On a device still on a version before 1.3, that stroke appears only on the page where it is saved (it has not been deleted). | 1.3 より前のバージョンのままの端末では、その線は保存されたページにだけ表示されます（消えたわけではありません）。 | △ | 「のまま」（still）は元に無い。1.3 より前の版の端末は、まだ 1.3 にしていない端末のことなので、意味は同じ。「消えてはいません」が「消えたわけではありません」で、同じ |
| 足した 4 文目 | その端末でその線を消すと、新しい版でも消えます。 | If you erase that stroke on that device, it is erased on the new version too. | その端末でその線を消すと、新しいバージョンでも消えます。 | ○ | 同じ |
| 足した 5 文目 | iPad と iPhone の両方を最新の版にしてお使いください。 | Please update both your iPad and your iPhone to the latest version. | iPad と iPhone の両方を最新のバージョンにしてください。 | △ | 「してお使いください」が「にしてください」（update の 1 語）。頼んでいること（iPad と iPhone の両方を最新の版にする）は同じ |
| 足した 6 文目 | 設定 › ページ で横につなげるのをオフにすると、今までどおり 1 ページずつになります。 | If you turn off the side-by-side joining in Settings > Pages, pages are shown one at a time, as before. | 設定 > ページ で横につなげる設定をオフにすると、これまでどおり 1 ページずつの表示になります。 | △ | 逆翻訳は ○（「設定 > ページ」）。照合のあとで the App's を足した（下の「照合の後に直した字」）。日本語の元は、かぎかっこの無い「設定 ›」でアプリの中の設定を表す書き分けなので、意味は同じ |
| 足した 7 文目 | オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | On a device where it is turned off, a stroke written across pages appears on only one of the pages (it has not been deleted). | オフにしている端末では、ページをまたいで書いた線はどちらか一方のページにだけ表示されます（消えたわけではありません）。 | ○ | 「オフにした」が「オフにしている」、「片方の」が「どちらか一方の」で、同じ意味。「消えてはいません」も同じ（契約の N-3 の最後の文） |

### 照合の後に直した字（2026-11-13）

| 場所 | 前の字 | 今の字 | 逆翻訳（判定した Claude が元を見て書いた） | 直した理由 |
| --- | --- | --- | --- | --- |
| 足した 6 文目 | If you turn off the side-by-side joining in Settings > Pages, pages are shown one at a time, as before. | If you turn off the side-by-side joining in the App's Settings > Pages, pages are shown one at a time, as before. | アプリの 設定 > ページ で横につなげる設定をオフにすると、これまでどおり 1 ページずつの表示になります。 | 英語の「Settings > Pages」だけでは、iOS の設定アプリ（そこにある Apple の Pages アプリの項目）と読み違えやすい。日本語の元はかぎかっこの有無でアプリの中の設定と iOS の設定を書き分けているが、英語の文書はその書き分けをしていないので、同じ文書の祝日の FAQ（the App's Settings > Holidays）と同じ形にした。1.2 の R4 で de-DE の新機能の文を in Tegaki にしたのと同じ理由 |

この直し（the App's の 2 語）は、あとで元を見ない逆翻訳を通しました（すぐ下の「元を見ない逆翻訳（2 回目）」。○）。ほかの字は変えていません（△ の 2 文は言い回しの差で、意味は同じなのでそのまま）。

### 元を見ない逆翻訳（2 回目、2026-11-13）

the App's を足した 6 文目だけを、12 の「照合の後に直した 19 件」と同じ表に入れて、R にもう 1 回渡しました。サポートの字で R が読んだのは英語のこの 1 文だけで、日本語の元・1 回目の逆翻訳・行のほかの文は入っていません。判定は、英語を直した Claude とも R とも別の Claude が、逆翻訳と日本語の元を照らしたものです（12 と同じ ○ と × の 2 つで、言い回しの差は理由に書きました）。**○ でした（× 0）。** 英語の字は変えていません。`docs/i18n/back/legal-en.md` の同じ行の 6 文目は、この 2 回目の逆翻訳に替えました（1 回目の逆翻訳は上の表にあります）。

| 文 | 元の日本語 | 渡した英語 | 逆翻訳（元を見ない、2 回目） | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| 足した 6 文目 | 設定 › ページ で横につなげるのをオフにすると、今までどおり 1 ページずつになります。 | If you turn off the side-by-side joining in the App's Settings > Pages, pages are shown one at a time, as before. | アプリの［設定］＞［ページ］で「横につなぐ」機能をオフにすると、以前と同じようにページが1ページずつ表示されます。 | ○ | 「the App's」は「アプリの」と読まれ、iOS の設定アプリでなく、アプリの中の設定だと伝わった（直した理由のとおり）。日本語の元はかぎかっこの無い「設定 ›」でアプリの中の設定を表すので、指す所は同じ。「横につなげるのを」が「「横につなぐ」機能を」。R はかぎかっこを足したが、メモに「画面の項目名なのか説明なのか分からない」と書いた（日本語の元も英語も、スイッチの名前は引用していない。11 の「決まっていない語」）。「今までどおり」が「以前と同じように」。R は as before を「オンにする前と同じ」とも取れると書いたが、日本語の元の「今までどおり」も同じ幅で、どちらも 1 ページずつの表示のこと |

### 決まっていない語

- **「Pages」**: `settings.page.header`（N-1「ページ」）の英語の値に合わせた仮の語です。X の 1.3 の訳がまだ無いので、照らせていません。X の訳が入ったら、1.2 の 5 の「画面の名前」と同じく、`SUPPORT.en.md` の字を `tools/l10n/translations/en.json` の値と機械で照らし、違えば 1 語を直します。
- **スイッチの名前**（N-2「前後のページを横につなげる」）は、日本語の元と同じく引用していません（英語は the side-by-side joining）。
- **最後の文**は契約の N-3 の最後の文と同じ日本語です。X が N-3（`settings.page.span.footer`）を訳したら、英語の言い回しをそろえるかをリードが決めます（意味は今のままで同じ）。

### lint

`lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は、直した後の字で 3 つとも終了 0 です（`baseline.py` は 9cbc3c9 の 516 字のまま。L-12 の字の幅の目安の警告 58 件は、この枝で変えていない `tools/l10n/source` の訳のもので、前からある）。

## 12. 1.3 のアプリの文字列（§8.1 の N-1〜N-8、2026-11-13）

元は [M7C_CONTRACT.md](../M7C_CONTRACT.md) §8.1 の固定した日本語の 8 キーです（`tools/l10n/source/app-U.json`。日本語は 1 字も変えていません）。訳は X が書き（7c49b02）、R には key・言語・訳の 72 行の表（日本語の元と comment は入っていない）だけを渡して、元を見ずに訳し戻してもらいました。判定は、訳を書いた Claude とも R とも別の Claude が、その逆翻訳と固定の日本語を 1 件ずつ照らしたものです。**母語の人の確認ではありません。** 逆翻訳の全文は `docs/i18n/back/<言語>.json` の同じキーにあります。

判定（1.3 は 2 つ）: **○** 同じ意味（抜けた事実も、元に無い事実も無い）／ **×** 意味の違い（直す）。1.2 の △（言い回しの差）にあたるものは ○ にして、理由の列に言い回しの差を書きました。

### 結果

| 言語 | ○（1 回目） | ×（1 回目） | 直した後の × |
| --- | --- | --- | --- |
| en | 8 | 0 | 0 |
| zh-Hans | 8 | 0 | 0 |
| zh-Hant | 8 | 0 | 0 |
| ko | 8 | 0 | 0 |
| fr | 4 | 4 | 0 |
| de | 4 | 4 | 0 |
| es | 3 | 5 | 0 |
| it | 8 | 0 | 0 |
| pt-BR | 3 | 5 | 0 |
| 合計（8 キー × 9 言語） | 54 | 18 | 0 |

- **× の 18 件は、全部「境目をまたいで書ける」と「ページをまたいで書いた線」の 1 つの考えでした。** fr・de・es・pt-BR の案内の札（N-4〜N-7）で、境目の「上に重ねて書く」とも読める言い方（par-dessus・über … schreiben・por encima de・por cima da）が、逆翻訳で「つなぎ目の上から書く」になり、またいで書けることが伝わっていませんでした（de の über den Übergang schreiben は「境目について書く」とも読めます）。es・pt-BR の脚注（N-3）は、同じ言い方と、「2 ページの間に」とも読める entre dos páginas・entre duas páginas でした。
- 直した訳は下の表のとおりです（19 件。× の 18 件と、それにそろえた fr の N-3）。日本語の元・comment・jaSha1 は変えていません。
- **直した 19 件は、今の字だけを R にもう 1 回渡し、元を見ずに訳し戻してもらいました（この節の最後の「元を見ない逆翻訳（2 回目）」）。○ 19・× 0 で、訳は変えていません。** 下の表の「逆翻訳（直した後、判定した Claude が元を見て書いた）」の列は、その前に判定した Claude が書いたものです（1.2 の 10 の FIX と同じ）。
- 店の文（§8.3 の新機能の文）とサポートの英語は、別の役の枝の物で、この節では見ていません。

### × と直した訳

| キー | 言語 | 元の日本語 | 逆翻訳（1 回目、元を見ない） | 判定 | 意味の違い | 前の訳 | 直した訳 | 逆翻訳（直した後、判定した Claude が元を見て書いた） | 判定（直した後） |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `settings.page.span.footer`（N-3） | fr | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | 週と日のページでは、前のページと次のページが横に並んでつながり、つなぎ目の上にまたがって書くことができます。月と年のページは、次のバージョンから一つずつ順に対応します。このオプションがオフの場合は、以前と同じようにページが1ページずつ表示されます。これがオフになっている端末では、2ページにまたがって書いた線はそのうち一方にしか表示されません（削除されてはいません）。 | ○ | × ではないが、N-4〜N-7 の直しにそろえて par-dessus la jonction を à cheval sur la jonction に（同じ言語の中で境目の言い方を 1 つに） | Sur les pages de la semaine et du jour, les pages précédente et suivante sont reliées côte à côte, et vous pouvez écrire par-dessus la jonction. Les pages du mois et de l’année seront prises en charge l’une après l’autre à partir de la prochaine version. Si cette option est désactivée, les pages s’affichent une par une, comme avant. Sur un appareil où elle est désactivée, les traits écrits à cheval sur deux pages n’apparaissent que sur l’une d’elles (ils ne sont pas supprimés). | Sur les pages de la semaine et du jour, les pages précédente et suivante sont reliées côte à côte, et vous pouvez écrire à cheval sur la jonction. Les pages du mois et de l’année seront prises en charge l’une après l’autre à partir de la prochaine version. Si cette option est désactivée, les pages s’affichent une par une, comme avant. Sur un appareil où elle est désactivée, les traits écrits à cheval sur deux pages n’apparaissent que sur l’une d’elles (ils ne sont pas supprimés). | 週と日のページでは、前のページと次のページが横に並んでつながり、つなぎ目にまたがって書くことができます。月と年のページは、次のバージョンから一つずつ順に対応します。このオプションがオフの場合は、以前と同じようにページが 1 ページずつ表示されます。オフになっている端末では、2 ページにまたがって書いた線はそのうち一方にしか表示されません（削除されてはいません）。 | ○ |
| `settings.page.span.footer`（N-3） | es | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | 週と日のページでは、前のページと次のページが横方向につながり、つなぎ目の上から書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がっていきます。オフの場合は、これまでどおりページが1ページずつ表示されます。オフになっている端末では、2ページの間（にまたがって）書いた線は、どちらか一方にしか表示されません（削除はされません）。 | × | 「境目をまたいで書けます」が「つなぎ目の上から書くことができます」（por encima de la unión は、つなぎ目の上に重ねて書くとも読め、またぐことが伝わらない）。「ページをまたいで書いた線」が「2ページの間（にまたがって）書いた線」で、R が括弧で迷いを書いた（entre dos páginas は「2 ページの間に」とも読める）。直し: por encima de la unión を cruzando la unión に。entre dos páginas を de una página a otra（ページからページへ）に、una de ellas を una de las dos（2 つのうち 1 つ）に | En las páginas de la semana y del día, las páginas anterior y siguiente se unen en horizontal y puede escribir por encima de la unión. La función llegará a las páginas del mes y del año, una tras otra, a partir de la próxima versión. Si está desactivado, las páginas se muestran de una en una, como hasta ahora. En un dispositivo donde esté desactivado, los trazos escritos entre dos páginas solo aparecen en una de ellas (no se eliminan). | En las páginas de la semana y del día, las páginas anterior y siguiente se unen en horizontal y puede escribir cruzando la unión. La función llegará a las páginas del mes y del año, una tras otra, a partir de la próxima versión. Si está desactivado, las páginas se muestran de una en una, como hasta ahora. En un dispositivo donde esté desactivado, los trazos escritos de una página a otra solo aparecen en una de las dos (no se eliminan). | 週と日のページでは、前のページと次のページが横方向につながり、つなぎ目を横切って書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がります。オフの場合は、これまでどおりページが 1 ページずつ表示されます。オフになっている端末では、ページからページへ書いた線は、2 ページのうち一方にしか表示されません（削除はされません）。 | ○ |
| `settings.page.span.footer`（N-3） | pt-BR | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | 週と日のページでは、前のページと次のページが横につながった状態になり、つなぎ目の上から書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がります。オフのときは、以前と同じようにページが1ページずつ表示されます。この設定をオフにしている端末では、2ページの間（にまたがって）書いた線は、そのうち一方にしか表示されません（消されてはいません）。 | × | 「境目をまたいで書けます」が「つなぎ目の上から書くことができます」（por cima da emenda は、つなぎ目の上に重ねて書くとも読め、またぐことが伝わらない）。「ページをまたいで書いた線」が「2ページの間（にまたがって）書いた線」で、R が括弧で迷いを書いた（entre duas páginas は「2 ページの間に」とも読める）。直し: por cima da emenda を atravessando a emenda に。entre duas páginas を de uma página para a outra（ページからページへ）に、uma delas を uma das duas に | Nas páginas da semana e do dia, as páginas anterior e seguinte ficam unidas na horizontal, e você pode escrever por cima da emenda. O recurso chegará às páginas do mês e do ano, uma depois da outra, a partir da próxima versão. Quando desativado, as páginas aparecem uma por vez, como antes. Em um dispositivo com o ajuste desativado, os traços escritos entre duas páginas aparecem só em uma delas (não são apagados). | Nas páginas da semana e do dia, as páginas anterior e seguinte ficam unidas na horizontal, e você pode escrever atravessando a emenda. O recurso chegará às páginas do mês e do ano, uma depois da outra, a partir da próxima versão. Quando desativado, as páginas aparecem uma por vez, como antes. Em um dispositivo com o ajuste desativado, os traços escritos de uma página para a outra aparecem só em uma das duas (não são apagados). | 週と日のページでは、前のページと次のページが横につながった状態になり、つなぎ目を横切って書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がります。オフのときは、以前と同じようにページが 1 ページずつ表示されます。この設定をオフにしている端末では、ページからページへ書いた線は、2 ページのうち一方にしか表示されません（消されてはいません）。 | ○ |
| `span.guide.week.oneFinger`（N-4） | fr | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が、これからは横に並んでつながります。指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ。直し: 境目の言い方を à cheval sur la jonction（つなぎ目にまたがって）に。N-3 が線に使う à cheval sur deux pages と同じ語 | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser le doigt sur le côté pour voir la semaine voisine. Vous pouvez écrire directement par-dessus la jonction. | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser le doigt sur le côté pour voir la semaine voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前の週と次の週が、これからは横に並んでつながります。指を横にすべらせると、隣の週が見られます。つなぎ目にまたがって、そのまま書くことができます。 | ○ |
| `span.guide.week.oneFinger`（N-4） | de | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が横につながるようになりました。指で横になぞると、隣の週が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き。直し: N-3 と同じ hinweg を足した（über den Übergang hinweg）。iPhone の縦（315 pt）で 4 行に入れるため、語の並びを「境目を越えて、そのまま書ける」の順に | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um die Woche daneben zu sehen. Sie können direkt über den Übergang schreiben. | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um die Woche daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の週と次の週が横につながるようになりました。指で横にすべらせると、隣の週が見られます。境目を越えて、そのまま書くことができます。 | ○ |
| `span.guide.week.oneFinger`（N-4） | es | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週は、もう横方向につながっています。指を横方向にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ。直し: por encima de を cruzando（横切って）に | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice el dedo en horizontal para ver la semana contigua. Puede escribir directamente por encima de la unión. | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice el dedo en horizontal para ver la semana contigua. Puede escribir directamente cruzando la unión. | 前の週と次の週は、もう横方向につながっています。指を横方向にすべらせると、隣の週が見られます。つなぎ目を横切って、そのまま書くことができます。 | ○ |
| `span.guide.week.oneFinger`（N-4） | pt-BR | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が、今は横につながっています。指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ。直し: por cima da を atravessando（横切って）に | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize o dedo na horizontal para ver a semana ao lado. Você pode escrever direto por cima da emenda. | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize o dedo na horizontal para ver a semana ao lado. Você pode escrever direto atravessando a emenda. | 前の週と次の週が、今は横につながっています。指を横にすべらせると、隣の週が見られます。つなぎ目を横切って、そのまま書けます。 | ○ |
| `span.guide.week.twoFingers`（N-5） | fr | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が、これからは横に並んでつながります。2本の指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ。直し: 境目の言い方を à cheval sur la jonction（つなぎ目にまたがって）に。N-3 が線に使う à cheval sur deux pages と同じ語 | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser deux doigts sur le côté pour voir la semaine voisine. Vous pouvez écrire directement par-dessus la jonction. | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser deux doigts sur le côté pour voir la semaine voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前の週と次の週が、これからは横に並んでつながります。2 本の指を横にすべらせると、隣の週が見られます。つなぎ目にまたがって、そのまま書くことができます。 | ○ |
| `span.guide.week.twoFingers`（N-5） | de | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が横につながるようになりました。2本の指で横になぞると、隣の週が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き。直し: N-3 と同じ hinweg を足した（über den Übergang hinweg）。iPhone の縦（315 pt）で 4 行に入れるため、語の並びを「境目を越えて、そのまま書ける」の順に | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um die Woche daneben zu sehen. Sie können direkt über den Übergang schreiben. | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um die Woche daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の週と次の週が横につながるようになりました。2 本の指で横にすべらせると、隣の週が見られます。境目を越えて、そのまま書くことができます。 | ○ |
| `span.guide.week.twoFingers`（N-5） | es | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週は、もう横方向につながっています。2本の指を横方向にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ。直し: por encima de を cruzando（横切って）に | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice dos dedos en horizontal para ver la semana contigua. Puede escribir directamente por encima de la unión. | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice dos dedos en horizontal para ver la semana contigua. Puede escribir directamente cruzando la unión. | 前の週と次の週は、もう横方向につながっています。2 本の指を横方向にすべらせると、隣の週が見られます。つなぎ目を横切って、そのまま書くことができます。 | ○ |
| `span.guide.week.twoFingers`（N-5） | pt-BR | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | 前の週と次の週が、今は横につながっています。2本の指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ。直し: por cima da を atravessando（横切って）に | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize dois dedos na horizontal para ver a semana ao lado. Você pode escrever direto por cima da emenda. | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize dois dedos na horizontal para ver a semana ao lado. Você pode escrever direto atravessando a emenda. | 前の週と次の週が、今は横につながっています。2 本の指を横にすべらせると、隣の週が見られます。つなぎ目を横切って、そのまま書けます。 | ○ |
| `span.guide.day.oneFinger`（N-6） | fr | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が、これからは横に並んでつながります。指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ。直し: 境目の言い方を à cheval sur la jonction（つなぎ目にまたがって）に。N-3 が線に使う à cheval sur deux pages と同じ語 | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser le doigt sur le côté pour voir le jour voisin. Vous pouvez écrire directement par-dessus la jonction. | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser le doigt sur le côté pour voir le jour voisin. Vous pouvez écrire directement à cheval sur la jonction. | 前の日と次の日が、これからは横に並んでつながります。指を横にすべらせると、隣の日が見られます。つなぎ目にまたがって、そのまま書くことができます。 | ○ |
| `span.guide.day.oneFinger`（N-6） | de | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が横につながるようになりました。指で横になぞると、隣の日が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き。直し: N-3 と同じ hinweg を足した（über den Übergang hinweg）。iPhone の縦（315 pt）で 4 行に入れるため、語の並びを「境目を越えて、そのまま書ける」の順に | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um den Tag daneben zu sehen. Sie können direkt über den Übergang schreiben. | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um den Tag daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の日と次の日が横につながるようになりました。指で横にすべらせると、隣の日が見られます。境目を越えて、そのまま書くことができます。 | ○ |
| `span.guide.day.oneFinger`（N-6） | es | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日は、もう横方向につながっています。指を横方向にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ。直し: por encima de を cruzando（横切って）に | Los días anterior y siguiente ya están unidos en horizontal. Deslice el dedo en horizontal para ver el día contiguo. Puede escribir directamente por encima de la unión. | Los días anterior y siguiente ya están unidos en horizontal. Deslice el dedo en horizontal para ver el día contiguo. Puede escribir directamente cruzando la unión. | 前の日と次の日は、もう横方向につながっています。指を横方向にすべらせると、隣の日が見られます。つなぎ目を横切って、そのまま書くことができます。 | ○ |
| `span.guide.day.oneFinger`（N-6） | pt-BR | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が、今は横につながっています。指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ。直し: por cima da を atravessando（横切って）に | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o dia ao lado. Você pode escrever direto por cima da emenda. | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o dia ao lado. Você pode escrever direto atravessando a emenda. | 前の日と次の日が、今は横につながっています。指を横にすべらせると、隣の日が見られます。つなぎ目を横切って、そのまま書けます。 | ○ |
| `span.guide.day.twoFingers`（N-7） | fr | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が、これからは横に並んでつながります。2本の指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ。直し: 境目の言い方を à cheval sur la jonction（つなぎ目にまたがって）に。N-3 が線に使う à cheval sur deux pages と同じ語 | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser deux doigts sur le côté pour voir le jour voisin. Vous pouvez écrire directement par-dessus la jonction. | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser deux doigts sur le côté pour voir le jour voisin. Vous pouvez écrire directement à cheval sur la jonction. | 前の日と次の日が、これからは横に並んでつながります。2 本の指を横にすべらせると、隣の日が見られます。つなぎ目にまたがって、そのまま書くことができます。 | ○ |
| `span.guide.day.twoFingers`（N-7） | de | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が横につながるようになりました。2本の指で横になぞると、隣の日が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き。直し: N-3 と同じ hinweg を足した（über den Übergang hinweg）。iPhone の縦（315 pt）で 4 行に入れるため、語の並びを「境目を越えて、そのまま書ける」の順に | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um den Tag daneben zu sehen. Sie können direkt über den Übergang schreiben. | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um den Tag daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の日と次の日が横につながるようになりました。2 本の指で横にすべらせると、隣の日が見られます。境目を越えて、そのまま書くことができます。 | ○ |
| `span.guide.day.twoFingers`（N-7） | es | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日は、もう横方向につながっています。2本の指を横方向にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ。直し: por encima de を cruzando（横切って）に | Los días anterior y siguiente ya están unidos en horizontal. Deslice dos dedos en horizontal para ver el día contiguo. Puede escribir directamente por encima de la unión. | Los días anterior y siguiente ya están unidos en horizontal. Deslice dos dedos en horizontal para ver el día contiguo. Puede escribir directamente cruzando la unión. | 前の日と次の日は、もう横方向につながっています。2 本の指を横方向にすべらせると、隣の日が見られます。つなぎ目を横切って、そのまま書くことができます。 | ○ |
| `span.guide.day.twoFingers`（N-7） | pt-BR | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | 前の日と次の日が、今は横につながっています。2本の指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ。直し: por cima da を atravessando（横切って）に | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o dia ao lado. Você pode escrever direto por cima da emenda. | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o dia ao lado. Você pode escrever direto atravessando a emenda. | 前の日と次の日が、今は横につながっています。2 本の指を横にすべらせると、隣の日が見られます。つなぎ目を横切って、そのまま書けます。 | ○ |

**直した後の × は 0 件です（72 件とも ○）。** 直した 19 件は、この節の最後の 2 回目の元を見ない逆翻訳でも ○ でした。

### 全部の表（72 件）

同じ逆翻訳で同じ判定の言語は 1 行にまとめました。「全部」は 9 言語です。直した訳は上の表にあり、ここでは 1 回目の逆翻訳と判定です。

| キー | 元の日本語 | 言語 | 逆翻訳（元を見ない） | 判定（1 回目） | 理由・言い回しの差 | 直した後 |
| --- | --- | --- | --- | --- | --- | --- |
| `settings.page.header`（N-1） | ページ | 全部 | ページ | ○ | 同じ | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | en | 隣り合うページを横につなげる | ○ | 「前後の」が「隣の（隣り合う・隣接する）」。ページの並びで隣り合うのは前後のページなので、指す物は同じ（日本語の N-4〜N-7 も同じ物を「となりの週」と書く。「前後の」は N-3 の訳に、前のページと次のページとして書いてある） | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | zh-Hans・zh-Hant | 前後のページを横につなげる | ○ | 同じ | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | ko | 前後のページを横につなぐ | ○ | 同じ | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | fr | 隣のページを横に並べてつなぐ | ○ | 「前後の」が「隣の（隣り合う・隣接する）」。ページの並びで隣り合うのは前後のページなので、指す物は同じ（日本語の N-4〜N-7 も同じ物を「となりの週」と書く。「前後の」は N-3 の訳に、前のページと次のページとして書いてある）。「並べて」は côte à côte（横に並べて）で、「横に」と同じ | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | de・pt-BR | 隣のページを横につなぐ | ○ | 「前後の」が「隣の（隣り合う・隣接する）」。ページの並びで隣り合うのは前後のページなので、指す物は同じ（日本語の N-4〜N-7 も同じ物を「となりの週」と書く。「前後の」は N-3 の訳に、前のページと次のページとして書いてある） | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | es | 隣接するページを横方向につなぐ | ○ | 「前後の」が「隣の（隣り合う・隣接する）」。ページの並びで隣り合うのは前後のページなので、指す物は同じ（日本語の N-4〜N-7 も同じ物を「となりの週」と書く。「前後の」は N-3 の訳に、前のページと次のページとして書いてある） | ○ |
| `settings.page.span`（N-2） | 前後のページを横につなげる | it | 隣のページを横方向につなげる | ○ | 「前後の」が「隣の（隣り合う・隣接する）」。ページの並びで隣り合うのは前後のページなので、指す物は同じ（日本語の N-4〜N-7 も同じ物を「となりの週」と書く。「前後の」は N-3 の訳に、前のページと次のページとして書いてある） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | en | 週と日のページでは、前後のページが横につながり、境目をまたいで書くことができます。月と年のページは、次のバージョンから順に対応します。これをオフにすると、これまでどおりページが1ページずつ表示されます。これをオフにしている端末では、ページをまたいで書いた線は片方のページにだけ表示されます（削除はされません）。 | ○ | 「月と年は」が「月と年のページは」（同じ物）。「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | zh-Hans | 週ページと日ページでは、前後のページが横につながり、境目をまたいで書くことができます。月ページと年ページは、次のバージョンから順次対応します。オフにすると、以前と同じように1ページずつ表示されます。この項目をオフにしている端末では、ページをまたいで書いた線はそのうち1ページにしか表示されません（削除されたわけではありません）。 | ○ | 「順に」が「順次」。「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | zh-Hant | 週ページと日ページでは、前後のページが横につながり、境目をまたいで書くことができます。月ページと年ページは、次のバージョンから順に対応します。オフにすると、以前と同じように1ページずつ表示されます。この項目をオフにしている端末では、ページをまたいで書いた線はそのうち1ページにしか表示されません（削除されたわけではありません）。 | ○ | 「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | ko | 週ページと日ページでは、前後のページが横につながって、境目を越えて書けます。月ページと年ページは、次のバージョンから順に対応する予定です。オフにすると、これまでどおり1ページずつ表示されます。この設定をオフにした端末では、ページを越えて書いた線が片方のページにしか表示されません（消えてはいません）。 | ○ | 「対応します」が「対応する予定です」（지원할 예정이에요）。次の版の話なので、韓国語のふつうの言い方で意味は同じ。「境目をまたいで」が「境目を越えて」 | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | fr | 週と日のページでは、前のページと次のページが横に並んでつながり、つなぎ目の上にまたがって書くことができます。月と年のページは、次のバージョンから一つずつ順に対応します。このオプションがオフの場合は、以前と同じようにページが1ページずつ表示されます。これがオフになっている端末では、2ページにまたがって書いた線はそのうち一方にしか表示されません（削除されてはいません）。 | ○ | 「境目」が「つなぎ目」（jonction。ページとページのつなぎ目で、同じ所）。「順に」が「一つずつ順に」。「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い）。判定の後、N-4〜N-7 の直しにそろえて境目の言い方を変えた（下の「× と直した訳」） | 直した（○） |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | de | 週ページと日ページでは、前のページと次のページが横につながり、境目を越えて書くことができます。月ページと年ページは、次のバージョンから順に対応します。これをオフにすると、これまでどおりページが1ページずつ表示されます。これをオフにしている端末では、ページをまたいで書いた線は2ページのうち片方にだけ表示されます（削除はされません）。 | ○ | 「境目をまたいで」が「境目を越えて」（über den Übergang hinweg）。「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | es | 週と日のページでは、前のページと次のページが横方向につながり、つなぎ目の上から書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がっていきます。オフの場合は、これまでどおりページが1ページずつ表示されます。オフになっている端末では、2ページの間（にまたがって）書いた線は、どちらか一方にしか表示されません（削除はされません）。 | × | 「境目をまたいで書けます」が「つなぎ目の上から書くことができます」（por encima de la unión は、つなぎ目の上に重ねて書くとも読め、またぐことが伝わらない）。「ページをまたいで書いた線」が「2ページの間（にまたがって）書いた線」で、R が括弧で迷いを書いた（entre dos páginas は「2 ページの間に」とも読める） | 直した（○） |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | it | 週と日のページでは、前のページと次のページが横方向につながっていて、境目をまたいで書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に加わります。オフの場合は、以前と同じようにページが1ページずつ表示されます。オフになっている端末では、2ページにまたがって書いた線は、そのうち片方にしか表示されません（削除はされません）。 | ○ | 「月と年は、次の版から順に対応します」が「この機能は次のバージョンから、月と年のページにも一つずつ順番に加わります」（同じ）。「消えてはいません」が「削除はされません」の形（1.2 の切り替えの文でも同じ扱い） | ○ |
| `settings.page.span.footer`（N-3） | 週と日のページで、前後のページが横につながり、境目をまたいで書けます。月と年は、次の版から順に対応します。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | pt-BR | 週と日のページでは、前のページと次のページが横につながった状態になり、つなぎ目の上から書くことができます。この機能は次のバージョンから、月と年のページにも一つずつ順番に広がります。オフのときは、以前と同じようにページが1ページずつ表示されます。この設定をオフにしている端末では、2ページの間（にまたがって）書いた線は、そのうち一方にしか表示されません（消されてはいません）。 | × | 「境目をまたいで書けます」が「つなぎ目の上から書くことができます」（por cima da emenda は、つなぎ目の上に重ねて書くとも読め、またぐことが伝わらない）。「ページをまたいで書いた線」が「2ページの間（にまたがって）書いた線」で、R が括弧で迷いを書いた（entre duas páginas は「2 ページの間に」とも読める） | 直した（○） |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | en | 前の週と次の週が横につながりました。指を横にすべらせると、隣の週が見えます。境目をまたいでそのまま書くことができます。 | ○ | 「出てきます」が「見えます」（指で横にすべらせて、となりの週〔日〕を出すことは同じ） | ○ |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans・zh-Hant | 前の週と次の週が横につながりました。指で横にスライドすると、隣の週が現れます。境目をまたいでそのまま書くことができます。 | ○ | 同じ | ○ |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | ko | 前後の週が横につながりました。指で横にスワイプすると、隣の週が出てきます。境目を越えてそのまま書けます。 | ○ | 「すべらせる」が「スワイプ」。「境目をまたいで」が「境目を越えて」 | ○ |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | fr | 前の週と次の週が、これからは横に並んでつながります。指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ | 直した（○） |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | de | 前の週と次の週が横につながるようになりました。指で横になぞると、隣の週が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き | 直した（○） |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | es | 前の週と次の週は、もう横方向につながっています。指を横方向にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ | 直した（○） |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | it | 前の週と次の週が、今は横方向につながっています。指を横方向にすべらせると、隣の週が見られます。境目をまたいでそのまま書くことができます。 | ○ | 「つながりました」が「今は横方向につながっています」（ora）。「出てきます」が「見られます」 | ○ |
| `span.guide.week.oneFinger`（N-4） | 前後の週が横につながりました。指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | 前の週と次の週が、今は横につながっています。指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ | 直した（○） |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | en | 前の週と次の週が横につながりました。2本の指を横にすべらせると、隣の週が見えます。境目をまたいでそのまま書くことができます。 | ○ | 「出てきます」が「見えます」（指で横にすべらせて、となりの週〔日〕を出すことは同じ） | ○ |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans・zh-Hant | 前の週と次の週が横につながりました。2本の指で横にスライドすると、隣の週が現れます。境目をまたいでそのまま書くことができます。 | ○ | 同じ | ○ |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | ko | 前後の週が横につながりました。2本の指で横にスワイプすると、隣の週が出てきます。境目を越えてそのまま書けます。 | ○ | 「すべらせる」が「スワイプ」。「境目をまたいで」が「境目を越えて」 | ○ |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | fr | 前の週と次の週が、これからは横に並んでつながります。2本の指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ | 直した（○） |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | de | 前の週と次の週が横につながるようになりました。2本の指で横になぞると、隣の週が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き | 直した（○） |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | es | 前の週と次の週は、もう横方向につながっています。2本の指を横方向にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ | 直した（○） |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | it | 前の週と次の週が、今は横方向につながっています。2本の指を横方向にすべらせると、隣の週が見られます。境目をまたいでそのまま書くことができます。 | ○ | 「つながりました」が「今は横方向につながっています」（ora）。「出てきます」が「見られます」 | ○ |
| `span.guide.week.twoFingers`（N-5） | 前後の週が横につながりました。2 本指で横にすべらせると、となりの週が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | 前の週と次の週が、今は横につながっています。2本の指を横にすべらせると、隣の週が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ | 直した（○） |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | en | 前の日と次の日が横につながりました。指を横にすべらせると、隣の日が見えます。境目をまたいでそのまま書くことができます。 | ○ | 「出てきます」が「見えます」（指で横にすべらせて、となりの週〔日〕を出すことは同じ） | ○ |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans・zh-Hant | 前の日と次の日が横につながりました。指で横にスライドすると、隣の日が現れます。境目をまたいでそのまま書くことができます。 | ○ | 同じ | ○ |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | ko | 前後の日が横につながりました。指で横にスワイプすると、隣の日が出てきます。境目を越えてそのまま書けます。 | ○ | 「すべらせる」が「スワイプ」。「境目をまたいで」が「境目を越えて」 | ○ |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | fr | 前の日と次の日が、これからは横に並んでつながります。指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ | 直した（○） |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | de | 前の日と次の日が横につながるようになりました。指で横になぞると、隣の日が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き | 直した（○） |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | es | 前の日と次の日は、もう横方向につながっています。指を横方向にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ | 直した（○） |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | it | 前の日と次の日が、今は横方向につながっています。指を横方向にすべらせると、隣の日が見られます。境目をまたいでそのまま書くことができます。 | ○ | 「つながりました」が「今は横方向につながっています」（ora）。「出てきます」が「見られます」 | ○ |
| `span.guide.day.oneFinger`（N-6） | 前後の日が横につながりました。指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | 前の日と次の日が、今は横につながっています。指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ | 直した（○） |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | en | 前の日と次の日が横につながりました。2本の指を横にすべらせると、隣の日が見えます。境目をまたいでそのまま書くことができます。 | ○ | 「出てきます」が「見えます」（指で横にすべらせて、となりの週〔日〕を出すことは同じ） | ○ |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans・zh-Hant | 前の日と次の日が横につながりました。2本の指で横にスライドすると、隣の日が現れます。境目をまたいでそのまま書くことができます。 | ○ | 同じ | ○ |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | ko | 前後の日が横につながりました。2本の指で横にスワイプすると、隣の日が出てきます。境目を越えてそのまま書けます。 | ○ | 「すべらせる」が「スワイプ」。「境目をまたいで」が「境目を越えて」 | ○ |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | fr | 前の日と次の日が、これからは横に並んでつながります。2本の指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで、そのまま書けます」が「つなぎ目の上からそのまま書くことができます」（par-dessus la jonction は、つなぎ目の上に重ねて書く・上書きするとも読め、またいで書けることが伝わらない）。「つながりました」が「これからは横に並んでつながります」（désormais）は同じ | 直した（○） |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | de | 前の日と次の日が横につながるようになりました。2本の指で横になぞると、隣の日が見られます。境目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「境目の上から」（über den Übergang schreiben は、hinweg が無いと「境目の上に書く」とも「境目について書く」とも読める。N-3 は hinweg があり ○）。「なぞる」は streichen（横に動かす）で同じ動き | 直した（○） |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | es | 前の日と次の日は、もう横方向につながっています。2本の指を横方向にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書くことができます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por encima de la unión。N-3 と同じ）。「もう横方向につながっています」は ya（今は）で同じ | 直した（○） |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | it | 前の日と次の日が、今は横方向につながっています。2本の指を横方向にすべらせると、隣の日が見られます。境目をまたいでそのまま書くことができます。 | ○ | 「つながりました」が「今は横方向につながっています」（ora）。「出てきます」が「見られます」 | ○ |
| `span.guide.day.twoFingers`（N-7） | 前後の日が横につながりました。2 本指で横にすべらせると、となりの日が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | 前の日と次の日が、今は横につながっています。2本の指を横にすべらせると、隣の日が見られます。つなぎ目の上からそのまま書けます。 | × | 「境目をまたいで」が「つなぎ目の上から」（por cima da emenda。N-3 と同じ）。「今は横につながっています」（agora）は同じ | 直した（○） |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | en | このページは線がとても多いため、横につなげる代わりに1ページずつ表示しています。書いた内容はそのまま残っています。 | ○ | 同じ | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | zh-Hans・zh-Hant | このページは線が非常に多いため、横にはつなげず、1ページずつ表示します。書いた内容はそのままです。 | ○ | 同じ | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | ko | このページは線がとても多いので、横につながずに1ページずつ表示します。書いた内容はそのままです。 | ○ | 同じ | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | fr | このページにはとても多くの線があるため、ページはつながらずに1ページずつ表示されます。書いた内容は損なわれずにそのまま残ります。 | ○ | 「横につなげずに」の「横に」が無い（sans être reliées）。この案内の「つなげる」は横につなげることだけで、1 ページずつとの対比も残るので、意味は同じ。「損なわれずに」は reste intact | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | de | このページには線がとても多いため、ページは横につながらず、1ページずつ表示されます。書いた内容は保持されます。 | ○ | 「書いたものはそのままです」が「書いた内容は保持されます」（bleibt erhalten） | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | es | このページには線が非常に多いので、ページはつなげずに1ページずつ表示されます。書いた内容はそのまま保たれます。 | ○ | 「横につなげずに」の「横に」が無い（sin unirlas）。この案内の「つなげる」は横につなげることだけで、1 ページずつとの対比も残るので、意味は同じ | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | it | このページには線が非常に多いので、ページはつなげずに1ページずつ表示されます。書いた内容はそのままです。 | ○ | 「横につなげずに」の「横に」が無い（senza unirle）。この案内の「つなげる」は横につなげることだけで、1 ページずつとの対比も残るので、意味は同じ | ○ |
| `span.stageTwo.notice`（N-8） | このページは線がとても多いので、横につなげずに 1 ページずつ表示しています。書いたものはそのままです。 | pt-BR | このページには線がものすごく多いので、ページはつながらずに1ページずつ表示されます。書いた内容は変わらずそのままです。 | ○ | 「横につなげずに」の「横に」が無い（sem ficar unidas）。この案内の「つなげる」は横につなげることだけで、1 ページずつとの対比も残るので、意味は同じ。「ものすごく多い」は muitíssimos（とても多い） | ○ |

### 境目と札の長さ

- 直した後の各言語の「境目をまたいで書ける」: en write (straight) across the boundary ／ zh-Hans 跨过交界处 ／ zh-Hant 跨越交界處 ／ ko 경계를 넘어 ／ fr à cheval sur la jonction ／ de über den Übergang hinweg ／ es cruzando la unión ／ it a cavallo del confine ／ pt-BR atravessando a emenda。「ページをまたいで書いた線」: fr à cheval sur deux pages ／ es de una página a otra ／ pt-BR de uma página para a outra（ほかの言語は変えていない）。
- 札（N-4〜N-7）の長さ: この Mac の CoreText のシステムの字（13 pt。iOS のシミュレータではない）で、iPhone の縦の文の幅 315 pt でラテン系 6 言語は 4 行、zh・ko は 2 行（ja は 3 行）、iPad の 492 pt で 3 行以内です（直す前と同じ）。fr の週の 2 本指の札は、幅が 310 pt だと 5 行になります（直す前の字も同じ）。本当の見え方は、10 言語の写真（§10.5 の span-shots）か TestFlight で確かめます。段 2 の案内（N-8）は変えていません。

### lint

直した後の字で、`lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（`baseline.py` は 9cbc3c9 の 516 字のまま。L-12 の字の幅の目安の警告は 58 件で、直す前と同じ）。`Localizable.xcstrings` は `build.py` で作り直しました（471 キー。ja 471、ほかの 9 言語は各 438 で、残りの 33 キーは訳さない試作の文）。

### 元を見ない逆翻訳（2 回目。照合の後に直した 19 件、2026-11-13）

上の「× と直した訳」の 19 件（fr・es・pt-BR の N-3〜N-7、de の N-4〜N-7）の今の字だけを、R にもう 1 回渡しました。渡したのは key・言語・訳の表だけで、日本語の元・comment・1 回目の逆翻訳は入っていません。同じ表に、11 のサポートの英語の 1 文（the App's を足した文）も入れました（その判定は 11 の「元を見ない逆翻訳（2 回目）」）。判定は、訳を直した Claude とも R とも別の Claude が、逆翻訳と固定の日本語（`tools/l10n/source/app-U.json`）を 1 件ずつ照らしたものです。判定は 1 回目と同じ ○ と × の 2 つです。**母語の人の確認ではありません。**

**結果: ○ 19・× 0。** 直した所は 19 件とも、「つなぎ目をまたいで（書ける）」「ページをまたいで書いた線」「2 ページのうち一方」と読まれました。1 回目の「つなぎ目（境目）の上から書く」「2 ページの間に書いた線」の読みは、もう出ませんでした。直していない所も 1 回目と同じ意味に読まれ、抜けた事実も、元に無い事実もありません。訳は変えていません（札の長さも変わらないので、測り直していません）。

| 言語 | 件数 | ○ | × |
| --- | --- | --- | --- |
| fr | 5 | 5 | 0 |
| de | 4 | 4 | 0 |
| es | 5 | 5 | 0 |
| pt-BR | 5 | 5 | 0 |
| 合計 | 19 | 19 | 0 |

- R がメモに書いた別の読み（どれも 1 回目から変えていない語で、R の訳はいちばん自然な読みで元と同じ）: fr の sur le côté（「画面の端で」とも）、de の seitlich verbunden（何と何がつながるのか書かれていない。日本語の元も同じ書き方）、de の direkt（「すぐに」とも）、es の ya（「前からつながっていた」とも）、es の N-3 の Si está desactivado（直前の La función と性が合わない）、pt-BR の emenda（やや素朴な語）。直すと 3 回目の逆翻訳が要るので、直していません。母語の人に見てもらうときの候補にします。
- fr・es・pt-BR の N-3 の「次の版から順に」の 2 通りの読み（次の版から 1 つずつ／次の版で両方）は、日本語の元も同じ幅の言い方です（M7C.md の第 4 陣の決定 2）。
- `docs/i18n/back/fr.json`・`de.json`・`es.json`・`pt-BR.json` の 19 キーは、`text` を今の字に、`back` をこの 2 回目の逆翻訳に替えました（1 回目の逆翻訳は、上の「× と直した訳」の表にあります）。

| キー | 言語 | 訳 | 逆翻訳（元を見ない、2 回目） | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| `settings.page.span.footer`（N-3） | fr | Sur les pages de la semaine et du jour, les pages précédente et suivante sont reliées côte à côte, et vous pouvez écrire à cheval sur la jonction. Les pages du mois et de l’année seront prises en charge l’une après l’autre à partir de la prochaine version. Si cette option est désactivée, les pages s’affichent une par une, comme avant. Sur un appareil où elle est désactivée, les traits écrits à cheval sur deux pages n’apparaissent que sur l’une d’elles (ils ne sont pas supprimés). | 週と日のページでは、前後のページが横に並んでつながり、つなぎ目をまたいで書くことができます。月と年のページは、次のバージョンから順に対応します。このオプションをオフにすると、以前と同じようにページは1ページずつ表示されます。オフにしている端末では、2ページにまたがって書いた線は、どちらか一方のページにしか表示されません（削除はされません）。 | ○ | 「境目をまたいで書けます」が「つなぎ目をまたいで書くことができます」（à cheval sur la jonction。直した所が伝わった）。「横につながり」が「横に並んでつながり」（côte à côte）。「月と年は」が「月と年のページは」（同じ物）。「消えてはいません」が「削除はされません」の形（1 回目と同じ扱い）。R は l’une après l’autre à partir de la prochaine version を「次の版から 1 つずつ」とも「次の版で両方が順に」とも読めると書いたが、日本語の元の「次の版から順に」も同じ幅の言い方で、事実は変わらない（この文は直していない。元の言い方の話は M7C.md の第 4 陣の決定 2） |
| `settings.page.span.footer`（N-3） | es | En las páginas de la semana y del día, las páginas anterior y siguiente se unen en horizontal y puede escribir cruzando la unión. La función llegará a las páginas del mes y del año, una tras otra, a partir de la próxima versión. Si está desactivado, las páginas se muestran de una en una, como hasta ahora. En un dispositivo donde esté desactivado, los trazos escritos de una página a otra solo aparecen en una de las dos (no se eliminan). | 週と日のページでは、前後のページが横につながり、つなぎ目をまたいで書くことができます。この機能は次のバージョンから、月と年のページにも順に広がります。オフにすると、これまでどおりページは1ページずつ表示されます。オフにしている端末では、ページをまたいで書いた線は2ページのうち一方にしか表示されません（削除はされません）。 | ○ | 「境目をまたいで書けます」が「つなぎ目をまたいで書くことができます」（cruzando la unión。直した所が伝わった）。「ページをまたいで書いた線」（de una página a otra）と「片方のページ」（2 ページのうち一方、una de las dos）も、直したとおりに読まれた。「月と年は、次の版から順に対応します」が「この機能は次のバージョンから、月と年のページにも順に広がります」（同じ）。「消えてはいません」が「削除はされません」の形。R は La función（女性の名詞）の後の Si está desactivado（男性の形）で性が合わないと書いた。主語はスイッチ（設定）と補って読め、R の訳も「オフにすると」なので、意味は同じ（この文は 1 回目から変えていない） |
| `settings.page.span.footer`（N-3） | pt-BR | Nas páginas da semana e do dia, as páginas anterior e seguinte ficam unidas na horizontal, e você pode escrever atravessando a emenda. O recurso chegará às páginas do mês e do ano, uma depois da outra, a partir da próxima versão. Quando desativado, as páginas aparecem uma por vez, como antes. Em um dispositivo com o ajuste desativado, os traços escritos de uma página para a outra aparecem só em uma das duas (não são apagados). | 週と日のページでは、前後のページが横につながっていて、つなぎ目をまたいで書くことができます。この機能は次のバージョンから、月と年のページにも順に対応します。オフのときは、以前と同じようにページが1ページずつ表示されます。この設定をオフにしている端末では、ページをまたいで書いた線は2ページのうち一方にしか表示されません（消えるわけではありません）。 | ○ | 「境目をまたいで書けます」が「つなぎ目をまたいで書くことができます」（atravessando a emenda。直した所が伝わった）。「ページをまたいで書いた線」（de uma página para a outra）と「2 ページのうち一方」（uma das duas）も、直したとおりに読まれた。「横につながり」が「横につながっていて」。「消えてはいません」が「消えるわけではありません」。R は emenda が布や板の継ぎ目を思わせる、やや素朴な語だと書いたが、意味は通じる（この語は 1 回目から同じで、M7C.md の第 4 陣で決めた語） |
| `span.guide.week.oneFinger`（N-4） | fr | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser le doigt sur le côté pour voir la semaine voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前後の週が横に並んでつながるようになりました。指を横にすべらせると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「横に並んでつながるようになりました」（désormais、côte à côte）。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（à cheval sur la jonction。直した所が伝わった）。R は sur le côté を「画面の端で」とも読めると書いたが、いちばん自然な読みは「横に」で、R の訳もそう読んだ（この語は 1 回目から変えていない） |
| `span.guide.week.oneFinger`（N-4） | de | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um die Woche daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の週と次の週が、横につながるようになりました。指で横にスワイプすると、隣の週が見られます。つなぎ目をまたいで、そのまま書くことができます。 | ○ | 「前後の週」が「前の週と次の週」（同じ）。「つながりました」が「つながるようになりました」（jetzt）。「すべらせる」が「スワイプ」（seitwärts streichen。同じ動き）。「出てきます」が「見られます」。「境目をまたいで」が「つなぎ目をまたいで」（über den Übergang hinweg。直した所が伝わった。語の並びを変えた文も、そのまま読まれた）。R は何と何がつながるのか書かれていないと書いたが、日本語の元の「前後の週が横につながりました」も同じ書き方で、事実は変わらない。direkt は「そのまま」と読まれた |
| `span.guide.week.oneFinger`（N-4） | es | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice el dedo en horizontal para ver la semana contigua. Puede escribir directamente cruzando la unión. | 前後の週が横につながるようになりました。指を横にスライドすると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（ya）。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（cruzando la unión。直した所が伝わった）。R は ya を「前からつながっていた」とも取れなくはないと書いたが、自然な読みは新しくつながったことで、R の訳もそう読んだ（1 回目と同じ）。en horizontal が 2 回続くのは言い回しの話 |
| `span.guide.week.oneFinger`（N-4） | pt-BR | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize o dedo na horizontal para ver a semana ao lado. Você pode escrever direto atravessando a emenda. | 前後の週が横につながるようになりました。指を横にスライドすると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（agora）。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（atravessando a emenda。直した所が伝わった）。direto は口語の「そのまま」。emenda の語感は N-3 と同じ |
| `span.guide.week.twoFingers`（N-5） | fr | Les semaines précédente et suivante sont désormais reliées côte à côte. Faites glisser deux doigts sur le côté pour voir la semaine voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前後の週が横に並んでつながるようになりました。2本の指を横にすべらせると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「横に並んでつながるようになりました」（désormais、côte à côte）。「2 本指で」が「2 本の指を」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（à cheval sur la jonction。直した所が伝わった）。R は sur le côté を「画面の端で」とも読めると書いたが、いちばん自然な読みは「横に」で、R の訳もそう読んだ（この語は 1 回目から変えていない） |
| `span.guide.week.twoFingers`（N-5） | de | Vorherige und nächste Woche sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um die Woche daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の週と次の週が、横につながるようになりました。2本の指で横にスワイプすると、隣の週が見られます。つなぎ目をまたいで、そのまま書くことができます。 | ○ | 「前後の週」が「前の週と次の週」（同じ）。「つながりました」が「つながるようになりました」（jetzt）。「2 本指で」が「2 本の指で」。「すべらせる」が「スワイプ」（seitwärts streichen。同じ動き）。「出てきます」が「見られます」。「境目をまたいで」が「つなぎ目をまたいで」（über den Übergang hinweg。直した所が伝わった。語の並びを変えた文も、そのまま読まれた）。R は何と何がつながるのか書かれていないと書いたが、日本語の元の「前後の週が横につながりました」も同じ書き方で、事実は変わらない。direkt は「そのまま」と読まれた |
| `span.guide.week.twoFingers`（N-5） | es | Las semanas anterior y siguiente ya están unidas en horizontal. Deslice dos dedos en horizontal para ver la semana contigua. Puede escribir directamente cruzando la unión. | 前後の週が横につながるようになりました。2本の指を横にスライドすると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（ya）。「2 本指で」が「2 本の指を」。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（cruzando la unión。直した所が伝わった）。R は ya を「前からつながっていた」とも取れなくはないと書いたが、自然な読みは新しくつながったことで、R の訳もそう読んだ（1 回目と同じ）。en horizontal が 2 回続くのは言い回しの話 |
| `span.guide.week.twoFingers`（N-5） | pt-BR | As semanas anterior e seguinte agora estão unidas na horizontal. Deslize dois dedos na horizontal para ver a semana ao lado. Você pode escrever direto atravessando a emenda. | 前後の週が横につながるようになりました。2本の指を横にスライドすると、隣の週が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（agora）。「2 本指で」が「2 本の指を」。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（atravessando a emenda。直した所が伝わった）。direto は口語の「そのまま」。emenda の語感は N-3 と同じ |
| `span.guide.day.oneFinger`（N-6） | fr | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser le doigt sur le côté pour voir le jour voisin. Vous pouvez écrire directement à cheval sur la jonction. | 前後の日が横に並んでつながるようになりました。指を横にすべらせると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「横に並んでつながるようになりました」（désormais、côte à côte）。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（à cheval sur la jonction。直した所が伝わった）。R は sur le côté を「画面の端で」とも読めると書いたが、いちばん自然な読みは「横に」で、R の訳もそう読んだ（この語は 1 回目から変えていない） |
| `span.guide.day.oneFinger`（N-6） | de | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um den Tag daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の日と次の日が、横につながるようになりました。指で横にスワイプすると、隣の日が見られます。つなぎ目をまたいで、そのまま書くことができます。 | ○ | 「前後の日」が「前の日と次の日」（同じ）。「つながりました」が「つながるようになりました」（jetzt）。「すべらせる」が「スワイプ」（seitwärts streichen。同じ動き）。「出てきます」が「見られます」。「境目をまたいで」が「つなぎ目をまたいで」（über den Übergang hinweg。直した所が伝わった。語の並びを変えた文も、そのまま読まれた）。R は何と何がつながるのか書かれていないと書いたが、日本語の元の「前後の日が横につながりました」も同じ書き方で、事実は変わらない。direkt は「そのまま」と読まれた |
| `span.guide.day.oneFinger`（N-6） | es | Los días anterior y siguiente ya están unidos en horizontal. Deslice el dedo en horizontal para ver el día contiguo. Puede escribir directamente cruzando la unión. | 前後の日が横につながるようになりました。指を横にスライドすると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（ya）。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（cruzando la unión。直した所が伝わった）。R は ya を「前からつながっていた」とも取れなくはないと書いたが、自然な読みは新しくつながったことで、R の訳もそう読んだ（1 回目と同じ）。en horizontal が 2 回続くのは言い回しの話 |
| `span.guide.day.oneFinger`（N-6） | pt-BR | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o dia ao lado. Você pode escrever direto atravessando a emenda. | 前後の日が横につながるようになりました。指を横にスライドすると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（agora）。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（atravessando a emenda。直した所が伝わった）。direto は口語の「そのまま」。emenda の語感は N-3 と同じ |
| `span.guide.day.twoFingers`（N-7） | fr | Les jours précédent et suivant sont désormais reliés côte à côte. Faites glisser deux doigts sur le côté pour voir le jour voisin. Vous pouvez écrire directement à cheval sur la jonction. | 前後の日が横に並んでつながるようになりました。2本の指を横にすべらせると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「横に並んでつながるようになりました」（désormais、côte à côte）。「2 本指で」が「2 本の指を」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（à cheval sur la jonction。直した所が伝わった）。R は sur le côté を「画面の端で」とも読めると書いたが、いちばん自然な読みは「横に」で、R の訳もそう読んだ（この語は 1 回目から変えていない） |
| `span.guide.day.twoFingers`（N-7） | de | Vorheriger und nächster Tag sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um den Tag daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の日と次の日が、横につながるようになりました。2本の指で横にスワイプすると、隣の日が見られます。つなぎ目をまたいで、そのまま書くことができます。 | ○ | 「前後の日」が「前の日と次の日」（同じ）。「つながりました」が「つながるようになりました」（jetzt）。「2 本指で」が「2 本の指で」。「すべらせる」が「スワイプ」（seitwärts streichen。同じ動き）。「出てきます」が「見られます」。「境目をまたいで」が「つなぎ目をまたいで」（über den Übergang hinweg。直した所が伝わった。語の並びを変えた文も、そのまま読まれた）。R は何と何がつながるのか書かれていないと書いたが、日本語の元の「前後の日が横につながりました」も同じ書き方で、事実は変わらない。direkt は「そのまま」と読まれた |
| `span.guide.day.twoFingers`（N-7） | es | Los días anterior y siguiente ya están unidos en horizontal. Deslice dos dedos en horizontal para ver el día contiguo. Puede escribir directamente cruzando la unión. | 前後の日が横につながるようになりました。2本の指を横にスライドすると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（ya）。「2 本指で」が「2 本の指を」。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（cruzando la unión。直した所が伝わった）。R は ya を「前からつながっていた」とも取れなくはないと書いたが、自然な読みは新しくつながったことで、R の訳もそう読んだ（1 回目と同じ）。en horizontal が 2 回続くのは言い回しの話 |
| `span.guide.day.twoFingers`（N-7） | pt-BR | Os dias anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o dia ao lado. Você pode escrever direto atravessando a emenda. | 前後の日が横につながるようになりました。2本の指を横にスライドすると、隣の日が見られます。つなぎ目をまたいで、そのまま書けます。 | ○ | 「つながりました」が「つながるようになりました」（agora）。「2 本指で」が「2 本の指を」。「すべらせる」が「スライド」。「出てきます」が「見られます」。「境目をまたいで、そのまま書けます」が「つなぎ目をまたいで、そのまま書けます」（atravessando a emenda。直した所が伝わった）。direto は口語の「そのまま」。emenda の語感は N-3 と同じ |

## 13. 1.3 の週のメモ（SUPPORT の 2 段落と訳者向けの説明、2026-11-18）

元は `docs/SUPPORT.md` の 2 つの段落で、週のページの 24 時の下の「自由メモ」（[M7C_CONTRACT.md](../M7C_CONTRACT.md) §5）を入れるのに合わせて、3 つの文を変えました（§8.7 の 2 つ目、週のメモの計画の §8.1。ほかの文は 1.2 の字のまま）。

- 「1 ページにどれだけ書けますか？」の 2 つ目の文: 「日のページの」→「日と週のページの」。
- 「iPad と iPhone で版が違うと？」の 1 つ目の文: 日のページは 1.1 から、週のページは 1.3 から。括弧の「週のページでは、設定 › ページ で横につなげるのをオフにしても出ます」は計画の決めどころ 27（契約 §6.5 の「設定オフの端末（1.3）」の行の脚注にあたる）。
- 同じ段落の 2 つ目の文: 「1.0 や 1.0.1 のままの端末」→「それより前の版のままの端末」（日と週で版が違うので）。

英語は `docs/SUPPORT.en.md` の同じ 2 つの段落の同じ 3 文です。R には英語のこの 3 つの文だけを渡し、日本語の元を見ずに訳し戻してもらいました。判定は、英語を書いた Claude とも R とも別の Claude が、逆翻訳と日本語の元を照らしたものです。母語の人の確認ではありません。逆翻訳は `docs/i18n/back/legal-en.md` の同じ段落にあります（2 つの段落のほかの文は 1.2 の逆翻訳のまま）。

**○ 2・△ 1・× 0。直した字はありません**（× が無いので、2 回目の R は回していません）。抜けた事実も、元に無い事実もありませんでした（月のメモ欄と日・週の自由メモは最初から下まで開いている、日は 1.1 から・週は 1.3 から、週は設定でオフにしても出る、前の版の端末では見えないが消えていない、新しい版にすると見える）。

| 文 | 元の日本語 | 渡した英語 | 逆翻訳（元を見ない） | 判定 | 理由・R の注 |
| --- | --- | --- | --- | --- | --- |
| 書ける量の 2 つ目 | 月のメモ欄と、日と週のページの 24 時の下の「自由メモ」は、最初から下まで開いています。 | The Notes area of the month page and the “Free Notes” area below 24:00 on the day and week pages are open all the way down from the start. | 月のページのメモ欄と、日のページと週のページの24:00より下にある「自由メモ」欄は、最初から一番下まで開いています。 | ○ | 変えたのは and week の 2 語。R が挙げた open のあいまいさ（広がっている／書ける、from the start が「初めから」か「欄の上端から」か）は、元の「開いています」「最初から」にも同じだけある。1.2 の逆翻訳（最初からいちばん下まで開いています）も ○ だった |
| 版が違うときの 1 つ目 | 24 時の下の「自由メモ」は、日のページは 1.1 から、週のページは 1.3 からの機能です（週のページでは、設定 › ページ で横につなげるのをオフにしても出ます）。 | The “Free Notes” area below 24:00 is a feature from version 1.1 on the day page and from version 1.3 on the week page (on the week page, it appears even when the side-by-side joining is turned off in the App's Settings > Pages). | 24:00より下の「自由メモ」欄は、日のページではバージョン1.1から、週のページではバージョン1.3から使える機能です（週のページでは、アプリの設定＞ページで横につなげる機能をオフにしていても表示されます）。 | ○ | 日は 1.1 から・週は 1.3 から・週はオフでも出る、が全部同じ。「バージョン」「アプリの」は version と the App's の読みで、どちらも 11 で ○ になった形。R の注の the side-by-side joining が分かりにくいことは、SUPPORT の「Handwriting across cells」の行と新機能の文の 3 つ目の点と同じ語で、そろえてある。the App's Settings が iOS の設定アプリにあるこのアプリの項目とも読めるという注は、11 の 2 回目の R が「アプリの［設定］＞［ページ］」と読んだのと同じ字で、11 で ○ にした形のまま |
| 版が違うときの 2 つ目 | それより前の版のままの端末では表示されませんが、消えてはいません（その端末を新しい版にすると表示されます）。 | On a device still on an earlier version, it is not shown, but it has not been deleted (it appears when you update that device). | まだ以前のバージョンのままの端末では表示されませんが、削除されたわけではありません（その端末をアップデートすると表示されます）。 | △ | 「それより前の版」が「以前のバージョン」に戻った。earlier は直前の文の 1.1・1.3 と比べた語として読め、日のページなら 1.1 より前、週のページなら 1.3 より前、という元の意味と同じ。R の注の update that device が OS の更新とも読めること、it が欄か中身かのあいまいさは、1.2 の英語（同じ字で ○）と元の日本語に同じだけある。「表示されない」と「消えていない」の区別ははっきり伝わった |

### 訳者向けの説明（comment）

画面の文ではなく、訳す人への説明（`comment`）を 3 つ直しました（週のメモの計画の §8.2）。日本語の文（`ja`）と `jaSha1` は変えていないので、訳し直しは要らず、訳のファイル（`tools/l10n/translations/`）も変えていません。`comment` には訳が無いので、逆翻訳はありません。`Localizable.xcstrings` は `build.py` が作り直し、変わったのはこの 3 つの `comment` だけです。

| キー | 前の字 | 今の字 | 見たこと |
| --- | --- | --- | --- |
| `toast.eventBelowDay` | トースト。日のページの 24 時より下は予定にできない | トースト。日と週のページの 24 時より下は予定にできない | 週のメモの中でも予定を作らない（契約 §5.2、決めどころ 4）。同じお知らせで断るので、文は増えない |
| `toast.growthCap` | トースト。月のメモ欄や日の自由メモ欄の下の端まで書いたとき | トースト。月のメモ欄や日と週の自由メモ欄の下の端まで書いたとき | 週のメモも上限の下の端で同じお知らせ（契約 §5.2） |
| `paper.freeMemo` | 日のページの 24 時より下の欄の見出し。同じページに「メモ」もあるので別の語にする。（後ろは F-6 の字のまま） | 日と週のページの 24 時より下の欄の見出し。日のページには「メモ」もあるので別の語にする。（後ろは F-6 の字のまま） | 見出しが日と週の両方に出るので、「同じページに」を、同じページに「メモ」の欄がある日のページのことだと分かる「日のページには」に。見出しの語「自由メモ」とその訳は変えない（新機能の文の「自由メモ」もこの訳にそろえてある、4） |

### lint

`lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は、この節と 4 の「1.3 の週のメモの文」の直しの後の字で、3 つとも終了 0 です。

## 14. 1.4.1 のアプリの文字列と新機能の文（2026-11-22）

元は 2 つです。(1) アプリの新しい 11 キー（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md) §8.1。`header.zoomReset.spoken` は `tools/l10n/source/app-P.json`、`settings.hand.*` の 4 つは `app-U.json`、`toolbar.grip.*` と `toolbar.moveTo.*` の 6 つは `app-S.json`。日本語は 1 字も変えていません）。(2) 新機能の文（契約 §8.3。`docs/store/source-ja/whatsnew.txt` の 4 つの点と訳についての 1 行と、並べ方 (b) のときに 1 つ目の点と入れ替える行 1 (b)。[PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) §1.1）。

- **訳**: X が書きました。アプリの 11 キーは、D1 で入れた仮の訳（`tools/l10n/translations/<言語>.json`、796bff1）を GLOSSARY の §5（1.4.1 で足した語。等倍・利き手・ツールバーを動かす）と照らし、99 の字のうち 15 を直しました（`settings.hand.footer` の 7 言語、`toolbar.grip.hint` の fr・it・zh-Hans・zh-Hant、`toolbar.moveTo.top`・`toolbar.moveTo.bottom` の zh-Hans・zh-Hant）。残りの 84 は D1 の字のままです。新機能の文は、11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt` を 1.4 の字から 1.4.1 の字に替えました（en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しでフォルダは無い）。
- **元を見ない逆翻訳**: R が、訳の字だけを読んで訳し戻しました（日本語の元・comment・契約・GLOSSARY・画面のコードは読んでいない）。アプリの 11 キーは `docs/i18n/back/<言語>.json` の同じキー、新機能の文は `docs/i18n/back/store-1_4_1.md`（zh-Hans・zh-Hant・ko）・`store-1_4_1-en.md`（en-US・de-DE・fr-FR。審査メモの 1.4.1 の段と替え文、`SUPPORT.en.md` の FAQ 4 つ、PROPOSALS §2・§3 の英語の案も）・`store-1_4_1-it.md`（it・es-ES・es-MX・pt-BR・pt-PT）にあります。
- **判定**: 訳を書いた Claude とも R とも別の Claude 2 人（判定の 2 役）が、逆翻訳と日本語の元を 1 行ずつ照らしました。**2 人の行は合わせて 367 行で、× は 16 行でした。** この作業（× の直し）に渡されたのは × の 16 行だけで、× でない行の ○ と △ の分けと理由は渡されていません。下の全部の表は、× でない行を ○ と書きました。注の列は、この × を直した Claude（元を見て書いた）の注で、判定の 2 役の理由ではありません。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | ×（判定） | 直した後 |
| --- | --- | --- | --- |
| アプリの 11 キー（9 言語） | 99 | 0 | — |
| 新機能の文の 4 つの点と訳についての 1 行（11 組） | 55 | 0 | — |
| 新機能の文の行 1 (b)（11 組） | 11 | 11 組とも ×（訳が無い） | 11 組の訳を書いた。**元を見ない逆翻訳と判定はまだ** |
| `SUPPORT.en.md` の「How do I zoom in and out?」の 2 段落目の幅の狭い画面の文 | 1 | × | **直していない**（`SUPPORT.en.md` は役 W のファイル。直しの字は下の「× と直し」） |
| `PROPOSALS_1_4_1.md` §3.1.2 の en（上と同じ字） | 1 | × | **直していない**（`PROPOSALS_1_4_1.md` は役 A・W のファイル。同じ直しの字） |
| 審査メモの 1.4.1 の段（4）と替え文（PROPOSALS §2 の英語の案、5）、`SUPPORT.en.md` のほかの文、PROPOSALS §3.1.1 の 4 つの組 | — | 0 | — |

**× の 16 行は、2 つのことに集まります。** 1 人は行 1 (b) を組ごとに 11 行、もう 1 人は 11 組を 1 行で挙げ（12 行）、2 人とも `SUPPORT.en.md` と PROPOSALS §3.1.2 の同じ字を 1 行ずつ挙げました（4 行）。16 行とも受け入れました（退けた × はありません）。

- **行 1 (b) の訳が無い（12 行）**: 契約 §8.3・`docs/store/README.md` の「新機能の文の組み立て」・PROPOSALS §1.0 は、行 1 を (a) と (b) の 2 つとも D2 で訳すと決めています。本人はまだ並べ方を選んでいない（`docs/R1_4_1.md` の (A) は空）ので、本人が (b) を選ぶと、訳も判定も無い文を入れることになります。
- **幅の狭い画面の文の except のかかり方（4 行）**: 括弧の「(iPhone in portrait, except the inner screen of iPhone Duo, and a narrow iPad window)」は、except が後ろの a narrow iPad window にもかかり、「iPhone Duo の内側の画面と iPad の細い窓を除く」とも読めます（R の注）。元の「（iPhone の縦と iPad の細い窓。iPhone Duo の開いた画面は除く）」では iPad の細い窓は狭い画面に入るので、読み方によって、細い窓でボタンがどこにあるかが逆になります。1.3 の判定で、別の意味にも読める言い方を × にしたのと同じ扱いです。

### × と直し

| # | 対象 | 判定の × | 扱い | 前の字 | 直した字 | 元を見ない逆翻訳（直した後） |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 新機能の文の行 1 (b)、11 組 | 12 行 | 受け入れ。直した | （無い） | 下の表。`docs/i18n/back/store-1_4_1-b.md` に置いた | **まだ** |
| 2 | `SUPPORT.en.md` の「How do I zoom in and out?」の 2 段落目の 2 つ目の文 | 2 行 | 受け入れ。**この作業では直していない**（ファイルの持ち主は役 W。契約 §2。この作業の commit のファイルに入っていない） | On a narrow screen (iPhone in portrait, except the inner screen of iPhone Duo, and a narrow iPad window), this button is at the left of the second row (the Day, Week, Month and Year switch). | On a narrow screen (a narrow iPad window, or iPhone in portrait except on the inner screen of iPhone Duo), this button is at the left of the second row (the Day, Week, Month and Year switch). | **まだ**（W が入れた後に R へ） |
| 3 | `PROPOSALS_1_4_1.md` §3.1.2 の en の 1 つ目の文 | 2 行 | 受け入れ。**この作業では直していない**（ファイルの持ち主は役 A・W） | 2 と同じ字 | 2 と同じ字（文の続きの「When “Left Hand” is chosen …」は変えない） | **まだ**（2 と一緒に） |

2 と 3 の直しの字は、除くもの（iPhone Duo の内側の画面）を括弧のいちばん後ろに置き、except が iPhone の縦だけにかかるようにしました（iPad の細い窓が iPhone Duo の内側の画面の上にあることは無いので、ほかの読み方が残りません）。「iPhone Duo の開いた画面」は、今の en の字（the inner screen of iPhone Duo。審査メモの “iPhone Duo's inner screen”）のままです。

**行 1 (b) の 11 組の訳**（全文と字数は `docs/i18n/back/store-1_4_1-b.md`。2 行目から後は各ロケールの `whatsnew.txt` のまま。「今日」はアプリの `header.today`、「左の端」「画面の上」は同じロケールの行 1 (a) の語）:

| ロケール | 直した訳（行 1 (b)） | 逆翻訳（直した Claude が元を見て書いた。元を見ない逆翻訳ではない） | 判定（直した後） |
| --- | --- | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | • Moved “‹ Today ›” at the top of the screen so that it is immediately to the right of the date, which is at the left end. | ・画面の上の「‹ 今日 ›」を、左の端にある日付のすぐ右に来るように移しました。 | まだ（元を見ない逆翻訳の後） |
| zh-Hans | • 屏幕顶部的“‹ 今天 ›”已移到左端日期的右边，紧挨着日期。 | ・画面の上の「‹ 今日 ›」を、左端の日付の右に、日付のすぐとなりに移しました。 | まだ（元を見ない逆翻訳の後） |
| zh-Hant | • 螢幕頂端的「‹ 今天 ›」已移到左端日期的右邊，緊鄰日期。 | ・画面の上の「‹ 今日 ›」を、左端の日付の右に、日付のすぐとなりに移しました。 | まだ（元を見ない逆翻訳の後） |
| ko | • 화면 위쪽의 ‘‹ 오늘 ›’을 왼쪽 끝에 있는 날짜의 바로 오른쪽으로 옮겼어요. | ・画面の上の「‹ 今日 ›」を、左の端にある日付のすぐ右に移しました。 | まだ（元を見ない逆翻訳の後） |
| fr-FR（fr-CA も） | • En haut de l’écran, « ‹ Auj. › » a été déplacé juste à droite de la date, qui se trouve tout à gauche. | ・画面の上で、「‹ 今日 ›」を日付のすぐ右に移しました。日付はいちばん左にあります。 | まだ（元を見ない逆翻訳の後） |
| de-DE | • „‹ Heute ›“ oben auf dem Bildschirm wurde direkt rechts neben das Datum verschoben, das am linken Rand steht. | ・画面の上の「‹ 今日 ›」を、左の端にある日付のすぐ右どなりに移しました。 | まだ（元を見ない逆翻訳の後） |
| it | • In alto sullo schermo, “‹ Oggi ›” è stato spostato subito a destra della data, che si trova all’estremità sinistra. | ・画面の上で、「‹ 今日 ›」を日付のすぐ右に移しました。日付はいちばん左の端にあります。 | まだ（元を見ない逆翻訳の後） |
| pt-BR | • No alto da tela, “‹ Hoje ›” foi movido para logo à direita da data, que fica no extremo esquerdo. | ・画面の上で、「‹ 今日 ›」を日付のすぐ右に移しました。日付はいちばん左の端にあります。 | まだ（元を見ない逆翻訳の後） |
| pt-PT | • No topo do ecrã, “‹ Hoje ›” foi movido para logo à direita da data, que fica no extremo esquerdo. | ・画面のいちばん上で、「‹ 今日 ›」を日付のすぐ右に移しました。日付はいちばん左の端にあります。 | まだ（元を見ない逆翻訳の後） |
| es-MX | • En la parte superior de la pantalla, “‹ Hoy ›” se movió justo a la derecha de la fecha, que está en el extremo izquierdo. | ・画面の上で、「‹ 今日 ›」が日付のすぐ右に移りました。日付はいちばん左の端にあります。 | まだ（元を見ない逆翻訳の後） |
| es-ES | • En la parte superior de la pantalla, “‹ Hoy ›” se ha movido justo a la derecha de la fecha, que está en el extremo izquierdo. | ・画面の上で、「‹ 今日 ›」が日付のすぐ右に移りました。日付はいちばん左の端にあります。 | まだ（元を見ない逆翻訳の後） |

### 元を見ない逆翻訳がまだの物（直した物の一覧）

直した Claude は日本語の元を読んで直しを書いたので、自分で訳し戻しても元を見ない逆翻訳になりません（記憶から元を消せない）。次の物は、R（日本語の元・契約・GLOSSARY・PROPOSALS・この節を読まない Claude）に訳の字だけを渡して訳し戻してもらい、判定の 2 役にかけるまで「まだ」です。

1. 新機能の文の行 1 (b)、11 組（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES。上の表の「直した訳」の列、`docs/i18n/back/store-1_4_1-b.md`）。R の逆翻訳は同じファイルの表に列を足して書く。
2. `SUPPORT.en.md` の「How do I zoom in and out?」の 2 段落目の 2 つ目の文と、`PROPOSALS_1_4_1.md` §3.1.2 の en の同じ文（役 W・A が上の「直した字」を入れた後。今のファイルはまだ前の字）。

本人の確認ページで並べ方 (b) の行を見せるのは 1 の判定の後、SUPPORT の英語を Web に出すのは 2 の判定の後です。

**済み（2026-11-22 02:5x、リード。Workflow wf_7c2ec0aa-063）**: 1 と 2 は、訳の字だけ（ファイルもツールも使わない Claude）で元を見ずに訳し戻し、別の Claude が判定した。**12 行とも ○**（1 の 11 組と、2 の英文 1 つ）。2 の直した字は、リードが `SUPPORT.en.md` と `PROPOSALS_1_4_1.md` §3.1.2 に入れた（「On a narrow screen (a narrow iPad window, or iPhone in portrait except on the inner screen of iPhone Duo), this button is at the left of the second row (the Day, Week, Month and Year switch).」）。逆翻訳は「狭い画面（iPad の幅の狭いウィンドウ、または縦向きの iPhone。ただし iPhone Duo の内側の画面は除く）では、このボタンは2段目（日・週・月・年の切り替え）の左側にあります。」で、except が縦の iPhone だけにかかる。1 の逆翻訳の表は `docs/i18n/back/store-1_4_1-b.md` の最後の節。

### 全部の表（アプリの 11 キー、99 件）

同じ逆翻訳で同じ注の言語は 1 行にまとめました。「全部」は 9 言語です。逆翻訳の（ ）は R の注です。判定は判定の 2 役の × でない行を ○ と書きました（上の初めの点）。

| キー | 元の日本語 | 言語 | 逆翻訳（元を見ない） | 判定 | 注（直した Claude） |
| --- | --- | --- | --- | --- | --- |
| `header.zoomReset.spoken` | 等倍に戻す | en | ズームをリセット | ○ | 押すと等倍に戻る同じボタンの、英語の画面のふつうの名前（契約 §8.1 の案の Reset Zoom。GLOSSARY §5）。押した後の大きさは言わないが、ボタンの読み上げの名前なので足りる |
| `header.zoomReset.spoken` | 等倍に戻す | zh-Hans・zh-Hant・ko | 元の大きさに戻す | ○ | 「元の大きさ（元のサイズ）」は GLOSSARY §5 の等倍の語。「戻す」「戻る」は名前の形の差。「実際の大きさ」「合わせる」の語は無い |
| `header.zoomReset.spoken` | 等倍に戻す | fr | 元のサイズに戻る | ○ | 「元の大きさ（元のサイズ）」は GLOSSARY §5 の等倍の語。「戻す」「戻る」は名前の形の差。「実際の大きさ」「合わせる」の語は無い |
| `header.zoomReset.spoken` | 等倍に戻す | de | 元のサイズに戻す（リセットする） | ○ | 「元の大きさ（元のサイズ）」は GLOSSARY §5 の等倍の語。「戻す」「戻る」は名前の形の差。「実際の大きさ」「合わせる」の語は無い |
| `header.zoomReset.spoken` | 等倍に戻す | es・it・pt-BR | 元の大きさに戻る | ○ | 「元の大きさ（元のサイズ）」は GLOSSARY §5 の等倍の語。「戻す」「戻る」は名前の形の差。「実際の大きさ」「合わせる」の語は無い |
| `settings.hand.header` | 利き手 | en・zh-Hans・zh-Hant・fr・de・es・it・pt-BR | 利き手 | ○ | 同じ |
| `settings.hand.header` | 利き手 | ko | 主に使う手 | ○ | 「主に使う手」は利き手のこと（GLOSSARY §5） |
| `settings.hand.right` | 右手 | 全部 | 右手 | ○ | 同じ |
| `settings.hand.left` | 左手 | 全部 | 左手 | ○ | 同じ |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | en | 「左手」を選ぶと、画面上部のボタンの並び順が左右逆になり、隠したツールバーの丸いボタンが右下に移ります。紙とあなたの手書きはそのままです。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | zh-Hans | 「左手」を選ぶと、画面上部のボタンの並びが左右逆になり、ツールバーをしまったときの丸いボタンが右下に移ります。紙と手書きの内容はそのまま変わりません。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | zh-Hant | 「左手」を選ぶと、画面上端のボタンの並びが左右逆になり、ツールバーをしまったときの丸いボタンが右下に移ります。紙と手書きの内容はそのまま変わりません。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | ko | 「左手」を選ぶと、画面上部のボタンの順番が左右逆に変わり、隠したツールバーの丸いボタンが右下に移ります。紙と手書きはそのままです。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | fr | 「左手」を選ぶと、画面上部のボタンの順序が左右逆になり、最小化した（縮めた）ツールバーの丸いボタンが右下に移ります。紙と、あなたが書いたものはそのままです。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | de | 「左手」を選ぶと、画面上部のボタンが左右逆に並び、しまった（脇へ置いた）ツールバーの丸いボタンが右下へ移ります。紙とあなたの手書きは変わりません。 | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | es | 「左手」を選ぶと、画面上部のボタンの並び順が左右逆になり、隠したツールバーの丸いボタンが右下の隅に移ります。紙と、書いたものは変わりません。（「oculta」は「隠れた・隠した」の意味。敬語の usted で呼びかけている） | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | it | 「左手」を選ぶと、画面の上のほうにあるボタンの並び順が左右逆になり、縮めた（小さくした）ツールバーの丸いボタンが右下に移ります。紙と、あなたが書いたものはそのままです。（「ridotta」は「縮小した・小さくした」の意味。敬語の Lei で呼びかけている） | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `settings.hand.footer` | 左手にすると、画面の上のボタンの並びが左右逆になり、しまったツールバーの丸いボタンが右下へ移ります。紙と書いた文字はそのままです。 | pt-BR | 「左手」を選ぶと、画面上部のボタンの並び順が左右逆になり、隠したツールバーの丸いボタンが右下の隅へ行きます。紙と、あなたが書いたものは変わりません。（「oculta」は「隠れた・隠した」の意味。você で呼びかけている） | ○ | 「しまった」が「隠した」「しまったときの」「縮めた」「脇へ置いた」になるのは、各言語の今のアプリの、しまうの語（GLOSSARY §4・§5）。「書いた文字」は「手書き」「書いたもの」。抜けた事実も、元に無い事実も無い |
| `toolbar.grip.spoken` | ツールバーを動かす | en・zh-Hans・zh-Hant・fr・de | ツールバーを移動 | ○ | 同じ（「移動」「動かす」「移す」の差） |
| `toolbar.grip.spoken` | ツールバーを動かす | ko | ツールバーを移す | ○ | 同じ（「移動」「動かす」「移す」の差） |
| `toolbar.grip.spoken` | ツールバーを動かす | es・it・pt-BR | ツールバーを動かす | ○ | 同じ（「移動」「動かす」「移す」の差） |
| `toolbar.grip.hint` | 上下左右の端へ移せます | en | 上・下・左・右の端に動かせます | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | zh-Hans・zh-Hant | 上下左右の端に移動できます | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | ko | 上、下、左、右の端に移せます | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | fr | 画面の上・下・左・右の端へ動かせます（主語はないが、女性形の語尾からツールバーのこととわかる） | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | de | 上・下・左・右の端へ動かせます | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | es | 上・下・左・右の端に動かせます（「画面の」とは書いていない） | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | it | 画面の上・下・左・右の端に動かせます | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.grip.hint` | 上下左右の端へ移せます | pt-BR | 上・下・左・右の端に動かせます（「movida」は女性形で、ツールバー（a barra）を指すと読める。「画面の」とは書いていない） | ○ | 「画面の」の有無の差。元も「上下左右の端」で、comment は画面の端 |
| `toolbar.moveTo.top` | 上へ移す | en・fr | 上へ移動 | ○ | 元も「上へ移す」で、端までとは言っていない（読み上げの操作の名前） |
| `toolbar.moveTo.top` | 上へ移す | zh-Hans | 上部へ移動 | ○ | 元も「上へ移す」で、端までとは言っていない（読み上げの操作の名前） |
| `toolbar.moveTo.top` | 上へ移す | zh-Hant | 上端へ移動 | ○ | 元も「上へ移す」で、端までとは言っていない（読み上げの操作の名前） |
| `toolbar.moveTo.top` | 上へ移す | ko | 上へ移す | ○ | 元も「上へ移す」で、端までとは言っていない（読み上げの操作の名前） |
| `toolbar.moveTo.top` | 上へ移す | de | 上へ（動詞なし。「端」の語もない） | ○ | 今の `toolbar.moveEdge.*`（Nach unten links）と同じ、動詞の無い形（GLOSSARY §5） |
| `toolbar.moveTo.top` | 上へ移す | es・it・pt-BR | 上へ動かす（端までとは書いていない） | ○ | 元も「上へ移す」で、端までとは言っていない（読み上げの操作の名前） |
| `toolbar.moveTo.bottom` | 下へ移す | en・fr | 下へ移動 | ○ | 元も「下へ移す」で、端までとは言っていない |
| `toolbar.moveTo.bottom` | 下へ移す | zh-Hans・zh-Hant | 下部へ移動 | ○ | 元も「下へ移す」で、端までとは言っていない |
| `toolbar.moveTo.bottom` | 下へ移す | ko | 下へ移す | ○ | 元も「下へ移す」で、端までとは言っていない |
| `toolbar.moveTo.bottom` | 下へ移す | de | 下へ（動詞なし。「端」の語もない） | ○ | 今の `toolbar.moveEdge.*` と同じ、動詞の無い形 |
| `toolbar.moveTo.bottom` | 下へ移す | es・it・pt-BR | 下へ動かす（端までとは書いていない） | ○ | 元も「下へ移す」で、端までとは言っていない |
| `toolbar.moveTo.left` | 左へ移す | en・fr | 左へ移動 | ○ | 元も「左へ移す」で、端までとは言っていない |
| `toolbar.moveTo.left` | 左へ移す | zh-Hans・zh-Hant | 左側へ移動 | ○ | 元も「左へ移す」で、端までとは言っていない |
| `toolbar.moveTo.left` | 左へ移す | ko | 左へ移す | ○ | 元も「左へ移す」で、端までとは言っていない |
| `toolbar.moveTo.left` | 左へ移す | de | 左へ（動詞なし。「端」の語もない） | ○ | 今の `toolbar.moveEdge.*` と同じ、動詞の無い形 |
| `toolbar.moveTo.left` | 左へ移す | es・it・pt-BR | 左へ動かす（端までとは書いていない） | ○ | 元も「左へ移す」で、端までとは言っていない |
| `toolbar.moveTo.right` | 右へ移す | en・fr | 右へ移動 | ○ | 元も「右へ移す」で、端までとは言っていない |
| `toolbar.moveTo.right` | 右へ移す | zh-Hans・zh-Hant | 右側へ移動 | ○ | 元も「右へ移す」で、端までとは言っていない |
| `toolbar.moveTo.right` | 右へ移す | ko | 右へ移す | ○ | 元も「右へ移す」で、端までとは言っていない |
| `toolbar.moveTo.right` | 右へ移す | de | 右へ（動詞なし。「端」の語もない） | ○ | 今の `toolbar.moveEdge.*` と同じ、動詞の無い形 |
| `toolbar.moveTo.right` | 右へ移す | es・it・pt-BR | 右へ動かす（端までとは書いていない） | ○ | 元も「右へ移す」で、端までとは言っていない |

### 全部の表（新機能の文、11 組 × 5 行）

R の控えの訳の字が、今の `whatsnew.txt` の字と同じことを機械で照らしました（55 行とも同じ。fr-FR の行 1 (a) と行 3 は、R の控え `store-1_4_1-en.md` の « » の内側が普通の空白で、ファイルは U+00A0。違いはその空白だけで、字は同じ）。行 1 (b) は上の「× と直し」の表です。

| 行 | 元の日本語（`source-ja`） | ロケール | 逆翻訳（元を見ない） | 判定 | 注（直した Claude） |
| --- | --- | --- | --- | --- | --- |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | en-US（en-GB・en-AU・en-CA も） | ・画面上部の「‹ Today（今日） ›」を左端に移し、その右に日付を置きました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い。R の注: 虫めがねのボタン（等倍）も一緒に動いたのかは、この行からは分かりません |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | zh-Hans | ・画面上部の「‹ 今日 ›」を左端に移し、日付はその右に並ぶようになりました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | zh-Hant | ・画面上端の「‹ 今日 ›」を左端に移し、日付はその右に並ぶようになりました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | ko | ・画面上部の「‹ 今日 ›」を左端に移して、日付をその右に置きました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | fr-FR（fr-CA も） | ・画面上部で「‹ 今日 ›」（Auj.＝aujourd’hui の略）をいちばん左へ移し、日付がその右に出るようになりました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い。R の注: 「Auj.」は略語ですが、フランス語の読み手にはすぐ分かります |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | de-DE | ・画面上部の「‹ 今日 ›」を左端へ移し、日付はその右に来るようになりました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | it | ・画面の上部で、「‹ 今日 ›」をいちばん左の端に移し、日付はその右に出るようになりました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | pt-BR | ・画面の上部で、「‹ 今日 ›」をいちばん左の端に移し、日付はその右に置きました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | pt-PT | ・画面のいちばん上で、「‹ 今日 ›」をいちばん左の端に移し、日付はその右に置きました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | es-MX | ・画面の上部で、「‹ 今日 ›」がいちばん左の端に移り、日付はその右に置かれました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 1 (a) | ・画面の上の「‹ 今日 ›」を左の端に移し、日付をその右に並べました。 | es-ES | ・画面の上部で、「‹ 今日 ›」がいちばん左の端に移り、日付はその右に置かれました。 | ○ | 同じ。R の注（en）の「等倍のボタンも一緒に動いたかは分からない」は、元の行 1 (a) にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | en-US（en-GB・en-AU・en-CA も） | ・拡大や縮小をした後、ボタン 1 つで、拡大も縮小もしていない元の大きさに戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い。R の注: どのボタンか・どこにあるかは書いていません |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | zh-Hans | ・拡大や縮小をした後、ボタン一つだけで、拡大も縮小もしていない元の大きさに戻せるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | zh-Hant | ・拡大や縮小をした後、ボタン一つだけで、拡大も縮小もしていない元の大きさに戻せるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | ko | ・拡大・縮小した後に、ボタン一つで、拡大も縮小もしていない元の大きさに戻せるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | fr-FR（fr-CA も） | ・拡大や縮小をした後、ボタン 1 つで、ページが拡大も縮小もされていない元のサイズに戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | de-DE | ・拡大や縮小をした後、ボタン 1 つで元のサイズ（拡大も縮小もしていない状態）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い。R の注: 「Originalgröße」は単独だと「原寸」とも読めますが、かっこの言い添えで取り違えはありません |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | it | ・拡大や縮小をした後、ボタンひとつで元の大きさ（ページが拡大も縮小もされていない大きさ）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | pt-BR | ・拡大や縮小をした後、ボタンひとつで元の大きさ（ページが拡大も縮小もされていない大きさ）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | pt-PT | ・拡大や縮小をした後、ボタンひとつで元の大きさ（ページが拡大も縮小もされていない大きさ）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | es-MX | ・拡大や縮小をした後、ボタンひとつで元の大きさ（ページが拡大も縮小もされていない大きさ）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで、拡大も縮小もしていないもとの大きさ（等倍）に戻せるようになりました。 | es-ES | ・拡大や縮小をした後、ボタンひとつで元の大きさ（ページが拡大も縮小もされていない大きさ）に戻れるようになりました。 | ○ | 「等倍」は「拡大も縮小もしていない元の大きさ」と言い添えた形で、どのロケールも同じ。どのボタンかは元にも無い |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | en-US（en-GB・en-AU・en-CA も） | ・設定に「利き手」を加えました。「左手」を選ぶと、画面上部のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」。R の注: 丸いボタンが右下へ移ることは書いていません（アプリの説明の文には書いてあります） |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | zh-Hans | ・「設定」に「利き手」を新しく加えました。「左手」を選ぶと、画面上部のボタンの並びが左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | zh-Hant | ・「設定」に「利き手」を新しく加えました。「左手」を選ぶと、画面上端のボタンの並びが左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | ko | ・設定に「主に使う手」を加えました。「左手」を選ぶと、画面上部のボタンの順番が左右逆に変わります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | fr-FR（fr-CA も） | ・設定に「利き手」の欄を加えました。「左手」を選ぶと、画面上部のボタンの順序が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | de-DE | ・設定に「利き手」の欄ができました。「左手」を選ぶと、画面上部のボタンが左右逆に並びます。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」。R の注: 「Dominante Hand」はやや専門的（医学やスポーツの言い方）な響きですが、意味は「利き手」ではっきりしています。「seitenverkehrt」は「鏡に映したように左右逆」の語で、並びが逆になると読めます（ボタンの絵まで反転すると取る人は少ないと思います） |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | it | ・設定に「利き手」の項目が加わりました。「左手」を選ぶと、画面の上部のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | pt-BR | ・「設定」に「利き手」の項目が加わりました。「左手」を選ぶと、画面上部のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | pt-PT | ・「設定」に「利き手」の項目が加わりました。「左手」を選ぶと、画面のいちばん上のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | es-MX | ・「設定」に「利き手」の項目が加わりました。「左手」を選ぶと、画面上部のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 3 | ・設定に「利き手」を足しました。「左手」にすると、画面の上のボタンの並びが左右逆になります。 | es-ES | ・「設定」に「利き手」の項目が加わりました。「左手」を選ぶと、画面上部のボタンの並び順が左右逆になります。 | ○ | 「利き手」「左手」はアプリの `settings.hand.header`・`settings.hand.left` と同じ字（ko の「主に使う手」も同じ）。「足した」が「加えた」「欄ができた」 |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | en-US（en-GB・en-AU・en-CA も） | ・iPad では、指でツールバーを上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差）。R の注: 「edge」は画面の端と読むのが自然です。Apple Pencil では動かないことまでは書いていません |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | zh-Hans | ・iPad では、指でツールバーを上下左右の端に移せるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | zh-Hant | ・iPad では、指でツールバーを上下左右の端に移せるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | ko | ・iPad では、指でツールバーを上・下・左・右の端に移せるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | fr-FR（fr-CA も） | ・iPad では、指でツールバーを画面の上・下・左・右の端へ動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | de-DE | ・iPad では、指でツールバーを上・下・左・右の端へ動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | it | ・iPad では、指でツールバーを画面の上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | pt-BR | ・iPad では、指でツールバーを画面の上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | pt-PT | ・iPad では、指でツールバーを画面の上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | es-MX | ・iPad では、指でツールバーを画面の上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 行 4 | ・iPad では、ツールバーを指で上下左右の端へ動かせるようになりました。 | es-ES | ・iPad では、指でツールバーを画面の上・下・左・右の端に動かせるようになりました。 | ○ | 同じ（「画面の」の有無の差） |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | en-US（en-GB・en-AU・en-CA も） | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | zh-Hans | 訳文は AI が作ったもので、まだその言語を母語とする人の確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | zh-Hant | 訳文は AI で作ったもので、まだその言語を母語とする人の校閲を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | ko | 翻訳は AI で作ったもので、まだネイティブの確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | fr-FR（fr-CA も） | 翻訳は AI で作ったもので、まだ母語話者の校閲を受けていません。誤りをお知らせください。 | ○ | 1.4 と同じ字。R の注: 「Signalez-nous les erreurs.」は「どうぞ」に当たる語のない命令形で、少し素っ気なく聞こえます。「locuteurs natifs」は男性形を総称に使う形です |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | de-DE | 翻訳は AI で作られ、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字。R の注: 「Muttersprachlern」は男性形を総称に使う形です（ドイツ語ではふつうの言い方） |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | it | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせくださるようお願いします。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | pt-BR | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | pt-PT | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | es-MX | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りを見つけたらお知らせください。 | ○ | 1.4 と同じ字 |
| 訳についての 1 行 | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | es-ES | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りを見つけたらお知らせください。 | ○ | 1.4 と同じ字 |

### 機械で照らしたこと

- アプリの 11 キーの `docs/i18n/back/<言語>.json` の `text` は、9 言語とも今の `tools/l10n/translations/<言語>.json` の字と同じです（R が訳し戻した字が、そのまま入っている）。
- 新機能の文の「利き手」「左手」は、11 組ともアプリの `settings.hand.header`・`settings.hand.left` の訳と同じ字、行 1 の「今日」は `header.today` の訳と同じ字です（pt-PT はアプリの pt-BR の語）。行 1 (b) の 11 組も同じです。
- K-8 の句（古い版の端末での見え方）は、11 組の 5 行と行 1 (b) のどれにもありません（契約 §5.2）。
- 字数（L-9 の数え方）: 既定（行 1 (a)）で en-US 565・zh-Hans 176・zh-Hant 176・ko 274・fr-FR 678・de-DE 691・it 703・pt-BR 643・pt-PT 629・es-MX 677・es-ES 691。行 1 (b) にすると en-US 593・zh-Hans 178・zh-Hant 177・ko 273・fr-FR 685・de-DE 688・it 706・pt-BR 639・pt-PT 626・es-MX 687・es-ES 696。どれも 4,000 字に入ります。
- 行 1 (b) にした 11 のファイルを一度作業ツリーに置いて `lint.py` を走らせ、L-9 は ok でした。その後ファイルを (a) の字に戻し、11 のファイルの sha1 が前と同じことを確かめました（commit したのは (a) の字）。

### lint

この節の直しの後の字で、`build.py`（`Localizable.xcstrings` を作り直した。449 キー）、`build.py --check`・`lint.py`（L-1〜L-14）・`baseline.py --check` は 4 つとも終了 0 です（`baseline.py` は 9cbc3c9 の 516 字のまま。L-12 の字の幅の目安の警告は 58 件で、1.3 の 12 と同じ数。1.4.1 の 11 キーの警告はありません。11 キーのうち画面に出るのは利き手の見出し・選び・脚注だけで、`maxEm` はありません）。

`Localizable.xcstrings` を HEAD（796bff1）の字と JSON で比べました。キーの足し引きは無く、変わったのは 1.4.1 の 4 キーの、上の 15 の訳だけです（`settings.hand.footer` の de・es・fr・ko・pt-BR・zh-Hans・zh-Hant、`toolbar.grip.hint` の fr・it・zh-Hans・zh-Hant、`toolbar.moveTo.bottom`・`toolbar.moveTo.top` の zh-Hans・zh-Hant）。ほかの 7 キーは D1 の字のままで、11 キーの外は 1 字も変わっていません。ja の字・comment・`jaSha1` も変わっていません。

## 15. 1.4.1 の店と Web の文の直し（本人の 11/22 の直しの後、2026-11-22）

元は契約の第 3 版 §16.9 です（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md)。本人の 11/22 の直し: 右手では「‹ 今日 ›」と等倍を右の端に、日と週の等倍は 1 ページの幅が画面の幅にちょうど合う大きさ）。替わった文は 3 つの所にあります。(1) 新機能の文の行 1（並び 案 B）と行 2（`docs/store/source-ja/whatsnew.txt`。W が契約の `>` の行から機械で写した。16f79a3）。(2) 審査メモの「What is new in 1.4.1」の 1・2（`docs/store/review-note.txt`。契約 §16.9 の英語そのまま。W）。(3) `docs/SUPPORT.en.md` の「How do I zoom in and out?」の 2 段落目の 1〜5 文目と、「How do I use it with my left hand?」の 2 文目（W。元は `docs/SUPPORT.md:153`・`:157`）。行 3・行 4・訳についての 1 行、審査メモの 3・4、SUPPORT のほかの文は替わっていないので、14 の判定が今も有効です。

- **訳**: X が書きました（e52f6b2）。11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt` の 1 行目と 2 行目だけです（11 × 2 = 22 行。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し）。行 2 は等倍を名詞で言わず、アプリの読み上げ（`header.zoomReset.spoken`。枝 `r141-w-x2` の 5c58e15 の字）と同じ「ズームを戻す」の動詞で書き、日と週・月と年の大きさをそのまま書きました。審査メモと SUPPORT の英語は W の字です。
- **元を見ない逆翻訳**: R が、X が用意した 30 行（新機能の文の 22 行・審査メモの 2 行・SUPPORT.en の 6 文）の訳の字だけを受け取って訳し戻しました（R へ渡す段取りはリードの Workflow。渡した字に日本語は無く、かなが 0 なのを X と FIX が機械で確かめた）。逆翻訳は `docs/i18n/back/store-1_4_1-fix.md` にあります。
- **判定**: 訳を書いた Claude とも R とも別の Claude 2 人（判定の 2 役。相談していない）が、30 行の訳と逆翻訳を、日本語の元・契約 §0・§8・§16・GLOSSARY（3c82210 の字に §16.9 の新しい等倍の定義を足したもの）・この文書の 14 と照らしました。判定 2 は、日本語の元の 6 つの所も、平たい言葉か・§16.9 の事実と合うかで見ました。**2 人の行は合わせて 60 行で、× は 0 でした。** △ は 2 つです（訳の行の 1 つと、日本語の元の 1 つ）。
- **この作業（FIX）**: 2 人の判定の全部（○・△・× と理由、ついでの気づき）を受け取り、△ と気づきを 1 つずつ契約・コードの枝・ファイルで確かめました。FIX は日本語の元を読んでいます。下の全部の表の注の列は、2 人の判定の理由を FIX がまとめたものです。
- **母語の人の確認ではありません。**
- **あとから足した 2 つ**（2026-11-22）: アプリの読み上げ `header.zoomReset.spoken` の訳し直し（9 行。契約 §16.9 の「アプリの文」）と、案 A の英語の 2 文（下の「元を見ない逆翻訳がまだの物」の 1）も、元を見ない逆翻訳と 2 人の判定にかけました。この節のいちばん下の 2 つの小見出し（「アプリの読み上げ `header.zoomReset.spoken` の訳し直し」「案 A の英語の 2 文」）に書きました。どちらも × 0 です。

### 結果

| 対象 | 行 | 判定 1 | 判定 2 | 直した後 |
| --- | --- | --- | --- | --- |
| 新機能の文の行 1（並び 案 B。11 組） | 11 | ○ 11 | ○ 11 | — |
| 新機能の文の行 2（11 組） | 11 | ○ 10・△ 1（pt-PT） | ○ 11 | 直さない（下の 1） |
| 審査メモの 1・2 | 2 | ○ 2 | ○ 2 | — |
| `SUPPORT.en.md` の 6 文 | 6 | ○ 6 | ○ 6 | — |
| **訳の行の計** | **30** | **○ 29・△ 1・× 0** | **○ 30・× 0** | **判定の後に替えた訳の行は 0** |
| 日本語の元（判定 2 だけ。行 1・行 2、審査メモの要約の 2 文、`SUPPORT.md:153`・`:157`） | 6 | — | ○ 5・△ 1（行 2） | 直さない（下の 2。リードが決める） |

どの行にも、次の誤りはありませんでした（2 人とも）: 左右の取り違え、月と年を「幅に合わせる」「元の大きさ」と言う形、月と年も幅に合うと読める形、画面の名前の取り違え。

### △ と気づきの扱い

| # | 誰の | 所 | 中身 | FIX が確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| 1 | 判定 1 の △ | pt-PT の行 2 | 「repor o zoom」は pt-PT の言い方で、pt-PT の人が使うアプリは pt-BR なので、読み上げの名前は「Redefinir o zoom」 | アプリの pt-BR の読み上げは「Redefinir o zoom」（`r141-w-x2` 5c58e15 の `tools/l10n/translations/pt-BR.json`）。行 2 の動詞はボタンの名前を引いた形ではない（ほかの言語も文の中の動詞）。pt-PT の店の文は pt-BR の写しにせずポルトガルの書き方で書く決まり（`docs/store/README.md` の「X への手引き」）。「repor」はポルトガルでふつうの「リセット」の動詞で、取り消し（Desfazer）とは別の語。R の逆翻訳は「ズームを元に戻せる」で、等倍に戻せるという元の意味と同じ | **直さない**（2 人とも直さなくてよいとした。直すと 1 行の逆翻訳と判定のやり直しが要る）。そろえるなら「agora pode redefinir o zoom com um único botão」 |
| 2 | 判定 2 の △（S-2） | ja・source-ja の行 2 の「月と年では開いたときの大きさに戻ります」 | 月と年も拡大を覚えるので、拡大を覚えた人がそのページを開くと拡大したまま開き、押すと縮む。「開いたときの大きさ」には戻らない。「初めて開いたとき」と書くと正しい | 契約 §16.3.6（月と年は今のまま `Bounds.open`。等倍は覚えた拡大を消し、次も開いたときの大きさで開く）と `SUPPORT.md:151`（拡大した大きさは種類ごとに覚える）のとおりで、判定 2 の読みは正しい。同じ言い方は契約 §16.9 の行そのもの、審査メモの英語の 2（「the size they open at」）と日本語の要約（「開いたときの大きさ」）にもある。SUPPORT の日本語・英語は「初めて開いたとき」「when you first opened it」で正しい。訳の 11 組は元に忠実 | **直さない**（× ではない。そう読めるのは、月と年の拡大を覚えた人が初めて押す 1 回だけで、押した後は正しい。行は契約 §16.9 が決めた字で、直すと ja・source-ja と 11 組を替え、11 行の逆翻訳と判定をやり直すことになる）。**リードが決める**。直すときの字と数は下 |
| 3 | 判定 1 の気づき | `SUPPORT.md:153` の 2 本の指の文 | 括弧の中で「初めて開いたとき」が 2 回続く。短くするなら「（初めて開いたときより小さくしたときは、その最初の大きさで開きます）」 | 誤りではない（同じ語を繰り返しているので、指すものが 1 通りにしか読めない）。英語は「at that first size」で、すでに短い形 | **直さない**（日本語だけの言い回しの好み。直すかはリードが決めてよい。直しても英語と訳は替わらない） |
| 4 | 判定 1 の気づき | `SUPPORT.md:151`・`SUPPORT.en.md:156`（今回替えていない 1 段落目） | 「縮めた大きさは覚えません」とあるが、日と週の等倍から少し縮めても、初めて開いたときより大きければ、その大きさを覚える。そろえるなら「縮めた大きさ（初めて開いたときより小さい大きさ）は覚えません」 | 覚えるのは初めて開いたときの大きさとの比で、1 より小さい比だけを捨てる（`TegakiKit/Sources/Layout/ZoomPolicy.swift` の `sanitizedRatio` と `AppSettings.setZoomRatio`。3c82210 で FIX が読んだ）。1.4 でも、2 倍から 1.5 倍に縮めるとその大きさを覚えたので、この文の「縮めた」は前から「初めて開いたときより小さくした」の意味で、1.4.1 で新しくずれたのではない。2 段落目の新しい 2 本の指の文の括弧が、正しい境目（初めて開いたとき）を書いている。契約 §16.9 の替える所に入っていない | **直さない**（英語の文も替えることになり、その逆翻訳と判定が要る）。入れるかはリードが決める |
| 5 | 判定 2 の気づき | `docs/store/README.md:64` | 「2 つ目の点は等倍の名詞を使わず」のすぐ後に「「等倍」は GLOSSARY の新しい語」とあり、食い違って読める | そのとおり。行 2 の訳は等倍を名詞で言っていない | **直した**: 「「等倍」の意味は GLOSSARY の新しい定義」（訳の行ではない） |
| 6 | 判定 2 の気づき | 行 2 の動詞 | X の読み上げの字の判定で語が替わったら、行 2 の動詞を照らし直す | 今は 8 言語とも同じ動詞（en resets the zoom = Reset Zoom、zh 重置缩放・重置縮放、ko 확대·축소를 재설정 = 확대·축소 재설정、fr réinitialiser le zoom、de den Zoom zurücksetzen、it reimpostare lo zoom、pt-BR redefinir o zoom、es restablecer el zoom）。pt-PT だけ repor（上の 1） | 記録だけ（`r141-w-x2` の判定で読み上げの字が替わったら、行 2 を直して逆翻訳と判定にかける）。**読み上げの判定は 2 人とも 9 行 ○ で、字は替わらなかったので、行 2 はこのまま**（下の「アプリの読み上げ `header.zoomReset.spoken` の訳し直し」） |
| 7 | 判定 2 の気づき | `docs/SUPPORT.md:7` の最終更新の日 | 公開の日に替える | 契約 §8.5 のとおり | 今は替えない |

**2 を直すときの字と数**（リードが直すと決めたとき）:

- ja・source-ja の行 2 を「…月と年では初めて開いたときの大きさに戻ります。」にする。字数（L-9）は ja 207 → 210、source-ja 252 → 255（「初めて」は 3 字。判定 2 の 209・254 は数え違い）。
- 11 組の行 2 に「初めて」にあたる語を足す（判定 2 の案: en when you first opened them、zh 首次打开时・首次開啟時、ko 처음 열었을 때、fr la première fois que vous les avez ouvertes、de beim ersten Öffnen、it la prima volta che le ha aperte、pt-BR quando você as abriu pela primeira vez、pt-PT quando as abriu pela primeira vez、es al abrirlas por primera vez）。そのときは en・zh・ko・it・pt・es に、fr の alors・de の dann にあたる「押すと」の語を足すとよい（今は「日と週はいつも幅に合う」とも読める並べ方で、元の日本語も同じ並べ方）。11 行の元を見ない逆翻訳と判定をやり直す。
- 審査メモも合わせるなら（`wc -c`、今 3,992）: 英語の 2 を「…go back to the size they first open at.」にすると 3,998 バイトで入る。日本語の要約にも「初めて」を足すと 4,001（要約だけ）・4,007（両方）で上限を超えるので、契約 §16.9 の決まりで英語の「The next page of that type opens at the same size.」を外す（両方を直して外すと 3,956）。英語の 2 を替えたら、その逆翻訳と判定もやり直す。

### 判定の後に替えた字

- **訳の行（新機能の文・審査メモの英語・SUPPORT.en）は 1 つも替えていません。** だから、この節の 30 行のために、もう一度の元を見ない逆翻訳と判定は要りません。
- `docs/store/README.md:64`: 上の 5 の直しと、「元を見ない逆翻訳と判定は…節 15 で受ける（まだ）」を済みに。`:96`（審査メモ）の「1・2（と案 A の 1）はやり直す」を、1・2 は済み・案 A の 1 はまだ、に。
- `docs/store/PROPOSALS_1_4_1.md`: 頭の書きと §1.0・§1.4・§2.4・§3.1・§3.2 の「逆翻訳と判定はまだ・やり直す」を、30 行は済み（× 0）・案 A の英語はまだ、に（案の文の字は替えていない）。
- あとで（2026-11-22）、案 A の英語の 2 文を R と判定にかけ（× 0。この節の下の「案 A の英語の 2 文」）、`docs/store/README.md:96` と PROPOSALS §2.4・§3.2 の「案 A の 1（英文）はまだ」を済みにしました。案の文の字は替えていません。

### 元を見ない逆翻訳がまだの物

直した Claude（FIX）は日本語の元を読んだので、自分で訳し戻しても元を見ない逆翻訳になりません。次の物は、R に訳の字だけを渡して訳し戻してもらい、判定の 2 役にかけるまで「まだ」です（リードがかける）。

1. **案 A の英語の 2 文**: 審査メモの案 A の 1（[PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) §2.1 の「1. ‹ Today › and the 1× button (a magnifying glass with "1") are now at the right end of the header, with the date just before them (on narrow screens, 1× ends the second row). Settings > Dominant Hand > Left Hand reverses this order.」）と、左手の FAQ の 2 文目の案 A（§3.2 の「The order of the buttons at the top of the screen is reversed from left to right: “‹ Today ›” and the Reset Zoom button move to the left end, and ⚙ (Settings) to the right end.」）。R に渡した 30 行に入っていませんでした（X の範囲の外）。PROPOSALS §2.4・§3.2 は確認ページで両方の案を見せると決めているので、確認ページの前に要ります。**済み（2026-11-22）**: R が元を見ずに訳し戻し、判定の 2 人とも 2 行 ○（× 0）。判定の後に替えた字はありません。下の「案 A の英語の 2 文」。
2. **案 A の行 1 の 11 組の訳**: 本人が案 A を選んだときだけ作る（契約 §16.9）。まだ作っていません。作ったら 11 行を R と判定にかけます。
3. 上の 1（pt-PT）・2（S-2）を、リードが直すと決めたときの行（pt-PT は 1 行、S-2 は 11 行と審査メモの英語の 2）。

### 全部の表（新機能の文、11 組 × 2 行）

訳の字は `docs/i18n/back/store-1_4_1-fix.md` にあります。注の列は 2 人の判定の理由を FIX がまとめたものです。

| 行 | 元の日本語（`source-ja`） | ロケール | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | en-US（en-GB・en-AU・en-CA も） | • 画面上部の「‹ 今日 ›」を右端に移し、日付を左端に置きました。 | ○ | ○ | 右の端・左の端とも正しい向き。「the right end」は前の行 1 (a) の「the left end」と同じ形（14 で ○）。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | zh-Hans | • 画面上部の「‹ 今日 ›」を右端に移動し、日付は左端に配置しました。 | ○ | ○ | 右端・左端とも正しい向き。「屏幕顶部」は行 3 と同じ語。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | zh-Hant | • 画面上部の「‹ 今日 ›」を右端に移動し、日付は左端に配置しました。 | ○ | ○ | 右端・左端とも正しい向き。「螢幕頂端」は行 3 と同じ語。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | ko | • 画面上部の「‹ 今日 ›」を右端に移し、日付を左端に置きました。 | ○ | ○ | 右の端・左の端とも正しい向き。助詞（을）も合っている。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | fr-FR（fr-CA も） | • 画面の上部で、「‹ 今日 ›」がいちばん右に移動し、日付がいちばん左に表示されるようになりました。 | ○ | ○ | いちばん右・いちばん左とも正しい向き。「Auj.」はアプリの `header.today` の字。« » の内側は U+00A0 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | de-DE | • 画面上部の「‹ 今日 ›」が右端に移動し、日付は左端に表示されるようになりました。 | ○ | ○ | 右の端・左の端とも正しい向き。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | it | • 画面の上部で、「‹ 今日 ›」が右端に移動し、日付は左端に表示されるようになりました。 | ○ | ○ | 右の端・左の端とも正しい向き。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | pt-BR | • 画面の上部で、「‹ 今日 ›」が右端に移動し、日付は左端に置かれました。 | ○ | ○ | 右の端・左の端とも正しい向き。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | pt-PT | • 画面の上部で、「‹ 今日 ›」が右端に移動し、日付は左端に置かれました。 | ○ | ○ | 右の端・左の端とも正しい向き。「Hoje」はアプリの pt-BR の `header.today` の字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | es-MX | • 画面の上部で、「‹ 今日 ›」が右端に移動し、日付は左端に置かれました。 | ○ | ○ | 右の端・左の端とも正しい向き。「今日」はアプリの `header.today` と同じ字 |
| 行 1 | ・画面の上の「‹ 今日 ›」を右の端に移し、日付を左の端に置きました。 | es-ES | • 画面の上部で、「‹ 今日 ›」が右端に移動し、日付は左端に置かれました。 | ○ | ○ | 右の端・左の端とも正しい向き。「今日」はアプリの `header.today` と同じ字 |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | en-US（en-GB・en-AU・en-CA も） | • 拡大・縮小したあと、ボタン一つで拡大・縮小を元に戻せるようになりました。日と週のページでは、1日分または1週間分のページが画面の幅にぴったり収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | 「fits」は日と週の働きを言う動詞で、等倍やボタンの名前ではない（月と年には使っていない。GLOSSARY の「en に Fit を使わない」は名前の決まり）。逆翻訳の「元に戻せる」は resets the zoom を訳し戻した字で、取り消し（Undo）の意味ではない |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | zh-Hans | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日ページと週ページでは、1日または1週間のページの幅が画面の幅とちょうど同じになり、月ページと年ページでは、開いたときの大きさに戻ります。 | ○ | ○ | 「重置缩放」はアプリの読み上げと同じ字。「正好与屏幕宽度相同」で、合わせるの語（适合）は使っていない。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | zh-Hant | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日ページと週ページでは、1日または1週間のページの幅が画面の幅とちょうど同じになり、月ページと年ページでは、開いたときの大きさに戻ります。 | ○ | ○ | 「重置縮放」はアプリの読み上げと同じ字。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | ko | • 拡大・縮小したあと、ボタン一つで拡大・縮小をリセットできるようになりました。日ページと週ページでは1日または1週間のページの幅が画面の幅にぴったり合い、月ページと年ページでは開いたときの大きさに戻ります。 | ○ | ○ | 「딱 맞고」は動詞で、名前の「맞춤」ではない。「연」はアプリの切り替えの字と同じ。頭の「확대·축소」が 2 回出るのは前の行 2 と同じ形 |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | fr-FR（fr-CA も） | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、そのとき1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | 3 つの文に分けたが、「alors」で押した後のことと分かる。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | de-DE | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、そのとき1日または1週間のページの幅が画面の幅とちょうど同じになります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | 「dann」で押した後のことと分かる。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | it | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | Lei の形。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | pt-BR | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | 日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | pt-PT | • 拡大または縮小したあと、ボタン一つでズームを元に戻せるようになりました。日と週のページでは、1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | △ | ○ | 判定 1 の △: 「repor o zoom」はポルトガルでふつうの「リセット」の動詞で、取り消し（Desfazer）ではない。pt-PT の端末の読み上げは pt-BR の「Redefinir o zoom」で動詞が違うが、行 2 はボタンの名前を引いていない。2 人とも直さなくてよいとした（下の「△ と気づきの扱い」の 1） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | es-MX | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | es-MX と es-ES は同じ字（前の版の行 2 も同じ）。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |
| 行 2 | ・拡大・縮小した後に、ボタン 1 つで等倍に戻せるようになりました。日と週では 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年では開いたときの大きさに戻ります。 | es-ES | • 拡大または縮小したあと、ボタン一つでズームをリセットできるようになりました。日と週のページでは、1日または1週間のページが画面の幅ちょうどに収まります。月と年のページは、開いたときの大きさに戻ります。 | ○ | ○ | es-MX と同じ字。日と週だけが幅に合い、月と年は開いたときの大きさ（月と年を幅に合わせる・「元の大きさ」と言う形は無い） |

### 全部の表（審査メモの英語と SUPPORT.en）

| 所 | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| `review-note.txt` の「What is new in 1.4.1」の 1 | （意味の元）日本語の要約の 1 つ目の文「左上に日付、右上に「‹ 今日 ›」と等倍のボタン（設定 › 利き手 › 左手 で逆）。」と、契約 §16.2 の狭い 2 段目 [切り替え][等倍] | 1. The date is now at the left end of the header, and ‹ Today › and the 1× button (a magnifying glass with "1") are at the right end (on narrow screens, 1× ends the second row). Settings > Dominant Hand > Left Hand reverses this order. | 1. 日付は見出しの帯（ヘッダー）の左端に移り、‹ 今日 › と 1× ボタン（「1」の入った虫めがね）は右端に来ました（幅の狭い画面では、1× は2段目のいちばん最後に来ます）。設定 > 利き手 > 左手 にすると、この並びが逆になります。 | ○ | ○ | 契約 §16.9 の字と 1 字も違わない。§16.2 の狭い 2 段目 [切り替え][等倍] と合う（「1× ends the second row」）。日本語の要約の 1 つ目の文と同じ意味 |
| `review-note.txt` の「What is new in 1.4.1」の 2 | （意味の元）日本語の要約の 2 つ目の文「等倍は、日と週では 1 日・1 週の幅を画面の幅ちょうどに、月と年では開いたときの大きさにします。」と、契約 §16.3.4（次に開く同じ種類も同じ大きさ） | 2. 1× resets the zoom: on day and week pages, one day or one week fits the screen width exactly; month and year pages go back to the size they open at. The next page of that type opens at the same size. | 2. 1× で拡大・縮小がリセットされます。日と週のページでは1日または1週間が画面の幅にぴったり収まり、月と年のページは開いたときの大きさに戻ります。その種類の次のページも同じ大きさで開きます。 | ○ | ○ | §16.3.1・§16.3.4・§16.3.6 と合う。最後の「The next page of that type opens at the same size.」は日本語の要約に無いが、§16.9 が要約には足さないと決めた文。審査メモは 3,992 バイト |
| `SUPPORT.en.md:158`（How do I zoom in and out? の 2 段落目）の 1 文目 | `SUPPORT.md:153` の 1・2 文目: 右上の「‹ 今日 ›」のとなりにある、虫めがねに「1」の印のボタン（等倍）を押すと、すぐ等倍に戻ります（1.4.1 から）。日と週のページでは 1 日・1 週のページの幅が画面の幅にちょうど合い、月と年のページではそのページを初めて開いたときの大きさになります。 | Tap the button showing a magnifying glass with “1” (Reset Zoom), next to “‹ Today ›” at the top right, to reset the zoom at once (from version 1.4.1): on day and week pages, one day's or one week's page fits the width of the screen exactly; on month and year pages, the page goes back to the size it had when you first opened it. | 右上の「‹ 今日 ›」の隣にある、「1」の入った虫めがねのボタン（ズームをリセット）をタップすると、拡大・縮小を一度でリセットできます（バージョン 1.4.1 から）。日と週のページでは1日分または1週間分のページが画面の幅にぴったり収まり、月と年のページでは最初に開いたときの大きさに戻ります。 | ○ | ○ | 右上で案 B と合う。「(Reset Zoom)」は en の読み上げの字。「at once」は「すぐ」とも「一度で」とも読めるが、どちらでも正しい |
| `SUPPORT.en.md:158` の 2 文目 | `SUPPORT.md:153` の 3 文目: 幅の狭い画面（iPhone の縦と iPad の細い窓。iPhone Duo の開いた画面は除く）では、このボタンは 2 段目（日・週・月・年の切り替え）の右にあります。 | On a narrow screen (a narrow iPad window, or iPhone in portrait except on the inner screen of iPhone Duo), this button is at the right of the second row (the Day, Week, Month and Year switch). | 幅の狭い画面（iPad の幅の狭いウインドウ、または縦向きの iPhone。ただし iPhone Duo の内側の画面は除く）では、このボタンは2段目（日・週・月・年の切り替え）の右にあります。 | ○ | ○ | §16.2 と合う。except は縦の iPhone だけにかかる（14 で直した形のまま） |
| `SUPPORT.en.md:158` の 3 文目 | `SUPPORT.md:153` の 4 文目: 設定 › 利き手 で「左手」にしているときは、左上（幅の狭い画面では 2 段目の左）にあります。 | When “Left Hand” is chosen in the App's Settings > Dominant Hand, it is at the top left (on a narrow screen, at the left of the second row). | アプリの 設定 > 利き手 で「左手」を選んでいるときは、左上にあります（幅の狭い画面では2段目の左）。 | ○ | ○ | 左手では左上、狭い画面では 2 段目の左（§16.2） |
| `SUPPORT.en.md:158` の 4 文目 | `SUPPORT.md:153` の 5 文目: 等倍に戻すと、次に開く同じ種類のページも、アプリを開き直したときも、等倍で開きます。 | After you reset the zoom, pages of the same type keep opening that way, even after you reopen the App. | ズームをリセットすると、その後も同じ種類のページはその大きさで開きます。アプリを開き直しても変わりません。 | ○ | ○ | 元と同じ意味 |
| `SUPPORT.en.md:158` の 5 文目（2 本の指の文。W が足した） | `SUPPORT.md:153` の 6 文目: 2 本の指で大きさを変えると、次からは等倍ではなく、その大きさで開きます（初めて開いたときより小さくしたときは、初めて開いたときの大きさで開きます）。 | If you then change the size with two fingers, they open at the new size instead (or, if you made it smaller than the size the page had when you first opened it, at that first size). | そのあと2本の指で大きさを変えると、今度はその新しい大きさで開きます（ただし、最初に開いたときの大きさより小さくした場合は、その最初の大きさで開きます）。 | ○ | ○ | §16.3.4 と合う（つまむと比を覚えて等倍の印を消す。1 より小さい比は覚えない）。1 段落目の「縮めた大きさは覚えない」とも食い違わない（下の「△ と気づきの扱い」の 4） |
| `SUPPORT.en.md:162`（How do I use it with my left hand?）の 2 文目 | `SUPPORT.md:157` の 2 文目: 画面の上のボタンの並びが左右逆になり、「‹ 今日 ›」と等倍のボタンが左の端に、日付が右の端に移ります。 | The order of the buttons at the top of the screen is reversed from left to right: “‹ Today ›” and the Reset Zoom button move to the left end, and the date to the right end. | 画面上部のボタンの並びが左右逆になります。「‹ 今日 ›」とズームをリセットするボタンが左端に、日付が右端に移ります。 | ○ | ○ | 左右が合っている |

### 機械で照らしたこと

FIX が e52f6b2 の上で、python で照らしました（2 人の判定も同じことを照らしている）。

- R に渡した 30 行は、commit のファイルの字と 30 行とも同じです（新機能の文の 22 行は 11 のフォルダの `whatsnew.txt` の 1・2 行目、審査メモの 2 行と SUPPORT.en の 6 文はファイルにそのままある）。R に渡した字に、かなは 0 です。逆翻訳の 30 行は、渡した 30 行と同じ順・同じ所です。
- 11 のフォルダと ja・source-ja の `whatsnew.txt` の 3 行目から後は、3c82210 と同じです（sha1 が 13 とも同じ）。審査メモの差は 1・2 と日本語の要約の行の 3 行だけです（`git diff --numstat` で 3 行足して 3 行消した）。
- 行 1 の「‹ 今日 ›」の「今日」は、11 組ともアプリの `header.today` の字です（Today・今天・오늘・Auj.・Heute・Oggi・Hoje・Hoy。pt-PT はアプリの pt-BR の語）。fr-FR の « » の内側は U+00A0 です。
- 使わない語（original・origine・Originalgröße・原始・원래・Actual・réelle・reali・real・实际・實際・실제・名前の Fit・Ajuster・Einpassen・Adatta・适合・適合・맞춤、取り消しの Undo・Annuler・Rétablir・Deshacer・Desfazer・Annulla・Ripristina・Rückgängig・恢复・還原・撤销・復原）は、30 行のどれにもありません。
- 行 2 の動詞は、`r141-w-x2`（5c58e15）の読み上げの字と同じ動詞です（上の 6）。
- `Sources`・`TegakiKit`・`Tests`・`tools`・`.github`・`project.yml` は 3c82210 から変わっていません（`git diff` が空）。

### 字数とバイト

| 物 | 字数（L-9 の数え方。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 207 | 586 |
| `source-ja/whatsnew.txt` | 252 | 709 |
| `en-US/whatsnew.txt` | 688 | 713 |
| `zh-Hans/whatsnew.txt` | 213 | 598 |
| `zh-Hant/whatsnew.txt` | 213 | 598 |
| `ko/whatsnew.txt` | 341 | 812 |
| `fr-FR/whatsnew.txt` | 867 | 950 |
| `de-DE/whatsnew.txt` | 840 | 879 |
| `it/whatsnew.txt` | 859 | 900 |
| `pt-BR/whatsnew.txt` | 771 | 814 |
| `pt-PT/whatsnew.txt` | 748 | 791 |
| `es-MX/whatsnew.txt` | 820 | 861 |
| `es-ES/whatsnew.txt` | 834 | 873 |
| `review-note.txt`（上限 4,000 バイト） | 3,618 字 | 3,992（最後の改行を除くと 3,991） |

### lint

この節の直しの後の字で、`tools/l10n/lint.py` は L-1〜L-14 とも終了 0 です（`L-9: ok: 12 locales, the URLs on the English side`）。L-12 の字の幅の目安の警告は 58 件で、14 と同じ数です（この節の文はアプリの文字列ではない）。

### アプリの読み上げ `header.zoomReset.spoken` の訳し直し（あとから。2026-11-22）

元は契約 §16.9 の「アプリの文」の表です。ja「等倍に戻す」（`tools/l10n/source/app-P.json`、jaSha1 92b8cb8312）は替えず、comment を新しい等倍の定義（日と週は 1 日・1 週のページの幅が画面の幅にちょうど合う大きさ、月と年はページを初めて開いたときの大きさ）にしました。虫めがねに「1」の印のボタンの読み上げだけの文で、画面に字は出ません（§4 の幅の決まりは関わらない）。14 の判定は前の訳（「元の大きさに戻す」の意味）にしたもので、記録として残します（14 の全部の表の `header.zoomReset.spoken` の 6 行）。

- **訳**: X が、8 言語（zh-Hans・zh-Hant・ko・fr・de・es・it・pt-BR）を「元の大きさに戻す」の意味から「ズームを戻す（リセットする）」の意味に訳し直しました（枝 `r141-w-x2` の 5c58e15。GLOSSARY §5 の「等倍に戻す」の行も同じ字）。en の「Reset Zoom」は替えていません（判定だけ）。`header.today` は comment だけの変更（「空いている手の側の端」→「利き手の側の端」）で、訳は替えていません。
- **元を見ない逆翻訳**: R が、8 言語の訳の字だけ（リードのスクラッチの `rework/x2-for-R.txt`。各行は「言語 TAB キー TAB 訳の字」）を受け取って訳し戻しました（`rework/r2-back.txt`）。逆翻訳は枝 `r141-w-x2` の `docs/i18n/back/app-1_4_1-fix.md`（e72b820）にあり、この枝と一緒に取り込みます。en は訳を替えていないので、新しい逆翻訳はありません。前の訳とその逆翻訳（`docs/i18n/back/<言語>.json` の同じキー）は消していません（契約 §16.9）。
- **判定**: 訳を書いた Claude とも R とも別の Claude 2 人（相談していない。判定 2 は判定 1 の表を読んでいない）が、9 行（8 言語と en）を照らしました。照らした物は、source の comment、契約 §8.1・§16.1・§16.3・§16.9、GLOSSARY §1・§5（`r141-w-x2` の字）、9 言語の `translations/*.json` のほかのキーです。判定 1 の表はリードのスクラッチの `rework/j2-judge.md`、判定 2 の表は `rework/j2b-judge.md` です。判定 1 は、`header.today` の 9 行と、GLOSSARY §5 の名詞「等倍」の 9 言語の語も見ました。
- **基準**（comment と GLOSSARY §5）: 意味は「ズームを戻す（リセットする）」。「もとの大きさ」「実際の大きさ」「合わせる（Fit）」の語を使わない。§2 の「元に戻す」「やり直す」と購入の復元の語を使わない。形は今の読み上げにそろえる（fr・es・pt-BR は不定詞と定冠詞、de は名詞と不定詞、it は命令形、zh は動詞と名詞、ko は名詞）。
- **この記録**: 2 人の判定と R の逆翻訳を、この節に写しました（枝 `r141-w-d2`）。訳の字は 1 つも替えていません。
- **母語の人の確認ではありません。**

**結果**

| 対象 | 行 | 判定 1 | 判定 2 | 直した後 |
| --- | --- | --- | --- | --- |
| `header.zoomReset.spoken`（8 言語の訳し直しと en） | 9 | ○ 9 | ○ 9 | — |
| `header.today`（comment だけ。訳は替えていない） | 9 | ○ 9 | （見ていない） | — |
| 参考: GLOSSARY §5 の名詞「等倍」の 9 言語の語（アプリのキーではない） | 9 | ○ 7・△ 2（de・pt-BR） | （見ていない） | 直さない（下の「`header.today` と参考の名詞」） |

**× は 0 です。** `header.zoomReset.spoken` は 2 人の 18 行とも ○ で、△ もありません。判定の後に替えた訳は無いので、この 9 行のために、もう一度の元を見ない逆翻訳と判定は要りません。読み上げの字が替わらなかったので、新機能の文の行 2 の動詞もこのままです（上の「△ と気づきの扱い」の 6）。

**全部の表（`header.zoomReset.spoken`、9 行）**

元の日本語は 9 行とも「等倍に戻す」です。注の列は、2 人の判定の理由をまとめたものです。

| 言語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- |
| en | Reset Zoom | （無し。訳を替えていないので判定だけ） | ○ | ○ | 契約 §8.1 の案のまま。「reset」はどの大きさに戻すかを言わないので、日と週で押すと拡大になる場合も食い違わない（ブラウザーの Reset Zoom も、縮めた後なら拡大する）。Fit・Actual Size・original size は無い。Title Case は GLOSSARY §5 のとおり |
| zh-Hans | 重置缩放 | 拡大率をリセット | ○ | ○ | 缩放 はアプリの今の字（`onboarding.pen.text`・`settings.purchase.footer.readOnly`）。取り消しの 撤销・やり直しの 重做・購入の復元の 恢复购买 と別の語。前の訳 恢复原始大小 の「原始大小」と、購入の復元と同じ字の 恢复 が無くなった。動詞と名詞の形は 收起工具栏 と同じ |
| zh-Hant | 重置縮放 | 拡大率をリセット | ○ | ○ | 縮放 はアプリの今の字。取り消しの 還原（`toolbar.undo`）・重做・購入の 回復購買 と別。重置 は台湾・香港とも通じる「リセット」の語（判定 1 は、台湾の画面では 重設 も使われると注） |
| ko | 확대·축소 재설정 | 拡大・縮小をリセット | ○ | ○ | 확대·축소 は `onboarding.pen.text` と同じ字、재설정 は iOS の「リセット」の語。取り消しの 실행 취소・購入の 구입 복원・되돌리기 と別。名詞の形は 도구 막대 표시 と同じ。中黒「·」の読み上げは確かめていない（下の「確かめていないこと」） |
| fr | Réinitialiser le zoom | ズームをリセット | ○ | ○ | 取り消しの Annuler・やり直しの Rétablir・購入の Restaurer les achats と別。zoom は男性名詞で le が正しい。不定詞と定冠詞の形は Réduire la barre d’outils と同じ。記号が無いので U+00A0 の決まりは関わらない |
| de | Zoom zurücksetzen | ズームをリセット | ○ | ○ | Widerrufen・Wiederholen・Käufe wiederherstellen と別。名詞と不定詞の形は Werkzeugleiste ausblenden と同じ。前の訳 Auf Originalgröße zurücksetzen の Originalgröße は無い |
| es | Restablecer el zoom | ズームを元に戻す | ○ | ○ | 逆翻訳の「元に戻す」は restablecer（決まった状態にする＝リセット）を日本語に移したときの言い方で、取り消しの意味ではない。es の画面では取り消しは Deshacer という別の語なので、聞き違えは起きない。Restablecer はスペインでも中南米でも使う。Rehacer・Restaurar compras とも別。「もとの大きさ」の名詞は入っていない。不定詞と定冠詞の形は Ocultar la barra de herramientas と同じ |
| it | Reimposta lo zoom | ズームを設定し直す | ○ | ○ | 「設定し直す」は reimpostare の字面に寄った訳し戻しで、意味はリセット（「ズームを戻す」から外れていない）。購入の復元と同じ字になる Ripristina を避けた。Annulla・Ripeti とも別。zoom は z で始まる男性名詞で lo が正しい。命令形は Riduci la barra degli strumenti と同じ |
| pt-BR | Redefinir o zoom | ズームを設定し直す | ○ | ○ | 「設定し直す」は it と同じく redefinir の字面に寄った訳し戻し。Desfazer・Refazer・Restaurar compras と別。不定詞と定冠詞の形は Ocultar a barra de ferramentas と同じ。pt-PT の端末にもこの字が出る（GLOSSARY §1）が、Redefinir は pt-PT でも通じる |

**`header.today` と参考の名詞（判定 1 だけ）**

- `header.today`: 9 言語とも訳は替わっていません（Today・今天・今天・오늘・Auj.・Heute・Hoy・Oggi・Hoje）。comment の変更は置き場所（利き手の側の端）だけで語の意味に触れないので、9 行とも ○ です（契約 §16.9 の「訳し直さない」のとおり。jaSha1 574cd4fb79 は同じ）。fr の略した形 Auj. は comment どおりです（理由は 8 の表の F-16）。元を見ない逆翻訳は R の対象の外です。
- 参考の名詞（GLOSSARY §5 の「等倍（文の中の名詞）」の行）: en standard size・zh-Hans 标准大小・zh-Hant 標準大小・ko 표준 크기・fr taille standard・es tamaño estándar・it dimensione standard は ○。de Standardgröße は「既定の大きさ」とも読め、pt-BR tamanho padrão は pt-BR の画面ではまず「既定」と読まれるので △ です。GLOSSARY 自身が書いているとおり、名詞はできるだけ使わず、使う所では定義を添えれば足ります。今の新機能の文・審査メモ・`SUPPORT.en.md` に、この 9 つの語はありません（grep）。**直しません。**

**機械で照らしたこと**

- R に渡した 8 行（`rework/x2-for-R.txt`）は、`r141-w-x2` の `tools/l10n/translations/<言語>.json` の `header.zoomReset.spoken` の `text` と 8 行とも同じ字です。かなは 0 です。
- `r141-w-x2` の `docs/i18n/back/app-1_4_1-fix.md` の表の訳と逆翻訳は、`rework/x2-for-R.txt` と R の `rework/r2-back.txt` と 8 行とも同じ字です。上の全部の表の訳と逆翻訳も同じ字です。
- 9 言語の jaSha1 は 92b8cb8312 で同じです。en の `text` は「Reset Zoom」のままです。
- 新機能の文の行 2 の動詞は、今の読み上げと同じ動詞です（en resets the zoom、zh-Hans 重置缩放、zh-Hant 重置縮放、ko 확대·축소를 재설정、fr réinitialiser le zoom、de den Zoom … zurücksetzen、it reimpostare lo zoom、pt-BR redefinir o zoom、es-MX・es-ES restablecer el zoom。pt-PT だけ repor o zoom で、上の「△ と気づきの扱い」の 1）。
- 判定 2 は、8 つの訳が GLOSSARY §5 の「等倍に戻す」の行と 1 字ずつ同じこと、前の訳の語（原始大小・Originalgröße など）と「実際の大きさ」「合わせる」の語がどの言語にも無いこと、リセットの語（重置・재설정・Réinitialiser・zurücksetzen・Restablecer・Reimposta・Redefinir）がアプリのほかの文に無いこと（ほかのボタンの名前とぶつからない）を確かめました。判定 1 は、各言語の `toolbar.undo`・`toolbar.redo`・`settings.purchase.restore`・`paywall.restore` などの字と別の語であることを確かめました。

**確かめていないこと**

- **ko の中黒「·」**: VoiceOver の句読点の設定（既定は「一部」）で、この記号の名前を声に出すかは確かめていません。判定 1 は「句読点をすべて読む設定のときしか読まれない見込み（スラッシュより安全）」、判定 2 は「もし読むなら、空白にした「확대 축소 재설정」で避けられる」としました。字はアプリで今使っている 확대·축소 と同じで意味も正しいので、2 人とも × にしていません。**TestFlight で韓国語の VoiceOver を聞くときの確かめの項目にします。**
- **各言語の iOS の「リセット」の語**: 重置・재설정・Réinitialiser・zurücksetzen・Restablecer・Reimposta・Redefinir が iOS の「リセット」の語であることは判定の 2 人の知識で、出典は開いていません（判定 1 が【未確認】と書いた）。
- **「リセット」の響き**: どの言語でも少し「初めの状態に戻す」の響きがありますが、日と週では、開いたときの大きさで押すと拡大になります。en の Reset Zoom と同じ性質で、契約 §16.9 が「ズームを戻す」の形として採った所なので、判定は下げていません（判定 2）。
- 9 言語のどれも、その言語の VoiceOver でいちばんふつうに聞こえる名前かは、母語の人に確かめていません（GLOSSARY §5 の「確かめていないこと」と同じ）。

### 案 A の英語の 2 文（あとから。2026-11-22）

上の「元を見ない逆翻訳がまだの物」の 1 です。見出しの並び 案 A（契約 §0.4・§16.2。右手では ⚙ が左の端、日付は等倍のすぐ左）を本人が選んだときに使う英語の 2 文で、ファイルには入れず [PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) に置いてあります。確認ページで両方の案を見せるので（PROPOSALS §2.4・§3.2）、案 B の同じ所と同じく R と判定にかけました。

- **訳**: W の字です（PROPOSALS §2.1 の「1（en）」の案 A の列と、§3.2 の案 A の en）。元の日本語は、§2.1 の日本語の要約の 1 つ目の文の案 A と、§3.2 の案 A の ja です。
- **元を見ない逆翻訳**: R が、2 行の訳の字だけ（リードのスクラッチの `rework/a-for-R.txt`。各行は「所 TAB 訳の字」）を受け取って訳し戻しました（`rework/a-back.txt`）。日本語の元は渡していません。逆翻訳は `docs/i18n/back/store-1_4_1-fix.md` の最後の節に機械で写しました。
- **判定**: 訳を書いた Claude とも R とも別の Claude 2 人（相談していない）が、2 行の訳と逆翻訳を、元の日本語と契約 §0.4・§16.2 の案 A の並び（右手: 広い行 [⚙][☁][＋][印?][切り替え][題名][等倍][‹今日›]、狭い 1 段目 [⚙][☁][＋][題名][‹今日›]、2 段目 [切り替え][等倍]。題名の寄せは右手 `.trailing`。左手はすべて左右逆）と照らしました。判定 1 の表はリードのスクラッチの `rework/a-judge-1.md`、判定 2 の表は `rework/a-judge-2.md` です。
- **母語の人の確認ではありません。**

**結果**

| 対象 | 行 | 判定 1 | 判定 2 | 直した後 |
| --- | --- | --- | --- | --- |
| 審査メモ「What is new in 1.4.1」の 1、案 A（`review-1-A`） | 1 | ○ | ○ | — |
| `SUPPORT.en.md:162`（How do I use it with my left hand?）の 2 文目、案 A（`support-en-left-A`） | 1 | ○ | ○ | — |
| **計** | **2** | **○ 2・△ 0・× 0** | **○ 2・△ 0・× 0** | **判定の後に替えた字は 0** |

**× は 0 です。** 2 人とも、左右の取り違え、⚙ と日付の取り違え、狭い画面の等倍の場所の誤り、UI の名前（Settings・Dominant Hand・Left Hand・Reset Zoom・1×）の取り違えは無いとしました。判定の後に替えた字は無いので、この 2 行のために、もう一度の元を見ない逆翻訳と判定は要りません。案 A の行 1 の 11 組の訳（本人が案 A を選んだときだけ作る）は、上の「元を見ない逆翻訳がまだの物」の 2 のままです。

**全部の表（2 行）**

| 所 | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| 審査メモの 1、案 A（PROPOSALS §2.1） | （意味の元）日本語の要約の 1 つ目の文の案 A「右上に「‹ 今日 ›」と等倍のボタン、すぐ左に日付（設定 › 利き手 › 左手 で逆）。」と、契約 §16.2 の狭い 2 段目 [切り替え][等倍] | 1. ‹ Today › and the 1× button (a magnifying glass with "1") are now at the right end of the header, with the date just before them (on narrow screens, 1× ends the second row). Settings > Dominant Hand > Left Hand reverses this order. | 1. ‹ 今日 › と 1× ボタン（「1」の入った虫めがね）がヘッダーの右端に移り、そのすぐ手前に日付が並ぶようになりました（幅の狭い画面では、1× は 2 行目の最後に来ます）。設定 > 利き手 > 左手 にすると、この並びが逆になります。 | ○ | ○ | 「右上に…と等倍のボタン」＝ at the right end of the header、「すぐ左に日付」＝ with the date just before them（左から右へ読む行で before は左。逆翻訳も「すぐ手前」で同じ向き）。広い行 [題名][等倍][‹今日›] で、日付は 2 つのボタンの組のすぐ左。狭い行は、括弧の「1× ends the second row」が 2 段目の最後の等倍を言う。左手は「reverses this order」で合い、before は並びの語なので逆にしても正しいまま。「now」も正しい（1.4 は ⚙ が右の端、日付は左寄り）。括弧の文と設定の道は案 B の 1 と同じ字 |
| `SUPPORT.en.md:162` の 2 文目、案 A（PROPOSALS §3.2） | 画面の上のボタンの並びが左右逆になり、「‹ 今日 ›」と等倍のボタンが左の端に、⚙（設定）が右の端に移ります。 | The order of the buttons at the top of the screen is reversed from left to right: “‹ Today ›” and the Reset Zoom button move to the left end, and ⚙ (Settings) to the right end. | 画面上部のボタンの並びが左右逆になります。「‹ 今日 ›」と「ズームをリセット」ボタンが左端に、⚙（設定）が右端に移ります。 | ○ | ○ | 案 B の字（上の全部の表で ○・○）から「the date」を「⚙ (Settings)」に替えただけで、日本語も「日付」→「⚙（設定）」だけ。§16.2 の案 A の左手（広い行 [‹今日›][等倍][題名]…[☁][⚙]、狭い 1 段目 [‹今日›][題名][＋][☁][⚙]）と合う。「Reset Zoom」は同じ FAQ の等倍の段落（`:158`）とアプリの読み上げと同じ名前。狭い画面で等倍が 2 段目の左にあることは `:158` が書いている（案 B と同じ組み立て） |

**気づき**（2 人とも判定の外。どれも直していません。足すかはリードが決める）

| # | 誰の | 中身 | 扱い |
| --- | --- | --- | --- |
| 1 | 判定 1・判定 2 | 案 A では ⚙ が右の端（1.0〜1.4）から左の端へ移るが、審査メモの 1 はそれを言っていない。日本語の要約の案 A も、新機能の文の行 1 案 A も言っていないので、訳の誤りではない | **直さない**（2 人とも「今のままでよい」「足さなくても困らない」とした。審査の人は「Settings > Dominant Hand」などから ⚙ を探せる）。足すときの字と数は下 |
| 2 | 判定 1・判定 2 | 「just before them」の向き: 逆翻訳は「すぐ手前」で、「左」の語は戻らなかった | **直さない**。並びの語なので、左手で「reverses this order」としても正しいまま残る（判定 2 は替えない方がよいとした）。向きをはっきりさせるなら「just to their left」（判定 1。3,996 バイトで入る。ただし左手では読み替えが要る、判定 2） |
| 3 | 判定 1 | 審査メモの「just」と、新機能の文の行 1 案 A の「その左」（「すぐ」無し）は食い違わない。審査メモの「them」は「‹ 今日 ›」と等倍の組で、日付はその組のすぐ左だから | 記録だけ |
| 4 | 判定 1・判定 2 | 案 A にしても、替えない文（`SUPPORT.en.md:158`・`SUPPORT.md:153` の等倍の段落、審査メモのほかの段）は正しいまま。⚙ を「右上」と書いた所は、SUPPORT の日英と審査メモに無い（grep） | 記録だけ。案 A で替える文は、PROPOSALS §2.1・§3.2 の 2 つと新機能の文の行 1 だけ |

**1 を足すときの字と数**（リードが足すと決めたとき。`wc -c`、今の案 A は 3,994）:

- 判定 1 の案: `1. ⚙ is now at the left end of the header; ‹ Today › and the 1× button (a magnifying glass with "1") are at the right end, with the date just before them (on narrow screens, 1× ends the second row). Settings > Dominant Hand > Left Hand reverses this order.` 英語だけ替えると 4,018 バイトで上限を超えるので、契約 §16.9 の決まりで 2 の「The next page of that type opens at the same size.」を外す（3,967）。日本語の要約の案 A も「左上に ⚙、右上に「‹ 今日 ›」と等倍のボタン、すぐ左に日付（設定 › 利き手 › 左手 で逆）。」にすると 4,034、外して 3,983。
- 判定 2 の案: 1 の最後に「 ⚙ is now at the left end.」を足すと 4,022、外して 3,971。
- どちらでも、英語の 1 の元を見ない逆翻訳と判定をやり直す。

**機械で照らしたこと**

- R に渡した 2 行（`rework/a-for-R.txt`）は、PROPOSALS §2.1・§3.2 の案 A の英語と 1 字も違いません（どちらもファイルに 1 回だけある）。かな・漢字は 0 です。
- 逆翻訳の 2 行（`rework/a-back.txt`）は、渡した 2 行と同じ順・同じ所です。上の全部の表と `docs/i18n/back/store-1_4_1-fix.md` の最後の節の訳と逆翻訳は、この 2 つのファイルと同じ字です。
- 審査メモを案 A にしたとき（英語の 1 と日本語の要約の 1 つ目の文を替える）は 3,994 バイトで、PROPOSALS §2.2 の数と同じです（上限 4,000）。上の「1 を足すときの字と数」と「just to their left」の 3,996 も、同じ組み立て方で数え直しました。

## 16. 1.4.1 の「動かす」（アプリの鍵 toolbar.move.title・審査メモの 3・SUPPORT の答え、2026-11-22）

元は契約の第 4 版 §17.3 です（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md)。iPad のツールバーの「しまう」の左に「動かす」ボタンを足した直し 2）。替わった文は 3 つの所にあります。(1) アプリの新しい鍵 `toolbar.move.title`「動かす」（`tools/l10n/source/app-S.json`。10 pt のボタンの名前で、「しまう」の `toolbar.collapse.title` と同じ扱い）。(2) 審査メモの「What is new in 1.4.1」の 3（`docs/store/review-note.txt`。W、`r141-w-d3` の 78f81f9）。(3) `docs/SUPPORT.en.md` の「How do I move the toolbar?」（W、同じ 78f81f9。元は `docs/SUPPORT.md:161`・`:163`・`:166`）。審査メモの 3 の 3 文目（「On iPhone, even on iPhone Duo's inner screen, it stays at the bottom.」）と 4、SUPPORT.en のほかの文（1 文目の「On iPad, you can move the open toolbar …」、指を離すと吸い付く文、左右の端で縦に立つ文、紙に重ならない文、覚える端の点、細い窓の点）は替わっていないので、14 の判定が今も有効です。

- **訳**: X が書きました（`r141-w-x3`。GLOSSARY の行と理由は 49bdd06）。作る役が ca4a2e5 で入れた 9 言語の仮の訳を、GLOSSARY §4・§5 と照らして、そのまま決めました（だから `tools/l10n/translations/*.json` と `Localizable.xcstrings` は X の commit で変わっていない）。どの言語も、読み上げの「ツールバーを動かす」（`toolbar.grip.spoken`）から「ツールバー」を除いた動詞で、形は「しまう」の名前と同じです。例外は de だけで、Verschieben（59.6 pt）は 48 pt の面に入らず、Schieben（44.7 pt）も短くならないので、Bewegen にしました（投げなわの説明「Ziehen zum Bewegen」と同じ語）。審査メモと SUPPORT の英語は W の字です。
- **元を見ない逆翻訳**: R が、訳の字だけ（アプリの 9 言語の名前と、審査メモの英語の 3 文・SUPPORT.en の 6 文）を受け取って、日本語の元を見ずに訳し戻しました。R へ渡す段取りはリードの Workflow（wf_e907f63d-360）です。この節を書いた W は、その段取りを見ていません。結果はリードのスクラッチの `pk/review16_data.json` にあり、この節の表と `docs/i18n/back/<言語>.json` の `toolbar.move.title`（この節と一緒に足した）に機械で写しました（訳の字と逆翻訳の字は 1 字も変えていない）。
- **判定**: 判定の役が、18 行（アプリの 9 言語と英語の 9 文）を 1 行ずつ照らしました。14・15 と違い、判定は 1 人です。**18 行とも ○ で、△ と × は 0 でした。** en:2 にだけ、任意の案が 1 つあります（下の「判定の任意の案」）。下の表の注の列は、判定の理由（英語）を W が日本語にまとめたものです。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 | 直した後 |
| --- | --- | --- | --- |
| アプリの鍵 `toolbar.move.title`（9 言語） | 9 | ○ 9 | — |
| 審査メモの 3 の英語（替えた 3 文） | 3 | ○ 3 | — |
| `SUPPORT.en.md` の「How do I move the toolbar?」（替えた 6 文） | 6 | ○ 6 | — |
| **計** | **18** | **○ 18・△ 0・× 0** | **判定の後に替えた字は 0** |

**× は 0 です。** 契約 §17.3 の「`docs/i18n/REVIEW.md` の新しい節 16 の × を 0 に」は済みです。あとから足した下の「16.x §18.4 の 1 文」（`SUPPORT.en.md` の 1 文）も ○ で、× は 0 です（この表の 18 行には入れていない）。判定の後に替えた字は無いので、この 18 行のために、もう一度の元を見ない逆翻訳と判定は要りません。審査メモの日本語の要約の 3 つ目の文（「iPad はツールバーを「動かす」で上下左右へ（iPhone は下のまま）。」）は訳ではなく日本語の元なので、逆翻訳の対象の外です。

### 判定の任意の案

| # | 所 | 判定の案 | 扱い |
| --- | --- | --- | --- |
| 1 | en:2（審査メモの 3 の 2 文目「The small handle on the toolbar's inner edge also drags it.」） | バイトが許すなら（+4 バイト）「You can also drag the small handle on the toolbar's inner edge.」 | **入れていない**。審査メモは今 3,993 バイト（上限 4,000）で、入れると 3,997 バイト、並び 案 A の形では 3,999 バイトになり、残りが 1 バイトしかない（[PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) §2.2）。判定は今の字で ○（読み違えようがない）。入れると、この 1 文の元を見ない逆翻訳と判定のやり直しが要る |

### 全部の表（アプリの鍵 `toolbar.move.title`、9 行）

元の日本語は 9 行とも「動かす」です（jaSha1 b43eacf397）。幅は、作る役の速い道の run 45019147085 の `PaletteMoveButtonTests.testTheNameFitsTheFaceInEveryLanguage` のログの値で、確かめる上限は 47.5 pt です（ja の「動かす」は 28.1 pt）。38 pt を超える fr と de は、縮み（`labelMinScale` 0.8）の範囲で入ります（X の記録。GLOSSARY §4）。

| 言語 | 訳 | 逆翻訳（元を見ない） | 判定 | 10 pt の幅（pt。シミュレーター） | 注（判定の理由） |
| --- | --- | --- | --- | ---: | --- |
| en | Move | 移動 | ○ | 25.9 | 動かすの意味を保つ。4 つの操作の en（Move to Top・Move to Bottom・Move to Left・Move to Right）とそろう。10 pt で 48 pt の面に楽に入る |
| zh-Hans | 移动 | 移動 | ○ | 19.3 | 簡体字の画面でものを動かすときのふつうの動詞。4 つの操作（移到顶部 など）とそろう。2 字で楽に入る |
| zh-Hant | 移動 | 移動 | ○ | 18.7 | 繁体字の正しい形。4 つの操作（移到頂端・移到右側 など）とそろう。2 字で楽に入る |
| ko | 옮기기 | 移す | ○ | 26.0 | 「移す・動かす」の意味。ko の 4 つの操作（위로 옮기기・오른쪽으로 옮기기）と、しまうの 숨기기 の -기 の形とそろう。3 音節で、10 pt で約 30 pt に入る |
| fr | Déplacer | 移動 | ○ | 43.2（縮み約 0.88） | 要素を動かすときのふつうの動詞で、4 つの操作（Déplacer en haut・Déplacer à droite）とそろう。10 pt で約 40 pt で、縮みが 0.8 を下回らずに面に入る |
| de | Bewegen | 動かす | ○ | 44.0（縮み約 0.86） | 動かすの意味を持つ。判定の役は、Apple のドイツ語の画面でも使う語（たとえば「Bewegen nach」）とした（出典は開いていない）。10 pt で約 40 pt で入る。よく使う Verschieben は 48 pt の面に長すぎるので、Bewegen が正しい選び。W の注: 読み上げ（`toolbar.grip.spoken`）の Werkzeugleiste verschieben と動詞が違うのは de だけ（GLOSSARY §4・§5。しまうの Ablegen と ausblenden と同じ扱い） |
| es | Mover | 移動 | ○ | 29.8 | スペイン語の画面のふつうの動詞。4 つの操作（Mover arriba・Mover a la derecha）とそろい、短い |
| it | Sposta | 移動 | ○ | 33.4 | イタリア語の画面のふつうの命令形。4 つの操作（Sposta in alto・Sposta a destra）と、しまうの Riduci の形とそろい、短い |
| pt-BR | Mover | 移動 | ○ | 29.8 | pt-BR の画面のふつうの動詞。4 つの操作（Mover para cima・Mover para a direita）とそろい、短い |

### 全部の表（審査メモの英語と SUPPORT.en、9 行）

# の列は R と判定に渡した順です（en:1〜3 が審査メモの 3、en:4〜9 が SUPPORT.en）。文の番号は、下の 16.x の 1 文を足した後のファイルの数え方です（`SUPPORT.md:161`・`SUPPORT.en.md:166` は、その 1 文が 3 文目に入ったので、前の 3 文目が 4 文目、5 文目が 6 文目になった）。

| # | 所 | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 | 注（判定の理由） |
| --- | --- | --- | --- | --- | --- | --- |
| en:1 | `review-note.txt` の「What is new in 1.4.1」の 3 の 1 文目 | （意味の元）日本語の要約の 3 つ目の文「iPad はツールバーを「動かす」で上下左右へ（iPhone は下のまま）。」と、契約 §17.3（押して選ぶ・指で引く・Apple Pencil では引けない） | 3. On iPad, tap the toolbar's Move button to choose an edge, or drag it with a finger (not with Apple Pencil). | 3. iPad では、ツールバーの［移動］ボタンをタップして寄せる端を選ぶか、指でドラッグします（Apple Pencil ではドラッグできません）。 | ○ | §17.3 の 3 の中身（iPad で Move を押して端を選ぶか、指で引く。Apple Pencil では引けない）を保つ。UI の名前 Move は `toolbar.move.title` の en。「drag it」の it は Move ボタンを指し、正しい |
| en:2 | 3 の 2 文目 | （意味の元）契約 §17.3 の「小さなつまみの文」（ツールバーの内側の縁の小さなつまみでも動く） | The small handle on the toolbar's inner edge also drags it. | ツールバーの内側の端にある小さなつまみをドラッグしても動かせます。 | ○ | ツールバーの内側の縁の小さなつまみでもツールバーが動く、と言っている。「the handle … drags it」は少し詰めた言い方だが、読み違えようがない。審査メモの 4,000 バイトの狭い上限にも入る。任意の案が 1 つある（下の「判定の任意の案」） |
| en:3 | 3 の 4 文目（確かめ方） | （意味の元）契約 §17.3 の 3 の確かめ方（「動かす」を押して「右へ移す」を選ぶ。確かめ表の行 13 の手順の一部と同じ） | To check: on iPad, open a week page, tap Move and choose Move to Right. | 確かめ方：iPad で週のページを開き、［移動］をタップして［右へ移動］を選びます。 | ○ | 確かめの手順が合う（iPad で週のページを開き、Move を押して Move to Right を選ぶ）。2 つの UI の名前はアプリの en の字そのまま（`toolbar.move.title` = Move、`toolbar.moveTo.right` = Move to Right） |
| en:4 | `SUPPORT.en.md:166`（How do I move the toolbar?）の 2 文目 | `SUPPORT.md:161` の 2 文目: ツールバーの「しまう」の左にある「動かす」を押して、「上へ移す」などから移したい端を選んでください（左右の端に置いたときは、「動かす」は「しまう」の上にあります）。 | Tap “Move” to the left of “Hide” in the toolbar, and choose the edge you want, such as “Move to Top” (when the toolbar is at the left or right edge, “Move” is above “Hide”). | ツールバーの「隠す」の左にある「移動」をタップし、「上へ移動」など、移したい端を選びます（ツールバーが左端または右端にあるときは、「移動」は「隠す」の上にあります）。 | ○ | UI の名前が正しい（Hide は `toolbar.collapse.title`（しまう）の en、Move と Move to Top もアプリの字）。左右の端では Move が Hide の上にある、という括弧の意味も保つ |
| en:5 | `SUPPORT.en.md:166` の 4 文目 | `SUPPORT.md:161` の 4 文目: 「動かす」を指で引いて動かすこともできます。 | You can also drag “Move” with your finger. | 「移動」を指でドラッグして動かすこともできます。 | ○ | 元に忠実。UI の名前も正しい |
| en:6 | `SUPPORT.en.md:166` の 6 文目 | `SUPPORT.md:161` の 6 文目: ツールバーの、紙に近い側の縁にある小さなつまみを指で引いても、同じように動きます。 | Dragging the small handle on the edge of the toolbar nearer the paper with your finger moves it in the same way. | ツールバーの紙に近い側の端にある小さなつまみを指でドラッグしても、同じように動かせます。 | ○ | 「the edge of the toolbar nearer the paper」が「紙に近い側の縁」、「with your finger」が「指で」、「moves it in the same way」が「同じように動きます」を保つ。少し長いが明らか |
| en:7 | `SUPPORT.en.md:168`（1 つ目の点）の 1 文目 | `SUPPORT.md:163` の 1 文目: Apple Pencil では引けません（押して選ぶことはできます）。 | You cannot drag it with Apple Pencil (you can still tap and choose). | Apple Pencil ではドラッグできません（タップして選ぶことはできます）。 | ○ | 元に忠実（Apple Pencil では引けないが、押して選ぶことはできる）。iOS では「押す」に tap が合う |
| en:8 | `SUPPORT.en.md:168` の 2 文目 | `SUPPORT.md:163` の 2 文目: Apple Pencil で書いている間と、書き終えてから 0.5 秒の間は、手のひらが「動かす」やつまみに触れても、ツールバーは動き出しません。 | While you are writing with Apple Pencil, and for 0.5 seconds after, the toolbar does not start moving even if your palm touches “Move” or the handle. | Apple Pencil で書いている間と、書き終えてから 0.5 秒の間は、手のひらが「移動」やつまみに触れても、ツールバーは動き出しません。 | ○ | 手のひらの規則を保つ（Apple Pencil で書いている間と書き終えて 0.5 秒の間は、Move やつまみに触れても、ツールバーは動き出さない）。UI の名前も正しい |
| en:9 | `SUPPORT.en.md:171`（4 つ目の点） | `SUPPORT.md:166`: iPhone のツールバーは下のままです（「動かす」もつまみもありません）。 | On iPhone, the toolbar stays at the bottom (it has neither “Move” nor a handle). | iPhone では、ツールバーは画面の下に置かれたままです（「移動」もつまみもありません）。 | ○ | 元に忠実（iPhone ではツールバーは下のままで、Move もつまみも無い） |

### 機械で照らしたこと

- アプリの 9 言語の訳は、今の `tools/l10n/translations/<言語>.json` の `toolbar.move.title` の `text` と同じ字です。jaSha1 は 9 言語とも b43eacf397 です。
- `docs/i18n/back/<言語>.json` に `toolbar.move.title` を足しました（`text` は訳、`back` は R の逆翻訳。`about` にこの鍵の 1 文を足した）。これで 9 つの back のキーは、`translations/<言語>.json` のキーと同じ 496 になりました（足す前は `toolbar.move.title` だけが無かった）。
- 英語の 9 文は、ファイルに 1 回ずつあります（en:1〜3 は `review-note.txt` の 3、en:4〜9 は `SUPPORT.en.md` の「How do I move the toolbar?」）。9 文に、かな・漢字は 0 です。
- 英語の UI の名前は、アプリの en の字と同じです（Move = `toolbar.move.title`、Hide = `toolbar.collapse.title`、Move to Top = `toolbar.moveTo.top`、Move to Right = `toolbar.moveTo.right`）。
- 日本語の元（`SUPPORT.md` の 6 文と、審査メモの要約の 3 つ目の文）は、ファイルに 1 回ずつあります。
- 審査メモは 3,993 バイト（`wc -c`。最後の改行を除くと 3,992 バイト・3,639 字）で、上限 4,000 に入ります。並び 案 A と「The next page…」を外した形の 4 つの数は [PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) §2.2 です（3,993・3,995・3,942・3,944）。15 に書いた審査メモの数（3,992、案 A の 3,994、「1 を足すときの字と数」など）は第 3 版の 3 のときの数で、第 4 版の 3 では、どれも 1 バイト増えます（15 の字は記録として替えていない）。

### 確かめていないこと

- **母語の人の確認**: 9 言語のどれも、その言語の画面でいちばんふつうに読める名前かは、母語の人に確かめていません（GLOSSARY §5 の「確かめていないこと」と同じ）。
- **de の Bewegen が Apple の画面で使われること**: 判定の役の知識で、出典は開いていません。
- **fr と de の縮んだ字の見え方**: 幅の値はシミュレーターのログで確かめましたが、縮んだ字（約 0.88・0.86）が読みやすいかは、Localized の写真でリードが見る点です（X の記録）。
- **de の画面の名前と読み上げの名前**: W の気づき（判定の外）。de だけ、画面の名前（Bewegen）が読み上げの名前（Werkzeugleiste verschieben）に入っていません。音声コントロールで画面の字の名前を言ったときに押せるかは確かめていません。前からの「しまう」の Ablegen（読み上げは Werkzeugleiste ausblenden）と同じ形で、ほかの 8 言語と ja は、画面の名前が読み上げの名前に入っています。直しません。

### lint

この節の字と下の 16.x の 1 文を入れた後の枝 `r141-w-d4` で、`build.py --check`・`lint.py`（L-1〜L-14）・`baseline.py --check` は 3 つとも終了 0 です（`L-9: ok: 12 locales, the URLs on the English side`。審査メモの 3,993 バイトは L-9 の 4,000 バイトに入る）。L-12 の字の幅の目安の警告は 60 件で、14・15 の 58 件に `toolbar.move.title` の fr Déplacer（約 4.8 em）と de Bewegen（約 4.2 em。maxEm は 3.8）の 2 件が足されたものです。目安の警告で、本当の幅はテストが測ります（上の表の値。47.5 pt に入る）。de Radierer・pt-BR Borracha と同じ扱いです。凍結の 4 つの表（`DATA_1_1`・`TESTS_1_3`・`TESTS_1_2_3`・`FIXTURES_1_3`）は `shasum -a 256 -c` で全部 OK です。この枝で替えたのは `docs/` の下だけです。

### 16.x §18.4 の 1 文

元は契約の第 5 版 §18.4 です（しまったときにも「動かす」。§18.2 で、丸いボタンを押して出たツールバー（のぞき）にも「動かす」が出て、そこで端を選ぶと、その端にツールバーが開いたまま残る）。`SUPPORT.md` の「ツールバーを動かすには？」の答えに 1 文足し、`SUPPORT.en.md` の「How do I move the toolbar?」にも同じ所に英語の 1 文を足しました（W、枝 `r141-w-d4`）。

- **訳**: W が書きました（ceac036。書いた時の考えは表の下の「W の注」）。
- **元を見ない逆翻訳**: R が、英語の 1 文と、どこの文かの 1 行の説明（iPad・iPhone の手書きのカレンダーのアプリの、英語のサポートページの「How do I move the toolbar?」の文）だけを受け取って、日本語の元を見ずに訳し戻しました。R へ渡す段取りはリードの Workflow です。この 16.x を書いた W は、その段取りを見ていません。逆翻訳の字は、リードから受け取ったまま表に写しました（訳の字と逆翻訳の字は 1 字も変えていない）。
- **判定**: 判定の役が 1 人で照らしました（16 の 18 行と同じ）。**○ で、△ と × は 0 です。** 任意の案はありません。表の注の列は、判定の理由（英語）を W が日本語にまとめたものです。
- **判定の後に替えた字は 0 です**（`SUPPORT.en.md` と `SUPPORT.md` は ceac036 の字のまま）。だから、この 1 文のために、もう一度の元を見ない逆翻訳と判定は要りません。契約 §18.4 の「英語は元を見ない逆翻訳」は済みです。
- **母語の人の確認ではありません。**

| 所 | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 | 注（判定の理由） |
| --- | --- | --- | --- | --- | --- |
| `SUPPORT.en.md:166` の 3 文目（`SUPPORT.md:161` の 3 文目。「上へ移す」などを選ぶ文のすぐ後） | ツールバーをしまっているときは、丸いボタンを押して出たツールバーの「動かす」から選べます（選んだ端に、ツールバーが開いたまま残ります）。 | When the toolbar is hidden, tap the round button, then tap “Move” on the toolbar that appears and choose an edge (the toolbar stays open at the edge you choose). | ツールバーが隠れているときは、丸いボタンをタップし、表示されたツールバーの「移動」をタップして、置きたい端を選んでください（ツールバーは選んだ端で開いたままになります）。 | ○ | 元の意味を保つ。「hidden」は「しまっている」と、アプリの「しまう」の en（Hide）に合う。丸いボタン、出たツールバーの Move、端を選ぶ、の順を言い、選んだ端に開いたまま残るという括弧の点も保つ。元は「選べます」で、英語は「tap …, then tap …」の手順の形だが、ヘルプの文ではふつうで、意味は変わらない。「choose an edge」は 4 つの操作（Move to Top・Bottom・Left・Right）と元の「選んだ端」に合う。逆翻訳は Move を「移動」と書いたが、それは逆翻訳の役の字で、英語は UI の正しい名前 Move を使っている |

W の注（訳を書いた W は元を読んでいるので、この注は判定ではありません）:

- 日本語は契約 §18.4 の字そのままです。このページのほかの所は「丸ボタン」と書いていますが、契約の字の「丸いボタン」のままにしました。
- 英語の「the round button」は、`SUPPORT.en.md` の「How do I hide the toolbar?」と「How do I use it with my left hand?」の呼び方です。「押して」は、このページのほかの所と同じく tap にしました。「Move」はアプリの en の字（`toolbar.move.title`）です。
- 丸ボタンの ↶ は「元に戻す」で、ツールバーを出すのは丸ボタンの道具の印です（「ツールバーをしまうには？」の字）。契約の字は「丸いボタンを押して」なので、英語も「tap the round button」のままにしました（道具の印とは書いていない）。
- 「「動かす」から選べます」は、前の文（Tap “Move” …, and choose the edge you want）と同じく、Move を押して端を選ぶ手順として書きました（tap “Move” … and choose an edge）。
- 判定で見てほしい点: この 1 文のすぐ後に「「動かす」を指で引いて動かすこともできます。」（You can also drag “Move” with your finger.）が続きます。丸いボタンから出したツールバー（のぞき）の「動かす」は押すだけで、引いても動きません（契約 §18.2）。続けて読むと、のぞきでも引けると読めるかを見てください。

確かめていないこと（16.x）:

- **W の注の最後の点（次の文と続けて読むこと）**: 判定の理由は、この点に触れていません（判定の役に次の文が渡ったかを、W は見ていない）。だから、この点は判定で確かめていません。W の見方（判定ではない）: 日本語の元も同じ並びです（`SUPPORT.md` でも、§18.4 の文のすぐ後に「「動かす」を指で引いて動かすこともできます。」）。読み違えの余地があるなら日本語と英語で同じで、訳の字ではなく元の文の並びの点です。字も並びも替えていません。替えるなら日本語と英語の両方で、リードが決める点です。
- **母語の人の確認**: 英語の 1 文がいちばんふつうに読めるかは、母語の人に確かめていません。

この 16.x を埋めた後の枝 `r141-w-d4` でも、`build.py --check`・`lint.py`・`baseline.py --check` は 3 つとも終了 0 です（L-12 の目安の警告は 60 件のまま）。凍結の 4 つの表は `shasum -a 256 -c` で全部 OK です。この段で替えたのは `docs/i18n/REVIEW.md` だけです。

### 16.y 審査メモの 4 の 1 文を消す（0e-28、2026-11-23）

元は契約の第 5 版 §18.8 の決定 0e-28 です（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md)）。第 4 版 §17 から iPad のツールバーに「動かす」（Move）のボタンが出て、押すと吹き出しの題（`toolbar.grip.spoken`）と「…へ移す」の選び（`toolbar.moveTo.*`）も画面に出るので、審査メモの「新しい文は設定と読み上げだけ」が事実と合わなくなりました。W が、枝 `r141-w-d5` で `docs/store/review-note.txt` から次の 2 文を消しました（下の字は、消す前のファイルから機械で写した）。

| 所 | 消した字 |
| --- | --- |
| 「What is new in 1.4.1」の 4 の 1 文目（英語。14 で判定した 4 の 1 文目。逆翻訳は `docs/i18n/back/store-1_4_1-en.md` の RN141.4（4 の全体）） | New text is only in Settings and VoiceOver labels. |
| 日本語の要約の 4 つ目の文 | 新しい文は設定と読み上げだけ。 |

- 4 は「4. Unchanged: data (App Privacy stays "Data Not Collected"), handwriting storage, purchases and the age rating.」になりました。日本語の要約は「左上に日付、右上に「‹ 今日 ›」と等倍のボタン（設定 › 利き手 › 左手 で逆）。等倍は、日と週では 1 日・1 週の幅を画面の幅ちょうどに、月と年では開いたときの大きさにします。iPad はツールバーを「動かす」で上下左右へ（iPhone は下のまま）。データ・購入・年齢区分は同じ。規約類は日本語が正本で、英語は参考訳。サインイン不要。」です。
- **新しい英文は足していません。** 字を消しただけで、残った字は 1 字も替えていないので、元を見ない逆翻訳と判定はやり直していません（契約 §18.8）。4 の残りの字（「Unchanged: …」）は 14 の判定のままです。日本語の要約は訳ではなく日本語の元なので、逆翻訳の対象の外です。
- バイトは 4 つの組とも 96 バイト減りました（英語の 1 文と後ろの空白、日本語の 1 文）。組の作り方は [PROPOSALS_1_4_1.md](../store/PROPOSALS_1_4_1.md) §2.2 と同じです（案 A は 1 と日本語の要約の 1 つ目の文を §2.1 の表の字に替え、「なし」は 2 の「The next page…」の文を前の空白ごと外す）。同じ作り方で消す前のファイルから組み立てると、16 の数（3,993・3,995・3,942・3,944）にちょうど戻ります。

| 組み合わせ | 0e-28 の前（`wc -c`） | 0e-28 の後（`wc -c`） | 後の、最後の改行を除くバイト | 後の字（最後の改行を除く） |
| --- | ---: | ---: | ---: | ---: |
| 案 B・「The next page…」あり（今のファイル） | 3,993 | 3,897 | 3,896 | 3,573 |
| 案 A・「The next page…」あり | 3,995 | 3,899 | 3,898 | 3,573 |
| 案 B・「The next page…」なし | 3,942 | 3,846 | 3,845 | 3,522 |
| 案 A・「The next page…」なし | 3,944 | 3,848 | 3,847 | 3,522 |

- 16 の「機械で照らしたこと」と「判定の任意の案」の数（3,993 バイト、任意の案を入れたときの 3,997・3,999 バイト）は 0e-28 の前の数です（16 の字は記録として替えていない）。0e-28 の後なら、任意の案（+4 バイト）を入れても案 B で 3,901・案 A で 3,903 バイトです。入れてはいません（入れるなら、その 1 文の元を見ない逆翻訳と判定が要るのは 16 のとおり。リードが決める点）。

この 16.y の後の枝 `r141-w-d5` で、`build.py --check`・`lint.py`（L-1〜L-14）・`baseline.py --check` は 3 つとも終了 0 です（`L-9: ok: 12 locales, the URLs on the English side`。L-12 の目安の警告は 60 件のまま）。凍結の 4 つの表（`DATA_1_1`・`TESTS_1_3`・`TESTS_1_2_3`・`FIXTURES_1_3`）は `shasum -a 256 -c` で全部 OK です。この段で替えたのは `docs/store/review-note.txt`・`docs/store/PROPOSALS_1_4_1.md`・`docs/store/README.md`・`docs/i18n/REVIEW.md` の 4 つだけです。

### 16.z 16.x の 1 文の「丸いボタン」を「丸ボタンの道具の印」に（0e-34、2026-11-23）

元は契約の第 5 版 §18.8 の決定 0e-34 です（[R1_4_1_CONTRACT.md](../R1_4_1_CONTRACT.md)）。16.x の 1 文の「丸いボタンを押して」を、同じページの「ツールバーをしまうには？」と同じ「丸ボタンの道具の印を押して」に替えました。丸ボタンは道具の印と ↶（元に戻す）の 2 つでできていて、↶ を押してもツールバーは出ないためです（16.x の W の注の 3 つ目と同じ点）。英語は、同じページの「Tap the tool mark on the round button to bring the toolbar back」と同じ呼び方の「tap the tool mark on the round button」にしました（リードが書きました）。

- **元を見ない逆翻訳**: R が、英語の 1 文と、どこの文かの 1 行の説明（iPad・iPhone の手書きのカレンダーのアプリの、英語のサポートページの「How do I move the toolbar?」の答えの文）だけを受け取って、道具を使わずに日本語へ訳し戻しました（Workflow wf_9fbd44bb-558）。逆翻訳の字は、受け取ったまま表に写しました。
- **判定**: 判定の役が 1 人で、元の日本語・英語・逆翻訳と、アプリの事実（丸ボタンは道具の印と ↶、のぞきの「動かす」は押すだけ）と、この文の次の英文を受け取って照らしました。**○ で、△ と × は 0 です。** 任意の案はありません。表の注の列は、判定の理由をそのまま写したものです。
- **判定の後に替えた字は 0 です**（`SUPPORT.en.md` と `SUPPORT.md` は判定に渡した字のまま）。
- **母語の人の確認ではありません。**

| 所 | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 | 注（判定の理由） |
| --- | --- | --- | --- | --- | --- |
| `SUPPORT.en.md:166` の 6 文目（`SUPPORT.md:161` の 6 文目。つまみの文のすぐ後） | ツールバーをしまっているときは、丸ボタンの道具の印を押して出たツールバーの「動かす」から選べます（選んだ端に、ツールバーが開いたまま残ります）。 | When the toolbar is hidden, tap the tool mark on the round button, then tap “Move” on the toolbar that appears and choose an edge (the toolbar stays open at the edge you choose). | ツールバーをしまっているときは、丸いボタンのツールのマークをタップし、出てきたツールバーの「動かす」をタップして端を選びます（ツールバーは選んだ端で開いたままになります）。 | ○ | 英語は、しまった状態で丸ボタンの道具の印を押す、出たツールバーの「Move」を押す、端を選ぶ、選んだ端に開いたまま残る、という原文の手順と結果をすべて保っています。逆翻訳も原文とほぼ同じ意味に戻っています。「Move」は押すだけで引っぱれない、という事実とも合っています。「tool mark on the round button」もページのほかの箇所の言い方とそろっています。原文の「選べます」（できる）が英語では命令の形ですが、使い方の説明として自然で、意味は失われていません。 |

- 16.x の表の字は、記録として替えていません（16.x の時の字）。16.x の 1 文は、この 16.z の字に置き換わりました。

## 17. 1.4.2 のペンの色とメモ欄の紙（アプリの 13 の鍵・0e-32 の説明・「指でも書く」の短縮、2026-11-26）

元は契約の第 2 版 §8.1・§8.2 です（[R1_4_2_CONTRACT.md](../R1_4_2_CONTRACT.md)。§14 の「第 2 版への注」で読み替える）。替わった文は 3 つあります。

1. **アプリの新しい 13 キー**（契約 §8.1）: `tools/l10n/source/app-S.json` の 8 つ（ペンの色の名前 `toolbar.color.brown`・`gray`・`darkGreen`・`navy`、色の板の `toolbar.colorPanel.title`・`hint`・`otherColor`・`reset`）と、`app-U.json` の 5 つ（`settings.memoPaper.title`・`ruled`・`dots`・`plain`・`footer`）。「その他の色…」のキーは `toolbar.colorPanel.otherColor` です（契約 §8.1 の `toolbar.colorPanel.other` は、lint L-4 が複数形の対と読むため。契約 §14 の注。画面の identifier は `toolbar.colorPanel.other` のまま）。日本語と jaSha1 は D1a・D1b で入れた字のままで、そのとき入れた 9 言語の仮の訳（`docs/R1_4_2.md` の D1a の決め (a)、D1b の決め (a)）を D2 で訳し直しました。
2. **0e-32 の説明**（契約 §1.5）: `toolbar.grip.spoken` と `toolbar.moveTo.*` の 5 キーは、1.4.1 の「動かす」から画面にも出る（吹き出しの題と選択肢）ので、comment だけを直しました。日本語と 9 言語の訳は 1 字も替えていません。
3. **「指でも書く」の短縮**（de・es・pt-BR）: 1.4.1 で同じ行の右に「動かす」が入った後、13 インチの iPad の縦で、de・es・pt-BR の `toolbar.fingerToggle` の最後の字が、行の右の端のぼかしで切れていました（GLOSSARY §4 の「1.4.2 の直し」）。3 言語のこの名前と、同じ字にする決まりの `settings.input.allowFinger`、初回案内 `onboarding.pen.text` の中の引用を、短い語に替えました。

- **訳**: X が書きました（枝 `r142-w-d2x` の b0c4e3b）。13 キーは GLOSSARY の新しい §6 と照らし、117 の字のうち 18 を仮の訳から替えました（`toolbar.colorPanel.reset` の 9 言語、`toolbar.colorPanel.hint` の de・zh-Hans、`settings.memoPaper.title` の ko・zh-Hans・zh-Hant、`settings.memoPaper.dots` の fr、`settings.memoPaper.footer` の es・it・pt-BR）。残りの 99 は仮の訳のままです。指の名前は、de Mit Finger zeichnen → Fingereingabe、es Dibujar con el dedo → Usar el dedo、pt-BR Traçar com o dedo → Usar o dedo です（幅の上限は fr « Écrire au doigt » の 87.8 pt。GLOSSARY §4）。0e-32 は comment だけで、訳し直さないと X が決めました（GLOSSARY §5 の「幅」の下の点。下の「参考: 0e-32」）。`Localizable.xcstrings` は `build.py` で作り直しました。
- **元を見ない逆翻訳**: R が、訳の字だけを読んで訳し戻しました（0bfa64a、`docs/i18n/back/app-1_4_2.md`）。13 キー × 9 言語の 117 行と、指の 2 キー × 3 言語の 6 行で、123 行です。R は、日本語の元・comment・GLOSSARY・契約の ja の列を読んでいません。ただし、凍結の表の確かめ方を探して記録 `docs/R1_4_2.md` を grep したときに「その他の色」「メモ欄の紙」「最初の色に戻す」の字が出力に出て、X の commit の件名に「指でも書く」がありました。だから `toolbar.colorPanel.otherColor`・`settings.memoPaper.title`・`toolbar.colorPanel.reset`・`toolbar.fingerToggle` の 4 キーは、元を見ない逆翻訳として弱い物です（R がそのファイルに書いた。下の表の ＊。扱いは下の 7）。`docs/i18n/back/<言語>.json` は替えていません（下の 10）。`onboarding.pen.text` は、文の中の引用の名前だけが替わったので、全文の逆翻訳はありません（R の対象の外）。
- **判定**: 訳を書いた X とも R とも別の Claude 2 人（判定 1・判定 2）が、123 行を 1 行ずつ、日本語の元（source の ja と comment）・GLOSSARY（§1・§2・§4・§5・§6）・アプリの今の字（今の色の名前・ヒント・等倍の読み上げ・設定の脚注・メモ欄の語・元に戻すと購入の復元の語など）と照らしました（2026-11-26 の 04 時台）。判定 1 は画面のコード（`ColorPanelView.swift` の板の 2 つの行のボタン、`MemoPaperSettingsSection.swift` の Picker）も読み、参考に、初回案内の 3 行と 0e-32 の 5 キーの今の字も見ました。2 人の表は、この作業に別々に渡されました。2 人とも、ファイルは何も替えていません。
- **この作業（D2 の review17）**: 2 人の判定の全部（○・△・× と理由、気づき）と、R の表、X の記録を受け取り、△ と気づきを 1 つずつ、訳・GLOSSARY・アプリのほかのキーの字で確かめて扱いを決め、この節を書きました。この作業の Claude は日本語の元を読んでいます。下の全部の表の注の列は、2 人の判定の理由をこの作業がまとめたものです。
- **母語の人の確認ではありません。**

### 結果

「最後」の列は、この作業が付けた最後の判定です。2 人のどちらかが △ の行は △ です（訳を替えていないので、△ が残る）。

| 対象 | 行 | 判定 1 | 判定 2 | 最後 | 直した後 |
| --- | --- | --- | --- | --- | --- |
| 新しい 13 キー（9 言語） | 117 | ○ 113・△ 4 | ○ 115・△ 2 | ○ 112・△ 5 | 直さない（下の 1〜3） |
| 指の名前 `toolbar.fingerToggle`・`settings.input.allowFinger`（de・es・pt-BR） | 6 | ○ 3・△ 3 | △ 6 | △ 6 | 直さない（下の 4・5） |
| **計** | **123** | **○ 116・△ 7・× 0** | **○ 115・△ 8・× 0** | **○ 112・△ 11・× 0** | **判定の後に替えた訳は 0** |
| 参考: `onboarding.pen.text` の引用（de・es・pt-BR。R の対象の外） | 3 | ○ 3 | （行としては見ていない。指の行の理由に、初回案内の引用も文として通ると書いた） | ○ 3 | — |
| 参考: 0e-32 の 5 キー（9 言語。訳は替えていない） | 45 | 気になる所なし（判定に入れていない） | （見ていない） | — | — |

**× は 0 です。** 契約 §8.2 の「`docs/i18n/REVIEW.md` の新しい節 17 を作り、× を 0 に」は済みです。△ の 11 行は、どれも訳を替えていません（下の 1〜5）。判定の後に替えた訳は無いので、この 123 行のために、もう一度の元を見ない逆翻訳と判定は要りません。

### △ と気づきの扱い

| # | 誰の | 所 | 中身 | この作業が確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| 1 | 判定 1 の △（判定 2 は ○） | `toolbar.colorPanel.reset` の ko 색상 재설정・it Reimposta i colori・pt-BR Redefinir as cores | 3 つの動詞は字の上では「設定し直す・定め直す」で、R の逆翻訳も「色の再設定（リセット）」「色を設定し直す（リセット）」。訳に「最初の」が無いので、色を選ぶ板の上では「色を選び直す」とも読める（押すと、替えた丸の色が最初の 6 色に戻る。手書きは消えない）。it は、Apple の it の Reset の語が Ripristina（このアプリでは購入の復元の語）で、Reimposta は「Reimposta password」の「設定し直す」の読みが強い。直すなら ko 처음 색상으로 되돌리기 か 기본 색상으로 되돌리기、it Torna ai colori iniziali か Reimposta i colori iniziali、pt-BR Voltar às cores iniciais（Redefinir as cores iniciais は「最初の色を替える」と読めるので使わない）。ko には「直さなくても通る」と添えた | 判定 2 は 3 つとも ○ とした（iOS の Reset の語で、1.4.1 の `header.zoomReset.spoken` の 확대·축소 재설정・Reimposta lo zoom・Redefinir o zoom とそろい、元に戻す・購入の復元の語を避けている）。15 の「アプリの読み上げ `header.zoomReset.spoken` の訳し直し」では、同じ動詞の等倍の読み上げを R が「ズームを設定し直す」（it・pt-BR）と読み、2 人とも ○ だった。en の Reset Colors（2 人とも ○）も「最初の」を言わず、リセットの語の作りは同じ。3 言語の今の字は、元に戻す（실행 취소・Annulla・Desfazer）・やり直す（Ripeti・Refazer）・購入の復元（구입 복원・Ripristina acquisti・Restaurar compras）のどれとも別の字（`tools/l10n/translations` で確かめた） | **直さない**。2 人の判定が分かれ、3 言語だけ「最初の色に戻る」の形にすると、en・fr・de・es・zh の「リセット」の形と、1.4.1 の等倍の読み上げの形からずれる。替えると 3 行の元を見ない逆翻訳と判定がもう 1 回要る。**替えるかはリードが決めてよい**: 字は判定 1 の案で、どれも GLOSSARY §5 の避ける語を使わない。新機能の文・審査メモ・SUPPORT はこの 3 言語のボタンの名前を引かない（契約 §8.3 の「アプリの語」に入っていない）ので、ほかの文に広がらない。ko の 처음 색상으로 되돌리기 は 0d9241a までの仮の訳で、D1b の通しの run 45625473748 の `ColorPanelFitTests` を通った字。it・pt-BR の案は、仮の訳（Ripristina i colori iniziali・Restaurar as cores iniciais）より短い |
| 2 | 2 人の △ | `settings.memoPaper.plain` の it Bianca | 題の Carta delle note を受けた carta bianca（白紙）で、女性形も正しいが、1 語だけ並ぶ選びと読み上げでは色の「白」（判定 1 は人の名前とも）とも読める（R の注も同じ）。判定 1: 3 つの形もそろわない（A righe・Griglia a punti・Bianca） | 代わりの Senza righe は A righe と対になるが、点の紙も線が無いので字の上で重なる（2 人とも）。判定 2: 紙はダークでも白い（契約 §3.4）ので害は小さい。この作業の見方（出典は開いていない）: イタリア語のノートでは、無地のページを pagine bianche と呼ぶのがふつうで、選びの名前として通る | **直さない**（2 人とも既定はこのまま） |
| 3 | 判定 2 の △（判定 1 は ○） | `settings.memoPaper.ruled` の ko 줄 | 意味は通る（줄노트 の 줄。Apple のメモの「좁은 줄」とも合い、R も「線（罫）」と読んだ）が、1 字の 줄 は「行・列・ひも」とも読め、3 つの選びの中でいちばん弱い。読み上げでは単独に読まれる。直すなら 가로줄（横の線） | 判定 1 は、韓国のノートの中身の分け方（무지・줄・모눈・도트）の語で、ほかの 2 つ（도트 격자・무지）と並ぶと罫線と分かるとして ○ | **直さない**（判定 2 も既定はこのまま） |
| 4 | 2 人の △ | `toolbar.fingerToggle` の de Fingereingabe・es Usar el dedo・pt-BR Usar o dedo | 同じスイッチと読める（書く道具の帯の切り替えで、読み上げのヒント `toolbar.fingerToggle.hint` と初回案内の引用の文が、オンで指でも線が引けることを言う）が、「書く」と「でも」が字から消えた。de の Fingereingabe はタッチ入力全体の語でもあるので、オフが「指で何もできない」とも読める。es・pt-BR は、オフの字が「指を使わない」になり、実際の動き（指でスクロールとタップ）と字の上で食い違う | 2 人とも、幅の上限（fr « Écrire au doigt » 87.8 pt。GLOSSARY §4 の 1.4.2 の直し）の中で、動詞を残す形は入らないか、冠詞を落として不自然なので、直さないとした。幅は X の AppKit の測りで de 86.1・es 76.7・pt-BR 73.7 pt（この作業は測っていない） | **直さない** |
| 5 | 判定 2 の △（判定 1 は ○） | `settings.input.allowFinger` の de・es・pt-BR（ツールバーと同じ字） | 字だけで「書く」が無いのはツールバーと同じ。すぐ下の脚注（`settings.input.allowFinger.footer`）が、オンで指でも線、オフで指はスクロールとタップ、と言って補う | comment の決まり（「ツールバーの同じ語と合わせる」）で、ツールバーと同じ字でなければならない。判定 1 は、設定の節の見出し（Eingabe・Entrada）の下で、脚注が意味を言うので ○ | **直さない**（4 と同じ字） |
| 6 | 2 人の気づき | `settings.memoPaper.footer` の pt-BR の padrão | iOS の pt-BR では「既定」の語でもある（等倍の tamanho padrão など） | 2 人とも ○（選びのすぐ下の脚注なので柄と読め、R も柄と読んだ）。直すなら判定 1 の案の「O tipo de papel…」か「O desenho do papel…」で、そのときは GLOSSARY §6 の柄の pt-BR も直す | **直さない**（記録だけ） |
| 7 | 2 人の気づき、R の注 | R が元らしい日本語を見た 4 キー（表の ＊） | 元を見ない逆翻訳として弱い | 2 人とも、この 4 キーは訳の字と日本語の元を直接照らして決めた。R の逆翻訳は訳の字に従っていて、日本語の元の言い回しを写していない（reset の行に「最初の」が無く、指の行は「指での入力」「指を使う」で「指でも書く」ではなく、de の題は一般の「メモ用紙」と読んでいる）。reset と指の △ は、R の逆翻訳に頼っていない（判定 1） | **やり直さない**とこの作業は考える（2 人とも同じ考え）。字を替えたときは、新しい字を、日本語を見ない別の R に渡す。最後はリードが決める |
| 8 | 判定 1 の気づき | 板の 2 つのボタンと、指の名前の幅 | 幅は X の AppKit の測りで、判定の 2 人もこの作業も測っていない。設定の行は iPhone で、Papel de notas と Cuadrícula de puntos のように長い値が並ぶ | `ColorPanelFitTests` は速い道でも走る（`build.yml` の単体テストの段の名前の並び）。この節の commit を上げた速い道の run で見る。l10n-shots の写真（D1b の決め (m) で D2 に送った）で、de・fr・疑似の言語の板と、設定の「メモ欄の紙」の行の値が省略されないかを見るとよい | 記録だけ（リードが run と写真で見る） |
| 9 | 判定 1 の気づき（X の申し送り） | en Draw with Finger・it Scrivi con il dito | 替わっていないが、GLOSSARY §4 の 1.4.2 の直しによると、13 インチでも行が少しはみ出してスクロールする（字は切れない）。it は Scrivi col dito（81.9 pt）にすれば入る。`ToolbarFitTests` の F-13 は新しい上限を確かめていない | R の対象の外（この 2 つの字は替わっていない） | 記録だけ（リードが決める） |
| 10 | 判定 1 の気づき、R の注 | `docs/i18n/back/<言語>.json` | 13 の新しいキーが無く（9 言語とも 496 キーで、translations は 509 キー）、`toolbar.fingerToggle`・`settings.input.allowFinger` の de・es・pt-BR は前の訳とその逆翻訳のまま | 1.4.1 の 15 の前例（`back/app-1_4_1-fix.md` に今の訳の逆翻訳を置き、`back/<言語>.json` の前の訳は消さない）と同じ形。16 の前例（`toolbar.move.title` を `back/<言語>.json` に足した）もある | この作業では替えていない（リードが D2 を記録するときに決める） |
| 11 | 判定 1 の気づき | 0e-32 の 5 キー | 吹き出しの題とボタンとして 9 言語の今の字を読み、気になる所は無かった（de の Nach oben・Nach unten などは、Werkzeugleiste verschieben の題の下のボタンとして自然） | X の「訳し直さない」に同意（下の「参考: 0e-32」） | 記録だけ |
| 12 | GLOSSARY §6 の「確かめていないこと」 | ko 줄・it Bianca・zh 点阵 と、reset の「最初の」 | 判定で見てほしい、と X が書いた | zh 点阵・點陣 は 2 人とも ○（紙の選びの中では「ドットマトリクス」と読まれにくい）。ほかは上の 1〜3 | GLOSSARY §6 の「確かめていないこと」に、この節の結果を指す 1 点を足した（訳の字ではない） |

### 判定の後に替えた字

- **訳（`tools/l10n/translations/<言語>.json`）は 1 つも替えていません。** `Localizable.xcstrings` も b0c4e3b の字のままです。だから、この節の 123 行のために、もう一度の元を見ない逆翻訳と判定は要りません。
- GLOSSARY §6 の「確かめていないこと」に、判定の結果の指し先の 1 点を足しました（上の 12）。

### 元を見ない逆翻訳がまだの物

- 無し（この節の 123 行）。
- リードが上の 1（reset の ko・it・pt-BR）か 2（it Bianca）を替えると決めたときは、新しい字を、日本語を見ない R に渡して訳し戻し、判定にかけます。この作業の Claude は日本語の元を読んだので、自分で訳し戻しても元を見ない逆翻訳になりません。
- 上の 7（＊ の 4 キー）を別の R にやり直させるかは、リードが決めます（2 人の判定とこの作業は、要らないと考える）。

### 全部の表（新しい 13 キー、117 行）

行の順は `docs/i18n/back/app-1_4_2.md` と同じです（キーごと、言語は zh-Hans・zh-Hant・ko・en・fr・de・es・it・pt-BR）。訳と逆翻訳の字は、そのファイルから機械で写しました（訳の字は今の `tools/l10n/translations/<言語>.json` と 1 字も違わない）。逆翻訳の（ ）は R の注です。＊ は R が元らしい日本語を見たキー（上の 7）です。

| キー | 元の日本語 | 言語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 最後 | 注（2 人の判定の理由） |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `toolbar.color.brown` | 茶 | zh-Hans | 棕色 | 茶色 | ○ | ○ | ○ | 茶色のふつうの名前。今の「〜色」の形（黑色・浅蓝色）とそろう。読み上げだけで幅の決まりは無い |
| `toolbar.color.brown` | 茶 | zh-Hant | 棕色 | 茶色 | ○ | ○ | ○ | 書き言葉の茶色（台湾の話し言葉の 咖啡色 でなくても通じる。GLOSSARY §6） |
| `toolbar.color.brown` | 茶 | ko | 갈색 | 茶色 | ○ | ○ | ○ | 茶色のふつうの語。ほかの 11 色と別の語 |
| `toolbar.color.brown` | 茶 | en | Brown | 茶色 | ○ | ○ | ○ | 契約の案のまま。今の色の名前と同じ 1 語 |
| `toolbar.color.brown` | 茶 | fr | Marron | 茶色（栗色） | ○ | ○ | ○ | 日常の茶色の名前（判定 2: brun より自然で、#92400e の赤みの茶に合う） |
| `toolbar.color.brown` | 茶 | de | Braun | 茶色 | ○ | ○ | ○ | ふつうの名前 |
| `toolbar.color.brown` | 茶 | es | Marrón | 茶色 | ○ | ○ | ○ | スペインと中南米の両方で通じる（中南米だけの café にしない。GLOSSARY §1） |
| `toolbar.color.brown` | 茶 | it | Marrone | 茶色 | ○ | ○ | ○ | ふつうの名前 |
| `toolbar.color.brown` | 茶 | pt-BR | Marrom | 茶色 | ○ | ○ | ○ | ブラジルの綴り |
| `toolbar.color.gray` | グレー | zh-Hans | 灰色 | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | zh-Hant | 灰色 | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | ko | 회색 | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | en | Gray | 灰色 | ○ | ○ | ○ | 米国の綴り（GLOSSARY §1） |
| `toolbar.color.gray` | グレー | fr | Gris | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | de | Grau | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | es | Gris | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | it | Grigio | 灰色 | ○ | ○ | ○ | グレーのふつうの名前 |
| `toolbar.color.gray` | グレー | pt-BR | Cinza | 灰色 | ○ | ○ | ○ | ブラジルのふつうの語 |
| `toolbar.color.darkGreen` | 深緑 | zh-Hans | 深绿色 | 深緑色 | ○ | ○ | ○ | 今の 绿色 に 深 を付けた形。同じ系統の濃い色と分かり、緑と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | zh-Hant | 深綠色 | 深緑色 | ○ | ○ | ○ | 綠色 と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | ko | 진초록 | 濃い緑（深緑） | ○ | ○ | ○ | 今の 초록 に 진（濃い）を付けた形。同じ系統と分かる |
| `toolbar.color.darkGreen` | 深緑 | en | Dark green | 濃い緑 | ○ | ○ | ○ | 今の Light blue と同じく 2 語目は小文字（契約の案 Dark Green からの外れは GLOSSARY §6 の決め。読み上げでは大文字は聞こえない）。Green と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | fr | Vert foncé | 濃い緑 | ○ | ○ | ○ | Vert と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | de | Dunkelgrün | 濃い緑 | ○ | ○ | ○ | Grün と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | es | Verde oscuro | 濃い緑 | ○ | ○ | ○ | Verde と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | it | Verde scuro | 濃い緑 | ○ | ○ | ○ | Verde と言い分けられる |
| `toolbar.color.darkGreen` | 深緑 | pt-BR | Verde-escuro | 濃い緑 | ○ | ○ | ○ | 今の Azul-claro と同じハイフンの形（色の複合語の正しい綴り） |
| `toolbar.color.navy` | 紺 | zh-Hans | 藏青色 | 紺色 | ○ | ○ | ○ | 紺の決まった名前。蓝色・浅蓝色 と別の語で、「濃い青」でなく名前のある色 |
| `toolbar.color.navy` | 紺 | zh-Hant | 藏青色 | 紺色 | ○ | ○ | ○ | 藍色・淺藍色 と別の語 |
| `toolbar.color.navy` | 紺 | ko | 남색 | 藍色（紺） | ○ | ○ | ○ | 紺のふつうの語。파랑・하늘색 と別の語 |
| `toolbar.color.navy` | 紺 | en | Navy | 紺（ネイビー） | ○ | ○ | ○ | 契約の案。Blue・Light blue と別の語 |
| `toolbar.color.navy` | 紺 | fr | Bleu marine | 紺色（ネイビーブルー） | ○ | ○ | ○ | Bleu・Bleu clair と言い分けられる |
| `toolbar.color.navy` | 紺 | de | Marineblau | 紺色（ネイビーブルー） | ○ | ○ | ○ | Blau・Hellblau と言い分けられる（Dunkelblau にしなかったのは GLOSSARY §6 の理由どおり） |
| `toolbar.color.navy` | 紺 | es | Azul marino | 紺色（ネイビーブルー） | ○ | ○ | ○ | Azul・Azul claro と言い分けられる |
| `toolbar.color.navy` | 紺 | it | Blu marino | 紺色（ネイビーブルー） | ○ | ○ | ○ | Blu・Azzurro と言い分けられる |
| `toolbar.color.navy` | 紺 | pt-BR | Azul-marinho | 紺色（ネイビーブルー） | ○ | ○ | ○ | Azul・Azul-claro と言い分けられる。ハイフンの形も今の色とそろう |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | zh-Hans | 选择钢笔颜色 | ペンの色を選ぶ（钢笔 は字どおりには万年筆） | ○ | ○ | ○ | 钢笔 は GLOSSARY §2 のペン（道具の名前 `toolbar.tool.pen` と同じ字）。R の注の「万年筆」は字の上の意味で、アプリの中ではペンの道具。1.4.1 の 移动工具栏 と同じ動詞と名詞の形 |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | zh-Hant | 選擇鋼筆顏色 | ペンの色を選ぶ（鋼筆 は字どおりには万年筆） | ○ | ○ | ○ | 鋼筆 は §2 の語（上と同じ） |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | ko | 펜 색상 선택 | ペンの色の選択 | ○ | ○ | ○ | 名詞の形の操作名（1.4.1 の 확대·축소 재설정 と同じ扱い）。색상 は 기타 색상 と同じ語 |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | en | Choose Pen Color | ペンの色を選ぶ | ○ | ○ | ○ | 契約の案。Title Case で 1.4.1 の Move Toolbar と同じ形。板の名前としても丸の操作の名前としても読める |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | fr | Choisir la couleur du stylo | ペンの色を選ぶ | ○ | ○ | ○ | 不定詞と定冠詞（Déplacer la barre d’outils と同じ形）。stylo は §2 の語 |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | de | Stiftfarbe wählen | ペンの色を選ぶ | ○ | ○ | ○ | 名詞と不定詞（Werkzeugleiste verschieben と同じ形）。Stift は §2 の語 |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | es | Elegir el color de la pluma | ペンの色を選ぶ | ○ | ○ | ○ | 不定詞と定冠詞（Mover la barra de herramientas と同じ形）。pluma は §2 の語 |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | it | Scegli il colore della penna | ペンの色を選ぶ（Scegli は tu への命令の形。同じ板の hint の Tocchi は Lei の形） | ○ | ○ | ○ | 操作の名前は命令形がアプリの決まり（Sposta la barra degli strumenti・Reimposta lo zoom）で、文のヒント（Tocchi）は Lei。R の注の tu と Lei の混ざりは、今のアプリと同じ使い分け（2 人とも） |
| `toolbar.colorPanel.title` | ペンの色を選ぶ | pt-BR | Escolher a cor da caneta | ペンの色を選ぶ | ○ | ○ | ○ | 不定詞と定冠詞（Mover a barra de ferramentas と同じ形）。caneta は §2 の語 |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | zh-Hans | 再轻点一下可更换颜色 | もう一度軽くタップすると色を替えられます | ○ | ○ | ○ | 轻点 はアプリの今のタップの語（`toolbar.hint.event`）。「可…」は今のヒントと同じ形 |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | zh-Hant | 再點一下可更換顏色 | もう一度タップすると色を替えられます | ○ | ○ | ○ | 點一下 はアプリの今の語 |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | ko | 한 번 더 누르면 색상을 바꿀 수 있어요 | もう一度押すと色を変えられます | ○ | ○ | ○ | 해요체。누르면 は今のヒント（길게 누르면 …）と同じ動詞 |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | en | Tap again to change the color | 色を変えるには、もう一度タップしてください | ○ | ○ | ○ | 意味が同じ。今のヒント（Touch and hold to …）と同じ「動作 to 結果」の形で、文末に句点を付けないのも同じ |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | fr | Touchez à nouveau pour changer la couleur | 色を変えるには、もう一度タップしてください | ○ | ○ | ○ | vous の形。今のヒント（Maintenez le doigt pour …）と同じ作り |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | de | Tippen Sie erneut, um die Farbe zu ändern | 色を変えるには、もう一度タップしてください | ○ | ○ | ○ | Sie の形（GLOSSARY §1。仮の訳の不定詞から X が直した）。カンマも正しい |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | es | Toque de nuevo para cambiar el color | 色を変えるには、もう一度タップしてください | ○ | ○ | ○ | usted の形。今のヒント（Mantenga pulsado para …）とそろう |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | it | Tocchi di nuovo per cambiare il colore | 色を変えるには、もう一度タップしてください | ○ | ○ | ○ | Lei の形。今のヒント（Tenga premuto per …）とそろう |
| `toolbar.colorPanel.hint` | もう一度押すと、色を替えられます | pt-BR | Toque de novo para trocar a cor | 色を替えるには、もう一度タップしてください（trocar は「取り替える」） | ○ | ○ | ○ | você の形。trocar（取り替える）は、丸の色を入れ替える元の「替える」に近い |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | zh-Hans | 其他颜色… | その他の色… | ○ | ○ | ○ | 今の読み上げの名前 `toolbar.color.unknown`（其他颜色）に「…」1 字（U+2026）。Apple の中国語のメニューの形。板の行に楽に入る |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | zh-Hant | 其他顏色… | その他の色… | ○ | ○ | ○ | 上と同じ（其他顏色 ＋「…」） |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | ko | 기타 색상… | その他の色… | ○ | ○ | ○ | `toolbar.color.unknown`（기타 색상）とそろう |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | en | Other Color… | ほかの色… | ○ | ○ | ○ | 画面のボタンなので Title Case。読み上げの名前 Other color とそろう |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | fr | Autre couleur… | ほかの色… | ○ | ○ | ○ | 「…」の前に空白なし（省略の記号として正しい） |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | de | Andere Farbe… | ほかの色… | ○ | ○ | ○ | `toolbar.color.unknown` の字に「…」。短い |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | es | Otro color… | ほかの色… | ○ | ○ | ○ | `toolbar.color.unknown` の字に「…」 |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | it | Altro colore… | ほかの色… | ○ | ○ | ○ | `toolbar.color.unknown` の字に「…」 |
| `toolbar.colorPanel.otherColor`＊ | その他の色… | pt-BR | Outra cor… | ほかの色… | ○ | ○ | ○ | `toolbar.color.unknown` の字に「…」 |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | zh-Hans | 重置颜色 | 色をリセット | ○ | ○ | ○ | 重置 は初めの状態に戻す決まった語。1.4.1 の 重置缩放 とそろう。撤销（元に戻す）・恢复（購入の復元）を避けた |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | zh-Hant | 重置顏色 | 色をリセット | ○ | ○ | ○ | 重置縮放 とそろう。還原（元に戻す）を避けた |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | ko | 색상 재설정 | 色の再設定（リセット） | △ | ○ | △（直さない） | 判定 1: 재설정 は iOS の Reset の語で 확대·축소 재설정 とそろうが、字の上では「設定し直す」。「最初の」が無いので、色を選ぶ板の上では「色を選び直す」とも読める（直さなくても通る）。判定 2: iOS の ko の Reset の語で、실행 취소・복원 を避けた。直さない（下の「△ と気づきの扱い」の 1） |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | en | Reset Colors | 色をリセット | ○ | ○ | ○ | Reset は UI で初めの状態に戻す決まった語で、複数形で 6 つの丸の色全部と読める。Undo・Restore を避けた。Title Case |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | fr | Réinitialiser les couleurs | 色を初期化する（リセット） | ○ | ○ | ○ | Réinitialiser は「初めの状態に戻す」をはっきり言う（仮の訳の Rétablir はアプリの「やり直す」）。いちばん長い字で、X の測りで 17 pt 182.1 pt、264 pt の行に 1 行 |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | de | Farben zurücksetzen | 色をリセットする（元に戻す） | ○ | ○ | ○ | zurücksetzen は「元に戻す」がはっきりしている。Zoom zurücksetzen とそろう |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | es | Restablecer los colores | 色を元に戻す（リセット） | ○ | ○ | ○ | Restablecer は「前の状態に戻す」。Restablecer el zoom とそろう |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | it | Reimposta i colori | 色を設定し直す（リセット） | △ | ○ | △（直さない） | 判定 1: Reimposta lo zoom とそろうが、Apple の it の Reset は Ripristina（このアプリでは購入の復元の語）で、Reimposta は「設定し直す」（Reimposta password）の読みが強い。「最初の」が無い。判定 2: リセットの語で、Annulla・Ripristina を避けた。R の「設定し直す」は字どおりの読み。直さない（同じく 1） |
| `toolbar.colorPanel.reset`＊ | 最初の色に戻す | pt-BR | Redefinir as cores | 色を設定し直す（リセット） | △ | ○ | △（直さない） | 判定 1: Redefinir は iOS の pt-BR の Reset（Redefinir Ajustes）で Redefinir o zoom とそろうが、字の上では「定め直す」。「最初の」が無い。判定 2: リセットの語で、Desfazer・Restaurar を避けた。直さない（同じく 1） |
| `settings.memoPaper.title`＊ | メモ欄の紙 | zh-Hans | 备忘栏纸张 | メモ欄の紙 | ○ | ○ | ○ | メモ欄 = 备忘栏（今の `toast.growthCap`。仮の 备忘区 から X が直した）。纸张 は §2 の 纸 |
| `settings.memoPaper.title`＊ | メモ欄の紙 | zh-Hant | 備忘欄紙張 | メモ欄の紙 | ○ | ○ | ○ | 備忘欄（`toast.growthCap`）。上と同じ |
| `settings.memoPaper.title`＊ | メモ欄の紙 | ko | 메모 칸 종이 | メモ欄の紙（칸 は「枠・欄」） | ○ | ○ | ○ | 메모 칸 は `toast.growthCap`、종이 は §2 の語。名詞を重ねた設定の行の名前として自然 |
| `settings.memoPaper.title`＊ | メモ欄の紙 | en | Notes Paper | 「メモ」の紙（Notes は画面の名前と読める） | ○ | ○ | ○ | 契約の案。メモ = Notes（§2）。見出しの名前とも、一般の「メモ用」とも読め、どちらでも脚注が Notes and Free Notes と範囲を言う |
| `settings.memoPaper.title`＊ | メモ欄の紙 | fr | Papier des notes | メモの紙 | ○ | ○ | ○ | 「メモの紙」。行の名前として自然 |
| `settings.memoPaper.title`＊ | メモ欄の紙 | de | Notizpapier | メモ用紙（一般の語としての「メモ用紙」） | ○ | ○ | ○ | 一般の「メモ用紙」の語に近いが、右の値（Liniert など）と脚注の „Notizen“ „Freie Notizen“ で何の紙か分かる |
| `settings.memoPaper.title`＊ | メモ欄の紙 | es | Papel de notas | メモ用紙（メモの紙） | ○ | ○ | ○ | 上と同じ（R も「メモ用紙（メモの紙）」と読んだ） |
| `settings.memoPaper.title`＊ | メモ欄の紙 | it | Carta delle note | メモの紙 | ○ | ○ | ○ | 「メモの紙」 |
| `settings.memoPaper.title`＊ | メモ欄の紙 | pt-BR | Papel das notas | メモの紙 | ○ | ○ | ○ | 「メモの紙」 |
| `settings.memoPaper.ruled` | 罫線 | zh-Hans | 横线 | 横線 | ○ | ○ | ○ | 横线本 の語。ノートの紙の種類として自然 |
| `settings.memoPaper.ruled` | 罫線 | zh-Hant | 橫線 | 横線 | ○ | ○ | ○ | 上と同じ |
| `settings.memoPaper.ruled` | 罫線 | ko | 줄 | 線（罫。줄 は「線・行」） | ○ | △ | △（直さない） | 判定 1: 韓国のノートの中身の分け方（무지・줄・모눈・도트）の語で、ほかの 2 つと並ぶと罫線と分かる。判定 2: 1 字の 줄 は「行・列・ひも」とも読め、3 つの中でいちばん弱い（直すなら 가로줄。既定はこのまま）。直さない（下の 3） |
| `settings.memoPaper.ruled` | 罫線 | en | Lined | 罫線入り | ○ | ○ | ○ | 契約の案。ノートのふつうの語 |
| `settings.memoPaper.ruled` | 罫線 | fr | Ligné | 罫線入り | ○ | ○ | ○ | papier ligné の形。男性形が題の papier に合う |
| `settings.memoPaper.ruled` | 罫線 | de | Liniert | 罫線入り | ○ | ○ | ○ | ノートのふつうの語 |
| `settings.memoPaper.ruled` | 罫線 | es | Rayado | 罫線入り（rayado は「縞の」とも読める） | ○ | ○ | ○ | papel rayado（スペイン・中南米とも）。R の注の「縞」の読みは紙の選びの中では起きにくい |
| `settings.memoPaper.ruled` | 罫線 | it | A righe | 線の入った（罫線入り） | ○ | ○ | ○ | carta a righe・quaderno a righe のふつうの言い方 |
| `settings.memoPaper.ruled` | 罫線 | pt-BR | Pautado | 罫線入り | ○ | ○ | ○ | caderno pautado・papel pautado の語 |
| `settings.memoPaper.dots` | ドット方眼 | zh-Hans | 点阵 | ドット方眼（点の並び） | ○ | ○ | ○ | 点阵本 の語。GLOSSARY が気にした「ドットマトリクス」の読みは、紙の選びの中では起きにくい。逆翻訳もドット方眼 |
| `settings.memoPaper.dots` | ドット方眼 | zh-Hant | 點陣 | ドット方眼（点の並び） | ○ | ○ | ○ | 上と同じ |
| `settings.memoPaper.dots` | ドット方眼 | ko | 도트 격자 | ドットの格子 | ○ | ○ | ○ | 点の格子。線のマス目でなく点の並びと分かる |
| `settings.memoPaper.dots` | ドット方眼 | en | Dot Grid | ドット方眼 | ○ | ○ | ○ | 契約の案。線の方眼でなく点と分かる |
| `settings.memoPaper.dots` | ドット方眼 | fr | Grille de points | 点の格子 | ○ | ○ | ○ | 仮の訳の Points（点だけ）から X が直した。quadrillage（方眼）と取り違えない |
| `settings.memoPaper.dots` | ドット方眼 | de | Punktraster | 点の格子（ドット方眼） | ○ | ○ | ○ | ノートで使う語 |
| `settings.memoPaper.dots` | ドット方眼 | es | Cuadrícula de puntos | 点の方眼 | ○ | ○ | ○ | 点の方眼 |
| `settings.memoPaper.dots` | ドット方眼 | it | Griglia a punti | 点の格子 | ○ | ○ | ○ | 点の格子 |
| `settings.memoPaper.dots` | ドット方眼 | pt-BR | Grade de pontos | 点の格子 | ○ | ○ | ○ | 点の格子（判定 2: ブラジルのノートでは pontilhado も多いが、これも通じる） |
| `settings.memoPaper.plain` | 無地 | zh-Hans | 空白 | 白紙（何も無い） | ○ | ○ | ○ | 空白本 の語 |
| `settings.memoPaper.plain` | 無地 | zh-Hant | 空白 | 白紙（何も無い） | ○ | ○ | ○ | 上と同じ |
| `settings.memoPaper.plain` | 無地 | ko | 무지 | 無地 | ○ | ○ | ○ | 무지노트 の語（無地）。同音の 無知 は紙の選びの中では読まれにくい |
| `settings.memoPaper.plain` | 無地 | en | Blank | 白紙（何も無い） | ○ | ○ | ○ | 契約の案 |
| `settings.memoPaper.plain` | 無地 | fr | Uni | 無地 | ○ | ○ | ○ | papier uni。男性形が papier に合う |
| `settings.memoPaper.plain` | 無地 | de | Blanko | 白紙（無地） | ○ | ○ | ○ | ノートのふつうの語 |
| `settings.memoPaper.plain` | 無地 | es | Liso | 無地 | ○ | ○ | ○ | papel liso。男性形が papel に合う |
| `settings.memoPaper.plain` | 無地 | it | Bianca | 白紙（字どおりには「白い」。carta を受ける女性形で、1 語だけだと色の「白」とも読める） | △ | △ | △（直さない） | 2 人とも: 題の Carta delle note を受けた carta bianca（白紙）で、女性形も正しいが、1 語だけ並ぶ選びと読み上げでは色の「白」とも読める（R の注も同じ）。判定 1: 3 つの形もそろわない。直さない（下の 2） |
| `settings.memoPaper.plain` | 無地 | pt-BR | Liso | 無地 | ○ | ○ | ○ | caderno liso |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | zh-Hans | 这是备忘和自由备忘的纸张图案。手写内容保持不变。此设置按设备分别保存。 | これはメモと自由メモの紙の模様です。手書きの内容は変わらずそのままです。この設定は端末ごとに別々に保存されます。 | ○ | ○ | ○ | 3 つの事実（柄・手書きはそのまま・端末ごと）がそろう。备忘・自由备忘 は紙の見出しの字。手写内容保持不变 は `settings.hand.footer` と同じ。3 つ目は `settings.weekStart.footer` と同じ字 |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | zh-Hant | 這是備忘和自由備忘的紙張圖案。手寫內容保持不變。此設定依裝置分別儲存。 | これはメモと自由メモの紙の模様です。手書きの内容は変わらずそのままです。この設定は端末ごとに別々に保存されます。 | ○ | ○ | ○ | 上と同じ（此設定依裝置分別儲存 は週の始まりの脚注と同じ字） |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | ko | 메모와 자유 메모의 종이 무늬예요. 손글씨는 그대로 남아요. 이 설정은 기기마다 따로 저장해요. | メモと自由メモの紙の模様です。手書きの字はそのまま残ります。この設定は端末ごとに別に保存します。 | ○ | ○ | ○ | 上と同じ。해요체。자유 메모・손글씨・무늬 は GLOSSARY の語。3 つ目は週の始まりの脚注と同じ字 |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | en | The pattern of the paper in Notes and Free Notes. Your handwriting stays as it is. This setting is per device. | 「メモ」と「自由メモ」の紙の模様。あなたの手書きはそのままです。この設定は端末ごとです。（handwriting は「筆跡」とも読める） | ○ | ○ | ○ | 3 つの事実がそろう。1 つ目は動詞の無い句だが、脚注の説明として自然。メモ欄の 2 か所（月・日）は見出しがどちらも Notes なので範囲は合う。handwriting は §2 の語（R の「筆跡」の読みは前からの語で問題にしない）。3 つ目は週の始まりの脚注と同じ字 |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | fr | Le motif du papier des Notes et des Notes libres. Votre écriture manuscrite reste telle quelle. Ce réglage est propre à chaque appareil. | 「メモ」と「自由メモ」の紙の模様。あなたの手書きの字はそのまま残ります。この設定は端末ごとのものです。 | ○ | ○ | ○ | 上と同じ。écriture manuscrite は §2、motif は §6 の語。3 つ目は週の始まりの脚注と同じ字 |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | de | Das Muster des Papiers in „Notizen“ und „Freie Notizen“. Ihre Handschrift bleibt unverändert. Diese Einstellung gilt pro Gerät. | 「メモ」と「自由メモ」の紙の模様。あなたの手書きは変わりません。この設定は端末ごとに効きます。（Handschrift は「筆跡・字のくせ」とも読める） | ○ | ○ | ○ | 上と同じ。„ “ は de の引用符（§1）。Ihre Handschrift bleibt unverändert は `settings.hand.footer` とそろう |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | es | El diseño del papel de Notas y Notas libres. Su escritura a mano se mantiene tal cual. Este ajuste es propio de cada dispositivo. | 「メモ」と「自由メモ」の紙の柄（デザイン）。あなたの手書きはそのまま保たれます。この設定は端末ごとのものです。 | ○ | ○ | ○ | 上と同じ。escritura a mano（§2。仮の訳から X が直した）。diseño は §6 の柄の語 |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | it | Il motivo della carta di Note e Note libere. La Sua scrittura a mano resta invariata. Questa impostazione vale per ogni singolo dispositivo. | 「メモ」と「自由メモ」の紙の模様。あなたの手書きは変わらずに残ります。この設定は端末 1 台ずつに効きます。 | ○ | ○ | ○ | 上と同じ。scrittura a mano（§2。仮の訳から X が直した）。Sua は大文字（Lei の決まり） |
| `settings.memoPaper.footer` | メモ欄と自由メモの紙の柄です。手書きはそのまま残ります。この設定は端末ごとです。 | pt-BR | O padrão do papel de Notas e Notas livres. Sua escrita à mão continua igual. Este ajuste é de cada dispositivo. | 「メモ」と「自由メモ」の紙の柄。あなたの手書きは同じままです。この設定は端末ごとのものです。 | ○ | ○ | ○ | 上と同じ。escrita à mão（§2。仮の訳から X が直した）。padrão は「既定」とも読めるが、選びのすぐ下の脚注なので柄と読める（2 人とも ○。R も柄と読んだ。下の 6） |

### 全部の表（指の切り替えの名前、de・es・pt-BR、6 行）

`toolbar.fingerToggle` と `settings.input.allowFinger` は、ja も（指でも書く）、jaSha1 も（d3f8bf8e60）、9 言語の訳も同じ字です。en・fr・it・ko・zh-Hans・zh-Hant は替わっていません（en Draw with Finger、fr Écrire au doigt、it Scrivi con il dito、ko 손가락으로 쓰기、zh-Hans 用手指书写、zh-Hant 用手指書寫）。前の訳とその逆翻訳は `docs/i18n/back/<言語>.json` に残っています。

| キー | 元の日本語 | 言語 | 前の訳 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 最後 | 注（2 人の判定の理由） |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `toolbar.fingerToggle`＊ | 指でも書く | de | Mit Finger zeichnen | Fingereingabe | 指での入力 | △ | △ | △（直さない） | 2 人とも: 同じスイッチと読める（書く道具の帯の切り替えで、読み上げのヒント `toolbar.fingerToggle.hint` と初回案内の「Um auch mit dem Finger zu schreiben, aktivieren Sie „Fingereingabe“」がつなぐ）が、「書く」「でも」が消えた。ドイツ語ではタッチ入力全体の語でもあるので、オフが「指で何もできない」とも読める（実際はスクロールとタップ）。86.1 pt（X の測り）≤ 87.8 pt。動詞を残す形は入らないので直さない（下の 4） |
| `toolbar.fingerToggle`＊ | 指でも書く | es | Dibujar con el dedo | Usar el dedo | 指を使う | △ | △ | △（直さない） | 2 人とも: 同じスイッチと読める（ヒントと初回案内の「Para escribir también con el dedo, active “Usar el dedo”」がつなぐ）が、何に使うか（書く）と「でも」が消え、オフの字は「指を使わない」になって実際の動き（指でスクロールとタップ）と字の上で食い違う。76.7 pt。直さない（下の 4） |
| `toolbar.fingerToggle`＊ | 指でも書く | pt-BR | Traçar com o dedo | Usar o dedo | 指を使う | △ | △ | △（直さない） | 2 人とも: es と同じ（初回案内の「Para escrever também com o dedo, ative “Usar o dedo”」がつなぐ）。73.7 pt。es とそろう。直さない（下の 4） |
| `settings.input.allowFinger` | 指でも書く | de | Mit Finger zeichnen | Fingereingabe | 指での入力 | ○ | △ | △（直さない） | ツールバーと同じ字（comment の決まり）。判定 1: 節の見出し Eingabe の下で、すぐ下の脚注がオン（指でも線）とオフ（スクロールとタップ）を言うので、まぎれない。判定 2: 脚注で補われるが、字だけで「書く」が無いのはツールバーと同じ。直さない（下の 5） |
| `settings.input.allowFinger` | 指でも書く | es | Dibujar con el dedo | Usar el dedo | 指を使う | ○ | △ | △（直さない） | ツールバーと同じ字。判定 1: 節 Entrada の下で、脚注が意味を言う。判定 2: 脚注（también puede trazar líneas con el dedo / el dedo sirve para desplazarse y tocar）で補われるが、字だけで「書く」が無い。直さない（下の 5） |
| `settings.input.allowFinger` | 指でも書く | pt-BR | Traçar com o dedo | Usar o dedo | 指を使う | ○ | △ | △（直さない） | ツールバーと同じ字。判定 1: 節 Entrada の下で、脚注が意味を言う。判定 2: 脚注（você também pode traçar linhas com o dedo / o dedo serve para rolar e tocar）で補われるが、字だけで「書く」が無い。直さない（下の 5） |

### 参考: 初回案内の引用（`onboarding.pen.text`、de・es・pt-BR、3 行。R の対象の外）

替わったのは、2 段落目の文の中の「指でも書く」の引用だけです（文のほかの字は前と同じ）。

| 言語 | 替わった所 | 判定 1 | 理由 |
| --- | --- | --- | --- |
| de | Um auch mit dem Finger zu schreiben, aktivieren Sie „Fingereingabe“ in der Werkzeugleiste. | ○ | 文の前半「Um auch mit dem Finger zu schreiben」が「書く・でも」を言うので、名前が短くなっても意味は元と同じ。文法も正しい |
| es | Para escribir también con el dedo, active “Usar el dedo” en la barra de herramientas. | ○ | 同じ（前半 Para escribir también con el dedo） |
| pt-BR | Para escrever também com o dedo, ative “Usar o dedo” na barra de ferramentas. | ○ | 同じ（前半 Para escrever também com o dedo） |

ほかの今の文に、前の名前（Mit Finger zeichnen・Dibujar con el dedo・Traçar com o dedo）の引用は残っていません。この作業が `tools/l10n/translations`・`Sources`・`docs/store`・`docs/SUPPORT*.md` を探すと、出たのは `docs/store/PROPOSALS_1_4.md`（1.4 の記録）だけでした。判定 2 は、`docs/i18n/back` の 1.3・1.4 の行と M7B の文書にも残っている（過去の記録）と書きました。

### 参考: 0e-32（説明だけ替えた 5 キー。訳は 1.4.1 の字のまま）

5 キーの訳は、14 で読み上げの名前として判定しました（どれも ○）。1.4.1 の「動かす」（16）から、iPad で「動かす」を押すと開く吹き出しに、`toolbar.grip.spoken` が題として、`toolbar.moveTo.*` が選択肢のボタンとして出ます（今ある端の選択肢は出ない。iPhone には無い）。X は、1.4.1 の X が丸ボタンの長押しのメニューの `toolbar.moveEdge.*`（もともと画面に出る字）と同じ形で訳していたので、画面に出ても形は合っていて、吹き出しは字の幅に合わせて広がるので幅の決まりも無い、として訳し直しませんでした。判定 1 が今の字を吹き出しの題とボタンとして読み、気になる所はありませんでした（上の 11）。元を見ない逆翻訳は、字が替わっていないので、ありません（14 の表のまま）。

| キー | 元の日本語 | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `toolbar.grip.spoken` | ツールバーを動かす | Move Toolbar | 移动工具栏 | 移動工具列 | 도구 막대 옮기기 | Déplacer la barre d’outils | Werkzeugleiste verschieben | Mover la barra de herramientas | Sposta la barra degli strumenti | Mover a barra de ferramentas |
| `toolbar.moveTo.top` | 上へ移す | Move to Top | 移到顶部 | 移到頂端 | 위로 옮기기 | Déplacer en haut | Nach oben | Mover arriba | Sposta in alto | Mover para cima |
| `toolbar.moveTo.bottom` | 下へ移す | Move to Bottom | 移到底部 | 移到底部 | 아래로 옮기기 | Déplacer en bas | Nach unten | Mover abajo | Sposta in basso | Mover para baixo |
| `toolbar.moveTo.left` | 左へ移す | Move to Left | 移到左侧 | 移到左側 | 왼쪽으로 옮기기 | Déplacer à gauche | Nach links | Mover a la izquierda | Sposta a sinistra | Mover para a esquerda |
| `toolbar.moveTo.right` | 右へ移す | Move to Right | 移到右侧 | 移到右側 | 오른쪽으로 옮기기 | Déplacer à droite | Nach rechts | Mover a la derecha | Sposta a destra | Mover para a direita |

### 機械で照らしたこと

この作業が、枝 `r142-w-d2x` の 0bfa64a の上で python で照らしました（判定の 2 人も、同じことの多くを照らしている）。

- `docs/i18n/back/app-1_4_2.md` の 123 行の訳の字は、今の `tools/l10n/translations/<言語>.json` の字と 1 字も違いません（差 0）。行もそろっています（13 キー × 9 言語と、指の 2 キー × 3 言語）。
- 13 キーと指の 2 キーの `jaSha1` は、9 言語とも source の ja の sha1 の頭 10 字と同じです。
- GLOSSARY §6 の表の 12 行（色の名前 4・板の 4・メモ欄の紙の 4）× 9 言語の 108 マスは、今の訳と 1 字も違いません。
- `toolbar.colorPanel.otherColor` の「…」は、9 言語とも最後の 1 字の U+2026 で、前に空白はありません（「...」の 3 字もない）。
- 板の 12 色の名前（今のペンの 6 色、今のマーカーの名前のピンク・水色、新しい 4 色の `toolbar.color.*`）は、9 言語とも 12 とも別の字です（青・水色・紺、緑・深緑も言い分けている）。
- `toolbar.fingerToggle` と `settings.input.allowFinger` は 9 言語とも同じ字で、de・es・pt-BR の `onboarding.pen.text` は新しい名前を引いています。
- de の `settings.memoPaper.footer` の引用符は „ “ です。

### 確かめていないこと

- **母語の人の確認**: 9 言語のどれも、その言語の設定の画面と VoiceOver でいちばんふつうの言い方かは、母語の人に確かめていません（GLOSSARY §6 の「確かめていないこと」と同じ）。
- **Apple の画面の語**: it の Reset が Apple の画面で Ripristina であること（判定 1）、ko・pt-BR の 재설정・Redefinir が iOS の Reset の語であること（2 人）、イタリア語のノートの pagine bianche（この作業）は、どれも知識で、出典は開いていません。
- **幅**: 板の 2 つのボタン（いちばん長いのは fr Réinitialiser les couleurs の 182.1 pt）と指の名前（de 86.1・es 76.7・pt-BR 73.7 pt）は X の AppKit の測りです。`ColorPanelFitTests`（10 の言語、速い道でも走る）と、l10n-shots の写真（上の 8）で見ます。
- **写真**: 色の板の de・fr・疑似の言語の写真と、設定の「メモ欄の紙」の行の写真は、まだ撮っていません（D1b の決め (m)。D2 の写真の段）。

### lint

この節の commit の前の枝 `r142-w-d2x`（0bfa64a に、この節と GLOSSARY の 1 点を足した木）で、`tools/l10n/lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（L-2 は 528 キー、L-6 は 4,581 の訳、L-10 は xcstrings が source のとおり、`baseline.py` は 9cbc3c9 の 516 字のまま）。L-12 の字の幅の目安の警告は 58 件で、b0c4e3b と同じ数です（0d9241a の 60 件から、X が短くした `toolbar.fingerToggle` の de・es の 2 件が消えた）。凍結の表は `shasum -a 256 -c` で `DATA_1_1` 20・`TESTS_1_2_3` 8・`TESTS_1_3` 29・`FIXTURES_1_3` 37・`TESTS_1_4_1` 16・`TegakiKit/Tests/Compat10/FROZEN.sha256` 11 が全部 OK です。この段で替えたのは `docs/i18n/REVIEW.md` と `docs/i18n/GLOSSARY.md` だけです（Swift・`TegakiKit/Sources`・訳・J-1 は替えていない）。この節の commit を上げた速い道の run（Build and test だけ）の番号と結果は、リードが記録に書きます。

### 17.x 2 つの目の見直しの後の直し（2026-11-26 05 時台、D2 の取りまとめ）

D2 の文の見直し（should 1・should 2・nit 2）を受けて、この枝で 3 つを直しました。訳（`tools/l10n/translations/<言語>.json`）は 1 字も替えていないので、この節の 123 行の元を見ない逆翻訳と判定は、やり直しは要りません。

- **`toolbar.fingerToggle` の `maxEm` を 10.5 → 9.0**（`tools/l10n/source/app-S.json`）。新しい上限（fr « Écrire au doigt » 87.8 pt）は comment に書いてあるだけで、F-13（ja ＋ 76）も `maxEm` も止めないので、次の訳の直しでまた長くなっても何も知らせない、という指摘です。見直しの案は 87.8 ÷ 13 ≒ 6.8 でしたが、L-12 は字の幅を測らず「字数 × 0.6 em」で見積もるので、6.8 では上限の fr（15 字 = 9.0 em）自身と de（7.8）・es（7.2）も警告になります。だから、fr の 15 字を L-12 の数え方にした **9.0** にしました（fr はちょうどで警告にならない）。L-12 の警告は 58 → **59 件**（en Draw with Finger 9.6 em が新しく警告になった。it Scrivi con il dito 10.8 em は前から警告）。どちらも字は切れず、行が少しはみ出してスクロールする 2 つ（GLOSSARY §4）なので、警告は本当のことを言っています。comment の「maxEm は L-12 の粗い目安のまま」も、この数の意味に書き直しました。comment が替わったので `Localizable.xcstrings` を `build.py` で作り直しました（このキーの comment の 1 行だけが替わり、訳・ja・jaSha1 は同じ）。**F-13 と 13 インチの式から「動かす」（52 pt）を引く直しは、この段ではしていません**（`ToolbarFitTests` は U・T の持ち物で、式を直すと en・it の行のはみ出しで落ちる見込み。リードが決める）。
- **GLOSSARY §4 の縦 1024 pt の iPad**（12.9 インチ・13 インチの iPad Air）: 「fr 以下なら…字は切れません」を、写真の無い**推定**と書き直しました。en Draw with Finger は、1024 pt ではぼかしが 891.5 pt からになり、字の終わり 895.5 pt の最後の約 4 pt がぼかしにかかる見込みであることを、en の点に足しました（推定。リードへの申し送り: 1024 pt のシミュレータで 1 枚撮って確かめるか、受け入れると記録する）。
- **GLOSSARY §5 の「ビルド 31（§17・§18）」** を「ビルド 31（R1_4_1_CONTRACT.md §17・§18）」にしました（GLOSSARY の節と読めたため）。

直した後の木で、`lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（`baseline.py` は 9cbc3c9 の 516 字のまま）。

## 18. 1.4.2 の店と Web の文（新機能の文・審査メモの 1.4.2 の段・SUPPORT の 2 つの FAQ と版の 1 文、2026-11-26）

元は契約の第 2 版 §8.3〜§8.5 です（[R1_4_2_CONTRACT.md](../R1_4_2_CONTRACT.md)）。替わった文は 3 つの所にあります。(1) 新機能の文の 3 つの点（`docs/store/source-ja/whatsnew.txt`。契約 §8.3 の `>` の行から機械で写した。訳についての 1 行は 1.4.1 と同じ字で、14 の判定が今も有効）。(2) 審査メモの「What is new in 1.4.2」の 1〜3（`docs/store/review-note.txt`。英語は契約 §8.4 の字に、アプリの en の語を入れた。3 は 1.4.1 の 4 と番号のほかは同じ字）と、日本語の要約の 1.4.2 の文。(3) `docs/SUPPORT.en.md` の新しい 2 つの FAQ（How do I change the pen color?・How do I change the notes paper?）と、What if my iPad and iPhone have different versions? に足した 1 文（元は `docs/SUPPORT.md` の同じ所）。

- **訳**: 役 A・W が書きました（枝 `r142-w-d2a` の b33485a）。新機能の文は 11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt`（en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しでフォルダは無い）。アプリの語は X の最後の訳（枝 `r142-w-d2x` の e3cec22。17）の字です。
- **元を見ない逆翻訳（英語の 41 行）**: 新機能の文の en-US 4 行・審査メモ 7 行・SUPPORT.en 30 行（見出し 2 を含む）は、D2 の R が日本語の元を読まずに訳し戻しました（ffd900a、[docs/i18n/back/store-1_4_2-en.md](back/store-1_4_2-en.md)）。その R は、書き終えた後に日本語の元を読んで自分で ○・△・× を付けました（同じファイルの最後の節。○ 40・△ 1・× 0）。それは判定の 2 役ではないので、この節で判定し直しました。
- **元を見ない逆翻訳（10 の訳の 30 行）**: zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES の 3 つの点は、D2 の文の見直し（must）で「逆翻訳がまったく無い」とされました。だから D2 の取りまとめの Claude（この節を書いた Claude）が、日本語の元を読む**前に**、10 のファイルの字だけを読んで訳し戻しました（2026-11-26 05:39〜05:40 JST、[docs/i18n/back/store-1_4_2.md](back/store-1_4_2.md)）。読んだ物・読まなかった物・先に目に入った物は、そのファイルの頭に書きました。契約の見出しの「メモ欄の紙」が先に目に入っていたので、2 つ目の点の設定の名前を「メモ欄の紙」と訳し戻した zh-Hans・zh-Hant・ko の 3 行は、元を見ない逆翻訳として弱い物です（表の ＊。どれも訳の字が字のとおり「メモ欄の紙」で、ほかの読み方は考えにくい）。新機能の文の日本語の言い回し（「光っている」「長押しでも」「お好きな色」「濃い色の丸」）は見ておらず、逆翻訳は「強調表示された」「押したままにする」「好きな任意の色」などの訳の字に従っています。
- **判定**: 71 行（30 ＋ 41）を、2 つの見方で 1 行ずつ照らしました。**判定 1**（意味）: 逆翻訳と訳の字を、日本語の元（`source-ja/whatsnew.txt`、審査メモの日本語の要約と契約 §8.4、`docs/SUPPORT.md` の同じ所）と照らす。**判定 2**（語と事実）: 訳の中のアプリの語を、各言語のアプリの訳（e3cec22 の `tools/l10n/translations`）と機械で照らし、中身を契約 §3（§3.1 の 12 色・§3.2 の丸の記憶・§3.5 の開き方・§3.6 の閉じ方・§3.7 の選び方・§3.8 の置き場所・§3.9 のダークの縁）・§4（メモ欄の紙）・§5（データ）と照らす。○ は意味が同じ、△ は意味は同じだが言い方にずれがある、× は意味が違う（直す）。
- **判定の 2 役についての断り**: 判定 1 と判定 2 は、**どちらもこの取りまとめの Claude が、見方を分けて 2 回に分けて行いました**。この Claude は 30 行の R でもあり、判定のときは日本語の元を読んでいます。14〜16 の「訳を書いた Claude とも R とも別の Claude 2 人（相談していない）」より弱い形です（この段の作業の場には、別の Claude を立てる道具がありませんでした）。別の 2 人の判定が要るとリードが決めたときは、下の 2 つの全部の表の「逆翻訳」の列と訳の字（逆翻訳の 2 つのファイル）を、そのまま 2 人に渡せます。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 1 | 判定 2 | 最後 | 直した後 |
| --- | --- | --- | --- | --- | --- |
| 新機能の文の 3 つの点（10 の訳） | 30 | ○ 30 | ○ 30 | ○ 30 | — |
| 新機能の文（en-US。3 つの点と訳についての 1 行） | 4 | ○ 4 | ○ 4 | ○ 4 | — |
| 審査メモの 1.4.2 の段（1a〜1d・2a・2b・3） | 7 | ○ 6・△ 1 | ○ 6・△ 1 | ○ 6・△ 1 | 直さない（下の 1） |
| SUPPORT.en（見出し 2・ペンの色 16・メモ欄の紙 11・版の 1 文 1） | 30 | ○ 30 | ○ 30 | ○ 30 | — |
| **計** | **71** | **○ 70・△ 1・× 0** | **○ 70・△ 1・× 0** | **○ 70・△ 1・× 0** | **判定の後に替えた字は 0** |

**× は 0 です。** 判定の後に替えた字は無いので、この 71 行のために、もう一度の元を見ない逆翻訳と判定は要りません。`docs/store/README.md` の新機能の文の表の 1.4.2 の行と、審査メモの「1.4.2 から」の段の「元を見ない逆翻訳と判定はまだ」は、この節を指す字に直しました。

### △ と気づきの扱い

| # | 誰の | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| 1 | 判定 1・判定 2 の △ | 審査メモの 1 の 2 文目「The choice replaces that dot and is remembered on this device.」 | 字のとおりだと「選んだ物がその丸と入れ替わる」（R の注）。元（要約）は「選んだ色はその丸に入り」 | 審査の人は、丸の色が替わると読める（前の文が 12 色の板、後の文が線のデータ）。契約 §8.4 が英語の字で決めた文で、D2 の R の照らしも △ | **直さない**。替えるかはリードが決めてよい: 案「The chosen color replaces that dot's color and is remembered on this device.」（+14 バイト、4,000 バイトに入る）。替えたら、その 1 文を日本語を見ない R に渡して判定にかける |
| 2 | D2 の R の気づき 2 | 新機能の文の highlighted と、審査メモの selected | 同じ丸（光っている丸）を 2 つの語で言う | 新機能の文は利用者向け、審査メモは契約 §8.4 の字。どちらも今のペンの色の丸と読める | 直さない（記録だけ） |
| 3 | 判定 2 の気づき | pt-PT の店の文のアプリの語 | Ajustes・Papel das notas・Pautado・Grade de pontos・Liso はブラジルの語（R の注） | アプリは pt-BR だけで、ポルトガルの利用者もこの字を画面で見る。1.3〜1.4.1 の店の文と同じ扱い（README の「pt-PT はアプリの pt-BR の語」） | 直さない |
| 4 | 判定 2 の気づき | ko 줄・it Bianca（2 つ目の点） | 17 の △ 3・△ 2 と同じアプリの語 | 店の文では、紙の選びの 3 つの中で引用され、R も罫線・白紙と読んだ | 直さない。リードが 17 の 2・3 のアプリの語を替えるときは、店の文の同じ字も一緒に替える（README の決まり） |
| 5 | 判定 2 の気づき | de・es・pt-BR の「指でも書く」の名前の替わり | 新機能の文に書いていない | 契約 §8.3 の 3 つの点の外（「無い改善は書かない」の内で、書くかは任意。D2 の文の見直しの nit） | この節では扱わない（リードが確認ページで決める） |

### 元を見ない逆翻訳がまだの物

- 無し（この節の 71 行）。上の 1 を替えると決めたときは、その 1 文。

### 全部の表（新機能の文の 10 の訳、10 × 3 行）

訳の字と R の注は [docs/i18n/back/store-1_4_2.md](back/store-1_4_2.md) にあります（訳の字は今の 10 の `whatsnew.txt` から機械で写した）。＊ は R が見出しで「メモ欄の紙」を見ていた行です。

| 行 | 元の日本語（`source-ja`） | ロケール | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | zh-Hans | ・ペンの色を増やしました。強調表示された色の丸い点をもう一度軽くタップする（または長押しする）と、その点の色を 12 色のうちの 1 つか、好きな任意の色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | zh-Hant | ・ペンの色を増やしました。目立つように示された色の丸い点をもう一度タップする（または押したままにする）と、その点の色を 12 色のうちの 1 つか、好きな任意の色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸。醒目標示 は強調表示と読める（R もそう読んだ） |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | ko | ・ペンの色を増やしました。強調表示された色の丸をもう一度押すと（長く押しても）、その丸の色を 12 色のうちの 1 つか、好きな色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸。누르면（押すと）は元の「押すと」と同じ |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | fr-FR | ・ペンの新しい色が加わりました。強調表示された色の丸（pastille）をもう一度タップする（または長押しする）と、その丸の色を 12 色のうちの 1 色か、お好みの色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | de-DE | ・ペンの色が増えました。強調表示された色の点をもう一度タップする（または押したままにする）と、その点の色を 12 色のどれか、またはお好みの任意の色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | it | ・ペンの色が増えました。強調表示された色の丸（pallino）をもう一度タップする（または押したままにする）と、その丸の色を 12 色のうちの 1 色か、お好みの色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | pt-BR | ・ペンの色が増えました。強調表示された色の丸をもう一度タップする（または押したままにする）と、その丸の色を 12 色のうちの 1 色か、好きな任意の色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | pt-PT | ・ペンの色が増えました。強調表示された色の丸をもう一度タップする（または押したままにする）と、その丸の色を 12 色のうちの 1 色か、お好みの任意の色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸。realçado・premido・novamente はポルトガルの語 |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | es-MX | ・ペンの色を増やしました。強調表示された色の丸をもう一度タップする（または押したままにする）と、その丸の色を 12 色のうちの 1 色か、お好みの色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸。pluma はアプリの es の「ペン」（`toolbar.tool.pen` の Pluma、GLOSSARY の es ペン = Pluma） |
| 点 1 | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | es-ES | ・ペンの色を増やしました。強調表示された色の丸をもう一度タップする（または押したままにする）と、その丸の色を 12 色のうちの 1 色か、お好みの色に替えられます。 | ○ | ○ | 光っている = 強調・ハイライトの語、長押しでも = その言語の長押しの語で括弧。12 色・好きな色・その丸の色を入れ替える、が元と同じ。長押しで開くのは光っている丸だけ（§3.5）で、括弧の「それ」も光っている丸。pluma はアプリの es の「ペン」（`toolbar.tool.pen` の Pluma、GLOSSARY の es ペン = Pluma） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | zh-Hans ＊ | ・「設定」に「メモ欄の紙」を足しました。「メモ」欄と「自由メモ」欄の紙は、「横線」「点の格子」「空白（無地）」から選べます。手書きの中身はそのまま変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3）。＊（R が「メモ欄の紙」を見出しで見ていた）。訳の 备忘栏纸张 は字のとおり「メモ欄の紙」なので、ほかの訳し方は考えにくい |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | zh-Hant ＊ | ・「設定」に「メモ欄の紙」を足しました。「メモ」欄と「自由メモ」欄の紙は、「横線」「点の格子」「空白（無地）」から選べます。手書きの中身はそのまま変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3）。＊（同じ）。備忘欄紙張 は字のとおり「メモ欄の紙」 |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | ko ＊ | ・設定に「メモ欄の紙」を足しました。「メモ」欄と「自由メモ」欄の紙を、「罫線（줄＝線）」「ドットの格子」「無地」から選べます。手書きはそのまま残ります。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3）。줄 は 17 の △ 3（アプリの語）。紙の選びの 3 つの中では罫線と読める（R もそう読んだ） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | fr-FR | ・「設定」に「メモの紙」の項目が加わりました。「メモ」と「自由メモ」の欄の紙は、「罫線入り」「点の格子」「無地」から選べます。あなたの手書きはそのまま残ります。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | de-DE | ・設定に「メモ用紙」の項目ができました。「メモ」と「自由メモ」の欄の紙に、「罫線入り」「点の格子（ドット方眼）」「無地（Blanko）」を選べます。あなたの手書きは変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | it | ・設定に「メモの紙」の項目が加わりました。「メモ」と「自由メモ」の欄の紙に、「罫線入り」「点の格子」「白（無地）」を選べます。あなたの手書きはそのまま変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3）。Bianca は 17 の △ 2（アプリの語）。carta の選びでは白紙と読める（R もそう読んだ） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | pt-BR | ・設定に「メモの紙」の項目が加わりました。「メモ」と「自由メモ」の欄の紙は、「罫線入り」「点の格子」「無地」から選べます。あなたの手書きはそのままです。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | pt-PT | ・設定に「メモの紙」の項目が加わりました。「メモ」と「自由メモ」の欄の紙は、「罫線入り」「点の格子」「無地」から選べます。あなたの手書きはそのまま保たれます。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3）。Ajustes・Papel das notas・Pautado・Grade de pontos・Liso はアプリの pt-BR の語（1.3〜1.4.1 の店の文と同じ扱い）。ほかはポルトガルの書き方（pode escolher・mantém-se） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | es-MX | ・設定に「メモの紙」の項目を加えました。「メモ」と「自由メモ」の欄の紙は、「罫線入り」「点の格子」「無地」から選べます。あなたの手書きはそのまま変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3） |
| 点 2 | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | es-ES | ・設定に「メモの紙」の項目を加えました。「メモ」と「自由メモ」の欄の紙は、「罫線入り」「点の格子」「無地」から選べます。あなたの手書きはそのまま変わりません。 | ○ | ○ | 設定・メモ欄の紙・メモ・自由メモ・罫線・ドット方眼・無地は、アプリの訳と同じ字（機械）。手書きはそのまま、が元と同じ（§4.3） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | zh-Hans | ・ダークモードで、ツールバーの色の濃い丸い点が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | zh-Hant | ・ダークモードで、ツールバーの色の濃い丸い点が、前よりはっきり見えるようになりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | ko | ・ダークモードで、ツールバーの濃い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | fr-FR | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | de-DE | ・ダークモードで、ツールバーの暗い色の点が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | it | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | pt-BR | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | pt-PT | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | es-MX | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |
| 点 3 | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | es-ES | ・ダークモードで、ツールバーの暗い色の丸が、前より見やすくなりました。 | ○ | ○ | ダークモードはその言語の iOS の呼び方。濃い色の丸が見えやすくなった、が元と同じ（§3.9） |

### 全部の表（英語の 41 行）

訳と逆翻訳の字は [docs/i18n/back/store-1_4_2-en.md](back/store-1_4_2-en.md) から機械で写しました（逆翻訳は D2 の R の字のまま）。元の日本語は、そのファイルの最後の節の字です（審査メモの 1c・1d は要約に無く、契約 §8.4 の英語の字）。

| id | 元の日本語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| 1.4.2.W1.en-US | ・ペンの色を増やしました。光っている色の丸をもう一度押すと（長押しでも）、12 色やお好きな色から選んで、その丸の色を入れ替えられます。 | • Added more pen colors. Tap the highlighted color dot again (or touch and hold it) to replace its color with one of 12 colors or any color you like. | ・ペンの色を増やしました。強調表示されている色の丸をもう一度タップする（または長押しする）と、その丸の色を、12 色のどれか、または好きな色に替えられます。 | ○ | ○ | 「光っている」= highlighted、「長押しでも」= or touch and hold it。12 色は契約 §3.1、長押しで開くのは光っている丸だけ（§3.5）で、文の it も光っている丸。R の注の「好きな色の選び方」は元にも無い |
| 1.4.2.W2.en-US | ・設定に「メモ欄の紙」を足しました。メモ欄と自由メモの紙を、罫線・ドット方眼・無地から選べます。手書きはそのまま残ります。 | • Added “Notes Paper” to Settings. For the paper of the “Notes” and “Free Notes” areas, you can choose “Lined”, “Dot Grid” or “Blank”. Your handwriting stays as it is. | ・設定に「Notes Paper（メモの紙）」を加えました。「Notes（メモ）」と「Free Notes（自由メモ）」の欄の紙を、「Lined（罫線）」「Dot Grid（ドット方眼）」「Blank（無地）」から選べます。手書きはそのままです。 | ○ | ○ | Settings・Notes Paper・Notes・Free Notes・Lined・Dot Grid・Blank はアプリの en の字（機械）。「メモ欄」= “Notes” の欄（月の下と日の右の欄の見出し `paper.memo`）。§4.3 の欄と合う |
| 1.4.2.W3.en-US | ・ダークモードで、ツールバーの濃い色の丸を見えやすくしました。 | • In Dark Mode, the dark color dots in the toolbar are now easier to see. | ・ダークモードで、ツールバーの暗い色の丸が見やすくなりました。 | ○ | ○ | 「濃い色」= dark color。§3.9 のダークの縁 |
| 1.4.2.AI.en-US | 訳は AI が作り、まだ母語の人の確認を受けていません。誤りがあればお知らせください。 | Translations were made with AI and have not yet been reviewed by native speakers. Please tell us about mistakes. | 翻訳は AI で作ったもので、まだ母語話者の確認を受けていません。誤りがあればお知らせください。 | ○ | ○ | 1.4.1 と同じ字（14 の判定） |
| RN142.1a | 要約: 光っている色の丸をもう一度押す（長押しでも）と、色の板（12 色・その他の色…・最初の色に戻す）が開きます。 | 1. Pen colors: tap the selected color dot again (or touch and hold it) to open a small panel with 12 colors, "Other Color…" (the system color picker) and "Reset Colors". | 1. ペンの色: 選ばれている色の丸をもう一度タップする（または長押しする）と、12 色と "Other Color…"（ほかの色…。システムの色選び）と "Reset Colors"（色をリセット）の入った小さなパネルが開きます。 | ○ | ○ | 契約 §8.4 の字の「the reset button」をアプリの en の Reset Colors にした。selected は新機能の文の highlighted と同じ丸（下の気づき 2） |
| RN142.1b | 要約: 選んだ色はその丸に入り、端末ごとに覚えます。 | The choice replaces that dot and is remembered on this device. | 選んだものがその丸と入れ替わり、この端末に記憶されます。 | △ | △ | 字のとおりだと「丸と入れ替わる」（R の注）。元（要約）は「その丸に入る」。審査の人は丸の色が替わると読めるので意味は通る。契約 §8.4 の英語の字（下の 1） |
| RN142.1c | （要約に無い）契約 §8.4 の英語の字、中身は §5（線は前から色を hex で持つ） | Stroke data is unchanged (each stroke already stores its color as a hex value). | 線のデータは変わっていません（どの線も、前から色を 16 進の値で持っています）。 | ○ | ○ | §5（線は前から色を hex で持ち、保存の形は変えない） |
| RN142.1d | （要約に無い）契約 §8.4 の英語の字 | To check: open a week page, tap the black dot again, choose Brown and write. | 確かめ方: 週のページを開き、黒の丸をもう一度タップし、Brown（茶色）を選んで書いてください。 | ○ | ○ | 最初のペンは黒（D2 の R の照らし: `defaultPen` は `penColors[0]`）。Brown は §3.1 の 12 色にあり、アプリの en の字 |
| RN142.2a | 要約: 設定 › メモ欄の紙 で罫線・ドット方眼・無地 | 2. Settings > Notes Paper: Lined, Dot Grid or Blank for the Notes and Free Notes areas. | 2. 設定 > Notes Paper（メモの紙）: Notes（メモ）と Free Notes（自由メモ）の欄に、Lined（罫線）・Dot Grid（ドット方眼）・Blank（無地）のどれか。 | ○ | ○ | アプリの en の語。動詞の無い短い書き方は 1.4.1 の審査メモと同じ形 |
| RN142.2b | 要約: （手書きは動きません） | Only the pattern drawn on the paper changes; handwriting does not move. | 変わるのは紙に描かれる模様だけで、手書きは動きません。 | ○ | ○ | §4.3（変わるのは紙の柄だけ） |
| RN142.3 | 要約: データ・購入・年齢区分は同じ。 | 3. Unchanged: data (App Privacy stays "Data Not Collected"), handwriting storage, purchases and the age rating. | 3. 変わらないもの: データ（App のプライバシーは「データの収集なし」のまま）、手書きの保存、購入、年齢区分。 | ○ | ○ | 1.4.1 の 4 と同じ字（14・16.y の判定も有効） |
| 見出し 1 | ペンの色を替えるには？ | How do I change the pen color? | ペンの色を変えるには？ | ○ | ○ | 元は「替える」、訳は change。同じ意味 |
| S.pen.1 | ペンを選ぶと、ツールバーに色の丸が 6 つ並びます。 | When you choose the pen, six color dots appear in the toolbar. | ペンを選ぶと、ツールバーに 6 つの色の丸が出ます。 | ○ | ○ | §3.2（ペンの 6 つの丸） |
| S.pen.2 | 光っている丸（今のペンの色）をもう一度押すと（長押しでも）、その丸のそばに色の板が開きます（1.4.2 から）。 | Tap the highlighted dot (the current pen color) again, or touch and hold it, and a color panel opens next to that dot (from version 1.4.2). | 強調表示されている丸（今のペンの色）をもう一度タップするか長押しすると、その丸の隣に色のパネルが開きます（バージョン 1.4.2 から）。 | ○ | ○ | §3.5（光っている丸の押しと長押し）・§3.8（丸のそばに開く） |
| S.pen.3 | 板には、12 色（今までの 6 色と、新しい 6 色）と、「その他の色…」「最初の色に戻す」があります。 | The panel has 12 colors (the six colors from before and six new ones), “Other Color…” and “Reset Colors”. | パネルには、12 色（前からの 6 色と新しい 6 色）と「Other Color…（ほかの色…）」と「Reset Colors（色をリセット）」があります。 | ○ | ○ | §3.1（今の 6 色と新しい 6 色）。2 つのボタンはアプリの en の字 |
| S.pen.4 | 「その他の色…」では、iPad・iPhone に元からある色選びの画面で、どんな色でも選べます。 | With “Other Color…”, you can choose any color in the color picker that comes with iPad and iPhone. | 「Other Color…」では、iPad と iPhone に付いている色選び（カラーピッカー）で、どんな色でも選べます。 | ○ | ○ | §3.7（システムの色選び） |
| S.pen.5 | 選んだ色は板を開いた丸に入り、ペンもその色になります（太さはそのままです）。 | The color you choose goes into the dot you opened the panel from, and the pen changes to that color (the width stays the same). | 選んだ色は、パネルを開いたもとの丸に入り、ペンもその色に替わります（太さはそのまま）。 | ○ | ○ | §3.7（choose。太さはそのまま） |
| S.pen.6 | 選んだ色がほかの丸にもうあるときは、その丸を選ぶだけです（同じ色の丸が 2 つにはなりません）。 | If another dot already has that color, that dot is simply selected (no two dots have the same color). | ほかの丸がもうその色を持っているときは、その丸が選ばれるだけです（同じ色の丸が 2 つになることはありません）。 | ○ | ○ | §3.7 の choose（ほかの丸にある色は、その丸を選ぶ） |
| S.pen.7 | 「最初の色に戻す」を押すと、6 つの丸が最初の 6 色に戻ります。 | “Reset Colors” sets the six dots back to the first six colors. | 「Reset Colors」は、6 つの丸を最初の 6 色に戻します。 | ○ | ○ | §3.7 の reset |
| S.pen.8 | 板は、紙に書き始めたとき、板の外に触れたとき、色を選んだときに閉じます。 | The panel closes when you start writing on the paper, when you touch outside it, or when you choose a color. | パネルは、紙に書き始めたとき、パネルの外に触れたとき、色を選んだときに閉じます。 | ○ | ○ | §3.6 の閉じ方のうちの 3 つで、元も同じ 3 つ |
| S.pen.9 | 板を開いたまま書き始めても、その線は書けます。 | If you start writing while it is open, that stroke is still written. | 開いているときに書き始めても、その線はちゃんと書かれます。 | ○ | ○ | §3.6（触れは止めない。書き始めた線は書ける） |
| S.pen.10 | 替えた丸の色は、端末ごとに覚えます（iPad と iPhone で別々です）。 | The colors of the dots are remembered on each device (separately on your iPad and your iPhone). | 丸の色は端末ごとに覚えられます（iPad と iPhone で別々に）。 | ○ | ○ | 元は「替えた丸の色」。意味は同じ（§3.2、端末ごとの UserDefaults） |
| S.pen.11 | 書いた線は、その色のまま iCloud でほかの端末にも届きます。 | The strokes you write keep their color and reach your other devices through iCloud. | 書いた線は色を保ったまま、iCloud でほかの端末に届きます。 | ○ | ○ | §5（線の色は線と一緒に保存され、iCloud で届く） |
| S.pen.12 | iPad でツールバーを上・左・右の端に置いたときも、しまったツールバーを丸ボタンの道具の印で出したときも、同じように開きます。 | The panel opens in the same way when, on iPad, the toolbar is at the top, left or right edge, and when you bring out the hidden toolbar with the tool mark on the round button. | iPad でツールバーが上・左・右の端にあるときも、隠したツールバーを丸いボタンの道具の印で出したときも、パネルは同じように開きます。 | ○ | ○ | §3.8。「丸ボタンの道具の印」= the tool mark on the round button（1.4.1 の SUPPORT.en と同じ言い方） |
| S.pen.13 | iPhone では、ツールバーの上に板が出ます。 | On iPhone, the panel appears above the toolbar. | iPhone では、パネルはツールバーの上（上側）に出ます。 | ○ | ○ | §3.8（下のバーでは、板の下端は丸の上 8 pt） |
| S.pen.14 | 紙の色に近い薄い色を選ぶと、書いた線が見えにくくなります。 | If you choose a light color close to the color of the paper, your strokes are hard to see. | 紙の色に近い明るい色を選ぶと、線が見えにくくなります。 | ○ | ○ | 「薄い色」= light color。§3.7（紙に近い色も止めない） |
| S.pen.15 | そのときは、ほかの色を選ぶか、「最初の色に戻す」を押してください。 | Then choose another color, or tap “Reset Colors”. | そのときは別の色を選ぶか、「Reset Colors」をタップしてください。 | ○ | ○ | 元と同じ意味 |
| S.pen.16 | マーカーの色は 4 色のままです。 | The marker still has 4 colors. | マーカーは今までどおり 4 色です。 | ○ | ○ | マーカーの丸は今と同じ（§3.5） |
| 見出し 2 | メモ欄の紙を替えるには？ | How do I change the notes paper? | メモの紙を変えるには？ | ○ | ○ | 見出しと S.ver.1 は小文字の notes paper、設定の名前は S.paper.1 の “Notes Paper”。元も同じ語を両方に使う |
| S.paper.1 | アプリの 設定 › メモ欄の紙 で、「罫線」「ドット方眼」「無地」から選べます（1.4.2 から）。 | In the App's Settings > Notes Paper, choose “Lined”, “Dot Grid” or “Blank” (from version 1.4.2). | アプリの 設定 > Notes Paper（メモの紙）で、「Lined（罫線）」「Dot Grid（ドット方眼）」「Blank（無地）」から選んでください（バージョン 1.4.2 から）。 | ○ | ○ | アプリの en の語。§4.2 |
| S.paper.2 | 最初は罫線です。 | Lined is the default. | 最初は Lined（罫線）です。 | ○ | ○ | §4.1（無いときは罫線） |
| S.paper.3 | 月のページのメモ欄、日のページの右の「メモ」、日と週のページの 24 時の下の「自由メモ」が、そろって変わります。 | The Notes area of the month page, the “Notes” column on the right of the day page and the “Free Notes” area below 24:00 on the day and week pages all change together. | 月のページのメモ欄、日のページの右の「Notes（メモ）」の列、日と週のページの 24:00 より下の「Free Notes（自由メモ）」の欄が、全部いっしょに変わります。 | ○ | ○ | §4.4 の 3 か所（月のメモ欄・日の右の「メモ」・日と週の 24 時の下の「自由メモ」） |
| S.paper.4 | 横につながった週と日のページでも同じです。 | The same goes for week and day pages joined side by side. | 横につないだ週と日のページも同じです。 | ○ | ○ | §4.3・§4.4（つないだ週と日も同じ柄） |
| S.paper.5 | 「このページを PDF」で書き出す PDF も、その柄になります。 | A PDF made with “This Page as PDF” has that pattern too. | 「This Page as PDF（このページを PDF に）」で作った PDF にも、その模様が付きます。 | ○ | ○ | §4.3 の PDF。This Page as PDF はアプリの en の字（`export.pdf.title`） |
| S.paper.6 | ドット方眼では、罫線があった高さに、横も同じ間隔で小さな点が並びます。 | With Dot Grid, small dots are placed at the heights where the lines were, with the same spacing across. | Dot Grid では、線のあった高さに小さな点が置かれ、横にも同じ間隔で並びます。 | ○ | ○ | §4.4: 点の行は罫線と同じ高さ、列も同じ 50 の間隔。何と同じ間隔かは、元の「横も同じ間隔で」と同じ開き方（R の注） |
| S.paper.7 | 無地では、線も点もありません。 | With Blank, there are neither lines nor dots. | Blank では、線も点もありません。 | ○ | ○ | §4.4（無地） |
| S.paper.8 | 変わるのは紙の柄だけで、手書きは 1 本も動きません。 | Only the pattern of the paper changes; none of your handwriting moves. | 変わるのは紙の模様だけで、手書きはどれも動きません。 | ○ | ○ | 元の「1 本も」= none of |
| S.paper.9 | 罫線に戻すと、前と同じ見た目に戻ります。 | If you go back to Lined, the paper looks the same as before. | Lined に戻すと、紙は前と同じ見た目になります。 | ○ | ○ | §4.4（罫線の道は今の字のまま） |
| S.paper.10 | この設定は端末ごとに覚えます（iPad と iPhone で別々に選べます）。 | This setting is remembered on each device (you can choose separately on your iPad and your iPhone). | この設定は端末ごとに覚えられます（iPad と iPhone で別々に選べます）。 | ○ | ○ | §4.1（端末ごと） |
| S.paper.11 | 1.4.2 より前の版の端末では、罫線のままです。 | On a device with a version earlier than 1.4.2, the paper stays lined. | 1.4.2 より前のバージョンの端末では、紙は罫線のままです。 | ○ | ○ | §5（前の版は罫線） |
| S.ver.1 | 1.4.2 で選べるようになった色で書いた線は、前の版の端末でもその色で見え（前の版のツールバーでは、その色を選べないだけです）、メモ欄の紙は、前の版の端末では罫線のままです。 | Strokes written in the colors that became available in version 1.4.2 also appear in those colors on a device with an earlier version (you just cannot choose those colors in that version's toolbar), and the notes paper stays lined there. | バージョン 1.4.2 で使えるようになった色で書いた線は、それより前のバージョンの端末でもその色で出ます（そのバージョンのツールバーではその色を選べないだけです）。また、そこではメモの紙は罫線のままです。 | ○ | ○ | §5（色の線は前の版でもその色。前の版のツールバーでは選べない） |

### 機械で照らしたこと

この節の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト）。

- 10 の訳の 3 つの点は、どれも `• ` で始まる 1〜3 行目で、`back/store-1_4_2.md` の訳の列は今のファイルの字と 30 行とも同じです。英語の 41 行の訳と逆翻訳は `back/store-1_4_2-en.md` の字のままです。
- アプリの語: 11 の組の新機能の文に、各言語のアプリの訳（e3cec22。pt-PT はアプリの pt-BR、es-MX・es-ES はアプリの es）の `settings.title`・`settings.memoPaper.title`・`ruled`・`dots`・`plain`・`paper.memo`・`paper.freeMemo` の字がそのまま入っています（11 × 7、欠け 0）。ペン（`toolbar.tool.pen`）は 11 の組とも、文の中の小文字の形で入っています。審査メモと SUPPORT.en の Other Color…・Reset Colors・Notes Paper・Lined・Dot Grid・Blank・Notes・Free Notes・Settings は en の訳と同じ字、Brown は審査メモだけ、This Page as PDF は SUPPORT.en だけにあります。
- 色の名前: 新しい SUPPORT.en の文（2 つの FAQ と版の 1 文）に、en の色の名前（`toolbar.color.*`）は 1 つもありません（契約 §8.5）。

### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 162 | 477 |
| `source-ja/whatsnew.txt` | 207 | 600 |
| `en-US/whatsnew.txt` | 505 | 536 |
| `zh-Hans/whatsnew.txt` | 189 | 538 |
| `zh-Hant/whatsnew.txt` | 189 | 538 |
| `ko/whatsnew.txt` | 270 | 635 |
| `fr-FR/whatsnew.txt` | 694 | 752 |
| `de-DE/whatsnew.txt` | 639 | 678 |
| `it/whatsnew.txt` | 635 | 674 |
| `pt-BR/whatsnew.txt` | 600 | 644 |
| `pt-PT/whatsnew.txt` | 595 | 641 |
| `es-MX/whatsnew.txt` | 603 | 643 |
| `es-ES/whatsnew.txt` | 607 | 648 |
| `review-note.txt`（上限 4,000 バイト） | 3352 字 | 3669 |

### lint

この節の字を入れた後の枝 `r142-w-d2a` の木で、`tools/l10n/lint.py`（L-1〜L-14。L-9 は店の文の字数と URL）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（この節の文はアプリの文字列ではないので、`Localizable.xcstrings` と L-12 の数は変わらない）。凍結の表は `shasum -a 256 -c` で全部 OK です。この節の作業で替えたのは、`docs/i18n/REVIEW.md`（この節）・`docs/i18n/back/store-1_4_2.md`（新しい）・`docs/i18n/back/store-1_4_2-en.md`（頭の時刻と 18 の指し先、照らし合わせの節の時刻）・`docs/store/README.md`（「まだ」の 2 か所）だけです。

### 18.x 「指でも書く」の en を短くする（縦 1024 pt の iPad、2026-11-26）

17 の「△ と気づきの扱い」の 9 と、17.x の 2 つ目の点の続きです。リードが run 45709406386 で縦 1024 pt の iPad（12.9 インチの iPad Pro・13 インチの iPad Air）の週のページを 10 の言語で撮って測ると、en の Draw with Finger だけ、最後の r が右の端のぼかしに 4.5 pt 入っていました（左 94 %・右 64 % の濃さ。字は切れていない）。ほかの 9 言語は、ぼかしの手前で終わっています（[GLOSSARY.md](GLOSSARY.md) §4 の「その 2」）。リードの決めで、en を **Use Finger**（この Mac の AppKit の 13 pt で 65.2 pt。上限の fr « Écrire au doigt » は 87.8 pt）に短くしました。es Usar el dedo・pt-BR Usar o dedo と同じ「指を使う」の形です。it Scrivi con il dito（ぼかしの 1.5 pt 手前）と、ほかの 8 言語は替えていません。

- **替えた字**: アプリの `toolbar.fingerToggle`・`settings.input.allowFinger`（en）と `onboarding.pen.text` の引用（en。`Localizable.xcstrings` は `build.py` で作り直した）、`docs/SUPPORT.en.md` の 2 か所、審査メモ `docs/store/review-note.txt` の To test の 1 か所。下の 6 行です。
- **逆翻訳**: 英語を書いた後に、この 6 行の英語の字だけを読んで訳し戻しました（2026-11-26 07:45 JST）。ただ、**書いたのも訳し戻したのも同じ Claude で、日本語の元（指でも書く）は前から知っていた**ので、元を見ない逆翻訳としては弱い物です。
- **判定**: 同じ Claude が、2 つの見方で照らしました。意味（日本語の元と同じか）と、語と事実（アプリの en の字と同じか、言っていることがアプリと合うか）です。**この 6 行の、別の Claude による独立した判定は、次のリードの段が行います。**
- **母語の人の確認ではありません。**

| # | 所 | 元の日本語 | 前の英語 | 新しい英語 | 逆翻訳（書いた後に、英語だけから） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `toolbar.fingerToggle`（en） | 指でも書く | Draw with Finger | Use Finger | 指を使う | △ | ○ | 意味: 「書く」と「でも」が字から消え、オフの字は「指を使わない」と読める（実際は、指でスクロールとタップをする）。読み上げのヒント（When this is on, you can also draw lines with your finger…）と初回案内の文がつなぐ。17 の △ 4 の es・pt-BR と同じ形で、幅のために受け入れる。語と事実: en.json の 2 つのキーと同じ字（機械で照らした）。13 pt で 65.2 pt、新しい F-13 の上限 99.5 pt の中 |
| 2 | `settings.input.allowFinger`（en） | 指でも書く | Draw with Finger | Use Finger | 指を使う（設定の「入力」の節） | △ | ○ | 意味: 1 と同じ。すぐ下の脚注（When this is on, you can also draw lines with your finger. When it is off, your finger scrolls and taps.）が意味を言う（17 の △ 5 と同じ）。語と事実: ツールバーと同じ字（comment の決まり）。節の名前は Input |
| 3 | `onboarding.pen.text`（en）の 2 段落目の 1 文目 | 指でも書きたいときは、ツールバーの「指でも書く」をオンにしてください。 | To also write with your finger, turn on “Draw with Finger” in the toolbar. | To also write with your finger, turn on “Use Finger” in the toolbar. | 指でも書くには、ツールバーの「指を使う」をオンにしてください。 | ○ | ○ | 文の前半が「書く」「でも」を言うので、元と同じ意味。引用はツールバーの字で、“ ” は §1 の en の引用符。文のほかの字は替えていない |
| 4 | `SUPPORT.en.md` の iPhone の答え | 手書きは指で書きます（ツールバーの「指でも書く」）。 | On iPhone, you write with your finger (“Draw with Finger” in the toolbar). | On iPhone, you write with your finger (“Use Finger” in the toolbar). | iPhone では、指で書きます（ツールバーの「指を使う」）。 | ○ | ○ | 名前だけ替えた。中身は前と同じ |
| 5 | `SUPPORT.en.md` の拡大の答え | （「指でも書く」がオンのときは 2 本の指で） | (with two fingers when “Draw with Finger” is on) | (with two fingers when “Use Finger” is on) | （「指を使う」がオンのときは 2 本の指で） | ○ | ○ | 名前だけ替えた。オンのときは 1 本の指が線になるので、スクロールは 2 本の指、は前と同じ |
| 6 | `review-note.txt` の To test | （日本語の要約に無い段。1.4.1 からの英語の文） | …or with a finger after turning on Draw with Finger (in the toolbar or in Settings > Input). | …or with a finger after turning on "Use Finger" (in the toolbar or in Settings > Input). | …または（ツールバーか 設定 › 入力 で）「指を使う」をオンにした後は指で、書けます。 | ○ | ○ | 名前を替え、ASCII の " で囲んだ（短い名前が文の動詞 turning on Use… と続いて読み違えられないように。1.4.2 の段の "Other Color…" と同じ引用符）。Settings > Input は `settings.input.header` の en の字 |

- **結果**: 6 行で、意味は ○ 4・△ 2、語と事実は ○ 6、× は 0 です。△ の 2 行（1・2）は、17 の △ 4・△ 5 と同じ扱いで替えていません。
- **替えていない物**: 過去の記録（`docs/store/PROPOSALS_1_4.md`、`docs/i18n/back/store-1_4.md`・`store-1_4_1-en.md`・`store-en-US.md`、`docs/M7B_CONTRACT.md`・`docs/M7D_CONTRACT.md`、この REVIEW の前の節）は、そのときの字の Draw with Finger のままです。`docs/i18n/back/en.json` も前の字とその逆翻訳のままです（17 の 10 と同じ扱い）。新機能の文には名前の替わりを書いていません（de・es・pt-BR と同じ。18 の △ と気づきの 5）。
- **審査メモ**: 契約 §8.4 は、1.4.2 の段と要約のほかは「1 バイトも替えない」としています。To test の名前は、アプリの字が替わったので 1 か所だけ替えました（リードが契約 §14 の注に書く）。3,669 → **3,665 バイト**（`wc -c`。最後の改行を除くと 3,664 バイト・3,348 字）で、4,000 バイトの中です。`docs/store/README.md` の審査メモの段と、英語の画面の名前の表も直しました。
- **Web**: `r142-legal`（契約 §8.5。まだ作っていない）には、この SUPPORT.en の字を入れます。
- **lint**: この木で `lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です。L-12 の目安の警告は 59 → 58 件です（en の Use Finger は 10 字・6.0 em で `maxEm` 9.0 の中。it Scrivi con il dito は前から警告）。

## 19. 1.4.3 のアプリの文（案内の札の月と年の 4 キー・設定の脚注・comment 2 つ、2026-11-29）

元は契約の第 3 版 §13.1（0g-33〜0g-35。[R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md)）の、月と年の両方がある形です。年を 1.4.3 に残すことは、リードの決め 0g-3（2026-11-29 に 12/5 から前倒しした）で決まったので、「年は次の版で」の落とし所の文は書いていません。店と Web の文（20）は先に済んでいて、アプリの文は GLOSSARY §7 の同じ語を使います。替わった文は 3 つの所にあります。

1. **案内の札の月と年の 4 キー**（契約 §13.1・§7.3）: `tools/l10n/source/app-U.json` の `span.guide.month.oneFinger`・`span.guide.month.twoFingers`・`span.guide.year.oneFinger`・`span.guide.year.twoFingers`。日本語と jaSha1 は D1b（月）・D1y（年）で S が入れた字のままです。そのとき入れた 9 言語の仮の訳を、D2 で X が GLOSSARY §7 と週・日の札（N-4〜N-7）に照らして決めました。
2. **設定の脚注 `settings.page.span.footer`**（契約 §13.1、0g-34）: 日本語を契約の新しい字に替えました（1 つ目の文が 4 種のページを言い、括弧で、月はメモ欄でまたげると言う。2 つ目の文「月と年は、次の版から順に対応します。」は除いた）。jaSha1 は 9e479b575c → 9df942725d で、9 言語を訳し直しました。この鍵は J-1（`ja-baseline.tsv`）に無いので、`was` は空のままです。本人の承認は確認ページ（D3）でいただきます。
3. **comment だけ**（契約 §13.1 の「comment だけ替える」。日本語・jaSha1・訳は替えていない）: `settings.page.span` と `header.zoomReset.spoken` の 2 つです。判定の後に、この節の直しで `settings.page.span` の comment をもう一度直し、`settings.page.header` の comment も直しました（下の J19-N4・L1）。

- **訳**: X が書きました（枝 `r143-w-d2a` の ab93820。r143 の 8df825b から）。月の 2 キーは、9 言語とも 3 つ目の文を §7 の 8 行目の字にしました（en の at the bottom、zh の 月与月之间・月與月之間 など）。zh の 2 つ目の文は 相邻的一个月・相鄰的一個月（§7 の 3 行目）に、it のアポストロフィは ’ にしました。年の 2 キーで替えたのは ko だけです（연도 → 해。§7 の 2・4 行目）。ほかの 8 言語は、仮の訳が §7 の字のままでした。脚注の 9 言語は、1 つ目の文が 1.3 の訳に月と年のページと §7 の 9 行目の括弧を足した形（`docs/store/PROPOSALS_1_4_3.md` §3 と同じ字）で、後ろの 2 つの文は 1.3 の訳のままです。`Localizable.xcstrings` は `build.py` で作り直しました。その直後に、S が R0f を入れました（0c98b54。`Tests/TegakiCalendarTests/SettingsPageSectionTests.swift:19` の定数 `n3` を新しい日本語にし、`tools/span/TESTS_1_3.sha256` の行も作り直した。契約 §8.5）。
- **元を見ない逆翻訳**: R が、訳の字だけを読んで訳し戻しました（b2c72c9、[docs/i18n/back/app-1_4_3.md](back/app-1_4_3.md)）。5 キー × 9 言語の 45 行です。R は、日本語の元・comment・契約・GLOSSARY を読んでいません。ただし、R に渡された仕事の文に、この版の働き（月はカレンダーの下のメモ欄でまたげる、年は 12 月から 1 月へ、「指でも書く」がオンなら 2 本指）と、日本語の字「指でも書く」「メモ欄」がありました。commit の件名には「設定 › ページ」がありました。だから 45 行とも、元を見ない逆翻訳として少し弱い物です（R がそのファイルの頭に書いた。扱いは下の J19-N5）。`docs/i18n/back/<言語>.json` は替えていません（17 の 10 と同じ扱い）。
- **判定**: 訳を書いた X とも R とも別の Claude 2 人（判定 1・判定 2）が、45 行を 1 行ずつ、日本語の元（source の ja と comment）・GLOSSARY（§2・§6・§7）・週と日の札と 1.3 の脚注の今の訳・店の文（20）と照らしました。判定 1 は契約（§4.2・§5.1・§7.3）と `SpanGuide.text` も、判定 2 は `docs/store/PROPOSALS_1_4_3.md` §3 と 1.3 の脚注の字（機械で）も見ました。2 人の表と指摘は、ワークフローがこの節の直しの役に別々に渡しました。指摘の id は、判定 1 が J19-N1〜N5、判定 2 が L1〜L4 です。
- **この作業（D2 の直しの役。X の役）**: 2 人の判定の全部（行ごとの ○ と理由、指摘の重さ・所・中身・直し方）を受け取り、指摘を 1 つずつ、訳・GLOSSARY・アプリのほかのキー・テストとコードで確かめて扱いを決め、この節を書きました。**x と should の指摘は 2 人とも 0 です。** nit のうち、画面の字が替わらず小さく直せる物（J19-N4・L1 の comment、L4 の glossary）は直し、残りは理由を書いて直していません（20 と同じ分け方）。この作業の Claude は日本語の元を読んでいます。下の全部の表の注の列は、2 人の判定の理由をこの作業が短くまとめた物です。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 1 | 判定 2 | 最後 | 直した後 |
| --- | --- | --- | --- | --- | --- |
| 月の札 `span.guide.month.oneFinger`・`twoFingers`（9 言語） | 18 | ○ 18 | ○ 18 | ○ 18 | 訳は替えない |
| 年の札 `span.guide.year.oneFinger`・`twoFingers`（9 言語） | 18 | ○ 18 | ○ 18 | ○ 18 | 訳は替えない |
| 設定の脚注 `settings.page.span.footer`（9 言語） | 9 | ○ 9 | ○ 9 | ○ 9 | 訳は替えない |
| **計** | **45** | **○ 45・△ 0・× 0** | **○ 45・△ 0・× 0** | **○ 45・△ 0・× 0** | **判定の後に替えた訳は 0** |
| 指摘 | — | x 0・should 0・nit 5（J19-N1〜N5） | x 0・should 0・nit 4（L1〜L4） | 重なりを除いて 7 つ。直した 2 つ（J19-N4・L1、L4）、記録だけ 5 つ | 替えたのは comment 2 つと glossary 2 つ（画面の字は同じ） |

**× は 0 です。** 契約 §13.2 の「`docs/i18n/REVIEW.md` の新しい節 19 を作り、× を 0 に」は済みです。判定の後に替えた訳は無いので、この 45 行のために、もう一度の元を見ない逆翻訳（2 回目）と判定は要りません。脚注の日本語もこの段では替えていないので、R0f の定数（`SettingsPageSectionTests.swift:19`）は今の日本語と 1 字も違いません（機械で照らした）。

### 指摘と扱い

| # | 重さ | 所 | 中身 | この作業が確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| J19-N1 | nit | 年の 2 キーの 3 つ目の文（9 言語） | どの境目かを文の中で言っていない（R の気づき 1）。店の文は「12 月から次の年の 1 月へ」と言うが、札は言わない | 日本語の元の「境目をまたいで、そのまま書けます。」も境目を名指さず、週・日の札と同じ字（GLOSSARY §7 の 5 行目）。9 言語とも、年の札の 3 つ目の文は週の札の 3 つ目の文と 1 字も同じ（機械で照らした）。1 つ目の文が「前後の年が横につながった」と先に言うので、年と年の間の境目と読める。年の表は同じ日付の行が隣の年へ横一直線に続く（契約 §5.1）ので、en の straight across なども事実に合う | **直さない**（日本語の元に忠実で、週・日の札とも店の文とも食い違わない。記録だけ） |
| J19-N2・L3 | nit | pt-BR の月の 2 キーの「Na área de notas na parte de baixo」と、脚注の括弧の「na área de notas na parte de baixo」 | 前置詞 na が 2 回続き、文として少し重い。意味は正しい（ページの下の欄） | GLOSSARY §7 の 7〜9 行目の字で、店の `docs/store/pt-BR/whatsnew.txt` の 1 つ目の点も同じ字（na área de notas na parte de baixo）。§7 の「確かめていないこと」にも na parte de baixo が書いてあった | **直さない**（アプリと店の字がそろうことを先にする。2 人とも同じ既定）。GLOSSARY §7 の「確かめていないこと」に、この nit と、替えるときは 7〜9 行目・アプリの 3 キー・店の pt-BR の 1 文を一緒に替えて R にかけることを足した |
| J19-N3 | nit | 月の 2 キー（とくに de 229〜231・fr 229〜232・it 220〜221・pt-BR 217〜221 字） | 月の札は週の札より 45〜50 字長く（de は週の 183 字 → 月の 229 字）、札は 8 秒で消える。iPhone の縦では 6〜7 行になりうる。画面ではまだ測っていない（X の未決 5）。このキーには幅の決まり（`maxEm`）が無い | `SpanGuideView` は `.font(.footnote)`・`.fixedSize(horizontal: false, vertical: true)`・`.frame(maxWidth: 520)`（`Sources/TegakiCalendar/Views/SpanGuideView.swift:186-193`）なので、字は切れず、行が増える。`SpanMonthYearShotsUITests.testMonthGuides` が、6.9 インチの iPhone の縦で、ja・de・fr・倍の長さの疑似の言語の月の札（1 本指）を撮る（`-month-guide-<ja\|de\|fr\|pseudo>`）。字数は機械で数えた | **字は替えない**。リードが、この枝を取り込んだ後の run の写真（`-month-guide-de`・`-fr`・`-pseudo`）で、札が題名や見出しを隠さないかを見る。はみ出したときだけ、3 つ目の文を GLOSSARY §7 の 8 行目と一緒に短くし、R にかける。GLOSSARY §7 の「確かめていないこと」に 1 点足した |
| J19-N4・L1 | nit | `settings.page.span` の comment（`app-U.json:1828`）と `settings.page.header` の comment（:1817） | 契約 §13.1 の字を字どおり置き換えたので、`settings.page.span` の comment が「オンにすると、週と日のページが…横につながる」の後に「4 種のページが横につながる（1.4.3）」と続き、1 つの注の中で食い違っていた。`settings.page.header` の comment も「週と日のページを…つなげるスイッチ」のまま（X の未決 3）。画面の字は替わらないが、後で訳す人を迷わせる | 契約 §7.1 は「comment だけ『月と年も』に直す」と言い、§13.1 の置き換えの字は「4 種のページが 1.4.3 からつながる」ことを言う。2 つを両方満たす字にできる。comment は `Localizable.xcstrings` の comment にも出る（`tools/l10n/build.py:570-571`）が、日本語・jaSha1・訳は替わらない | **直した**（下の「判定の後に替えた字」と「参考」）。訳し直しは要らない（スイッチの名前「前後のページを横につなげる」と見出し「ページ」は、どちらもページの種類を言わない。X の ab93820 の判断と同じ） |
| J19-N5 | nit | `docs/i18n/back/app-1_4_3.md` の頭 | R は仕事の文から 5 キーの意味と「指でも書く」「メモ欄」を先に知っていた。逆翻訳から意味の誤りを見つける力が少し弱い | 2 人とも、訳の字そのものを 1 語ずつ日本語の元と照らして決めた。R の逆翻訳は訳の字どおりの語（メモの区域・メモ領域・移り目・押す・すでに）で、訳の字に無い意味を足した行は無い（判定 1）。この作業も、45 行の訳の字が今の `translations` と 1 字も違わない（R が読んだ字と同じ）ことを機械で照らした | **やり直さない**とこの作業は考える（2 人とも同じ考え）。字を替えたときは、新しい字を、日本語を見ない別の R に渡す。最後はリードが決める |
| L2 | nit | `Tests/TegakiCalendarTests/SpanGuideMonthYearTests.swift` の注（:7、:51、:162） | 注が 9 言語の訳を今も「provisional」（仮の訳。D2 まで）と書く。D2 で GLOSSARY §7 の字に決まったので、実際と合わない | 凍結の表のどれにも無いファイル（`tools/span/*.sha256`・`tools/compat10/DATA_1_1.sha256` を grep して 0 件）。作ったのは S（38dbb74・f8cf0ce）。テストの中身（訳がキーでも日本語でもない）は、D2 の後もそのまま正しい | **この作業では直さない**（1 つのファイルの持ち主は 1 つの役。契約 §2。X の役はテストのファイルを触らない）。直すなら、S の小さな commit で注だけを「the nine languages' texts are GLOSSARY §7's (1.4.3 D2)」の形に。リードが決める |
| L4 | nit | `app-U.json` の `span.guide.month.oneFinger`・`twoFingers` の `glossary` | 月の札は「メモ欄」の語（GLOSSARY §6・§7）を使うのに glossary が空。同じ語を使う `settings.page.span.footer` と `toast.growthCap` の glossary には「メモ欄」がある | `glossary` は `build.py` が形（文字列の並び）だけを確かめる、訳す人に向けた欄で、`Localizable.xcstrings` には出ない（`build.py:126-131`・:570-571） | **直した**: 2 キーの glossary に「メモ欄」を足した。`build.py` で作り直しても、この 2 キーの `Localizable.xcstrings` の行は替わらない（`build.py --check` も終了 0） |

### 判定の後に替えた字

- **訳（`tools/l10n/translations/<言語>.json`）は 1 つも替えていません。** 日本語と jaSha1 も ab93820 のままです。だから、この 45 行のために、もう一度の元を見ない逆翻訳（2 回目）と判定は要りません。`docs/i18n/back/app-1_4_3.md` も替えていません。
- `tools/l10n/source/app-U.json`: `settings.page.span` と `settings.page.header` の comment（J19-N4・L1。字は下の「参考」）、`span.guide.month.oneFinger`・`twoFingers` の glossary に「メモ欄」（L4）。
- `Sources/TegakiCalendar/Resources/Localizable.xcstrings`: `build.py` で作り直しました。替わったのは、上の 2 つの comment の 2 行だけです。
- `docs/i18n/GLOSSARY.md` §7 の「確かめていないこと」: pt-BR の na の重なり（J19-N2・L3）の 1 句、月の札の長さ（J19-N3）の 1 点、19 が済んだこと（どれも訳の字ではない）。

### 元を見ない逆翻訳がまだの物

- 無し（この節の 45 行）。
- リードが J19-N2（pt-BR の na）か J19-N3（月の札の 3 つ目の文を短くする）で字を替えると決めたときは、新しい字を、日本語を見ない R に渡して訳し戻し、判定にかけます。この作業の Claude は日本語の元を読んだので、自分で訳し戻しても元を見ない逆翻訳になりません。

### 全部の表（5 キー、45 行）

行の順は `docs/i18n/back/app-1_4_3.md` と同じです（キーごと、言語は zh-Hans・zh-Hant・ko・en・fr・de・es・it・pt-BR）。訳と逆翻訳の字は、そのファイルから機械で写しました（訳の字は今の `tools/l10n/translations/<言語>.json` と 1 字も違わない）。逆翻訳の（ ）は R の注です。注の列の「1:」「2:」は、判定 1・判定 2 の理由をこの作業が短くまとめた物です（「1・2:」は 2 人とも同じ理由）。

| キー | 元の日本語 | 言語 | 訳 | 逆翻訳（元を見ない） | 判定 1 | 判定 2 | 最後 | 注（2 人の判定の理由） |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | zh-Hans | 前一个月和后一个月已横向相连。用手指横向滑动，就会出现相邻的一个月。在下方的备忘栏中，可以跨过月与月之间的交界处直接书写。 | 前の一か月と後の一か月は、すでに横向きにつながっています。指で横向きに滑らせると、隣り合う一か月が現れます。下の備忘欄の中では、月と月の間の境目を越えて、そのまま書くことができます。（已 は「すでに」。备忘栏 は字どおりには「備忘の欄」） | ○ | ○ | ○ | 1: 3 つの文とも ja どおり。用手指 は指 1 本で「指でも書く」オフに合う。备忘栏（§6）と 跨过（週の札）はアプリの語。月与月之间 で、またげる所を月の境目のメモ欄に限る（契約 §4.2・§7.3）。2: 1・2 つ目の文は週の札の 周 を 一个月 に替えた形、3 つ目の文は §7 の 8 行目と同じ字。备忘栏 は toast と店の文の語 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | zh-Hant | 前一個月和後一個月已橫向相連。用手指橫向滑動，就會出現相鄰的一個月。在下方的備忘欄中，可以跨越月與月之間的交界處直接書寫。 | 前の一か月と後の一か月は、すでに横向きにつながっています。指で横向きに滑らせると、隣り合う一か月が現れます。下の備忘欄の中では、月と月の間の境目を跨いで、そのまま書くことができます。（簡体字の 跨过 が、ここでは 跨越＝「跨ぐ・越える」） | ○ | ○ | ○ | 1: zh-Hans と同じ。備忘欄・跨越・用手指 は GLOSSARY §7 の 1・3・8 行目の字。2: 週の札の 週 を 一個月 に替えた形。3 つ目の文は §7 の 8 行目で、店の文と同じ |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | ko | 앞뒤 달이 가로로 이어졌어요. 손가락으로 가로로 밀면 이웃한 달이 나와요. 아래쪽 메모 칸에서는 달과 달 사이의 경계를 넘어 그대로 쓸 수 있어요. | 前後の月が横につながりました。指で横に押すと、隣の月が出てきます。下の方のメモ欄では、月と月の間の境界を越えて、そのまま書けます。（밀면 は字どおりには「押すと・押しやると」） | ○ | ○ | ○ | 1: 밀면 は週の札と店の文と同じ語。「아래쪽 메모 칸에서는 달과 달 사이의 경계」で場所を限る。메모 칸 は toast.growthCap の語。2: 週の札の 주 を 달 に替えた形。3 つ目の文は §7 の 8 行目 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | en | The previous and next months are now joined sideways. Slide your finger sideways to see the neighboring month. In the notes area at the bottom, you can write straight across the boundary between months. | 前の月と次の月が、今は横向きにつながっています。隣の月を見るには、指を横向きに滑らせてください。下（一番下）のメモの区域では、月と月の間の境界をまっすぐ越えて書けます。（now は「前と違って今は」。notes area は小文字で、画面の名前ではなく一般の語に読める。straight across は「途切れずにまっすぐ横切って」） | ○ | ○ | ○ | 1: §7 の 1・3・8 行目と同じ字。at the bottom は below の読み違いを避ける §7 の決め。notes area は toast.growthCap の語。メモ欄の外へ広げていない。2: 週の札の week を month に替えた形。at the bottom・boundary between months は SUPPORT.en と店の文と同じ字 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | fr | Les mois précédent et suivant sont désormais reliés côte à côte. Faites glisser le doigt sur le côté pour voir le mois voisin. Dans la zone de notes du bas, vous pouvez écrire directement à cheval sur la jonction entre deux mois. | 前の月と次の月は、これからは横に並べてつながれています。隣の月を見るには、指を横へ滑らせてください。下のメモの区域では、二つの月の継ぎ目にまたがって、直接書くことができます。（désormais は「今後は・これからは」。à cheval sur は「〜にまたがって」） | ○ | ○ | ○ | 1: §7 と同じ字。「Les mois précédent et suivant」の単数の一致は正しい。zone de notes du bas・jonction entre deux mois。2: 性と数（précédent/suivant・reliés・voisin）が合う。zone de notes du bas は toast と店の文の語、jonction entre deux mois は §7 の 6 行目 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | de | Vorheriger und nächster Monat sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um den Monat daneben zu sehen. Im Notizbereich unten können Sie direkt über den Übergang zwischen zwei Monaten hinweg schreiben. | 前の月と次の月は、今は横でつながっています。その隣の月を見るには、指で横へなでてください。下のメモ領域では、二つの月の間の移り目を越えて、直接書くことができます。（seitlich は「横で・側面で」。Übergang は「移り目・継ぎ目・移行」） | ○ | ○ | ○ | 1: §7 と同じ字（Notizbereich unten・Übergang zwischen zwei Monaten）。Sie の形。2: Vorheriger/nächster Monat。den Monat daneben は §7 の 3 行目の対格。Notizbereich unten は toast と店の文の語 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | es | Los meses anterior y siguiente ya están unidos en horizontal. Deslice el dedo en horizontal para ver el mes contiguo. En la zona de notas de abajo, puede escribir directamente cruzando la unión entre dos meses. | 前の月と次の月は、もう水平につながっています。隣接する月を見るには、指を水平に滑らせてください。下のメモの区域では、二つの月の間のつなぎ目を横切って、直接書くことができます。（ya は「もう・すでに」。en horizontal は「水平に・横に」。unión は「つなぎ目・結合」） | ○ | ○ | ○ | 1: §7 と同じ字（zona de notas de abajo・unión entre dos meses）。usted の形。2: 男性の複数・mes contiguo。§7 の字で、店の文と同じ |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | it | I mesi precedente e successivo ora sono uniti in orizzontale. Faccia scorrere il dito in orizzontale per vedere il mese accanto. Nell’area delle note in basso può scrivere direttamente a cavallo del confine tra due mesi. | 前の月と次の月は、今は水平につながっています。隣の月を見るには、指を水平に滑らせてください。下のメモの区域では、二つの月の間の境界にまたがって、直接書けます。（Faccia・può は Lei の形。a cavallo del は「〜にまたがって」） | ○ | ○ | ○ | 1: §7 と同じ字。Lei の形、アポストロフィは ’。2: I mesi … uniti・mese accanto。area delle note in basso は toast の語 |
| `span.guide.month.oneFinger` | 前後の月が横につながりました。指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | pt-BR | Os meses anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o mês ao lado. Na área de notas na parte de baixo, você pode escrever direto atravessando a emenda entre dois meses. | 前の月と次の月は、今は水平につながっています。隣の月を見るには、指を水平に滑らせてください。下の部分のメモの区域では、二つの月の間の継ぎ目を横切って、そのまま書けます。（emenda は「継ぎ目・つなぎ合わせた所」。direto は話し言葉の「直接・そのまま」） | ○ | ○ | ○ | 1: §7 と同じ字。意味は正しい。「na … na」の重なりは nit（J19-N2）。2: §7 の 1・3・8 行目と同じ字。área de notas は toast の語（na の重なりは nit L3） |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | zh-Hans | 前一个月和后一个月已横向相连。用双指横向滑动，就会出现相邻的一个月。在下方的备忘栏中，可以跨过月与月之间的交界处直接书写。 | 前の一か月と後の一か月は、すでに横向きにつながっています。二本指で横向きに滑らせると、隣り合う一か月が現れます。下の備忘欄の中では、月と月の間の境目を越えて、そのまま書くことができます。 | ○ | ○ | ○ | 1: 一本指のキーとの差は指の所（用双指）だけで、「指でも書く」オンに合う（`SpanGuide.text` の allowFinger=true）。2: 差は 手→双 だけで、週の札と同じ差 |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | zh-Hant | 前一個月和後一個月已橫向相連。用兩指橫向滑動，就會出現相鄰的一個月。在下方的備忘欄中，可以跨越月與月之間的交界處直接書寫。 | 前の一か月と後の一か月は、すでに横向きにつながっています。二本指で横向きに滑らせると、隣り合う一か月が現れます。下の備忘欄の中では、月と月の間の境目を跨いで、そのまま書くことができます。（二本指は 兩指。簡体字は 双指） | ○ | ○ | ○ | 1: 用兩指（§2 の 兩指 と同じ）。ほかは一本指のキーと同じ字。2: 差は 手→兩 だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | ko | 앞뒤 달이 가로로 이어졌어요. 두 손가락으로 가로로 밀면 이웃한 달이 나와요. 아래쪽 메모 칸에서는 달과 달 사이의 경계를 넘어 그대로 쓸 수 있어요. | 前後の月が横につながりました。二本の指で横に押すと、隣の月が出てきます。下の方のメモ欄では、月と月の間の境界を越えて、そのまま書けます。 | ○ | ○ | ○ | 1: 두 손가락으로。ほかは同じ字。2: 差は 두 だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | en | The previous and next months are now joined sideways. Slide two fingers sideways to see the neighboring month. In the notes area at the bottom, you can write straight across the boundary between months. | 前の月と次の月が、今は横向きにつながっています。隣の月を見るには、二本の指を横向きに滑らせてください。下（一番下）のメモの区域では、月と月の間の境界をまっすぐ越えて書けます。 | ○ | ○ | ○ | 1・2: 差は Slide two fingers だけで、週の札と同じ字 |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | fr | Les mois précédent et suivant sont désormais reliés côte à côte. Faites glisser deux doigts sur le côté pour voir le mois voisin. Dans la zone de notes du bas, vous pouvez écrire directement à cheval sur la jonction entre deux mois. | 前の月と次の月は、これからは横に並べてつながれています。隣の月を見るには、二本の指を横へ滑らせてください。下のメモの区域では、二つの月の継ぎ目にまたがって、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は Faites glisser deux doigts だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | de | Vorheriger und nächster Monat sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um den Monat daneben zu sehen. Im Notizbereich unten können Sie direkt über den Übergang zwischen zwei Monaten hinweg schreiben. | 前の月と次の月は、今は横でつながっています。その隣の月を見るには、二本の指で横へなでてください。下のメモ領域では、二つの月の間の移り目を越えて、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は Streichen Sie mit zwei Fingern だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | es | Los meses anterior y siguiente ya están unidos en horizontal. Deslice dos dedos en horizontal para ver el mes contiguo. En la zona de notas de abajo, puede escribir directamente cruzando la unión entre dos meses. | 前の月と次の月は、もう水平につながっています。隣接する月を見るには、二本の指を水平に滑らせてください。下のメモの区域では、二つの月の間のつなぎ目を横切って、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は Deslice dos dedos だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | it | I mesi precedente e successivo ora sono uniti in orizzontale. Faccia scorrere due dita in orizzontale per vedere il mese accanto. Nell’area delle note in basso può scrivere direttamente a cavallo del confine tra due mesi. | 前の月と次の月は、今は水平につながっています。隣の月を見るには、二本の指を水平に滑らせてください。下のメモの区域では、二つの月の間の境界にまたがって、直接書けます。 | ○ | ○ | ○ | 1・2: 差は Faccia scorrere due dita だけで、週の札と同じ |
| `span.guide.month.twoFingers` | 前後の月が横につながりました。2 本指で横にすべらせると、となりの月が出てきます。下のメモ欄は、月の境目をまたいで、そのまま書けます。 | pt-BR | Os meses anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o mês ao lado. Na área de notas na parte de baixo, você pode escrever direto atravessando a emenda entre dois meses. | 前の月と次の月は、今は水平につながっています。隣の月を見るには、二本の指を水平に滑らせてください。下の部分のメモの区域では、二つの月の間の継ぎ目を横切って、そのまま書けます。 | ○ | ○ | ○ | 1・2: 差は Deslize dois dedos だけで、週の札と同じ。na … na は nit（J19-N2・L3） |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans | 前一年和后一年已横向相连。用手指横向滑动，就会出现相邻的一年。可以跨过交界处直接书写。 | 前の一年と後の一年は、すでに横向きにつながっています。指で横向きに滑らせると、隣り合う一年が現れます。境目を越えて、そのまま書くことができます。（どの境目かは文の中に無い） | ○ | ○ | ○ | 1: §7 の 2・4・5 行目の字。3 つ目の文は週・日の札と同じ字。年は行がそろうので「直接书写」は事実に合う（契約 §5.1）。境目を名指さないのは ja と同じで nit（J19-N1）。2: 週の札の 周 を 年 に替えた形。店の文の 相邻的一年 と同じ |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | zh-Hant | 前一年和後一年已橫向相連。用手指橫向滑動，就會出現相鄰的一年。可以跨越交界處直接書寫。 | 前の一年と後の一年は、すでに横向きにつながっています。指で横向きに滑らせると、隣り合う一年が現れます。境目を跨いで、そのまま書くことができます。（どの境目かは文の中に無い） | ○ | ○ | ○ | 1: zh-Hans と同じ（跨越交界處）。2: 週の札の 週 を 年 に替えた形。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | ko | 앞뒤 해가 가로로 이어졌어요. 손가락으로 가로로 밀면 이웃한 해가 나와요. 경계를 넘어 그대로 쓸 수 있어요. | 前後の年が横につながりました。指で横に押すと、隣の年が出てきます。境界を越えて、そのまま書けます。（どの境界かは文の中に無い） | ○ | ○ | ○ | 1: 앞뒤 해・이웃한 해 は §7 の決め（ko の「年」）。指 1 本。2: 해 は §7 の決めどおり（店の文も 이웃한 달(또는 해)）。仮の訳の 연도 から X が直した。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | en | The previous and next years are now joined sideways. Slide your finger sideways to see the neighboring year. You can write straight across the boundary. | 前の年と次の年が、今は横向きにつながっています。隣の年を見るには、指を横向きに滑らせてください。境界をまっすぐ越えて書けます。（the boundary は、どの境界かを文の中で言っていない） | ○ | ○ | ○ | 1: 週の札と同じ形。straight across は、12 月から 1 月へ同じ行が横一直線に続く作りと合う。2: 週の札の week を year に替えた形。3 つ目の文は週・日の札と同じ字で、元に忠実 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | fr | Les années précédente et suivante sont désormais reliées côte à côte. Faites glisser le doigt sur le côté pour voir l’année voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前の年と次の年は、これからは横に並べてつながれています。隣の年を見るには、指を横へ滑らせてください。継ぎ目にまたがって、直接書くことができます。（la jonction は、どの継ぎ目かを文の中で言っていない） | ○ | ○ | ○ | 1: 「Les années précédente et suivante … reliées」の性と数は正しい。l’année voisine。2: 女性形が合う。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | de | Vorheriges und nächstes Jahr sind jetzt seitlich verbunden. Streichen Sie mit dem Finger seitwärts, um das Jahr daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の年と次の年は、今は横でつながっています。その隣の年を見るには、指で横へなでてください。移り目を越えて、直接書くことができます。（「移り目を越えて」を文の頭に出した語順。どの移り目かは文の中に無い） | ○ | ○ | ○ | 1: Vorheriges und nächstes Jahr・das Jahr daneben。3 つ目の文は週の札と同じ字。2: 中性で合う |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | es | Los años anterior y siguiente ya están unidos en horizontal. Deslice el dedo en horizontal para ver el año contiguo. Puede escribir directamente cruzando la unión. | 前の年と次の年は、もう水平につながっています。隣接する年を見るには、指を水平に滑らせてください。つなぎ目を横切って、直接書くことができます。（どのつなぎ目かは文の中に無い） | ○ | ○ | ○ | 1: §7 と同じ字。男性の複数。2: año contiguo。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | it | Gli anni precedente e successivo ora sono uniti in orizzontale. Faccia scorrere il dito in orizzontale per vedere l’anno accanto. Può scrivere direttamente a cavallo del confine. | 前の年と次の年は、今は水平につながっています。隣の年を見るには、指を水平に滑らせてください。境界にまたがって、直接書けます。（どの境界かは文の中に無い） | ○ | ○ | ○ | 1・2: Gli anni … uniti・l’anno accanto。§7 と同じ字。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.oneFinger` | 前後の年が横につながりました。指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | Os anos anterior e seguinte agora estão unidos na horizontal. Deslize o dedo na horizontal para ver o ano ao lado. Você pode escrever direto atravessando a emenda. | 前の年と次の年は、今は水平につながっています。隣の年を見るには、指を水平に滑らせてください。継ぎ目を横切って、そのまま書けます。（どの継ぎ目かは文の中に無い） | ○ | ○ | ○ | 1: §7 と同じ字。2: Os anos … unidos・o ano ao lado。3 つ目の文は週・日の札と同じ字 |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | zh-Hans | 前一年和后一年已横向相连。用双指横向滑动，就会出现相邻的一年。可以跨过交界处直接书写。 | 前の一年と後の一年は、すでに横向きにつながっています。二本指で横向きに滑らせると、隣り合う一年が現れます。境目を越えて、そのまま書くことができます。 | ○ | ○ | ○ | 1・2: 差は 用双指 だけ。「指でも書く」オンに合う。週の札と同じ差 |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | zh-Hant | 前一年和後一年已橫向相連。用兩指橫向滑動，就會出現相鄰的一年。可以跨越交界處直接書寫。 | 前の一年と後の一年は、すでに横向きにつながっています。二本指で横向きに滑らせると、隣り合う一年が現れます。境目を跨いで、そのまま書くことができます。 | ○ | ○ | ○ | 1・2: 差は 用兩指 だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | ko | 앞뒤 해가 가로로 이어졌어요. 두 손가락으로 가로로 밀면 이웃한 해가 나와요. 경계를 넘어 그대로 쓸 수 있어요. | 前後の年が横につながりました。二本の指で横に押すと、隣の年が出てきます。境界を越えて、そのまま書けます。 | ○ | ○ | ○ | 1・2: 差は 두 손가락으로 だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | en | The previous and next years are now joined sideways. Slide two fingers sideways to see the neighboring year. You can write straight across the boundary. | 前の年と次の年が、今は横向きにつながっています。隣の年を見るには、二本の指を横向きに滑らせてください。境界をまっすぐ越えて書けます。 | ○ | ○ | ○ | 1・2: 差は Slide two fingers だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | fr | Les années précédente et suivante sont désormais reliées côte à côte. Faites glisser deux doigts sur le côté pour voir l’année voisine. Vous pouvez écrire directement à cheval sur la jonction. | 前の年と次の年は、これからは横に並べてつながれています。隣の年を見るには、二本の指を横へ滑らせてください。継ぎ目にまたがって、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は deux doigts だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | de | Vorheriges und nächstes Jahr sind jetzt seitlich verbunden. Streichen Sie mit zwei Fingern seitwärts, um das Jahr daneben zu sehen. Über den Übergang hinweg können Sie direkt schreiben. | 前の年と次の年は、今は横でつながっています。その隣の年を見るには、二本の指で横へなでてください。移り目を越えて、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は mit zwei Fingern だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | es | Los años anterior y siguiente ya están unidos en horizontal. Deslice dos dedos en horizontal para ver el año contiguo. Puede escribir directamente cruzando la unión. | 前の年と次の年は、もう水平につながっています。隣接する年を見るには、二本の指を水平に滑らせてください。つなぎ目を横切って、直接書くことができます。 | ○ | ○ | ○ | 1・2: 差は dos dedos だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | it | Gli anni precedente e successivo ora sono uniti in orizzontale. Faccia scorrere due dita in orizzontale per vedere l’anno accanto. Può scrivere direttamente a cavallo del confine. | 前の年と次の年は、今は水平につながっています。隣の年を見るには、二本の指を水平に滑らせてください。境界にまたがって、直接書けます。 | ○ | ○ | ○ | 1・2: 差は due dita だけで、週の札と同じ |
| `span.guide.year.twoFingers` | 前後の年が横につながりました。2 本指で横にすべらせると、となりの年が出てきます。境目をまたいで、そのまま書けます。 | pt-BR | Os anos anterior e seguinte agora estão unidos na horizontal. Deslize dois dedos na horizontal para ver o ano ao lado. Você pode escrever direto atravessando a emenda. | 前の年と次の年は、今は水平につながっています。隣の年を見るには、二本の指を水平に滑らせてください。継ぎ目を横切って、そのまま書けます。 | ○ | ○ | ○ | 1・2: 差は dois dedos だけで、週の札と同じ |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | zh-Hans | 在周、日、月、年页面上，前后页面会横向相连，可以跨过交界处书写（在月页面上，可在下方的备忘栏中跨过）。关闭后，会和以前一样一次显示一页。在关闭此项的设备上，跨页书写的线条只会显示在其中一页上（并没有被删除）。 | 週・日・月・年のページでは、前後のページが横向きにつながり、境目を越えて書くことができます（月のページでは、下の備忘欄の中で越えることができます）。閉じる（オフにする）と、以前と同じように一度に一ページを表示します。この項目を閉じた端末では、ページを跨いで書いた線は、そのうちの一ページの上にだけ表示されます（削除されたわけではありません）。（关闭 は「閉じる・オフにする」。并没有被删除 は「決して削除されてはいない」の強め） | ○ | ○ | ○ | 1: 1 つ目の文は 4 種を ja の順で並べ、括弧で月をメモ欄に限る（§7 の 9 行目）。2・3 つ目の文は 1.3 の字のままで、オフにすると 1 ページずつ、オフの端末では線が片方のページにだけ出る（消えていない）を正しく言う。「月と年は次の版から」は消えた。2: 1 つ目の文は PROPOSALS §3 と同じ字。後ろの文は 1.3 の字のまま（機械で確かめた）。ページの名前は §2 の語 |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | zh-Hant | 在週、日、月、年頁面上，前後頁面會橫向相連，可以跨越交界處書寫（在月頁面上，可在下方的備忘欄中跨越）。關閉後，會和以前一樣一次顯示一頁。在關閉此項的裝置上，跨頁書寫的線條只會顯示在其中一頁上（並沒有被刪除）。 | 週・日・月・年のページでは、前後のページが横向きにつながり、境目を跨いで書くことができます（月のページでは、下の備忘欄の中で跨ぐことができます）。閉じる（オフにする）と、以前と同じように一度に一ページを表示します。この項目を閉じた端末では、ページを跨いで書いた線は、そのうちの一ページの上にだけ表示されます（削除されたわけではありません）。 | ○ | ○ | ○ | 1・2: zh-Hans と同じ。PROPOSALS §3 と同じ字、括弧は §7 の 9 行目、後ろの文は 1.3 の字のまま。裝置 は §2 の語 |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | ko | 주·일·월·연 페이지에서 앞뒤 페이지가 가로로 이어져서, 경계를 넘어 쓸 수 있어요(월 페이지에서는 아래쪽 메모 칸에서 넘어 쓸 수 있어요). 끄면 지금까지처럼 한 페이지씩 보여요. 이 설정을 끈 기기에서는 페이지를 넘어 쓴 선이 한쪽 페이지에만 보여요(지워지지 않았어요). | 週・日・月・年のページで前後のページが横につながって、境界を越えて書けます（月のページでは、下の方のメモ欄で越えて書けます）。切ると、今までのように一ページずつ見えます。この設定を切った端末では、ページを越えて書いた線が、片方のページにだけ見えます（消されてはいません）。（연 は「年」の漢字語。지워지지 않았어요 は「消されていない・消えていない」） | ○ | ○ | ○ | 1: 주·일·월·연 페이지 は §2 のページの名前。括弧で月は 메모 칸 と言う。2・3 つ目の文は 1.3 のまま。2: 括弧の前に空白を置かない書き方は 1.3 と同じ |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | en | On week, day, month and year pages, the previous and next pages are joined sideways, and you can write across the boundary (on month pages, in the notes area at the bottom). When this is off, pages are shown one at a time, as before. On a device where this is off, strokes written across pages appear on only one of the pages (they are not deleted). | 週、日、月、年のページでは、前と次のページが横向きにつながり、境界を越えて書けます（月のページでは、下（一番下）のメモの区域で）。これがオフのときは、ページは以前のように一度に一つずつ表示されます。これがオフの端末では、ページをまたいで書いた線（ストローク）は、それらのページのうち一つにだけ現れます（削除されてはいません）。（this は設定の名前を言わずに指している） | ○ | ○ | ○ | 1: 4 種と括弧は §7 の 9 行目の字。アプリの en と同じく最後のコンマ（serial comma）なし。When this is off … one at a time と strokes … only one of the pages (they are not deleted) は事実どおり。2: joined sideways はスイッチの名前と同じ動詞。後ろの文は 1.3 の字のまま |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | fr | Sur les pages de la semaine, du jour, du mois et de l’année, les pages précédente et suivante sont reliées côte à côte, et vous pouvez écrire à cheval sur la jonction (sur les pages du mois, dans la zone de notes du bas). Si cette option est désactivée, les pages s’affichent une par une, comme avant. Sur un appareil où elle est désactivée, les traits écrits à cheval sur deux pages n’apparaissent que sur l’une d’elles (ils ne sont pas supprimés). | 週・日・月・年のページでは、前と次のページが横に並べてつながれ、継ぎ目にまたがって書くことができます（月のページでは、下のメモの区域で）。この選択肢（オプション）が無効のときは、ページは以前のように一枚ずつ表示されます。それが無効になっている端末では、二つのページにまたがって書いた線は、そのうちの一方にしか現れません（削除されてはいません）。 | ○ | ○ | ○ | 1・2: ページの名前は §2 の語で、PROPOSALS §3 と同じ字。括弧は §7 の 9 行目。後ろの 2 つの文は 1.3 のまま |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | de | Auf Wochen-, Tages-, Monats- und Jahresseiten werden die vorherige und die nächste Seite seitlich verbunden, und Sie können über den Übergang hinweg schreiben (auf Monatsseiten im Notizbereich unten). Wenn dies deaktiviert ist, werden die Seiten wie bisher einzeln angezeigt. Auf einem Gerät, auf dem dies deaktiviert ist, erscheinen seitenübergreifend geschriebene Striche nur auf einer der beiden Seiten (sie werden nicht gelöscht). | 週・日・月・年のページでは、前のページと次のページが横でつながれ、移り目を越えて書くことができます（月のページでは、下のメモ領域で）。これが無効になっているときは、ページはこれまでどおり一枚ずつ表示されます。これが無効になっている端末では、ページをまたいで書いた線は、二つのページのうち一方にだけ現れます（削除はされません）。（dies は設定の名前を言わずに指している） | ○ | ○ | ○ | 1・2: Wochen-, Tages-, Monats- und Jahresseiten は正しい形。括弧は §7 の字。後ろの 2 つの文は 1.3 のまま |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | es | En las páginas de la semana, del día, del mes y del año, las páginas anterior y siguiente se unen en horizontal y puede escribir cruzando la unión (en las páginas del mes, en la zona de notas de abajo). Si está desactivado, las páginas se muestran de una en una, como hasta ahora. En un dispositivo donde esté desactivado, los trazos escritos de una página a otra solo aparecen en una de las dos (no se eliminan). | 週・日・月・年のページでは、前と次のページが水平につながり、つなぎ目を横切って書くことができます（月のページでは、下のメモの区域で）。無効になっているときは、ページはこれまでどおり一枚ずつ表示されます。無効になっている端末では、一つのページから別のページへ書いた線は、二つのうち一方にだけ現れます（削除されません）。（está desactivado の主語は書かれていない。男性形） | ○ | ○ | ○ | 1: ページの名前は §2 の語。括弧は §7 の字。2: 後ろの文（主語の無い Si está desactivado）は 1.3 の字のままで、指す物は前と変わらない |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | it | Nelle pagine della settimana, del giorno, del mese e dell’anno, le pagine precedente e successiva sono unite in orizzontale e può scrivere a cavallo del confine (nelle pagine del mese, nell’area delle note in basso). Se è disattivo, le pagine vengono mostrate una alla volta, come prima. Su un dispositivo in cui è disattivo, i tratti scritti a cavallo di due pagine compaiono solo su una delle due (non vengono eliminati). | 週・日・月・年のページでは、前と次のページが水平につながっていて、境界にまたがって書けます（月のページでは、下のメモの区域で）。無効のときは、ページは以前のように一枚ずつ表示されます。無効になっている端末では、二つのページにまたがって書いた線は、二つのうち一方にだけ現れます（削除はされません）。（è disattivo の主語は書かれていない。男性形。disattivo は「働いていない・無効の」の形容詞） | ○ | ○ | ○ | 1・2: ページの名前は §2 の語、PROPOSALS §3 と同じ字。括弧は §7 の字。後ろの 2 つの文（Se è disattivo …）は 1.3 で判定を受けた字のまま |
| `settings.page.span.footer` | 週・日・月・年のページで、前後のページが横につながり、境目をまたいで書けます（月のページでは、下のメモ欄でまたげます）。オフにすると、今までどおり 1 ページずつになります。オフにした端末では、ページをまたいで書いた線が片方のページにだけ出ます（消えてはいません）。 | pt-BR | Nas páginas da semana, do dia, do mês e do ano, as páginas anterior e seguinte ficam unidas na horizontal, e você pode escrever atravessando a emenda (nas páginas do mês, na área de notas na parte de baixo). Quando desativado, as páginas aparecem uma por vez, como antes. Em um dispositivo com o ajuste desativado, os traços escritos de uma página para a outra aparecem só em uma das duas (não são apagados). | 週・日・月・年のページでは、前と次のページが水平につながった状態になり、継ぎ目を横切って書けます（月のページでは、下の部分のメモの区域で）。無効のときは、ページは以前のように一枚ずつ現れます。その設定を無効にした端末では、一つのページからもう一方へ書いた線は、二つのうち一方にだけ現れます（消されません）。（Quando desativado の主語は書かれていない。o ajuste は「その設定」） | ○ | ○ | ○ | 1・2: ページの名前は §2 の語、PROPOSALS §3 と同じ字。括弧は §7 の字。後ろの 2 つの文は 1.3 のまま。na … na は nit（J19-N2・L3） |

### 参考: comment だけ替えた 3 キー（日本語・jaSha1・訳は替えていない）

替えた所だけを写します（前の字は r143 の 8df825b）。判定の 2 人は `header.zoomReset.spoken` の comment に指摘を出していません。その訳は、読み上げの名前が Reset Zoom などのまま（GLOSSARY §5 の理由）なので、X が訳し直さないと決めました。

| キー | 前の字 | 今の字 | 誰が |
| --- | --- | --- | --- |
| `settings.page.span`（スイッチの名前） | オンにすると、週と日のページが前後のページと横につながる（ふだんはオン。端末ごとの設定で、iCloud には送らない）。月と年は 1 ページずつのまま。 | オンにすると、週・日・月・年のページが前後のページと横につながる（ふだんはオン。端末ごとの設定で、iCloud には送らない。1.3 は週と日だけで、4 種のページが横につながるのは 1.4.3 から）。名前はページの種類を言わないので、1.4.3 でも字と訳は替えない。…（最後に「1.4.3 の comment は docs/R1_4_3_CONTRACT.md §7.1・§13.1」を足した） | X（ab93820。契約 §13.1 の字どおり「4 種のページが横につながる（1.4.3）」に）の後、この作業（J19-N4・L1） |
| `settings.page.header`（節の見出し「ページ」） | 設定の画面で、週と日のページを前後のページと横につなげるスイッチ（settings.page.span）とその説明… | 設定の画面で、週・日・月・年のページを前後のページと横につなげるスイッチ（settings.page.span。月と年は 1.4.3 から）とその説明… | この作業（J19-N4・L1） |
| `header.zoomReset.spoken`（等倍のボタンの読み上げ） | 等倍 = 日と週は 1 日・1 週のページの幅が画面の幅にちょうど合う大きさ、月と年はページを初めて開いたときの大きさ。 | 等倍 = 日・週・月・年とも 1 ページの幅が画面の幅にちょうど合う大きさ（月と年は 1.4.3 から）。 | X（ab93820。契約 §13.1） |

### 機械で照らしたこと

この作業が、枝 `r143-w-d2a` の b2c72c9 に上の直しを足した木で、python で照らしました（判定の 2 人も、同じことの多くを照らしている）。

- `docs/i18n/back/app-1_4_3.md` の 45 行の訳の字は、今の `tools/l10n/translations/<言語>.json` の字と 1 字も違いません（差 0）。
- 5 キーの `jaSha1` は、9 言語とも source の ja の sha1 の頭 10 字と同じです（`span.guide.month.oneFinger` bd151700f0・`twoFingers` eeebc6085c・`span.guide.year.oneFinger` 6c27c5f689・`twoFingers` 16d4f229ce・`settings.page.span.footer` 9df942725d）。
- 一本指と二本指のキーは、9 言語とも、指の句を 1 つ置き換えると 1 字も同じになります（zh-Hans 用手指 → 用双指、zh-Hant 用手指 → 用兩指、ko 손가락으로 → 두 손가락으로、en Slide your finger → Slide two fingers、fr le doigt → deux doigts、de mit dem Finger → mit zwei Fingern、es el dedo → dos dedos、it il dito → due dita、pt-BR o dedo → dois dedos）。月・年とも、週・日の札と同じ置き換えです。
- 9 言語とも、月の札は GLOSSARY §7 の 1 行目の字で始まり 8 行目の字で終わり、年の札は 2 行目の字で始まり 5 行目の字（週の札の 3 つ目の文と同じ字）で終わります。脚注は 9 行目の括弧を含みます。
- 脚注の 9 言語は、括弧の後の「。」（欧文は「.」）から最後まで、1.3 の訳（8df825b）と 1 字も同じです（同じ字の長さは zh-Hans・zh-Hant 54、ko 75、en 177、fr 229、de 235、es 212、it 208、pt-BR 202 字）。
- it・fr の 5 キーに ASCII の ' はありません（’ だけ）。
- `SettingsPageSectionTests.swift:19` の定数 `n3` は、今の `settings.page.span.footer` の ja と 1 字も同じです。
- `docs/store/pt-BR/whatsnew.txt` の 1 つ目の点は、アプリの月の札と同じ「na área de notas na parte de baixo」です（J19-N2・L3）。

### 確かめていないこと

- **母語の人の確認**: 9 言語のどれも、その言語の画面でいちばんふつうの言い方かは、母語の人に確かめていません（GLOSSARY §7 の「確かめていないこと」の ko の 해、de の daneben、fr の jonction、pt-BR の emenda・na parte de baixo と同じ）。
- **画面**: 月の札の長さ（J19-N3）と、設定 › ページ の写真の新しい脚注は、まだ写真で見ていません。この枝を取り込んだ後の run で、`SpanMonthYearShotsUITests` の月の札の写真と、span-shots-app-languages の 設定 › ページ の写真を見ます（記録 `docs/R1_4_3.md` の見込みでは、脚注は字だけが替わる）。
- **本人の承認**: 脚注の日本語は、本人が確認ページ（D3）で「この内容で入れてよい」と言ったときに決まります。違う字を望まれたら、その字にして 9 言語を訳し直し、R0f の定数も替えます（契約 §13.1）。

### lint

この節の commit の前の木（b2c72c9 に、上の comment・glossary・GLOSSARY・この節を足した木）で、`tools/l10n/lint.py`（L-1〜L-14）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（L-2 は 532 キー、L-6 は 4,617 の訳、L-10 は xcstrings が source のとおり、`baseline.py` は 9cbc3c9 の 516 字のまま）。L-12 の字の幅の目安の警告は 58 件で、b2c72c9 と同じ数です（訳と `maxEm` は替えていない）。`tools/typecheck/typecheck.sh` は、ふつうと `TYPECHECK_DEFINES=DEBUG` の 2 回とも all OK です（アプリ、TegakiCalendarTests 99 ファイル、TegakiCalendarUITests 21 ファイル、Kit のテストのどれも警告 0）。凍結の表は、`DATA_1_1` 20・`TESTS_1_2_3` 8・`TESTS_1_3` 29・`TESTS_1_4_1` 16・`TESTS_1_4_2` 15・`FIXTURES_1_3` 37・`FIXTURES_1_4_3` 9・`TegakiKit/Tests/Compat10/FROZEN.sha256` 11 の 145 が全部 OK で、`FIXTURES_1_3`・`FIXTURES_1_4_3` のフォルダの中身も表のとおりです。この段で替えたのは `tools/l10n/source/app-U.json`（comment 2 つと glossary 2 つ）・`Localizable.xcstrings`（comment の 2 行）・`docs/i18n/GLOSSARY.md`・`docs/i18n/REVIEW.md` だけです（Swift・テスト・訳・J-1・凍結の表は替えていない）。この節の commit を上げた run の番号と結果は、リードが記録に書きます。

## 20. 1.4.3 の店と Web の文（新機能の文・審査メモの 1.4.3 の段・SUPPORT 日英、2026-11-28）

元は契約の第 3 版 §13.3〜§13.5（[R1_4_3_CONTRACT.md](../R1_4_3_CONTRACT.md)）と、本人の答え「ア」（月の並べ方、2026-11-28。いちばん短い月の最後の行がのびて、メモ欄がそろう）です。替わった文は 3 つの所にあります。(1) 新機能の文の 3 つの点（`docs/store/source-ja/whatsnew.txt`。契約 §13.3 の `>` の行から機械で写した。3 つ目の点は 1.3 の K-8 の点と同じ字で、1.3 の判定（4）が今も有効。訳についての 1 行は 1.4.2 と同じ字で、18 の判定が今も有効）。(2) 審査メモの「What is new in 1.4.3」の 1〜4（`docs/store/review-note.txt`。4 は 1.4.2 の 3 と番号のほかは同じ字）と、日本語の要約の 1.4.3 の文。(3) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい FAQ「月と年のページで、となりのページへ続けて書くには？」、拡大・縮小の FAQ の 2 段落目（と、判定の後に 1 段落目の括弧）、メモ欄の紙の FAQ の 2 文、版の FAQ の 1 段落、既知の制限の「マスをまたぐ手書き」の行。

- **19 について**: 契約 §13.2 の 19 はアプリの文（月と年の案内の札の 4 キーと設定の脚注）の節で、アプリの文を直している別の段が書きます。この段で直した GLOSSARY の字は店の文の語（§7 の 11 行目の en、§7 の頭の段落、「決めたこと」の 2 点、「確かめていないこと」の 1 点）だけなので、19 は作らず、この節に書きました。
- **訳**: 役 X が GLOSSARY §7 と §5 の等倍の定義（70b885b）、新機能の文の 11 組（cc47236）、審査メモ（cc70cc7）、字の選び [PROPOSALS_1_4_3.md](../store/PROPOSALS_1_4_3.md)（b03357a）を、役 W が SUPPORT 日英（50d0779）を書きました（どれも枝 `r143-w-d2s`）。新機能の文は 11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt`（en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しでフォルダは無い）。アプリの語は r143 の 66ec030 の各言語の訳の字です。
- **元を見ない逆翻訳（1 回目、68 行）**: D2 の R が、日本語の元・契約・GLOSSARY・PROPOSALS を開かずに訳し戻しました（da775aa）。10 の訳の 3 つの点の 30 行は [docs/i18n/back/store-1_4_3.md](back/store-1_4_3.md)、英語の 38 行（新機能の文 4・審査メモの 1.4.3 の段 6・SUPPORT.en の見出し 1 と新しい文と替わった文 27）は [docs/i18n/back/store-1_4_3-en.md](back/store-1_4_3-en.md) です。R が先に知っていた物（役への指示の文にあった月の形のアと、アプリの日本語の語の名前「指でも書く」「等倍」「メモ欄」、3 つ目の点の出だし）は、各ファイルの頭に書いてあります。月の最後の行がのびる 3 文（S.m6a〜S.m6c）、notes area を「メモ欄」と訳し戻した所、3 つ目の点の出だし（＊）は、元を見ない逆翻訳として弱い物です。
- **判定**: 判定の 2 役 J と T の報告（指摘の一覧。所・中身・直し方と、重さ x・should・nit）を、ワークフローがこの節の直しの役に渡しました。**x の指摘は 2 役とも 0 です**（should は J 3・T 3、nit は J 6・T 5）。2 役の行ごとの ○・△ の数は、渡された報告に無かったので、この節では指摘のあった行とその重さを写しました（下の「全部の表」）。指摘の根拠は、J が日本語の元・契約・アプリのコード（`SpanPlan.flingTarget`、等倍のボタンの記号 `1.magnifyingglass`）、T がアプリの各言語の字・GLOSSARY の行・契約です（2 役の見方の分け方は、報告の中身から読んだ物）。
- **直し**: X と W を兼ねる直しの役（この節を書いた Claude）が、should の全部（J1・T1、J2、J3・T3、T2）と、nit のうち小さく直せる物（J4・T6 (b)、J8、J9、T5、T8）を直し、残りの nit（J5・T4、J6、J7、T6 (a)、T7）は理由を書いて直していません。英語で替えた 7 文は、直しの役が英語の字だけから訳し戻しました（2026-11-28 12:40〜 JST、`back/store-1_4_3-en.md` の最後の節「2 回目」）。**この Claude は直す前に日本語の元と指摘を読んでいるので、2 回目は 1 回目の R より弱い、元を見ない逆翻訳です**（18.x と同じ形。この作業の場には別の Claude を立てる道具がありませんでした）。2 回目の判定も、同じ Claude が意味と、語と事実の 2 つの見方で行いました。別の Claude の 2 回目が要るとリードが決めたときは、「2 回目」の表の id と訳の列だけを渡せます。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 J | 判定 T | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- | --- |
| 新機能の文の 3 つの点（10 の訳） | 30 | x 0・should 0・nit 1（J7） | x 0・should 0・nit 1（T7） | 0 | × 0 |
| 新機能の文（en-US。3 つの点と訳についての 1 行） | 4 | x 0・should 1（J1）・nit 1（J7） | x 0・should 1（T1）・nit 1（T5） | 1（2 つ目の点） | × 0（替えた 1 行は 2 回目で ○） |
| 審査メモの 1.4.3 の段（1a・1b・1c・2・3・4） | 6 | x 0・should 1（J2）・nit 1（J4） | x 0・should 0・nit 2（T5・T6） | 2（1c・3） | × 0（替えた 2 文は 2 回目で ○） |
| SUPPORT.en（新しい FAQ の見出し 1 と 19 文・拡大・縮小 2・メモ欄の紙 2・版 1・既知の制限 3） | 28 | x 0・should 1（J3）・nit 2（J5・J6） | x 0・should 2（T2・T3）・nit 2（T4・T5） | 2（S.m6c・S.l.1） | × 0（替えた 2 文は 2 回目で ○） |
| SUPPORT.en の 1 回目の外の 2 文（拡大・縮小の 1 段落目の 4 文目 S.z.0、既知の制限の設定の文 S.l.4） | 2 | should 1（J3） | should 2（T2・T3） | 2 | × 0（2 回目で ○） |
| 文書（GLOSSARY §7・README・PROPOSALS） | — | should 1（J1 の一部）・nit 2（J8・J9） | should 1（T1 の一部）・nit 2（T5・T8） | GLOSSARY §7 の 11 行目の en・頭の段落・「決めたこと」の 2 点、README の 2 段、PROPOSALS の §1〜§5 | — |
| **計** | **70** | **x 0** | **x 0** | **英語 7 文（1 回目にあった行 5・外の 2）と日本語 1 文（SUPPORT.md の拡大・縮小の括弧）** | **× 0** |

**× は 0 です。** 判定の後に替えた英語の 7 文は、2 回目の逆翻訳と判定で 7 文とも ○ です（下の「判定の後に替えた字」）。日本語で替えたのは SUPPORT.md の 1 文（元の文。訳し戻す物ではない）で、契約 §5.4 の事実と照らしました。新機能の文の 10 の訳は 1 字も替えていないので、1 回目の逆翻訳のままです。`docs/store/README.md` の新機能の文の表の 1.4.3 の行と、審査メモの「1.4.3 から」の段、`PROPOSALS_1_4_3.md` §5 の「まだ」は、この節を指す字に直しました。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| J1・T1 | should | `en-US/whatsnew.txt` の 2 つ目の点、GLOSSARY §7 の 11 行目の en と「決めたこと」、README の 1.4.3 の行、PROPOSALS §1.2 の表 | 同じ等倍のボタンを en で 2 通りに呼んでいた。新機能の文と GLOSSARY の表は the button with a magnifying glass and “1”（虫めがね「と」1）、SUPPORT.en（1.4.1 から）は the button showing a magnifying glass with “1”、審査メモは a magnifying glass with "1"。GLOSSARY・README・PROPOSALS は「SUPPORT.en と同じ」と書いていて、字と合わなかった | 記号は `1.magnifyingglass`（`PageHeaderView.swift`）で、「1」はレンズの中にある。and だと、虫めがねと 1 が並ぶとも読める（R の気づき 2） | **直した**。en-US の 2 つ目の点と GLOSSARY §7 の 11 行目の en を SUPPORT.en と 1 字も同じ the button showing a magnifying glass with “1” にし、GLOSSARY の「決めたこと」・README・PROPOSALS の字もそれに合わせた。替えた 1 行は 2 回目の逆翻訳と判定で ○（下の 1）。en-GB・en-AU・en-CA は写しなので同じに替わる。zh・ko（虫めがねの中に 1）と欧州の 7 つ（虫めがねと 1）は替えない（下の T7） |
| J2 | should | 審査メモの 3（To check） | swipe left のとおりにはじくと、1 ページが画面の幅に入るときは `SpanPlan.flingTarget` がとなりの月を画面の真ん中に止める。縦の iPad の月（V 1.00）と縦の iPhone では月の境目が画面の端に来て、審査の人がまたいで書く所を見つけにくい（R の気づき 4）。1.3 の同じ形の確かめ方は審査を通ったので × ではない | `flingTarget` は、速さが `flingVelocity`（0.3）以上で 1 ページが画面に入るときだけとなりのページを真ん中に置き、ゆっくりなら離した所で止める（ページの端が画面の端から幅の 6 % の内のときだけ端にそろう）。境目を画面の真ん中に置けば、そろえる対象にならない | **直した**: 「drag left slowly with one finger (…) until the boundary between two months is in the middle of the screen, and write across it in the notes area」（+66 バイト、3,789 バイト）。2 回目で ○（下の 3）。年の確かめ方の 1 文は足していない（足すなら年が遅れたときに替わる文になるので、リードが決める） |
| J3・T3 | should | SUPPORT 日英の拡大・縮小の FAQ の 1 段落目（ja「つまんで縮めると、カレンダー全体が見えます」、en When you pinch to zoom out, you can see the whole calendar.） | すぐ前の新しい FAQ は、iPhone を横にした年について「1 年全部は縦に入らない」と書き、隣り合う FAQ で日英とも食い違う（契約 §5.4 の上限 3 年分のとおり、新しい FAQ の方が正しい）。iPhone 横の週（上限 3）でも 1.3 から少しずれていた見込み | 契約 §5.4: iPhone 17 で年の一覧が 0.112 → 0.179 に上がり、1,860 × 0.179 ≈ 333 pt ＞ 紙の高さ 208 pt。`SpanPlan.overviewCapPages` は iPhone 横の週・年が 3、日が 5、月が上限なし。契約 §13.5 がそのまま正しいと言っているのは、同じ段落の「同じ大きさで開きます」の文だけ | **直した**（J3 の字）: ja「つまんで縮めると、カレンダー全体が見えます（iPhone を横にしたときの年のページのように、横につながったページでは、上下にすべらせて見ることがあります）。」、en「…you can see the whole calendar (on pages joined sideways, such as a year page on an iPhone in landscape, you may need to slide up and down).」。「ことがあります・may」で、週が当たるかを決めずに書ける。en は 2 回目で ○（下の 5）。年が遅れたときは例を替える（下の「年が 1.4.4 に遅れたとき」） |
| T2 | should | SUPPORT.en の既知の制限の行（W が替えた行）と、新しい FAQ の S.m6c | ja はどこも「横につながり」「境目」「設定 › ページ で横につなげるのをオフ」の 1 通りなのに、en は同じ設定を “Join Neighboring Pages Sideways”・the joining・the side-by-side joining の 3 通りで呼び、替えた行の中に 1.3 の side by side・borders と新しい sideways・boundary が並んでいた。同じ行の cell borders（マスの境界）とも区別しにくい | GLOSSARY §7 は「1.4.3 の文は札と設定の語を使う」と決めている。設定の行の en は `settings.page.span` の Join Neighboring Pages Sideways | **直した**: 既知の制限の行の joined side by side → joined sideways、across the borders between them → across the boundary between them、the side-by-side joining → “Join Neighboring Pages Sideways”。S.m6c の when the joining is turned off → when “Join Neighboring Pages Sideways” is turned off。3 文とも 2 回目で ○（下の 4・6・7）。**版の FAQ の 1.3 からの文（on the week page, it appears even when the side-by-side joining is turned off…）は替えていない**（判定の指摘どおりリードが決める。替えるなら同じ名前にし、その 1 文を R にかける） |
| J4・T6 (b) | nit | 審査メモの 1 の最後の文「Settings > Pages turns it off.」 | it がどこまでかが分からない（R の気づき 4）。スイッチは週・日・月・年に 1 つ | `settings.page.span.footer` の en「When this is off, pages are shown one at a time, as before.」 | **直した**（T6 (b) の短い字）: 「Settings > Pages turns it off for all page types.」（+19 バイト）。契約 §13.4 の英語から替えた 5 つ目（README・PROPOSALS §2.1 の (e)）。2 回目で ○（下の 2） |
| J5・T4 | nit | SUPPORT.en のメモ欄の紙の FAQ と 1 ページの FAQ の前からの文（The Notes area of the month page）と、新しい文の notes area | 同じ欄を大文字と小文字で書いている（R の気づき 1）。意味は通る | 小文字はアプリの `toast.growthCap` の字と GLOSSARY §7 の字。大文字の文は 1.4.2 で判定を受けた字 | **直さない**（範囲を広げないため。J5・T4 とも「記録だけでよい」）。そろえるなら後の版で the notes area of the month page にし、R にかける |
| J6 | nit | SUPPORT 日英の新しい FAQ の「（開いたときもこの大きさです）」 | 等倍を押した種類やピンチで大きさを覚えた種類は、別の大きさで開く（契約 §0.1・§6.4） | 新しい FAQ の中の文なので、横につながっているときの初めの開き方と読める | **直さない**（J6 の「替えなくてよい」のとおり） |
| J7 | nit | 新機能の文の 1 つ目の点（16 ロケール。en also、ja「も」） | 「も」が何と同じかが、1 つ目の点の中に無い（R の気づき 1） | 元の ja の「月と年のページも」をそのまま訳している | **直さない**（元に忠実。週と日が 1.3 からつながっていることは今の利用者には分かる） |
| J8 | nit | GLOSSARY §7 の頭の段落（年が遅れたときの読み替え） | 使わない行を「2・4・10」としていたが、14 行目（年の札）・5 行目の注の「年の札」・「決めたこと」の年の 2 つの点も年だけの物 | §7 の表と「決めたこと」を読み直した | **直した**: 「年の行（2・4・10・14）と、5 行目の注の「年の札」、下の「決めたこと」の年の 2 つの点（年の境目の月の名前・ko の「年」）」。下の T8 の 1 句も同じ段落に足した |
| J9 | nit | README の審査メモの「1.4.3 から」の段 | 「（1 月と年のページも…。2 1× のボタンが…」の「1 月と年」が「1 月（January）と年」と読める | 1.4.2 の段と同じ書き方だが、今回は月の名前と重なる | **直した**: 「(1) 月と年のページも…。(2) 1× のボタンが…。(3) …。(4) …」 |
| T5 | nit | en の新機能の文の 1 つ目の点・審査メモの 1・SUPPORT.en の新しい FAQ の 1 文目 | en の「前後のページ」は 3 つとも the pages before and after (them)。アプリの脚注 `settings.page.span.footer` と GLOSSARY §7 の 1 行目は the previous and next …。ほかの 9 言語の店の文は脚注の語 | the pages before and after は 1.3 の審査メモ（1701575）と SUPPORT.en の既知の制限の行からの字。en の 3 つの文の中ではそろっている | **字は直さない**。GLOSSARY §7 の「決めたこと」に、en の店の文・SUPPORT.en・審査メモの「前後のページ」は the pages before and after (them) だという 1 点を足した（T5 の案のとおり） |
| T6 (a) | nit | 審査メモの新しい 3 と、替えない To test の段 | 3 は two fingers when "Use Finger" is on, the default on iPhone と boundary、To test は (one finger on iPad, two on iPhone) と border between two weeks で、同じメモの中で 2 通り | 既定の状態ではどちらも当たり、新しい方が契約 §7.2 に正確 | **直さない**（To test の段は契約 §13.4 で 1 バイトも替えない決まり。記録だけ） |
| T7 | nit | fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES の 2 つ目の点（GLOSSARY §7 の 11 行目） | 「虫めがねと『1』のボタン」で、「1」が中にあることを言っていない（R の気づき 2）。zh・ko は「虫めがねの中に 1」 | 同じボタンと分かる（J1 も「替えなくてよい」） | **直さない**（記録だけ。en を with の形にしても、欧州の 7 つは GLOSSARY の今の字のままで通る） |
| T8 | nit | GLOSSARY の頭の段落（ファイルの 3 行目） | 年が遅れたときに替える文の一覧（X の報告と PROPOSALS §4）に、頭の段落の「1.4.3 では §5 の等倍の定義を『日・週・月・年とも…』に直しました」が入っていなかった | §5 の中の文は §5 の頭の読み替えの注で足りる | **一覧に足した**: PROPOSALS §4 の GLOSSARY の行と、GLOSSARY §7 の頭の段落（J8）に「このファイルの頭の段落の『日・週・月・年とも』も『日・週・月とも』に直す」を書いた。頭の段落の字そのものは、年が遅れると決まったときにリードが直す |

### 判定の後に替えた字（2 回目の逆翻訳と判定）

英語の 7 文は、直しの役が替えた英語の字だけから訳し戻しました（`back/store-1_4_3-en.md` の「2 回目」。上の「直し」の断りのとおり弱い形）。判定は同じ Claude の 2 つの見方です。**意味**: 逆翻訳と英語の字を、日本語の元（`source-ja/whatsnew.txt`、審査メモの日本語の要約、`docs/SUPPORT.md` の同じ所）と照らす。**語と事実**: 英語の中のアプリの語を r143 の 66ec030 のアプリの en の字（`settings.page.header` Pages、`settings.page.span` Join Neighboring Pages Sideways、`toolbar.fingerToggle` Use Finger、`toast.growthCap` の notes area）と機械で照らし、中身を契約（§5.4・§6・§7.2）とコード（`SpanPlan.flingTarget`・`overviewCapPages`、`PageHeaderView.zoomResetSymbol`）と照らす。

| # | id | 元の日本語 | 前の英語 | 新しい英語 | 逆翻訳（2 回目） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.4.3.W2.en-US | ・月と年の等倍（虫めがねに「1」のボタン）も、日と週と同じく、1 ページの幅が画面の幅にちょうど合う大きさになりました。 | • On month and year pages too, the button with a magnifying glass and “1” now resets the zoom so that one page fits the width of the screen exactly, as on day and week pages. | • On month and year pages too, the button showing a magnifying glass with “1” now resets the zoom so that one page fits the width of the screen exactly, as on day and week pages. | ・月と年のページでも、「1」の付いた虫めがねが表示されたボタンが、今は、日と週のページと同じように、1 ページが画面の幅にちょうど合うようにズームを戻します。 | ○ | ○ | ボタンの言い方は SUPPORT.en の S.z.1 と 1 字も同じ（機械で照らした）。記号 `1.magnifyingglass` のとおり 1 つの印と読める。「等倍」の名詞を使わず「ズームを戻す」で言うのは GLOSSARY §5 の決まりのまま。L-9 の字数 915 → 919 |
| 2 | RN143.1c | （要約）設定 › ページ で切り替え | Settings > Pages turns it off. | Settings > Pages turns it off for all page types. | 設定 > Pages（ページ）で、すべての種類のページについて、それをオフにできます。 | ○ | ○ | スイッチは 1 つで、オフにすると週・日・月・年のどれも 1 ページずつ（`settings.page.span.footer`）。Pages は `settings.page.header` の en。+19 バイト |
| 3 | RN143.3 | （日本語の要約に無い。契約 §13.4 の 3 の英語の確かめ方） | 3. To check: open a month page, swipe left with one finger (two fingers when "Use Finger" is on, the default on iPhone) and write across the boundary in the notes area. | 3. To check: open a month page, drag left slowly with one finger (two fingers when "Use Finger" is on, the default on iPhone) until the boundary between two months is in the middle of the screen, and write across it in the notes area. | 3. 確かめ方: 月のページを開き、1 本の指で（"Use Finger"（指を使う）がオンのときは 2 本の指で。iPhone ではそれが最初の設定）、2 つの月の境目が画面の真ん中に来るまでゆっくり左へドラッグして、メモ欄（notes area）でその境目をまたいで書いてください。 | ○ | ○ | ゆっくり動かすと `flingTarget` は離した所で止め、境目が画面の真ん中ならページの端は画面の端から遠いのでそろえない（`snapFraction` 0.06）。指の数は契約 §7.2（iPhone は「指でも書く」オンが既定）。"Use Finger" は `toolbar.fingerToggle` の en。+66 バイト |
| 4 | S.m6c | 1 ページずつの表示（設定でオフにしたときや、1.4.2 までの端末）では、書いたものに合わせて、その行がのびて見えます。 | When pages are shown one at a time (when the joining is turned off, or on a device with version 1.4.2 or earlier), that row grows to fit what you wrote there. | When pages are shown one at a time (when “Join Neighboring Pages Sideways” is turned off, or on a device with version 1.4.2 or earlier), that row grows to fit what you wrote there. | ページが 1 枚ずつ出るとき（“Join Neighboring Pages Sideways”（隣のページを横につなぐ）がオフのとき、またはバージョン 1.4.2 以前の端末で）は、その行は、そこに書いたものに合わせて伸びます。 | ○ | ○ | ja の「設定でオフ」を、設定の行の名前で言った（S.j.3 と同じ字）。「のびて見えます」と grows の差は 1 回目のままで、判定の指摘は無い |
| 5 | S.z.0 | つまんで縮めると、カレンダー全体が見えます（iPhone を横にしたときの年のページのように、横につながったページでは、上下にすべらせて見ることがあります）。 | When you pinch to zoom out, you can see the whole calendar. | When you pinch to zoom out, you can see the whole calendar (on pages joined sideways, such as a year page on an iPhone in landscape, you may need to slide up and down). | つまんで縮小すると、カレンダー全体が見えます（横につながったページ、たとえば横向きの iPhone の年のページでは、上下に滑らせなければならないことがあります）。 | ○ | ○ | 日本語の元もこの段で足した（下の 8）。契約 §5.4 の上限 3 年分で 1 年は縦に入らない。週（上限 3）が当たるかは確かめていないが、「ことがあります・may」と例 1 つの書き方なので、どちらでも誤りにならない。年が遅れたときは例を替える |
| 6 | S.l.1 | 1.3 から、週と日のページで、前後のページが横につながり、境目をまたいで書けます。 | From version 1.3, week and day pages are joined side by side with the pages before and after them, and you can write across the borders between them. | From version 1.3, week and day pages are joined sideways with the pages before and after them, and you can write across the boundary between them. | バージョン 1.3 から、週と日のページは前と後ろのページと横につながり、その間の境目をまたいで書けます。 | ○ | ○ | 新しい FAQ・新機能の文・審査メモ・GLOSSARY §7 と同じ sideways・boundary。同じ行の cell borders（マスの境界）と語が分かれた |
| 7 | S.l.4 | 設定 › ページ で横につなげるのをオフにすると、今までどおり 1 ページずつになります。 | If you turn off the side-by-side joining in the App's Settings > Pages, pages are shown one at a time, as before. | If you turn off “Join Neighboring Pages Sideways” in the App's Settings > Pages, pages are shown one at a time, as before. | アプリの 設定 > Pages（ページ）で “Join Neighboring Pages Sideways”（隣のページを横につなぐ）をオフにすると、今までどおり、ページは 1 枚ずつ出ます。 | ○ | ○ | `settings.page.span` の en と同じ字（機械で照らした）。すぐ後の替えない文「On a device where it is turned off, …」の it は、このスイッチと読める |
| 8 | SUPPORT.md の拡大・縮小の FAQ の 1 段落目の 4 文目（日本語の元そのものを替えた） | 前の字「つまんで縮めると、カレンダー全体が見えます。」→ 新しい字「つまんで縮めると、カレンダー全体が見えます（iPhone を横にしたときの年のページのように、横につながったページでは、上下にすべらせて見ることがあります）。」 | — | —（英語は上の 5） | （元の文なので訳し戻さない） | — | ○ | 契約 §5.4 と、すぐ前の新しい FAQ の「1 年全部は縦に入らないので、上下にすべらせて見てください」と食い違わない。ほかの文は替えていない |

- **結果**: 英語の 7 文で、意味 ○ 7、語と事実 ○ 7、× 0・△ 0。日本語の 1 文は事実と照らして ○。
- **GLOSSARY・README・PROPOSALS**: 店の文の字のほかに、GLOSSARY §7 の 11 行目の en（1 と同じ字）・頭の段落（J8・T8）・「決めたこと」の等倍の点（J1・T1）と en の「前後のページ」の点（T5）・「確かめていないこと」の最後の点、README の新機能の文の表の 1.4.3 の行と審査メモの「1.4.3 から」の段（字数・バイト・(1)〜(4) の番号・契約から替えた所 5 つ）、PROPOSALS の §1.2 の等倍の行・§1.3 の en-US の字数・§2 の 1 と 3 と §2.1 の (d)・(e)・§4 の年が遅れたときの字（3,797 バイト）と GLOSSARY・SUPPORT の行・§5 を直した。

### 元を見ない逆翻訳がまだの物

- 無し（この節の 70 行と、判定の後に替えた 7 文）。ただし上の 7 文の 2 回目は、直した Claude が訳し戻した弱い形です。別の Claude の 2 回目が要るとリードが決めたときは、その 7 文。
- リードが替えると決めたときに要る物: 版の FAQ の 1.3 からの文の the side-by-side joining（T2 の残り）、審査メモの年の確かめ方の 1 文（J2 の残り）、メモ欄の大文字（J5・T4）。どれも替えたら、その文を R にかける。

### 全部の表（70 行）

逆翻訳の字と R の注は、10 の訳が [docs/i18n/back/store-1_4_3.md](back/store-1_4_3.md)、英語が [docs/i18n/back/store-1_4_3-en.md](back/store-1_4_3-en.md) にあります（判定の後に替えた 7 文は、そのファイルの「2 回目」）。「判定 J」「判定 T」の列は、2 役の報告にあったその行の指摘と重さです。「—」は、その行に指摘が無かったことです（2 役の行ごとの ○・△ は報告に無い）。「最後」の ○ は、x と should の指摘が無いか直した行で、nit を直していない行はそう書きました。＊ は R が出だしを先に知っていた行です。

| id | 判定 J | 判定 T | 判定の後 | 最後 |
| --- | --- | --- | --- | --- |
| 1.4.3.W1.zh-Hans | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.zh-Hant | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.ko | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.fr-FR | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.de-DE | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.it | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.pt-BR | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.pt-PT | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.es-MX | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W1.es-ES | nit J7 | — | 替えない | ○（nit は記録） |
| 1.4.3.W2.zh-Hans | —（J1 の中で「アイコンのとおり」） | — | 替えない | ○ |
| 1.4.3.W2.zh-Hant | —（J1 の中で「アイコンのとおり」） | — | 替えない | ○ |
| 1.4.3.W2.ko | —（J1 の中で「アイコンのとおり」） | — | 替えない | ○ |
| 1.4.3.W2.fr-FR | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.de-DE | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.it | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.pt-BR | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.pt-PT | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.es-MX | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W2.es-ES | —（J1 の中で「替えなくてよい」） | nit T7 | 替えない | ○（nit は記録） |
| 1.4.3.W3.zh-Hans ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.zh-Hant ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.ko ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.fr-FR ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.de-DE ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.it ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.pt-BR ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.pt-PT ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.es-MX ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W3.es-ES ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.W1.en-US | nit J7 | nit T5 | 替えない | ○（nit は記録） |
| 1.4.3.W2.en-US | should J1 | should T1 | **替えた** | ○（2 回目。上の 1） |
| 1.4.3.W3.en-US ＊ | — | — | 替えない | ○（1.3 の判定（4）も有効） |
| 1.4.3.AI.en-US | — | — | 替えない | ○（18 の判定も有効） |
| RN143.1a | — | nit T5 | 替えない | ○（nit は記録） |
| RN143.1b | — | — | 替えない | ○ |
| RN143.1c | nit J4 | nit T6 (b) | **替えた** | ○（2 回目。上の 2） |
| RN143.2 | — | — | 替えない | ○ |
| RN143.3 | should J2 | nit T6 (a) | **替えた** | ○（2 回目。上の 3。T6 (a) は記録） |
| RN143.4 | — | — | 替えない | ○（14・16.y・18 の判定も有効） |
| S.h（新しい FAQ の見出し） | — | — | 替えない | ○ |
| S.j.1 | — | nit T5 | 替えない | ○（nit は記録） |
| S.j.2 | — | — | 替えない | ○ |
| S.m0 | — | — | 替えない | ○ |
| S.m1 | — | — | 替えない | ○ |
| S.m2 | nit J5 | nit T4 | 替えない | ○（nit は記録） |
| S.m3 | — | — | 替えない | ○ |
| S.m4 | — | — | 替えない | ○ |
| S.m5a | — | — | 替えない | ○ |
| S.m5b | — | — | 替えない | ○ |
| S.m6a | — | — | 替えない | ○（R の気づき 5 には 2 役とも指摘なし） |
| S.m6b | — | — | 替えない | ○ |
| S.m6c | — | should T2 | **替えた** | ○（2 回目。上の 4） |
| S.y0 | — | — | 替えない | ○ |
| S.y1a | — | — | 替えない | ○ |
| S.y1b | — | — | 替えない | ○ |
| S.y2 | — | — | 替えない | ○ |
| S.y3a | nit J6 | — | 替えない | ○（nit は記録） |
| S.y3b | should J3（となりの FAQ と食い違う相手） | should T3（同じ） | 替えない（相手の S.z.0 を替えた） | ○ |
| S.j.3 | — | — | 替えない | ○ |
| S.z.1 | — | — | 替えない | ○（J1・T1 がそろえる先にした字） |
| S.z.2 | — | — | 替えない | ○ |
| S.p.1 | nit J5（同じ段落の The Notes area） | nit T4（同じ） | 替えない | ○（nit は記録） |
| S.p.2 | — | — | 替えない | ○ |
| S.v.1 | — | — | 替えない | ○ |
| S.l.1 | nit J5 | should T2 | **替えた** | ○（2 回目。上の 6） |
| S.l.2 | nit J5 | nit T4 | 替えない | ○（nit は記録） |
| S.l.3 | — | — | 替えない | ○ |
| S.z.0（1 回目の外。拡大・縮小の 1 段落目の 4 文目） | should J3 | should T3 | **替えた** | ○（2 回目。上の 5） |
| S.l.4（1 回目の外。既知の制限の設定の文） | — | should T2 | **替えた** | ○（2 回目。上の 7） |

### 機械で照らしたこと

この節の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト）。

- 等倍のボタンの en: the button showing a magnifying glass with “1” が、`en-US/whatsnew.txt`（1 か所）・`SUPPORT.en.md`（1 か所）・GLOSSARY §7（表の 11 行目と「決めたこと」の 2 か所）で 1 字も同じ。審査メモは 1.4.1 からの形 the 1× button (a magnifying glass with "1")（ASCII の引用符）のまま。
- SUPPORT.en の設定の名前: “Join Neighboring Pages Sideways” が 3 か所（新しい FAQ の S.m6c・S.j.3、既知の制限の行）で、アプリの `settings.page.span` の en と同じ字。the joining は 0 件、side by side と borders between は 0 件。the side-by-side joining は版の FAQ の 1.3 からの文の 1 件だけ（T2 の残り）。
- 審査メモ: r143 の 66ec030 のファイルと行ごとに照らし、違うのは「What is new in 1.4.3」の段（3〜7 行目）と日本語の要約の行（29 行目）だけ。To test・購読・記録・サーバー無し・URL の段は 1 バイトも替わっていない。
- 新機能の文の 10 の訳は、判定の前（da775aa）の字と 1 バイトも同じ（`git diff` で差なし）。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 285 | 802 |
| `source-ja/whatsnew.txt` | 330 | 925 |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 919（判定の前は 915） | 934 |
| `zh-Hans/whatsnew.txt` | 295 | 820 |
| `zh-Hant/whatsnew.txt` | 295 | 820 |
| `ko/whatsnew.txt` | 441 | 1042 |
| `fr-FR/whatsnew.txt`（fr-CA も） | 1134 | 1219 |
| `de-DE/whatsnew.txt` | 1061 | 1093 |
| `it/whatsnew.txt` | 1083 | 1120 |
| `pt-BR/whatsnew.txt` | 983 | 1031 |
| `pt-PT/whatsnew.txt` | 972 | 1018 |
| `es-MX/whatsnew.txt` | 1003 | 1045 |
| `es-ES/whatsnew.txt` | 1007 | 1049 |
| `review-note.txt`（上限 4,000 バイト） | 3493 字 | 3789（判定の前は 3704。最後の改行を除くと 3788。211 バイト残る） |

### lint

この節の字を入れた後の枝 `r143-w-d2s` の木で、`tools/l10n/lint.py`（L-1〜L-14。L-9 は店の文の字数・禁止語・キーワード・URL と審査メモのバイト）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（L-9 は「ok: 12 locales, the URLs on the English side」。この節の文はアプリの文字列ではないので、`Localizable.xcstrings` と L-12 の数は変わらない）。凍結の表（`tools/compat10/DATA_1_1.sha256`、20 行）は `shasum -a 256 -c` で全部 OK です。SUPPORT の Web の確かめは、このリポジトリには無い（Web の枝 `r143-legal` はリードの段、契約 §13.5）。

### 年が 1.4.4 に遅れたときに替わる文（この節の分）

12/5 に年を 1.4.4 へ送ると決めたら、リードが次の文を月だけの文に替え、替えた文を元を見ない逆翻訳と判定にかけ直します（[PROPOSALS_1_4_3.md](../store/PROPOSALS_1_4_3.md) §4 に目安）。

- 新機能の文: 16 ロケールの 1 つ目と 2 つ目の点（ja・source-ja と 11 のフォルダ。en-US の 2 つ目の点は、この節で替えた字から「month and year」を「month」に）。3 つ目の点と訳についての 1 行はそのまま。
- 審査メモ: 1.4.3 の段の 1（1a・1b。1c の「for all page types」はそのまま使える）と 2、日本語の要約の 1 つ目と 2 つ目の文。3（月だけの確かめ方）と 4 はそのまま。月だけの目安の字で 3,797 バイト。
- SUPPORT 日英: 新しい FAQ の見出しと 1 段落目、年のページの段の全部、**この節で足した拡大・縮小の FAQ の 1 段落目の括弧**（例が iPhone を横にした年のページなので、週で当たるかを確かめて例を替えるか、括弧を外す）、拡大・縮小の FAQ の 2 段落目（月と年は 1.4.3 から・縦の iPhone の月と年）、版の FAQ の新しい段落（年のページどうし）、既知の制限の行の 1.4.3 の文と「（月と年のページでは 1.4.2 までの端末では）」。
- GLOSSARY: ファイルの頭の段落の「日・週・月・年とも」（T8）、§5 の等倍の定義、§7 の年の行（2・4・10・14）・5 行目の注の「年の札」・「決めたこと」の年の 2 つの点（J8。§7 の頭の段落に書いた）。
- README の新機能の文の表の 1.4.3 の行と審査メモの「1.4.3 から」の段、`locales.json` の ja の `whatsnewSource`、PROPOSALS の §1〜§2。
- この節で替えた字のうち、年に関わらないもの（審査メモの 1c と 3、SUPPORT.en の S.m6c・S.l.1・S.l.4、GLOSSARY の T5 の点）は、年が遅れても替わりません。

### 20 の追記: 中国の 2027 年の祝日（新機能の文の 1 点・SUPPORT 日英、2026-11-29）

中国の 2027 年の休みと振替出勤日（调休上班日）を、国務院弁公庁の通知（国办发明电〔2026〕10号、2026-11-05「国务院办公厅关于2027年部分节假日安排的通知」）どおりにしたことを言う文です。前のアプリは、中国の 2027 年を推定（13 日、推定の印つき、振替出勤日なし）で出していました。祝日のデータのふだんの出どころの python-holidays にはまだ中国の 2027 年が無いので、通知から `tools/holidays/supplements/CN-2027.json` に入れました（ファイルはほかの国と同じく python-holidays 0.107 で作ったまま。r143 8df825b）。本人の許し（2026-11-29「中国の祝日は通知から入れてよい」）と経緯は記録 [R1_4_3.md](../R1_4_3.md) の「中国の 2027 年の祝日」にあります（この段では記録と契約を替えていません）。替わった文は 2 つの所にあります。(1) 新機能の文の新しい 3 つ目の点（`docs/store/source-ja/whatsnew.txt` の 3 行目「・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。」。ja も同じ字。「iPad と iPhone の両方を…」の点は 4 つ目になった）。(2) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の「日本以外の祝日について」（About holidays outside Japan）の python-holidays の点の終わりの 1 文（S.h.1）。SUPPORT.md の注の例を「2028 年は発表前の推定」にしたことと、`docs/support-replies/holiday-error.md` の判断表の行は、日本語だけの文なので訳し戻していません。

- **訳**: 役 X が 11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt` の 3 行目を、役 W が SUPPORT 日英の 1 文を書きました（枝 `r143-w-d2c` の 4257282）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。字の選びは [PROPOSALS_1_4_3.md](../store/PROPOSALS_1_4_3.md) §6。
- **元を見ない逆翻訳（1 回目、12 行）**: R が、日本語の元を開かずに訳し戻しました（1f7b824）。新機能の文の 11 行は各ロケールのファイル `back/store-<ロケール>.md` の最後の節（id `1.4.3.WCN.<ロケール>`）、SUPPORT.en の 1 文と R の読んだもの・先に目に入ったもの・気づきは [back/store-1_4_3-en.md](back/store-1_4_3-en.md) の「1.4.3 の追加」です。R は役への指示の文と `git log` の件名から、zh の「国務院」「通知」の語を先に知っていたので、zh-Hans・zh-Hant の行は元を見ない逆翻訳として少し弱い物です（R がそう書いている）。
- **判定**: 判定 J の報告（行ごとの ○・△ と、指摘 J-CN1〜J-CN9。所・中身・直し方と、重さ x・should・nit）を、ワークフローがこの段の直しの役に渡しました。**x の指摘は 0 です**（should 3・nit 6）。△ は 2 行（zh-Hant の J-CN1、S.h.1 の J-CN2）で、ほかの行は ○（nit つきを含む）です。
- **直し**: 直しの役（この段を書いた Claude）が、should の全部（J-CN1・J-CN2・J-CN3）と、nit のうち小さく直せる物（J-CN5 の en・es、J-CN6、J-CN7、J-CN8、J-CN9）を直し、残りの nit（J-CN4、J-CN5 の pt-BR）は理由を書いて直していません。替えた訳の 5 行と SUPPORT.en の 1 文は、直しの役が替えた後の字だけから訳し戻しました（2026-11-29 19:33〜 JST、各ファイルの「2 回目」）。**この Claude は直す前に日本語の元と 1 回目の逆翻訳と指摘を読んでいるので、2 回目は 1 回目の R より弱い、元を見ない逆翻訳です**（18.x・20 と同じ形。この作業の場には別の Claude を立てる道具がありませんでした）。2 回目の判定も、同じ Claude が意味と、語と事実の 2 つの見方で行いました。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 判定 J | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- |
| 新機能の文の新しい点（10 の訳） | 10 | x 0・should 1（J-CN1。zh-Hant）・nit（J-CN4 zh-Hans・zh-Hant、J-CN5 pt-BR・es-MX・es-ES、J-CN6 es-MX・es-ES、J-CN7 de-DE） | 4（zh-Hant・de-DE・es-MX・es-ES） | × 0（替えた 4 行は 2 回目で ○） |
| 新機能の文の新しい点（en-US） | 1 | x 0・nit 1（J-CN5） | 1 | × 0（2 回目で ○） |
| SUPPORT.en の 1 文（S.h.1。SUPPORT.md の 1 文との日英） | 1 | x 0・should 1（J-CN2。日英の意味は一致） | 1（と SUPPORT.md の日本語の 1 文） | × 0（2 回目で ○） |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | ○（`copyOf` でフォルダは無く、決まりどおり） | en-US を替えたので、写しも同じ字に替わる | ○ |
| ja・source-ja の新しい点 | — | ○（同じ字） | 0 | ○ |
| 文書（README・locales.json・逆翻訳の置き場・GLOSSARY・逆翻訳の字数） | — | should 1（J-CN3）・nit 2（J-CN8・J-CN9） | README の 1.4.3 の行、`locales.json` の ja の `whatsnewSource`、`back/store-1_4_3.md`・`back/store-1_4_3-en.md` の頭の追記、GLOSSARY §2 の 1 行、`back/store-1_4_3-en.md` の fr-FR の字数、PROPOSALS §6 | — |
| **計** | **12** | **x 0** | **訳 5 行（en-US・de-DE・es-MX・es-ES・zh-Hant）と SUPPORT.en の 1 文、日本語 1 文（SUPPORT.md）** | **× 0** |

**× は 0 です。** 判定の後に替えた訳の 5 行と SUPPORT.en の 1 文は、2 回目の逆翻訳と判定で 6 行とも ○ です（下の「判定の後に替えた字」）。日本語で替えたのは SUPPORT.md の 1 文（元の文。訳し戻す物ではない）で、同じページの版の印と照らしました。fr-FR・it・ko・pt-BR・pt-PT・zh-Hans の新しい点は 1 字も替えていないので、1 回目の逆翻訳のままです。

#### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| J-CN1 | should | `zh-Hant/whatsnew.txt` の 3 行目 | 国名「中國」が、アプリの祝日の国の行に出る名前と違う。zh-Hant の店頭は台湾・香港・マカオで、香港やマカオの人には自分の地域も含むように読めるが、通知は大陸だけの取り決め | アプリは国名をシステムに聞く（`HolidayChoice.countryName` → `Locale(identifier:).localizedString(forRegionCode:)`）。この Mac の swift で CN を引くと zh-Hant「中國大陸」、zh-Hans「中国大陆」、ja「中国本土」、en「China mainland」（ja の字は `HolidayChoiceTests.swift` の 82 行と `docs/DESIGN.md` の 1021 行と同じ） | **直した**（判定の字のまま）: 「• 中國大陸 2027 年的假日和補班日已依國務院辦公廳 2026 年 11 月 5 日發布的通知更新（先前為公告前的推估）。」。2 回目で ○（下の 1）。zh-Hans の「中国」とほかの言語の China は替えていない（判定のとおり。SUPPORT.en の such as China と同じ使い方）。**zh-Hans をアプリの「中国大陆」にそろえるかはリードが決める** |
| J-CN2 | should | `docs/SUPPORT.md` の 244 行と `docs/SUPPORT.en.md` の 249 行（S.h.1） | 版によって変わる事実なのに、同じページで版に依る文に付けている「（1.4.3 から）」「(from version 1.4.3)」が無い。1.4.2 以前の端末では 2027 年はまだ推定のままで、行に「2027 年は発表前の推定」と出る | SUPPORT.md の 151 行、SUPPORT.en の 156・222 行などが同じ印の形。中国の 2027 年のデータは r143 の 8df825b で入った | **直した**: ja「…中国政府の発表（2026 年 11 月 5 日）から加えています（1.4.3 から）。」、en「… because python-holidays does not have them yet (from version 1.4.3).」。en は 2 回目で ○（下の 6） |
| J-CN3 | should | `docs/store/README.md` の新機能の文の表の 1.4.3 の行（判定は 62 行と書いているが、今のファイルでは 64 行）、`locales.json` の ja の `whatsnewSource`、`back/store-1_4_3.md` の 1 行目の見出し | 1.4.3 の文を「3 つの点」「ja 285・source-ja 330」と書いたまま。今は 4 つの点で ja 357・source-ja 402。WCN の逆翻訳の置き場が store-1_4_3.md や 20 からたどれない | `locales.json` の `whatsnewSource` には、前から字数は書いていない（点の数だけ） | **直した**: README の 1.4.3 の行（4 つの点と 3 つ目の中身・PROPOSALS §6 への道・「4 つ目の点は K-8 の文」・字数 ja 357・source-ja 402 と 11 のフォルダの今の字数・3 つ目の訳と判定の置き場・年が遅れたときにそのままの点）、`locales.json` の ja の `whatsnewSource`（4 つの点、3 つ目は中国の 2027 年の点で PROPOSALS §6、4 つ目は 1.3 の最後の点と同じ字。字数は前からの書き方どおり書いていない）、`back/store-1_4_3.md` の見出しを「2026-11-28 の 3 つの点」にし、その下に今の点の番号と WCN の置き場への追記、`back/store-1_4_3-en.md` の頭にも同じ追記 |
| J-CN4 | nit | `zh-Hans`・`zh-Hant` の 3 行目 | 同じ文書を本文で「通知」、括弧で「公告」と呼ぶ（R の気づき 2） | 括弧の「公告前的推算／推估」はアプリの設定の注 `settings.holidays.note.beforeNotice`（zh-Hans「%@ 年为公告前的推算」、zh-Hant「%@ 年為公告前的推估」）と同じ字 | **直さない**（判定の「替えなくても構わない（アプリの注と同じ字を優先する）」のとおり。1.4.2 までの端末で見た注と同じ字だと分かる方を取った） |
| J-CN5 | nit | `en-US`・`pt-BR`・`es-MX`・`es-ES` の 3 行目 | 1 つの文の中で同じ語が 2 回（now … until now、agora … até agora、ahora … hasta ahora） | 意味は通る（R の注） | **en と es は直した**: en の括弧の頭を「previously,」、es-MX・es-ES を「antes,」にした（下の 2・4・5。en-GB・en-AU・en-CA も同じ字になる）。**pt-BR は直さない**: 判定の案の「antes,」では、同じ括弧の「feita antes do anúncio」と「antes」が 2 回になり、重なりが別の語に移るだけのため（pt-PT の「até agora」も同じ字のまま） |
| J-CN6 | nit | `es-MX`・`es-ES` の 3 行目 | 「del gobierno chino」。RAE・FundéuRAE は、国の政府（行政府）を指すときは大文字の Gobierno を勧める | — | **直した**: 両方を「del Gobierno chino」にし、es-MX と es-ES は 1 字も同じ（下の 4・5） |
| J-CN7 | nit | `de-DE` の 3 行目 | 「(bisher war 2027 vor der Bekanntgabe geschätzt)」は年そのものが主語で少しぎこちない | アプリの注の de は「%@ geschätzt vor der Bekanntgabe」 | **直した**（判定の案の字）: 「(bisher waren die Tage für 2027 vor der Bekanntgabe geschätzt)」。アプリの注の語（vor der Bekanntgabe geschätzt）は残る（下の 3） |
| J-CN8 | nit | `docs/i18n/GLOSSARY.md` の 54〜56 行付近 | 振替出勤日の訳語が 10 の言語で初めて店の文に出たが、GLOSSARY に行が無い | 判定の案の語は、11 のフォルダの 3 行目と SUPPORT.en の S.h.1 の字と全部同じ（機械で照らした） | **直した**: §2 の「振替の休み」の行の下に「振替出勤日」の行を足した（ja の欄に、店の文と SUPPORT の語でアプリは字を出さないこと、pt-PT・es-ES も同じ字であることを書いた） |
| J-CN9 | nit | `back/store-1_4_3-en.md` の「1.4.3 の追加」の「機械で照らしたこと」 | fr-FR を「1,367 字」と書いているが、L-9 の数え方では 1,366 字 | L-9 の `store_text`（末尾の改行 1 つを除く）で数えて 1,366 | **直した**: 「1,366 字（L-9 の数え方。末尾の改行 1 つを除く。初めは 1,367 字と書いていたのを、判定の J-CN9 で直しの役が直した）」 |

#### 判定の後に替えた字（2 回目の逆翻訳と判定）

替えた後の字だけから、直しの役が訳し戻しました（各ファイルの「2 回目」。上の「直し」の断りのとおり弱い形）。判定は同じ Claude の 2 つの見方です。**意味**: 逆翻訳と訳の字を、日本語の元（`docs/store/source-ja/whatsnew.txt` の 3 行目、`docs/SUPPORT.md` の同じ文）と照らす。**語と事実**: 国の名前をアプリの国の行の名前（この Mac の `Locale.localizedString(forRegionCode: "CN")`）と、注の語をアプリの `settings.holidays.note.beforeNotice` の各言語の字と、版の印を同じページのほかの印と、振替出勤日の語を GLOSSARY の新しい行と機械で照らす。

| # | id | 元の日本語 | 前の訳 | 新しい訳 | 逆翻訳（2 回目） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.4.3.WCN.zh-Hant | ・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。 | • 中國 2027 年的假日和補班日已依國務院辦公廳 2026 年 11 月 5 日發布的通知更新（先前為公告前的推估）。 | • 中國大陸 2027 年的假日和補班日已依國務院辦公廳 2026 年 11 月 5 日發布的通知更新（先前為公告前的推估）。 | ・中国大陸の 2027 年の休日と補いの出勤日（補班日）は、国務院弁公庁が 2026 年 11 月 5 日に出した通知に従って更新されました（それより前は公告の前の推計でした）。 | ○ | ○ | J-CN1。頭の「中國」を、アプリの祝日の国の行に出る名前（`Locale.localizedString(forRegionCode: "CN")` の zh-Hant「中國大陸」）と同じ字にした。国務院弁公庁の通知は大陸だけの取り決めで、香港・マカオの店頭で自分の地域を含むとは読めなくなった。日本語の元の「中国」は、日本の読み手には大陸の国の名前で、意味は変わらない。括弧の「公告」は替えていない（J-CN4。アプリの注 `settings.holidays.note.beforeNotice` の「%@ 年為公告前的推估」と同じ字）。L-9 357 → 359 |
| 2 | 1.4.3.WCN.en-US | ・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。 | • China's holidays and substitute working days for 2027 now follow the Chinese government's announcement of November 5, 2026 (until now, 2027 was an estimate made before the announcement). | • China's holidays and substitute working days for 2027 now follow the Chinese government's announcement of November 5, 2026 (previously, 2027 was an estimate made before the announcement). | ・中国の 2027 年の祝日と代わりの勤務日（substitute working days）は、今は、2026 年 11 月 5 日の中国政府の発表に従います（以前は、2027 年は発表の前に作った見積もりでした）。 | ○ | ○ | J-CN5。「now」と「until now」が 1 文に並ぶ形が無くなった。日本語の元の「これまでは」に当たる。en-GB・en-AU・en-CA は写しなので同じ字になる。L-9 1,108 → 1,109 |
| 3 | 1.4.3.WCN.de-DE | ・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。 | • Die Feiertage und Ersatzarbeitstage in China für 2027 richten sich jetzt nach der Bekanntgabe der chinesischen Regierung vom 5. November 2026 (bisher war 2027 vor der Bekanntgabe geschätzt). | • Die Feiertage und Ersatzarbeitstage in China für 2027 richten sich jetzt nach der Bekanntgabe der chinesischen Regierung vom 5. November 2026 (bisher waren die Tage für 2027 vor der Bekanntgabe geschätzt). | ・中国の 2027 年の祝日と代わりの労働日（Ersatzarbeitstage）は、今は、2026 年 11 月 5 日の中国政府の発表に従っています（これまで、2027 年の日は、発表の前に見積もられていました）。 | ○ | ○ | J-CN7（判定の案の字のまま）。年そのものが「geschätzt」の主語になる形が無くなった。「die Tage für 2027」は前の Feiertage und Ersatzarbeitstage を受ける。日本語の元の括弧も主語を言っていないので、足した事実は無い。「vor der Bekanntgabe geschätzt」はアプリの注の de と同じ語のまま。L-9 1,254 → 1,269 |
| 4 | 1.4.3.WCN.es-MX | ・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。 | • Los días festivos y los días laborables de recuperación de China en 2027 ahora se ajustan al anuncio del gobierno chino del 5 de noviembre de 2026 (hasta ahora, 2027 era una estimación previa al anuncio). | • Los días festivos y los días laborables de recuperación de China en 2027 ahora se ajustan al anuncio del Gobierno chino del 5 de noviembre de 2026 (antes, 2027 era una estimación previa al anuncio). | ・中国の 2027 年の祝日と取り戻しの労働日（días laborables de recuperación）は、今は、2026 年 11 月 5 日の中国政府の発表に合わせてあります（以前は、2027 年は発表の前の見積もりでした）。 | ○ | ○ | J-CN6（国の政府を指す大文字の Gobierno。RAE・FundéuRAE の書き方）と J-CN5（「ahora … hasta ahora」の重なりが無くなった。「antes」は文の中で 1 回だけ）。L-9 1,210 → 1,204 |
| 5 | 1.4.3.WCN.es-ES | ・中国の 2027 年の祝日と振替出勤日を、中国政府の発表（2026 年 11 月 5 日）どおりにしました（これまでは発表前の推定でした）。 | • Los días festivos y los días laborables de recuperación de China en 2027 ahora se ajustan al anuncio del gobierno chino del 5 de noviembre de 2026 (hasta ahora, 2027 era una estimación previa al anuncio). | • Los días festivos y los días laborables de recuperación de China en 2027 ahora se ajustan al anuncio del Gobierno chino del 5 de noviembre de 2026 (antes, 2027 era una estimación previa al anuncio). | ・中国の 2027 年の祝日と取り戻しの労働日（días laborables de recuperación）は、今は、2026 年 11 月 5 日の中国政府の発表に合わせてあります（以前は、2027 年は発表の前の見積もりでした）。 | ○ | ○ | es-MX と 1 字も同じ（機械で照らした）。L-9 1,214 → 1,208 |
| 6 | S.h.1 | 中国の 2027 年の休みと振替出勤日は、python-holidays にまだ入っていないため、中国政府の発表（2026 年 11 月 5 日）から加えています（1.4.3 から）。 | China's days off and substitute working days for 2027 were added from the Chinese government's announcement of November 5, 2026, because python-holidays does not have them yet. | China's days off and substitute working days for 2027 were added from the Chinese government's announcement of November 5, 2026, because python-holidays does not have them yet (from version 1.4.3). | 中国の 2027 年の休みの日（days off）と代わりの勤務日（substitute working days）は、python-holidays がまだそれらを持っていないので、2026 年 11 月 5 日の中国政府の発表から足されました（バージョン 1.4.3 から）。 | ○ | ○ | J-CN2。同じページのほかの版の印（SUPPORT.en の 156・178・222 行の「(from version 1.4.3)」「(from version 1.4.1)」）と同じ形。1.4.2 以前の端末では 2027 年がまだ推定の注のままなので、古い版の人が読んでも食い違わない。中国の 2027 年のデータは r143 の 8df825b で入り、1.4.3 から出る |
| 7 | SUPPORT.md の「日本以外の祝日について」の python-holidays の点の 3 文目（日本語の元そのものを替えた） | 前の字「…中国政府の発表（2026 年 11 月 5 日）から加えています。」→ 新しい字「…中国政府の発表（2026 年 11 月 5 日）から加えています（1.4.3 から）。」 | — | —（英語は上の 6） | （元の文なので訳し戻さない） | — | ○ | J-CN2。SUPPORT.md の 151 行などの「（1.4.3 から）」と同じ形。前の 2 文と、注の例（2028 年は発表前の推定）は替えていない |

- **結果**: 訳の 5 行と英語の 1 文で、意味 ○ 6、語と事実 ○ 6、× 0・△ 0。日本語の 1 文は同じページの版の印と照らして ○。

#### 全部の表（判定の行）

「判定 J」の列は、渡された判定の報告の行ごとの字です。「最後」の ○ は、x と should の指摘が無いか直した行で、nit を直していない行はそう書きました。

| id | 判定 J | 判定の後 | 最後 |
| --- | --- | --- | --- |
| 1.4.3.WCN.en-US | ○（nit J-CN5） | **替えた** | ○（2 回目。上の 2） |
| 1.4.3.WCN.de-DE | ○（nit J-CN7） | **替えた** | ○（2 回目。上の 3） |
| 1.4.3.WCN.es-ES | ○（nit J-CN5・J-CN6） | **替えた** | ○（2 回目。上の 5） |
| 1.4.3.WCN.es-MX | ○（nit J-CN5・J-CN6。es-ES と同じ字で問題なし） | **替えた** | ○（2 回目。上の 4） |
| 1.4.3.WCN.fr-FR | ○ | 替えない | ○ |
| 1.4.3.WCN.it | ○ | 替えない | ○ |
| 1.4.3.WCN.ko | ○ | 替えない | ○ |
| 1.4.3.WCN.pt-BR | ○（nit J-CN5） | 替えない（上の J-CN5 の理由） | ○（nit は記録） |
| 1.4.3.WCN.pt-PT | ○ | 替えない | ○ |
| 1.4.3.WCN.zh-Hans | ○（nit J-CN4） | 替えない | ○（nit は記録） |
| 1.4.3.WCN.zh-Hant | △（should J-CN1、nit J-CN4） | **替えた**（J-CN1。J-CN4 は替えない） | ○（2 回目。上の 1。nit は記録） |
| S.h.1（SUPPORT.en の 249 行と SUPPORT.md の 244 行の日英） | △（should J-CN2。日英の意味は一致） | **替えた**（日英とも） | ○（2 回目。上の 6・7） |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | ○（`locales.json` の `copyOf` でフォルダは無く、決まりどおり） | en-US の字に従って替わる | ○ |
| ja・source-ja の新しい点 | ○（同じ字） | 替えない | ○ |

#### 機械で照らしたこと

この段の Claude が、python と swift で照らしました（スクラッチの使い捨てのスクリプト）。

- 国の名前: この Mac の `Locale(identifier:).localizedString(forRegionCode: "CN")` は zh-Hant「中國大陸」、zh-Hans「中国大陆」、ja「中国本土」、en「China mainland」、ko「중국 본토」、fr「Chine continentale」、de「China, Festland」、es・pt-BR・pt-PT「China continental」、it「Cina continentale」。zh-Hant の 3 行目の頭はこの字と同じ。
- 新機能の文: 替えた 5 つのファイル（en-US・de-DE・es-MX・es-ES・zh-Hant）の差は 3 行目だけ（`git diff -U0` の範囲が 5 つとも `-3 +3`）。ほかの 6 つのフォルダと ja・source-ja は 1 バイトも替えていない。es-MX と es-ES の 3 行目は 1 字も同じ。
- 振替出勤日の語: GLOSSARY の新しい行の 9 つの語が、11 のフォルダの 3 行目（pt-PT は pt の欄、es-ES は es の欄）と SUPPORT.en の S.h.1 に全部ある。
- 版の印: SUPPORT.en の「(from version 1.4.3)」は 156・222 行と、SUPPORT.md の「（1.4.3 から）」は 151 行と同じ形。
- 注の語: アプリの `settings.holidays.note.beforeNotice` は zh-Hant「%@ 年為公告前的推估」、zh-Hans「%@ 年为公告前的推算」、de「%@ geschätzt vor der Bekanntgabe」（J-CN4・J-CN7 の確かめ）。
- `locales.json` は直した後も JSON として読める（L-9 もこの表を読んで ok）。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

#### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 357 | 980 |
| `source-ja/whatsnew.txt` | 402 | 1,103 |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 1,109（判定の前は 1,108） | 1,126 |
| `zh-Hans/whatsnew.txt` | 360 | 973 |
| `zh-Hant/whatsnew.txt` | 359（判定の前は 357） | 970 |
| `ko/whatsnew.txt` | 516 | 1,205 |
| `fr-FR/whatsnew.txt`（fr-CA も） | 1,366 | 1,467 |
| `de-DE/whatsnew.txt` | 1,269（判定の前は 1,254） | 1,306 |
| `it/whatsnew.txt` | 1,283 | 1,327 |
| `pt-BR/whatsnew.txt` | 1,185 | 1,241 |
| `pt-PT/whatsnew.txt` | 1,177 | 1,231 |
| `es-MX/whatsnew.txt` | 1,204（判定の前は 1,210） | 1,252 |
| `es-ES/whatsnew.txt` | 1,208（判定の前は 1,214） | 1,256 |
| `review-note.txt`（上限 4,000 バイト） | 替えていない | 3,789 |

いちばん長い fr-FR（fr-CA も）でも 2,634 字残ります。

#### lint

この段の字を入れた後の枝 `r143-w-d2c` の木で、`tools/l10n/lint.py`（L-1〜L-14。L-9 は「ok: 12 locales, the URLs on the English side」）・`build.py --check`・`baseline.py --check` は 3 つとも終了 0 です（L-12 の警告 58 件は前からのアプリの字の幅の目安だけで、この段の文はアプリの文字列ではない）。凍結の表（`tools/compat10/DATA_1_1.sha256`、20 行）は `shasum -a 256 -c` で 20 行とも OK です。SUPPORT の Web のページ（Web の枝 `r143-legal`）はこのリポジトリには無く、リードの段です。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- 無し（この段の 12 行と、判定の後に替えた 6 文）。ただし 6 文の 2 回目は、直した Claude が訳し戻した弱い形です。別の Claude の 2 回目が要るとリードが決めたときは、`1.4.3.WCN.<zh-Hant・en-US・de-DE・es-MX・es-ES>（2 回目）` と `S.h.1（2 回目）` の id と訳の列だけを渡せます。
- リードが決める物: zh-Hans の「中国」をアプリの国の行の「中国大陆」にそろえるか（J-CN1 の残り。替えたらその 1 行を R にかける）、審査メモに中国の 2027 年の文を入れるか（3,789 バイトで上限に近い。今は入れていない）、PROPOSALS §1.1・§1.3 の字数（3 つの点のときの字のまま。今の字は §6.3）。
- Web の SUPPORT（`r143-legal`）に同じ 1 文と「（1.4.3 から）」「(from version 1.4.3)」を入れるのはリードの段です。本人の確認ページでは、新しい点の 16 ロケールを替えた後の字で見せます。
- 年が 1.4.4 に遅れても、この点（3 つ目）と SUPPORT の 1 文は替わりません（年のページの話ではないため）。

## 21. 1.4.4 の店と Web の文（新機能の文・審査メモの 1.4.4 の段・SUPPORT 日英、2026-11-30）

元は契約の第 2 版 §7.2〜§7.4（[R1_4_4_CONTRACT.md](../R1_4_4_CONTRACT.md)）と、本人の 2026-11-30 12:14 からの言葉（月と年のページで、手書きしても枠を広げない。記録 [R1_4_4.md](../R1_4_4.md)）です。本人の 8 つの問い（契約 §0.4）の答えはまだ無いので、文は全部、既定（はみ出した字はそのまま見せる案 A・予定では今までどおり広がる・前に広がった行の字は重ねて見せる・メモ欄は今のまま・PDF に出す・設定は付けない・版は 1.4.4）の形です。替わった文は 3 つの所にあります。(1) 新機能の文の 3 つの点（`docs/store/source-ja/whatsnew.txt`。契約 §7.2 の `>` の行から機械で写し、3 か所に字を足した。「やメモ欄」「終日の」は W、1 つ目の点の最後の括弧は判定の後。3 つ目の点は K-8 の文の 1.4.4 の形で、1 文目と 2 文目の出だし「古い版では」は 1.4.3 の 4 つ目の点と同じ字。訳についての 1 行は 1.4.3 と同じ字で、18 の判定が今も有効）。(2) 審査メモの「What is new in 1.4.4」の 1〜3（`docs/store/review-note.txt`。3 は 1.4.3 の 4 と番号のほかは同じ字）と、日本語の要約の 1.4.4 の文。(3) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい FAQ「月と年のページで、マスからはみ出して書くと？」、となりのページへ続けて書く FAQ の月の最後の点、版の FAQ の 1 段落、既知の制限の「マスをまたぐ手書き」の 1 文。アプリの字は 1 字も替えていません（契約 §7.1。`tools/l10n` と `Localizable.xcstrings` に差は無い）。

- **訳**: D2 の役 W が、新機能の文の 11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt`、審査メモ、SUPPORT 日英、GLOSSARY §8、字の選び [PROPOSALS_1_4_4.md](../store/PROPOSALS_1_4_4.md) を書きました（枝 `r144-w-d2` の 2cff4ec。手元だけ）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。アプリの語は r144 の 123987d の各言語の訳の字です（マスは `onboarding.dayPageTap`・`settings.weekStart.confirm.message.*`、メモ欄は `toast.growthCap`、予定は GLOSSARY §2、終日の予定は各言語の `description.txt` の 8 行目）。
- **元を見ない逆翻訳（1 回目、66 行）**: D2 の R が、日本語の元・契約・GLOSSARY・PROPOSALS・README・locales.json・記録・アプリの字を開かずに訳し戻しました（202cc9c）。10 の訳の 3 つの点の 30 行は [docs/i18n/back/store-1_4_4.md](back/store-1_4_4.md)、英語の 36 行（新機能の文 4・審査メモの 1.4.4 の段 5・SUPPORT.en の新しい FAQ の 21 文と替わった文・足した文 6）は [docs/i18n/back/store-1_4_4-en.md](back/store-1_4_4-en.md) です。
- **元を見ない逆翻訳として弱い物（判定の F7）**: R は、役への指示の文で 1.4.4 の中身の要点（手書きで行が伸びない・マスを越えて書いたものは書いた所に出る・予定では今も行が高くなる・古い版の端末では今も行が伸びる・PDF の変更は契約のとおり）を先に知り、1.4.3 の逆翻訳で「メモ欄」の語も知っていました（R が各ファイルの頭に書いている）。だから、新機能の文の 1 つ目の点の 1 文目と 3 文目、2 つ目の点、3 つ目の点の 2 文目、SUPPORT.en の事実の文、notes area などを「メモ欄」と訳し戻した所、3 つ目の点の 1 文目（＊。1.4.3 と同じ字）は、元を見ない逆翻訳として弱い物です。判定 J は、その行も訳の字そのものを日本語の元とアプリの字と照らして ○ にしました。やり直しは要らない、というのが判定の見方です。
- **判定**: 判定の役 J の報告（行ごとの ○・△ と、指摘 F1〜F8。所・中身・直し方と、重さ x・should・nit）を、ワークフローがこの節の直しの役に渡しました。行は R の 66 行に、審査メモの日本語の要約（RN144.ja）と新しい FAQ の見出し（S.c.title）を足した 68 行で、**68 行とも ○ です（△ 0・× 0）**。**指摘は x 0・should 1（F1）・nit 7（F2〜F8）です。** J の照らした物は、日本語の元、契約（§0・§3.2・§3.5・§3.9・§7）、アプリのコード（`MonthLayoutEngine.shownChipCount`、`PaperGrowth.drop` の `.outsidePaper`、P の a0727b7 の `gridMemoBottom`）、アプリの字（`onboarding.dayPageTap`・`toast.growthCap`・`allday.column.spoken`・`export.pdf.title`・`toolbar.tool.lasso`）、各言語の `description.txt` です（報告の中身から読んだ物）。この版の判定は J の 1 役です（1.4.3 の 20 は J と T の 2 役）。
- **直し**: 直しの役（W をもう一度した、この節を書いた Claude）が、should の F1 と、nit のうち小さく直せる物（F2・F3・F4・F5）を直し、残りの nit（F6・F8）は理由を書いて直していません。F7 はこの節の頭（上の点）に書きました。判定の後に替えた訳の 13 行（新機能の文の 1 つ目の点の 11 行・審査メモの 1b・SUPPORT.en の S.c.5b）は、直しの役が替えた後の字だけから訳し戻しました（2026-11-30 18:55〜 JST、`back/store-1_4_4.md`・`back/store-1_4_4-en.md` の最後の節「2 回目」）。**この Claude は直す前に日本語の元と 1 回目の逆翻訳と指摘を読み、足した括弧の訳も自分で書いているので、2 回目は 1 回目の R より弱い、元を見ない逆翻訳です**（18.x・20 と同じ形。この作業の場には別の Claude を立てる道具がありませんでした）。2 回目の判定も、同じ Claude が意味と、語と事実の 2 つの見方で行いました。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 J | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- |
| 新機能の文の 3 つの点（10 の訳） | 30 | ○ 30。should 1（F1。1 つ目の点の 10 行）・nit F5（it の 1 つ目の点）・F6（fr-FR・it・es-MX・es-ES の 2 つ目の点）・F8 (a)（3 つ目の点） | 10（1 つ目の点の最後の括弧。it は 2 文目の 1 語も） | × 0（替えた 10 行は 2 回目で ○） |
| 新機能の文（en-US。3 つの点と訳についての 1 行） | 4 | ○ 4。should 1（F1）・nit F4（1 つ目の点） | 1（1 つ目の点の 3 文目の頭と括弧） | × 0（2 回目で ○） |
| 審査メモの 1.4.4 の段（1a・1b・1c・2・3）と日本語の要約（RN144.ja） | 6 | ○ 6。nit F2（1b） | 英語 1（1b の括弧）と日本語の要約の 1 文 | × 0（1b は 2 回目で ○。要約は日本語の元なので事実と照らした） |
| SUPPORT.en の新しい FAQ（見出し 1 と 21 文） | 22 | ○ 22。nit F3（S.c.5b） | 1（S.c.5b の括弧。SUPPORT.md の同じ括弧も） | × 0（2 回目で ○） |
| SUPPORT.en の替えた文・足した文（S.m6a・S.m6c・S.m6d・S.v.2a・S.v.2b・S.l.4） | 6 | ○ 6 | 0 | ○ |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | —（`copyOf` でフォルダは無い） | en-US・fr-FR の字に従って替わる | ○ |
| ja・source-ja | — | —（F1 の直し方の字） | 1（1 つ目の点の最後の括弧） | ○（契約 §0.1・§3.5 と照らした） |
| 文書（逆翻訳のファイルの頭・GLOSSARY §8・README・PROPOSALS・locales.json） | — | nit F7 | GLOSSARY §8 の 5 行目の注と 13・14 行目・「決めたこと」1 点・「確かめていないこと」2 点・頭の段落、README の 3 か所、PROPOSALS §1〜§3・§6、`locales.json` の ja の `whatsnewSource`、逆翻訳の 2 つのファイルの頭の追記と「2 回目」 | — |
| **計** | **68** | **○ 68・x 0・should 1・nit 7** | **訳 13 行（1 つ目の点 11・1b・S.c.5b）と日本語 3 か所（ja・source-ja の括弧、審査メモの要約の 1 文、SUPPORT.md の 1 つの括弧）** | **× 0** |

**× は 0 です。** 判定の後に替えた訳の 13 行は、2 回目の逆翻訳と判定で 13 行とも ○ です（下の「判定の後に替えた字」）。日本語で替えたのは元の文の 3 か所（訳し戻す物ではない）で、契約 §0.1・§0.2・§3.5 の事実と照らしました。2 つ目と 3 つ目の点、1 つ目の点の 1 文目と 2 文目（it は 1 文目）、審査メモの 1a・1c・2・3、SUPPORT.en のほかの文は 1 字も替えていないので、1 回目の逆翻訳のままです。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| F1 | should | 新機能の文の 1 つ目の点の 3 文目（ja・source-ja と 11 のフォルダ。en-GB・en-AU・en-CA・fr-CA も写しで同じ） | 「マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます」が、月と年の両方について例外なしに言い切っている。けれど年のページの 31 日の行（1・3・5・7・8・10・12 月の 7 つのマス）の下の端は紙の下の端で、そこより下に書いた所は描かれず、線の真ん中が紙の外ならペンを離したときに捨てられる。1.4.3 までは行が広がって残ったので、1.4.4 で悪くなる所で、店の文がその逆を言うことになる（R の気づき 1）。PROPOSALS §1.1 は SUPPORT だけに書くと決めていたが、言い過ぎに当たる | 契約 §0.1（年の 31 日の行の下の端は紙の下の端。1.4.4 からはそこより下は画面にも PDF にも出ない）・§0.2・§0.6・§3.5 の 2（`.outsidePaper`、R4 の計算）。年のマスは Pro 13 の縦で約 7 mm（§0.6）で、31 日に書いて下へはみ出すことは十分ありうる | **直した**（判定の字のまま。点の数は 3 のまま、0h-22）: ja・source-ja「…下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。」。en-US は判定の案を、F4 の主語と SUPPORT.en の S.c.5a・5b の言い方にそろえて「(on year pages, the bottom of the row for the 31st is the bottom of the paper, and what you write below it does not appear)」にした。10 の訳は直しの役が GLOSSARY の語（§2 の年のページ・紙、§8 の行。新しい §8 の 13・14 行目）で訳した。11 行とも 2 回目で ○（下の 1〜11）。いちばん長い fr-FR でも 1,125 字で、4,000 字の下。**契約 §7.2 の字から離れる所が 3 つになった**ので、確認ページで本人に見せる（リードが契約の字を守ると決めたときは、括弧を外し、理由（SUPPORT の新しい FAQ の 5 つ目の点に書いたこと）をこの節に足す。判定の案のとおり） |
| F2 | nit | 審査メモの「What is new in 1.4.4」の 1 の 2 文目（RN144.1b） | F1 と同じく、年の 31 日の行の下が紙の外であることを書いていない。確かめ方（2）は月のページなので、審査の人が当たる見込みは低い | F1 を直したので、同じ事を言うのがそろう。4,000 バイトの上限まで 395 バイト残っていた | **直した**: 括弧を「(in a month's last week, the notes area; on a year page, the row for the 31st ends at the bottom of the paper, and nothing below it appears)」にした。判定の案の「…below the row for the 31st, the bottom of the paper」は、the bottom of the paper が 31 日の言い換えとも読めるので、「ends at」の形にした（+100 バイト）。日本語の要約にも「年の 31 日の行より下は紙の外で見えません。」の 1 文を足した（+61 バイト。要約が 1 の中身と同じであるため）。3,766 バイト（234 バイト残る）。英語は 2 回目で ○（下の 12）。契約 §7.3 の英語から替えた所は 1 つのまま（1 の 2 文目の括弧。前半は W、後半はこの直し） |
| F3 | nit | `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい FAQ の 5 つ目の点の括弧（S.c.5b） | 「その線ごと消えます」／the whole stroke disappears は、すぐ後の点や前の点の「消えてはいません」／it has not been deleted と並ぶので、隠れただけとも読める（R の気づき 2）。契約 §3.5 の 2 では、この線は `.outsidePaper` で捨てられて保存されない（§0.2 は「残りません」） | `PaperGrowth.drop` の `.outsidePaper`（契約 §3.5 の 2）。↶ で戻せるかは確かめていない | **直した**（判定の字のまま）: ja「（線の真ん中が紙より下にあると、書き終えたときに、その線ごと消えて、残りません）」、en「(if the middle of a stroke is below the paper, the whole stroke disappears when you finish writing it and is not kept)」。↶ のことは書いていない。en は 2 回目で ○（下の 13） |
| F4 | nit | `en-US/whatsnew.txt` の 1 つ目の点の 2 文目と 3 文目 | 2 文目（書いたことで字が動かない）と 3 文目（はみ出して書いた所）の主語がどちらも Writing で、続けて読むと同じ物に見える（W も PROPOSALS §1.2 で気づいていた） | SUPPORT.en の同じ中身は The part you write past a cell | **直した**: 3 文目の頭を「What you write past a cell appears where you wrote it, …」にした（F1 の括弧はその後ろ）。en-GB・en-AU・en-CA も同じ字になる。GLOSSARY §8 の 5 行目の en に注を足した。2 回目で ○（下の 1） |
| F5 | nit | `it/whatsnew.txt` の 1 つ目の点の 2 文目の括弧 | 「quando altri eventi rendono più alta una riga」の altri eventi は「ほかの予定」とも読め、元の「予定が増えて」と es・pt の más／mais eventos より少し弱い | PROPOSALS §1.2 の「予定が増えて」の行 | **直した**: 「quando più eventi rendono più alta una riga」。PROPOSALS §1.2 の行も直した。2 回目で ○（下の 7） |
| F6 | nit | fr-FR・it・es-MX・es-ES の 2 つ目の点（終日の予定） | tous les évènements sur la journée entière／tutti gli eventi di tutto il giorno／todos los eventos de todo el día は「その日の予定すべて」とも読め、時刻の予定（+n にまとまる）まで全部見えると取られる余地がある（R の気づき 3） | it・es はアプリの `allday.column.spoken` の字そのもの、fr は `description.txt` の 8 行目の字（アプリの札は Journée entière）。店の説明が 1.2 から同じ言い方をしている | **直さない**（判定のとおり記録だけ）。替えると店の説明（`description.txt`）と食い違う。替えるなら説明と一緒に後の版で |
| F7 | nit | `back/store-1_4_4.md`・`back/store-1_4_4-en.md` の頭 | R は役への指示の文で 1.4.4 の中身の要点を先に知り、1.4.3 の逆翻訳で「メモ欄」の語も知っていた。W1 の 1・3 文目、W2、W3 の 2 文目、SUPPORT.en の事実の文は、元を見ない逆翻訳として弱い | R が各ファイルの頭に正直に書いている | **この節の頭に「弱い物」として書いた**（判定の案のとおり）。判定は訳の字そのものを日本語の元とアプリの字と照らして ○。やり直しは要らない |
| F8 | nit | (a) 新機能の文の 3 つ目の点、(b) 新機能の文の全体（PDF）、(c) SUPPORT 日英の拡大・縮小の FAQ の「予定や手書きの多いページは下へスクロール」 | (a) 「古い版」の範囲を書かない（R の気づき 5）。(b) 新機能の文に PDF のことが無い（R の気づき 6）。(c) 「手書きの多いページ」が月と年にも当たるように読める（R の en の気づき 6） | (a) 1.3 からの K-8 の点と同じ書き方で、SUPPORT が「1.4.3 まで」と書く。(b) 0h-22 の 3 つの点の決め。月の PDF は利用者には今までどおり。年は F1 の括弧（画面に出ない所は PDF にも出ない）と SUPPORT の 7 つ目の点で足りる。(c) 月のメモ欄と週・日の自由メモは 1.4.4 でも手書きで伸び、すぐ前の新しい FAQ が月と年の行を言う（PROPOSALS §3.1 の W の理由） | **直さない**（3 つとも判定のとおり記録だけ） |

### R の気づきの扱い（上の表に無い物）

R の気づきは 2 つのファイルの最後にあります（直していない物を含めて、扱いをここに書きます）。

- `store-1_4_4.md` の 1 → F1（直した）。2（1 つ目の点の 2 文目の「だから」が en-US に無い）→ **替えない**。en-US の「Writing no longer makes characters move…」は、元の「書いたことで、字が…」の「書いたことで」をそのまま主語にした形で、むしろ元に近い（10 の訳の 因此・donc・daher・quindi・Assim・Así は、その因果を言い直した物で、判定は ○）。3 → F6。4（fr-FR の 2 文目の主語）→ 判定の行の注のとおり ○ で、替えない。5 → F8 (a)。6 → F8 (b)。
- `store-1_4_4-en.md` の 1 → F1・F2（直した）。2 → F3（直した）。3（S.c.6。1.4.4 の端末で紙の下の字を戻す道が書いていない）→ **替えない**。契約 §3.5 の 1 は「投げなわでも届かない見込み【推定】」で確かめていないので、書けるのは「1.4.3 までの端末では見えます」まで（判定の S.c.6 の行のとおり）。4（年の PDF が 1.4.4 からの変わりか）→ S.c.7b は「From version 1.4.4, …」で始まる FAQ の中の点なので、1.4.4 の見え方と読める。F8 (b) のとおり替えない。5（審査メモの確かめ方は月だけ・wait a second・Use Finger）→ **替えない**。2 は契約 §7.3 の字のまま。行が伸びるのはペンを離して 0.3 秒後（`InkCanvasView.settleDelay`）なので、「1 秒」と読んでも「少し」と読んでも確かめになる。Use Finger は同じメモの To test の段にある（PROPOSALS §2.1）。年の確かめ方の 1 文は足していない（足すならリードが決める。234 バイト残る）。6 → F8 (c)。7（event bars が新しい語、stroke と line）→ 判定の S.c.0c・S.c.3b の行のとおり ○ で、替えない（アプリの画面の名前ではない、平らな言い方）。
- S.m6c の R の注（1 枚ずつのときの「the grown part」）→ 判定の S.m6c の行のとおり ○（1 ページずつでは窓のそろえが無く、行は予定だけで決まる。契約 §3.2）で、替えない。

### 判定の後に替えた字（2 回目の逆翻訳と判定）

替えた後の字だけから、直しの役が訳し戻しました（`back/store-1_4_4.md`・`back/store-1_4_4-en.md` の「2 回目」。上の「直し」の断りのとおり弱い形）。判定は同じ Claude の 2 つの見方です。**意味**: 逆翻訳と訳の字を、日本語の元（`docs/store/source-ja/whatsnew.txt` の 1 つ目の点、審査メモの日本語の要約、`docs/SUPPORT.md` の同じ文）と照らす。**語と事実**: 括弧の語を GLOSSARY §2（年のページ・紙）と §8（行、新しい 13・14 行目）の字と機械で照らし、中身を契約（§0.1・§0.2・§3.5）と照らす。「前の訳」「新しい訳」の列は、替えた文から点の終わりまでを、ファイルから機械で写しました。

| # | id | 元の日本語 | 前の訳 | 新しい訳 | 逆翻訳（2 回目） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.4.4.W1.en-US | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Writing that goes past a cell appears where you wrote it, overlapping the cell below or the notes area. | What you write past a cell appears where you wrote it, overlapping the cell below or the notes area (on year pages, the bottom of the row for the 31st is the bottom of the paper, and what you write below it does not appear). | マスを越えて書いたものは、書いた所に出て、下のマスかメモ欄（notes area）に重なります（年のページでは、31 日の行の下の端が紙の下の端で、その下に書いたものは出ません）。 | ○ | ○ | F1・F4。year pages・paper は GLOSSARY §2、row は §8 の 2 行目、the bottom of the paper と What you write below it does not appear は SUPPORT.en の S.c.5a・5b と同じ言い方（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 765 → 886。en-GB・en-AU・en-CA も同じ字 |
| 2 | 1.4.4.W1.zh-Hans | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | 超出格子书写的部分会显示在书写的位置，与下方的格子或备忘栏重叠。 | 超出格子书写的部分会显示在书写的位置，与下方的格子或备忘栏重叠（在年页面上，31 日那一行的下边缘就是纸的边缘，在其下方书写的部分不会显示）。 | マスを越えて書いた部分は、書いた位置に表示され、下のマスかメモ欄（备忘栏）と重なります（年のページでは、31 日のその行の下の縁が、そのまま紙の縁で、その下に書いた部分は表示されません）。 | ○ | ○ | F1。年页面・纸は GLOSSARY §2、行は §8 の 2 行目。31 日は §7 の「12 月」と同じ空白の書き方（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 249 → 288 |
| 3 | 1.4.4.W1.zh-Hant | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | 超出格子書寫的部分會顯示在書寫的位置，與下方的格子或備忘欄重疊。 | 超出格子書寫的部分會顯示在書寫的位置，與下方的格子或備忘欄重疊（在年頁面上，31 日那一橫列的下邊緣就是紙的邊緣，在其下方書寫的部分不會顯示）。 | マスを越えて書いた部分は、書いた位置に表示され、下のマスかメモ欄（備忘欄）と重なります（年のページでは、31 日のその横の行の下の縁が、そのまま紙の縁で、その下に書いた部分は表示されません）。 | ○ | ○ | F1。年頁面・紙は GLOSSARY §2、橫列は §8 の 2 行目（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 253 → 293 |
| 4 | 1.4.4.W1.ko | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | 칸을 벗어나서 쓴 부분은 쓴 그대로 아래 칸이나 메모 칸에 겹쳐 보여요. | 칸을 벗어나서 쓴 부분은 쓴 그대로 아래 칸이나 메모 칸에 겹쳐 보여요(연 페이지에서는 31일 줄의 아래쪽 끝이 종이의 끝이라서, 그보다 아래에 쓴 부분은 보이지 않아요). | マスをはみ出して書いた部分は、書いたそのままで、下のマスかメモ欄（메모 칸）に重なって見えます（年のページでは、31 日の行の下の端が紙の端なので、それより下に書いた部分は見えません）。 | ○ | ○ | F1。연 페이지・종이は GLOSSARY §2、줄 は §8 の 2 行目（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 364 → 420 |
| 5 | 1.4.4.W1.fr-FR | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Ce que vous écrivez au-delà d’une case apparaît là où vous l’avez écrit, en chevauchant la case du dessous ou la zone de notes. | Ce que vous écrivez au-delà d’une case apparaît là où vous l’avez écrit, en chevauchant la case du dessous ou la zone de notes (sur les pages de l’année, le bas de la ligne du 31 est le bord du papier, et ce que vous écrivez en dessous n’apparaît pas). | マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（zone de notes）に重なります（年のページでは、31 日の行の下が紙の縁で、その下に書いたものは出ません）。 | ○ | ○ | F1。page(s) de l’année・papier は GLOSSARY §2、ligne は §8 の 2 行目（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 1,000 → 1,125 |
| 6 | 1.4.4.W1.de-DE | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Was Sie über ein Feld hinaus schreiben, erscheint dort, wo Sie es geschrieben haben, und überlappt das Feld darunter oder den Notizbereich. | Was Sie über ein Feld hinaus schreiben, erscheint dort, wo Sie es geschrieben haben, und überlappt das Feld darunter oder den Notizbereich (auf Jahresseiten endet das Papier am unteren Rand der Zeile für den 31., und was Sie darunter schreiben, erscheint nicht). | マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（Notizbereich）に重なります（年のページでは、紙は 31 日の行の下の縁で終わり、その下に書いたものは出ません）。 | ○ | ○ | F1。Jahresseite(n)・Papier は GLOSSARY §2、Zeile は §8 の 2 行目。「Zeile des 31. der Rand」の形を避けた（GLOSSARY §8 の「決めたこと」）（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 944 → 1,067 |
| 7 | 1.4.4.W1.it | 書いたことで、字が後から動いて割れて見えることは無くなります（予定が増えて行が広がったときは、これまでどおり少しずれることがあります）。マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Scrivere quindi non fa più spostare i caratteri in un secondo momento, facendoli apparire spezzati (come prima, possono spostarsi leggermente quando altri eventi rendono più alta una riga). Ciò che scrive oltre una casella compare dove l’ha scritto, sovrapposto alla casella sotto o all’area delle note. | Scrivere quindi non fa più spostare i caratteri in un secondo momento, facendoli apparire spezzati (come prima, possono spostarsi leggermente quando più eventi rendono più alta una riga). Ciò che scrive oltre una casella compare dove l’ha scritto, sovrapposto alla casella sotto o all’area delle note (nelle pagine dell’anno, il bordo inferiore della riga del 31 è il bordo della carta, e ciò che scrive sotto non compare). | だから、書くことで、字が後から動いて切れて見えることは、もうありません（前と同じように、より多くの予定が行を高くすると、少し動くことがあります）。マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（area delle note）に重なります（年のページでは、31 日の行の下の縁が紙（carta）の縁で、その下に書いたものは出ません）。 | ○ | ○ | F1・F5。2 文目の「più eventi」（より多くの予定）は元の「予定が増えて」に当たり、es・pt の más／mais eventos と同じ。pagina/e dell’anno・carta は GLOSSARY §2、riga は §8 の 2 行目。più eventi は F5（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 901 → 1,021 |
| 8 | 1.4.4.W1.pt-BR | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | O que você escrever além de uma célula aparece onde você escreveu, sobreposto à célula de baixo ou à área de notas. | O que você escrever além de uma célula aparece onde você escreveu, sobreposto à célula de baixo ou à área de notas (nas páginas do ano, a borda inferior da linha do dia 31 é a borda do papel, e o que você escrever abaixo dela não aparece). | マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（área de notas）に重なります（年のページでは、31 日の行の下の縁が紙の縁で、その下に書いたものは出ません）。 | ○ | ○ | F1。página(s) do ano・papel は GLOSSARY §2、linha は §8 の 2 行目（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 863 → 987 |
| 9 | 1.4.4.W1.pt-PT | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | O que escrever para além de uma célula aparece onde o escreveu, sobreposto à célula de baixo ou à área de notas. | O que escrever para além de uma célula aparece onde o escreveu, sobreposto à célula de baixo ou à área de notas (nas páginas do ano, o limite inferior da linha do dia 31 é o limite do papel, e o que escrever abaixo dele não aparece). | マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（área de notas）に重なります（年のページでは、31 日の行の下の限り（端）が紙の限り（端）で、その下に書いたものは出ません）。 | ○ | ○ | F1。pt-BR のアプリの語（página do ano・papel・linha）。端は pt-PT の書き方で limite（GLOSSARY §8 の 14 行目）（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 875 → 996 |
| 10 | 1.4.4.W1.es-MX | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Lo que escriba más allá de una casilla aparece donde lo escribió, superpuesto a la casilla de abajo o a la zona de notas. | Lo que escriba más allá de una casilla aparece donde lo escribió, superpuesto a la casilla de abajo o a la zona de notas (en las páginas del año, el borde inferior de la fila del día 31 es el borde del papel, y lo que escriba debajo no aparece). | マスを越えて書いたものは、書いた所に出て、下のマスかメモの欄（zona de notas）に重なります（年のページでは、31 日の行の下の縁が紙の縁で、その下に書いたものは出ません）。 | ○ | ○ | F1。página(s) del año・papel は GLOSSARY §2、fila は §8 の 2 行目（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 882 → 1,006 |
| 11 | 1.4.4.W1.es-ES | マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。 | Lo que escriba más allá de una casilla aparece donde lo ha escrito, superpuesto a la casilla de abajo o a la zona de notas. | Lo que escriba más allá de una casilla aparece donde lo ha escrito, superpuesto a la casilla de abajo o a la zona de notas (en las páginas del año, el borde inferior de la fila del día 31 es el borde del papel, y lo que escriba debajo no aparece). | （es-MX と同じ） | ○ | ○ | F1。es-MX と括弧は 1 字も同じ（違いは 1 回目からの lo ha escrito だけ。機械で照らした）（機械で照らした）。括弧は、年のページでは 31 日の行の下の端が紙の端で、その下に書いた所は出ない、と元と同じに読める。どの月の 31 日かを言わないのも元と同じ（31 日の行の全部）。L-9 885 → 1,009 |
| 12 | RN144.1b | （要約）月と年のページで、手書きしても行の高さが広がらなくなりました（はみ出した所は下のマスやメモ欄に重なって見えます。 | Writing that goes past the bottom of a cell stays where it was written and overlaps the cell below (in a month's last week, the notes area). | Writing that goes past the bottom of a cell stays where it was written and overlaps the cell below (in a month's last week, the notes area; on a year page, the row for the 31st ends at the bottom of the paper, and nothing below it appears). | マスの下の端を越えて書いたものは、書いた所にとどまり、下のマスに重なります（月の最後の週では、メモ欄に。年のページでは、31 日の行は紙の下の端で終わり、その下には何も出ません）。 | ○ | ○ | F2。括弧の後半は新機能の文の 1 つ目の点の括弧（F1）と同じ事。the row for the 31st は GLOSSARY §8 の 13 行目、the bottom of the paper は 14 行目。日本語の要約は下の 15 で同じ事を足した。+100 バイト |
| 13 | S.c.5b | そこより下に書いた所は見えません（線の真ん中が紙より下にあると、書き終えたときに、その線ごと消えて、残りません）。 | What you write below it does not appear (if the middle of a stroke is below the paper, the whole stroke disappears when you finish writing it). | What you write below it does not appear (if the middle of a stroke is below the paper, the whole stroke disappears when you finish writing it and is not kept). | それより下に書いたものは出ません（線の真ん中が紙より下にあると、書き終えたときに、その線が丸ごと消え、残されません）。 | ○ | ○ | F3。「is not kept」（残らない）で、すぐ前後の点の「it has not been deleted」（消えてはいません）と書き分けが付いた。捨てられて保存されないのは契約 §3.5 の 2（`.outsidePaper`）。↶ のことは書いていない（確かめていない） |
| 14 | ja・source-ja の 1 つ目の点の 3 文目（日本語の元そのものを替えた） | 前の字「…下のマスやメモ欄に重なって見えます。」→ 新しい字「マスからはみ出して書いた所は、書いたとおりに下のマスやメモ欄に重なって見えます（年のページは、31 日の行の下の端が紙の端で、そこより下に書いた所は見えません）。」 | — | —（訳は上の 1〜11） | （元の文なので訳し戻さない） | — | ○ | F1（判定の字のまま）。契約 §0.1「年の 31 日の行の下の端は、紙の下の端です。1.4.4 からは、そこより下は画面にも PDF にも出ません」、§3.5 と同じ事。契約 §7.2 の字との違いは 3 つの挿入だけ（機械で照らした）。L-9 ja 277 → 318、source-ja 322 → 363 |
| 15 | 審査メモの日本語の要約の 1 文目（RN144.ja。日本語の元そのものを替えた） | 前の字「月と年のページで、手書きしても行の高さが広がらなくなりました（はみ出した所は下のマスやメモ欄に重なって見えます。」→ 新しい字「月と年のページで、手書きしても行の高さが広がらなくなりました（はみ出した所は下のマスやメモ欄に重なって見えます。」 | — | —（英語は上の 12） | （元の文なので訳し戻さない） | — | ○ | F2 に合わせて足した。要約の中身が 1 の中身（下のマスやメモ欄・年の 31 日の下・予定では広がる）と同じになる。ほかの文（データ・購入・年齢区分は同じ…）は替えていない。+61 バイト |
| 16 | SUPPORT.md の新しい FAQ の 5 つ目の点の括弧（日本語の元そのものを替えた） | 前の字「そこより下に書いた所は見えません（線の真ん中が紙より下にあると、書き終えたときに、その線ごと消えます）。」→ 新しい字「そこより下に書いた所は見えません（線の真ん中が紙より下にあると、書き終えたときに、その線ごと消えて、残りません）。」 | — | —（英語は上の 13） | （元の文なので訳し戻さない） | — | ○ | F3（判定の字のまま）。契約 §0.2「残りません」と同じ言い方になった |

- **結果**: 訳の 13 行で、意味 ○ 13、語と事実 ○ 13、× 0・△ 0。日本語の 3 か所は契約の事実と照らして ○。
- **GLOSSARY・README・PROPOSALS・locales.json**: 店の文の字のほかに、GLOSSARY の頭の段落（§8 の語に「31 日の行・紙の端」）と §8 の 5 行目の en の注（F4）・13 行目（31 日の行）・14 行目（紙の端）・「決めたこと」の 1 点・「確かめていないこと」の 2 点、`docs/store/README.md` の `ja/` の行と新機能の文の表の 1.4.4 の行（3 か所の字・字数・この節）と審査メモの「1.4.4 から」の段（バイト・括弧・要約・残り 234 バイト）、PROPOSALS_1_4_4 の §1.1（(c) の行・字数・書かなかったこと）・§1.2（予定が増えて・はみ出して書いた所・括弧の行・en の主語）・§1.3（字数）・§2・§2.1（(a) の後半）・§3.1（F3）・§6、`locales.json` の ja の `whatsnewSource`（3 か所目の字）を直した。


### 元を見ない逆翻訳がまだの物

- 無し（この節の 68 行と、判定の後に替えた 13 行）。ただし 13 行の 2 回目は、直した Claude が訳し戻した弱い形です。別の Claude の 2 回目が要るとリードが決めたときは、`1.4.4.W1.<11 のロケール>（2 回目）`・`RN144.1b（2 回目）`・`S.c.5b（2 回目）` の id と「訳」の列だけを渡せます。
- 判定の後に足した括弧の語（GLOSSARY §8 の 13・14 行目）は、1 回目の R を通っていません（2 回目だけ）。

### リードが決める物

- **F1 の括弧を残すか**: 契約 §7.2 の字から離れる所が 3 つになりました（「やメモ欄」「終日の」と、F1 の括弧）。本人の確認ページで、16 ロケールを判定の後の字で見せ、契約の字との違い（3 つの挿入）を書き添えてください。契約の字を守ると決めたときは、16 ロケールの括弧（と審査メモの 1b の後半・要約の 1 文）を外し、理由（SUPPORT の新しい FAQ の 5 つ目の点に書いたこと）をこの節に足します（判定の案）。
- 審査メモに年の確かめ方の 1 文を足すか（足していない。234 バイト残る）。
- F6 の終日の予定の言い方を、店の説明（`description.txt`）と一緒に替えるか（今は替えない）。
- Web の枝 `r144-legal` への SUPPORT 日英の写し（F3 の括弧を含む）と、`README.md`（ルート）・`docs/DESIGN.md`・`docs/M7_PLAN.md` の直し、審査メモのバイト数を記録 `docs/R1_4_4.md` に書くこと（契約 §7.3〜§7.5）。この段は `docs/` の店の文・SUPPORT・GLOSSARY・逆翻訳・この節だけを替えました。
- 本人の 8 つの問いの答えが既定と違うときに替わる文は [PROPOSALS_1_4_4.md](../store/PROPOSALS_1_4_4.md) §5 のとおり（問い 1 で B なら、1 つ目の点の 3 文目は括弧ごと書き直す）。F1 の括弧の事実（年の紙は広げない）は 0h-11 の決めで、8 つの問いでは替わりません。

### 全部の表（68 行）

逆翻訳の字と R の注は、10 の訳が [docs/i18n/back/store-1_4_4.md](back/store-1_4_4.md)、英語が [docs/i18n/back/store-1_4_4-en.md](back/store-1_4_4-en.md) にあります（判定の後に替えた行は、そのファイルの「2 回目」）。「判定 J」の列は、渡された判定の報告の行ごとの判定と、その行に当たる指摘です。「最後」の ○ は、x と should の指摘が無いか直した行で、nit を直していない行はそう書きました。＊ は R が出だしを先に知っていた行です。

| id | 判定 J | 判定の後 | 最後 |
| --- | --- | --- | --- |
| 1.4.4.W1.zh-Hans | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 2） |
| 1.4.4.W1.zh-Hant | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 3） |
| 1.4.4.W1.ko | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 4） |
| 1.4.4.W1.fr-FR | ○（should F1 の対象。2 文目の主語 Ce que vous écrivez は可、R の気づき 4） | **替えた**（F1） | ○（2 回目。上の 5） |
| 1.4.4.W1.de-DE | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 6） |
| 1.4.4.W1.it | ○（should F1 の対象・nit F5） | **替えた**（F1・F5） | ○（2 回目。上の 7） |
| 1.4.4.W1.pt-BR | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 8） |
| 1.4.4.W1.pt-PT | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 9） |
| 1.4.4.W1.es-MX | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 10） |
| 1.4.4.W1.es-ES | ○（should F1 の対象） | **替えた**（F1） | ○（2 回目。上の 11） |
| 1.4.4.W2.zh-Hans | ○ | 替えない | ○ |
| 1.4.4.W2.zh-Hant | ○ | 替えない | ○ |
| 1.4.4.W2.ko | ○ | 替えない | ○ |
| 1.4.4.W2.fr-FR | ○（nit F6） | 替えない | ○（nit は記録） |
| 1.4.4.W2.de-DE | ○ | 替えない | ○ |
| 1.4.4.W2.it | ○（nit F6） | 替えない | ○（nit は記録） |
| 1.4.4.W2.pt-BR | ○ | 替えない | ○ |
| 1.4.4.W2.pt-PT | ○ | 替えない | ○ |
| 1.4.4.W2.es-MX | ○（nit F6） | 替えない | ○（nit は記録） |
| 1.4.4.W2.es-ES | ○（nit F6） | 替えない | ○（nit は記録） |
| 1.4.4.W3.zh-Hans ＊ | ○（出だしは 1.4.3 と同じバイト。nit F8 (a)） | 替えない | ○（nit は記録） |
| 1.4.4.W3.zh-Hant ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.ko ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.fr-FR ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.de-DE ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.it ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.pt-BR ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.pt-PT ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.es-MX ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W3.es-ES ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.W1.en-US | ○（should F1 の対象・nit F4） | **替えた**（F1・F4） | ○（2 回目。上の 1） |
| 1.4.4.W2.en-US | ○ | 替えない | ○ |
| 1.4.4.W3.en-US ＊ | ○（出だしは 1.4.3 と同じバイト） | 替えない | ○ |
| 1.4.4.AI.en-US | ○（1.4.3 と同じバイト。11 のフォルダとも） | 替えない | ○（18 の判定も有効） |
| RN144.1a | ○ | 替えない | ○ |
| RN144.1b | ○（nit F2） | **替えた**（F2） | ○（2 回目。上の 12） |
| RN144.1c | ○ | 替えない | ○ |
| RN144.2 | ○ | 替えない | ○（R の en の気づき 5 は上の「R の気づきの扱い」） |
| RN144.3 | ○（1.4.3 の 4 と番号のほかは同じバイト） | 替えない | ○（14・16.y・18・20 の判定も有効） |
| RN144.ja（審査メモの日本語の要約） | ○ | **替えた**（F2 に合わせて 1 文。日本語の元） | ○（上の 15） |
| S.c.title（新しい FAQ の見出し） | ○ | 替えない | ○ |
| S.c.0a | ○ | 替えない | ○ |
| S.c.0b | ○ | 替えない | ○ |
| S.c.0c | ○（event bars は平らな言い方で可） | 替えない | ○ |
| S.c.0d | ○ | 替えない | ○ |
| S.c.1a | ○ | 替えない | ○ |
| S.c.1b | ○ | 替えない | ○ |
| S.c.2a | ○ | 替えない | ○ |
| S.c.2b | ○ | 替えない | ○ |
| S.c.3a | ○ | 替えない | ○ |
| S.c.3b | ○ | 替えない | ○ |
| S.c.3c | ○ | 替えない | ○ |
| S.c.4 | ○ | 替えない | ○ |
| S.c.5a | ○ | 替えない | ○ |
| S.c.5b | ○（nit F3） | **替えた**（F3。SUPPORT.md の同じ括弧も） | ○（2 回目。上の 13・16） |
| S.c.5c | ○ | 替えない | ○ |
| S.c.5d | ○ | 替えない | ○ |
| S.c.6 | ○（契約の【推定】を書かないのは正しい） | 替えない | ○ |
| S.c.7a | ○ | 替えない | ○ |
| S.c.7b | ○ | 替えない | ○ |
| S.c.8a | ○ | 替えない | ○ |
| S.c.8b | ○ | 替えない | ○ |
| S.m6a | ○ | 替えない | ○ |
| S.m6c | ○（1 ページずつでは行は予定だけで決まる） | 替えない | ○ |
| S.m6d | ○ | 替えない | ○ |
| S.v.2a | ○ | 替えない | ○ |
| S.v.2b | ○ | 替えない | ○ |
| S.l.4 | ○ | 替えない | ○ |

### 機械で照らしたこと

この節の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト。リポジトリには入れていない）。

- 新機能の文の 11 のフォルダ: 判定の前（2cff4ec）と比べて替わったのは 1 行目（1 つ目の点）だけで、2 つ目と 3 つ目の点・空の行・訳についての 1 行は 1 バイトも同じ。1 つ目の点は、最後の句点の前に括弧を足しただけ（en-US は 3 文目の頭の Writing that goes past a cell → What you write past a cell、it は altri eventi → più eventi も）。訳についての 1 行は 11 とも 1.4.3（123987d）と同じ。
- 括弧の語: 11 の括弧に、それぞれの言語の年のページ（GLOSSARY §2）・紙（§2）・行（§8 の 2 行目。zh-Hant は 橫列）・31 の字が入っている（11 × 4 の確かめ、全部 ok）。en-US の括弧の the bottom of the paper と what you write below it does not appear は、SUPPORT.en の S.c.5a・5b と同じ言い方。
- es-MX と es-ES の違いは、1 回目からの lo escribió／lo ha escrito の 1 か所だけ（括弧は 1 字も同じ）。
- ja・source-ja: 判定の前との違いは括弧の挿入 1 つだけ。契約 §7.2 の `>` の行との違いは 3 つの挿入（「やメモ欄」「（年のページは、…見えません）」「終日の」）だけ。
- 写し: en-GB・en-AU・en-CA・fr-CA のフォルダは無い（`copyOf`）。
- 審査メモ: 判定の前と比べて替わったのは 4 行目（1）と 28 行目（日本語の要約）だけ。ほかの段は 1 バイトも同じ。
- SUPPORT 日英: 判定の前と比べて替わったのは、それぞれ 1 行（新しい FAQ の 5 つ目の点）だけ。
- アプリの字: `tools/`・`Sources/`・`TegakiKit/`・`Tests/`・`Localizable.xcstrings` に、123987d からの差は無い（`git diff --stat` が空）。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 318（判定の前は 277） | 919（802） |
| `source-ja/whatsnew.txt` | 363（322） | 1,042（925） |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 886（765） | 893（772） |
| `zh-Hans/whatsnew.txt` | 288（249） | 809（698） |
| `zh-Hant/whatsnew.txt` | 293（253） | 824（710） |
| `ko/whatsnew.txt` | 420（364） | 989（857） |
| `fr-FR/whatsnew.txt`（fr-CA も） | 1,125（1,000） | 1,202（1,070） |
| `de-DE/whatsnew.txt` | 1,067（944） | 1,090（966） |
| `it/whatsnew.txt` | 1,021（901） | 1,056（931） |
| `pt-BR/whatsnew.txt` | 987（863） | 1,023（895） |
| `pt-PT/whatsnew.txt` | 996（875） | 1,027（903） |
| `es-MX/whatsnew.txt` | 1,006（882） | 1,035（908） |
| `es-ES/whatsnew.txt` | 1,009（885） | 1,037（910） |
| `review-note.txt`（上限 4,000 バイト） | 3,477 字（3,354） | 3,766（3,605。最後の改行を除くと 3,765。234 バイト残る） |

いちばん長い fr-FR（fr-CA も）でも 2,875 字残ります。R が書いた「1,001 字以下」は、ファイルの最後の改行を含めた数です（L-9 の数え方では判定の前の fr-FR は 1,000 字）。

### lint

この節の字を入れた後の枝 `r144-w-d2` の木で、`tools/l10n/lint.py`（L-1〜L-14。L-9 は「ok: 12 locales, the URLs on the English side」）・`build.py --check`・`baseline.py --check` は 3 つとも ok です（L-2 532 keys・L-6 4,617 translations は 1.4.3 と同じ。L-12 の警告は前からのアプリの字の幅の目安だけで、この節の文はアプリの文字列ではない）。凍結の表（`tools/compat10/DATA_1_1.sha256` 20 行、`tools/span/` の 7 つの表）は `shasum -a 256 -c` で全部 OK です。SUPPORT の Web のページ（Web の枝 `r144-legal`）はこのリポジトリには無く、リードの段です（契約 §7.4）。

## 22. 1.5 のアプリの文（1.4.4 から送られた pt-BR の 3 キーと、新しい 18 キー。SUPPORT.en の S.m.1 の第 3 回も、2026-12-02）

元は契約 [R1_5_CONTRACT.md](../R1_5_CONTRACT.md) の §7.2（1.4.4 から送られた文の 3 件）と §7.1（新しい 18 キー）・§7.3（訳と逆翻訳）です。この節は 2 つの部分です。**22.1** は §7.2 の 2（pt-BR の「na … na」）と 3（comment）で、D2 の前半に済みました（字はそのときのまま。終わりの「まだの物」だけを今の形に直した）。**22.2** は新しい 18 キー（`app-U.json` の 12 キーと `app-P.json` の 6 キー）の 9 言語・162 行と、同じ回に別の役 R3 が元を見ずに訳し戻した SUPPORT.en の 1 文 S.m.1 です（S.m.1 は店と Web の文で、23 の追記に残っていた物）。店と Web の文のほかの部分は 23 です。

### 22.1 1.4.4 から送られた pt-BR の 3 キー（D2 の前半）

- **訳**: X が `tools/l10n/translations/pt-BR.json` の 3 キー（`settings.page.span.footer`・`span.guide.month.oneFinger`・`span.guide.month.twoFingers`）の「na área de notas na parte de baixo」を「na área de notas de baixo」にしました（枝 `r15-w-d2` の f1e7998。1.4.3 の判定の nit J19-N2・L3）。日本語と jaSha1（9df942725d・bd151700f0・eeebc6085c）は替えていません。同じ commit で、`app-U.json` の `settings.page.span.footer` の comment の「（承認の後、日付をここに書く）」を「本人が 2026-11-30 07:08 に確認ページで承認（1.4.3）」にしました（§7.2 の 3。comment だけなので訳し直さない）。`Localizable.xcstrings` は `build.py` で作り直しました。GLOSSARY §7 の 7〜9 行目の pt-BR も新しい字です。この commit は `tools/l10n` と `Sources` に触れるので、件名に [skip ci] がありません（判定 J2 の CARRIED-7.2 で ○）。
- §7.2 の 1（韓国語・中国語の数字だけの月の札）は新しい文が無く、S の段のコードの替えなので（契約 §1.5。凍結のテストの条件つき）、この節では扱いません（リードの決め（2026-12-02 07:33）で 1.5.1 へ回した。`docs/R1_5.md` の「D1b・D1v・D1c の前半」の決めの 5）。
- **元を見ない逆翻訳**: R が訳の字だけから訳し戻しました（24bc826、[back/app-1_5.md](back/app-1_5.md)、3 行）。R は日本語の元・comment・GLOSSARY・契約を読んでいません。ただし、役への指示の文と `git log` の件名（f1e7998）でこの替え方を先に知り、1.4.3 の逆翻訳（`app-1_4_3.md`）で 3 キーの前の意味も知っていたので、元を見ない逆翻訳として少し弱い物です（R がファイルの頭に書いた）。`back/pt-BR.json` は替えていません（17 の 10 と同じ扱い）。
- **判定**: 判定の役 2 つ（J1・J2。22.2 の J1・J2 とは別の回）の報告を、ワークフローがこの節の直しの役に渡しました。J1 は 3 キーを日本語の元と照らし、jaSha1 が同じ（L-6 ok）こと、`build.py --check` で xcstrings が元のとおりなこと、GLOSSARY §7 の 7〜9 行目が新しい字なこと、`pt-BR.json` に「na parte de baixo」がもう残っていないことを確かめて **○ 3** としました。J2 は comment の字が契約 §7.2 の 3 と同じ字なことと、f1e7998 に [skip ci] が無いのが正しいことを確かめて ○ としました。**指摘は 2 人とも 0 です。**
- **母語の人の確認ではありません。**

| キー（pt-BR） | 判定 J1 | 判定 J2 | 判定の後 | 最後 |
| --- | --- | --- | --- | --- |
| `settings.page.span.footer` | ○ | ○（CARRIED-7.2） | 替えない | ○ |
| `span.guide.month.oneFinger` | ○ | ○ | 替えない | ○ |
| `span.guide.month.twoFingers` | ○ | ○ | 替えない | ○ |
| **計** | **○ 3・× 0** | **○** | **0** | **× 0** |

- **R の気づきの扱い**（`app-1_5.md` の節 2 の後の「R の気づき」）: 1（店の説明の pt-BR・pt-PT の新しい行と同じ言い方になった）→ ○。2（「de baixo」は「下から来る」とも読める余地がわずかにある）→ **替えない**。月のページのメモ欄はページの下に 1 つだけで、店の説明の新しい行（1.5.D4.pt-BR・pt-PT）とアプリの 3 キーが同じ字でそろうことを先にする（1.4.3 の 19 の J19-N2・L3 の扱いの続き）。3（2 つの札の違いは指の本数だけ）→ ○。
- **判定の後に替えた字**: 無し。だから 2 回目の逆翻訳は要りません。
- **まだの物**: 無し。新しい 18 キーは 22.2 で済みました。前にここに書いた「18 キーのときに見てほしい事」の 2 つは、22.2 の判定 J1 が見て ○ にしました（fr「Annuler」・it「Annulla」が `event.cancel` と同じ字なのは、トーストのボタンが 1 つだけでキャンセルと並ばないため。`event.spoken.timed` の en の時刻の形（23 の G10）は、GLOSSARY §9 の「決めたこと」の時刻の字の点（34 の地域の確かめ）のとおり）。字の幅（契約 §7.1。de・fr・倍の長さの疑似の言語でメニューとトーストのボタンが切れないこと）は 22.2 の J2-2 です。

### 22.2 新しい 18 キー（9 言語・162 行）と S.m.1（D2 の後半）

- **キーと ja**: 契約 §7.1 の字のままです。ja と jaSha1 は、V が D1v（b14b1c2。`app-P.json` の 6 キー）で、S が D1c（d2a0790。`app-U.json` の 12 キー）で入れた字で、この節では替えていません。18 キーとも 1.5 で新しいキーで、今あるキーの ja は 1 つも替えていません（契約 §7.3 の最後の点。`baseline.py --check` ok）。
- **訳**: V と S が、GLOSSARY §9.2 の字で 9 言語の仮の訳を足しました（D1v・D1c）。まとめの枝 `r15-w-all`（e328a9b）と文の枝 `r15-w-d2`（3b2189b）を合わせた `r15-w-x` の a1ded10 の上で、X が GLOSSARY §9.1・アプリの今の訳・キーの comment と使う所に照らして訳し直しました（8aead49）。替えたのは `toast.event.changedElsewhere` の 6 言語（en・zh-Hans・zh-Hant・de・es・it）と、`event.drag.recurring` の ko だけで、ほかの 155 行は仮の訳のままです（理由は GLOSSARY §9 の「決めたこと」の 8 と 12 の点）。`Localizable.xcstrings` は `build.py` で作り直しました（8aead49 は `tools/l10n` に触れるので、件名に [skip ci] が無い）。
- **元を見ない逆翻訳（R3。162 行と S.m.1）**: 訳した X とも判定の 2 役とも別の役 R3 が、8aead49 の 9 言語の `translations/*.json` の 18 キーの字と jaSha1 だけから訳し戻しました（f918b63。アプリの 162 行は [back/app-1_5.md](back/app-1_5.md) の節 3、S.m.1 は [back/store-1_5-en.md](back/store-1_5-en.md) の「第 3 回」）。言葉のそろいを見るため、同じファイルのほかのキー（`event.title.edit`・`toolbar.undo`・`event.delete`、fr と it の `event.cancel`）の字も読んでいます。R3 は、日本語の元（source の ja と comment）・`Localizable.xcstrings`・GLOSSARY・契約・`docs/R1_5.md`・PROPOSALS・この REVIEW・X の報告・`docs/SUPPORT.md`・git の件名と本文を読んでいません。S.m.1 の逆翻訳は、ファイルの前の回（第 2 回の R2 の逆翻訳と気づき）を読む前に書き置いた字のままです（R3 がファイルに書いた）。
- **元を見ない逆翻訳として弱い所**: R3 は、役への指示の文で、18 キーの名前と、訳が GLOSSARY §9.2 の仮の訳から来たことを知っていました。また S.m.1 を探すために `SUPPORT.en.md` を grep して、指で予定を動かす FAQ の英語（メニューの Open・Duplicate・Delete、VoiceOver の操作の名前、「Change this event on the Edit Event screen」が出る場合、This Event Only、読み上げの例「10:00 to 11:00, Meeting」）を目にしました。だから、キーがどこに出るか（トースト・メニュー・VoiceOver）の見当はその英語とキーの名から付いていて、en の行は、元を見ない逆翻訳として少し弱い物です（R3 が `back/app-1_5.md` の節 3 の頭に書いた）。判定の 2 役は、どの行も訳の字そのものを日本語の元と照らして決めたので、やり直しは要らないとこの節は考えます（最後はリードが決める）。
- **判定**: 訳した X とも R3 とも別の Claude 2 人（J1・J2。22.1 の J1・J2 とは別の回）の報告（行ごとの ○・△・× と理由、指摘の重さ x・should・nit と所・中身・直し方）を、ワークフローがこの節の直しの役に別々に渡しました。
  - **J1（字と意味）**: 162 行と S.m.1 を 1 行ずつ、日本語の元・R3 の逆翻訳・GLOSSARY §9・アプリの今のキー（`event.delete`・`toolbar.undo`・`event.cancel`・`event.allDay`・`event.title.edit`・`toolbar.moveTo.*`・`event.error.readOnlyCalendar`・`selection.makeEvent` ほか）と照らして、**○ 163・△ 0・× 0** としました。J1 は `r15-w-x` の f918b63 の木で、18 キーの jaSha1、GLOSSARY §9.2 の 162 マスと `back/app-1_5.md` の 162 行の「訳」の列が今の訳と同じこと、置き換えの印・fr の U+00A0・各言語の引用符と丁寧さ（usted・Lei・Sie・vous・você・해요体）が今のキーとそろうこと、店の新機能の文 12 ロケールと SUPPORT.en の引用がキーの字と同じこと（S.p.9 を除く）を確かめ、lint・`build.py --check`・`baseline.py --check` を自分で走らせました。指摘は **x 1・should 1・nit 3**（J1-1〜J1-5）。
  - **J2（使う所と画面）**: キーごとに、コードの使う所（`EventDragOverlay.swift`・`CalendarRootScreen.swift`・`EventDragController.swift`・`ToastView.swift`・`EventMoveRules`・Kit の `EventDrag`）と照らして、その字が出るどの場面でも正しいかを見ました。字の幅は SF Pro の字で測りました（メニューは 14 pt と記号と余白、トーストの文は `NSLayoutManager` の 15 pt）。lint・`build.py --check`・`baseline.py --check`・typecheck（DEBUG あり・なし）・GLOSSARY §9.2 の 162 マスを確かめ、SUPPORT.en の 1.5 の部分の引用を `en.json` と照らしました。**キーの 18 行は ○ 16・△ 2（`toast.event.changedElsewhere`・`toast.event.cannotMove`）・× 0、確かめの 5 行は ○ 5、画面の 2 行は ○ 1（トースト）・△ 1（メニューの幅）、SUPPORT.en の引用の行は × 1** です。指摘は **x 1・should 1・nit 7**（J2-1〜J2-9）。J2 は S.m.1 の行を持っていません。
- **この作業（D2 の直しの役。X の役）**: 2 人の判定の全部を受け取り、指摘を 1 つずつ、訳・GLOSSARY・アプリのコード・SUPPORT と照らして扱いを決め、この節を書きました。x（J1-1・J2-1。同じ所）は直しました（`docs/SUPPORT.en.md` の 117 行の引用符の中だけ）。should の 2 つ（J1-2 は契約の字と GLOSSARY の決めの食い違い、J2-2・J1-5 はメニューの幅）は、どちらも訳の字では直らない（2 人とも訳を替えない直し方を出している）ので、リードの物として下の「リードが決める物」に書きました。nit は、文書で済む物（J2-3 の GLOSSARY の注を直し、J1-3・J2-6、J1-4、J2-4、J2-5 を GLOSSARY とこの節に記録）を扱い、コードの 3 つ（J2-7〜J2-9）は理由を書いて直していません。この作業の Claude は日本語の元と判定の報告を読んでいます。
  - **訳（`tools/l10n/translations/*.json`）は 1 つも替えていません。** だから `Localizable.xcstrings` の作り直しも要らず（`build.py --check` ok）、162 行は R3 の元を見ない逆翻訳のままです。この作業が訳し戻した（又聞きの）アプリの字はありません。
  - 判定の後に替えた英語は、SUPPORT.en の S.p.9 の引用符の中だけです。引用の中の字はキーの en と 1 字も同じで、その元を見ない逆翻訳は R3 の `back/app-1_5.md` の 3.8 の en の行です。`back/store-1_5-en.md` の最後に足した S.p.9 の行の逆翻訳は、その字と第 1 回の R の字をこの作業が機械で組み合わせた物なので、**行の全体としては又聞きの形**です（この作業の場には別の Claude を立てる道具がありません）。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 判定 J1 | 判定 J2 | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- | --- |
| メニュー（`event.menu.open`・`event.menu.duplicate`） | 18 | ○ 18。nit J1-5（de・fr の幅） | ○ 2 キー。幅は ui-menu-fit △（should J2-2） | 0 | ○ 18（訳。幅の should はリードへ） |
| 「取り消す」付きのトーストと取り消し（`toast.event.moved`・`resized`・`duplicated`・`undo`・`undone`） | 45 | ○ 45。should J1-2（`undo` の 9 行。契約の字） | ○ 5 キー | 0 | ○ 45（`undo` の契約の字はリードへ） |
| 書かなかった・断ったときのトースト（`toast.event.changedElsewhere`・`cannotMove`・`useEditor`） | 27 | ○ 27。x J1-1（SUPPORT.en の引用） | △ 2 キー（`changedElsewhere`: x J2-1・nit J2-3・J2-4、`cannotMove`: nit J2-5）・○ 1 キー（`useEditor`: nit J2-8） | 0 | ○ 27（x は SUPPORT.en を直した。nit は記録） |
| 作る・繰り返し（`event.createHere`・`event.drag.recurring`） | 18 | ○ 18。nit J1-3（9 行）・J1-4（es・it・pt-BR） | ○ 2 キー。nit J2-6 | 0 | ○ 18（nit は記録） |
| 読み上げの名前（`event.spoken.timed`・`allDay`） | 18 | ○ 18 | ○ 2 キー | 0 | ○ 18 |
| 読み上げの操作（`event.action.earlier`・`later`・`previousDay`・`nextDay`） | 36 | ○ 36 | ○ 4 キー。nit J2-7（`earlier`・`later`） | 0 | ○ 36（nit はリードへ） |
| SUPPORT.en の S.m.1（78 行。Web の en も同じ字） | 1 | ○ | —（行が無い） | 0 | ○（R3 の元を見ない逆翻訳。23 の又聞きの形に代わる） |
| SUPPORT.en の 1.5 の FAQ の引用（23 の S.p.9 ほか） | — | x J1-1 | ×（support-quotes。x J2-1） | 1（S.p.9 の引用符の中） | ○（直した。Web の 138 行はリードへ） |
| 確かめ（lint・`build.py --check`・`baseline.py --check`・typecheck・GLOSSARY §9.2 の 162 マス） | — | ○（lint・build・baseline・GLOSSARY・back の 162 行） | ○ 5 | — | ○（この作業も走らせた。下の「機械で照らしたこと」と「lint」） |
| 画面の幅（メニュー・トースト） | — | nit J1-5 | △ ui-menu-fit（should J2-2）・○ ui-toast-fit（nit J2-3） | 0 | △（メニューの幅はリードへ。訳では直らない） |
| 文書（GLOSSARY §9・逆翻訳のファイルの頭と最後・23） | — | — | nit J2-3 | GLOSSARY §9 の「決めたこと」の 8 の注 2 つと幅の点、「確かめていないこと」の 3 点と最後の点、9.2 の頭の 1 句、`back/app-1_5.md` の題と頭の追記、`back/store-1_5-en.md` の最後の節、23 の S.p.9 の行と S.m.1 の点と最後の追記 | — |
| **計** | **163**（キーの 162 と S.m.1） | **○ 163・△ 0・× 0。x 1・should 1・nit 3** | **キー ○ 16・△ 2・× 0、確かめ ○ 5、画面 ○ 1・△ 1、引用 × 1。x 1・should 1・nit 7** | **訳 0。SUPPORT.en の 1 か所（S.p.9 の引用符の中）** | **× 0** |

**× は 0 です。** J2 の × の 1 行（SUPPORT.en の引用）は、`docs/SUPPORT.en.md` の 117 行の引用符の中をアプリの今の字にして直しました（Web の `app/en/support.html` の 138 行は、この枝に無く、この作業は .html を書かないので、リードの段）。訳の 162 行は 2 役とも × が無く（J1 ○ 162、J2 は 18 キーのうち △ 2 でどちらも nit）、1 字も替えていないので、R3 の元を見ない逆翻訳のままです。契約 §7.3 の「`docs/i18n/REVIEW.md` の新しい節 22（アプリ）を作り、× を 0 に」は済みです。**ただし should の 2 つ（J1-2・J2-2）は、訳の字では直らないので開いたままです**（下の「リードが決める物」の 1 と 2）。J2-2 は契約 §7.1 の「de・fr・pseudo でメニューとトーストのボタンが切れないこと」に当たり、今は倍の長さの疑似の言語のメニューが iPhone の縦で画面から出る見込みで、見る物もまだありません。

#### 指摘と扱い

| # | 重さ | 所 | 中身 | この作業が確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| J1-1・J2-1 | x | `docs/SUPPORT.en.md` の 117 行（S.p.9。`r15-w-d2` から来た行）と、Web の `r15-legal` の c776f8f の `app/en/support.html` の 138 行 | X が 8aead49 で `toast.event.changedElsewhere` の en を「The event was updated elsewhere, so nothing was changed」に替えたが、2 つのページは、アプリのトーストの字として前の字（“The event had been changed elsewhere, so nothing was changed”）を引いたままだった。公開すると、アプリに出ない字を引いて案内することになる。ja の `SUPPORT.md` の 112 行はキーの ja と同じで問題ない | grep で前の字が残っていたのは、この 2 か所と、記録の 2 か所（GLOSSARY §9 の「決めたこと」の 8 の替えた理由、`back/store-1_5-en.md` の第 1 回の S.p.9 の行）だけ。`en.json` の `toast.event.changedElsewhere` は新しい字で、`Localizable.xcstrings` も同じ（`build.py --check` ok） | **直した**（iOS の分）: `docs/SUPPORT.en.md` の 117 行の引用符の中だけを新しい字にした。行のほかの字と記録の 2 か所は替えていない。逆翻訳は、引用の中が R3 の元を見ない字（`back/app-1_5.md` の 3.8 の en）、行の全体はこの作業が組み合わせた又聞きの形（`back/store-1_5-en.md` の最後）。23 の S.p.9 の行と最後の追記にも書いた。**Web の 138 行は直していない**（この枝に無く、この作業は .html を書かない）。リードが `r15-legal` に 1 commit（引用符の中だけ。push しない）。D3 の確認ページには新しい字を出す |
| J1-2 | should | 契約 §7.1 の表の `toast.event.undo` の注（「↶ の『元に戻す』`toolbar.undo` とは別の字。GLOSSARY §9 で訳を分ける」）と §7.3（「取り消す（↶ の『元に戻す』と分ける）」）。GLOSSARY §9.1 の 13・14 行目と「決めたこと」の取り消すの点 | 契約の字は 9 言語でも訳を分けると読めるが、GLOSSARY §9 は 9 言語とも `toolbar.undo` と同じ字（Undo・撤销・還原・실행 취소・Annuler・Widerrufen・Deshacer・Annulla・Desfazer）にすると決め、キーもその字。`docs/R1_5.md`（D2 の前半・D1c の後半）に、この食い違いをリードが了承した記録は無い。意味の上では J1 は GLOSSARY の決めに賛成（各言語の iOS で Undo にあたる語は 1 つ、↶ の名前は読み上げにしか出ない、契約 §7.3 の例の en「Undo」はもともと `toolbar.undo` の en と同じ字） | 9 言語の `toast.event.undo` と `toolbar.undo` が 1 字も同じこと（機械で）。`r15` の 598687d の `docs/R1_5.md` に了承の字が無いこと。キーの comment は「`toolbar.undo`「元に戻す」とは別の字」と書く（ja の話としては正しい） | **訳とキーは替えない**（J1 の直し方のとおり）。リードが `docs/R1_5.md` の D2 の後半の節に「取り消す（トースト）と元に戻す（↶）を分けるのは ja だけ。9 言語は `toolbar.undo` と同じ Undo の語（GLOSSARY §9 の決め）」を了承として書き、契約の第 3 版で §7.1 の注と §7.3 の字を同じ形に直す（下の「リードが決める物」の 1） |
| J2-2・J1-5 | should（J1 は nit） | `Sources/TegakiCalendar/Views/EventDragOverlay.swift` の 246〜262 行（`menuBar`、`EventMenuBar` の `.fixedSize()`）と `SelectionMenuView.placement`。契約 §7.1 の最後の点と §6.5 | J2 の測り（SF Pro 14 pt と記号、余白 12 pt と区切り）: 開く・複製・削除のメニューは de 320・fr 318・en 286・es 285 pt で、375 pt の iPhone の縦の 359 pt に入る。倍の長さの疑似の言語は 435 pt で、どの iPhone の縦も越え（使える幅は 6.9 インチ 424 pt、6.1 インチ 377 pt、4.7 インチと mini 359 pt）、placement が x を余白に置くので「Delete Delete」が右の端から出る。de・fr のメニューは iPad の Slide Over の 320 pt の窓（使える幅 304 pt。`UIRequiresFullScreen` は偽）も越える。契約 §7.1 は「de・fr・pseudo でメニューとトーストのボタンが切れないこと」を `ToastActionTests` と写真で見ると言うが、`ToastActionTests` に幅のテストは無く、`EventShotsUITests`（§6.5）は ja の写真だけで、見る物が無い。J1 も X の見積もり（de・fr 約 342 pt で余り 17 pt、疑似約 459 pt）で同じ所を nit にした | J2 の数は X の見積もり（GLOSSARY §9 の幅の点）と同じ向き。訳の字は各言語の Apple の Open・Duplicate・Delete の語で、これより短い字は無い。「ここに予定を作る」（9 言語 140〜221 pt・疑似 320 pt）とトーストの「取り消す」（いちばん広い de と疑似で 81 pt）は入る（J2 の ui-toast-fit ○） | **訳は替えない**（訳では直らない）。GLOSSARY §9 の幅の点に、J2 の測った数と見る物がまだ無いことを足した。**直すかどうかはリードが決める**（下の「リードが決める物」の 2）: (a) `EventMenuBar` が入らないときの形（`ViewThatFits` で、全部のバー → 記号の無い字だけ（約 71 pt 狭い）の順。S のファイル）か、(b) 疑似の言語と Slide Over を外すことを契約の第 3 版に書く。どちらでも見る物を足す（`UIHostingController.sizeThatFits` で 10 言語と倍の長さの字の `EventMenuBar` とトーストのボタンを 375 − 16 pt と比べる単体テスト、か `EventShotsUITests` に de・fr・疑似の「選んだ」と「取り消す」の写真）。D3 の写真で de・fr・疑似のメニューと「ここに予定を作る」を見る（J1-5） |
| J2-3 | nit | GLOSSARY §9 の「決めたこと」の 8 の注（525 行）と X の報告 | 短くした en の changedElsewhere は「倍の長さの疑似の言語でも iPhone の縦で 3 行に入る」と書いていたが、`NSLayoutManager` の 15 pt でエラーの印の後に残る幅で測ると、375 pt・393 pt で 4 行（393 pt は字間 −0.24 でだけ 3 行）、440 pt でだけ 3 行。`ToastView` は 4 行目を切る。契約の条件ではなく（疑似の言語の決まりはメニューとトーストのボタン）、9 言語は 2 行まで | — | **直した**: 注を「6.9 インチの縦（440 pt）では 3 行、それより狭い iPhone の縦（375・393 pt）では 4 行で 4 行目は切れる。疑似の言語のトーストの文は §7.1 の条件の外で、9 言語は 375 pt で 2 行まで」の形にした |
| J2-4 | nit | en・de・zh-Hans・zh-Hant の `toast.event.changedElsewhere`。`EventDragController.swift` の 1262〜1270 行（restore） | 取り消しの道では、ほかで消された予定やカレンダーが書けなくなった予定にもこのトーストが出る（`mayRestore` は `current == nil` と `!writable` で偽、§3.11）。新しい updated・bearbeitet・更新 は、ja の「変わっていた」と前の changed・geändert・更改 より、消された場合に狭く読める。「何も変えなかった」はどの道でも正しい | J2 の行の判定（どの道でも後ろの半分は正しい、エラーの見た目 6 秒も合う）。ja の「変わっていた」も消された場合をはっきりとは言わない | **直さない**（J2 の 1 つ目の直し方「了承して 22 に記録」）。ほかで消された・書けなくなった場合も「ほかで更新された」に含めて読む、とこの節と GLOSSARY §9 の「決めたこと」の 8 に書いた。広い動詞にするとリードが決めたら、4 言語を訳し直して R と判定にかける |
| J2-5 | nit | `toast.event.cannotMove`（`app-U.json`）。`EventDragController.swift` の 1882 行 | 招待された予定には「この予定は変更できません」が、アプリが守る事より決まりを言う（編集画面では今も招待の時刻を変えられる。§3.9・§1.4 の穴。1.5 では直さない）。購読と誕生日のカレンダーには字どおり。リードの D2 の決めは、SUPPORT の表で招待を「指では動かせません」と書いた | J1 の行の判定（キーの名は cannotMove でも ja は「変更できません」で、9 言語は ja どおり。R の気づき 1 は当たらない） | **字は替えない**（ja は契約 §7.1 の字。Apple のカレンダーと同じ言い方で、穴は範囲の外）。GLOSSARY §9 の「確かめていないこと」に書いた。ja を「この予定は、指では動かせません」に替えるか（新しいキーなので出した jaSha1 は替わらないが、9 言語の訳し直しと SUPPORT の引用と R・判定がもう一度要る）はリードが決める（下の 4） |
| J1-3・J2-6 | nit | `event.drag.recurring`。`EventDragController.swift` の 840〜846 行（kind が `.resize` でも同じ問い） | つまみで長さを変えた繰り返しの予定でも、ja「この回だけ動かします」、9 言語も moved・déplacé・verschoben… と出る。長さを変えただけの人には少しずれて読める。要（この回だけが変わる）は伝わり、9 言語は ja どおり（訳の誤りではない） | ボタンは This Event Only と Cancel だけで、move はいつも `.thisEvent`（J2）。ja は契約 §7.1 の字 | **1.5 では替えない**（2 人の直し方のとおり）。GLOSSARY §9 の「確かめていないこと」に書いた。TestFlight で気になったら、後の版で中立の動詞（ja「この回だけ変えます」、en Only this event will be changed など）に |
| J1-4 | nit | es・it・pt-BR の `event.drag.recurring`（los demás・gli altri・os outros） | en・fr・de・zh・ko は「シリーズのほかの回」を字で言うが、es・it・pt-BR は「ほかのもの」だけ（R の気づき 4）。題名 `recurrence.title` と 1 文目の este evento などを受けるので「ほかの回」と読め、判定は ○ | — | **替えない**（J1 の勧めのとおり）。替えるなら los demás de la serie・gli altri della serie・os outros da série で、R と判定がもう一度要る。GLOSSARY §9 の「確かめていないこと」に書いた |
| J2-7 | nit | `EventDragController.swift` の 1454〜1490 行（perform）、Kit の `EventDrag.swift` の 133〜139・320〜322 行 | VoiceOver の「15 分早く／遅く」は、`EventDrag.moved` が予定を 0:00〜24:00 に留めるので、真夜中の近くでは 15 分より少なく動く（00:10 始まり → 00:00、23:40〜23:55 → 23:45〜24:00 の 5 分）。指も同じだが、操作の名前が 15 を言う | — | **直さない**（コードの事で、訳では直らない。S のファイル）。perform で、留めた後の差がちょうど step.minutes でないときに false を返すか、了承して記録するかはリードが決める（下の 5） |
| J2-8 | nit | `EventDragController.swift` の 606〜612 行 | 断り（useEditor）を閲覧専用より先に見るので、閲覧専用で日をまたぐ・長さ 0・出席者のいる予定を長押しすると「この予定は、編集画面で変えてください」が出るが、その編集画面は見るだけ | — | **直さない**（コードの事。S のファイル）。閲覧専用では useEditor のトーストを出さずメニュー（「開く」は見るだけのシート）にするか、了承して記録するかはリードが決める（下の 5） |
| J2-9 | nit | `Sources/TegakiCalendar/Views/ToastView.swift` の 118〜120 行 | ボタンの付いたトーストだけが読み上げの知らせを出す。VoiceOver の移動が失敗したとき（changedElsewhere・書く時のエラー）のエラーのトーストは読み上げられず、操作は true を返したままなので、VoiceOver の人に手がかりが無い | — | **直さない**（コードの事。1.4.4 からの `ToastView` の動き）。エラーのトースト（少なくとも perform から来た物）も知らせるか、1.4.4 の動きとして §3.14 に記録するかはリードが決める（下の 5） |

#### R の気づきの扱い（上の表に無い物）

R3 の気づきは `back/app-1_5.md` の最後（18 キーの 10 項目）と `back/store-1_5-en.md` の「第 3 回」（S.m.1 の 3 項目）にあります。

- `app-1_5.md` の 1（`cannotMove` の字はどの言語も「変えられない」）→ J1: ja が「この予定は変更できません」なので 9 言語は ja どおり、**当たらない**。招待の場合の言い過ぎは J2-5。2（`resized` は 9 言語とも「時間（時刻）」）→ ○。ja の「時間」も長さとは言わず、上のつまみでは始まりの時刻も替わるので時刻の語（GLOSSARY §9 の決め）。3（画面の名前は `event.title.edit` と同じ、fr・it は「変えてください」の動詞が無い）→ ○。画面の名前で何をするか分かる（modifier・modificare の重なりを避けた決め）。4 → J1-4（替えない）。5（it の ore と字の重なり）→ ○。%1$@・%2$@ には時刻の字だけが入る（comment と、X の 34 の地域の確かめ）。6（de の 4 つは動詞が無い）→ ○。ja と同じで、`toolbar.moveTo` の de「Nach oben」の形。7（it の短い項目は tu、文は Lei）→ ○。今のキーと同じ分け方。8（fr・it の `undo` が `event.cancel` と同じ字）→ ○。トーストのボタンは 1 つだけでキャンセルと並ばない（22.1 の「まだの物」に書いていた点の答え）。9（言葉のそろいの数）→ ○。10（`changedElsewhere` の時制、de bearbeitet）→ ○。de bearbeitet はアプリの「Termin bearbeiten」の動詞で、ほかの端末での変更として読める。消された場合は J2-4。
- `store-1_5-en.md` の「第 3 回」の 1〜3（丸めるのは距離、しきい値は刻みの半分、距離と時間）→ ○。J1: 主語が動かした量になり、時計の目盛りに吸い付く読みは出ない。K の `snappedDelta`（近い 15 分、半分は 0 から遠い方）と 10 pt の遊びに合う。it が指でも予定でも意味は同じ。**23 の追記の S.m.1 の「元を見ない逆翻訳はまだ」は、これで済みました**（23 の S.m.1 の点にも書いた）。

#### キーごとの判定の要点（2 人の理由を短くまとめた物）

| # | キー | ja | 判定 J1 | 判定 J2 |
| --- | --- | --- | --- | --- |
| 1 | `event.menu.open` | 開く | ○ 9。9 言語とも「開く」。今の `event.delete` と同じ形（it は tu の命令形 Apri で、Elimina・Annulla と同じ） | ○。4 か所で使う（指のメニュー `EventDragOverlay.swift:39`、終日の帯の `.contextMenu`（`CalendarRootScreen.swift:1155` の `EventDragWords`）、VoiceOver の最初の操作と既定の動作（:4142））。閲覧専用では見るだけのシートを開く。`where` は 2 ファイル。幅は J2-2 |
| 2 | `event.menu.duplicate` | 複製 | ○ 9。Apple の Duplicate の語。zh-Hans 复制 は一般には「コピー」とも読めるが、アプリにコピーの項目は無い。zh-Hant 複製・ko 복제 は Copy（拷貝・복사）と別 | ○。同じカレンダー・同じ時刻に、出席者と繰り返しを除いて写す（`copyFields`）。動かせる・日をまたぐ・長さ 0・出席者のいる予定に出し、招待と閲覧専用のカレンダーには出さない（`EventMoveRules.menu`）。VoiceOver に複製は無い（§3.14 のとおり） |
| 3 | `toast.event.moved` | 予定を移動しました | ○ 9。`toast.event.deleted` と同じ形。de verschoben の「延期」の読み（R の注）は、前にも後にも使うふつうの語なので当たらない。SUPPORT.en の引用と同じ字 | ○。指と VoiceOver の移動の後（`write()`、`EventDragController.swift:872`）、「取り消す」付きで 10 秒。375 pt で 9 言語と疑似の言語とも 1 行 |
| 4 | `toast.event.resized` | 予定の時間を変えました | ○ 9。ja の「時間」も長さとは言わず、上のつまみで始まりも替わるので時刻の語（GLOSSARY の決め）。SUPPORT.en の引用と同じ | ○。つまみの後だけ（kind `.resize`）。9 言語 1 行、疑似 2 行 |
| 5 | `toast.event.duplicated` | 予定を複製しました | ○ 9。メニューの語と同じ | ○。:1097 で「取り消す」付き。取り消すと写しを消す（`restore`、`.duplicate`） |
| 6 | `toast.event.undo` | 取り消す | ○ 9。9 言語とも `toolbar.undo` と同じ字（GLOSSARY §9.2 の決め。契約の字との食い違いは J1-2）。fr Annuler・it Annulla は `event.cancel` と同じ字だが並ばない。de Widerrufen は Apple の語 | ○。トーストのボタン（`CalendarRootScreen.swift:4224`）。`.fixedSize()` と `lineLimit(1)` で切れない。いちばん広いのは 81 pt（de と疑似 Undo Undo）。ja の外は `toolbar.undo` と同じ語なのは GLOSSARY の決め |
| 7 | `toast.event.undone` | 元に戻しました | ○ 9。「変更」を足した形で、複製の取り消し（写しを消す）でも読める。de は widerrufen の過去分詞（命令と同じ形）を避けた。ko は ja の字どおり | ○。「取り消す」と ↶ のどちらの後にも（`restore`、:1283）、移動・長さ・複製で出る。どこでも 1 行 |
| 8 | `toast.event.changedElsewhere` | ほかの所で予定が変わっていたため、変更しませんでした | ○ 9。ja の 2 つの事だけを言う。X の替えで zh の「変わったのに変わらない」の読みが消え、es は主語が予定から離れた。de bearbeitet はアプリの動詞で、ほかの端末での変更と読める。es は iPhone の縦で約 2.1 行（X）。SUPPORT.en の引用は J1-1 | △。リードの決めた道（書く前の比べ、ほかで動いた繰り返しでない予定（`noExactMatchError` で項目が残る時）、動かせなくなった予定、`mayRestore` が偽の取り消し（消された・書けなくなった時も））のどれでも「何も変えなかった」は正しく、エラーの見た目（6 秒）も合う。9 言語は 375 pt で 2 行まで。△ の中身は J2-1（x）・J2-4・J2-3（nit） |
| 9 | `toast.event.cannotMove` | この予定は変更できません | ○ 9。ja どおり（R の気づき 1 は当たらない）。`event.error.readOnlyCalendar` の形。SUPPORT.en の引用と同じ | △。書けないカレンダーと招待で、持ち上げ（:608）と選んだ予定のドラッグ（:772）から `notice(for:)`（:1882）。購読と誕生日のカレンダーには字どおり。招待には J2-5（nit） |
| 10 | `toast.event.useEditor` | この予定は、編集画面で変えてください | ○ 9。画面の名前は 9 言語とも `event.title.edit` と同じ（機械で）。en は引用符なしの Title Case。fr passez par・it usi は modifier・modificare の重なりを避けた形で、画面の名前で何をするか分かる。ko の 일정 が 2 回出るのは意味が明らか | ○。`hasAttendees`・`multiDay`・`zeroLength`（と `allDay`）で出る（:1883）。リードの決めを満たす。閲覧専用でも編集画面を指す（J2-8） |
| 11 | `event.createHere` | ここに予定を作る | ○ 9。Title Case のボタン。SUPPORT.en・店の文・審査メモの引用と同じ。zh-Hant 製作 は今の「作る」の字（18 か所）。it は `selection.makeEvent` と同じ形 | ○。P-3 D のボタン。時刻を入れた作成画面を開き、点を消し、保存まで何も作らない（「作る」はボタンの動詞として可）。幅は 9 言語 140〜221 pt、疑似 320 pt で 359 pt に入る。`.fixedSize()` |
| 12 | `event.drag.recurring` | この回だけ動かします。ほかの回は、編集画面で変えられます。 | ○ 9。en the rest of the series。ko の X の替え（다른 → 나머지）で「別の繰り返しの予定」の読みが消えた。zh 此次 は `recurrence.thisEvent` の 仅此次 とそろう。es・it・pt-BR は J1-4、つまみの後は J1-3 | ○。指・つまみ・VoiceOver の移動の前の問い。ボタンは This Event Only と Cancel だけで、move はいつも `.thisEvent` なので「この回だけ」は正しい。つまみの後は J2-6 |
| 13 | `event.spoken.timed` | %1$@から%2$@、%3$@ | ○ 9。置き換えの印 3 つとも同じ順。it Dalle ore … alle ore … は dall’1:00 の縮みを避ける形で、R の気づき 5 の重なりは時刻の字だけが入るので起きない。es・pt-BR は冠詞の揺れを避けた形 | ○。週・日の箱（真夜中をまたぐ予定の箱はその予定の始まりと終わり）、月の時刻のある札、年の札。時刻はアプリの言葉と端末の地域の短い `DateFormatter`。写真モードでは要素を出さない |
| 14 | `event.spoken.allDay` | 終日、%@ | ○ 9。9 言語とも `event.allDay` と同じ語 | ○。月の終日の帯と年の終日の札。週・日の帯は 1.4.4 の `barLabel` のまま（comment のとおり） |
| 15 | `event.action.earlier` | 15分早く | ○ 9。en などは動詞を足した（操作の名前として正しい。`toolbar.moveTo` の Move to … の形）。de は動詞なし（ja と同じ、Nach oben の形）。fr は U+00A0。SUPPORT.en の引用と同じ | ○。週・日の、動かせる時刻のある予定だけ（`actions(for:onTimeGrid:moves:)`）。`EventDragController.perform` を通る（繰り返しの問い・閲覧専用の止め・「取り消す」付きのトースト）。届かない移動は false。真夜中の近くは J2-7 |
| 16 | `event.action.later` | 15分遅く | ○ 9。earlier と同じ形 | ○。earlier と同じ。23:40〜23:55 は 23:45〜24:00 の 5 分（J2-7） |
| 17 | `event.action.previousDay` | 前の日へ | ○ 9。zh 前一天 は §7 の札と同じ語。de auf は verschieben と組む前置詞で正しい | ○。横つなぎの窓とページの外は断る（`spokenMoveIsInReach` が false。リードの決め）。1 ページの道で pages を運ぶときはページの外へ出うる（§3.14 のとおり） |
| 18 | `event.action.nextDay` | 次の日へ | ○ 9。zh 后一天・後一天 は §7 の札と同じ語 | ○。previousDay と同じ |
| — | S.m.1（SUPPORT.en の 78 行） | 指が少し動いたくらいでは、何も変わりません（動かした量は、近い 15 分の目盛りに合わせます）。 | ○。R3 の逆翻訳「指のわずかな動きは何も変えません（動かした距離は、いちばん近い 15 分の刻みに丸められます）」。主語が動かした量になり、時計の目盛りに吸い付く読みは出ない（R3 の気づき 1）。K の `snappedDelta` と 10 pt の遊びに合う | —（行が無い） |

#### 判定の後に替えた字

- **訳（`tools/l10n/translations/<言語>.json`）は 1 つも替えていません。** 日本語と jaSha1 も 8aead49 のままです。だから、この 162 行のために、もう一度の元を見ない逆翻訳（2 回目）と判定は要りません。`Localizable.xcstrings` も替わっていません（`build.py --check` ok）。
- `docs/SUPPORT.en.md` の 117 行（S.p.9）: 引用符の中を “The event had been changed elsewhere, so nothing was changed” → “The event was updated elsewhere, so nothing was changed”（J1-1・J2-1）。引用の中の字の元を見ない逆翻訳は `back/app-1_5.md` の 3.8 の en の行（R3）。`back/store-1_5-en.md` の最後の節「22 の判定の後」の行の逆翻訳は、この作業が組み合わせた又聞きの形です。
- `docs/i18n/GLOSSARY.md` §9: 「決めたこと」の 8 の注（疑似の言語の行の数、J2-3）と、前の半分の動詞の範囲の点（J2-4）、幅の点に J2 の測った幅（J2-2）、「確かめていないこと」の 3 点（J1-3・J2-6、J1-4、J2-5）と最後の点（22 が済んだこと）、9.2 の頭の 1 句。どれも訳の字ではありません。
- `docs/i18n/back/app-1_5.md`: 題の「新しい 18 キーは後で」を「と、新しい 18 キー」に、頭に判定の追記を 1 つ。節 3 と R3 の字は替えていません。
- 23: S.p.9 の行の「判定の後」、追記の S.m.1 の点、最後に「23 の追記 2」。

#### 元を見ない逆翻訳がまだの物

- 無し（この節の 162 行と S.m.1）。
- S.p.9 の新しい行の全体を 1 つの行として元を見ずに訳し戻した物は、まだありません（引用の中は R3、ほかは第 1 回の R の、どちらも元を見ない字）。別の役に渡すとリードが決めたときは、id S.p.9 と `docs/SUPPORT.en.md` の 117 行目の字だけで足ります。
- リードが J2-4（広い動詞）・J2-5（招待の字）・J1-3・J2-6（中立の動詞）・J1-4（de la serie など）で字を替えると決めたときは、新しい字を、日本語を見ない R に渡して訳し戻し、判定にかけます。この作業の Claude は日本語の元を読んだので、自分で訳し戻しても元を見ない逆翻訳になりません。

#### リードが決める物

1. **J1-2（should）**: `docs/R1_5.md` の D2 の後半の節に「取り消す（トースト）と元に戻す（↶）を分けるのは ja だけ。9 言語は `toolbar.undo` と同じ Undo の語（GLOSSARY §9 の決め）」を了承として書くこと、契約の第 3 版で §7.1 の `toast.event.undo` の注と §7.3 の「取り消す（↶ の「元に戻す」と分ける）」を同じ形に直すこと。訳とキーは替えません。
2. **J2-2・J1-5（should）**: 倍の長さの疑似の言語のメニュー（435 pt）が iPhone の縦で画面から出る件と、de・fr のメニューが iPad の Slide Over の 320 pt の窓に入らない件。(a) `EventMenuBar` に入らないときの形を足す（S。`ViewThatFits` で記号の無い字だけの形へ）か、(b) 疑似の言語と Slide Over を外すことを契約の第 3 版に書くか。どちらでも、契約 §7.1 の「切れないこと」を見る物（幅の単体テストか、de・fr・疑似の写真）を足すこと。D3 の写真で de・fr・疑似のメニューと「ここに予定を作る」を見ること。
3. **Web の `r15-legal`**: `app/en/support.html` の 138 行の引用符の中を、iOS の SUPPORT.en と同じ「The event was updated elsewhere, so nothing was changed」にする 1 commit（push しない。この作業は .html を書かない）。D3 の確認ページには新しい字を出すこと。
4. **J2-5**: 招待された予定の「この予定は変更できません」を了承として `docs/R1_5.md` に書くか、ja を「この予定は、指では動かせません」に替えて 9 言語・SUPPORT の引用を訳し直し、R と判定にかけるか。
5. **コードの nit（S のファイル）**: J2-7（VoiceOver の 15 分が真夜中の近くで少なくなる。perform で false を返すか、記録）、J2-8（閲覧専用で useEditor のトースト。メニューにするか、記録）、J2-9（エラーのトーストが読み上げられない。知らせるか、§3.14 に記録）。
6. J2-4（updated などが消された場合も含む）は、この節の記録のとおり了承するか、広い動詞にして 4 言語を訳し直すか。J1-3・J2-6（つまみの後の「動かします」）は 1.5 では替えない既定で、TestFlight で見ること。

#### 機械で照らしたこと

この節の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト。リポジトリには入れていない）。

- 18 キー × 9 言語の 162 行: jaSha1 は ja の sha1 の頭 10 字と同じ。置き換えの印（`%1$@`・`%2$@`・`%3$@`・`%@`）は ja と同じ組。
- GLOSSARY §9.2 の表の 162 マスは `translations/*.json` の字と 1 字も同じ（U+00A0 も）。`back/app-1_5.md` の節 3 の「訳」の列の 162 行も同じ。
- fr の `event.action.earlier`・`later` の「15 minutes」の間は U+00A0。
- 9 言語とも、`event.title.edit` の字が `toast.event.useEditor` と `event.drag.recurring` の中にある。`toast.event.undo` は 9 言語とも `toolbar.undo` と同じ字で、fr・it は `event.cancel` とも同じ字（Annuler・Annulla）。
- `docs/SUPPORT.en.md` の「How do I move an event with my finger?」の FAQ の引用符 “…” の中は 49 か所（22 通り）。直した後は、21 通りが `en.json` のキーの字と同じで、残る 1 通りは `event.spoken.timed` の例「10:00 to 11:00, Meeting」（%1$@ to %2$@, %3$@ に時刻と題名を入れた形）。前の字の “The event had been changed elsewhere, …” は、記録の 2 か所（GLOSSARY §9 の「決めたこと」の 8、`back/store-1_5-en.md` の第 1 回の S.p.9 の行。どちらも前の字としての記録）のほかに残っていない。
- 判定の前（f918b63）と比べて替わったのは、`docs/SUPPORT.en.md` の 1 行（117 行の引用符の中）、GLOSSARY §9 の注と点、`back/app-1_5.md` の題と頭、`back/store-1_5-en.md` の最後の節、この REVIEW だけ。`tools/`・`Sources/`・`TegakiKit/`・`Tests/`・`Localizable.xcstrings` に差は無い（`git diff --stat`）。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

#### lint

この節の字を入れた後の枝 `r15-w-x` の木で、`/usr/bin/python3 -I tools/l10n/lint.py` は L-1〜L-14 とも ok です（L-2 550 keys・L-6 4,779 translations・L-8 590 uses。L-12 の警告 58 は前からの `maxEm` のあるキーだけで、18 キーには 0）。`build.py --check`（xcstrings は元のとおり）と `baseline.py --check`（`ja-baseline.tsv` は 9cbc3c9 の 516 strings のとおり）も ok です。`tools/typecheck/typecheck.sh` は、そのままと `TYPECHECK_DEFINES=DEBUG` の両方で「all OK」です（作業のフォルダは scratchpad。この作業は `Sources` を替えていない）。

#### 確かめていないこと

- 端末での見え方と読み上げ（VoiceOver で 18 キーを聞くこと、de・fr・疑似のメニューの写真）。D3 の写真と TestFlight で見ます（GLOSSARY §9 の「確かめていないこと」）。
- J2 の幅の数（SF Pro での測り）と、コードの行の番号は J2 の報告の字です。この作業は、`EventMenuBar` と `ToastView` の `.fixedSize()`・`lineLimit(1)`・知らせの行があることを grep で見ただけで、幅は測り直していません。

#### 全部の表（163 行）

逆翻訳の字と R3 の注は [back/app-1_5.md](back/app-1_5.md) の節 3（S.m.1 は [back/store-1_5-en.md](back/store-1_5-en.md) の「第 3 回」）にあります。「訳」の列は、今の `translations/*.json`（S.m.1 は `docs/SUPPORT.en.md`）から機械で写しました（判定の後に替えていないので、R3 が読んだ字と同じ）。「判定 J1」の列は J1 の行ごとの判定とその行に当たる指摘、「判定 J2」の列は J2 のキーごとの判定をその 9 行に当てた物です。理由の要点は上の「キーごとの判定の要点」にあります。「最後」の ○ は、x と should の指摘が無いか直した行で、nit を直していない行と、should がリードへ回った行はそう書きました。

| id | 訳 | 判定 J1 | 判定 J2 | 判定の後 | 最後 |
| --- | --- | --- | --- | --- | --- |
| `event.menu.open`/en | Open | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/zh-Hans | 打开 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/zh-Hant | 打開 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/ko | 열기 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/fr | Ouvrir | ○（nit J1-5） | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/de | Öffnen | ○（nit J1-5） | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/es | Abrir | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/it | Apri | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.open`/pt-BR | Abrir | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/en | Duplicate | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/zh-Hans | 复制 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/zh-Hant | 複製 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/ko | 복제 | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/fr | Dupliquer | ○（nit J1-5） | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/de | Duplizieren | ○（nit J1-5） | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/es | Duplicar | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/it | Duplica | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `event.menu.duplicate`/pt-BR | Duplicar | ○ | ○（幅は should J2-2） | 替えない | ○（訳。幅の should はリードへ） |
| `toast.event.moved`/en | Event moved | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/zh-Hans | 已移动日程 | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/zh-Hant | 已移動行程 | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/ko | 일정을 옮겼어요 | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/fr | Évènement déplacé | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/de | Termin verschoben | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/es | Evento movido | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/it | Evento spostato | ○ | ○ | 替えない | ○ |
| `toast.event.moved`/pt-BR | Evento movido | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/en | Event time changed | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/zh-Hans | 已更改日程时间 | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/zh-Hant | 已更改行程時間 | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/ko | 일정 시간을 변경했어요 | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/fr | Horaire de l’évènement modifié | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/de | Terminzeit geändert | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/es | Horario del evento cambiado | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/it | Orario dell’evento modificato | ○ | ○ | 替えない | ○ |
| `toast.event.resized`/pt-BR | Horário do evento alterado | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/en | Event duplicated | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/zh-Hans | 已复制日程 | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/zh-Hant | 已複製行程 | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/ko | 일정을 복제했어요 | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/fr | Évènement dupliqué | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/de | Termin dupliziert | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/es | Evento duplicado | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/it | Evento duplicato | ○ | ○ | 替えない | ○ |
| `toast.event.duplicated`/pt-BR | Evento duplicado | ○ | ○ | 替えない | ○ |
| `toast.event.undo`/en | Undo | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/zh-Hans | 撤销 | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/zh-Hant | 還原 | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/ko | 실행 취소 | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/fr | Annuler | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/de | Widerrufen | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/es | Deshacer | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/it | Annulla | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undo`/pt-BR | Desfazer | ○（should J1-2 の対象） | ○ | 替えない | ○（訳。契約の字はリードへ） |
| `toast.event.undone`/en | Change undone | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/zh-Hans | 已撤销更改 | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/zh-Hant | 已還原更改 | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/ko | 원래대로 되돌렸어요 | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/fr | Modification annulée | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/de | Änderung rückgängig gemacht | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/es | Cambio deshecho | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/it | Modifica annullata | ○ | ○ | 替えない | ○ |
| `toast.event.undone`/pt-BR | Alteração desfeita | ○ | ○ | 替えない | ○ |
| `toast.event.changedElsewhere`/en | The event was updated elsewhere, so nothing was changed | ○（キーの字。SUPPORT.en の引用は x J1-1） | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/zh-Hans | 日程已在其他地方更新，因此未做任何更改 | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/zh-Hant | 行程已在其他地方更新，因此未做任何更改 | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/ko | 다른 곳에서 일정이 바뀌어 있어서 변경하지 않았어요 | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/fr | L’évènement avait été modifié ailleurs, rien n’a donc été changé | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/de | Der Termin wurde anderswo bearbeitet, daher wurde nichts geändert | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/es | El evento se había modificado en otro lugar, así que no se ha cambiado nada | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/it | L’evento era stato modificato altrove, quindi non è stato cambiato nulla | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.changedElsewhere`/pt-BR | O evento tinha sido alterado em outro lugar, então nada foi mudado | ○ | △（x J2-1・nit J2-3・J2-4） | 替えない | ○（x は SUPPORT.en を直した。nit は記録） |
| `toast.event.cannotMove`/en | This event cannot be changed | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/zh-Hans | 无法更改此日程 | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/zh-Hant | 無法更改此行程 | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/ko | 이 일정은 변경할 수 없어요 | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/fr | Cet évènement ne peut pas être modifié | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/de | Dieser Termin kann nicht geändert werden | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/es | Este evento no se puede cambiar | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/it | Questo evento non può essere modificato | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.cannotMove`/pt-BR | Este evento não pode ser alterado | ○ | △（nit J2-5） | 替えない | ○（nit は記録） |
| `toast.event.useEditor`/en | Change this event on the Edit Event screen | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/zh-Hans | 请在“编辑日程”屏幕中更改此日程 | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/zh-Hant | 請在「編輯行程」畫面中更改此行程 | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/ko | 이 일정은 ‘일정 편집’ 화면에서 변경해 주세요 | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/fr | Pour cet évènement, passez par l’écran « Modifier l’évènement » | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/de | Ändern Sie diesen Termin auf dem Bildschirm „Termin bearbeiten“ | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/es | Cambie este evento en la pantalla “Editar evento” | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/it | Per questo evento, usi la schermata “Modifica evento” | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `toast.event.useEditor`/pt-BR | Altere este evento na tela “Editar evento” | ○ | ○（nit J2-8） | 替えない | ○（nit はリードへ） |
| `event.createHere`/en | Create Event Here | ○ | ○ | 替えない | ○ |
| `event.createHere`/zh-Hans | 在此创建日程 | ○ | ○ | 替えない | ○ |
| `event.createHere`/zh-Hant | 在此製作行程 | ○ | ○ | 替えない | ○ |
| `event.createHere`/ko | 여기에 일정 만들기 | ○ | ○ | 替えない | ○ |
| `event.createHere`/fr | Créer un évènement ici | ○ | ○ | 替えない | ○ |
| `event.createHere`/de | Termin hier erstellen | ○ | ○ | 替えない | ○ |
| `event.createHere`/es | Crear evento aquí | ○ | ○ | 替えない | ○ |
| `event.createHere`/it | Crea evento qui | ○ | ○ | 替えない | ○ |
| `event.createHere`/pt-BR | Criar evento aqui | ○ | ○ | 替えない | ○ |
| `event.drag.recurring`/en | Only this event will be moved. You can change the rest of the series on the Edit Event screen. | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/zh-Hans | 只会移动此次日程。其余各次可在“编辑日程”屏幕中更改。 | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/zh-Hant | 只會移動此次行程。其餘各次可在「編輯行程」畫面中更改。 | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/ko | 이번 일정만 옮겨요. 나머지 반복 일정은 ‘일정 편집’ 화면에서 변경할 수 있어요. | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/fr | Seul cet évènement sera déplacé. Vous pouvez modifier les autres occurrences dans l’écran « Modifier l’évènement ». | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/de | Nur dieser Termin wird verschoben. Die anderen Termine der Serie können Sie auf dem Bildschirm „Termin bearbeiten“ ändern. | ○（nit J1-3） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/es | Solo se moverá este evento. Puede cambiar los demás en la pantalla “Editar evento”. | ○（nit J1-3・J1-4） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/it | Verrà spostato solo questo evento. Può modificare gli altri nella schermata “Modifica evento”. | ○（nit J1-3・J1-4） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.drag.recurring`/pt-BR | Só este evento será movido. Você pode alterar os outros na tela “Editar evento”. | ○（nit J1-3・J1-4） | ○（nit J2-6） | 替えない | ○（nit は記録） |
| `event.spoken.timed`/en | %1$@ to %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/zh-Hans | %1$@至%2$@，%3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/zh-Hant | %1$@至%2$@，%3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/ko | %1$@부터 %2$@까지, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/fr | De %1$@ à %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/de | Von %1$@ bis %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/es | De %1$@ a %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/it | Dalle ore %1$@ alle ore %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.timed`/pt-BR | De %1$@ a %2$@, %3$@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/en | All-day, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/zh-Hans | 全天，%@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/zh-Hant | 整天，%@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/ko | 하루 종일, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/fr | Journée entière, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/de | Ganztägig, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/es | Todo el día, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/it | Tutto il giorno, %@ | ○ | ○ | 替えない | ○ |
| `event.spoken.allDay`/pt-BR | Dia inteiro, %@ | ○ | ○ | 替えない | ○ |
| `event.action.earlier`/en | Move 15 Minutes Earlier | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/zh-Hans | 提前 15 分钟 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/zh-Hant | 提前 15 分鐘 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/ko | 15분 앞당기기 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/fr | Déplacer 15 minutes plus tôt | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/de | 15 Minuten früher | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/es | Mover 15 minutos antes | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/it | Sposta 15 minuti prima | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.earlier`/pt-BR | Mover 15 minutos antes | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/en | Move 15 Minutes Later | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/zh-Hans | 推迟 15 分钟 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/zh-Hant | 延後 15 分鐘 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/ko | 15분 미루기 | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/fr | Déplacer 15 minutes plus tard | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/de | 15 Minuten später | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/es | Mover 15 minutos después | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/it | Sposta 15 minuti dopo | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.later`/pt-BR | Mover 15 minutos depois | ○ | ○（nit J2-7） | 替えない | ○（nit はリードへ） |
| `event.action.previousDay`/en | Move to Previous Day | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/zh-Hans | 移到前一天 | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/zh-Hant | 移到前一天 | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/ko | 전날로 옮기기 | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/fr | Déplacer au jour précédent | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/de | Auf den vorherigen Tag | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/es | Mover al día anterior | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/it | Sposta al giorno precedente | ○ | ○ | 替えない | ○ |
| `event.action.previousDay`/pt-BR | Mover para o dia anterior | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/en | Move to Next Day | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/zh-Hans | 移到后一天 | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/zh-Hant | 移到後一天 | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/ko | 다음 날로 옮기기 | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/fr | Déplacer au jour suivant | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/de | Auf den nächsten Tag | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/es | Mover al día siguiente | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/it | Sposta al giorno successivo | ○ | ○ | 替えない | ○ |
| `event.action.nextDay`/pt-BR | Mover para o dia seguinte | ○ | ○ | 替えない | ○ |
| S.m.1（en。`SUPPORT.en.md` の 78 行。Web の en も同じ字） | A slight movement of your finger changes nothing (the distance you move it is rounded to the nearest 15-minute step). | ○ | —（行が無い） | 替えない | ○（R3 の元を見ない逆翻訳） |

## 23. 1.5 の店と Web の文（新機能の文・App Store の説明の 1.5 の行・審査メモの 1.5 の段・SUPPORT 日英、2026-12-02）

元は契約の第 2 版 §7.4・§7.4.1・§7.5・§7.6（[R1_5_CONTRACT.md](../R1_5_CONTRACT.md)）です。本人の 3 つの問い（契約 §0.4）の答えはまだ無いので、文は全部、既定（問い 1 となりの週・日へ運べる・問い 2 繰り返しの予定は「この回だけ」動かす・問い 3 まだ何も 1.5.1 へ回さない＝全部の機能を書く）の形です。替わった文は 4 つの所にあります。(1) 新機能の文の 8 つの点（`docs/store/source-ja/whatsnew.txt`。契約 §7.4 の `>` の行から機械で写し、判定の後に 4 つ目の点の 2 か所を替えた。最後の点は K-8 の文の 1.5 の形。訳についての 1 行は 1.4.4 と同じ字）。(2) App Store の説明（`ja/description.txt` は新しいファイルで、`source-ja/description-1.5-draft.txt` の【1.5 で足す】の行を 1.5 の 1 行にした字。`source-ja/description.txt` と 11 のフォルダは 2 か所・6 行の挿入（指で動かす・見出し・自由メモ・横つなぎ・拡大と縮小）だけ）。(3) 審査メモの「What is new in 1.5」の 1〜3 と、日本語の要約の 1.5 の文（`docs/store/review-note.txt`）。(4) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい FAQ「予定を指で動かすには？」、版の FAQ の 1 段落、既知の制限の「指で予定を動かす」の行と、その Web のページ（Web の枝 `r15-legal`）。アプリの字は、22 の 3 キーと comment のほかは 1 字も替えていません（新しい 18 キーはまだ無い）。

- **書いた役**: A が ja・source-ja の新機能の文、ja と source-ja の説明、審査メモ、字の選び [PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) を書きました（43a683e）。W が SUPPORT 日英（6a0bc2c）と、その Web のページ（Web の枝 `r15-legal` の bf8a8b9。`r144-legal` の b7e1261 から）を書きました。X が GLOSSARY §9（c618a1e）と、11 のフォルダの新機能の文の訳と説明の 6 行の訳を書きました（3addb37）。どれも手元だけです。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。アプリの語は各言語の今の訳の字か、まだキーの無い語は GLOSSARY §9.2 の字です。
- **元を見ない逆翻訳（1 回目、232 行）**: R が、日本語の元・契約・GLOSSARY・PROPOSALS・README・locales.json・記録・アプリの字を開かずに訳し戻しました（24bc826）。店の文の 143 行（新機能の文の 8 つの点 × 11、説明の新しい 5 行 × 11。en-US の店の文もここ）は [back/store-1_5.md](back/store-1_5.md)、英語の 89 行（審査メモの 1.5 の段 10・SUPPORT.en の新しい FAQ 70・版の段落 1・既知の制限の行 8）は [back/store-1_5-en.md](back/store-1_5-en.md) です。
- **元を見ない逆翻訳として弱い物（判定 J1 の F13）**: R は、役への指示の文で 1.5 の働きの一覧・3 つの問いの既定・言い過ぎを避ける決まり（手のひらは「設計されている」、空いた時間の長押しは画面を開くだけ、保存を押すまで何も保存されない）を先に知り、`git log` の件名で FAQ の日本語の見出し「予定を指で動かすには？」も見ていました。1.4.x の逆翻訳で語の当て方も知っていました（R が各ファイルの頭に正直に書いている。21 の F7 と同じ）。だから、新機能の文の 1 つ目の点の括弧（となりの週・日）、4 つ目の点の 2 文目（この回だけ）、5 つ目の点（設計されている）、3 つ目の点の「開くだけ」と、SUPPORT.en の FAQ の見出しは、元を見ない逆翻訳として弱い物です。判定は、その行も訳の字そのものを日本語の元・アプリの字・GLOSSARY と照らして ○ にしたので、やり直しは要らない、というのが判定の見方です。
- **判定**: 判定の役 2 つ（J1・J2）の報告を、ワークフローがこの節の直しの役に渡しました。**J1** は R の 232 行と 22 の 3 行の 235 行を 1 行ずつ見て、**○ 232・△ 3・× 0**（△ は en-US の新機能の文の 4 つ目の点、審査メモの 1d、SUPPORT.en の S.r.1a）、**指摘は x 0・should 3（F1〜F3）・nit 10（F4〜F13）**としました。J1 の照らした物は、日本語の元、契約（§0.1・§0.5・§3.5・§3.9・§7・0i-48）、アプリの各言語の訳の字、GLOSSARY §9.1・§9.2、2865745 と r144 のファイル（機械で）、lint・build・baseline の 3 つの確かめ（tegaki の python3.12 と /usr/bin/python3 の両方）、字数とバイトです。**J2** はファイルの組ごとに見て、△ は 2 つ（新機能の文の 11 の訳の 4 つ目の点の 3 文目、審査メモの「Holding」）で、ほかは ○、**指摘は should 2・nit 9**としました。J2 の照らした物は、契約 §7.4 の `>` の行（979〜986 行目）と ja の diff、2865745 との `od`、`locales.json` の `copyOf`、`WeekLayoutEngine` の注（自由メモの「2 倍以上」）、`settings.page.span.footer`、契約 §0.1・§3.4・§3.5・§3.8・§3.9・§3.14、Web の `r15-legal` の 38 の項目と SUPPORT の字（機械で）、替えてはいけないファイル（`promo.txt`・`name.txt`・`subtitle.txt`・`keywords.txt`・`urls.txt`・PRIVACY・TERMS・`project.yml`・`InfoPlist.xcstrings`）、commit の件名と末尾の行です（報告の中身から読んだ物）。この節では、J2 の指摘に、報告の並びの順に G1〜G11 の番号を付けました（G1・G2 が should）。J1 と J2 で同じ所を言う指摘は、下の表で 1 行にまとめました。
- **J1 の行の数の小さな食い違い**: J1 の報告の小計は「SUPPORT.en の FAQ は S.p 19 行・○ 70 △ 1」「審査メモは 9 行・○ 8 △ 1」と書きますが、`back/store-1_5-en.md` の id を数えると S.p は 18 行（FAQ は 70 行で ○ 69 △ 1）、審査メモは 10 行（1a〜1e・2a〜2c・3a・3b で ○ 9 △ 1）です。合計の ○ 232・△ 3（235 行）は id の数と合うので、行ごとの判定は替わりません。
- **直し**: 直しの役（X・A・W をもう一度した、この節を書いた Claude）が、should の 3 つ（F1＝G1・F2・F3＝G2）と、nit のうち小さく直せる物（F4＝G4・F5＝G5・F7・F8・F9・G3・G7・G9）を直し、残りの nit（F6・F10＝G6・F11・F12・G8・G10・G11）は理由を書いて直していません。F13 はこの節の頭（上の点）に書きました。判定の後に替えた訳の 21 行（新機能の文 15・審査メモ 3・SUPPORT.en 3）は、直しの役が替えた後の字だけから訳し戻しました（2026-12-02 05:00〜 JST、`back/store-1_5.md`・`back/store-1_5-en.md` の最後の節「2 回目」）。**この Claude は直す前に日本語の元と契約と GLOSSARY と 1 回目の逆翻訳と指摘を読み、替えた訳も自分で書いているので、2 回目は 1 回目の R より弱い、元を見ない逆翻訳です**（21 と同じ形。この作業の場には別の Claude を立てる道具がありませんでした）。2 回目の判定も、同じ Claude が意味と、語と事実の 2 つの見方で行いました。
- **リードの決めの後（第 2 回）**: リードの決め（2026-12-02 05:1x）で替えた 13 行（説明の 1.5.D1 の 11・SUPPORT.en の S.m.1・S.h.6b）は、別の役 R2 の元を見ない逆翻訳（第 2 回、60d89fb）と判定 J3 を通しました。J3 の should で S.m.1 の en をもう一度替え、その逆翻訳は又聞きの形です（この節の最後の「23 の追記」）。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定 J1 | 判定 J2 | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- | --- |
| 新機能の文の 8 つの点（10 の訳） | 80 | ○ 80。should F1（4 つ目の点の 10 行）・nit F9（es の 3 つ目の点）・F8（終日の欄の語・pt-PT の語） | △（4 つ目の点の 3 文目、G1）。nit G3（ko の 5 つ目の点） | 13（4 つ目の点の 3 文目 10・es の 3 つ目の点 2・ko の 5 つ目の点 1） | × 0（替えた 13 行は 2 回目で ○） |
| 新機能の文（en-US。8 つの点） | 8 | ○ 7・△ 1（4 つ目の点、should F2。F1 の対象も） | △（G1） | 1 行の中の 2 文（4 つ目の点の 2 文目と 3 文目） | × 0（2 回目で ○） |
| 説明の新しい 5 行（11 のロケール） | 55 | ○ 55。nit F10（D1） | ○。nit G6（D1） | 0 | ○（nit は記録。リードが決める物） |
| 審査メモの 1.5 の段（1a〜3b） | 10 | ○ 9・△ 1（1d、should F3）。nit F5（2a）・F6（1b・2a）・F7（2c）・F12（3b） | RN-bytes ○・RN-facts △（1d、G2） | 3（1d・2a・2c） | × 0（2 回目で ○） |
| 審査メモの日本語の要約 | — | ○（契約 §7.5 の案のまま。nit F12） | ○ | 0 | ○（日本語の元なので事実と照らした） |
| SUPPORT.en の新しい FAQ | 70 | ○ 69・△ 1（S.r.1a、should F2） | ○。nit G5（S.p.1a）・G7（S.h.5b）・G8・G10 | 3（S.h.5b・S.r.1a・S.p.1a） | × 0（2 回目で ○） |
| SUPPORT.en の版の段落・既知の制限の行（S.v.3・S.l.a〜h） | 9 | ○ 9 | ○ | 0 | ○ |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | ○（`copyOf` でフォルダは無い） | ○ | en-US・fr-FR の字に従って替わる | ○ |
| ja・source-ja の新機能の文 | — | ○（契約の字と 1 字も同じ。should F1・nit F4 の元の字） | ○（WN-ja・WN-source-ja。G1・G4 の元の字） | 2 か所（4 つ目の点の 1 文目に「画面の下に」、3 文目） | ○（契約 §0.1・§3.9 と照らした） |
| ja・source-ja の説明 | — | ○ | ○（DESC-ja・DESC-15-bytes・DESC-facts） | 0 | ○ |
| SUPPORT.md | — | — | ○（SUP-ja-FAQ・SUP-ja-limits-version） | 1（複製の箇条、G7） | ○ |
| Web の `r15-legal`（`app/support.html`・`app/en/support.html`） | — | — | ○（WEB-r15-legal） | SUPPORT 日英と同じ 4 か所 | ○ |
| 文書（逆翻訳のファイルの頭・GLOSSARY §9・README・PROPOSALS・locales.json） | — | nit F8・F11・F13 | nit G9・G11 | GLOSSARY §9.1 の 6・15・22・24 行目と 26 行目・「決めたこと」2 か所・「確かめていないこと」1 点、README の 2 か所、PROPOSALS §1.1〜§1.3・§3・§3.1・§5・§6、`locales.json` の ja の `whatsnewSource`、逆翻訳の 2 つのファイルの頭の追記と「2 回目」、`back/app-1_5.md` の頭 | — |
| **計** | **232** | **○ 229・△ 3・× 0（22 の 3 行を入れて ○ 232）。x 0・should 3・nit 10** | **△ 2・× 0。should 2・nit 9** | **訳 21 行と日本語 2 か所（ja・source-ja の 4 つ目の点、SUPPORT.md の 1 文）** | **× 0** |

**× は 0 です。** 判定の後に替えた訳の 21 行は、2 回目の逆翻訳と判定で 21 行とも ○ です（下の「判定の後に替えた字」）。日本語で替えたのは元の文の 2 つの所（訳し戻す物ではない）で、契約 §0.1・§3.5・§3.8・§3.9 の事実と照らしました。ほかの文は 1 字も替えていないので、1 回目の逆翻訳のままです。契約 §7.3 の「REVIEW の新しい節 23 を作り、× を 0 に」は、店と Web の文については済みです。リードの決めの後に替えた 13 行も、第 2 回の逆翻訳（R2）と判定 J3 で × 0 です（この節の最後の「23 の追記」）。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| F1・G1 | should | 新機能の文の 4 つ目の点の 3 文目（ja・source-ja と 11 のフォルダ。en-GB・en-AU・en-CA・fr-CA も写しで同じ）。元は契約 §7.4 の `>` の行（982 行目） | 「招待された予定や出席者のいる予定は、指では動かさず、編集画面で変えます」が、招待された予定も編集画面へ案内している。けれどアプリは、招待された予定には「この予定は変更できません」と出し、メニューは「開く」だけ。SUPPORT 日英も「変えられない予定」に入れている。編集画面で時刻を変えられるのは、契約が「穴」と呼んで 1.5 では直さないとした所（§3.9・§11.1）で、指で動かさない理由（§0.5「主催者の方の予定を変えてしまうため」）と食い違う。ko・de は「編集画面なら変えられる」とさらに強く読める（R の気づき 1） | 契約 §0.1（変えられない予定は持ち上がらず「この予定は変更できません」、メニューは「開く」だけ。出席者のいる予定は「この予定は、編集画面で変えてください」で「開く」「複製」）、§3.9、§7.1 の `toast.event.cannotMove`・`toast.event.useEditor` の注、SUPPORT.md の「繰り返しの予定・動かせない予定」の 2・4 つ目の箇条 | **直した**（J1 の案の字のまま）: ja・source-ja「招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。」。11 の訳はこの 1 文を GLOSSARY §9.1 の 18〜20 行目の語で訳し直した（括弧で「出席者のいる予定」を語でくり返す。代名詞では 2 つの組のどちらか分からないため）。11 行とも 2 回目で ○（下の 2〜12）。いちばん長い fr-FR でも 2,305 字で、4,000 字の下。**契約 §7.4 の字から離れる所が 2 つになった**（F4 と合わせて）ので、確認ページで本人に見せる。リードが契約の字を守ると決めたときは、16 ロケールのこの 1 文を前の字に戻し、理由（招待された予定を編集画面へ案内するのは、契約が直さないとした穴への案内になること）をこの節に足す（判定の案）。PROPOSALS §1.1 (b)・§1.2・§5 の新しい行、README、`locales.json`、GLOSSARY §9 の「決めたこと」も直した |
| F2 | should | `en-US/whatsnew.txt` の 4 つ目の点の 2 文目と、`SUPPORT.en.md` の S.r.1a（同じ文） | 「A repeating event is moved for “This Event Only”.」は英語として不自然（for のつなぎ方）。en-US の字は en-GB・en-AU・en-CA にも入り、SUPPORT.en は公開のページ | R の逆翻訳は意味が合っていた（「この予定だけ、として動く」）。fr・de・it・es・pt は「その回だけが動く（ボタンの名前を括弧で）」の形 | **直した**（判定の字のまま）: 「For a repeating event, only that occurrence is moved (“This Event Only”).」。新機能の文と SUPPORT.en と Web の en のページ。GLOSSARY §9.1 の 15 行目の注と PROPOSALS §1.2 の行も直した。2 回目で ○（下の 1・20） |
| F3・G2 | should | 審査メモの「What is new in 1.5」の 1 の 4 文目（RN15.1d） | 「Holding without moving shows …」だと、押さえている間にメニューとつまみが出るように読める。アプリでは、長押しして動かさずに指を離した時に出る。審査の人の確かめ方に効く（R の気づき 3） | 契約 §0.1、§3.5 の `.ended(moved: false)`。新機能の文の 2 つ目の点と SUPPORT の S.h.1 も「動かさずに離すと」。README の 1.5 の審査メモの説明も同じ | **直した**（判定の字のまま）: 「Lifting without moving shows …」。Holding と Lifting は同じ 7 字で ±0 バイト。2 回目で ○（下の 16）。PROPOSALS §3.1 に (c) として書いた |
| F4・G4 | nit | ja・source-ja の 4 つ目の点の「すぐ下に出る「取り消す」」（契約 §7.4 の字） | ja だけを読むと「予定のすぐ下」とも取れる。11 の訳は「画面の下にすぐ出るメッセージの」と書き足していて、ja より詳しい | 契約 §0.1「動かした後は、画面の下に…10 秒出ます」。11 の訳の字は X が PROPOSALS §1.2 でわざと書き足したと書いている | **直した**: ja・source-ja を「**画面の下に**すぐ出る「取り消す」」にした。判定の案の「画面の下に出る」から「すぐ」は消さなかった（契約の字で、11 の訳の right away・aussitôt・sofort・subito・enseguida・logo・随即・隨即・바로 とも合う。足したのは「画面の」だけ）。訳は替えていない（「メッセージ」は訳が足した字のまま。トーストの文を指す）。GLOSSARY §9 の「決めたこと」の ja の例も直した |
| F5・G5 | nit | 審査メモの 2 の 1 文目（RN15.2a「Apple Pencil still only writes」）と SUPPORT.en の S.p.1a「Apple Pencil is still only for writing.」（Web の en も） | 既知の制限（S.l.c、契約 0i-48）では、週・日の上の終日の欄のメニューは Apple Pencil の長押しでも開く。審査の人が Pencil で終日の欄を長押しすると、「only writes」と違って見えるおそれがある。ja の FAQ は「書くためのもの」で「だけ」は無い（R の気づき 2） | 契約 §0.1（Pencil で予定を押しても動かない）・§3.8・0i-48。SUPPORT.en の S.p.1b は「Pencil で押しても予定は動かない」。新機能の文の W5 はどの言語も「書くための物」で「だけ」は無い | **直した**: 審査メモは J1 の案の「Apple Pencil never moves events;」（+1 バイト）。SUPPORT.en と Web の en は J2 の案の「Apple Pencil is still for writing, as before.」（新機能の文の en-US の 5 つ目の点の 1 文目と同じ字）。2 回目で ○（下の 17・21）。審査メモの日本語の要約の「Apple Pencil は書くだけ」は**替えていない**（契約 §7.5 の案の字で、審査の人は英語を読む。替えると契約の字から離れる所が増え、バイトも +6）。リードが要約もそろえると決めたら「Apple Pencil では動かない」にする（3,986 バイト） |
| F6 | nit | 審査メモの 1b（0.5 s; 0.7 s）と 2a（1.5 s） | 長押しの時間と手のひらの数は仮の数で、確かめ表の結果で直す（契約 §0.5）。SUPPORT と新機能の文は数を書いていないが、審査メモは書いている | 契約 §0.5・§3.2・§3.3 | **直さない**（今の数は契約のとおり）。確かめ表の後に数を替えたら審査メモの数も替えて測り直す手順を、記録 `docs/R1_5.md`（リードのファイル）の D3・D4 の段取りに 1 行足すのはリードの段（PROPOSALS §3.1 の下に書いた） |
| F7 | nit | 審査メモの 2 の 3 文目（RN15.2c） | 「within the full access already requested」は、何のフルアクセスかが書かれていない。許可の説明の文を替えない代わり（0i-34）に置いた 1 文なので、審査の人にとって大事な語（R の気づき 4） | 契約 §7.5・§7.7 | **直した**: 「within the full calendar access already requested」（+9 バイト）。2 回目で ○（下の 18） |
| F8 | nit | GLOSSARY §9.1 | (a) PROPOSALS §1.2 が「判定で ○ なら行を足す」とした「週・日の上の終日の欄」の語が表に無い。判定は ○。(b) pt-PT の um intervalo de tempo livre（22 行目）と a hora（6 行目）に pt-PT の注が無い | 11 の新機能の文の 2 つ目の点の終日の欄の字（機械で照らした）。説明の「終日の予定」の行（9 行目）の語 | **直した**: §9.1 に 26 行目（終日の欄。各言語の字は新機能の文の字と同じ）を足し、22 行目と 6 行目に pt-PT の注を足した |
| F9 | nit | es-MX・es-ES の新機能の文の 3 つ目の点（un espacio libre。GLOSSARY §9.1 の 22 行目の es） | ほかの言語は「時間帯」の語なのに、es だけ「空いた所」。後ろの esa hora で時刻の話と分かるが、紙の空いた所とも取れる余地が少しある（R の気づき 8） | it の una fascia oraria libera と同じ形の語がある | **直した**（判定の字のまま）: 「Si mantiene pulsada con el dedo una franja horaria libre, …」（pulsada は franja に合わせた）。GLOSSARY §9.1 の 22 行目と PROPOSALS §1.2 も。2 回目で ○（下の 13・14） |
| F10・G6 | nit | 説明の 1.5 の行（ja・source-ja と 11 のフォルダの D1） | 「週・日のページでは、予定を指で長押しして、時刻や日、長さを変えることもできます」は、動かせる予定（時刻のある、自分の、1 日の中の予定）に限ると書いていない。長さも長押しの後のつまみで変えると書いていない（R の気づき 10） | 契約 §3.4・§3.8・§3.9。SUPPORT は「時刻のある予定」と書く。説明の「こともできます」の範囲で、言い過ぎとまでは言えない（J1） | **直さない**（J1 の案のとおり記録だけ）。直すなら「週・日のページでは、時刻のある予定を指で長押しして…」で 16 ロケールとも替える（ほかの行は 1 バイトも替えない決まりはそのまま）。リードが残している問い（説明に「長押しで予定を作る」の 1 文を足すか。PROPOSALS §2.1）と一緒に決める（PROPOSALS §6 に書いた） |
| F11 | nit | `back/store-1_5.md` の頭の「機械で照らしたこと」 | R の字数は L-9 の数え方より 1 多い（末尾の改行を数えている） | 例: 新機能の文の en-US 1,810／1,809、fr-FR 2,276／2,275、説明の fr-FR 3,665／3,664 | **記録だけ**（R のファイルは替えない）。正しい数は L-9 の数え方で、PROPOSALS §1.3・§2.3 と、この節の「字数とバイト」の数 |
| F12 | nit | 審査メモの英語の 1.5 の段と日本語の要約 | 1.4.4 の段の「Unchanged: … purchases and the age rating」が外れ、英語は App Privacy だけになった。日本語の要約は今も「データ・購入・年齢区分は同じ」と言う（R の気づき 6） | 契約 §7.5 の字のとおり。残りは 20 バイト | **記録だけ**。年齢区分の問いが出たら、契約 §0.4 のとおり別に扱う |
| F13 | nit | `back/store-1_5.md`・`store-1_5-en.md`・`app-1_5.md` の頭 | R は役への指示の文で働きの一覧と 3 つの問いの既定を先に知り、`git log` の件名で FAQ の日本語の見出しも見ていた | R が正直に書いている | **この節の頭に「弱い物」として書いた**。判定は訳の字そのものを照らして ○ なので、やり直しは要らない |
| G3 | nit | `ko/whatsnew.txt` の 5 つ目の点と GLOSSARY §9.1 の 24 行目の ko | 「움직이지 않도록 했어요（動かないようにしました）」は 11 の訳の中でいちばん言い切りに近い。ほかの 10 は「設計されている」の形（R の気づき 2） | 契約 §7.4 の言い過ぎをしない決まり | **直した**（判定の字のまま）: 「움직이지 않도록 설계했어요」。GLOSSARY §9.1 の 24 行目も。2 回目で ○（下の 15） |
| G7 | nit | SUPPORT 日英の FAQ の「複製」の箇条（「写しは、そのまま指で動かせます」） | メニューの「複製」は日をまたぐ予定・長さ 0 の予定・終日の予定にも出るが、その写しは指で動かせない | 契約 §3.5・§3.8 | **直した**（判定の字のまま）: ja「時刻のある予定の写しは、そのまま指で動かせます。」、en「A copy of a timed event can be moved with your finger right away.」。Web の 2 ページも。「時刻のある予定」は FAQ の 1 文目と同じ使い方で、日をまたぐ予定などは同じ FAQ の S.r.3a が別に言う。en は 2 回目で ○（下の 19） |
| G8 | nit | SUPPORT 日英の「月と年のページの予定と…長押しすると、メニューが出ます」と新機能の文の 2 つ目の点 | 年のページの細いチップ（タップすると日のページへ行く物）は長押ししても何もしない（§3.8） | 契約 §0.1 も同じように広く言う | **直さない**（判定のとおり、契約の字と同じ程度にまとめた言い方） |
| G9 | nit | `docs/store/locales.json` の ja の `whatsnewSource` の最後 | 「説明は 1.2 のまま（ここに置かない）」のままで、今は `ja/description.txt` が 1.5 の ja の説明 | README の `ja/` の行は直してあった | **直した**: 最後を「説明は 1.5 から ja/description.txt（…fields には入れていないので L-9 は読まない…）」にした。同じ値の頭の「字は契約のまま」も、判定の後の 2 か所の替えの字にした（JSON として読めることを確かめた） |
| G10 | nit | SUPPORT.en の VoiceOver の例「10:00 to 11:00, Meeting」 | 読み上げの時刻はアプリの言葉の短い時刻の形で作る（§3.14・§7.1）。en では「10:00 AM」の形になる見込みで、例と違って聞こえうる | 時刻の字は `DateFormatter` の短い時刻の形（契約 §7.1）で、12 時間か 24 時間かはロケールの作り方と端末の設定で替わる。読み上げの名前のキー（`event.spoken.timed`）はまだ無い（V の D1v） | **直さない**。例は「for example」で、ja の例「10:00から11:00、会議」と同じ形のまま。18 キーを足した後に、22 で読み上げの名前と一緒に見る（GLOSSARY §9 の「確かめていないこと」にも、TestFlight で VoiceOver を聞く項がある） |
| G11 | nit | 契約 0i-32（「約 3,855 バイト」）と `docs/R1_5.md` | 契約の中で数が食い違う（0i-32 は約 3,855、§7.5 と 0i-34 は 3,951）。§7.5 は入れ替えた後のバイト数を `docs/R1_5.md` に書くと決めているが、まだ書いていない | 今のファイルは 3,980 バイト | **直さない**（リードのファイル）。リードが `docs/R1_5.md` に 3,980 バイト（替えた理由は PROPOSALS §3.1 の (a)〜(e)）と書き、0i-32 の数を直す |

### R の気づきの扱い（上の表に無い物）

R の気づきは 3 つのファイルの最後にあります（直していない物を含めて、扱いをここに書きます）。

- `store-1_5.md` の 1 → F1（直した）。2 → G3（直した）。3（2 つ目の点は、どの予定にも 3 つの選びがあるように読める）→ **替えない**。2 つ目の点は動かせるふつうの予定の話で、4 つ目の点が招待された予定と出席者のいる予定を別に言う（PROPOSALS §1.1 の表の 2）。メニューの違いは SUPPORT が言う。判定も ○。4（fr Annuler・it Annulla は Cancel とも読める）→ 店の文は ○（トーストのボタンは 1 つで、キャンセルと並ばない。GLOSSARY §9 の「決めたこと」）。アプリの 18 キーのときに 22 でもう一度見る。5（zh・ko の「メモ」の欄の語の重なり、ko の 참석자）→ **替えない**。zh・ko は日の右の列をアプリの `paper.memo` の字を引用符で囲んで書き（“备忘”栏・「備忘」欄・‘메모’ 칸）、月の下のメモ欄は引用符なし（下方的备忘栏 など）で分けている（判定 J1 の description.zh-Hans の行で ○）。ko の 참석자 は GLOSSARY §9.1 の 19 行目の語で、F1 の直しの後は 2 つの組とも「指では動かせない」と言い、編集画面へ案内するのは 참석자가 있는 일정 だけになった。読みの重なりは残るので記録する（母語の人の確認は無い）。6（つまみの語が言語ごとにばらばら）→ **替えない**。GLOSSARY §9 の「決めたこと」のとおり、各言語の Apple の記事の語（pt-PT は Apple のポルトガルの記事の pontas de seleção）。つまみはアプリの字に無い（18 キーにも無い）ので、アプリの中でそろえる語は無い。7（引用符の中の名前）→ 判定 J1 が 11 のフォルダとも、アプリの名前が今の訳か GLOSSARY §9.2 の字と同じことを機械で照らして ○。en の画面の名に引用符が無いのは GLOSSARY §9.1 の 20・21 行目の決まりで、替えない。8 → F9（直した）。9（es-MX の mantener pulsado・Añadir と、前からの行の agregar）→ **替えない**。アプリの es は 1 つで、店の文の画面の名前と長押しの語はアプリの es の字（README の決まり、GLOSSARY §9 の「決めたこと」）。前からの説明の行の agregar はそのまま（1.5 では説明のほかの行を 1 バイトも替えない）。10 → F10（リードが決める物）。11（↶ の条件を書かない）→ **替えない**。条件は SUPPORT の FAQ（S.m.5c）が言う（PROPOSALS §1.1 の表の 4。判定も ○）。12（pt-PT の Apagar と前からの行の eliminar）→ **替えない**。Apagar はアプリの pt-BR のメニューの字（README の決まり）。前からの行は替えない。13（既定と決まりが字に出ている）→ ○（判定 J2 の WN-defaults と同じ）。14 → 前半は F2（直した）。後半（W7 の「paper」）は **替えない**（GLOSSARY §2 の語で、店の説明も 1.2 から paper と言う）。
- `store-1_5-en.md` の 1 → F1。2 → F5（審査メモと S.p.1a を直した。既知の制限の S.l.c は契約 0i-48 のとおり残す）。3 → F3（直した）。4 → F7（直した）。5（審査メモは「View Only では動かすと購入の画面」、SUPPORT.en は「動かせない（Open は使える）」）→ **替えない**。どちらも契約 §0.1・§7.5 の事実で、矛盾ではない（SUPPORT は購入の画面のことを書いていないだけ）。6 → F12（記録）。7（審査メモのバイト数）→ 今は 3,980 バイトで、上限 4,000 の下（README の上限。20 バイト残る）。8（「picked up」が SUPPORT.en に新しく 9 回）→ **替えない**。GLOSSARY §9.1 の 2 行目の en の語で、新機能の文は move だけを使う。18 キーの en（§9.2）はこの語を使わない。9（S.h.5f・S.h.2b・S.m.5c の読みにくさ）→ **替えない**。S.h.5f は契約 §0.6・§3.11（編集の画面で写しを保存・削除した後は、取り消しの枠を捨てる）の事実。S.h.2b はトースト `toast.event.resized` の en（GLOSSARY §9.2 の 4。つまみは始まりか終わりの時刻を変えるので time の語）。S.m.5c は長いが、契約 §3.11 の条件をどれも書いている。10（S.h.6b は ↶ を書かない・S.m.2b・RN15.1c と繰り返しの予定）→ **替えない**。削除は ↶ でも戻らない（契約 §3.11「削除は取り消せない」）ので、S.h.6b に「or ↶」を足すのは正しいが、判定の指摘ではなく、今の字も間違いではない。足すならリードが決める（SUPPORT 日英と Web の 4 か所）。審査メモに繰り返しの予定の保存の時を書く余り（20 バイト）は無い。11（News の節）→ **替えない**。SUPPORT の News の節は休みのお知らせと規約の更新だけで、1.2 から版ごとの行は足していない。
- `app-1_5.md` の 1〜3 → 22 に書いた。

### 判定の後に替えた字（2 回目の逆翻訳と判定）

替えた後の字だけから、直しの役が訳し戻しました（`back/store-1_5.md`・`back/store-1_5-en.md` の「2 回目」。上の「直し」の断りのとおり弱い形）。判定は同じ Claude の 2 つの見方です。**意味**: 逆翻訳と訳の字を、日本語の元（`docs/store/source-ja/whatsnew.txt`、審査メモの日本語の要約、`docs/SUPPORT.md` の同じ文）と照らす。**語と事実**: 語を GLOSSARY §9.1（18〜20・22・24 行目）とアプリの各言語の今の訳の字と機械で照らし、中身を契約（§0.1・§3.3・§3.5・§3.8・§3.9・§7.7）と照らす。「前の訳」「新しい訳」の列は、替えた文だけを、24bc826 のファイルと今のファイルから機械で写して照らしました。

| # | id | 元の日本語 | 前の訳 | 新しい訳 | 逆翻訳（2 回目） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5.W4.en-US（2 文目） | 繰り返しの予定は「この回だけ」動かします。 | A repeating event is moved for “This Event Only”. | For a repeating event, only that occurrence is moved (“This Event Only”). | 繰り返しの予定では、その回だけが動きます（「This Event Only」（この予定だけ））。 | ○ | ○ | F2。fr・de・it・es・pt と同じ「その回だけが動く（ボタンの名前を括弧で）」形。This Event Only は `recurrence.thisEvent` の en（§9.1 の 15 行目。注を足した）。SUPPORT.en の S.r.1a と同じ字（下の 20）。en-GB・en-AU・en-CA も同じ字 |
| 2 | 1.5.W4.en-US（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Events you were invited to and events with invitees cannot be moved with your finger; change them on the Edit Event screen. | Events you were invited to and events with invitees cannot be moved with your finger (change events with invitees on the Edit Event screen). | 招待された予定と、招待した人のいる予定は、指では動かせません（招待した人のいる予定は、Edit Event（予定を編集）の画面で変えてください）。 | ○ | ○ | F1。events with invitees は GLOSSARY §9.1 の 19 行目、the Edit Event screen は 20 行目（引用符なし）。括弧は 2 つ目の組だけを編集画面へ案内し、ja の括弧と同じ。招待された予定を編集画面へ案内する読みは無くなった |
| 3 | 1.5.W4.zh-Hans（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | 受邀参加的日程和有受邀人的日程不能用手指移动，请在“编辑日程”屏幕中更改。 | 受邀参加的日程和有受邀人的日程不能用手指移动（有受邀人的日程请在“编辑日程”屏幕中更改）。 | 招待を受けて参加する予定と、招待された人のいる予定は、指で動かせません（招待された人のいる予定は、「予定を編集」の画面で変えてください）。 | ○ | ○ | F1。受邀参加的日程・有受邀人的日程・“编辑日程”屏幕 は §9.1 の 18〜20 行目（機械で照らした）。括弧は全角で、ja と同じ所 |
| 4 | 1.5.W4.zh-Hant（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | 受邀參加的行程和有受邀者的行程無法用手指移動，請在「編輯行程」畫面中更改。 | 受邀參加的行程和有受邀者的行程無法用手指移動（有受邀者的行程請在「編輯行程」畫面中更改）。 | 招待を受けて参加する予定と、招待された人のいる予定は、指で動かすことができません（招待された人のいる予定は、「予定を編集」の画面で変えてください）。 | ○ | ○ | F1。受邀參加的行程・有受邀者的行程・「編輯行程」畫面 は §9.1 の 18〜20 行目（機械で照らした） |
| 5 | 1.5.W4.ko（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | 초대받은 일정이나 참석자가 있는 일정은 손가락으로 옮기지 않고 ‘일정 편집’ 화면에서 바꿔요. | 초대받은 일정이나 참석자가 있는 일정은 손가락으로 옮길 수 없어요(참석자가 있는 일정은 ‘일정 편집’ 화면에서 바꿔요). | 招待された予定や参加者のいる予定は、指で移せません（参加者のいる予定は「予定の編集」の画面で変えます）。 | ○ | ○ | F1。초대받은 일정・참석자가 있는 일정・‘일정 편집’ 화면 は §9.1 の 18〜20 行目。1 回目の R の気づき 1（「編集画面なら変えられる」と強く読める）は、옮길 수 없어요 と括弧で解けた。참석자 が招待された予定にも当たる読みの重なりは、§9.1 の 19 行目の語のまま残る（記録） |
| 6 | 1.5.W4.fr-FR（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Les évènements reçus en invitation et les évènements avec des invités ne se déplacent pas au doigt : passez par l’écran « Modifier l’évènement » pour les changer. | Les évènements reçus en invitation et les évènements avec des invités ne peuvent pas être déplacés au doigt (pour les évènements avec des invités, passez par l’écran « Modifier l’évènement »). | 招待として受け取った予定と、招待客のいる予定は、指では動かせません（招待客のいる予定は、「予定を変更」の画面を通してください）。 | ○ | ○ | F1。évènements reçus en invitation・évènements avec des invités・l’écran « Modifier l’évènement » は §9.1 の 18〜20 行目。括弧の passez par は §9.2 のトースト（10）と同じ形。« » の内側は改行しない空白（機械で照らした） |
| 7 | 1.5.W4.de-DE（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Termine, zu denen Sie eingeladen wurden, und Termine mit eingeladenen Personen werden nicht mit dem Finger verschoben, sondern auf dem Bildschirm „Termin bearbeiten“ geändert. | Termine, zu denen Sie eingeladen wurden, und Termine mit eingeladenen Personen können nicht mit dem Finger verschoben werden (Termine mit eingeladenen Personen ändern Sie auf dem Bildschirm „Termin bearbeiten“). | あなたが招待された予定と、招待された人のいる予定は、指ではずらせません（招待された人のいる予定は、「予定を編集」の画面で変えます）。 | ○ | ○ | F1。§9.1 の 18〜20 行目の字（機械で照らした）。1 回目の sondern の説明の形（R の気づき 1）が無くなった |
| 8 | 1.5.W4.it（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Gli eventi ricevuti come invito e gli eventi con invitati non si spostano con il dito: per cambiarli, usi la schermata “Modifica evento”. | Gli eventi ricevuti come invito e gli eventi con invitati non si possono spostare con il dito (per cambiare gli eventi con invitati, usi la schermata “Modifica evento”). | 招待として受け取った予定と、招待客のいる予定は、指では動かせません（招待客のいる予定を変えるには、「予定を変更」の画面を使ってください）。 | ○ | ○ | F1。§9.1 の 18〜20 行目の字。括弧は modificare を 2 回続けない形（cambiare）のまま |
| 9 | 1.5.W4.pt-BR（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Eventos recebidos como convite e eventos com convidados não são movidos com o dedo: altere-os na tela “Editar evento”. | Eventos recebidos como convite e eventos com convidados não podem ser movidos com o dedo (altere os eventos com convidados na tela “Editar evento”). | 招待として受け取った予定と、招待客のいる予定は、指では動かせません（招待客のいる予定は「予定を編集」の画面で変えてください）。 | ○ | ○ | F1。§9.1 の 18〜20 行目の字（機械で照らした） |
| 10 | 1.5.W4.pt-PT（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Os eventos recebidos como convite e os eventos com convidados não são movidos com o dedo: altere-os no ecrã “Editar evento”. | Os eventos recebidos como convite e os eventos com convidados não podem ser movidos com o dedo (altere os eventos com convidados no ecrã “Editar evento”). | 招待として受け取った予定と、招待客のいる予定は、指では動かせません（招待客のいる予定は「予定を編集」の画面で変えてください）。 | ○ | ○ | F1。アプリの pt-BR の語（README の決まり）。pt-BR との違いは冠詞と no ecrã だけ |
| 11 | 1.5.W4.es-MX（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Los eventos recibidos como invitación y los eventos con invitados no se mueven con el dedo: cámbielos en la pantalla “Editar evento”. | Los eventos recibidos como invitación y los eventos con invitados no se pueden mover con el dedo (cambie los eventos con invitados en la pantalla “Editar evento”). | 招待として受け取った予定と、招待客のいる予定は、指では動かせません（招待客のいる予定は「予定を編集」の画面で変えてください）。 | ○ | ○ | F1。§9.1 の 18〜20 行目の字（画面の題名はアプリの es の字） |
| 12 | 1.5.W4.es-ES（3 文目） | 招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。 | Los eventos recibidos como invitación y los eventos con invitados no se mueven con el dedo: cámbielos en la pantalla “Editar evento”. | Los eventos recibidos como invitación y los eventos con invitados no se pueden mover con el dedo (cambie los eventos con invitados en la pantalla “Editar evento”). | （es-MX と同じ） | ○ | ○ | F1。es-MX と 1 字も同じ（機械で照らした） |
| 13 | 1.5.W3.es-MX（前半） | 空いている時間を指で長押しすると、その時間の入った予定の作成画面が開きます | Si mantiene pulsado con el dedo un espacio libre, se abre la pantalla “Añadir evento” con esa hora ya indicada | Si mantiene pulsada con el dedo una franja horaria libre, se abre la pantalla “Añadir evento” con esa hora ya indicada | 空いている時間帯を指で押したままにすると、その時刻がもう入った「予定を追加」の画面が開きます | ○ | ○ | F9。franja horaria は「時間帯」で、ほかの言語の time slot・créneau・fascia oraria・horário と同じく時間の語。GLOSSARY §9.1 の 22 行目も替えた。pulsada は franja に合わせた形（W1 の「mantenga pulsado un evento」は evento に合わせた形）。括弧は替えていない |
| 14 | 1.5.W3.es-ES（前半） | 空いている時間を指で長押しすると、その時間の入った予定の作成画面が開きます | Si mantiene pulsado con el dedo un espacio libre, se abre la pantalla “Añadir evento” con esa hora ya indicada | Si mantiene pulsada con el dedo una franja horaria libre, se abre la pantalla “Añadir evento” con esa hora ya indicada | （es-MX と同じ） | ○ | ○ | F9。es-MX と 1 字も同じ（機械で照らした） |
| 15 | 1.5.W5.ko（2 文目） | Pencil で書いているときと書き終えてすぐは、手のひらが予定に触れても予定が動かないようにしています。 | Apple Pencil로 쓰고 있을 때와 다 쓴 직후에는 손바닥이 일정에 닿아도 일정이 움직이지 않도록 했어요. | Apple Pencil로 쓰고 있을 때와 다 쓴 직후에는 손바닥이 일정에 닿아도 일정이 움직이지 않도록 설계했어요. | Apple Pencil で書いているときと、書き終えた直後は、手のひらが予定に触れても予定が動かないように設計しました。 | ○ | ○ | J2 の nit（R の気づき 2）。ほかの 10 の訳の「設計されている」の形にそろった。「必ず動かない」と言い切らない（契約 §7.4 の決まり）。GLOSSARY §9.1 の 24 行目も替えた |
| 16 | RN15.1d | （要約）指で予定を動かせるようになりました（週・日のページで長押しして時刻・日・長さを変える。開く・複製・削除のメニュー。取り消せる。Apple Pencil は書くだけ）。 | Holding without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. | Lifting without moving shows Open, Duplicate and Delete (Delete asks first) and handles for the length. | 動かさずに（指を）離すと、Open（開く）・Duplicate（複製）・Delete（削除）（Delete は先に確かめます）と、長さのためのハンドルが出ます。 | ○ | ○ | F3・J2 の should。メニューとつまみは動かさずに指を離したとき（契約 §0.1、§3.5 の `.ended(moved: false)`）。新機能の文の 2 つ目の点・SUPPORT の S.h.1 と同じ事。±0 バイト。要約の「開く・複製・削除のメニュー」は替えていない |
| 17 | RN15.2a | （要約）指で予定を動かせるようになりました（週・日のページで長押しして時刻・日・長さを変える。開く・複製・削除のメニュー。取り消せる。Apple Pencil は書くだけ）。 | 2. Apple Pencil still only writes; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. | 2. Apple Pencil never moves events; the app is designed to ignore a palm while the Pencil writes and for 1.5 s after. | 2. Apple Pencil で予定が動くことはありません；アプリは、Pencil が書いている間とその後 1.5 秒は、手のひらを無視するように設計されています。 | ○ | ○ | F5・J2 の nit。Pencil で予定を押しても動かない（契約 §0.1・§3.3）。終日の欄のメニューが Pencil の長押しでも開くこと（0i-48、S.l.c）は、予定を動かすことではないので食い違わない。+1 バイト。要約の「Apple Pencil は書くだけ」は契約 §7.5 の案のまま（指摘と扱いの F5） |
| 18 | RN15.2c | （要約）指で予定を動かせるようになりました（週・日のページで長押しして時刻・日・長さを変える。開く・複製・削除のメニュー。取り消せる。Apple Pencil は書くだけ）。 | Events change only after the user's own touch, within the full access already requested. | Events change only after the user's own touch, within the full calendar access already requested. | 予定は、使う人自身のタッチの後にだけ、すでに求めているカレンダーのフルアクセスの範囲の中で変わります。 | ○ | ○ | F7。許可の説明の文を替えない代わり（0i-34、契約 §7.7）の 1 文で、カレンダーのフルアクセスと字に出た。+9 バイト。要約にはこの文に当たる字が無い（契約 §7.5 の案のまま） |
| 19 | S.h.5b | 時刻のある予定の写しは、そのまま指で動かせます。 | You can move the copy with your finger right away. | A copy of a timed event can be moved with your finger right away. | 時刻のある予定の写しは、すぐに指で動かせます。 | ○ | ○ | J2 の nit（複製の写し）。日をまたぐ予定・長さ 0 の予定・終日の予定の写しは指で動かせない（契約 §3.5・§3.8）。「時刻のある予定」は FAQ の 1 文目（S.m.0a）と同じ使い方で、日をまたぐ予定などは同じ FAQ の S.r.3a が別に言う。SUPPORT.md の同じ文も替えた（下の 23） |
| 20 | S.r.1a | 繰り返しの予定は、「この回だけ」動かします。 | A repeating event is moved for “This Event Only”. | For a repeating event, only that occurrence is moved (“This Event Only”). | 繰り返しの予定では、その回だけが動きます（「This Event Only」（この予定だけ））。 | ○ | ○ | F2。新機能の文の en-US の 4 つ目の点の 2 文目（上の 1）と同じ字（機械で照らした） |
| 21 | S.p.1a | Apple Pencil は、今までどおり書くためのものです。 | Apple Pencil is still only for writing. | Apple Pencil is still for writing, as before. | Apple Pencil は、今までどおり、今も書くためのものです。 | ○ | ○ | F5・J2 の nit。ja の FAQ（「だけ」が無い）と新機能の文の en-US の 5 つ目の点の 1 文目（機械で照らして同じ字）にそろった。既知の制限の S.l.c とぶつからない |
| 22 | ja・source-ja の 4 つ目の点（日本語の元そのものを替えた） | 前の字「…すぐ下に出る「取り消す」か、…。…招待された予定や出席者のいる予定は、指では動かさず、編集画面で変えます。」→ 新しい字「…画面の下にすぐ出る「取り消す」か、…。…招待された予定や出席者のいる予定は、指では動かせません（出席者のいる予定は、編集画面で変えます）。」 | — | —（訳は上の 1〜12。1 文目の訳は替えていない） | （元の文なので訳し戻さない） | — | ○ | F4（「画面の」を足しただけ。J1 の案の「画面の下に出る」から「すぐ」は消さなかった（契約の字で、11 の訳の right away・aussitôt・sofort・subito・enseguida・logo・随即・隨即・바로 とも合う））と F1（J1 の案の字のまま）。契約 §0.1 の「画面の下に…10 秒」・招待された予定は「この予定は変更できません」・出席者のいる予定は「この予定は、編集画面で変えてください」と同じ事。契約 §7.4 の字との違いはこの 2 か所だけ（機械で照らした）。L-9 ja 597 → 613、source-ja 642 → 658 |
| 23 | SUPPORT.md の「複製」の箇条（日本語の元そのものを替えた） | 前の字「写しは、そのまま指で動かせます。」→ 新しい字「時刻のある予定の写しは、そのまま指で動かせます。」 | — | —（英語は上の 19） | （元の文なので訳し戻さない） | — | ○ | J2 の nit の字のまま。契約 §3.5・§3.8（日をまたぐ予定・長さ 0・終日の予定の写しは指で動かせない） |

- **結果**: 訳の 21 行で、意味 ○ 21、語と事実 ○ 21、× 0・△ 0。日本語の 2 つの所は契約の事実と照らして ○。
- **GLOSSARY・README・PROPOSALS・locales.json**: 店の文の字のほかに、GLOSSARY §9.1 の 6 行目（pt-PT の注）・15 行目（en の注）・22 行目（es の字と pt-PT の注）・24 行目（ko の字）・26 行目（終日の欄、新しい行）と「決めたこと」の 2 か所（ja の「画面の下に」、招待された予定と出席者のいる予定の店の文の言い方）と「確かめていないこと」の最後の点、`docs/store/README.md` の新機能の文の表の 1.5 の行（8 つの点の中身・2 か所の替え・字数・この節）と審査メモの「1.5 から」の段（バイト・(c)〜(e)・要約・残り 20 バイト）、PROPOSALS_1_5 の §1.1（見出し・(a)(b)・字数・表の 4）・§1.2（すぐ下・繰り返し・招待・空いている時間・手のひらの行）・§1.3（字数）・§3（バイトと新しい段）・§3.1（(c)〜(e)・F6 の手順）・§5（契約 §0.5 の替えの行）・§6（判定の結果とリードが決めること）、`locales.json` の ja の `whatsnewSource`、`back/app-1_5.md` の頭（22）を直した。

### 元を見ない逆翻訳がまだの物

- 無し（この節の 232 行と、判定の後に替えた 21 行）。ただし 21 行の 2 回目は、直した Claude が訳し戻した弱い形です。別の Claude の 2 回目が要るとリードが決めたときは、上の表の id と「新しい訳」の列だけを渡せます。
- 判定の後に足した GLOSSARY §9.1 の 26 行目の語（終日の欄）は、新機能の文の 2 つ目の点の字そのもので、1 回目の R を通っています。22 行目の es の新しい字（una franja horaria libre）は 2 回目だけです。
- アプリの新しい 18 キーは 22 で（まだ）。

### リードが決める物

- **契約 §7.4 の字から離れた 2 か所を残すか**: 新機能の文の 4 つ目の点の 1 文目（「画面の下に」）と 3 文目（招待された予定）。本人の確認ページで、16 ロケールを判定の後の字で見せ、契約の字との違いを書き添えてください。契約の字を守ると決めたときは、16 ロケールの 3 文目を前の字に戻し（1 文目は ja・source-ja だけ）、理由をこの節に足します。契約の `>` の行を判定の後の字に直すのもリードの段です（契約はリードのファイル）。
- 説明の 1.5 の行を「時刻のある予定を」にするか、説明に「長押しで予定を作る」の 1 文を足すか（F10・PROPOSALS §6）。→ 前半はリードが決めて替えた（2026-12-02 05:1x。第 2 回で J3 ○）。後半はまだ。
- 審査メモの日本語の要約の「Apple Pencil は書くだけ」を英語にそろえるか（F5）。年齢区分と購入が変わらないことを英語に足すか（F12。20 バイトしか残らない）。→ 前半はリードが決めて「Apple Pencil では予定は動かない」にした（05:1x。3,992 バイトで、今は 8 バイトしか残らない）。後半はまだ。
- 記録 `docs/R1_5.md` に、審査メモのバイト数（3,980。替えた理由は PROPOSALS §3.1）と、確かめ表の後に数を替えたら審査メモも替えて測り直す手順を書くこと、契約 0i-32 の数を直すこと（F6・G11）。
- SUPPORT の S.h.6b に「↶ でも戻らない」を足すか（R の en の気づき 10）。→ リードが決めて足した（05:1x。第 2 回で J3 ○）。
- 本人の 3 つの問いの答えが既定と違うとき、落とし所で一部を回したとき、契約 §0.5 の替えを言われたときに替わる文は [PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §5 のとおり（判定の後の 4 つ目の点の 1 文目と 3 文目は、3 つの問いでは替わらない）。
- Web の `r15-legal` は、この節の直し（SUPPORT 日英の 4 か所）を足した caf1695（bf8a8b9 の次。手元だけ）の後に、リードの決めの ff97ca6 と、判定 J3 の H1 の c776f8f（ff97ca6 の次。`Web15-Support-iOS` は 2a53546。手元だけ） が続きます（今の頭は後の方）。D4 の前に 1.4.4 の公開の後の Web main に載せ直すのは、契約 §7.6 のとおりリードの段。最終更新の日の行も、公開の日にリードが替えます。

### 全部の表（232 行）

逆翻訳の字と R の注は、店の文が [back/store-1_5.md](back/store-1_5.md)、英語が [back/store-1_5-en.md](back/store-1_5-en.md) にあります（判定の後に替えた行は、そのファイルの「2 回目」）。「判定 J1」の列は J1 の報告の行ごとの判定とその行に当たる指摘、「判定 J2」の列は J2 のファイルの組ごとの判定をその行に当てた物です。「最後」の ○ は、x と should の指摘が無いか直した行で、nit を直していない行はそう書きました。リードの決めの後に替えた 13 行は、「判定の後」の列にそう書きました（第 2 回の行ごとの判定は、この節の最後の「23 の追記」）。

| id | 判定 J1 | 判定 J2 | 判定の後 | 最後 |
| --- | --- | --- | --- | --- |
| 1.5.W1.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W1.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W1.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W1.ko | ○ | ○ | 替えない | ○ |
| 1.5.W1.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W1.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W1.it | ○ | ○ | 替えない | ○ |
| 1.5.W1.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W1.pt-PT | ○（nit F8 (b)。GLOSSARY の pt-PT の注） | ○ | 替えない | ○（GLOSSARY に注を足した） |
| 1.5.W1.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.W1.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.W2.en-US | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.zh-Hans | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.zh-Hant | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.ko | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.fr-FR | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.de-DE | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.it | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.pt-BR | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.pt-PT | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.es-MX | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W2.es-ES | ○（終日の欄の語は nit F8 (a)） | ○ | 替えない | ○ |
| 1.5.W3.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W3.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W3.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W3.ko | ○ | ○ | 替えない | ○ |
| 1.5.W3.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W3.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W3.it | ○ | ○ | 替えない | ○ |
| 1.5.W3.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W3.pt-PT | ○（nit F8 (b)。GLOSSARY の pt-PT の注） | ○ | 替えない | ○（GLOSSARY に注を足した） |
| 1.5.W3.es-MX | ○（nit F9） | ○ | **替えた**（F9） | ○（2 回目。上の 13） |
| 1.5.W3.es-ES | ○（nit F9） | ○ | **替えた**（F9） | ○（2 回目。上の 14） |
| 1.5.W4.en-US | △（should F2。should F1 の対象も） | △（should G1） | **替えた**（F1・F2。2 文目と 3 文目） | ○（2 回目。上の 1・2） |
| 1.5.W4.zh-Hans | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 3） |
| 1.5.W4.zh-Hant | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 4） |
| 1.5.W4.ko | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 5） |
| 1.5.W4.fr-FR | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 6） |
| 1.5.W4.de-DE | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 7） |
| 1.5.W4.it | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 8） |
| 1.5.W4.pt-BR | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 9） |
| 1.5.W4.pt-PT | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 10） |
| 1.5.W4.es-MX | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 11） |
| 1.5.W4.es-ES | ○（should F1 の対象） | △（should G1） | **替えた**（F1。3 文目） | ○（2 回目。上の 12） |
| 1.5.W5.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W5.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W5.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W5.ko | ○ | ○（nit G3） | **替えた**（G3） | ○（2 回目。上の 15） |
| 1.5.W5.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W5.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W5.it | ○ | ○ | 替えない | ○ |
| 1.5.W5.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W5.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.W5.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.W5.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.W6.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W6.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W6.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W6.ko | ○ | ○ | 替えない | ○ |
| 1.5.W6.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W6.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W6.it | ○ | ○ | 替えない | ○ |
| 1.5.W6.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W6.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.W6.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.W6.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.W7.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W7.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W7.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W7.ko | ○ | ○ | 替えない | ○ |
| 1.5.W7.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W7.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W7.it | ○ | ○ | 替えない | ○ |
| 1.5.W7.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W7.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.W7.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.W7.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.W8.en-US | ○ | ○ | 替えない | ○ |
| 1.5.W8.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.W8.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.W8.ko | ○ | ○ | 替えない | ○ |
| 1.5.W8.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.W8.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.W8.it | ○ | ○ | 替えない | ○ |
| 1.5.W8.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.W8.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.W8.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.W8.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.D1.en-US | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.zh-Hans | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.zh-Hant | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.ko | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.fr-FR | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.de-DE | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.it | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.pt-BR | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.pt-PT | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.es-MX | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D1.es-ES | ○（nit F10） | ○（nit G6） | リードの決めで替えた（F10・G6。第 2 回で J3 ○） | ○ |
| 1.5.D2.en-US | ○ | ○ | 替えない | ○ |
| 1.5.D2.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.D2.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.D2.ko | ○ | ○ | 替えない | ○ |
| 1.5.D2.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.D2.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.D2.it | ○ | ○ | 替えない | ○ |
| 1.5.D2.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.D2.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.D2.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.D2.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.D3.en-US | ○ | ○ | 替えない | ○ |
| 1.5.D3.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.D3.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.D3.ko | ○ | ○ | 替えない | ○ |
| 1.5.D3.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.D3.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.D3.it | ○ | ○ | 替えない | ○ |
| 1.5.D3.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.D3.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.D3.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.D3.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.D4.en-US | ○ | ○ | 替えない | ○ |
| 1.5.D4.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.D4.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.D4.ko | ○ | ○ | 替えない | ○ |
| 1.5.D4.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.D4.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.D4.it | ○ | ○ | 替えない | ○ |
| 1.5.D4.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.D4.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.D4.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.D4.es-ES | ○ | ○ | 替えない | ○ |
| 1.5.D5.en-US | ○ | ○ | 替えない | ○ |
| 1.5.D5.zh-Hans | ○ | ○ | 替えない | ○ |
| 1.5.D5.zh-Hant | ○ | ○ | 替えない | ○ |
| 1.5.D5.ko | ○ | ○ | 替えない | ○ |
| 1.5.D5.fr-FR | ○ | ○ | 替えない | ○ |
| 1.5.D5.de-DE | ○ | ○ | 替えない | ○ |
| 1.5.D5.it | ○ | ○ | 替えない | ○ |
| 1.5.D5.pt-BR | ○ | ○ | 替えない | ○ |
| 1.5.D5.pt-PT | ○ | ○ | 替えない | ○ |
| 1.5.D5.es-MX | ○ | ○ | 替えない | ○ |
| 1.5.D5.es-ES | ○ | ○ | 替えない | ○ |
| RN15.1a | ○ | ○ | 替えない | ○ |
| RN15.1b | ○（nit F6） | ○ | 替えない | ○（nit は記録） |
| RN15.1c | ○ | ○ | 替えない | ○ |
| RN15.1d | △（should F3） | △（should G2） | **替えた**（F3） | ○（2 回目。上の 16） |
| RN15.1e | ○ | ○ | 替えない | ○ |
| RN15.2a | ○（nit F5・F6） | ○（nit G5） | **替えた**（F5） | ○（2 回目。上の 17） |
| RN15.2b | ○ | ○ | 替えない | ○ |
| RN15.2c | ○（nit F7） | ○ | **替えた**（F7） | ○（2 回目。上の 18） |
| RN15.3a | ○ | ○ | 替えない | ○ |
| RN15.3b | ○（nit F12） | ○ | 替えない | ○（nit は記録） |
| S.m.0a | ○ | ○ | 替えない | ○ |
| S.m.0b | ○ | ○ | 替えない | ○ |
| S.m.0c | ○ | ○ | 替えない | ○ |
| S.m.0d | ○ | ○ | 替えない | ○ |
| S.m.0e | ○ | ○ | 替えない | ○ |
| S.m.H1 | ○ | ○ | 替えない | ○ |
| S.m.1 | ○ | ○ | リードの決めで替えた → 第 2 回で J3 △（H1）→ 括弧を替えた | ○（今の字の逆翻訳は又聞きの形だけ） |
| S.m.2a | ○ | ○ | 替えない | ○ |
| S.m.2b | ○ | ○ | 替えない | ○ |
| S.m.3 | ○ | ○ | 替えない | ○ |
| S.m.4 | ○ | ○ | 替えない | ○ |
| S.m.5a | ○ | ○ | 替えない | ○ |
| S.m.5b | ○ | ○ | 替えない | ○ |
| S.m.5c | ○ | ○ | 替えない | ○ |
| S.h.H | ○ | ○ | 替えない | ○ |
| S.h.1 | ○ | ○ | 替えない | ○ |
| S.h.2a | ○ | ○ | 替えない | ○ |
| S.h.2b | ○ | ○ | 替えない | ○ |
| S.h.3a | ○ | ○ | 替えない | ○ |
| S.h.3b | ○ | ○ | 替えない | ○ |
| S.h.4 | ○ | ○ | 替えない | ○ |
| S.h.5a | ○ | ○ | 替えない | ○ |
| S.h.5b | ○ | ○（nit G7） | **替えた**（G7） | ○（2 回目。上の 19） |
| S.h.5c | ○ | ○ | 替えない | ○ |
| S.h.5d | ○ | ○ | 替えない | ○ |
| S.h.5e | ○ | ○ | 替えない | ○ |
| S.h.5f | ○ | ○ | 替えない | ○ |
| S.h.6a | ○ | ○ | 替えない | ○ |
| S.h.6b | ○ | ○ | リードの決めで「or ↶」を足した（第 2 回で J3 ○） | ○ |
| S.c.H | ○ | ○ | 替えない | ○ |
| S.c.1a | ○（「仮の」を訳さないが S.c.1d で保たれる） | ○ | 替えない | ○ |
| S.c.1b | ○ | ○ | 替えない | ○ |
| S.c.1c | ○ | ○ | 替えない | ○ |
| S.c.1d | ○ | ○ | 替えない | ○ |
| S.c.2a | ○ | ○ | 替えない | ○ |
| S.c.2b | ○ | ○ | 替えない | ○ |
| S.c.2c | ○ | ○ | 替えない | ○ |
| S.c.2d | ○ | ○ | 替えない | ○ |
| S.r.H | ○ | ○ | 替えない | ○ |
| S.r.1a | △（should F2） | ○ | **替えた**（F2） | ○（2 回目。上の 20） |
| S.r.1b | ○ | ○ | 替えない | ○ |
| S.r.1c | ○ | ○ | 替えない | ○ |
| S.r.1d | ○ | ○ | 替えない | ○ |
| S.r.2a | ○ | ○ | 替えない | ○ |
| S.r.2b | ○ | ○ | 替えない | ○ |
| S.r.3a | ○ | ○ | 替えない | ○ |
| S.r.3b | ○ | ○ | 替えない | ○ |
| S.r.4a | ○ | ○ | 替えない | ○ |
| S.r.4b | ○ | ○ | 替えない | ○ |
| S.r.5a | ○ | ○（nit G8） | 替えない | ○（nit は記録） |
| S.r.5b | ○ | ○ | 替えない | ○ |
| S.r.6 | ○ | ○ | 替えない | ○ |
| S.p.H | ○ | ○ | 替えない | ○ |
| S.p.1a | ○（nit F5 と同じ所） | ○（nit G5） | **替えた**（F5・G5） | ○（2 回目。上の 21） |
| S.p.1b | ○ | ○ | 替えない | ○ |
| S.p.2a | ○ | ○ | 替えない | ○ |
| S.p.2b | ○ | ○ | 替えない | ○ |
| S.p.3 | ○ | ○ | 替えない | ○ |
| S.p.4a | ○ | ○ | 替えない | ○ |
| S.p.4b | ○ | ○ | 替えない | ○ |
| S.p.4c | ○ | ○ | 替えない | ○ |
| S.p.5a | ○ | ○（nit G10） | 替えない | ○（nit は記録） |
| S.p.5b | ○ | ○ | 替えない | ○ |
| S.p.5c | ○ | ○ | 替えない | ○ |
| S.p.6 | ○ | ○ | 替えない | ○ |
| S.p.7a | ○ | ○ | 替えない | ○ |
| S.p.7b | ○ | ○ | 替えない | ○ |
| S.p.8a | ○ | ○ | 替えない | ○ |
| S.p.8b | ○ | ○ | 替えない | ○ |
| S.p.9 | ○ | ○ | 替えない（22 の判定の後に、引用符の中だけをアプリの今の字に合わせた。下の「23 の追記 2」） | ○ |
| S.v.3 | ○ | ○ | 替えない | ○ |
| S.l.a | ○ | ○ | 替えない | ○ |
| S.l.b | ○ | ○（nit G8） | 替えない | ○（nit は記録） |
| S.l.c | ○（0i-48 の既知の制限。nit F5） | ○ | 替えない | ○ |
| S.l.d | ○ | ○ | 替えない | ○ |
| S.l.e | ○ | ○ | 替えない | ○ |
| S.l.f | ○ | ○ | 替えない | ○ |
| S.l.g | ○ | ○ | 替えない | ○ |
| S.l.h | ○ | ○ | 替えない | ○ |

### 機械で照らしたこと

この節の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト。リポジトリには入れていない）。

- 新機能の文の 11 のフォルダ: 判定の前（24bc826）と比べて替わったのは、4 つ目の点の行（en-US は 2 文目と 3 文目、ほかは 3 文目だけ。行の頭からの同じ字の長さと、行の終わりからの同じ字の長さで替わった所を切り出して確かめた）と、ko の 5 つ目の点（「설계」の 2 字を足しただけ）と、es-MX・es-ES の 3 つ目の点（前半だけ）。ほかの点・空の行・訳についての 1 行は 1 バイトも同じ。訳についての 1 行は 11 とも 2865745 と同じ。
- ja・source-ja: 判定の前との違いは 4 つ目の点の行だけ。契約 §7.4 の `>` の行（979〜986 行目）との違いは、4 つ目の点の「すぐ下に出る」→「画面の下にすぐ出る」と「動かさず、編集画面で変えます」→「動かせません（出席者のいる予定は、編集画面で変えます）」の 2 か所だけ。
- 11 の訳の 4 つ目の点の 3 文目に、それぞれの言語の GLOSSARY §9.1 の 18〜20 行目の語が入っている（fr の « » の内側は改行しない空白）。es-MX と es-ES の新機能の文は、W6 の que ha hecho／que hizo と、前からの訳についての 1 行のほかは 1 字も同じ。
- 写し: en-GB・en-AU・en-CA・fr-CA のフォルダは無い（`copyOf`）。
- 説明（`description.txt`）は 13 のファイルとも判定の前と 1 バイトも同じ（替えていない）。
- 審査メモ: 判定の前と比べて替わったのは 4 行目（1）と 5 行目（2）だけ。「What is new in 1.5」の段は 1,089 → 1,099 バイト（後ろの空の行を含む）。日本語の要約（350 バイト）とほかの段は 1 バイトも同じ。
- SUPPORT 日英: 判定の前と比べて替わったのは、ja が 1 行（複製の箇条）、en が 3 行（複製の箇条・繰り返しの予定の箇条・Apple Pencil の箇条）だけ。
- Web の `r15-legal`（caf1695）: `app/support.html`・`app/en/support.html` の同じ 4 つの文だけを替えた（替えた字は SUPPORT 日英と同じ字で、前の字はどちらのページにも残っていない。機械で照らした）。
- アプリの字: `tools/`・`Sources/`・`TegakiKit/`・`Tests/` に、24bc826 からの差は無い。`promo.txt` も替えていない。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000。括弧は判定の前） | ファイルのバイト（`wc -c`。括弧は判定の前） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 613（597） | 1,758（1,710） |
| `source-ja/whatsnew.txt` | 658（642） | 1,881（1,833） |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 1,850（1,809） | 1,909（1,868） |
| `zh-Hans/whatsnew.txt` | 580（572） | 1,601（1,577） |
| `zh-Hant/whatsnew.txt` | 586（578） | 1,619（1,595） |
| `ko/whatsnew.txt` | 853（836） | 2,016（1,975） |
| `fr-FR/whatsnew.txt`（fr-CA も） | 2,305（2,275） | 2,510（2,476） |
| `de-DE/whatsnew.txt` | 2,288（2,252） | 2,393（2,356） |
| `it/whatsnew.txt` | 2,085（2,053） | 2,179（2,147） |
| `pt-BR/whatsnew.txt` | 2,037（2,007） | 2,156（2,127） |
| `pt-PT/whatsnew.txt` | 2,035（2,005） | 2,147（2,118） |
| `es-MX/whatsnew.txt` | 2,109（2,071） | 2,202（2,165） |
| `es-ES/whatsnew.txt` | 2,114（2,076） | 2,207（2,170） |
| `ja/description.txt`（替えていない） | 1,740 | 4,219 |
| `source-ja/description.txt`（替えていない） | 1,585 | 3,846 |
| `en-US/description.txt`（替えていない） | 3,225 | 3,288 |
| `zh-Hans/description.txt`（替えていない） | 1,321 | 2,946 |
| `zh-Hant/description.txt`（替えていない） | 1,318 | 2,957 |
| `ko/description.txt`（替えていない） | 1,752 | 3,604 |
| `fr-FR/description.txt`（替えていない） | 3,664 | 3,875 |
| `de-DE/description.txt`（替えていない） | 3,633 | 3,755 |
| `it/description.txt`（替えていない） | 3,466 | 3,577 |
| `pt-BR/description.txt`（替えていない） | 3,392 | 3,556 |
| `pt-PT/description.txt`（替えていない） | 3,530 | 3,713 |
| `es-MX/description.txt`（替えていない） | 3,482 | 3,605 |
| `es-ES/description.txt`（替えていない） | 3,472 | 3,596 |
| `review-note.txt`（上限 4,000 バイト） | 3,733 字（3,723） | 3,980（3,970。最後の改行を除くと 3,979。20 バイト残る） |

いちばん長い新機能の文は fr-FR（fr-CA も）の 2,305 字で、1,695 字残ります。説明は判定の後も替えていないので、fr-FR の 3,664 字（336 字残る）・de-DE の 3,633 字（367 字残る）のままです。R が書いた字数（例「2,276 字以下」「3,665 字以下」）は、ファイルの最後の改行を含めた数です（F11）。ja の説明は `locales.json` の `fields` に無いので L-9 は読みません（PROPOSALS §2.1 で手で照らした）。

### lint

この節の字を入れた後の枝 `r15-w-d2` の木で、`tools/l10n/lint.py`（L-1〜L-14。L-9 は 12 のロケールで ok）・`build.py --check`・`baseline.py --check` は 3 つとも ok です（L-2 532 keys・L-6 4,617 translations は 1.4.4 と同じ。L-12 の警告は前からのアプリの字の幅の目安だけで、この節の文はアプリの文字列ではない）。

### 23 の追記: リードの決めの後（第 2 回の逆翻訳 R2・判定 J3、2026-12-02）

リードの決め（2026-12-02 05:1x JST、[PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §7）で替えた文を、別の役が元を見ずに訳し戻し（第 2 回）、判定の役 J3 が見た段です。

- **替えた物（47bbcae。Web は ff97ca6）**: D2 の直しの役が、リードの 5 つの決めのとおりに替えました。(1) SUPPORT 日英の「動かすとき」の 1 つ目の点（S.m.1。記録 `docs/R1_5.md` の D1a の決め 3）、(2) 説明の 1.5 の行（1.5.D1。ja・source-ja と 11 のフォルダの 8 行目だけ。上の F10・G6）、(3) 審査メモの日本語の要約の最後の句（3,980 → 3,992 バイト。英語は替えていない。上の F5 の残り）、(4) SUPPORT 日英の S.h.6b に「か ↶」「or ↶」（R の en の気づき 10）、(5) PROPOSALS と逆翻訳のファイルの頭。Web の `r15-legal` の ff97ca6（caf1695 の次）は、SUPPORT 日英と同じ 4 文を字の置き換えで入れた物です（日付の行は替えていない）。判定 J3 の後の直しは iOS が 2a53546、Web が c776f8f（en のページの S.m.1 の 1 行だけ）です。
- **元を見ない逆翻訳（第 2 回、13 行）**: R2（新しく入った別の役）が、47bbcae の d58da73 からの差分と Web の ff97ca6 の caf1695 からの差分で替わった訳の字だけを読み、日本語の元・SUPPORT.md・PROPOSALS・契約・この REVIEW・書き手の報告を開かずに訳し戻しました（60d89fb）。説明の 1.5.D1 の 11 行（es-ES は es-MX と同じ字）は [back/store-1_5.md](back/store-1_5.md)、SUPPORT.en の S.m.1・S.h.6b の 2 行（Web の en も同じ字）は [back/store-1_5-en.md](back/store-1_5-en.md) の最後の節「第 2 回」です（上の「2 回目」（直しの役の弱い形）とは別の物）。
- **元を見ない逆翻訳として弱い所（判定 J3 の nit H5）**: 2 つのファイルの頭の「リードの決めの後の追記（05:2x）」が、新しい日本語の元を言い換え（S.m.1）、語を引いて（1.5.D1）いて、R2 はそれを目の前にして第 2 回を書きました。R2 は審査メモの差分で日本語の要約の 1 行も目にしています（R2 が正直に書いている。逆翻訳には使っていない）。J3 の見方では、R2 は S.m.1 のあいまいさを自分で言い当てているので、結果は損なわれていません。
- **判定 J3**: J3 の報告（行ごとの ○・△ と、指摘 6 つ。所・中身・直し方と、重さ x・should・nit）を、ワークフローがこの段の直しの役に渡しました。J3 は訳の 13 行（判定の行は 12。es-ES と es-MX は 1 行）を見て **○ 12・△ 1（SUPPORT.en の S.m.1）・× 0**、日本語の元の 4 つ（S.m.1 ja・S.h.6b ja・1.5.D1 の ja と source-ja・審査メモの日本語の要約）は 4 つとも ○、確かめと commit も ○、**指摘は x 0・should 2・nit 4**としました。この段では、J3 の指摘に報告の並びの順に H1〜H6 の番号を付けました（H1・H2 が should）。J3 の照らした物は、契約 §0.1・§3.4・0i-54・§3.8・§3.11・§7.5・§7.6、記録 `docs/R1_5.md` の D1a の決め 2・3、GLOSSARY §9.1（1・6・7・8・13 行目）と §9.2、PROPOSALS §2.3、`locales.json` の `copyOf`、lint・build・baseline の 3 つの確かめ（J3 が自分で走らせた。tegaki の python3.12 -I と /usr/bin/python3）、説明の字数（L-9 が読まない ja は手で）、前の字（less than 15・15 分に満たない）が残っていないこと、47bbcae・60d89fb・ff97ca6 の中身と末尾の行、2 つの木がきれいで push していないこと、Web の 2 ページの FAQ の 28 の項目と md の項目（機械で。ja・en とも 28/28）です（報告の中身から読んだ物）。
- **直し**: 直しの役（この段を書いた Claude）が、should の 2 つ（H1・H2）と、nit のうち小さく直せる物（H3・H5）を直し、残りの nit（H4・H6）はリードのファイルとリードの判断なので直していません。替えた訳は S.m.1 の en の 1 行だけ（Web の en も同じ字）です。**その逆翻訳は、直す前に日本語の元・契約・J3 の指摘・R2 の逆翻訳を読んだこの Claude が書いた又聞きの形で、元を見ない逆翻訳ではありません**（この作業の場には別の Claude を立てる道具がありませんでした）。判定も同じ Claude の 2 つの見方です。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 判定 J3 | 判定の後に替えた字 | 最後 |
| --- | --- | --- | --- | --- |
| 説明の 1.5.D1（10 の訳） | 10 | ○ 10（es-ES と es-MX は 1 行で見た） | 0 | ○ |
| 説明の 1.5.D1（en-US） | 1 | ○ | 0 | ○ |
| SUPPORT.en の S.m.1（Web の en も同じ字） | 1 | △（should H1） | 1（括弧） | × 0（又聞きの逆翻訳で ○。下の 1） |
| SUPPORT.en の S.h.6b（Web の en も同じ字） | 1 | ○ | 0 | ○ |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | ○（`copyOf` でフォルダは無い） | 0 | ○ |
| 日本語の元（SUPPORT.md と Web の ja の S.m.1・S.h.6b、1.5.D1 の ja・source-ja、審査メモの日本語の要約） | — | ○ 4 | 0 | ○（日本語の元なので事実と照らした） |
| 確かめと commit（lint・build・baseline、字数、47bbcae・60d89fb・ff97ca6） | — | ○ | — | ○ |
| 文書（README の審査メモの行・この節・契約・逆翻訳のファイルの頭・GLOSSARY） | — | should H2・nit H3〜H6 | README の 1.5 の審査メモの行、この節（頭の点・× の段・表の 13 行・リードが決める物・この追記）、逆翻訳の 2 つのファイルの頭、PROPOSALS §7 の 1 と 6 | — |
| **計** | **13** | **○ 12・△ 1・× 0。x 0・should 2・nit 4** | **訳 1 行（S.m.1 の en）** | **× 0** |

**× は 0 です。** J3 の △ の 1 行（S.m.1 の en）は括弧を替え、又聞きの逆翻訳と判定で ○ です（下の「判定の後に替えた字」）。日本語の元は 1 字も替えていません。ほかの 12 行は R2 の第 2 回のままです。

#### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| H1 | should | `docs/SUPPORT.en.md` の 78 行と Web の `app/en/support.html` の 99 行（S.m.1 の en） | 「(the move snaps to the nearest 15 minutes)」は、予定が時計の 15 分の目盛り（:00・:15・:30・:45）に吸い付くと読める。R2 も最初そう読み、同じ段の「The time changes in 15-minute steps」がその読みを強める。アプリは動かした量だけを丸め、予定の半端な分は残すので、en はアプリに無い動きを約束しうる（R2 の en の気づき 1） | 契約 §3.4・0i-54（縦の差を 15 分に丸める。丸めた差が 0 で日も同じなら書かない。10:07 を 15 分下げると 10:22。9:00 を 37 分下げると 9:30）、§5.8 の MK5（絶対の時刻を丸める作りは変異として落とす）。ja の「動かした量は」は量を主語にしている | **直した**（判定の字のまま）: 「A slight movement of your finger changes nothing (the distance you move it is rounded to the nearest 15-minute step).」。15-minute step は GLOSSARY §9.1 の 8 行目の en（in 15-minute steps）の語。Web の en のページも同じ字（字の置き換え。ff97ca6 と同じ形）。ja は替えていない。**新しい字の逆翻訳は又聞きの形だけ**（下の 1） |
| H2 | should | `docs/store/README.md` の 100 行（1.5 の審査メモの行） | 「3,980 バイト（20 バイト残る）」と、要約の「…取り消せる。Apple Pencil は書くだけ）。」「「Apple Pencil は書くだけ」も替えていない」のまま。今のファイルは 3,992 バイト（8 バイト残る）で、要約は「Apple Pencil では予定は動かない」 | `wc -c` で 3,992（最後の改行を除くと 3,991）。要約の文は 235 バイト（前は 223） | **直した**: 3,992 バイト（最後の改行を除くと 3,991、A の時点 3,970・判定の後 3,980）、要約の今の字（235 バイト）と、リードの決め（2026-12-02 05:1x、PROPOSALS §7 の 3）で英語の 2 にそろえたこと、8 バイト残る、要約は日本語の元なので逆翻訳は要らないこと |
| H3 | nit | この節の「リードが決める物」の Web の点と「機械で照らしたこと」の Web の点 | Web の `r15-legal` の頭を caf1695 と書いたまま。今の頭はその後の commit で、第 2 回（47bbcae・60d89fb・この判定）も書かれていない | `git log` | **直した**: この追記に 47bbcae・60d89fb・ff97ca6・J3 の判定と、Web の新しい commit を書き、「リードが決める物」の Web の点を今の頭にした。「機械で照らしたこと」の Web の点は、1 回目の直し（caf1695）が替えた物の記録なので、そのままにした |
| H4 | nit | 契約 §0.1（21 行目）・§7.5 の案（1012 行目）・§7.6（1019 行目） | 契約は今も「15 分に満たない小さな動きなら、何も変えません」（§0.1）・「15 分に満たない動きでは変わらない」（§7.6）と言い、§7.5 の要約の案は「Apple Pencil は書くだけ」。出した文はリードの決めで離れた | D1a の決め 3 は、§0.1・§7.6 をリードが第 3 版で直し §13 に書くと言う | **直さない**（契約はリードのファイル）。下の「リードが決める物」に書いた。§7.5 の案の要約も同じ時に「Apple Pencil では予定は動かない」にそろえる（J3 の案） |
| H5 | nit | `back/store-1_5-en.md` の 5 行目（と `back/store-1_5.md` の 5 行目） | 元を見ない逆翻訳のファイルの頭の追記が、S.m.1 の新しい日本語の元を言い換えていた（`store-1_5.md` は 1.5.D1 の日本語の語を引いていた）。R2 はそのファイルに書き足した | R2 は S.m.1 のあいまいさを自分で言い当てていて、結果は損なわれていない（J3） | **直した**: 2 つのファイルの 05:2x の追記を id だけの形に縮め、前の字は 47bbcae にあること、R2 はその字を目の前にして書いたことを書き添えた。`store-1_5-en.md` には、今の S.m.1 の字の元を見ない逆翻訳はまだで、次の役に渡すのは id と 78 行目の字だけ、という追記を足した。これからの回も、逆翻訳のファイルの頭には id だけを書く |
| H6 | nit | GLOSSARY §9.1 | 「時刻のある予定」（timed event）は 16 ロケールの説明と SUPPORT.en に出たが、§9.1 に行が無い。各言語の字は PROPOSALS §2.3 にだけある（fr は 6 行目の heure でなく horaire） | PROPOSALS §2.3 | **直さない**（J3 の言うとおりリードの判断。出した字は替えなくてよい）。足すなら 27 行目に PROPOSALS §2.3 の語（en timed event、zh-Hans 有具体时间的日程、zh-Hant 有具體時間的行程、ko 시간이 정해진 일정、fr évènement avec horaire、de Termin mit Uhrzeit、es evento con hora、it evento con orario、pt-BR evento com horário、pt-PT evento com hora marcada） |

#### R2 の気づきの扱い

- `store-1_5.md` の第 2 回の 1（11 の言語とも「時刻の決まった予定」に絞る語が入り、終日の予定を含まないと読める）→ ○（J3 も同じ見方）。2（de・it・pt-BR・es で時刻の語が 1 文に 2 回）→ **替えない**。日本語の元も「時刻」が 2 回で、誤読は無い（J3 ○）。3（fr の avec horaire はほかの言語ほど見慣れない）→ **替えない**。heure を 2 回続けないための GLOSSARY §9.2 の 4 行目の語で、PROPOSALS §2.3 に書いてある（J3 ○）。4（説明の字数）→ 下の「字数とバイト」と同じ数（L-9 の数え方）。
- `store-1_5-en.md` の第 2 回の 1 → H1（直した）。2（しきい値が替わった。7 分半より小さい動きは戻り、超えると次の 15 分へ進むと読める）→ **替えない**。アプリの動きはそのとおり（契約 §3.4・0i-54。丸めた差が 0 なら書かない。指の 10 pt に満たない動きは動きと見ない、D1a の決め 2）で、新しい字の読みと合う。3（slight は量を言わない）→ **替えない**。量は括弧が言う。日本語の元の「少し」も同じ。4（“Undo” と ↶ の使い分けがそろっている）→ ○。

#### 判定の後に替えた字（又聞きの逆翻訳と判定）

替えた後の字から、直しの役が訳し戻しました（上の「直し」の断りのとおり又聞きの形。逆翻訳のファイルには書いていない。そのファイルは元を見ない逆翻訳の置き場なので）。判定は同じ Claude の 2 つの見方です。**意味**: 逆翻訳と訳の字を、日本語の元（`docs/SUPPORT.md` の 73 行）と照らす。**語と事実**: 語を GLOSSARY §9.1 の 8 行目と照らし、中身を契約 §3.4・0i-54 と照らす。

| # | id | 元の日本語 | 前の訳 | 新しい訳 | 逆翻訳（又聞き） | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | S.m.1（`SUPPORT.en.md` の 78 行・Web の `app/en/support.html` の 99 行） | 指が少し動いたくらいでは、何も変わりません（動かした量は、近い 15 分の目盛りに合わせます）。 | A slight movement of your finger changes nothing (the move snaps to the nearest 15 minutes). | A slight movement of your finger changes nothing (the distance you move it is rounded to the nearest 15-minute step). | 指をわずかに動かしただけでは、何も変わりません（指を動かした距離は、いちばん近い 15 分の刻みに丸められます）。 | ○ | ○ | H1。主語が動かした量（the distance you move it）になり、時計の目盛りに吸い付く読みは無くなった。10:07 の予定を 15 分動かすと 10:22（契約 §3.4 の端数を保つ形）で、「刻みに丸める」はそれと合う。7 分半より小さい動きは丸めて 0 になり、何も変わらない（1 文目と合う）。15-minute step は GLOSSARY §9.1 の 8 行目の en の語。the distance は日を替える横の動きも含むように読めるが、日本語の元の「動かした量」も同じ広さで、同じ段の 1 文目が縦は時刻・横は日と言う。Web の en の行は md の行と同じ字（機械で照らした） |

- **結果**: 訳の 1 行で、意味 ○、語と事実 ○、× 0・△ 0。

#### 全部の表（第 2 回の行）

逆翻訳の字と R2 の注は、上の 2 つのファイルの最後の節「第 2 回」にあります。「判定 J3」の列は J3 の報告の行ごとの字です。「最後」の ○ は、x と should の指摘が無いか直した行です。

| id | 判定 J3 | 判定の後 | 最後 |
| --- | --- | --- | --- |
| 1.5.D1.en-US（en-GB・en-AU・en-CA も `copyOf`） | ○ | 替えない | ○ |
| 1.5.D1.zh-Hans | ○ | 替えない | ○ |
| 1.5.D1.zh-Hant | ○ | 替えない | ○ |
| 1.5.D1.ko | ○ | 替えない | ○ |
| 1.5.D1.fr-FR（fr-CA も `copyOf`） | ○（avec horaire。R2 の気づき 3） | 替えない | ○ |
| 1.5.D1.de-DE | ○（Uhrzeit が 2 回。元の「時刻」の 2 回と同じ） | 替えない | ○ |
| 1.5.D1.it | ○（orario が 2 回） | 替えない | ○ |
| 1.5.D1.pt-BR | ○（horário が 2 回） | 替えない | ○ |
| 1.5.D1.pt-PT | ○ | 替えない | ○ |
| 1.5.D1.es-MX | ○（hora が 2 回。pulsado は前からの es の決め） | 替えない | ○ |
| 1.5.D1.es-ES | ○（es-MX と同じ字） | 替えない | ○ |
| S.m.1（en。SUPPORT.en.md・Web の en） | △（should H1） | **替えた**（括弧） | ○（又聞きの逆翻訳。上の 1） |
| S.h.6b（en。SUPPORT.en.md・Web の en） | ○ | 替えない | ○ |
| S.m.1 の ja（SUPPORT.md の 73 行・Web の ja の 96 行） | ○ | 替えない | ○ |
| S.h.6b の ja（SUPPORT.md の 86 行・Web の ja の 109 行） | ○（複製の箇条の「と ↶」との小さな違いは許せる） | 替えない | ○ |
| 1.5.D1 の ja・source-ja（8 行目） | ○ | 替えない | ○ |
| 審査メモの日本語の要約 | ○（契約 §7.5 の案との違いは H4） | 替えない | ○ |

#### 機械で照らしたこと

この段の Claude が、python で照らしました（スクラッチの使い捨てのスクリプト。リポジトリには入れていない）。

- SUPPORT.en: 60d89fb との違いは 78 行（S.m.1 の括弧）だけ。SUPPORT.md は 47bbcae から替えていない。
- Web: 新しい commit が替えたのは `app/en/support.html` の 99 行だけで、その行の字は SUPPORT.en の 78 行と同じ。「How do I move an event with my finger?」「予定を指で動かすには？」の箇条は、md と Web で en 28/28・ja 28/28 が同じ字（タグと `**` を外し、HTML の文字参照を戻して比べた）。日付の行は替えていない。
- 前の字: 「the move snaps」「less than 15」「15 分に満たない」は、SUPPORT 日英・店の文の全部の `.txt`・審査メモ・Web の 2 ページのどこにも無い（SUPPORT.en と Web の en に残る snaps は 1.4.1 のツールバーの文で、この話ではない）。
- 説明: 13 のファイルとも d58da73 との違いは 8 行目だけで、行の数も同じ（47bbcae の分。この段では替えていない）。審査メモの d58da73 との違いは 28 行目（日本語の要約）だけ。
- 新機能の文（`whatsnew.txt`）・`promo.txt`・`tools/`・`Sources/` は d58da73 から替わっていない。
- 替えたファイルに、手元のパスや利用者の名前の字は無い。

#### 字数とバイト

| 物 | 字数（最後の改行を除く。上限 4,000。括弧はリードの決めの前） | ファイルのバイト（`wc -c`。括弧はリードの決めの前） |
| --- | ---: | ---: |
| `ja/description.txt`（L-9 は読まない。手で照らした） | 1,745（1,740） | 4,234（4,219） |
| `source-ja/description.txt` | 1,590（1,585） | 3,861（3,846） |
| `en-US/description.txt`（en-GB・en-AU・en-CA も） | 3,230（3,225） | 3,293（3,288） |
| `zh-Hans/description.txt` | 1,327（1,321） | 2,964（2,946） |
| `zh-Hant/description.txt` | 1,324（1,318） | 2,975（2,957） |
| `ko/description.txt` | 1,760（1,752） | 3,624（3,604） |
| `fr-FR/description.txt`（fr-CA も） | 3,677（3,664） | 3,888（3,875） |
| `de-DE/description.txt` | 3,645（3,633） | 3,767（3,755） |
| `it/description.txt` | 3,477（3,466） | 3,588（3,577） |
| `pt-BR/description.txt` | 3,404（3,392） | 3,569（3,556） |
| `pt-PT/description.txt` | 3,547（3,530） | 3,730（3,713） |
| `es-MX/description.txt` | 3,491（3,482） | 3,614（3,605） |
| `es-ES/description.txt` | 3,481（3,472） | 3,605（3,596） |
| `review-note.txt`（上限 4,000 バイト） | 3,737 字（3,733） | 3,992（3,980。最後の改行を除くと 3,991。8 バイト残る） |

いちばん長い説明は fr-FR（fr-CA も）の 3,677 字で、323 字残ります。新機能の文は替えていないので、上の「字数とバイト」の数のままです。

#### lint

この段の字を入れた後の枝 `r15-w-d2` の木で、`tools/l10n/lint.py`（tegaki の python3.12 -I。L-1〜L-14、L-9 は「ok: 12 locales, the URLs on the English side」）・`build.py --check`・`baseline.py --check`（/usr/bin/python3 と tegaki の python3.12 の両方）は 3 つとも終了 0 です（L-2 532 keys・L-6 4,617 translations は上と同じ。L-12 の警告 60 件は前からのアプリの字の幅の目安だけで、この段の文はアプリの文字列ではない）。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- **S.m.1 の新しい en の字**（H1 で替えた 1 行。Web の en も同じ字）: 元を見ない逆翻訳はまだで、今あるのは上の又聞きの形だけです。別の役の逆翻訳が要るとリードが決めたときは、id（S.m.1）と `docs/SUPPORT.en.md` の 78 行目の字だけを渡せます（`back/store-1_5-en.md` の頭にもそう書いた）。ほかの 12 行は R2 の第 2 回を通っています。 **→ 済み**: 2026-12-02 10 時台に、別の役 R3 が元を見ずに訳し戻し（第 3 回、f918b63）、22 の判定 J1 が ○ にしました（22.2。下の「23 の追記 2」）。
- 契約の第 3 版で、§0.1・§7.6 の小さな動きの字（D1a の決め 3）と §7.5 の要約の案（「Apple Pencil では予定は動かない」）を出した文にそろえ、§13 に書くこと（H4）。
- GLOSSARY §9.1 に「時刻のある予定」の行（27 行目）を足すか（H6）。
- 記録 `docs/R1_5.md` に書く審査メモのバイト数は、今は 3,992（8 バイト残る。上の「リードが決める物」の F6・G11 の点）。
- Web の `r15-legal` の頭は c776f8f（ff97ca6 の次。`Web15-Support-iOS` は 2a53546。手元だけ）です。D4 の前に 1.4.4 の公開の後の Web main に載せ直すのと、最終更新の日の行は、上の「リードが決める物」のとおりリードの段です。
- 本人の確認ページでは、説明の 1.5.D1 の 16 ロケール・S.m.1・S.h.6b・審査メモの要約を、今の字で見せます。

### 23 の追記 2: 22 の判定の後（S.p.9 の引用と S.m.1 の第 3 回、2026-12-02）

22（アプリの新しい 18 キー）の判定の 2 役 J1・J2 が、この節の文に 2 つ触れました。扱いは 22.2 に書き、ここには 23 の行に当たる所だけを書きます。

- **S.p.9 の引用をキーに合わせた（22 の J1-1・J2-1、x）**: X が 8aead49 で `toast.event.changedElsewhere` の en を替えたので、`docs/SUPPORT.en.md` の 117 行（S.p.9）が引くアプリのトーストの字が前の字（“The event had been changed elsewhere, so nothing was changed”）のままでした。直しの役が引用符の中だけを今の字「The event was updated elsewhere, so nothing was changed」にしました（行のほかの字と ja の `SUPPORT.md` の 112 行は替えていない）。引用の中の字の元を見ない逆翻訳は `back/app-1_5.md` の 3.8 の en の行（R3）、行の全体の逆翻訳は `back/store-1_5-en.md` の最後の節（直しの役が組み合わせた又聞きの形）です。**Web の `r15-legal` の `app/en/support.html` の 138 行にも前の字が残っています**（この枝に無く、直しの役は .html を書かないので、リードの段）。D3 の確認ページには新しい字を出します。
- **S.m.1 の第 3 回**: 上の「元を見ない逆翻訳がまだの物と、リードが決める物」の S.m.1 の点は済みました。別の役 R3 が、今の字（78 行）を元を見ずに訳し戻し（f918b63、`back/store-1_5-en.md` の「第 3 回」）、22 の判定 J1 が ○ にしました（R3 の気づきの 1〜3 も ○。22.2 の「R の気づきの扱い」）。23 の追記の又聞きの形は、これで元を見ない逆翻訳に代わります。
- **× は 0 のままです**（23 の 232 行と追記の 13 行）。23 の表の S.p.9 の行の「判定の後」に、この追記を指す字を足しました。

### 23 の追記 3: ↶ を外した（2026-12-04。直しの役の又聞きの形）

1.4.5 の ja の新機能の文の ☁（U+2601）と ⚙（U+2699）を、App Store Connect が 2026-12-04 07:14 JST に 409 `ENTITY_ERROR.ATTRIBUTE.INVALID.INVALID_CHARACTERS` で拒みました（2 字とも Unicode の Emoji=Yes。Apple は受け付けない字の一覧を出していない）。1.5 の店の文の ↶（U+21B6、Emoji=No）も Connect が受け付けた前例が無く、通るかは【未確認】です。1.5 の文はまだ本人に見せていない（確認ページは D3）ので、リードの決めで、今のうちに外しました。わけ・字・数は [PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §8 です。

- **替えた物**（この追記と同じ commit。枝 `r15-w-sym`、origin/r15 103131b の上、手元だけ）: 新機能の文の 4 つ目の点の 1 文目（13 のファイル: ja・source-ja と 11 の訳。写しを入れて 16 ロケール）と、審査メモの 1 の 3 文目（RN15.1c）。どの訳も「↶」の所に、その言語のアプリの `toolbar.undo`（↶ のボタンの読み上げの名前。GLOSSARY §9.1 の 14 行目）の字を、その言語の引用符で囲んで入れただけです。en（新機能の文と審査メモ）は前から undo button と名前を言っていたので、「 (↶)」だけを外しました。ja は「ツールバーの「元に戻す」ボタンで戻せます」（「元に戻す」を 2 回続けないため、後ろを「戻せます」にし、名前の後に「ボタン」を足した）。
- **元を見ない逆翻訳はまだです**。下の逆翻訳は、日本語の元・PROPOSALS・GLOSSARY・前の逆翻訳を読み、替えた字も自分で書いたこの Claude（記号の直しの役）が書いた又聞きの形です（23 の「判定の後に替えた字」と同じ形。この作業の場には別の Claude を立てる道具がありません）。判定も同じ Claude の 2 つの見方（**意味**: 逆翻訳と訳の字を日本語の元と照らす。**語と事実**: ボタンの名前をアプリの `toolbar.undo` の字と機械で照らし、中身を契約 §3.11 と照らす）です。逆翻訳のファイルの頭には id だけを書きました（H5 の決まり）。
- **母語の人の確認ではありません。**

#### 替えた字と又聞きの逆翻訳

元の日本語（ja・source-ja の 4 つ目の点の 1 文目。替えた後）: 「動かした予定は、画面の下にすぐ出る「取り消す」か、ツールバーの「元に戻す」ボタンで戻せます。」（前は「…か、ツールバーの ↶ で元に戻せます。」）

| # | id | 前の字（替えた所） | 新しい字（替えた所） | 逆翻訳（又聞き。1 文目の全体） | 意味 | 語と事実 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5.W4.en-US（en-GB・en-AU・en-CA も） | or the toolbar's undo button (↶). | or the toolbar's undo button. | 動かした予定を戻すには、画面の下にすぐ出るメッセージの「Undo」か、ツールバーの取り消しのボタンをタップします。 | ○ | ○（`toolbar.undo` の en は Undo。名前は小文字の undo button の形で前から言っていた） |
| 2 | 1.5.W4.zh-Hans | 或工具栏上的 ↶ 按钮还原 | 或工具栏上的“撤销”按钮还原 | 動かした後の予定は、画面の下にすぐ出る知らせの中の「撤销（取り消し）」か、ツールバーの「撤销」ボタンで元に戻せます。 | ○ | ○（撤销） |
| 3 | 1.5.W4.zh-Hant | 或工具列上的 ↶ 按鈕恢復原狀 | 或工具列上的「還原」按鈕恢復原狀 | 動かした後の予定は、画面の下にすぐ出る知らせの中の「還原（元に戻す）」か、ツールバーの「還原」ボタンで元の状態に戻せます。 | ○ | ○（還原。後ろの 恢復原狀 は前の字のまま） |
| 4 | 1.5.W4.ko | 도구 막대의 ↶ 버튼으로 | 도구 막대의 ‘실행 취소’ 버튼으로 | 移した予定は、画面の下の方にすぐ出るメッセージの「실행 취소（取り消し）」か、ツールバーの「실행 취소」ボタンで戻せます。 | ○ | ○（실행 취소） |
| 5 | 1.5.W4.fr-FR（fr-CA も） | ou le bouton ↶ de la barre d’outils | ou le bouton « Annuler » de la barre d’outils | 動かした予定を元の所に戻すには、画面の下にすぐ出るメッセージの「Annuler（取り消す）」か、ツールバーの「Annuler」ボタンに触れてください。 | ○ | ○（Annuler。« » の内側は U+00A0） |
| 6 | 1.5.W4.de-DE | oder mit der Schaltfläche ↶ in der Werkzeugleiste | oder mit der Schaltfläche „Widerrufen“ in der Werkzeugleiste | ずらした予定は、画面の下にすぐ出る知らせの「Widerrufen（取り消す）」か、ツールバーの「Widerrufen」ボタンで、元へずらして戻せます。 | ○ | ○（Widerrufen） |
| 7 | 1.5.W4.it | oppure il pulsante ↶ nella barra degli strumenti | oppure il pulsante “Annulla” nella barra degli strumenti | 動かした予定を戻すには、画面の下にすぐ出るメッセージの「Annulla（取り消す）」か、ツールバーの「Annulla」ボタンに触れてください。 | ○ | ○（Annulla） |
| 8 | 1.5.W4.pt-BR | ou no botão ↶ da barra de ferramentas | ou no botão “Desfazer” da barra de ferramentas | 動かした予定を元の所に戻すには、画面の下の方にすぐ出るメッセージの「Desfazer（元に戻す）」か、ツールバーの「Desfazer」ボタンに触れてください。 | ○ | ○（Desfazer） |
| 9 | 1.5.W4.pt-PT | （pt-BR と同じ） | （pt-BR と同じ） | （pt-BR と同じ。画面は ecrã） | ○ | ○（アプリの pt-BR の Desfazer） |
| 10 | 1.5.W4.es-MX・es-ES | o el botón ↶ de la barra de herramientas | o el botón “Deshacer” de la barra de herramientas | 動かした予定を元の所に戻すには、画面の下の方にすぐ出るメッセージの「Deshacer（元に戻す）」か、ツールバーの「Deshacer」ボタンに触れてください。 | ○ | ○（アプリの es の Deshacer。es-ES は es-MX と同じ字） |
| 11 | RN15.1c（審査メモ） | the toolbar's undo button (↶) puts it back | the toolbar's undo button puts it back | 指が離れたときに 1 回だけ保存されます。メッセージの "Undo" か、ツールバーの取り消しのボタンで元に戻ります。 | ○ | ○ |
| 12 | ja・source-ja（日本語の元） | ツールバーの ↶ で元に戻せます | ツールバーの「元に戻す」ボタンで戻せます | （日本語の元なので逆翻訳は要らない） | ○（事実と照らした） | ○（`toolbar.undo` の ja は「元に戻す」。SUPPORT の「丸ボタンの ↶ は「元に戻す」です」と同じ名前） |

- **結果**: 12 行とも意味 ○・語と事実 ○、× 0・△ 0（又聞きの形）。23 の × 0 は替わりません。
- **言い過ぎ**: 「元に戻す」ボタンで戻せるのは、手書きより後に動かした予定のとき・動かしてから 10 分の間（契約 §3.11）。条件は前の字と同じく点では書きません（23 の判定で ○、R の気づき 11）。言う中身は前の字と同じで、ボタンの指し方だけが替わりました。
- **見てほしい所（nit の見込み。直していない）**: (1) `toolbar.undo` は読み上げの名前で、画面には字が出ません（左向きの矢印だけ）。店の文で名前で呼ぶと、字のボタンを探す人がいるかもしれません（Apple の記事も字の無いボタンを名前で呼ぶ形なので、そのままにした）。(2) トーストのボタンと同じ名前が 1 つの文に 2 回出る 8 つの言語（zh-Hans・zh-Hant・ko・fr・de・it・es・pt）。GLOSSARY §9 の決めたことのとおり、場所で分けています。

#### 機械で照らしたこと

この役が python で照らしました（使い捨ての道具は scratchpad の `asc15-work/sym15/tools/`。リポジトリには入れていない）。

- 13 の `whatsnew.txt` と `review-note.txt` は、HEAD（103131b）との違いが 4 行目の 1 行だけで、その行も「前の字（替えた所）」を「新しい字（替えた所）」に 1 回置き換えた字と 1 バイトも同じです（ほかの行・ほかの字は替えていない）。
- 新しい字は、どれもそのフォルダの画面の言語（`locales.json` の `language`）の `toolbar.undo` の字を含みます（`Sources/TegakiCalendar/Resources/Localizable.xcstrings`。どのボタンかは `ToolbarView.swift` の 2 か所と `ToolbarDock.swift` の `.accessibilityLabel(L.text("toolbar.undo"))` で確かめた）。
- `docs/store` の Connect に入れるファイル（新機能の文・宣伝文・説明・キーワード・サブタイトル・名前・審査メモ）に ↶ は 0 です。SUPPORT 日英（Web のページ。Connect に入れない）と契約・記録の ↶ は替えていません。
- Connect に入れる欄の字を数えました（[PROPOSALS_1_5.md](../store/PROPOSALS_1_5.md) §8.3）: Emoji=Yes・U+1F000 以上・異体字セレクタ・ゼロ幅・BOM・制御文字（改行を除く）・私用領域は 0。前例の無い字は、ja の説明の …（審査メモで前例あり）と ko の説明の ·（ko のほかの欄で前例あり）だけで、見立ては「替えなくてよい」。
- 字数とバイトは PROPOSALS §8.2（新機能の文はいちばん長い fr-FR で 2,315 字。審査メモは 3,993 バイト、L-9 の数え方で 3,992）。
- lint は commit の文に書きました（`tools/l10n/lint.py` の L-1〜L-14 と `--only L-9`）。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- **元を見ない逆翻訳**: 上の 1〜11（訳 10 の字と RN15.1c。es-ES は es-MX と同じ字）。別の役の逆翻訳が要るとリードが決めたときは、id と今のファイルの 4 行目の字だけを渡せます（逆翻訳のファイルの頭にもそう書いた）。1.4.5 の (g)（ja だけに語を足した替え）は新しい逆翻訳をしなかったが、今回は訳も替わったので、契約 §7.3 のとおりなら逆翻訳が要ります。 **→ 済み**: 2026-12-04 11 時台に、別の役 R4 が元を見ずに訳し戻し（4 行目の全体）、判定は 12 件とも ○・× 0 です（下の「23 の追記 4」）。
- 契約 §7.4 の `>` の行（「ツールバーの ↶ で元に戻せます」）と §7.5 の英語から離れる所が 1 つずつ増えた（新機能の文の 4 つ目の点は 3 か所、審査メモの (b) は「 (↶)」を外した形）。確認ページ（D3）で替えた字を見せること。
- 記録 `docs/R1_5.md` の審査メモのバイト数（今は 3,993、L-9 の数え方で 3,992）。

### 23 の追記 4（元を見ない逆翻訳、2026-12-04）

23 の追記 3 で ↶ を外した字（d43af7f）を、別の役 R4 が元を見ずに訳し戻し、判定の役が日本語の元と照らした段です。

- **元を見ない逆翻訳（第 4 回、12 件）**: R4（新しく入った別の役）が、枝 `r15-w-sym` の木で、11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt` と `review-note.txt` の 4 行目だけ（`sed -n 4p`）を読み、2026-12-04 11:1x JST に訳し戻しました。日本語の元（ja・source-ja）・契約・PROPOSALS・この REVIEW・GLOSSARY・逆翻訳のファイルは開いていません（R4 の申し立て。R4 への指示の文に何が書かれていたかは、判定の役には見えていません）。替えたのは 4 行目の 1 文目だけですが、R4 は 4 行目の全体（新機能の文の 4 つ目の点の 3 文と、審査メモの 1 の 1a〜1e）を訳し戻しました。R4 が読んだ字は、fcce621 でも d43af7f と 1 バイトも同じです（fcce621 は店の文を替えていない。機械で照らした）。
- **R4 の表の置き場**: R4 の表は scratchpad の `asc15-work/sym15/blind/blind.md` にあります（毎日 0:00 に消えうる場所）。そのため、下の「全部の表」に R4 の訳し戻しを 4 行目の全体で写しました（R4 の字のまま。機械で写した。元の言語の字は今のファイルの 4 行目）。`back/store-1_5.md`・`back/store-1_5-en.md` には写していません（下の「リードが決める物」）。
- **判定**: 判定の役（この追記を書いた Claude。逆翻訳も替えた字も書いていない。日本語の元・契約・GLOSSARY・23 の追記 3 は判定のために読んだ）が、2 つの見方で見ました。**意味**: R4 の訳し戻しを、日本語の元（`ja/whatsnew.txt`・`source-ja/whatsnew.txt` の 4 行目。2 つは同じ字）と照らす。審査メモは、d43af7f の差（「 (↶)」を外しただけ）と 1a〜1e の意図（23 の表）と照らす。**語と事実**: 4 行目の名前を、アプリの `toolbar.undo`・`toast.event.undo`・`recurrence.thisEvent`・`event.title.edit` の各言語の字（pt-PT はアプリの pt-BR、es-MX・es-ES はアプリの es）と機械で照らし（下の「機械で照らしたこと」）、中身を契約 §0.1・§3.9・§3.11 と照らす。○ は意味が元と合い、語と事実に誤りが無い物、△ は直した方がよい（should）物、× は意味が元と違う物です。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 意味 | 語と事実 | 判定 |
| --- | --- | --- | --- | --- |
| 新機能の文の 4 つ目の点（10 の訳。es-ES は es-MX と同じ字。fr-CA は fr-FR の写し） | 10 | ○ 10 | ○ 10 | ○ 10（ko に nit の案 K1） |
| 新機能の文の 4 つ目の点（en-US。en-GB・en-AU・en-CA も） | 1 | ○ | ○ | ○（nit の案 K2） |
| 審査メモの 1（RN15.1a〜1e。替えたのは 1c） | 1 | ○ | ○ | ○（nit の案 K2） |
| **計** | **12** | **○ 12** | **○ 12** | **○ 12・△ 0・× 0（nit の案 2 つ。直していない）** |

**× は 0、△ も 0 です。** 替えた 1 文目は 12 件とも、日本語の元の「画面の下にすぐ出る『取り消す』か、ツールバーの『元に戻す』ボタンで戻せます」の意味（画面の下のメッセージのボタンと、ツールバーのボタンの 2 つで、動かした予定が元へ戻る）で読めました。言う中身は ↶ の前と同じで、ボタンの指し方だけが替わったことも、R4 の字から確かめられました。23 の × 0 は替わりません（23 の 232 行、追記の 13 行、追記 3 の 12 行）。

- **23 の弱い形が、元を見ない逆翻訳に代わった文**: R4 は 4 行目の全体を訳し戻したので、23 の「判定の後に替えた字」で直しの役の 2 回目（弱い形）だけだった次の文にも、元を見ない逆翻訳ができました。どれも意味 ○ です: 新機能の文の 4 つ目の点の 3 文目（11 のフォルダ。23 の F1）、en-US の 4 つ目の点の 2 文目（F2。SUPPORT.en の S.r.1a の 1 文目は同じ字なので、その字にも元を見ない逆翻訳ができた。機械で照らした）、審査メモの 1d（F3）。23 の判定の後に替えたほかの 7 文（es-MX・es-ES の 3 つ目の点（F9）、ko の 5 つ目の点（G3）、審査メモの 2a・2c（F5・F7）、SUPPORT.en の S.h.5b・S.p.1a）は、R4 は読んでいないので、今も 2 回目の弱い形だけです（23 の「元を見ない逆翻訳がまだの物」のとおり、要るとリードが決めたときだけ）。
- **R4 の全体の気づき**: 1（11 言語とも 3 点の骨が一致）→ ○。2（en-US の引用符・ko の 참석자・zh と ko の「その回だけ」・fr と it の Annuler／Annulla）→ 下の表の 1・4・2〜4・5・7 の行のとおり。3（es-MX と es-ES が同じ字）→ ○。

#### 全部の表（第 4 回の 12 件）

R4 の訳し戻しの「」の中の字は R4 の訳で、（）の中が元の言語の字です（R4 の書き方）。「判定」の ○ は、意味と語と事実がどちらも ○ の行です。

| # | id | R4 の訳し戻し（4 行目の全体。R4 の字のまま） | 意味 | 語と事実 | 判定 | 注（R4 の気づきの扱い） |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5.W4.en-US（en-GB・en-AU・en-CA も） | ・動かした予定を戻すには、画面の下にすぐに出るメッセージの「元に戻す（Undo）」か、ツールバーの元に戻すボタン（undo button）をタップします。繰り返しの予定では、その回だけが動かされます（「この予定のみ（This Event Only）」）。あなたが招待された予定と、招待された人（invitees）がいる予定は、指で動かせません（招待された人がいる予定は「予定を編集（Edit Event）」の画面で変えます）。 | ○ | ○ | ○（nit の案 K2） | 1 文目は元の 2 つのボタン（画面の下のメッセージとツールバー）で戻る意味と合う。ja だけがトーストの「取り消す」と ↶ の「元に戻す」で字を分け、en と 9 言語は同じ Undo の語（GLOSSARY §9 の決め、22 の J1-2）なので、R4 が 2 つとも「元に戻す」と読んだのは正しい。R4 の気づき 1（ツールバーのボタンだけ引用符が無く小文字の undo）→ **替えない**。GLOSSARY §9 の決め（en は囲まず小文字の undo button。fcce621）のとおりで、R4 も「元に戻すボタン」と読めた。替えるなら K2。気づき 2（put … back）→ ○。気づき 3（Edit Event に引用符が無い）→ ○（GLOSSARY §9.1 の 20 行目の決まり。23 の R の気づき 7 と同じ）。2 文目（23 の F2）と 3 文目（F1）も元と合う |
| 2 | 1.5.W4.zh-Hans | ・移動した後の予定は、画面の下にすぐに出る知らせ（提示）の中の「取り消し（撤销）」か、ツールバーの「取り消し（撤销）」ボタンで元に戻せます。繰り返しの予定は「今回のみ（仅此次）」として動きます。招待されて参加する予定と、招待された人（受邀人）がいる予定は、指で動かせません（招待された人がいる予定は「予定を編集（编辑日程）」の画面で変えてください）。 | ○ | ○ | ○ | 撤销 は `toolbar.undo`・`toast.event.undo` の zh-Hans（2 つは同じ字。GLOSSARY §9.1 の 13・14 行目）。R4 の気づき 1（按“仅此次”移动 は「その回だけが動く」をはっきり言わない）→ **替えない**。日本語の元の「繰り返しの予定は『この回だけ』動かします」と同じ、選びの名前で言う形で、字は `recurrence.thisEvent`。R4 も「ふつうに読めば同じ意味」と書いた。気づき 2（提示）→ ○。3 文目（F1）も元と合う |
| 3 | 1.5.W4.zh-Hant | ・移動した後の予定は、画面の下にすぐに出る知らせ（提示）の中の「元に戻す（還原）」か、ツールバーの「元に戻す（還原）」ボタンで元の状態に戻せます。繰り返しの予定は「今回のみ（僅此次）」として動きます。招待されて参加する予定と、招待された人（受邀者）がいる予定は、指で動かせません（招待された人がいる予定は「予定を編集（編輯行程）」の画面で変えてください）。 | ○ | ○ | ○ | 還原 は zh-Hant の `toolbar.undo`。気づき 1 は zh-Hans と同じ扱い。気づき 2（zh-Hans の 撤销 と zh-Hant の 還原 で字が違う）→ ○（どちらもアプリの字。23 の R の気づき 4）。後ろの 恢復原狀 は前からの字。3 文目（F1）も元と合う |
| 4 | 1.5.W4.ko | ・動かした予定は、画面の下のほうにすぐに出るメッセージの「取り消し（실행 취소）」か、ツールバー（도구 막대）の「取り消し（실행 취소）」ボタンで戻せます。繰り返しの予定は「今回だけ（이번만）」動かします。招待された予定や、参加者（참석자）がいる予定は、指で動かせません（参加者がいる予定は「予定の編集（일정 편집）」画面で変えます）。 | ○ | ○ | ○（nit の案 K1） | 실행 취소 は ko の `toolbar.undo`。R4 の気づき 1（반복 일정은 ‘이번만’ 옮겨요 は、ア: 選びの「今回だけ」で動かす、イ: 今回だけは動かす、の 2 通りに読める）→ 日本語の元と同じ形で、R4 もアを自然な読みとしたので意味 ○。ほかの言語より弱いのは確かなので、替えるなら K1。気づき 2（참석자 は「参加者」）→ **替えない**。23 の R の気づき 5 のとおり GLOSSARY §9.1 の 19 行目の語で、読みの重なりは記録だけ（3 文目は 2 つの組とも「指では動かせない」と言い、編集画面へ案内するのは 참석자가 있는 일정 だけ）。気づき 3（해요体）→ ○ |
| 5 | 1.5.W4.fr-FR（fr-CA も） | ・動かした予定を元の場所へ戻すには、画面の下にすぐに出るメッセージの「取り消す（Annuler）」か、ツールバーの「取り消す（Annuler）」ボタンをタッチしてください。定期的な予定では、この回だけが動かされます（「これのみ（Celui-ci seulement）」）。招待として受け取った予定と、招待客（invités）のいる予定は、指で動かせません（招待客のいる予定は「予定を変更（Modifier l’évènement）」の画面を通してください）。 | ○ | ○ | ○ | R4 の気づき 1（Annuler はキャンセルとも読める）→ **替えない**。GLOSSARY §9 の決め（トーストのボタンは 1 つでキャンセルと並ばない。22 の J1 も ○）。ツールバーの « Annuler » は字の無い ↶ のボタンの読み上げの名前で、画面に字で出る « Annuler » は手書きを選んだときのメニューの × のボタン（`selection.deselect`、`SelectionMenuView.swift:22`）。そのメニューはツールバーには無いので、de la barre d’outils で分かれる（記録）。気づき 2（évènement）→ ○（アプリの `event.title.edit` の Modifier l’évènement と同じ綴り）。気づき 3（Celui-ci seulement）→ ○（`recurrence.thisEvent` の字）。3 文目（F1）も元と合う |
| 6 | 1.5.W4.de-DE | ・動かした予定は、画面の下にすぐに出るメッセージの「取り消す（Widerrufen）」か、ツールバーの「取り消す（Widerrufen）」ボタンで、元へ動かし戻せます。繰り返す予定では、この一つの予定だけが動かされます（「この予定のみ（Nur dieser Termin）」）。あなたが招待された予定と、招待された人（eingeladenen Personen）のいる予定は、指で動かせません（招待された人のいる予定は「予定を編集（Termin bearbeiten）」の画面で変えます）。 | ○ | ○ | ○ | Widerrufen は de の `toolbar.undo`（Apple の語）。R4 の気づき 1（Termin が繰り返しの全体にも 1 回にも使われる）→ ○。nur dieser eine Termin と選びの名前（`recurrence.thisEvent` の Nur dieser Termin）で 1 回と読める。気づき 2 → ○。3 文目（F1）も元と合う |
| 7 | 1.5.W4.it | ・動かした予定を元へ戻すには、画面の下にすぐに出るメッセージの「取り消す（Annulla）」か、ツールバーの「取り消す（Annulla）」ボタンをタッチしてください。繰り返す予定では、この回（occorrenza）だけが動かされます（「この予定のみ（Solo questo evento）」）。招待として受け取った予定と、招待された人（invitati）のいる予定は、指で動かせません（招待された人のいる予定を変えるには、「予定を編集（Modifica evento）」の画面を使ってください）。 | ○ | ○ | ○ | R4 の気づき 1（riportare indietro は「前の時刻へ動かす」とも読める余地がわずかにある）→ **替えない**。替えていない 1 文目の前半で、1 回目の R も気づきを出さず、R4 も「元へ戻す」と読んだ。un evento spostato（動かした予定）と並ぶので、元の所へ戻す読みが立つ。気づき 2（Annulla）→ fr と同じ扱い。気づき 3（occorrenza は日常語では「必要・場合」）→ ○。後ろの選びの名前（Solo questo evento）で「回」と読める。気づき 4 → ○。3 文目（F1）も元と合う |
| 8 | 1.5.W4.pt-BR | ・動かした予定を元の場所へ戻すには、画面の下の部分にすぐに出るメッセージの「元に戻す（Desfazer）」か、ツールバーの「元に戻す（Desfazer）」ボタンをタッチしてください。繰り返される予定のうち、この回（ocorrência）だけが動かされます（「この予定のみ（Só este evento）」）。招待として受け取った予定と、招待客（convidados）のいる予定は、指で動かせません（招待客のいる予定は「予定を編集（Editar evento）」の画面で変えてください）。 | ○ | ○ | ○ | Desfazer は pt-BR の `toolbar.undo`。R4 の気づき 1（voltar … ao lugar）・2（logo）→ ○。3 文目（F1）も元と合う |
| 9 | 1.5.W4.pt-PT | ・動かした予定を元に戻す（据え直す）には、画面（ecrã）の下の部分にすぐに出るメッセージの「元に戻す（Desfazer）」か、ツールバーの「元に戻す（Desfazer）」ボタンをタッチしてください。繰り返す予定のうち、この回（ocorrência）だけが動かされます（「この予定のみ（Só este evento）」）。招待として受け取った予定と、招待客（convidados）のいる予定は、指で動かせません（招待客のいる予定は「予定を編集（Editar evento）」の画面で変えてください）。 | ○ | ○ | ○ | アプリの pt-BR の Desfazer（README の決まり）。R4 の気づき 1（pt-BR との違いは repor・ecrã・que se repete・冠詞だけ）・2（ecrã）→ ○。3 文目（F1）も元と合う |
| 10 | 1.5.W4.es-MX | ・動かした予定を元の場所へ戻すには、画面の下の部分にすぐに出るメッセージの「元に戻す（Deshacer）」か、ツールバーの「元に戻す（Deshacer）」ボタンをタッチしてください。繰り返す予定のうち、この回（ocurrencia）だけが動きます（「この予定のみ（Solo este evento）」）。招待として受け取った予定と、招待客（invitados）のいる予定は、指で動かせません（招待客のいる予定は「予定を編集（Editar evento）」の画面で変えてください）。 | ○ | ○ | ○ | アプリの es の Deshacer。R4 の気づき 1（es-ES と 1 字も同じ）→ ○（README の決まり。機械で照らした）。気づき 2（ocurrencia は日常語では「思いつき」の意味が強い）→ **替えない**。2 文目の前からの字（23 の 1 回目の R と判定 J1・J2 で ○）で、選びの名前（Solo este evento）の括弧が「回」と読ませる。R4 も「カレンダーの文脈なら通じる」と書いた（記録）。気づき 3（usted）→ ○。3 文目（F1）も元と合う |
| 11 | 1.5.W4.es-ES | （es-MX と同じ字。R4 の訳し戻しも同じ字） | ○ | ○ | ○ | es-MX と同じ。R4 の気づき 1（スペインの言い方に寄せた所は無い）→ ○（README の決まり） |
| 12 | RN15.1（審査メモの 4 行目。1a〜1e。替えたのは 1c） | 1. 予定は指で動きます。週と日のページで、時刻のある予定（timed event）に触れたまま押さえ（0.5 秒。「指を使う（Use Finger）」がオンのときは 0.7 秒）、上か下へドラッグすると 15 分きざみで時刻が変わり、横へドラッグすると別の日へ移ります。保存は指が離れたときに 1 回だけです。メッセージの「元に戻す（Undo）」か、ツールバーの元に戻すボタン（undo button）で元に戻ります。動かさずに離すと、「開く（Open）」「複製（Duplicate）」「削除（Delete）」（削除は先に確かめを求めます）と、長さのつまみ（handles）が出ます。「指を使う（Use Finger）」がオフのときは、空いている時間の枠を押さえると、その時刻で「予定を追加（Add Event）」の画面が開きます（「保存（Save）」までは何も保存されません）。オンのときは、押さえた後に「ここに予定を作る（Create Event Here）」をタップします。 | ○ | ○ | ○（nit の案 K2） | 1c は d43af7f の差（「 (↶)」を外しただけ）のとおり、メッセージの "Undo" とツールバーのボタンの 2 つで戻ると読めた。1d（23 の F3。Lifting without moving）も「動かさずに離すと」で合う。R4 の気づき 1（Use Finger が何の設定でどこにあるか）→ ○。同じ審査メモの To test の段（10 行目）が in the toolbar or in Settings > Input と言う（R4 は 4 行目だけを読んだ）。気づき 2（once）・4（length）→ ○。気づき 3・6（引用符の付け方と直線の "…"）→ **替えない**。"Use Finger"・"Undo"・"Create Event Here" を引用符で囲むのは契約 §7.5 の決まり（店の道具の NOTE_TERMS）で、ほかの名前に引用符が無いのと直線の引用符は 1.4.x の審査メモからの書き方。気づき 5（Create Event Here の出る所）→ ○（after the hold で足りる。8 バイトしか残らない）。気づき 7（繰り返しの予定と招待の制限に触れない）→ **替えない**。審査メモに入れる余りは無く、新機能の文と SUPPORT が言う（23 の R の en の気づき 10 と同じ） |

#### nit の案（直していない）

- **K1（ko の 4 つ目の点の 2 文目）**: 「반복 일정은 ‘이번만’ 옮겨요.」を、fr・de・it・es・pt・en と同じ「その回だけが動く（選びの名前を括弧で）」形にする案です。例「반복 일정은 해당 회차만 옮겨져요(‘이번만’).」（語の自然さは【推定】。替えるなら ko の判定でもう一度見る）。日本語の元が今の ko と同じ形で、R4 も選びの読みを自然としたので、判定の見方は「替えなくてよい」。替えると、その 1 文の元を見ない逆翻訳がもう一度要ります。zh-Hans・zh-Hant（按“仅此次”移动・按「僅此次」移動）は R4 が「ふつうに読めば同じ意味」としたので、案に入れません。
- **K2（en の the toolbar's undo button）**: en-US の新機能の文と審査メモ（RN15.1c）の「the toolbar's undo button」を「the toolbar's Undo button」にする案です（どちらも ±0 バイト。審査メモは L-9 で 3,992 バイトのまま）。トーストのボタンの “Undo”（審査メモは "Undo"）と同じ名前のボタンだと字で分かり、Apple の英語の記事が字の無いボタンを大文字の名前で呼ぶ形（the Share button など）に寄ります【推定】。替えるなら GLOSSARY §9 の en の形（fcce621 で「囲まず小文字」と書いた）も一緒に替えます。今の字でも R4 は正しく読めたので、替えなくてもよい。

#### 機械で照らしたこと

判定の役が python で照らしました（使い捨て。scratchpad の `asc15-work/sym15/review4/`。リポジトリには入れていない）。

- 11 のフォルダの `whatsnew.txt` と `review-note.txt` の 4 行目は、fcce621 と d43af7f で 1 バイトも同じ（R4 が読んだ字と、判定した字が同じ）。es-MX と es-ES の 4 行目は同じ字。ja と source-ja の 4 行目は同じ字。
- 10 の訳の 4 行目: その言語の引用符で囲んだ `toolbar.undo` の字が 2 回（トーストのボタンとツールバーのボタン。9 言語とも `toast.event.undo` と同じ字）、`recurrence.thisEvent` の字が引用符つきで 1 回、`event.title.edit` の字が 1 回（fr の « » の内側は U+00A0）。en-US は “Undo” が 1 回と the toolbar's undo button、“This Event Only”、Edit Event。審査メモの 4 行目は "Undo" 1 回、the toolbar's undo button、"Use Finger" 2 回、"Create Event Here" 1 回。↶ はどの 4 行目にも 0。
- R4 の表から写した訳し戻しは、R4 のファイルの字と同じ（写すときに機械で照らした。es-ES の行は es-MX の行と同じ字なので、表では「同じ字」と書いた）。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- **審査メモの記録の段の「sizes」**（`review-note.txt` 14 行目「touch types, sizes and elapsed times」。c7b97ce、契約 §14.32 の 6）: 契約は「新しい英語の 1 語（sizes）は、D2 で逆翻訳の役（R）に見てもらう」と書きますが、`docs/i18n` の逆翻訳のファイルにも、この REVIEW にもまだ無く、R4 も 4 行目だけを読みました。**元を見ない逆翻訳はまだです**。次の役に渡すのは、id（審査メモの記録の段）と 14 行目の字だけで足ります。→ 2026-12-04 に済み（下の「23 の追記 5」。この点の字は書いた時のまま）。
- `back/store-1_5.md`・`back/store-1_5-en.md` の頭の「2026-12-04 の追記」は、今も「元を見ない逆翻訳はまだです」と言います。R4 の表を「第 4 回」としてそこへ写すか、この追記を指す 1 行に替えるかは、リードの段です（下の表に 4 行目の全体を写したので、R4 の元のファイルが消えても字は残る）。
- K1・K2 の案を入れるか（入れないなら記録のまま）。
- 確認ページ（D3）では、4 行目の 1 文目を 16 ロケールとも替えた後の字で見せる（23 の追記 3 のとおり）。

### 23 の追記 5（審査メモの記録の段の「sizes」の元を見ない逆翻訳、2026-12-04）

c7b97ce（契約 §14.32 の 6）で審査メモの記録の段（`docs/store/review-note.txt` の 14 行目）に足した 1 語「sizes」を、別の役 R5 が元を見ずに訳し戻し、判定の役が契約とアプリの記録のコードと照らした段です。23 の追記 4 の「元を見ない逆翻訳がまだの物」の 1 点目に当たります。

- **元を見ない逆翻訳（第 5 回、1 件）**: R5（新しく入った別の役）が、枝 `r15-w-sym` の木（002cce7）の `review-note.txt` の 14 行目だけ（`sed -n 14p`）を読み、2026-12-04 に訳し戻しました（判定の役が受け取ったのは 17:0x JST）。日本語の元・契約・この REVIEW・アプリのコード・審査メモのほかの行は開いていません（R5 の申し立て。R5 への指示の文に何が書かれていたかは、判定の役には見えていません）。替えたのは「, sizes」の挿入だけですが、R5 は 14 行目の全体を訳し戻し、気づきを 10 出しました。R5 が引いた英語は、002cce7 の 14 行目と 1 バイトも同じです（機械で照らした）。
- **R5 の表の置き場**: R5 の返事はファイルに無く、workflow の中の字だけです。そのため、下の「全部の表」に R5 の訳し戻しを 14 行目の全体で写し（R5 の字のまま）、気づきの要点と扱いを「R5 の気づきの扱い」に書きました。`back/store-1_5-en.md` には写していません（下の「リードが決める物」）。
- **判定**: 判定の役（この追記を書いた Claude。逆翻訳も 14 行目の字も書いていない。契約 §14.32・23 の追記 4・24 の F3・アプリのコードは判定のために読んだ）が、2 つの見方で見ました。**意味**: R5 の訳し戻しを、契約 §14.32 の 6 の意図（決め手になった触れ方の大きさ `UITouch.majorRadius` を記録に書くので、中身の一覧に「大きさ」を足す）と、14 行目のほかの所の意図（この REVIEW の §6 で ○ にした段）と照らす。**語と事実**: 14 行目の中身の一覧と約束を、今の木（002cce7。1.4.5 の取り込みを含む）の記録のコードと照らす。○・△・× の決まりは 23 の追記 4 と同じです（○ は意味が元と合い、語と事実に誤りが無い物、△ は直した方がよい（should）物、× は意味が元と違う物）。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 意味 | 語と事実 | 判定 |
| --- | --- | --- | --- | --- |
| 審査メモの記録の段（14 行目。c7b97ce で「touch types and elapsed times」を `touch types, sizes and elapsed times` にした） | 1 | ○ | ○ | ○（nit の案 L1） |
| **計** | **1** | **○ 1** | **○ 1** | **○ 1・△ 0・× 0（nit の案 1 つ。直していない）** |

**× は 0、△ も 0 です。** 足した「sizes」は、R5 が先に挙げた読み（「touch」が 3 つ全部に掛かり、タッチの大きさ＝指やペンの当たる面の広さ・半径）で、契約 §14.32 の 6 の意図と合いました。英語の形が「何の大きさか」を決めないこと（R5 の気づき 1）は本当ですが、ほかの読みも、記録にある物（ペンの太さ・データの大きさ）か、記録に無い物を多く見積もる読みです。14 行目の約束（手書きの中身・日付・個人の情報は入らない、自動では送らない、App Store のビルドには出ない）をどれも偽にせず、審査の人の確かめ方にも効かないので、should ではなく nit の案（L1）にしました。14 行目のほかの所も、R5 の訳し戻しは前からの意図と合い、今のコードと照らして誤りがありません。23 の × 0 は替わりません（23 の 232 行、追記の 13 行、追記 3・4 の 12 行、この追記の 1 行）。

#### 「sizes」の判定のわけ

- **意味**: R5 の読み (a)（タッチの種類、タッチの大きさ、タッチの経過時間）の「タッチの大きさ」は、契約 §14.32 の 6 の「決め手の大きさ」（`touch.majorRadius`）そのものです。R5 の日本語の訳し戻し「タッチの種類、大きさ、経過時間」も、英語と同じ並びで、意味を落としていません。
- **語と事実**: 今の木で記録のシート（`InkTrace.text` と、`--- sync ---` の下の `SyncTimeLog.text`。`Views/SettingsScreen.swift:337`）に出る「大きさ」は、次の 3 つです。
  1. 触れ方の大きさ（1.5、c7b97ce）: `EventPress.sizeMark` が `majorRadius` を pt の小数 1 桁で書く（`Ink/EventPress.swift:99-117`。印は `EPd`・`EPb`・`EPg`・`ESd`・`ESb`・`ESg`。書くのは :813・:842・:860・:863・:945・:970・:989・:992）。
  2. ペンの太さ（1.1 から）: 道具を替えた時の `T:<種類>:<色>:<太さ>`（`Ink/InkCanvasView.swift:886-897`・:1046）。R5 の気づき 3 のとおり、「tool changes」の中にも入る。
  3. データの大きさ（1.4.5 から）: `state 14KB`（`state.json` の大きさ。`Sync/ForegroundPacer.swift:355-359`）。24 の F3 で「一覧に無い」と記録した同期の行の 1 つ。
  - R5 の読み (b) の 5 つのうち、線の太さ・データの量は記録にあり、sizes と読んで誤りではありません。ページ・キャンバスの大きさ、画面・ウィンドウの大きさ、文字・手書きの大きさは記録に無く、読み手が多く見積もる側の読みです。「手書きの大きさ」と取られて "no handwriting content" と合わなく見える恐れ（R5 の気づき 1 の最後）も、大きさは中身ではないので、括弧の約束は偽になりません。
- **重さ**: 23 の F3（Holding → Lifting）は審査の人の確かめ方に効いたので should でした。「sizes」の読みは、長押しの場所・出るビルド・送らないことのどれも替えないので nit です。

#### R5 の気づきの扱い

| # | R5 の気づき（要点） | 照らしたこと | 扱い |
| --- | --- | --- | --- |
| 1 | sizes に「touch」が掛かるか決まらない。掛からなければ、線の太さ・ページの大きさ・画面の大きさ・データの量・手書きの大きさとも読める。"touch sizes" のように何の大きさかを書く形が誤解しにくい | 上の「「sizes」の判定のわけ」 | ○。案は L1（直していない） |
| 2 | elapsed times が何の時間か開いている。各行に時刻が付くか分からない。dates は「予定の日付」とも「記録の日時」とも読める | `InkTrace` の行は、その記録の最初の行からの ms（`Ink/InkTrace.swift:20-28`。`Date` で測り、`systemUptime` は使わない :9-12）。同期の行は最初の行からの秒と、`leave sent 2.4s`・`age=4.2s` などの秒（`Sync/SyncTimeLog.swift:8-9`）。壁の時計の時刻・日付はどの行にも無い | ○。R5 の 4 つの読み（押していた長さ・操作の間・処理の時間・開いてからの時間）は、どれも行の差か同期の行の秒で記録にあり、偽にならない。dates の 2 つの読みも、どちらも記録に無いので括弧は両方の読みで合う |
| 3 | tool changes は「道具の切り替え」とも「色・太さの変更」とも読め、後の読みは sizes と重なる | `T:<道具>`（ペンは種類・色・太さ。`Ink/InkCanvasView.swift:886-897`・:1046） | ○。2 つの読みとも記録にある |
| 4 | page types が「表示の種類（日・週・月・年）」か「紙の型」か | `A:<ページの種類>`（`Ink/InkCanvasView.swift:813`。day・week・month・year、`TegakiKit/Sources/Layout/PageLayout.swift:5-7`）。紙の型はアプリに無い | ○。1 つ目の読みが正しい |
| 5 | (sandbox receipt) が見分け方の説明か条件か | `InkTrace.isAvailable` がレシートの名前 `sandboxReceipt` で見分ける（`Ink/InkTrace.swift:37-42`） | ○。2 つの読みは同じ事を言う |
| 6 | "in Japanese in every language" が題だけか、ログ全体か | 題「記録」とボタン「閉じる」「コピー」は訳さない字（`Ink/InkTrace.swift:61`・:65・:68）。中身の行は ASCII で、頭の 1 行だけアプリの名前「てがきカレンダー」（:33） | ○。位置からの読み（題）が正しい（記録） |
| 7 | log sheet が「表計算のシート」とも読める | iOS のシート（`Views/SettingsScreen.swift:336-338` の `InkTraceSheet`）。14 行目が開く所と題を言う | ○（24 の R の en の気づき 2 と同じ扱い） |
| 8 | "nothing is sent automatically" の範囲がログかアプリ全体か | セミコロンの前の「利用者がコピーして開発者に送れる」を受け、範囲は記録。アプリの同期（利用者自身の iCloud）は 16 行目が言う | ○ |
| 9 | "it never appears in App Store builds" は、App Store のビルドで裏で記録を取るかを言わない | App Store のビルドには長押しの入口もシートも無い（`Views/SettingsScreen.swift:750-756`）。同期の行は書かない（`SyncTimeLog.enable(InkTrace.isAvailable)`、`Support/AppDelegate.swift:29`）。`InkTrace` の行（1.5 の大きさの印も）は、どのビルドでもメモリの中に最後の 64 行を持つ（`InkTrace.note` に版の分かれは無い。`Ink/InkTrace.swift:15-28`）が、表示も保存も送りもしない | ○。英語は「現れない」とだけ言い、偽ではない。1.1 からの字で、1.5 の大きさの印もこの形に従う。**替えない**（審査メモの余りは lint の数え方で 8 バイト）。審査の人に問われたら、この事実で答える（記録） |
| 10 | "touching and holding" は長押し。"About" の日本語の画面名が分からない | en のアプリの字は `settings.info.header` が About、`settings.info.version` が Version（`Localizable.xcstrings`。機械で照らした）。日本語の画面は 設定 › 情報 › バージョン | ○ |

#### 全部の表（第 5 回の 1 件）

| # | id | R5 の訳し戻し（14 行目の全体。R5 の字のまま） | 意味 | 語と事実 | 判定 |
| --- | --- | --- | --- | --- | --- |
| 1 | 審査メモの記録の段（`review-note.txt` 14 行目。替えたのは「, sizes」の挿入だけ） | TestFlight と App Review のビルド（サンドボックスのレシート）でのみ、設定 > About（このアプリについて）> バージョン に触れて押し続けると、「記録」という題のログのシートが開きます（題はどの言語でも日本語のままです）。利用者はこれをコピーして開発者に送れます。自動では何も送られません。中にあるのは、アプリと OS の版、機器の機種、道具の変更、ページの種類、線（ストローク）の数、タッチの種類、大きさ、経過時間だけです（手書きの中身、日付、個人の情報は入りません）。そしてこれは App Store のビルドには決して現れません。 | ○ | ○ | ○（nit の案 L1） |

#### nit の案（直していない）

- **L1（14 行目の `touch types, sizes and elapsed times`）**: 「touch types and sizes, and elapsed times」にする案です（+4 バイト。審査メモは wc 3,997・lint の数え方 3,996、上限 4,000）。sizes が触れ方の大きさだと字で決まります。ただ、今の字の sizes はペンの太さ（tool changes の中）と同期の `state …KB` も覆うので、L1 にすると `state …KB` は一覧の外に戻ります（24 の F3 のとおり、一覧に足すならリードが決める）。今の字でも R5 は契約の意図の読みを先に挙げ、どの読みでも約束は偽にならないので、判定の見方は「替えなくてよい」です。替えると、契約 §14.32 の 6 の字と確認ページの道具（scratchpad の `confirm15` の `NOTE_EDITS` と「, sizes」の照らし）も替わり、替えた字の元を見ない逆翻訳がもう一度要ります。

#### 機械で照らしたこと

判定の役が python で照らしました（使い捨て。scratchpad の `confirm15-work4/sizes5/`。リポジトリには入れていない）。

- R5 が引いた英語は、002cce7 の `review-note.txt` の 14 行目と 1 バイトも同じ。14 行目は c7b97ce・d43af7f・002cce7 で同じ字（d43af7f は 4 行目だけを替えた）。c7b97ce の親との差は「, sizes」の挿入 1 か所だけ。`touch types, sizes and elapsed times` は審査メモに 1 回。
- 審査メモは wc 3,993・lint の数え方（最後の改行を除く）3,992 バイト（23 の追記 3 の数のまま。この追記は審査メモを替えていない）。14 行目は 488 バイト。
- en のアプリの字（`settings.info.header` About・`settings.info.version` Version）を `Localizable.xcstrings` から読んだ。
- この見出しの字と、上の「× は 0、△ も 0 です。」「母語の人の確認ではありません。」は、確認ページの道具（scratchpad の `confirm15`）が判定済みと読む印です（道具の役の決め）。見出しの字を替えるときは、道具も替えます。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- 23 の追記 4 の「審査メモの記録の段の「sizes」」の点は、この追記で済みました（追記 4 の点の字は替えず、末尾に指しを足した）。
- L1 の案を入れるか（入れないなら記録のまま）。
- R5 の訳し戻しを `back/store-1_5-en.md` に「第 5 回」として写すかは、リードの段です（上の表に 14 行目の全体を写したので、字は残る）。
- 14 行目の中身の一覧に、1.4.5 の同期の行（数・秒・`state …KB`・回線の言葉）を足すかは、24 の F3 のとおりリードが決める物のままです（この追記では触れていない）。

### 23 の追記 6（審査メモの記録の段の「sync times」の元を見ない逆翻訳、2026-12-05）

リードの決め L24（2026-12-05。`docs/R1_5.md` の「審査メモの記録の段の同期の時間と道具の直し・リードの決め L24〜L28」、契約 §15.11）で、審査メモの記録の段（`docs/store/review-note.txt` の 14 行目）の "touch types, sizes and elapsed times" を `touch types, sizes, elapsed and sync times` にしました（+6 バイト）。その段を別の役 R6 が元を見ずに訳し戻し、別の判定の役 J6 が契約とアプリの記録のコードと照らした段です。23 の追記 5 の「元を見ない逆翻訳がまだの物と、リードが決める物」の最後の点（14 行目の一覧に 1.4.5 の同期の行を足すか）のうち、同期の時間を足した所に当たります。

- **書き手**: この追記は、R6 と J6 の返事を、書き手の役 W2 が写して書きました。W2 は R6 でも J6 でもなく、逆翻訳も判定もしていません。14 行目の字も書いていません（字は前倒しの Workflow の案で、L24 で 1 バイトも替えずに採った）。W2 は、下の「機械で照らしたこと」と、J6 が挙げたコードの所を読んで確かめました。
- **元を見ない逆翻訳（第 6 回、1 件）**: R6（新しく入った別の役）は、14 行目の段（記録の段の 2 文）を、R6 への指示の文の中で受け取りました。`sed` などでファイルから読んだのではありません（ここまでは**リードの知らせ**: リードが R6 への指示の文に段の字を書き、ファイルを 1 つも開かないように言った）。R6 が返した「開いた物」の一覧は空で、日本語の元・契約・この REVIEW・アプリのコード・審査メモのほかの行を含め、ファイルを 1 つも開いていません（ここは **R6 の申し立て**。23 の追記 5 の R5 と同じく、確かめられるのは返事の字だけ）。R6 への指示の文に、段の字のほかに何が書かれていたかは、J6 にも W2 にも見えていません（見えるのは、上のリードの知らせと R6 の返事だけ）。そのため、R6 が受け取った英語が今の 14 行目と 1 バイトも同じかは、機械で照らせていません（R6 の訳し戻しの並びは、今の 14 行目の英語の並びと合う）。R6 は段の全体を 2 文に分けて訳し戻し、気づきを 12 出しました。
- **R6 の表の置き場**: R6 の返事はファイルに無く、workflow の中の字だけです。そのため、下の「全部の表」に R6 の訳し戻しを写し（R6 の字のまま。文 1 と文 2 の間の改行だけを空白にした）、気づきの要点と扱いを「R6 の気づきの扱い」に書きました。`back/store-1_5-en.md` には写していません（下の「リードが決める物」）。
- **判定**: 判定の役 J6（逆翻訳も 14 行目の字もこの追記も書いていない。2026-12-05 11:43 JST に時計を読み、どのファイルも書かずに読んだだけ）が、23 の追記 5 と同じ 2 つの見方で、段を 6 つの所に分けて見ました。**意味**: R6 の訳し戻しを、L24 の意図（1.4.5 から「記録」の「--- sync ---」の下に入る同期の時間を、記録の段で言う）、1.4.5 の契約 §3.6「(f) 端末の中だけの時間の記録」（`docs/R1_4_5_CONTRACT.md:516`）、`Sync/SyncTimeLog.swift` の頭の注（"how long syncing takes"、:3）と、14 行目のほかの所の意図（23 の追記 5 で ○ にした段）と照らす。**語と事実**: 14 行目の一覧と約束を、今の木（`r15` 2509538 と同じコード。この追記の commit はコードを替えていない）の記録のコードと照らす。○・△・× の決まりは 23 の追記 4・5 と同じです（○ は意味が元と合い、語と事実に誤りが無い物、△ は直した方がよい（should）物、× は意味が元と違う物）。
- **母語の人の確認ではありません。**

#### 結果

| 対象 | 行 | 意味 | 語と事実 | 判定 |
| --- | --- | --- | --- | --- |
| 審査メモの記録の段（14 行目。L24 で `touch types, sizes and elapsed times` を `touch types, sizes, elapsed and sync times` にした） | 1 | ○（6 つの所とも ○） | ○（6 つの所とも ○） | ○（nit 4 つ。J6-1〜J6-4） |
| **計** | **1** | **○ 1** | **○ 1** | **○ 1・△ 0・× 0（nit 4 つ。直していない。J6-4 の契約の記録は L25 の §15.11）** |

**× は 0、△ も 0 です。** 足した「sync times」は、R6 が先に挙げた読み (a)（経過時間と同期の時間の 2 種類）でも、読み (b)（elapsed が両方に掛かり、どちらも長さ）でも、記録の中身と合いました。同期の行にあるのは、秒の長さ（`push ok 0.6s`・`leave sent 2.4s`・`pull err net 1.2s`・`age=4.2s`・`events changed +3.2s`）と、最初の行からの秒（行の頭の `[12.3]`）だけです。読み (c) のうち「同期した時刻（何時何分）」は、記録に無い物を多く見積もる側の読みです。「同期の回数」は、記録にある物（`n=`・`dirty=`・`x12`）です。どの読みも、14 行目の約束（手書きの中身・日付・個人の情報は入らない、自動では送らない、App Store のビルドには出ない）を偽にしません。審査の人の確かめ方（長押しの場所・出るビルド・送らないこと）にも効かないので、should ではなく nit（J6-1）にしました。14 行目のほかの所（今回替わっていない所）も、R6 の訳し戻しは前からの意図と合い、今のコードと照らして誤りがありません。23 の × 0 は替わりません（23 の 232 行、追記の 13 行、追記 3・4 の 12 行、追記 5 の 1 行、この追記の 1 行）。

#### J6 の 6 つの所

| # | 所 | 意味 | 語と事実 | J6 が照らしたこと（要点） |
| --- | --- | --- | --- | --- |
| 1 | 文 1 の前半: 出るビルドと開き方（In TestFlight and App Review builds (sandbox receipt) only, touching and holding Settings > About > Version opens a log sheet titled 「記録」 (in Japanese in every language)） | ○ | ○ | 今回替わっていない所。R6 の訳は、23 の追記 5 で ○ にした意図と同じ。シートが出る条件はレシートの名前だけで、バイナリは同じ（`InkTrace.isAvailable` は、スクリーンショットのモードでなく、`appStoreReceiptURL` の名前が `sandboxReceipt` の時。`Ink/InkTrace.swift:40-42`）。長押しの入口はその時だけ付く（`Views/SettingsScreen.swift:750-756`、:753 の `onLongPressGesture`）。題「記録」とボタン「閉じる」「コピー」は訳さない字（`Ink/InkTrace.swift:61`・:65・:68）。en のアプリの字は About・Version（23 の追記 5 で機械で照らした物のまま）。 |
| 2 | 文 1 の後半: コピーして送れる・自動では送らない（that the user can copy and send to the developer; nothing is sent automatically） | ○ | ○ | 今回替わっていない所。〔コピー〕を押した時だけ `UIPasteboard` に写す（`Ink/InkTrace.swift:67-71`）。同期の行はメモリだけで、`state.json`・UserDefaults・ファイル・CloudKit に書かず、どこへも送らない（`Sync/SyncTimeLog.swift:8-10`。置き場は鍵の付いた `State` だけ、:237-273）。`InkTrace` もメモリの 64 行だけ（`Ink/InkTrace.swift:15-28`）。 |
| 3 | 文 2 の「It holds only」の一覧（the app and OS versions, device model, tool changes, page types, stroke counts, touch types, sizes, elapsed and sync times）。新しい語は「, elapsed and sync times」 | ○ | ○ | R6 の「アプリと OS のバージョン、端末の機種、道具の切り替え、ページの種類、ストローク（線）の数、タッチの種類、大きさ、経過時間と同期の時間だけです」は、英語と同じ並びで意味を落としていない。シートの字は `InkTrace.text` の後に「--- sync ---」と `SyncTimeLog.text`（`Views/SettingsScreen.swift:337`）。版・OS・機種は頭の 1 行（`Ink/InkTrace.swift:33`）、道具は `T:<種類>:<色>:<太さ>`（`Ink/InkCanvasView.swift:886-897`・:1046）、ページの種類は `A:<kind>`（:813）、線の数は `C+a-r`・`R<n>`・`L<n>`（:2458・:2321・:2742 ほか）、触れ方の種類は `Dp`/`Df`/`Di`・`Up`/`Uf`/`Ui`（:2343・:2369・:2380-2386）、大きさは `EventPress.sizeMark` の `majorRadius`（`Ink/EventPress.swift:99-117`）と、23 の追記 5 のとおりペンの太さ・`state …KB`。「sync times」に当たる物は、`push ok 0.6s`・`push err net 0.6s`（`Sync/SyncTimeLog.swift:143-148`）、`leave sent 2.4s (pull 0.6s push 1.4s)`（:135-140）、`pull err net 1.2s`（:200-203）、pull の `age=4.2s`（今 − 記録の modificationDate の秒、:96-121）、`events changed +3.2s`（`Calendar/EventRefresh.swift:114`）、各行の頭の `[12.3]`（同期の最初の行からの秒、:231-233・:253-255）。どれも秒の長さか相対の秒で、壁の時計の時刻は無い。一覧が全部ではないことは、知っている nit（J6-2、L24）。 |
| 4 | 新しい語だけ: 「touch types, sizes and elapsed times」→「touch types, sizes, elapsed and sync times」（+6 バイト） | ○ | ○ | R6 は「touch」を sync times にまで掛けず、elapsed と sync を times に掛かる 2 つの語と読んだ。1.4.5 の審査メモの 5「the sync times in the log sheet stay on the device」（f253227 の `review-note.txt` の 8 行目）と同じ語なので、1.5 で入れ替わる 1.4.5 の段の言うことを、記録の段へ移した形として読める。WT の `review-note.txt` は案（scratchpad の `ci15m3/d2/review-note.proposed.txt`）と 1 バイトも同じで、2509538 との差は 14 行目の 1 か所だけ。読み (c)（時刻）の恐れは J6-1。 |
| 5 | 括弧（no handwriting content, dates or personal information） | ○ | ○ | 今回替わっていない所。R6 の気づき 5（dates が記録の日時か予定の日付か）は、どちらの読みも記録に無いので、括弧は両方の読みで合う。同期の行は ASCII だけで、ASCII でない字は「?」に替える（`Sync/SyncTimeLog.swift:248`）。ページは数だけ（`leaveLine` は `dirty.count`、:129-131）、失敗は決まった短い語（:151-166）、回線は `up`/`down`・`wifi`/`cell`・`low` だけ（`Sync/NetworkWatch.swift:28-31`）、state は KB の数だけ（`Sync/ForegroundPacer.swift:355-362`）。age は modificationDate から出した秒の長さで、日付そのものは書かない（`Sync/SyncTimeLog.swift:111-121`）。1.5 の予定の印は決まった字（`Views/EventDragController.swift:656`・:903・:1008・:1078・:1468。注 :194 に「id・題・時刻・日付を書かない」）と大きさの印（`Ink/EventPress.swift:99-117`）。`InkTrace` の時刻は `Date` で測った最初の行からの ms で、`systemUptime` は使わない（`Ink/InkTrace.swift:9-12`・:20-28）。新しい語が括弧の直前に来たので、時刻の読みとの関係は J6-1 で見た（偽にならない）。 |
| 6 | App Store の約束（and it never appears in App Store builds） | ○ | ○ | 今回替わっていない所。App Store のビルドでは、バージョンの行は長押しの無いただの行（`Views/SettingsScreen.swift:750-756`）。同期の行は App Store のビルドでは 1 行も書かない（`Support/AppDelegate.swift:29` の `SyncTimeLog.enable(InkTrace.isAvailable)`、`Sync/SyncTimeLog.swift:36-41` の `guard state.enabled`）。`InkTrace` の行はどのビルドでもメモリに最後の 64 行を持つ（`Ink/InkCanvasView.swift:846-849` の「always」）が、表示も保存も送りもしない（23 の追記 5 の R5 の気づき 9 と同じ事実。英語は「現れない」とだけ言い、偽ではない）。 |

#### R6 の気づきの扱い

| # | R6 の気づき（要点） | 照らしたこと | 扱い |
| --- | --- | --- | --- |
| 1 | 「elapsed and sync times」は読み方が 3 つある。(a) 経過時間と同期の時間の 2 種類（自然な読み）。(b) elapsed が両方に掛かり、どちらも長さ。(c)「sync times」だけで「同期した時刻」とも「同期の回数」とも読め、時刻と読むとすぐ後の「no ... dates」と食い違って見える。長さだけなら「elapsed time and sync duration」の形が迷わない | 上の 3・4 の所。同期の行は秒の長さと相対の秒だけで、壁の時計の時刻も日付も無い（`Sync/SyncTimeLog.swift:8-9`・:111-121・:135-148・:231-233・:253-255）。回数に当たる `n=`・`dirty=`・`x12` は記録にある。1.4.5 の役 R も同じ語を「同期の時刻」と訳し戻していた（`docs/i18n/back/store-1_4_5-en.md:37`） | ○。(a)・(b) はコードと合う。(c) の「時刻」は多く見積もる側の読みで、約束を偽にしない。nit J6-1（直していない。直すには余りのバイトが足りない） |
| 2 | 「touch types」は、指か Apple Pencil かという入力の道具の種類とも、タップ・長押し・スワイプという触り方の種類とも読める。文 1 の「touching and holding」と同じ touch なので、触り方に寄って読まれやすい | 記録の触れ方の種類は `UITouch.TouchType` の 1 字（`p` Pencil・`f` 指・`i` ポインタ。`Ink/InkCanvasView.swift:2343`・:2369・:2380-2386） | ○。入力の道具の読みが正しい。触り方の読みでも、記録に無い物を言う約束にはならない。1.1 からの字で、今回替わっていない（替えない） |
| 3 | 「sizes」に名詞が無く、何の大きさか分からない | 23 の追記 5 の「「sizes」の判定のわけ」と同じ | ○。nit J6-3（23 の追記 5 の案 L1 の扱いのまま。上げ直さない） |
| 4 | 「It holds only」の only と括弧の並びで、一覧が中身の全部と読める。一覧に無い物（ビルド番号・言語や地域の設定・記録の時刻など）が 1 つでも入れば、文は正しくなくなる | ビルド番号は版の字の中にある（`SettingsScreen.versionText` は「<版> (<ビルド>)」の形、`Views/SettingsScreen.swift:209-213`。頭の 1 行に出る）。言語・地域は記録の行に無い（`InkTrace.swift`・`SyncTimeLog.swift` に `Locale` の読みは無い）。記録の時刻は相対の秒か ms だけ。ただし同期の行の数・回線の種類・失敗の語・きっかけの名前・events の行・`state …KB` は一覧に名前が無い | ○。R6 が挙げた 3 つは、版の中にあるか、記録に無いか、「elapsed and sync times」に入る。名前の無い物が残ることは、知っている nit（J6-2。下の「知っている nit」、リードの決め L24） |
| 5 | 「dates」は記録の日時とも、カレンダーなので予定の日付とも読める。同期や記録の時刻が残るなら「日付なし」との関係が問われるかもしれない | 上の 5 の所。どちらの読みの日付も記録に無い | ○ |
| 6 | 「Settings > About > Version」は、アプリの中の設定とも、iOS の「設定」アプリとも読める | 23 の追記 5 の R5 の気づき 10 と同じ（en のアプリの字は About・Version） | ○。1.1 からの字で、今回替わっていない |
| 7 | 「(in Japanese in every language)」は、題だけか、シートの中身もか | 23 の追記 5 の R5 の気づき 6 と同じ（題とボタンは訳さない字、中身の行は ASCII） | ○。R6 は題だけと読み、それが正しい |
| 8 | 審査用のビルドと店のビルドが別物と受け取られるおそれ。「sandbox receipt」だけでは見分け方として伝わりにくい | 23 の追記 5 の R5 の気づき 5 と同じ（バイナリは同じで、レシートの名前で見分ける。`Ink/InkTrace.swift:40-42`） | ○。英語は条件を言い、偽ではない |
| 9 | 「tool changes」は、道具を切り替えた記録とも、道具の設定を変えた記録とも読める | 23 の追記 5 の R5 の気づき 3 と同じ（`T:<種類>:<色>:<太さ>`） | ○。2 つの読みとも記録にある |
| 10 | 「send to the developer」の送り方が書かれていない | 〔コピー〕で写すだけ（`Ink/InkTrace.swift:67-71`）。送るのは利用者の手 | ○。R6 も「コピーして手で送る」と読んでいる |
| 11 | 「log sheet」の sheet は iOS の画面のシートと読むのが自然だが、記録用紙とも読める | 23 の追記 5 の R5 の気づき 7 と同じ | ○ |
| 12 | 「page types」は日・週・月などの画面の種類、「stroke counts」は線の本数と読め、「no handwriting content」と矛盾しない | `A:<kind>`（`Ink/InkCanvasView.swift:813`）、線の数（:2458・:2321・:2742 ほか） | ○。R6 の読みのとおり |

#### 全部の表（第 6 回の 1 件）

| # | id | R6 の訳し戻し（14 行目の全体。R6 の字のまま。文 1 と文 2 の間の改行だけを空白にした） | 意味 | 語と事実 | 判定 |
| --- | --- | --- | --- | --- | --- |
| 1 | 審査メモの記録の段（`review-note.txt` 14 行目。替えたのは「 and elapsed」を「, elapsed and sync」にした 1 か所だけ） | 【文 1】TestFlight 版と App Review（審査）用のビルド（サンドボックスのレシートのもの）に限り、［設定］＞［このアプリについて］＞［バージョン］を長押しすると、「記録」という題のログのシートが開きます（題はどの言語でも日本語で出ます）。利用者はこのシートの中身をコピーして、開発者に送ることができます。自動では何も送信されません。 【文 2】このシートに入っているのは、アプリと OS のバージョン、端末の機種、道具の切り替え、ページの種類、ストローク（線）の数、タッチの種類、大きさ、経過時間と同期の時間だけです（手書きの内容、日付、個人情報は入っていません）。また、このシートは App Store 版には決して出てきません。 | ○ | ○ | ○（nit J6-1〜J6-4） |

#### nit（直していない）

- **J6-1（新しい指摘。14 行目の「sync times」）**: 「同期にかかった時間」のほかに「同期した時刻（何時何分）」とも読めます（R6 の気づき 1 の (c)）。1.4.5 でも別の役 R が同じ語を「同期の時刻」と訳し戻していました（`docs/i18n/back/store-1_4_5-en.md:37`）。2 人の別々の読み手がこの読みに行ったことになります。記録には壁の時計の時刻も日付も無く、行は秒の長さと相対の秒だけなので、この読みは記録の中身を多く見積もる側です。括弧の「no ... dates」も、ほかの約束も偽になりません。審査の人の確かめ方にも効かないので should ではありません。直すなら「elapsed and sync durations」（+4 バイト）などですが、審査メモは今 L-9 の数え方で 3,998 バイト（上限 4,000）なので、どこかを削らないと入りません（契約 §7.5・§15.11 のとおり、先に英語の 1 を短くする）。判定の見方は「直さず記録だけ」です。
- **J6-2（知っている nit の再掲。リードの決め L24。should に上げ直さない）**: 「only」の一覧は全部ではありません（下の「知っている nit」）。新しい語は「--- sync ---」の段そのものに名前を付けたので、差は前より狭くなりました。R6 の「times＝回数」の読みでは数も覆われます。どれも手書き・日付・個人の情報ではないので、括弧の約束は今も合います。
- **J6-3（23 の追記 5 の案 L1 の再掲）**: 「sizes」が何の大きさか、字では決まりません（R6 の気づき 3）。新しい語で sizes の前後の形は替わっておらず、R6 も「タッチの種類、大きさ」と英語の並びのまま訳しました。L1 の扱い（直していない・リードが決める）のままです。
- **J6-4（契約の記録）**: J6 が見た時（11:43 JST）、契約 §14.32 の 6（`docs/R1_5_CONTRACT.md:1742`）は審査メモの替えを「touch types, sizes and elapsed times」とバイトの数（wc 3,999・余り 1）で書いたままで、この替えを言っていませんでした。契約だけを読む人には、14 行目の今の字の元が分かりません。→ リードの決め L25 で、契約に §15.11「審査メモの記録の段の 2 つ目の形（同期の時間、2026-12-05）」を足しました（この追記と同じ commit。§14.32 の 6 は大きさの段の記録として残す）。R6 の訳し戻しを `back/store-1_5-en.md` に写すかは、リードの段のままです（23 の追記 5 と同じ）。

#### 知っている nit（リードの決め L24。足していない物）

「It holds only」の後の一覧は、記録の中身のすべてではありません。同期の行には時間のほかに、次の物も入ります。

- ページの数: pull の `n=`・`del=`・`echo=`（`Sync/SyncTimeLog.swift:96-124`）、leave の `dirty=`（:129-131）・`leave unsent dirty=`（`Sync/LeaveSender.swift:226`）。
- 回線の種類と省データ: `net now up cell low`・`net lost`・`net back up wifi` など（`Sync/ForegroundPacer.swift:283`・:289・:296、`Sync/NetworkWatch.swift:28-31`）。
- 失敗の種類の語: `net`・`wait`・`conflict`・`quota`・`auth` など（`Sync/SyncTimeLog.swift:151-166`）。
- きっかけの名前: `via launch`・`active`・`follow`・`poll`・`network`・`tap`・`push`・`leave`（`Sync/SyncTimeLog.swift:17-19`）。
- `events refresh`・`events changed` の行（`Calendar/EventRefresh.swift:34`・:114。`events changed` の秒は「sync times」に入る）。
- `state …KB`（`Sync/ForegroundPacer.swift:355-362`。23 の追記 5 の読みでは "sizes" に入る）。

どれも ASCII で、書いた字や個人の情報ではないので、括弧の約束と「nothing is sent automatically」は正しいままです。足すには余りの 1 バイト（L-9 の数え方で 2 バイト）では足りないので、足していません（リードの決め L24）。同じ一覧は `docs/store/PROPOSALS_1_5.md` §3.2 と契約 §15.11 にもあります。

#### 機械で照らしたこと

W2 が python で照らしました（使い捨て。scratchpad の `w2d2s/mech.py`。リポジトリには入れていない）。

- WT の `review-note.txt` は、案（scratchpad の `ci15m3/d2/review-note.proposed.txt`）と 1 バイトも同じ。2509538 との差は 14 行目の 1 か所だけで、「 and elapsed」が「, elapsed and sync」になった。`touch types, sizes, elapsed and sync times` は審査メモに 1 回で、前の `touch types, sizes and elapsed times` は残っていない。
- 審査メモは `wc -c` 3,999・L-9 の数え方（最後の改行を除く）3,998 バイト・3,746 字（2509538 は 3,993・3,992・3,740）。14 行目は 488 → 494 バイト。
- 1.4.5（f253227）の審査メモで "sync times" を持つのは 8 行目（What is new の 5）の 1 行だけ。記録の段（16 行目、481 バイト）に "sync" は無い。1.5 の「What is new in 1.5」に "sync times" は無い。
- J6 が挙げたコードの所の行の番号に、誤りはありませんでした。`InkTrace.isAvailable` の 40-42 行（J6 の字）も合っています（37-39 行は注、40 行が `static var isAvailable: Bool {`、41 行が本体、42 行が `}`。1.4.5 の契約 `docs/R1_4_5_CONTRACT.md:370`・:522 も 40-42）。142b3dc では W2 がこれを誤って 39-41 に「直して」いたので、見直しの後の直しの commit で、上の 2 か所（J6 の所の 1 と R6 の気づきの 8）とこの点を 40-42 に戻しました。J6 の字とこの追記の字が違うのは、次の 2 つだけです。(1) J6 は `EventPress.sizeMark` だけを 2 つの範囲（101-117 と 98-117）で挙げていました。この追記では、注の頭から関数を閉じる `}` までの 99-117 にそろえました（98 行は空の行、99 行が注の頭、105 行が `static func sizeMark`、117 行が `}`。78a7f34 と 9878aea で同じ）。2 つの範囲はどちらも関数の本体を含んでいて、誤りではありません。23 の追記 5 の所の 1 の `Ink/EventPress.swift:98-117` も、同じ 99-117 にそろえました（2026-12-05、記録の commit）。(2) J6 の所の 3 の `Calendar/EventRefresh.swift:114`（`events changed` の秒の行）は J6 の返事に無く、書き手（W2）が足しました。直しの役が、この追記の行の番号を全部 142b3dc の木（`git show 142b3dc:<ファイル>`）で読み直し、ほかに違う所が無いことを確かめました（2026-12-05 13:2x JST）。
- この見出しの字と、上の「× は 0、△ も 0 です。」「母語の人の確認ではありません。」と、句 `touch types, sizes, elapsed and sync times` は、確認ページの道具（scratchpad の `confirm15` の `REV23_6`）が判定済みと読む印です（道具の役の決め。23 の追記 5 の印と同じ形）。見出しの字を替えるときは、道具も替えます。

#### 元を見ない逆翻訳がまだの物と、リードが決める物

- J6-1 を直すか（直すなら、先に英語の 1 を短くしてバイトを空け、替えた字の元を見ない逆翻訳をもう一度する）。判定の見方は「直さず記録だけ」。
- R6 の訳し戻しを `back/store-1_5-en.md` に「第 6 回」として写すかは、リードの段です（上の表に 14 行目の全体を写したので、字は残る）。
- 23 の追記 5 の最後の点（14 行目の一覧に 1.4.5 の同期の行を足すか）は、L24 で同期の時間だけを足し、ほかは足さないと決まりました（上の「知っている nit」）。追記 5 の点の字は替えていません。

## 24. 1.4.5 の店と Web の文（新機能の文・審査メモの 1.4.5 の段・SUPPORT 日英、2026-12-03）

元は契約の第 4 版 §7.2〜§7.4（[R1_4_5_CONTRACT.md](../R1_4_5_CONTRACT.md)）と、本人の 2026-12-03 の言葉「同期方法の改善は、前倒しした方が良いかもしれません」です。**本人への問い 1（画面の上の ☁ を押した時、A すぐに同期する・B 今のまま設定を開く。契約 §0.4）の答えはまだ無いので、文は全部、既定 A の形です。** B の字は下の「問い 1 で B のときの字」に用意しました。替わった文は 3 つの所にあります。(1) 新機能の文の 3 つの点（`docs/store/source-ja/whatsnew.txt`・`ja/whatsnew.txt`。契約 §7.2 の `>` の行を元に、役 A がコードと照らして 4 か所を直した。[PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) §1.1 の (a)〜(d)。3 つ目の点は K-8 の文の 1.4.5 の形で、1 文目は 1.4.4 の 3 つ目の点の 1 文目と同じ字。訳についての 1 行は 1.4.4 と同じ字で、18 の判定が今も有効）。(2) 審査メモの「What is new in 1.4.5」の 1〜5（`docs/store/review-note.txt`。契約 §7.3 の英語から 2 か所を直した、PROPOSALS §2.1）と、日本語の要約の 1.4.5 の文。(3) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の「手書きが別の端末と同期しない」の 4（書き直し）と 5（新しい項。前の 5 は 6 に）、版の FAQ の最後の段落の 1 文、既知の制限の「同期の間隔」の行の 1 文。アプリの字は 1 字も替えていません（契約 §7.1。`Localizable.xcstrings` と `tools/l10n` の訳に差は無い。足されたのは `tools/l10n/ja-baseline-ref-1.4.5.txt` の 1 行だけ）。宣伝文（13 の `promo.txt`）は afc66fc の字と 1 字も同じで（機械で照らした）、この節の対象ではありません（12/2 に公開中の 1.4.4 に入れた字。PROPOSALS §3）。

- **訳**: D2 の役 A（訳の X も兼ねた）が、新機能の文の 11 のフォルダ（en-US・zh-Hans・zh-Hant・ko・fr-FR・de-DE・it・pt-BR・pt-PT・es-MX・es-ES）の `whatsnew.txt`、審査メモ、字の選び [PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md)、`docs/store/README.md`、`locales.json` を書きました（枝 `r145-w-text` の aa0f10a。手元だけ）。SUPPORT 日英は役 W です（7108ee7）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。アプリの語は各言語の `settings.title`・`settings.sync.header`・`settings.sync.now`、予定・手書き・同期・端末は GLOSSARY §2 です。GLOSSARY には足していません（§10 は無い。☁・⚙ の言い方と iOS の 3 つの名前は PROPOSALS §1.2 の表）。
- **元を見ない逆翻訳（53 行）**: D2 の R が、日本語の元・契約・GLOSSARY・PROPOSALS・README・locales.json・記録・アプリの字を開かずに訳し戻しました（2026-12-03 14:54〜 JST）。10 の訳の 3 つの点の 30 行は [docs/i18n/back/store-1_4_5.md](back/store-1_4_5.md)、英語の 23 行（新機能の文 4・審査メモの 1.4.5 の段 9・SUPPORT.en の足した文と替わった文 10）は [docs/i18n/back/store-1_4_5-en.md](back/store-1_4_5-en.md) です。どちらのファイルも、元を開いた後には表と気づきを 1 字も替えていません。
- **元を見ない逆翻訳として弱い物**: R は、役への指示の文で問い 1 の中身（☁ で A すぐ同期・B 設定を開く）を、この枝の `git log` の件名で SUPPORT の中身の要点（開いている間は 30 秒〜1 分ごと・☁ ですぐ同期・1.4.4 以前でのすること・書いた側の新しい項・☁ と「今すぐ同期」は iOS に予定も頼む）を、D1 の件名でアプリの日本語の字「同期済み」を、先に知っていました（R が 2 つのファイルの頭に書いている）。だから、新機能の文の 2 つ目の点、SUPPORT.en の S.s4c〜S.s4e・S.s5a〜S.s5c・S.l.sync、審査メモの RN145.4a の「Synced」の（）と、3 つ目の点の 1 文目（＊。1.4.4 と同じ字）は、元を見ない逆翻訳として弱い物です。判定は、その行も訳の字そのものを日本語の元とアプリの字と照らしました。
- **判定**: この節は、逆翻訳を書き終えた同じ R が、commit の前に日本語の元を開いて行いました（この作業の場には別の Claude を立てる道具がありません。1.4.4 の 21 の判定 J のような別の役ではない）。見方は 2 つです。**意味**: 逆翻訳と訳の字を、日本語の元（`docs/store/source-ja/whatsnew.txt`、`docs/SUPPORT.md` の同じ文、審査メモの日本語の要約。審査メモの英語は契約 §7.3 の字と PROPOSALS §2.1 の直し）と照らす。意味のずれ・元と違う言い切り・抜けと足しを見る。**語と事実**: アプリの語を `Localizable.xcstrings` の各言語の字と機械で照らし、書き方を GLOSSARY §1（敬語・引用符・fr の U+00A0）と、pt-PT・es-ES の決まりと照らし、中身を契約（§0.1・§0.4・§0.6・§3.4〜§3.6・§7）と PROPOSALS §1.1・§2.1 のコードの照らしと比べる。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定（意味・語と事実） | 指摘 | 最後 |
| --- | --- | --- | --- | --- |
| 新機能の文の 3 つの点（10 の訳） | 30 | ○ 30 | 無し | ○ |
| 新機能の文（en-US。3 つの点と訳についての 1 行） | 4 | ○ 4 | 無し | ○ |
| 審査メモの 1.4.5 の段（1a〜5 の 9 文）と日本語の要約（RN145.ja） | 10 | ○ 10（RN145.ja は日本語の元なので語と事実だけ） | nit F3（5 と記録の段）・F4（cloud icon） | ○ |
| SUPPORT.en の 4 の 3 文・5 の 5 文 | 8 | ○ 8 | nit F1（S.s5d。日英とも）・F2（S.s4c） | ○ |
| SUPPORT.en の版の FAQ の 1 文（S.v.3）・既知の制限の 1 文（S.l.sync） | 2 | ○ 2 | 無し（B のときの抜けは F5） | ○ |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | —（`copyOf` でフォルダは無い） | — | ○ |
| ja・source-ja | — | —（元の字。契約 §7.2 から替えた 4 か所を契約とコードの照らしで見た） | — | ○ |
| 問い 1 で B のときの字（用意） | — | —（今は使わない） | nit F5（契約 §7.4 の B の字に「同期の間隔」の行が入っていない） | — |
| **計** | **54** | **○ 54・△ 0・× 0** | **x 0・should 0・nit 5** | **× 0** |

**× は 0、△ も 0 です。** 判定で替えた字はありません（この役は字を替えない。nit は下の表のとおり記録だけ）。

| ロケール | 判定 | 一言 |
| --- | --- | --- |
| zh-Hans | ○（3 行） | 元のとおり。「；」で 1 文の中の 2 つの事をつなぐのは PROPOSALS §1.2 の決め。设置・同步・立即同步はアプリの字 |
| zh-Hant | ○（3 行） | 元のとおり。「 」の引用符、點一下・行事曆中的行程 |
| ko | ○（3 行） | 元のとおり。2 つ目の点の括弧の 2 文は元と同じ形。‘ ’ の引用符 |
| fr-FR | ○（3 行） | 元のとおり。« » の内側に U+00A0（4 か所）。Réglages はアプリの `settings.title` |
| de-DE | ○（3 行） | 元のとおり。括弧の「und」は元の「・」（どちらのモードでも）と同じ意味 |
| it | ○（3 行） | 元のとおり。Lei（Suoi・Sua は大文字） |
| pt-BR | ○（3 行） | 元のとおり |
| pt-PT | ○（3 行） | 元のとおり。アプリの語は pt-BR の Ajustes、iOS の名前とほかの語はポルトガルの言い方（GLOSSARY §1 の決まり） |
| es-MX | ○（3 行） | 元のとおり |
| es-ES | ○（3 行） | es-MX と過去の形の 3 か所だけ違い、意味は同じ |
| en-US（新機能の文） | ○（4 行） | 元のとおり。Settings・“Sync”・“Sync Now” はアプリの字 |
| 審査メモ（英語） | ○（10 行） | 契約 §7.3 の字と PROPOSALS §2.1 の 2 つの直しのとおりで、コードの照らし（30 秒・60 秒の高い回線・熱い時・Mac・回線は失敗の後だけ）と合う |
| SUPPORT.en | ○（10 行） | 日本語と文ごとに同じ中身・同じ順 |

### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| F1 | nit | `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の「同期しない」の 5 の 4 文目（S.s5d） | 「アプリの切り替え画面で上へ払って終わらせたときは、次に開いたときに送ることがあります」／「it may send your handwriting the next time you open it」は、日英とも「次に開いたら送るかもしれない」とも読め、言いたい事（送り終える前なら、次に開くまで送られない）より弱い。すぐ前の 2 文目と版の FAQ の 1 文は「次にアプリを開くまで送られないことがあります」の形（R の en の気づき 4） | 契約 §0.6「送り終える前だと、その端末で次に開くまで届きません（線は消えません）」。字は契約 §7.4 の案のまま。訳は日本語の元のとおりで、訳のずれではない | **直さない**（この役は字を替えない）。替えるなら日英とも、たとえば「…終わらせたときは、送り終える前だと、次に開くまで送られないことがあります。」／「If you close the App by swiping it up in the App Switcher before it finishes sending, your handwriting may not be sent until you open it again.」（W が決める。契約の字から離れる所になる） |
| F2 | nit | `docs/SUPPORT.en.md` の 4 の 3 文目（S.s4c） | 「tap the cloud button to sync」で cloud button が先に出て、（☁）の印は次の文（S.s4d）で初めて付く。日本語は 2 か所とも ☁ | 意味は次の文で分かる | **直さない**（記録だけ）。替えるなら（☁）を S.s4c の 1 回目へ移す |
| F3 | nit | `docs/store/review-note.txt` の 16 行目（記録の段。1.4.5 では替えていない段）と 1.4.5 の 5 | 記録の段は「It holds only the app and OS versions, device model, tool changes, page types, stroke counts, touch types and elapsed times」と言い切る。1.4.5 から同じシートに同期の行（`leave bg=1 dirty=2`・`pull n=1 age=4.2s echo=1 via poll`・`state 14KB`・`events refresh` など。契約 §3.6）が足され、数とバイトの大きさは列挙に無い。5 の「the sync times in the log sheet stay on the device」は合っている（「log sheet」は 16 行目が説明しているので、R の en の気づき 2 は当たらない） | 契約 §3.6（書かない物: ページの id・名前・中身・日付・アカウント）。契約 §7.3「記録の段は `r15` も替えたので触れない」。上限まで 4 バイト | **直さない**（契約の決め）。中身を外へ出さず、手書き・日付・個人の情報も無いので、16 行目の括弧の言うことは今も合う。足すなら `r15` の 16 行目と一緒に、日本語の要約を短くして（リードが決める） |
| F4 | nit | 審査メモの 3・4（cloud icon）と、新機能の文・SUPPORT.en（cloud button） | 同じ ☁ を、審査メモは icon、利用者向けの文は button と言う | 審査メモは契約 §7.3 の字、利用者向けは PROPOSALS §1.2 の決め。どちらも ☁ と読める | **直さない**（記録だけ。審査メモは 4 バイトしか残らない） |
| F5 | nit | 契約 §7.4 の問い 1 で B のときの字 | B の字は「同期しない」の 4 の 2 か所だけを替えるが、既知の制限の「同期の間隔」の 1 文（「画面の上の ☁ や、アプリの 設定 › 同期 の「今すぐ同期」を押すと、…予定の取得を頼んで…」）も ☁ を言う。B では ☁ は設定を開くだけで予定を読み直さないので、この 1 文も替えないと元と動きが違う | 契約 §8.5 の B の行（`onSyncTap` を今のまま）・§3.5（予定の読み直しは `ManualSync.run` の道）。版の FAQ の 1 文と 5 は ☁ を言わない | **B のときの字に足した**（下の「問い 1 で B のときの字」）。今は A なので、ファイルは替えない |

### R の気づきの扱い（2 つのファイルの最後にある物）

- `store-1_4_5.md` の 1（「設定」の字が iOS の設定の App と同じ）→ **当たらない**。11 のフォルダの設定の字は、どれもアプリの `settings.title` の字そのもの（機械で照らした。fr Réglages・de Einstellungen・it Impostazioni・pt と es Ajustes・zh 设置／設定・ko 설정）。iOS の名前と同じなのは、アプリが iOS の言い方に合わせて訳してあるためで、括弧の「設定は ⚙ から開きます」でアプリの中の物と分かる。2（3 文目の後ろ半分の掛かり）→ 元も「開いている間も、…取りに行き（…）、回線が切れて…同期します」と 1 文で同じ形。○。3（「回数が減る」と SUPPORT・審査メモの「30 秒ごとにはしない」「除く」）→ 元が「回数を減らします」で、訳はそのとおり。PROPOSALS §1.1 (b) のとおり、2 つのモードで止まるのは 30 秒ごとの取得だけで、前面に戻った後の追いかけは続くので、新機能の文の「回数が減る」と SUPPORT・審査メモの「30 秒ごとにはしない」は同じ事の言い方の違い。○。4（2 つ目の点の 2 文目の条件と「読み直す」）→ 元も 2 文目に条件を書かず、「読み直します」。iCloud が無いと ☁ は設定を開く（1 文目の条件の中）ので、2 文目は 1 文目の条件の中で読める。「読み直す」は届くと約束しない字（PROPOSALS §1.1、契約 §3.5）。○。5（3 つ目の点の「閉じる」）→ 元も「書いてすぐ閉じると」。1.4.5 でも上へ払うと止まることは SUPPORT の 5 と契約 §0.2・§0.6 にあり、新機能の文は 1.4.5 で「ホーム画面に戻っても」とだけ言うので、言い過ぎではない。○。6（de の und・bzw.、ko の括弧の 2 文、es と pt の冠詞）→ どれも PROPOSALS §1.2 の決めと書き方のとおり。○。7（pt-PT の語）→ GLOSSARY §1 の決まり（アプリの語は pt-BR の Ajustes、それ以外はポルトガルの言い方）のとおり。○。
- `store-1_4_5-en.md` の 1 → 上の 3 と同じ（審査メモの「熱い時」は PROPOSALS §1.1 の照らしで、新機能の文と SUPPORT には書かない決め、0j-18）。○。2（log sheet）→ 16 行目が「a log sheet titled 「記録」」と説明している。○（関わる事は F3）。3（Synced・Syncing…）→ en の `sync.status.synced`「Synced」・`sync.status.syncing`「Syncing…」（U+2026）と同じ字（機械で照らした）。○。4 → F1。5（notices from iCloud）→ 元も「iCloud からの知らせ」で同じ言い方。契約 §0.6 も同じ字。○（替えない）。6（新機能の文の「Settings」）→ 上の 1 と同じ。○。7（新機能の文の「reload」）→ 上の 4 と同じ。○。8（外した「ページを開き直すと取り込まれます」）→ 契約 §7.4 が外すと決めた（同じページを 30 秒以内に取り直さないので効かないことがある、`SyncEngine.swift:205-209`）。日本語も同じに外している。○。

### 元の日本語（照らした字）

| 所 | 日本語の元 |
| --- | --- |
| W1 | ・手書きの同期を速くしました。書いてすぐホーム画面に戻っても、iOS・iPadOS が許す間、送り続けます。開いている間も、ほかの端末で書いた手書きをときどき取りに行き（低電力モード・低データモードの時は回数を減らします）、回線が切れて同期できなかった分は、つながるとすぐに同期します。 |
| W2 | ・iCloud で同期している時は、画面の上の ☁ を押すと、すぐに同期します（これまでは設定が開きました。設定は ⚙ から開きます）。☁ と、設定 › 同期 の「今すぐ同期」では、カレンダーの予定も読み直します。 |
| W3 | ・iPad と iPhone の両方をこの版にしてください。古い版の端末では、書いてすぐ閉じると、その端末で次にアプリを開くまで送られないことがあります（書いたものは消えません）。 |
| RN145.ja | 手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く・☁ で今すぐ同期）。（この後の「データ・購入・年齢区分は同じ。…サインイン不要。」は 1.4.4 と同じ字） |

SUPPORT.en の行の元は、`docs/SUPPORT.md` の同じ所の同じ順の文です（下の表の「元」の列に頭の字を書いた）。

### 全部の表（54 行）

逆翻訳の字と R の注は、10 の訳が [docs/i18n/back/store-1_4_5.md](back/store-1_4_5.md)、英語が [docs/i18n/back/store-1_4_5-en.md](back/store-1_4_5-en.md) にあります。＊ は R が出だしを先に知っていた行です。

| id | 元 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- |
| 1.4.5.W1.zh-Hans | W1 | ○ | ○ | 3 文とも元のとおり。「取りに行き」を「获取（取ってくる）」、「回数を減らします」を「减少获取的次数」。低电量模式・低数据模式・主屏幕は iOS の名前【未確認】（PROPOSALS §5） |
| 1.4.5.W1.zh-Hant | W1 | ○ | ○ | zh-Hans と同じ組み立て。低耗電模式・低數據模式・主畫面は iOS の名前【未確認】 |
| 1.4.5.W1.ko | W1 | ○ | ○ | 「開いている間も」を「열려 있는 동안에도」で元と同じ「も」。저전력 모드・저데이터 모드・홈 화면【未確認】 |
| 1.4.5.W1.fr-FR | W1 | ○ | ○ | 「ほかの端末で書いた手書き」を「ce que vous avez écrit à la main」（écriture manuscrite の重なりを避けた、PROPOSALS §1.2）。mode Économie d’énergie・mode Données faibles【未確認】 |
| 1.4.5.W1.de-DE | W1 | ○ | ○ | 「低電力モード・低データモード」の「・」を und（どちらのモードでも）にした。iOS bzw. iPadOS。Stromsparmodus・Datensparmodus【未確認】 |
| 1.4.5.W1.it | W1 | ○ | ○ | Lei の形（torna・ha scritto・Suoi）。Risparmio energetico・Dati ridotti【未確認】 |
| 1.4.5.W1.pt-BR | W1 | ○ | ○ | 「送り続けます」を「continua o envio」（目的語は 1 文目から手書き）。Modo Pouca Energia・Modo Dados Reduzidos【未確認】 |
| 1.4.5.W1.pt-PT | W1 | ○ | ○ | pt-BR と同じ意味。ecrã principal・aplicação・ligação と、小文字の modo de poupança de energia・modo de poucos dados（ポルトガルの iOS の言い方【未確認】） |
| 1.4.5.W1.es-MX | W1 | ○ | ○ | 「lo que haya escrito」（接続法）は「ほかの端末で書いた手書き（があれば）」で元と同じ。modo de bajo consumo・modo de datos reducidos【未確認】 |
| 1.4.5.W1.es-ES | W1 | ○ | ○ | es-MX と「no se ha podido」「se ha cortado」（現在完了）だけ違う |
| 1.4.5.W2.zh-Hans | W2 | ○ | ○ | 设置・同步・立即同步はアプリの字（“ ” の中）。「押す」は iOS の「轻点」。「予定も」を「还会…日程」 |
| 1.4.5.W2.zh-Hant | W2 | ○ | ○ | 設定・同步・立即同步はアプリの字（「 」の中）。「點一下」。行事曆中的行程 |
| 1.4.5.W2.ko | W2 | ○ | ○ | 括弧の中の 2 文は元と同じ形。설정・‘동기화’・‘지금 동기화’ はアプリの字。「予定も」を「일정도」 |
| 1.4.5.W2.fr-FR | W2 | ○ | ○ | Réglages・« Synchronisation »・« Synchroniser maintenant » はアプリの字（« » の内側に U+00A0）。évènements は GLOSSARY §1 の Apple のつづり |
| 1.4.5.W2.de-DE | W2 | ○ | ○ | Einstellungen・„Synchronisierung“・„Jetzt synchronisieren“ はアプリの字。Schaltfläche は 1.4.1 からの語 |
| 1.4.5.W2.it | W2 | ○ | ○ | Impostazioni・“Sincronizzazione”・“Sincronizza ora” はアプリの字。Suoi calendari |
| 1.4.5.W2.pt-BR | W2 | ○ | ○ | Ajustes・“Sincronização”・“Sincronizar agora” はアプリの字 |
| 1.4.5.W2.pt-PT | W2 | ○ | ○ | アプリの語は pt-BR の字（GLOSSARY §1）。secção・roda dentada・voltam a carregar はポルトガルの言い方 |
| 1.4.5.W2.es-MX | W2 | ○ | ○ | Ajustes・“Sincronización”・“Sincronizar ahora” はアプリの es の字（アプリの話なので es-MX も Configuración ではない、GLOSSARY §3） |
| 1.4.5.W2.es-ES | W2 | ○ | ○ | es-MX と 1 字も同じ |
| 1.4.5.W3.zh-Hans ＊ | W3 | ○ | ○ | 1 文目は 1.4.4 と同じ字。2 文目は元のとおり（「古い版の端末」を「装有旧版本的设备」） |
| 1.4.5.W3.zh-Hant ＊ | W3 | ○ | ○ | zh-Hans と同じ |
| 1.4.5.W3.ko ＊ | W3 | ○ | ○ | 元のとおり |
| 1.4.5.W3.fr-FR ＊ | W3 | ○ | ○ | 元のとおり |
| 1.4.5.W3.de-DE ＊ | W3 | ○ | ○ | 「erst gesendet, wenn」で「次に開くまで送られない」と同じ |
| 1.4.5.W3.it ＊ | W3 | ○ | ○ | 「inviata solo alla successiva apertura」で同じ |
| 1.4.5.W3.pt-BR ＊ | W3 | ○ | ○ | 「pode só ser enviada quando」で同じ |
| 1.4.5.W3.pt-PT ＊ | W3 | ○ | ○ | pt-BR と同じ意味 |
| 1.4.5.W3.es-MX ＊ | W3 | ○ | ○ | 元のとおり |
| 1.4.5.W3.es-ES ＊ | W3 | ○ | ○ | es-MX と lo ha escrito だけ違う |
| 1.4.5.W1.en-US | W1 | ○ | ○ | 「取りに行き」を「checks … for handwriting」（確かめて取る）。Home Screen・Low Power Mode・Low Data Mode |
| 1.4.5.W2.en-US | W2 | ○ | ○ | Settings・“Sync”・“Sync Now” はアプリの字。☁・⚙ は the cloud button・the gear button（PROPOSALS §1.2、SUPPORT.en と同じ） |
| 1.4.5.W3.en-US ＊ | W3 | ○ | ○ | 元のとおり |
| 1.4.5.AI.en-US | （1.4.4 と同じ字） | ○ | ○ | 1.4.4（b82a01e）と 1 字も同じ。18 の判定が今も有効 |
| RN145.1a | 契約 §7.3 の 1 | ○ | ○ | 契約の字のまま。離れる時の送り（`LeaveSender`、`.active` から離れる時） |
| RN145.1b | 同 | ○ | ○ | 契約の字のまま。`beginBackgroundTask` と期限で返す |
| RN145.1c | 同 | ○ | ○ | `project.yml` の `UIBackgroundModes` は替えていない（PROPOSALS §2.1） |
| RN145.2 | 契約 §7.3 の 2 と PROPOSALS §2.1 (a) | ○ | ○ | 60 秒は高い回線（携帯とテザリング）、熱い時も、回線の戻りは失敗の後だけ（`ForegroundPacer`。PROPOSALS §2.1）。「except」は 30 秒ごとの取得だけに掛かると読め、コードと合う |
| RN145.3a | 契約 §7.3 の 3 | ○ | ○ | 契約の字のまま。iCloud の有無は 4 で分けた（0j-45）。cloud icon は F4 |
| RN145.3b | 同 | ○ | ○ | 「ask iOS to refresh」は届くと約束しない字（契約 §3.5） |
| RN145.4a | 契約 §7.3 の 4 | ○ | ○ | “Synced”・“Syncing…” は en の `sync.status.synced`・`sync.status.syncing` と同じ字（機械で照らした） |
| RN145.4b | 同 | ○ | ○ | `.localOnly` で設定が開き、設定の脚注がわけを言う（`sync.footer.noAccount` など） |
| RN145.5 | 契約 §7.3 の 5 と PROPOSALS §2.1 (b) | ○ | ○ | 時間の記録は審査の版でも書くので「TestFlight builds」を「the log sheet」にした直しは事実と合う。log sheet は 16 行目が説明。F3 |
| RN145.ja | 日本語の要約（日本語の元そのもの） | — | ○ | 契約 §7.3 の字のまま。英語の 1〜3 の要約になっている。訳し戻す物ではない |
| S.s4c | 4 の 3 文目「1.4.5 からは、アプリを開いている間も、…30 秒〜1 分ごとに取りに行きます（…☁ を押すと同期します）。」 | ○ | ○ | 「30 秒〜1 分ごとには取りに行きません」は契約 §7.4 の第 3 版の字（言い過ぎを直した字）のとおり。F2 |
| S.s4d | 4 の 4 文目「すぐに取り込みたいときは、受け取る側の端末で…☁ を押してください（…でも同じです）。」 | ○ | ○ | the App's Settings > Sync・“Sync Now” はアプリの字 |
| S.s4e | 4 の 5 文目「1.4.4 までの版では、…「今すぐ同期」を押すか、ほかのアプリに切り替えてから戻ってください。」 | ○ | ○ | 元のとおり（en は the App's を足して iOS の設定と分けた） |
| S.s5a | 5 の 1 文目「書いた側の端末が 1.4.4 までの版のときは、…数秒おいてアプリを閉じてください。」 | ○ | ○ | 元のとおり |
| S.s5b | 5 の 2 文目「すぐに閉じると、…送られないことがあります（書いたものは消えません）。」 | ○ | ○ | 元のとおり |
| S.s5c | 5 の 3 文目「1.4.5 からは、書いてすぐホーム画面に戻っても、iOS・iPadOS が許す間、送り続けます。」 | ○ | ○ | 元のとおり（iOS and iPadOS） |
| S.s5d | 5 の 4 文目「アプリの切り替え画面で上へ払って終わらせたときは、次に開いたときに送ることがあります。」 | ○ | ○ | 元のとおり。日英とも弱い言い方（F1） |
| S.s5e | 5 の 5 文目「終わらせた端末には、次に開くまで iCloud からの知らせも届きません。」 | ○ | ○ | 元のとおり（契約 §0.6 と同じ字） |
| S.v.3 | 版の FAQ の最後の段落の 3 文目「1.4.4 までの端末で、書いてすぐアプリを閉じると、…（書いたものは消えません。1.4.5 からは、…送り続けます）。」 | ○ | ○ | 元のとおり。段の最後に行を足していない（契約 §7.4。`r15` とぶつからない） |
| S.l.sync | 「同期の間隔」の行の最後の文「1.4.5 から、手書きを iCloud で同期しているときは、画面の上の ☁ や、…「今すぐ同期」を押すと、…予定の取得を頼んでから読み直します（…すぐには届かないことがあります）。」 | ○ | ○ | 元のとおり。行の中に足した（契約 §7.4）。B のときは F5 |

### 問い 1 で B のときの字（用意。今は A で書いた）

答えが届くまでは A のままです（契約 §0.4。12/6 の最後の自動の確かめの前までに答えが無ければ既定 A）。B を選ばれたら、次の字に替え、替えた行は**元を見ない逆翻訳と判定をやり直します**（契約 §8.5。この R は元を読んだので、やり直しは別の R が要る）。

- **新機能の文の 2 つ目の点**: 契約 §7.2 の B の字「・設定 › 同期 の「今すぐ同期」で、カレンダーの予定も読み直します。」と、11 の訳の B の字は [PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) §4 にあります（役 A が書いた。A の 2 つ目の点の 2 文目から「☁ と」を外し、動詞を単数にした形で、アプリの語は A と同じ字）。1 つ目と 3 つ目の点は替わりません。
- **審査メモ**: 契約 §7.3 の B の形（3 と 4 を「3. Settings > Sync > Sync Now also asks iOS to refresh the calendars (EKEventStore.refreshSourcesIfNecessary).」の 1 項目にし、5 を 4 に。To check は無くす）。日本語の要約の 1.4.5 の文は「手書きの同期を速くしました（離れた時にすぐ送る・開いている間も取りに行く）。」（PROPOSALS §4。L-9 の数え方で 3,630 バイト）。
- **SUPPORT 日英の「同期しない」の 4**（契約 §7.4 の B の字。英語は契約の「英語も同じにする」に合わせてこの R が書いた案で、まだ誰も逆翻訳していない。W が決める）:
  - 括弧の「☁ を押すと同期します」→「「今すぐ同期」を押すと同期します」。en「tap the cloud button to sync」→「tap “Sync Now” in the App's Settings > Sync to sync」。
  - 「すぐに取り込みたいときは、受け取る側の端末で画面の上の ☁ を押してください（アプリの 設定 › 同期 の「今すぐ同期」でも同じです）。」→「すぐに取り込みたいときは、受け取る側の端末でアプリの 設定 › 同期 の「今すぐ同期」を押してください。」。en「To bring in the changes right away, tap the cloud button (☁) at the top of the screen on the receiving device (“Sync Now” in the App's Settings > Sync does the same).」→「To bring in the changes right away, tap “Sync Now” in the App's Settings > Sync on the receiving device.」。
- **SUPPORT 日英の「同期の間隔」の 1 文（F5。契約 §7.4 の B の字に無い所）**: 「画面の上の ☁ や、アプリの 設定 › 同期 の「今すぐ同期」を押すと」→「アプリの 設定 › 同期 の「今すぐ同期」を押すと」。en「tapping the cloud button (☁) at the top of the screen or “Sync Now” in the App's Settings > Sync asks」→「tapping “Sync Now” in the App's Settings > Sync asks」。
- 版の FAQ の 1 文と 5 は ☁ を言わないので、B でも替わりません。`README.md:77` は B なら今のまま（契約 §7.5、リード）。

### 元を見ない逆翻訳がまだの物

- 無し（この節の 53 行。RN145.ja は日本語の元なので訳し戻さない）。
- B のときの字（上）は、どれもまだです（B を選ばれたら、別の R が元を見ずに）。

### リードが決める物

- F1 の 5 の 4 文目を日英とも替えるか（替えるなら W。契約 §7.4 の字から離れる）。
- F3 の審査メモの記録の段（16 行目）を `r15` と一緒に直すか（今は契約の決めで触れない。上限まで 4 バイト）。
- **iOS の名前の確かめ**【未確認】: ホーム画面・低電力モード・低データモードの 10 の言語の字（PROPOSALS §1.2）は、この作業が通信しない決まりなので、Apple のサポート記事と照らしていません。R の知っている iOS の画面の名前とは、どれも食い違いません（とくに de の Datensparmodus、fr の mode Données faibles、pt-PT の modo de poupança de energia・modo de poucos dados、zh-Hant の低耗電模式・低數據模式）が、確かめではありません。確認ページの前に GLOSSARY §3 の形で照らし、足すなら GLOSSARY §10 に（PROPOSALS §5）。
- 問い 1 の答え（上の「B のときの字」）。
- Web の枝 `r145-legal` への SUPPORT 日英の写しと、最終更新の日（契約 §7.4、リードの段）。この段は逆翻訳の 2 つのファイルとこの節だけを足しました。

### 機械で照らしたこと

この節の R が、python で照らしました（スクラッチの使い捨てのスクリプト。リポジトリには入れていない）。

- 逆翻訳のファイルの「訳」の列: 53 行とも、枝のファイルの字と 1 字も同じ（fr-FR の U+00A0 も）。
- 新機能の文の 11 のフォルダ: どれも 3 つの点 → 空の行 → 訳についての 1 行。3 つ目の点の 1 文目と訳についての 1 行は 1.4.4（b82a01e）と同じ字。es-MX と es-ES の違いは 3 か所（pudo／ha podido・cortó／ha cortado・escribió／ha escrito）と、1.4.4 からの訳についての 1 行の 1 か所。
- アプリの語: 11 のフォルダとも、2 つ目の点に、その言語の `settings.title`・`settings.sync.header`・`settings.sync.now` の字があり、節の名前と「今すぐ同期」は GLOSSARY §1 の引用符の中（en・zh-Hans・es・it・pt “ ”、zh-Hant 「 」、ko ‘ ’、fr « »（内側に U+00A0、4 か所）、de „ “）。ほかの引用符は無い。
- 審査メモ: b82a01e と比べて替わったのは 3〜8 行目（1.4.5 の段）と 30 行目（日本語の要約）だけ。“Synced”・“Syncing…” は en のアプリの字と同じ。
- SUPPORT 日英: b82a01e と比べて替わったのは、それぞれ「同期しない」の 4・5（足した）・6（前の 5 と同じ字）、版の FAQ の最後の段落、「同期の間隔」の行だけ。4 と 5 は日英とも 5 文ずつで同じ順。版の FAQ と「同期の間隔」は日英とも 1 文ずつ足した。
- 宣伝文: 13 の `promo.txt` は afc66fc と同じ字。
- アプリの字: `Localizable.xcstrings` と `tools/l10n` の訳に b82a01e からの差は無い（足されたのは `tools/l10n/ja-baseline-ref-1.4.5.txt` の 1 行）。

### 字数とバイト

| 物 | 字数（L-9。最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 342（1.4.4 は 318） | 947（919） |
| `source-ja/whatsnew.txt` | 387（363） | 1,070（1,042） |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 1,061（886） | 1,076（893） |
| `zh-Hans/whatsnew.txt` | 362（288） | 961（809） |
| `zh-Hant/whatsnew.txt` | 363（293） | 964（824） |
| `ko/whatsnew.txt` | 489（420） | 1,148（989） |
| `fr-FR/whatsnew.txt`（fr-CA も） | 1,337（1,125） | 1,424（1,202） |
| `de-DE/whatsnew.txt` | 1,351（1,067） | 1,387（1,090） |
| `it/whatsnew.txt` | 1,293（1,021） | 1,333（1,056） |
| `pt-BR/whatsnew.txt` | 1,135（987） | 1,186（1,023） |
| `pt-PT/whatsnew.txt` | 1,164（996） | 1,221（1,027） |
| `es-MX/whatsnew.txt` | 1,215（1,006） | 1,252（1,035） |
| `es-ES/whatsnew.txt` | 1,228（1,009） | 1,263（1,037） |
| `review-note.txt`（上限 4,000 バイト） | 3,798 字（1.4.4 は 3,477） | 3,997（3,766。最後の改行を除くと 3,996。**4 バイト残る**） |

いちばん長い de-DE でも 2,649 字残ります。R が逆翻訳のファイルの頭に書いた字の数は、ファイルの最後の改行を含めた数です（L-9 の数え方より 1 多い）。

### lint

この節の 2 つの逆翻訳のファイルを足した枝 `r145-w-text` の木で、`/usr/bin/python3 -I tools/l10n/lint.py`（L-1〜L-14）は ok です（L-2 532 keys・L-6 4,617 translations は 1.4.4 と同じ。L-9 は「ok: 12 locales, the URLs on the English side」。L-12 の警告 58 は前からのアプリの字の幅の目安だけで、この節の文はアプリの文字列ではない）。通信はしていません（App Store Connect にも触れていない）。

### §24.1 直しの後の逆翻訳（R2）

W2 の直し（枝 `r145-w-text` の f5da5f7・3ee1fe2。9661e58 の上）で替わった英語と訳の 9 行を、新しく呼ばれた役 R2 が日本語の元を見ずに訳し戻しました（[docs/i18n/back/store-1_4_5-fix.md](back/store-1_4_5-fix.md)、4740a7e、2026-12-03 16:08 JST から）。その commit の後に、R2 が日本語の元（`docs/SUPPORT.md` の「同期しない」の 4・5、`docs/store/ja/whatsnew.txt` の 1 つ目の点）を開いて照らしました（16:11 JST から）。**母語の人の確認ではありません。**

- 【事実】R2 が逆翻訳の前に見た物は、逆翻訳のファイルの頭のとおりです。それに加えて、作業の初めに `git log --oneline -5` で W2 の 2 つの commit の件名（SUPPORT の 4 の熱い時、5 の App スイッチャーの文（F1）、審査メモの「a message such as」、5 つのロケールの低電力・低データモードの Apple の名前、など）を読みました。ファイルの頭に書き漏らしたので、ここに書きます（逆翻訳のファイルは、元を開いた後に 1 字も替えていない）。
- 【推定】だから R2 は、9 行とも「何を直したか」を先に知っていました。直した後の日本語の字そのものは、`locales.json` の差分の頭 400 字に出た 1 か所（ja の新機能の文の、低電力モード・低データモードの時の書き方）を除いて見ていません。元を見ない逆翻訳として弱いのは、S.s4c の「熱い時」、S.s5d、RN145.4a、5 つのモードの名前です。
- 見方は §24 と同じ 2 つ（意味、語と事実）です。モードの名前は、Apple のサポートの各国語のページ（低データモードは 102433、低電力モードは HT205234）の題と手順の字と照らしました（WebFetch で読んだ。iOS の画面そのものは見ていない）。

#### 結果

| 行 | 判定 ○/△/× | 注 |
| --- | --- | --- |
| S.s4c（`docs/SUPPORT.en.md`「同期しない」の 4 の 3 文目） | ○ | 元「…（低電力モード・低データモードのとき、本体が熱いときと Mac では、30 秒〜1 分ごとには取りに行きません。☁ を押すと同期します）」と同じ中身。熱い時が足され、日本語と同じ 4 つの時になった。nit G1: 英語の「when the device is hot and on a Mac」は、続けて読むと「熱く、かつ Mac の上」の 1 つの条件にも読める（R2 が逆翻訳で迷った所）。審査メモの 2（5 行目、§24 で ○）も同じ形。 |
| S.s5d（同じ 5 の 4 文目） | ○ | 元「アプリの切り替え画面で上へ払って終わらせたときは、送り終える前だと、次に開くまで送られないことがあります。」と同じ。§24 の F1 の案のとおりで、2 文目と同じ「次に開くまで送られない」の形になった。「open the App again」の端末は、前の文の「on that device」で分かる。 |
| RN145.4a（`docs/store/review-note.txt` 7 行目、4 の 1 文目） | ○ | 「a message such as」で、出る字が 2 つに限らないと分かる。“Synced”・“Syncing…” は §24 で en のアプリの字と機械で照らした字のまま。審査メモは英語が元で、日本語の要約の「☁ で今すぐ同期」と合う。 |
| RN145.ja（同じ 30 行目、日本語の要約） | ○（語と事実だけ） | 「離れた時」→「離れる時」、「取りに行く」→「取る」。英語の 1〜3・5 と合う。「取る」は何を取るかを書かないが、要約の短さのためで意味は通る。ファイルは 3,996 バイト（最後の改行を除くと 3,995。上限 4,000 まで 5 バイト）。 |
| W1 es-MX（3 文目） | ○ | 元「（低電力モード・低データモードの時は回数を減らします）」のとおり。Apple の es-MX の名前は「modo Ahorrar batería」（題の字）と「Ahorrar datos」（題では modo を付けない）。訳の「el modo Ahorrar datos」は名前の前に modo を足した形で、名前と意味は同じ。 |
| W1 fr-FR（3 文目） | ○ | 元のとおり。Apple の fr-FR は「mode Économie d’énergie」「mode Faibles données」で、訳と同じ。 |
| W1 it（3 文目） | ○ | 元のとおり。Apple の it は「modalità "Risparmio energetico"」と「Consumo limitato di dati」（題では「l’opzione Consumo limitato di dati」）。訳の「in modalità Consumo limitato di dati」は、名前は同じで、前の語が modalità。 |
| W1 pt-BR（3 文目） | ○ | 元のとおり。Apple の pt-BR は「Modo Pouca Energia」「Modo de Economia de Dados」で、訳と同じ。 |
| W1 pt-PT（3 文目） | ○ | 元のとおり。Apple の pt-PT は「Modo de baixo consumo」「Modo de dados reduzidos」で、訳と同じ。 |
| ja・source-ja の 2 つ目の点（`docs/store/ja/whatsnew.txt`・`docs/store/source-ja/whatsnew.txt` の 2 行目。0j-57） | ○（逆翻訳なし。0j-61） | 「☁（雲のボタン）」「⚙（歯車のボタン）」は、日本語だけに語を足した替え。11 の訳は前から語で言っている（cloud button・gear button と、各言語の雲のボタン・歯車のボタンの語）ので、新しい逆翻訳はしない。訳は今も元と合う（11 のフォルダの 2 つ目の点はどれも語で言い、☁・⚙ の記号があるのは ja・source-ja だけ）。この行は R2 の判定ではなく、リードの決め（0j-61）を役 W3 が書いた（2026-12-03 16 時台 JST）。 |
| **計** | **○ 10・△ 0・× 0**（R2 が逆翻訳した 9 行と、0j-61 の 1 行） | **nit 1（G1。0j-60 で直した）** |

**× は 0、△ も 0 です。** 5 つの新機能の文は、どれも元と同じく「その時は回数が減る（止まるとは言わない）」の意味で、熱い時と Mac を書かないのも元と同じです。R2 は店の文と SUPPORT の字を替えていません。

#### 指摘と扱い

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| G1 | nit | `docs/SUPPORT.en.md` の S.s4c と、`docs/store/review-note.txt` の 2（5 行目） | 「…, when the device is hot and on a Mac」の最後の 2 つが 1 つの条件にも読める。日本語の元（「本体が熱いときと Mac では」）は 2 つの時と読める | **直さない**（この役は字を替えない。記録だけ）。替えるなら並べ替えで、SUPPORT.en は「(on a Mac, in Low Power Mode, in Low Data Mode or when the device is hot, it does not check every 30 seconds to 1 minute; tap the cloud button to sync)」、審査メモは「except on a Mac, in Low Power or Low Data Mode or when the device is hot,」（審査メモは残り 5 バイトなので、替えたらバイトを数え直す。W かリードが決める） |

#### ほかに見たこと

- 【事実】替えていないロケールのかっこの名前: es-ES の「modo de bajo consumo」「modo de datos reducidos」は、Apple の es-ES のページの字と同じ（WebFetch）。en-US・de-DE・ko・zh-Hans・zh-Hant は Apple のページと照らしていない（【推定】どれも Apple の名前の形: Low Power Mode・Low Data Mode、Stromsparmodus・Datensparmodus、저전력 모드・저데이터 모드、低电量模式・低数据模式、低耗電模式・低數據模式）。
- 【事実】機械で照らしたこと: 逆翻訳のファイルの「訳」の列の 9 行は、どれも枝のファイルの字にそのまま含まれる（python、スクラッチの使い捨て。リポジトリには入れていない）。替わったファイルのバイトは、es-MX 1,248・fr-FR 1,424・it 1,345・pt-BR 1,191・pt-PT 1,217・`review-note.txt` 3,996（`wc -c`）。
- 【事実】lint: この節を足した木で `/usr/bin/python3 -I tools/l10n/lint.py`（L-1〜L-14）は ok（L-9「ok: 12 locales, the URLs on the English side」、L-12 の警告 58 は §24 と同じアプリの字の幅の目安だけ）。App Store Connect には触れていません。

### §24.2 G1 の並べ替えの後の逆翻訳（R3）

W3 の直し 39df7bb（0j-60。G1 の並べ替え）で替わった英語の 2 行を、新しく呼ばれた役 R3 が日本語の元を見ずに訳し戻しました（[docs/i18n/back/store-1_4_5-fix2.md](back/store-1_4_5-fix2.md)、9574bbc、2026-12-03 16:30 JST）。その commit の後に、R3 が日本語の元（`docs/SUPPORT.md` の「同期しない」の 4 のかっこ）と、契約 §7.3（あわせて §3.2・§3.3）、`Sources/TegakiCalendar/Sync/ForegroundPacer.swift` の門（:170-235）を開いて照らしました（16:31 JST から）。**母語の人の確認ではありません。**

- 【事実】R3 が逆翻訳の前に見た物は、逆翻訳のファイルの頭のとおりです。依頼の文に旧と新の英語と「G1 の並べ替え」の名前があったので、R3 は「何を直したか」を先に知っていました。日本語の字は見ていません。直近 3 つの commit の件名は、逆翻訳の commit の後に読みました。
- 【推定】だから、この逆翻訳で確かめられるのは「新しい英語が字どおりにどう読めるか」です。「旧の読み違いが消えたか」は、直しの狙いを知ったうえで見ています。

#### 結果

| 行 | 判定 ○/△/× | 注 |
| --- | --- | --- |
| S.s4c（`docs/SUPPORT.en.md` 77 行目、「同期しない」の 4 の 3 文目のかっこ） | ○ | 逆翻訳「（Mac では、低電力モードでは、低データモードでは、または端末が熱いときは、30 秒から 1 分ごとには確かめません。同期するにはクラウドのボタンをタップしてください）」。元「（低電力モード・低データモードのとき、本体が熱いときと Mac では、30 秒〜1 分ごとには取りに行きません。☁ を押すと同期します）」と同じ 4 つの時で、どれか 1 つで止まる意味。「には」（ほかのきっかけでは取りに行く）も残る。並びは元と違う（英語は Mac が先、元は最後）が、意味は替わらない（0j-60 の並べ替え。日本語は「…ときと Mac では」で 2 つの時と読めるので替えない、§24.1 の G1）。コードの門 5（低電力・低データ・`thermalState` が `.serious` 以上）と門 8（`isiOSAppOnMac`）と同じ（`ForegroundPacer.swift:192`・:202-205）。旧の「hot and on a Mac」の 1 つの条件の読みは、新では出なかった。 |
| RN145.2（`docs/store/review-note.txt` 5 行目、2） | ○ | 逆翻訳「開いている間は、iCloud の変更を 30 秒ごと（モバイル通信かホットスポットでは 60 秒ごと）に確かめます。ただし、Mac では、低電力モードか低データモードでは、または端末が熱いときは除きます。そして、アクティブになってから数秒後と、同期に失敗したあとでネットワークが戻ったときに同期します。」契約 §7.3 の 2 の意味（開いている間の定期の取得、その例外、前面の後と回線の戻りの同期）と合う。§7.3 の第 3 版の字には「熱い」と「hotspot」が無いが、§3.2 の門 5 と間隔（`NWPath.isExpensive` で 60 秒）には有り、今の字の方がコードに近い。コード: 30／60 秒（`Timing.wifi`・`cellular` :38-39。`isExpensive` は携帯回線とインターネット共有、`NetworkWatch.swift:7`）。例外の 3 つは定期の取得の門だけ（`periodicGatesOpen` :191-207）。前面の後の 5 秒・15 秒（`Timing.followUps` :42、`followUpGatesOpen` :210-）と回線の戻り（`.offline` のときだけ、`networkGatesOpen` :227-）には、Mac と電力の門が無い。R3 は元を見る前に「except は 30 秒ごとの確認だけにかかり、後ろの同期は Mac でも行う」と読んだ（逆翻訳のファイルの気づき 4）。コードと同じ読み。 |
| **計** | **○ 2・△ 0・× 0** | **nit 0。新しい指摘なし** |

#### ほかに見たこと

- 【推定】S.s4c の頭の「on a Mac,」は、「Mac では、（そのうえ）低電力モードなどのときは」と、Mac だけの前置きにも読めなくはない（逆翻訳のファイルの気づき 3）。ただ「in …」が 2 つ並んで最後が「or」なので列と読むのが自然で、R3 も迷わなかった。nit にしない。
- 【推定】RN145.2 の「a few seconds after it becomes active」は、コードでは 5 秒後と 15 秒後（`Timing.followUps`）。15 秒は「数秒」より長いが、契約 §7.3 の字のままで、今回の直しで替わった所でもない。指摘にしない。
- 【事実】範囲の外の 1 つ: S.s4c の「it also checks for handwriting …」の「also」を、R3 は「手書きも」と訳した。元の「も」は「アプリを開いている間も」にかかる。今回替わった所ではない（旧の字にもある）。意味はほぼ同じ（開いた時・戻った時に加えて、開いている間も取りに行く）なので、指摘にしない。
- 【事実】機械で照らしたこと: 2 行の新しい英語は、枝のファイルの字にそのまま 1 回ずつ含まれる（`/usr/bin/grep -c -F`）。39df7bb で `docs/SUPPORT.en.md` と `docs/store/review-note.txt` は 1 行ずつ替わり、審査メモの日本語の要約・`docs/SUPPORT.md`・`docs/store/ja` は替わっていない。`review-note.txt` は 3,995 バイト（`wc -c`）で、`/usr/bin/python3 -I tools/l10n/lint.py --only L-9` は ok（12 locales）。
- 【事実】見ていない物: 39df7bb で同じ形に並べ替えた PROPOSALS §4.1 の B の英語は、この 2 行に入っていないので逆翻訳していない。R3 は店の文と SUPPORT の字を替えていない。App Store Connect には触れていない。

### §24.3 日本語の名前の直し（判定の後。2026-12-04 00:57 JST）

判定（§24・§24.1・§24.2）の後に、日本語の元の 1 語を替えました（リード。確認ページの見直しから）。**訳と逆翻訳と判定は、やり直しません。**

- 替えた語: 「低データモード」→「省データモード」（Apple の日本語の画面の名前。https://support.apple.com/ja-jp/102433 の題は「iPhoneやiPadで省データモードを使う」で、「低データモード」の字は無い。リードが 2026-12-04 00:47 JST に読んだ）。所は、新機能の文の 1 つ目の点の括弧（`docs/store/ja/whatsnew.txt`・`docs/store/source-ja/whatsnew.txt`。[PROPOSALS_1_4_5.md](../store/PROPOSALS_1_4_5.md) §1.1 の (f)）と、`docs/SUPPORT.md` の「同期しない」の 4 の括弧。低電力モードは Apple の字と同じ（https://support.apple.com/ja-jp/101604）なので替えていません。名前は [GLOSSARY.md](GLOSSARY.md) §10。
- 11 の訳と SUPPORT.en は、すでに各言語の Apple の名前を使っています（PROPOSALS §1.2 の役 N の確かめ。en は Low Data Mode）。1 回目の元を見ない逆翻訳の R も、Low Data Mode などを「省データモード」と訳し戻していました（[back/store-1_4_5.md](back/store-1_4_5.md) の「用語の読み方」、[back/store-1_4_5-en.md](back/store-1_4_5-en.md) の頭）。だから、訳は 1 字も替えず、どの行の判定も替わりません（§24 の ○ 54・△ 0・× 0、§24.1・§24.2 のまま）。
- §24・§24.1・§24.2 の「低データモード」（「元の日本語（照らした字）」の W1、判定の注、R2・R3 の逆翻訳の字。R2・R3 の逆翻訳（[back/store-1_4_5-fix.md](back/store-1_4_5-fix.md)・[back/store-1_4_5-fix2.md](back/store-1_4_5-fix2.md)）は「低データモード」と書いています）は、その時の字の記録なので替えていません。確認ページは、逆翻訳を書かれたままの字で見せます。

## 26. 1.5.1 の店と SUPPORT の文（新機能の文・審査メモの 1.5.1 の段・SUPPORT 日英、2026-12-09）

> **L51（2026-12-10、契約の第 4 版・0k-43）**: 規約の改定のお知らせを 1.5.1 から外した（Google と直につなぐ件は番号なしで保留）。この節のうち、規約の改定に当たる物は**出さない**: S1（「指摘と扱い」の表。判定の後に「（日本時間）」を足した 4 つ目の点）と「判定の後に替えた字」の S1 の行、4 つ目の点（W4）の 10 の訳と en-US の行（「4 つ目の点（W4）」の表と 1.5.1.W4.en-US）、審査メモの RN151.3a（3 つ目の点）、SUPPORT のお知らせの S151.n1〜S151.n9 と N6（`docs/SUPPORT.en.md` のお知らせ）。新機能の文は 4 つの点（前の 5 つ目の K-8 の点が 4 つ目）、審査メモは 2 つの点になった。ほかの行（新機能の文の 1〜3 と K-8 の点、審査メモの 1・2 と記録の段、SUPPORT の O5・「同期の間隔」・新しい問い・K-8 の文）はそのまま出す。下の表と判定は 2026-12-09 に書いた時のまま残す（行の番号も替えない）。

元は契約の第 3 版 §7.2〜§7.4（[R1_5_1_CONTRACT.md](../R1_5_1_CONTRACT.md)）です。替わった文は 3 つの所にあります。(1) 新機能の文の 5 つの点（`docs/store/ja/whatsnew.txt`・`source-ja/whatsnew.txt`・`en-US/whatsnew.txt` は契約 §7.2 の `>` の行を機械で写した字で、en-US も今回は訳ではなく契約の字。ほかの 10 のフォルダは source-ja から新しく訳した。訳についての 1 行は 1.5 と 1 字も同じなので、前の判定がそのまま使える）。(2) 審査メモの「What is new in 1.5.1」の 1〜3（`docs/store/review-note.txt` の 3〜6 行目）、14 行目（記録の段）の 1 か所、28 行目の日本語の要約。(3) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の「予定が出ない」の 5 の 1 文、新しい問い「ほかの端末や Google カレンダーで変えた予定が、なかなか出ない」、版の FAQ の 1 文、既知の制限の前の段落（O5）、「同期の間隔」の行の 2 文、en のお知らせ（ja のお知らせは本人が 1 字ずつ承認した字で、替えていない）。アプリの文（契約 §7.1）の判定は 25 で、この節とは別です（この節を書いた時、25 はまだ無い）。Web のサポートページは公開の前に道具が `docs/SUPPORT*.md` から作るので、この節の対象ではありません。**どの文も下書き**で、TestFlight 1.5.1 の確認ページで本人に見せます（契約 §7 の頭）。

- **訳**: D2 の役 X が、新機能の文の 13 のファイル・`locales.json`・`README.md`・字の選び [PROPOSALS_1_5_1.md](../store/PROPOSALS_1_5_1.md) を書きました（枝 `r151-w-d2` の 06fa139。手元だけ）。審査メモと SUPPORT 日英は役 W です（3afdad2）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。アプリの語は各言語の `Localizable.xcstrings` の字（es-MX・es-ES はアプリの es、pt-PT はアプリの pt-BR）、ほかの語は GLOSSARY §11 です。
- **逆翻訳（86 行）。元を見ない逆翻訳ではありません**: D2 の R が 2026-12-09 20:36〜 JST に訳し戻しました。R への指示の文に X と W の報告（字の選び 15 項と SUPPORT の要点）がそのまま入っていて、R は訳し戻す前に、契約 §7.2 の ja の字・`source-ja/whatsnew.txt`・PROPOSALS_1_5_1.md・GLOSSARY §1 と §11 も読んでいます。だから、どの行も「元を知ったうえでの逆翻訳」です（24 の「＊」の印は、この節では全部の行に付く）。R の 2 つのファイル（10 の訳と、英語の分）はスクラッチに置いた物で、リポジトリには入れず、下の「全部の表」に写しました。
- **判定**: 逆翻訳を書いた同じ R が行いました（この作業の場には別の Claude を立てる道具がありません）。見方は 2 つです。**意味**: 逆翻訳を日本語の元と点ごと・文ごとに照らし、足し・抜け・弱め・約束（Google 対応や後の版を言うこと）を見る。**語と事実**: アプリの語を `Localizable.xcstrings` の各言語の字と機械で照らし（`settings.title`・`settings.sync.header`・`settings.sync.now`・`settings.info.header`・`settings.info.termsNotice`・`settings.info.terms`・`settings.info.privacy`・`event.title.edit`）、引用符を GLOSSARY §1、日付を Foundation の DateFormatter `.long` の字（swift で出した）、丁寧さを 1.5 の各フォルダの字（1352e95）と照らす。ほかに、2 つの見直し（4 つ目の点の日付とコード、審査メモの記録の段とコード）からも指摘があり、扱いを下の S1・S2 にまとめました。
- **判定の後の直し**: D2 の直しの役が、S1 と S2 を直しました（2026-12-09 20:5x JST、この節と同じ commit）。直しで足した字の逆翻訳は、直しの役が R の逆翻訳の同じ所に足した物で、R の逆翻訳ではありません（全部の表の † の行）。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | 判定（意味・語と事実） | 指摘 | 最後 |
| --- | --- | --- | --- | --- |
| 新機能の文の 5 つの点（10 の訳） | 50 | ○ 50 | should S1（4 つ目の点。元の字の事）・nit N1 | ○（S1 は直した） |
| 新機能の文（en-US の 5 つの点） | 5 | 意味 ○ 5、語と事実 ○ 4・△ 1（N3） | should S1・nit N2・N3・N4 | ○（S1 は直した） |
| 審査メモの 1.5.1 の段（1a〜3c）と 14 行目 | 7 | ○ 7 | should S2（14 行目）・nit N8 | ○（S2 は直した） |
| 審査メモの日本語の要約（RN151.ja） | 1 | —（日本語の元なので語と事実だけ。○） | 無し | ○ |
| SUPPORT.en の足した文 | 23 | 意味 ○ 23、語と事実 ○ 22・△ 1（N5） | nit N5・N6・N7・N9 | ○ |
| 写し（en-GB・en-AU・en-CA＝en-US、fr-CA＝fr-FR） | — | —（`copyOf` でフォルダは無い） | — | ○ |
| ja・source-ja | — | —（元の字。契約 §7.2 の字に S1 の「（日本時間）」だけを足した） | S1 | ○ |
| **計** | **86** | **意味 ○ 85・— 1・△ 0・× 0、語と事実 ○ 84・△ 2・× 0** | **must 0・should 2・nit 9** | **× 0** |

**× は 0 です。** △ の 2 つ（N3・N5）はどちらも書き方の事で、意味は同じです。should の 2 つは訳のずれではなく、元の字（契約の字）がコードと合っていなかった所で、判定の後に直しました。

| ロケール | 行 | 意味 | 語と事実 | 一言 |
| --- | ---: | --- | --- | --- |
| de-DE | 5 | ○ 5 | ○ 5 | eher（N1）。Sie |
| fr-FR | 5 | ○ 5 | ○ 5 | vous。« » の内側の U+00A0 は 6 個 |
| it | 5 | ○ 5 | ○ 5 | Lei（Suoi は大文字） |
| es-MX | 5 | ○ 5 | ○ 5 | usted |
| es-ES | 5 | ○ 5 | ○ 5 | es-MX と 3 つ目の点の過去の形だけ違う |
| pt-BR | 5 | ○ 5 | ○ 5 | você |
| pt-PT | 5 | ○ 5 | ○ 5 | アプリの語は pt-BR、ほかはポルトガルの語 |
| ko | 5 | ○ 5 | ○ 5 | 해요체 |
| zh-Hans | 5 | ○ 5 | ○ 5 | 1 つ目の点の並べ替えは中身が同じ |
| zh-Hant | 5 | ○ 5 | ○ 5 | zh-Hans と同じ |
| en-US（新機能の文） | 5 | ○ 5 | ○ 4・△ 1 | 契約の字。W2 の Sync Now に引用符が無い（N3） |
| 審査メモ（英語） | 7 | ○ 7 | ○ 7 | 契約 §7.3 の字と、判定の後の S2 |
| SUPPORT.en | 23 | ○ 23 | ○ 22・△ 1 | 日本語と文ごとに同じ中身・同じ順。O5 の「The App」（N5） |

- 約束になる字（Google の名前・対応・後の版・「必ず出る」「すぐ出る」）は、どの訳にも、利用者向けの英語にも無い（審査メモの「planned for a later version」は審査の人への説明で、日本語の要約と同じ。契約 §7.3 の字）。弱めも無い（「頼む」「iOS・iPadOS が決める」の 2 つは 10 の訳ともそのまま残っている）。
- 足したのは、10 の訳の 3 つ目の点の画面の名前（アプリの題名どおり）と、es・it・pt の 2 つ目の点の主語の組み替えで、どちらも意味は同じ。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 確かめたこと | 扱い |
| --- | --- | --- | --- | --- | --- |
| S1 | should | 16 ロケールの新機能の文の 4 つ目の点（ja・source-ja・en-US と 10 の訳） | 「2027年2月15日に改定します」／「will change on February 15, 2027」に「（日本時間）」が無い。アプリの紙の上の行（`notice.terms.banner`）とシート、SUPPORT 日英のお知らせ、規約の全文は、どれも日本時間と書く。訳は ja のとおりで、訳のずれではない（R の S1 と、en の見直しの指摘。X も PROPOSALS_1_5_1 §3 の (g) に挙げていた） | コード: `TermsNotice.effective` は 2027-02-15 0:00 Asia/Tokyo（`TermsNotice.swift:20-25`。2027-02-14 15:00 UTC）で、設定 › 情報 の行もその時に消える（`rowIsDue`、:62-65）。米州・欧州など日本より西の国では現地の 2 月 14 日に始まるので、時間帯の無い日付は 1 日ずれて読める（契約 §3.11）。4,000 字まで余裕がある | **直した**。ja・source-ja「2027年2月15日（日本時間）に改定します」、en-US「will change on February 15, 2027 (Japan time).」、10 の訳は日付のすぐ後に GLOSSARY §11 の 4 行目の語（アプリの `notice.terms.banner` の各言語の形。§11 に列の無い pt-PT は hora do Japão、ko はアプリと同じく括弧の前に空白なし）。下の「判定の後に替えた字」。**契約 §7.2 の ja と en の字も同じにする要がある（リード）** |
| S2 | should | 審査メモの 14 行目（記録の段） | 「It holds only … elapsed, sync and event-fetch times and counts」の「only」の一覧に、1.5.1 の記録が書くカレンダーの種類が無い。審査の人へのプライバシーの説明なので、一覧が言い切る物が足りない（見直しの指摘） | コード: `EventSourceCensus.lines`（`EventSourceCensus.swift:85-103`）が `src icloud=I caldav-other=C exchange=E local=L subscribed=S birthdays=B`・`src#i caldav sub=a unsub=b at=yes\|no icloud=yes\|no` を、`EventFetchLog.writeLine`（`EventFetchLog.swift:427-429`）が `event write <op> kind=icloud\|…` を書く（ほかの新しい行 `phase …`・`bg budget=…`・`tap …`・`now …` と InkTrace の `EC`・`ECs`・`ECx`・`ET*` の印は、同期と予定の取得の出来事と時間）。名前・アドレス・id・日付は書かない（`EventSourceCensus.swift:8-10`、`EventFetchLog.swift:12-13`）ので、括弧の「no handwriting content, dates or personal information」は今も合う | **直した**。「elapsed, sync and event-fetch times, calendar kinds and counts」（+16 バイト）。L-9 は 3,983 → **3,999 バイト**（4,000 まで 1 バイト）。**契約 §7.3 の字と数（3,983）、asc151 の `whatsnew151.NOTE_EDITS`、confirm151 の写しも同じ字にする要がある（リード）**。道具のままの `consistency` は、この段を問題 1 つにする（下の「機械で照らしたこと」） |
| N1 | nit | de-DE の W1・W5「erscheinen jetzt eher」 | ふつう「前より早く出る」と読まれ、元の「出やすく」とは言い方が違う。どちらの読みも正しく、「すぐ」「必ず」とは言っていないので意味の違いではない | — | **替えない**（R の見立て）。元に寄せるなら「werden jetzt leichter angezeigt」の形もあるが、ドイツ語として硬い |
| N2 | nit | en-US の W1 の括弧 | 「when to fetch」（いつ取ってくるか）で、元の「いつ届くか」と違う。10 の訳は ja に従った。どちらも正しい（契約の ja と en の差） | 契約 §7.2 の en の字 | **リードが決める**。そろえるなら en を「(iOS and iPadOS decide whether to fetch and when events arrive)」に |
| N3 | nit（△） | en-US の W2「Sync Now (Settings › Sync)」 | ボタンの名前を引用符で囲んでいない。同じファイルの W4 は “Changes to the Terms” と囲み、GLOSSARY §1（en は “ ”）・1.4.5 の en-US（“Sync Now”）・10 の訳はどれも囲む。字はアプリと同じ。en-GB・en-AU・en-CA にも写る | 契約 §7.2 の en の字 | **リードが決める**。「“Sync Now” (Settings › Sync)」に（契約の字から離れる。2 字増える） |
| N4 | nit | en-US の W5 | 元は条件の文（「両方をこの版にすると、…出やすくなります」）、en は勧めの文（「Update both … so …」）。中身は同じで、約束は増えていない（10 の訳は ja の条件の形） | 契約 §7.2 の en の字 | **替えない**（R の見立て） |
| N5 | nit（△） | `docs/SUPPORT.en.md` の既知の制限の前の段落（O5） | 契約 §7.4 は「設定の一文と同じ字」だが、アプリの en の `sync.footer.events` は「The app asks」、ここは「The App asks」（ファイルの決めた呼び方に W が替えた）。ja はアプリと 1 字も同じ | `web151_support` は頭の字だけを照らすので通る | **リードが決める**。アプリと同じ字にするなら「The app asks」に戻す（ファイルのほかの所は the App のまま） |
| N6 | nit | `docs/SUPPORT.en.md` のお知らせの「What changes」 | 「the feature that connects the App directly to Google Calendar」は、アプリの en のシートの「an optional feature that …」より、機能があると言い切る形に少し寄る。すぐ後の「(optional; only in a version of the App that offers it)」があるので、後の版の約束にはなっていない | — | **リードが決める**。替えるなら「when you use an optional feature that connects the App directly to Google Calendar (only in a version of the App that offers it)」（アプリの en の字の形） |
| N7 | nit | `docs/SUPPORT.en.md` の版の FAQ の 1 文 | 「on the devices you have updated」に「その版に」が無い（元「その版にした端末」）。文の頭に version 1.5.1 があるので読める | 契約 §7.4 の en の字 | **リードが決める**。替えるなら「on the devices you have updated to it」 |
| N8 | nit | 審査メモの 1（RN151.1a） | 60 秒ごとを止める条件が「Low Power Mode or on a Mac」だけで、契約 §3.3・PROPOSALS_1_5_1 §1.1 の「熱い時」が無い。審査の人への説明で、利用者向けの文ではない | 契約 §7.3 の字 | **替えない**。足すなら「not in Low Power Mode, when hot or on a Mac」で +10 バイトだが、S2 の後は 1 バイトしか残らないので、ほかを削る要がある（リード） |
| N9 | nit（訳ではない） | `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい問いの 2 | iOS・iPadOS 17 の道（設定 > カレンダー > アカウント > データの取得方法）は W の【未確認】。日英とも同じ字で、訳のずれではない | — | **リードが決める**。本人の確認ページで【未確認】と見せるか、確かめてから |

### 判定の後に替えた字（S1・S2）

直しの役が 2026-12-09 20:5x JST に替えました。どれも字を足しただけで、ほかの字は 1 字も替えていません（`git diff` で照らした）。

| ファイル | 前（R が見た字） | 後 |
| --- | --- | --- |
| `ja/whatsnew.txt`・`source-ja/whatsnew.txt` の 4 行目 | 2027年2月15日に改定します | 2027年2月15日（日本時間）に改定します |
| `en-US/whatsnew.txt` の 4 行目（en-GB・en-AU・en-CA も） | will change on February 15, 2027. See | will change on February 15, 2027 (Japan time). See |
| `de-DE` | Am 15. Februar 2027 ändern sich | Am 15. Februar 2027 (japanische Zeit) ändern sich |
| `fr-FR`（fr-CA も） | changent le 15 février 2027. L’annonce | changent le 15 février 2027 (heure du Japon). L’annonce |
| `it` | cambiano il 15 febbraio 2027. L’avviso | cambiano il 15 febbraio 2027 (ora del Giappone). L’avviso |
| `es-MX`・`es-ES` | cambian el 15 de febrero de 2027. Encontrará | cambian el 15 de febrero de 2027 (hora de Japón). Encontrará |
| `pt-BR` | mudam em 15 de fevereiro de 2027. O aviso | mudam em 15 de fevereiro de 2027 (horário do Japão). O aviso |
| `pt-PT` | mudam a 15 de fevereiro de 2027. O aviso | mudam a 15 de fevereiro de 2027 (hora do Japão). O aviso |
| `ko` | 2027년 2월 15일에 개정돼요 | 2027년 2월 15일(일본 시간)에 개정돼요 |
| `zh-Hans` | 将于 2027年2月15日修订 | 将于 2027年2月15日（日本时间）修订 |
| `zh-Hant` | 將於 2027年2月15日修訂 | 將於 2027年2月15日（日本時間）修訂 |
| `review-note.txt` の 14 行目 | elapsed, sync and event-fetch times and counts | elapsed, sync and event-fetch times, calendar kinds and counts |

- 足した字の逆翻訳: 10 の訳と en-US の「（日本時間）」の所は「（日本時間）」、審査メモの「calendar kinds」は「カレンダーの種類」（直しの役が、R の逆翻訳の同じ所に足した。全部の表の † の行）。どれもアプリの `notice.terms.banner` の各言語の字と同じ語なので、25 のアプリの判定とも食い違わない。元を見ない 2 回目の逆翻訳はしていない。
- `locales.json` の ja と en-US の `whatsnewSource`、`README.md` の 1.5.1 の行、PROPOSALS_1_5_1.md の §1.1〜§1.3・§2・§3 も、この直しに合わせた。

### 全部の表（86 行）

R の 2 つのファイルの表を写しました。es-ES は es-MX と同じ字の所を es-MX の行にまとめてあります（3 つ目の点だけ別の行）。id は `1.5.1.W<点>.<ロケール>`・`RN151.<所>`・`S151.<所>` です。日本語の元は `source-ja/whatsnew.txt` の 1〜5 行目（審査メモは日本語の要約と契約 §7.3、SUPPORT.en は `docs/SUPPORT.md` の同じ所の同じ順の文）。語の読み方: event・évènement・Termin・evento・일정・日程・行程 は「予定」、fetch・abrufen・récupérer・obtener・recuperare・buscar・obter・가져오다・获取・擷取 は「取ってくる」（pt-PT の obter と zh の获取・擷取は「取得する」）、Wolken-Schaltfläche・bouton en forme de nuage・botón de la nube などは「雲のボタン」。引用符の中のアプリの語は、アプリの ja の字に戻して「」に入れ、（）に元の語を添えた所があります。**† の行は、判定の後に直しの役が字を足した行**です（訳の列は今の枝の字、逆翻訳の列の足した所は直しの役の字）。

#### 1 つ目の点（W1）（10 の訳）

元: ・ほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても出やすくなりました。てがきカレンダーを開いた時、ほかのアプリから戻った時、開いている間もときどき、てがきカレンダーで予定を作ったり変えたりした後にも、iOS・iPadOS に予定を取りに行くよう頼みます（取りに行くかどうかと、いつ届くかは iOS・iPadOS が決めます）。

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W1.de-DE | • Termine, die auf Ihren anderen Geräten oder in anderen Apps erstellt oder geändert wurden, erscheinen jetzt eher, auch wenn Sie die App „Kalender“ nicht öffnen. Die App bittet iOS oder iPadOS, die Termine abzurufen, wenn Sie die App öffnen, wenn Sie aus einer anderen App zurückkehren, von Zeit zu Zeit, während sie geöffnet ist, und nachdem Sie in der App einen Termin erstellt oder geändert haben (ob abgerufen wird und wann die Termine ankommen, entscheidet iOS oder iPadOS). | ・あなたのほかの端末やほかのアプリで作られたり変えられたりした予定が、「カレンダー」のアプリを開かなくても、今は前より早く（eher。「前より起こりやすく」とも読める）出ます。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかと、予定がいつ着くかは、iOS または iPadOS が決めます）。 | ○ | ○ | 「eher」はふつう「より早く」と読まれる。元の「出やすく」とは言い方が違うが、どちらの読みでも正しく、「必ず」「すぐに」とは言っていない（nit N1）。4 つの時は元の順のまま。iOS oder iPadOS は GLOSSARY §11 とアプリの `sync.footer.events` の字 |
| 1.5.1.W1.fr-FR | • Les évènements créés ou modifiés sur vos autres appareils ou dans d’autres apps s’affichent désormais plus facilement, sans que vous ayez à ouvrir l’app Calendrier. L’app demande à iOS ou iPadOS de récupérer les évènements quand vous l’ouvrez, quand vous revenez d’une autre app, de temps en temps lorsqu’elle est ouverte, et après que vous avez créé ou modifié un évènement dans l’app (c’est iOS ou iPadOS qui décide s’il les récupère et quand ils arrivent). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても、これからは前より出やすく（表示されやすく）なります。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてあなたがアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかと、いつ届くかを決めるのは iOS または iPadOS です）。 | ○ | ○ | 元のとおり。l’app Calendrier は説明の字 |
| 1.5.1.W1.it | • Gli eventi creati o modificati sugli altri Suoi dispositivi o in altre app ora compaiono più facilmente, anche senza aprire l’app Calendario. L’app chiede a iOS o iPadOS di recuperare gli eventi quando la apre, quando torna da un’altra app, di tanto in tanto mentre è aperta e dopo che ha creato o modificato un evento nell’app (è iOS o iPadOS a decidere se recuperarli e quando arrivano). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、今は「カレンダー」のアプリを開かなくても、前より出やすくなりました。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかと、いつ届くかを決めるのは iOS または iPadOS です）。 | ○ | ○ | 元のとおり。Lei の形（Suoi・apre・torna・ha creato） |
| 1.5.1.W1.es-MX（es-ES も同じ字） | • Los eventos creados o modificados en sus otros dispositivos o en otras apps ahora aparecen con más facilidad, sin necesidad de abrir la app Calendario. La app pide a iOS o iPadOS que obtenga los eventos al abrirla, al volver de otra app, de vez en cuando mientras está abierta y después de que usted cree o modifique un evento en la app (iOS o iPadOS decide si los obtiene y cuándo llegan). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、今は「カレンダー」のアプリを開かなくても、前より出やすくなりました。アプリは、アプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてあなたがアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかと、いつ届くかは iOS または iPadOS が決めます）。 | ○ | ○ | 元のとおり。usted |
| 1.5.1.W1.pt-BR | • Os eventos criados ou alterados nos seus outros dispositivos ou em outros apps agora aparecem com mais facilidade, sem precisar abrir o app Calendário. O app pede ao iOS ou ao iPadOS que busque os eventos quando você abre o app, quando volta de outro app, de vez em quando enquanto ele está aberto e depois que você cria ou altera um evento no app (o iOS ou o iPadOS decide se busca os eventos e quando eles chegam). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、今は「カレンダー」のアプリを開かなくても、前より出やすくなりました。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、アプリが開いている間ときどき、そしてあなたがアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取ってくる（buscar）よう頼みます（予定を取ってくるかどうかと、いつ届くかは iOS または iPadOS が決めます）。 | ○ | ○ | 元のとおり。você |
| 1.5.1.W1.pt-PT | • Os eventos criados ou alterados nos seus outros dispositivos ou noutras aplicações passam a aparecer com mais facilidade, sem ser preciso abrir a aplicação Calendário. A aplicação pede ao iOS ou ao iPadOS que obtenha os eventos quando a abre, quando volta de outra aplicação, de vez em quando enquanto está aberta e depois de criar ou alterar um evento na aplicação (é o iOS ou o iPadOS que decide se os obtém e quando chegam). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても、これからは前より出やすくなります。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてアプリで予定を作ったり変えたりした後に、iOS または iPadOS に予定を取得する（obter）よう頼みます（取得するかどうかと、いつ届くかを決めるのは iOS または iPadOS です）。 | ○ | ○ | 元のとおり。you を言わない 3 人称の丁寧な形で、1.5 の pt-PT（Passa a poder…）と同じ。aplicação・noutras はポルトガルの語 |
| 1.5.1.W1.ko | • 다른 기기나 다른 앱에서 만들거나 바꾼 일정이 이제 ‘캘린더’ 앱을 열지 않아도 더 쉽게 표시돼요. 앱을 열 때, 다른 앱에서 돌아왔을 때, 앱이 열려 있는 동안에도 때때로, 그리고 앱에서 일정을 만들거나 바꾼 뒤에도 iOS나 iPadOS에 일정을 가져오도록 요청해요(가져올지 여부와 언제 도착할지는 iOS나 iPadOS가 정해요). | ・ほかの端末やほかのアプリで作ったり変えたりした予定が、これからは「カレンダー」のアプリを開かなくても、前より表示されやすくなります。アプリを開く時、ほかのアプリから戻った時、アプリが開いている間もときどき、そしてアプリで予定を作ったり変えたりした後にも、iOS か iPadOS に予定を持ってくるよう頼みます（持ってくるかどうかと、いつ着くかは iOS か iPadOS が決めます）。 | ○ | ○ | 元のとおり（2 文目の主語を言わないのも元と同じ）。해요체 |
| 1.5.1.W1.zh-Hans | • 在其他设备或其他 App 中创建或更改的日程，现在即使不打开“日历”App，也更容易显示出来。打开 App 时、从其他 App 返回时，以及在 App 中创建或更改日程之后，App 都会请求 iOS 或 iPadOS 获取日程；App 打开期间也会不时请求（是否获取以及何时送达，由 iOS 或 iPadOS 决定）。 | ・ほかの端末やほかの App で作ったり変えたりした予定が、今は「カレンダー」App を開かなくても、前より表示されやすくなりました。App を開いた時、ほかの App から戻った時、そして App で予定を作ったり変えたりした後には、どの時も App が iOS か iPadOS に予定を取得するよう頼みます。App が開いている間も、ときどき頼みます（取得するかどうかと、いつ届くかは、iOS か iPadOS が決めます）。 | ○ | ○ | 「開いている間もときどき」を「；」の後に分けた（X の字の選び 4）。4 つの時は全部そろい、中身は同じ。「都」は「どの時も」で「いつも」ではない |
| 1.5.1.W1.zh-Hant | • 在其他裝置或其他 App 中製作或更改的行程，現在即使不開啟「行事曆」App，也更容易顯示出來。開啟 App 時、從其他 App 返回時，以及在 App 中製作或更改行程之後，App 都會請求 iOS 或 iPadOS 擷取行程；App 開啟期間也會不時請求（是否擷取以及何時送達，由 iOS 或 iPadOS 決定）。 | （zh-Hans と同じ） | ○ | ○ | zh-Hans と同じ組み立て。製作・擷取は 1.5 とアプリの `sync.footer.events` の字 |

#### 2 つ目の点（W2）（10 の訳）

元: ・画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、手書きの同期の様子にかかわらず、押すたびに予定も取りに行くよう頼みます（これまでは、手書きを送っている途中などには頼まないことがありました）。

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W2.de-DE | • Die Wolken-Schaltfläche oben auf dem Bildschirm und „Jetzt synchronisieren“ unter Einstellungen › Synchronisierung bitten jetzt bei jedem Tippen auch darum, die Termine abzurufen, unabhängig vom Stand der Synchronisierung der Handschrift (bisher geschah das manchmal nicht, etwa während Handschrift gesendet wurde). | ・画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、今は、タップするたびに予定を取ってくることも頼みます。手書きの同期の進み具合にかかわらずです（これまでは、たとえば手書きを送っている間に、それが起きないことがときどきありました）。 | ○ | ○ | Einstellungen・Synchronisierung・„Jetzt synchronisieren“ はアプリの字 |
| 1.5.1.W2.fr-FR | • Le bouton en forme de nuage en haut de l’écran et « Synchroniser maintenant » dans Réglages › Synchronisation demandent désormais aussi la récupération des évènements chaque fois que vous les touchez, quel que soit l’état de la synchronisation de l’écriture manuscrite (auparavant, il arrivait qu’ils ne la demandent pas, par exemple pendant l’envoi de l’écriture manuscrite). | ・画面の上の雲の形のボタンと、設定 › 同期 の「今すぐ同期」は、これからは、あなたが触れるたびに予定の取得も頼みます。手書きの同期の状態がどうであってもです（以前は、たとえば手書きを送っている間に、それを頼まないことがありました）。 | ○ | ○ | Réglages・Synchronisation・« Synchroniser maintenant » はアプリの字（U+00A0 あり） |
| 1.5.1.W2.it | • Ogni volta che tocca il pulsante a forma di nuvola in alto sullo schermo o “Sincronizza ora” in Impostazioni › Sincronizzazione, l’app chiede anche di recuperare gli eventi, qualunque sia lo stato della sincronizzazione della scrittura a mano (prima, a volte non lo chiedeva, ad esempio mentre la scrittura a mano veniva inviata). | ・画面の上の雲の形のボタンか、設定 › 同期 の「今すぐ同期」をタップするたびに、アプリは予定を取ってくることも頼みます。手書きの同期の状態がどうであってもです（以前は、たとえば手書きが送られている間に、それを頼まないことがときどきありました）。 | ○ | ○ | 主語をアプリに組み替えた（X の字の選び 5）。「押すたびに・予定も」は同じ。Impostazioni・Sincronizzazione・“Sincronizza ora” はアプリの字 |
| 1.5.1.W2.es-MX（es-ES も同じ字） | • Cada vez que toca el botón de la nube en la parte superior de la pantalla o “Sincronizar ahora” en Ajustes › Sincronización, la app también pide obtener los eventos, sea cual sea el estado de la sincronización de la escritura a mano (antes, a veces no lo pedía, por ejemplo, mientras se enviaba la escritura a mano). | ・画面の上の雲のボタンか、設定 › 同期 の「今すぐ同期」をタップするたびに、アプリは予定を取ってくることも頼みます。手書きの同期の状態がどうであってもです（以前は、たとえば手書きを送っている間に、それを頼まないことがときどきありました）。 | ○ | ○ | it と同じ組み替え。Ajustes・Sincronización・“Sincronizar ahora” はアプリの es の字 |
| 1.5.1.W2.pt-BR | • Sempre que você toca no botão da nuvem no alto da tela ou em “Sincronizar agora” em Ajustes › Sincronização, o app agora também pede que os eventos sejam buscados, seja qual for o estado da sincronização da escrita à mão (antes, às vezes ele não pedia, por exemplo, enquanto a escrita à mão estava sendo enviada). | ・画面の上の雲のボタンか、設定 › 同期 の「今すぐ同期」をタップするたびに、アプリは今は予定を取ってくることも頼みます。手書きの同期の状態がどうであってもです（以前は、たとえば手書きが送られている途中に、頼まないことがときどきありました）。 | ○ | ○ | it と同じ組み替え。Ajustes・Sincronização・“Sincronizar agora” はアプリの字 |
| 1.5.1.W2.pt-PT | • Sempre que toca no botão da nuvem no topo do ecrã ou em “Sincronizar agora” em Ajustes › Sincronização, a aplicação passa também a pedir que os eventos sejam obtidos, seja qual for o estado da sincronização da escrita à mão (antes, por vezes não o pedia, por exemplo, enquanto a escrita à mão estava a ser enviada). | ・画面の上の雲のボタンか、設定 › 同期 の「今すぐ同期」をタップするたびに、アプリはこれから予定の取得も頼むようになります。手書きの同期の状態がどうであってもです（以前は、たとえば手書きを送っている途中に、頼まないことがときどきありました）。 | ○ | ○ | アプリの語は pt-BR の字（GLOSSARY §1）。no topo do ecrã・estava a ser はポルトガルの形 |
| 1.5.1.W2.ko | • 화면 위쪽의 구름 버튼과 설정 › 동기화의 ‘지금 동기화’는 이제 손글씨 동기화 상태와 관계없이 탭할 때마다 일정도 가져오도록 요청해요(전에는 손글씨를 보내는 중일 때 등에는 요청하지 않을 때가 있었어요). | ・画面の上の方の雲のボタンと、設定 › 同期 の「今すぐ同期」は、これからは手書きの同期の状態に関係なく、タップするたびに予定も持ってくるよう頼みます（前は、手書きを送っている途中などには、頼まないことがありました）。 | ○ | ○ | 元と同じ形。설정・동기화・‘지금 동기화’ はアプリの字 |
| 1.5.1.W2.zh-Hans | • 屏幕顶部的云朵按钮和“设置” › “同步”中的“立即同步”，现在无论手写内容的同步状态如何，每次轻点都会同时请求获取日程（以前在发送手写内容期间等情况下，有时不会请求）。 | ・画面の上の雲のボタンと、「設定」›「同期」の中の「今すぐ同期」は、今は手書きの同期の状態にかかわらず、タップするたびに、あわせて（同时）予定の取得も頼みます（以前は、手書きを送っている間などには、頼まないことがときどきありました）。 | ○ | ○ | 「同时」は「あわせて・も」の意味で元の「予定も」。设置・同步・立即同步 はアプリの字。道の語も引用符で囲む（X の字の選び 1。説明の形） |
| 1.5.1.W2.zh-Hant | • 螢幕頂端的雲朵按鈕和「設定」›「同步」中的「立即同步」，現在無論手寫內容的同步狀態如何，每次點一下都會同時請求擷取行程（以前在傳送手寫內容期間等情況下，有時不會請求）。 | （zh-Hans と同じ） | ○ | ○ | 設定・同步・立即同步 はアプリの字。點一下 |

#### 3 つ目の点（W3）（10 の訳）

元: ・予定の編集の画面で保存や削除をする前に、予定を読み直すようにしました。ほかの端末で消された予定は、その変化がこの端末に届いていれば、古い中身で書き戻しません。

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W3.de-DE | • Auf dem Bildschirm „Termin bearbeiten“ liest die App den Termin jetzt erneut, bevor sie ihn sichert oder löscht. Ein Termin, der auf einem anderen Gerät gelöscht wurde, wird nicht mit dem alten Inhalt zurückgeschrieben, wenn diese Änderung bereits auf diesem Gerät angekommen ist. | ・「予定を編集」の画面で、アプリは今は、予定を保存（sichern）か削除する前に、予定を読み直します。ほかの端末で削除された予定は、その変化がもうこの端末に着いていれば、古い中身で書き戻されません。 | ○ | ○ | „Termin bearbeiten“ はアプリの `event.title.edit`。sichern はアプリの保存の字 |
| 1.5.1.W3.fr-FR | • Sur l’écran « Modifier l’évènement », l’app relit désormais l’évènement avant de l’enregistrer ou de le supprimer. Un évènement supprimé sur un autre appareil n’est pas réécrit avec son ancien contenu si cette modification est déjà parvenue sur cet appareil. | ・「予定を編集」の画面で、アプリはこれから、予定を保存または削除する前に読み直します。ほかの端末で削除された予定は、その変化がもうこの端末に届いていれば、前の中身で書き直されません。 | ○ | ○ | « Modifier l’évènement » はアプリの字（’ は U+2019） |
| 1.5.1.W3.it | • Nella schermata “Modifica evento”, l’app ora rilegge l’evento prima di salvarlo o eliminarlo. Un evento eliminato su un altro dispositivo non viene riscritto con il contenuto precedente, se quella modifica è già arrivata su questo dispositivo. | ・「予定を編集」の画面で、アプリは今は、予定を保存または削除する前に読み直します。ほかの端末で削除された予定は、その変化がもうこの端末に届いていれば、前の中身で書き直されません。 | ○ | ○ | “Modifica evento” はアプリの字 |
| 1.5.1.W3.es-MX | • En la pantalla “Editar evento”, la app ahora vuelve a leer el evento antes de guardarlo o eliminarlo. Un evento eliminado en otro dispositivo no se vuelve a escribir con su contenido anterior si ese cambio ya llegó a este dispositivo. | ・「予定を編集」の画面で、アプリは今は、予定を保存または削除する前に読み直します。ほかの端末で削除された予定は、その変化がもうこの端末に届いていれば、前の中身で書き直されません。 | ○ | ○ | “Editar evento” はアプリの es の字 |
| 1.5.1.W3.es-ES | （es-MX の「ya llegó」を「ya ha llegado」にした字） | （es-MX と同じ） | ○ | ○ | スペインの現在完了。意味は同じ |
| 1.5.1.W3.pt-BR | • Na tela “Editar evento”, o app agora lê o evento de novo antes de salvar ou apagar. Um evento apagado em outro dispositivo não é gravado de volta com o conteúdo antigo, se essa alteração já tiver chegado a este dispositivo. | ・「予定を編集」の画面で、アプリは今は、保存または削除の前に予定をもう一度読みます。ほかの端末で削除された予定は、その変化がもうこの端末に届いていれば、古い中身で書き戻されません。 | ○ | ○ | “Editar evento” はアプリの字 |
| 1.5.1.W3.pt-PT | • No ecrã “Editar evento”, a aplicação passa a ler novamente o evento antes de o guardar ou eliminar. Um evento eliminado noutro dispositivo não volta a ser gravado com o conteúdo antigo, se essa alteração já tiver chegado a este dispositivo. | ・「予定を編集」の画面で、アプリはこれから、予定を保存（guardar）または削除（eliminar）する前に読み直します。ほかの端末で削除された予定は、その変化がもうこの端末に届いていれば、古い中身でもう一度書き込まれることはありません。 | ○ | ○ | 画面の名前はアプリの pt-BR の字。guardar・eliminar は動詞なので pt-PT の語でよい（ボタンの名前として囲んでいない） |
| 1.5.1.W3.ko | • ‘일정 편집’ 화면에서 저장하거나 삭제하기 전에 일정을 다시 읽도록 했어요. 다른 기기에서 삭제된 일정은 그 변경이 이 기기에 전달되었다면 예전 내용으로 다시 쓰지 않아요. | ・「予定を編集」の画面で、保存したり削除したりする前に、予定を読み直すようにしました。ほかの端末で削除された予定は、その変化がこの端末に届いていれば、前の中身でもう一度書きません。 | ○ | ○ | 元と同じ形。‘일정 편집’ はアプリの字 |
| 1.5.1.W3.zh-Hans | • 现在在“编辑日程”屏幕中保存或删除之前，会重新读取日程。在其他设备上删除的日程，如果该更改已送达此设备，就不会用旧内容写回。 | ・今は「予定を編集」の画面で保存や削除をする前に、予定を読み直します。ほかの端末で削除された予定は、その変更がこの端末に届いていれば、古い中身で書き戻されません。 | ○ | ○ | “编辑日程” はアプリの字 |
| 1.5.1.W3.zh-Hant | • 現在在「編輯行程」畫面中儲存或刪除之前，會重新讀取行程。在其他裝置上刪除的行程，如果該變更已送達這部裝置，就不會用舊內容寫回。 | （zh-Hans と同じ） | ○ | ○ | 「編輯行程」はアプリの字 |

- 10 の訳とも、画面の名前を引用符で言う（元は「予定の編集の画面」で、名前を囲まない）。アプリの題名どおりなので、意味は同じで、読み手には見つけやすい（X の字の選び 6）。

#### 4 つ目の点（W4）（10 の訳）

元: ・利用規約とプライバシーポリシーを、2027年2月15日（日本時間）に改定します。お知らせは、設定 › 情報 の「規約の改定のお知らせ」と、サポートページにあります。（判定の後の字。R が訳し戻した時の元と訳には「（日本時間）」が無かった）

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W4.de-DE | • Am 15. Februar 2027 (japanische Zeit) ändern sich die Nutzungsbedingungen des Dienstes und die Datenschutzerklärung. Den Hinweis dazu finden Sie unter Einstellungen › Info bei „Änderungen der Bedingungen“ und auf der Support-Seite. | ・2027年2月15日（日本時間）に、サービスの利用規約とプライバシーポリシーが変わります。そのお知らせは、設定 › 情報 の「規約の改定」（Änderungen der Bedingungen）と、サポートページにあります。 | ○ | ○ | † 設定の行の長い字 Nutzungsbedingungen des Dienstes（紙の上の行は短い Nutzungsbedingungen。GLOSSARY §11 の決め）。Info・„Änderungen der Bedingungen“ はアプリの字。日付は DateFormatter の字 |
| 1.5.1.W4.fr-FR | • Les Conditions de service et la Politique de confidentialité changent le 15 février 2027 (heure du Japon). L’annonce se trouve dans Réglages › Informations, sous « Modification des conditions », et sur la page d’assistance. | ・利用規約（Conditions de service）とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。お知らせは、設定 › 情報 の「規約の改定」（Modification des conditions）の下と、サポートページにあります。 | ○ | ○ | † アプリの字。現在形は GLOSSARY §11 の決め |
| 1.5.1.W4.it | • Le Condizioni del servizio e l’Informativa sulla privacy cambiano il 15 febbraio 2027 (ora del Giappone). L’avviso si trova in Impostazioni › Informazioni, alla voce “Modifiche alle condizioni”, e sulla pagina di supporto. | ・利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。お知らせは、設定 › 情報 の「規約の改定」（Modifiche alle condizioni）の項と、サポートページにあります。 | ○ | ○ | † アプリの字 |
| 1.5.1.W4.es-MX（es-ES も同じ字） | • Las Condiciones del servicio y la Política de privacidad cambian el 15 de febrero de 2027 (hora de Japón). Encontrará el aviso en “Cambios en las condiciones”, en Ajustes › Información, y en la página de soporte. | ・利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。お知らせは、設定 › 情報 の「規約の改定」（Cambios en las condiciones）と、サポートページにあります。 | ○ | ○ | † アプリの es の字 |
| 1.5.1.W4.pt-BR | • Os Termos de Serviço e a Política de Privacidade mudam em 15 de fevereiro de 2027 (horário do Japão). O aviso está em “Alterações nos termos”, em Ajustes › Sobre, e na página de suporte. | ・利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。お知らせは、設定 › 情報（Sobre）の「規約の変更」（Alterações nos termos）と、サポートページにあります。 | ○ | ○ | † アプリの字 |
| 1.5.1.W4.pt-PT | • Os Termos de Serviço e a Política de Privacidade mudam a 15 de fevereiro de 2027 (hora do Japão). O aviso está em “Alterações nos termos”, em Ajustes › Sobre, e na página de suporte. | （pt-BR と同じ） | ○ | ○ | † 日付の前置詞 a はポルトガルの形。規約の名前は設定とシートに出る pt-BR の字（X の字の選び 7） |
| 1.5.1.W4.ko | • 서비스 약관과 개인정보 처리방침이 2027년 2월 15일(일본 시간)에 개정돼요. 안내는 설정 › 정보의 ‘약관 개정 안내’와 지원 페이지에 있어요. | ・サービス約款（利用規約）と個人情報処理方針（プライバシーポリシー）が、2027年2月15日（日本時間）に改定されます。案内は、設定 › 情報 の「約款改定の案内」と、サポートページにあります。 | ○ | ○ | † アプリの字 |
| 1.5.1.W4.zh-Hans | • 服务条款和隐私政策将于 2027年2月15日（日本时间）修订。通知可在“设置” › “关于”中的“条款修订通知”和支持页面查看。 | ・利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に改定されます。お知らせは、「設定」›「情報」の中の「規約の改定のお知らせ」と、サポートページで見られます。 | ○ | ○ | † アプリの字。「将于 」の後の空白はアプリの紙の上の行と同じ |
| 1.5.1.W4.zh-Hant | • 服務條款和隱私權政策將於 2027年2月15日（日本時間）修訂。通知可在「設定」›「關於」中的「條款修訂通知」和支援頁面查看。 | （zh-Hans と同じ） | ○ | ○ | † アプリの字 |

- R が見た時は、元にも訳にも「（日本時間）」が無かった（S1。訳の誤りではない）。判定の後に、元と 10 の訳の日付のすぐ後に「（日本時間）」の字を足した（† の行。訳の字は GLOSSARY §11 の 4 行目とアプリの `notice.terms.banner` の形、逆翻訳の「（日本時間）」は直しの役が足した。R の逆翻訳ではない）。

#### 5 つ目の点（W5）（10 の訳）

元: ・iPad と iPhone の両方をこの版にすると、どちらの端末でも予定が出やすくなります。手書きのデータは変わりません。

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W5.de-DE | • Wenn Sie sowohl Ihr iPad als auch Ihr iPhone auf diese Version aktualisieren, erscheinen Termine auf beiden Geräten eher. Ihre Handschriftdaten ändern sich nicht. | ・iPad と iPhone の両方をこの版に更新すると、両方の端末で予定が前より早く（出やすく）出ます。あなたの手書きのデータは変わりません。 | ○ | ○ | eher は W1 と同じ（N1） |
| 1.5.1.W5.fr-FR | • Si vous mettez à jour à la fois votre iPad et votre iPhone vers cette version, les évènements s’affichent plus facilement sur les deux appareils. Vos données d’écriture manuscrite ne changent pas. | ・iPad と iPhone の両方をこの版に更新すると、両方の端末で予定が前より出やすくなります。あなたの手書きのデータは変わりません。 | ○ | ○ | 元のとおり |
| 1.5.1.W5.it | • Se aggiorna a questa versione sia l’iPad sia l’iPhone, gli eventi compariranno più facilmente su entrambi i dispositivi. I dati della scrittura a mano non cambiano. | ・iPad と iPhone の両方をこの版に更新すると、両方の端末で予定が前より出やすくなります。手書きのデータは変わりません。 | ○ | ○ | 元のとおり |
| 1.5.1.W5.es-MX（es-ES も同じ字） | • Si actualiza a esta versión tanto el iPad como el iPhone, los eventos aparecerán con más facilidad en ambos dispositivos. Los datos de su escritura a mano no cambian. | （it と同じ） | ○ | ○ | 元のとおり |
| 1.5.1.W5.pt-BR | • Se você atualizar tanto o iPad quanto o iPhone para esta versão, os eventos vão aparecer com mais facilidade nos dois dispositivos. Os dados da sua escrita à mão não mudam. | （it と同じ） | ○ | ○ | 元のとおり |
| 1.5.1.W5.pt-PT | • Se atualizar tanto o iPad como o iPhone para esta versão, os eventos passam a aparecer com mais facilidade nos dois dispositivos. Os dados da sua escrita à mão não mudam. | （it と同じ） | ○ | ○ | 元のとおり |
| 1.5.1.W5.ko | • iPad와 iPhone을 모두 이 버전으로 업데이트하면 두 기기 모두에서 일정이 더 쉽게 표시돼요. 손글씨 데이터는 바뀌지 않아요. | ・iPad と iPhone を両方ともこの版に更新すると、両方の端末で予定が前より表示されやすくなります。手書きのデータは変わりません。 | ○ | ○ | 元のとおり |
| 1.5.1.W5.zh-Hans | • 将 iPad 和 iPhone 都更新到此版本后，两台设备上的日程都会更容易显示。手写内容的数据不会改变。 | ・iPad と iPhone をどちらもこの版に更新すると、2 台の端末の予定がどちらも前より表示されやすくなります。手書きの中身のデータは変わりません。 | ○ | ○ | 「后」は「〜した後」で、元の「〜すると」と同じ |
| 1.5.1.W5.zh-Hant | • 將 iPad 和 iPhone 都更新到此版本後，兩部裝置上的行程都會更容易顯示。手寫內容的資料不會改變。 | （zh-Hans と同じ） | ○ | ○ | 元のとおり |

#### en-US の新機能の文（`docs/store/en-US/whatsnew.txt`）

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| 1.5.1.W1.en-US | • Events created or changed on your other devices or in other apps now show up more readily, without opening the Calendar app. The app asks iOS and iPadOS to fetch events when you open it, when you come back from another app, from time to time while it is open, and after you create or change an event in the app (iOS and iPadOS decide whether and when to fetch). | ・あなたのほかの端末やほかのアプリで作ったり変えたりした予定が、「カレンダー」のアプリを開かなくても、前より出やすくなりました。アプリは、あなたがアプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、そしてアプリで予定を作ったり変えたりした後に、iOS と iPadOS に予定を取ってくるよう頼みます（取ってくるかどうかと、いつ取ってくるかは、iOS と iPadOS が決めます）。 | ○ | ○ | 括弧の後ろ半分が元の「いつ届くか」でなく「いつ取ってくるか」（契約の字。N2）。どちらも正しい。「iOS and iPadOS」はアプリの `sync.footer.events` の「iOS or iPadOS」と違うが、画面の名前ではない（1.4.5 の en-US も and） |
| 1.5.1.W2.en-US | • The cloud button at the top of the screen and Sync Now (Settings › Sync) now always ask for events too, whatever the handwriting sync is doing (before, they sometimes did not ask, for example while handwriting was being sent). | ・画面の上の雲のボタンと Sync Now（今すぐ同期。Settings › Sync＝設定 › 同期）は、手書きの同期が何をしていても、今は必ず予定も頼みます（前は、たとえば手書きを送っている間に、頼まないことがときどきありました）。 | ○ | △（書き方） | 「always」は元の「押すたびに」と同じ意味（押した時に限る文脈）。字は `settings.sync.now`・`settings.title`・`settings.sync.header` のとおりだが、**Sync Now だけ引用符が無い**（4 つ目の点は “Changes to the Terms” と囲み、GLOSSARY §1 は en “ ”、1.4.5 の en-US は “Sync Now”、10 の訳はどれも囲む。nit N3） |
| 1.5.1.W3.en-US | • The event editor now reads the event again before it saves or deletes, so an event deleted on another device is not written back with old details, once that change has reached this device. | ・予定の編集画面は、保存や削除の前に予定を読み直すようになったので、ほかの端末で消された予定は、その変化がこの端末に届いた後なら、古い中身で書き戻されません。 | ○ | ○ | 「once」は元の「届いていれば」と同じ条件。画面の題名（Edit Event）は言わない（契約の字） |
| 1.5.1.W4.en-US | • The Terms of Service and the Privacy Policy will change on February 15, 2027 (Japan time). See “Changes to the Terms” in Settings › About, and the support page. | ・利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。設定 › 情報 の「規約の改定のお知らせ」と、サポートページを見てください。 | ○ | ○ | † アプリの字（Terms of Service・Privacy Policy・About・Changes to the Terms）。日付は DateFormatter の en_US の字。「 (Japan time)」は判定の後に足した（S1。アプリの `notice.terms.banner` の en の字） |
| 1.5.1.W5.en-US | • Update both your iPad and your iPhone to this version so events show up more readily on both. Your handwriting data does not change. | ・iPad と iPhone の両方をこの版に更新して、どちらでも予定が出やすくなるようにしてください。手書きのデータは変わりません。 | ○ | ○ | 元は「〜すると…出やすくなります」の条件の文で、en は「更新してください」の勧め（契約の字。N4）。言うことの中身は同じで、約束は増えていない |

#### 審査メモの 1.5.1 の段（`docs/store/review-note.txt`。審査の人だけが読む）

| id | 訳 | 逆翻訳 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- |
| RN151.1a | 1. The app asks iOS to fetch calendar events on launch, on return to the foreground (again 5 s and 15 s later), about every 60 s while open (not in Low Power Mode or on a Mac) and 2 s after its own event edits; never in the background. | 1. アプリは、起動の時、前面に戻った時（さらに 5 秒後と 15 秒後にもう一度）、開いている間はおよそ 60 秒ごと（低電力モードの時と Mac ではしない）、そして自分で予定を書き込んだ 2 秒後に、iOS にカレンダーの予定を取ってくるよう頼む。裏では決してしない。 | ○ | ○ | 日本語の要約「起動・戻り・開いている間・自分の書き込みの後。裏ではしない」と合う。60 秒ごとを止める条件に、契約 §3.3・PROPOSALS §1.1 の「熱い時」が無い（N8。契約の字） |
| RN151.1b | The cloud button and Settings > Sync > Sync Now always ask too, whatever the handwriting sync state. | 雲のボタンと 設定 > 同期 > 今すぐ同期 も、手書きの同期の状態にかかわらず、必ず頼む。 | ○ | ○ | 要約「雲のボタンと今すぐ同期は必ず頼む」と合う。審査メモはほかの所も道の語を囲まない形 |
| RN151.2 | 2. Before a save or delete in the event editor, the event is read again; if another device's deletion or move has arrived, "The event cannot be found" appears and nothing is written. | 2. 予定の編集画面で保存や削除をする前に、予定を読み直す。ほかの端末での削除か移動が届いていれば、「予定が見つかりません」が出て、何も書き込まない。 | ○ | ○ | "The event cannot be found" はアプリの en の `event.error.eventNotFound` の頭の字。要約「編集の保存の前に読み直す」と合う |
| RN151.3a | 3. A one-time notice (also Settings > About > Changes to the Terms) says the Terms of Service and the Privacy Policy change on February 15, 2027, adding sections for an optional Google Calendar connection planned for a later version. | 3. 一度だけ出るお知らせ（設定 > 情報 > 規約の改定のお知らせ からも開ける）が、利用規約とプライバシーポリシーが 2027年2月15日に変わり、後の版で予定している任意の Google カレンダーの接続のための節が足されることを伝える。 | ○ | ○ | 要約「後の版の任意の Google 接続のため」と合う。「planned for a later version」は審査の人への説明で、利用者に見せる文ではない（店の文と SUPPORT とアプリは後の版を言わない。契約 §7.1・§7.3） |
| RN151.3b | This version has no Google sign-in or Google code and does not connect to Google. | この版には Google のサインインも Google のコードも無く、Google とつながない。 | ○ | ○ | 要約「この版は Google とつながない」と合う |
| RN151.3c | App Privacy stays "Data Not Collected". | App のプライバシーは「データの収集なし」のまま。 | ○ | ○ | 要約「データ…は同じ」と合う |
| RN151.L14 | （14 行目の替えた所）… touch types, sizes, elapsed, sync and event-fetch times, calendar kinds and counts (no handwriting content, dates or personal information) … | …触れ方の種類、大きさ、経過・同期・予定の取得の時間、カレンダーの種類と回数（手書きの中身・日付・個人の情報は無い）… | ○ | ○ | † 判定の後に「calendar kinds」を足した（S2。契約 §7.3 の字から離れる。逆翻訳の「カレンダーの種類」は直しの役が足した） |
| RN151.ja | （28 行目。日本語の要約） | —（日本語の元そのもの） | — | ○ | 契約 §7.3 の字と 1 字も同じ。英語の 1〜3 の要約になっている |

#### SUPPORT.en で足した文（`docs/SUPPORT.en.md`。元は `docs/SUPPORT.md` の同じ所の同じ順の文）

| id | 訳 | 逆翻訳 | 元 | 意味 | 語と事実 | 注 |
| --- | --- | --- | --- | --- | --- | --- |
| S151.s5 | If an event changed on another device takes a long time to appear, see also the next question. | ほかの端末で変えた予定が出るまでに長くかかるときは、次の問いも見てください。 | ほかの端末で変えた予定がなかなか出ないときは、下の問いも見てください。 | ○ | ○ | 新しい問いはすぐ次なので「next」で合う |
| S151.q.h | ### Events changed on another device or in Google Calendar are slow to appear | ほかの端末や Google カレンダーで変えた予定が、出るのが遅い | ほかの端末や Google カレンダーで変えた予定が、なかなか出ない | ○ | ○ | SUPPORT は Google の名前を書いてよい（店の文ではない） |
| S151.q.1 | 1. Tap the cloud button at the top of the screen, and wait about a minute. | 1. 画面の上の雲のボタンをタップして、1 分ほど待ってください。 | 1. 画面の上の雲のボタンを押して、1 分ほど待ってください。 | ○ | ○ | GLOSSARY §11 の語 |
| S151.q.2a | 2. How often Google Calendar events arrive depends on the “Fetch New Data” setting of iOS and iPadOS. | 2. Google カレンダーの予定がどのくらいの間隔で届くかは、iOS と iPadOS の「データの取得方法」の設定で決まります。 | Google カレンダーの予定は、iOS・iPadOS の「データの取得方法」で届く間隔が決まります。 | ○ | ○ | 「Fetch New Data」は今の「同期の間隔」の行と同じ字 |
| S151.q.2b | In Settings > Apps > Calendar > Calendar Accounts > Fetch New Data, set your Google account to “Fetch”, and choose a setting such as “Every 15 Minutes” (on iOS and iPadOS 17: Settings > Calendar > Accounts > Fetch New Data). | 設定 > アプリ > カレンダー > カレンダーアカウント > データの取得方法 で、Google のアカウントを「フェッチ」にし、「15 分ごと」などの設定を選んでください（iOS と iPadOS 17 では：設定 > カレンダー > アカウント > データの取得方法）。 | 「設定」→「アプリ」→「カレンダー」→「カレンダーアカウント」→「データの取得方法」で、…（iOS・iPadOS 17 では「設定」→「カレンダー」→「アカウント」→「データの取得方法」）。 | ○ | ○ | 日英で同じ道。17 の道は W の【未確認】で、日英とも同じ字（N9。訳のずれではない） |
| S151.q.2c | With “Automatically”, new data may be fetched only while the device is charging and on Wi-Fi. | 「自動」だと、新しいデータは、端末が充電中で Wi-Fi につながっている間にしか取得されないことがあります。 | 「自動」だと、充電中で Wi‑Fi のときしか取得されないことがあります。 | ○ | ○ | 元のとおり |
| S151.q.3 | 3. Open the Calendar app, and pull down on the list to refresh it. | 3. カレンダーのアプリを開き、一覧を下へ引いて更新してください。 | 3. 「カレンダー」のアプリを開き、一覧を下へ引いて更新してください。 | ○ | ○ | 元のとおり |
| S151.q.4 | 4. If the event still does not appear, check on icloud.com or calendar.google.com that it is in that calendar. | 4. それでも予定が出ないときは、icloud.com か calendar.google.com で、予定がそのカレンダーに入っているかを確かめてください。 | 4. それでも出ないときは、icloud.com か calendar.google.com で、予定がそのカレンダーに入っているかを見てください。 | ○ | ○ | 元のとおり |
| S151.q.p1 | Events you create or move in the App are saved to the calendar on your device right away. | このアプリで作ったり動かしたりした予定は、すぐに端末のカレンダーに保存されます。 | てがきカレンダーで作ったり動かしたりした予定は、すぐ端末のカレンダーに保存されます。 | ○ | ○ | 「the App」はファイルの決めた呼び方 |
| S151.q.p2 | How quickly they reach your other devices is decided by iCloud or Google and by iOS and iPadOS. | それがほかの端末にどのくらい早く届くかは、iCloud か Google と、iOS と iPadOS が決めます。 | ほかの端末に届く早さは、iCloud や Google と iOS・iPadOS が決めます。 | ○ | ○ | 元のとおり |
| S151.v | The event fetching of version 1.5.1 works on the devices you have updated. Events and handwriting data do not change. | 版 1.5.1 の予定の取りに行きは、あなたが更新した端末で働きます。予定と手書きのデータは変わりません。 | 1.5.1 の予定の取りに行きは、その版にした端末で働きます。予定と手書きのデータは変わりません。 | ○ | ○ | 「updated」に「その版に」が無い。文の頭に 1.5.1 があるので読めるが、元より少しあいまい（N7。契約の en の字） |
| S151.o5 | Events are the ones iOS or iPadOS has brought to this device from each calendar. The App asks iOS or iPadOS to fetch them when you open it, while it is open, and when you tap the cloud button at the top of the screen. | 予定は、iOS か iPadOS が各カレンダーからこの端末に届けたものです。このアプリは、開いた時、開いている間、画面の上の雲のボタンをタップした時に、予定を取ってくるよう iOS か iPadOS に頼みます。 | 予定は、iOS・iPadOS が各カレンダーから端末に届けたものを表示します。このアプリは、開いた時・開いている間・画面の上の雲のボタンを押した時に、予定を取りに行くよう iOS・iPadOS に頼みます。 | ○ | △（字） | 意味は同じ。契約 §7.4 は「設定の一文と同じ字」だが、アプリの en の `sync.footer.events` は「The app asks」で、ここは「The App asks」（N5）。`web151_support` は頭の字だけを照らすので通る |
| S151.l.1 | From 1.5.1, the App asks iOS or iPadOS to fetch events when you open it, when you come back from another app, from time to time while it is open, and after you create or change an event in the App. | 1.5.1 からは、アプリを開いた時、ほかのアプリから戻った時、開いている間ときどき、アプリで予定を作ったり変えたりした後に、このアプリは iOS か iPadOS に予定を取ってくるよう頼みます。 | 1.5.1 からは、アプリを開いた時、ほかのアプリから戻った時、開いている間もときどき、アプリで予定を作ったり変えたりした後にも、iOS・iPadOS に予定の取得を頼みます。 | ○ | ○ | 元のとおり。「From 1.5.1」は `web151_support` の MARK の字 |
| S151.l.2 | The cloud button at the top of the screen and “Sync Now” in the App's Settings > Sync ask whenever you tap them, whatever the handwriting sync is doing. | 画面の上の雲のボタンと、このアプリの 設定 > 同期 の「今すぐ同期」は、手書きの同期が何をしていても、タップするたびに頼みます。 | 画面の上の雲のボタンと、設定 › 同期 の「今すぐ同期」は、押したときは、手書きの同期の状態にかかわらず頼みます。 | ○ | ○ | 「whenever」は「押したときはいつも」で元と同じ。“Sync Now” はアプリの字 |
| S151.n1 | December XX, 2026: **The Terms of Service and the Privacy Policy will change on February 15, 2027 (Japan time).** | 2026年12月XX日：利用規約とプライバシーポリシーは、2027年2月15日（日本時間）に変わります。 | 2026年12月XX日：利用規約とプライバシーポリシーを、2027年2月15日（日本時間）に改定します。 | ○ | ○ | 「XX」は公開日に道具が入れる |
| S151.n2 | What changes: They add how Google data is handled, and the rules, when you use the feature that connects the App directly to Google Calendar (optional; only in a version of the App that offers it). | 変わること：Google カレンダーにこのアプリを直接つなぐその機能（任意。その機能のある版のアプリでだけ）を使うときの、Google のデータの扱いと決まりを書き足します。 | 変わること: Google カレンダーにアプリから直接つなぐ機能（任意。この機能のある版のアプリでだけ使えます）を使うときの、Google のデータの扱いと決まりを書き足します。 | ○ | ○ | 後の版を約束する字は無い。「the feature」はアプリの en のシートの「an optional feature」より少し言い切る形（N6） |
| S151.n3 | The Privacy Policy also adds how events are used by today's features, such as duplicating an event, creating one with a long press, and asking iOS or iPadOS to fetch events. | プライバシーポリシーには、予定の複製、長押しでの予定の作成、iOS か iPadOS に予定の取得を頼むことなど、今の機能での予定の使い方も書き足します。 | プライバシーポリシーには、予定の複製や長押しでの作成、iOS・iPadOS に予定の取得を頼むことなど、今の機能での予定の使い方も書き足します。 | ○ | ○ | 元のとおり |
| S151.n4 | What does not change: The developer collects no information. There is no developer server. Your handwriting is saved only on your device and in your iCloud. If you do not connect, everything stays as it is now. | 変わらないこと：開発者は情報を集めません。開発者のサーバーはありません。手書きはあなたの端末とあなたの iCloud にだけ保存されます。つながなければ、すべて今のままです。 | 変わらないこと: 開発者は情報を集めません。開発者のサーバーはありません。手書きは端末とあなたの iCloud だけに保存されます。つながなければ、今までと同じです。 | ○ | ○ | 元のとおり |
| S151.n5 | Full text of the new versions: [Terms of Service](TERMS_20270215.en.md) / [Privacy Policy](PRIVACY_20270215.en.md). | 新しい版の全文：利用規約／プライバシーポリシー。 | 改定後の全文: [利用規約](TERMS_20270215.md)・[プライバシーポリシー](PRIVACY_20270215.md)。 | ○ | ○ | 2 つのファイルはこの枝にある |
| S151.n6 | Main changes: Terms of Service (Summary, Articles 3, 4, 5, 7, 8 and 9, Supplementary provision); Privacy Policy (Summary, Sections 1, 2, 3, 3-2 (new), 4, 6, 9 and 13, Appendices A and B). | 主な変更箇所：利用規約（要約、第 3・4・5・7・8・9 条、付則）、プライバシーポリシー（要約、第 1・2・3 節、3 の 2（新）、第 4・6・9・13 節、付録 A と B）。 | 主な変更箇所: 利用規約（要約・第 3 条・…・付則）、プライバシーポリシー（要約・第 1 節・…・付録 A・付録 B）。 | ○ | ○ | 一覧は日英で同じ。名前は en の全文の見出し（Summary・Article N・Supplementary provision・3-2.・Appendix A/B）と同じ |
| S151.n7 | If you keep using the App on or after the effective date, you are considered to agree to the new Terms of Service. | 施行日以後もアプリを使い続けると、新しい利用規約に同意したものとみなされます。 | 施行日以後も本アプリを使い続けた場合、改定後の利用規約に同意したものとします。 | ○ | ○ | 元のとおり |
| S151.n8 | If you do not agree, please cancel your subscription and stop using the App (Terms of Service, Article 11, paragraph 3; after you cancel, your subscription continues until the end of the period you have already paid for). | 同意しない場合は、サブスクリプションを解約し、アプリの利用をやめてください（利用規約 第 11 条 第 3 項。解約しても、もう支払った期間の終わりまではサブスクリプションが続きます）。 | 同意できない場合は、サブスクリプションを解約し、本アプリの利用をやめてください（利用規約 第 11 条 第 3 項。解約しても、支払い済みの期間の終わりまではサブスクリプションが続きます）。 | ○ | ○ | en の全文の Article 11 の 3 と合う |
| S151.n9 | Contact: syfan0@gmail.com. | お問い合わせ：syfan0@gmail.com。 | お問い合わせ: syfan0@gmail.com。 | ○ | ○ | 元のとおり |

### 元を見ない逆翻訳がまだの物

- この節の 86 行の全部（R は元を読んでから訳し戻した。上の頭）。とくに † の 12 行（S1・S2 で足した字）は、R も見ていない。元を見ない逆翻訳が要るなら、別の R が `docs/store/<10 のロケール>/whatsnew.txt`・`en-US/whatsnew.txt`・審査メモの 3〜6 行目と 14 行目・`docs/SUPPORT.en.md` の足した文を、元・契約・PROPOSALS・この節を開かずに訳し戻す。

### リードが決める物

- **契約 §7.2 の ja と en の 4 つ目の点に「（日本時間）」「 (Japan time)」を足す**（S1。ファイルは直した。契約の字のままだと、確認ページの元の字と食い違う）。
- **契約 §7.3 の 14 行目の字を「elapsed, sync and event-fetch times, calendar kinds and counts」に、L-9 の数を 3,983 から 3,999 に**し、asc151 の `whatsnew151.NOTE_EDITS` と confirm151 の写しも同じ字にする（S2。道具を替えるまで、`whatsnew151` の検査はこの段を問題にする）。審査メモは 4,000 バイトまで 1 バイトしか残らない。
- 審査メモの 3（6 行目）の「change on February 15, 2027」にも「(Japan time)」を書くか（直しの役の気づき。指摘には無い。審査の人への説明で利用者向けではなく、足すと +13 バイトで上限を超えるので、ほかを削る要がある。今は書いていない）。
- N2・N3・N5・N6・N7・N9 を替えるか（N1・N4・N8 は R の見立てで替えない）。
- `docs/R1_5_1.md` の D2 の記録（この直しは REVIEW のこの節・PROPOSALS_1_5_1.md・`locales.json`・`README.md`・13 の新機能の文・審査メモだけを替えた）。

### 機械で照らしたこと

この節の直しの役が、python（`/usr/bin/python3 -I`。スクラッチの使い捨てのスクリプト。リポジトリには入れていない）で照らしました。どれも手元だけで、通信はしていません（App Store Connect にも触れていない）。

- 全部の表の「訳」の列: 82 の表の行（es-ES を es-MX にまとめた行は es-ES のファイルとも）が、今の枝の字と 1 字も同じ（R のファイルの fr-FR の行は « » の内側が普通の空白だったので、表では枝のファイルどおり U+00A0 に戻した。W2〜W4 に 2 個ずつ）。es-MX と es-ES の違いは、3 つ目の点（ya llegó／ya ha llegado）と訳についての 1 行だけ。
- 13 のファイルとも点は 5 つで、ja 以外は「5 つの点 → 空の行 → 訳についての 1 行」（1.5 と同じ字）。source-ja の 5 つの点は ja と同じ（「（日本時間）」も）。
- 数字は日付の 15・2027（ja・source-ja・ko・zh は 2 も）だけで、秒や回数は無い。「Google」の字は 13 のファイルとも 0。
- `asc151/whatsnew151.py` の `consistency(root, None)` を、道具のファイルは替えずに 1 回の実行の中だけ `base151.R15`・`R15_R` を 1352e95、`WEB_LIVE15` を仮の値にして回した（X と同じ立て役。`--approved` なし＝承認の照らしと `git ls-remote` をしない）。道具のままでは問題 1 つ（「review note: a paragraph is not 1.5's with the change the contract writes for it」。S2 の段。リードが `NOTE_EDITS` を替える所）。同じ実行の中だけ `NOTE_EDITS` を S2 の字にすると **AGREE**（問題 0）。Emoji=Yes の字（`emoji-data-16.0.txt`）・↶・U+1F000 から上・異体字セレクタ・幅の無い字・制御文字は、どのフィールドにも審査メモにも無い。アプリの語（`whatsnew151.APP_TERMS` の 4 つ）は各言語のアプリの字のとおり。
- 直しの差: 13 のファイルは 4 行目に字を足しただけ、審査メモは 14 行目に「, calendar kinds」を足しただけ（`git diff`）。

### 字数とバイト

| 物 | 字数（L-9。最後の改行を除く。上限 4,000） | ファイルのバイト（`wc -c`） |
| --- | ---: | ---: |
| `ja/whatsnew.txt` | 515（直しの前 509、1.5 は 615） | 1,444（1,426） |
| `source-ja/whatsnew.txt` | 560（554、660） | 1,567（1,549） |
| `en-US/whatsnew.txt`（en-GB・en-AU・en-CA も） | 1,195（1,182、1,846） | 1,214（1,201） |
| `zh-Hans/whatsnew.txt` | 471（465、581） | 1,218（1,200） |
| `zh-Hant/whatsnew.txt` | 471（465、587） | 1,226（1,208） |
| `ko/whatsnew.txt` | 618（611、859） | 1,443（1,428） |
| `fr-FR/whatsnew.txt`（fr-CA も） | 1,654（1,637、2,315） | 1,792（1,775） |
| `de-DE/whatsnew.txt` | 1,600（1,582、2,299） | 1,655（1,637） |
| `it/whatsnew.txt` | 1,490（1,471、2,093） | 1,547（1,528） |
| `pt-BR/whatsnew.txt` | 1,431（1,412、2,046） | 1,499（1,478） |
| `pt-PT/whatsnew.txt` | 1,456（1,440、2,044） | 1,533（1,516） |
| `es-MX/whatsnew.txt` | 1,449（1,433、2,118） | 1,496（1,479） |
| `es-ES/whatsnew.txt` | 1,455（1,439、2,123） | 1,501（1,484） |
| `review-note.txt`（上限 4,000 バイト） | L-9 の数え方で **3,999 バイト**（直しの前 3,983、1.5 は 3,998） | 4,000（3,984） |

いちばん長い fr-FR でも 2,346 字残ります。審査メモは 1 バイトしか残りません。

### lint

この節の直しの後の木（枝 `r151-w-d2`）で、`/usr/bin/python3 -I tools/l10n/lint.py .`（L-1〜L-14）は ok です（L-9 は「ok: 12 locales, the URLs on the English side」。L-12 の警告は前からのアプリの字の幅の目安だけで、この節の文はアプリの文字列ではない）。

- **リードの決め（2026-12-09 21:0x）**: N3 は直した（en-US の 2 つ目の点を “Sync Now” に。GLOSSARY §1・1.4.5 の en-US と同じ）。N5 は直した（SUPPORT.en の O5 をアプリの sync.footer.events の字のとおり「The app asks」に）。N2・N6・N7 は替えない（どれも意味は同じで、約束も増えない）。N9 の iOS 17 の道（設定 → カレンダー → アカウント → データの取得方法）は今の字のまま。審査メモは 3,999／4,000 で、3 の「(Japan time)」と N8 の「when hot」は足さない。

## 27. 1.6 のアプリの文（繰り返しの新しい 26 キー、9 言語・234 行、2026-12-19）

元は契約 [R1_6_CONTRACT.md](../R1_6_CONTRACT.md) の §7.1（26 キーの ja と en）と [GLOSSARY.md](GLOSSARY.md) §12 です。キーと ja は `tools/l10n/source/app-S.json` で、D1 の 409567d の字のままです（この節の直しでは ja も jaSha1 も替えていない。k ＝ 26 のまま）。

- **訳**: D1 の役 X が、9 言語（en・de・es・fr・it・ko・pt-BR・zh-Hans・zh-Hant）の 26 キー＝234 行を `tools/l10n/translations/<言語>.json` に書き、語を GLOSSARY §12 に書きました（409567d。役の枝 `r16-w-x`）。en は契約 §7.1 の字で、アポストロフィだけ ’ にしました。
- **逆翻訳（234 行）。元を見ない逆翻訳ではありません**: D2 の R が 3 つの役に分かれて（de・fr・it・es／ko・zh-Hans・zh-Hant／en・pt-BR）、2026-12-18 23 時台の終わりから 2026-12-19 00 時 10 分台 JST に、`r16` 65007b5（コードと文は 409567d と同じ）を読んで訳し戻しました。R は訳し戻す前に、ja の元（`app-S.json`）と GLOSSARY §12（と §1・§9）を読み、契約 §7 とアプリの今のキーの字も読んでいます（役により読んだ範囲は少し違う）。だから、どの行も「元を知ったうえでの逆翻訳」です（24 の「＊」の印は、この節では全部の行に付く）。R の 3 つのメモはスクラッチに置いた物で、リポジトリには入れていません（手元の控えの 2026-12-19 の日付のフォルダに写した）。下の表は、そのメモの判定を写した物です。
- **判定**: 逆翻訳を書いた同じ R が行いました（判定だけの別の役は立てていない。代わりに、直しの後に別の役が独立の見直しをした。下の「扱い」）。見方は 2 つです。**意味**: 逆翻訳を ja と文ごとに照らし、足し・抜け・弱め・取り違え（指で動かした回と読める、命令と読める、など）を見る。**語と事実**: GLOSSARY §12 の 20 行、アプリの今のキー（`recurrence.*`・`event.error.endDayBeforeStart`・`event.drag.recurring`・`event.menu.open`・`onboarding.account.text` など）、引用符と丁寧さ（GLOSSARY §1）、置き換えの `%@` と複数形の組、Emoji=Yes の字（asc16 の `emoji-data-16.0.txt`）、lint。
- **扱い**: D2 の直しの役が、指摘を 1 つずつ ja・GLOSSARY §12・アプリの今の字・コード（`EventEditorForm.swift` の `EventFormError` など）と照らし直して決めました（9ae112e。`Localizable.xcstrings` は `build.py` で作り直した）。そのあと別の役が D2 の独立の見直しをしました（直した 26 の値を ja と GLOSSARY §12 に照らして訳し戻し、意味の誤りは無いとした。must 0・should 3・nit 4。28 の「D2 の見直しの指摘」）。その nit 2（de・fr の `event.error.repeatMonthEndBlocked`）は、2 回目の直しの役が入れました（ad945b5）。
- **判定の後に替えた字の逆翻訳は R の物ではありません**: 下の「判定の後に替えた字」の表の逆翻訳は、直しの役が書いた物です（† の印。26 と同じ印）。元を見ない 2 回目の逆翻訳はしていません。
- **母語の人の確認ではありません。**

### 結果（26 キー × 9 言語）

印: ○ は R が ok とした行。**S** は should、**N** は nit で、どれも直した（番号は下の「指摘と扱い」）。n は nit で、直していない（E3）。N† は D2 の見直しの nit で直した行（R は ok としていた）。

| キー | en | de | es | fr | it | ko | pt-BR | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `event.repeat` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.never` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.daily` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.weekly` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.biweekly` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.monthly` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.yearly` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.custom` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end.never` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end.date` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end.count` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end.times.one` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.end.times.other` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.note.custom` | ○ | ○ | ○ | ○ | ○ | ○ | **S** P9 | ○ | ○ |
| `event.repeat.note.locked` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.note.detached` | **S** P2 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.repeat.note.count` | ○ | ○ | ○ | ○ | ○ | **S** A1 | ○ | ○ | ○ |
| `event.repeat.note.future` | ○ | ○ | ○ | ○ | ○ | ○ | **N** P20 | ○ | ○ |
| `event.error.repeatTooLong` | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.error.repeatEndBeforeStart` | **S** P1 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.error.repeatChanged` | **N** P12 | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| `event.error.repeatSplitBlocked` | ○ | n E3 | n E3 | n E3 | n E3 | ○ | ○ | **S** A5 | **S** A6 |
| `event.error.repeatMonthEndBlocked` | **S** P5 | **S** E1・N† | **N** E7 | N† | **N** E6 | **S** A2 | **N** P19 | **S** A7 | **S** A8 |
| `recurrence.message.rule` | **S** P3 | ○ | ○ | **N** E4 | ○ | **S** A3 | ○ | **N** A13 | **N** A14 |
| `recurrence.message.ruleOff` | **S** P4 | **N** E2 | **N** E8 | **N** E5 | ○ | **N** A9 | ○ | ○ | ○ |
| **R の ○** | **20** | **23** | **23** | **23** | **24** | **22** | **23** | **23** | **23** |

- 計: R の ○ 204・指摘のあった行 30（**S** 14・**N** 12・n 4）。指摘の数は must 0・should 14・nit 13（E3 は 4 言語で 1 件）。× は 0 です。
- 直した値は 27 です（R の指摘で 26、D2 の見直しで fr の 1 つ。de の `repeatMonthEndBlocked` は 2 回直した）。どれも 26 キーの中で、キーの組と jaSha1 は 9 ファイルとも同じです。
- de の R のメモの「ok 24」は E3 を数えていなかったので、この表では 23 にしました（E3 は 4 言語の指摘）。

### 指摘と扱い

番号は D2 の直しの記録の番号です（R のメモの番号とは別）。

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| P1 | should | en `event.error.repeatEndBeforeStart` | D1 の字は `event.error.endDayBeforeStart`（予定の終了日）と最後の句点だけが違い、どちらの誤りか字では分からない（D1 の見直しの指摘 9） | **直した**: The repeat must end on or after the event’s start date.（`endDayBeforeStart` は替えない。ほかの 8 言語は前から「繰り返しの」を足した字で、替えない） |
| P2・P3・P4 | should | en `event.repeat.note.detached`・`recurrence.message.rule`・`ruleOff` | changed / deleted on its own（on their own）は「ひとりでに変わった・消えた」とも読める | **直した**: individually（GLOSSARY 12.1 の 11・12 行と SUPPORT en も一度に） |
| P5 | should | en `event.error.repeatMonthEndBlocked` | was moved は指で動かした回と読める。できないのが繰り返しを変える事だと分からない。ラベルに引用符が無い | **直した**: This event falls on the last day of a shorter month, so its repeat can’t be changed here while keeping “Every Month” or “Every Year”. … |
| P9 | should | pt-BR `event.repeat.note.custom` | ela が直前の outra opção を指すとも読める | **直した**: esta repetição será substituída |
| P12 | nit | en `event.error.repeatChanged` | Close it の it が予定かシートかぼやける | **直した**: Close this screen and open the event again.（SUPPORT en の引用も） |
| P19 | nit | pt-BR `event.error.repeatMonthEndBlocked` | foi movido は 1.5 の指で動かす語。daqui は話し言葉寄り | **直した**: Este evento cai no último dia … aqui não é possível alterar … |
| P20 | nit | pt-BR `event.repeat.note.future` | 句読点が無く読み下しにくい | **直した**: ao salvar só será possível escolher “Este e os seguintes”（新機能の文とそろう） |
| E1 | should | de `event.error.repeatMonthEndBlocked` | ja の「のままでは」が抜け、「毎月・毎年には変えられない」とも読める | **直した**: … nicht ändern, solange „Jeden Monat“ oder „Jedes Jahr“ beibehalten wird.（gelegt は D2 の見直しの nit 2 で fällt auf に） |
| E2 | nit | de `recurrence.message.ruleOff` | die Wiederholung beenden が「終わり」の行の名前 Wiederholung beenden と同じ字 | **直した**: aufheben（GLOSSARY 12.1 の 15 行も） |
| E3 | nit | de・fr・it・es `event.error.repeatSplitBlocked` | ja の「細かい」が無い（Kalenderregeln・règles de calendrier・regole di calendario・reglas de calendario） | **直していない**: en の calendar rules と同じ形で、このキーの字はリードの決め L3 のまま。「暦の規則」は旧暦の場合にも、ほかのアプリの細かい繰り返しにも当たり、誤りではない（zh の 历法・曆法 は「暦の体系」だけを指すので A5・A6 で直した） |
| E4・E5 | nit | fr `recurrence.message.rule`・`ruleOff` の 1 文目 | 不定詞を主語にした英語の写しの形 | **直した**: La modification de la répétition s’applique …／Si vous arrêtez la répétition, les évènements qui suivent celui-ci sont supprimés. |
| E6 | nit | it `event.error.repeatMonthEndBlocked` | è stato spostato は 1.5 の指で動かす語 | **直した（少し替えて）**: cade l’ultimo giorno di un mese più corto（R の案の cade all’ultimo ではなく、日付の言い方で普通の形） |
| E7 | nit | es `event.error.repeatMonthEndBlocked` | se pasó は口語で「行き過ぎた」とも読める | **直した（替えて）**: cae el último día（R の案の se trasladó は「移された」と読め、P5 と同じ心配が残る） |
| E8 | nit | es `recurrence.message.ruleOff` | Si deja de repetir に目的語が無い | **直した**: Si deja de repetir el evento（GLOSSARY 15 行も） |
| A1 | should | ko `event.repeat.note.count` | 세요 は「数えてください」と命令にも読める | **直した（別案）**: 횟수는 이번 일정부터 계산돼요.（R の主の案 세어요 も 해요체 では命令と同じ形） |
| A2 | should | ko `event.error.repeatMonthEndBlocked` | 옮겨진 は指で動かす語、원래 날짜의 일정 は「この回の元の日」と読める | **直した**: 놓인 회차／제날짜에 있는 일정（GLOSSARY 16 行も） |
| A3 | should | ko `recurrence.message.rule` | 맞춰 바뀌어요 は ja の「置き換わります」より弱い。이후에 は「後の時に」とも読める | **直した**: 새 반복의 일정으로 대체돼요、이번 일정 이후의 일정 중（2 か所） |
| A5・A6 | should | zh-Hans・zh-Hant `event.error.repeatSplitBlocked` | 历法・曆法 は暦の体系だけを指すが、このキーはほかのアプリの 2 週ごと以上の細かい繰り返しにも出る | **直した**: 较复杂的日期规则・較複雜的日期規則（GLOSSARY 17 行も） |
| A7・A8 | should | zh-Hans・zh-Hant `event.error.repeatMonthEndBlocked` | 前置詞が重なり、打开在原本日期的 の文法が崩れ、「原本日期」は元の日とも読める | **直した**: … 请打开日期未调整的日程，或该系列的第一次日程。（zh-Hant も同じ形） |
| A9 | nit | ko `recurrence.message.ruleOff` | 그만두면 は少しくだける。이후에 は A3 と同じ | **直した**: 중단하면、이후의 일정 중（GLOSSARY 15 行も） |
| A13・A14 | nit | zh-Hans・zh-Hant `recurrence.message.rule` | 将成为新的重复 は硬く `event.repeat.note.custom` と違う。按新的重复被替换 も硬い | **直した**: 将改为新的重复、被新的重复替换（zh-Hant 將改為新的重複、被新的重複取代。新機能の文の 2 つ目の点も。28） |

### 判定の後に替えた字（† は直しの役の逆翻訳）

前は D1 の字（R が見た字）の替わった所です。後の字の全部は `tools/l10n/translations/<言語>.json` にあります。

| 言語・キー | 前（替わった所） | 後（替わった所） | 後の字の全体の逆翻訳 † |
| --- | --- | --- | --- |
| en `repeatChanged` | Close it and open it again. | Close this screen and open the event again. | この予定の繰り返しは、ほかの所で変わりました。この画面を閉じて、予定をもう一度開いてください。 |
| en `repeatEndBeforeStart` | The end date must be on or after the start date. | The repeat must end on or after the event’s start date. | 繰り返しは、予定の始まりの日と同じ日かその後に終わるようにしてください。 |
| en `repeatMonthEndBlocked` | This event was moved to … so it can’t keep Every Month or Every Year from here. | This event falls on … so its repeat can’t be changed here while keeping “Every Month” or “Every Year”. | この回は短い月の最後の日に当たるため、「毎月」「毎年」のままでは、ここでは繰り返しを変えられません。いつもの日付の回か、最初の回を開いてください。 |
| en `note.detached` | changed on its own | changed individually | この回は個別に変えてあるため、ここでは繰り返しを変えられません。この繰り返しのほかの回を開いてください。 |
| en `rule` | changed on their own・deleted on their own | changed individually・deleted individually | 繰り返しを変えると、この回と後の回に当てはまります。前の回は今のままです。個別に変えた後の回も、新しい繰り返しに置き換わります。個別に消した後の回が戻る事もあります。 |
| en `ruleOff` | changed on their own | changed individually | 繰り返しをやめると、この回より後の回は無くなります。前の回は今のままです。個別に変えた後の回も無くなります。 |
| de `repeatMonthEndBlocked` | wurde auf den letzten Tag … gelegt・nicht mit „Jeden Monat“ oder „Jedes Jahr“ ändern | fällt auf den letzten Tag …・nicht ändern, solange „Jeden Monat“ oder „Jedes Jahr“ beibehalten wird | この予定は短い月の最後の日に当たるため、「毎月」「毎年」を保っている間は、ここから繰り返しを変えられません。いつもの日付の予定か、最初の予定を開いてください。 |
| de `ruleOff` | die Wiederholung beenden | die Wiederholung aufheben | 繰り返しを取りやめると、この予定の後の予定は取り除かれます。前の予定は変わりません。個別に変えた後の予定も取り除かれます。 |
| es `repeatMonthEndBlocked` | se pasó al último día | cae el último día | この予定は短い月の最後の日に当たるので、「毎月」「毎年」のままでは、ここから繰り返しを変えられません。いつもの日付の予定か、最初の予定を開いてください。 |
| es `ruleOff` | Si deja de repetir, | Si deja de repetir el evento, | 予定の繰り返しをやめると、この予定より後の予定は取り除かれます。前の予定は今のままです。個別に変えた後の予定も取り除かれます。 |
| fr `repeatMonthEndBlocked` | a été placé au dernier jour | tombe le dernier jour | この予定は短い月の最後の日に当たります。ここからは、「毎月」「毎年」のままでは繰り返しを変えられません。いつもの日付の予定か、最初の予定を開いてください。 |
| fr `rule` | Modifier la répétition s’applique | La modification de la répétition s’applique | 繰り返しの変更は、この予定と後の予定に当てはまります。前の予定はそのままです。個別に変えた後の予定も、新しい繰り返しに置き換わります。個別に消した後の予定がまた出る事があります。 |
| fr `ruleOff` | Arrêter la répétition supprime les évènements après celui-ci. | Si vous arrêtez la répétition, les évènements qui suivent celui-ci sont supprimés. | 繰り返しをやめると、この予定に続く予定は消えます。前の予定はそのままです。個別に変えた後の予定も消えます。 |
| it `repeatMonthEndBlocked` | è stato spostato all’ultimo giorno | cade l’ultimo giorno | この予定は短い月の最後の日に当たるので、「毎月」「毎年」のままでは、ここから繰り返しを変えられません。いつもの日付の予定か、最初の予定を開いてください。 |
| ko `repeatMonthEndBlocked` | 마지막 날로 옮겨진 회차・원래 날짜의 일정 | 마지막 날에 놓인 회차・제날짜에 있는 일정 | この予定は短い月の最後の日にある回なので、「毎月」「毎年」のままでは繰り返しを変えられません。本来の日付にある予定か、最初の予定を開いてください。 |
| ko `note.count` | 세요 | 계산돼요 | 回数は、この予定から数えられます。 |
| ko `rule` | 이번 일정 이후에 따로 변경한 일정도 새 반복에 맞춰 바뀌어요・이번 일정 이후에 따로 삭제한 | 이번 일정 이후의 일정 중 따로 변경한 일정도 새 반복의 일정으로 대체돼요・이번 일정 이후의 일정 중 따로 삭제한 | 繰り返しを変えると、この予定とその後の予定が新しい繰り返しになります。前の予定はそのままです。この予定より後の予定のうち、個別に変えた予定も、新しい繰り返しの予定に置き換わります。この予定より後の予定のうち、個別に消した予定がまた出る事もあります。 |
| ko `ruleOff` | 그만두면・이번 일정 이후에 따로 | 중단하면・이번 일정 이후의 일정 중 따로 | 繰り返しを中止すると、この予定より後の予定は無くなります。前の予定はそのままです。この予定より後の予定のうち、個別に変えた予定も無くなります。 |
| pt-BR `repeatMonthEndBlocked` | foi movido para o último dia … por isso daqui a repetição não pode ser alterada … na data habitual dele | cai no último dia … por isso aqui não é possível alterar a repetição … na data habitual | この予定は短い月の最後の日に当たるので、ここでは「毎月」「毎年」のまま繰り返しを変えられません。いつもの日付の予定か、最初の予定を開いてください。 |
| pt-BR `note.custom` | ela será substituída | esta repetição será substituída | この繰り返しはほかのアプリで設定されたもので、ここでは編集できません。ほかの選びを選ぶと、この繰り返しは、この予定から置き換わります。 |
| pt-BR `note.future` | só será oferecido | só será possível escolher | 繰り返しを変えると、保存のときは「以降すべて」しか選べません。 |
| zh-Hans `repeatMonthEndBlocked` | 无法从这里在保持…・请打开在原本日期的日程或第一次日程 | 无法在保持…・请打开日期未调整的日程，或该系列的第一次日程 | この回の予定は短い月の最後の日に当たるため、「毎月」「毎年」を保ったまま繰り返しを変えることはできません。日付が調整されていない予定か、この繰り返しの最初の回の予定を開いてください。 |
| zh-Hans `repeatSplitBlocked` | 使用了特殊的历法规则 | 包含较复杂的日期规则 | この繰り返しは比較的複雑な日付の規則を含むため、後のある回の予定からは変えられません。この繰り返しの最初の回の予定を開くか、「カレンダー」App で変えてください。 |
| zh-Hans `rule` | 将成为新的重复・按新的重复被替换 | 将改为新的重复・被新的重复替换 | 繰り返しを変えると、この回と以後の予定は新しい繰り返しに変わります。前の予定は変わりません。この回の後で個別に変えた予定も、新しい繰り返しに置き換えられます。この回の後で個別に消した予定がまた出る事があります。 |
| zh-Hant `repeatMonthEndBlocked` | 無法從這裡在保持…・請打開在原本日期的行程或第一次行程 | 無法在保持…・請打開日期未調整的行程，或該系列的第一次行程 | zh-Hans と同じ（行程・「行事曆」の字） |
| zh-Hant `repeatSplitBlocked` | 使用了特殊的曆法規則 | 包含較複雜的日期規則 | zh-Hans と同じ |
| zh-Hant `rule` | 將成為新的重複・依新的重複被取代 | 將改為新的重複・被新的重複取代 | zh-Hans と同じ |

- † の逆翻訳は ja と点ごとに照らし、意味の足し・抜けは無い（「のままでは」「置き換わる」「最初の回」は全部の言語に残る）。ko の 놓인 は「その日にある」の意で、人が置いたとは読まない形として R が出した案のまま取った。
- 長さ: いちばん長い問いの文は `recurrence.message.rule` の fr・pt-BR の 294 字、いちばん長い赤い字は `event.error.repeatMonthEndBlocked` の de の 254 字（D2 の見直しの後）。どちらも写真の段には写らないので、D3 の §9 の字の通しで de・fr の iPhone で見る（契約 §8.1。GLOSSARY §12 の「確かめていないこと」）。

### 機械で照らしたこと

- `tools/l10n/lint.py`（L-1〜L-14）は `/usr/bin/python3 -I` と Python 3.12 の `-I` の両方で ok、出力は D1 の 65007b5 と 1 バイトも同じ。**L-2: 577 キー（551 ＋ 26）、L-6: 5,022（4,788 ＋ 9 × 26）**。L-10（`build.py --check`）ok。L-12 の警告は前からの物だけ。
- 26 キーの組・ja・jaSha1 は 65007b5 と同じ（`app-S.json` はバイトまで同じ）。替わった訳は 27 の値で、全部 26 キーの中。
- Emoji=Yes の字（ASCII の # * 0-9 を除く）は 26 キーの 9 言語で 0。厳しく数えると 9（Every 2 Weeks などの数字の 2）。
- 引用符・fr の U+00A0（« » の内側と「:」の前）・アポストロフィ ’・it の Lei・de の Sie・es の usted・ko の 해요체: 外れ 0。

## 28. 1.6 の店と SUPPORT の文（新機能の文・審査メモの 1.6 の段・SUPPORT 日英、2026-12-19）

元は契約 [R1_6_CONTRACT.md](../R1_6_CONTRACT.md) の §7.2〜§7.5 です。替わった文は 3 つの所にあります。(1) 新機能の文の 4 つの点（`docs/store/ja/whatsnew.txt`・`source-ja/whatsnew.txt`・`en-US/whatsnew.txt` は契約 §7.2 の `>` の行を機械で写した字で、en-US も訳ではなく契約の字。ほかの 10 のフォルダは source-ja から訳した。最後の訳についての 1 行は 1.5.1 と 1 字も同じ）。(2) 審査メモの「What is new in 1.6」（`docs/store/review-note.txt` の 3〜5 行目）、13 行目（記録の段）の 1 か所、27 行目の日本語の要約。(3) `docs/SUPPORT.md`・`docs/SUPPORT.en.md` の新しい節「予定を繰り返すには？」／「How do I repeat an event?」と、版の違いの節の K-8 の一文。

- **訳**: D1 の役 X が、新機能の文の 13 のファイル・審査メモの 3 か所・SUPPORT 日英を書きました（409567d）。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写しで、フォルダは無い（`locales.json` の `copyOf`）。es-MX・es-ES はアプリの es、pt-PT はアプリの pt-BR の語を引きます。
- **逆翻訳。元を見ない逆翻訳ではありません**: 27 と同じ D2 の R の 3 つの役が、同じ時に読みました。en・pt-BR の役が en-US・pt-BR・pt-PT（足しで読んだ）・審査メモ・SUPPORT en を、de・fr・it・es の役が de-DE・fr-FR・it・es-ES・es-MX を、ko・zh の役が ko・zh-Hans・zh-Hant を読みました。R は ja の元（契約 §7.2 の ja の点、`source-ja/whatsnew.txt`、審査メモの日本語の要約、`docs/SUPPORT.md`）と GLOSSARY を読んだうえで訳し戻しています。ja・source-ja と SUPPORT ja は元の字なので訳し戻していません。
- **判定**: 27 と同じく、逆翻訳を書いた同じ R が行いました（意味と、語と事実。アプリの語は各言語の `Localizable.xcstrings` の字、引用符と丁寧さは GLOSSARY §1、審査メモの手順はコード）。
- **扱い**: D2 の直しの役が決めました（1f08579）。その後の D2 の独立の見直し（下の「D2 の見直しの指摘」）の指摘は、2 回目の直しの役が入れました（ad945b5・dca34a0 とこの節）。
- **判定の後に替えた字の逆翻訳は R の物ではありません**（† の印。26・27 と同じ）。元を見ない 2 回目の逆翻訳はしていません。
- **母語の人の確認ではありません。**

### 結果

| 対象 | 行 | R の判定 | 指摘 | 最後 |
| --- | ---: | --- | --- | --- |
| en-US の新機能の文（en-GB・en-AU・en-CA も） | 4 | ○ 2・nit 2 | P13・P14 | ○（P13・P14 は替えない） |
| de-DE | 4 | ○ 4 | 見直し N3（1 つ目の点） | ○（N3 は直した †） |
| fr-FR（fr-CA も） | 4 | ○ 4 | 見直し N3（1 つ目の点） | ○（N3 は直した †） |
| it | 4 | ○ 4 | 見直し N3（1 つ目の点） | ○（N3 は直した †） |
| es-MX・es-ES | 4・4 | ○ 3・nit 1（それぞれ） | E9 | ○（E9 は直した †） |
| pt-BR | 4 | ○ 2・should 1・nit 1 | P10・P21 | ○（P10 は直した †、P21 は替えない） |
| pt-PT | 4 | ○ 2・should 1・nit 1 | P11 | ○（点 1 は直した †、点 3 は替えない） |
| ko | 4 | ○ 2・should 1・nit 1 | A4・A10 | ○（2 つとも直した †） |
| zh-Hans | 4 | ○ 2・nit 2 | A11・A13 | ○（2 つとも直した †） |
| zh-Hant | 4 | ○ 2・nit 2 | A12・A14 | ○（2 つとも直した †） |
| 訳についての 1 行（10 の訳と en-US） | — | —（1.5.1 と 1 字も同じ。前の判定のまま） | — | ○ |
| 審査メモの 3〜5 行目・13 行目・27 行目 | 5 | ○ 3・should 1・nit 1 | P6（5 行目）・P15（4 行目） | ○（2 つとも直した †） |
| SUPPORT en の新しい節と K-8 の一文（段と箇条ごと） | 21 | ○ 11・指摘のあった段と箇条 10（should 2・nit 3 と、27 の P12 の引用） | P7・P8・P16・P17・P18 | ○（全部直した †） |
| ja・source-ja・SUPPORT ja | — | —（元の字） | 見直し N1（SUPPORT ja） | ○（N1 は直した） |
| **計** | **70** | **○ 44・指摘のあった行 26（× 0）** | **must 0・should 6・nit 11**（R の分。P11 の点 3 は P11 の中、A13・A14 は 27 と同じ項目）と見直しの N1・N3 | **× 0** |

- 数え方: 新機能の文は 11 の組（写しを除く）× 4 点＝44 行、審査メモ 5 行、SUPPORT en は頭の段・「When you change a repeat:」の 8 箇条・「individually」の小見出しの下の 4 箇条・「When a repeat cannot be changed or saved:」の 6 箇条・最後の段・K-8 の一文の 21 です。es-MX と es-ES は別の行に数えました（E9 は 2 行に当たる）。SUPPORT en の指摘のあった 10 の段と箇条は、`git diff` で替わった 10 行と同じです。
- 約束になる字（ほかのサービスの名前・後の版・「必ず」）は、どの訳にも利用者向けの英語にも無い。弱めも無い（「前の回はそのまま」「以降すべて」だけ、は 11 の組ともそのまま残っている）。
- アプリの語（`event.repeat`・`recurrence.futureEvents`・`event.repeat.custom`）は、各言語のアプリの字と同じ字で引用符の中にある（whatsnew16 の `APP_TERMS` の確かめも通る）。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| P6 | should | 審査メモ 5 行目（確かめの手順） | そのとおりにすると止まる所が 3 つ: 題が空だと保存できない（`EventEditorForm.swift` の `.emptyTitle`）、狭い画面では見出しのボタンは「+」だけ（`PageHeaderView.swift`）、「終わり」に 3 times の選びは無く、After を選ぶと回数のステッパーが既定 10・2〜999 で出る（`EventRepeatSection.swift`） | **直した**（R の案のまま）。契約 §7.3 の字も合わせた（dca34a0。契約 §13 の「第 2 版の直し（4）」） |
| P15 | nit | 審査メモ 4 行目 | 「or a number of times」は画面の字が After | **直した**: (Never, On Date, or After a number of times)。審査メモは 3,899 バイト（L-9 3,898） |
| P7 | should | SUPPORT en の「on their own／on its own」 | 27 の P2〜P4 と同じ | **直した**: 小見出しと箇条を individually に |
| P8 | should | SUPPORT en「the repeat rows are shown only」 | 「繰り返しの行だけが出る」とも読める | **直した**: can be seen but not changed |
| P16 | nit | SUPPORT en「the App asks nothing」 | 硬い | **直した**: the App does not ask anything |
| P17 | nit | SUPPORT en の「カスタム」の箇条 | 「these six choices」の 6 つに Never が入るので、後の「one of the six (or “Never”)」が重なる。「from the event you opened on」 | **直した（少し替えて）**: the choices above cannot express・another option in “Repeat” (including “Never”)（アプリの en `event.repeat.note.custom` の語）・onward。ja の同じ重なりは見直しの N1 で直した |
| P18 | nit | SUPPORT en の頭の段と 2 つの箇条 | (it goes on)・a repeat of one event that ends・括弧の離れ | **直した**: (the repeat has no end)・with only one event, ending “On Date”・When you edit a later event of … (for example, change its title) with “This and Future Events” |
| P10 | should | pt-BR の 1 つ目の点「Para o fim」 | 何の終わりか分かりにくく不自然 | **直した**: Em “Fim da repetição”, você pode escolher …（アプリの行の名前で引く） |
| P11 | should（点 3 は nit） | pt-PT の 1 つ目と 3 つ目の点 | 点 1 は P10 と同じ。点 3 の detalhada は「詳しく書かれた」とも読める | **点 1 は直した**（行の名前は pt-PT の店の画面に出るアプリの pt-BR の字）。**点 3 は替えない**（P21 と同じわけ） |
| P13・P14 | nit | en-US の 1 つ目の点「In the event editor」と 3 つ目の点「A detailed repeat」 | 作る画面も入るか、detailed は少し不自然 | **替えない**: en-US は契約 §7.2 の字とバイトまで同じ事を whatsnew16 が見る（本人が承認する字）。event editor は作成のシートも含む呼び方で、意味は通じる。取るならリードが §7.2 と一緒に |
| P21 | nit | pt-BR の 3 つ目の点「detalhada」 | P11 の点 3 と同じ | **替えない**: en-US の点 3 の「A detailed repeat」（契約 §7.2 で固定）と同じ語を残す。意味は通じる |
| E9 | nit | es-MX・es-ES の 1 つ目の点「Para el fin」 | fin を「目的」とも読める | **直した（替えて）**: En “Fin de la repetición”, puede elegir …（R の案の Para el fin de la repetición ではなく、P10 と同じく行の名前で引く形） |
| A4 | should | ko の 2 つ目の点「연 일정」 | 연 が「年」とも読める | **直した**: 열어 둔 일정과 그 이후 일정 |
| A10 | nit | ko の 1 つ目の点「종료는」 | 何の終わりか薄い | **直した**: ‘반복 종료’는 … |
| A11・A12 | nit | zh-Hans・zh-Hant の 1 つ目の点「结束可以选择」 | 「終わり」が主語に立って不自然 | **直した（少し替えて）**: 在“结束重复”里可以选择永不、日期或次数。（前の文の「可以在“重复”里选择」と同じ形。zh-Hant 在「結束重複」裡可以選擇…） |
| A13・A14 | nit | zh-Hans・zh-Hant の 2 つ目の点 | 27 の A13・A14 と同じ | **直した**: 将改为新的重复・將改為新的重複 |

### D2 の見直しの指摘（2026-12-19。D2 の直しの後の独立の見直し）

見直しの役は、直しの後の木（`r16-w-d2` の 1f08579）で lint・`build.py --check`・whatsnew16・Emoji=Yes・16 か国を自分で回し直し、D2 の関門は 4 つとも ○ としました。指摘は must 0・should 3・nit 4 です。

| # | 重さ | 中身 | 扱い |
| --- | --- | --- | --- |
| S1 | should | 審査メモの「What is new in 1.6」の段と en の 6 キーが契約 §7.3・§7.1 の字と違い、whatsnew16 show に「review note: "What is new in 1.6" is not the text of the contract's §7.3」が出る | **直した**（dca34a0。契約 §7.1 の en の 6 キー、§7.3 の段の 2 行と数 3,899・3,898。1.5.1 の契約の「第 3 版の直し（3）」と同じく、作った字に合わせた。リードが取らないならこの commit だけを外せる）。whatsnew16 の固定（`WHATSNEW_SHA256`）と T0 の 2 つの試験の回し直しはリード |
| S2 | should | 逆翻訳と判定の記録が repo に無い（GLOSSARY §12 の頭は「訳し戻しは R が REVIEW.md に書きます」）。R のメモはスクラッチにしか無い | **直した**: この 27・28。R の 3 つのメモと直しの記録は、手元の控えの 2026-12-19 の日付のフォルダへ写した |
| S3 | should | 契約 §7.5（プライバシーポリシー）を読んだ記録が無い | **直した**: 下の「§7.5 の読み」 |
| N1 | nit | `docs/SUPPORT.md` の「カスタム」の箇条の「6 つのどれか（か「しない」）」は、「上の 6 つ」に「しない」が入るので二重に数えている | **直した**: 「ほかの選び（「しない」も含む）を選んで「以降すべて」を押したときだけ」（ad945b5。アプリの `event.repeat.note.custom` の「ほかの選び」、SUPPORT en の「another option in “Repeat” (including “Never”)」とそろう。ja の元の字なので訳し戻しは要らない） |
| N2 | nit | de の `event.error.repeatMonthEndBlocked` の wurde … gelegt と fr の a été placé は「置かれた」の受け身で、置いた人がいるように読める | **直した**（ad945b5。27 の表の N†）: de Dieser Termin fällt auf den letzten Tag eines kürzeren Monats, daher …、fr Cet évènement tombe le dernier jour d’un mois plus court : …（「:」の前の U+00A0 はそのまま）。GLOSSARY 12.1 の 16 行も |
| N3 | nit | de-DE・fr-FR・it の 1 つ目の点の「終わり」が、ほかの 13 の地域と違い行の名前で引く形になっていない（es・pt で不自然として替えた形が残る） | **直した**（ad945b5）: 下の表 |
| N4 | nit | GLOSSARY §12 の「確かめていないこと」の、いちばん長い問いの文の例と「写真の段の de の 4 枚で見る」が古い（写真の段は create-weekly と edit-custom だけで、問いの文も赤い字も写らない） | **直した**（ad945b5）: 今の長さ（問いの文 fr・pt-BR 294 字、赤い字 de 254 字）と、D3 の §9 の字の通しで de・fr の iPhone で見る事。契約 §8.1 にもその通しを足した（dca34a0） |

### 判定の後に替えた字（† は直しの役の逆翻訳）

| ファイル | 前（R が見た字の替わった所） | 後 | 後の逆翻訳 † |
| --- | --- | --- | --- |
| `es-MX`・`es-ES` の 1 行目 | Para el fin, puede elegir | En “Fin de la repetición”, puede elegir | 「繰り返しの終了」で、なし・日付・回数を選べます。 |
| `pt-BR` の 1 行目 | Para o fim, você pode escolher | Em “Fim da repetição”, você pode escolher | 「繰り返しの終了」で、なし・日付・回数を選べます。 |
| `pt-PT` の 1 行目 | Para o fim, pode escolher | Em “Fim da repetição”, pode escolher | 同じ |
| `ko` の 1 行目 | 종료는 | ‘반복 종료’는 | 「繰り返しの終了」は、なし・日付・回数から選べます。 |
| `ko` の 2 行目 | 연 일정과 이후 일정 | 열어 둔 일정과 그 이후 일정 | 繰り返しを変えると、開いておいた予定とその後の予定が新しい繰り返しになり、前の予定はそのままです（このときは「以降すべて」だけを選べます）。 |
| `zh-Hans` の 1・2 行目 | 结束可以选择…・将成为新的重复 | 在“结束重复”里可以选择…・将改为新的重复 | 「繰り返しの終了」で、なし・日付・回数を選べます。／繰り返しを変えると、開いたこの回と以後の予定は新しい繰り返しに変わり、前の予定は変わりません（このときは「以降すべて」だけを選べます）。 |
| `zh-Hant` の 1・2 行目 | 結束可以選擇…・將成為新的重複 | 在「結束重複」裡可以選擇…・將改為新的重複 | zh-Hans と同じ |
| `de-DE` の 1 行目（見直し N3） | Als Ende wählen Sie | Unter „Wiederholung beenden“ wählen Sie | 「繰り返しの終了」で、なし・日付・数を選びます。 |
| `fr-FR` の 1 行目（fr-CA も。見直し N3） | Pour la fin, vous pouvez choisir | Dans « Fin de la répétition », vous pouvez choisir（« » の内側は U+00A0） | 「繰り返しの終了」で、なし・日付・回数を選べます。 |
| `it` の 1 行目（見直し N3） | Per la fine, può scegliere | In “Fine ripetizione”, può scegliere | 「繰り返しの終了」で、なし・日付・回数を選べます。 |
| `review-note.txt` の 4 行目 | (Never, On Date, or a number of times) | (Never, On Date, or After a number of times) | （なし・日付・または After で回数） |
| `review-note.txt` の 5 行目 | tap "+ Event", choose Every Week, then End Repeat with 3 times, and save; the event appears on three weeks | tap "+ Event" (only "+" on a narrow screen), enter a title, choose Every Week for Repeat, choose After for End Repeat and lower the count from 10 to 3 times, then save; the event appears in three consecutive weeks | 確かめ方:「+ Event」（狭い画面では「+」だけ）を押し、題を入れ、Repeat で Every Week を選び、End Repeat で After を選んで回数を 10 から 3 に下げ、保存します。予定は、このアプリと「カレンダー」のアプリで、続く 3 つの週に出ます。 |
| `SUPPORT.en.md` | 上の P7・P8・P16〜P18 と、`event.error.repeatChanged` の引用（27 の P12） | 上の表の字 | 替えた所はどれも、`docs/SUPPORT.md` の同じ所の字と同じ中身（直しの役が文ごとに照らした） |

- de-DE の 1 つ目の点は、前の文の「Unter „Wiederholen“ … wählen Sie」と同じ形が 2 つ続く。意味は ja どおり。
- 16 の地域とも、1 つ目の点の「終わり」は、その言語のアプリの行の名前で引く形（ja「終わりは」、en-US「End Repeat offers」）にそろった。

### §7.5 の読み（プライバシーポリシー。0m-27）

`docs/PRIVACY.md` §3 の「何に使うか」の 3 つ目の点（あなたが長押しや「＋予定」で作った予定を、あなたが選んだカレンダーに保存するため）と 5 つ目の点（あなたが編集・削除した予定を反映するため）に入る。1.6 で書く繰り返しの規則は、作成と編集の保存で書く予定の一部で、途中の回の分け書き（案 S: 前の系列を終わらせ、後の回を新しい系列に書く）も、後の回を消すのも、本人が保存した時だけ起きる。「あなたが操作していないときに、勝手に予定を作ったり変えたりすることもありません」も成り立つ。**替えない。本人の言葉は要らない**（契約 §7.5・0m-27）。契約は「D2 で R が読み」と書くが、R の 3 つの役は読んでいない（記録が無かった。見直しの S3）。D2 の見直しの役と 2 回目の直しの役がそれぞれ読み、読みは同じでした。

### 機械で照らしたこと

- 審査メモ: 3,899 バイト（最後の改行を除くと 3,898。L-9 はこちらを数える）、上限 4,000。"What is new in 1.6" は 1 行、"What is new in 1.5.1" は 0 行。
- 店の文の Emoji=Yes の字: Unicode の `emoji-data-16.0.txt`（asc16 の物。sha256 f1365a5173eee18e1f98b240cdc492e84a25f1ce7e0c9d1094eb29c41a22696a、Emoji の性質の符号位置 1,431）で、16 ロケールが Connect に入れる全部の欄の文（写しは元のフォルダから）・source-ja の新機能の文・審査メモの 112 の読み（84 のファイル）を見て、拒まれる字（Emoji=Yes。ただし ASCII の # * 0-9 は除く。↶・FE0E/FE0F・ゼロ幅・BOM・U+20E3・U+1F000 以上・私用領域・制御文字も）は **0**。ASCII の数字も数えると 235（前の版から Connect が受けている数字だけ）。
- 新機能の文: **16 の地域**（ja・en-US・en-GB・en-AU・en-CA・zh-Hans・zh-Hant・ko・fr-FR・fr-CA・de-DE・it・pt-BR・es-MX・es-ES・pt-PT）とも 4 つの点、ja 以外の最後は AI の訳の断り。字数は fr-FR・fr-CA 1,093、de-DE 1,047、it 986 など（上限 4,000）。
- whatsnew16 show（asc16。読むだけ）: 点の数・アプリの語・拒まれる字・1.5.1 の文が残っていない事・説明文などを替えていない事・ja と en-US の点が契約 §7.2 と同じ事・審査メモの段と要約が契約 §7.3 と同じ事は全部通る。残る問題は、固定の値（`WHATSNEW_SHA256`）がまだ空な事から来る 13 行だけ（D2 の字を固定するのはリード）。
- 足した行に、手元の道・名前・ほかのサービスの名前は無い。

### リードが決める物

- P13・P14・P21・P11 の点 3（en-US・pt-BR・pt-PT の点 1・点 3 の言い方。取るなら契約 §7.2 と一緒に）と、27 の E3（de・fr・it・es の「細かい」）。どれも意味は通じる。
- 契約の commit（dca34a0）を取るか。取るなら、その commit 以後の字で `whatsnew16.py pins` を取り直して `WHATSNEW_SHA256` を固定し、T0 の 2 つの試験を回し直して、whatsnew16 show が AGREE になる事を見る。

## 29. 1.6.1 の店と SUPPORT の文（新機能の文・審査メモの 1.6.1 の段・SUPPORT 日英、2026-12-22）

元は契約 [R1_6_1_CONTRACT.md](../R1_6_1_CONTRACT.md) の §7.2〜§7.4 です。替わった文は 3 つの所にあります。(1) 新機能の文の 3 つの点（`docs/store/<言語>/whatsnew.txt` の 13 のファイル。en-GB・en-AU・en-CA は en-US、fr-CA は fr-FR の写し）。(2) 審査メモの「What is new in 1.6.1」の 3 行と日本語の要約（`docs/store/review-note.txt`、3,989 バイト）。(3) SUPPORT 日英の新しい節「予定の日にちと時刻を変えるには？」／「How do I change an event's date and time?」（指で動かす節の後、繰り返しの節の前）。1.6.1 はアプリの文を足しません（契約 §7.1、新しいキー 0）。

- **訳と読みは同じ役です**: D2 の役が 13 のファイル・審査メモ・SUPPORT 日英を書き（bc12daa）、同じ役が逆翻訳と判定をしました。**元を見ない逆翻訳ではありません。母語の人の確認でもありません。** 27・28 のような別の R の読みは、まだありません（リードが要ると決めたら D3 の前に）。→ その後、別の役が元を見ないで逆翻訳しました（下の「元を見ない逆翻訳」。2026-12-22 10 時台 JST、× 0）。この段の上の字は D2 の役の時のままです。
- **訳についての 1 行**（12 の訳と en-US の最後の行）は 1.6 と 1 字も同じです（前の判定のまま）。
- **機械の確かめ**: `whatsnew161.py show`（D2 の木で AGREE。13 のファイルが契約 §7.2 と、店の 16 か国の決まりと、アプリの語の引用 `APP_TERMS` と合う）、`web161_support.py --check`（SUPPORT 日英とも、新しい節が 1 つだけで、ほかの節は 1 字も変わらない）、試しの手元の写しでの `--write`（`app/support.html` と `app/en/support.html` だけが 24 行ずつ増え、変わらない節は 32・33 とも描き直しで同じ）。

### 結果

| 対象 | 行 | 判定 | 指摘 | 最後 |
| --- | ---: | --- | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | 3 | ○ 3 | — | ○ |
| de-DE | 3 | ○ 3 | — | ○ |
| fr-FR（fr-CA も） | 3 | ○ 2・nit 1 | F1 | ○（F1 は替えない） |
| it | 3 | ○ 2・nit 1 | I1 | ○（I1 は替えない） |
| es-MX・es-ES | 3・3 | ○ 3（それぞれ） | — | ○ |
| pt-BR・pt-PT | 3・3 | ○ 3（それぞれ） | — | ○ |
| ko | 3 | ○ 3 | — | ○ |
| zh-Hans・zh-Hant | 3・3 | ○ 3（それぞれ） | — | ○ |
| 審査メモの 1.6.1 の段（3 行） | 3 | ○ 1・nit 1・確かめ待ち 1 | R1・R2 | ○（R1 は替えない、R2 は関門 18 の後） |
| SUPPORT en の新しい節（頭の段と 3 つの小見出しの箇条） | 14 | ○ 14 | — | ○ |
| ja・source-ja・SUPPORT ja・審査メモの日本語の要約 | — | —（元の字） | — | ○ |
| **計** | **50** | **○ 47・nit 2・確かめ待ち 1（× 0）** | **must 0・should 0・nit 3**（F1・I1・R1）と R2 | **× 0** |

- 数え方: 新機能の文は 11 の組（写しを除く）× 3 点＝33 行、審査メモ 3 行、SUPPORT en は頭の段 1・「Opening and closing」の 6 箇条・「When the end is before the start」の 2 箇条・「All-day, the week start and repeats」の 5 箇条＝14。
- 逆翻訳（どの組も同じ意味に戻る）: 点 1「予定を作る画面と直す画面の『開始』『終了』の行が、純正の『カレンダー』と同じように動く。日にちか時刻を押すと、その行のすぐ下に暦か時刻の輪が開く。ほかのボタンを押すとそちらに替わり、同じボタンをもう一度押すと閉じる。分は今までどおり 1 分ずつ。繰り返しの『終わり』の日付も同じように選ぶ」。点 2「終わりが始まりより前なら、『終了』の日にちと時刻に線が引かれる。そのまま『保存』を押すと赤い字のお知らせが出て、保存されない」。点 3「暦は、設定の『週の始まり』のとおりに週を始める。『終日』は『終了』の下に移った」。
- アプリの語（「開始」「終了」「終日」「終わり」「保存」「週の始まり」）は、各言語のアプリの字と同じ字で引用符の中にあります（whatsnew161 の `APP_TERMS` の確かめも通る）。pt-PT の「Salvar」は、1.6 と同じく pt-PT の店の画面に出るアプリの pt-BR の字です。
- 約束になる字（ほかのサービスの名前・後の版・「必ず」）は、どの訳にも利用者向けの英語にもありません。純正の「カレンダー」と「同じ形」と言うのは日にちと時刻の行の開き方だけで、分の刻み（1 分ずつ）は今までどおりと、どの組も書いています。

### 指摘と扱い

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| F1 | nit | fr-FR の 1 つ目の点「Si vous touchez de nouveau le même bouton, il se referme.」 | il は文の形では「ボタン」を指し、「ボタンが閉じる」とも読める | **替えない**: 前の文の「un calendrier ou une roue」と「ouvrir」から、閉じるのは開いた物と読める。替えると契約 §7.2 の写しと whatsnew161 の固定（PIN_COMMIT）を作り直すことになるため、nit では替えない |
| I1 | nit | it の 1 つ目の点「… lo stesso pulsante, si chiude.」 | F1 と同じ（主語が書かれていない） | **替えない**: F1 と同じ |
| R1 | nit | 審査メモ 2 行目「one these choices cannot express」 | 関係詞を省いた形で、少し詰まって読める | **替えない**: 文として正しく、1.6 の段の短い形と同じ |
| R2 | 確かめ待ち | 審査メモ 1 行目「(Calendar uses 5)」 | 純正の「カレンダー」の分の刻みが 5 分であることは、契約の関門 18（27.3 の純正の「カレンダー」の形）で、まだ確かめていない | **D3 の前に**: 関門 18 で 5 分と確かめたら残す。違えば括弧を消す（審査メモだけの直し。新機能の文と SUPPORT は純正の刻みを書いていない） |

- SUPPORT 日英の新しい節は、契約 §7.4 の項目（押すと下に開く・1 つだけ・同じボタンで閉じる・分は 1 分ずつ・線と保存の赤い字・終日の行の名前と並び・週の始まり・繰り返しの「終わり」の日付も同じ）を全部持ちます。ほかに、契約 §0.2・§3 のふるまいから、「開始」を動かすと長さを保つ、回さずに閉じても変わらない、iPad のカードと iPhone の横、押せない時、大きな字の 5 つを書きました。日英で箇条の数と順がそろっています。赤い字の 2 つの文は、アプリの ja・en の字と同じです。§7.4 の 2 つ目（「予定を繰り返すには？」の日付の選び方の字）は、今の節が「日付」の行の押し方を書いていないため、替えていません。
- 既にある節の字は 1 字も替えていません（web161_support の確かめ）。

### 元を見ない逆翻訳（2026-12-22 10 時台 JST）

契約 §7.2 の「元を見ない逆翻訳と判定（R）」の分です。上の判定は D2 の役が自分でした物なので、別の役が読みました。

- **だれ**: リードの Workflow の、V の push の前の見直しの直しの役（D2 の文を書いた役とも、上の判定をした役とも別。母語の人ではありません）。
- **読んだ物**: 10 の訳と en-US の `whatsnew.txt`（この枝の 3f76885 の字）、`docs/store/review-note.txt`、SUPPORT en の新しい節（`git diff dfe2620 3f76885 -- docs/SUPPORT.en.md`）。
- **逆翻訳を書き終えるまで読まなかった物**: `ja`・`source-ja` の `whatsnew.txt`、SUPPORT ja、契約 §7.2・§7.3 の D2 の字、この §29 の上の部分。書き終えた 10:34 JST に写しの sha256 を取り（`516de653…`。手元の控えの場所の 2026-12-22 のフォルダ `r161-d2-blind`）、その後に元と比べました。
- **元を見ない形の限り**（隠せなかった物）: 1.6.1 の中身は、記録と契約 §7.2 の【見込み】の 3 点で知っていました。`locales.json` の ja の `whatsnewSource` の注（D2 の役の一行の要約）と、審査メモの末尾の「日本語の要約」（審査メモの一部）は、逆翻訳の前に目に入りました。だから「中身を知らない人の逆翻訳」ではなく、「元の字を見ない逆翻訳」です。字に忠実に戻すため、直訳に近い日本語で書きました。
- **判定**: 同じ役が、書き終えた逆翻訳を元（`source-ja/whatsnew.txt`、SUPPORT ja の新しい節。審査メモは英語が元なので、契約 §7.3 の塊とアプリのふるまい）と比べました。

| 対象 | 行 | 判定 | 指摘 |
| --- | ---: | --- | --- |
| en-US（en-GB・en-AU・en-CA も） | 3 | ○ 3 | — |
| de-DE | 3 | ○ 3 | — |
| fr-FR（fr-CA も） | 3 | ○ 2・nit 1 | F1（上と同じ所を、元を見ないで見つけた） |
| it | 3 | ○ 3 | —（上の I1 は、この読みでは「開いた物が閉じる」と読めた） |
| es-ES・es-MX | 3・3 | ○ 3（それぞれ） | — |
| pt-BR・pt-PT | 3・3 | ○ 3（それぞれ） | — |
| ko | 3 | ○ 3 | — |
| zh-Hans・zh-Hant | 3・3 | ○ 3（それぞれ） | — |
| 審査メモの 1.6.1 の段（3 行） | 3 | ○ 2・nit 1 | R3 |
| SUPPORT en の新しい節（頭の段と 3 つの小見出しの箇条） | 14 | ○ 14 | — |
| **計** | **50** | **○ 48・nit 2（× 0）** | **must 0・should 0・nit 2**（F1・R3） |

- 戻った意味: どの組も、点 1（作る画面と直す画面の「開始」「終了」が純正の「カレンダー」と同じ形、押すと行のすぐ下に暦か時刻の輪、ほかのボタンで切り替わり同じボタンで閉じる、分は今までどおり 1 分ずつ、繰り返しの「終わり」の日付も同じ）、点 2（終わりが始まりより前なら「終了」に取り消し線、そのまま「保存」で赤い字のお知らせ、保存しない）、点 3（暦の週の始まりが設定の「週の始まり」に合う、「終日」は「終了」の下）に戻りました。足した意味・落ちた意味・約束になる字はありません。
- 元と言い方が違うだけの所（意味は同じ。替えない）: en-US は 2 つの画面を「the event editor」の 1 語で言う。de-DE は閉じる物を「die Auswahl」（選ぶ物）と言う。pt-BR・pt-PT は「fecha o que estiver aberto」（開いている物が閉じる）と言う。zh-Hans・zh-Hant の点 1 は「与…一样」で、「動く」の語が無い（元の「同じ形にしました」と同じ詰め方）。ko の点 2 は「終了を開始より前にすると」で、元と同じ形。
- 審査メモの R2（「(Calendar uses 5)」）: リードの関門 18 の資料（27.3、iPhone・iPad、ja・en とも純正の輪は 5 分ずつ。控えの場所の 2026-12-22 のフォルダ `gate18`）と合うので、替えません。
- 母語の人の確認ではありません。

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| F1 | nit | fr-FR の 1 つ目の点「…le même bouton, il se referme.」 | 直訳は「同じボタンにもう一度触れると、それ（ボタン）が閉じる」。前の文の主語「l'affichage」を指すとも読め、閉じる物が字の上で決まらない | **替えない**（上の F1 と同じ。意味は前の文から読める） |
| R3 | nit | 審査メモ 1 行目「the calendar's week start follows Settings > Week Starts On」 | 同じメモに iOS の設定の道（「Settings > Apps > Tegaki > Language」）とアプリの設定の道（「Settings > Input」「Settings > Purchase」など）が同じ形で並び、この道がどちらか字の上では分からない（「the app's Settings > Week Starts On」なら分かる） | **替えない**: 審査メモは契約 §7.3 の字と `whatsnew161` の固定に結ばれ、本人の承認（D3 の確認ページ）の前の文で、nit のために作り直さない。リードが替えると決めたら、D3 の前に契約 §7.3 と審査メモと固定を一緒に替える |

### 第 7 版のコードとの見比べ（2026-12-23 07 時台 JST）

上の 2 つの読みは、D1 のコード（0405944）の時の字についての物です。その後、V の run の止め（記録 `docs/R1_6_1.md` の L18）の手当てでコードが替わり、確かめる候補は 4b46e2a（契約の第 7 版）になりました。そこで、契約の第 9 版の字を（作った時は第 8 版と書いて）入れ直す時に、同じ字を 4b46e2a のコードと 1 つずつ見比べました。

- **だれ**: リードの Workflow の、D2 の字の作り直しの役（文を書いた役とも、上の 2 つの読みをした役とも別。訳の読み直しはしていない。母語の人ではありません）。
- **読んだ物**: 新機能の文の 3 つの点（ja・en-US）、審査メモの 1.6.1 の段と日本語の要約、SUPPORT 日英の新しい節と、`EventDateRows.swift`・`EventEditorSheet.swift`・`EventEditorForm.swift`・`EventRepeatSection.swift`。ほかの 10 の訳は、上の逆翻訳で同じ意味に戻った物なので、元の 3 点の結果をそのまま使います。
- **結果**: × 0・替えた字 0・nit 2（C1・C2。下の表）。字は上の読みの時と 1 バイトも同じです。
- **第 7 版のコードで替わったふるまい**は 1 つだけです: 開いた暦や輪のすぐ下の行が見える所に入るまで、開いてから約 2 秒の間、カードの中を送り直します（指で送る・値を替える・キーボードが出ると、そこで止まります）。文が書いているのは「開いた暦や輪と、そのすぐ下の行が見えるように、カードの中が動きます」までで、送り直しで確かになった側の事なので、食い違いません。iPhone を横にした時の「暦の上の端から見える」の送りは 1 回のままです。

| 文の中身 | コードの所 | 判定 |
| --- | --- | --- |
| 押すと行のすぐ下に開く・ほかのボタンで切り替わる・同じボタンで閉じる・いつも 1 つだけ（繰り返しの「日付」も） | `EventDateField.next`、シートの 1 つの `openField` | ○ |
| 日を選んでも暦は開いたまま | 日の値を書く所は `openField` に触れない | ○ |
| 分は 1 分ずつ。回さずに閉じれば時刻は変わらない（9:07） | `EventTimeWheel.minuteInterval` は 1、値を書くのは `.valueChanged` だけ | ○ |
| 「開始」を動かすと「終了」が同じ長さで付いて来る | `setStartDay`・`setStartTime` → `setStart` | ○（C1） |
| 終わりが前（時刻つきは同じ時刻も）なら「終了」の 2 つのボタンに線。直さない | `endIsBeforeStart`、`EventDatePill.isStruck` | ○ |
| そのまま「保存」で、開いた物が閉じ、赤い字が見える所に出て、保存しない | `draft` の拒み → `.refused` → 赤い字へ送る（題が空の時は題の赤い字が先。審査メモの手順は題を入れさせている） | ○ |
| 「終日」は「終了」の下。行の名前はそのまま。オンで時刻の輪が閉じる | `dateSection` の並び、`.allDay(true)` は輪だけを閉じる | ○ |
| 暦の週の始まりは設定に合う | `WeekStartChoice.pickerCalendar` | ○ |
| 変更できない予定・保存している間は押せない | `fieldsDisabled` | ○ |
| iPad のカードの中が動く・iPhone の横は暦の上の端から | `EventDateField.scrollTarget`、`EventDateSettle` | ○（C2） |
| 大きな字では 2 段か縦に並ぶ。2 つの行は同じ並び方 | `EventDateRow` の `ViewThatFits` の 3 つの形 | ○（入る間は 1 行のまま。字を大きくしていくと 2 段、縦の順） |

| # | 重さ | 所 | 中身 | 扱い |
| --- | --- | --- | --- | --- |
| C1 | nit | SUPPORT 日英「終わりが始まりより前のとき」の 2 つ目の箇条 | 線が付いている間に「開始」を動かすと、線が消えるだけでなく、「終了」は開始の 1 時間後（終日は同じ日）になる（契約 §3.1 の 15 の決め）。文は線が消える事だけを書いている | **替えない**: 書いてある事は正しい。足すなら「（このとき「終了」は、開始の 1 時間後になります）」の 1 文で、リードが決める |
| C2 | nit | SUPPORT 日英「開くとき・閉じるとき」の iPad の箇条 | 「そのすぐ下の行が見えるように」は「開始」「終了」の時の動きで、繰り返しの「日付」の暦では、開いた暦そのものが見える所まで動く | **替えない**: 一般の説明として足りる |

- 上の 2 つの読みの中の commit の名（bc12daa・3f76885・49a5d29）は、手元の枝 `r161-w-d2` の物で、GitHub にはありません。同じ字を、4b46e2a の上に、件名の同じ commit で入れ直しました（それぞれの説明の「cherry picked from commit」の行に、元の名があります）。

---

## 31. 1.8 のアプリの文（カード・終日の欄・ページの呼び方の 54 キー、2026-12-23）

元は契約 [R1_8_CONTRACT.md](../R1_8_CONTRACT.md) §7.1（0r-43）・§3.11・§5.4（0r-82）で、語は [GLOSSARY.md](GLOSSARY.md) §14 です。節の番号は、29 が 1.6.1（枝 `r161-w-d2v`）、30 が 1.7（[REVIEW_1_7.md](REVIEW_1_7.md) の頭の注）の物なので 31 にしました。

> **元を見ない逆翻訳は、別の役が行いました（31.13。× 0・△ 13、替えた訳は無い）。** 31.2〜31.9 の逆翻訳は、訳を書いた同じ役 X が書いた物です。訳だけを並べ替えた紙（キー・ja・en の無い物）から訳し戻しましたが、X は元の日本語を先に読んでいるので「元を見ない」とは言えません。判定も同じ役です。ずれを見落としている事があります。**母語の人の確認でもありません。**

- **何を**: 9a2fc98 にある新しい 50 キー（`card.*` 47 行・`card.previous.event`・`card.next.event`・`allday.bar.action.content`。複数形の組 7 つ）の 8 言語の訳＝400 行と、`StrokeBudget.pageLabel` の 4 つの新しいキー（`kit.budget.page.weekBand`・`dayBand`・`dayCard`・`eventCard`）の 10 言語の字。表では複数形の組を 1 行にしたので 47 行です。
- **枝**: `r18-w-xt`（9a2fc98 から。手元だけ）。commit 3092411（50 キー）・13fe939（`pageLabel`）・cb911bc（de の 2 つ。31.10 の 1）。
- **まだの物**: 1.8 の D2 で役 B（`band.*`）・Y（`day.spoken.*`）が足すキーは、この節に入っていません。足した後に、同じ形で書き足します。役 S・F が後から足した 8 キーは 31.14 です。
- **en で替えた字は 2 つ**（役 D が書いた字。ja と jaSha1 は同じ）: `card.toDayPage` のアポストロフィを ’ に（lint では見つからない。アプリの en はどれも ’）。`card.source.band` を All-Day Row から **All-Day Area** に（SUPPORT.en と GLOSSARY §9 の語。`pageLabel` の契約の字も All-day area）。
- **Apple の字**: 手元の iOS 27.2 のシミュレータに入っている字の表（カレンダー・マップ・共通の部品）から読みました（ウェブは読んでいない）。使ったのは「前・後」「予定の時刻」「マップで開く」「今」「終了」「テキストをコピー」「書類」「目次」です。アプリに今ある語と違う所は、アプリの語にそろえました（予定 = 日程・行程・일정・évènement・Termin・evento など）。
- **lint**（`tools/l10n/lint.py`、全部の検査）: L-1〜L-14 ok。L-2 697 キー（643 ＋ 50 ＋ 4）、L-4 31 組（24 ＋ 7）、L-6 6,102 訳、L-8 790 か所・697 キー。

### 31.1 ja・en・引数・使う所

| キー | 元 | ja | en | 引数 | 使う所 |
| --- | --- | --- | --- | --- | --- |
| `allday.bar.action.content` | app-P | この予定の中身 | Event Contents | — | `Views/BandBarSpoken.swift` |
| `card.alarm.after` | app-D | %@後 | %@ after | 数 | `Views/Card/EventCardView.swift` |
| `card.alarm.atStart` | app-D | 開始時刻 | At start time | — | `Views/Card/EventCardView.swift` |
| `card.alarm.before` | app-D | %@前 | %@ before | 数 | `Views/Card/EventCardView.swift` |
| `card.chip.documents`（.one・.other） | app-D | 書類 %@ | one: %@ document ／ other: %@ documents | 数 | `Views/Card/DayCardView.swift` |
| `card.chip.done` | app-D | 済み | Done | — | `Views/Card/EventCardView.swift` |
| `card.chip.events`（.one・.other） | app-D | 予定 %@ | one: %@ event ／ other: %@ events | 数 | `Views/Card/DayCardView.swift` |
| `card.chip.ink` | app-D | 手書き | Handwriting | — | `Views/Card/DayCardView.swift` |
| `card.chip.labels`（.one・.other） | app-D | 札 %@ | one: %@ label ／ other: %@ labels | 数 | `Views/Card/DayCardView.swift` |
| `card.chip.now` | app-D | 今 | Now | — | `Views/Card/EventCardView.swift` |
| `card.chip.photos`（.one・.other） | app-D | 写真 %@ | one: %@ photo ／ other: %@ photos | 数 | `Views/Card/DayCardView.swift` |
| `card.contents` | app-D | 目次 | Contents | — | `Views/Card/CardMemoReader.swift` |
| `card.copyText` | app-D | 文をコピー | Copy Text | — | `Views/Card/CardMemoReader.swift` |
| `card.margin` | app-D | 余白 | Margin | — | `Views/Card/DayCardView.swift`・`Views/Card/EventCardView.swift` |
| `card.memo.characters`（.one・.other） | app-D | メモ %@ 字 | one: Notes: %@ character ／ other: Notes: %@ characters | 字数 | `Views/Card/EventCardView.swift` |
| `card.memo.chip` | app-D | %1$@・%2$@ | %1$@ · %2$@ | 字数・分 | `Views/Card/EventCardView.swift` |
| `card.memo.minutes`（.one・.other） | app-D | 約 %@ 分 | about %@ min | 分 | `Views/Card/EventCardView.swift` |
| `card.nearby` | app-D | そばに書いたこと | Written Nearby | — | `Views/Card/EventCardView.swift` |
| `card.next.event` | app-F | 次の予定 | Next Event | — | `Views/Card/FlipCardHost.swift` |
| `card.nowHere` | app-D | いまここ | Here Now | — | `Views/Card/CardMemoReader.swift` |
| `card.open` | app-D | 開く › | Open › | — | `Views/Card/DayCardView.swift` |
| `card.openInMaps` | app-D | マップで開く | Open in Maps | — | `Views/Card/CardMapView.swift` |
| `card.otherPages` | app-D | ほかのページに書いたこと | Written on Other Pages | — | `Views/Card/DayCardView.swift` |
| `card.position` | app-D | %1$@ / %2$@ | %1$@ of %2$@ | 数・数 | `Views/Card/EventCardView.swift` |
| `card.previous.event` | app-F | 前の予定 | Previous Event | — | `Views/Card/FlipCardHost.swift` |
| `card.readingTime`（.one・.other） | app-D | 約 %@ 分で読めます | one: About %@ minute to read ／ other: About %@ minutes to read | 分 | `Views/Card/DayCardView.swift` |
| `card.section.details` | app-D | 詳しく | Details | — | `Views/Card/EventCardView.swift` |
| `card.section.documents` | app-D | 書類 | Documents | — | `Views/Card/CardItemsSection.swift` |
| `card.section.events` | app-D | 予定 | Events | — | `Views/Card/DayCardView.swift` |
| `card.section.labels` | app-D | 文字の札 | Text Labels | — | `Views/Card/CardItemsSection.swift` |
| `card.section.photos` | app-D | 写真 | Photos | — | `Views/Card/CardItemsSection.swift` |
| `card.showAllEvents` | app-D | 押すと全部の予定を広げます | Tap to show every event | — | `Views/Card/DayCardView.swift` |
| `card.showOnPaper` | app-D | 紙の上で見る | Show on the Paper | — | `Views/Card/CardItemsSection.swift` |
| `card.showSource` | app-D | 元のページで見る | Show on Its Page | — | `Views/Card/CardInkSection.swift` |
| `card.source.band` | app-D | 終日の欄 | All-Day Area | — | `Views/Card/CardItemsSection.swift` |
| `card.source.day` | app-D | 日のページ | Day Page | — | `Views/Card/CardItemsSection.swift` |
| `card.source.margin` | app-D | カードの余白 | Card Margin | — | `Views/Card/CardItemsSection.swift` |
| `card.source.month` | app-D | 月のページ | Month Page | — | `Views/Card/CardItemsSection.swift` |
| `card.source.week` | app-D | 週のページ | Week Page | — | `Views/Card/CardItemsSection.swift` |
| `card.source.year` | app-D | 年のページ | Year Page | — | `Views/Card/CardItemsSection.swift` |
| `card.thisPage` | app-D | このページ | This Page | — | `Views/Card/DayCardView.swift` |
| `card.toDayPage` | app-D | この日のページへ | Go to This Day’s Page | — | `Views/Card/DayCardView.swift` |
| `card.unlinked` | app-D | 結び先の無い手書き | Handwriting Without an Event | — | `Views/Card/DayCardView.swift` |
| `kit.budget.page.weekBand` | kit-K | 週の終日の欄（%@） | All-day area of the week page (%@) | 週の範囲 | `InkModel/StrokeBudget.swift` |
| `kit.budget.page.dayBand` | kit-K | 日の終日の欄（%@） | All-day area of the day page (%@) | 日付 | `InkModel/StrokeBudget.swift` |
| `kit.budget.page.dayCard` | kit-K | 日のカードの余白（%@） | Margin of the day card (%@) | 日付 | `InkModel/StrokeBudget.swift` |
| `kit.budget.page.eventCard` | kit-K | 予定のカードの余白 | Margin of an event card | — | `InkModel/StrokeBudget.swift` |

### 31.2 zh-Hans

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | 此日程的内容 | この予定の内容 | ○ |
| `card.alarm.after` | %@后 | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | 日程开始时 | 予定が始まる時 | ○（iOS のカレンダーの字） |
| `card.alarm.before` | %@前 | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | %@ 份文稿 | 書類 %@ 通 | ○ |
| `card.chip.done` | 已结束 | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | %@ 个日程 | 予定 %@ 個 | ○ |
| `card.chip.ink` | 手写内容 | 手書き | ○ |
| `card.chip.labels`（.one・.other） | %@ 个标签 | ラベル %@ 個 | ○ |
| `card.chip.now` | 现在 | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | %@ 张照片 | 写真 %@ 枚 | ○ |
| `card.contents` | 目录 | 目次 | ○ |
| `card.copyText` | 拷贝文本 | 文をコピー | ○（iOS の字） |
| `card.margin` | 空白处 | 余白（空いている所） | ○ |
| `card.memo.characters`（.one・.other） | 备注 %@ 字 | メモ %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | 约 %@ 分钟 | 約 %@ 分 | ○ |
| `card.nearby` | 写在旁边的内容 | そばに書いた内容 | ○ |
| `card.next.event` | 下一个日程 | 次の予定 | ○ |
| `card.nowHere` | 现在到这里 | 今ここまで来ている | ○（話の進みの印として自然な形（「今ここまで」）） |
| `card.open` | 打开 › | 開く › | ○ |
| `card.openInMaps` | 在“地图”中打开 | 「マップ」で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | 写在其他页面的内容 | ほかのページに書いた内容 | ○ |
| `card.position` | %1$@ / %2$@ | %1$@ / %2$@ | ○ |
| `card.previous.event` | 上一个日程 | 1 つ前の予定 | ○ |
| `card.readingTime`（.one・.other） | 阅读约需 %@ 分钟 | 読むのに約 %@ 分かかる | ○ |
| `card.section.details` | 详细信息 | 詳しい情報 | ○ |
| `card.section.documents` | 文稿 | 書類 | ○ |
| `card.section.events` | 日程 | 予定 | ○ |
| `card.section.labels` | 文字标签 | 文字のラベル | ○ |
| `card.section.photos` | 照片 | 写真 | ○ |
| `card.showAllEvents` | 轻点可展开全部日程 | 軽く押すと全部の予定を広げられます | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | 在纸上查看 | 紙の上で見る | ○ |
| `card.showSource` | 在原页面中查看 | 元のページで見る | ○ |
| `card.source.band` | 全天栏 | 終日の欄 | ○ |
| `card.source.day` | 日页面 | 日のページ | ○ |
| `card.source.margin` | 卡片空白处 | カードの余白 | ○ |
| `card.source.month` | 月页面 | 月のページ | ○ |
| `card.source.week` | 周页面 | 週のページ | ○ |
| `card.source.year` | 年页面 | 年のページ | ○ |
| `card.thisPage` | 此页面 | このページ | ○ |
| `card.toDayPage` | 前往当天页面 | その日のページへ行く | ○ |
| `card.unlinked` | 没有关联日程的手写内容 | 結び付いた予定の無い手書き | ○ |
| `kit.budget.page.weekBand` | 周页面的全天栏（%@） | 週のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayBand` | 日页面的全天栏（%@） | 日のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayCard` | 日卡片的空白处（%@） | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | 日程卡片的空白处 | 予定のカードの余白 | ○ |

### 31.3 zh-Hant

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | 此行程的內容 | この予定の内容 | ○ |
| `card.alarm.after` | %@後 | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | 行程開始時 | 予定が始まる時 | ○（iOS の字（行程的發生時間）より短い「予定が始まる時」） |
| `card.alarm.before` | %@前 | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | %@ 份文件 | 書類 %@ 通 | ○ |
| `card.chip.done` | 已結束 | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | %@ 個行程 | 予定 %@ 個 | ○ |
| `card.chip.ink` | 手寫內容 | 手書き | ○ |
| `card.chip.labels`（.one・.other） | %@ 個標籤 | ラベル %@ 個 | ○ |
| `card.chip.now` | 現在 | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | %@ 張照片 | 写真 %@ 枚 | ○ |
| `card.contents` | 目錄 | 目次 | ○ |
| `card.copyText` | 拷貝文字 | 文字をコピー | ○（iOS の字） |
| `card.margin` | 空白處 | 余白（空いている所） | ○ |
| `card.memo.characters`（.one・.other） | 備註 %@ 字 | メモ %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | 約 %@ 分鐘 | 約 %@ 分 | ○ |
| `card.nearby` | 寫在旁邊的內容 | そばに書いた内容 | ○ |
| `card.next.event` | 下一個行程 | 次の予定 | ○ |
| `card.nowHere` | 現在到這裡 | 今ここまで来ている | ○（話の進みの印として自然な形（「今ここまで」）） |
| `card.open` | 打開 › | 開く › | ○ |
| `card.openInMaps` | 在「地圖」中打開 | 「マップ」で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | 寫在其他頁面的內容 | ほかのページに書いた内容 | ○ |
| `card.position` | %1$@ / %2$@ | %1$@ / %2$@ | ○ |
| `card.previous.event` | 上一個行程 | 1 つ前の予定 | ○ |
| `card.readingTime`（.one・.other） | 閱讀約需 %@ 分鐘 | 読むのに約 %@ 分かかる | ○ |
| `card.section.details` | 詳細資訊 | 詳しい情報 | ○ |
| `card.section.documents` | 文件 | 書類 | ○ |
| `card.section.events` | 行程 | 予定 | ○ |
| `card.section.labels` | 文字標籤 | 文字のラベル | ○ |
| `card.section.photos` | 照片 | 写真 | ○ |
| `card.showAllEvents` | 點一下可展開全部行程 | 1 回押すと全部の予定を広げられます | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | 在紙上檢視 | 紙の上で見る | ○ |
| `card.showSource` | 在原頁面中檢視 | 元のページで見る | ○ |
| `card.source.band` | 整天欄 | 終日の欄 | ○ |
| `card.source.day` | 日頁面 | 日のページ | ○ |
| `card.source.margin` | 卡片空白處 | カードの余白 | ○ |
| `card.source.month` | 月頁面 | 月のページ | ○ |
| `card.source.week` | 週頁面 | 週のページ | ○ |
| `card.source.year` | 年頁面 | 年のページ | ○ |
| `card.thisPage` | 此頁面 | このページ | ○ |
| `card.toDayPage` | 前往當天頁面 | その日のページへ行く | ○ |
| `card.unlinked` | 沒有關聯行程的手寫內容 | 結び付いた予定の無い手書き | ○ |
| `kit.budget.page.weekBand` | 週頁面的整天欄（%@） | 週のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayBand` | 日頁面的整天欄（%@） | 日のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayCard` | 日卡片的空白處（%@） | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | 行程卡片的空白處 | 予定のカードの余白 | ○ |

### 31.4 ko

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | 이 일정의 내용 | この予定の内容 | ○ |
| `card.alarm.after` | %@ 후 | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | 시작 시간 | 始まりの時刻 | ○（iOS の字は 이벤트 시간。ja の「開始時刻」のまま） |
| `card.alarm.before` | %@ 전 | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | 문서 %@개 | 書類 %@ 個 | ○ |
| `card.chip.done` | 종료됨 | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | 일정 %@개 | 予定 %@ 個 | ○ |
| `card.chip.ink` | 손글씨 | 手書き | ○ |
| `card.chip.labels`（.one・.other） | 라벨 %@개 | ラベル %@ 個 | ○ |
| `card.chip.now` | 지금 | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | 사진 %@장 | 写真 %@ 枚 | ○ |
| `card.contents` | 목차 | 目次 | ○ |
| `card.copyText` | 텍스트 복사 | 文をコピー | ○（iOS の字） |
| `card.margin` | 여백 | 余白 | ○ |
| `card.memo.characters`（.one・.other） | 메모 %@자 | メモ %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | 약 %@분 | 約 %@ 分 | ○ |
| `card.nearby` | 옆에 쓴 내용 | そばに書いた内容 | ○ |
| `card.next.event` | 다음 일정 | 次の予定 | ○ |
| `card.nowHere` | 지금 여기 | 今ここ | ○ |
| `card.open` | 열기 › | 開く › | ○ |
| `card.openInMaps` | 지도에서 열기 | マップで開く | ○（iOS の字） |
| `card.otherPages` | 다른 페이지에 쓴 내용 | ほかのページに書いた内容 | ○ |
| `card.position` | %1$@ / %2$@ | %1$@ / %2$@ | ○ |
| `card.previous.event` | 이전 일정 | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | 읽는 데 약 %@분 걸려요 | 読むのに約 %@ 分かかります | ○ |
| `card.section.details` | 세부 정보 | 詳しい情報 | ○ |
| `card.section.documents` | 문서 | 書類 | ○ |
| `card.section.events` | 일정 | 予定 | ○ |
| `card.section.labels` | 텍스트 라벨 | 文字のラベル | ○ |
| `card.section.photos` | 사진 | 写真 | ○ |
| `card.showAllEvents` | 누르면 모든 일정을 펼쳐요 | 押すと全部の予定を広げます | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | 종이 위에서 보기 | 紙の上で見る | ○ |
| `card.showSource` | 원래 페이지에서 보기 | 元のページで見る | ○ |
| `card.source.band` | 종일 칸 | 終日の欄 | ○ |
| `card.source.day` | 일 페이지 | 日のページ | ○ |
| `card.source.margin` | 카드 여백 | カードの余白 | ○ |
| `card.source.month` | 월 페이지 | 月のページ | ○ |
| `card.source.week` | 주 페이지 | 週のページ | ○ |
| `card.source.year` | 연 페이지 | 年のページ | ○ |
| `card.thisPage` | 이 페이지 | このページ | ○ |
| `card.toDayPage` | 이날의 페이지로 이동 | この日のページへ移る | ○ |
| `card.unlinked` | 연결된 일정이 없는 손글씨 | 結び付いた予定の無い手書き | ○ |
| `kit.budget.page.weekBand` | 주 페이지의 종일 칸(%@) | 週のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayBand` | 일 페이지의 종일 칸(%@) | 日のページの終日の欄（%@） | ○ |
| `kit.budget.page.dayCard` | 일 카드의 여백(%@) | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | 일정 카드의 여백 | 予定のカードの余白 | ○ |

### 31.5 fr（fr-CA の画面も）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | Contenu de l’évènement | 予定の内容 | ○ |
| `card.alarm.after` | %@ après | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | À l’heure de l’évènement | 予定の時刻に | △（iOS のカレンダーの字（手元の iOS 27.2 の字の表）。「予定の時刻に」で、ja の「開始時刻」と同じ知らせ） |
| `card.alarm.before` | %@ avant | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | one: %@ document ／ other: %@ documents | 書類 %@ 通 | ○ |
| `card.chip.done` | Terminé | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | one: %@ évènement ／ other: %@ évènements | 予定 %@ 個 | ○ |
| `card.chip.ink` | Écriture manuscrite | 手書き | ○ |
| `card.chip.labels`（.one・.other） | one: %@ étiquette ／ other: %@ étiquettes | ラベル %@ 個 | ○ |
| `card.chip.now` | Maintenant | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | one: %@ photo ／ other: %@ photos | 写真 %@ 枚 | ○ |
| `card.contents` | Sommaire | 目次 | ○ |
| `card.copyText` | Copier le texte | 文をコピー | ○（iOS の字） |
| `card.margin` | Marge | 余白 | ○ |
| `card.memo.characters`（.one・.other） | one: Notes : %@ caractère ／ other: Notes : %@ caractères | メモ: %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | environ %@ min | 約 %@ 分 | ○ |
| `card.nearby` | Écrit à côté | そばに書いた物 | ○ |
| `card.next.event` | Évènement suivant | 次の予定 | ○ |
| `card.nowHere` | Ici maintenant | 今ここ | ○ |
| `card.open` | Ouvrir › | 開く › | ○ |
| `card.openInMaps` | Ouvrir dans Plans | 「マップ」（iOS の Plans）で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | Écrit sur d’autres pages | ほかのページに書いた物 | ○ |
| `card.position` | %1$@ / %2$@ | %1$@ / %2$@ | ○ |
| `card.previous.event` | Évènement précédent | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | one: Environ %@ minute de lecture ／ other: Environ %@ minutes de lecture | 読むのに約 %@ 分 | ○ |
| `card.section.details` | Détails | 詳しいこと | ○ |
| `card.section.documents` | Documents | 書類 | ○ |
| `card.section.events` | Évènements | 予定 | ○ |
| `card.section.labels` | Étiquettes de texte | 文字のラベル | ○ |
| `card.section.photos` | Photos | 写真 | ○ |
| `card.showAllEvents` | Touchez pour afficher tous les évènements | 押すと全部の予定を表示します | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | Afficher sur le papier | 紙の上に表示 | ○ |
| `card.showSource` | Afficher sur la page d’origine | 元のページで表示 | ○ |
| `card.source.band` | Zone « Journée entière » | 「終日」の区画 | ○ |
| `card.source.day` | Page du jour | 日のページ（その日のページ） | ○ |
| `card.source.margin` | Marge de la fiche | カード（情報の札）の余白 | ○（fiche は iOS の連絡先のカードの語。carte は「地図」とも読めるので使わない） |
| `card.source.month` | Page du mois | 月のページ | ○ |
| `card.source.week` | Page de la semaine | 週のページ | ○ |
| `card.source.year` | Page de l’année | 年のページ | ○ |
| `card.thisPage` | Cette page | このページ | ○ |
| `card.toDayPage` | Aller à la page du jour | 日のページ（その日のページ）へ行く | ○ |
| `card.unlinked` | Écriture manuscrite sans évènement | 予定の無い手書き | △（「結び付いた先が無い」を「予定の無い」と短く言った。en（Handwriting Without an Event）と同じ形で、見出しの長さのため） |
| `kit.budget.page.weekBand` | Zone « Journée entière » de la page de la semaine (%@) | 週のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayBand` | Zone « Journée entière » de la page du jour (%@) | 日のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayCard` | Marge de la fiche du jour (%@) | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | Marge d’une fiche d’évènement | ある予定のカードの余白 | ○（数を言わない「ある予定の」の形） |

### 31.6 de

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | Inhalt des Termins | 予定の内容 | ○ |
| `card.alarm.after` | %@ danach | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | Bei Terminbeginn | 予定が始まる時 | ○（iOS の字は Zum Ereigniszeitpunkt。アプリの語 Termin にそろえた） |
| `card.alarm.before` | %@ vorher | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | one: %@ Dokument ／ other: %@ Dokumente | 書類 %@ 通 | ○ |
| `card.chip.done` | Beendet | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | one: %@ Termin ／ other: %@ Termine | 予定 %@ 個 | ○ |
| `card.chip.ink` | Handschrift | 手書き | ○ |
| `card.chip.labels`（.one・.other） | one: %@ Etikett ／ other: %@ Etiketten | ラベル %@ 個 | ○ |
| `card.chip.now` | Jetzt | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | one: %@ Foto ／ other: %@ Fotos | 写真 %@ 枚 | ○ |
| `card.contents` | Inhaltsverzeichnis | 目次 | ○ |
| `card.copyText` | Text kopieren | 文をコピー | ○（iOS の字） |
| `card.margin` | Rand | 余白（縁） | ○（Rand は「縁」と「余白」の両方。本の余白（Randnotiz）の語） |
| `card.memo.characters`（.one・.other） | Notizen: %@ Zeichen | メモ: %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | ca. %@ Min. | 約 %@ 分 | ○ |
| `card.nearby` | Daneben geschrieben | そばに書いた | ○ |
| `card.next.event` | Nächster Termin | 次の予定 | ○ |
| `card.nowHere` | Jetzt hier | 今ここ | ○ |
| `card.open` | Öffnen › | 開く › | ○ |
| `card.openInMaps` | In „Karten“ öffnen | 「マップ」（iOS の Karten）で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | Auf anderen Seiten geschrieben | ほかのページに書いた | ○ |
| `card.position` | %1$@ / %2$@ | %1$@ / %2$@ | ○ |
| `card.previous.event` | Vorheriger Termin | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | one: Etwa %@ Minute Lesezeit ／ other: Etwa %@ Minuten Lesezeit | 読む時間は約 %@ 分 | ○ |
| `card.section.details` | Details | 詳しいこと | ○ |
| `card.section.documents` | Dokumente | 書類 | ○ |
| `card.section.events` | Termine | 予定 | ○ |
| `card.section.labels` | Textetiketten | 文字のラベル | ○ |
| `card.section.photos` | Fotos | 写真 | ○ |
| `card.showAllEvents` | Tippen Sie, um alle Termine anzuzeigen | 押すと全部の予定を表示します | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | Auf dem Papier anzeigen | 紙の上に表示 | ○ |
| `card.showSource` | Auf der Originalseite anzeigen | 元のページで表示 | ○ |
| `card.source.band` | Bereich „Ganztägig“ | 「終日」の区画 | ○ |
| `card.source.day` | Tagesseite | 日のページ | ○ |
| `card.source.margin` | Kartenrand | カードの余白（縁）。地図の縁とも読める | △（Karte は「地図」とも読める（予定のカードには小さな地図がある）。ほかの出どころの札（Tagesseite など）と並ぶので取り違えは小さいと見た。替えるなら „Rand der Tages-/Terminkarte“） |
| `card.source.month` | Monatsseite | 月のページ | ○ |
| `card.source.week` | Wochenseite | 週のページ | ○ |
| `card.source.year` | Jahresseite | 年のページ | ○ |
| `card.thisPage` | Diese Seite | このページ | ○ |
| `card.toDayPage` | Zur Tagesseite | 日のページへ | ○ |
| `card.unlinked` | Handschrift ohne Termin | 予定の無い手書き | △（「結び付いた先が無い」を「予定の無い」と短く言った。en（Handwriting Without an Event）と同じ形で、見出しの長さのため） |
| `kit.budget.page.weekBand` | Bereich „Ganztägig“ der Wochenseite (%@) | 週のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayBand` | Bereich „Ganztägig“ der Tagesseite (%@) | 日のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayCard` | Rand der Tageskarte (%@) | 日のカードの余白（縁）（%@） | ○（Tagesseite と同じ形の合成語。日付が付くので「日替わりの品書き」の Tageskarte とは読まない） |
| `kit.budget.page.eventCard` | Rand einer Terminkarte | ある予定のカードの余白（縁） | ○（数を言わない「ある予定の」の形） |

### 31.7 es（スペインと中南米の画面）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | Contenido del evento | 予定の内容 | ○ |
| `card.alarm.after` | %@ después | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | A la hora del evento | 予定の時刻に | △（iOS のカレンダーの字（手元の iOS 27.2 の字の表）。「予定の時刻に」で、ja の「開始時刻」と同じ知らせ） |
| `card.alarm.before` | %@ antes | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | one: %@ documento ／ other: %@ documentos | 書類 %@ 通 | ○ |
| `card.chip.done` | Finalizado | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | one: %@ evento ／ other: %@ eventos | 予定 %@ 個 | ○ |
| `card.chip.ink` | Escritura a mano | 手書き | ○ |
| `card.chip.labels`（.one・.other） | one: %@ etiqueta ／ other: %@ etiquetas | ラベル %@ 個 | ○ |
| `card.chip.now` | Ahora | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | one: %@ foto ／ other: %@ fotos | 写真 %@ 枚 | ○ |
| `card.contents` | Índice | 目次 | ○ |
| `card.copyText` | Copiar texto | 文をコピー | ○（iOS の字） |
| `card.margin` | Margen | 余白 | ○ |
| `card.memo.characters`（.one・.other） | one: Notas: %@ carácter ／ other: Notas: %@ caracteres | メモ: %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | aprox. %@ min | 約 %@ 分 | ○ |
| `card.nearby` | Escrito al lado | そばに書いた物 | ○ |
| `card.next.event` | Evento siguiente | 次の予定 | ○ |
| `card.nowHere` | Ahora aquí | 今ここ | ○ |
| `card.open` | Abrir › | 開く › | ○ |
| `card.openInMaps` | Abrir en Mapas | 「マップ」で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | Escrito en otras páginas | ほかのページに書いた物 | ○ |
| `card.position` | %1$@ de %2$@ | %2$@ のうちの %1$@ | ○（「n de m」の形（今の書き出しの進みの字と同じ）） |
| `card.previous.event` | Evento anterior | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | one: Aproximadamente %@ minuto de lectura ／ other: Aproximadamente %@ minutos de lectura | 読むのに約 %@ 分 | ○ |
| `card.section.details` | Detalles | 詳しいこと | ○ |
| `card.section.documents` | Documentos | 書類 | ○ |
| `card.section.events` | Eventos | 予定 | ○ |
| `card.section.labels` | Etiquetas de texto | 文字のラベル | ○ |
| `card.section.photos` | Fotos | 写真 | ○ |
| `card.showAllEvents` | Toque para mostrar todos los eventos | 押すと全部の予定を表示します | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | Ver en el papel | 紙の上で見る | ○ |
| `card.showSource` | Ver en la página original | 元のページで見る | ○ |
| `card.source.band` | Zona de todo el día | 終日の区画 | ○ |
| `card.source.day` | Página del día | 日のページ | ○ |
| `card.source.margin` | Margen de la tarjeta | カードの余白 | ○ |
| `card.source.month` | Página del mes | 月のページ | ○ |
| `card.source.week` | Página de la semana | 週のページ | ○ |
| `card.source.year` | Página del año | 年のページ | ○ |
| `card.thisPage` | Esta página | このページ | ○ |
| `card.toDayPage` | Ir a la página del día | 日のページ（その日のページ）へ行く | ○ |
| `card.unlinked` | Escritura a mano sin evento | 予定の無い手書き | △（「結び付いた先が無い」を「予定の無い」と短く言った。en（Handwriting Without an Event）と同じ形で、見出しの長さのため） |
| `kit.budget.page.weekBand` | Zona de todo el día de la página de la semana (%@) | 週のページの終日の区画（%@） | ○ |
| `kit.budget.page.dayBand` | Zona de todo el día de la página del día (%@) | 日のページの終日の区画（%@） | ○ |
| `kit.budget.page.dayCard` | Margen de la tarjeta del día (%@) | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | Margen de la tarjeta de un evento | ある予定のカードの余白 | ○（数を言わない「ある予定の」の形） |

### 31.8 it

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | Contenuto dell’evento | 予定の内容 | ○ |
| `card.alarm.after` | %@ dopo | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | All’ora dell’evento | 予定の時刻に | △（iOS のカレンダーの字（手元の iOS 27.2 の字の表）。「予定の時刻に」で、ja の「開始時刻」と同じ知らせ） |
| `card.alarm.before` | %@ prima | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | one: %@ documento ／ other: %@ documenti | 書類 %@ 通 | ○ |
| `card.chip.done` | Terminato | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | one: %@ evento ／ other: %@ eventi | 予定 %@ 個 | ○ |
| `card.chip.ink` | Scrittura a mano | 手書き | ○ |
| `card.chip.labels`（.one・.other） | one: %@ etichetta ／ other: %@ etichette | ラベル %@ 個 | ○ |
| `card.chip.now` | Ora | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | %@ foto | 写真 %@ 枚 | ○ |
| `card.contents` | Indice | 目次 | ○ |
| `card.copyText` | Copia testo | 文をコピー | ○（iOS の字） |
| `card.margin` | Margine | 余白 | ○ |
| `card.memo.characters`（.one・.other） | one: Note: %@ carattere ／ other: Note: %@ caratteri | メモ: %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | circa %@ min | 約 %@ 分 | ○ |
| `card.nearby` | Scritto accanto | そばに書いた物 | ○ |
| `card.next.event` | Evento successivo | 次の予定 | ○ |
| `card.nowHere` | Ora qui | 今ここ | ○ |
| `card.open` | Apri › | 開く › | ○ |
| `card.openInMaps` | Apri in Mappe | 「マップ」で開く | ○（iOS のカレンダーの字） |
| `card.otherPages` | Scritto su altre pagine | ほかのページに書いた物 | ○ |
| `card.position` | %1$@ di %2$@ | %2$@ のうちの %1$@ | ○（「n di m」の形（今の書き出しの進みの字と同じ）） |
| `card.previous.event` | Evento precedente | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | one: Circa %@ minuto di lettura ／ other: Circa %@ minuti di lettura | 読むのに約 %@ 分 | ○ |
| `card.section.details` | Dettagli | 詳しいこと | ○ |
| `card.section.documents` | Documenti | 書類 | ○ |
| `card.section.events` | Eventi | 予定 | ○ |
| `card.section.labels` | Etichette di testo | 文字のラベル | ○ |
| `card.section.photos` | Foto | 写真 | ○ |
| `card.showAllEvents` | Tocchi per mostrare tutti gli eventi | 押すと全部の予定を表示します | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | Mostra sulla carta | 紙の上に表示 | ○ |
| `card.showSource` | Mostra nella pagina originale | 元のページで表示 | ○ |
| `card.source.band` | Area “Tutto il giorno” | 「終日」の区画 | ○ |
| `card.source.day` | Pagina del giorno | 日のページ | ○ |
| `card.source.margin` | Margine della scheda | カードの余白 | ○（scheda は iOS の連絡先のカードの語） |
| `card.source.month` | Pagina del mese | 月のページ | ○ |
| `card.source.week` | Pagina della settimana | 週のページ | ○ |
| `card.source.year` | Pagina dell’anno | 年のページ | ○ |
| `card.thisPage` | Questa pagina | このページ | ○ |
| `card.toDayPage` | Alla pagina del giorno | 日のページ（その日のページ）へ | ○ |
| `card.unlinked` | Scrittura a mano senza evento | 予定の無い手書き | △（「結び付いた先が無い」を「予定の無い」と短く言った。en（Handwriting Without an Event）と同じ形で、見出しの長さのため） |
| `kit.budget.page.weekBand` | Area “Tutto il giorno” della pagina della settimana (%@) | 週のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayBand` | Area “Tutto il giorno” della pagina del giorno (%@) | 日のページの「終日」の区画（%@） | ○ |
| `kit.budget.page.dayCard` | Margine della scheda del giorno (%@) | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | Margine della scheda di un evento | ある予定のカードの余白 | ○（数を言わない「ある予定の」の形） |

### 31.9 pt-BR（pt-PT の画面も）

| キー | 訳 | 逆翻訳（X） | 判定（X） |
| --- | --- | --- | --- |
| `allday.bar.action.content` | Conteúdo do evento | 予定の内容 | ○ |
| `card.alarm.after` | %@ depois | %@後 | ○（iOS のカレンダーの字） |
| `card.alarm.atStart` | Na hora do evento | 予定の時刻に | △（iOS のカレンダーの字（手元の iOS 27.2 の字の表）。「予定の時刻に」で、ja の「開始時刻」と同じ知らせ） |
| `card.alarm.before` | %@ antes | %@前 | ○（iOS のカレンダーの字） |
| `card.chip.documents`（.one・.other） | one: %@ documento ／ other: %@ documentos | 書類 %@ 通 | ○ |
| `card.chip.done` | Encerrado | 終わった | ○（ja は「済み」。終わった予定の札（注のとおり）で、iOS の「終了」の語） |
| `card.chip.events`（.one・.other） | one: %@ evento ／ other: %@ eventos | 予定 %@ 個 | ○ |
| `card.chip.ink` | Escrita à mão | 手書き | ○ |
| `card.chip.labels`（.one・.other） | one: %@ etiqueta ／ other: %@ etiquetas | ラベル %@ 個 | ○ |
| `card.chip.now` | Agora | 今 | ○（iOS の「今」の語） |
| `card.chip.photos`（.one・.other） | one: %@ foto ／ other: %@ fotos | 写真 %@ 枚 | ○ |
| `card.contents` | Índice | 目次 | ○ |
| `card.copyText` | Copiar texto | 文をコピー | ○（iOS の字） |
| `card.margin` | Margem | 余白 | ○ |
| `card.memo.characters`（.one・.other） | one: Notas: %@ caractere ／ other: Notas: %@ caracteres | メモ: %@ 字 | ○ |
| `card.memo.chip` | %1$@ · %2$@ | %1$@・%2$@ | ○ |
| `card.memo.minutes`（.one・.other） | cerca de %@ min | 約 %@ 分 | ○ |
| `card.nearby` | Escrito ao lado | そばに書いた物 | ○ |
| `card.next.event` | Próximo evento | 次の予定 | ○ |
| `card.nowHere` | Agora aqui | 今ここ | ○ |
| `card.open` | Abrir › | 開く › | ○ |
| `card.openInMaps` | Abrir no app Mapas | 「マップ」のアプリで開く | ○（iOS の字は Abrir no App Mapas。app はアプリの字の小文字。いちばん狭い iPhone では 2 行に折れる（31.11）） |
| `card.otherPages` | Escrito em outras páginas | ほかのページに書いた物 | ○ |
| `card.position` | %1$@ de %2$@ | %2$@ のうちの %1$@ | ○（「n de m」の形（今の書き出しの進みの字と同じ）） |
| `card.previous.event` | Evento anterior | 前の予定 | ○ |
| `card.readingTime`（.one・.other） | one: Cerca de %@ minuto de leitura ／ other: Cerca de %@ minutos de leitura | 読むのに約 %@ 分 | ○ |
| `card.section.details` | Detalhes | 詳しいこと | ○ |
| `card.section.documents` | Documentos | 書類 | ○ |
| `card.section.events` | Eventos | 予定 | ○ |
| `card.section.labels` | Etiquetas de texto | 文字のラベル | ○ |
| `card.section.photos` | Fotos | 写真 | ○ |
| `card.showAllEvents` | Toque para mostrar todos os eventos | 押すと全部の予定を表示します | ○（押すと畳んだ予定が全部広がる（読み上げのヒント）） |
| `card.showOnPaper` | Ver no papel | 紙の上で見る | ○ |
| `card.showSource` | Ver na página original | 元のページで見る | ○ |
| `card.source.band` | Área de dia inteiro | 終日の区画 | ○ |
| `card.source.day` | Página do dia | 日のページ | ○ |
| `card.source.margin` | Margem do cartão | カードの余白 | ○ |
| `card.source.month` | Página do mês | 月のページ | ○ |
| `card.source.week` | Página da semana | 週のページ | ○ |
| `card.source.year` | Página do ano | 年のページ | ○ |
| `card.thisPage` | Esta página | このページ | ○ |
| `card.toDayPage` | Ir à página do dia | 日のページ（その日のページ）へ行く | ○ |
| `card.unlinked` | Escrita à mão sem evento | 予定の無い手書き | △（「結び付いた先が無い」を「予定の無い」と短く言った。en（Handwriting Without an Event）と同じ形で、見出しの長さのため） |
| `kit.budget.page.weekBand` | Área de dia inteiro da página da semana (%@) | 週のページの終日の区画（%@） | ○ |
| `kit.budget.page.dayBand` | Área de dia inteiro da página do dia (%@) | 日のページの終日の区画（%@） | ○ |
| `kit.budget.page.dayCard` | Margem do cartão do dia (%@) | 日のカードの余白（%@） | ○ |
| `kit.budget.page.eventCard` | Margem do cartão de um evento | ある予定のカードの余白 | ○（数を言わない「ある予定の」の形） |

### 31.10 まとめ・直した字・決めた事

| 言語 | ○ | △ | × |
| --- | --- | --- | --- |
| zh-Hans | 47 | 0 | 0 |
| zh-Hant | 47 | 0 | 0 |
| ko | 47 | 0 | 0 |
| fr | 45 | 2 | 0 |
| de | 45 | 2 | 0 |
| es | 45 | 2 | 0 |
| it | 45 | 2 | 0 |
| pt-BR | 45 | 2 | 0 |
| **計** | **366** | **10** | **0** |

1. **逆翻訳で直した字は 2 つ**（de）: `kit.budget.page.dayCard` は Kartenrand des Tages（「その日の、地図・カードの縁」と読める）から **Rand der Tageskarte** に、`eventCard` は Kartenrand eines Termins から **Rand einer Terminkarte** に。アプリの Tagesseite・Wochenseite と同じ作り方です。Tageskarte は「日替わりの品書き」「1 日券」の語でもありますが、日付が付き、並ぶ語がページの名前なので取り違えないと見ました。
2. **幅で直した字は 2 つ**: `card.toDayPage` の it（Vai alla pagina del giorno → Alla pagina del giorno）と pt-BR（Ir para a página do dia → Ir à página do dia）。
3. **`card.position` は es・it・pt-BR で「n de m」「n di m」**、ほかは「n / m」。カードの外枠の見出し（`FlipCardHost` の `CardChrome.counter`）は、どの言語も数字だけの「2 / 7」です（キーを使わない）。`card.position` が出るのは、カードが外枠なしで出る形（`.own`）だけです。
4. **`card.source.*` の 6 つは名詞のまま**（出どころの札）。`pageLabel` の 4 つも名詞で、数の上限の問いの中で「、」か「, 」でつなぐので、字の中に読点・コンマを入れていません（`PageLabelTests` が見る）。
5. **「カード」は、fr が fiche、it が scheda**（iOS の連絡先のカードの語）。carte・carta は「地図」「紙」とも読めるので使いません（it の carta は `card.showOnPaper` の「紙」）。de は Karte で、`card.source.margin` の Kartenrand だけ「地図の縁」とも読めます（△。替えるなら Rand der Karte）。

### 31.11 長さ

- **測り**: いちばん狭い iPhone（幅 375 pt。カード 355 pt）の置き場で、字の幅を測りました（AppKit の字 × 1.04）。越えた物は 12 で、どれも 2 行に折れてよい所か、4 % の余裕の中です: `card.toDayPage` en 156・fr 154・it 153（置き場 153 pt）、`card.openInMaps` fr 125・de 127・pt-BR 139（122 pt）、`card.nowHere` fr 83（80 pt）、`card.source.band` fr 141（140 pt）、長押しのメニューの `card.showSource` fr・de・it と `card.showOnPaper` de（メニューは折れる）。
- **画面で**: 幅 355 pt の日のカードと予定のカードを、iPhone 17（iOS 27.2 のシミュレータ）で 10 言語とも描いて見ました（この枝に入れない試しのコード。行の数に合わせて高さを十分に取った形）。見たのは、予定のカードは 10 言語の全部、日のカードは en・fr・de・it・pt-BR・es・ko・zh-Hant の上の所と、fr・de・it・pt-BR の下まで（出どころの札 6 つ）です。切れた字（…）は 0 で、ボタンと札で 2 行に折れたのは pt-BR の Abrir no app Mapas だけでした。en・fr・it・es では「この日のページへ」の字が長いので、左の札（予定 n・写真 n など）が 4〜5 段に折れます（切れない）。
- **見ていない**: 大きな字（Dynamic Type）、横向き、長押しのメニューの中、写真の段の本物の画面。

### 31.12 開いている点

1. **元を見ない逆翻訳**は済みました（31.13）。
2. **iOS の字の表は 27.2 の物**です。ほかの版の iOS では「マップで開く」などの字が違う事があります。
3. ja の `card.nowHere` は「いまここ」で、zh は「現在到這裡（今ここまで）」にしました。長いメモの「今の所」の印として自然な形です。
4. **予定の知らせのつなぎ方**（訳ではなく役 D のコード。この枝では替えていない）: 知らせが 2 つ以上で「1 時間 30 分」のような長さがあると、en では「15 minutes before, 1 hour, 30 minutes after」となり、「1 hour」が別の知らせに見えます（iOS の長さの字の中のコンマと、つなぎのコンマが同じ）。つなぎを「 · 」にすると見分けられます。

### 31.13 元を見ない逆翻訳と判定（別の役、2026-12-23、枝 `r18-w-xt2`）

31.2〜31.9 の訳（54 キー × 8 言語 ＝ 432 の値、別々の字は 404）を、訳を書いていない役が、キー・ja・en の無い紙だけから訳し戻しました。全部の行は [back/app-1_8.md](back/app-1_8.md) です。書き終えた後に、ja の元と、31.2〜31.9 の X の逆翻訳・判定に、1 行ずつ照らしました。

- **元を見ないと言える所と言えない所**: 書き終えるまで、`tools/l10n/`・GLOSSARY・この節・契約は開いていません。ただし、手書きのカレンダーで予定のカードと終日の欄がある事と、X が △ にした所の名前は、仕事の指示で先に知っていました。**母語の人の確認ではありません。**
- **判定は、逆翻訳を書いた同じ役です**（判定だけの別の役は立てていない）。
- **結果**: × は 0。ja と違う意味に読んだ行はありません。△（意味は分かるが、別の読みが先に浮かぶ・語が足りない）は 13 です。残りは、助詞や言い方（「する」と「している」、「そば」と「横」、「見る」と「表示」、「文」と「テキスト」）のほかは ja と同じでした。
- **X の判定と違う所**: X が ○ の 7 行を △ に、X が △ の 4 行（`card.alarm.atStart` の fr・es・it・pt-BR）を ○ にしました。
- **訳は 1 つも替えていません。** 間違いは無く、はっきり良い iOS の決まった語も見つからなかったためです。

△ の行（13）:

| キー | 言語 | 訳 | 元を見ない逆翻訳 | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| `card.source.margin` | de | Kartenrand | カードの縁〔「地図の縁」とも読める。「余白」より「ふち」に読める〕 | △ | 「地図の縁」が先に浮かぶ。直さない理由は下の 1 |
| `card.margin` | de | Rand | 縁〔「余白」とも読める〕 | △ | 「ふち」が先に浮かぶが、すぐ下が書ける所なので「余白」と分かる |
| `kit.budget.page.dayCard` | de | Rand der Tageskarte (%@) | 日のカードの縁（%@）〔「余白」より「ふち」に読める〕 | △ | 同じ。日付が付き、ページの名前と並ぶので「余白」と分かる |
| `kit.budget.page.eventCard` | de | Rand einer Terminkarte | ある予定のカードの縁〔「余白」とも読める〕 | △ | 同じ |
| `card.toDayPage` | fr | Aller à la page du jour | その日のページへ行く〔「今日のページへ行く」とも読める〕 | △ | page du jour は「今日のページ」とも読める。カードの題がその日の日付なので分かる。下の 2 |
| `card.source.day` | fr | Page du jour | その日のページ〔「今日のページ」とも読める〕 | △ | 同じ。Page du mois・Page de la semaine と並ぶ札なので分かる。今のアプリの日のページの語 |
| `card.nowHere` | zh-Hans | 现在到这里 | 今ここまで来た〔「現在はここまで」とも読める〕 | △ | ja は「いまここ」（今の場所の印）。訳は「今ここまで来た」（進み）。長いメモの今の節の印として、指す所は同じ |
| `card.nowHere` | zh-Hant | 現在到這裡 | 今ここまで来た〔「現在はここまで」とも読める〕 | △ | 同じ |
| `card.unlinked` | fr | Écriture manuscrite sans évènement | 予定の無い手書き | △ | 「結び先」の語が無い。en（Handwriting Without an Event）と同じ形。カードの中の節の名前で、意味は通る |
| `card.unlinked` | de | Handschrift ohne Termin | 予定の無い手書き | △ | 同じ |
| `card.unlinked` | es | Escritura a mano sin evento | 予定の無い手書き | △ | 同じ |
| `card.unlinked` | it | Scrittura a mano senza evento | 予定の無い手書き | △ | 同じ |
| `card.unlinked` | pt-BR | Escrita à mão sem evento | 予定の無い手書き | △ | 同じ |

○ にしたが、別の読みを書き留めた行（14）:

| キー | 言語 | 訳 | 元を見ない逆翻訳 | 判定 | 理由 |
| --- | --- | --- | --- | --- | --- |
| `card.alarm.atStart` | fr | À l’heure de l’évènement | 予定の時刻に | ○ | iOS のカレンダーの字。「予定の時刻に知らせる」で、ja の「開始時刻」と同じ知らせ（X は △） |
| `card.alarm.atStart` | es | A la hora del evento | 予定の時刻に | ○ | 同じ |
| `card.alarm.atStart` | it | All’ora dell’evento | 予定の時刻に | ○ | 同じ |
| `card.alarm.atStart` | pt-BR | Na hora do evento | 予定の時刻に | ○ | 同じ |
| `card.alarm.atStart` | ko | 시작 시간 | 開始の時刻〔「始まる時に」とも、欄の見出しの「開始時刻」とも読める〕 | ○ | ja の「開始時刻」も同じ 2 通りに読める。予定のカードでは、ベルの印の横に出る |
| `card.openInMaps` | ko | 지도에서 열기 | 「マップ」で開く〔「地図で開く」とも読める。引用の印が無い〕 | ○ | iOS のカレンダーの字そのまま |
| `card.chip.now` | it | Ora | 今〔「時刻」「1 時間」とも読める〕 | ○ | iOS のカレンダーの読み上げの「今」の字（Ora）。札は時刻と題のすぐ下に出る |
| `card.contents` | es | Índice | 目次〔「索引」とも読める〕 | ○ | 目次のふつうの語。iOS の「目次」は Tabla de contenido・Contenido（es）、Indice（it）、Índice（pt-BR） |
| `card.contents` | it | Indice | 目次〔「索引」とも読める〕 | ○ | 同じ |
| `card.contents` | pt-BR | Índice | 目次〔「索引」とも読める〕 | ○ | 同じ |
| `card.showAllEvents` | fr | Touchez pour afficher tous les évènements | 触ると全部の予定を表示 | ○ | Toucher は iOS の「タップする」の語 |
| `card.toDayPage` | de | Zur Tagesseite | 日のページへ | ○ | 「この」が無い。カードの題がその日の日付なので分かる |
| `card.alarm.before` | de | %@ vorher | その %@ 前 | ○ | 「その」は vorher の形から。%@ には「15 Minuten」が入る |
| `card.alarm.after` | de | %@ danach | その %@ 後 | ○ | 同じ |

数（複数形の組を 1 行にした 47 行 × 8 言語。31.10 と同じ数え方）:

| 言語 | ○ | △ | × |
| --- | --- | --- | --- |
| zh-Hans | 46 | 1 | 0 |
| zh-Hant | 46 | 1 | 0 |
| ko | 47 | 0 | 0 |
| fr | 44 | 3 | 0 |
| de | 42 | 5 | 0 |
| es | 46 | 1 | 0 |
| it | 46 | 1 | 0 |
| pt-BR | 46 | 1 | 0 |
| **計** | **363** | **13** | **0** |

**X の △ をもう一度見た結果**（語は手元の iOS 27.2 の字の表で確かめた。幅は 31.11 と同じ測り方）:

1. **de の `card.source.margin`（Kartenrand）**: 紙だけで読むと「地図の縁」が先に浮かびました。Rand der Karte にしても Karte は「地図」と読めるので、直した事になりません。今のコードでは、この札が出るのは日のカードの「結び先の無い手書き」の節だけで、いつも**予定の**カードの余白です（日のカードの余白は節になっていて札が付かない。予定のカードの「そばに書いたこと」は週・日のページだけを読む）。だから替えるなら **Rand der Terminkarte**（「予定のカードの余白」。120 pt、置き場 140 pt）が、いちばんはっきりします。ja の「カードの余白」より狭い言い方になり、後で日のカードの余白にも同じ札を付けると合わなくなるので、この枝では替えていません。
2. **`card.toDayPage` の長さ**: en 156・fr 154・it 153 pt で、置き場の 153 pt ぎりぎりです。字は切れませんが、左の札（予定 n・写真 n など）が 1 段に 1 つずつ、4〜5 段に積まれます（31.11 の絵）。de（105 pt）は 3 段です。訳の間違いではないので替えていません。短くするなら en は Go to Day Page（110 pt）、fr は Page de ce jour（110 pt。「今日のページ」とも読めなくなる）。字を替えずに、札の下の段へボタンを移す直し（役 D のコード）でも直ります。
3. **pt-BR の `card.openInMaps`（Abrir no app Mapas）**: iOS のカレンダーの字は Abrir no App Mapas で、App を小文字にしただけです（アプリの今の字は「app Ajustes」「app Calendário」）。短い Abrir no Mapas（108 pt）は iOS の字の表に無いので使いません。いちばん狭い iPhone で 2 行に折れるだけで、切れません。このまま。
4. **目次（`card.contents`）**: iOS の字は fr が Table des matières、es が Tabla de contenido・Contenido です。今の Sommaire・Índice も同じ意味で、短く、目次とだけ読めたので替えていません。

### 31.14 後から足された 8 キー（設定 › 表示・昔の終日の欄の手書き・項目のメニュー・写真の見本、2026-12-23、枝 `r18-w-xt2`）

役 X が訳した後に、役 S（`relief.*` 5 つ・`demo.card.*` 2 つ）と役 F（`item.menu.dayContents`）が足したキーの、8 言語の訳＝64 行です。これで lint の L-2（705 キー）と `LocalizationBundleTests` が緑になりました。役 B（`band.*`）と役 Y（`day.spoken.*`）のキーは 31.15 です。

> **元を見ない逆翻訳は 31.16 です（× 1・△ 23）。** 下の訳し戻しと判定は、訳を書いた同じ役の物です。**母語の人の確認でもありません。**

**`relief.header`**（app-S。`Views/ReliefSettingsSection.swift`）

- ja: 表示
- en: Display

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 显示 | 表示 | ○ |
| zh-Hant | 顯示 | 表示 | ○ |
| ko | 화면 표시 | 画面の表示 | ○ |
| fr | Affichage | 表示 | ○ |
| de | Anzeige | 表示 | ○（「広告」の意味もあるが、iOS の設定の「画面表示と明るさ」が Anzeige & Helligkeit） |
| es | Visualización | 表示 | ○ |
| it | Visualizzazione | 表示 | ○ |
| pt-BR | Exibição | 表示 | ○ |

**`relief.title`**（app-S。`Views/ReliefSettingsSection.swift`）

- ja: 立体のマス
- en: Raised Cells

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 立体格子 | 立体のマス | ○ |
| zh-Hant | 立體格子 | 立体のマス | ○ |
| ko | 입체 칸 | 立体のマス | ○ |
| fr | Cases en relief | 浮き出たマス | ○ |
| de | Felder mit 3D-Effekt | 3D の効果のあるマス | ○（「浮き出た」の erhaben は「崇高な」とも読めるので使わない） |
| es | Casillas en relieve | 浮き出たマス | ○ |
| it | Caselle in rilievo | 浮き出たマス | ○ |
| pt-BR | Células em relevo | 浮き出たマス | ○ |

**`relief.footer`**（app-S。`Views/ReliefSettingsSection.swift`）

- ja: オンにすると、予定や手書きのある日と、週・日のページの予定が、浮いた板に見えます。色も落ち着いた色合いになります。オフにすると、今までの平らな紙と色に戻ります。日や予定を押すとその中身が開くのは、オフでも同じです。この設定は端末ごとです。
- en: When this is on, days with events or handwriting, and the events on week and day pages, look like raised tiles, in calmer colors. When it is off, the paper is flat and in the colors of before. Tapping a day or an event opens its contents either way. This setting is for this device only.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 打开后，有日程或手写内容的日期，以及周、日页面上的日程，看起来会像浮起的方块，颜色也会变得柔和沉稳。关闭后，会恢复为以前的平面纸张和颜色。无论打开还是关闭，轻点日期或日程都会打开其内容。此设置按设备分别保存。 | オンにすると、予定や手書きのある日付と、週・日のページの予定が、浮いた四角のように見え、色も柔らかく落ち着いた色になる。オフにすると、前の平らな紙と色に戻る。オンでもオフでも、日付や予定を軽く押すとその中身が開く。この設定は装置ごとに保存される。 | ○ |
| zh-Hant | 開啟後，有行程或手寫內容的日期，以及週、日頁面上的行程，看起來會像浮起的方塊，顏色也會變得柔和沉穩。關閉後，會恢復為以前的平面紙張和顏色。無論開啟或關閉，點一下日期或行程都會打開其內容。此設定依裝置分別儲存。 | オンにすると、予定や手書きのある日付と、週・日のページの予定が、浮いた四角のように見え、色も柔らかく落ち着いた色になる。オフにすると、前の平らな紙と色に戻る。オンでもオフでも、日付や予定を 1 回押すとその中身が開く。この設定は装置ごとに保存される。 | ○ |
| ko | 켜면 일정이나 손글씨가 있는 날과 주·일 페이지의 일정이 떠 있는 판처럼 보여요. 색도 차분한 색조로 바뀌어요. 끄면 지금까지의 평평한 종이와 색으로 돌아가요. 날짜나 일정을 누르면 그 내용이 열리는 것은 꺼도 똑같아요. 이 설정은 기기마다 따로 저장해요. | オンにすると、予定や手書きのある日と、週・日のページの予定が、浮いている板のように見えます。色も落ち着いた色調に変わります。オフにすると、今までの平らな紙と色に戻ります。日付や予定を押すとその中身が開くのは、オフでも同じです。この設定は機器ごとに別々に保存します。 | ○ |
| fr | Si cette option est activée, les jours avec des évènements ou de l’écriture manuscrite, ainsi que les évènements des pages de la semaine et du jour, ressemblent à des tuiles en relief, dans des couleurs plus sobres. Si elle est désactivée, le papier redevient plat et retrouve ses couleurs d’avant. Dans les deux cas, toucher un jour ou un évènement ouvre son contenu. Ce réglage est propre à chaque appareil. | このオプションがオンなら、予定か手書きのある日と、週と日のページの予定が、浮き出たタイルに似て、より落ち着いた色になる。オフなら、紙はまた平らになり、前の色に戻る。どちらの場合も、日か予定に触れるとその中身が開く。この設定は機器ごとの物。 | ○ |
| de | Wenn dies aktiviert ist, sehen Tage mit Terminen oder Handschrift sowie die Termine auf Wochen- und Tagesseiten wie leicht angehobene Kacheln aus, und die Farben sind ruhiger. Wenn es deaktiviert ist, ist das Papier wieder flach und hat die bisherigen Farben. In beiden Fällen öffnet ein Tippen auf einen Tag oder Termin dessen Inhalt. Diese Einstellung gilt pro Gerät. | これがオンの時、予定か手書きのある日と、週・日のページの予定は、少し持ち上がったタイルのように見え、色はより落ち着く。オフの時、紙はまた平らで、今までの色。どちらの場合も、日か予定を軽く押すとその中身が開く。この設定は機器ごとに効く。 | ○ |
| es | Si está activado, los días con eventos o escritura a mano, y los eventos de las páginas de la semana y del día, parecen placas en relieve, con colores más sobrios. Si está desactivado, el papel vuelve a ser plano y a tener los colores de antes. En ambos casos, al tocar un día o un evento se abre su contenido. Este ajuste es propio de cada dispositivo. | オンなら、予定や手書きのある日と、週と日のページの予定が、浮き出た板のように見え、より落ち着いた色になる。オフなら、紙はまた平らになり、前の色になる。どちらの場合も、日か予定に触れるとその中身が開く。この設定は機器ごとの物。 | ○ |
| it | Se è attivo, i giorni con eventi o scrittura a mano e gli eventi delle pagine della settimana e del giorno sembrano tessere in rilievo, con colori più sobri. Se è disattivo, la carta torna piatta e con i colori di prima. In entrambi i casi, toccando un giorno o un evento se ne apre il contenuto. Questa impostazione vale per ogni singolo dispositivo. | オンなら、予定や手書きのある日と、週と日のページの予定が、浮き出たタイルのように見え、より落ち着いた色になる。オフなら、紙は平らに、前の色に戻る。どちらの場合も、日か予定に触れるとその中身が開く。この設定は 1 台ごとに効く。 | ○ |
| pt-BR | Quando ativado, os dias com eventos ou escrita à mão e os eventos das páginas da semana e do dia parecem blocos em relevo, com cores mais sóbrias. Quando desativado, o papel volta a ser plano e a ter as cores de antes. Nos dois casos, tocar em um dia ou em um evento abre o conteúdo dele. Este ajuste é de cada dispositivo. | オンの時、予定や手書きのある日と、週と日のページの予定が、浮き出たブロックのように見え、より落ち着いた色になる。オフの時、紙はまた平らになり、前の色になる。どちらの場合も、日か予定に触れるとその中身が開く。この設定は機器ごとの物。 | ○ |

**`relief.bandRestore.title`**（app-S。`Views/ReliefSettingsSection.swift`）

- ja: 以前の終日欄の手書きを戻す
- en: Bring Back Old All-Day Handwriting

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 将以前的手写内容移回全天栏 | 以前の手書きを終日の欄へ移し戻す | ○（恢复は「回復」にも読めるので「移し戻す」） |
| zh-Hant | 將以前的手寫內容移回整天欄 | 以前の手書きを終日の欄へ移し戻す | ○（同じ） |
| ko | 이전 종일 칸의 손글씨 되돌리기 | 以前の終日の欄の手書きを戻す | ○ |
| fr | Rétablir l’ancienne écriture manuscrite de « Journée entière » | 「終日」の昔の手書きを元に戻す | ○ |
| de | Frühere Handschrift aus „Ganztägig“ zurückholen | 「終日」の前の手書きを取り戻す | ○ |
| es | Recuperar la escritura a mano antigua de la zona de todo el día | 終日の部分の昔の手書きを取り戻す | ○ |
| it | Ripristina la vecchia scrittura a mano di “Tutto il giorno” | 「終日」の昔の手書きを元に戻す | ○ |
| pt-BR | Restaurar a escrita à mão antiga da área de dia inteiro | 終日の部分の昔の手書きを元に戻す | ○ |

**`relief.bandRestore.text`**（app-S。`Views/ReliefSettingsSection.swift`）

- ja: 昔の版で終日の欄に書いた手書きは、今は週や日のページの 0:00 のあたりにあります。そのページを開くと、終日の欄に「戻す」の行が出ます。もう 1 台も 1.8 にしてから押してください。1.7 までの端末では元の場所から消え、戻した先の欄は見えません。
- en: Handwriting from the all-day area of an older version is now near 0:00 on the week or day page. Open that page, and a line in the all-day area offers to bring it back. Update your other device to 1.8 before you tap it: on a device with 1.7 or earlier, the handwriting leaves its old place and the all-day area it moves to is not shown.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 用旧版本写在全天栏的手写内容，现在位于周页面或日页面的 0:00 附近。打开该页面后，全天栏中会出现一行，可将其移回。请先将另一台设备也更新到 1.8，再轻点该行：在使用 1.7 或更早版本的设备上，手写内容会从原来的位置消失，也不会显示在全天栏中。 | 古い版で終日の欄に書いた手書きは、今は週のページか日のページの 0:00 の近くにある。そのページを開くと、終日の欄に、移し戻せる 1 行が出る。先にもう 1 台も 1.8 に更新してから、その行を軽く押してください。1.7 かそれより古い版の装置では、手書きは元の場所から消え、終日の欄にも表示されない。 | △（最後の文は ja と少し違う（下の 2）） |
| zh-Hant | 用舊版本寫在整天欄的手寫內容，現在位於週頁面或日頁面的 0:00 附近。打開該頁面後，整天欄中會出現一行，可將其移回。請先將另一部裝置也更新到 1.8，再點一下該行：在使用 1.7 或更早版本的裝置上，手寫內容會從原來的位置消失，也不會顯示在整天欄中。 | 古い版で終日の欄に書いた手書きは、今は週のページか日のページの 0:00 の近くにある。そのページを開くと、終日の欄に、移し戻せる 1 行が出る。先にもう 1 台も 1.8 に更新してから、その行を 1 回押してください。1.7 かそれより古い版の装置では、手書きは元の場所から消え、終日の欄にも表示されない。 | △（最後の文は ja と少し違う（下の 2）） |
| ko | 이전 버전에서 종일 칸에 쓴 손글씨는 지금 주 페이지나 일 페이지의 0:00 근처에 있어요. 그 페이지를 열면 종일 칸에 손글씨를 되돌리는 줄이 나타나요. 다른 기기도 1.8로 업데이트한 다음에 눌러 주세요. 1.7 이하 버전의 기기에서는 손글씨가 원래 자리에서 사라지고, 종일 칸에도 보이지 않아요. | 前の版で終日の欄に書いた手書きは、今は週のページか日のページの 0:00 の近くにあります。そのページを開くと、終日の欄に手書きを戻す行が出ます。ほかの機器も 1.8 に更新した後で押してください。1.7 以下の版の機器では、手書きは元の場所から消え、終日の欄にも見えません。 | △（最後の文は ja と少し違う（下の 2）） |
| fr | L’écriture manuscrite ajoutée dans la zone « Journée entière » avec une ancienne version se trouve maintenant vers 0:00 sur la page de la semaine ou du jour. Ouvrez cette page : une ligne de la zone « Journée entière » propose de l’y remettre. Mettez d’abord votre autre appareil à jour vers la version 1.8, puis touchez cette ligne : sur un appareil avec la version 1.7 ou une version antérieure, l’écriture manuscrite disparaît de son ancien emplacement et n’apparaît pas non plus dans la zone « Journée entière ». | 古い版で「終日」の部分に足した手書きは、今は週か日のページの 0:00 のあたりにある。そのページを開くと、「終日」の部分の 1 行が、そこへ戻すことを勧める。先にもう 1 台を 1.8 に更新し、それからその行に触れる。1.7 かそれより前の版の機器では、手書きは前の場所から消え、「終日」の部分にも出ない。 | △（最後の文は ja と少し違う（下の 2）） |
| de | Handschrift, die mit einer älteren Version im Bereich „Ganztägig“ geschrieben wurde, steht jetzt in der Nähe von 0:00 auf der Wochen- oder Tagesseite. Öffnen Sie diese Seite: Eine Zeile im Bereich „Ganztägig“ bietet an, die Handschrift zurückzuholen. Aktualisieren Sie zuerst auch Ihr anderes Gerät auf Version 1.8 und tippen Sie erst dann auf die Zeile: Auf einem Gerät mit Version 1.7 oder älter verschwindet die Handschrift von ihrer bisherigen Stelle und wird auch im Bereich „Ganztägig“ nicht angezeigt. | 古い版で「終日」の部分に書いた手書きは、今は週か日のページの 0:00 の近くにある。そのページを開くと、「終日」の部分の 1 行が、手書きを取り戻すことを勧める。先にもう 1 台も 1.8 に更新し、その後で初めてその行を軽く押す。1.7 かそれより古い版の機器では、手書きは今までの場所から消え、「終日」の部分にも表示されない。 | △（最後の文は ja と少し違う（下の 2）） |
| es | La escritura a mano hecha en la zona de todo el día con una versión anterior está ahora cerca de las 0:00 en la página de la semana o del día. Abra esa página: una línea de la zona de todo el día le ofrece devolverla allí. Antes de tocar esa línea, actualice también su otro dispositivo a la versión 1.8: en un dispositivo con la versión 1.7 o anterior, la escritura a mano desaparece de donde estaba y tampoco se muestra en la zona de todo el día. | 前の版で終日の部分に書いた手書きは、今は週か日のページの 0:00 の近くにある。そのページを開くと、終日の部分の 1 行が、そこへ戻すことを勧める。その行に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の版の機器では、手書きは元の場所から消え、終日の部分にも表示されない。 | △（最後の文は ja と少し違う（下の 2）） |
| it | La scrittura a mano fatta nell’area “Tutto il giorno” con una versione precedente si trova ora vicino alle 0:00 nella pagina della settimana o del giorno. Apra quella pagina: una riga dell’area “Tutto il giorno” propone di riportarla lì. Prima di toccare la riga, aggiorni alla versione 1.8 anche l’altro dispositivo: su un dispositivo con la versione 1.7 o precedente, la scrittura a mano scompare da dove si trovava e non compare nemmeno nell’area “Tutto il giorno”. | 前の版で「終日」の部分に書いた手書きは、今は週か日のページの 0:00 の近くにある。そのページを開くと、「終日」の部分の 1 行が、そこへ戻すことを勧める。その行に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の版の機器では、手書きは元の場所から消え、「終日」の部分にも出ない。 | △（最後の文は ja と少し違う（下の 2）） |
| pt-BR | A escrita à mão feita na área de dia inteiro com uma versão anterior está agora perto das 0:00 na página da semana ou do dia. Abra essa página: uma linha da área de dia inteiro oferece levá-la de volta para lá. Antes de tocar nessa linha, atualize também o outro dispositivo para a versão 1.8: em um dispositivo com a versão 1.7 ou anterior, a escrita à mão some de onde estava e também não aparece na área de dia inteiro. | 前の版で終日の部分に書いた手書きは、今は週か日のページの 0:00 の近くにある。そのページを開くと、終日の部分の 1 行が、そこへ戻すことを勧める。その行に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の版の機器では、手書きは元の場所から消え、終日の部分にも出ない。 | △（最後の文は ja と少し違う（下の 2）） |

**`item.menu.dayContents`**（app-F。`Views/PaperItemMenu.swift`）

- ja: この日の中身
- en: Contents of This Day

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 这一天的内容 | この日の内容 | ○ |
| zh-Hant | 這一天的內容 | この日の内容 | ○ |
| ko | 이날의 내용 | この日の内容 | ○ |
| fr | Contenu de ce jour | この日の内容 | ○ |
| de | Inhalt dieses Tages | この日の内容 | ○ |
| es | Contenido de este día | この日の内容 | ○ |
| it | Contenuto di questo giorno | この日の内容 | ○ |
| pt-BR | Conteúdo deste dia | この日の内容 | ○ |

**`demo.card.place`**（app-S。`Support/ScreenshotRelief.swift`）

- ja: みどり公民館 2 階
- en: Green Hall, 2nd floor

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 绿色会馆 2 楼 | 緑色会館 2 階 | ○ |
| zh-Hant | 綠色會館 2 樓 | 緑色会館 2 階 | ○ |
| ko | 초록회관 2층 | 緑会館 2 階 | ○ |
| fr | Salle Verte, 2e étage | 緑の会場、2 階（フランスの数え方では 3 階） | ○（架空の場所。字の「2」をそろえた） |
| de | Grüner Saal, 2. Stock | 緑の広間、2 階（ドイツの数え方では 3 階） | ○（同じ） |
| es | Salón Verde, 2.º piso | 緑の広間、2 階 | ○ |
| it | Sala Verde, 2º piano | 緑の部屋、2 階（イタリアの数え方では 3 階） | ○（同じ） |
| pt-BR | Salão Verde, 2º andar | 緑の広間、2 階（ブラジルの数え方では 3 階） | ○（同じ） |

**`demo.card.memo`**（app-S。`Support/ScreenshotRelief.swift`）

- ja: ■ 持ち物／・筆記用具と資料／・去年の写真 ■ 進め方／10:00 はじめのあいさつ／10:15 去年のふり返り。うまくいった所と、次に直したい所を 1 つずつ出し合います。／10:45 今年の分担を決める ■ 決めたい事／・日にちと集まる時刻／・お弁当の数／・雨の時の場所 ■ 終わったら／会場のかぎを返して、写真をみんなに送ります。次の集まりは来月の第 1 週の予定です。
- en: ■ What to bring／- Pens and the handout／- Last year’s photos ■ Plan／10:00 Welcome／10:15 Look back at last year. Everyone names one thing that went well and one thing to change.／10:45 Share out this year’s jobs ■ To decide／- The date and the meeting time／- How many lunches／- Where to go if it rains ■ Afterwards／Return the key to the hall and send the photos to everyone. The next meeting is in the first week of next month.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | ■ 携带物品／- 文具和资料／- 去年的照片 ■ 流程／10:00 开场问候／10:15 回顾去年。每人说一件做得好的事，以及一件下次想改进的事。／10:45 决定今年的分工 ■ 要决定的事／- 日期和集合时间／- 盒饭的数量／- 下雨时的地点 ■ 结束后／归还会场的钥匙，把照片发给大家。下次聚会预定在下个月的第 1 周。 | ■ 持って行く物／- 文具と資料／- 去年の写真 ■ 流れ／10:00 開会のあいさつ／10:15 去年をふり返る。1 人ずつ、うまくいった事を 1 つと、次に直したい事を 1 つ言う。／10:45 今年の分担を決める ■ 決める事／- 日にちと集合の時刻／- 弁当の数／- 雨の時の場所 ■ 終わった後／会場のかぎを返し、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |
| zh-Hant | ■ 攜帶物品／- 文具和資料／- 去年的照片 ■ 流程／10:00 開場問候／10:15 回顧去年。每人說一件做得好的事，以及一件下次想改進的事。／10:45 決定今年的分工 ■ 要決定的事／- 日期和集合時間／- 便當的數量／- 下雨時的地點 ■ 結束後／歸還會場的鑰匙，把照片傳給大家。下次聚會預定在下個月的第 1 週。 | ■ 持って行く物／- 文具と資料／- 去年の写真 ■ 流れ／10:00 開会のあいさつ／10:15 去年をふり返る。1 人ずつ、うまくいった事を 1 つと、次に直したい事を 1 つ言う。／10:45 今年の分担を決める ■ 決める事／- 日にちと集合の時刻／- 弁当の数／- 雨の時の場所 ■ 終わった後／会場のかぎを返し、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |
| ko | ■ 준비물／- 필기구와 자료／- 작년 사진 ■ 진행 순서／10:00 시작 인사／10:15 작년 돌아보기. 잘된 점과 다음에 고치고 싶은 점을 하나씩 이야기해요.／10:45 올해 역할 정하기 ■ 정할 것／- 날짜와 모이는 시간／- 도시락 개수／- 비가 올 때의 장소 ■ 끝나면／모임 장소의 열쇠를 돌려주고 사진을 모두에게 보내요. 다음 모임은 다음 달 첫째 주에 할 예정이에요. | ■ 準備する物／- 筆記具と資料／- 去年の写真 ■ 進める順／10:00 始まりのあいさつ／10:15 去年のふり返り。良かった所と次に直したい所を 1 つずつ話します。／10:45 今年の役割を決める ■ 決める事／- 日にちと集まる時刻／- お弁当の数／- 雨の時の場所 ■ 終わったら／集まった場所のかぎを返して、写真をみんなに送ります。次の集まりは来月の第 1 週にする予定です。 | ○ |
| fr | ■ À apporter／- De quoi écrire et les documents／- Les photos de l’année dernière ■ Déroulement／10:00 Mot d’accueil／10:15 Retour sur l’année dernière. Chacun cite une chose réussie et une chose à améliorer.／10:45 Répartition des tâches de cette année ■ À décider／- La date et l’heure du rendez-vous／- Le nombre de paniers-repas／- Le lieu en cas de pluie ■ Après／Rendre la clé de la salle et envoyer les photos à tout le monde. La prochaine réunion est prévue la première semaine du mois prochain. | ■ 持って来る物／- 書く物と書類／- 去年の写真 ■ 進め方／10:00 歓迎のあいさつ／10:15 去年のふり返り。1 人ずつ、うまくいった事 1 つと、良くしたい事 1 つを挙げる。／10:45 今年の仕事の分担 ■ 決める事／- 集まる日と時刻／- お弁当の数／- 雨の時の場所 ■ その後／会場のかぎを返して、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |
| de | ■ Mitbringen／- Schreibzeug und Unterlagen／- Fotos vom letzten Jahr ■ Ablauf／10:00 Begrüßung／10:15 Rückblick auf das letzte Jahr. Alle nennen eine Sache, die gut lief, und eine, die besser werden soll.／10:45 Aufgaben für dieses Jahr verteilen ■ Zu entscheiden／- Datum und Treffzeit／- Anzahl der Lunchpakete／- Ort bei Regen ■ Danach／Den Schlüssel zum Saal zurückgeben und die Fotos an alle schicken. Das nächste Treffen ist für die erste Woche des nächsten Monats geplant. | ■ 持って来る物／- 書く物と資料／- 去年の写真 ■ 流れ／10:00 あいさつ／10:15 去年のふり返り。全員が、うまくいった事を 1 つと、良くしたい事を 1 つ言う。／10:45 今年の仕事を分ける ■ 決める事／- 日にちと集まる時刻／- 弁当の数／- 雨の時の場所 ■ その後／会場のかぎを返して、写真を全員に送る。次の集まりは来月の第 1 週の予定。 | ○ |
| es | ■ Qué llevar／- Algo para escribir y los documentos／- Las fotos del año pasado ■ Programa／10:00 Bienvenida／10:15 Repaso del año pasado. Cada persona dice una cosa que salió bien y otra que quiere mejorar.／10:45 Reparto de las tareas de este año ■ Por decidir／- La fecha y la hora de encuentro／- Cuántos almuerzos hacen falta／- El lugar si llueve ■ Al terminar／Devolver la llave del salón y enviar las fotos a todos. La próxima reunión está prevista para la primera semana del mes que viene. | ■ 持って行く物／- 何か書く物と書類／- 去年の写真 ■ 進行／10:00 歓迎／10:15 去年のふり返り。1 人ずつ、うまくいった事 1 つと、良くしたい事をもう 1 つ言う。／10:45 今年の仕事の分担 ■ これから決める事／- 集まる日と時刻／- 昼食がいくつ要るか／- 雨の時の場所 ■ 終わったら／会場のかぎを返して、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |
| it | ■ Cosa portare／- Il necessario per scrivere e i documenti／- Le foto dell’anno scorso ■ Programma／10:00 Saluti iniziali／10:15 Uno sguardo all’anno scorso. Ognuno dice una cosa andata bene e una da migliorare.／10:45 Divisione dei compiti di quest’anno ■ Da decidere／- La data e l’ora del ritrovo／- Quanti pranzi al sacco servono／- Il luogo in caso di pioggia ■ Alla fine／Restituire la chiave della sala e inviare le foto a tutti. Il prossimo incontro è previsto per la prima settimana del mese prossimo. | ■ 持って行く物／- 書くのに要る物と書類／- 去年の写真 ■ 進行／10:00 始めのあいさつ／10:15 去年をふり返る。1 人ずつ、うまくいった事 1 つと、良くする事 1 つを言う。／10:45 今年の仕事の分担 ■ 決める事／- 集まる日と時刻／- 弁当がいくつ要るか／- 雨の時の場所 ■ 最後に／会場のかぎを返して、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |
| pt-BR | ■ O que levar／- Material para escrever e os documentos／- As fotos do ano passado ■ Programação／10:00 Boas-vindas／10:15 Revisão do ano passado. Cada pessoa diz uma coisa que deu certo e uma que quer melhorar.／10:45 Divisão das tarefas deste ano ■ A decidir／- A data e o horário do encontro／- A quantidade de marmitas／- O local em caso de chuva ■ Depois／Devolver a chave do salão e enviar as fotos a todos. O próximo encontro está previsto para a primeira semana do mês que vem. | ■ 持って行く物／- 書く物と書類／- 去年の写真 ■ 進行／10:00 歓迎／10:15 去年のふり返り。1 人ずつ、うまくいった事 1 つと、良くしたい事 1 つを言う。／10:45 今年の仕事の分担 ■ 決める事／- 集まる日と時刻／- 弁当の数／- 雨の時の場所 ■ その後／会場のかぎを返して、写真をみんなに送る。次の集まりは来月の第 1 週の予定。 | ○ |

**決めた事**

1. **「立体のマス」**は、マスの語（§8 の 1: 格子・칸・case・Feld・casilla・casella・célula）に「立体」「浮き出た」を付けました。en は Raised Cells です。
2. **`relief.bandRestore.text` の最後の文**: ja は「戻した先の欄は見えません」、en は the all-day area it moves to is not shown ですが、1.7 までの端末でも終日の欄そのもの（終日の予定）は見えます。見えないのは戻した手書きです（契約 §4 の K-8 の句も「終日の欄とカードの手書きは見えません（消えません）」）。だから 8 言語は「終日の欄にも表示されません」と書きました（△ は ja と字の意味が少し違う印）。ja と en の字は、この枝では替えていません。
3. **「戻す」の行**の名前は、引用符で引いていません（en と同じ）。その行の字（役 B の `band.restore.*`）の訳がまだ無いためです。
4. **`demo.card.memo`** は、見出しの「■」4 つ・項目の「- 」・時刻「10:00」の形を、全部の言葉でそろえました。`ReliefShotsTests` が、10 言語とも行の並び（見出し・項目・文・空の行）が ja と同じ事と、目次と時刻が出る事を見ます。
5. **長さ**（iPhone の幅 375 pt。31.11 と同じ測り方）: `relief.title` はどれも 1 行（いちばん長い de が 161 pt、置き場 250 pt）。`relief.bandRestore.title` は fr・de・es・it・pt-BR で 2 行に折れます（説明の行なので切れない）。`item.menu.dayContents` は it が 216 pt で、ほかは 175 pt 以下です。
6. **絵で見た所**（iPhone のシミュレータ・iOS 27.2、10 言語、試しのコードはリポジトリに入れていない）: 設定の「表示」の節（幅 375 pt）は、名前の行と説明の全部の字が切れずに出ました。いちばん長い説明は fr と de の `relief.bandRestore.text` で、11 行です。見本の予定のカード（幅 355 pt）は、目次が 4 つ、時刻が 3 つ、「いまここ」の札が 2 つ目の節に、どの言語でも出ました。場所の字は en・fr・de・es・it・pt-BR で 2 行に折れます。**見ていない物**: 項目を長押しした時のメニュー（`item.menu.dayContents`）の絵、大きい文字の設定、iPad の絵。

### 31.15 「戻す」の行・読み上げの日・許可の文と初回の案内（2026-12-23、枝 `r18-w-c3`）

31.14 に入っていなかった `band.restore.*` 9 つと `day.spoken.*` 4 つの、8 言語の訳＝104 行です。これで lint の L-2（720 キー）と `LocalizationBundleTests` が緑になりました。もう 1 つは、予定の場所が Apple へ送られるために替えた 2 つの文（10 言語）です。

> **元を見ない逆翻訳は 31.16 です（× 1・△ 23）。** 下の訳し戻しと判定は、訳を書いた同じ役の物です。**母語の人の確認でもありません。**
>
> **許可の文と初回の案内の文は、本人の承認をまだいただいていません。** 確認ページで伺います。

**`band.restore.row`**（app-B。`Views/BandRestore.swift`）

- ja: 以前この欄に書いた手書きがあります（戻す）
- en: Handwriting from the old all-day area (restore)

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 有以前写在此栏的手写内容（移回） | 以前この欄に書いた手書きがある（移し戻す） | ○ |
| zh-Hant | 有以前寫在此欄的手寫內容（移回） | 以前この欄に書いた手書きがある（移し戻す） | ○ |
| ko | 이전에 이 칸에 쓴 손글씨가 있어요(되돌리기) | 前にこの欄に書いた手書きがあります（戻す） | ○ |
| fr | Ancienne écriture de « Journée entière » (remettre) | 「終日」の昔の書き物（戻し置く） | ○（1 行に収めるため「手書き」の manuscrite を省いた。押した後の字には入っている） |
| de | Frühere Handschrift aus „Ganztägig“ (zurückholen) | 「終日」からの前の手書き（取り戻す） | ○ |
| es | Escritura antigua de la zona de todo el día (recuperar) | 終日の部分の昔の書き物（取り戻す） | ○（同じ。a mano を省いた） |
| it | Vecchia scrittura di “Tutto il giorno” (ripristina) | 「終日」の昔の書き物（元に戻す） | ○（同じ。a mano を省いた） |
| pt-BR | Escrita antiga da área de dia inteiro (restaurar) | 終日の部分の昔の書き物（元に戻す） | ○（同じ。à mão を省いた） |

**`band.restore.question`**（app-B。`Views/BandRestore.swift`）

- ja: この手書きを終日の欄へ戻しますか？ 0:00 の所からは消えます。
- en: Move this handwriting back to the all-day area? It will leave 0:00 on this page.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 要将这些手写内容移回全天栏吗？移回后，0:00 处将不再显示。 | この手書きを終日の欄へ移し戻しますか？ 戻した後、0:00 の所には表示されなくなります。 | ○ |
| zh-Hant | 要將這些手寫內容移回整天欄嗎？移回後，0:00 處將不再顯示。 | この手書きを終日の欄へ移し戻しますか？ 戻した後、0:00 の所には表示されなくなります。 | ○ |
| ko | 이 손글씨를 종일 칸으로 되돌릴까요? 0:00 자리에서는 사라져요. | この手書きを終日の欄へ戻しましょうか？ 0:00 の場所からは消えます。 | ○ |
| fr | Remettre cette écriture manuscrite dans la zone « Journée entière » ? Elle ne sera plus à 0:00 sur cette page. | この手書きを「終日」の部分へ戻しますか？ このページの 0:00 にはもう無くなります。 | ○ |
| de | Diese Handschrift in den Bereich „Ganztägig“ zurückholen? Bei 0:00 steht sie dann nicht mehr. | この手書きを「終日」の部分へ取り戻しますか？ そうすると 0:00 の所にはもうありません。 | ○ |
| es | ¿Recuperar esta escritura a mano en la zona de todo el día? Dejará de estar a las 0:00 en esta página. | この手書きを終日の部分へ取り戻しますか？ このページの 0:00 には無くなります。 | ○ |
| it | Ripristinare questa scrittura a mano nell’area “Tutto il giorno”? Non sarà più alle 0:00 di questa pagina. | この手書きを「終日」の部分へ元に戻しますか？ このページの 0:00 にはもう無くなります。 | ○ |
| pt-BR | Restaurar esta escrita à mão na área de dia inteiro? Ela não ficará mais às 0:00 nesta página. | この手書きを終日の部分へ元に戻しますか？ このページの 0:00 にはもう残りません。 | ○ |

**`band.restore.otherDevice`**（app-B。`Views/BandRestore.swift`）

- ja: もう 1 台も 1.8 にしてから押してください。1.7 までの端末では見えなくなります。
- en: Update your other device to 1.8 before you tap Restore. Devices on 1.7 or earlier will no longer show this handwriting.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 请先将另一台设备也更新到 1.8，再轻点“移回”。在使用 1.7 或更早版本的设备上，将不再显示这些手写内容。 | 先にもう 1 台の装置も 1.8 に更新してから、「移し戻す」を軽く押してください。1.7 かそれより古い版の装置では、この手書きは表示されなくなります。 | ○ |
| zh-Hant | 請先將另一部裝置也更新到 1.8，再點一下「移回」。在使用 1.7 或更早版本的裝置上，將不再顯示這些手寫內容。 | 先にもう 1 台の装置も 1.8 に更新してから、「移し戻す」を 1 回押してください。1.7 かそれより古い版の装置では、この手書きは表示されなくなります。 | ○ |
| ko | 다른 기기도 1.8로 업데이트한 다음에 눌러 주세요. 1.7 이하 버전의 기기에서는 이 손글씨가 보이지 않게 돼요. | ほかの機器も 1.8 に更新した後で押してください。1.7 以下の版の機器では、この手書きが見えなくなります。 | ○ |
| fr | Mettez d’abord votre autre appareil à jour vers la version 1.8, puis touchez « Remettre ». Sur un appareil avec la version 1.7 ou une version antérieure, cette écriture manuscrite n’apparaîtra plus. | まずもう 1 台を 1.8 に更新し、それから「戻す」に触れてください。1.7 かそれより前の版の機器では、この手書きは出なくなります。 | ○ |
| de | Aktualisieren Sie zuerst auch Ihr anderes Gerät auf Version 1.8 und tippen Sie erst dann auf „Zurückholen“. Auf Geräten mit Version 1.7 oder älter wird diese Handschrift nicht mehr angezeigt. | 先にもう 1 台も 1.8 に更新し、それから「取り戻す」を軽く押してください。1.7 かそれより古い機器では、この手書きはもう表示されません。 | ○ |
| es | Antes de tocar “Recuperar”, actualice también su otro dispositivo a la versión 1.8. En un dispositivo con la versión 1.7 o anterior, esta escritura a mano dejará de mostrarse. | 「取り戻す」に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の機器では、この手書きは表示されなくなります。 | ○ |
| it | Prima di toccare “Ripristina”, aggiorni alla versione 1.8 anche l’altro dispositivo. Su un dispositivo con la versione 1.7 o precedente, questa scrittura a mano non verrà più mostrata. | 「元に戻す」に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の機器では、この手書きはもう表示されません。 | ○ |
| pt-BR | Antes de tocar em “Restaurar”, atualize também o outro dispositivo para a versão 1.8. Em um dispositivo com a versão 1.7 ou anterior, esta escrita à mão deixará de aparecer. | 「元に戻す」に触れる前に、もう 1 台も 1.8 に更新してください。1.7 かそれより前の機器では、この手書きは出なくなります。 | ○ |

**`band.restore.restore`**（app-B。`Views/BandRestore.swift`）

- ja: 戻す
- en: Restore

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 移回 | 移し戻す | ○ |
| zh-Hant | 移回 | 移し戻す | ○ |
| ko | 되돌리기 | 戻す | ○ |
| fr | Remettre | 戻す・戻し置く | ○（題は Rétablir だが、アプリの Rétablir は ↷「やり直す」で、隣の Annuler は ↶「取り消す」。並ぶと別の意味に見えるので使わない） |
| de | Zurückholen | 取り戻す | ○（relief.bandRestore.title と同じ語） |
| es | Recuperar | 取り戻す | ○ |
| it | Ripristina | 元に戻す | ○ |
| pt-BR | Restaurar | 元に戻す | ○ |

**`band.restore.cancel`**（app-B。`Views/BandRestore.swift`）

- ja: やめる
- en: Cancel

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 取消 | 取り消し | ○ |
| zh-Hant | 取消 | 取り消し | ○ |
| ko | 취소 | 取り消し | ○ |
| fr | Annuler | 取り消し | ○ |
| de | Abbrechen | 中止 | ○ |
| es | Cancelar | 取り消し | ○ |
| it | Annulla | 取り消し | ○ |
| pt-BR | Cancelar | 取り消し | ○ |

**`band.restore.done`**（app-B。`Views/CalendarRootScreen.swift`）

- ja: 終日の欄へ戻しました
- en: Moved back to the all-day area

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 已移回全天栏 | 終日の欄へ移し戻しました | ○ |
| zh-Hant | 已移回整天欄 | 終日の欄へ移し戻しました | ○ |
| ko | 종일 칸으로 되돌렸어요 | 終日の欄へ戻しました | ○ |
| fr | Écriture manuscrite remise dans la zone « Journée entière » | 手書きを「終日」の部分へ戻しました | ○ |
| de | Handschrift in den Bereich „Ganztägig“ zurückgeholt | 手書きを「終日」の部分へ取り戻しました | ○ |
| es | Escritura a mano recuperada en la zona de todo el día | 手書きを終日の部分へ取り戻しました | ○ |
| it | Scrittura a mano ripristinata nell’area “Tutto il giorno” | 手書きを「終日」の部分へ元に戻しました | ○ |
| pt-BR | Escrita à mão restaurada na área de dia inteiro | 手書きを終日の部分へ元に戻しました | ○ |

**`band.restore.failed`**（app-B。`Views/CalendarRootScreen.swift`）

- ja: 戻せませんでした。手書きは元の場所にあります。
- en: Could not move the handwriting. It is still where it was.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 无法移回。手写内容仍在原来的位置。 | 移し戻せません。手書きは元の位置のままです。 | ○ |
| zh-Hant | 無法移回。手寫內容仍在原來的位置。 | 移し戻せません。手書きは元の位置のままです。 | ○ |
| ko | 되돌리지 못했어요. 손글씨는 원래 자리에 있어요. | 戻せませんでした。手書きは元の場所にあります。 | ○ |
| fr | Impossible de remettre l’écriture manuscrite dans cette zone. Elle est restée là où elle était. | この部分へ手書きを戻せません。手書きは元の所に残っています。 | ○ |
| de | Die Handschrift konnte nicht zurückgeholt werden. Sie steht noch dort, wo sie war. | 手書きを取り戻せませんでした。手書きはまだ元の所にあります。 | ○ |
| es | No se ha podido recuperar la escritura a mano. Sigue donde estaba. | 手書きを取り戻せませんでした。元の所のままです。 | ○ |
| it | Impossibile ripristinare la scrittura a mano. Si trova ancora dov’era. | 手書きを元に戻せません。まだ元の所にあります。 | ○ |
| pt-BR | Não foi possível restaurar a escrita à mão. Ela continua onde estava. | 手書きを元に戻せませんでした。元の所のままです。 | ○ |

**`band.restore.none`**（app-B。`Views/CalendarRootScreen.swift`）

- ja: このページには、以前の終日の欄の手書きがありません。
- en: This page has no handwriting from the old all-day area.

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 此页面上没有以前写在全天栏的手写内容。 | このページには、以前終日の欄に書いた手書きはありません。 | ○ |
| zh-Hant | 此頁面上沒有以前寫在整天欄的手寫內容。 | このページには、以前終日の欄に書いた手書きはありません。 | ○ |
| ko | 이 페이지에는 이전 종일 칸의 손글씨가 없어요. | このページには、以前の終日の欄の手書きがありません。 | ○ |
| fr | Cette page ne contient pas d’ancienne écriture manuscrite de la zone « Journée entière ». | このページには、「終日」の部分の昔の手書きはありません。 | ○ |
| de | Auf dieser Seite gibt es keine frühere Handschrift aus dem Bereich „Ganztägig“. | このページには、「終日」の部分からの前の手書きはありません。 | ○ |
| es | En esta página no hay escritura a mano antigua de la zona de todo el día. | このページには、終日の部分の昔の手書きはありません。 | ○ |
| it | In questa pagina non c’è vecchia scrittura a mano dell’area “Tutto il giorno”. | このページには、「終日」の部分の昔の手書きはありません。 | ○ |
| pt-BR | Nesta página não há escrita à mão antiga da área de dia inteiro. | このページには、終日の部分の昔の手書きはありません。 | ○ |

**`band.restore.close`**（app-B。`Views/BandRestore.swift`）

- ja: この行を閉じる
- en: Close This Row

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 关闭此行 | この行を閉じる | ○ |
| zh-Hant | 關閉此行 | この行を閉じる | ○ |
| ko | 이 줄 닫기 | この行を閉じる | ○ |
| fr | Fermer cette ligne | この行を閉じる | ○ |
| de | Diese Zeile schließen | この行を閉じる | ○ |
| es | Cerrar esta línea | この行を閉じる | ○ |
| it | Chiudi questa riga | この行を閉じる | ○ |
| pt-BR | Fechar esta linha | この行を閉じる | ○ |

**`day.spoken.ink`**（app-Y。`Paper/DayAccessibility.swift`）

- ja: 手書きあり
- en: handwriting

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 有手写内容 | 手書きの内容あり | ○ |
| zh-Hant | 有手寫內容 | 手書きの内容あり | ○ |
| ko | 손글씨 있음 | 手書きあり | ○ |
| fr | écriture manuscrite | 手書き | ○ |
| de | Handschrift | 手書き | ○ |
| es | escritura a mano | 手書き | ○ |
| it | scrittura a mano | 手書き | ○ |
| pt-BR | escrita à mão | 手書き | ○ |

**`day.spoken.join`**（app-Y。`Paper/DayAccessibility.swift`）

- ja: %1$@、%2$@
- en: %1$@, %2$@

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | %1$@，%2$@ | %1$@、%2$@（全角のコンマ） | ○ |
| zh-Hant | %1$@，%2$@ | %1$@、%2$@（全角のコンマ） | ○ |
| ko | %1$@, %2$@ | %1$@, %2$@ | ○ |
| fr | %1$@, %2$@ | %1$@, %2$@ | ○ |
| de | %1$@, %2$@ | %1$@, %2$@ | ○ |
| es | %1$@, %2$@ | %1$@, %2$@ | ○ |
| it | %1$@, %2$@ | %1$@, %2$@ | ○ |
| pt-BR | %1$@, %2$@ | %1$@, %2$@ | ○ |

**`day.spoken.others.one`**（app-Y。`Paper/DayAccessibility.swift`）

- ja: ほかのページの写真・PDF・札 %@
- en: %@ photo, PDF, or label on other pages

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 其他页面上的照片、PDF 和标签共 %@ 个 | ほかのページの写真・PDF・札 合わせて %@ 個 | ○ |
| zh-Hant | 其他頁面上的照片、PDF 和標籤共 %@ 個 | ほかのページの写真・PDF・札 合わせて %@ 個 | ○ |
| ko | 다른 페이지의 사진, PDF, 라벨 %@개 | ほかのページの写真、PDF、札 %@ 個 | ○ |
| fr | %@ photo, PDF ou étiquette sur d’autres pages | ほかのページの写真か PDF か札 %@ | ○ |
| de | %@ Foto, PDF oder Etikett auf anderen Seiten | ほかのページの写真か PDF か札 %@ | ○ |
| es | %@ foto, PDF o etiqueta en otras páginas | ほかのページの写真か PDF か札 %@ | ○ |
| it | %@ foto, PDF o etichetta su altre pagine | ほかのページの写真か PDF か札 %@ | ○ |
| pt-BR | %@ foto, PDF ou etiqueta em outras páginas | ほかのページの写真か PDF か札 %@ | ○ |

**`day.spoken.others.other`**（app-Y。`Paper/DayAccessibility.swift`）

- ja: ほかのページの写真・PDF・札 %@
- en: %@ photos, PDFs, and labels on other pages

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 其他页面上的照片、PDF 和标签共 %@ 个 | ほかのページの写真・PDF・札 合わせて %@ 個 | ○ |
| zh-Hant | 其他頁面上的照片、PDF 和標籤共 %@ 個 | ほかのページの写真・PDF・札 合わせて %@ 個 | ○ |
| ko | 다른 페이지의 사진, PDF, 라벨 %@개 | ほかのページの写真、PDF、札 %@ 個 | ○ |
| fr | %@ photos, PDF et étiquettes sur d’autres pages | ほかのページの写真・PDF・札 %@ | ○ |
| de | %@ Fotos, PDFs und Etiketten auf anderen Seiten | ほかのページの写真・PDF・札 %@ | ○ |
| es | %@ fotos, PDF y etiquetas en otras páginas | ほかのページの写真・PDF・札 %@ | ○ |
| it | %@ foto, PDF ed etichette su altre pagine | ほかのページの写真・PDF・札 %@ | ○ |
| pt-BR | %@ fotos, PDFs e etiquetas em outras páginas | ほかのページの写真・PDF・札 %@ | ○ |

**替えた文 1: `NSCalendarsFullAccessUsageDescription`（iOS の許可の画面）と `onboarding.access.text`（初回の案内の 2 枚目）の終わり**

どちらも、最後の 1 文だけを替えました。前の文（用と、読み取りだけの許可が無い事）は 1.7 と同じ字です。許可の文は「1 文目」だけ、案内は「1 文目」と「2 文目」です。

- 1.7 までの ja: 許可は「予定はこの端末の中だけで扱い、外部には送りません。」、案内は「予定はこの端末の中だけで扱い、開発者やほかの誰にも送りません。」
- 替えるわけ: 1.8 のカードの小さな地図のために、予定の場所が Apple のマップのサービスへ送られるので、前の文は本当でなくなります。

| 言語 | 1 文目（許可・案内） | 訳し戻し | 2 文目（案内だけ） | 訳し戻し | 判定 |
| --- | --- | --- | --- | --- | --- |
| ja | 予定が開発者に届くことはありません。 | — | 予定の場所を小さな地図で見せるために、その場所だけが Apple のマップのサービスへ送られます。 | — | — |
| en | Your events are never sent to the developer. | あなたの予定が開発者に送られることは決してない。 | To show the place of an event on a small map, only that place is sent to Apple’s Maps service. | 予定の場所を小さな地図で見せるため、その場所だけが Apple のマップのサービスへ送られる。 | ○ |
| zh-Hans | 日程不会发送给开发者。 | 予定が開発者に送られることはない。 | 为了用小地图显示日程的地点，只有该地点会发送给 Apple 的地图服务。 | 予定の場所を小さな地図で見せるために、その場所だけが Apple の地図のサービスへ送られる。 | ○ |
| zh-Hant | 行程不會傳送給開發者。 | 予定が開発者に送られることはない。 | 為了用小地圖顯示行程的地點，只有該地點會傳送給 Apple 的地圖服務。 | 予定の場所を小さな地図で見せるために、その場所だけが Apple の地図のサービスへ送られる。 | ○ |
| ko | 일정은 개발자에게 전송되지 않아요. | 予定は開発者に送られません。 | 일정의 장소를 작은 지도로 보여 주기 위해, 그 장소만 Apple의 지도 서비스로 전송돼요. | 予定の場所を小さな地図で見せるために、その場所だけが Apple の地図サービスへ送られます。 | ○ |
| fr | Vos évènements ne sont jamais envoyés au développeur. | あなたの予定が開発者に送られることは決してない。 | Pour afficher le lieu d’un évènement sur une petite carte, seul ce lieu est envoyé au service de cartographie d’Apple. | 予定の場所を小さな地図に出すため、その場所だけが Apple の地図サービスへ送られる。 | ○ |
| de | Ihre Termine werden nie an den Entwickler gesendet. | あなたの予定が開発者に送られることは決してない。 | Damit der Ort eines Termins auf einem kleinen Kartenausschnitt erscheint, wird nur dieser Ort an den Kartendienst von Apple gesendet. | 予定の場所が小さな地図の一部に出るように、その場所だけが Apple の地図サービスへ送られる。 | ○（「小さな地図」は「地図の小さな一部」。Karte はカードの意味もあるので、地図と分かる語にした） |
| es | Sus eventos nunca se envían al desarrollador. | あなたの予定が開発者に送られることは決してない。 | Para mostrar el lugar de un evento en un pequeño mapa, solo se envía ese lugar al servicio de mapas de Apple. | 予定の場所を小さな地図で見せるため、その場所だけが Apple の地図サービスへ送られる。 | ○ |
| it | Gli eventi non vengono mai inviati allo sviluppatore. | 予定が開発者に送られることは決してない。 | Per mostrare il luogo di un evento su una piccola mappa, solo quel luogo viene inviato al servizio di mappe di Apple. | 予定の場所を小さな地図で見せるため、その場所だけが Apple の地図サービスへ送られる。 | ○ |
| pt-BR | Seus eventos nunca são enviados ao desenvolvedor. | あなたの予定が開発者に送られることは決してない。 | Para mostrar o local de um evento em um pequeno mapa, somente esse local é enviado ao serviço de mapas da Apple. | 予定の場所を小さな地図で見せるため、その場所だけが Apple の地図サービスへ送られる。 | ○ |

**決めた事**

1. **「戻す」の語**は、設定の行（`relief.bandRestore.title`）の動詞と同じです。fr だけは違い、題は Rétablir、ボタンと文は Remettre です。アプリの fr では Rétablir が ↷「やり直す」で、ボタンの隣の Annuler（やめる）は ↶「取り消す」と同じ字だからです。`MapPlaceWordsTests` が、どの言語でもボタンが ↶・↷・「やめる」の語でない事を見ます。
2. **注意の文**（`band.restore.otherDevice`）は、押すボタンの名前を引きました（en と同じ）。ja と ko は「押してください」だけで、名前は引いていません。
3. **終日の欄**は、GLOSSARY §14 の 4 の語です。ボタン・行の「戻す」は「元に戻す」（undo）ではなく、欄へ移す事なので、zh は 移回、ko は 되돌리기、de は Zurückholen です。
4. **手書きの線を数える語はありません**（「この手書き」）。zh の 这些・這些は「これらの」で、線が何本あってもよい形です。
5. **読み上げの「手書きあり」**は、ja・ko・zh は「あり」まで、ほかは名詞だけです（en と同じ。「3 件の予定、手書き」のように並ぶ）。
6. **「Apple」でなく「Apple のマップのサービス」**と書きました。中国本土では、Apple のマップのサービスの一部をほかの会社が行うと、Apple の公開の文にあるためです。「Apple へ」だけだと、そこで本当でなくなります。
7. **「カード」の語は書いていません**。初回の案内の時点では、読む人はカードをまだ知りません。「予定の場所を小さな地図で見せるために」と、用で書きました。地図が出ない時（つながらない時など）にも場所を送るので、「地図を見せる時だけ」とは書いていません。
8. **許可の文に 2 文目を足していません**。iOS の許可の画面は短い用の説明で、「開発者に届くことはありません」は地図があってもなくても本当です。場所の事は、案内・プライバシーポリシー・SUPPORT にあります。
9. **地図を外して出す時**（`ReliefFeatures.map` が false）は、案内の 2 文目を外します。`MapPlaceWordsTests` が、地図があるのに Apple と書いていない・無いのに書いてある、のどちらでも赤くなります。
10. **長さ**: 「戻す」の行は 1 行で、入らなければ 0.7 倍まで小さくなります。字の大きさ 13 の見積もりで、いちばん長い es が 339 pt、fr 326、de 323、en・it・pt-BR は 293 以下、ko 239、zh 192 です。ボタンは、いちばん長い de の Zurückholen が 99 pt です。**絵では見ていません。**

### 31.16 元を見ない逆翻訳と判定（紙 3。31.14・31.15 の 8 言語と、en の 1.8 の字、2026-12-24）

31.14・31.15 の訳（8 言語）と、1.8 のアプリの en の字を、訳を書いていない役が、訳だけの紙（キー・ja・使う所の無い物）から訳し戻しました。`relief.tip.press`・`relief.tip.pull`（一度だけの教え）の 8 言語も入っています（31.14・31.15 に行が無かった 2 キー。下の「教えの 2 キー」）。書き終えた後に、鍵と ja を開いて 1 行ずつ照らしました。全部の行は [back/app-1_8-3.md](back/app-1_8-3.md) です。

- **読んだ物**: 役が作った紙 3 だけ（394 行。アプリの字 275 行、新機能の文 50 行、SUPPORT.en 59 行、PRIVACY.en 9 行、宣伝の文の案 1 行）。店・SUPPORT・PRIVACY の結果は [REVIEW_1_8.md](REVIEW_1_8.md) に書く分（この節の終わり）。
- **元を見ないと言える所と言えない所**: 書き終えるまで（2026-12-24 02:47 JST）、`tools/l10n/`・GLOSSARY・この文書・契約・鍵は開いていません。ただし、仕事の指示の文に、ja の「以前の終日欄の手書きを戻す」の名前、終日の欄の手書きの決め、fr の Remettre を認めた事が書いてあり、先に知っていました。紙には en の行と英語の使い方のページも入っているので、後の行ほど、前の行を読んだ知識に助けられています。**母語の人の確認ではありません。**
- **判定は、逆翻訳を書いた同じ役です**（判定だけの別の役は立てていない）。
- **紙の字は今の字か**: 照らした時（枝 `r18-w-int3` 6cd76560・`r18-w-text` 16d143e9）、アプリの 275 行も、店・SUPPORT・PRIVACY の行も、今の字と同じでした（PRIVACY.en の 140 行は、紙では日本語の引用だけを伏せた）。1.8 で新しい 77 キー（アプリ 73・Kit 4）と、字を替えた 2 キーは、8 言語ともこの紙か 31.13 の紙のどちらかに、en は全部この紙に入っています。
- **結果**: × 1、△ 23、○ 251（アプリの 275 行）。訳はこの役では 1 つも替えていません。下の「替えるなら」の字は、手元の写しで `build.py` と `lint.py`（L-1〜L-14）を通してあります。

| 言語 | 行 | ○ | △ | × |
| --- | --- | --- | --- | --- |
| en | 78 | 63 | 15 | 0 |
| zh-Hans | 24 | 24 | 0 | 0 |
| zh-Hant | 24 | 24 | 0 | 0 |
| ko | 24 | 24 | 0 | 0 |
| fr | 25 | 23 | 2 | 0 |
| de | 25 | 24 | 1 | 0 |
| es | 25 | 24 | 1 | 0 |
| it | 25 | 22 | 3 | 0 |
| pt-BR | 25 | 23 | 1 | 1 |
| **計** | **275** | **251** | **23** | **1** |

複数形の 1 と 2 以上が同じ字の時は 1 行です（紙の行の数え方。31.13 の「組を 1 行」とは違う）。

**× と △ の行（24）**

| 番号 | キー | 言語 | 今の字 | 元を見ない逆翻訳 | 判定 | 理由 | 替えるなら |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 136 | `relief.tip.pull` | pt-BR | Mantenha o dedo parado por um instante e puxe para cima: ele vira do outro lado. | 指をしばらく止めたままにして、上へ引いてください: それが反対側に変わります。 〔?〕「ele（それ）」は文の上では「指」を指し、「指が裏返る」と読める。何が裏返るのか分からない。「vira do outro lado」も不自然 | × | 「ele」は文の上では「o dedo（指）」を指し、「指が裏返る」と読める。vira do outro lado もブラジルで言わない形 | Mantenha o dedo parado por um instante e puxe para cima: o bloco vira. |
| 33 | `band.restore.failed` | fr | Impossible de remettre l’écriture manuscrite dans cette zone. Elle est restée là où elle était. | 手書きをこのエリアに戻せません。手書きは元の所に残っています。 〔?〕「このエリア」がどこか、この文だけでは分からない | △ | お知らせだけが出るので「この部分」がどこか分からない | Impossible de remettre l’écriture manuscrite dans la zone « Journée entière ». Elle est restée là où elle était. |
| 40 | `relief.tip.pull` | fr | Maintenez le doigt un instant, puis tirez vers le haut : la case se retourne. | 指をしばらく置いたままにして、上へ引いてください: マスが裏返ります。 | △ | 教えは週・日のページの予定の板にも出る（`ReliefTap.slabs`）。case は日のマスだけの語 | Maintenez le doigt un instant, puis tirez vers le haut : la tuile se retourne. |
| 175 | `relief.tip.pull` | de | Kurz gedrückt halten und nach oben ziehen: Das Feld dreht sich um. | 短く押さえたままにして、上へ引く: マスが裏返ります。 | △ | 同じ（Feld は日のマスの語） | Kurz gedrückt halten und nach oben ziehen: Die Kachel dreht sich um. |
| 64 | `relief.tip.pull` | es | Mantenga el dedo un momento y tire hacia arriba: se da la vuelta. | 指をしばらく置いたまま、上へ引いてください: 裏返ります。 〔?〕何が裏返るのか主語が無い | △ | 何が裏返るのか主語が無い（ja も無い。通じるが、ほかの言語とそろえるなら板の語を足す） | Mantenga el dedo un momento y tire hacia arriba: la placa se da la vuelta. |
| 152 | `band.restore.none` | it | In questa pagina non c’è vecchia scrittura a mano dell’area “Tutto il giorno”. | このページには、「終日」エリアの古い手書きはありません。 〔不自然〕「non c’è vecchia scrittura a mano」は冠詞・形容詞の置き方が少し硬い | △ | 意味は同じ。non c’è vecchia scrittura は冠詞も nessuna も無くて硬い | In questa pagina non c’è nessuna vecchia scrittura a mano dell’area “Tutto il giorno”. |
| 155 | `relief.footer` | it | Se è attivo, i giorni con eventi o scrittura a mano e gli eventi delle pagine della settimana e del giorno sembrano tessere in rilievo, con colori più sobri. Se è disattivo, la carta torna piatta e con i colori di prima. In entram… | オンの場合、予定や手書きのある日と、週・日のページの予定は、浮き彫りのタイルのように、より控えめな色で見えます。オフの場合、紙は平らに戻り、以前の色になります。どちらの場合も、日や予定をタップするとその内容が開きます。この設定はデバイス一台ごとに効きます。 〔不自然〕「Se è disattivo」。普通は「disattivato」。何がオンなのか主語も無い | △ | 終わりの文が「どの端末にも効く」と読める（ja は「端末ごと」）。今のアプリの `settings.memoPaper.footer`・`settings.weekStart.footer` も同じ字。Se è attivo / disattivo は今のアプリの形なのでそのまま | …（終わりの文だけ）Questa impostazione vale solo per questo dispositivo. |
| 157 | `relief.tip.pull` | it | Tenga il dito fermo un attimo, poi tiri verso l’alto: la casella si gira. | 指を少しの間止めてから、上へ引いてください: マスが回ります（向きを変えます）。 | △ | 同じ（casella は日のマスだけの語） | Tenga il dito fermo un attimo, poi tiri verso l’alto: la tessera si gira. |
| 145 | `relief.footer` | pt-BR | Quando ativado, os dias com eventos ou escrita à mão e os eventos das páginas da semana e do dia parecem blocos em relevo, com cores mais sóbrias. Quando desativado, o papel volta a ser plano e a ter as cores de antes. Nos dois ca… | オンの時、予定や手書きのある日と、週・日のページの予定は、浮き彫りのブロックのように、より控えめな色で見えます。オフの時、紙はまた平らになり、以前の色になります。どちらの場合も、日や予定をタップするとその内容が開きます。この設定は各デバイスのものです。 〔不自然〕最後の文「Este ajuste é de cada dispositivo」は言い足りない（各デバイスで別々、の意味だと思う） | △ | 終わりの文が言い足りない（「各端末のものです」）。`settings.memoPaper.footer`・`settings.weekStart.footer` も同じ字 | …（終わりの文だけ）Este ajuste vale só para este dispositivo. |
| 99 | `relief.tip.pull` | en | Hold a moment, then pull up to flip it over. | 少しの間押さえ、それから上に引いて裏返す。 〔不自然〕「Hold a moment」は「一瞬待って」とも読める。普通は「Hold for a moment」 | △ | Hold a moment は「ちょっと待って」とも読める | Hold for a moment, then pull up to flip it over. |
| 103 | `band.restore.row` | en | Handwriting from the old all-day area (restore) | 古い終日エリアの手書き（復元） 〔二通り〕「古いエリア」にあった手書きとも、エリアの古い手書きとも読める | △ | 「昔の欄」の手書きとも読める。ja は「以前この欄に書いた」 | Handwriting you wrote here earlier (restore) |
| 106 | `band.restore.question` | en | Move this handwriting back to the all-day area? It will leave 0:00 on this page. | この手書きを終日エリアに戻しますか？このページの 0:00 から離れます。 〔二通り〕「It will leave 0:00 on this page」は「このページに 0:00 を残す」とも読める | △ | 「このページに 0:00 を残す」とも読める | Move this handwriting back to the all-day area? It will no longer appear at 0:00 on this page. |
| 111 | `relief.bandRestore.title` | en | Bring Back Old All-Day Handwriting | 古い終日の手書きを戻す（取り戻す） | △ | 題だけ Bring Back で、行とボタンは Restore。ja はどれも「戻す」 | Restore Old All-Day Handwriting |
| 114 | `relief.bandRestore.text` | en | Handwriting from the all-day area of an older version is now near 0:00 on the week or day page. Open that page, and a line in the all-day area offers to bring it back. Update your other device to 1.8 before you tap it: on a device… | 古いバージョンの終日エリアの手書きは、今は週または日のページの 0:00 の近くにあります。そのページを開くと、終日エリアの 1 行が、それを戻すことを提案します。タップする前に、もう 1 台のデバイスを 1.8 にアップデートしてください: 1.7 以前のデバイスでは、手書きは元の場所から離れ、終日エリアにも表示されません（削除はされていません）。 | △ | leaves its old place は「元の場所を離れる」で、消える事が伝わりにくい。line は手書きの線とも読める（× の名前は Close This Row） | Handwriting you made in the all-day area with an older version is now near 0:00 on the week or day page. Open that page, and a row in the all-day area offers to restore it. Update your other device to 1.8 before you tap it: on a device with 1.7 or earlier, the handwriting disappears from its old place and is not shown in the all-day area either (it is not deleted). |
| 115 | `relief.footer` | en | When this is on, days with events or handwriting, and the events on week and day pages, look like raised tiles, in calmer colors. When it is off, the paper is flat and in the colors of before. Tapping a day or an event opens its c… | オンの時、予定や手書きのある日と、週・日のページの予定は、盛り上がったタイルのように、より落ち着いた色で見えます。オフの時、紙は平らで、前の色です。どちらでも、日や予定をタップするとその内容が開きます。この設定はこのデバイスだけのものです。 〔不自然〕「in the colors of before」 | △ | in the colors of before は英語として不自然 | When this is on, days with events or handwriting, and the events on week and day pages, look like raised tiles, in calmer colors. When it is off, the paper goes back to the flat look and the colors it had before. Tapping a day or an event opens its contents either way. This setting is for this device only. |
| 117 | `band.restore.none` | en | This page has no handwriting from the old all-day area. | このページには、古い終日エリアの手書きはありません。 〔二通り〕103 と同じ | △ | 103 と同じ | This page has no earlier handwriting from the all-day area. |
| 122 | `demo.card.memo` | en | ■ What to bring ⏎ - Pens and the handout ⏎ - Last year’s photos ⏎  ⏎ ■ Plan ⏎ 10:00 Welcome ⏎ 10:15 Look back at last year. Everyone names one thing that went well and one thing to change. ⏎ 10:45 Share out this year’s jobs ⏎  ⏎ ■… | ■ 持ってくる物 ⏎ - ペンと配布資料 ⏎ - 去年の写真 ⏎  ⏎ ■ 予定 ⏎ 10:00 歓迎 ⏎ 10:15 去年を振り返る。全員が、うまくいったことを一つと、変えたいことを一つ挙げる。 ⏎ 10:45 今年の仕事を分ける ⏎  ⏎ ■ 決めること ⏎ - 日にちと集合時間 ⏎ - 昼食の数 ⏎ - 雨ならどこへ行くか ⏎  ⏎ ■ 終わったら ⏎ 会場に鍵を返し、写真をみんなに送る。次の集まりは来月の最初の週。 〔二通り〕「Return the… | △ | 最後の段だけ。「鍵を会場に返す」とも読める（見本の字。困らない） | …（最後の段の 1 文目だけ）Return the hall key and send the photos to everyone. |
| 348 | `card.unlinked` | en | Handwriting Without an Event | 予定の無い手書き | △ | 「結び先」の語が無い。31.13 の △ 5 つと同じ理由でこのまま | （替えない） |
| 350 | `card.nearby` | en | Written Nearby | そばに書いたもの 〔?〕これだけでは何の「そば」か分からない | △ | 何の「そば」か、節の名前だけでは分からない | Written Near This Event |
| 351 | `card.nowHere` | en | Here Now | 今ここ 〔?〕「今この人（物）がここにいる」とも「今はここ（この時刻）」とも読める。英語の札としては珍しい | △ | 英語の札として無い言い方で、「今この人がここにいる」とも読める。印は今の時刻の節の上に出る | Now |
| 354 | `card.chip.done` | en | Done | 完了 | △ | iOS の Done は「完了」のボタンの字（カレンダーの fr は OK、de は Fertig）。閉じるボタンに見える。ほかの 8 言語は iOS の Ended の訳 | Ended |
| 369 | `card.alarm.atStart` | en | At start time | 開始時刻に | △ | 意味は同じ。iOS のカレンダーの英語は At time of event で、fr・es・it・pt-BR の訳はその iOS の訳。en の元の字だけが違う | At time of event |
| 385 | `card.showOnPaper` | en | Show on the Paper | 紙の上で表示 〔?〕「紙の上に見せる」。挿入した元のページで見せる、の意味は説明が無いと弱い | △ | the が付くと少し不自然。SUPPORT に説明があり、通じる | （替えない） |
| 387 | `card.showSource` | en | Show on Its Page | 書いたページで表示（それのページで表示） | △ | Its が何か、言い方が幼い。ほかの 8 言語は「元のページ」 | Show on Original Page（替える時は SUPPORT.en の 313 行も） |

**○ にしたが、書き留めた行**

| 番号 | キー | 言語 | 今の字 | 元を見ない逆翻訳 | 理由 |
| --- | --- | --- | --- | --- | --- |
| 16 | `relief.title` | zh-Hans | 立体格子 | 立体のマス 〔二通り〕「立体格子」だけだと「3D の格子・方眼」とも読める。設定の見出しとしては通じる | 「3D の方眼」とも読めたが、設定の「显示」の節のスイッチの名前で、説明がすぐ下にある（GLOSSARY §14 の 15） |
| 31 | `relief.bandRestore.title` | fr | Rétablir l’ancienne écriture manuscrite de « Journée entière » | 「終日」の以前の手書きを元に戻す（復元する） 〔不自然〕ではないが、ボタンは「Remettre」、ここは「Rétablir」で言葉が 2 つ | 題は Rétablir、ボタンは Remettre。31.15 の決めた事 1 のとおり（リードが認めた） |
| 44 | `demo.card.place` | fr | Salle Verte, 2e étage | 緑の間（ホール）、2e étage（フランスの数え方では日本の 3 階） | フランスの数え方では日本の 3 階。架空の場所で、字の「2」をそろえた物（31.14） |
| 65 | `demo.card.place` | es | Salón Verde, 2.º piso | 緑のサロン、2 階（国により日本の 3 階） | 同じ（国による） |
| 80 | `band.restore.otherDevice` | ko | 다른 기기도 1.8로 업데이트한 다음에 눌러 주세요. 1.7 이하 버전의 기기에서는 이 손글씨가 보이지 않게 돼요. | ほかのデバイスも 1.8 にアップデートしてから押してください。1.7 以下のバージョンのデバイスでは、この手書きは見えなくなります。 〔?〕何を押すのかは書いていない（すぐ下のボタンと分かれば通じる） | 押す物の名前が無いのは ja と同じ。すぐ下にボタンがある |
| 137 | `demo.card.place` | pt-BR | Salão Verde, 2º andar | 緑のサロン、2º andar（ブラジルでは日本の 3 階のことが多い） | 同じ（ブラジル） |
| 159 | `demo.card.place` | it | Sala Verde, 2º piano | 緑の間、2º piano（イタリアの数え方では日本の 3 階） | 同じ（イタリア） |
| 165 | `relief.tip.press` | it | Tocchi per aprire | タップして開く（敬語の命令） 〔不自然〕Apple のイタリア語は「Tocca per aprire」 | Tocchi は今のアプリの Lei の形（`card.showAllEvents`・`toolbar.colorPanel.hint` と同じ。GLOSSARY §1） |
| 186 | `demo.card.place` | de | Grüner Saal, 2. Stock | 緑の間、2. Stock（ドイツの数え方では日本の 3 階） | 同じ（ドイツ） |
| 221 | `relief.title` | zh-Hant | 立體格子 | 立体のマス 〔二通り〕16 と同じ | 同じ |
| 358 | `card.contents` | en | Contents | 内容（または目次） 〔二通り〕「Contents」は「目次」とも読める | メモの見出しの一覧の頭に出るので「目次」と分かる |

**教えの 2 キー**（app-F。`Views/ReliefTip.swift`。31.14・31.15 に無かった行）

**`relief.tip.press`**

- ja: 押すと開きます
- en: Tap to Open

| 言語 | 訳 | 元を見ない逆翻訳 | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 轻点即可打开 | 軽くタップすると開けます | ○ |
| zh-Hant | 點一下即可打開 | タップすると開けます | ○ |
| ko | 누르면 열려요 | 押すと開きます | ○ |
| fr | Touchez pour ouvrir | タップして開く | ○ |
| de | Zum Öffnen tippen | タップして開く | ○ |
| es | Toque para abrir | タップして開く | ○ |
| it | Tocchi per aprire | タップして開く（敬語の命令） 〔不自然〕Apple のイタリア語は「Tocca per aprire」 | ○ |
| pt-BR | Toque para abrir | タップして開く | ○ |

**`relief.tip.pull`**

- ja: 指を少し止めて上に引くと、くるりと裏返ります
- en: Hold a moment, then pull up to flip it over.

| 言語 | 訳 | 元を見ない逆翻訳 | 判定 |
| --- | --- | --- | --- |
| zh-Hans | 手指稍停片刻再向上拉，就会翻转过来 | 指を少し止めてから上に引くと、ひっくり返ります | ○ |
| zh-Hant | 手指稍停片刻再向上拉，就會翻轉過來 | 指を少し止めてから上に引くと、ひっくり返ります | ○ |
| ko | 손가락을 잠깐 멈췄다가 위로 당기면 빙글 뒤집혀요 | 指を少し止めてから上へ引くと、くるりと裏返ります | ○ |
| fr | Maintenez le doigt un instant, puis tirez vers le haut : la case se retourne. | 指をしばらく置いたままにして、上へ引いてください: マスが裏返ります。 | △ |
| de | Kurz gedrückt halten und nach oben ziehen: Das Feld dreht sich um. | 短く押さえたままにして、上へ引く: マスが裏返ります。 | △ |
| es | Mantenga el dedo un momento y tire hacia arriba: se da la vuelta. | 指をしばらく置いたまま、上へ引いてください: 裏返ります。 〔?〕何が裏返るのか主語が無い | △ |
| it | Tenga il dito fermo un attimo, poi tiri verso l’alto: la casella si gira. | 指を少しの間止めてから、上へ引いてください: マスが回ります（向きを変えます）。 | △ |
| pt-BR | Mantenha o dedo parado por um instante e puxe para cima: ele vira do outro lado. | 指をしばらく止めたままにして、上へ引いてください: それが反対側に変わります。 〔?〕「ele（それ）」は文の上では「指」を指し、「指が裏返る」と読める。何が裏返るのか分からない。「vira do outro lado」も不自然 | × |

**決める時の助け**

1. **教えの 2 行目（`relief.tip.pull`）**は、年・月のページでは日のマス、週・日のページでは予定の板が 1 つ傾いて出ます。だから「マス」の語（case・casella・Feld・célula）でなく、GLOSSARY §14 の 16 の「浮いた板」の語（tuile・tessera・Kachel・placa・bloco）が合います。
2. **`card.chip.done` の Ended**: iOS 27.2 の英語の字の表で、終わった物の札は Ended です（fr Terminé・de Beendet・it Terminato・zh-Hans 已结束＝今の 8 言語の訳と同じ組）。Done は閉じるボタンの字（fr OK・de Fertig・it Fine）です。
3. **`card.alarm.atStart`**: iOS のカレンダーの英語は At time of event（fr À l’heure de l’évènement）です。GLOSSARY §14 の 13 は「iOS の字」と書いていますが、en・ko（iOS は 이벤트 시간）・zh-Hant（iOS は 行程的發生時間）は iOS の字ではありません。ko・zh-Hant は意味が同じで自然なので、そのままでよいと見ました。
4. **`card.nowHere`**: Now にすると `card.chip.now` と同じ字になります。同じカードに 2 つ出ても、どちらも「今」で意味は同じです。替えない時は △ のまま（通じない字ではない）。
5. **長さ**（31.11 と同じ測り方）: `band.restore.row` 293 → 276 pt、`relief.bandRestore.title` 281 → 256、`card.chip.done` 31 → 38（字 12）、`card.nowHere` 57 → 26、`card.nearby` 126 → 196、`card.showSource` 136 → 178（メニューは折れる）。絵では見ていません。
6. **GLOSSARY §14 も直す行**（替えた時）: 7（en の「元のページで見る」）、10（en の「いまここ」）、11（en の「そばに書いたこと」）、13（en の「開始時刻」）、17（en の題）と、決めたことの「en は Done」の文。

### 31.17 31.16 の後に替えた字（2026-12-24、枝 `r18-w-int3`）

31.16 の × 1 と △ 23 のうち、20 の字を「替えるなら」の字へ替えました（`relief.tip.pull` は 6 言語）。31.1〜31.15 の表の字は、書いた時のままです。**今の字はこの表です。** 替えた字の、元を見ない逆翻訳は 31.20 に（その時に、en・fr・es・it・pt-BR の字をもう一度直した）。

| キー | 言語 | 今の字 |
| --- | --- | --- |
| `relief.tip.pull` | pt-BR | Mantenha o dedo parado por um instante e puxe para cima: o bloco vira. |
| `relief.tip.pull` | fr | Maintenez le doigt un instant, puis tirez vers le haut : la tuile se retourne. |
| `band.restore.failed` | fr | Impossible de remettre l’écriture manuscrite dans la zone « Journée entière ». Elle est restée là où elle était. |
| `relief.tip.pull` | de | Kurz gedrückt halten und nach oben ziehen: Die Kachel dreht sich um. |
| `relief.tip.pull` | es | Mantenga el dedo un momento y tire hacia arriba: la placa se da la vuelta. |
| `relief.tip.pull` | it | Tenga il dito fermo un attimo, poi tiri verso l’alto: la tessera si gira. |
| `band.restore.none` | it | In questa pagina non c’è nessuna vecchia scrittura a mano dell’area “Tutto il giorno”. |
| `relief.tip.pull` | en | Hold for a moment, then pull up to flip it over. |
| `band.restore.row` | en | Handwriting you wrote here earlier (restore) |
| `band.restore.question` | en | Move this handwriting back to the all-day area? It will no longer appear at 0:00 on this page. |
| `relief.bandRestore.title` | en | Restore Old All-Day Handwriting |
| `relief.bandRestore.text` | en | Handwriting you made in the all-day area with an older version is now near 0:00 on the week or day page. Open that page, and a row in the all-day area offers to restore it. Update your other device to 1.8 before you tap it: on a device with 1.7 or earlier, the handwriting disappears from its old place and is not shown in the all-day area either (it is not deleted). |
| `relief.footer` | en | When this is on, days with events or handwriting, and the events on week and day pages, look like raised tiles, in calmer colors. When it is off, the paper goes back to the flat look and the colors it had before. Tapping a day or an event opens its contents either way. This setting is for this device only. |
| `band.restore.none` | en | This page has no earlier handwriting from the all-day area. |
| `demo.card.memo` | en | （終わりの段だけ）Return the hall key and send the photos to everyone. |
| `card.nearby` | en | Written Near This Event |
| `card.nowHere` | en | Now |
| `card.chip.done` | en | Ended |
| `card.alarm.atStart` | en | At time of event |
| `card.showSource` | en | Show on Original Page |

**替えなかった 4 行**

- `card.unlinked`・`card.showOnPaper`（en）: 31.16 の案も「替えない」。
- `relief.footer`（it・pt-BR）の終わりの文: 前からある 2 つの説明（`settings.memoPaper.footer`・`settings.weekStart.footer`）と同じ文で、1.8 はほかのキーの字を替えない（契約 §2.1）。1 つだけ替えると、同じ設定の画面で言い方が割れる。3 つをいっしょに替えるのは、次に設定の字を触る時。

GLOSSARY §14 の 7・10・11・13・17 と「済み」の札の決め、SUPPORT.en の 304・313・321 行（`r18-w-text`）も同じ字へ直しました。PRIVACY.en の 51 行の案は、本人の承認を待つ下書きの一部なので、[REVIEW_1_8.md](REVIEW_1_8.md) の 1.13 に置いて伺います。

### 31.18 表示していないカレンダーのお知らせ（2 キー、2026-12-28、枝 `r18-v`）

契約 0r-109 の 2 つの文です。1 つ目は予定の画面のカレンダーの行の下、2 つ目は保存の後のお知らせ（6 秒）に出ます。設定の節と行の名前は、どの言葉でも今の `settings.title` と `settings.calendar.shown` の字のままです（字の照合で確かめた）。

> **元を見ない逆翻訳は 31.20 に。今の字も 31.20 です**（下の表は書いた時の字）。下の訳し戻しと判定は、訳を書いた同じ役の物です。母語の人の確認でもありません。**文は本人の承認をまだいただいていません**（確認ページで伺います）。

**`event.calendarHiddenNote`**（`Views/EventEditorSheet.swift`）

- ja: このカレンダーは表示していないので、予定はページに出ません。設定の「表示するカレンダー」で表示できます。

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| en | This calendar is not shown, so the event will not appear on the pages. You can show it in Settings > Calendars to Show. | このカレンダーは表示されていないので、予定はページに出ません。設定の「表示するカレンダー」で表示できます。 | ○ |
| zh-Hans | 此日历未显示，所以日程不会出现在页面上。可以在设置的“显示的日历”中将其显示。 | このカレンダーは表示されていないので、予定はページに出ません。設定の「表示するカレンダー」で表示できます。 | ○ |
| zh-Hant | 此行事曆未顯示，所以行程不會出現在頁面上。可以在設定的「顯示的行事曆」中將其顯示。 | 同じ | ○ |
| ko | 이 캘린더는 표시되지 않아서 일정이 페이지에 나타나지 않아요. 설정의 ‘표시할 캘린더’에서 표시할 수 있어요. | このカレンダーは表示されないので、予定がページに出ません。設定の「表示するカレンダー」で表示できます。 | ○ |
| fr | Ce calendrier n’est pas affiché, donc l’évènement n’apparaîtra pas sur les pages. Vous pouvez l’afficher dans Réglages > Calendriers à afficher. | このカレンダーは表示されていないので、予定はページに出ません。設定 > 表示するカレンダー で表示できます。 | ○ |
| de | Dieser Kalender wird nicht angezeigt, daher erscheint der Termin nicht auf den Seiten. Sie können ihn unter „Einstellungen“ > „Angezeigte Kalender“ einblenden. | このカレンダーは表示されないので、予定はページに出ません。「設定」>「表示されるカレンダー」で出せます。 | ○ |
| es | Este calendario no se muestra, así que el evento no aparecerá en las páginas. Puede mostrarlo en Ajustes > Calendarios que se muestran. | このカレンダーは表示されていないので、予定はページに出ません。設定 > 表示されるカレンダー で表示できます。 | ○ |
| it | Questo calendario non è mostrato, quindi l’evento non apparirà nelle pagine. Può mostrarlo in Impostazioni > Calendari da mostrare. | このカレンダーは表示されていないので、予定はページに出ません。設定 > 表示するカレンダー で表示できます。 | ○ |
| pt-BR | Este calendário não é exibido, então o evento não aparecerá nas páginas. Você pode exibi-lo em Ajustes > Calendários exibidos. | このカレンダーは表示されていないので、予定はページに出ません。設定 > 表示されるカレンダー で表示できます。 | ○ |

**`toast.event.hiddenCalendar`**（`Calendar/EventCalendarMove.swift`）

- ja: 保存しました。「%@」は表示していないカレンダーなので、予定はページに出ません。

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| en | Saved. “%@” is not shown, so the event will not appear on the pages. | 保存しました。「%@」は表示されていないので、予定はページに出ません。 | ○ |
| zh-Hans | 已保存。“%@”未显示，所以日程不会出现在页面上。 | 保存済み。「%@」は表示されていないので、予定はページに出ません。 | ○ |
| zh-Hant | 已儲存。「%@」未顯示，所以行程不會出現在頁面上。 | 同じ | ○ |
| ko | 저장했어요. ‘%@’ 캘린더는 표시되지 않아서 일정이 페이지에 나타나지 않아요. | 保存しました。「%@」カレンダーは表示されないので、予定がページに出ません。 | ○ |
| fr | Enregistré. « %@ » n’est pas affiché, donc l’évènement n’apparaîtra pas sur les pages. | 保存しました。「%@」は表示されていないので、予定はページに出ません。 | ○ |
| de | Gesichert. „%@“ wird nicht angezeigt, daher erscheint der Termin nicht auf den Seiten. | 保存しました。「%@」は表示されないので、予定はページに出ません。 | ○ |
| es | Guardado. “%@” no se muestra, así que el evento no aparecerá en las páginas. | 保存しました。「%@」は表示されていないので、予定はページに出ません。 | ○ |
| it | Salvato. “%@” non è mostrato, quindi l’evento non apparirà nelle pagine. | 保存しました。「%@」は表示されていないので、予定はページに出ません。 | ○ |
| pt-BR | Salvo. “%@” não é exibido, então o evento não aparecerá nas páginas. | 保存しました。「%@」は表示されていないので、予定はページに出ません。 | ○ |

### 31.19 書こうとして止められた時の先頭の文（1 組、2026-12-28、枝 `r18-v`）

契約 0r-117。2026-12-27 のレビュー（[REVIEWS.md](../REVIEWS.md) の 2）を受けて、試用できる人には「無料」を先に言います。前の形（`paywall.blockedLead` に `paywall.blockedTrial` を続けた 2 文）の代わりで、`paywall.blockedTrial` の組は消しました。試用の対象外の人の文（`paywall.blockedLead`）は同じです。

> **元を見ない逆翻訳は 31.20 に。今の字も 31.20 です**（下の表は書いた時の字）。下の訳し戻しと判定は、訳を書いた同じ役の物です。母語の人の確認でもありません。**文は本人の承認をまだいただいていません**（確認ページで伺います）。

**`paywall.blockedTrialFirst.other`**（`Views/PaywallSheet.swift`。`.one` は 1 日の形で、試用が 14 日の今は出ない）

- ja: 最初の %@ 日間は無料です。お試しを始めると、書く・消す・予定を作ることができます。

| 言語 | 訳 | 訳し戻し（訳を書いた役） | 判定 |
| --- | --- | --- | --- |
| en | The first %@ days are free. Start the free trial to write, erase or create events. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用を始めてください。 | ○ |
| zh-Hans | 前 %@ 天免费。开始免费试用后，即可书写、擦除或创建日程。 | 最初の %@ 日間は無料。無料の試用を始めると、書く・消す・予定を作ることができます。 | ○ |
| zh-Hant | 前 %@ 天免費。開始免費試用後，即可書寫、擦除或製作行程。 | 同じ | ○ |
| ko | 처음 %@일은 무료예요. 무료 체험을 시작하면 쓰기, 지우기, 일정 만들기를 할 수 있어요. | 最初の %@ 日は無料です。無料体験を始めると、書く・消す・予定作りができます。 | ○ |
| fr | Les %@ premiers jours sont gratuits. Commencez l’essai gratuit pour écrire, effacer ou créer des évènements. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用を始めてください。 | ○ |
| de | Die ersten %@ Tage sind kostenlos. Starten Sie die kostenlose Testphase, um zu schreiben, zu radieren und Termine zu erstellen. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用期間を始めてください。 | ○ |
| es | Los primeros %@ días son gratis. Inicie la prueba gratuita para escribir, borrar o crear eventos. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用を始めてください。 | ○ |
| it | I primi %@ giorni sono gratis. Inizi la prova gratuita per scrivere, cancellare o creare eventi. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用を始めてください。 | ○ |
| pt-BR | Os primeiros %@ dias são grátis. Comece o teste grátis para escrever, apagar ou criar eventos. | 最初の %@ 日間は無料です。書く・消す・予定を作るには、無料の試用を始めてください。 | ○ |

### 31.20 元を見ない逆翻訳と判定（紙 4・紙 5。31.17〜31.19 の字と、店の新機能の文・説明の段落、2026-12-29、枝 `r18-v`）

日本語の元を知らない別の役（言葉の組ごとに 3 人、2 回とも別の人）が、訳だけを並べた紙から日本語へ訳し戻しました。母語の人の確認ではありません。**文は本人の承認をまだいただいていません**（確認ページで伺います）。

- **1 回目**（紙 4）: 157 行のうち 80 行に指摘（軽い物と、空の行への指摘を含む）。大きい物は 3 つ。
  1. 「書く・消す・予定を作る」の訳が、en・fr・es・it・pt-BR・zh-Hans・zh-Hant で「予定を書く・予定を消す・予定を作る」と読めた。どれも目的語を分けた（手で書く、書いた字を消す、予定を作る）。
  2. 店の説明の無料の段落で、何が有料になるのかが es・it・pt・en に無かった（定期購読と書いた）。解約の期限も「試用中に」だけだったので、日本語も含めて全部「終わる 24 時間前までに」に直した（規約・SUPPORT・アプリの購入の画面と同じ）。
  3. 「表示していないカレンダー」の文の代名詞が、en・fr・de・es・it・pt-BR で「予定」を指すとも読めた（「カレンダー」と書いた）。
- **2 回目**（紙 5。直した行だけ、73 行）: 意味の違いは 0、軽い指摘 12。そのうち 10 を直した。直した後の字の訳し戻しは、していない（小さい言い回しだけ）。
- **直さなかった物**: zh-Hant の「製作行程」（用語集の語で、Apple の iPhone の使用説明書の台湾の版の題「在 iPhone 上的「行事曆」中製作和編輯行程」と同じ）。fr の「RDV」と、pt-PT の「Ajustes › Exibição」（画面の字のまま）。ko の「주 페이지」など（画面の語。店の文では「주·일 페이지」と並べて、読み違えにくくした）。en の「your other device」（元が「もう 1 台」）。de・fr・es の「手書き」の語（用語集のまま）。
- **前の版からの同じ字の持ち越し**: `paywall.blockedLead` と `toast.readOnly`（同じ「予定を消す」の読み違えがある）、`paywall.trialRest` と `settings.purchase.footer.trial`（「試用中に解約すれば」だけ。購入の画面には 24 時間前の文が別にある）は、公開した字なので 1.8 では替えない。次の版の候補。

アプリの字（替えた後。`paywall.blockedTrialFirst` は 1 日の形も同じ直し）:

| キー | 言語 | 今の字 | 元を見ない逆翻訳（2 回目） | 判定 |
| --- | --- | --- | --- | --- |
| `band.restore.row` | en | Restore handwriting you wrote here earlier | 以前ここに書いた手書きを復元する | ○ |
| `relief.bandRestore.text` | en | Handwriting you wrote in the all-day area with an older version is now near 0:00 on the week or day page. Open that page, and a row in the all-day area offers to restore it. Before you tap that row, update your other device to 1.8: on a device with 1.7 or earlier, the handwriting disappears from its old place and is not shown in the all-day area either (it is not deleted). | 古いバージョンで終日の領域に書いた手書きは、今は週または日のページの 0:00 の近くにあります。そのページを開くと、終日の領域にある行が、それを復元するかどうかを示します。その行をタップする前に、もう一方のデバイスを 1.8 にアップデートしてください。1.7 以前のデバイスでは、手書きは元の場所から消え、終日の領域にも表示されません（削除されるわけではありません）。 | △ |
| `relief.footer` | en | When this is on, days with events or handwriting, and the events on week and day pages, look like raised tiles, in calmer colors. When it is off, the paper goes back to the flat look and the colors it had before. Either way, tapping a day or an event opens its card. This setting is for this device only. | これがオンのとき、予定または手書きのある日と、週と日のページの予定は、浮き上がったタイルのように見え、色はより落ち着いたものになります。オフのときは、紙は以前の平らな見た目と以前の色に戻ります。どちらの場合も、日または予定をタップするとそのカードが開きます。この設定はこのデバイスだけのものです。 | ○ |
| `demo.card.memo` | en | ■ What to bring ⏎ - Pens and the handout ⏎ - Last year’s photos ⏎  ⏎ ■ Plan ⏎ 10:00 Welcome ⏎ 10:15 Look back at last year. Everyone names one thing that went well and one thing to change. ⏎ 10:45 Divide up this year’s jobs ⏎  ⏎ ■ To decide ⏎ - The date and the meeting time ⏎ - How many lunches ⏎ - Where to go if it rains ⏎  ⏎ ■ Afterwards ⏎ Return the hall key and send the photos to everyone. The next meeting is in the first week of next month. | ■ 持ち物 ⏎ - ペンと配布資料 ⏎ - 去年の写真 ⏎  ⏎ ■ 予定（進行） ⏎ 10:00 開会のあいさつ（歓迎） ⏎ 10:15 去年を振り返る。全員が、うまくいったことを 1 つと、変えたいことを 1 つ挙げる。 ⏎ 10:45 今年の仕事を分担する ⏎  ⏎ ■ 決めること ⏎ - 日にちと集合時刻 ⏎ - 昼食の数 ⏎ - 雨の場合の行き先 ⏎  ⏎ ■ 終わった後 ⏎ 会場の鍵を返し、写真を全員に送る。次の会合は来月の第 1 週。 | ○ |
| `event.calendarHiddenNote` | en | This calendar is not shown, so the event will not appear on the pages. You can show the calendar in Settings > Calendars to Show. | このカレンダーは表示されていないため、予定はページに表示されません。カレンダーは「設定」>「表示するカレンダー」で表示できます。 | ○ |
| `event.calendarHiddenNote` | fr | Ce calendrier n’est pas affiché, donc l’évènement n’apparaîtra pas sur les pages. Vous pouvez afficher ce calendrier dans Réglages > Calendriers à afficher. | このカレンダーは表示されていないため、予定はページに表示されません。このカレンダーは「設定」>「表示するカレンダー」で表示できます。 | ○ |
| `event.calendarHiddenNote` | de | Dieser Kalender wird nicht angezeigt, daher erscheint der Termin nicht auf den Seiten. Sie können den Kalender unter „Einstellungen“ > „Angezeigte Kalender“ einblenden. | このカレンダーは表示されていないため、予定はページに表示されません。カレンダーは「設定」>「表示されるカレンダー」で表示させることができます。 | ○ |
| `event.calendarHiddenNote` | es | Este calendario no se muestra, así que el evento no aparecerá en las páginas. Puede mostrar el calendario en Ajustes > Calendarios que se muestran. | このカレンダーは表示されていないので、予定はページに現れません。カレンダーは「設定」>「表示されるカレンダー」で表示できます。 | ○ |
| `event.calendarHiddenNote` | it | Questo calendario non è mostrato, quindi l’evento non apparirà nelle pagine. Può mostrare il calendario in Impostazioni > Calendari da mostrare. | このカレンダーは表示されていないので、予定はページに現れません。カレンダーは「設定」>「表示するカレンダー」で表示できます。 | ○ |
| `event.calendarHiddenNote` | pt-BR | Este calendário não é exibido, então o evento não aparecerá nas páginas. Você pode exibir o calendário em Ajustes > Calendários exibidos. | このカレンダーは表示されていないので、予定はページに現れません。カレンダーは「設定」>「表示されるカレンダー」で表示できます。 | ○ |
| `event.calendarHiddenNote` | zh-Hans | 此日历未显示，所以日程不会出现在页面上。可以在设置的“显示的日历”中将其设为显示。 | このカレンダーは表示されていないため、予定はページに現れません。設定の「表示するカレンダー」で、これを表示に設定できます。 | ○ |
| `event.calendarHiddenNote` | zh-Hant | 此行事曆未顯示，所以行程不會出現在頁面上。可以在設定的「顯示的行事曆」中將其設為顯示。 | このカレンダーは表示されていないため、予定はページに現れません。設定の「表示するカレンダー」で、これを表示に設定できます。 | ○ |
| `event.calendarHiddenNote` | ko | 이 캘린더는 표시하지 않도록 설정되어 있어서 일정이 페이지에 나타나지 않아요. 설정의 ‘표시할 캘린더’에서 표시할 수 있어요. | このカレンダーは表示しないように設定されているため、予定がページに現れません。設定の「表示するカレンダー」で表示できます。 | ○ |
| `toast.event.hiddenCalendar` | ko | 저장했어요. ‘%@’ 캘린더는 표시하지 않도록 설정되어 있어서 일정이 페이지에 나타나지 않아요. | 保存しました。「%@」カレンダーは表示しないように設定されているため、予定がページに現れません。 | ○ |
| `toast.event.hiddenCalendar` | zh-Hans | 已保存。日历“%@”未显示，所以日程不会出现在页面上。 | 保存しました。カレンダー「%@」は表示されていないため、予定はページに現れません。 | ○ |
| `toast.event.hiddenCalendar` | zh-Hant | 已儲存。行事曆「%@」未顯示，所以行程不會出現在頁面上。 | 保存しました。カレンダー「%@」は表示されていないため、予定はページに現れません。 | ○ |
| `relief.tip.pull` | fr | Maintenez le doigt appuyé un instant, puis faites-le glisser vers le haut : la tuile se retourne. | 指を少しの間押したままにし、それから上へ滑らせてください。タイルが裏返ります。 | ○ |
| `relief.tip.pull` | es | Mantenga el dedo quieto un momento y deslícelo hacia arriba: la placa se da la vuelta. | 指を少しの間動かさずに置いたまま、上へすべらせてください。プレートが裏返ります。 | ○ |
| `relief.tip.pull` | it | Tenga il dito fermo un attimo, poi lo trascini verso l’alto: la tessera si gira. | 指を少しの間止めたままにし、それから上へドラッグしてください。タイルが裏返ります。 | ○ |
| `relief.tip.pull` | pt-BR | Mantenha o dedo parado por um instante e puxe para cima: o bloco vira e mostra o verso. | 指を少しの間動かさずに置いたまま、上へ引いてください。ブロックが裏返り、裏側が見えます。 | ○ |
| `band.restore.none` | it | Nell’area “Tutto il giorno” di questa pagina non ci sono scritte a mano precedenti. | このページには、「終日」の欄に以前に手で書かれたものは何もありません。 | △ → 直した |
| `paywall.blockedTrialFirst.other` | en | The first %@ days are free. Start the free trial to write by hand, use the eraser and create events. | 最初の %@ 日間は無料です。手書き、消しゴムの使用、予定の作成をするには、無料トライアルを始めてください。 | ○ |
| `paywall.blockedTrialFirst.other` | fr | Les %@ premiers jours sont gratuits. Commencez l’essai gratuit pour écrire à la main, utiliser la gomme et créer des évènements. | 最初の %@ 日間は無料です。手書きをし、予定を（消しゴムで）消したり作成したりするには、無料トライアルを始めてください。（「手書きをし、消しゴムで消し、予定を作成する」とも読める） | △ → 直した |
| `paywall.blockedTrialFirst.other` | es | Los primeros %@ días son gratis. Inicie la prueba gratuita para escribir a mano, borrar lo escrito y crear eventos. | 最初の %@ 日間は無料です。手で書く、書いたものを消す、予定を作るには、無料の試用を開始してください。 | ○ |
| `paywall.blockedTrialFirst.other` | it | I primi %@ giorni sono gratis. Inizi la prova gratuita per scrivere a mano, cancellare ciò che ha scritto e creare eventi. | 最初の %@ 日間は無料です。手で書く、書いたものを消す、予定を作るには、無料の試用を開始してください。 | ○ |
| `paywall.blockedTrialFirst.other` | pt-BR | Os primeiros %@ dias são grátis. Comece o teste grátis para escrever à mão, apagar o que escreveu e criar eventos. | 最初の %@ 日間は無料です。手で書く、書いたものを消す、予定を作るには、無料の試用を始めてください。 | ○ |
| `paywall.blockedTrialFirst.other` | zh-Hans | 前 %@ 天免费。开始免费试用后，即可手写、擦除笔迹，以及创建日程。 | 最初の %@ 日間は無料です。無料トライアルを開始すると、手書き、筆跡を消すこと、予定の作成ができるようになります。 | ○ |
| `paywall.blockedTrialFirst.other` | zh-Hant | 前 %@ 天免費。開始免費試用後，即可手寫、擦除筆跡，以及製作行程。 | 最初の %@ 日間は無料です。無料トライアルを開始すると、手書き、筆跡を消すこと、予定(旅程)の制作ができるようになります。 | △ |

店の文の今の字と替えた所は [REVIEW_1_8.md](REVIEW_1_8.md) の 2026-12-29 の節に。
