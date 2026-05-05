import Foundation
import Combine

final class SessionStore: ObservableObject {
    @Published private(set) var samples: [ActivitySample] = []

    private let storageURL: URL

    init() {
        let support = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first!
        let dir = support.appendingPathComponent("FocusLog", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.storageURL = dir.appendingPathComponent("samples.json")
        load()
    }

    func add(_ sample: ActivitySample) {
        samples.append(sample)
        save()
    }

    func clear() {
        samples.removeAll()
        save()
    }

    func samples(on date: Date) -> [ActivitySample] {
        let calendar = Calendar.current
        return samples.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
    }

    private func load() {
        guard let data = try? Data(contentsOf: storageURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([ActivitySample].self, from: data) {
            samples = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(samples) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }
}
