import SwiftUI
import SwiftData
import CloudKit
import PairPlanShared

@main
struct PairPlanApp: App {
    let container: ModelContainer
    @StateObject private var sharing = SharingCoordinator()

    init() {
        do {
            let schema = Schema([Event.self, Pair.self])
            let config = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .private("iCloud.com.example.pairplan")
            )
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(sharing)
                .onContinueUserActivity(CKShare.Metadata.activityType) { activity in
                    sharing.handleAcceptedShare(from: activity)
                }
                .task {
                    await NotificationScheduler.requestAuthorizationIfNeeded()
                }
        }
        .modelContainer(container)
    }
}
