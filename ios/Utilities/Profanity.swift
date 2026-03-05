import Foundation

struct Profanity {
    private static let badWords: [String] = [
        // Turkish profanity list - basic examples
        "küfür", "hakaret", // Add more as needed
    ]
    
    static func containsProfanity(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        return badWords.contains { word in
            lowercased.contains(word)
        }
    }
    
    static func filterProfanity(_ text: String) -> String {
        var filtered = text
        for word in badWords {
            filtered = filtered.replacingOccurrences(
                of: word,
                with: String(repeating: "*", count: word.count),
                options: .caseInsensitive
            )
        }
        return filtered
    }
}

