import SwiftUI

@main
struct MahalleApp: App {
    @StateObject private var appState = AppState()
    
    init() {
        // Initialize user ID on app launch
        _ = KeychainService.shared.getOrCreateUserId()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environment(\.managedObjectContext, appState.coreDataStack.viewContext)
                .onAppear {
                    // Initialize CoreData (non-blocking)
                    _ = appState.coreDataStack.persistentContainer
                    // Setup CloudKit (non-blocking)
                    setupCloudKitSubscription()
                }
        }
    }
    
    private func setupCloudKitSubscription() {
        Task {
            // This is non-blocking - app works without CloudKit
            let locationService = LocationService.shared
            locationService.requestAuthorization()
            
            // Wait a bit for location to be available
            try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            
            if let location = locationService.currentLocation {
                // Try to create subscription, but don't crash if it fails
                do {
                    try await CloudKitService.shared.createPostSubscription(
                        location: location,
                        radiusMeters: 5000
                    )
                } catch {
                    // Silently fail - subscription is optional
                    print("CloudKit subscription setup skipped: \(error.localizedDescription)")
                }
            }
        }
    }
}

