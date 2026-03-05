import Foundation
import UIKit
import CoreImage
import CloudKit

class ImageService {
    static let shared = ImageService()
    private let maxImageSize: Int = 3 * 1024 * 1024 // 3 MB
    private let maxDimension: CGFloat = 1920
    private let cloudKitService = CloudKitService.shared
    
    private init() {}
    
    func downscaleImage(_ imageData: Data) throws -> Data {
        guard let image = UIImage(data: imageData) else {
            throw ImageServiceError.invalidImage
        }
        
        var scaledImage = image
        
        // Downscale if too large
        if image.size.width > maxDimension || image.size.height > maxDimension {
            let scale = min(maxDimension / image.size.width, maxDimension / image.size.height)
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            scaledImage = UIGraphicsGetImageFromCurrentImageContext() ?? image
            UIGraphicsEndImageContext()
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
        let container = CKContainer(identifier: "iCloud.com.bozkarabekir.mahalle")
        let database = container.publicCloudDatabase
        let recordID = CKRecord.ID(recordName: postId)
        
        do {
            let record = try await database.record(for: recordID)
            if let asset = record["imageAsset"] as? CKAsset,
               let fileURL = asset.fileURL,
               let imageData = try? Data(contentsOf: fileURL),
               let image = UIImage(data: imageData) {
                return image
            }
        } catch {
            print("Error fetching image: \(error)")
        }
        
        return nil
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
