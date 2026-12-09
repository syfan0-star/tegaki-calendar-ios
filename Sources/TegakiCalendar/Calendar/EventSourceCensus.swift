import EventKit
import Foundation

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.5 5, the range's (5); 0k-14): what kinds of calendar sources the device has, and
/// how many of the page's events look like Google's, as counts only, for the time log (`EventFetchLog`, TestFlight and
/// review builds) and the groundwork of 1.6 (Google directly). No Google code and no Google API: only EventKit's own values.
///
/// - Never a title, an address or an id in a line: a Google source's title is the account's mail address. A source's title
///   is read once to tell iCloud (its kind) and whether it has an `@` (`titleHasAt`), and then dropped; an event's
///   `calendarItemExternalIdentifier` only for whether it ends in `@google.com`.
/// - `EKSource` has no public init, its identifiers are read only and the XCTest host has no calendar permission (its store is
///   empty), so the counting is the pure functions taking values (`kind(type:title:)`, `sample(…)`, `googleExternal(ids:)`,
///   `lines(…)`, which the tests call), and the two wrappers that read EventKit (`samples(store:)`,
///   `googleExternal(events:)`) only hand its values to them.
@MainActor
enum EventSourceCensus {
    /// The kind of a calendar's source: `.calDAV` or `.mobileMe` titled 「iCloud」 → `icloud`, another `.calDAV` →
    /// `caldav-other` (Google is one, Yahoo another), `.exchange`, `.local`, `.subscribed` and `.birthdays` as they are, any
    /// other (and an unknown calendar) → `unknown`.
    enum SourceKind: String, CaseIterable, Sendable {
        case icloud, caldavOther = "caldav-other", exchange, local, subscribed, birthdays, unknown
    }

    /// One source as counted: its kind, whether its title has an `@` (the title itself is never kept) and its event
    /// calendars, subscribed (`isSubscribed`) and not.
    struct SourceSample: Equatable, Sendable {
        var kind: SourceKind
        var titleHasAt: Bool
        var subscribed: Int
        var unsubscribed: Int
        var title = "" // MUTATION MY1: the source's title kept
    }

    /// The kind (values only).
    nonisolated static func kind(type: EKSourceType, title: String) -> SourceKind {
        switch type {
        case .calDAV, .mobileMe:
            if type != .calDAV, title.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare("iCloud") == .orderedSame { // MUTATION MY3: iCloud over CalDAV counted as caldav-other
                return .icloud
            }
            return type == .calDAV ? .caldavOther : .unknown
        case .exchange:
            return .exchange
        case .local:
            return .local
        case .subscribed:
            return .subscribed
        case .birthdays:
            return .birthdays
        @unknown default:
            return .unknown
        }
    }

    /// One source's sample: the title is only asked whether it has an `@` and is dropped here.
    nonisolated static func sample(type: EKSourceType, title: String, subscribed: Int, unsubscribed: Int) -> SourceSample {
        SourceSample(kind: kind(type: type, title: title), titleHasAt: title.contains("@"), subscribed: max(0, subscribed),
                     unsubscribed: max(0, unsubscribed), title: title) // MUTATION MY1: the source's title kept
    }

    /// How many of `ids` (the events' `calendarItemExternalIdentifier`) end in `@google.com`, of how many.
    nonisolated static func googleExternal(ids: [String?]) -> (google: Int, all: Int) {
        let google = ids.filter { $0?.lowercased().contains("@google.com") ?? false }.count // MUTATION MY2: ids not ending in it counted too
        return (google, ids.count)
    }

    /// The wrapper of the store: each source's event calendars handed to `sample(…)`.
    static func samples(store: EKEventStore) -> [SourceSample] {
        store.sources.map { source in
            let calendars = source.calendars(for: .event)
            let subscribed = calendars.filter(\.isSubscribed).count
            return sample(type: source.sourceType, title: source.title, subscribed: subscribed,
                          unsubscribed: calendars.count - subscribed)
        }
    }

    /// The wrapper of the page's events: their external identifiers handed to `googleExternal(ids:)`.
    static func googleExternal(events: [EKEvent]) -> (google: Int, all: Int) {
        googleExternal(ids: events.map { $0.calendarItemExternalIdentifier as String? })
    }

    /// The lines (§3.5 5 and the range's (5)), in this order: `src icloud=I caldav-other=C exchange=E local=L subscribed=S
    /// birthdays=B` (the event calendars of each kind; ` unknown=U` after them only when there are such), `src caldav=K`
    /// (the CalDAV sources that are not iCloud), one `src#i caldav sub=a unsub=b at=yes|no icloud=yes|no` for each CalDAV
    /// source in the store's order (i from 0), and `ext google k/n`.
    nonisolated static func lines(_ samples: [SourceSample], external: (google: Int, all: Int)) -> [String] {
        var counts: [SourceKind: Int] = [:]
        for sample in samples {
            counts[sample.kind, default: 0] += sample.subscribed + sample.unsubscribed
        }
        let listed: [SourceKind] = [.icloud, .caldavOther, .exchange, .local, .subscribed, .birthdays]
        var head = "src " + listed.map { "\($0.rawValue)=\(counts[$0] ?? 0)" }.joined(separator: " ")
        if let unknown = counts[.unknown], unknown > 0 {
            head += " unknown=\(unknown)"
        }
        let caldav = samples.filter { $0.kind == .icloud || $0.kind == .caldavOther }
        var result = [head, "src caldav=\(caldav.filter { $0.kind == .caldavOther }.count)"]
        for (index, sample) in caldav.enumerated() {
            result.append("src#\(index) caldav sub=\(sample.subscribed) unsub=\(sample.unsubscribed) "
                + "at=\(sample.title) icloud=\(sample.kind == .icloud ? "yes" : "no")") // MUTATION MY1: the title written as it is
        }
        result.append("ext google \(external.google)/\(external.all)")
        return result
    }
}

extension EventStoreModel {
    /// The kind of the source of the calendar `calendarId` (a draft's); `unknown` when there is none.
    func sourceKind(calendarId: String?) -> EventSourceCensus.SourceKind {
        guard let calendarId, let source = service.calendar(withId: calendarId)?.source else { return .unknown }
        return EventSourceCensus.kind(type: source.sourceType, title: source.title)
    }

    /// The kind of the source of the event `eventId` (a `LayoutEvent.id`) as last read (`fetched`): read before a delete,
    /// which takes it out of `fetched`.
    func sourceKind(eventId: String) -> EventSourceCensus.SourceKind {
        guard let source = service.event(withLayoutId: eventId)?.calendar?.source else { return .unknown }
        return EventSourceCensus.kind(type: source.sourceType, title: source.title)
    }
}
