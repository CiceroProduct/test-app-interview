import Foundation
import AppKit
import ApplicationServices

final class PermissionsManager: ObservableObject {
    @Published var hasAccessibility: Bool
    @Published var hasScreenRecording: Bool

    private var refreshTimer: Timer?

    init() {
        self.hasAccessibility = AXIsProcessTrusted()
        self.hasScreenRecording = CGPreflightScreenCaptureAccess()

        refreshTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.refreshScreenRecording()
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }

    private func refreshScreenRecording() {
        let granted = CGPreflightScreenCaptureAccess()
        if granted != hasScreenRecording {
            hasScreenRecording = granted
        }
    }

    func openAccessibilitySettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) else { return }
        NSWorkspace.shared.open(url)
    }

    func openScreenRecordingSettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
        ) else { return }
        NSWorkspace.shared.open(url)
    }
}
