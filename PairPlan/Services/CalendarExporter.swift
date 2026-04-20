import Foundation
import EventKit

enum CalendarExporter {
    enum ExportError: Error { case accessDenied, noDefaultCalendar }

    static let store = EKEventStore()

    static func requestAccess() async throws -> Bool {
        if #available(iOS 17, *) {
            return try await store.requestWriteOnlyAccessToEvents()
        } else {
            return try await store.requestAccess(to: .event)
        }
    }

    /// Exports the event into the default iOS calendar. If the event has
    /// already been exported, updates the existing EKEvent in place.
    /// Returns the EKEvent identifier so the caller can persist it.
    @discardableResult
    static func export(_ event: Event) async throws -> String {
        guard try await requestAccess() else { throw ExportError.accessDenied }
        guard let calendar = store.defaultCalendarForNewEvents else {
            throw ExportError.noDefaultCalendar
        }

        let ekEvent: EKEvent
        if let id = event.exportedToCalendarID, let existing = store.event(withIdentifier: id) {
            ekEvent = existing
        } else {
            ekEvent = EKEvent(eventStore: store)
            ekEvent.calendar = calendar
        }

        ekEvent.title = event.title
        ekEvent.startDate = event.startDate
        ekEvent.endDate = event.endDate
        ekEvent.notes = event.notes

        try store.save(ekEvent, span: .thisEvent, commit: true)
        return ekEvent.eventIdentifier
    }
}
