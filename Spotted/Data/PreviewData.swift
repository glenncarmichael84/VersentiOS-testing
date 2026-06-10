import Foundation
import SwiftData

/// In-memory sample data for SwiftUI previews.
enum PreviewData {
    static let container: ModelContainer = {
        let schema = Schema([Car.self, Photo.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)

        let samples: [(String, String, Int?, String)] = [
            ("Toyota", "Supra", 1998, "Surfers Paradise, QLD"),
            ("Porsche", "911 Carrera", 2021, "South Yarra, VIC"),
            ("Holden", "Commodore", 2006, "Bathurst, NSW"),
            ("Ferrari", "F355", 1996, "Sydney CBD, NSW"),
            ("Mazda", "MX-5", 2016, "Byron Bay, NSW"),
            ("Toyota", "Corolla", 2019, "Parramatta, NSW"),
            ("Nissan", "Skyline GT-R", 1999, "Eastern Creek, NSW")
        ]
        for (index, sample) in samples.enumerated() {
            let car = Car()
            car.make = sample.0
            car.model = sample.1
            car.year = sample.2
            car.locationText = sample.3
            car.latitude = -33.86 + Double(index) * 0.01
            car.longitude = 151.20 + Double(index) * 0.01
            car.capturedAt = Date().addingTimeInterval(Double(-index) * 86_400)
            context.insert(car)
        }
        try? context.save()
        return container
    }()
}
