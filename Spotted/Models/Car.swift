import Foundation
import SwiftData

/// A single spotted car. Properties are optional / defaulted so the schema is
/// ready for CloudKit sync to be switched on later without a migration.
@Model
final class Car {
    var id: UUID = UUID()
    var capturedAt: Date = Date()

    // User-confirmed details (overridable in the editor).
    var make: String?
    var model: String?
    var year: Int?

    // Where it was spotted.
    var locationText: String?
    var latitude: Double?
    var longitude: Double?

    // What the AI suggested, kept alongside the confirmed values.
    var aiMake: String?
    var aiModel: String?
    var aiYear: Int?
    var aiConfidence: Double?

    var funFact: String?
    var notes: String?

    @Relationship(deleteRule: .cascade, inverse: \Photo.car)
    var photos: [Photo]? = []

    init(id: UUID = UUID(), capturedAt: Date = Date()) {
        self.id = id
        self.capturedAt = capturedAt
    }

    var orderedPhotos: [Photo] {
        (photos ?? []).sorted { $0.sortIndex < $1.sortIndex }
    }

    var displayMake: String {
        if let make, !make.isEmpty { return make }
        return "Unknown make"
    }

    /// "Model · 2014" style subtitle, omitting whatever isn't known.
    var subtitle: String {
        var parts: [String] = []
        if let model, !model.isEmpty { parts.append(model) }
        if let year { parts.append(String(year)) }
        return parts.joined(separator: " · ")
    }

    var hasCoordinate: Bool { latitude != nil && longitude != nil }
}
