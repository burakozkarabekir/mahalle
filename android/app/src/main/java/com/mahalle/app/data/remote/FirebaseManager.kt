package com.mahalle.app.data.remote

import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.ktx.firestore
import com.google.firebase.firestore.ktx.toObject
import com.google.firebase.firestore.ktx.toObjects
import com.google.firebase.ktx.Firebase
import com.google.firebase.storage.ktx.storage
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.User
import kotlinx.coroutines.tasks.await

object FirebaseManager {

    private val db: FirebaseFirestore by lazy { Firebase.firestore }
    private val storage by lazy { Firebase.storage }
    private const val POSTS_COLLECTION = "posts"
    private const val USERS_COLLECTION = "users"

    // Post Functions
    suspend fun savePost(post: Post, imageData: ByteArray? = null): Post {
        var postToSave = post
        if (imageData != null) {
            val imageRef = storage.reference.child("post_images/${post.id}")
            val downloadUrl = imageRef.putBytes(imageData).await().storage.downloadUrl.await().toString()
            postToSave = post.copy(imageAssetId = downloadUrl)
        }
        db.collection(POSTS_COLLECTION).document(postToSave.id).set(postToSave).await()
        return postToSave
    }

    suspend fun getPostsByChannel(city: String, neighborhood: String): List<Post> {
        return db.collection(POSTS_COLLECTION)
            .whereEqualTo("city", city)
            .whereEqualTo("neighborhood", neighborhood)
            .orderBy("createdAt", Query.Direction.DESCENDING)
            .get()
            .await()
            .toObjects()
    }

    suspend fun getPostsByCity(city: String): List<Post> {
        return db.collection(POSTS_COLLECTION)
            .whereEqualTo("city", city)
            .orderBy("createdAt", Query.Direction.DESCENDING)
            .get()
            .await()
            .toObjects()
    }

    suspend fun getPostsByUser(userId: String): List<Post> {
        return db.collection(POSTS_COLLECTION)
            .whereEqualTo("userId", userId)
            .orderBy("createdAt", Query.Direction.DESCENDING)
            .get()
            .await()
            .toObjects()
    }

    suspend fun getPostsNearby(centerLat: Double, centerLng: Double, radiusMeters: Int): List<Post> {
        // Fetch all posts and filter by distance
        // Note: For production, consider using geohash for better performance
        val allPosts = db.collection(POSTS_COLLECTION)
            .orderBy("createdAt", Query.Direction.DESCENDING)
            .get()
            .await()
            .toObjects<Post>()
        
        return allPosts.filter { post ->
            distanceBetween(centerLat, centerLng, post.latitude, post.longitude) <= radiusMeters
        }
    }

    private fun distanceBetween(lat1: Double, lng1: Double, lat2: Double, lng2: Double): Double {
        val results = FloatArray(1)
        android.location.Location.distanceBetween(lat1, lng1, lat2, lng2, results)
        return results[0].toDouble()
    }

    suspend fun upvotePost(postId: String, userId: String): Boolean {
        val postRef = db.collection(POSTS_COLLECTION).document(postId)
        return db.runTransaction { transaction ->
            val snapshot = transaction.get(postRef)
            val currentUpvotes = snapshot.getLong("upvotes") ?: 0L
            val likedUserIds = (snapshot.get("likedUserIds") as? List<*>)
                ?.mapNotNull { it as? String }
                ?.toMutableList()
                ?: mutableListOf()

            if (likedUserIds.contains(userId)) {
                false
            } else {
                likedUserIds.add(userId)
                transaction.update(
                    postRef,
                    mapOf(
                        "upvotes" to (currentUpvotes + 1),
                        "likedUserIds" to likedUserIds
                    )
                )
                true
            }
        }.await()
    }

    suspend fun deleteUserPosts(userId: String) {
        val posts = db.collection(POSTS_COLLECTION)
            .whereEqualTo("userId", userId)
            .get()
            .await()
        val batch = db.batch()
        for (doc in posts.documents) {
            batch.delete(doc.reference)
            // Delete associated image if exists
            val imageUrl = doc.getString("imageAssetId")
            if (!imageUrl.isNullOrEmpty()) {
                try { storage.getReferenceFromUrl(imageUrl).delete().await() } catch (_: Exception) {}
            }
        }
        batch.commit().await()
    }

    suspend fun reportPost(postId: String, reason: String): Boolean {
        val postRef = db.collection(POSTS_COLLECTION).document(postId)
        return db.runTransaction { transaction ->
            val snapshot = transaction.get(postRef)
            val currentReports = snapshot.getLong("reports") ?: 0L
            transaction.update(
                postRef,
                mapOf(
                    "reports" to (currentReports + 1),
                    "lastReportReason" to reason
                )
            )
            true
        }.await()
    }

    // User Functions
    suspend fun getUser(userId: String): User? {
        return db.collection(USERS_COLLECTION).document(userId)
            .get()
            .await()
            .toObject<User>()
    }
}
