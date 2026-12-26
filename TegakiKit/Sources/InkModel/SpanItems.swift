import Foundation

// 1.7 (docs/R1_7_CONTRACT.md §3.4, R17): the canvas and the items. The canvas draws strokes only; the items of a page (the photos,
// texts and PDFs, `unknownStrokes`) are the paper's. But the frozen canvas takes a page anew — the ledger read again and the whole
// `PKDrawing` built again, longer the more strokes there are — whenever the page it is given differs, and an item operation makes
// it differ: an id came, went or was tombstoned. These say when only the items differ, so that the sessions go on giving the
// canvas the page it has (`OnePageSession.canvasPage`, `SpanSession.compose`).
//
// The items of the page the canvas has are thus older than the real page's. Nothing is lost by it: the canvas changes strokes
// only, and what it hands back is added to the real page (its delta, or the union with its tombstones, `adding(canvas:)`), never
// put in its place.

extension InkPage {
    /// Whether the live strokes are the same: their ids and every stroke's contents. The items, the tombstones and `updatedAt`
    /// are not compared.
    public func hasSameInk(as other: InkPage) -> Bool {
        var live = 0
        for (id, stroke) in strokes where deleted[id] == nil {
            guard other.deleted[id] == nil, let its = other.strokes[id], its == stroke else { return false }
            live += 1
        }
        return live == other.liveStrokeCount
    }

    /// Whether this page knows every item and tombstone `canvas` has: an item here too, or its tombstone. A page emptied without
    /// tombstones (「全て消す」 on another device) does not, and a canvas that kept its page would bring those items back.
    public func knowsItems(of canvas: InkPage) -> Bool {
        canvas.deleted.keys.allSatisfy { deleted[$0] != nil } &&
            canvas.unknownStrokes.keys.allSatisfy { unknownStrokes[$0] != nil || deleted[$0] != nil }
    }

    /// This page and what the canvas made of an older state of it: `InkPage.merge` of the two (for pages as they are read: their
    /// ids and times are valid), without comparing the points of the strokes both have — a merge does, 2,000 strokes at every
    /// stroke written. `moreInk`: the union's ink is not the canvas's; a stroke came or went here meanwhile.
    public func adding(canvas: InkPage) -> (page: InkPage, moreInk: Bool) {
        var out = canvas
        var moreInk = false
        for (id, time) in deleted {
            if let its = canvas.deleted[id] {
                if time > its { out.deleted[id] = time }
            } else {
                out.deleted[id] = time
                if out.strokes.removeValue(forKey: id) != nil { moreInk = true }
                out.unknownStrokes[id] = nil
            }
        }
        for (id, stroke) in strokes where out.deleted[id] == nil {
            guard let its = out.strokes[id] else {
                out.strokes[id] = stroke
                moreInk = true
                continue
            }
            guard its != stroke else { continue }
            let chosen = InkPage.pickStroke(stroke, its)
            if chosen != its {
                out.strokes[id] = chosen
                moreInk = true
            }
        }
        for (id, item) in unknownStrokes where out.deleted[id] == nil && out.strokes[id] == nil {
            out.unknownStrokes[id] = out.unknownStrokes[id].map { $0 == item ? item : InkPage.pickJSON(item, $0) } ?? item
        }
        for (key, value) in unknown {
            out.unknown[key] = out.unknown[key].map { $0 == value ? value : InkPage.pickJSON(value, $0) } ?? value
        }
        out.v = max(v, canvas.v)
        out.updatedAt = max(updatedAt, canvas.updatedAt)
        return (out, moreInk)
    }
}

extension SpanVirtualPage {
    /// This window as the canvas may be given it, `canvas` being the window the canvas has now (`SpanInbox.latestWindow`): with
    /// the items and the tombstones the canvas has when only those differ, so that nothing is built again; else (nil, other pages,
    /// other ink) as it is.
    ///
    /// As it is, too, when the canvas has an item or a tombstone this window knows nothing of (a page emptied from outside): the
    /// safety net reads the canvas's window (`SpanComposer.extract`) and would bring it back. An item that is a tombstone here is
    /// no such case: the tombstone on its page wins over it.
    public func keepingItems(of canvas: SpanVirtualPage?) -> SpanVirtualPage {
        guard let canvas, canvas.pageId == pageId, canvas.pageIds == pageIds else { return self }
        let has = canvas.ledgerPage
        guard has.unknownStrokes != ledgerPage.unknownStrokes || has.deleted != ledgerPage.deleted else { return self }
        guard ledgerPage.knowsItems(of: has), ledgerPage.hasSameInk(as: has) else { return self }
        var page = ledgerPage
        page.unknownStrokes = has.unknownStrokes
        page.deleted = has.deleted
        return with(ledgerPage: page)
    }
}
