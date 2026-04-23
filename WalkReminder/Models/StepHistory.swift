import Foundation
import Combine

@MainActor
final class StepHistory: ObservableObject {
    @Published private(set) var daily: [String: Int] = [:]

    private let fileURL: URL
    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        return c
    }()

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                .appendingPathComponent("WalkReminder", isDirectory: true)
            try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
            self.fileURL = support.appendingPathComponent("history.json")
        }
        load()
    }

    static func dayKey(for date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    var todayKey: String { Self.dayKey(for: Date(), calendar: calendar) }
    var today: Int { daily[todayKey] ?? 0 }

    func add(_ steps: Int) {
        guard steps > 0 else { return }
        daily[todayKey, default: 0] += steps
        prune()
        save()
    }

    func stepsForLastNDays(_ n: Int) -> [(date: String, steps: Int)] {
        daily.keys.sorted().suffix(n).map { ($0, daily[$0] ?? 0) }
    }

    private func prune() {
        let sortedKeys = daily.keys.sorted()
        if sortedKeys.count > 30 {
            let toRemove = sortedKeys.prefix(sortedKeys.count - 30)
            for k in toRemove { daily.removeValue(forKey: k) }
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else { return }
        daily = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(daily) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
