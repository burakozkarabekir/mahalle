// ui/screens/map/MapScreen.kt - iOS ile TAM EŞLEŞTİRİLMİŞ
package com.mahalle.app.ui.screens.map

import android.app.Application
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.ui.components.*
import com.mahalle.app.viewmodels.MapViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MapScreen(
    onCreatePostClick: () -> Unit = {},
    onPostClick: (com.mahalle.app.data.models.Post) -> Unit = {}
) {
    val context = LocalContext.current
    val application = context.applicationContext as Application
    val viewModel: MapViewModel = viewModel(
        factory = object : androidx.lifecycle.ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : androidx.lifecycle.ViewModel> create(modelClass: Class<T>): T {
                return MapViewModel(application) as T
            }
        }
    )

    val posts by viewModel.posts.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    val selectedCategory by viewModel.selectedCategory.collectAsState()
    val radiusMeters by viewModel.radiusMeters.collectAsState()
    val locationName by viewModel.locationName.collectAsState()
    val selectedCity by viewModel.selectedCity.collectAsState()
    val selectedNeighborhood by viewModel.selectedNeighborhood.collectAsState()
    val channelMode by viewModel.channelMode.collectAsState()

    // iOS ZStack benzeri - Box kullanıyoruz
    Box(modifier = Modifier.fillMaxSize()) {
        // Map placeholder - Google Maps API key eklendikten sonra gerçek map olacak
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(Color(0xFFF2F2F7)) // iOS systemGray6
        ) {
            Text(
                text = "Harita özelliği yakında gelecek.\nGoogle Maps API key eklenmesi gerekiyor.",
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f),
                modifier = Modifier.align(Alignment.Center)
            )
        }
        
        // iOS VStack benzeri - üstte kontroller
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(top = 8.dp)
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // Channel selector - iOS .padding(.horizontal, 16) .padding(.top, 8)
                ChannelSelector(
                    selectedCity = selectedCity,
                    selectedNeighborhood = selectedNeighborhood,
                    onCitySelected = { city -> viewModel.updateCity(city) },
                    onNeighborhoodSelected = { neighborhood -> viewModel.updateNeighborhood(neighborhood) },
                    modifier = Modifier.padding(horizontal = 16.dp)
                )
                
                // Mode switcher - iOS Picker with segmented style
                Card(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp),
                    colors = CardDefaults.cardColors(
                        containerColor = MaterialTheme.colorScheme.surface
                    )
                ) {
                    var selectedIndex by remember { mutableStateOf(if (channelMode) 0 else 1) }
                    
                    Row(
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        // Kanal button
                        TextButton(
                            onClick = {
                                selectedIndex = 0
                                viewModel.setChannelMode(true)
                            },
                            modifier = Modifier.weight(1f),
                            colors = ButtonDefaults.textButtonColors(
                                containerColor = if (selectedIndex == 0) MaterialTheme.colorScheme.primary else Color.Transparent,
                                contentColor = if (selectedIndex == 0) Color.White else MaterialTheme.colorScheme.onSurface
                            )
                        ) {
                            Text("Kanal", fontWeight = FontWeight.Medium)
                        }
                        
                        // Yarıçap button
                        TextButton(
                            onClick = {
                                selectedIndex = 1
                                viewModel.setChannelMode(false)
                            },
                            modifier = Modifier.weight(1f),
                            colors = ButtonDefaults.textButtonColors(
                                containerColor = if (selectedIndex == 1) MaterialTheme.colorScheme.primary else Color.Transparent,
                                contentColor = if (selectedIndex == 1) Color.White else MaterialTheme.colorScheme.onSurface
                            )
                        ) {
                            Text("Yarıçap", fontWeight = FontWeight.Medium)
                        }
                    }
                }
                
                // Radius selector - sadece radius mode'da göster
                if (!channelMode) {
                    Card(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp)
                            .shadow(
                                elevation = 4.dp,
                                shape = RoundedCornerShape(12.dp),
                                spotColor = Color.Black.copy(alpha = 0.1f)
                            ),
                        shape = RoundedCornerShape(12.dp),
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.surface
                        )
                    ) {
                        RadiusSelector(
                            radiusMeters = radiusMeters,
                            onRadiusChanged = { viewModel.updateRadius(it) }
                        )
                    }
                }
                
                // Category filter
                CategoryFilter(
                    selectedCategory = selectedCategory,
                    categories = PostCategory.values().toList(),
                    onCategorySelected = { category -> viewModel.selectCategory(category) }
                )
                
                // Location name - sadece radius mode'da göster
                if (locationName.isNotEmpty() && !channelMode) {
                    Text(
                        text = locationName,
                        style = MaterialTheme.typography.bodySmall, // iOS .caption
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f),
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )
                }
            }
            
            Spacer(modifier = Modifier.weight(1f))
            
            // Loading indicator
            if (isLoading) {
                CircularProgressIndicator(
                    modifier = Modifier
                        .align(Alignment.CenterHorizontally)
                        .padding(16.dp)
                )
            }
            
            // Error message
            errorMessage?.let { error ->
                Text(
                    text = error,
                    style = MaterialTheme.typography.bodySmall, // iOS .caption
                    color = Color.Red,
                    modifier = Modifier
                        .align(Alignment.CenterHorizontally)
                        .background(
                            MaterialTheme.colorScheme.surface,
                            shape = RoundedCornerShape(8.dp)
                        )
                        .padding(12.dp)
                        .padding(horizontal = 16.dp)
                )
            }
        }
        
        // FAB - iOS VStack { Spacer(); HStack { Spacer(); Button } } benzeri
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            contentAlignment = Alignment.BottomEnd
        ) {
            FloatingActionButton(
                onClick = onCreatePostClick,
                containerColor = MaterialTheme.colorScheme.primary, // iOS blue
                contentColor = Color.White,
                modifier = Modifier
                    .size(56.dp)
                    .shadow(
                        elevation = 4.dp,
                        shape = CircleShape,
                        spotColor = Color.Black.copy(alpha = 0.25f)
                    )
            ) {
                Icon(
                    imageVector = Icons.Default.Add,
                    contentDescription = "Yeni Paylaşım",
                    modifier = Modifier.size(24.dp)
                )
            }
        }
    }
}
