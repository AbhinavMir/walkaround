import SwiftUI

struct TimerView: View {
    let startedAt: Date
    let duration: TimeInterval
    let now: Date

    var body: some View {
        TimerRing(startedAt: startedAt, duration: duration, now: now)
    }
}
