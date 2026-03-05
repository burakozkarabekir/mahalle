import SwiftUI

struct PostImage: View {
    let postId: String
    @State private var image: UIImage?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isLoading {
                ProgressView()
                    .frame(height: 200)
            } else {
                Color.gray.opacity(0.2)
                    .frame(height: 200)
            }
        }
        .task {
            await loadImage()
        }
    }
    
    private func loadImage() async {
        do {
            image = try await ImageService.shared.fetchImage(for: postId)
        } catch {
            print("Failed to load image: \(error)")
        }
        isLoading = false
    }
}

