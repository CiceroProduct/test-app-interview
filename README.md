# FocusLog

A tiny menu bar app I've been using to figure out where my time goes during the day. It logs which app is in the foreground every few seconds, takes a low-res screenshot of the primary display every minute, and shows the result as a per-hour timeline in the popover. Been running it on my own machine for a few weeks — sharing in case anyone else finds it useful.

## What it does

- Lives in the menu bar (no dock icon).
- Toggle tracking on/off from the popover.
- Logs `(app, window title, timestamp, duration)` for each focus session.
- Snapshots the screen every 60 seconds while tracking is on.
- Shows today's activity as a timeline grouped by hour.
- Settings sheet with permission status, sample count, "Export CSV…", "Clear all".

## Requirements

- macOS 14 (Sonoma) or later.
- Xcode 15 or later to build.

## Building

1. Open `FocusLog.xcodeproj` in Xcode.
2. Pick the `FocusLog` scheme.
3. Build & Run (⌘R).

The project is set to "Sign to Run Locally" so it builds without a developer team. If you want to run it outside Xcode, archive and copy the `.app` into `/Applications`.

## Permissions

Two TCC permissions are needed for the app to do anything useful:

### Accessibility

Used to read the title of the focused window of the foreground app. Without it, samples are still recorded but `windowTitle` will be empty.

Granting:

> System Settings → Privacy & Security → Accessibility → click `+` → add `FocusLog.app` → toggle on.

You'll need to do this manually — Apple doesn't let apps prompt for AX directly.

### Screen Recording

Used by `ScreenshotService` to take snapshots via `ScreenCaptureKit`.

Granting:

> System Settings → Privacy & Security → Screen Recording → toggle FocusLog on.

The first time the app tries to capture, the system will prompt. After that you can toggle it from System Settings.

## Storage

Samples are persisted as JSON to:

```
~/Library/Application Support/FocusLog/samples.json
```

Screenshots are kept in memory for the current session only (no disk persistence yet).

## Architecture

Nothing fancy:

- `FocusLogApp` — `@main`, holds the four `@StateObject`s, declares the `MenuBarExtra` scene.
- `SessionStore` — `ObservableObject` with `[ActivitySample]`, JSON persistence.
- `ActivityMonitor` — Timer-based polling of `NSWorkspace.frontmostApplication`, AX for window titles.
- `ScreenshotService` — `Task` loop that calls `SCScreenshotManager.captureImage` every 60s.
- `PermissionsManager` — wraps the two TCC checks and the URL handlers for System Settings.
- `ContentView` / `SettingsView` — SwiftUI popover and settings sheet.
- `Exporter` — CSV serialization.

## License

Personal use, no warranty, etc.
