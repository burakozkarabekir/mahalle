import SwiftUI

struct PostImage: View {
    let postId: String
    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var loadFailed = false

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isLoading {
                ProgressView()
                    .frame(height: 200)
            } else if loadFailed {
                VStack(spacing: 8) {
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Görsel yüklenemedi")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Button("Tekrar Dene") {
                        Task { await loadImage() }
                    }
                    .font(.caption)
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .task {
            await loadImage()
        }
    }

    private func loadImage() async {
        isLoading = true
        loadFailed = false
        do {
            image = try await ImageService.shared.fetchImage(for: postId)
            if image == nil {
                loadFailed = true
            }
        } catch {
            loadFailed = true
            print("Failed to load image: \(error)")
        }
        isLoading = false
    }
}
