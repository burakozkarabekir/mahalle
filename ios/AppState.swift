import Foundation
import SwiftUI
import UserNotifications

class AppState: ObservableObject {
    let coreDataStack = CoreDataStack.shared
    @Published var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    @Published var hasAcceptedContentRules = UserDefaults.standard.bool(forKey: "hasAcceptedContentRules")
    
    init() {
        setupNotifications()
    }
    
    private func setupNotifications() {
        UNUserNotificationCenter.current().delegate = NotificationService.shared
        Task {
            try? await NotificationService.shared.requestAuthorization()
        }
    }
}

