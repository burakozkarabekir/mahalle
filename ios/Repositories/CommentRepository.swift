import Foundation
import CoreData
import CloudKit

@MainActor
class CommentRepository: ObservableObject {
    static let shared = CommentRepository()
    
    private let cloudKitService = CloudKitService.shared
    private let coreDataStack = CoreDataStack.shared
    private let keychainService = KeychainService.shared
    
    private var blockedUserIds: [String] {
        keychainService.getBlockedUserIds()
    }
    
    private init() {}
    
    // MARK: - Fetch Comments
    
    func fetchComments(for postId: String) async throws -> [Comment] {
        let context = coreDataStack.viewContext
        
        // Get from CoreData
        let request: NSFetchRequest<CommentEntity> = CommentEntity.fetchRequest()
        request.predicate = NSPredicate(format: "postId == %@", postId)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        
        let entities = try context.fetch(request)
        var comments = entities.compactMap { $0.toComment() }
        
        // Filter blocked users
        comments = comments.filter { !blockedUserIds.contains($0.userId) }
        
        // Sync with CloudKit
        Task {
            await syncCommentsWithCloudKit(postId: postId)
        }
        
        return comments
    }
    
    // MARK: - Create Comment
    
    func createComment(_ comment: Comment) async throws -> Comment {
        // Check profanity
        if Profanity.containsProfanity(comment.body) {
            throw CommentRepositoryError.profanityDetected
        }
        
        let context = coreDataStack.viewContext
        
        // Save to CoreData first
        let entity = CommentEntity(context: context)
        entity.update(from: comment)
        entity.isDirty = true
        coreDataStack.save(context: context)
        
        // Sync to CloudKit
        do {
            let syncedComment = try await cloudKitService.createComment(comment)
            entity.update(from: syncedComment)
            coreDataStack.save(context: context)
            return syncedComment
        } catch {
            throw CommentRepositoryError.syncFailed(error)
        }
    }
    
    // MARK: - Sync
    
    private func syncCommentsWithCloudKit(postId: String) async {
        do {
            let cloudComments = try await cloudKitService.fetchComments(for: postId)
            let context = coreDataStack.viewContext
            
            for cloudComment in cloudComments {
                // Filter blocked users
                if blockedUserIds.contains(cloudComment.userId) {
                    continue
                }
                
                // Check if exists
                let request: NSFetchRequest<CommentEntity> = CommentEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %@", cloudComment.id)
                
                if let existing = try context.fetch(request).first {
                    if !existing.isDirty || (cloudComment.createdAt > existing.createdAt ?? Date.distantPast) {
                        existing.update(from: cloudComment)
                    }
                } else {
                    let entity = CommentEntity(context: context)
                    entity.update(from: cloudComment)
                }
            }
            
            // Sync dirty comments
            let dirtyRequest: NSFetchRequest<CommentEntity> = CommentEntity.fetchRequest()
            dirtyRequest.predicate = NSPredicate(format: "isDirty == YES AND postId == %@", postId)
            let dirtyComments = try context.fetch(dirtyRequest)
            
            for entity in dirtyComments {
                guard let comment = entity.toComment() else { continue }
                do {
                    _ = try await cloudKitService.createComment(comment)
                    entity.isDirty = false
                    entity.lastSyncedAt = Date()
                } catch {
                    // Keep dirty
                }
            }
            
            coreDataStack.save(context: context)
        } catch {
            print("Comment sync error: \(error)")
        }
    }
}

enum CommentRepositoryError: LocalizedError {
    case profanityDetected
    case syncFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .profanityDetected:
            return "Yorumunuz uygunsuz içerik içeriyor"
        case .syncFailed(let error):
            return "Yorum yayınlanamadı: \(error.localizedDescription)"
        }
    }
}

