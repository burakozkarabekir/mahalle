import XCTest
@testable import Mahalle

final class ProfanityTests: XCTestCase {
    func testCleanTextNotFlagged() {
        XCTAssertFalse(Profanity.containsProfanity("Merhaba komşu"))
        XCTAssertFalse(Profanity.containsProfanity("Kayıp kedi"))
        XCTAssertFalse(Profanity.containsProfanity("Bugün hava güzel"))
        XCTAssertFalse(Profanity.containsProfanity("Yardım lazım"))
    }

    func testProfanityDetected() {
        XCTAssertTrue(Profanity.containsProfanity("Bu adam orospu"))
        XCTAssertTrue(Profanity.containsProfanity("siktir git"))
        XCTAssertTrue(Profanity.containsProfanity("AMK ne yapıyorsun"))
        XCTAssertTrue(Profanity.containsProfanity("şerefsiz herif"))
    }

    func testProfanityWithSubstitutions() {
        XCTAssertTrue(Profanity.containsProfanity("a.m.k yapma"))
        XCTAssertTrue(Profanity.containsProfanity("o.ç herif"))
    }

    func testFilterProfanity() {
        let text = "Merhaba"
        let filtered = Profanity.filterProfanity(text)
        XCTAssertEqual(text, filtered)
    }

    func testFilterReplacesWithAsterisks() {
        let filtered = Profanity.filterProfanity("Sen şerefsiz birisin")
        XCTAssertFalse(filtered.contains("şerefsiz"))
        XCTAssertTrue(filtered.contains("***"))
    }

    func testEmptyString() {
        XCTAssertFalse(Profanity.containsProfanity(""))
        XCTAssertEqual(Profanity.filterProfanity(""), "")
    }
}
