import Foundation
import CoreLocation
import CoreData

#if DEBUG
class SeedData {
    @discardableResult
    static func seedSamplePosts(
        context: NSManagedObjectContext,
        center: CLLocation,
        city: String = "İstanbul",
        neighborhood: String = "Kadıköy"
    ) -> Int {
        let categories: [PostCategory] = [.lostFound, .warning, .event, .help, .complaint]
        let titles = [
            "Kayıp kedi",
            "Yol çalışması uyarısı",
            "Mahalle pikniği",
            "Yardım lazım",
            "Komşu şikayeti",
            "Buluntu cüzdan",
            "Gürültü uyarısı",
            "Konser etkinliği",
            "Nakliye yardımı",
            "Çevre kirliliği şikayeti"
        ]
        
        let bodies = [
            "Siyah beyaz kedi kayboldu. Görenler lütfen haber versin.",
            "Yarın sabah yol çalışması yapılacak, araçlarınızı başka yere park edin.",
            "Bu hafta sonu parkta piknik düzenliyoruz, herkes davetli!",
            "Taşınma için yardıma ihtiyacım var, yardımcı olabilecek var mı?",
            "Komşu sürekli gürültü yapıyor, çözüm bulunmalı.",
            "Cüzdan buldum, sahibi lütfen ulaşsın.",
            "Gece geç saatlerde gürültü yapmayın lütfen.",
            "Cumartesi akşamı konser var, herkesi bekleriz.",
            "Eşya taşımak için yardıma ihtiyacım var.",
            "Çevre kirliliği konusunda şikayetim var, yetkililer müdahale etmeli."
        ]

        let userId = KeychainService.shared.getOrCreateUserId()
        var insertedCount = 0
        
        for i in 0..<10 {
            let category = categories[i % categories.count]
            let offset = Double(i + 1) * 0.0015 // keeps posts within same local channel/radius
            let lat = center.coordinate.latitude + Double.random(in: -offset...offset)
            let lon = center.coordinate.longitude + Double.random(in: -offset...offset)
            
            let post = Post(
                userId: userId,
                title: titles[i],
                body: bodies[i],
                category: category,
                city: city,
                neighborhood: neighborhood,
                latitude: lat,
                longitude: lon,
                radiusMeters: 3000,
                upvotes: Int.random(in: 0...10),
                reports: 0,
                createdAt: Date().addingTimeInterval(-Double(i * 3600))
            )
            
            let entity = PostEntity(context: context)
            entity.update(from: post)
            insertedCount += 1
        }
        
        do {
            try context.save()
            return insertedCount
        } catch {
            print("Failed to seed data: \(error)")
            context.rollback()
            return 0
        }
    }
}
#endif
