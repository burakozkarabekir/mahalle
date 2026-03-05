package com.mahalle.app.repositories

import android.content.Context
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.data.remote.FirebaseManager
import com.mahalle.app.services.UserIdentityService
import java.util.Date
import java.util.UUID
import kotlin.random.Random

class PostRepository(context: Context) {
    private val userIdentityService = UserIdentityService.getInstance(context.applicationContext)

    suspend fun fetchPostsByCity(city: String): List<Post> {
        return FirebaseManager.getPostsByCity(city)
    }

    suspend fun fetchPostsByChannel(city: String, neighborhood: String): List<Post> {
        return FirebaseManager.getPostsByChannel(city, neighborhood)
    }

    suspend fun fetchNearbyPosts(center: android.location.Location, radiusMeters: Int): List<Post> {
        return FirebaseManager.getPostsNearby(center.latitude, center.longitude, radiusMeters)
    }

    suspend fun createPost(post: Post, imageData: ByteArray?): Post {
        return FirebaseManager.savePost(post, imageData)
    }

    suspend fun upvote(postId: String): Boolean {
        val userId = userIdentityService.getOrCreateUserId()
        return FirebaseManager.upvotePost(postId, userId)
    }

    suspend fun deleteAllPosts() {
        val userId = userIdentityService.getOrCreateUserId()
        FirebaseManager.deleteUserPosts(userId)
    }

    suspend fun seedSamplePosts(
        city: String = "İstanbul",
        neighborhood: String = "Kadıköy",
        count: Int = 10
    ): Int {
        val userId = userIdentityService.getOrCreateUserId()
        val categories = listOf(
            PostCategory.LOST_FOUND,
            PostCategory.ANNOUNCEMENT,
            PostCategory.EVENT,
            PostCategory.HELP,
            PostCategory.GENERAL
        )
        val titles = listOf(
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
        )
        val bodies = listOf(
            "Siyah beyaz bir kedi kayboldu. Gören olursa haber verir misiniz?",
            "Yarın sabah 08:00-12:00 arası yol çalışması var, araçlarınızı taşıyın.",
            "Cumartesi 17:00'de parkta mahalle pikniği düzenleniyor, herkes davetli.",
            "Taşınma için akşam 19:00 civarı yardıma ihtiyacım var.",
            "Gece geç saatlerde yüksek ses için apartman yönetimine bilgi verildi.",
            "İçinde kimlik olan bir cüzdan bulundu, sahibine ulaştırmak istiyorum.",
            "Bu gece bakım çalışması nedeniyle kısa süreli elektrik kesintisi olabilir.",
            "Açık hava konseri için toplanma noktası meydan, giriş ücretsiz.",
            "Cumartesi sabah büyük eşyaları taşımak için 2 kişiye ihtiyaç var.",
            "Park çevresinde çöp birikmiş durumda, belediyeye bildirelim."
        )

        val baseLat = 41.0151
        val baseLon = 28.9795
        var inserted = 0

        for (i in 0 until count.coerceAtMost(titles.size)) {
            val offset = (i + 1) * 0.0015
            val lat = baseLat + Random.nextDouble(-offset, offset)
            val lon = baseLon + Random.nextDouble(-offset, offset)

            val post = Post(
                id = UUID.randomUUID().toString(),
                userId = userId,
                title = titles[i],
                body = bodies[i],
                category = categories[i % categories.size],
                city = city,
                neighborhood = neighborhood,
                latitude = lat,
                longitude = lon,
                radiusMeters = 3000,
                imageAssetId = null,
                upvotes = Random.nextInt(0, 11),
                reports = 0,
                createdAt = Date(System.currentTimeMillis() - (i * 60 * 60 * 1000L))
            )

            FirebaseManager.savePost(post, null)
            inserted++
        }

        return inserted
    }

    companion object {
        @Volatile
        private var INSTANCE: PostRepository? = null

        fun getInstance(context: Context): PostRepository {
            return INSTANCE ?: synchronized(this) {
                val instance = PostRepository(context.applicationContext)
                INSTANCE = instance
                instance
            }
        }
    }
}
