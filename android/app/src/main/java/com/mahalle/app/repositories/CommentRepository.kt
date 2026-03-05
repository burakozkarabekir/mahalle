// repositories/CommentRepository.kt
package com.mahalle.app.repositories

import android.content.Context
import com.mahalle.app.data.local.database.MahalleDatabase
import com.mahalle.app.data.local.database.entities.CommentEntity
import com.mahalle.app.data.models.Comment
import com.mahalle.app.services.CloudKitService
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import java.util.*

class CommentRepository(context: Context) {
    private val database = MahalleDatabase.getDatabase(context)
    private val commentDao = database.commentDao()
    private val cloudKitService = CloudKitService.getInstance()
    private val repositoryScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    suspend fun fetchComments(postId: String): List<Comment> {
        val entities = commentDao.getCommentsForPost(postId).first()
        return entities.map { it.toComment() }.sortedBy { it.createdAt }
    }

    suspend fun createComment(comment: Comment): Comment {
        val entity = CommentEntity.fromComment(comment).copy(isDirty = true)
        commentDao.insertComment(entity)

        // Sync to Firebase in background with structured concurrency
        repositoryScope.launch {
            try {
                cloudKitService.createComment(comment)
                val syncedEntity = entity.copy(isDirty = false)
                commentDao.updateComment(syncedEntity)
            } catch (e: Exception) {
                // Keep dirty for retry
            }
        }

        return comment
    }

    companion object {
        @Volatile
        private var INSTANCE: CommentRepository? = null

        fun getInstance(context: Context): CommentRepository {
            return INSTANCE ?: synchronized(this) {
                val instance = CommentRepository(context.applicationContext)
                INSTANCE = instance
                instance
            }
        }
    }
}
