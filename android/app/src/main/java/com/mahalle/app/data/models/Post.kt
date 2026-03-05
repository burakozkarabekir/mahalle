// data/models/Post.kt
package com.mahalle.app.data.models

import java.util.Date

data class Post(
    val id: String = "",
    val userId: String = "",
    val title: String = "",
    val body: String = "",
    val category: PostCategory = PostCategory.GENERAL,
    val city: String = "İstanbul",
    val neighborhood: String = "Kadıköy",
    val latitude: Double = 0.0,
    val longitude: Double = 0.0,
    val radiusMeters: Int = 3000,
    val imageAssetId: String? = null,
    val upvotes: Int = 0,
    val reports: Int = 0,
    val createdAt: Date = Date()
) {
    val location: Pair<Double, Double> get() = Pair(latitude, longitude)

    val locationDisplay: String
        get() = "$neighborhood, $city"

    val coordinate: com.google.android.gms.maps.model.LatLng
        get() = com.google.android.gms.maps.model.LatLng(latitude, longitude)
}

enum class PostCategory(val emoji: String, val displayName: String, val rawValue: String) {
    LOST_FOUND("🔍", "Kayıp Eşya", "lostFound"),
    EVENT("🎉", "Etkinlik", "event"),
    ANNOUNCEMENT("📢", "Duyuru", "announcement"),
    HELP("🙋", "Yardım", "help"),
    GENERAL("💬", "Genel", "general");

    companion object {
        fun fromRawValue(rawValue: String): PostCategory {
            return entries.find { it.rawValue == rawValue } ?: GENERAL
        }
    }
}
