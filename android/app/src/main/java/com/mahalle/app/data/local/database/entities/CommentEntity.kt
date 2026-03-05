// data/local/database/entities/CommentEntity.kt
package com.mahalle.app.data.local.database.entities

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.util.Date

@Entity(tableName = "comments")
data class CommentEntity(
    @PrimaryKey
    val id: String,
    val postId: String,
    val userId: String,
    val body: String,
    val createdAt: Long,
    val lastSyncedAt: Long? = null,
    val isDirty: Boolean = false
) {
    fun toComment(): com.mahalle.app.data.models.Comment {
        return com.mahalle.app.data.models.Comment(
            id = id,
            postId = postId,
            userId = userId,
            body = body,
            createdAt = Date(createdAt)
        )
    }
    
    companion object {
        fun fromComment(comment: com.mahalle.app.data.models.Comment): CommentEntity {
            return CommentEntity(
                id = comment.id,
                postId = comment.postId,
                userId = comment.userId,
                body = comment.body,
                createdAt = comment.createdAt.time,
                lastSyncedAt = null,
                isDirty = false
            )
        }
    }
}

