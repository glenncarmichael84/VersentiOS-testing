import Foundation

/// A single collectable achievement, evaluated against the current cars.
struct Badge: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let isEarned: Bool
    var progress: Double?       // 0...1 for count-based badges, nil for one-offs
    var progressText: String?   // e.g. "3 / 10"
}

/// Works out which badges are earned (and progress towards the rest) from the
/// collection. Pure and deterministic, so it can run on every render cheaply.
enum BadgeEngine {
    static func badges(for cars: [Car]) -> [Badge] {
        let total = cars.count
        let uniqueMakes = Set(cars.compactMap { normalised($0.make) }).count
        let places = Set(cars.compactMap { normalised($0.locationText) }).count
        let years = cars.compactMap(\.year)
        let yearSpan = (years.max() ?? 0) - (years.min() ?? 0)
        let maxPhotos = cars.map { $0.orderedPhotos.count }.max() ?? 0

        let exotic: Set<String> = [
            "ferrari", "lamborghini", "mclaren", "porsche", "bugatti",
            "pagani", "aston martin", "rolls-royce", "bentley", "maserati"
        ]
        let hasExotic = cars.contains { exotic.contains((($0.make ?? "").lowercased())) }
        let hasClassic = years.contains { $0 < 1980 }

        let evMakes: Set<String> = ["tesla", "polestar"]
        let evHints = ["ev", "e-tron", "ioniq", "id.", "leaf", "taycan", "mach-e"]
        let hasEV = cars.contains { car in
            let make = (car.make ?? "").lowercased()
            if evMakes.contains(make) { return true }
            let model = (car.model ?? "").lowercased()
            return evHints.contains { model.contains($0) }
        }

        let hasAussie = cars.contains { car in
            let make = (car.make ?? "").lowercased()
            if make == "holden" { return true }
            return make == "ford" && (car.model ?? "").lowercased().contains("falcon")
        }

        let calendar = Calendar.current
        let bestMonth = Dictionary(grouping: cars) {
            calendar.dateComponents([.year, .month], from: $0.capturedAt)
        }.values.map(\.count).max() ?? 0

        return [
            count("first", "First Catch", "sparkles", value: total, target: 1, noun: "car"),
            count("five", "Getting Started", "car.fill", value: total, target: 5, noun: "cars"),
            count("twentyfive", "Collector", "car.2.fill", value: total, target: 25, noun: "cars"),
            count("fifty", "Full Garage", "building.columns.fill", value: total, target: 50, noun: "cars"),
            count("makes5", "Brand Explorer", "checklist", value: uniqueMakes, target: 5, noun: "different makes"),
            count("makes15", "Brand Boss", "rosette", value: uniqueMakes, target: 15, noun: "different makes"),
            count("places3", "Globe Trotter", "map.fill", value: places, target: 3, noun: "different places"),
            count("month5", "Monthly Mover", "calendar.badge.clock", value: bestMonth, target: 5, noun: "cars in one month"),
            oneOff("exotic", "Supercar Hunter", "flame.fill", earned: hasExotic, detail: "Spot an exotic like a Ferrari or McLaren."),
            oneOff("classic", "Classic Find", "clock.arrow.circlepath", earned: hasClassic, detail: "Spot a car from before 1980."),
            oneOff("ev", "Future Tech", "bolt.fill", earned: hasEV, detail: "Spot an electric car."),
            oneOff("aussie", "Aussie Icon", "star.fill", earned: hasAussie, detail: "Spot a Holden or a Ford Falcon."),
            oneOff("photos3", "Shutterbug", "photo.stack", earned: maxPhotos >= 3, detail: "Add three photos to one car."),
            Badge(
                id: "span30", title: "Time Traveller", detail: "Spot cars at least 30 years apart.",
                symbol: "calendar", isEarned: yearSpan >= 30,
                progress: min(1, Double(yearSpan) / 30),
                progressText: yearSpan > 0 ? "\(min(yearSpan, 30)) / 30 yrs" : nil
            )
        ]
    }

    private static func normalised(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value.lowercased()
    }

    private static func count(_ id: String, _ title: String, _ symbol: String, value: Int, target: Int, noun: String) -> Badge {
        Badge(
            id: id, title: title, detail: "Spot \(target) \(noun).", symbol: symbol,
            isEarned: value >= target,
            progress: min(1, Double(value) / Double(target)),
            progressText: "\(min(value, target)) / \(target)"
        )
    }

    private static func oneOff(_ id: String, _ title: String, _ symbol: String, earned: Bool, detail: String) -> Badge {
        Badge(id: id, title: title, detail: detail, symbol: symbol, isEarned: earned)
    }
}
