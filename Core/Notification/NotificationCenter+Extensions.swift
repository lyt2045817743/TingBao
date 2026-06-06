import Foundation
import UserNotifications

enum NotificationCategory: String {
    case shoppingReminder
    case tripReminder
    case generalReminder
}

enum NotificationManager {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }
    
    static func schedule(
        title: String,
        body: String,
        date: Date,
        category: NotificationCategory = .generalReminder,
        identifier: String = UUID().uuidString
    ) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        try? await UNUserNotificationCenter.current().add(request)
    }
    
    static func cancel(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
