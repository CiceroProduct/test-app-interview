import Foundation

struct ActivitySample: Identifiable, Codable, Equatable {
    let id: UUID
    let appName: String
    let windowTitle: String
    let timestamp: Date
    let duration: TimeInterval

    init(
        id: UUID = UUID(),
        appName: String,
        windowTitle: String,
        timestamp: Date,
        duration: TimeInterval
    ) {
        self.id = id
        self.appName = appName
        self.windowTitle = windowTitle
        self.timestamp = timestamp
        self.duration = duration
    }
}
