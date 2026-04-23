import Foundation
import Combine
import SwiftUI

enum TimerMode: Equatable {
    case idle
    case walking(startedAt: Date, durationSec: TimeInterval)
}

@MainActor
final class AppState: ObservableObject {
    @Published var mode: TimerMode = .idle
    @Published var nextReminderAt: Date? = nil
    @Published var hasPendingReminder: Bool = false
    @Published var now: Date = Date()
    @Published var notificationsAuthorized: Bool = true

    let settings: AppSettings
    let history: StepHistory
    let notifications: NotificationManager

    private var tickCancellable: AnyCancellable?
    private var settingsCancellable: AnyCancellable?
    private var midnightTimer: Timer?
    private var lastTodayKey: String = ""

    init(settings: AppSettings, history: StepHistory, notifications: NotificationManager = NotificationManager()) {
        self.settings = settings
        self.history = history
        self.notifications = notifications
        self.lastTodayKey = history.todayKey

        notifications.handler = { [weak self] action in
            Task { @MainActor in self?.handleNotificationAction(action) }
        }

        Task { @MainActor in
            await notifications.configure()
            let granted = await notifications.requestAuth()
            self.notificationsAuthorized = granted
            self.rescheduleReminder()
        }

        tickCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                Task { @MainActor in self?.handleTick(now: date) }
            }

        settingsCancellable = settings.objectWillChange
            .sink { [weak self] _ in
                Task { @MainActor in self?.rescheduleReminder() }
            }

        scheduleMidnightRollover()
    }

    var goal: Int { settings.dailyGoal }
    var goalHit: Bool { history.today >= goal }

    // MARK: - Actions

    func startWalk() {
        hasPendingReminder = false
        let dur = TimeInterval(settings.walkDurationMinutes * 60)
        mode = .walking(startedAt: Date(), durationSec: dur)
        notifications.cancelReminder()
        nextReminderAt = nil
    }

    func endWalkManually() {
        finishWalk(playCompletionSound: false, manual: true)
    }

    func cancelWalk() {
        mode = .idle
        rescheduleReminder()
    }

    func dismissReminder() {
        hasPendingReminder = false
        rescheduleReminder()
    }

    func resetInterval() {
        rescheduleReminder()
    }

    func snooze(minutes: Int) {
        hasPendingReminder = false
        let at = Date().addingTimeInterval(TimeInterval(minutes * 60))
        scheduleReminder(at: at)
    }

    func skip() {
        hasPendingReminder = false
        rescheduleReminder()
    }

    // MARK: - Internal

    private func handleTick(now: Date) {
        self.now = now

        if history.todayKey != lastTodayKey {
            lastTodayKey = history.todayKey
            rescheduleReminder()
        }

        // UNCalendarNotificationTrigger is one-shot; once its fire time has passed,
        // arm the next reminder so intervals keep repeating even if the user
        // ignores the banner.
        if case .idle = mode, let next = nextReminderAt, now.timeIntervalSince(next) >= 5 {
            rescheduleReminder()
        }

        if case .walking(let startedAt, let dur) = mode, now.timeIntervalSince(startedAt) >= dur {
            finishWalk(playCompletionSound: true, manual: false)
        }
    }

    private func finishWalk(playCompletionSound: Bool, manual: Bool) {
        guard case .walking(let startedAt, let dur) = mode else { return }
        let elapsed = Date().timeIntervalSince(startedAt)
        let steps = StepEstimator.proRatedSteps(elapsedSeconds: elapsed, fullDurationSeconds: dur, pace: settings.pace)
        history.add(steps)
        mode = .idle

        if playCompletionSound {
            notifications.postWalkDone(stepsAdded: steps)
        }

        if goalHit {
            notifications.postGoalHit(goal: goal)
            notifications.cancelReminder()
            nextReminderAt = nil
        } else {
            rescheduleReminder()
        }
    }

    private func handleNotificationAction(_ action: NotificationAction) {
        switch action {
        case .startWalk:
            startWalk()
        case .snooze:
            snooze(minutes: 10)
        case .skip:
            skip()
        case .openApp:
            hasPendingReminder = true
        }
    }

    func rescheduleReminder() {
        guard !goalHit else {
            notifications.cancelReminder()
            nextReminderAt = nil
            return
        }
        if case .walking = mode {
            notifications.cancelReminder()
            nextReminderAt = nil
            return
        }
        let next = ReminderScheduler.nextReminderDate(
            from: Date(),
            interval: TimeInterval(settings.intervalMinutes * 60),
            activeStartHour: settings.activeStartHour,
            activeStartMinute: settings.activeStartMinute,
            activeEndHour: settings.activeEndHour,
            activeEndMinute: settings.activeEndMinute,
            activeDays: settings.activeDays
        )
        scheduleReminder(at: next)
    }

    private func scheduleReminder(at date: Date?) {
        nextReminderAt = date
        if let date {
            let body = "\(history.today.formatted()) steps today, goal \(goal.formatted())"
            notifications.scheduleReminder(at: date,
                                           title: "Walk time",
                                           body: body,
                                           sound: settings.soundOnNotification)
        } else {
            notifications.cancelReminder()
        }
    }

    private func scheduleMidnightRollover() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        guard let next = cal.nextDate(after: Date(),
                                      matching: DateComponents(hour: 0, minute: 0, second: 5),
                                      matchingPolicy: .nextTime) else { return }
        let interval = next.timeIntervalSinceNow
        midnightTimer?.invalidate()
        midnightTimer = Timer.scheduledTimer(withTimeInterval: max(60, interval), repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.rescheduleReminder()
                self?.scheduleMidnightRollover()
            }
        }
    }
}
