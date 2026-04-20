import Foundation

/// Snapshot of pair state that the app writes after every save and the widget
/// reads from the shared App Group container. Keeps the widget free of any
/// SwiftData / CloudKit dependencies.
public struct WidgetSnapshot: Codable, Sendable {
    public var pairName: String?
    public var events: [EventSnapshot]
    public var updatedAt: Date

    public init(pairName: String?, events: [EventSnapshot], updatedAt: Date) {
        self.pairName = pairName
        self.events = events
        self.updatedAt = updatedAt
    }

    public static let empty = WidgetSnapshot(pairName: nil, events: [], updatedAt: .distantPast)
}

public enum WidgetStore {
    private static let key = "PairPlan.widgetSnapshot.v1"

    public static func read() -> WidgetSnapshot {
        guard
            let data = AppGroup.sharedDefaults.data(forKey: key),
            let snapshot = try? JSONDecoder.iso.decode(WidgetSnapshot.self, from: data)
        else {
            return .empty
        }
        return snapshot
    }

    public static func write(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder.iso.encode(snapshot) else { return }
        AppGroup.sharedDefaults.set(data, forKey: key)
    }
}

extension JSONDecoder {
    static let iso: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}

extension JSONEncoder {
    static let iso: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()
}
