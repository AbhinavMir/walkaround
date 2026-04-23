import Foundation

enum StepEstimator {
    static func stepLengthInches(heightInches: Int) -> Double {
        Double(heightInches) * 0.414
    }

    static func estimatedSteps(durationMinutes: Double, pace: Pace) -> Int {
        let raw = Double(pace.stepsPerMinute) * durationMinutes
        return roundToNearest25(raw)
    }

    static func roundToNearest25(_ value: Double) -> Int {
        max(0, Int((value / 25.0).rounded() * 25))
    }

    static func proRatedSteps(elapsedSeconds: TimeInterval, fullDurationSeconds: TimeInterval, pace: Pace) -> Int {
        guard fullDurationSeconds > 0 else { return 0 }
        let fraction = min(1.0, max(0, elapsedSeconds) / fullDurationSeconds)
        let fullSteps = Double(pace.stepsPerMinute) * (fullDurationSeconds / 60.0)
        return roundToNearest25(fullSteps * fraction)
    }

    static func heightText(inches: Int) -> String {
        let feet = inches / 12
        let rem = inches % 12
        return "\(feet)'\(rem)\""
    }

    static func summary(heightInches: Int, pace: Pace, walkMinutes: Int) -> String {
        let steps = estimatedSteps(durationMinutes: Double(walkMinutes), pace: pace)
        return "Based on your height (\(heightText(inches: heightInches))) and \(pace.displayName.lowercased()) pace: ~\(steps.formatted()) steps per \(walkMinutes)-min walk"
    }
}
