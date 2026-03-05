import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    @StateObject private var viewModel = MapViewModel()
    @ObservedObject private var locationService = LocationService.shared
    @State private var showCreatePost = false
    @State private var selectedPost: Post?
    @State private var showPostDetail = false
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 41.0082, longitude: 28.9784),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var body: some View {
        ZStack {
            Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: viewModel.posts) { post in
                MapAnnotation(coordinate: post.coordinate) {
                    Button(action: {
                        selectedPost = post
                        showPostDetail = true
                    }) {
                        Text(post.category.emoji)
                            .font(.title2)
                            .padding(8)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                }
            }
            .onAppear {
                locationService.requestAuthorization()
                locationService.startUpdatingLocation()
                updateRegion()
            }
            .onChange(of: locationService.currentLocation) { _, _ in
                updateRegion()
            }
            
            VStack {
                VStack(spacing: 12) {
                    // Channel selector
                    ChannelSelector(
                        selectedCity: $viewModel.selectedCity,
                        selectedNeighborhood: $viewModel.selectedNeighborhood
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .onChange(of: viewModel.selectedCity) { _, _ in
                        guard let location = locationService.currentLocation else { return }
                        Task {
                            await viewModel.loadPosts(center: location)
                        }
                    }
                    .onChange(of: viewModel.selectedNeighborhood) { _, _ in
                        guard let location = locationService.currentLocation else { return }
                        Task {
                            await viewModel.loadPosts(center: location)
                        }
                    }
                    
                    // Mode switcher
                    Picker("Mod", selection: $viewModel.channelMode) {
                        Text("Kanal").tag(true)
                        Text("Yarıçap").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .onChange(of: viewModel.channelMode) { _, _ in
                        guard let location = locationService.currentLocation else { return }
                        Task {
                            await viewModel.loadPosts(center: location)
                        }
                    }
                    
                    if !viewModel.channelMode {
                        RadiusSelector(
                            radiusMeters: $viewModel.radiusMeters,
                            onRadiusChanged: { viewModel.updateRadius($0) }
                        )
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 4)
                        .padding(.horizontal, 16)
                    }
                    
                    CategoryFilter(
                        selectedCategory: Binding(
                            get: { viewModel.selectedCategory },
                            set: { viewModel.selectCategory($0) }
                        ),
                        categories: PostCategory.allCases
                    )
                    .padding(.horizontal, 16)
                    
                    if !viewModel.locationName.isEmpty && !viewModel.channelMode {
                        Text(viewModel.locationName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 8)
                
                Spacer()
                
                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                }
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(8)
                        .padding()
                }
            }
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        showCreatePost = true
                    }) {
                        Image(systemName: "plus")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red: 0.30, green: 0.55, blue: 1.0), Color(red: 0.10, green: 0.38, blue: 0.92)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.55), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.16), radius: 9, x: 6, y: 6)
                            .shadow(color: Color.white.opacity(0.65), radius: 8, x: -5, y: -5)
                    }
                    .padding()
                }
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
        .sheet(isPresented: $showCreatePost) {
            CreatePostView()
        }
        .sheet(item: $selectedPost) { post in
            PostDetailView(post: post)
        }
    }
    
    private func updateRegion() {
        if let location = locationService.currentLocation {
            // Adapt span to match selected radius
            let radiusDegrees = Double(viewModel.radiusMeters) / 111000.0
            let span = max(radiusDegrees * 2.5, 0.01)
            region = MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
            )
        }
    }
}
