// data/models/Post.kt
package com.mahalle.app.data.models

import java.util.Date

data class Post(
    val id: String,
    val userId: String,
    val title: String,
    val body: String,
    val category: PostCategory,
    val city: String,
    val neighborhood: String,
    val latitude: Double,
    val longitude: Double,
    val radiusMeters: Int = 3000,
    val imageAssetId: String? = null,
    val upvotes: Int = 0,
    val reports: Int = 0,
    val createdAt: Date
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
            return values().find { it.rawValue == rawValue } ?: GENERAL
        }
    }
}

