//
//  LocationService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.10.2025.
//

import Foundation
import CoreLocation

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    /// Incremented when the user cannot obtain a location due to denied or restricted authorization.
    @Published private(set) var accessDeniedSignal: UInt = 0

    /// Incremented when Core Location or reverse geocoding fails to produce an address/coordinates pairing.
    @Published private(set) var locationResolutionFailedSignal: UInt = 0

    private var isAwaitingAuthorizationChoice = false

    deinit {
        geocoder.cancelGeocode()
    }

    @Published var location: CLLocation?
    @Published var city: String?
    @Published var country: String?
    @Published var zip: String?
    @Published var latitude: Double?
    @Published var longitude: Double?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLoading: Bool = false

    /// Fires on the main thread as soon as location access is confirmed —
    /// either because it was already granted, or the user just granted it.
    /// Called before GPS resolution begins, so the caller can navigate away immediately.
    var onPermissionGranted: (() -> Void)?
    var onLocationUpdated: ((CLLocation, String?, String?, String?) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestLocation() {
        isLoading = true
        switch manager.authorizationStatus {
        case .notDetermined:
            isAwaitingAuthorizationChoice = true
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isAwaitingAuthorizationChoice = false
            onPermissionGranted?()
            manager.requestLocation()
        case .denied, .restricted:
            isLoading = false
            isAwaitingAuthorizationChoice = false
            notifyAccessDenied()
        @unknown default:
            isLoading = false
            isAwaitingAuthorizationChoice = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            isAwaitingAuthorizationChoice = false
            onPermissionGranted?()
            manager.requestLocation()
        } else {
            isLoading = false
            if isAwaitingAuthorizationChoice, status == .denied || status == .restricted {
                isAwaitingAuthorizationChoice = false
                notifyAccessDenied()
            }
        }
    }

    private func notifyAccessDenied() {
        accessDeniedSignal &+= 1
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else {
            isLoading = false
            reportLocationResolutionFailed()
            return
        }
        location = loc
        latitude = loc.coordinate.latitude
        longitude = loc.coordinate.longitude

        geocoder.reverseGeocodeLocation(loc) { [weak self] placemarks, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error {
                    print("❌ Reverse geocode failed:", error.localizedDescription)
                    self.reportLocationResolutionFailed()
                    return
                }
                guard let placemark = placemarks?.first else {
                    self.reportLocationResolutionFailed()
                    return
                }

                self.city = placemark.locality
                self.country = placemark.country
                self.zip = placemark.postalCode
                self.isLoading = false

                print("""
                     📍 Reverse geocode results:
                     City: \(self.city ?? "-")
                     Country: \(self.country ?? "-")
                     ZIP: \(self.zip ?? "-")
                     Latitude: \(self.latitude ?? 0)
                     Longitude: \(self.longitude ?? 0)
                     """)

                self.onLocationUpdated?(loc, self.city, self.country, self.zip)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Failed to get location:", error.localizedDescription)
        reportLocationResolutionFailed()
    }

    private func reportLocationResolutionFailed() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.isLoading = false
            self.onPermissionGranted = nil
            self.onLocationUpdated = nil
            self.locationResolutionFailedSignal &+= 1
        }
    }
}
