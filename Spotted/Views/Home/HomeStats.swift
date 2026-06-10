import Foundation

/// A make and how many of it have been spotted. Identifiable so it can drive a
/// SwiftUI chart directly.
struct BrandCount: Identifiable {
    let name: String
    let count: Int
    var id: String { name }
}

/// Derived statistics for the Home dashboard.
struct HomeStats {
    let total: Int
    let uniqueMakes: Int
    let totalKnownMakes: Int
    let topBrand: (name: String, count: Int)?
    let rarest: Car?
    let thisMonth: Int
    let oldestYear: Int?
    let newestYear: Int?
    let topLocation: (name: String, count: Int)?
    let brandCounts: [BrandCount]

    init(cars: [Car]) {
        total = cars.count

        let makes = cars.compactMap { ($0.make?.isEmpty == false) ? $0.make : nil }
        let makeCounts = Dictionary(grouping: makes, by: { $0 }).mapValues(\.count)
        uniqueMakes = makeCounts.count
        totalKnownMakes = VehicleCatalog.shared.makes.count
        topBrand = makeCounts.max { $0.value < $1.value }.map { ($0.key, $0.value) }
        brandCounts = makeCounts
            .sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
            .map { BrandCount(name: $0.key, count: $0.value) }

        if let rarestMake = makeCounts.min(by: { $0.value < $1.value })?.key {
            rarest = cars.first { $0.make == rarestMake }
        } else {
            rarest = nil
        }

        let calendar = Calendar.current
        let now = Date()
        thisMonth = cars.filter { calendar.isDate($0.capturedAt, equalTo: now, toGranularity: .month) }.count

        let years = cars.compactMap(\.year)
        oldestYear = years.min()
        newestYear = years.max()

        let locations = cars.compactMap { ($0.locationText?.isEmpty == false) ? $0.locationText : nil }
        let locationCounts = Dictionary(grouping: locations, by: { $0 }).mapValues(\.count)
        topLocation = locationCounts.max { $0.value < $1.value }.map { ($0.key, $0.value) }
    }
}
