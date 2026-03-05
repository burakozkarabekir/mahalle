import XCTest
import CoreData
@testable import Mahalle

final class RateLimiterTests: XCTestCase {
    var context: NSManagedObjectContext!
    var rateLimiter: RateLimiter!

    override func setUp() {
        super.setUp()
        context = CoreDataStack.shared.viewContext
        rateLimiter = RateLimiter.shared
        clearPosts()
    }

    override func tearDown() {
        clearPosts()
        super.tearDown()
    }

    func testCanPostInitially() {
        let userId = "test-user-1"
        XCTAssertTrue(rateLimiter.canPost(context: context, userId: userId))
    }

    func testRateLimitAfterThreePosts() {
        let userId = "test-user-rate-limit"
        // Create 3 posts for this user
        for i in 0..<3 {
            let entity = PostEntity(context: context)
            entity.id = "rate-test-\(i)"
            entity.userId = userId
            entity.title = "Test \(i)"
            entity.body = "Body \(i)"
            entity.createdAt = Date()
            entity.category = "general"
            entity.city = "İstanbul"
            entity.neighborhood = "Kadıköy"
            entity.latitude = 41.0
            entity.longitude = 29.0
        }
        try? context.save()

        // Should be rate limited now
        XCTAssertFalse(rateLimiter.canPost(context: context, userId: userId))
    }

    func testDifferentUserNotLimited() {
        let userId1 = "test-user-A"
        let userId2 = "test-user-B"

        // Create 3 posts for user 1
        for i in 0..<3 {
            let entity = PostEntity(context: context)
            entity.id = "user-a-\(i)"
            entity.userId = userId1
            entity.title = "Test \(i)"
            entity.body = "Body \(i)"
            entity.createdAt = Date()
            entity.category = "general"
            entity.city = "İstanbul"
            entity.neighborhood = "Kadıköy"
            entity.latitude = 41.0
            entity.longitude = 29.0
        }
        try? context.save()

        // User 2 should still be able to post
        XCTAssertTrue(rateLimiter.canPost(context: context, userId: userId2))
    }

    private func clearPosts() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "PostEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        _ = try? context.execute(deleteRequest)
        context.reset()
    }
}
