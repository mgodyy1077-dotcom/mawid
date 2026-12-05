import Foundation
import UserNotifications

/// Schedules local reminders at 9:00 on an event's day. Nothing leaves the device.
enum NotificationManager {
    /// Returns true when the app may post notifications, asking the user the first time.
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        }
    }

    static func schedule(_ event: Event) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [event.id.uuidString])
        guard event.remind else { return }

        let calendar = Calendar.current
        let target = event.targetDate()
        var parts = event.repeatsYearly
            ? calendar.dateComponents([.month, .day], from: target)
            : calendar.dateComponents([.year, .month, .day], from: target)
        parts.hour = 9
        parts.minute = 0

        if !event.repeatsYearly, let fireDate = calendar.date(from: parts), fireDate <= Date() {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = event.title
        content.body = NSLocalizedString("notification_body", comment: "")
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: event.repeatsYearly)
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        center.add(request) { _ in }
    }

    static func cancel(ids: [UUID]) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ids.map(\.uuidString))
    }
}
