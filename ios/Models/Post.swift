import Foundation
import CoreLocation

struct Post: Codable, Identifiable {
    let id: String
    let userId: String
    var title: String
    var body: String
    let category: PostCategory
    let city: String
    let neighborhood: String
    let latitude: Double
    let longitude: Double
    var radiusMeters: Int
    var imageAssetId: String?
    var upvotes: Int
    var reports: Int
    let createdAt: Date
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
    
    var locationDisplay: String {
        "\(neighborhood), \(city)"
    }
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        title: String,
        body: String,
        category: PostCategory,
        city: String,
        neighborhood: String,
        latitude: Double,
        longitude: Double,
        radiusMeters: Int = 3000,
        imageAssetId: String? = nil,
        upvotes: Int = 0,
        reports: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.title = title
        self.body = body
        self.category = category
        self.city = city
        self.neighborhood = neighborhood
        self.latitude = latitude
        self.longitude = longitude
        self.radiusMeters = radiusMeters
        self.imageAssetId = imageAssetId
        self.upvotes = upvotes
        self.reports = reports
        self.createdAt = createdAt
    }
}

