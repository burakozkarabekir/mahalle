import Foundation
import CoreData
import CoreLocation
import CloudKit

class PostRepository: ObservableObject {
    static let shared = PostRepository()
    
    private let cloudKitService = CloudKitService.shared
    private let coreDataStack = CoreDataStack.shared
    private let keychainService = KeychainService.shared
    private let locationService = LocationService.shared
    
    private var blockedUserIds: [String] {
        keychainService.getBlockedUserIds()
    }
    
    private init() {}
    
    // MARK: - Fetch Posts
    
    func fetchNearbyPosts(center: CLLocation, radiusMeters: Int) async throws -> [Post] {
        let context = coreDataStack.viewContext
        
        // First, get from CoreData
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "reports < 3")
        
        let entities = try context.fetch(request)
        var localPosts = entities.compactMap { $0.toPost() }
        
        // Filter by distance and blocked users
        localPosts = localPosts.filter { post in
            let distance = Distance.haversineDistance(from: center, to: post.location)
            return distance <= Double(radiusMeters) && !blockedUserIds.contains(post.userId)
        }
        
        // Sync with CloudKit in background (non-blocking)
        Task {
            await syncWithCloudKit(center: center, radiusMeters: radiusMeters)
        }
        
        return localPosts.sorted { $0.createdAt > $1.createdAt }
    }
    
    // MARK: - Fetch Posts by Channel (City/Neighborhood)
    
    func fetchPostsByChannel(city: String, neighborhood: String) async throws -> [Post] {
        let context = coreDataStack.viewContext
        
        // Get posts from CoreData filtered by city and neighborhood
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "city == %@ AND neighborhood == %@ AND reports < 3", city, neighborhood)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        let entities = try context.fetch(request)
        var posts = entities.compactMap { $0.toPost() }
        
        // Filter blocked users
        posts = posts.filter { !blockedUserIds.contains($0.userId) }
        
        // Sync with CloudKit in background
        Task {
            await syncChannelWithCloudKit(city: city, neighborhood: neighborhood)
        }
        
        return posts
    }
    
    func fetchPostsByCity(city: String) async throws -> [Post] {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "city == %@ AND reports < 3", city)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        let entities = try context.fetch(request)
        var posts = entities.compactMap { $0.toPost() }
        
        posts = posts.filter { !blockedUserIds.contains($0.userId) }
        
        return posts
    }
    
    // MARK: - Create Post
    
    func createPost(_ post: Post, imageData: Data?) async throws -> Post {
        let userId = keychainService.getOrCreateUserId()
        
        // Check rate limit
        let context = coreDataStack.viewContext
        guard RateLimiter.shared.canPost(context: context, userId: userId) else {
            throw PostRepositoryError.rateLimitExceeded
        }
        
        // Check profanity
        if Profanity.containsProfanity(post.title) || Profanity.containsProfanity(post.body) {
            throw PostRepositoryError.profanityDetected
        }
        
        // Downscale image if needed
        var processedImageData: Data? = imageData
        if let imageData = imageData {
            do {
                processedImageData = try ImageService.shared.downscaleImage(imageData)
            } catch {
                throw PostRepositoryError.imageProcessingFailed(error)
            }
        }
        
        // Save to CoreData first (optimistic UI)
        let entity = PostEntity(context: context)
        entity.update(from: post)
        entity.isDirty = true
        coreDataStack.save(context: context)
        
        // Sync to CloudKit (non-blocking - app works offline)
        Task {
            do {
                let syncedPost = try await cloudKitService.createPost(post, imageData: processedImageData)
                
                // Update CoreData with synced version
                let syncContext = coreDataStack.viewContext
                let syncRequest: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
                syncRequest.predicate = NSPredicate(format: "id == %@", post.id)
                
                if let syncEntity = try? syncContext.fetch(syncRequest).first {
                    syncEntity.update(from: syncedPost)
                    coreDataStack.save(context: syncContext)
                }
            } catch {
                // Keep dirty flag, will retry later
                print("CloudKit sync failed (will retry): \(error.localizedDescription)")
                // Don't throw - post is saved locally
            }
        }
        
        // Return the post immediately (optimistic UI)
        return post
    }
    
    // MARK: - Upvote
    
    func upvote(postId: String) async throws -> Bool {
        let userId = keychainService.getOrCreateUserId()
        let context = coreDataStack.viewContext
        
        // Check if already voted
        let voteRequest: NSFetchRequest<VoteEntity> = VoteEntity.fetchRequest()
        voteRequest.predicate = NSPredicate(format: "postId == %@ AND userId == %@", postId, userId)
        
        if try context.count(for: voteRequest) > 0 {
            return false // Already voted
        }
        
        // Get post
        let postRequest: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        postRequest.predicate = NSPredicate(format: "id == %@", postId)
        
        guard let entity = try context.fetch(postRequest).first,
              var post = entity.toPost() else {
            throw PostRepositoryError.postNotFound
        }
        
        // Increment upvote
        post.upvotes += 1
        entity.upvotes = Int32(post.upvotes)
        
        // Record vote
        let vote = VoteEntity(context: context)
        vote.postId = postId
        vote.userId = userId
        vote.createdAt = Date()
        
        coreDataStack.save(context: context)
        
        // Sync to CloudKit
        Task {
            do {
                _ = try await cloudKitService.updatePost(post)
                entity.lastSyncedAt = Date()
                coreDataStack.save(context: context)
            } catch {
                entity.isDirty = true
                coreDataStack.save(context: context)
            }
        }
        
        return true
    }
    
    // MARK: - Report
    
    func report(postId: String) async throws {
        let context = coreDataStack.viewContext
        
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", postId)
        
        guard let entity = try context.fetch(request).first,
              var post = entity.toPost() else {
            throw PostRepositoryError.postNotFound
        }
        
        post.reports += 1
        entity.reports = Int32(post.reports)
        
        // Hide if reports >= 3
        if post.reports >= 3 {
            // Post will be filtered out in fetchNearbyPosts
        }
        
        coreDataStack.save(context: context)
        
        // Sync to CloudKit
        Task {
            do {
                _ = try await cloudKitService.updatePost(post)
                entity.lastSyncedAt = Date()
                coreDataStack.save(context: context)
            } catch {
                entity.isDirty = true
                coreDataStack.save(context: context)
            }
        }
    }
    
    // MARK: - Sync
    
    private func syncWithCloudKit(center: CLLocation, radiusMeters: Int) async {
        do {
            let cloudPosts = try await cloudKitService.fetchPosts(near: center, radiusMeters: radiusMeters)
            let context = coreDataStack.viewContext
            
            for cloudPost in cloudPosts {
                // Filter blocked users
                if blockedUserIds.contains(cloudPost.userId) {
                    continue
                }
                
                // Filter by exact distance
                let distance = Distance.haversineDistance(from: center, to: cloudPost.location)
                if distance > Double(radiusMeters) {
                    continue
                }
                
                // Check if exists
                let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %@", cloudPost.id)
                
                if let existing = try context.fetch(request).first {
                    // Update if server is newer or if not dirty
                    if !existing.isDirty || (cloudPost.createdAt > existing.createdAt ?? Date.distantPast) {
                        existing.update(from: cloudPost)
                    }
                } else {
                    // Create new
                    let entity = PostEntity(context: context)
                    entity.update(from: cloudPost)
                }
            }
            
            // Sync dirty posts
            let dirtyRequest: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
            dirtyRequest.predicate = NSPredicate(format: "isDirty == YES")
            let dirtyPosts = try context.fetch(dirtyRequest)
            
            for entity in dirtyPosts {
                guard let post = entity.toPost() else { continue }
                do {
                    _ = try await cloudKitService.createPost(post, imageData: nil)
                    entity.isDirty = false
                    entity.lastSyncedAt = Date()
                } catch {
                    // Keep dirty, retry later
                }
            }
            
            coreDataStack.save(context: context)
        } catch {
            print("Sync error: \(error)")
        }
    }
    
    private func syncChannelWithCloudKit(city: String, neighborhood: String) async {
        // Sync posts by channel (city/neighborhood) from CloudKit
        // This is a simplified version - in production, you'd query CloudKit directly
        // For now, we'll just trigger a general sync and filter client-side
        guard let location = locationService.currentLocation else {
            return
        }
        
        // Use general sync - posts are already filtered by city/neighborhood in fetchPostsByChannel
        // In a full implementation, you'd add CloudKit query methods filtered by city/neighborhood
        do {
            let allPosts = try await cloudKitService.fetchPosts(near: location, radiusMeters: 50000)
            let context = coreDataStack.viewContext
            
            for cloudPost in allPosts {
                // Filter by city and neighborhood
                guard cloudPost.city == city && cloudPost.neighborhood == neighborhood else {
                    continue
                }
                
                // Filter blocked users
                if blockedUserIds.contains(cloudPost.userId) {
                    continue
                }
                
                // Check if exists
                let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %@", cloudPost.id)
                
                if let existing = try? context.fetch(request).first {
                    if !existing.isDirty || (cloudPost.createdAt > existing.createdAt ?? Date.distantPast) {
                        existing.update(from: cloudPost)
                    }
                } else {
                    let entity = PostEntity(context: context)
                    entity.update(from: cloudPost)
                }
            }
            
            coreDataStack.save(context: context)
        } catch {
            print("Channel sync error: \(error)")
        }
    }
}

enum PostRepositoryError: LocalizedError {
    case rateLimitExceeded
    case profanityDetected
    case imageProcessingFailed(Error)
    case syncFailed(Error)
    case postNotFound
    
    var errorDescription: String? {
        switch self {
        case .rateLimitExceeded:
            return "Günlük paylaşım limitine ulaştınız (3 paylaşım/gün)"
        case .profanityDetected:
            return "Paylaşımınız uygunsuz içerik içeriyor"
        case .imageProcessingFailed(let error):
            return "Görsel işlenemedi: \(error.localizedDescription)"
        case .syncFailed(let error):
            return "Yayınlanamadı, tekrar dene: \(error.localizedDescription)"
        case .postNotFound:
            return "Gönderi bulunamadı"
        }
    }
}
