import Foundation
import CloudKit
import CoreLocation

class CloudKitService {
    static let shared = CloudKitService()
    
    private var container: CKContainer?
    private var publicDatabase: CKDatabase?
    private var isAvailable = false
    private var initializationAttempted = false
    
    private init() {
        // Don't initialize CloudKit here - lazy load it when needed
        // This prevents crashes if CloudKit entitlements aren't configured
    }
    
    // Lazy initialization of CloudKit - only when actually needed
    // IMPORTANT: CloudKit requires entitlements. If not configured, this will return false
    // and the app will work in offline-only mode
    private func ensureInitialized() -> Bool {
        guard !initializationAttempted else {
            return isAvailable
        }
        
        initializationAttempted = true

#if targetEnvironment(simulator)
        // CloudKit default container access can trap on simulator when
        // entitlements/account state are not fully available.
        container = nil
        publicDatabase = nil
        isAvailable = false
        print("⚠️ CloudKit disabled on simulator; running in offline mode")
        return false
#else
        
        // Initialize CloudKit when capabilities are configured.
        // If entitlements/account are missing, later operations will fall back safely.
        let defaultContainer = CKContainer.default()
        container = defaultContainer
        publicDatabase = defaultContainer.publicCloudDatabase
        isAvailable = true
        print("✅ CloudKit initialized")
        return true
#endif
    }
    
    // Helper to check CloudKit availability
    func checkAccountStatus() async throws -> CKAccountStatus {
        guard ensureInitialized(), let container = container else {
            throw CloudKitError.notAvailable("CloudKit not initialized")
        }
        return try await container.accountStatus()
    }
    
    // Check if CloudKit operations should be attempted
    func isCloudKitAvailable() -> Bool {
        return ensureInitialized() && isAvailable
    }
    
    // MARK: - Posts
    
    func createPost(_ post: Post, imageData: Data?) async throws -> Post {
        // Check if CloudKit is initialized and available
        guard ensureInitialized(), let _ = publicDatabase else {
            throw CloudKitError.notAvailable("CloudKit not configured - check entitlements")
        }
        
        // Check CloudKit account status
        guard let container = container else {
            throw CloudKitError.notAvailable("CloudKit container not available")
        }
        
        do {
            let status = try await container.accountStatus()
            guard status == .available else {
                throw CloudKitError.notAvailable("CloudKit account not available: \(status)")
            }
        } catch {
            throw CloudKitError.notAvailable("CloudKit not available: \(error.localizedDescription)")
        }
        
        let record = CKRecord(recordType: "Post", recordID: CKRecord.ID(recordName: post.id))
        record["userId"] = post.userId
        record["title"] = post.title
        record["body"] = post.body
        record["category"] = post.category.rawValue
        record["city"] = post.city
        record["neighborhood"] = post.neighborhood
        record["latitude"] = round(post.latitude * 100000) / 100000
        record["longitude"] = round(post.longitude * 100000) / 100000
        record["radiusMeters"] = post.radiusMeters
        record["upvotes"] = post.upvotes
        record["reports"] = post.reports
        record["createdAt"] = post.createdAt
        
        if let imageData = imageData {
            let asset = CKAsset(fileURL: try saveImageToTemp(imageData))
            record["imageAsset"] = asset
        }
        
        guard let database = publicDatabase else {
            throw CloudKitError.notAvailable("CloudKit database not available")
        }
        
        do {
            let savedRecord = try await database.save(record)
            guard let savedPost = postFromRecord(savedRecord) else {
                throw CloudKitError.operationFailed("Failed to create post from record")
            }
            return savedPost
        } catch {
            throw CloudKitError.operationFailed("Failed to save post: \(error.localizedDescription)")
        }
    }
    
    func fetchPosts(near location: CLLocation, radiusMeters: Int) async throws -> [Post] {
        // Check if CloudKit is initialized - return empty if not
        guard ensureInitialized(), let _ = publicDatabase, let container = container else {
            print("⚠️ CloudKit not available, returning empty posts")
            return []
        }
        
        // Check CloudKit account status - return empty array if not available
        do {
            let status = try await container.accountStatus()
            guard status == .available else {
                print("CloudKit account not available, returning empty posts")
                return []
            }
        } catch {
            print("CloudKit error, returning empty posts: \(error.localizedDescription)")
            return []
        }
        
        let radiusDegrees = Double(radiusMeters) / 111000.0
        let predicate = NSPredicate(
            format: "latitude BETWEEN {%f, %f} AND longitude BETWEEN {%f, %f}",
            location.coordinate.latitude - radiusDegrees,
            location.coordinate.latitude + radiusDegrees,
            location.coordinate.longitude - radiusDegrees,
            location.coordinate.longitude + radiusDegrees
        )
        
        let query = CKQuery(recordType: "Post", predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        guard let database = publicDatabase else {
            return []
        }
        
        do {
            let (matchResults, _) = try await database.records(matching: query)
            
            var posts: [Post] = []
            for (_, result) in matchResults {
                switch result {
                case .success(let record):
                    if let post = postFromRecord(record) {
                        posts.append(post)
                    }
                case .failure(let error):
                    print("Error fetching post: \(error)")
                }
            }
            
            return posts
        } catch {
            print("Error fetching posts from CloudKit: \(error.localizedDescription)")
            return [] // Return empty array instead of throwing
        }
    }
    
    func updatePost(_ post: Post) async throws -> Post {
        guard ensureInitialized(), let database = publicDatabase else {
            throw CloudKitError.notAvailable("CloudKit not configured")
        }
        
        let recordID = CKRecord.ID(recordName: post.id)
        let record = try await database.record(for: recordID)
        
        record["upvotes"] = post.upvotes
        record["reports"] = post.reports
        
        let savedRecord = try await database.save(record)
        guard let updatedPost = postFromRecord(savedRecord) else {
            throw NSError(domain: "CloudKitService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to update post"])
        }
        return updatedPost
    }
    
    // MARK: - Comments
    
    func createComment(_ comment: Comment) async throws -> Comment {
        guard ensureInitialized(), let database = publicDatabase else {
            throw CloudKitError.notAvailable("CloudKit not configured")
        }
        
        let record = CKRecord(recordType: "Comment", recordID: CKRecord.ID(recordName: comment.id))
        record["postId"] = comment.postId
        record["userId"] = comment.userId
        record["body"] = comment.body
        record["createdAt"] = comment.createdAt
        
        let savedRecord = try await database.save(record)
        guard let comment = commentFromRecord(savedRecord) else {
            throw NSError(domain: "CloudKitService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create comment"])
        }
        return comment
    }
    
    func fetchComments(for postId: String) async throws -> [Comment] {
        guard ensureInitialized(), let database = publicDatabase else {
            return [] // Return empty array if CloudKit not available
        }
        
        let predicate = NSPredicate(format: "postId == %@", postId)
        let query = CKQuery(recordType: "Comment", predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        
        let (matchResults, _) = try await database.records(matching: query)
        
        var comments: [Comment] = []
        for (_, result) in matchResults {
            switch result {
            case .success(let record):
                if let comment = commentFromRecord(record) {
                    comments.append(comment)
                }
            case .failure(let error):
                print("Error fetching comment: \(error)")
            }
        }
        
        return comments
    }
    
    // MARK: - Subscriptions
    
    func createPostSubscription(location: CLLocation, radiusMeters: Int) async throws {
        // Check if CloudKit is initialized - skip if not
        guard ensureInitialized(), let _ = publicDatabase, let container = container else {
            print("⚠️ CloudKit not available, skipping subscription")
            return
        }
        
        // Check CloudKit account status
        do {
            let status = try await container.accountStatus()
            guard status == .available else {
                print("CloudKit account not available, skipping subscription")
                return
            }
        } catch {
            print("CloudKit error, skipping subscription: \(error.localizedDescription)")
            return // Don't throw - just skip subscription
        }
        
        let subscriptionID = "newPostsNearby"
        
        let predicate = NSPredicate(value: true)
        let subscription = CKQuerySubscription(
            recordType: "Post",
            predicate: predicate,
            subscriptionID: subscriptionID,
            options: [.firesOnRecordCreation]
        )
        
        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.shouldSendContentAvailable = true
        subscription.notificationInfo = notificationInfo
        
        guard let database = publicDatabase else {
            return
        }
        
        do {
            _ = try await database.save(subscription)
        } catch {
            if let ckError = error as? CKError, ckError.code == .serverRecordChanged {
                // Subscription already exists, ignore
            } else {
                print("Failed to create subscription: \(error.localizedDescription)")
                // Don't throw - subscription is optional
            }
        }
    }
    
    // MARK: - Helpers
    
    func postFromRecord(_ record: CKRecord) -> Post? {
        guard let userId = record["userId"] as? String,
              let title = record["title"] as? String,
              let body = record["body"] as? String,
              let categoryRaw = record["category"] as? String,
              let category = PostCategory(rawValue: categoryRaw),
              let latitude = record["latitude"] as? Double,
              let longitude = record["longitude"] as? Double,
              let createdAt = record["createdAt"] as? Date else {
            return nil
        }
        
        let city = record["city"] as? String ?? "İstanbul"
        let neighborhood = record["neighborhood"] as? String ?? "Kadıköy"
        let imageAsset = record["imageAsset"] as? CKAsset
        // Store the record ID for image reference
        let imageAssetId = imageAsset != nil ? record.recordID.recordName : nil
        
        return Post(
            id: record.recordID.recordName,
            userId: userId,
            title: title,
            body: body,
            category: category,
            city: city,
            neighborhood: neighborhood,
            latitude: latitude,
            longitude: longitude,
            radiusMeters: record["radiusMeters"] as? Int ?? 3000,
            imageAssetId: imageAssetId,
            upvotes: record["upvotes"] as? Int ?? 0,
            reports: record["reports"] as? Int ?? 0,
            createdAt: createdAt
        )
    }
    
    private func commentFromRecord(_ record: CKRecord) -> Comment? {
        guard let postId = record["postId"] as? String,
              let userId = record["userId"] as? String,
              let body = record["body"] as? String,
              let createdAt = record["createdAt"] as? Date else {
            return nil
        }
        
        return Comment(
            id: record.recordID.recordName,
            postId: postId,
            userId: userId,
            body: body,
            createdAt: createdAt
        )
    }
    
    private func saveImageToTemp(_ data: Data) throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(UUID().uuidString).appendingPathExtension("jpg")
        try data.write(to: fileURL)
        return fileURL
    }
}

// CloudKit Error Types
enum CloudKitError: LocalizedError {
    case notAvailable(String)
    case operationFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .notAvailable(let message):
            return "CloudKit not available: \(message)"
        case .operationFailed(let message):
            return "CloudKit operation failed: \(message)"
        }
    }
}
