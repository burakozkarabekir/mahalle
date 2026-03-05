import Foundation
import CoreLocation

@MainActor
class PostDetailViewModel: ObservableObject {
    @Published var post: Post
    @Published var comments: [Comment] = []
    @Published var newCommentText: String = ""
    @Published var isLoading = false
    @Published var isUpvoting = false
    @Published var errorMessage: String?
    @Published var distance: Double?

    private let commentRepository = CommentRepository.shared
    private let postRepository = PostRepository.shared
    private let locationService = LocationService.shared

    init(post: Post) {
        self.post = post
        updateDistance()
    }

    func loadComments() async {
        isLoading = true
        errorMessage = nil

        do {
            comments = try await commentRepository.fetchComments(for: post.id)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func addComment() async {
        guard !newCommentText.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let userId = KeychainService.shared.getOrCreateUserId()
        let comment = Comment(
            postId: post.id,
            userId: userId,
            body: newCommentText.trimmingCharacters(in: .whitespaces)
        )

        isLoading = true
        errorMessage = nil

        do {
            let newComment = try await commentRepository.createComment(comment)
            comments.append(newComment)
            newCommentText = ""
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func upvote() async {
        guard !isUpvoting else { return }
        isUpvoting = true
        defer { isUpvoting = false }

        do {
            let didUpvote = try await postRepository.upvote(postId: post.id)
            if didUpvote {
                post.upvotes += 1
            } else {
                errorMessage = "Bu gönderiyi zaten beğendin"
                clearErrorAfterDelay()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func report(reason: String = "general") async {
        do {
            try await postRepository.report(postId: post.id)
            post.reports += 1
            errorMessage = "Şikayetiniz alındı. Teşekkürler!"
            clearErrorAfterDelay()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func blockUser() {
        UserRepository.shared.blockUser(post.userId)
    }

    private func updateDistance() {
        guard let userLocation = locationService.currentLocation else { return }
        distance = Distance.haversineDistance(from: userLocation, to: post.location)
    }

    private func clearErrorAfterDelay() {
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            errorMessage = nil
        }
    }
}
