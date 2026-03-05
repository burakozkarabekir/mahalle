import Foundation
import CoreLocation
import MapKit
import Combine

@MainActor
class MapViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var selectedPost: Post?
    @Published var selectedCategory: PostCategory?
    @Published var radiusMeters: Int = 3000
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var locationName: String = ""
    
    // Channel selection
    @Published var selectedCity: String = "İstanbul"
    @Published var selectedNeighborhood: String? = nil // nil = all neighborhoods in city
    @Published var channelMode: Bool = true // true = channel mode, false = radius mode
    
    private let postRepository = PostRepository.shared
    private let locationService = LocationService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupLocationObserver()
    }
    
    private func setupLocationObserver() {
        locationService.$currentLocation
            .compactMap { $0 }
            .debounce(for: .seconds(3), scheduler: RunLoop.main)
            .removeDuplicates { old, new in
                old.distance(from: new) < 100 // ignore moves < 100m
            }
            .sink { [weak self] location in
                Task { @MainActor in
                    await self?.loadPosts(center: location)
                    await self?.updateLocationName(location: location)
                }
            }
            .store(in: &cancellables)
    }
    
    func loadPosts(center: CLLocation) async {
        isLoading = true
        errorMessage = nil
        
        do {
            var fetchedPosts: [Post]
            
            if channelMode {
                // Load by channel (city/neighborhood)
                if let neighborhood = selectedNeighborhood {
                    fetchedPosts = try await postRepository.fetchPostsByChannel(
                        city: selectedCity,
                        neighborhood: neighborhood
                    )
                } else {
                    // All neighborhoods in city
                    fetchedPosts = try await postRepository.fetchPostsByCity(city: selectedCity)
                }
            } else {
                // Load by radius (original behavior)
                fetchedPosts = try await postRepository.fetchNearbyPosts(
                    center: center,
                    radiusMeters: radiusMeters
                )
            }
            
            // Filter by category if selected
            if let category = selectedCategory {
                fetchedPosts = fetchedPosts.filter { $0.category == category }
            }
            
            posts = fetchedPosts
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func selectChannel(city: String, neighborhood: String?) {
        selectedCity = city
        selectedNeighborhood = neighborhood
        guard let location = locationService.currentLocation else { return }
        Task {
            await loadPosts(center: location)
        }
    }
    
    func refresh() async {
        guard let location = locationService.currentLocation else { return }
        await loadPosts(center: location)
    }
    
    func updateRadius(_ newRadius: Int) {
        radiusMeters = newRadius
        guard let location = locationService.currentLocation else { return }
        Task {
            await loadPosts(center: location)
        }
    }
    
    func selectCategory(_ category: PostCategory?) {
        selectedCategory = category
        guard let location = locationService.currentLocation else { return }
        Task {
            await loadPosts(center: location)
        }
    }
    
    private func updateLocationName(location: CLLocation) async {
        let geocoder = CLGeocoder()
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let placemark = placemarks.first {
                var components: [String] = []
                if let subLocality = placemark.subLocality {
                    components.append(subLocality)
                }
                if let locality = placemark.locality {
                    components.append(locality)
                }
                locationName = components.joined(separator: ", ")
            }
        } catch {
            locationName = ""
        }
    }
}

