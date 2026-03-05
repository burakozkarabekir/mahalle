// data/local/database/entities/PostEntity.kt
package com.mahalle.app.data.local.database.entities

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.Date

@Entity(tableName = "posts")
data class PostEntity(
    @PrimaryKey
    val id: String,
    val userId: String,
    val title: String,
    val body: String,
    val category: String,
    val city: String,
    val neighborhood: String,
    val latitude: Double,
    val longitude: Double,
    val radiusMeters: Int = 3000,
    val imageAssetId: String? = null,
    val upvotes: Int = 0,
    val reports: Int = 0,
    val createdAt: Long,
    val lastSyncedAt: Long? = null,
    val isDirty: Boolean = false
) {
    fun toPost(): com.mahalle.app.data.models.Post {
        return com.mahalle.app.data.models.Post(
            id = id,
            userId = userId,
            title = title,
            body = body,
            category = com.mahalle.app.data.models.PostCategory.fromRawValue(category),
            city = city,
            neighborhood = neighborhood,
            latitude = latitude,
            longitude = longitude,
            radiusMeters = radiusMeters,
            imageAssetId = imageAssetId,
            upvotes = upvotes,
            reports = reports,
            createdAt = Date(createdAt)
        )
    }
    
    companion object {
        fun fromPost(post: com.mahalle.app.data.models.Post): PostEntity {
            return PostEntity(
                id = post.id,
                userId = post.userId,
                title = post.title,
                body = post.body,
                category = post.category.rawValue,
                city = post.city,
                neighborhood = post.neighborhood,
                latitude = post.latitude,
                longitude = post.longitude,
                radiusMeters = post.radiusMeters,
                imageAssetId = post.imageAssetId,
                upvotes = post.upvotes,
                reports = post.reports,
                createdAt = post.createdAt.time,
                lastSyncedAt = null,
                isDirty = false
            )
        }
    }
}

