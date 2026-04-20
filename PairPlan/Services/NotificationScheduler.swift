import Foundation
import UserNotifications

enum NotificationScheduler {
    static func requestAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func reschedule(for event: Event) {
        cancel(for: event)
        guard let minutes = event.notifyMinutesBefore else { return }
        let fireDate = event.startDate.addingTimeInterval(-Double(minutes) * 60)
        guard fireDate > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = event.title
        content.body = body(for: event, minutesBefore: minutes)
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: identifier(for: event),
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    static func cancel(for event: Event) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier(for: event)])
    }

    private static func identifier(for event: Event) -> String {
        "pairplan.event.\(event.id.uuidString)"
    }

    private static func body(for event: Event, minutesBefore: Int) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let time = formatter.string(from: event.startDate)
        return "Starts at \(time) (in \(minutesBefore) min)"
    }
}
