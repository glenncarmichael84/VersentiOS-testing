import Foundation
import Observation
import CoreLocation

/// One-shot location plus reverse geocoding to a human-readable string.
@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    var authorizationStatus: CLAuthorizationStatus

    override init() {
        authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    /// A single fix, or nil if unavailable / denied.
    func currentLocation() async -> CLLocation? {
        let status = manager.authorizationStatus
        guard status != .denied, status != .restricted else { return nil }
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        continuation?.resume(returning: locations.last)
        continuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(returning: nil)
        continuation = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    /// Turns a coordinate into something like "Bondi Beach, Sydney, NSW".
    static func describe(_ location: CLLocation) async -> String? {
        guard let placemark = try? await CLGeocoder().reverseGeocodeLocation(location).first else {
            return nil
        }
        var parts: [String] = []
        if let area = placemark.areasOfInterest?.first { parts.append(area) }
        if let locality = placemark.locality {
            parts.append(locality)
        } else if let subAdmin = placemark.subAdministrativeArea {
            parts.append(subAdmin)
        }
        if let admin = placemark.administrativeArea { parts.append(admin) }
        if parts.isEmpty, let country = placemark.country { parts.append(country) }

        // De-duplicate while preserving order.
        var seen = Set<String>()
        let unique = parts.filter { seen.insert($0).inserted }
        return unique.isEmpty ? nil : unique.joined(separator: ", ")
    }
}
