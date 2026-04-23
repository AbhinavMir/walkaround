import SwiftUI

@main
struct WalkReminderApp: App {
    @StateObject private var settings: AppSettings
    @StateObject private var history: StepHistory
    @StateObject private var appState: AppState

    init() {
        let s = AppSettings()
        let h = StepHistory()
        let a = AppState(settings: s, history: h)
        _settings = StateObject(wrappedValue: s)
        _history = StateObject(wrappedValue: h)
        _appState = StateObject(wrappedValue: a)
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
                .environmentObject(settings)
                .environmentObject(history)
                .frame(width: 320)
        } label: {
            MenuBarLabel()
                .environmentObject(appState)
                .environmentObject(history)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(settings)
                .environmentObject(appState)
        }
    }
}

private struct MenuBarLabel: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var history: StepHistory

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: appState.goalHit ? "checkmark.circle.fill" : "figure.walk")
            Text(labelText)
        }
    }

    private var labelText: String {
        if case .walking(let startedAt, let dur) = appState.mode {
            let remaining = max(0, dur - appState.now.timeIntervalSince(startedAt))
            let m = Int(remaining) / 60
            let s = Int(remaining) % 60
            return String(format: "%d:%02d", m, s)
        }
        let count = history.today
        if count >= 1000 {
            return String(format: "%.1fk", Double(count) / 1000)
        }
        return "\(count)"
    }
}
