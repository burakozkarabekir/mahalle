import Foundation
import CoreData

@objc(VoteEntity)
public class VoteEntity: NSManagedObject {
}

extension VoteEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<VoteEntity> {
        return NSFetchRequest<VoteEntity>(entityName: "VoteEntity")
    }
    
    @NSManaged public var postId: String?
    @NSManaged public var userId: String?
    @NSManaged public var createdAt: Date?
}

