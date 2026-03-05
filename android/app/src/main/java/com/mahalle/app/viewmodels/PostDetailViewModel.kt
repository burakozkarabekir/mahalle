// viewmodels/PostDetailViewModel.kt
package com.mahalle.app.viewmodels

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mahalle.app.data.models.Comment
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.remote.FirebaseManager
import com.mahalle.app.repositories.CommentRepository
import com.mahalle.app.repositories.PostRepository
import com.mahalle.app.services.LocationService
import com.mahalle.app.services.UserIdentityService
import com.mahalle.app.utils.Distance
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class PostDetailViewModel(application: Application, post: Post) : AndroidViewModel(application) {
    private val commentRepository = CommentRepository.getInstance(application)
    private val postRepository = PostRepository.getInstance(application)
    private val locationService = LocationService.getInstance(application)
    private val userIdentityService = UserIdentityService.getInstance(application)

    private val _post = MutableStateFlow(post)
    val post: StateFlow<Post> = _post.asStateFlow()

    private val _comments = MutableStateFlow<List<Comment>>(emptyList())
    val comments: StateFlow<List<Comment>> = _comments.asStateFlow()

    private val _newCommentText = MutableStateFlow("")
    val newCommentText: StateFlow<String> = _newCommentText.asStateFlow()

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()

    private val _distance = MutableStateFlow<Double?>(null)
    val distance: StateFlow<Double?> = _distance.asStateFlow()

    init {
        updateDistance()
    }

    fun loadComments() {
        viewModelScope.launch {
            _isLoading.value = true
            _errorMessage.value = null

            try {
                _comments.value = commentRepository.fetchComments(_post.value.id)
            } catch (e: Exception) {
                _errorMessage.value = e.message
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun addComment() {
        val text = _newCommentText.value.trim()
        if (text.isEmpty()) return

        viewModelScope.launch {
            _isLoading.value = true
            _errorMessage.value = null

            try {
                val userId = userIdentityService.getOrCreateUserId()
                val comment = Comment(
                    id = java.util.UUID.randomUUID().toString(),
                    postId = _post.value.id,
                    userId = userId,
                    body = text,
                    createdAt = java.util.Date()
                )

                val newComment = commentRepository.createComment(comment)
                _comments.value = _comments.value + newComment
                _newCommentText.value = ""
            } catch (e: Exception) {
                _errorMessage.value = e.message
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun upvote() {
        viewModelScope.launch {
            try {
                val didUpvote = postRepository.upvote(_post.value.id)
                if (didUpvote) {
                    _post.value = _post.value.copy(upvotes = _post.value.upvotes + 1)
                } else {
                    _errorMessage.value = "Bu gönderiyi zaten beğendin"
                    clearErrorAfterDelay()
                }
            } catch (e: Exception) {
                _errorMessage.value = e.message
            }
        }
    }

    fun report(reason: String = "Uygunsuz içerik") {
        viewModelScope.launch {
            try {
                FirebaseManager.reportPost(_post.value.id, reason)
                _post.value = _post.value.copy(reports = _post.value.reports + 1)
                _errorMessage.value = "Gönderi şikayet edildi. Teşekkürler."
                clearErrorAfterDelay()
            } catch (e: Exception) {
                _errorMessage.value = "Şikayet gönderilemedi: ${e.localizedMessage ?: "hata"}"
            }
        }
    }

    fun blockUser() {
        viewModelScope.launch {
            try {
                // Store blocked user ID locally via SharedPreferences
                val prefs = getApplication<Application>().getSharedPreferences("blocked_users", 0)
                val blocked = prefs.getStringSet("blocked_ids", mutableSetOf())?.toMutableSet() ?: mutableSetOf()
                blocked.add(_post.value.userId)
                prefs.edit().putStringSet("blocked_ids", blocked).apply()
                _errorMessage.value = "Kullanıcı engellendi"
                clearErrorAfterDelay()
            } catch (e: Exception) {
                _errorMessage.value = "Engelleme başarısız: ${e.localizedMessage ?: "hata"}"
            }
        }
    }

    fun updateCommentText(text: String) {
        _newCommentText.value = text
    }

    private fun clearErrorAfterDelay() {
        viewModelScope.launch {
            delay(3000)
            _errorMessage.value = null
        }
    }

    private fun updateDistance() {
        viewModelScope.launch {
            try {
                locationService.currentLocation.collect { location ->
                    location?.let {
                        val dist = Distance.haversineDistance(
                            it.latitude,
                            it.longitude,
                            _post.value.latitude,
                            _post.value.longitude
                        )
                        _distance.value = dist * 1000 // Convert to meters
                    }
                }
            } catch (e: Exception) {
                // Ignore location errors
            }
        }
    }
}
