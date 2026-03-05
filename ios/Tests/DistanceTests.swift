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
        XCTAssertGreaterThan(distance, 300000)
        XCTAssertLessThan(distance, 400000)
    }

    func testFormatDistance() {
        XCTAssertEqual(Distance.formatDistance(500), "500 m")
        XCTAssertEqual(Distance.formatDistance(1500), "1.5 km")
        XCTAssertEqual(Distance.formatDistance(0), "0 m")
    }

    func testSameLocation() {
        let loc = CLLocation(latitude: 41.0082, longitude: 28.9784)
        let distance = Distance.haversineDistance(from: loc, to: loc)
        XCTAssertEqual(distance, 0, accuracy: 1) // within 1 meter
    }

    func testShortDistance() {
        // Two points ~100m apart in Istanbul
        let pointA = CLLocation(latitude: 41.0082, longitude: 28.9784)
        let pointB = CLLocation(latitude: 41.0091, longitude: 28.9784) // ~100m north

        let distance = Distance.haversineDistance(from: pointA, to: pointB)
        XCTAssertGreaterThan(distance, 50)
        XCTAssertLessThan(distance, 200)
    }

    func testFormatDistanceKilometers() {
        // Large distance should show km
        let formatted = Distance.formatDistance(5000)
        XCTAssertTrue(formatted.contains("km"))
    }

    func testFormatDistanceMeters() {
        // Small distance should show meters
        let formatted = Distance.formatDistance(500)
        XCTAssertTrue(formatted.contains("m"))
        XCTAssertFalse(formatted.contains("km"))
    }
}
