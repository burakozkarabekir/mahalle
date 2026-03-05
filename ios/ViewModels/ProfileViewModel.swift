import Foundation

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var nickname: String = ""
    @Published var isEditing = false
    
    private let userRepository = UserRepository.shared
    
    init() {
        self.user = userRepository.getCurrentUser()
        self.nickname = user.nickname
    }
    
    func updateNickname() {
        user.nickname = nickname.isEmpty ? "Komşu" : nickname
        userRepository.updateUser(user)
        isEditing = false
    }
    
    func refresh() {
        user = userRepository.getCurrentUser()
        nickname = user.nickname
    }
}

