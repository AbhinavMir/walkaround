import SwiftUI

struct TimerRing: View {
    let startedAt: Date
    let duration: TimeInterval
    let now: Date
    var lineWidth: CGFloat = 14

    private var progress: Double {
        guard duration > 0 else { return 0 }
        return min(1.0, max(0, now.timeIntervalSince(startedAt) / duration))
    }

    private var remaining: TimeInterval {
        max(0, duration - now.timeIntervalSince(startedAt))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Text(timeText)
                    .font(.title.bold().monospacedDigit())
                Text("remaining")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var timeText: String {
        let r = Int(remaining.rounded(.up))
        return String(format: "%d:%02d", r / 60, r % 60)
    }
}

#Preview {
    TimerRing(startedAt: Date(), duration: 300, now: Date().addingTimeInterval(90))
        .frame(width: 160, height: 160)
        .padding()
}
