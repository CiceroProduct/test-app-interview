import Foundation
import AppKit
import ApplicationServices
import Combine

final class ActivityMonitor: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var currentApp: String = ""

    private weak var store: SessionStore?
    private var timer: Timer?
    private var sessionStart: Date = Date()

    init(store: SessionStore) {
        self.store = store
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        sessionStart = Date()
        currentApp = NSWorkspace.shared.frontmostApplication?.localizedName ?? ""

        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            self.poll()
        }
    }

    func stop() {
        guard isRunning else { return }
        flushCurrentSegment()
        isRunning = false
        currentApp = ""
        timer = nil
    }

    private func poll() {
        guard let frontApp = NSWorkspace.shared.frontmostApplication else { return }
        let name = frontApp.localizedName ?? "Unknown"
        if name != currentApp {
            flushCurrentSegment()
            currentApp = name
            sessionStart = Date()
        }
    }

    private func flushCurrentSegment() {
        guard !currentApp.isEmpty else { return }
        let title = frontWindowTitle() ?? ""
        let sample = ActivitySample(
            appName: currentApp,
            windowTitle: title,
            timestamp: sessionStart,
            duration: Date().timeIntervalSince(sessionStart)
        )
        store?.add(sample)
    }

    private func frontWindowTitle() -> String? {
        guard AXIsProcessTrusted() else { return nil }
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        let appElement = AXUIElementCreateApplication(app.processIdentifier)
        var focusedWindow: CFTypeRef?
        let windowResult = AXUIElementCopyAttributeValue(
            appElement,
            kAXFocusedWindowAttribute as CFString,
            &focusedWindow
        )
        guard windowResult == .success, let raw = focusedWindow else { return nil }
        let windowElement = raw as! AXUIElement
        var title: CFTypeRef?
        let titleResult = AXUIElementCopyAttributeValue(
            windowElement,
            kAXTitleAttribute as CFString,
            &title
        )
        guard titleResult == .success, let titleString = title as? String else { return nil }
        return titleString
    }
}
