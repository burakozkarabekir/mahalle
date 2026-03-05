import CoreData
import Foundation

class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()
    
    lazy var persistentContainer: NSPersistentContainer = {
        // Create managed object model manually from the xcdatamodeld
        // Try to load compiled model (.momd), if not found, create programmatically
        guard Bundle.main.url(forResource: "MahalleModel", withExtension: "momd") != nil else {
            print("⚠️ CoreData model .momd not found in bundle")
            print("📦 Creating CoreData model programmatically...")
            // Create model programmatically - this ensures the app works
            return createBasicContainer()
        }
        
        let container = NSPersistentContainer(name: "MahalleModel")
        
        // Use SQLite store with a file URL
        let storeURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Mahalle.sqlite")
        let description = NSPersistentStoreDescription(url: storeURL)
        description.type = NSSQLiteStoreType
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { description, error in
            if let error = error {
                print("❌ Core Data store failed to load: \(error.localizedDescription)")
                // Try to delete and recreate
                if let url = description.url {
                    try? FileManager.default.removeItem(at: url)
                }
                // Fallback to in-memory
                container.persistentStoreDescriptions = [{
                    let desc = NSPersistentStoreDescription()
                    desc.type = NSInMemoryStoreType
                    return desc
                }()]
                container.loadPersistentStores { _, error in
                    if let error = error {
                        print("❌ In-memory store also failed: \(error.localizedDescription)")
                    } else {
                        print("✅ Using in-memory store as fallback")
                    }
                }
            } else {
                print("✅ Core Data store loaded successfully at: \(description.url?.path ?? "unknown")")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    private func createBasicContainer() -> NSPersistentContainer {
        // Create a minimal model programmatically if xcdatamodeld is not found
        let model = NSManagedObjectModel()
        
        // PostEntity
        let postEntity = NSEntityDescription()
        postEntity.name = "PostEntity"
        postEntity.managedObjectClassName = "PostEntity"
        
        let attributes: [(String, NSAttributeType)] = [
            ("id", .stringAttributeType),
            ("userId", .stringAttributeType),
            ("title", .stringAttributeType),
            ("body", .stringAttributeType),
            ("category", .stringAttributeType),
            ("city", .stringAttributeType),
            ("neighborhood", .stringAttributeType),
            ("latitude", .doubleAttributeType),
            ("longitude", .doubleAttributeType),
            ("radiusMeters", .integer32AttributeType),
            ("imageAssetId", .stringAttributeType),
            ("upvotes", .integer32AttributeType),
            ("reports", .integer32AttributeType),
            ("createdAt", .dateAttributeType),
            ("lastSyncedAt", .dateAttributeType),
            ("isDirty", .booleanAttributeType)
        ]
        
        postEntity.properties = attributes.map { name, type in
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = true
            return attr
        }
        
        // UserEntity
        let userEntity = NSEntityDescription()
        userEntity.name = "UserEntity"
        userEntity.managedObjectClassName = "UserEntity"
        
        let userAttributes: [(String, NSAttributeType)] = [
            ("id", .stringAttributeType),
            ("nickname", .stringAttributeType),
            ("createdAt", .dateAttributeType),
            ("blockedUserIds", .transformableAttributeType),
            ("lastSyncedAt", .dateAttributeType)
        ]
        
        userEntity.properties = userAttributes.map { name, type in
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = true
            // Configure transformable attribute to use secure unarchiving
            if name == "blockedUserIds" && type == .transformableAttributeType {
                attr.valueTransformerName = "NSSecureUnarchiveFromDataTransformer"
            }
            return attr
        }
        
        // CommentEntity
        let commentEntity = NSEntityDescription()
        commentEntity.name = "CommentEntity"
        commentEntity.managedObjectClassName = "CommentEntity"
        
        let commentAttributes: [(String, NSAttributeType)] = [
            ("id", .stringAttributeType),
            ("postId", .stringAttributeType),
            ("userId", .stringAttributeType),
            ("body", .stringAttributeType),
            ("createdAt", .dateAttributeType),
            ("lastSyncedAt", .dateAttributeType),
            ("isDirty", .booleanAttributeType)
        ]
        
        commentEntity.properties = commentAttributes.map { name, type in
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = true
            return attr
        }
        
        // VoteEntity
        let voteEntity = NSEntityDescription()
        voteEntity.name = "VoteEntity"
        voteEntity.managedObjectClassName = "VoteEntity"
        
        let voteAttributes: [(String, NSAttributeType)] = [
            ("postId", .stringAttributeType),
            ("userId", .stringAttributeType),
            ("createdAt", .dateAttributeType)
        ]
        
        voteEntity.properties = voteAttributes.map { name, type in
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = true
            return attr
        }
        
        model.entities = [postEntity, userEntity, commentEntity, voteEntity]
        
        let container = NSPersistentContainer(name: "MahalleModel", managedObjectModel: model)
        let description = NSPersistentStoreDescription()
        description.type = NSSQLiteStoreType
        description.url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Mahalle.sqlite")
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { _, error in
            if let error = error {
                print("❌ Programmatic Core Data store failed: \(error.localizedDescription)")
            } else {
                print("✅ Using programmatically created Core Data model")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    func save() {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Core Data save error: \(error.localizedDescription)")
            }
        }
    }
    
    func save(context: NSManagedObjectContext) {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Core Data save error: \(error.localizedDescription)")
            }
        }
    }
}

