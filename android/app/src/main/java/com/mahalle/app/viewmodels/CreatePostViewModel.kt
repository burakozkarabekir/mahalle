// viewmodels/CreatePostViewModel.kt
package com.mahalle.app.viewmodels

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mahalle.app.data.models.City
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.repositories.PostRepository
import com.mahalle.app.services.LocationService
import com.mahalle.app.services.UserIdentityService
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.util.Date

class CreatePostViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    private val locationService = LocationService.getInstance(application)
    private val userIdentityService = UserIdentityService.getInstance(application)
    
    private val _title = MutableStateFlow("")
    val title: StateFlow<String> = _title.asStateFlow()
    
    private val _body = MutableStateFlow("")
    val body: StateFlow<String> = _body.asStateFlow()
    
    private val _selectedCategory = MutableStateFlow(PostCategory.LOST_FOUND)
    val selectedCategory: StateFlow<PostCategory> = _selectedCategory.asStateFlow()
    
    private val _imageData = MutableStateFlow<ByteArray?>(null)
    val imageData: StateFlow<ByteArray?> = _imageData.asStateFlow()
    
    private val _radiusMeters = MutableStateFlow(3000)
    val radiusMeters: StateFlow<Int> = _radiusMeters.asStateFlow()
    
    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()
    
    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()
    
    private val _isPublished = MutableStateFlow(false)
    val isPublished: StateFlow<Boolean> = _isPublished.asStateFlow()
    
    private val _selectedCity = MutableStateFlow("İstanbul")
    val selectedCity: StateFlow<String> = _selectedCity.asStateFlow()
    
    private val _selectedNeighborhood = MutableStateFlow("Kadıköy")
    val selectedNeighborhood: StateFlow<String> = _selectedNeighborhood.asStateFlow()
    
    private val _availableNeighborhoods = MutableStateFlow<List<String>>(emptyList())
    val availableNeighborhoods: StateFlow<List<String>> = _availableNeighborhoods.asStateFlow()
    
    val availableCities = City.turkishCities
    
    init {
        updateNeighborhoods()
        detectLocation()
    }
    
    fun updateTitle(newTitle: String) {
        _title.value = newTitle
    }
    
    fun updateBody(newBody: String) {
        _body.value = newBody
    }
    
    fun selectCategory(category: PostCategory) {
        _selectedCategory.value = category
    }
    
    fun setImageData(data: ByteArray?) {
        _imageData.value = data
    }
    
    fun updateCity(city: String) {
        _selectedCity.value = city
        updateNeighborhoods()
    }
    
    fun updateNeighborhood(neighborhood: String) {
        _selectedNeighborhood.value = neighborhood
    }
    
    fun updateNeighborhoods() {
        val neighborhoods = City.findNeighborhoods(forCity = _selectedCity.value)
        _availableNeighborhoods.value = neighborhoods
        if (_selectedNeighborhood.value !in neighborhoods) {
            _selectedNeighborhood.value = neighborhoods.firstOrNull() ?: "Kadıköy"
        }
    }
    
    private fun detectLocation() {
        viewModelScope.launch {
            val location = locationService.getLastKnownLocation()
            if (location != null) {
                _detectedLatitude = location.latitude
                _detectedLongitude = location.longitude
            }
        }
    }

    private var _detectedLatitude: Double = 41.0082
    private var _detectedLongitude: Double = 28.9784
    
    fun publish(onSuccess: () -> Unit) {
        viewModelScope.launch {
            if (_title.value.trim().isEmpty() || _body.value.trim().isEmpty()) {
                _errorMessage.value = "Başlık ve içerik gereklidir"
                return@launch
            }
            
            if (_body.value.length > 500) {
                _errorMessage.value = "İçerik en fazla 500 karakter olabilir"
                return@launch
            }
            
            _isLoading.value = true
            _errorMessage.value = null
            
            try {
                // Create post
                val post = Post(
                    id = java.util.UUID.randomUUID().toString(),
                    userId = userIdentityService.getOrCreateUserId(),
                    title = _title.value.trim(),
                    body = _body.value.trim(),
                    category = _selectedCategory.value,
                    city = _selectedCity.value,
                    neighborhood = _selectedNeighborhood.value,
                    latitude = _detectedLatitude,
                    longitude = _detectedLongitude,
                    radiusMeters = _radiusMeters.value,
                    imageAssetId = null,
                    upvotes = 0,
                    reports = 0,
                    createdAt = Date()
                )
                
                // Save post
                postRepository.createPost(post, _imageData.value)
                _isPublished.value = true
                reset()
                onSuccess()
            } catch (e: Exception) {
                _errorMessage.value = e.localizedMessage ?: "Bir hata oluştu"
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    private fun reset() {
        _title.value = ""
        _body.value = ""
        _selectedCategory.value = PostCategory.LOST_FOUND
        _imageData.value = null
        _radiusMeters.value = 3000
    }
    
    fun clearError() {
        _errorMessage.value = null
    }
}
