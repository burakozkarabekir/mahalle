// viewmodels/ProfileViewModel.kt
package com.mahalle.app.viewmodels

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mahalle.app.data.models.Post
import com.mahalle.app.repositories.PostRepository
import com.mahalle.app.services.UserIdentityService
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class User(
    val id: String,
    var username: String,
    val createdAt: String
)

class ProfileViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    private val userIdentityService = UserIdentityService.getInstance(application)

    private val _user = MutableStateFlow<User>(
        User(
            id = userIdentityService.getOrCreateUserId(),
            username = "Komşu",
            createdAt = "2024"
        )
    )
    val user: StateFlow<User> = _user.asStateFlow()
    
    private val _nickname = MutableStateFlow("")
    val nickname: StateFlow<String> = _nickname.asStateFlow()
    
    private val _isEditing = MutableStateFlow(false)
    val isEditing: StateFlow<Boolean> = _isEditing.asStateFlow()
    
    private val _userPosts = MutableStateFlow<List<Post>>(emptyList())
    val userPosts: StateFlow<List<Post>> = _userPosts.asStateFlow()

    private val _debugMessage = MutableStateFlow<String?>(null)
    val debugMessage: StateFlow<String?> = _debugMessage.asStateFlow()
    
    init {
        _nickname.value = _user.value.username
    }
    
    fun updateNickname(newNickname: String) {
        _nickname.value = newNickname
    }
    
    fun updateNickname() {
        val newNickname = if (_nickname.value.isEmpty()) "Komşu" else _nickname.value
        _user.value = _user.value.copy(username = newNickname)
        _isEditing.value = false
        // TODO: Save to repository
    }
    
    fun setEditing(editing: Boolean) {
        _isEditing.value = editing
    }
    
    fun refresh() {
        // TODO: Load from repository
        _nickname.value = _user.value.username
    }

    fun deleteAllData() {
        viewModelScope.launch {
            try {
                postRepository.deleteAllPosts()
                _user.value = User(
                    id = userIdentityService.getOrCreateUserId(),
                    username = "Komşu",
                    createdAt = "2024"
                )
                _nickname.value = "Komşu"
                _userPosts.value = emptyList()
                _debugMessage.value = "Tüm veriler silindi"
            } catch (e: Exception) {
                _debugMessage.value = "Veriler silinemedi: ${e.localizedMessage ?: "hata"}"
            }
        }
    }

    fun seedSamplePosts() {
        viewModelScope.launch {
            _debugMessage.value = null
            try {
                val inserted = postRepository.seedSamplePosts(
                    city = "İstanbul",
                    neighborhood = "Kadıköy",
                    count = 10
                )
                _debugMessage.value = if (inserted == 10) {
                    "10 örnek paylaşım eklendi"
                } else {
                    "$inserted örnek paylaşım eklendi"
                }
            } catch (e: Exception) {
                _debugMessage.value = "Örnek paylaşım eklenemedi: ${e.localizedMessage ?: "hata"}"
            }
        }
    }
}
