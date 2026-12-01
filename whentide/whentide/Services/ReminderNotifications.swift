import Foundation
import UserNotifications

@MainActor
protocol ReminderScheduling {
    func schedule(_ reminder: TideReminder) async throws
    func remove(id: UUID)
}

@MainActor
final class ReminderNotifications: NSObject, ReminderScheduling, UNUserNotificationCenterDelegate {
    static let shared = ReminderNotifications()
    private let center = UNUserNotificationCenter.current()

    private override init() {
        super.init()
        center.delegate = self
    }

    func schedule(_ reminder: TideReminder) async throws {
        let granted = try await center.requestAuthorization(options: [.alert, .sound])
        guard granted else { throw TideError.notificationsDenied }
        guard reminder.date > Date() else { throw TideError.pastReminder }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.city + " · " + reminder.date.formatted(
            Date.FormatStyle(date: .abbreviated, time: .shortened, timeZone: reminder.timeZone)
        )
        content.sound = .default

        // Preserve the chosen instant even if the Mac subsequently changes
        // time zones, or the same local hour occurs twice at the end of DST.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: reminder.date)
        components.calendar = calendar
        components.timeZone = .gmt
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
        try await center.add(request)
    }

    func remove(id: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [id.uuidString])
        center.removeDeliveredNotifications(withIdentifiers: [id.uuidString])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
