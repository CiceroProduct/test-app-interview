import SwiftUI

@main
struct FocusLogApp: App {
    @StateObject private var store: SessionStore
    @StateObject private var permissions = PermissionsManager()
    @StateObject private var monitor: ActivityMonitor
    @StateObject private var screenshots = ScreenshotService()

    init() {
        let store = SessionStore()
        _store = StateObject(wrappedValue: store)
        _monitor = StateObject(wrappedValue: ActivityMonitor(store: store))
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(store)
                .environmentObject(monitor)
                .environmentObject(permissions)
                .environmentObject(screenshots)
        } label: {
            Image(systemName: monitor.isRunning ? "circle.fill" : "circle")
        }
        .menuBarExtraStyle(.window)
    }
}
