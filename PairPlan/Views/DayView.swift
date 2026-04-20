import SwiftUI
import SwiftData
import PairPlanShared

struct DayView: View {
    let pair: Pair
    @Environment(\.modelContext) private var context
    @State private var date: Date = .now
    @State private var editing: Event?
    @State private var creatingNew = false

    @Query private var allEvents: [Event]

    private var dayEvents: [Event] {
        allEvents
            .filter { Calendar.current.isDate($0.startDate, inSameDayAs: date) }
            .sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        List {
            if dayEvents.isEmpty {
                ContentUnavailableView(
                    "Nothing scheduled",
                    systemImage: "sun.max",
                    description: Text("Tap + to add the first event for \(date.formatted(date: .abbreviated, time: .omitted)).")
                )
            } else {
                ForEach(dayEvents) { event in
                    Button { editing = event } label: { EventRow(event: event) }
                        .buttonStyle(.plain)
                }
                .onDelete(perform: delete)
            }
        }
        .navigationTitle(pair.name)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { creatingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(item: $editing) { event in
            EventEditorView(pair: pair, event: event)
        }
        .sheet(isPresented: $creatingNew) {
            EventEditorView(pair: pair, event: nil, defaultDate: date)
        }
    }

    private func delete(at offsets: IndexSet) {
        let store = ScheduleStore(context: context)
        for index in offsets {
            try? store.delete(dayEvents[index], pair: pair)
        }
    }
}
