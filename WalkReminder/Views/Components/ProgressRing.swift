import SwiftUI

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 14
    var label: String? = nil

    private var clampedProgress: Double {
        min(1.0, max(0.0, progress))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(clampedProgress))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [Color.accentColor, Color.green]),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.4), value: clampedProgress)
            VStack(spacing: 2) {
                Text("\(Int(clampedProgress * 100))%")
                    .font(.title2.bold().monospacedDigit())
                if let label {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    ProgressRing(progress: 0.42, label: "of goal")
        .frame(width: 160, height: 160)
        .padding()
}
