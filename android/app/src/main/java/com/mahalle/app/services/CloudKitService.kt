// services/CloudKitService.kt (using Firebase Firestore)
package com.mahalle.app.services

import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.GeoPoint
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.data.models.Comment
import kotlinx.coroutines.tasks.await
import java.util.Date

class CloudKitService {
    private val db = FirebaseFirestore.getInstance()
    private val postsCollection = db.collection("posts")
    private val commentsCollection = db.collection("comments")
    
    suspend fun createPost(post: Post, imageData: ByteArray?): Post {
        val postMap = hashMapOf(
            "userId" to post.userId,
            "title" to post.title,
            "body" to post.body,
            "category" to post.category.rawValue,
            "city" to post.city,
            "neighborhood" to post.neighborhood,
            "location" to GeoPoint(post.latitude, post.longitude),
            "latitude" to post.latitude,
            "longitude" to post.longitude,
            "radiusMeters" to post.radiusMeters,
            "upvotes" to post.upvotes,
            "reports" to post.reports,
            "createdAt" to post.createdAt
        )
        
        if (imageData != null) {
            // Upload image to Firebase Storage
            val imageUrl = uploadImage(post.id, imageData)
            postMap["imageUrl"] = imageUrl
        }
        
        postsCollection.document(post.id).set(postMap).await()
        return post
    }
    
    suspend fun fetchPosts(
        latitude: Double,
        longitude: Double,
        radiusMeters: Int
    ): List<Post> {
        // Firestore doesn't support geo queries natively
        // We'll fetch posts within a bounding box and filter
        val radiusDegrees = radiusMeters / 111000.0
        
        val query = postsCollection
            .whereGreaterThan("latitude", latitude - radiusDegrees)
            .whereLessThan("latitude", latitude + radiusDegrees)
            .whereGreaterThan("longitude", longitude - radiusDegrees)
            .whereLessThan("longitude", longitude + radiusDegrees)
            .orderBy("createdAt", com.google.firebase.firestore.Query.Direction.DESCENDING)
            .limit(100)
        
        val snapshot = query.get().await()
        return snapshot.documents.mapNotNull { document ->
            documentToPost(document)
        }
    }
    
    suspend fun createComment(comment: Comment): Comment {
        val commentMap = hashMapOf(
            "postId" to comment.postId,
            "userId" to comment.userId,
            "body" to comment.body,
            "createdAt" to comment.createdAt
        )
        
        commentsCollection.document(comment.id).set(commentMap).await()
        return comment
    }
    
    suspend fun fetchComments(postId: String): List<Comment> {
        val snapshot = commentsCollection
            .whereEqualTo("postId", postId)
            .orderBy("createdAt", com.google.firebase.firestore.Query.Direction.ASCENDING)
            .get()
            .await()
        
        return snapshot.documents.mapNotNull { document ->
            documentToComment(document)
        }
    }
    
    private suspend fun uploadImage(postId: String, imageData: ByteArray): String {
        // TODO: Implement Firebase Storage upload
        // For now, return placeholder
        return ""
    }
    
    private fun documentToPost(document: com.google.firebase.firestore.DocumentSnapshot): Post? {
        return try {
            Post(
                id = document.id,
                userId = document.getString("userId") ?: return null,
                title = document.getString("title") ?: return null,
                body = document.getString("body") ?: return null,
                category = PostCategory.fromRawValue(document.getString("category") ?: "general"),
                city = document.getString("city") ?: "İstanbul",
                neighborhood = document.getString("neighborhood") ?: "Kadıköy",
                latitude = document.getDouble("latitude") ?: return null,
                longitude = document.getDouble("longitude") ?: return null,
                radiusMeters = (document.getLong("radiusMeters") ?: 3000L).toInt(),
                imageAssetId = document.getString("imageUrl"),
                upvotes = (document.getLong("upvotes") ?: 0L).toInt(),
                reports = (document.getLong("reports") ?: 0L).toInt(),
                createdAt = (document.getDate("createdAt") as? Date) ?: Date()
            )
        } catch (e: Exception) {
            null
        }
    }
    
    private fun documentToComment(document: com.google.firebase.firestore.DocumentSnapshot): Comment? {
        return try {
            Comment(
                id = document.id,
                postId = document.getString("postId") ?: return null,
                userId = document.getString("userId") ?: return null,
                body = document.getString("body") ?: return null,
                createdAt = (document.getDate("createdAt") as? Date) ?: Date()
            )
        } catch (e: Exception) {
            null
        }
    }
    
    suspend fun updatePostUpvotes(postId: String, upvotes: Int) {
        postsCollection.document(postId).update("upvotes", upvotes).await()
    }
    
    companion object {
        @Volatile
        private var INSTANCE: CloudKitService? = null
        
        fun getInstance(): CloudKitService {
            return INSTANCE ?: synchronized(this) {
                val instance = CloudKitService()
                INSTANCE = instance
                instance
            }
        }
    }
}

