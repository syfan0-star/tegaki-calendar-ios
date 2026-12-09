import Foundation

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.10, §5.4; 0k-18; O6 of L41): the sheet's update and delete read the event again
/// just before they write.
///
/// A change from another device reaches the screen about one second after `.EKEventStoreChanged` (the model's debounced
/// `reload()`), and until then the sheet's writes used the fetched copy of the last reading. Now `EventStoreModel.update` and
/// `delete`, after their screenshot guard and only with read access (`status.canRead`: without it the service throws
/// today's `.noAccess` first, so the order of the errors is 1.5's), call `readAgainBeforeWrite(eventId:)`. It asks 1.5's
/// `EventKitService.facts(eventId:)`, unchanged: the event read anew from the store takes the place of the fetched one, so the
/// write that follows uses it; when no event has exactly this id any more (removed elsewhere, or moved: the id carries the
/// start) the answer is today's `EventWriteError.eventNotFound`, whose words the sheet already shows.
///
/// What has not reached the device yet cannot be seen here, and a title changed elsewhere on an event that is still there is
/// still written over by the draft, as before. The finger's delete and the undo of a duplicate go through `delete` too, so
/// they read the event once more (the finger has read its facts already: no harm).
extension EventStoreModel {
    /// nil (no event with exactly this id was read) → `EventWriteError.eventNotFound`; an event read anew passes.
    nonisolated static func requireFresh(_ fresh: EventFacts?) throws {
        guard fresh != nil else { throw EventWriteError.eventNotFound }
    }

    /// Reads the event `eventId` anew (`EventKitService.facts(eventId:)`) and throws `.eventNotFound` when it is gone.
    func readAgainBeforeWrite(eventId: String) throws { try Self.requireFresh(service.facts(eventId: eventId)) }
}
