import Foundation
import UserNotifications

enum NotificationAction {
    case startWalk
    case snooze
    case skip
    case openApp
}

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let reminderID = "walk-reminder"
    static let walkDoneID = "walk-done"
    static let goalHitID = "goal-hit"
    static let categoryID = "WALK_REMINDER"

    var handler: ((NotificationAction) -> Void)?

    override init() {
        super.init()
    }

    func configure() async {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        let start = UNNotificationAction(identifier: "START_WALK", title: "Start walk", options: [.foreground])
        let snooze = UNNotificationAction(identifier: "SNOOZE", title: "Snooze 10 min", options: [])
        let skip = UNNotificationAction(identifier: "SKIP", title: "Skip", options: [])
        let category = UNNotificationCategory(identifier: Self.categoryID,
                                              actions: [start, snooze, skip],
                                              intentIdentifiers: [],
                                              options: [])
        center.setNotificationCategories([category])
    }

    @discardableResult
    func requestAuth() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func authStatus() async -> UNAuthorizationStatus {
        await withCheckedContinuation { cont in
            UNUserNotificationCenter.current().getNotificationSettings { cont.resume(returning: $0.authorizationStatus) }
        }
    }

    func scheduleReminder(at date: Date, title: String, body: String, sound: Bool) {
        cancelReminder()
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.categoryIdentifier = Self.categoryID
        if sound { content.sound = .default }

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: Self.reminderID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error { NSLog("WalkReminder: schedule error \(error)") }
        }
    }

    func cancelReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.reminderID])
    }

    func postWalkDone(stepsAdded: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Walk done"
        content.body = stepsAdded > 0 ? "+\(stepsAdded.formatted()) steps added" : "Walk finished"
        content.sound = .default
        let request = UNNotificationRequest(identifier: Self.walkDoneID, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    func postGoalHit(goal: Int) {
        let content = UNMutableNotificationContent()
        content.title = "\(goal.formatted()) hit 🎉"
        content.body = "Goal reached for today. Nice."
        content.sound = .default
        let request = UNNotificationRequest(identifier: Self.goalHitID, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let action: NotificationAction
        switch response.actionIdentifier {
        case "START_WALK": action = .startWalk
        case "SNOOZE":     action = .snooze
        case "SKIP":       action = .skip
        default:           action = .openApp
        }
        DispatchQueue.main.async { [handler] in handler?(action) }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
