// data/local/database/PostDao.kt
package com.mahalle.app.data.local.database

import androidx.room.*
import com.mahalle.app.data.local.database.entities.PostEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface PostDao {
    @Query("SELECT * FROM posts WHERE reports < 3 ORDER BY createdAt DESC")
    fun getAllPosts(): Flow<List<PostEntity>>
    
    @Query("SELECT * FROM posts WHERE city = :city AND reports < 3 ORDER BY createdAt DESC")
    suspend fun getPostsByCity(city: String): List<PostEntity>
    
    @Query("SELECT * FROM posts WHERE city = :city AND neighborhood = :neighborhood AND reports < 3 ORDER BY createdAt DESC")
    suspend fun getPostsByChannel(city: String, neighborhood: String): List<PostEntity>
    
    @Query("SELECT * FROM posts WHERE id = :id")
    suspend fun getPostById(id: String): PostEntity?
    
    @Query("SELECT * FROM posts WHERE isDirty = 1")
    suspend fun getDirtyPosts(): List<PostEntity>
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertPost(post: PostEntity)
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertPosts(posts: List<PostEntity>)
    
    @Update
    suspend fun updatePost(post: PostEntity)
    
    @Delete
    suspend fun deletePost(post: PostEntity)
    
    @Query("UPDATE posts SET upvotes = :upvotes WHERE id = :id")
    suspend fun updateUpvotes(id: String, upvotes: Int)
    
    @Query("UPDATE posts SET reports = :reports WHERE id = :id")
    suspend fun updateReports(id: String, reports: Int)
}

