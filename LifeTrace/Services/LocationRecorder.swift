import CoreLocation
import Foundation

struct RecordedLocation {
    let latitude: Double
    let longitude: Double
    let name: String
}

@MainActor
final class LocationRecorder: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var authorizationDenied = false

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestRecordedLocation() async -> RecordedLocation? {
        guard CLLocationManager.locationServicesEnabled() else { return nil }

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
            let status = await waitForAuthorization()
            guard status == .authorizedWhenInUse || status == .authorizedAlways else {
                authorizationDenied = true
                return nil
            }
        case .restricted, .denied:
            authorizationDenied = true
            return nil
        case .authorizedAlways, .authorizedWhenInUse:
            break
        @unknown default:
            return nil
        }

        guard let location = await requestLocation() else { return nil }
        let name = await placemarkName(for: location)
        return RecordedLocation(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            name: name
        )
    }

    private func waitForAuthorization() async -> CLAuthorizationStatus {
        for _ in 0..<30 {
            let status = manager.authorizationStatus
            if status != .notDetermined {
                return status
            }
            try? await Task.sleep(for: .milliseconds(100))
        }
        return manager.authorizationStatus
    }

    private func requestLocation() async -> CLLocation? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            manager.requestLocation()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            continuation?.resume(returning: locations.last)
            continuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            continuation?.resume(returning: nil)
            continuation = nil
        }
    }

    private func placemarkName(for location: CLLocation) async -> String {
        let geocoder = CLGeocoder()
        guard let placemark = try? await geocoder.reverseGeocodeLocation(location).first else {
            return "当前位置附近"
        }

        let parts = [
            placemark.name,
            placemark.subLocality,
            placemark.locality
        ]
        .compactMap { $0 }
        .filter { !$0.isEmpty }

        if parts.isEmpty {
            return "当前位置附近"
        }

        return Array(NSOrderedSet(array: parts)).compactMap { $0 as? String }.joined(separator: " · ")
    }
}
