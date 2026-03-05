// viewmodels/MapViewModel.kt
package com.mahalle.app.viewmodels

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.repositories.PostRepository
import com.mahalle.app.services.LocationService
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch

class MapViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    private val locationService = LocationService.getInstance(application)
    
    private val _posts = MutableStateFlow<List<Post>>(emptyList())
    val posts: StateFlow<List<Post>> = _posts.asStateFlow()
    
    private val _selectedCategory = MutableStateFlow<PostCategory?>(null)
    val selectedCategory: StateFlow<PostCategory?> = _selectedCategory.asStateFlow()
    
    private val _radiusMeters = MutableStateFlow(3000)
    val radiusMeters: StateFlow<Int> = _radiusMeters.asStateFlow()
    
    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()
    
    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()
    
    private val _locationName = MutableStateFlow("")
    val locationName: StateFlow<String> = _locationName.asStateFlow()
    
    private val _selectedCity = MutableStateFlow("İstanbul")
    val selectedCity: StateFlow<String> = _selectedCity.asStateFlow()
    
    private val _selectedNeighborhood = MutableStateFlow<String?>(null)
    val selectedNeighborhood: StateFlow<String?> = _selectedNeighborhood.asStateFlow()
    
    private val _channelMode = MutableStateFlow(true)
    val channelMode: StateFlow<Boolean> = _channelMode.asStateFlow()
    
    init {
        // Setup location observer
        viewModelScope.launch {
            locationService.currentLocation.collect { location ->
                location?.let {
                    loadPosts(center = it)
                    updateLocationName(it)
                }
            }
        }
    }
    
    fun loadPosts(center: android.location.Location) {
        viewModelScope.launch {
            _isLoading.value = true
            _errorMessage.value = null
            
            try {
                var fetchedPosts: List<Post>
                
                if (_channelMode.value) {
                    // Load by channel
                    if (_selectedNeighborhood.value != null) {
                        fetchedPosts = postRepository.fetchPostsByChannel(
                            city = _selectedCity.value,
                            neighborhood = _selectedNeighborhood.value!!
                        )
                    } else {
                        fetchedPosts = postRepository.fetchPostsByCity(city = _selectedCity.value)
                    }
                } else {
                    // Load by radius
                    fetchedPosts = postRepository.fetchNearbyPosts(
                        center = center,
                        radiusMeters = _radiusMeters.value
                    )
                }
                
                // Filter by category
                _selectedCategory.value?.let { category ->
                    fetchedPosts = fetchedPosts.filter { it.category == category }
                }
                
                _posts.value = fetchedPosts
            } catch (e: Exception) {
                _errorMessage.value = e.localizedMessage ?: "Bir hata oluştu"
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun selectChannel(city: String, neighborhood: String?) {
        _selectedCity.value = city
        _selectedNeighborhood.value = neighborhood
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun updateCity(city: String) {
        _selectedCity.value = city
        _selectedNeighborhood.value = null // Reset neighborhood
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun updateNeighborhood(neighborhood: String?) {
        _selectedNeighborhood.value = neighborhood
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun updateRadius(newRadius: Int) {
        _radiusMeters.value = newRadius
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun selectCategory(category: PostCategory?) {
        _selectedCategory.value = category
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun setChannelMode(enabled: Boolean) {
        _channelMode.value = enabled
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    fun refresh() {
        viewModelScope.launch {
            locationService.currentLocation.first().let { location ->
                location?.let {
                    loadPosts(center = it)
                }
            }
        }
    }
    
    private fun updateLocationName(location: android.location.Location) {
        // TODO: Reverse geocoding to get location name
        _locationName.value = ""
    }
}

