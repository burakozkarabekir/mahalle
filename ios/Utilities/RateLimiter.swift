import Foundation
import CoreData

class RateLimiter {
    static let shared = RateLimiter()
    private let maxPostsPerDay = 3
    private let timeWindow: TimeInterval = 24 * 60 * 60 // 24 hours
    
    private init() {}
    
    func canPost(context: NSManagedObjectContext, userId: String) -> Bool {
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND createdAt >= %@", userId, Date().addingTimeInterval(-timeWindow) as NSDate)
        
        do {
            let count = try context.count(for: request)
            return count < maxPostsPerDay
        } catch {
            print("Rate limiter error: \(error)")
            return true // Allow on error
        }
    }
    
    func recordPost(context: NSManagedObjectContext, userId: String, postId: String) {
        // Post creation is already recorded in CoreData, so this is mainly for checking
        // The actual recording happens when the post is saved
    }
}

