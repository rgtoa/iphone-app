import SwiftUI
import PairPlanShared

struct EventRow: View {
    let event: Event

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color(for: event.owner))
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title).font(.body.weight(.medium))
                Text(timeRange)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(label(for: event.owner))
                .font(.caption2.weight(.semibold))
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(color(for: event.owner).opacity(0.15), in: Capsule())
                .foregroundStyle(color(for: event.owner))
        }
        .padding(.vertical, 4)
    }

    private var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: event.startDate)) – \(formatter.string(from: event.endDate))"
    }

    private func color(for owner: EventOwnerKind) -> Color {
        switch owner {
        case .mine: .blue
        case .partner: .pink
        case .shared: .purple
        }
    }

    private func label(for owner: EventOwnerKind) -> String {
        switch owner {
        case .mine: "Me"
        case .partner: "Partner"
        case .shared: "Both"
        }
    }
}
