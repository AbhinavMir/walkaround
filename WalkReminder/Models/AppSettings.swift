import Foundation
import Combine

enum Pace: String, CaseIterable, Codable, Identifiable {
    case slow, normal, brisk
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .slow: return "Slow"
        case .normal: return "Normal"
        case .brisk: return "Brisk"
        }
    }
    var stepsPerMinute: Int {
        switch self {
        case .slow: return 70
        case .normal: return 100
        case .brisk: return 120
        }
    }
}

enum Weekday: Int, CaseIterable, Codable, Identifiable {
    case sun = 1, mon, tue, wed, thu, fri, sat
    var id: Int { rawValue }
    var short: String {
        switch self {
        case .sun: return "S"
        case .mon: return "M"
        case .tue: return "T"
        case .wed: return "W"
        case .thu: return "T"
        case .fri: return "F"
        case .sat: return "S"
        }
    }
    var displayName: String {
        switch self {
        case .sun: return "Sunday"
        case .mon: return "Monday"
        case .tue: return "Tuesday"
        case .wed: return "Wednesday"
        case .thu: return "Thursday"
        case .fri: return "Friday"
        case .sat: return "Saturday"
        }
    }
}

final class AppSettings: ObservableObject {
    @Published var heightInches: Int { didSet { UserDefaults.standard.set(heightInches, forKey: K.heightInches) } }
    @Published var weightPounds: Int { didSet { UserDefaults.standard.set(weightPounds, forKey: K.weightPounds) } }
    @Published var dailyGoal: Int { didSet { UserDefaults.standard.set(dailyGoal, forKey: K.dailyGoal) } }
    @Published var intervalMinutes: Int { didSet { UserDefaults.standard.set(intervalMinutes, forKey: K.intervalMinutes) } }
    @Published var walkDurationMinutes: Int { didSet { UserDefaults.standard.set(walkDurationMinutes, forKey: K.walkDurationMinutes) } }
    @Published var pace: Pace { didSet { UserDefaults.standard.set(pace.rawValue, forKey: K.pace) } }
    @Published var activeStartHour: Int { didSet { UserDefaults.standard.set(activeStartHour, forKey: K.activeStartHour) } }
    @Published var activeStartMinute: Int { didSet { UserDefaults.standard.set(activeStartMinute, forKey: K.activeStartMinute) } }
    @Published var activeEndHour: Int { didSet { UserDefaults.standard.set(activeEndHour, forKey: K.activeEndHour) } }
    @Published var activeEndMinute: Int { didSet { UserDefaults.standard.set(activeEndMinute, forKey: K.activeEndMinute) } }
    @Published var activeDaysRaw: [Int] { didSet { UserDefaults.standard.set(activeDaysRaw, forKey: K.activeDays) } }
    @Published var soundOnNotification: Bool { didSet { UserDefaults.standard.set(soundOnNotification, forKey: K.sound) } }
    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: K.launchAtLogin)
            LaunchAtLogin.set(launchAtLogin)
        }
    }

    private enum K {
        static let heightInches = "heightInches"
        static let weightPounds = "weightPounds"
        static let dailyGoal = "dailyGoal"
        static let intervalMinutes = "intervalMinutes"
        static let walkDurationMinutes = "walkDurationMinutes"
        static let pace = "pace"
        static let activeStartHour = "activeStartHour"
        static let activeStartMinute = "activeStartMinute"
        static let activeEndHour = "activeEndHour"
        static let activeEndMinute = "activeEndMinute"
        static let activeDays = "activeDays"
        static let sound = "soundOnNotification"
        static let launchAtLogin = "launchAtLogin"
    }

    init() {
        let d = UserDefaults.standard
        self.heightInches = d.object(forKey: K.heightInches) as? Int ?? 74
        self.weightPounds = d.object(forKey: K.weightPounds) as? Int ?? 0
        self.dailyGoal = d.object(forKey: K.dailyGoal) as? Int ?? 10_000
        self.intervalMinutes = d.object(forKey: K.intervalMinutes) as? Int ?? 30
        self.walkDurationMinutes = d.object(forKey: K.walkDurationMinutes) as? Int ?? 5
        let paceRaw = d.string(forKey: K.pace) ?? Pace.slow.rawValue
        self.pace = Pace(rawValue: paceRaw) ?? .slow
        self.activeStartHour = d.object(forKey: K.activeStartHour) as? Int ?? 8
        self.activeStartMinute = d.object(forKey: K.activeStartMinute) as? Int ?? 0
        self.activeEndHour = d.object(forKey: K.activeEndHour) as? Int ?? 18
        self.activeEndMinute = d.object(forKey: K.activeEndMinute) as? Int ?? 0
        self.activeDaysRaw = d.array(forKey: K.activeDays) as? [Int] ?? Weekday.allCases.map(\.rawValue)
        self.soundOnNotification = d.object(forKey: K.sound) as? Bool ?? true
        self.launchAtLogin = d.object(forKey: K.launchAtLogin) as? Bool ?? false
    }

    var activeDays: Set<Weekday> {
        get { Set(activeDaysRaw.compactMap { Weekday(rawValue: $0) }) }
        set { activeDaysRaw = newValue.map(\.rawValue).sorted() }
    }
}
