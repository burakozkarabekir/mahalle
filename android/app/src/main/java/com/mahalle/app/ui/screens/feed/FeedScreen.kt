// ui/screens/feed/FeedScreen.kt - iOS ile TAM EŞLEŞTİRİLMİŞ
package com.mahalle.app.ui.screens.feed

import android.app.Application
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.draw.clip
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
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
import com.mahalle.app.data.models.Post
import com.mahalle.app.data.models.PostCategory
import com.mahalle.app.ui.components.*
import com.mahalle.app.viewmodels.FeedViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FeedScreen(
    onPostClick: (Post) -> Unit = {},
    onCreatePostClick: () -> Unit = {}
) {
    val context = LocalContext.current
    val application = context.applicationContext as Application
    val viewModel: FeedViewModel = viewModel(
        factory = object : androidx.lifecycle.ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : androidx.lifecycle.ViewModel> create(modelClass: Class<T>): T {
                if (modelClass.isAssignableFrom(FeedViewModel::class.java)) {
                    return FeedViewModel(application) as T
                }
                throw IllegalArgumentException("Unknown ViewModel class")
            }
        }
    )

    val posts by viewModel.posts.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    val selectedCategory by viewModel.selectedCategory.collectAsState()
    val selectedCity by viewModel.selectedCity.collectAsState()
    val selectedNeighborhood by viewModel.selectedNeighborhood.collectAsState()

    // iOS NavigationView + ZStack benzeri yapı
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Akış") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.surface
                )
            )
        }
    ) { padding ->
        // iOS ZStack benzeri - Box kullanıyoruz
        Box(modifier = Modifier.fillMaxSize()) {
            // Ana içerik - iOS ScrollView + LazyVStack benzeri
            if (posts.isEmpty() && !isLoading) {
                EmptyStateView(
                    icon = "📭",
                    title = "Henüz paylaşım yok",
                    message = "Bu kanalda henüz paylaşım bulunmuyor"
                )
            } else {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding),
                    contentPadding = PaddingValues(vertical = 0.dp),
                    verticalArrangement = Arrangement.spacedBy(0.dp)
                ) {
                    item {
                        Column(
                            modifier = Modifier.fillMaxWidth(),
                            verticalArrangement = Arrangement.spacedBy(0.dp)
                        ) {
                            // Channel selector - iOS .padding(.horizontal) .padding(.top)
                            ChannelSelector(
                                selectedCity = selectedCity,
                                selectedNeighborhood = selectedNeighborhood,
                                onCitySelected = { city ->
                                    viewModel.updateCity(city)
                                },
                                onNeighborhoodSelected = { neighborhood ->
                                    viewModel.updateNeighborhood(neighborhood)
                                },
                                modifier = Modifier.padding(horizontal = 16.dp)
                            )
                            
                            Spacer(modifier = Modifier.height(8.dp))
                            
                            // Category filter - iOS .padding(.top, 8)
                            CategoryFilter(
                                selectedCategory = selectedCategory,
                                categories = PostCategory.values().toList(),
                                onCategorySelected = { category ->
                                    viewModel.selectCategory(category)
                                }
                            )
                            
                            Spacer(modifier = Modifier.height(16.dp))
                        }
                    }

                    if (isLoading && posts.isEmpty()) {
                        items(3) {
                            SkeletonView()
                        }
                    } else {
                        items(posts) { post ->
                            PostCard(
                                post = post,
                                distance = null, // iOS'taki gibi distance yok channel mode'da
                                location = post.locationDisplay, // iOS'taki gibi
                                onUpvote = { viewModel.upvote(post.id) },
                                onTap = { onPostClick(post) }
                            )
                            Spacer(modifier = Modifier.height(16.dp))
                        }
                    }
                }
            }
            
            // Error message - iOS VStack { Spacer(); Text } benzeri
            errorMessage?.let { error ->
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .padding(16.dp)
                ) {
                    Spacer(modifier = Modifier.weight(1f))
                    Text(
                        text = error,
                        style = MaterialTheme.typography.bodySmall, // iOS .caption
                        color = Color.Red,
                        modifier = Modifier
                            .background(
                                MaterialTheme.colorScheme.surface,
                                shape = RoundedCornerShape(8.dp)
                            )
                            .padding(12.dp)
                            .padding(horizontal = 16.dp)
                            .align(Alignment.CenterHorizontally)
                    )
                }
            }
            
            // FAB - iOS VStack { Spacer(); HStack { Spacer(); Button } } benzeri
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .padding(16.dp)
            ) {
                Spacer(modifier = Modifier.weight(1f))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.End
                ) {
                    FloatingActionButton(
                        onClick = onCreatePostClick,
                        containerColor = Color(0xFF007AFF), // iOS blue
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
    }
}
