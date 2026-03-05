import Foundation
import CoreData

@objc(UserEntity)
public class UserEntity: NSManagedObject {
    func toUser() -> User? {
        guard let id = id,
              let nickname = nickname,
              let createdAt = createdAt else {
            return nil
        }
        
        // Handle blockedUserIds - it might be stored as NSArray or [String]
        var blockedIds: [String] = []
        if let array = blockedUserIds as? [String] {
            blockedIds = array
        } else if let nsArray = blockedUserIds as? NSArray {
            blockedIds = nsArray.compactMap { $0 as? String }
        }
        
        return User(
            id: id,
            nickname: nickname,
            createdAt: createdAt,
            blockedUserIds: blockedIds
        )
    }
    
    func update(from user: User) {
        self.id = user.id
        self.nickname = user.nickname
        self.createdAt = user.createdAt
        // Store blockedUserIds as transformable
        self.blockedUserIds = user.blockedUserIds as NSObject
        self.lastSyncedAt = Date()
    }
}

extension UserEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserEntity> {
        return NSFetchRequest<UserEntity>(entityName: "UserEntity")
    }
    
    @NSManaged public var id: String?
    @NSManaged public var nickname: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var blockedUserIds: NSObject?
    @NSManaged public var lastSyncedAt: Date?
}

