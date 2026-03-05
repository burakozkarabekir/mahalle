import Foundation

struct User: Codable, Identifiable {
    let id: String
    var nickname: String
    let createdAt: Date
    var blockedUserIds: [String]
    
    init(id: String = UUID().uuidString, nickname: String = "Komşu", createdAt: Date = Date(), blockedUserIds: [String] = []) {
        self.id = id
        self.nickname = nickname
        self.createdAt = createdAt
        self.blockedUserIds = blockedUserIds
    }
}

