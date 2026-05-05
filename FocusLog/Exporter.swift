import Foundation

enum Exporter {
    static func toCSV(_ samples: [ActivitySample]) -> String {
        let formatter = ISO8601DateFormatter()
        var output = "timestamp,app,window,duration_seconds\n"
        for sample in samples {
            let timestamp = formatter.string(from: sample.timestamp)
            let duration = String(format: "%.0f", sample.duration)
            output += "\(timestamp),\(sample.appName),\(sample.windowTitle),\(duration)\n"
        }
        return output
    }
}
