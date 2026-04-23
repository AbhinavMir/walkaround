# WalkReminder

A macOS menu bar app that nudges you to take a 5-minute walk every 30 minutes during a configurable active window. Tracks estimated step count based on your height and walk pace. Goes quiet once you hit your daily goal.

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 15 or later

## Build & run

1. Open `WalkReminder.xcodeproj` in Xcode.
2. Select the `WalkReminder` scheme.
3. Run (`⌘R`).

The app appears in the menu bar (no Dock icon, by design). Grant notification permission on first launch.

## Configuration

- First launch opens the app in the menu bar. Click the figure-walking icon to open the popover.
- Open Settings (`⌘,` or the gear in the popover) for: daily goal, reminder interval, walk duration, pace, active hours, active days, height, launch-at-login.

## Project layout

```
WalkReminder/
├── WalkReminderApp.swift        @main App + MenuBarExtra
├── Models/                      AppSettings, AppState, StepEstimator, StepHistory
├── Views/                       MenuBarView, SettingsView, TimerView, Components/
├── Services/                    NotificationManager, ReminderScheduler, LaunchAtLogin
├── Assets.xcassets              App icon + accent color (placeholder)
├── Info.plist                   LSUIElement, category, etc.
└── WalkReminder.entitlements    App sandbox
```

## Notes before App Store submission

- `CODE_SIGN_IDENTITY` is set to `-` (ad-hoc) so local builds run without a developer account. Change to `Apple Development` / `Apple Distribution` and set a `DEVELOPMENT_TEAM` before distributing.
- Bundle identifier is `com.august.walkreminder` — change to your own reverse-DNS.
- App icon is a placeholder; add real icons to `WalkReminder/Assets.xcassets/AppIcon.appiconset/`.
- `LSUIElement` is `true` so the app runs as a menu bar agent (no Dock icon).
- Uses `UNUserNotificationCenter` with a `WALK_REMINDER` category exposing Start walk / Snooze / Skip actions.
- Step history is stored at `~/Library/Containers/com.august.walkreminder/Data/Library/Application Support/WalkReminder/history.json` (sandboxed).
