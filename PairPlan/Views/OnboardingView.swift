import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var sharing: SharingCoordinator
    @State private var pairName: String = ""
    @State private var showShareSheet = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "person.2.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("PairPlan")
                .font(.largeTitle.bold())
            Text("Share schedules with one other person.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Name your pair")
                    .font(.subheadline.weight(.medium))
                TextField("e.g. Me & Alex", text: $pairName)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)

            Button {
                createPairAndInvite()
            } label: {
                Label("Invite partner", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(pairName.trimmingCharacters(in: .whitespaces).isEmpty)
            .padding(.horizontal)

            Text("Already received an invite? Open it from Messages.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
        .sheet(isPresented: $showShareSheet) {
            if let share = sharing.pendingShare {
                CloudShareSheet(share: share)
            }
        }
        .onChange(of: sharing.pendingShare?.recordID) { _, new in
            showShareSheet = new != nil
        }
    }

    private func createPairAndInvite() {
        let trimmed = pairName.trimmingCharacters(in: .whitespaces)
        let pair = Pair(name: trimmed)
        context.insert(pair)
        try? context.save()
        sharing.startInvite(pairName: trimmed)
    }
}
