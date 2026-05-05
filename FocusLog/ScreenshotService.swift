import Foundation
import AppKit
import ScreenCaptureKit
import Combine

final class ScreenshotService: ObservableObject {
    @Published private(set) var isCapturing = false
    @Published private(set) var lastCaptureDate: Date?
    @Published private(set) var captureCount = 0

    // TODO: cap this eventually
    private var thumbnails: [NSImage] = []

    private var captureTask: Task<Void, Never>?

    func start() {
        guard !isCapturing else { return }
        isCapturing = true
        captureTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                do {
                    try await self.captureOnce()
                } catch {
                    NSLog("FocusLog: capture failed: \(error.localizedDescription)")
                }
                try? await Task.sleep(nanoseconds: 60_000_000_000)
            }
        }
    }

    func stop() {
        captureTask?.cancel()
        captureTask = nil
        isCapturing = false
    }

    private func captureOnce() async throws {
        let content = try await SCShareableContent.current
        guard let display = content.displays.first else { return }

        let filter = SCContentFilter(display: display, excludingWindows: [])
        let config = SCStreamConfiguration()
        config.width = display.width / 2
        config.height = display.height / 2
        config.showsCursor = false

        let cgImage = try await SCScreenshotManager.captureImage(
            contentFilter: filter,
            configuration: config
        )
        let nsImage = NSImage(
            cgImage: cgImage,
            size: NSSize(width: cgImage.width, height: cgImage.height)
        )

        thumbnails.append(nsImage)

        await MainActor.run {
            self.lastCaptureDate = Date()
            self.captureCount += 1
        }
    }
}
