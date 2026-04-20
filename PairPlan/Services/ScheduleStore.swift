import Foundation
import SwiftData
import WidgetKit
import PairPlanShared

/// Thin wrapper over `ModelContext` that also keeps the widget App Group
/// snapshot in sync after every save.
@MainActor
struct ScheduleStore {
    let context: ModelContext

    func save(_ event: Event, pair: Pair?) throws {
        if event.modelContext == nil {
            context.insert(event)
        }
        try context.save()
        NotificationScheduler.reschedule(for: event)
        refreshWidgetSnapshot(pair: pair)
    }

    func delete(_ event: Event, pair: Pair?) throws {
        NotificationScheduler.cancel(for: event)
        context.delete(event)
        try context.save()
        refreshWidgetSnapshot(pair: pair)
    }

    func refreshWidgetSnapshot(pair: Pair?) {
        let descriptor = FetchDescriptor<Event>(
            sortBy: [SortDescriptor(\.startDate)]
        )
        let events = (try? context.fetch(descriptor)) ?? []
        let snapshot = WidgetSnapshot(
            pairName: pair?.name,
            events: events.map { $0.snapshot() },
            updatedAt: .now
        )
        WidgetStore.write(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
