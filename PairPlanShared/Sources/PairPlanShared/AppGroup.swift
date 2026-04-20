import Foundation

public enum AppGroup {
    public static let identifier = "group.com.example.pairplan"

    public static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}
