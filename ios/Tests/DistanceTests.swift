import XCTest
import CoreLocation
@testable import Mahalle

final class DistanceTests: XCTestCase {
    func testHaversineDistance() {
        // Istanbul coordinates
        let istanbul = CLLocation(latitude: 41.0082, longitude: 28.9784)
        // Ankara coordinates (approximately 350km away)
        let ankara = CLLocation(latitude: 39.9334, longitude: 32.8597)
        
        let distance = Distance.haversineDistance(from: istanbul, to: ankara)
        
        // Should be approximately 350km (with some tolerance)
        XCTAssertGreaterThan(distance, 300000) // > 300km
        XCTAssertLessThan(distance, 400000) // < 400km
    }
    
    func testFormatDistance() {
        XCTAssertEqual(Distance.formatDistance(500), "500 m")
        XCTAssertEqual(Distance.formatDistance(1500), "1.5 km")
        XCTAssertEqual(Distance.formatDistance(0), "0 m")
    }
}

