import Foundation

enum ReminderScheduler {
    /// Finds the next reminder time after `now`, respecting active hours/days and interval.
    static func nextReminderDate(
        from now: Date,
        interval: TimeInterval,
        activeStartHour: Int,
        activeStartMinute: Int,
        activeEndHour: Int,
        activeEndMinute: Int,
        activeDays: Set<Weekday>,
        calendar: Calendar = .current
    ) -> Date? {
        guard !activeDays.isEmpty, interval > 0 else { return nil }

        var candidate = now.addingTimeInterval(interval)
        for _ in 0..<21 {
            if isInActiveWindow(candidate,
                                startHour: activeStartHour, startMinute: activeStartMinute,
                                endHour: activeEndHour, endMinute: activeEndMinute,
                                activeDays: activeDays, calendar: calendar) {
                return candidate
            }
            guard let nextStart = nextActiveWindowStart(
                after: candidate,
                startHour: activeStartHour, startMinute: activeStartMinute,
                activeDays: activeDays, calendar: calendar
            ) else { return nil }
            candidate = nextStart
        }
        return nil
    }

    static func isInActiveWindow(_ date: Date,
                                 startHour: Int, startMinute: Int,
                                 endHour: Int, endMinute: Int,
                                 activeDays: Set<Weekday>,
                                 calendar: Calendar) -> Bool {
        let weekdayRaw = calendar.component(.weekday, from: date)
        guard let wd = Weekday(rawValue: weekdayRaw), activeDays.contains(wd) else { return false }
        let h = calendar.component(.hour, from: date)
        let m = calendar.component(.minute, from: date)
        let minutes = h * 60 + m
        let start = startHour * 60 + startMinute
        let end = endHour * 60 + endMinute
        if start <= end {
            return minutes >= start && minutes < end
        } else {
            return minutes >= start || minutes < end
        }
    }

    private static func nextActiveWindowStart(after date: Date,
                                              startHour: Int, startMinute: Int,
                                              activeDays: Set<Weekday>,
                                              calendar: Calendar) -> Date? {
        var searchDate = date
        for _ in 0..<14 {
            let comps = DateComponents(hour: startHour, minute: startMinute, second: 0)
            guard let candidate = calendar.nextDate(after: searchDate,
                                                    matching: comps,
                                                    matchingPolicy: .nextTime) else { return nil }
            let weekdayRaw = calendar.component(.weekday, from: candidate)
            if let wd = Weekday(rawValue: weekdayRaw), activeDays.contains(wd) {
                return candidate
            }
            searchDate = candidate
        }
        return nil
    }
}
