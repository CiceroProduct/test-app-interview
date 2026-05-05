import SwiftUI
import AppKit

struct ContentView: View {
    @EnvironmentObject var store: SessionStore
    @EnvironmentObject var monitor: ActivityMonitor
    @EnvironmentObject var permissions: PermissionsManager
    @EnvironmentObject var screenshots: ScreenshotService
    @State private var showSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            if !permissions.hasAccessibility || !permissions.hasScreenRecording {
                permissionsBanner
                Divider()
            }
            timeline
            Divider()
            footer
        }
        .frame(width: 360, height: 480)
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(store)
                .environmentObject(permissions)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("FocusLog")
                    .font(.headline)
                Text(monitor.isRunning ? "Tracking \(monitor.currentApp)" : "Paused")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Toggle("", isOn: trackingBinding)
                .toggleStyle(.switch)
                .labelsHidden()
        }
        .padding(12)
    }

    private var trackingBinding: Binding<Bool> {
        Binding(
            get: { monitor.isRunning },
            set: { newValue in
                if newValue {
                    monitor.start()
                    if permissions.hasScreenRecording {
                        screenshots.start()
                    }
                } else {
                    monitor.stop()
                    screenshots.stop()
                }
            }
        )
    }

    private var permissionsBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !permissions.hasAccessibility {
                bannerRow(text: "Accessibility access required") {
                    permissions.openAccessibilitySettings()
                }
            }
            if !permissions.hasScreenRecording {
                bannerRow(text: "Screen recording access required") {
                    permissions.openScreenRecordingSettings()
                }
            }
        }
        .padding(12)
        .background(Color.yellow.opacity(0.12))
    }

    private func bannerRow(text: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(text)
                .font(.caption)
            Spacer()
            Button("Open Settings", action: action)
                .buttonStyle(.borderless)
                .font(.caption)
        }
    }

    private var timeline: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                let today = store.samples(on: Date())
                if today.isEmpty {
                    emptyState
                } else {
                    let groups = Dictionary(grouping: today) { sample in
                        Calendar.current.component(.hour, from: sample.timestamp)
                    }
                    ForEach(groups.keys.sorted(), id: \.self) { hour in
                        Section {
                            ForEach(groups[hour] ?? []) { sample in
                                row(sample)
                            }
                        } header: {
                            Text("\(hour):00 - \(hour + 1):00")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(NSColor.windowBackgroundColor))
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text("No activity yet today")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 240)
    }

    private func row(_ sample: ActivitySample) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(timeFormatter.string(from: sample.timestamp))
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(sample.appName)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
                if !sample.windowTitle.isEmpty {
                    Text(sample.windowTitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            Text(durationString(sample.duration))
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var footer: some View {
        HStack {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gear")
            }
            .buttonStyle(.borderless)
            Spacer()
            Text("\(store.samples(on: Date()).count) samples today")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                NSApp.terminate(nil)
            } label: {
                Image(systemName: "power")
            }
            .buttonStyle(.borderless)
        }
        .padding(8)
    }

    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }

    private func durationString(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        if total < 60 { return "\(total)s" }
        let minutes = total / 60
        let remainingSeconds = total % 60
        if minutes < 60 { return "\(minutes)m \(remainingSeconds)s" }
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        return "\(hours)h \(remainingMinutes)m"
    }
}
