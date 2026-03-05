// viewmodels/FeedViewModel.kt
package com.mahalle.app.viewmodels

import android.app.Application
import android.location.Location
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.repositories.PostRepository
import com.mahalle.app.services.LocationService
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class FeedViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    private val locationService = LocationService.getInstance(application)

    private val _posts = MutableStateFlow<List<Post>>(emptyList())
    val posts: StateFlow<List<Post>> = _posts.asStateFlow()

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()

    private val _selectedCategory = MutableStateFlow<PostCategory?>(null)
    val selectedCategory: StateFlow<PostCategory?> = _selectedCategory.asStateFlow()

    private val _selectedCity = MutableStateFlow("İstanbul")
    val selectedCity: StateFlow<String> = _selectedCity.asStateFlow()

    private val _selectedNeighborhood = MutableStateFlow<String?>(null)
    val selectedNeighborhood: StateFlow<String?> = _selectedNeighborhood.asStateFlow()

    init {
        loadPostsByChannel()
    }

    fun loadPostsByChannel() {
        viewModelScope.launch {
            _isLoading.value = true
            _errorMessage.value = null

            try {
                var fetchedPosts = if (_selectedNeighborhood.value != null) {
                    postRepository.fetchPostsByChannel(
                        city = _selectedCity.value,
                        neighborhood = _selectedNeighborhood.value!!
                    )
                } else {
                    postRepository.fetchPostsByCity(city = _selectedCity.value)
                }

                // Filter by category if selected
                _selectedCategory.value?.let { category ->
                    fetchedPosts = fetchedPosts.filter { it.category == category }
                }

                // Filter out posts from blocked users
                val prefs = getApplication<Application>().getSharedPreferences("blocked_users", 0)
                val blockedIds = prefs.getStringSet("blocked_ids", emptySet()) ?: emptySet()
                if (blockedIds.isNotEmpty()) {
                    fetchedPosts = fetchedPosts.filter { it.userId !in blockedIds }
                }

                _posts.value = fetchedPosts
            } catch (e: Exception) {
                _errorMessage.value = e.message
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun refresh() {
        loadPostsByChannel()
    }

    fun selectCategory(category: PostCategory?) {
        _selectedCategory.value = category
        loadPostsByChannel()
    }

    fun updateCity(city: String) {
        _selectedCity.value = city
        loadPostsByChannel()
    }

    fun updateNeighborhood(neighborhood: String?) {
        _selectedNeighborhood.value = neighborhood
        loadPostsByChannel()
    }

    fun upvote(postId: String) {
        viewModelScope.launch {
            try {
                val didUpvote = postRepository.upvote(postId)
                if (didUpvote) {
                    loadPostsByChannel()
                } else {
                    _errorMessage.value = "Bu gönderiyi zaten beğendin"
                }
            } catch (e: Exception) {
                _errorMessage.value = e.message
            }
        }
    }
}
