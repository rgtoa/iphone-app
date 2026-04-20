import WidgetKit
import SwiftUI
import PairPlanShared

@main
struct PairPlanWidgetBundle: WidgetBundle {
    var body: some Widget {
        PartnerStatusWidget()
    }
}

struct PartnerStatusWidget: Widget {
    let kind = "PartnerStatusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PartnerStatusProvider()) { entry in
            PartnerStatusView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Partner Status")
        .description("See what your partner is up to right now.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct PartnerStatusEntry: TimelineEntry {
    let date: Date
    let pairName: String?
    let status: PartnerStatus
}

struct PartnerStatusProvider: TimelineProvider {
    func placeholder(in context: Context) -> PartnerStatusEntry {
        PartnerStatusEntry(date: .now, pairName: "Me & Alex", status: .unknown)
    }

    func getSnapshot(in context: Context, completion: @escaping (PartnerStatusEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PartnerStatusEntry>) -> Void) {
        let snapshot = WidgetStore.read()
        let now = Date()
        let status = PartnerStatus.compute(from: snapshot, now: now)
        let entry = PartnerStatusEntry(date: now, pairName: snapshot.pairName, status: status)

        // Schedule one extra entry at the next state-change boundary so the
        // widget refreshes the moment the partner enters / exits an event.
        let boundary = max(status.nextRefresh, now.addingTimeInterval(60))
        let boundaryStatus = PartnerStatus.compute(from: snapshot, now: boundary)
        let boundaryEntry = PartnerStatusEntry(
            date: boundary,
            pairName: snapshot.pairName,
            status: boundaryStatus
        )

        completion(Timeline(entries: [entry, boundaryEntry], policy: .atEnd))
    }

    private func currentEntry() -> PartnerStatusEntry {
        let snapshot = WidgetStore.read()
        let now = Date()
        return PartnerStatusEntry(
            date: now,
            pairName: snapshot.pairName,
            status: PartnerStatus.compute(from: snapshot, now: now)
        )
    }
}

struct PartnerStatusView: View {
    let entry: PartnerStatusEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text(headline).font(.headline)
                Text(detail).font(.caption2)
            }
        default:
            VStack(alignment: .leading, spacing: 6) {
                if let pairName = entry.pairName {
                    Text(pairName.uppercased())
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(headline)
                    .font(.headline)
                    .lineLimit(2)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
    }

    private var headline: String {
        switch entry.status.state {
        case .free: "Free"
        case .inEvent(let event): "In: \(event.title)"
        case .upcoming(let event): "Next: \(event.title)"
        }
    }

    private var detail: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        switch entry.status.state {
        case .free:
            return "Nothing on the schedule"
        case .inEvent(let event):
            return "ends \(formatter.string(from: event.endDate))"
        case .upcoming(let event):
            return "at \(formatter.string(from: event.startDate))"
        }
    }
}
