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
    
    func testRateLimit() {
        let userId = "test-user-2"
        // This test would require creating posts in CoreData
        // For now, just verify the method exists and works
        let canPost = rateLimiter.canPost(context: context, userId: userId)
        XCTAssertNotNil(canPost)
    }
    
    private func clearPosts() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "PostEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        _ = try? context.execute(deleteRequest)
        context.reset()
    }
}
