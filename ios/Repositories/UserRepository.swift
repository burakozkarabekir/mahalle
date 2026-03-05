import Foundation
import CoreData
import CloudKit

@MainActor
class UserRepository: ObservableObject {
    static let shared = UserRepository()
    
    private let keychainService = KeychainService.shared
    private let coreDataStack = CoreDataStack.shared
    
    private init() {}
    
    // MARK: - Get Current User
    
    func getCurrentUser() -> User {
        let userId = keychainService.getOrCreateUserId()
        let context = coreDataStack.viewContext
        
        // Try to get from CoreData
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", userId)
        
        if let entity = try? context.fetch(request).first,
           let user = entity.toUser() {
            return user
        }
        
        // Create new user
        let user = User(id: userId, nickname: "Komşu")
        saveUser(user)
        return user
    }
    
    // MARK: - Update User
    
    func updateUser(_ user: User) {
        saveUser(user)
        keychainService.saveBlockedUserIds(user.blockedUserIds)
    }
    
    // MARK: - Block User
    
    func blockUser(_ userId: String) {
        var user = getCurrentUser()
        if !user.blockedUserIds.contains(userId) {
            user.blockedUserIds.append(userId)
            updateUser(user)
        }
    }
    
    // MARK: - Private
    
    private func saveUser(_ user: User) {
        let context = coreDataStack.viewContext
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", user.id)
        
        let entity = (try? context.fetch(request).first) ?? UserEntity(context: context)
        entity.update(from: user)
        coreDataStack.save(context: context)
    }
}

