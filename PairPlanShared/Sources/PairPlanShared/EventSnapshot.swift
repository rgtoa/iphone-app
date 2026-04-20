import Foundation

public enum EventOwnerKind: String, Codable, Sendable, CaseIterable {
    case mine, partner, shared
}

public struct EventSnapshot: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let startDate: Date
    public let endDate: Date
    public let owner: EventOwnerKind
    public let notes: String?

    public init(
        id: UUID,
        title: String,
        startDate: Date,
        endDate: Date,
        owner: EventOwnerKind,
        notes: String? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.owner = owner
        self.notes = notes
    }
}
