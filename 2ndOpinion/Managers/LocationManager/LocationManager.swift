//
//  LocationManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.10.2025.
//

import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    @Published var location: CLLocation?
    @Published var city: String?
    @Published var country: String?
    @Published var zip: String?
    @Published var latitude: Double?
    @Published var longitude: Double?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLoading: Bool = false
    var onLocationUpdated: ((CLLocation, String?, String?, String?) -> Void)?
    override init() {
        super.init()
        manager.delegate = self
    }

    func requestLocation() {
        isLoading = true
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            isLoading = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        } else {
            isLoading = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else {
            isLoading = false
            return
        }
        location = loc
        latitude = loc.coordinate.latitude
        longitude = loc.coordinate.longitude
        
        geocoder.reverseGeocodeLocation(loc) { [weak self] placemarks, error in
            guard let self = self else { return }
            guard let placemark = placemarks?.first else {
                self.isLoading = false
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

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Failed to get location:", error.localizedDescription)
        isLoading = false
    }
}
