import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            GeneralSettingsTab()
                .tabItem { Label("General", systemImage: "gearshape") }

            ScheduleSettingsTab()
                .tabItem { Label("Schedule", systemImage: "calendar.badge.clock") }

            YouSettingsTab()
                .tabItem { Label("You", systemImage: "person.crop.circle") }
        }
        .frame(width: 460, height: 380)
    }
}

// MARK: - General

private struct GeneralSettingsTab: View {
    @EnvironmentObject var settings: AppSettings

    private let presetGoals = [7_000, 10_000, 15_000, 20_000]

    var body: some View {
        Form {
            Section("Daily goal") {
                Picker("Preset", selection: $settings.dailyGoal) {
                    ForEach(presetGoals, id: \.self) { g in
                        Text(g.formatted()).tag(g)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text("Custom")
                    TextField("Steps", value: $settings.dailyGoal, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 120)
                    Text("steps/day")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Timer") {
                Picker("Reminder interval", selection: $settings.intervalMinutes) {
                    Text("15 min").tag(15)
                    Text("20 min").tag(20)
                    Text("30 min").tag(30)
                    Text("45 min").tag(45)
                    Text("60 min").tag(60)
                }

                Picker("Walk duration", selection: $settings.walkDurationMinutes) {
                    Text("3 min").tag(3)
                    Text("5 min").tag(5)
                    Text("10 min").tag(10)
                }
            }

            Section {
                Toggle("Sound on notification", isOn: $settings.soundOnNotification)
                Toggle("Launch at login", isOn: $settings.launchAtLogin)
            }
        }
        .padding(20)
    }
}

// MARK: - Schedule

private struct ScheduleSettingsTab: View {
    @EnvironmentObject var settings: AppSettings

    var body: some View {
        Form {
            Section("Active hours") {
                HStack {
                    Text("Start").frame(width: 80, alignment: .leading)
                    TimePicker(hour: $settings.activeStartHour, minute: $settings.activeStartMinute)
                    Spacer()
                }
                HStack {
                    Text("End").frame(width: 80, alignment: .leading)
                    TimePicker(hour: $settings.activeEndHour, minute: $settings.activeEndMinute)
                    Spacer()
                }
            }
            Section("Active days") {
                WeekdayPicker(selection: Binding(
                    get: { settings.activeDays },
                    set: { settings.activeDays = $0 }
                ))
            }
        }
        .padding(20)
    }
}

private struct TimePicker: View {
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 4) {
            Picker("", selection: $hour) {
                ForEach(0..<24, id: \.self) { h in
                    Text(String(format: "%02d", h)).tag(h)
                }
            }
            .labelsHidden()
            .frame(width: 70)

            Text(":")

            Picker("", selection: $minute) {
                ForEach([0, 15, 30, 45], id: \.self) { m in
                    Text(String(format: "%02d", m)).tag(m)
                }
            }
            .labelsHidden()
            .frame(width: 70)
        }
    }
}

private struct WeekdayPicker: View {
    @Binding var selection: Set<Weekday>

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Weekday.allCases) { day in
                Toggle(isOn: Binding(
                    get: { selection.contains(day) },
                    set: { isOn in
                        if isOn { selection.insert(day) } else { selection.remove(day) }
                    }
                )) {
                    Text(day.short)
                        .font(.callout.bold())
                        .frame(width: 28, height: 28)
                }
                .toggleStyle(.button)
                .help(day.displayName)
            }
        }
    }
}

// MARK: - You

private struct YouSettingsTab: View {
    @EnvironmentObject var settings: AppSettings

    var body: some View {
        Form {
            Section("Height") {
                HStack {
                    Picker("Feet", selection: Binding(
                        get: { settings.heightInches / 12 },
                        set: { newFeet in
                            let inches = settings.heightInches % 12
                            settings.heightInches = newFeet * 12 + inches
                        }
                    )) {
                        ForEach(4...7, id: \.self) { Text("\($0) ft").tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 90)

                    Picker("Inches", selection: Binding(
                        get: { settings.heightInches % 12 },
                        set: { newIn in
                            let feet = settings.heightInches / 12
                            settings.heightInches = feet * 12 + newIn
                        }
                    )) {
                        ForEach(0..<12, id: \.self) { Text("\($0) in").tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 90)
                }
            }

            Section("Weight (optional)") {
                HStack {
                    TextField("Pounds", value: $settings.weightPounds, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 120)
                    Text("lb")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Pace") {
                Picker("Pace", selection: $settings.pace) {
                    ForEach(Pace.allCases) { p in
                        Text(p.displayName).tag(p)
                    }
                }
                .pickerStyle(.segmented)

                Text(StepEstimator.summary(
                    heightInches: settings.heightInches,
                    pace: settings.pace,
                    walkMinutes: settings.walkDurationMinutes
                ))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
    }
}
