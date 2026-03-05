import Foundation
import UIKit
import CloudKit

class ImageService {
    static let shared = ImageService()
    private let maxImageSize: Int = 3 * 1024 * 1024 // 3 MB
    private let maxDimension: CGFloat = 1920
    private let cloudKitService = CloudKitService.shared

    // In-memory image cache
    private let imageCache = NSCache<NSString, UIImage>()

    private init() {
        imageCache.countLimit = 50
        imageCache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }

    func downscaleImage(_ imageData: Data) throws -> Data {
        guard let image = UIImage(data: imageData) else {
            throw ImageServiceError.invalidImage
        }

        var scaledImage = image

        // Downscale if too large using modern API
        if image.size.width > maxDimension || image.size.height > maxDimension {
            let scale = min(maxDimension / image.size.width, maxDimension / image.size.height)
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

            let renderer = UIGraphicsImageRenderer(size: newSize)
            scaledImage = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        }

        // Compress to JPEG
        var compression: CGFloat = 0.8
        var data = scaledImage.jpegData(compressionQuality: compression)

        // Reduce quality until under size limit
        while let imageData = data, imageData.count > maxImageSize && compression > 0.1 {
            compression -= 0.1
            data = scaledImage.jpegData(compressionQuality: compression)
        }

        guard let finalData = data, finalData.count <= maxImageSize else {
            throw ImageServiceError.imageTooLarge
        }

        return finalData
    }

    func validateImageSize(_ data: Data) -> Bool {
        return data.count <= maxImageSize
    }

    func fetchImage(for postId: String) async throws -> UIImage? {
        // Check cache first
        let cacheKey = postId as NSString
        if let cached = imageCache.object(forKey: cacheKey) {
            return cached
        }

        let container = CKContainer.default()
        let database = container.publicCloudDatabase
        let recordID = CKRecord.ID(recordName: postId)

        do {
            let record = try await database.record(for: recordID)
            if let asset = record["imageAsset"] as? CKAsset,
               let fileURL = asset.fileURL,
               let imageData = try? Data(contentsOf: fileURL),
               let image = UIImage(data: imageData) {
                // Store in cache
                imageCache.setObject(image, forKey: cacheKey, cost: imageData.count)
                return image
            }
        } catch {
            print("Error fetching image: \(error)")
        }

        return nil
    }

    func clearCache() {
        imageCache.removeAllObjects()
    }
}

enum ImageServiceError: LocalizedError {
    case invalidImage
    case imageTooLarge

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Geçersiz görsel formatı"
        case .imageTooLarge:
            return "Görsel çok büyük (maksimum 3 MB)"
        }
    }
}
