import Foundation

struct Profanity {
    // Comprehensive Turkish profanity and inappropriate content list
    private static let badWords: [String] = [
        // Common Turkish profanity / slurs
        "amk", "aq", "mk", "oç", "orospu", "piç", "sik", "yarrak", "göt",
        "bok", "siktir", "pezevenk", "kahpe", "ibne", "gavat", "gerizekalı",
        "salak", "aptal", "mal", "dangalak", "hıyar", "kodumun", "anasını",
        "bacını", "ananı", "s2k", "s2m", "amına", "götün", "taşak",
        "kaltak", "fahişe", "şerefsiz", "namussuz", "puşt",
        "andaval", "haysiyetsiz", "alçak", "rezil", "kepaze",
        // Hate speech
        "ırkçı", "faşist",
        // Spam patterns
        "kazanmak için tıkla", "bedava iphone", "hemen kazan",
        // Common circumventions
        "a.m.k", "o.ç", "s.k", "a-m-k",
    ]

    // Normalized versions for better detection
    private static let normalizedBadWords: [String] = {
        badWords.map { normalizeText($0) }
    }()

    static func containsProfanity(_ text: String) -> Bool {
        let normalized = normalizeText(text)
        return normalizedBadWords.contains { word in
            normalized.contains(word)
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

    // Normalize text: lowercase, replace common character substitutions
    private static func normalizeText(_ text: String) -> String {
        var result = text.lowercased()
        let substitutions: [(String, String)] = [
            ("@", "a"), ("1", "i"), ("3", "e"), ("0", "o"),
            ("$", "s"), ("!", "i"), ("+", "t")
        ]
        for (from, to) in substitutions {
            result = result.replacingOccurrences(of: from, with: to)
        }
        result = result.replacingOccurrences(of: " ", with: "")
        result = result.replacingOccurrences(of: ".", with: "")
        result = result.replacingOccurrences(of: "-", with: "")
        return result
    }
}
