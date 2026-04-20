import SwiftUI
import SwiftData
import PairPlanShared

struct WeekView: View {
    let pair: Pair
    @Query(sort: \Event.startDate) private var events: [Event]

    private var weekStart: Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: .now)
        return cal.date(from: comps) ?? .now
    }

    private var days: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: weekStart) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(days, id: \.self) { day in
                    DayCard(date: day, events: events(on: day))
                }
            }
            .padding()
        }
        .navigationTitle("This week")
    }

    private func events(on day: Date) -> [Event] {
        events.filter { Calendar.current.isDate($0.startDate, inSameDayAs: day) }
    }
}

private struct DayCard: View {
    let date: Date
    let events: [Event]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(date.formatted(.dateTime.weekday(.wide)))
                    .font(.headline)
                Spacer()
                Text(date.formatted(.dateTime.month().day()))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if events.isEmpty {
                Text("Free")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(events) { event in
                    EventRow(event: event)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
