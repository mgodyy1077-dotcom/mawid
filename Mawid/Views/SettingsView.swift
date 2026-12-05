import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: EventStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmingDeleteAll = false

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("About") {
                    LabeledContent("Version", value: version)
                }

                Section("Privacy") {
                    Text("privacy_body")
                        .font(.callout)
                        .padding(.vertical, 4)
                }

                if !store.events.isEmpty {
                    Section {
                        Button("Delete All Events", role: .destructive) {
                            confirmingDeleteAll = true
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("doneButton")
                }
            }
            .confirmationDialog("Delete All Events", isPresented: $confirmingDeleteAll, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { store.deleteAll() }
            } message: {
                Text("All your events will be permanently deleted from this device.")
            }
        }
    }
}
