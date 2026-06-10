import Foundation
import SwiftData

/// A photo attached to a `Car`. Image bytes are stored externally so the
/// SwiftData store stays small.
@Model
final class Photo {
    var id: UUID = UUID()
    var sortIndex: Int = 0

    @Attribute(.externalStorage) var imageData: Data?

    var car: Car?

    init(id: UUID = UUID(), sortIndex: Int = 0, imageData: Data? = nil) {
        self.id = id
        self.sortIndex = sortIndex
        self.imageData = imageData
    }
}
