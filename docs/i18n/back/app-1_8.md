# アプリの文 1.8 の逆翻訳（カード・終日の欄・ページの呼び方の 54 キー、8 言語）

日本語の元を見ない役が、訳だけを並べ替えた紙から訳し戻した表です（2026-12-23 10:24 JST に書き終えた。枝 `r18-w-xt2`）。**母語の人の確認ではありません。** 照らした結果と判定は [REVIEW.md](../REVIEW.md) の 31.13 です。

- **読んだ物**: 役 X が作った紙だけ（8 言語・404 行。言語ごとに順を混ぜた訳の字で、キー・ja・en・使う所は無い）。同じ字の訳（複数形の 1 と 2 以上が同じ言語など）は 1 行にまとまっている。
- **書き終えるまで開いていない物**: `tools/l10n/` の全部、日本語と英語の元の字、GLOSSARY、REVIEW、契約、X が自分で書いた逆翻訳（REVIEW の 31.2〜31.9）。
- **先に知っていた事（元を見ない逆翻訳として弱い所）**: 手書きのカレンダーのアプリである事、予定のカードと終日の欄がある事、英語の「all-day area」の語、X が △ にした所（de の Kartenrand、`card.toDayPage` の長さ、pt-BR の Mapas）は、仕事の指示とまとめの役の報告に書いてあった。どの行も訳の字から書いたが、「予定」「カード」「余白」などの語は、この知識に助けられている。
- **写し方**: 逆翻訳の字は、書き終えた時のファイルから機械で写した（後で 1 字も替えていない。sha256 の頭 a024a0c3）。キーの列は、照らす時に機械で付けた。〔 〕は、訳だけを読んだ時に感じた別の読み。


## zh-Hans

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | 目录 | 目次 | `card.contents` |
| 1 | 年页面 | 年のページ | `card.source.year` |
| 2 | 空白处 | 空いている所（余白） | `card.margin` |
| 3 | %@ 个日程 | 予定 %@ 件 | `card.chip.events.one`・`card.chip.events.other` |
| 4 | 日卡片的空白处（%@） | 日のカードの空いている所（%@） | `kit.budget.page.dayCard` |
| 5 | 没有关联日程的手写内容 | 予定と結び付いていない手書きの内容 | `card.unlinked` |
| 6 | 文字标签 | 文字のラベル | `card.section.labels` |
| 7 | 卡片空白处 | カードの空いている所 | `card.source.margin` |
| 8 | 手写内容 | 手書きの内容 | `card.chip.ink` |
| 9 | %@ 份文稿 | 書類 %@ 件 | `card.chip.documents.one`・`card.chip.documents.other` |
| 10 | %@ 个标签 | ラベル %@ 個 | `card.chip.labels.one`・`card.chip.labels.other` |
| 11 | 已结束 | 終わった | `card.chip.done` |
| 12 | 此页面 | このページ | `card.thisPage` |
| 13 | 日程 | 予定 | `card.section.events` |
| 14 | 轻点可展开全部日程 | 軽く押すと全部の予定を広げられる | `card.showAllEvents` |
| 15 | 上一个日程 | 前の予定 | `card.previous.event` |
| 16 | 现在到这里 | 今ここまで来た〔「現在はここまで」とも読める〕 | `card.nowHere` |
| 17 | %@后 | %@ 後 | `card.alarm.after` |
| 18 | 写在旁边的内容 | 横に書いた内容 | `card.nearby` |
| 19 | %@ 张照片 | 写真 %@ 枚 | `card.chip.photos.one`・`card.chip.photos.other` |
| 20 | 照片 | 写真 | `card.section.photos` |
| 21 | 打开 › | 開く › | `card.open` |
| 22 | 详细信息 | 詳しい情報 | `card.section.details` |
| 23 | %1$@ / %2$@ | %1$@ / %2$@ | `card.position` |
| 24 | 在“地图”中打开 | 「マップ」で開く | `card.openInMaps` |
| 25 | 周页面的全天栏（%@） | 週のページの終日の欄（%@） | `kit.budget.page.weekBand` |
| 26 | 日程开始时 | 予定が始まる時 | `card.alarm.atStart` |
| 27 | 日程卡片的空白处 | 予定のカードの空いている所 | `kit.budget.page.eventCard` |
| 28 | 月页面 | 月のページ | `card.source.month` |
| 29 | 拷贝文本 | 文字をコピー | `card.copyText` |
| 30 | %@前 | %@ 前 | `card.alarm.before` |
| 31 | 现在 | 今 | `card.chip.now` |
| 32 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 33 | 约 %@ 分钟 | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 34 | 全天栏 | 終日の欄 | `card.source.band` |
| 35 | 日页面 | 日のページ | `card.source.day` |
| 36 | 备注 %@ 字 | メモ %@ 字 | `card.memo.characters.one`・`card.memo.characters.other` |
| 37 | 文稿 | 書類 | `card.section.documents` |
| 38 | 在原页面中查看 | 元のページで見る | `card.showSource` |
| 39 | 周页面 | 週のページ | `card.source.week` |
| 40 | 写在其他页面的内容 | ほかのページに書いた内容 | `card.otherPages` |
| 41 | 下一个日程 | 次の予定 | `card.next.event` |
| 42 | 在纸上查看 | 紙の上で見る | `card.showOnPaper` |
| 43 | 阅读约需 %@ 分钟 | 読むのにおよそ %@ 分かかる | `card.readingTime.one`・`card.readingTime.other` |
| 44 | 前往当天页面 | その日のページへ行く | `card.toDayPage` |
| 45 | 此日程的内容 | この予定の内容 | `allday.bar.action.content` |
| 46 | 日页面的全天栏（%@） | 日のページの終日の欄（%@） | `kit.budget.page.dayBand` |

## zh-Hant

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | 行程卡片的空白處 | 予定のカードの空いている所 | `kit.budget.page.eventCard` |
| 1 | %@前 | %@ 前 | `card.alarm.before` |
| 2 | 照片 | 写真 | `card.section.photos` |
| 3 | %@ 個標籤 | ラベル %@ 個 | `card.chip.labels.one`・`card.chip.labels.other` |
| 4 | 目錄 | 目次 | `card.contents` |
| 5 | 文字標籤 | 文字のラベル | `card.section.labels` |
| 6 | %@ 張照片 | 写真 %@ 枚 | `card.chip.photos.one`・`card.chip.photos.other` |
| 7 | 行程開始時 | 予定が始まる時 | `card.alarm.atStart` |
| 8 | 文件 | 書類 | `card.section.documents` |
| 9 | %@ 份文件 | 書類 %@ 件 | `card.chip.documents.one`・`card.chip.documents.other` |
| 10 | 已結束 | 終わった | `card.chip.done` |
| 11 | 月頁面 | 月のページ | `card.source.month` |
| 12 | %@ 個行程 | 予定 %@ 件 | `card.chip.events.one`・`card.chip.events.other` |
| 13 | 空白處 | 空いている所（余白） | `card.margin` |
| 14 | 詳細資訊 | 詳しい情報 | `card.section.details` |
| 15 | 拷貝文字 | 文字をコピー | `card.copyText` |
| 16 | 在紙上檢視 | 紙の上で見る | `card.showOnPaper` |
| 17 | 備註 %@ 字 | メモ %@ 字 | `card.memo.characters.one`・`card.memo.characters.other` |
| 18 | 日卡片的空白處（%@） | 日のカードの空いている所（%@） | `kit.budget.page.dayCard` |
| 19 | 在「地圖」中打開 | 「マップ」で開く | `card.openInMaps` |
| 20 | 此行程的內容 | この予定の内容 | `allday.bar.action.content` |
| 21 | 寫在旁邊的內容 | 横に書いた内容 | `card.nearby` |
| 22 | 此頁面 | このページ | `card.thisPage` |
| 23 | 前往當天頁面 | その日のページへ行く | `card.toDayPage` |
| 24 | 卡片空白處 | カードの空いている所 | `card.source.margin` |
| 25 | 打開 › | 開く › | `card.open` |
| 26 | 週頁面的整天欄（%@） | 週のページの終日の欄（%@） | `kit.budget.page.weekBand` |
| 27 | 整天欄 | 終日の欄 | `card.source.band` |
| 28 | 閱讀約需 %@ 分鐘 | 読むのにおよそ %@ 分かかる | `card.readingTime.one`・`card.readingTime.other` |
| 29 | 寫在其他頁面的內容 | ほかのページに書いた内容 | `card.otherPages` |
| 30 | 現在 | 今 | `card.chip.now` |
| 31 | 在原頁面中檢視 | 元のページで見る | `card.showSource` |
| 32 | 現在到這裡 | 今ここまで来た〔「現在はここまで」とも読める〕 | `card.nowHere` |
| 33 | 約 %@ 分鐘 | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 34 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 35 | 日頁面 | 日のページ | `card.source.day` |
| 36 | 日頁面的整天欄（%@） | 日のページの終日の欄（%@） | `kit.budget.page.dayBand` |
| 37 | 行程 | 予定 | `card.section.events` |
| 38 | 點一下可展開全部行程 | 1 回押すと全部の予定を広げられる | `card.showAllEvents` |
| 39 | 下一個行程 | 次の予定 | `card.next.event` |
| 40 | 年頁面 | 年のページ | `card.source.year` |
| 41 | 上一個行程 | 前の予定 | `card.previous.event` |
| 42 | 週頁面 | 週のページ | `card.source.week` |
| 43 | %1$@ / %2$@ | %1$@ / %2$@ | `card.position` |
| 44 | 手寫內容 | 手書きの内容 | `card.chip.ink` |
| 45 | %@後 | %@ 後 | `card.alarm.after` |
| 46 | 沒有關聯行程的手寫內容 | 予定と結び付いていない手書きの内容 | `card.unlinked` |

## ko

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | 일 카드의 여백(%@) | 日のカードの余白（%@） | `kit.budget.page.dayCard` |
| 1 | %@ 전 | %@ 前 | `card.alarm.before` |
| 2 | 월 페이지 | 月のページ | `card.source.month` |
| 3 | 문서 | 書類 | `card.section.documents` |
| 4 | 문서 %@개 | 書類 %@ 個 | `card.chip.documents.one`・`card.chip.documents.other` |
| 5 | 약 %@분 | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 6 | 옆에 쓴 내용 | 横に書いた内容 | `card.nearby` |
| 7 | 메모 %@자 | メモ %@ 字 | `card.memo.characters.one`・`card.memo.characters.other` |
| 8 | 사진 | 写真 | `card.section.photos` |
| 9 | 이날의 페이지로 이동 | この日のページへ移動 | `card.toDayPage` |
| 10 | 일정 | 予定 | `card.section.events` |
| 11 | 이전 일정 | 前の予定 | `card.previous.event` |
| 12 | 누르면 모든 일정을 펼쳐요 | 押すと全部の予定を広げる | `card.showAllEvents` |
| 13 | 지도에서 열기 | 「マップ」で開く〔「地図で開く」とも読める。引用の印が無い〕 | `card.openInMaps` |
| 14 | 다른 페이지에 쓴 내용 | ほかのページに書いた内容 | `card.otherPages` |
| 15 | %1$@ / %2$@ | %1$@ / %2$@ | `card.position` |
| 16 | 연결된 일정이 없는 손글씨 | つながった予定の無い手書き | `card.unlinked` |
| 17 | 일 페이지 | 日のページ | `card.source.day` |
| 18 | 지금 여기 | 今ここ | `card.nowHere` |
| 19 | 시작 시간 | 開始の時刻〔「始まる時に」とも、欄の見出しの「開始時刻」とも読める〕 | `card.alarm.atStart` |
| 20 | 여백 | 余白 | `card.margin` |
| 21 | 원래 페이지에서 보기 | 元のページで見る | `card.showSource` |
| 22 | 일 페이지의 종일 칸(%@) | 日のページの終日の欄（%@） | `kit.budget.page.dayBand` |
| 23 | 주 페이지 | 週のページ | `card.source.week` |
| 24 | 일정 %@개 | 予定 %@ 個 | `card.chip.events.one`・`card.chip.events.other` |
| 25 | %@ 후 | %@ 後 | `card.alarm.after` |
| 26 | 지금 | 今 | `card.chip.now` |
| 27 | 텍스트 복사 | テキストをコピー | `card.copyText` |
| 28 | 이 일정의 내용 | この予定の内容 | `allday.bar.action.content` |
| 29 | 열기 › | 開く › | `card.open` |
| 30 | 일정 카드의 여백 | 予定のカードの余白 | `kit.budget.page.eventCard` |
| 31 | 주 페이지의 종일 칸(%@) | 週のページの終日の欄（%@） | `kit.budget.page.weekBand` |
| 32 | 사진 %@장 | 写真 %@ 枚 | `card.chip.photos.one`・`card.chip.photos.other` |
| 33 | 종일 칸 | 終日の欄 | `card.source.band` |
| 34 | 연 페이지 | 年のページ | `card.source.year` |
| 35 | 종이 위에서 보기 | 紙の上で見る | `card.showOnPaper` |
| 36 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 37 | 이 페이지 | このページ | `card.thisPage` |
| 38 | 목차 | 目次 | `card.contents` |
| 39 | 읽는 데 약 %@분 걸려요 | 読むのに約 %@ 分かかる | `card.readingTime.one`・`card.readingTime.other` |
| 40 | 카드 여백 | カードの余白 | `card.source.margin` |
| 41 | 텍스트 라벨 | テキストのラベル | `card.section.labels` |
| 42 | 라벨 %@개 | ラベル %@ 個 | `card.chip.labels.one`・`card.chip.labels.other` |
| 43 | 세부 정보 | 詳しい情報 | `card.section.details` |
| 44 | 다음 일정 | 次の予定 | `card.next.event` |
| 45 | 종료됨 | 終わった | `card.chip.done` |
| 46 | 손글씨 | 手書き | `card.chip.ink` |

## fr

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | environ %@ min | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 1 | Page du jour | その日のページ〔「今日のページ」とも読める〕 | `card.source.day` |
| 2 | %@ étiquette | ラベル %@ 個（1 個の時） | `card.chip.labels.one` |
| 3 | Marge de la fiche | カードの余白 | `card.source.margin` |
| 4 | Terminé | 終わった | `card.chip.done` |
| 5 | %1$@ / %2$@ | %1$@ / %2$@ | `card.position` |
| 6 | %@ document | 書類 %@ 件（1 件の時） | `card.chip.documents.one` |
| 7 | Marge d’une fiche d’évènement | ある予定のカードの余白 | `kit.budget.page.eventCard` |
| 8 | Page du mois | 月のページ | `card.source.month` |
| 9 | Évènement suivant | 次の予定 | `card.next.event` |
| 10 | Zone « Journée entière » de la page du jour (%@) | 日のページの「終日」の部分（%@） | `kit.budget.page.dayBand` |
| 11 | Zone « Journée entière » de la page de la semaine (%@) | 週のページの「終日」の部分（%@） | `kit.budget.page.weekBand` |
| 12 | Page de l’année | 年のページ | `card.source.year` |
| 13 | Ici maintenant | 今ここ | `card.nowHere` |
| 14 | Sommaire | 目次 | `card.contents` |
| 15 | %@ documents | 書類 %@ 件（2 件以上） | `card.chip.documents.other` |
| 16 | Contenu de l’évènement | 予定の内容 | `allday.bar.action.content` |
| 17 | Notes : %@ caractères | メモ: %@ 字（2 字以上） | `card.memo.characters.other` |
| 18 | %@ photos | 写真 %@ 枚（2 枚以上） | `card.chip.photos.other` |
| 19 | Écrit sur d’autres pages | ほかのページに書かれた物 | `card.otherPages` |
| 20 | %@ photo | 写真 %@ 枚（1 枚の時） | `card.chip.photos.one` |
| 21 | À l’heure de l’évènement | 予定の時刻に | `card.alarm.atStart` |
| 22 | Ouvrir dans Plans | 「マップ」（Plans）で開く | `card.openInMaps` |
| 23 | Ouvrir › | 開く › | `card.open` |
| 24 | Touchez pour afficher tous les évènements | 触ると全部の予定を表示 | `card.showAllEvents` |
| 25 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 26 | Zone « Journée entière » | 「終日」の部分 | `card.source.band` |
| 27 | Notes : %@ caractère | メモ: %@ 字（1 字の時） | `card.memo.characters.one` |
| 28 | Évènement précédent | 前の予定 | `card.previous.event` |
| 29 | Cette page | このページ | `card.thisPage` |
| 30 | Afficher sur la page d’origine | 元のページに表示 | `card.showSource` |
| 31 | %@ après | %@ 後 | `card.alarm.after` |
| 32 | Aller à la page du jour | その日のページへ行く〔「今日のページへ行く」とも読める〕 | `card.toDayPage` |
| 33 | Écriture manuscrite | 手書き | `card.chip.ink` |
| 34 | Environ %@ minutes de lecture | 読むのに約 %@ 分（2 分以上） | `card.readingTime.other` |
| 35 | %@ étiquettes | ラベル %@ 個（2 個以上） | `card.chip.labels.other` |
| 36 | %@ évènements | 予定 %@ 件（2 件以上） | `card.chip.events.other` |
| 37 | Afficher sur le papier | 紙の上に表示 | `card.showOnPaper` |
| 38 | Maintenant | 今 | `card.chip.now` |
| 39 | %@ avant | %@ 前 | `card.alarm.before` |
| 40 | Environ %@ minute de lecture | 読むのに約 %@ 分（1 分の時） | `card.readingTime.one` |
| 41 | Marge de la fiche du jour (%@) | 日のカードの余白（%@） | `kit.budget.page.dayCard` |
| 42 | Copier le texte | テキストをコピー | `card.copyText` |
| 43 | Détails | 詳細 | `card.section.details` |
| 44 | Écrit à côté | 横に書かれた物 | `card.nearby` |
| 45 | Écriture manuscrite sans évènement | 予定の無い手書き | `card.unlinked` |
| 46 | Marge | 余白 | `card.margin` |
| 47 | Photos | 写真 | `card.section.photos` |
| 48 | Évènements | 予定 | `card.section.events` |
| 49 | Documents | 書類 | `card.section.documents` |
| 50 | Page de la semaine | 週のページ | `card.source.week` |
| 51 | Étiquettes de texte | テキストのラベル | `card.section.labels` |
| 52 | %@ évènement | 予定 %@ 件（1 件の時） | `card.chip.events.one` |

## de

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | Dokumente | 書類 | `card.section.documents` |
| 1 | Nächster Termin | 次の予定 | `card.next.event` |
| 2 | Rand der Tageskarte (%@) | 日のカードの縁（%@）〔「余白」より「ふち」に読める〕 | `kit.budget.page.dayCard` |
| 3 | Auf anderen Seiten geschrieben | ほかのページに書いた物 | `card.otherPages` |
| 4 | Zur Tagesseite | 日のページへ | `card.toDayPage` |
| 5 | Wochenseite | 週のページ | `card.source.week` |
| 6 | Etwa %@ Minuten Lesezeit | 読むのに約 %@ 分（2 分以上） | `card.readingTime.other` |
| 7 | Öffnen › | 開く › | `card.open` |
| 8 | Bereich „Ganztägig“ der Tagesseite (%@) | 日のページの「終日」の部分（%@） | `kit.budget.page.dayBand` |
| 9 | Bereich „Ganztägig“ der Wochenseite (%@) | 週のページの「終日」の部分（%@） | `kit.budget.page.weekBand` |
| 10 | Jahresseite | 年のページ | `card.source.year` |
| 11 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 12 | Kartenrand | カードの縁〔「地図の縁」とも読める。「余白」より「ふち」に読める〕 | `card.source.margin` |
| 13 | %@ Dokumente | 書類 %@ 件（2 件以上） | `card.chip.documents.other` |
| 14 | %@ danach | その %@ 後 | `card.alarm.after` |
| 15 | Notizen: %@ Zeichen | メモ: %@ 字 | `card.memo.characters.one`・`card.memo.characters.other` |
| 16 | Bereich „Ganztägig“ | 「終日」の部分 | `card.source.band` |
| 17 | %@ Fotos | 写真 %@ 枚（2 枚以上） | `card.chip.photos.other` |
| 18 | Handschrift | 手書き | `card.chip.ink` |
| 19 | Text kopieren | テキストをコピー | `card.copyText` |
| 20 | ca. %@ Min. | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 21 | %1$@ / %2$@ | %1$@ / %2$@ | `card.position` |
| 22 | Auf der Originalseite anzeigen | 元のページに表示 | `card.showSource` |
| 23 | %@ Etiketten | ラベル %@ 個（2 個以上） | `card.chip.labels.other` |
| 24 | Etwa %@ Minute Lesezeit | 読むのに約 %@ 分（1 分の時） | `card.readingTime.one` |
| 25 | %@ Termine | 予定 %@ 件（2 件以上） | `card.chip.events.other` |
| 26 | %@ Etikett | ラベル %@ 個（1 個の時） | `card.chip.labels.one` |
| 27 | Details | 詳細 | `card.section.details` |
| 28 | Diese Seite | このページ | `card.thisPage` |
| 29 | %@ Dokument | 書類 %@ 件（1 件の時） | `card.chip.documents.one` |
| 30 | %@ vorher | その %@ 前 | `card.alarm.before` |
| 31 | Monatsseite | 月のページ | `card.source.month` |
| 32 | Jetzt | 今 | `card.chip.now` |
| 33 | Termine | 予定 | `card.section.events` |
| 34 | Bei Terminbeginn | 予定が始まる時 | `card.alarm.atStart` |
| 35 | Tagesseite | 日のページ | `card.source.day` |
| 36 | Vorheriger Termin | 前の予定 | `card.previous.event` |
| 37 | Daneben geschrieben | 横に書いた物 | `card.nearby` |
| 38 | Textetiketten | テキストのラベル | `card.section.labels` |
| 39 | Auf dem Papier anzeigen | 紙の上に表示 | `card.showOnPaper` |
| 40 | Rand | 縁〔「余白」とも読める〕 | `card.margin` |
| 41 | Tippen Sie, um alle Termine anzuzeigen | 全部の予定を表示するには軽く押してください | `card.showAllEvents` |
| 42 | Handschrift ohne Termin | 予定の無い手書き | `card.unlinked` |
| 43 | %@ Termin | 予定 %@ 件（1 件の時） | `card.chip.events.one` |
| 44 | Inhaltsverzeichnis | 目次 | `card.contents` |
| 45 | Inhalt des Termins | 予定の内容 | `allday.bar.action.content` |
| 46 | Jetzt hier | 今ここ | `card.nowHere` |
| 47 | Rand einer Terminkarte | ある予定のカードの縁〔「余白」とも読める〕 | `kit.budget.page.eventCard` |
| 48 | In „Karten“ öffnen | 「マップ」（Karten）で開く | `card.openInMaps` |
| 49 | Fotos | 写真 | `card.section.photos` |
| 50 | %@ Foto | 写真 %@ 枚（1 枚の時） | `card.chip.photos.one` |
| 51 | Beendet | 終わった | `card.chip.done` |

## es

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | Página de la semana | 週のページ | `card.source.week` |
| 1 | Copiar texto | テキストをコピー | `card.copyText` |
| 2 | %@ evento | 予定 %@ 件（1 件の時） | `card.chip.events.one` |
| 3 | aprox. %@ min | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 4 | Página del día | 日のページ〔「その日のページ」〕 | `card.source.day` |
| 5 | %@ eventos | 予定 %@ 件（2 件以上） | `card.chip.events.other` |
| 6 | Índice | 目次〔「索引」とも読める〕 | `card.contents` |
| 7 | %1$@ de %2$@ | %2$@ のうち %1$@ | `card.position` |
| 8 | Notas: %@ caracteres | メモ: %@ 字（2 字以上） | `card.memo.characters.other` |
| 9 | %@ antes | %@ 前 | `card.alarm.before` |
| 10 | Margen de la tarjeta de un evento | ある予定のカードの余白 | `kit.budget.page.eventCard` |
| 11 | Abrir › | 開く › | `card.open` |
| 12 | Aproximadamente %@ minutos de lectura | 読むのに約 %@ 分（2 分以上） | `card.readingTime.other` |
| 13 | %@ fotos | 写真 %@ 枚（2 枚以上） | `card.chip.photos.other` |
| 14 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 15 | Ahora aquí | 今ここ | `card.nowHere` |
| 16 | Escritura a mano | 手書き | `card.chip.ink` |
| 17 | Notas: %@ carácter | メモ: %@ 字（1 字の時） | `card.memo.characters.one` |
| 18 | Zona de todo el día | 終日の部分 | `card.source.band` |
| 19 | Escrito en otras páginas | ほかのページに書かれた物 | `card.otherPages` |
| 20 | Escritura a mano sin evento | 予定の無い手書き | `card.unlinked` |
| 21 | Contenido del evento | 予定の内容 | `allday.bar.action.content` |
| 22 | Etiquetas de texto | テキストのラベル | `card.section.labels` |
| 23 | Página del mes | 月のページ | `card.source.month` |
| 24 | Detalles | 詳細 | `card.section.details` |
| 25 | Página del año | 年のページ | `card.source.year` |
| 26 | %@ documentos | 書類 %@ 件（2 件以上） | `card.chip.documents.other` |
| 27 | Ver en la página original | 元のページで見る | `card.showSource` |
| 28 | Aproximadamente %@ minuto de lectura | 読むのに約 %@ 分（1 分の時） | `card.readingTime.one` |
| 29 | Eventos | 予定 | `card.section.events` |
| 30 | %@ después | %@ 後 | `card.alarm.after` |
| 31 | %@ etiqueta | ラベル %@ 個（1 個の時） | `card.chip.labels.one` |
| 32 | Zona de todo el día de la página de la semana (%@) | 週のページの終日の部分（%@） | `kit.budget.page.weekBand` |
| 33 | %@ foto | 写真 %@ 枚（1 枚の時） | `card.chip.photos.one` |
| 34 | Escrito al lado | 横に書かれた物 | `card.nearby` |
| 35 | Margen de la tarjeta del día (%@) | 日のカードの余白（%@） | `kit.budget.page.dayCard` |
| 36 | Ahora | 今 | `card.chip.now` |
| 37 | %@ documento | 書類 %@ 件（1 件の時） | `card.chip.documents.one` |
| 38 | %@ etiquetas | ラベル %@ 個（2 個以上） | `card.chip.labels.other` |
| 39 | Toque para mostrar todos los eventos | 押すと全部の予定を表示 | `card.showAllEvents` |
| 40 | Fotos | 写真 | `card.section.photos` |
| 41 | Margen | 余白 | `card.margin` |
| 42 | Esta página | このページ | `card.thisPage` |
| 43 | Evento anterior | 前の予定 | `card.previous.event` |
| 44 | Finalizado | 終わった | `card.chip.done` |
| 45 | Ir a la página del día | その日のページへ行く | `card.toDayPage` |
| 46 | Zona de todo el día de la página del día (%@) | 日のページの終日の部分（%@） | `kit.budget.page.dayBand` |
| 47 | Margen de la tarjeta | カードの余白 | `card.source.margin` |
| 48 | Ver en el papel | 紙の上で見る | `card.showOnPaper` |
| 49 | Documentos | 書類 | `card.section.documents` |
| 50 | Evento siguiente | 次の予定 | `card.next.event` |
| 51 | A la hora del evento | 予定の時刻に | `card.alarm.atStart` |
| 52 | Abrir en Mapas | 「マップ」（Mapas）で開く | `card.openInMaps` |

## it

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | Dettagli | 詳細 | `card.section.details` |
| 1 | Scrittura a mano | 手書き | `card.chip.ink` |
| 2 | Evento successivo | 次の予定 | `card.next.event` |
| 3 | Terminato | 終わった | `card.chip.done` |
| 4 | Scritto su altre pagine | ほかのページに書かれた物 | `card.otherPages` |
| 5 | Margine | 余白 | `card.margin` |
| 6 | Mostra sulla carta | 紙の上に表示 | `card.showOnPaper` |
| 7 | Etichette di testo | テキストのラベル | `card.section.labels` |
| 8 | %@ documenti | 書類 %@ 件（2 件以上） | `card.chip.documents.other` |
| 9 | %@ foto | 写真 %@ 枚 | `card.chip.photos.one`・`card.chip.photos.other` |
| 10 | %@ evento | 予定 %@ 件（1 件の時） | `card.chip.events.one` |
| 11 | Circa %@ minuto di lettura | 読むのに約 %@ 分（1 分の時） | `card.readingTime.one` |
| 12 | Copia testo | テキストをコピー | `card.copyText` |
| 13 | All’ora dell’evento | 予定の時刻に | `card.alarm.atStart` |
| 14 | Contenuto dell’evento | 予定の内容 | `allday.bar.action.content` |
| 15 | Indice | 目次〔「索引」とも読める〕 | `card.contents` |
| 16 | %@ dopo | %@ 後 | `card.alarm.after` |
| 17 | Tocchi per mostrare tutti gli eventi | 押すと全部の予定を表示 | `card.showAllEvents` |
| 18 | Note: %@ caratteri | メモ: %@ 字（2 字以上） | `card.memo.characters.other` |
| 19 | Alla pagina del giorno | その日のページへ | `card.toDayPage` |
| 20 | Eventi | 予定 | `card.section.events` |
| 21 | %@ prima | %@ 前 | `card.alarm.before` |
| 22 | Pagina della settimana | 週のページ | `card.source.week` |
| 23 | Mostra nella pagina originale | 元のページに表示 | `card.showSource` |
| 24 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 25 | %@ etichette | ラベル %@ 個（2 個以上） | `card.chip.labels.other` |
| 26 | Documenti | 書類 | `card.section.documents` |
| 27 | Apri in Mappe | 「マップ」（Mappe）で開く | `card.openInMaps` |
| 28 | Area “Tutto il giorno” della pagina del giorno (%@) | 日のページの「終日」の部分（%@） | `kit.budget.page.dayBand` |
| 29 | Area “Tutto il giorno” | 「終日」の部分 | `card.source.band` |
| 30 | Questa pagina | このページ | `card.thisPage` |
| 31 | Area “Tutto il giorno” della pagina della settimana (%@) | 週のページの「終日」の部分（%@） | `kit.budget.page.weekBand` |
| 32 | Note: %@ carattere | メモ: %@ 字（1 字の時） | `card.memo.characters.one` |
| 33 | Margine della scheda di un evento | ある予定のカードの余白 | `kit.budget.page.eventCard` |
| 34 | Evento precedente | 前の予定 | `card.previous.event` |
| 35 | Ora | 今〔「時刻」「1 時間」とも読める〕 | `card.chip.now` |
| 36 | Scritto accanto | 横に書かれた物 | `card.nearby` |
| 37 | Scrittura a mano senza evento | 予定の無い手書き | `card.unlinked` |
| 38 | %@ eventi | 予定 %@ 件（2 件以上） | `card.chip.events.other` |
| 39 | %1$@ di %2$@ | %2$@ のうち %1$@ | `card.position` |
| 40 | %@ documento | 書類 %@ 件（1 件の時） | `card.chip.documents.one` |
| 41 | Ora qui | 今ここ | `card.nowHere` |
| 42 | Pagina del giorno | 日のページ | `card.source.day` |
| 43 | Margine della scheda | カードの余白 | `card.source.margin` |
| 44 | Foto | 写真 | `card.section.photos` |
| 45 | Circa %@ minuti di lettura | 読むのに約 %@ 分（2 分以上） | `card.readingTime.other` |
| 46 | circa %@ min | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 47 | Margine della scheda del giorno (%@) | 日のカードの余白（%@） | `kit.budget.page.dayCard` |
| 48 | Apri › | 開く › | `card.open` |
| 49 | %@ etichetta | ラベル %@ 個（1 個の時） | `card.chip.labels.one` |
| 50 | Pagina dell’anno | 年のページ | `card.source.year` |
| 51 | Pagina del mese | 月のページ | `card.source.month` |

## pt-BR

| 番号 | 訳 | 元を見ない逆翻訳 | キー |
| --- | --- | --- | --- |
| 0 | Área de dia inteiro | 終日の部分 | `card.source.band` |
| 1 | Página do mês | 月のページ | `card.source.month` |
| 2 | %@ eventos | 予定 %@ 件（2 件以上） | `card.chip.events.other` |
| 3 | Etiquetas de texto | テキストのラベル | `card.section.labels` |
| 4 | Área de dia inteiro da página da semana (%@) | 週のページの終日の部分（%@） | `kit.budget.page.weekBand` |
| 5 | %@ antes | %@ 前 | `card.alarm.before` |
| 6 | %1$@ · %2$@ | %1$@ · %2$@ | `card.memo.chip` |
| 7 | %@ documento | 書類 %@ 件（1 件の時） | `card.chip.documents.one` |
| 8 | Fotos | 写真 | `card.section.photos` |
| 9 | Cerca de %@ minutos de leitura | 読むのに約 %@ 分（2 分以上） | `card.readingTime.other` |
| 10 | Ver no papel | 紙の上で見る | `card.showOnPaper` |
| 11 | Encerrado | 終わった | `card.chip.done` |
| 12 | Área de dia inteiro da página do dia (%@) | 日のページの終日の部分（%@） | `kit.budget.page.dayBand` |
| 13 | Página da semana | 週のページ | `card.source.week` |
| 14 | Página do ano | 年のページ | `card.source.year` |
| 15 | Copiar texto | テキストをコピー | `card.copyText` |
| 16 | Documentos | 書類 | `card.section.documents` |
| 17 | Abrir no app Mapas | アプリ「マップ」（Mapas）で開く | `card.openInMaps` |
| 18 | %@ depois | %@ 後 | `card.alarm.after` |
| 19 | Notas: %@ caracteres | メモ: %@ 字（2 字以上） | `card.memo.characters.other` |
| 20 | %@ etiqueta | ラベル %@ 個（1 個の時） | `card.chip.labels.one` |
| 21 | Ver na página original | 元のページで見る | `card.showSource` |
| 22 | %@ foto | 写真 %@ 枚（1 枚の時） | `card.chip.photos.one` |
| 23 | Ir à página do dia | その日のページへ行く | `card.toDayPage` |
| 24 | Eventos | 予定 | `card.section.events` |
| 25 | cerca de %@ min | 約 %@ 分 | `card.memo.minutes.one`・`card.memo.minutes.other` |
| 26 | Toque para mostrar todos os eventos | 押すと全部の予定を表示 | `card.showAllEvents` |
| 27 | Agora aqui | 今ここ | `card.nowHere` |
| 28 | Página do dia | 日のページ〔「その日のページ」〕 | `card.source.day` |
| 29 | Abrir › | 開く › | `card.open` |
| 30 | Conteúdo do evento | 予定の内容 | `allday.bar.action.content` |
| 31 | Margem do cartão do dia (%@) | 日のカードの余白（%@） | `kit.budget.page.dayCard` |
| 32 | Escrita à mão | 手書き | `card.chip.ink` |
| 33 | Cerca de %@ minuto de leitura | 読むのに約 %@ 分（1 分の時） | `card.readingTime.one` |
| 34 | Notas: %@ caractere | メモ: %@ 字（1 字の時） | `card.memo.characters.one` |
| 35 | Margem do cartão | カードの余白 | `card.source.margin` |
| 36 | Escrito ao lado | 横に書かれた物 | `card.nearby` |
| 37 | %@ documentos | 書類 %@ 件（2 件以上） | `card.chip.documents.other` |
| 38 | Agora | 今 | `card.chip.now` |
| 39 | %1$@ de %2$@ | %2$@ のうち %1$@ | `card.position` |
| 40 | Evento anterior | 前の予定 | `card.previous.event` |
| 41 | Escrita à mão sem evento | 予定の無い手書き | `card.unlinked` |
| 42 | %@ evento | 予定 %@ 件（1 件の時） | `card.chip.events.one` |
| 43 | Índice | 目次〔「索引」とも読める〕 | `card.contents` |
| 44 | Margem do cartão de um evento | ある予定のカードの余白 | `kit.budget.page.eventCard` |
| 45 | Próximo evento | 次の予定 | `card.next.event` |
| 46 | Na hora do evento | 予定の時刻に | `card.alarm.atStart` |
| 47 | Esta página | このページ | `card.thisPage` |
| 48 | %@ fotos | 写真 %@ 枚（2 枚以上） | `card.chip.photos.other` |
| 49 | Escrito em outras páginas | ほかのページに書かれた物 | `card.otherPages` |
| 50 | Detalhes | 詳細 | `card.section.details` |
| 51 | Margem | 余白 | `card.margin` |
| 52 | %@ etiquetas | ラベル %@ 個（2 個以上） | `card.chip.labels.other` |
