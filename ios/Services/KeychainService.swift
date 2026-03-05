import Foundation
import Security

class KeychainService {
    static let shared = KeychainService()
    
    private let userIdKey = "com.mahalle.userId"
    private let blockedUserIdsKey = "com.mahalle.blockedUserIds"
    
    private init() {}
    
    func getOrCreateUserId() -> String {
        if let userId = getUserId() {
            return userId
        }
        let newUserId = UUID().uuidString
        saveUserId(newUserId)
        return newUserId
    }
    
    func getUserId() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: userIdKey,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let userId = String(data: data, encoding: .utf8) {
            return userId
        }
        return nil
    }
    
    private func saveUserId(_ userId: String) {
        let data = userId.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: userIdKey,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func getBlockedUserIds() -> [String] {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: blockedUserIdsKey,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let blockedIds = try? JSONDecoder().decode([String].self, from: data) {
            return blockedIds
        }
        return []
    }
    
    func saveBlockedUserIds(_ ids: [String]) {
        guard let data = try? JSONEncoder().encode(ids) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: blockedUserIdsKey,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func addBlockedUserId(_ userId: String) {
        var blocked = getBlockedUserIds()
        if !blocked.contains(userId) {
            blocked.append(userId)
            saveBlockedUserIds(blocked)
        }
    }
}
