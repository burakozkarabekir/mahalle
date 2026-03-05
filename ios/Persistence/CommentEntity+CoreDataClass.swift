import Foundation
import CoreData

@objc(CommentEntity)
public class CommentEntity: NSManagedObject {
    func toComment() -> Comment? {
        guard let id = id,
              let postId = postId,
              let userId = userId,
              let body = body,
              let createdAt = createdAt else {
            return nil
        }
        
        return Comment(
            id: id,
            postId: postId,
            userId: userId,
            body: body,
            createdAt: createdAt
        )
    }
    
    func update(from comment: Comment) {
        self.id = comment.id
        self.postId = comment.postId
        self.userId = comment.userId
        self.body = comment.body
        self.createdAt = comment.createdAt
        self.lastSyncedAt = Date()
        self.isDirty = false
    }
}

extension CommentEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CommentEntity> {
        return NSFetchRequest<CommentEntity>(entityName: "CommentEntity")
    }
    
    @NSManaged public var id: String?
    @NSManaged public var postId: String?
    @NSManaged public var userId: String?
    @NSManaged public var body: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var lastSyncedAt: Date?
    @NSManaged public var isDirty: Bool
}

