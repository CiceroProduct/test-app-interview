import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var store: SessionStore
    @EnvironmentObject var permissions: PermissionsManager
    @Environment(\.dismiss) private var dismiss

    @State private var showExporter = false
    @State private var exportContent: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Settings")
                    .font(.title2.bold())
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }

            GroupBox("Permissions") {
                VStack(alignment: .leading, spacing: 8) {
                    permissionRow(
                        label: "Accessibility",
                        granted: permissions.hasAccessibility
                    ) {
                        permissions.openAccessibilitySettings()
                    }
                    permissionRow(
                        label: "Screen Recording",
                        granted: permissions.hasScreenRecording
                    ) {
                        permissions.openScreenRecordingSettings()
                    }
                }
                .padding(.vertical, 4)
            }

            GroupBox("Data") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(store.samples.count) samples stored")
                            .font(.callout)
                        Spacer()
                        Button("Export CSV…") {
                            exportContent = Exporter.toCSV(store.samples)
                            showExporter = true
                        }
                        .disabled(store.samples.isEmpty)
                    }
                    HStack {
                        Spacer()
                        Button("Clear all", role: .destructive) {
                            store.clear()
                        }
                        .disabled(store.samples.isEmpty)
                    }
                }
                .padding(.vertical, 4)
            }

            Spacer()
        }
        .padding(20)
        .frame(width: 420, height: 320)
        .fileExporter(
            isPresented: $showExporter,
            document: CSVDocument(text: exportContent),
            contentType: .commaSeparatedText,
            defaultFilename: "focuslog-\(todayString).csv"
        ) { _ in }
    }

    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private func permissionRow(
        label: String,
        granted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        HStack {
            Image(systemName: granted ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(granted ? .green : .orange)
            Text(label)
            Spacer()
            if !granted {
                Button("Grant…", action: action)
            }
        }
    }
}

struct CSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents,
           let string = String(data: data, encoding: .utf8) {
            text = string
        } else {
            text = ""
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
