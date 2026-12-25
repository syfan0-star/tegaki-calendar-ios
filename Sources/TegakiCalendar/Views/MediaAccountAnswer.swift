// 1.7 (docs/R1_7_CONTRACT.md §3.7, the account rows; 0q-12): what the answer to the account question means for the photos and
// PDFs on this device (`MediaSync.accountAnswered(keep:)`). Only two answers reach the media: 「残す」 keeps every body (they are
// sent to the new account) and 「消して始める」 deletes them here (iCloud is not touched). 「あとで」 — and the dialog's cancel,
// which answers the same — changes nothing: the question comes back at the next launch, the ink engine does nothing for it
// either, and the pages still point at the bodies.

enum MediaAccountAnswer {
    /// true: keep (「残す」); false: clear (「消して始める」); nil: leave the media alone (「あとで」).
    static func keep(for choice: AccountChangeChoice) -> Bool? {
        switch choice {
        case .keepInk: return true
        case .eraseInk: return false
        case .later: return nil
        }
    }
}
