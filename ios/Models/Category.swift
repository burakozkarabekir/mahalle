import Foundation

enum PostCategory: String, CaseIterable, Codable {
    case lostFound = "lostFound"
    case warning = "warning"
    case event = "event"
    case help = "help"
    case complaint = "complaint"
    
    var displayName: String {
        switch self {
        case .lostFound: return "Kayıp & Buluntu"
        case .warning: return "Uyarı"
        case .event: return "Etkinlik"
        case .help: return "Yardım"
        case .complaint: return "Şikayet"
        }
    }
    
    var emoji: String {
        switch self {
        case .lostFound: return "🔍"
        case .warning: return "⚠️"
        case .event: return "🎉"
        case .help: return "🤝"
        case .complaint: return "📢"
        }
    }
}

