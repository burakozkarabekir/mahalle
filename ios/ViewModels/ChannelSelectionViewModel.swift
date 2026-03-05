import Foundation
import CoreLocation

@MainActor
class ChannelSelectionViewModel: ObservableObject {
    @Published var selectedCity: String = "İstanbul"
    @Published var selectedNeighborhood: String = "Kadıköy"
    @Published var availableCities: [City] = City.turkishCities
    @Published var availableNeighborhoods: [String] = []
    
    private let locationService = LocationService.shared
    
    init() {
        updateNeighborhoods()
        detectCurrentLocation()
    }
    
    func updateNeighborhoods() {
        availableNeighborhoods = City.findNeighborhoods(forCity: selectedCity)
        // Reset to first neighborhood if current one not available
        if !availableNeighborhoods.contains(selectedNeighborhood) {
            selectedNeighborhood = availableNeighborhoods.first ?? "Kadıköy"
        }
    }
    
    func selectCity(_ city: String) {
        selectedCity = city
        updateNeighborhoods()
    }
    
    func selectNeighborhood(_ neighborhood: String) {
        selectedNeighborhood = neighborhood
    }
    
    private func detectCurrentLocation() {
        Task {
            guard let location = locationService.currentLocation else {
                locationService.requestAuthorization()
                return
            }
            
            // Try to reverse geocode to get city/neighborhood
            let geocoder = CLGeocoder()
            do {
                let placemarks = try await geocoder.reverseGeocodeLocation(location)
                if let placemark = placemarks.first {
                    if let city = placemark.administrativeArea {
                        if let matchingCity = City.turkishCities.first(where: { $0.name == city }) {
                            selectedCity = city
                            updateNeighborhoods()
                        }
                    }
                    if let neighborhood = placemark.subLocality ?? placemark.locality {
                        if availableNeighborhoods.contains(neighborhood) {
                            selectedNeighborhood = neighborhood
                        }
                    }
                }
            } catch {
                print("Geocoding error: \(error)")
            }
        }
    }
}

