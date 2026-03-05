import Foundation

struct Comment: Codable, Identifiable {
    let id: String
    let postId: String
    let userId: String
    var body: String
    let createdAt: Date
    
    init(
        id: String = UUID().uuidString,
        postId: String,
        userId: String,
        body: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.postId = postId
        self.userId = userId
        self.body = body
        self.createdAt = createdAt
    }
}

