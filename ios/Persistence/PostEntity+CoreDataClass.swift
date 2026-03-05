import Foundation
import CoreData
import CoreLocation

@objc(PostEntity)
public class PostEntity: NSManagedObject {
    func toPost() -> Post? {
        guard let id = id,
              let userId = userId,
              let title = title,
              let body = body,
              let categoryRaw = category,
              let category = PostCategory(rawValue: categoryRaw),
              let createdAt = createdAt else {
            return nil
        }
        
        let cityValue = city ?? "İstanbul"
        let neighborhoodValue = neighborhood ?? "Kadıköy"
        
        return Post(
            id: id,
            userId: userId,
            title: title,
            body: body,
            category: category,
            city: cityValue,
            neighborhood: neighborhoodValue,
            latitude: latitude,
            longitude: longitude,
            radiusMeters: Int(radiusMeters),
            imageAssetId: imageAssetId,
            upvotes: Int(upvotes),
            reports: Int(reports),
            createdAt: createdAt
        )
    }
    
    func update(from post: Post) {
        self.id = post.id
        self.userId = post.userId
        self.title = post.title
        self.body = post.body
        self.category = post.category.rawValue
        self.city = post.city
        self.neighborhood = post.neighborhood
        self.latitude = post.latitude
        self.longitude = post.longitude
        self.radiusMeters = Int32(post.radiusMeters)
        self.imageAssetId = post.imageAssetId
        self.upvotes = Int32(post.upvotes)
        self.reports = Int32(post.reports)
        self.createdAt = post.createdAt
        self.lastSyncedAt = Date()
        self.isDirty = false
    }
}

extension PostEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<PostEntity> {
        return NSFetchRequest<PostEntity>(entityName: "PostEntity")
    }
    
    @NSManaged public var id: String?
    @NSManaged public var userId: String?
    @NSManaged public var title: String?
    @NSManaged public var body: String?
    @NSManaged public var category: String?
    @NSManaged public var city: String?
    @NSManaged public var neighborhood: String?
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double
    @NSManaged public var radiusMeters: Int32
    @NSManaged public var imageAssetId: String?
    @NSManaged public var upvotes: Int32
    @NSManaged public var reports: Int32
    @NSManaged public var createdAt: Date?
    @NSManaged public var lastSyncedAt: Date?
    @NSManaged public var isDirty: Bool
}

