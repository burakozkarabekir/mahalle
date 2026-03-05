import Foundation
import CoreLocation
import SwiftUI
import PhotosUI
import UIKit

@MainActor
class CreatePostViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var body: String = ""
    @Published var selectedCategory: PostCategory = .lostFound
    @Published var selectedImage: PhotosPickerItem?
    @Published var imageData: Data?
    @Published var radiusMeters: Int = 3000
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isPublished = false
    
    // City and neighborhood selection
    @Published var selectedCity: String = "İstanbul"
    @Published var selectedNeighborhood: String = "Kadıköy"
    @Published var availableCities: [City] = City.turkishCities
    @Published var availableNeighborhoods: [String] = []
    
    private let postRepository = PostRepository.shared
    private let locationService = LocationService.shared
    
    init() {
        updateNeighborhoods()
        detectLocation()
    }
    
    func updateNeighborhoods() {
        availableNeighborhoods = City.findNeighborhoods(forCity: selectedCity)
        if !availableNeighborhoods.contains(selectedNeighborhood) {
            selectedNeighborhood = availableNeighborhoods.first ?? "Kadıköy"
        }
    }
    
    private func detectLocation() {
        Task {
            guard let location = locationService.currentLocation else {
                locationService.requestAuthorization()
                return
            }
            
            let geocoder = CLGeocoder()
            do {
                let placemarks = try await geocoder.reverseGeocodeLocation(location)
                if let placemark = placemarks.first {
                    if let city = placemark.administrativeArea {
                        if City.turkishCities.contains(where: { $0.name == city }) {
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
    
    func loadImage() async {
        guard let selectedImage = selectedImage else { return }
        
        do {
            if let data = try await selectedImage.loadTransferable(type: Data.self) {
                imageData = data
            }
        } catch {
            errorMessage = "Görsel yüklenemedi: \(error.localizedDescription)"
        }
    }
    
    func publish() async {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty,
              !body.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Başlık ve içerik gereklidir"
            return
        }

        guard title.count <= 100 else {
            errorMessage = "Başlık en fazla 100 karakter olabilir"
            return
        }

        guard body.count <= 500 else {
            errorMessage = "İçerik en fazla 500 karakter olabilir"
            return
        }
        
        guard let location = locationService.currentLocation else {
            errorMessage = "Konum bilgisi alınamadı"
            return
        }
        
        // Process image if needed
        var processedImageData = imageData
        if let imageData = imageData {
            do {
                processedImageData = try ImageService.shared.downscaleImage(imageData)
            } catch {
                self.errorMessage = error.localizedDescription
                return
            }
        }
        
        let userId = KeychainService.shared.getOrCreateUserId()
        let post = Post(
            userId: userId,
            title: title.trimmingCharacters(in: .whitespaces),
            body: body.trimmingCharacters(in: .whitespaces),
            category: selectedCategory,
            city: selectedCity,
            neighborhood: selectedNeighborhood,
            latitude: round(location.coordinate.latitude * 100000) / 100000,
            longitude: round(location.coordinate.longitude * 100000) / 100000,
            radiusMeters: radiusMeters
        )
        
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await postRepository.createPost(post, imageData: processedImageData)
            isPublished = true
            reset()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    private func reset() {
        title = ""
        body = ""
        selectedCategory = .lostFound
        selectedImage = nil
        imageData = nil
        radiusMeters = 3000
    }
}

