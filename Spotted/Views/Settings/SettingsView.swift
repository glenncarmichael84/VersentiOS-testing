import SwiftUI

struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var keyInput = ""

    private var trimmedKey: String {
        keyInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if settings.hasAPIKey {
                        Label("API key saved", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    }
                    SecureField(settings.hasAPIKey ? "Enter a new key to replace" : "sk-ant-…", text: $keyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Save key") {
                        settings.setAPIKey(trimmedKey)
                        keyInput = ""
                    }
                    .disabled(trimmedKey.isEmpty)
                    if settings.hasAPIKey {
                        Button("Remove key", role: .destructive) {
                            settings.clearAPIKey()
                            keyInput = ""
                        }
                    }
                } header: {
                    Text("Claude API key")
                } footer: {
                    Text("Used to identify cars and fetch facts. Stored only in this device's Keychain. Create a key at console.anthropic.com.")
                }

                Section("Storage") {
                    Label("Stored on this device", systemImage: "iphone")
                    Text("iCloud sync can be switched on later. It needs a paid Apple Developer Program membership.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(AppSettings())
}
