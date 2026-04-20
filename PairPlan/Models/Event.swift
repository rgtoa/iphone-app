import Foundation
import SwiftData
import PairPlanShared

@Model
final class Event {
    @Attribute(.unique) var id: UUID
    var title: String
    var startDate: Date
    var endDate: Date
    var notes: String?
    /// Stored as `EventOwnerKind.rawValue`. SwiftData with CloudKit prefers
    /// primitive types for attributes.
    var ownerRaw: String
    var notifyMinutesBefore: Int?
    /// EventKit identifier if the user exported this event to iOS Calendar.
    var exportedToCalendarID: String?

    init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date,
        owner: EventOwnerKind,
        notes: String? = nil,
        notifyMinutesBefore: Int? = 15,
        exportedToCalendarID: String? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.ownerRaw = owner.rawValue
        self.notes = notes
        self.notifyMinutesBefore = notifyMinutesBefore
        self.exportedToCalendarID = exportedToCalendarID
    }

    var owner: EventOwnerKind {
        get { EventOwnerKind(rawValue: ownerRaw) ?? .mine }
        set { ownerRaw = newValue.rawValue }
    }

    func snapshot() -> EventSnapshot {
        EventSnapshot(
            id: id,
            title: title,
            startDate: startDate,
            endDate: endDate,
            owner: owner,
            notes: notes
        )
    }
}
