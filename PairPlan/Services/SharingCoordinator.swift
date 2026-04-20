import Foundation
import CloudKit
import SwiftUI

/// Manages the CKShare lifecycle: creating an invite, presenting the system
/// share sheet, and accepting incoming shares via NSUserActivity.
///
/// Note: SwiftData's CloudKit backing handles the underlying record sync.
/// This object coordinates the user-facing pairing flow only.
@MainActor
final class SharingCoordinator: ObservableObject {
    @Published var pendingShare: CKShare?
    @Published var lastError: String?

    private let containerID = "iCloud.com.example.pairplan"
    private lazy var container = CKContainer(identifier: containerID)

    /// Creates (or fetches) the share for the user's pair zone and stores it
    /// in `pendingShare` so the UI can present a share sheet.
    func startInvite(pairName: String) {
        Task {
            do {
                let share = try await fetchOrCreateShare(pairName: pairName)
                self.pendingShare = share
            } catch {
                self.lastError = error.localizedDescription
            }
        }
    }

    /// Called from `onContinueUserActivity` when the recipient taps an invite.
    func handleAcceptedShare(from activity: NSUserActivity) {
        guard let metadata = activity.userInfo?[CKShare.Metadata.activityType] as? CKShare.Metadata
        else { return }
        Task {
            do {
                _ = try await container.accept(metadata)
            } catch {
                self.lastError = error.localizedDescription
            }
        }
    }

    private func fetchOrCreateShare(pairName: String) async throws -> CKShare {
        // Look up an existing share record in the private database first.
        let query = CKQuery(recordType: "cloudkit.share", predicate: NSPredicate(value: true))
        let result = try? await container.privateCloudDatabase.records(matching: query, resultsLimit: 1)
        if let record = result?.matchResults.first?.1, case let .success(rec) = record, let share = rec as? CKShare {
            return share
        }

        // Otherwise create a placeholder root record + new share.
        let root = CKRecord(recordType: "Pair")
        root["name"] = pairName as CKRecordValue
        let share = CKShare(rootRecord: root)
        share[CKShare.SystemFieldKey.title] = "PairPlan: \(pairName)" as CKRecordValue
        share.publicPermission = .none

        _ = try await container.privateCloudDatabase.modifyRecords(
            saving: [root, share],
            deleting: []
        )
        return share
    }
}
