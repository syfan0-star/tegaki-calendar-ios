import Combine
import CoreGraphics
import Foundation
import InkModel
import Layout
import UIKit
import UniformTypeIdentifiers

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.1 rows 2–15 and 23, §3.2 R0–R5, §3.5, §3.14): the finger on the items of the paper —
// a long press lifts an item (or, let go in place, shows its menu), a selected item moves with the finger and its corners
// resize it, 「削除」 removes it, and ↶ or the toast's 「取り消す」 undoes the last of these once (one frame, shared with the
// events' frame: the newer wins). Every write goes to the owner page's real page through the screen
// (`ScreenPaths.applyLocalItemEdit`: the window's slot or the one page), as a copy with a new id and a tombstone on the old
// one (K-2, `PaperItemEdit`). No view here: the views (`ItemHandlesView`, the menu, `ItemPreview`, `LabelSheet`,
// `PDFPageChooser`, `PasteMenuButton`) read the published state and call the entry points below (`Views/PaperItemHooks.swift`).

/// A corner of the selected item (the handles' ids `item.handle.<tl|tr|bl|br>`, §7.1).
enum PaperItemCorner: String, CaseIterable, Sendable {
    case tl, tr, bl, br
}

/// What the label sheet edits (§3.1 row 4, 0q-21): the words, the colour's name and the size step.
struct PaperItemLabelDraft: Equatable, Sendable {
    var text: String
    var color: LabelColor
    var size: LabelSize

    init(text: String = "", color: LabelColor = .yellow, size: LabelSize = .medium) {
        self.text = String(text.prefix(PaperItem.maxTextLength))
        self.color = color
        self.size = size
    }

    /// The draft of an existing label (its colour and size as drawn).
    init(item: PaperItem) {
        self.init(text: item.text ?? "", color: item.labelColor, size: item.labelSize)
    }
}

/// What the views present for the controller (`presentation`): the big view, the label sheet, a PDF's page chooser.
enum PaperItemPresentation: Equatable, Identifiable {
    /// 「開く」 on a photo or a PDF (Quick Look, `ItemPreview`).
    case preview(pageId: String, item: PaperItem)
    /// The label sheet: a new label (`item` nil, pasted on `pageId` when the sheet's 「貼る」 is pressed) or the label `item`.
    case label(pageId: String, item: PaperItem?)
    /// 「表示するページ」 of a PDF (`PDFPageChooser`).
    case pages(pageId: String, item: PaperItem)

    var id: String {
        switch self {
        case .preview(let pageId, let item): return "preview|" + pageId + "|" + item.id
        case .label(let pageId, let item): return "label|" + pageId + "|" + (item?.id ?? "new")
        case .pages(let pageId, let item): return "pages|" + pageId + "|" + item.id
        }
    }
}

/// What the controller asks the screen to do.
enum PaperItemEffect: Equatable {
    /// A toast; `undo`: the frame its 「取り消す」 (the events' key `toast.event.undo`) undoes.
    case toast(String, isError: Bool, undo: UUID?)
    /// Read only stopped an operation (the screen's `blocked`, the same words as today's, §3.14).
    case blocked(GatedAction)
    /// The controller wrote the page (`MediaSync.pageEdited`, the board is already set).
    case pageEdited(InkPage)
    /// The controller kept an undo frame: the events' frame goes (one frame at a time, the newer wins, §3.1 row 15).
    case keptUndo
    /// 1.9: what a tap that went as far as a short stroke left on the paper goes, as one step of ↶.
    case removeStrokes([String])
}

/// Where a paste goes (§3.5 「貼る先のページ」): the heading's page when 「貼る」 was pressed, the paper seen on the screen (the
/// canvas's paper units: a joined window's band lu) and the zoom.
struct PaperItemPasteTarget: Equatable {
    var pageId: String
    var visible: CGRect
    var zoom: CGFloat
}

/// The importers the paste uses (the media store's, `PhotoImport` and `PDFImport`; the tests pass their own). What they read is
/// the app's (and goes to iCloud) only once the controller keeps it: the page may have changed while it was read.
@MainActor
protocol PaperItemImporting: AnyObject {
    func picture(at url: URL, origin: PhotoImport.Origin, copy: Bool) async throws -> MediaImported
    func pdf(at url: URL) async throws -> PDFImport.Imported
    func pdfPage(documentSha: String, page: Int) async throws -> MediaImported
    /// Its item goes on the page now.
    func keep(_ bodies: [MediaImported])
    /// It has no item: nothing of it stays.
    func letGo(_ bodies: [MediaImported])
}

/// The app's importers, into `MediaStore.shared`.
@MainActor
final class PaperItemMediaImporter: PaperItemImporting {
    let store: MediaStore
    /// The small picture of what was read and is not kept yet, by its sha (`MediaStore.adopt(_:shown:)`).
    private var small: [String: CGImage] = [:]

    /// `store` nil: `MediaStore.shared`.
    init(store: MediaStore? = nil) {
        self.store = store ?? .shared
    }

    func picture(at url: URL, origin: PhotoImport.Origin, copy: Bool) async throws -> MediaImported {
        let read = try await PhotoImport.readPicture(at: url, store: store, copy: copy, origin: origin)
        await readSmall(read.sha)
        return read
    }

    func pdf(at url: URL) async throws -> PDFImport.Imported {
        let read = try await PDFImport.readPDF(at: url, store: store)
        await readSmall(read.picture.sha)
        return read
    }

    func pdfPage(documentSha: String, page: Int) async throws -> MediaImported {
        let read = try await PDFImport.readPage(documentSha: documentSha, page: page, store: store)
        await readSmall(read.sha)
        return read
    }

    func keep(_ bodies: [MediaImported]) {
        for body in bodies { store.adopt(body, shown: small.removeValue(forKey: body.sha)) }
    }

    func letGo(_ bodies: [MediaImported]) {
        for body in bodies {
            small[body.sha] = nil
            store.letGo(body)
        }
    }

    /// The thumbnail the import has just written, decoded off the main actor.
    private func readSmall(_ sha: String) async {
        small[sha] = await MediaStore.decodeOffMain(url: store.folders.thumbURL(sha: sha), longSide: PaperImageBudget.thumbnailPixels)
    }
}

@MainActor
final class PaperItemDragController: ObservableObject {
    // MARK: Numbers

    /// The selection goes after this long untouched (s; §3.1 row 12, as the events').
    static let selectionTimeout: TimeInterval = EventDragController.selectionTimeout
    /// The undo frame lives this long (s; as the events').
    static let undoLifetime: TimeInterval = EventDragController.undoLifetime
    /// The smallest item on the screen (pt; §3.1 row 13).
    static let minScreenSide: CGFloat = 44
    /// A paste's long side: this part of the short side of the paper seen (§3.1 row 2).
    static let pasteShare: CGFloat = 0.4
    /// The step between the pictures of one paste (pt on the screen, right and down).
    static let pasteStep: CGFloat = 20
    /// While a paste is on its way 「貼る」 starts no second one, but no longer than this (s): a photo the picker cannot get from
    /// iCloud must not take the button away for good.
    static let importHold: TimeInterval = 20
    /// A sheet asked for that has not come up after this long (s) never will: something else (the menu of 「貼る」, an alert) was
    /// still coming up or closing, and UIKit refused the sheet or took it away with the other one (`watchPresentation`).
    static let presentationWait: TimeInterval = 1
    /// A sheet that left the screen after less than this (s) went with the menu under it and comes again.
    static let sheetSettles: TimeInterval = 2
    /// The time for a person's own closing of a sheet to be told (s; `presentationGone`).
    static let sheetGone: TimeInterval = 0.3
    /// A sheet that was closed is off the screen after this long (s) at the latest (`sheetOnScreen`).
    static let sheetLeaves: TimeInterval = 1.5
    /// A finger's tap on an item while 「指でも書く」 writes (`tapAfterInk`): how long the day page's tap waits for its ink (s), and
    /// each further wait for ink still on its way (at most `inkTapWaits` in all).
    static let inkTapWait: TimeInterval = 0.35
    static let inkTapWaits = 3
    /// A stroke written this long before the tap was reported (s, from its end) is the writing around it (the month's tap is
    /// reported about 0.35 s after the finger lifted).
    static let inkTapWindow: TimeInterval = 1.5
    /// The tap's own dot began at most this long before the finger lifted (s; UIKit's tap is shorter), and `inkTapHeld` more
    /// where the tap waited for the double tap. An older dot near the tap is the person's (a full stop, a dakuten, small
    /// writing) and stays.
    static let inkTapTouch: TimeInterval = 0.8
    static let inkTapHeld: TimeInterval = 0.4
    /// A dot: the finger's way (the nib not counted: the marker's alone is 18 lu) is at most this on the screen (pt), and its
    /// middle at most `inkDotReach` from the tap (the canvas's own reach of a tap's dot).
    static let inkDotSide: CGFloat = 12
    static let inkDotReach: CGFloat = 24
    /// Ink longer than a dot this near the tap (pt on the screen) is writing: nothing opens and nothing goes.
    static let inkWritingReach: CGFloat = 44

    // MARK: The screen's wiring

    /// The controller the screen shows (`attach()`): `handOff` reaches it from `EventDragController`.
    private(set) static weak var live: PaperItemDragController?

    /// The layout the canvas draws (the window's `SpanLayout` on the joined path, else the one page's), as the screen feeds
    /// the events' controller.
    var layout: (any PageLayout)? {
        didSet { if !sameLayout(oldValue, layout) { layoutChanged() } }
    }
    var readOnly = false {
        didSet { if readOnly && !oldValue { cancelForScreen() } }
    }
    /// The items of a page as the paper draws them (the board).
    var board: PaperItemsBoard
    /// The real page `pageId` as the path holds it (`ScreenPaths.itemPage`).
    var page: (String) -> InkPage? = { _ in nil }
    /// Writes an edit to the page `pageId` (`ScreenPaths.applyLocalItemEdit`); the page after it, nil when nothing was written.
    var applyEdit: (String, (InkPage) -> InkPage) -> InkPage? = { _, _ in nil }
    /// Where a paste goes now (`PaperItemPasteTarget`); nil when there is no page to paste on.
    var pasteTarget: () -> PaperItemPasteTarget? = { nil }
    /// 1.9: the tap told now is the finger's second one in the same place (`PencilRecency.tappedAgain`): on the day's page the two are told as
    /// one, and each drew a dot.
    var tappedAgain: () -> Bool = { false }
    /// 1.9: the marks the tap told now at a point (lu) of the canvas may have left (`PencilRecency.marks`): that ink alone is the tap's. nil: they
    /// are not known here (a test's canvas), and the tap's dot is looked for by its size, its place and its time.
    var tapsMarks: (CGPoint, CGFloat) -> [TouchMark]? = { _, _ in nil }
    /// 1.9: the tap told now is a dot of the writing before it (`PencilRecency.Snapshot.followsALine`), as over an event or a day.
    var tapFollowsALine: () -> Bool = { false }
    /// 1.9: runs its work when no stroke follows the tap told now (`PencilRecency.whenNoStrokeFollows`).
    var whenNoStrokeFollows: (@escaping () -> Void) -> Void = { $0() }
    var onEffect: (PaperItemEffect) -> Void = { _ in }
    /// 1.9: a tap's own dots (the ids) have gone from the page.
    var onDotsGone: ([String]) -> Void = { _ in }
    /// 1.9: the person did something else on the screen, or another page or no page shows (`leaveForScreen`, `pageWillOpen`, the background): a
    /// new event's sheet that waits for the next stroke does not come either.
    var onLeave: () -> Void = {}
    /// The 1.8 door of the menu (`PaperItemMenu.actions(kind:extras:)`); 1.7 gives none.
    var menuExtras: (PaperItem) -> [PaperItemMenuAction] = { _ in [] }
    /// 1.8's door for a chosen extra; 1.7 has none.
    var onExtra: ((PaperItemMenuAction, String, PaperItem) -> Void)?

    // MARK: What the views read

    /// The selected item: its owner page, the item and its rect on the canvas's paper (moving with the finger while it is
    /// lifted or resized).
    struct Selection: Equatable {
        var pageId: String
        var item: PaperItem
        var rect: CGRect
    }

    /// The menu of a long press let go in place (§3.1 row 14).
    struct Menu: Equatable {
        var pageId: String
        var item: PaperItem
        var rect: CGRect
        var actions: [PaperItemMenuAction]
    }

    /// What the screen mirrors into its state (`PaperItemWatch`): the canvas's selection box, whether ↶ may undo an item,
    /// whether a press, move or resize runs, and whether an item's sheet or big view is up (the canvas's press is off then).
    struct Mirror: Equatable {
        var selectionRect: CGRect?
        var undoable = false
        var active = false
        var presenting = false
        /// 「貼る」 shows the wheel: a paste is on its way and its sign is up (`importSign`), no second one starts now.
        var pasteBusy = false
        /// The sign's place is not on the screen: it stands at the bottom, where the notices appear.
        var importNotice = false
    }

    /// The sign with the turning wheel of a paste that takes longer than a moment (`PDFImport.slowAfter`, §3.19): the page the
    /// paste goes to and the middle of its place there (the page's paper units); without a place the sign stands at the bottom.
    struct ImportSign: Equatable {
        var pageId: String
        var place: CGPoint?
    }

    @Published private(set) var selection: Selection?
    @Published private(set) var menu: Menu?
    /// True while the selected item follows the finger (lifted, dragged or resized): the views draw it raised.
    @Published private(set) var lifted = false
    /// How the paper lies on the screen (the canvas's `.overlay`), for the handles and the menu.
    @Published private(set) var geometry: EventOverlayGeometry?
    /// The size of the views over the canvas (`PaperItemOverlayHook`): with `geometry` it says whether an item is on the screen.
    var overlaySize: CGSize?
    /// The selected item (or the menu's) that was seen on the screen: once the paper has carried it away, both go.
    private var seenItem: String?
    /// The sheet or the big view to present (the views set it back to nil when it closes: `dismissPresentation()`).
    /// While it is set the canvas's press is off, so it never stays set without a sheet on the screen (`watchPresentation`).
    @Published var presentation: PaperItemPresentation? {
        didSet {
            if oldValue?.id != presentation?.id {
                sheetRetried = false
                watchPresentation(after: Self.presentationWait)
            }
            refreshMirror()
        }
    }
    /// Which view presents the sheets (its identity, `PaperItemSheetsHook`). Once UIKit has refused a sheet, SwiftUI's presenter
    /// of that view brings none any more, not even after `presentation` went back to nil: a new view takes over.
    @Published private(set) var sheetHost = 0
    /// The sheet on the screen, from its first to its last frame (its id): the ring and the handles are not drawn meanwhile —
    /// with the keyboard up the canvas behind is shorter and shows the paper elsewhere than the overlay knows.
    @Published private(set) var sheetOnScreen: String?
    /// A paste is on its way: the photo picker hands its photos over (`pickBegan`), or an import runs.
    @Published private(set) var importing = false
    /// What the views show of it once it takes longer than a moment (nil: nothing); it goes with the item or the notice.
    @Published private(set) var importSign: ImportSign?
    @Published private(set) var mirror = Mirror()
    /// VoiceOver's 「削除」 of an item waits for its confirmation (§3.13, 1.5's E-1): the views ask, then call
    /// `confirmSpokenDelete()` or `cancelSpokenDelete()`.
    @Published private(set) var spokenDelete: ItemHit.Placed?
    /// Raised when a corner's drag is put back from here (a second finger moved the paper, a pen-down, a sheet, the page):
    /// the views hand it to `ItemHandlesView.cancelTrigger`, so the finger on the corner drives nothing more (§3.2 R0).
    @Published private(set) var handleCancel = 0

    // MARK: State

    private enum Active {
        /// A long press on an item, not lifted yet past the slop (read only: never lifted).
        case press(Press)
        /// The item follows the finger (lifted by a long press, or the selected item's body dragged).
        case move(Move)
        /// A corner of the selected item follows the finger.
        case resize(Resize)
    }

    private struct Press {
        var pageId: String
        var item: PaperItem
        var rect: CGRect
        var anchor: CGPoint
        var zoom: CGFloat
        var blocked: Bool
    }

    private struct Move {
        var pageId: String
        var item: PaperItem
        var start: CGRect
        var anchor: CGPoint
        var rect: CGRect
        var zoom: CGFloat
    }

    private struct Resize {
        var pageId: String
        var item: PaperItem
        var start: CGRect
        var corner: PaperItemCorner
        var rect: CGRect
        var zoom: CGFloat
    }

    /// A tap that waits for its ink (`tapAfterInk`): the item it hit, the point in its page's paper units, the zoom, and the
    /// oldest ink that counts as writing around it (ms).
    private struct InkTap {
        var pageId: String
        var itemId: String
        var point: CGPoint
        var zoom: CGFloat
        var since: Int64
        /// The oldest its own dot may be (ms), and how many taps on the item wait together (each drew one dot).
        var dotSince: Int64
        var touches = 1
        /// False once the person went on to something else: the item opens no more, only the dot goes.
        var opens = true
        /// 1.9: what those touches may have left on the page (`tapsMarks`); then nothing else goes.
        var marks: [TouchMark]?
        /// 1.9: one of them went as far as a short stroke does: what it left goes with a step of ↶.
        var leavesStep: Bool { marks?.contains { $0.moved >= WrittenPair.movement } ?? false }
    }

    /// 1.9: taps whose ink PencilKit has not told of though nobody waits for it any more: it goes when it comes, however late (`noteOwnInk`).
    private var lateTaps: [InkTap] = []

    /// The one undo frame (§3.1 row 15): the page and how to bring it back.
    private struct UndoFrame {
        enum Kind {
            /// Items were pasted: they go.
            case added([String])
            /// An item was moved, resized, edited or given another page: the copy `newId` goes back to `old` (a new id).
            case replaced(newId: String, old: JSONValue)
            /// An item was deleted: it comes back (a new id).
            case deleted(JSONValue)
        }

        let id = UUID()
        let pageId: String
        let kind: Kind
        let inkCount: Int
        let createdAt: Date
    }

    private var active: Active?
    private var undoFrame: UndoFrame?
    private var undoTimer: EventDragTimer?
    private var selectionTimer: EventDragTimer?
    /// The read-only notice that follows the label sheet's close (`labelChangeBlocked`).
    private var blockedNoticeTimer: EventDragTimer?
    /// Runs until the sheet asked for came up (`watchPresentation`), then until it has settled.
    private var presentationTimer: EventDragTimer?
    /// The sheet asked for is not asked for again: it was already, or it has stood on the screen for `sheetSettles`.
    private var sheetRetried = false
    private var sheetLeavesTimer: EventDragTimer?
    private var inkCount = 0
    /// `inkCount` when a stroke last began (`penDown`): the same number means its ink is not here yet. nil: known to be here.
    private var inkAtPenDown: Int?
    /// The tap that waits for its ink (`tapAfterInk`) and its timer.
    private var inkTap: InkTap?
    private var inkTapTimer: EventDragTimer?
    /// Where a new label goes: the paper seen when its sheet opened (`newLabel`), and the page's x then.
    private var labelTarget: (target: PaperItemPasteTarget, x: CGFloat)?
    /// The pastes on their way: picks whose photos the picker still hands over, and imports (they run one after another).
    private var picks = 0
    private var imports = 0
    private var lastImport: Task<Void, Never>?
    /// The page and the paper the import that runs goes to (nil while the picker hands over), and how many it has added.
    private var importTarget: PaperItemPasteTarget?
    private var importStep = 0
    private var importSignTimer: EventDragTimer?
    private var importHoldTimer: EventDragTimer?
    /// 「貼る」 waits for the paste on its way (`importHold`).
    private var importHeld = false
    /// The overlay over the canvas does not see the sign's place (`importSignSeen`).
    private var importSignAway = false

    private let clock: any EventDragClock
    private let haptics: any EventHapticsPlaying
    private let importer: any PaperItemImporting
    private let announcer: any EventAnnouncing
    private let makeId: () -> String
    private let deviceId: @MainActor () -> String?

    /// - Parameters: `clock` nil = the main queue's; `haptics` nil = `EventHaptics()` (silent in screenshot mode);
    ///   `importer` nil = the media store's; `announcer` nil = VoiceOver's; `makeId` a new lower-case UUID (K-10); `deviceId` nil = this device's
    ///   `identifierForVendor` (the items' `dev`).
    init(board: PaperItemsBoard? = nil, clock: (any EventDragClock)? = nil, haptics: (any EventHapticsPlaying)? = nil,
         importer: (any PaperItemImporting)? = nil, announcer: (any EventAnnouncing)? = nil,
         makeId: @escaping () -> String = { UUID().uuidString.lowercased() }, deviceId: (@MainActor () -> String?)? = nil) {
        self.board = board ?? .shared
        self.clock = clock ?? EventDragMainClock()
        self.haptics = haptics ?? EventHaptics()
        self.importer = importer ?? PaperItemMediaImporter()
        self.announcer = announcer ?? EventVoiceAnnouncer()
        self.makeId = makeId
        self.deviceId = deviceId ?? { UIDevice.current.identifierForVendor?.uuidString }
    }

    /// The screen shows this controller (`EventDragController`'s `.item` reaches it through `handOff`).
    func attach() {
        Self.live = self
    }

    // MARK: - The canvas's questions

    /// Every item the canvas's paper shows (the board's, per page; none on a year page), bottom first.
    func placements() -> [ItemHit.Placed] {
        guard let layout else { return [] }
        let board = self.board
        return ItemHit.placements(layout: layout, items: { board.items(pageId: $0) })
    }

    /// The topmost item at `point` (the canvas's paper units).
    func item(at point: CGPoint) -> ItemHit.Placed? {
        ItemHit.top(at: point, in: placements())
    }

    /// The canvas's `eventAt` for the items (after the events): the item under the finger as an `EventHit` of kind `.item`.
    func eventHit(at point: CGPoint) -> EventHit? {
        item(at: point).map(ItemHit.eventHit)
    }

    /// Where the lifted item lay when the finger took it (the canvas's paper units): its cover, as the events'
    /// (`EventDragOverlay.coversOriginal`); nil while nothing is lifted.
    var liftedFrom: CGRect? {
        guard lifted else { return nil }
        switch active {
        case .move(let move)?: return move.start
        case .resize(let resize)?: return resize.start
        case .press, nil: return nil
        }
    }

    /// True while the canvas's gestures are this controller's (§3.2 R5): a press, a move or a resize runs.
    var isActive: Bool { active != nil }

    /// Which controller takes `gesture` (the screen's router, §3.2 R5): every case while an item's press, move or resize runs,
    /// a press that begins on an item, and the drags and handles of the canvas's selection while an item is selected (the
    /// canvas's selection box is the item's then). The overlay goes to both (`handle` keeps the geometry); the rest is the
    /// events'.
    func takes(_ gesture: EventGesture) -> Bool {
        switch gesture {
        case .pressBegan(let hit, _, _, _):
            return hit?.kind == .item
        case .moved, .ended, .cancelled:
            return active != nil
        case .selectedDrag, .handle:
            return active != nil || selection != nil
        case .overlay, .pressStrokes, .paperApplied, .palmRefused:
            return false
        }
    }

    /// `EventDragController`'s `.item` (a press the events' controller got): the live controller takes it.
    static func handOff(_ hit: EventHit, paper: CGPoint, screen: CGPoint, zoom: CGFloat) {
        live?.handle(.pressBegan(hit, paper: paper, screen: screen, zoom: zoom))
    }

    // MARK: - The canvas's gestures

    /// One gesture of the canvas the router gave this controller (`takes`), or an overlay.
    func handle(_ gesture: EventGesture) {
        switch gesture {
        case .pressBegan(let hit, let paper, _, let zoom):
            if let hit, hit.kind == .item {
                beginPress(hit, paper: paper, zoom: zoom)
            } else {
                // A press on something else: the selection and the menu go (one selection at a time, §3.2 R3).
                cancelForScreen()
            }
        case .moved(let paper, _):
            moved(to: paper)
        case .ended(let paper, _, let moved):
            ended(at: paper, moved: moved)
        case .selectedDrag(let phase, let paper, _), .handle(_, let phase, let paper, _):
            // R5: the canvas's handles of a selected item (`.top`, `.bottom`) move the item as its body does.
            selectedDrag(phase, paper: paper)
        case .cancelled:
            putBack()
        case .overlay(let geometry):
            // R0: the paper moved or zoomed under a corner's drag (a second finger on the paper): put back, nothing written.
            if case .resize? = active, let old = self.geometry, old.zoom != geometry.zoom || old.paperOrigin != geometry.paperOrigin {
                putBack()
            }
            self.geometry = geometry
            letGoOfTheUnseen()
        case .pressStrokes, .paperApplied, .palmRefused:
            break
        }
        refreshMirror()
    }

    private func beginPress(_ hit: EventHit, paper: CGPoint, zoom: CGFloat) {
        active = nil
        lifted = false
        hideMenu()
        haptics.prepare()
        guard let id = ItemHit.itemId(of: hit.eventId), let found = placements().last(where: { $0.item.id == id }) else {
            deselect()
            return
        }
        if readOnly {
            // §3.14: nothing is lifted; a move asks for `.moveSelection`, a release in place shows the menu (open is allowed).
            haptics.play(.press)
            active = .press(Press(pageId: found.pageId, item: found.item, rect: found.rect, anchor: paper, zoom: zoom, blocked: true))
            select(found, timed: false)
            return
        }
        select(found, timed: false)
        active = .move(Move(pageId: found.pageId, item: found.item, start: found.rect, anchor: paper, rect: found.rect, zoom: zoom))
        lifted = true
        haptics.play(.lift)
    }

    private func moved(to paper: CGPoint) {
        switch active {
        case .press(var press)?:
            if press.blocked {
                // Read only: the first move past the slop asks for the purchase, then nothing more.
                onEffect(.blocked(.moveSelection))
                press.blocked = false
                active = .press(press)
            }
        case .move(var move)?:
            move.rect = movedRect(move, to: paper)
            active = .move(move)
            selection?.rect = move.rect
        case .resize, nil:
            break
        }
    }

    private func ended(at paper: CGPoint, moved: Bool) {
        switch active {
        case .press(let press)?:
            active = nil
            showMenu(pageId: press.pageId, item: press.item, rect: press.rect)
        case .move(var move)?:
            active = nil
            lifted = false
            move.rect = movedRect(move, to: paper)
            if moved, move.rect != move.start {
                commitMove(move)
            } else {
                // A long press let go in place: the menu (§3.1 row 14), the item stays selected.
                selection?.rect = move.start
                showMenu(pageId: move.pageId, item: move.item, rect: move.start)
            }
        case .resize, nil:
            active = nil
            lifted = false
        }
        restartSelectionTimer()
    }

    private func selectedDrag(_ phase: EventGesture.Phase, paper: CGPoint) {
        switch phase {
        case .began:
            guard let selection else { return }
            hideMenu()
            guard !readOnly else {
                onEffect(.blocked(.moveSelection))
                return
            }
            stopSelectionTimer()
            active = .move(Move(pageId: selection.pageId, item: selection.item, start: selection.rect, anchor: paper,
                                rect: selection.rect, zoom: geometry?.zoom ?? 1))
            lifted = true
        case .changed:
            moved(to: paper)
        case .ended:
            if case .move = active {
                ended(at: paper, moved: true)
            }
        case .cancelled:
            putBack()
        }
    }

    /// The finger's item put back where it was, nothing written (a second finger, a Pencil, a palm, a scroll, a sheet, §3.2 R0).
    private func putBack() {
        switch active {
        case .move(let move)?:
            selection?.rect = move.start
        case .resize(let resize)?:
            selection?.rect = resize.start
            handleCancel &+= 1
        case .press, nil:
            break
        }
        active = nil
        lifted = false
        restartSelectionTimer()
    }

    // MARK: - The corners (`ItemHandlesView`, §3.1 row 13)

    /// A corner of the selected item dragged by a finger or the pointer (`paper`: the canvas's paper units). Photos and PDFs
    /// keep their ratio; a label changes its width only (its height follows its words). At least 44 pt on the screen, at
    /// most the page's width, inside the owner page.
    func resize(_ corner: PaperItemCorner, phase: EventGesture.Phase, paper: CGPoint) {
        switch phase {
        case .began:
            guard let selection, active == nil else { return }
            hideMenu()
            guard !readOnly else {
                onEffect(.blocked(.moveSelection))
                return
            }
            stopSelectionTimer()
            active = .resize(Resize(pageId: selection.pageId, item: selection.item, start: selection.rect, corner: corner,
                                    rect: selection.rect, zoom: geometry?.zoom ?? 1))
            lifted = true
        case .changed:
            guard case .resize(var resize)? = active else { return }
            resize.rect = resizedRect(resize, to: paper)
            active = .resize(resize)
            selection?.rect = resize.rect
        case .ended:
            guard case .resize(var resize)? = active else { return }
            resize.rect = resizedRect(resize, to: paper)
            active = nil
            lifted = false
            if resize.rect != resize.start {
                commitResize(resize)
            } else {
                selection?.rect = resize.start
            }
            restartSelectionTimer()
        case .cancelled:
            putBack()
        }
        refreshMirror()
    }

    /// `resize(_:phase:paper:)` with a point of the screen (the overlay's coordinates, `geometry`).
    func resize(_ corner: PaperItemCorner, phase: EventGesture.Phase, screen: CGPoint) {
        let paper = geometry?.paperPoint(screen: screen) ?? screen
        resize(corner, phase: phase, paper: paper)
    }

    /// A Pencil touched a handle (§3.2 R5: the selection goes; that touch writes nothing).
    func pencilTouchedHandle() {
        putBack()
        deselect()
        refreshMirror()
    }

    // MARK: - Taps (§3.2 R2, R3)

    /// A finger's single tap on `point` with no event under it (the screen asks the events first). With an item selected or
    /// its menu shown, the tap only clears it — unless it is on that item, which opens; otherwise the item under it opens.
    /// True when the tap was this controller's (the screen does nothing else).
    func tap(at point: CGPoint) -> Bool {
        let shown = selection?.item.id ?? menu?.item.id
        let found = item(at: point)
        if let shown {
            deselect()
            hideMenu()
            guard let found, found.item.id == shown else { refreshMirror(); return true }
            open(found)
            refreshMirror()
            return true
        }
        guard let found else { return false }
        open(found)
        refreshMirror()
        return true
    }

    /// A finger's tap on an item while the finger writes too (「指でも書く」, §3.2 R3, 0q-5): PencilKit made ink of that very touch.
    /// After `wait` the ink near the tap is read from the page: the tap's own dot — one, the newest, begun just before the tap —
    /// goes with the item's edit (`applyEdit`: no step of ↶) and the item opens. Every other dot is the person's and stays;
    /// anything longer is writing (a short quick stroke, or a dot of a letter just written), so all of it stays and nothing
    /// opens. Ink still on its way is waited for again, and a second tap on the item meanwhile counts with the first. With an
    /// item selected or its menu shown the finger wrote nothing: `tap(at:)`.
    func tapAfterInk(at point: CGPoint, zoom: CGFloat, wait: TimeInterval) {
        guard selection == nil, menu == nil, let marks = tapsMarks(point, zoom) else { return tapAfterInk(at: point, zoom: zoom, wait: wait, marks: nil) }
        // 1.9: what opens covers the paper and cannot go again under the next stroke as a card does: a finger that went as far as a short
        // stroke wrote (as on a day's number, `Snapshot.wroteByTheNumber`), so did a dot right after a stroke, and a tap waits for the
        // stroke that may follow it.
        guard !tapFollowsALine(), !marks.contains(where: { $0.moved >= WrittenPair.movement }) else { return dropInkTap() }
        whenNoStrokeFollows { [weak self] in self?.tapAfterInk(at: point, zoom: zoom, wait: wait, marks: marks) }
    }

    private func tapAfterInk(at point: CGPoint, zoom: CGFloat, wait: TimeInterval, marks: [TouchMark]?) {
        guard selection == nil, menu == nil, let found = item(at: point), let frame = pageFrame(found.pageId) else {
            dropInkTap()
            _ = tap(at: point)
            return
        }
        let touch = Self.inkTapTouch + (wait > 0 ? 0 : Self.inkTapHeld)
        var tap = InkTap(pageId: found.pageId, itemId: found.item.id, point: CGPoint(x: point.x - frame.x, y: point.y),
                         zoom: max(zoom, 0.0001), since: nowMs - Int64(Self.inkTapWindow * 1_000), dotSince: nowMs - Int64(touch * 1_000))
        if wait == 0, tappedAgain() { tap.touches = 2 }
        tap.marks = marks?.map { $0.onPage(at: frame.x) }
        if let first = inkTap, first.pageId == tap.pageId, first.itemId == tap.itemId {
            tap.touches = first.touches + 1
            tap.dotSince = min(tap.dotSince, first.dotSince)
            tap.marks = tap.marks.map { marks in (first.marks ?? []).filter { !marks.contains($0) } + marks }
            stopInkTap()
        } else {
            dropInkTap()
        }
        if wait > 0 {
            waitForInk(tap, after: wait, waits: Self.inkTapWaits - 1)
        } else {
            settle(tap, waits: Self.inkTapWaits)
        }
    }

    /// 1.8 (docs/R1_8_CONTRACT.md §3.2): a tap of a writing finger at `point` opened a card before PencilKit handed over the ink of that
    /// touch (always on the day page, which waits for no double tap; elsewhere on a busy device). The canvas took away the dots it knew;
    /// this one goes when it comes, with no step of ↶. Every other dot and every line stays. (1.9: with `marks` the canvas takes none, so it goes
    /// now if it is here.)
    func takeLateDot(at point: CGPoint, zoom: CGFloat, marks: [TouchMark]? = nil) {
        if marks != nil { return takeTapsDot(at: point, zoom: zoom, since: Self.inkTapTouch + Self.inkTapHeld, touches: 1, marks: marks) }
        guard inkAtPenDown == inkCount, let tap = tapOnPaper(at: point, zoom: zoom, since: Self.inkTapTouch + Self.inkTapHeld) else { return }
        dropInkTap()
        waitForInk(tap, after: Self.inkTapWait, waits: Self.inkTapWaits - 1)
    }

    /// 1.9 (§3.2): a tap of a writing finger at `point` opened a card and no stroke followed it (`LateStroke`): the dots it drew go now, or when
    /// they come, with no step of ↶. The finger came down `seconds` ago; two taps in one place drew two (`touches`). `marks`: theirs, and nothing
    /// else goes; when one of them went as far as a short stroke does, ↶ brings it back.
    func takeTapsDot(at point: CGPoint, zoom: CGFloat, since seconds: TimeInterval, touches: Int, marks: [TouchMark]? = nil) {
        guard var tap = tapOnPaper(at: point, zoom: zoom, since: seconds, marks: marks), !MUT("F1") else { return }
        tap.touches = touches
        dropInkTap()
        settle(tap, waits: Self.inkTapWaits)
    }

    /// 1.9: `pages` as they will be then: the card that the tap opens reads them before its dots go, and a dot is no handwriting of the day.
    func withoutTapsDot(_ pages: [InkPage], at point: CGPoint, zoom: CGFloat, since seconds: TimeInterval, touches: Int, marks: [TouchMark]? = nil) -> [InkPage] {
        guard var tap = tapOnPaper(at: point, zoom: zoom, since: seconds, marks: marks) else { return pages }
        tap.touches = touches
        return pages.map { page in
            let dots = page.pageId == tap.pageId ? ink(of: tap, in: page).dots : []
            guard !dots.isEmpty else { return page }
            var page = page
            page.remove(ids: dots, at: Int(nowMs))
            return page
        }
    }

    /// A tap that opens no item: only its ink goes, begun at most `seconds` ago.
    private func tapOnPaper(at point: CGPoint, zoom: CGFloat, since seconds: TimeInterval, marks: [TouchMark]? = nil) -> InkTap? {
        guard let layout else { return nil }
        let span = layout as? SpanLayout
        guard let place = span == nil ? (pageId: layout.pageId, local: point) : span?.eventTarget(at: point) else { return nil }
        let since = nowMs - Int64(seconds * 1_000)
        return InkTap(pageId: place.pageId, itemId: "", point: place.local, zoom: max(zoom, 0.0001), since: since, dotSince: since, opens: false,
                      marks: marks?.map { $0.onPage(at: point.x - place.local.x) })
    }

    private func waitForInk(_ tap: InkTap, after seconds: TimeInterval, waits: Int) {
        inkTap = tap
        inkTapTimer = clock.schedule(after: seconds) { [weak self] in
            guard let self, let tap = self.inkTap else { return }
            self.stopInkTap()
            self.settle(tap, waits: waits)
        }
    }

    private func stopInkTap() {
        inkTapTimer?.cancel()
        inkTapTimer = nil
        inkTap = nil
    }

    /// The tap that waits for its ink ends here (another item was tapped, another page opens, the app leaves): nothing opens,
    /// and its dot goes if it is on the page.
    func dropInkTap() {
        guard var tap = inkTap else { return }
        stopInkTap()
        tap.opens = false
        settle(tap, waits: 0)
    }

    /// Decides the tap from the page's ink (`tapAfterInk`); `waits`: how often it may still wait.
    private func settle(_ tap: InkTap, waits: Int) {
        let found = placements().last(where: { $0.pageId == tap.pageId && $0.item.id == tap.itemId })
        var onItsWay = inkAtPenDown == inkCount
        var writing = false
        var near: [String] = []
        var gone: [String] = []
        let now = nowMs
        _ = write(tap.pageId) { page in
            // Read here: a joined window hands over the canvas's ink just before the edit (`SpanSession.applyLocalItemEdit`).
            onItsWay = self.inkAtPenDown == self.inkCount
            let ink = self.ink(of: tap, in: page)
            writing = ink.writing
            near = ink.dots
            // A stroke begun after the dot came (its ink is not here) is a second tap or writing: not decided yet.
            guard !writing, !near.isEmpty, !onItsWay || !tap.opens else { return page }
            gone = near
            if tap.leavesStep { return page }
            var out = page
            out.remove(ids: gone, at: Int(now))
            out.updatedAt = max(page.updatedAt + 1, Int(now))
            return out
        }
        if writing { return }
        if onItsWay, gone.isEmpty {
            if waits > 0 {
                waitForInk(tap, after: Self.inkTapWait, waits: waits - 1)
                return
            }
            // A dot, then a stroke that is still being written: the person goes on writing.
            if !near.isEmpty { return }
        }
        defer { if !gone.isEmpty { onDotsGone(gone) } }
        if tap.leavesStep, !gone.isEmpty { return onEffect(.removeStrokes(gone)) }
        // 1.9: the second of two taps is known too: its dot may still come.
        if onItsWay, !tap.opens, waits > 0, let marks = tap.marks, gone.count < marks.count {
            waitForInk(tap, after: Self.inkTapWait, waits: waits - 1)
        } else {
            keepLate(tap, found: near.count)
        }
        // The dots were the only ink after the item's own write: its ↶ stays (§3.1 row 15).
        if let frame = undoFrame, frame.inkCount + gone.count == inkCount { inkCount = frame.inkCount }
        // Dropped for another item's tap: that touch's ink may still be on its way.
        inkAtPenDown = onItsWay && !tap.opens ? inkCount : nil
        if let found, tap.opens, presentation == nil, active == nil { open(found) }
        refreshMirror()
    }

    /// 1.9: not all that the touches of `tap` drew has come: the rest goes when it does. Nothing waits once PencilKit told of a later stroke, for
    /// it tells of them in order, nor when the page has gone.
    private func keepLate(_ tap: InkTap, found: Int) {
        guard let marks = tap.marks, found < marks.count, pageFrame(tap.pageId) != nil, let page = page(tap.pageId) else { return }
        let dev = deviceId(), last = marks.map { max($0.told, $0.lifted ?? $0.told) + TouchMark.late }.max() ?? 0
        guard !page.strokes.values.contains(where: { $0.dev == dev && $0.t > last }) else { return }
        var tap = tap
        tap.opens = false
        lateTaps.append(tap)
    }

    /// This device's ink on the tap's page: the ids of the dots the tap (or the taps that wait together) drew, the newest near
    /// it since `tap.dotSince`, one for each touch; and whether a longer stroke since `tap.since` is near it.
    private func ink(of tap: InkTap, in page: InkPage) -> (dots: [String], writing: Bool) {
        guard let frame = pageFrame(tap.pageId) else { return ([], false) }
        let dev = deviceId()
        let side = Self.inkDotSide / tap.zoom
        let reach = Self.inkDotReach / tap.zoom
        let near = Self.inkWritingReach / tap.zoom
        var dots: [(id: String, t: Int)] = []
        var writing = false
        // A time still to come was written while this device's clock was ahead: old ink, not this touch's.
        let recent = tap.since...max(tap.since, nowMs + 1_000)
        let mine = tap.marks.map { marks in
            TouchMark.strokes(of: marks, in: page.strokes.values.compactMap { stroke in
                stroke.dev == dev ? frame.layout.cells[stroke.cell].flatMap { stroke.start(cellOrigin: $0.origin) } : nil
            }, zoom: tap.zoom)
        }
        for (id, stroke) in page.strokes where stroke.dev == dev && mine?.contains(id) != true {
            // Its end counts: a slow stroke may have begun long before.
            let end = Int64(stroke.t) &+ Int64(stroke.points.last?.dtMs ?? 0)
            guard recent.contains(end), let cell = frame.layout.cells[stroke.cell] else { continue }
            let points = stroke.paperPoints(cellOrigin: cell.origin)
            guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
                  let minY = points.map(\.y).min(), let maxY = points.map(\.y).max() else { continue }
            let way = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
            if way.width <= side, way.height <= side {
                let dx = way.midX - tap.point.x, dy = way.midY - tap.point.y
                if (dx * dx + dy * dy).squareRoot() <= reach, Int64(stroke.t) >= tap.dotSince { dots.append((id, stroke.t)) }
            } else if way.insetBy(dx: -near, dy: -near).contains(tap.point) {
                writing = true
            }
        }
        return (mine ?? dots.sorted { ($0.t, $0.id) > ($1.t, $1.id) }.prefix(tap.touches).map(\.id), writing && (tap.marks == nil || tap.opens))
    }

    /// A tap on an event while an item is selected or its menu is shown: it only clears them (true), as R3.
    func tapOnEvent() -> Bool {
        guard selection != nil || menu != nil else { return false }
        deselect()
        hideMenu()
        refreshMirror()
        return true
    }

    /// 「開く」: the big view of a photo or a PDF, the sheet of a label (never stopped by read only, §3.14).
    func open(_ placed: ItemHit.Placed) {
        switch placed.item.kind {
        case .photo, .pdf:
            presentation = .preview(pageId: placed.pageId, item: placed.item)
        case .text:
            presentation = .label(pageId: placed.pageId, item: placed.item)
        }
    }

    /// The views closed what they presented.
    func dismissPresentation() {
        presentation = nil
        guard let leaving = sheetOnScreen else { return }
        sheetLeavesTimer?.cancel()
        sheetLeavesTimer = clock.schedule(after: Self.sheetLeaves) { [weak self] in self?.presentationGone(leaving) }
    }

    /// The sheet of `id` is on the screen (`PaperItemSheetPresence`).
    func presentationAppeared(_ id: String) {
        guard presentation?.id == id else { return }
        sheetLeavesTimer?.cancel()
        sheetLeavesTimer = nil
        if sheetOnScreen != id { sheetOnScreen = id }
        presentationTimer?.cancel()
        presentationTimer = clock.schedule(after: Self.sheetSettles) { [weak self] in
            self?.presentationTimer = nil
            self?.sheetRetried = true
        }
    }

    /// The sheet of `id` has left the screen. Nobody closed it when `presentation` is still set a moment later: it had come up on
    /// the menu of 「貼る」 that was closing, and went with it.
    func presentationGone(_ id: String) {
        guard sheetOnScreen == id else { return }
        sheetLeavesTimer?.cancel()
        sheetLeavesTimer = nil
        sheetOnScreen = nil
        watchPresentation(after: Self.sheetGone)
    }

    /// The sheet asked for has `wait` to come up. One that did not is asked for once more from a new view (what was in its way has
    /// gone by then); if that brings none either, or it had stood for a while, it is given up.
    private func watchPresentation(after wait: TimeInterval) {
        presentationTimer?.cancel()
        presentationTimer = nil
        guard let id = presentation?.id else { return }
        presentationTimer = clock.schedule(after: wait) { [weak self] in
            guard let self else { return }
            // One more turn first: after a main thread that stood still the sheet may be about to come.
            self.presentationTimer = self.clock.schedule(after: 0.1) { [weak self] in
                guard let self, self.presentation?.id == id else { return }
                self.presentationTimer = nil
                self.sheetHost += 1
                if self.sheetRetried {
                    self.presentation = nil
                } else {
                    self.sheetRetried = true
                    self.watchPresentation(after: Self.presentationWait)
                }
            }
        }
    }

    // MARK: - The menu (§3.1 row 14)

    /// A row of the menu chosen.
    func choose(_ action: PaperItemMenuAction) {
        guard let menu else { return }
        hideMenu()
        if let gate = action.gate, readOnly {
            onEffect(.blocked(gate))
            refreshMirror()
            return
        }
        let placed = ItemHit.Placed(pageId: menu.pageId, item: menu.item, rect: menu.rect)
        switch action {
        case .open:
            open(placed)
        case .pages:
            presentation = .pages(pageId: menu.pageId, item: menu.item)
        case .delete:
            delete(pageId: menu.pageId, item: menu.item)
        case .extra:
            onExtra?(action, menu.pageId, menu.item)
        }
        refreshMirror()
    }

    /// The menu goes without a choice.
    func dismissMenu() {
        hideMenu()
        refreshMirror()
    }

    // MARK: - Writes

    private func commitMove(_ move: Move) {
        guard let frame = pageFrame(move.pageId) else { return putBackAfterRefusal(move.start) }
        let local = move.rect.offsetBy(dx: -frame.x, dy: 0)
        guard let placement = PaperItems.place(paperRect: local, layout: frame.layout) else { return putBackAfterRefusal(move.start) }
        let newId = makeId()
        let now = nowMs
        guard let old = storedJSON(pageId: move.pageId, id: move.item.id),
              let page = write(move.pageId, { PaperItemEdit.replace(id: move.item.id, newId: newId, in: $0, now: now) { obj in
                  obj["cell"] = .string(placement.cell)
                  obj["rect"] = PaperItem.rectJSON(placement.rect)
                  if let day = placement.day { obj["day"] = .string(day) } else { obj["day"] = nil }
              } }) else { return putBackAfterRefusal(move.start) }
        haptics.play(.drop)
        reselect(pageId: move.pageId, id: newId, in: page)
        keepUndo(UndoFrame(pageId: move.pageId, kind: .replaced(newId: newId, old: old), inkCount: inkCount, createdAt: clock.now),
                 notice: L.text("toast.item.moved"))
    }

    private func commitResize(_ resize: Resize) {
        guard let frame = pageFrame(resize.pageId) else { return putBackAfterRefusal(resize.start) }
        let local = resize.rect.offsetBy(dx: -frame.x, dy: 0)
        guard let placement = PaperItems.place(paperRect: local, layout: frame.layout) else { return putBackAfterRefusal(resize.start) }
        let newId = makeId()
        let now = nowMs
        guard let old = storedJSON(pageId: resize.pageId, id: resize.item.id),
              let page = write(resize.pageId, { PaperItemEdit.replace(id: resize.item.id, newId: newId, in: $0, now: now) { obj in
                  obj["cell"] = .string(placement.cell)
                  obj["rect"] = PaperItem.rectJSON(placement.rect)
                  if let day = placement.day { obj["day"] = .string(day) } else { obj["day"] = nil }
              } }) else { return putBackAfterRefusal(resize.start) }
        haptics.play(.drop)
        reselect(pageId: resize.pageId, id: newId, in: page)
        keepUndo(UndoFrame(pageId: resize.pageId, kind: .replaced(newId: newId, old: old), inkCount: inkCount, createdAt: clock.now),
                 notice: L.text("toast.item.resized"))
    }

    /// 「削除」 (no question: 「取り消す」 or ↶ brings it back, §3.1 row 14).
    func delete(pageId: String, item: PaperItem) {
        guard !readOnly else {
            onEffect(.blocked(.deleteSelection))
            return
        }
        let now = nowMs
        guard let old = storedJSON(pageId: pageId, id: item.id),
              write(pageId, { PaperItemEdit.remove(ids: [item.id], from: $0, now: now) }) != nil else { return }
        if selection?.item.id == item.id { deselect() }
        keepUndo(UndoFrame(pageId: pageId, kind: .deleted(old), inkCount: inkCount, createdAt: clock.now), notice: L.text("toast.item.deleted"))
        refreshMirror()
    }

    /// The label sheet's 「完了」 on an existing label (the words, the colour or the size changed): a copy with a new id, its
    /// height made to fit the words at its width (§3.1 row 13).
    func editLabel(pageId: String, item: PaperItem, draft: PaperItemLabelDraft) {
        guard !readOnly else {
            onEffect(.blocked(.moveSelection))
            return
        }
        guard item.kind == .text else { return }
        let height = PaperLabelText.height(text: draft.text, width: item.rect.width, size: draft.size)
        let newId = makeId()
        let now = nowMs
        guard let old = storedJSON(pageId: pageId, id: item.id),
              let page = write(pageId, { PaperItemEdit.replace(id: item.id, newId: newId, in: $0, now: now) { obj in
                  obj["text"] = .string(draft.text)
                  obj["color"] = .string(draft.color.rawValue)
                  obj["size"] = .number(draft.size.lu)
                  obj["rect"] = PaperItem.rectJSON(CGRect(origin: item.rect.origin, size: CGSize(width: item.rect.width, height: height)))
              } }) else { return }
        if selection?.item.id == item.id { reselect(pageId: pageId, id: newId, in: page) }
        keepUndo(UndoFrame(pageId: pageId, kind: .replaced(newId: newId, old: old), inkCount: inkCount, createdAt: clock.now), notice: nil)
        refreshMirror()
    }

    /// 「表示するページ」's choice (§3.9): the page's picture is made (`PDFImport.choosePage`), then a copy of the item with
    /// a new id shows it (`img`, `page`, `iw`, `ih`, `ib`).
    func choosePage(_ number: Int, pageId: String, item: PaperItem) {
        guard !readOnly else {
            onEffect(.blocked(.moveSelection))
            return
        }
        guard item.kind == .pdf, let doc = item.doc, number >= 1, number != item.page else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            let picture: MediaImported
            do {
                picture = try await self.importer.pdfPage(documentSha: doc, page: number)
            } catch {
                self.onEffect(.toast(L.text("import.pdfRefused"), isError: true, undo: nil))
                return
            }
            let newId = self.makeId()
            let now = self.nowMs
            guard let old = self.storedJSON(pageId: pageId, id: item.id) else {
                self.importer.letGo([picture]) // the item was deleted meanwhile
                return
            }
            self.importer.keep([picture])
            guard let page = self.write(pageId, { PaperItemEdit.replace(id: item.id, newId: newId, in: $0, now: now) { obj in
                      obj["img"] = .string(picture.sha)
                      obj["page"] = .number(Double(number))
                      obj["iw"] = .number(Double(picture.w))
                      obj["ih"] = .number(Double(picture.h))
                      obj["ib"] = .number(Double(picture.bytes))
                  } }) else { return }
            if self.selection?.item.id == item.id { self.reselect(pageId: pageId, id: newId, in: page) }
            self.keepUndo(UndoFrame(pageId: pageId, kind: .replaced(newId: newId, old: old), inkCount: self.inkCount,
                                    createdAt: self.clock.now), notice: nil)
            self.refreshMirror()
        }
    }

    // MARK: - Paste (§3.1 rows 2–6, §3.5)

    /// A year page: the toast 「年のページには貼れません…」 (true).
    private func refusesYear() -> Bool {
        guard let target = pasteTarget(), let frame = pageFrame(target.pageId) else { return false }
        guard frame.layout.kind == .year else { return false }
        onEffect(.toast(L.text("paste.yearRefused"), isError: false, undo: nil))
        return true
    }

    /// 「文字の札」: the label sheet for a new label on the page a paste goes to (`presentation`).
    func newLabel() {
        guard let target = beginPaste() else { return }
        labelTarget = pageFrame(target.pageId).map { (target, $0.x) }
        presentation = .label(pageId: target.pageId, item: nil)
    }

    /// The press of 「貼る」 (`PasteMenuButton.press`, §3.1 rows 5 and 6, §3.14), in `PasteMenuLogic.press`'s order: the year
    /// page shows its toast (whatever the subscription), read only asks for the purchase (`.draw`), a full page shows its
    /// toast (`PasteRefusal.toastText`); none of them opens the menu. Read only with no page under the paper yet asks too.
    /// While a paste is on its way the press says so (「取り込んでいます…」) and opens no menu either: a second press is most often
    /// a person who saw nothing happen (`importHold`: not for ever).
    func pastePress() -> PastePress {
        // The button was reached, so no sheet covers it: one still asked for never came up.
        if presentation != nil {
            presentation = nil
            sheetHost += 1
        }
        guard let target = pasteTarget(), let frame = pageFrame(target.pageId) else {
            guard !readOnly else {
                onEffect(.blocked(PasteRefusal.gatedAction))
                return .refuse(.readOnly)
            }
            return .menu
        }
        var press = PasteMenuLogic.press(kind: frame.layout.kind, canEdit: !readOnly, room: readOnly ? 0 : pasteRoom())
        if press == .menu, importHeld { press = .refuse(.importing) }
        if case .refuse(let refusal) = press {
            if refusal == .readOnly { onEffect(.blocked(PasteRefusal.gatedAction)) }
            // While the notice at the bottom says the same (`PaperImportNotice`), no toast doubles it.
            let said = refusal == .importing && mirror.importNotice
            if let text = refusal.toastText, !said { onEffect(.toast(text, isError: false, undo: nil)) }
            if refusal == .importing, let text = refusal.toastText { announcer.announce(text) }
        }
        return press
    }

    /// How many more items the page a paste goes to takes now (`PaperItems.room`; the photo picker loads no more).
    func pasteRoom() -> Int {
        guard let target = pasteTarget() else { return 0 }
        return PaperItems.room(in: page(target.pageId) ?? InkPage(pageId: target.pageId))
    }

    /// Photos from the picker (`.picker`: the views' own copies, taken with `copy: false` and removed after) or one picture
    /// file (`.file`: a security-scoped URL, copied). Up to the page's room (30 items); the rest is told. `pickerSkipped`:
    /// photos the picker chose beyond the room and did not load; `pickerFailed`: photos it could not hand over.
    func pastePictures(_ urls: [URL], origin: PhotoImport.Origin, copy: Bool, pickerSkipped: Int = 0, pickerFailed: Int = 0) {
        // The picker has handed over (`pickBegan`); after the import below began, so the sign and the button stay as they are.
        defer { if origin == .picker { pickEnded() } }
        guard !urls.isEmpty else {
            if pickerSkipped > 0 {
                let text = pasteRoom() > 0 ? PasteMenuLogic.skippedText(pickerSkipped) : L.text("paste.full")
                if let text { onEffect(.toast(text, isError: false, undo: nil)) }
            } else if pickerFailed > 0 {
                onEffect(.toast(L.text("import.photoFailed"), isError: true, undo: nil))
            }
            return
        }
        guard let target = beginPaste() else {
            if origin == .picker, !copy { urls.forEach { try? FileManager.default.removeItem(at: $0) } }
            return
        }
        let room = PaperItems.room(in: page(target.pageId) ?? InkPage(pageId: target.pageId))
        guard room > 0 else {
            onEffect(.toast(L.text("paste.full"), isError: false, undo: nil))
            if origin == .picker, !copy { urls.forEach { try? FileManager.default.removeItem(at: $0) } }
            return
        }
        let taken = Array(urls.prefix(room))
        let skipped = urls.count - taken.count + max(0, pickerSkipped)
        if origin == .picker, !copy { urls.dropFirst(taken.count).forEach { try? FileManager.default.removeItem(at: $0) } }
        runImport(to: target) { controller in
            var added: [String] = []
            var failure: String? = pickerFailed > 0 ? L.text("import.photoFailed") : nil
            var notAdded = 0
            var full = 0
            var lastPage: InkPage?
            var done = 0
            defer {
                // The picker's copies not imported (the page changed) go too.
                if origin == .picker, !copy { taken.dropFirst(done).forEach { try? FileManager.default.removeItem(at: $0) } }
            }
            for (index, url) in taken.enumerated() {
                defer {
                    if origin == .picker, !copy { try? FileManager.default.removeItem(at: url) }
                    done = index + 1
                }
                let imported: MediaImported
                do {
                    imported = try await controller.importer.picture(at: url, origin: origin, copy: copy)
                } catch {
                    failure = (error as? PhotoImport.Failure) == .tooLarge ? L.text("import.imageTooLarge") : L.text("import.photoFailed")
                    continue
                }
                // §3.5: the heading's page changed meanwhile (K-3): what is not added yet is not added.
                guard controller.pasteTarget()?.pageId == target.pageId else {
                    controller.importer.letGo([imported])
                    notAdded = taken.count - index
                    break
                }
                let size = CGSize(width: max(1, imported.w), height: max(1, imported.h))
                let made = controller.newItem(kind: .photo, size: size, target: target, step: added.count, configure: { item in
                    item.img = imported.sha
                    item.iw = imported.w
                    item.ih = imported.h
                    item.ib = Int(imported.bytes)
                })
                guard let page = controller.add(made, with: [imported], to: target.pageId), let item = made else {
                    full += 1
                    continue
                }
                added.append(item.id)
                lastPage = page
                controller.importStep = added.count
                controller.placeImportSign()
            }
            controller.endPaste(target: target, added: added, lastPage: lastPage, skipped: skipped + full, notAdded: notAdded, failure: failure)
        }
    }

    /// One file from `fileImporter` (`[.pdf, .image]`): a PDF becomes a PDF item (§3.9), a picture a photo (§3.8, `.file`).
    func pasteFile(_ url: URL) {
        let isPDF = UTType(filenameExtension: url.pathExtension.lowercased())?.conforms(to: .pdf) ?? false
        guard isPDF else {
            pastePictures([url], origin: .file, copy: true)
            return
        }
        guard let target = beginPaste() else { return }
        guard PaperItems.room(in: page(target.pageId) ?? InkPage(pageId: target.pageId)) > 0 else {
            onEffect(.toast(L.text("paste.full"), isError: false, undo: nil))
            return
        }
        runImport(to: target) { controller in
            let imported: PDFImport.Imported
            do {
                imported = try await controller.importer.pdf(at: url)
            } catch {
                let text = (error as? PDFImport.Failure) == .tooLarge ? L.text("import.pdfTooLarge") : L.text("import.pdfRefused")
                controller.endPaste(target: target, added: [], lastPage: nil, skipped: 0, notAdded: 0, failure: text)
                return
            }
            guard controller.pasteTarget()?.pageId == target.pageId else {
                controller.importer.letGo([imported.document, imported.picture])
                controller.endPaste(target: target, added: [], lastPage: nil, skipped: 0, notAdded: 1, failure: nil)
                return
            }
            let picture = imported.picture
            let size = CGSize(width: max(1, picture.w), height: max(1, picture.h))
            var added: [String] = []
            var lastPage: InkPage?
            let made = controller.newItem(kind: .pdf, size: size, target: target, step: 0, configure: { item in
                item.img = picture.sha
                item.iw = picture.w
                item.ih = picture.h
                item.ib = Int(picture.bytes)
                item.doc = imported.document.sha
                item.db = Int(imported.document.bytes)
                item.page = imported.page
                item.pages = max(1, imported.document.pages)
                item.name = String(imported.name.prefix(PaperItem.maxNameLength))
            })
            if let page = controller.add(made, with: [imported.document, picture], to: target.pageId), let item = made {
                added.append(item.id)
                lastPage = page
            }
            controller.endPaste(target: target, added: added, lastPage: lastPage, skipped: added.isEmpty ? 1 : 0, notAdded: 0, failure: nil)
        }
    }

    // MARK: A paste on its way (§3.19)

    /// Photos were chosen: the picker hands them over one by one (a photo that is only in iCloud is fetched first), then
    /// `pastePictures(origin: .picker)` comes with what came.
    func pickBegan() {
        picks += 1
        importsChanged()
    }

    private func pickEnded() {
        guard picks > 0 else { return }
        picks -= 1
        importsChanged()
    }

    /// Runs `work` after the imports that run already (one at a time: a decoded photo is big), as an import to `target`.
    private func runImport(to target: PaperItemPasteTarget, _ work: @escaping @MainActor (PaperItemDragController) async -> Void) {
        imports += 1
        if importTarget == nil { importTarget = target }
        importsChanged()
        placeImportSign()
        let before = lastImport
        lastImport = Task { @MainActor [weak self] in
            await before?.value
            guard let self else { return }
            self.importTarget = target
            self.importStep = 0
            self.placeImportSign()
            await work(self)
            self.imports -= 1
            self.importTarget = nil
            self.importsChanged()
        }
    }

    /// The first paste on its way starts the two clocks (the sign's, the button's); the last one that ended stops them and takes
    /// the sign away.
    private func importsChanged() {
        let now = picks + imports > 0
        guard now != importing else { return }
        importing = now
        importHeld = now
        importSignTimer?.cancel()
        importSignTimer = nil
        importHoldTimer?.cancel()
        importHoldTimer = nil
        if now {
            importSignTimer = clock.schedule(after: PDFImport.slowAfter) { [weak self] in
                guard let self, self.importing else { return }
                self.importSignTimer = nil
                self.placeImportSign(show: true)
                self.announcer.announce(L.text("import.progress.reading"))
                self.refreshMirror()
            }
            importHoldTimer = clock.schedule(after: Self.importHold) { [weak self] in
                guard let self else { return }
                self.importHoldTimer = nil
                self.importHeld = false
                self.refreshMirror()
            }
        } else {
            importTarget = nil
            importStep = 0
            importSignAway = false
            if importSign != nil { importSign = nil }
        }
        refreshMirror()
    }

    /// Puts the sign (once it shows) where the next item will lie: the middle of the paper seen when the import began, 20 pt on
    /// for each photo already there; while the picker still hands over, the middle of the paper seen now.
    private func placeImportSign(show: Bool = false) {
        guard show || importSign != nil, let target = importTarget ?? pasteTarget() else {
            if show { importSign = ImportSign(pageId: "", place: nil) }
            return
        }
        let sign = ImportSign(pageId: target.pageId, place: pasteMiddle(target: target, step: importStep))
        if importSign != sign { importSign = sign }
    }

    /// The middle of the place a square paste gets on `target`'s page (its paper units); nil where nothing can be pasted.
    private func pasteMiddle(target: PaperItemPasteTarget, step: Int) -> CGPoint? {
        guard let frame = pageFrame(target.pageId),
              let placed = pastePlacement(CGSize(width: 1, height: 1), target: target, step: step, exact: false) else { return nil }
        let cell = frame.layout.cells[CellKey(raw: placed.cell)]?.origin ?? .zero
        return CGPoint(x: cell.x + placed.rect.midX, y: cell.y + placed.rect.midY)
    }

    /// The overlay over the canvas told whether the sign's place lies on the screen: else the sign stands at the bottom.
    func importSignSeen(_ seen: Bool) {
        guard importSignAway == seen else { return }
        importSignAway = !seen
        refreshMirror()
    }

    /// Where the sign's middle lies on the canvas's paper now; nil: no sign, no place, or its page is not on the canvas.
    var importSignPaper: CGPoint? {
        guard let sign = importSign, let place = sign.place, let frame = pageFrame(sign.pageId) else { return nil }
        return CGPoint(x: frame.x + place.x, y: place.y)
    }

    /// The label sheet's 「貼る」 (§3.1 row 4): in the middle of the paper seen, selected; its height fits its words. The paper
    /// seen is the one the sheet opened over (`newLabel`) while that page still lies there: at the 「貼る」 the keyboard may
    /// still make the canvas short (an iPhone on its side), and the middle of what is left is near the top.
    func pasteLabel(_ draft: PaperItemLabelDraft) {
        let seen = labelTarget
        labelTarget = nil
        guard var target = beginPaste() else { return }
        if let seen, seen.target.pageId == target.pageId, pageFrame(target.pageId)?.x == seen.x { target = seen.target }
        guard PaperItems.room(in: page(target.pageId) ?? InkPage(pageId: target.pageId)) > 0 else {
            onEffect(.toast(L.text("paste.full"), isError: false, undo: nil))
            return
        }
        let width = PaperItemStyle.labelWidth
        let height = PaperLabelText.height(text: draft.text, width: width, size: draft.size)
        guard let item = newItem(kind: .text, size: CGSize(width: width, height: height), target: target, step: 0, exact: true,
                                 configure: { item in
                                     item.text = draft.text
                                     item.color = draft.color.rawValue
                                     item.size = draft.size.lu
                                 }),
              let page = add(item, to: target.pageId) else { return }
        endPaste(target: target, added: [item.id], lastPage: page, skipped: 0, notAdded: 0, failure: nil)
    }

    /// The gates of every paste: read only (`.draw`), a year page (the toast), a page to paste on.
    private func beginPaste() -> PaperItemPasteTarget? {
        // `pastePress`'s order: the year page, then read only (§3.1 rows 5 and 23, §3.14).
        let target = pasteTarget()
        if target != nil, refusesYear() { return nil }
        guard !readOnly else {
            onEffect(.blocked(.draw))
            return nil
        }
        guard let target, pageFrame(target.pageId) != nil else { return nil }
        cancelForScreen()
        return target
    }

    private func endPaste(target: PaperItemPasteTarget, added: [String], lastPage: InkPage?, skipped: Int, notAdded: Int,
                          failure: String?) {
        if let lastPage, let last = added.last {
            reselect(pageId: target.pageId, id: last, in: lastPage)
            keepUndo(UndoFrame(pageId: target.pageId, kind: .added(added), inkCount: inkCount, createdAt: clock.now), notice: nil)
        }
        if notAdded > 0 {
            onEffect(.toast(L.plural("paste.pageChanged", count: notAdded, L.count(notAdded)), isError: false, undo: nil))
        } else if skipped > 0 {
            onEffect(.toast(L.plural("paste.someSkipped", count: skipped, L.count(skipped)), isError: false, undo: nil))
        } else if let failure {
            onEffect(.toast(failure, isError: true, undo: nil))
        }
        refreshMirror()
    }

    /// A new item of `kind` whose long side is 40% of the short side of the paper seen (at least 44 pt, at most the page's
    /// width; `exact`: `size` as it is, a label), in the middle of the paper seen, `step` × 20 pt right and down, inside the
    /// target page, filed under the cell of its centre (`PaperItems.place`).
    private func newItem(kind: PaperItemKind, size: CGSize, target: PaperItemPasteTarget, step: Int, exact: Bool = false,
                         configure: (inout PaperItem) -> Void) -> PaperItem? {
        guard let placement = pastePlacement(size, target: target, step: step, exact: exact) else { return nil }
        var item = PaperItem(id: makeId(), kind: kind, cell: placement.cell, rect: placement.rect, t: nowMs, dev: deviceId(),
                             day: placement.day)
        configure(&item)
        return item
    }

    private func pastePlacement(_ size: CGSize, target: PaperItemPasteTarget, step: Int, exact: Bool) -> PaperItems.Placement? {
        guard let frame = pageFrame(target.pageId), size.width > 0, size.height > 0 else { return nil }
        let zoom = target.zoom.isFinite && target.zoom > 0 ? target.zoom : 1
        var rectSize = size
        if !exact {
            let long = Self.pasteShare * min(target.visible.width, target.visible.height)
            let side = min(max(long, Self.minScreenSide / zoom), frame.layout.size.width)
            let scale = side / max(size.width, size.height)
            rectSize = CGSize(width: size.width * scale, height: size.height * scale)
        }
        let offset = CGFloat(step) * Self.pasteStep / zoom
        let center = CGPoint(x: target.visible.midX - frame.x + offset, y: target.visible.midY + offset)
        let local = CGRect(x: center.x - rectSize.width / 2, y: center.y - rectSize.height / 2,
                           width: rectSize.width, height: rectSize.height)
        return PaperItems.place(paperRect: local, layout: frame.layout)
    }

    /// As `add(_:to:)`, for an item whose `bodies` were just read: they are kept before it is on the page, or let go when the page
    /// has no room any more (another device filled it meanwhile).
    private func add(_ item: PaperItem?, with bodies: [MediaImported], to pageId: String) -> InkPage? {
        guard let item, PaperItems.room(in: page(pageId) ?? InkPage(pageId: pageId)) > 0 else {
            importer.letGo(bodies)
            return nil
        }
        importer.keep(bodies)
        return add(item, to: pageId)
    }

    private func add(_ item: PaperItem, to pageId: String) -> InkPage? {
        let now = nowMs
        return write(pageId) { page in
            guard PaperItems.room(in: page) > 0 else { return page }
            return PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: now)
        }
    }

    // MARK: - Undo (§3.1 row 15)

    /// The person's own ink (the screen's notice of it): after it, ↶ is the ink's (RI-26).
    func noteOwnInk() {
        inkCount += 1
        refreshMirror()
        guard !lateTaps.isEmpty else { return }
        // A turn later: the canvas is telling of this very stroke.
        _ = clock.schedule(after: 0) { [weak self] in
            guard let self else { return }
            let taps = self.lateTaps
            self.lateTaps = []
            for tap in taps { self.settle(tap, waits: 0) }
        }
    }

    /// May ↶ undo the item's last write? A frame younger than 10 minutes, no ink of the person's after it, not read only.
    var canUndo: Bool {
        guard let frame = undoFrame, !readOnly else { return false }
        return frame.inkCount == inkCount && clock.now.timeIntervalSince(frame.createdAt) < Self.undoLifetime
    }

    /// The toolbar's ↶ (after the screen's `.undoRedo` gate): what runs is put back and the selection goes; then true when
    /// the item's frame was undone, false when ↶ is the events' or the ink's.
    func undo() -> Bool {
        cancelForScreen()
        guard canUndo, let frame = undoFrame else { return false }
        restore(frame)
        return true
    }

    /// 「取り消す」 of the toast: the frame it was shown for, whatever ink came meanwhile. Another frame's id: nothing.
    func undoFromToast(_ frameId: UUID) {
        guard let frame = undoFrame, frame.id == frameId else { return }
        guard clock.now.timeIntervalSince(frame.createdAt) < Self.undoLifetime else {
            discardUndo()
            return
        }
        cancelForScreen()
        restore(frame)
    }

    /// Forgets the frame (an event's write, the page or the kind changed, the account, 全て消す, an import).
    func discardUndo() {
        undoTimer?.cancel()
        undoTimer = nil
        undoFrame = nil
        refreshMirror()
    }

    /// The events' controller showed a toast with its own frame (`EventDragEffect.toast(_, undo:)`): one frame at a time.
    func eventKeptUndo() {
        discardUndo()
    }

    private func restore(_ frame: UndoFrame) {
        discardUndo()
        guard !readOnly else {
            onEffect(.blocked(.undoRedo))
            return
        }
        let now = nowMs
        let written: InkPage?
        switch frame.kind {
        case .added(let ids):
            written = write(frame.pageId) { PaperItemEdit.remove(ids: Set(ids), from: $0, now: now) }
        case .replaced(let newId, let old):
            let fresh = makeId()
            written = write(frame.pageId) { page in
                PaperItemEdit.replace(id: newId, newId: fresh, in: page, now: now) { obj in
                    guard case .object(let stored) = old else { return }
                    obj = stored
                }
            }
        case .deleted(let old):
            let fresh = makeId()
            written = write(frame.pageId) { PaperItemEdit.add(old, id: fresh, to: $0, now: now) }
        }
        if written != nil {
            haptics.play(.drop)
            onEffect(.toast(L.text("toast.event.undone"), isError: false, undo: nil))
        } else {
            haptics.play(.refuse)
            onEffect(.toast(L.text("toast.event.changedElsewhere"), isError: false, undo: nil))
        }
        refreshMirror()
    }

    private func keepUndo(_ frame: UndoFrame, notice: String?) {
        undoTimer?.cancel()
        undoFrame = frame
        let id = frame.id
        undoTimer = clock.schedule(after: Self.undoLifetime) { [weak self] in
            guard let self, self.undoFrame?.id == id else { return }
            self.discardUndo()
        }
        onEffect(.keptUndo)
        if let notice {
            onEffect(.toast(notice, isError: false, undo: id))
        }
        refreshMirror()
    }

    // MARK: - VoiceOver (§3.13)

    /// One of VoiceOver's actions on the item `itemId` (its element, `ItemAccessibility`): 「開く」 opens it (never stopped by
    /// read only); a move goes 20 lu that way and a new size × 1.2 or ÷ 1.2 (the ratio of a photo or a PDF kept, a label's
    /// width only; 44 pt at least, the page's width at most, inside the owner page), each with its toast and 「取り消す」;
    /// 「削除」 asks first (`spokenDelete`). Read only stops all but 「開く」 with the gate's words. True when the item is here.
    func perform(_ action: ItemSpokenAction, itemId: String) -> Bool {
        guard let placed = placements().last(where: { $0.item.id == itemId }) else { return false }
        if let gate = action.gatedAction, readOnly {
            onEffect(.blocked(gate))
            return true
        }
        cancelForScreen()
        let zoom = geometry?.zoom ?? 1
        if action == .open {
            open(placed)
        } else if action == .delete {
            spokenDelete = placed
        } else if let offset = action.offset {
            let moved = placed.rect.offsetBy(dx: offset.dx, dy: offset.dy)
            guard let rect = clampedIntoPage(moved, pageId: placed.pageId, cell: placed.item.cell), rect != placed.rect else { return true }
            commitMove(Move(pageId: placed.pageId, item: placed.item, start: placed.rect, anchor: .zero, rect: rect, zoom: zoom))
        } else if let scale = action.scale {
            let start = placed.rect
            let resize = Resize(pageId: placed.pageId, item: placed.item, start: start, corner: .br, rect: start, zoom: zoom)
            let corner = CGPoint(x: start.minX + start.width * CGFloat(scale), y: start.minY + start.height * CGFloat(scale))
            let rect = resizedRect(resize, to: corner)
            guard rect != start else { return true }
            commitResize(Resize(pageId: placed.pageId, item: placed.item, start: start, corner: .br, rect: rect, zoom: zoom))
        }
        refreshMirror()
        return true
    }

    /// VoiceOver's 「削除」 confirmed: the item goes (with the toast's 「取り消す」).
    func confirmSpokenDelete() {
        guard let placed = spokenDelete else { return }
        spokenDelete = nil
        delete(pageId: placed.pageId, item: placed.item)
    }

    /// A change tried in the label sheet while read only (§3.1 row 23, §3.14: the words, the colour or the size are
    /// `.moveSelection`): the sheet closes, then the screen's notice for `.moveSelection` (the paywall once, then the
    /// read-only toast) comes `CalendarRootScreen.sheetGap` later, as the screen's other sheets do (SwiftUI presents one
    /// sheet at a time). Nothing is written.
    func labelChangeBlocked() {
        dismissPresentation()
        blockedNoticeTimer?.cancel()
        blockedNoticeTimer = clock.schedule(after: CalendarRootScreen.sheetGap) { [weak self] in
            guard let self else { return }
            self.blockedNoticeTimer = nil
            self.onEffect(.blocked(.moveSelection))
        }
    }

    /// VoiceOver's 「削除」 not confirmed: nothing changes.
    func cancelSpokenDelete() {
        if spokenDelete != nil { spokenDelete = nil }
    }

    // MARK: - Screenshot mode (§3.15)

    /// Screenshot mode's sets (`ScreenshotItems`): the item `selected` selected with its four handles (no timer ends it), the
    /// page chooser of the PDF `chooser`, or the label sheet of a new label. Nothing for an item the paper does not show.
    func showForScreenshot(selected: String?, chooser: String?, labelSheet: Bool) {
        if let selected, let found = placements().last(where: { $0.item.id == selected }) {
            select(found, timed: false)
        }
        if let chooser, let found = placements().last(where: { $0.item.id == chooser }), found.item.kind == .pdf {
            presentation = .pages(pageId: found.pageId, item: found.item)
        }
        if labelSheet { newLabel() }
        refreshMirror()
    }

    // MARK: - The screen's moments

    /// A button outside the paper, a sheet, the tool, a page that opens: what follows the finger goes back unwritten, the
    /// selection and the menu go.
    func cancelForScreen() {
        if active != nil { putBack() }
        deselect()
        hideMenu()
        refreshMirror()
    }

    /// `cancelForScreen` for what the person did elsewhere on the screen (a sheet, the account's question, another tool,
    /// 「指でも書く」, ◀ ▶, 「今日」, 等倍): a tap that waits for its ink opens nothing over it either; its dot still goes.
    func leaveForScreen() {
        inkTap?.opens = false
        cancelForScreen()
        onLeave()
    }

    /// A stroke began on the paper (`onPenDown`): the selection and the menu go. (A tap that waits for its ink goes on: the
    /// canvas may tell of the tap's own touch only now.)
    func penDown() {
        inkAtPenDown = inkCount
        cancelForScreen()
    }

    /// The screen opens a page (`show`): as `cancelForScreen`; the frame goes with the page when `dropsUndo`.
    func pageWillOpen(dropsUndo: Bool) {
        dropInkTap()
        lateTaps = []
        cancelForScreen()
        onLeave()
        if dropsUndo { discardUndo() }
    }

    /// The app went to the background: the frame goes, what runs is put back.
    func appWentToBackground() {
        dropInkTap()
        cancelForScreen()
        onLeave()
        discardUndo()
    }

    // MARK: - Helpers

    private var nowMs: Int64 {
        InkPage.itemClock(clock.now)
    }

    /// Writes through the screen, then puts the page's items on the board and tells the screen (`MediaSync.pageEdited`).
    private func write(_ pageId: String, _ edit: (InkPage) -> InkPage) -> InkPage? {
        guard let page = applyEdit(pageId, edit) else { return nil }
        board.set(page: page)
        onEffect(.pageEdited(page))
        return page
    }

    /// The JSON the page stores for the item (every key, also a later version's).
    private func storedJSON(pageId: String, id: String) -> JSONValue? {
        guard let page = page(pageId), page.deleted[id] == nil else { return nil }
        return page.unknownStrokes[id]
    }

    /// The owner page's layout and its x on the canvas's paper (the slot's origin on a joined window, else 0).
    private func pageFrame(_ pageId: String) -> (layout: any PageLayout, x: CGFloat)? {
        guard let layout else { return nil }
        if let span = layout as? SpanLayout {
            guard let slot = span.slot(ofPage: pageId) else { return nil }
            return (span.pages[slot], span.origin(ofSlot: slot))
        }
        return layout.pageId == pageId ? (layout, 0) : nil
    }

    /// The move's rect under the finger, kept inside the owner page's paper (`PaperItems.clamped`, §1.6 8). No snapping.
    private func movedRect(_ move: Move, to paper: CGPoint) -> CGRect {
        guard paper.x.isFinite, paper.y.isFinite else { return move.rect }
        let moved = move.start.offsetBy(dx: paper.x - move.anchor.x, dy: paper.y - move.anchor.y)
        return clampedIntoPage(moved, pageId: move.pageId, cell: move.item.cell) ?? move.rect
    }

    /// A rect of the canvas's paper moved inside the owner page (through the cell `cell` of the page's layout).
    private func clampedIntoPage(_ rect: CGRect, pageId: String, cell: String) -> CGRect? {
        guard let frame = pageFrame(pageId), let cellRect = frame.layout.cells[CellKey(raw: cell)] else { return nil }
        let origin = CGPoint(x: frame.x + cellRect.minX, y: cellRect.minY)
        let relative = rect.offsetBy(dx: -origin.x, dy: -origin.y)
        return PaperItems.clamped(relative, cell: cell, layout: frame.layout).offsetBy(dx: origin.x, dy: origin.y)
    }

    /// The resize's rect: the corner opposite `corner` stays; photos and PDFs keep the ratio of where they began, a label
    /// changes its width only (its height fits its words); at least 44 pt on the screen, at most the page's width; inside the
    /// owner page.
    private func resizedRect(_ resize: Resize, to paper: CGPoint) -> CGRect {
        guard paper.x.isFinite, paper.y.isFinite, let frame = pageFrame(resize.pageId) else { return resize.rect }
        let start = resize.start
        let fixed: CGPoint
        switch resize.corner {
        case .tl: fixed = CGPoint(x: start.maxX, y: start.maxY)
        case .tr: fixed = CGPoint(x: start.minX, y: start.maxY)
        case .bl: fixed = CGPoint(x: start.maxX, y: start.minY)
        case .br: fixed = CGPoint(x: start.minX, y: start.minY)
        }
        let zoom = resize.zoom.isFinite && resize.zoom > 0 ? resize.zoom : 1
        let minSide = Self.minScreenSide / zoom
        let maxWidth = frame.layout.size.width
        var width = abs(paper.x - fixed.x)
        var height = abs(paper.y - fixed.y)
        if resize.item.kind == .text {
            width = min(max(width, minSide), maxWidth)
            let draft = PaperItemLabelDraft(item: resize.item)
            height = PaperLabelText.height(text: draft.text, width: width, size: draft.size)
        } else {
            let ratio = start.height > 0 ? start.width / start.height : 1
            // The larger of the two moves decides (the corner follows the finger's farther axis).
            let scale = max(width / max(start.width, 0.001), height / max(start.height, 0.001))
            width = start.width * scale
            height = start.height * scale
            let smallest = min(width, height)
            if smallest < minSide {
                let up = minSide / max(smallest, 0.001)
                width *= up
                height *= up
            }
            if width > maxWidth {
                width = maxWidth
                height = width / max(ratio, 0.001)
            }
        }
        let x = resize.corner == .tl || resize.corner == .bl ? fixed.x - width : fixed.x
        let y = resize.corner == .tl || resize.corner == .tr ? fixed.y - height : fixed.y
        let rect = CGRect(x: x, y: y, width: width, height: height)
        return clampedIntoPage(rect, pageId: resize.pageId, cell: resize.item.cell) ?? rect
    }

    private func putBackAfterRefusal(_ start: CGRect) {
        selection?.rect = start
        haptics.play(.refuse)
        refreshMirror()
    }

    private func select(_ placed: ItemHit.Placed, timed: Bool = true) {
        selection = Selection(pageId: placed.pageId, item: placed.item, rect: placed.rect)
        if timed { restartSelectionTimer() } else { stopSelectionTimer() }
    }

    /// Selects the item `id` of `page` where the paper draws it now (after a write: the board holds the page).
    private func reselect(pageId: String, id: String, in page: InkPage) {
        if let found = placements().last(where: { $0.pageId == pageId && $0.item.id == id }) {
            select(found)
        } else {
            deselect()
        }
    }

    private func deselect() {
        stopSelectionTimer()
        if selection != nil { selection = nil }
    }

    private func showMenu(pageId: String, item: PaperItem, rect: CGRect) {
        menu = Menu(pageId: pageId, item: item, rect: rect, actions: PaperItemMenu.actions(kind: item.kind, extras: menuExtras(item)))
    }

    private func hideMenu() {
        if menu != nil { menu = nil }
    }

    private func restartSelectionTimer() {
        stopSelectionTimer()
        guard selection != nil, active == nil else { return }
        selectionTimer = clock.schedule(after: Self.selectionTimeout) { [weak self] in
            guard let self, self.active == nil else { return }
            // The menu goes with the selection, as the events' (`EventDragController.selectionTimedOut`).
            self.deselect()
            self.hideMenu()
            self.refreshMirror()
        }
    }

    /// The paper was scrolled, zoomed or turned to another page until nothing of the selected item (or the menu's) is on the
    /// screen: the selection and the menu go, or a 「削除」 would delete what nobody sees. Not under a finger or a sheet, and
    /// not before the item was seen once (the first news of the paper's place comes after the selection).
    private func letGoOfTheUnseen() {
        guard let geometry, let overlaySize, let shown = selection.map({ ($0.item.id, $0.rect) }) ?? menu.map({ ($0.item.id, $0.rect) }) else {
            seenItem = nil
            return
        }
        if geometry.screenRect(paper: shown.1).intersects(CGRect(origin: .zero, size: overlaySize)) {
            seenItem = shown.0
        } else if seenItem == shown.0, active == nil, presentation == nil, sheetOnScreen == nil {
            seenItem = nil
            deselect()
            hideMenu()
        }
    }

    private func stopSelectionTimer() {
        selectionTimer?.cancel()
        selectionTimer = nil
    }

    /// The window moved or another page opened: an item that is no longer on the canvas's paper is let go.
    private func layoutChanged() {
        guard let shown = selection ?? menu.map({ Selection(pageId: $0.pageId, item: $0.item, rect: $0.rect) }) else { return }
        guard let found = placements().last(where: { $0.pageId == shown.pageId && $0.item.id == shown.item.id }) else {
            cancelForScreen()
            return
        }
        if active == nil, selection != nil { selection?.rect = found.rect }
        if menu != nil { menu?.rect = found.rect }
        refreshMirror()
    }

    private func sameLayout(_ a: (any PageLayout)?, _ b: (any PageLayout)?) -> Bool {
        switch (a, b) {
        case (nil, nil): return true
        case (let a?, let b?): return a.pageId == b.pageId && a.size == b.size && a.kind == b.kind
            && (a as? SpanLayout)?.pages.map(\.pageId) == (b as? SpanLayout)?.pages.map(\.pageId)
        default: return false
        }
    }

    private func refreshMirror() {
        let now = Mirror(selectionRect: selection?.rect ?? menu?.rect, undoable: !readOnly && undoFrame.map { $0.inkCount == inkCount } == true,
                         active: active != nil, presenting: presentation != nil, pasteBusy: importSign != nil && importHeld,
                         importNotice: importSign != nil && importSignAway)
        if mirror != now { mirror = now }
    }
}
