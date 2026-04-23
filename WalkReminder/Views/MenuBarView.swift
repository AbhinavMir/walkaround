import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var history: StepHistory
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(spacing: 14) {
            header

            Group {
                if case .walking(let startedAt, let dur) = appState.mode {
                    TimerView(startedAt: startedAt, duration: dur, now: appState.now)
                        .frame(width: 150, height: 150)
                } else {
                    ProgressRing(progress: dailyProgress, label: "of goal")
                        .frame(width: 150, height: 150)
                }
            }

            statusLine

            actions

            if !appState.notificationsAuthorized {
                notificationBanner
            }

            Divider().padding(.top, 2)

            HStack {
                Button {
                    openSettingsWindow()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .buttonStyle(.plain)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
                    .buttonStyle(.plain)
            }
            .foregroundStyle(.secondary)
            .font(.callout)
        }
        .padding(16)
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(spacing: 2) {
            Text(history.today.formatted(.number))
                .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
            Text("of \(settings.dailyGoal.formatted()) steps")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var statusLine: some View {
        if appState.goalHit {
            Label("Goal reached", systemImage: "checkmark.circle.fill")
                .font(.callout.bold())
                .foregroundStyle(.green)
        } else if case .walking = appState.mode {
            Text("Walk in progress")
                .font(.callout)
                .foregroundStyle(.secondary)
        } else if let next = appState.nextReminderAt {
            Text("Next reminder in \(countdownText(to: next))")
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
        } else {
            Text("No reminder scheduled")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if case .walking = appState.mode {
                Button {
                    appState.endWalkManually()
                } label: {
                    Label("Done", systemImage: "checkmark.circle")
                        .frame(maxWidth: .infinity)
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)

                Button("Cancel walk") { appState.cancelWalk() }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.bordered)
            } else {
                Button {
                    appState.startWalk()
                } label: {
                    Label("Start \(settings.walkDurationMinutes)-min walk", systemImage: "play.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)

                HStack(spacing: 8) {
                    if appState.hasPendingReminder {
                        Button("Dismiss") { appState.dismissReminder() }
                            .frame(maxWidth: .infinity)
                            .buttonStyle(.bordered)
                    }
                    Button("Reset interval") { appState.resetInterval() }
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.bordered)
                }
            }
        }
    }

    private var notificationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "bell.slash")
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("Notifications off")
                    .font(.caption.bold())
                Text("Enable in System Settings → Notifications → WalkReminder")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Open") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
                    NSWorkspace.shared.open(url)
                }
            }
            .buttonStyle(.link)
            .font(.caption)
        }
        .padding(8)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Helpers

    private var dailyProgress: Double {
        guard settings.dailyGoal > 0 else { return 0 }
        return Double(history.today) / Double(settings.dailyGoal)
    }

    private func countdownText(to date: Date) -> String {
        let remain = max(0, Int(date.timeIntervalSince(appState.now)))
        let h = remain / 3600
        let m = (remain % 3600) / 60
        let s = remain % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    private func openSettingsWindow() {
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
    }
}
