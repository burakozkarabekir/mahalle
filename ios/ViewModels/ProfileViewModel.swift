import Foundation
import CoreData

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var nickname: String = ""
    @Published var isEditing = false

    private let userRepository = UserRepository.shared

    init() {
        self.user = userRepository.getCurrentUser()
        self.nickname = user.nickname
    }

    func updateNickname() {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeName = trimmed.isEmpty ? "Komşu" : String(trimmed.prefix(20))

        // Check profanity in nickname
        if Profanity.containsProfanity(safeName) {
            nickname = user.nickname
            return
        }

        user.nickname = safeName
        nickname = safeName
        userRepository.updateUser(user)
        isEditing = false
    }

    func refresh() {
        user = userRepository.getCurrentUser()
        nickname = user.nickname
    }

    func deleteAllData(context: NSManagedObjectContext) {
        // Delete all CoreData entities
        let entityNames = ["PostEntity", "CommentEntity", "VoteEntity", "UserEntity"]
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            _ = try? context.execute(deleteRequest)
        }
        try? context.save()

        // Reset user defaults
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        UserDefaults.standard.removeObject(forKey: "hasAcceptedContentRules")

        // Note: Keychain user ID is preserved to prevent orphaned CloudKit records
        // In production, you'd also call a CloudKit endpoint to request server-side deletion
    }
}
