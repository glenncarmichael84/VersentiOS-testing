import Foundation
import Observation

struct VehicleMake: Codable, Identifiable, Hashable {
    var name: String
    var models: [String]
    var id: String { name }
}

/// Loads the bundled `vehicles.json` and answers make / model lookups for the
/// cascading pickers. Falls back to an empty catalogue if the file is missing.
@Observable
final class VehicleCatalog {
    static let shared = VehicleCatalog()

    private(set) var makes: [VehicleMake] = []

    private init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "vehicles", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([VehicleMake].self, from: data) else {
            makes = []
            return
        }
        makes = decoded.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var makeNames: [String] { makes.map(\.name) }

    func models(for make: String?) -> [String] {
        guard let make,
              let entry = makes.first(where: { $0.name.caseInsensitiveCompare(make) == .orderedSame }) else {
            return []
        }
        return entry.models.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    /// Resolves a free-text make to the catalogue's canonical spelling, if known.
    func canonicalMake(_ make: String?) -> String? {
        guard let make else { return nil }
        return makes.first { $0.name.caseInsensitiveCompare(make) == .orderedSame }?.name
    }
}
