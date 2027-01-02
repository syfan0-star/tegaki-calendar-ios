# 1.8 の次の版の、購入のまわりの文（確かめのための表）

> **配らない文書です。** 対象: 1.8（4dc3483c）から後に替わった・足した・消した、購入のシート、閲覧専用の案内とトースト、設定 › 購入 の文。店の「新機能」の文は §4（枝 `r19-w-store`）。訳し戻しは [back/app-1_9-buy.md](back/app-1_9-buy.md)。表は `tools/l10n` の 4dc3483c と今の字から作りました（2026-12-31）。

- 訳を書いたのは AI の役です。別の役が読んで直した所があります（`paywall.after.kept` と `paywall.table.*` の es・fr・it・pt-BR・ko・zh）。元を見ない別の役が、261 の訳を日本語に訳し戻して読み比べました（2026-12-31）。直した所: `paywall.table.sync`（「だけ」が無かった es・fr・it・pt-BR）、`paywall.table.paste`（「文字の」が無かった同じ 4 言語）、`paywall.keptLead`・`paywall.revokedKeptLead`・`toast.readOnly.kept`（「あなたの手書き」が手書きの機能とも読めた de・es・fr・it・pt-BR）、`notice.readOnly.trial.*`（「試す」が無かった 6 言語）、`toast.readOnly.trial.*`（「無料です」だけでお試しを始めると分からなかった 6 言語）、fr の `paywall.table.see`、zh-Hant の `settings.purchase.footer.*`。**母語の人の確認は、まだです。**
- `notice.readOnly.trial`: 小さいボタンに「無料」と日数の両方は入らないので、de・es・fr・it・pt-BR は「無料で試す」（日数はトーストと購入のシートに出る）。幅 320・375・402 pt で 1 行（ja と en は 320 pt で 2 行）。日数を入れない言語があるので %@ は使わず、「14」を字で書いた（`NoticeRowTests` が `ProductIDs.trialDays` と比べる）。
- `store.offline` は de だけ直した。トーストの 3 行が幅 320 pt で切れていた（「…versuchen Sie es ern…」）。
- 本人の言葉: `paywall.keptLead`・`paywall.feeReason`（字を変えない）。
- 決まり: 有料の部分が無料になる、買い切りが出る、と読める言い方をしない。誰も責めない。お金を払っているかもしれない人（App Store に確かめられない時）に購読を勧めない。

## 1. 替わった文

| キー | 1.8 | 今 | 理由 |
| --- | --- | --- | --- |
| `paywall.intro` | iPad のカレンダーの上に、Apple Pencil で自由に書ける手帳です。 | iPad と iPhone のカレンダーの上に、Apple Pencil や指で自由に書ける手帳です。 | iPhone でも使える事を言う |
| `paywall.revokedLead` | 購入が返金または取り消されました。再び使うには購読してください。 | 購入が返金または取り消されました。書く・消す・予定を作るには購読が必要です。 | 見る・書き出すは返金の後も使えるので「再び使うには」は本当ではない。手書きが無い端末の文 |
| `paywall.trialIneligible` | 無料試用の対象外です（お試しは 1 つの Apple Account につき 1 回）。 | 無料のお試しは、1 つの Apple Account につき 1 回です。 | 断る言い方をやめた |
| `paywall.trialRest` | 試用期間が終わると自動的に有料になります。試用中に解約すれば料金はかかりません。 | 試用期間が終わると自動的に有料になります。お試しの終わる 24 時間前までに解約すれば、料金はかかりません。 | Apple の決まりは「試用の終わる 24 時間前まで」。店の説明（1.8）と同じ文 |
| `settings.purchase.footer.cancel` | 解約は端末の%@から。解約しても期間の終わりまで使えます。 | 解約は端末の%@から。解約しても期間の終わりまで使えます。 | 日本語は同じ。zh-Hant だけ直した: 「到期間結束」は「到期（期限が切れる）」と先に読まれるので「到目前期間結束」 |
| `settings.purchase.footer.trial` | 解約は端末の%@から。解約しても期間の終わりまで使えます。試用中に解約すれば料金はかかりません。 | 解約は端末の%@から。解約しても期間の終わりまで使えます。お試しの終わる 24 時間前までに解約すれば、料金はかかりません。 | 同じ（24 時間前まで） |
| `kit.plan.note.unknown` | 購入の状態を確認できていません。回線が戻ると自動で確認します。 | 購入の状態を確認できていません。インターネットにつながる所でアプリを開き直すと、もう一度確認します。 | 「回線が戻ると自動で確認」は本当ではない。確かめ直すのは、アプリに戻った時・開いた時・「再読み込み」だけ |
| `store.offline` | App Store に接続できません。回線を確認してもう一度お試しください | App Store に接続できません。回線を確認してもう一度お試しください | 日本語は同じ。de だけ短くした: 「Keine Verbindung zum App Store. …」→「App Store nicht erreichbar. …」（トーストが 320 pt で切れていた） |

### 訳の今の字

| キー | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `paywall.intro` | A planner you can write in freely with Apple Pencil or a finger, right over the calendar on your iPad and iPhone. | 这是一本手帐，可以用 Apple Pencil 或手指在 iPad 和 iPhone 的日历上自由书写。 | 這是一本手帳，可以用 Apple Pencil 或手指在 iPad 和 iPhone 的行事曆上自由書寫。 | iPad와 iPhone의 캘린더 위에 Apple Pencil이나 손가락으로 자유롭게 쓸 수 있는 플래너예요. | Un agenda où écrire librement avec l’Apple Pencil ou le doigt, directement sur le calendrier de l’iPad et de l’iPhone. | Ein Planer, in dem Sie mit Apple Pencil oder Finger frei schreiben können, direkt auf dem Kalender von iPad und iPhone. | Una agenda para escribir libremente con el Apple Pencil o el dedo, directamente sobre el calendario del iPad y del iPhone. | Un’agenda su cui scrivere liberamente con Apple Pencil o con il dito, direttamente sul calendario di iPad e iPhone. | Uma agenda para escrever à vontade com o Apple Pencil ou o dedo, direto no calendário do iPad e do iPhone. |
| `paywall.revokedLead` | Your purchase was refunded or canceled. Subscribe to write, erase or create events. | 你的购买已被退款或取消。书写、擦除或创建日程需要订阅。 | 你的購買已退款或取消。書寫、擦除或製作行程需要訂閱。 | 구입이 환불되었거나 취소되었어요. 쓰기, 지우기, 일정 만들기는 구독이 필요해요. | Votre achat a été remboursé ou annulé. Abonnez-vous pour écrire, effacer ou créer des évènements. | Ihr Kauf wurde erstattet oder widerrufen. Zum Schreiben, Radieren und Erstellen von Terminen ist ein Abo nötig. | Su compra se ha reembolsado o cancelado. Suscríbase para escribir, borrar o crear eventos. | L’acquisto è stato rimborsato o annullato. Si abboni per scrivere, cancellare o creare eventi. | Sua compra foi reembolsada ou cancelada. Assine para escrever, apagar ou criar eventos. |
| `paywall.trialIneligible` | The free trial is available once per Apple Account. | 每个 Apple 账户可免费试用一次。 | 每個 Apple 帳號可免費試用一次。 | 무료 체험은 Apple 계정당 1회 이용할 수 있어요. | L’essai gratuit est disponible une fois par compte Apple. | Die kostenlose Testphase ist einmal pro Apple Account verfügbar. | La prueba gratuita está disponible una vez por cuenta de Apple. | La prova gratuita è disponibile una volta per Apple Account. | O teste grátis está disponível uma vez por Conta Apple. |
| `paywall.trialRest` | When the free trial ends, it automatically becomes a paid subscription. If you cancel at least 24 hours before the free trial ends, you are not charged. | 试用期结束后将自动转为付费订阅。如在试用期结束前至少 24 小时取消，则不会收费。 | 試用期結束後將自動轉為付費訂閱。如在試用期結束前至少 24 小時取消，則不會收費。 | 체험 기간이 끝나면 자동으로 유료 구독으로 전환돼요. 체험이 끝나기 최소 24시간 전까지 해지하면 요금이 청구되지 않아요. | À la fin de l’essai, l’abonnement devient automatiquement payant. Si vous résiliez au moins 24 heures avant la fin de l’essai, rien ne vous est facturé. | Nach der Testphase wird das Abo automatisch kostenpflichtig. Wenn Sie mindestens 24 Stunden vor Ende der Testphase kündigen, fallen keine Kosten an. | Al terminar, la prueba se convierte automáticamente en una suscripción de pago. Si cancela al menos 24 horas antes de que termine la prueba, no se le cobra nada. | Al termine, la prova diventa automaticamente un abbonamento a pagamento. Se disdice almeno 24 ore prima della fine della prova, non paga nulla. | Quando o teste termina, ele se torna automaticamente uma assinatura paga. Se cancelar pelo menos 24 horas antes do fim do teste, nada será cobrado. |
| `settings.purchase.footer.cancel` | To cancel, go to %@ on your device. After you cancel, you can keep using the app until the end of the period. | 如需取消，请前往设备上的%@。取消后，你仍可使用到当前周期结束。 | 如需取消，請前往裝置上的%@。取消後，仍可使用到目前期間結束。 | 해지는 기기의 %@에서 할 수 있어요. 해지해도 기간이 끝날 때까지 쓸 수 있어요. | Pour résilier, allez dans %@ sur votre appareil. Après la résiliation, vous pouvez utiliser l’app jusqu’à la fin de la période. | Kündigen können Sie auf Ihrem Gerät unter %@. Nach der Kündigung können Sie die App bis zum Ende des Zeitraums nutzen. | Para cancelar, vaya a %@ en su dispositivo. Tras cancelar, puede usar la app hasta el final del periodo. | Per disdire, vada in %@ sul dispositivo. Dopo la disdetta, può usare l’app fino alla fine del periodo. | Para cancelar, acesse %@ no seu dispositivo. Depois de cancelar, você pode usar o app até o fim do período. |
| `settings.purchase.footer.trial` | To cancel, go to %@ on your device. After you cancel, you can keep using the app until the end of the period. If you cancel at least 24 hours before the free trial ends, you are not charged. | 如需取消，请前往设备上的%@。取消后，你仍可使用到当前周期结束。如在试用期结束前至少 24 小时取消，则不会收费。 | 如需取消，請前往裝置上的%@。取消後，仍可使用到目前期間結束。如在試用期結束前至少 24 小時取消，則不會收費。 | 해지는 기기의 %@에서 할 수 있어요. 해지해도 기간이 끝날 때까지 쓸 수 있어요. 체험이 끝나기 최소 24시간 전까지 해지하면 요금이 청구되지 않아요. | Pour résilier, allez dans %@ sur votre appareil. Après la résiliation, vous pouvez utiliser l’app jusqu’à la fin de la période. Si vous résiliez au moins 24 heures avant la fin de l’essai, rien ne vous est facturé. | Kündigen können Sie auf Ihrem Gerät unter %@. Nach der Kündigung können Sie die App bis zum Ende des Zeitraums nutzen. Wenn Sie mindestens 24 Stunden vor Ende der Testphase kündigen, fallen keine Kosten an. | Para cancelar, vaya a %@ en su dispositivo. Tras cancelar, puede usar la app hasta el final del periodo. Si cancela al menos 24 horas antes de que termine la prueba, no se le cobra nada. | Per disdire, vada in %@ sul dispositivo. Dopo la disdetta, può usare l’app fino alla fine del periodo. Se disdice almeno 24 ore prima della fine della prova, non paga nulla. | Para cancelar, acesse %@ no seu dispositivo. Depois de cancelar, você pode usar o app até o fim do período. Se cancelar pelo menos 24 horas antes do fim do teste, nada será cobrado. |
| `kit.plan.note.unknown` | Your purchase could not be checked. Open the app again where you have an internet connection, and it is checked again. | 暂时无法确认购买状态。请在有网络的地方重新打开 App，届时会再次确认。 | 目前無法確認購買狀態。請在有網路的地方重新打開 App，屆時會再次確認。 | 구입 상태를 확인하지 못했어요. 인터넷에 연결된 곳에서 앱을 다시 열면 다시 확인해요. | L’état de votre achat n’a pas pu être vérifié. Rouvrez l’app avec une connexion Internet et il sera vérifié de nouveau. | Ihr Kauf konnte nicht geprüft werden. Öffnen Sie die App mit einer Internetverbindung erneut, dann wird er noch einmal geprüft. | No se ha podido comprobar su compra. Vuelva a abrir la app con conexión a internet y se comprobará de nuevo. | Non è stato possibile verificare l’acquisto. Riapra l’app con una connessione a internet e la verifica verrà ripetuta. | Não foi possível verificar sua compra. Abra o app novamente com conexão à internet e a verificação será refeita. |
| `store.offline` | Cannot connect to the App Store. Check your connection and try again | 无法连接到 App Store。请检查网络后再试一次 | 無法連線到 App Store。請檢查網路後再試一次 | App Store에 연결할 수 없어요. 인터넷 연결을 확인하고 다시 시도해 주세요 | Connexion à l’App Store impossible. Vérifiez votre connexion et réessayez | App Store nicht erreichbar. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut | No se puede conectar con el App Store. Compruebe la conexión e inténtelo de nuevo | Impossibile connettersi all’App Store. Verifichi la connessione e riprovi | Não é possível conectar à App Store. Confira a conexão e tente de novo |

## 2. 足した文

| キー | ja | en | zh-Hans | zh-Hant | ko | fr | de | es | it | pt-BR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `paywall.after.kept` | やめた後も、書いた手書きは残ります。 | If you cancel, your handwriting stays. | 取消订阅后，手写内容仍会保留。 | 取消訂閱後，手寫內容仍會保留。 | 해지해도 이미 쓴 손글씨는 남아 있어요. | Si vous résiliez, ce que vous avez écrit est conservé. | Nach einer Kündigung bleibt Ihre Handschrift erhalten. | Si cancela, lo que ha escrito se conserva. | Se disdice, ciò che ha scritto non viene cancellato. | Se cancelar, o que você escreveu não é apagado. |
| `paywall.feeReason` | 購読の料金は、新しい iOS への対応と、改善を続けるために使っています。買い切りにしていないのは、そのためです。 | Subscription fees go toward supporting new versions of iOS and continuing to improve the app. That is why it is not sold as a one-time purchase. | 订阅费用用于适配新版 iOS 和持续改进 App。没有采用买断制，正是出于这个原因。 | 訂閱費用用於支援新版 iOS 和持續改進 App。沒有採用買斷制，正是出於這個原因。 | 구독료는 새로운 iOS에 맞추고 앱을 계속 개선하는 데 쓰고 있어요. 한 번만 구입하는 방식으로 판매하지 않는 것은 그 때문이에요. | Le prix des abonnements sert à adapter l’app aux nouvelles versions d’iOS et à continuer de l’améliorer. C’est pour cela qu’elle n’est pas proposée en achat unique. | Die Einnahmen aus den Abos fließen in die Anpassung an neue iOS-Versionen und die weitere Verbesserung der App. Deshalb gibt es sie nicht als Einmalkauf. | El importe de las suscripciones se destina a adaptar la app a las nuevas versiones de iOS y a seguir mejorándola. Por eso no se vende como compra única. | Il ricavato degli abbonamenti serve ad adattare l’app alle nuove versioni di iOS e a continuare a migliorarla. Per questo non è proposta come acquisto una tantum. | O valor das assinaturas é usado para adaptar o app às novas versões do iOS e continuar a melhorá-lo. Por isso ele não é vendido como compra única. |
| `paywall.keptLead` | 書いた手書きは、このまま残っています。続きを書くには、購読をお選びください。 | Your handwriting is still here. To go on writing, choose a subscription. | 你的手写内容仍然保留着。若要继续书写，请选择订阅。 | 你的手寫內容仍然保留著。若要繼續書寫，請選擇訂閱。 | 쓴 손글씨는 그대로 남아 있어요. 이어서 쓰려면 구독을 선택해 주세요. | Ce que vous avez écrit est toujours là. Pour continuer à écrire, choisissez un abonnement. | Was Sie geschrieben haben, ist weiterhin da. Um weiterzuschreiben, wählen Sie bitte ein Abo. | Lo que ha escrito sigue aquí. Para seguir escribiendo, elija una suscripción. | Ciò che ha scritto è ancora qui. Per continuare a scrivere, scelga un abbonamento. | O que você escreveu continua aqui. Para continuar escrevendo, escolha uma assinatura. |
| `paywall.revokedKeptLead` | 購入が返金または取り消されました。書いた手書きは残っています。続きを書くには、購読をお選びください。 | Your purchase was refunded or canceled. Your handwriting is still here. To go on writing, choose a subscription. | 你的购买已被退款或取消。你的手写内容仍然保留着。若要继续书写，请选择订阅。 | 你的購買已退款或取消。你的手寫內容仍然保留著。若要繼續書寫，請選擇訂閱。 | 구입이 환불되었거나 취소되었어요. 쓴 손글씨는 그대로 남아 있어요. 이어서 쓰려면 구독을 선택해 주세요. | Votre achat a été remboursé ou annulé. Ce que vous avez écrit est toujours là. Pour continuer à écrire, choisissez un abonnement. | Ihr Kauf wurde erstattet oder widerrufen. Was Sie geschrieben haben, ist weiterhin da. Um weiterzuschreiben, wählen Sie bitte ein Abo. | Su compra se ha reembolsado o cancelado. Lo que ha escrito sigue aquí. Para seguir escribiendo, elija una suscripción. | L’acquisto è stato rimborsato o annullato. Ciò che ha scritto è ancora qui. Per continuare a scrivere, scelga un abbonamento. | Sua compra foi reembolsada ou cancelada. O que você escreveu continua aqui. Para continuar escrevendo, escolha uma assinatura. |
| `paywall.table.events` | 予定を作る・直す・消す | Create, edit and delete events | 创建、编辑和删除日程 | 製作、編輯和刪除行程 | 일정 만들기, 편집, 삭제 | Créer, modifier, supprimer des évènements | Termine erstellen, ändern, löschen | Crear, editar y eliminar eventos | Creare, modificare, eliminare eventi | Criar, editar e apagar eventos |
| `paywall.table.export` | 手書きを書き出す | Export handwriting | 导出手写内容 | 匯出手寫內容 | 손글씨 내보내기 | Exporter l’écriture manuscrite | Handschrift exportieren | Exportar escritura a mano | Esportare la scrittura a mano | Exportar escrita à mão |
| `paywall.table.sync` | iCloud で同期（無料は受信だけ） | iCloud sync (free: receive only) | iCloud 同步（免费仅接收） | iCloud 同步（免費僅接收） | iCloud 동기화(무료는 받기만) | Synchro iCloud (gratuit : réception seule) | iCloud-Sync (gratis nur Empfang) | Sincronizar con iCloud (gratis: solo recibir) | Sincronizzazione iCloud (gratis: solo ricezione) | Sincronização iCloud (grátis: só receber) |
| `paywall.table.free` | 無料 | Free | 免费 | 免費 | 무료 | Gratuit | Gratis | Gratis | Gratis | Grátis |
| `paywall.table.list.paid` | 購読だけ | Only with a subscription | 仅限订阅 | 僅限訂閱 | 구독 전용 | Uniquement avec l’abonnement | Nur mit Abo | Solo con la suscripción | Solo con l’abbonamento | Somente com a assinatura |
| `paywall.table.note.trial` | お試し中は、すべて使えます。 | The free trial includes everything. | 免费试用期间可以使用全部功能。 | 免費試用期間可以使用全部功能。 | 무료 체험에는 모든 기능이 포함돼요. | L’essai gratuit comprend tout. | Die kostenlose Testphase enthält alles. | La prueba gratuita lo incluye todo. | La prova gratuita comprende tutto. | O teste grátis inclui tudo. |
| `paywall.table.paid` | 購読 | Subscribed | 订阅 | 訂閱 | 구독 | Abonné | Abo | Suscripción | Abbonato | Assinatura |
| `paywall.table.paste` | 写真・PDF・文字の札を貼る | Insert photos, PDFs, text labels | 插入照片、PDF 和文字标签 | 插入照片、PDF 和文字標籤 | 사진, PDF, 텍스트 라벨 삽입 | Insérer photos, PDF, étiquettes de texte | Fotos, PDFs, Textetiketten einfügen | Insertar fotos, PDF, etiquetas de texto | Inserire foto, PDF, etichette di testo | Inserir fotos, PDFs, etiquetas de texto |
| `paywall.table.see` | 予定と手書きを見る | View events and handwriting | 查看日程和手写内容 | 檢視行程和手寫內容 | 일정과 손글씨 보기 | Voir évènements et écriture manuscrite | Termine und Handschrift ansehen | Ver eventos y escritura a mano | Vedere eventi e scrittura a mano | Ver eventos e escrita à mão |
| `paywall.table.spoken.both` | %@。無料でも購読でも使えます | %@. Available free and with a subscription | %@。免费和订阅都可以使用 | %@。免費和訂閱都可以使用 | %@. 무료로도, 구독해도 사용할 수 있어요 | %@. Disponible gratuitement et avec l’abonnement | %@. Kostenlos und mit Abo verfügbar | %@. Disponible gratis y con la suscripción | %@. Disponibile gratis e con l’abbonamento | %@. Disponível grátis e com a assinatura |
| `paywall.table.spoken.paid` | %@。無料では使えません。購読で使えます | %@. Not available free. Available with a subscription | %@。未订阅时不能使用。订阅后可以使用 | %@。未訂閱時不能使用。訂閱後可以使用 | %@. 무료로는 사용할 수 없어요. 구독하면 사용할 수 있어요 | %@. Non disponible gratuitement. Disponible avec l’abonnement | %@. Kostenlos nicht verfügbar. Mit Abo verfügbar | %@. No disponible gratis. Disponible con la suscripción | %@. Non disponibile gratis. Disponibile con l’abbonamento | %@. Não está disponível grátis. Está disponível com a assinatura |
| `paywall.table.write` | 書く・消す | Write and erase by hand | 手写和擦除 | 手寫和擦除 | 손글씨 쓰기와 지우기 | Écrire à la main et effacer | Von Hand schreiben und radieren | Escribir a mano y borrar | Scrivere a mano e cancellare | Escrever à mão e apagar |
| `notice.readOnly.trial` | 14 日間無料で試す | Try 14 Days Free | 免费试用 14 天 | 免費試用 14 天 | 14일 무료 체험 | Essai gratuit | Gratis testen | Probar gratis | Prova gratis | Testar grátis |
| `notice.readOnly.details` | 詳しく | Details | 详情 | 詳情 | 자세히 | Détails | Details | Detalles | Dettagli | Detalhes |
| `notice.readOnly.free` | 閲覧専用です。見る・書き出すは今のまま使えます。 | View Only. You can still view and export. | 仅查看。仍可查看和导出。 | 僅檢視。仍可檢視和匯出。 | 보기 전용이에요. 보기와 내보내기는 그대로 쓸 수 있어요. | Lecture seule. Consulter et exporter reste possible. | Nur ansehen. Ansehen und Exportieren geht weiterhin. | Solo lectura. Puede seguir viendo y exportando. | Sola lettura. Può ancora vedere ed esportare. | Somente leitura. Você ainda pode ver e exportar. |
| `notice.readOnly.unchecked` | 閲覧専用です。購入の状態を確認できていません。 | View Only. Your purchase could not be checked. | 仅查看。暂时无法确认购买状态。 | 僅檢視。目前無法確認購買狀態。 | 보기 전용이에요. 구입 상태를 확인하지 못했어요. | Lecture seule. L’état de votre achat n’a pas pu être vérifié. | Nur ansehen. Ihr Kauf konnte nicht geprüft werden. | Solo lectura. No se ha podido comprobar su compra. | Sola lettura. Non è stato possibile verificare l’acquisto. | Somente leitura. Não foi possível verificar sua compra. |
| `toast.readOnly.trial.one` | 最初の %@ 日間は無料で使えます | You can try it free for the first %@ day | 前 %@ 天可以免费使用 | 前 %@ 天可以免費使用 | 처음 %@일은 무료로 쓸 수 있어요 | Vous pouvez l’essayer gratuitement le premier jour (%@) | Den ersten Tag (%@) können Sie kostenlos testen | Puede probarla gratis el primer día (%@) | Può provarla gratis per il primo giorno (%@) | Você pode testar grátis no primeiro dia (%@) |
| `toast.readOnly.trial.other` | 最初の %@ 日間は無料で使えます | You can try it free for the first %@ days | 前 %@ 天可以免费使用 | 前 %@ 天可以免費使用 | 처음 %@일은 무료로 쓸 수 있어요 | Vous pouvez l’essayer gratuitement les %@ premiers jours | Die ersten %@ Tage können Sie kostenlos testen | Puede probarla gratis los primeros %@ días | Può provarla gratis per i primi %@ giorni | Você pode testar grátis nos primeiros %@ dias |
| `toast.readOnly.kept` | 書いた手書きは残っています。続きを書くには購読が必要です | Your handwriting is still here. To go on writing, choose a subscription | 你的手写内容仍然保留着。若要继续书写，请选择订阅 | 你的手寫內容仍然保留著。若要繼續書寫，請選擇訂閱 | 쓴 손글씨는 그대로 남아 있어요. 이어서 쓰려면 구독을 선택해 주세요 | Ce que vous avez écrit est toujours là. Pour continuer à écrire, choisissez un abonnement | Was Sie geschrieben haben, ist weiterhin da. Um weiterzuschreiben, wählen Sie bitte ein Abo | Lo que ha escrito sigue aquí. Para seguir escribiendo, elija una suscripción | Ciò che ha scritto è ancora qui. Per continuare a scrivere, scelga un abbonamento | O que você escreveu continua aqui. Para continuar escrevendo, escolha uma assinatura |

## 3. 消した文

- `paywall.feature.events`: 手書きから予定を作る。予定の作成・編集
- `paywall.feature.ink`: 手書き（ペン・マーカー・消しゴム・投げなわ）
- `paywall.feature.sync`: iCloud で iPad・iPhone と同期

`paywall.feature.sync` の代わりは `paywall.table.sync`（表の行。無料でもほかの端末の手書きは届くが、新しく書けないので送る物は無い）。

## 4. 店の「新機能」の文（2027-01-01、枝 `r19-w-store`。2 回目は枝 `r19-w-store2`、3 回目は枝 `r19-w-words`、4 回目は枝 `r19-w-words2`）

**今の字は 2 回目の物（10 の点。§4.5）に、3 回目（2027-01-02。§4.6）の直しを入れた物: 点 9 はどの言語も、ほかに en-US 3・8、de-DE 4、fr-FR 3・4、it 4、es-ES・es-MX 4。その後、4 回目（同じ日。§4.7）に、点 3 の終わりの文をどの言語も替えた。** §4.1〜§4.4 は 1 回目（9 つの点）の記録で、点の番号も 1 回目の物。2 回目からは、点 9 が「表示されない手書き」、点 10 が「細い線」。

元は契約 [R1_9_CONTRACT.md](../R1_9_CONTRACT.md) §7.1 の 9 つの点（本人の承認 2027-01-01）。`docs/store/ja/whatsnew.txt` はそれを 1 字も替えずに写した物で、`source-ja` は後ろに訳についての 1 行が付く。説明とプロモーションは、どの言語も替えていない。

**した人**（どれも AI の役。母語の人は、まだ読んでいない）

- 訳: 4 つの役が、source-ja から 11 の文を書いた（en-US・de-DE ／ fr-FR・it ／ es-MX・es-ES・pt-BR・pt-PT ／ ko・zh-Hans・zh-Hant）。en-GB・en-AU・en-CA は en-US の、fr-CA は fr-FR の写し。
- 元を見ない逆翻訳: 別の 3 つの役が、日本語の元を開かずに 11 の文を訳し戻し、迷う所を書いた。
- 判定: また別の役が、逆翻訳と日本語を点ごとに比べ、訳を直した。直した後の字の、元を見ない逆翻訳は 2 回目にした（§4.5）。

### 4.1 日本語との違いと、直した所

「違い」は、訳の誤り（直した）と、直さなくてよい言い方（自由）に分けた。逆翻訳の方の誤りは無かった（読んだ役が自分で取り下げた物を除く）。

| 点 | 違い | 判定 | した事 |
| --- | --- | --- | --- |
| 1 時刻 | zh-Hans・zh-Hant の「みんなの求めで」、de の「あなたが望まれたとおり」は、元より強い。en の "By request" は「頼めば」とも読める | 誤り | 「いただいた要望に答えて」の形にそろえた（zh は「いただいた提案により」）。だれの要望かは、どの言語も書いていない |
| 1 時刻 | fr・it・es・pt・ko・zh は「設定」だけで、iPhone の「設定」アプリと紛れる | 誤り | 1.8 の文と同じに「アプリの」を足した（en・de は初めからある） |
| 1 時刻 | es-MX は、画面の上の時計とも読める。zh の「0:00 至 12:00 的时间」は時間の長さとも読める | 誤り | 「どの時刻が上に来るか」「0:00 から 12:00 の中の、ある時刻」に |
| 2 ▲ | 「など」が、言語で「ほかの物」と「挿入した物」に分かれた | 自由 | アプリの設定の註の語（挿入した物）にそろえた。ko・zh は「など」のまま。zh・ko は、見える物が何かを足した |
| 3 短い線 | es・pt の「予定の上」は「予定について」とも読める。de の Karte は「地図」とも読める。fr は硬い | 誤り | es・pt は「上に」だけの語、de は「予定か日のカード」、fr は「予定か日に触れると、カードが少し後で開く」に |
| 3・4・8 不具合 | zh は「時々消える。直した」の 2 文で、初めだけ読むと今も起きると読める | 誤り | 「…する問題を直した」の 1 文に。8 は「以前は」を足した |
| 4 余白 | en・de・pt-BR は「2 本の指を寄せる」とも、en・es・pt・zh は「カードの場所を移す」とも読める | 誤り | 「同時に動かす」と「スクロール」（アプリの語）に。ko は「動かず」のまま |
| 4・8 下の方 | zh の「下方」は、カードや紙の外の下とも読める | 誤り | 「下部」「下半部」に |
| 5 祝日 | 名前を全部直したとも読める言語があった | 誤り | どの言語も「一部の名前」に |
| 5 祝日 | zh-Hans だけ「台湾地区」 | 自由 | アプリの一覧の字「台湾」に（1.4.3 の J-CN1 と同じ決め方）。**2 回目に、リードが「台湾地区」を選んだ**（§4.5） |
| 6 地図 | zh の「たとえ…でも、もっと頻繁に」は筋が通らない。ko は「たびたび出て来る」と読める。ほかの言語は、何と比べて多いのかが無い | 誤り | 「名前だけの時に、前より多く」に。**「必ず出る」と読める言い方は、どの言語にも無い**。どこの事か分からない時は出さない事も、全部にある |
| 6 地図 | es・it・pt の「建造物」は工事も思わせる。例の "Tower Bridge" は、建物でも駅でもない | 誤り | 「建物」に。例を替えた（§4.2） |
| 7 購入の画面 | — | 同じ | 無料の中身が変わったと読める言語は無い |
| 8 メニュー | en・de は「このメニューの後」、ko・zh は「出た後」、ほかは「使った後」 | 誤り | 全部「使った後」に（契約 §3.2: 「すべてを選択」を選んだ後に起きた） |
| 8 メニュー | 「ふだんは」は、まだ出る事があると読める | 自由 | そのまま。本当に出る事がある（契約 §3.2）。es・pt は語の順だけ直した |
| 9 細い線 | fr・it・es・pt の「より見やすい太さ」は直訳で、太くなると分からない | 誤り | 「太く表示するので、見やすい」に（en・de と同じ） |

直した点の番号: en-US 1・4・5・6・8、de-DE 1・3・4・5・6・8、fr-FR 1・2・3・6・9、it 1・2・6・9、es-MX・es-ES・pt-BR・pt-PT・ko 7 のほか全部、zh-Hans・zh-Hant 1〜6・8。最後の行（訳について）は、どれも 1.8 と 1 字も違わない。

### 4.2 点 6 の例の場所

「東京タワー」は、ローマ字では、録った答えで地図が出ない。だから言語ごとに、録った答えで正しい地図が出た名前にした。**その言語の iPhone で確かめた名前は無い**（ko だけは、Mac の韓国語で聞いた答えがある）。

| 言語 | 名前 | 録った答え |
| --- | --- | --- |
| en-US・it・es-MX・es-ES・pt-BR・pt-PT | Grand Central Terminal | 英語と日本語の端末で出た。駅で、建物でもある |
| de-DE | Berlin Hauptbahnhof | 日本語の端末で出た。英語の端末では出ない（英語の名前で返るため）。ドイツ語の端末では、打った名前で返る見込み |
| fr-FR | Musée du Louvre | 英語の端末で出た。日本語の端末では出ない（日本語の名前で返るため） |
| ko | 첨성대 | Mac の韓国語で出た |
| zh-Hans | 上海虹桥站 | 日本語の端末で出た。英語の端末では出ない |
| zh-Hant | 台北101 | 日本語の端末で出た（`CardPlaceRuleTests`）。英語の端末では出ない |

### 4.3 残り（1 回目の時点。1・4・5 は 2 回目で済み。今の残りは §4.5 と §4.6 の終わり）

1. 【済み】**点 2 の、紙を引く指の数**（日本語にも訳にも無い。逆翻訳の 3 つの役が、そろって挙げた）。「指でも書く」がオンの時は 2 本の指が要り、iPhone は初めからオン。1 本で引くと線が書かれる。アプリの設定の註と SUPPORT には書いてある。日本語が承認済みなので、訳だけに足さなかった。足すなら日本語から: 「紙を下へ引くと見えます（「指でも書く」がオンのときは 2 本の指で）。」
2. 【4 回目で済み。§4.7】点 3 の「少しだけ遅くなりました」は、「指でも書く」がオンの時だけの事（契約 §3.4）。日本語が書いていないので、訳にも足していない。
3. 点 1 の日本語は「設定 ›」だけで、1.8 の「アプリの 設定 ›」と違う。訳には「アプリの」がある。
4. 【逆翻訳は済み。母語の人の読みは残り】直した字の、元を見ない逆翻訳。母語の人の読み。
5. 【済み】zh-Hans の「台湾」。中国大陸の読み手には「台湾地区」が無難、という訳した役の考えがある。
6. pt-PT の “Selecionar Tudo”: アプリのポルトガル語はブラジルの物だけなので、メニューもその字と見た。ポルトガルの端末の画面は見ていない（違っても、大文字 1 つ）。
7. アプリの it の字「Questa impostazione vale per ogni singolo dispositivo」（`settings.startHour.footer` の終わり）は、「どの端末にも効く」とも読める。店の文は別の言い方にした。アプリの字は替えていない。

### 4.4 機械の確かめ（2027-01-01、1 回目の字。今の字数は §4.6）

- `tools/l10n/lint.py`: L-1〜L-14 とも ok。凍結の表: OK 287・違い 0。`git diff --check`: なし。
- 新機能の文の字数（上限 4,000。Python の len、終わりの改行を除く）: ja 643・en-US 1,930・de-DE 2,314・fr-FR 2,243・it 2,143・es-MX 2,074・es-ES 2,085・pt-BR 2,019・pt-PT 2,047・ko 860・zh-Hans 599・zh-Hant 597。ほかの欄も全部、上限の中。審査メモ 3,997 バイト。
- Emoji=Yes の字: 数字のほかに無し（▲ は表に無い字）。感嘆符・通貨の記号も無し。数字は、時刻（0:00・12:00）と「台北101」だけ。
- アプリの語（設定・表示開始時刻・自動・指でも書く・余白）は、その言語の `tools/l10n/translations` と 1 字も違わない。「すべてを選択」は iOS の字（iOS 27.3 のシミュレータの字の表。画面では見ていない）。
- アプリは動かしていない。店の入力の欄でも試していない。

### 4.5 2 回目（2027-01-01、枝 `r19-w-store2`）

**日本語で替わった 2 つの点**（契約 §7.1。本人の承認の後に替わった）: 点 2 に「（「指でも書く」がオンのときは 2 本の指で）」を足し、点 9（まれに表示されない手書き）を新しく入れた。訳にも同じ事を入れ、zh-Hans の点 5 を「台湾地区」にした。

その後、別の 3 つの役が、日本語も元の文書も開かずに、**11 の文の全部**を訳し戻した（1 回目に直した字も、今度は全部読まれた）。意味の取り違え（誤訳）も、今もデータが消えると読める文も無かった。だれか 1 人の望みとも読めると言われたのは ko だけ（直した）。挙がった迷いを、判定の役が日本語・契約・アプリの字と点ごとに比べた。

**直した所**

| 点 | 迷い | 言語 | した事 |
| --- | --- | --- | --- |
| 1 時刻 | 「自動のままなら」が「自動では」になり、初めから自動だと分からない | fr・it | 「自動のままにすれば」に |
| 1 時刻 | 「0:00 から 12:00 まで」が、時間の帯とも読める | pt-BR | 「0:00 と 12:00 の間の」に（pt-PT と同じ） |
| 1 時刻 | 「送っていただいた要請」は、1 人の頼みとも読める | ko | 「お寄せいただいた意見を反映して」に |
| 1 時刻 | 「一番上に表示される時間」は、上に出る時計とも読め、「要望により」が宙に浮く | zh-Hans・zh-Hant | 語の順を替えた（「ページを開く時、どの時刻が一番上に来るかを選べる」） |
| 2 ▲ | 「選んだ時刻より前に挿入した物」（入れた時が前）とも読める | pt-BR・pt-PT・fr | 「選んだ時刻より前に、…があれば」の順に。fr は逆翻訳の役が挙げていないが、同じ形なので直した |
| 2・3 | 「打开时」は「オンの時」とも「開いた時」とも読める | zh-Hans | 「开启时」に（zh-Hant は初めから「開啟時」） |
| 3 短い線 | 「予定の上」が、予定より上の所とも読める | es-MX・es-ES・it | 「予定に重ねて引いた」と読める語に。1 回目に避けた「予定について」の読みは、動詞を「書いた」から「引いた」に替えたので無い |
| 3 短い線 | カードが何のカードか分からない（it の scheda は Safari の「タブ」、es・pt はクレジットカードも指す） | en-US・it・es-MX・es-ES・pt-BR・pt-PT | 「予定か日のカード」に（de・fr は初めから）。ko・zh は日本語と同じ「カード」のまま |
| 3 短い線 | 「線が失われないように」は、点 9 の「失われていない」と同じ動詞でぶつかる。de の「あなたの線」は、全部の線とも読める | pt-BR・pt-PT・de | 「残るように」「これらの線が」に |
| 4 余白 | 「カードが動かず」は、カードその物が動くとも読める | ko | 「スクロールせず」に（ほかの言語と同じ） |
| 5 祝日 | 欠けていた日を全部足したと読める | fr・it | 冠詞を外した。fr は「名前のいくつか」も同じ形に |
| 6 地図 | 「出やすい」は筋が少し通らない | zh-Hans | 「前よりよく出る」に（zh-Hant と同じ） |
| 6 地図 | 「적은 때에도」は文法が硬く、「少ない」とも読める | ko | 「적었을 때도」に |
| 8 メニュー | 書けなくなった事が「ときどき」の言語と、そうでない言語があった。日本語に「ときどき」は無い | en・de・fr・it | 「ときどき」を外した（es・pt・ko・zh は初めから無い） |
| 8 メニュー | 「下半部」は紙の半分と読め、不具合が大きく聞こえる | zh-Hant | 「紙の下の端に近い所」に。点 4 の「カードの下半部」は余白の場所の事なので、そのまま |
| 9 手書き | 「書いた物は何も失われていない」に範囲が無く、点 3（線が消えた）とぶつかる | 全部 | 「この時は」「その手書きは」と、この不具合の事だけにした |
| 9 手書き | 出だしが「まれな場合だけ直した」と一瞬読める | zh-Hans・zh-Hant | 語の順を替えた |
| 10 細い線 | Linien は罫線とも読める | de | Striche（点 3・4 と同じ語）に |

直した点の番号: en-US 3・8・9、de-DE 3・8・9・10、fr-FR 1・2・5・8・9、it 1・3・5・8・9、es-ES・es-MX 3・9、pt-BR 1・2・3・9、pt-PT 2・3・9、ko 1・4・6・9、zh-Hans 1・2・3・6・9、zh-Hant 1・8・9。

**直さなかった所**

- アプリの画面の字その物、またはアプリの中と同じ語: es-MX の Ajustes と Usar el dedo、pt-PT の Ajustes、fr の évènement の綴り、de の Fingereingabe、ko の「종일 칸」、zh-Hant の「整天欄」「假日」、zh-Hans の「空白处」「日页面」、es の「deslice el papel hacia abajo」。替えるなら、アプリの字と一緒に。
- 「0:00」「12:00」: アプリは、どの言語でもこの形で出す（`StartHourSettingsSection.swift`）。
- de の kleine Landkarte: 1.8 の新機能の文と同じ語。アプリの字の Kartenausschnitt は、すぐ前の Karte（カード）と並ぶと「カードの一部」とも読める。
- 点 6 の例の場所（it・es の Grand Central Terminal）: 地図が出ると録った答えで分かっている名前なので（§4.2）。
- 点 8 の「ふだんは」: 本当に出る事がある（§4.1）。
- 点 9 の「見えないまま」: en の "remained invisible" は少し硬いが、「ままになる」を言っている語なので残した。
- 敬語の段（it・es の Lei・usted）: アプリと同じ。

**機械の確かめ**（2 回目の字）: `tools/l10n/lint.py` は L-1〜L-14 とも ok（L-12 の幅の注意だけ。触れていないファイル）。凍結の表 OK 287・違い 0。`git diff --check` なし。字数: ja 738・en-US 2,142・de-DE 2,562・fr-FR 2,514・it 2,393・es-MX 2,317・es-ES 2,336・pt-BR 2,274・pt-PT 2,290・ko 974・zh-Hans 663・zh-Hant 666。Emoji=Yes の字は数字だけ（perl の Unicode 13.0 の表）。アプリの語 5 つ（設定・表示開始時刻・自動・指でも書く・余白）は、どの言語も `tools/l10n/translations` と 1 字も違わない。ja は契約 §7.1 と 1 字も違わない。

**残り**（2 回目の時点。今の残りは §4.6 の終わり）

1. **2 回目に直した字（上の表）は、判定の役が日本語と読み比べただけ**。元を見ない逆翻訳は、まだ。【2027-01-02 に済み。§4.6】
2. 母語の人の読み。どの言語も、まだ。
3. 点 9 の直し（枝 `r19-w-ink`、契約 §3.12）は、2027-01-01 に 1.9 へ入った。点 9 は残る。
4. §4.3 の 2・3・6・7 は、そのまま残る。
5. 日本語の点 9 の「書いたものは消えていません」も範囲が無く、点 3 の「消えてしまう」とぶつかった。**リードが「この不具合で消えた手書きはありません。」に替えた**（2027-01-01。点 9 は、もともと本人の承認の後に足した点で、確認ページで新しい点として見せる）。訳は、もう範囲のある文なので、そのまま。2027-01-02 に、点 9 はもう 1 度替わった（§4.6）。

### 4.6 3 回目（2027-01-02、枝 `r19-w-words`）: 点 9 と、6 つの言語の 8 つの文

**日本語で替わった所**（契約 §7.1。リードの決め。本人の承認はまだで、確認ページで印を付けて見せる）: 点 9 の 1 つ目の文の後に「iPad で、カードの下の余白の右の方に書いた手書きが、カードを開き直すと表示されないことがある不具合も直しました。」を足し、終わりの文を「この不具合で」から「これらの不具合で消えた手書きはありません。」に替えた。日本語のほかの 9 つの点と、どの言語の終わりの 1 行（訳について）も、1 字も替えていない。訳のほかの点は、逆翻訳の後に判定の役が 8 つの文を直した（下の表）。

**わけ**: iPad のカードの余白の欠けは、ページの欠けとは別の不具合（契約 §3.12）で、シミュレータの 1.8 では、まれではなく毎回だった。前の文は「まれに」だけなので、余白の事は言っていなかった。

**した人**（AI の役。母語の人は、まだ読んでいない）

- 訳: 1 つの役が、11 の文の点 9 を、日本語・契約 §3.12・アプリの字・その言語の点 4 を見て書いた。1 つ目の不具合（ページ）を言う所は、どの言語も前の字のまま。en-GB・en-AU・en-CA は en-US の、fr-CA は fr-FR の写し。
- 元を見ない逆翻訳（2027-01-02）: 別の 3 つの役が、日本語も元の文書も開かずに、11 の文の**全部**を訳し戻した（en-US・de-DE・fr-FR・it ／ es-ES・es-MX・pt-BR・pt-PT ／ ko・zh-Hans・zh-Hant）。2 回目に直した字（§4.5 の残りの 1）も、この時に初めて読まれた。3 つの役とも、点 1 が表示開始時刻の事だとは、読む前から知っていた（訳には使っていない）。
- 判定（2027-01-02）: また別の役が、逆翻訳を、日本語・契約・アプリの字と点ごとに比べ、6 つの言語の 8 つの文を直した。**直した 8 つの文は、その判定の役が、訳の文だけを見てもう 1 度訳し戻した**（別の役は読んでいない）。

**訳で決めた事**

| 所 | 迷い | 言語 | した事 |
| --- | --- | --- | --- |
| 「カードの下の余白」 | カードの外の余白、または右の余白とも読める | 全部 | 点 4 と同じ、アプリの字の「余白」（`card.margin`）を引用符で囲み、カードの下の方にある事も、点 4 の言い方で書いた |
| 「右の方」 | 「余白の右」は、余白の外の右とも読める | 全部 | 「余白の右の部分」「余白の中の右寄り」に。de は「Seite」（ページとも読める）を使わず「im rechten Teil」に |
| 「カードを開き直すと」 | 点の出だしの「ページを開いたとき」と混ざる | 全部 | 開くのはカードで、2 度目だと分かる語に（again・erneut・rouvriez・si riapriva・volver a abrir・de novo・다시・重新） |
| iPad だけ | 1 つ目の不具合も iPad だけと読める | 全部 | 「iPad で」は 2 つ目の文の中だけに置いた |
| カードが何のカードか | de の Karte は「地図」とも読める | de | 点 4・6 と同じ「予定か日のカード」に。ほかの言語は日本語と同じ「カード」のまま |
| 「これらの不具合で消えた手書きはありません」 | 範囲が無いと、点 3（線が消えた）とぶつかる。前の字の「この時は」のままだと、2 つのうちの後の方だけとも読める | 全部 | 「どちらの場合も」「この 2 つの不具合で」と、2 つの不具合の事だけに |
| 同じ所 | 「두 경우 모두 … 아니에요」は「両方とも、ではない」とも読める | ko | 「이 두 문제로 사라진 손글씨는 없어요」（日本語と同じ形）に |
| 同じ所 | 出だしの「Dans de rares cas」の後の「ces deux cas」は、「2 回だけの、まれな時」とも読める | fr | 「Dans un cas comme dans l’autre」に |

**逆翻訳の答え**: 意味の取り違え（誤訳）、文法の誤り、だれか 1 人の望みとも読める文は、どの言語にも無かった。**点 9 を「手書きが失われた」「今も失われる」と読んだ役は無い**。「どちらの場合も」「この 2 つの不具合で」は、どの役の訳でも、点 9 の 2 つの不具合の事になっている。点 9 の新しい字は、1 字も直していない。

**直した所**（ほかの点の、前からの字。二つ目の読み方が本当でない事を言う所と、日本語の意味が欠けていた所だけ）

| 点 | 迷い | 言語 | した事 |
| --- | --- | --- | --- |
| 3 短い線 | 「あなたが書く線が残るように」は、書く線の全部が危ういとも読める（2 回目に de で直したのと同じ読み） | en-US | 「このような短い線が残るように」（short strokes like these）に |
| 3 短い線 | 「少し後で開く」だけで、「押してから開くまで」が無く、「もっと後の時刻に開く」とも読める。言い方もぎこちない | fr | 「開くまでに、少し長くかかる」（met un peu plus de temps à s’ouvrir）に。ほかの言語と同じ形 |
| 4 余白 | 「weiter unten im Bereich „Rand“」は「余白の中の、さらに下の方」とも読める | de | 点 9 と同じ「カードの下の方にある「Rand」の所で」に |
| 4 余白 | 「一緒に」は「2 本の指を付けて」とも読める（1 回目に en・de・pt-BR で直したのと同じ） | fr・it | 「同時に」（en même temps・contemporaneamente）に |
| 4 余白 | 「カードが動かず」は、カードその物が動かないとも読める（2 回目に ko で直したのと同じ） | es-ES・es-MX | 「カードの中身が動かず」（el contenido de la tarjeta）に。pt-PT と同じ形 |
| 8 メニュー | 「write toward the bottom」は「下の方向へ書いていく」とも読める。書けなくなったのは、紙の下の方という場所（契約 §3.2） | en-US | 「紙の下の部分に」（in the lower part of the paper）に |

直した点の番号: en-US 3・8、de-DE 4、fr-FR 3・4、it 4、es-ES・es-MX 4。pt-BR・pt-PT・ko・zh-Hans・zh-Hant は、判定では 1 字も直していない。

直した 8 つの文の訳し戻し（判定の役。その文だけから）:

- en-US 3: このような短い線が残るように、予定や日のカードは、押した後、開くまでに少しだけ長くかかるようになりました。
- en-US 8: このメニューを使った後、紙の下の部分に書けなくなっていました。
- de-DE 4: 予定や日のカードの下の方にある「Rand」の所で、2 本の指を同時に動かすと、カードがスクロールする代わりに、線ができることがありました。
- fr-FR 3: このような線が残るように、予定か日に触れた時、カードが開くまでに、少しだけ長くかかるようになりました。
- fr-FR 4: カードの下の方の「Marge」で、2 本の指を同時に滑らせると、カードがスクロールする代わりに、線が引かれることがありました。
- it 4: カードの下の方の「Margine」で、2 本の指を同時に動かすと、線が引かれて、カードがスクロールしないことがありました。
- es-ES 4・es-MX 4: カードの下の方の「Margen」で、2 本の指を同時に滑らせると、カードの中身がスクロールせず、線が描かれることがありました。

**直さなかった所**（§4.5 の「直さなかった所」も、そのまま）

- アプリの字その物: ko の「기기마다 따로 저장해요」（`settings.startHour.footer`）、zh-Hans の「位置」（`event.location`）、es の「zona de todo el día」（`card.source.band`）、pt-PT の「assinatura」（`paywall.table.paid`。アプリのポルトガル語はブラジルの物だけ）。
- 日本語が書いていない事: どのページの「紙」か、点 9 の 1 つ目の不具合がどの端末か、点 3 で消えた線が戻るか（戻らない）、点 3 の遅れが「指でも書く」がオンの時だけである事（§4.3 の 2）。足すなら日本語から。
- 点 3 と点 9 の対比（点 9 だけが「失われていない」と言うので、点 3 の線は本当に消えたと読める）: 本当の事なので、このまま。
- ko の点 9 の「사라진」: 「見えなくなった」の意味もあるが、すぐ前が「表示されなかった」なので、失われたかどうかの話と読める（読んだ役も、そう読んだ）。日本語の「消えた」と同じ。
- zh-Hans・zh-Hant の点 1 の語の順: 読み始めが「週と日のページを選ぶ」と取れるが、終わりまで読めば意味は 1 つ。2 回目に、ほかの読み違いを避けて決めた順。替えるなら「现在可以自行选择，打开周页面和日页面时，哪个时间显示在最上方」（zh-Hant も同じ形）。
- es・pt の点 5 の「en／em Hong Kong」が、翌日だけに掛かるとも読める所: 聖金曜日はマカオでも抜けていたので（1.8 と今の `TegakiKit/HolidayData/MO.json` を照らした。契約 §3.10）、どちらに読んでも、うそではない。
- it の点 3「un po’ più tardi dopo il tocco」、es の点 3「después del toque」、pt の点 3「escritos」: 硬いが、意味は 1 つ。

**機械の確かめ**（3 回目の字。判定の直しの後）: `tools/l10n/lint.py` は L-1〜L-14 とも ok（L-12 の幅の注意だけ。触れていないファイル）。凍結の表 OK 373・違い 0。`git diff --check` なし。字数（上限 4,000。Python の len、終わりの改行を除く）: ja 803・en-US 2,325・de-DE 2,833・fr-FR 2,735・it 2,595・es-MX 2,529・es-ES 2,552・pt-BR 2,445・pt-PT 2,466・ko 1,042・zh-Hans 720・zh-Hant 724。Emoji=Yes の字は数字だけ（perl の Unicode 13.0 の表）。点 9 の「余白」は、どの言語も `tools/l10n/translations` の `card.margin` と 1 字も違わない。ja は契約 §7.1 と 1 字も違わない。アプリは動かしていない。店の入力の欄でも試していない。

**今の残り**

1. 判定の役が 3 回目に直した 8 つの文は、その役が自分で読み直しただけ。別の役は読んでいない。
2. 母語の人の読み。どの言語も、まだ。
3. iPad の余白の欠けが、本物の iPad の 1.8 でも起きるかは【未確認】（契約 §10）。訳は、日本語の「ことがある」のとおりで、毎回とは書いていない。
4. §4.3 の 2・3・6・7 は、そのまま残る。

### 4.7 4 回目（2027-01-02、枝 `r19-w-words2`）: 点 3 の終わりの文

**替えたわけ**: 「書いた線を残すため、押してからカードが開くまでが、少しだけ遅くなりました。」は、だれのカードも遅くなると読める。遅くなるのは「指でも書く」がオンの時だけ（契約 §3.4）。リードの決めで、日本語に「「指でも書く」がオンのときは、」を足し、11 の訳も同じ意味にした。本人の承認はまだで、確認ページで印を付けて見せる。1 つ目の文（消えた線の直し）と、ほかの 9 つの点は 1 字も替えていない。

設定の名前は、どの言語も、その点の 1 つ目の文にある字と同じ（`toolbar.fingerToggle`）。文の形は、en-US・fr・it・es・pt では「オンのとき」を文の頭に、「線が残るように」を終わりに置いた（頭に 2 つ並べると読みにくいため）。de・ko・zh は、日本語と同じ並び。

| 言語 | 今の終わりの文 | 日本語に、語のとおりに戻すと |
| --- | --- | --- |
| ja | 書いた線を残すため、「指でも書く」がオンのときは、押してからカードが開くまでが、少しだけ遅くなりました。 | （元の文） |
| en-US | While “Use Finger” is on, the card for an event or a day now takes slightly longer to open after you tap, so that short strokes like these are kept. | 「Use Finger」がオンの間は、予定か日のカードは、押した後、開くまでに少しだけ長くかかるようになりました。このような短い線が残るようにするためです。 |
| de-DE | Damit diese Striche erhalten bleiben, dauert es bei aktivierter „Fingereingabe“ nach dem Antippen jetzt ein wenig länger, bis sich die Karte eines Termins oder Tages öffnet. | これらの線が残るように、「Fingereingabe」がオンの時は、押した後、予定か日のカードが開くまでに、今は少し長くかかります。 |
| fr-FR | Si « Écrire au doigt » est activé, une fiche met désormais un peu plus de temps à s’ouvrir quand vous touchez un évènement ou un jour, pour que ces traits soient conservés. | 「Écrire au doigt」がオンなら、予定か日に触れた時、カードが開くまでに、これからは少し長くかかります。これらの線が残るようにするためです。 |
| it | Se “Scrivi con il dito” è attivo, la scheda di un evento o di un giorno ora si apre un po’ più tardi dopo il tocco, affinché questi tratti vengano conservati. | 「Scrivi con il dito」がオンなら、予定か日のカードは、今は、触れた後、少し遅れて開きます。これらの線が残るようにするためです。 |
| es-ES | Cuando “Usar el dedo” está activado, la tarjeta de un evento o de un día tarda ahora un poco más en abrirse después del toque, para que los trazos se conserven. | 「Usar el dedo」がオンの時は、予定か日のカードは、触れた後、開くまでに、今は少し長くかかります。線が残るようにするためです。 |
| es-MX | Cuando “Usar el dedo” está activado, la tarjeta de un evento o de un día ahora tarda un poco más en abrirse después del toque, para que los trazos se conserven. | es-ES と同じ（「今は」の場所だけ違う）。 |
| pt-BR | Quando “Usar o dedo” está ativado, o cartão de um evento ou de um dia agora demora um pouco mais para abrir depois do toque, para que os traços sejam mantidos. | 「Usar o dedo」がオンの時は、予定か日のカードは、今は、触れた後、開くまでに少し長くかかります。線が残るようにするためです。 |
| pt-PT | Quando “Usar o dedo” está ativado, o cartão de um evento ou de um dia demora agora um pouco mais a abrir depois do toque, para que os traços se mantenham. | pt-BR と同じ。 |
| ko | 쓴 획이 남도록, ‘손가락으로 쓰기’가 켜져 있을 때는 탭한 뒤 카드가 열리기까지 걸리는 시간이 조금 길어졌어요. | 書いた画が残るように、「손가락으로 쓰기」がオンになっている時は、タップした後、カードが開くまでにかかる時間が、少し長くなりました。 |
| zh-Hans | 为了保留写下的笔画，“用手指书写”开启时，从轻点到卡片打开的时间比以前稍长一些。 | 書いた線を残すため、「用手指书写」がオンの時は、軽く押してからカードが開くまでの時間が、前より少し長いです。 |
| zh-Hant | 為了保留寫下的筆畫，「用手指書寫」開啟時，點一下之後，卡片會比以前稍晚一點打開。 | 書いた線を残すため、「用手指書寫」がオンの時は、1 回押した後、カードが、前より少し遅れて開きます。 |

- 訳も、上の戻しも、**同じ 1 つの役**が書いた。その後、別の役が 11 の訳の点 3 を読んで日本語にし、どれも意味が合い、「オンの時だけ」の限りが遅くなる文に付いている事を見た（替えた字は無い。it は少しかたいが、読み違えない）。日本語を先に読んでいたので、**元を見ない逆翻訳と、母語の人の読みは、まだ**。
- 字数（上限 4,000。終わりの改行を除く）: ja 818・en-US 2,351・de-DE 2,865・fr-FR 2,770・it 2,631・es-MX 2,566・es-ES 2,589・pt-BR 2,480・pt-PT 2,501・ko 1,063・zh-Hans 731・zh-Hant 735。審査メモ 3,994 バイト（`docs/store/README.md` の「審査メモ」）。
