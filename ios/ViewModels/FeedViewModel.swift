import Foundation
import CoreLocation
import Combine

@MainActor
class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedCategory: PostCategory?
    
    // Channel selection
    @Published var selectedCity: String = "İstanbul"
    @Published var selectedNeighborhood: String? = nil // nil = all neighborhoods
    @Published var channelMode: Bool = true
    
    private let postRepository = PostRepository.shared
    private let locationService = LocationService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupLocationObserver()
        // Load initial posts by channel
        Task {
            await loadPostsByChannel()
        }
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
                }
            }
            .store(in: &cancellables)
    }
    
    func loadPosts(center: CLLocation) async {
        if channelMode {
            await loadPostsByChannel()
        } else {
            await loadPostsByRadius(center: center)
        }
    }
    
    func loadPostsByChannel() async {
        isLoading = true
        errorMessage = nil
        
        do {
            var fetchedPosts: [Post]
            
            if let neighborhood = selectedNeighborhood {
                fetchedPosts = try await postRepository.fetchPostsByChannel(
                    city: selectedCity,
                    neighborhood: neighborhood
                )
            } else {
                fetchedPosts = try await postRepository.fetchPostsByCity(city: selectedCity)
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
    
    func loadPostsByRadius(center: CLLocation) async {
        isLoading = true
        errorMessage = nil
        
        do {
            var fetchedPosts = try await postRepository.fetchNearbyPosts(
                center: center,
                radiusMeters: 5000
            )
            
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
        Task {
            await loadPostsByChannel()
        }
    }
    
    func refresh() async {
        guard let location = locationService.currentLocation else { return }
        await loadPosts(center: location)
    }
    
    func selectCategory(_ category: PostCategory?) {
        selectedCategory = category
        guard let location = locationService.currentLocation else { return }
        Task {
            await loadPosts(center: location)
        }
    }
    
    func upvote(postId: String) async {
        do {
            let didUpvote = try await postRepository.upvote(postId: postId)
            guard didUpvote else {
                errorMessage = "Bu gönderiyi zaten beğendin"
                return
            }
            
            guard let location = locationService.currentLocation else {
                await loadPostsByChannel()
                return
            }
            await loadPosts(center: location)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
