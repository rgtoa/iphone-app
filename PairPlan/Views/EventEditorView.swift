import SwiftUI
import SwiftData
import PairPlanShared

struct EventEditorView: View {
    let pair: Pair
    let event: Event?
    var defaultDate: Date = .now

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var title: String = ""
    @State private var startDate: Date = .now
    @State private var endDate: Date = .now.addingTimeInterval(3600)
    @State private var owner: EventOwnerKind = .mine
    @State private var notifyMinutesBefore: Int? = 15
    @State private var notes: String = ""
    @State private var exportToCalendar: Bool = false
    @State private var exportError: String?

    private let reminderOptions: [Int?] = [nil, 0, 5, 15, 30, 60]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                    Picker("Owner", selection: $owner) {
                        Text("Me").tag(EventOwnerKind.mine)
                        Text("Partner").tag(EventOwnerKind.partner)
                        Text("Both").tag(EventOwnerKind.shared)
                    }
                }

                Section("When") {
                    DatePicker("Starts", selection: $startDate)
                    DatePicker("Ends", selection: $endDate, in: startDate...)
                }

                Section("Reminder") {
                    Picker("Notify", selection: $notifyMinutesBefore) {
                        ForEach(reminderOptions, id: \.self) { value in
                            Text(reminderLabel(value)).tag(value)
                        }
                    }
                }

                Section("Notes") {
                    TextField("Optional", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }

                Section {
                    Toggle("Add to iOS Calendar", isOn: $exportToCalendar)
                    if let error = exportError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(event == nil ? "New event" : "Edit event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        if let event {
            title = event.title
            startDate = event.startDate
            endDate = event.endDate
            owner = event.owner
            notifyMinutesBefore = event.notifyMinutesBefore
            notes = event.notes ?? ""
            exportToCalendar = event.exportedToCalendarID != nil
        } else {
            startDate = defaultDate
            endDate = defaultDate.addingTimeInterval(3600)
        }
    }

    private func save() {
        let target: Event
        if let event {
            target = event
            target.title = title
            target.startDate = startDate
            target.endDate = endDate
            target.owner = owner
            target.notifyMinutesBefore = notifyMinutesBefore
            target.notes = notes.isEmpty ? nil : notes
        } else {
            target = Event(
                title: title,
                startDate: startDate,
                endDate: endDate,
                owner: owner,
                notes: notes.isEmpty ? nil : notes,
                notifyMinutesBefore: notifyMinutesBefore
            )
        }

        let store = ScheduleStore(context: context)
        do {
            try store.save(target, pair: pair)
        } catch {
            exportError = error.localizedDescription
            return
        }

        if exportToCalendar {
            Task {
                do {
                    let id = try await CalendarExporter.export(target)
                    target.exportedToCalendarID = id
                    try store.save(target, pair: pair)
                } catch {
                    exportError = "Calendar export failed: \(error.localizedDescription)"
                }
            }
        }

        dismiss()
    }

    private func reminderLabel(_ minutes: Int?) -> String {
        switch minutes {
        case nil: "None"
        case 0: "At start"
        case let m?: "\(m) min before"
        }
    }
}
