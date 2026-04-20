import SwiftUI
import SwiftData

struct SettingsView: View {
    @Bindable var pair: Pair
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var sharing: SharingCoordinator
    @State private var showShareSheet = false
    @State private var confirmUnpair = false

    var body: some View {
        Form {
            Section("Pair") {
                TextField("Pair name", text: $pair.name)
                Button {
                    sharing.startInvite(pairName: pair.name)
                } label: {
                    Label("Invite or re-share", systemImage: "square.and.arrow.up")
                }
            }

            Section("About") {
                LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0")
                Link("Privacy", destination: URL(string: "https://example.com/pairplan/privacy")!)
            }

            Section {
                Button(role: .destructive) {
                    confirmUnpair = true
                } label: {
                    Label("Unpair", systemImage: "person.2.slash")
                }
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showShareSheet) {
            if let share = sharing.pendingShare {
                CloudShareSheet(share: share)
            }
        }
        .onChange(of: sharing.pendingShare?.recordID) { _, new in
            showShareSheet = new != nil
        }
        .alert("Unpair?", isPresented: $confirmUnpair) {
            Button("Unpair", role: .destructive, action: unpair)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the pair from this device. Events stored in iCloud are not deleted automatically.")
        }
    }

    private func unpair() {
        context.delete(pair)
        try? context.save()
    }
}
