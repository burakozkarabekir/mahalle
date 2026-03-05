import Foundation

struct City: Identifiable, Hashable {
    let id: String
    let name: String
    let neighborhoods: [String]
    
    static let turkishCities: [City] = [
        City(id: "istanbul", name: "İstanbul", neighborhoods: [
            "Kadıköy", "Beşiktaş", "Şişli", "Beyoğlu", "Üsküdar", "Bakırköy",
            "Maltepe", "Kartal", "Pendik", "Ataşehir", "Ümraniye", "Sarıyer",
            "Beylikdüzü", "Bahçelievler", "Zeytinburnu", "Fatih", "Eyüpsultan",
            "Gaziosmanpaşa", "Sultangazi", "Başakşehir", "Esenyurt", "Avcılar"
        ]),
        City(id: "ankara", name: "Ankara", neighborhoods: [
            "Çankaya", "Keçiören", "Yenimahalle", "Mamak", "Sincan", "Altındağ",
            "Etimesgut", "Pursaklar", "Gölbaşı", "Polatlı", "Beypazarı"
        ]),
        City(id: "izmir", name: "İzmir", neighborhoods: [
            "Bornova", "Karşıyaka", "Konak", "Buca", "Çiğli", "Gaziemir",
            "Bayraklı", "Alsancak", "Karataş", "Göztepe", "Narlıdere"
        ]),
        City(id: "antalya", name: "Antalya", neighborhoods: [
            "Muratpaşa", "Kepez", "Konyaaltı", "Alanya", "Manavgat", "Kaş"
        ]),
        City(id: "bursa", name: "Bursa", neighborhoods: [
            "Osmangazi", "Nilüfer", "Yıldırım", "Mudanya", "Gemlik"
        ]),
        City(id: "adana", name: "Adana", neighborhoods: [
            "Seyhan", "Çukurova", "Yüreğir", "Karaisalı"
        ]),
        City(id: "gaziantep", name: "Gaziantep", neighborhoods: [
            "Şahinbey", "Şehitkamil", "Nizip"
        ]),
        City(id: "konya", name: "Konya", neighborhoods: [
            "Selçuklu", "Karatay", "Meram"
        ]),
        City(id: "mersin", name: "Mersin", neighborhoods: [
            "Akdeniz", "Mezitli", "Yenişehir", "Toroslar"
        ]),
        City(id: "kocaeli", name: "Kocaeli", neighborhoods: [
            "İzmit", "Gebze", "Darıca", "Körfez"
        ])
    ]
    
    static func findCity(byName name: String) -> City? {
        return turkishCities.first { $0.name == name }
    }
    
    static func findNeighborhoods(forCity cityName: String) -> [String] {
        return findCity(byName: cityName)?.neighborhoods ?? []
    }
}

