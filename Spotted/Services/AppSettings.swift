import Foundation
import Observation

/// App-wide settings, injected through the environment.
@Observable
final class AppSettings {
    var hasAPIKey: Bool

    init() {
        hasAPIKey = Keychain.apiKey() != nil
    }

    func setAPIKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            clearAPIKey()
            return
        }
        Keychain.saveAPIKey(trimmed)
        hasAPIKey = true
    }

    func clearAPIKey() {
        Keychain.deleteAPIKey()
        hasAPIKey = false
    }
}
