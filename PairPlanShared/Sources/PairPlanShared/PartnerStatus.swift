import Foundation

/// Pure logic that answers "what is my partner doing right now / next?"
/// Used by the widget and by any in-app status badges.
public struct PartnerStatus: Equatable, Sendable {
    public enum State: Equatable, Sendable {
        case free                          // nothing scheduled today
        case inEvent(EventSnapshot)        // currently in an event
        case upcoming(EventSnapshot)       // next event later today
    }

    public let state: State
    /// The next time the status will change — used by the widget timeline.
    public let nextRefresh: Date

    public static let unknown = PartnerStatus(state: .free, nextRefresh: .distantFuture)
}

public extension PartnerStatus {
    /// Computes the partner's current status from a snapshot.
    /// Considers events tagged `.partner` or `.shared` (i.e. events the partner
    /// is participating in).
    static func compute(from snapshot: WidgetSnapshot, now: Date = Date()) -> PartnerStatus {
        let candidates = snapshot.events.filter { $0.owner == .partner || $0.owner == .shared }

        if let current = candidates.first(where: { $0.startDate <= now && $0.endDate > now }) {
            return PartnerStatus(state: .inEvent(current), nextRefresh: current.endDate)
        }

        let upcoming = candidates
            .filter { $0.startDate > now && Calendar.current.isDate($0.startDate, inSameDayAs: now) }
            .sorted { $0.startDate < $1.startDate }

        if let next = upcoming.first {
            return PartnerStatus(state: .upcoming(next), nextRefresh: next.startDate)
        }

        // Free for the rest of today — refresh at start of tomorrow.
        let tomorrow = Calendar.current.startOfDay(for: now).addingTimeInterval(24 * 60 * 60)
        return PartnerStatus(state: .free, nextRefresh: tomorrow)
    }
}
