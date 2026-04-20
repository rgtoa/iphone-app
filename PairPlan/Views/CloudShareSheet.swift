import SwiftUI
import CloudKit
import UIKit

/// Wraps `UICloudSharingController` so SwiftUI can present a CKShare invite.
struct CloudShareSheet: UIViewControllerRepresentable {
    let share: CKShare

    func makeUIViewController(context: Context) -> UICloudSharingController {
        let controller = UICloudSharingController(share: share, container: CKContainer(identifier: "iCloud.com.example.pairplan"))
        controller.availablePermissions = [.allowReadWrite, .allowPrivate]
        return controller
    }

    func updateUIViewController(_ uiViewController: UICloudSharingController, context: Context) {}
}
