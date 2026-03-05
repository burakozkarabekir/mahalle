import XCTest
@testable import Mahalle

final class ProfanityTests: XCTestCase {
    func testContainsProfanity() {
        // Note: Add actual profanity words to test
        XCTAssertFalse(Profanity.containsProfanity("Merhaba komşu"))
        XCTAssertFalse(Profanity.containsProfanity("Kayıp kedi"))
    }
    
    func testFilterProfanity() {
        let text = "Merhaba"
        let filtered = Profanity.filterProfanity(text)
        XCTAssertEqual(text, filtered)
    }
}

