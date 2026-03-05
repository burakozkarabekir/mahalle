// ui/screens/ContentView.kt
package com.mahalle.app.ui.screens

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.List
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.mahalle.app.data.models.Post
import com.mahalle.app.ui.screens.feed.FeedScreen
import com.mahalle.app.ui.screens.map.MapScreen
import com.mahalle.app.ui.screens.profile.ProfileScreen
import com.mahalle.app.ui.screens.postdetail.PostDetailView
import com.mahalle.app.ui.screens.createpost.CreatePostView

sealed class Screen(val route: String, val label: String, val icon: ImageVector) {
    object Map : Screen("map", "Harita", Icons.Filled.LocationOn)
    object Feed : Screen("feed", "Akış", Icons.Filled.List)
    object Profile : Screen("profile", "Profil", Icons.Filled.Person)
}

val items = listOf(
    Screen.Map,
    Screen.Feed,
    Screen.Profile,
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ContentView() {
    val navController = rememberNavController()
    var showCreatePost by remember { mutableStateOf(false) }
    var showPostDetail by remember { mutableStateOf(false) }
    var selectedPost by remember { mutableStateOf<Post?>(null) }
    
    Scaffold(
        bottomBar = {
            NavigationBar {
                val navBackStackEntry by navController.currentBackStackEntryAsState()
                val currentDestination = navBackStackEntry?.destination
                items.forEach { screen ->
                    NavigationBarItem(
                        icon = { Icon(screen.icon, contentDescription = null) },
                        label = { Text(screen.label) },
                        selected = currentDestination?.hierarchy?.any { it.route == screen.route } == true,
                        onClick = {
                            navController.navigate(screen.route) {
                                popUpTo(navController.graph.findStartDestination().id) {
                                    saveState = true
                                }
                                launchSingleTop = true
                                restoreState = true
                            }
                        }
                    )
                }
            }
        }
    ) { innerPadding ->
        NavHost(navController, startDestination = Screen.Feed.route, Modifier.padding(innerPadding)) {
            composable(Screen.Map.route) { 
                MapScreen(
                    onCreatePostClick = { showCreatePost = true }
                )
            }
            composable(Screen.Feed.route) { 
                FeedScreen(
                    onPostClick = { post ->
                        selectedPost = post
                        showPostDetail = true
                    },
                    onCreatePostClick = { showCreatePost = true }
                )
            }
            composable(Screen.Profile.route) { 
                ProfileScreen(
                    onPostClick = { post ->
                        selectedPost = post
                        showPostDetail = true
                    }
                ) 
            }
        }
    }
    
    // Create Post Modal
    if (showCreatePost) {
        ModalBottomSheet(
            onDismissRequest = { showCreatePost = false },
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ) {
            CreatePostView(
                onDismiss = { showCreatePost = false },
                onPublished = {
                    showCreatePost = false
                    navController.navigate(Screen.Feed.route) {
                        popUpTo(navController.graph.findStartDestination().id) {
                            saveState = true
                        }
                        launchSingleTop = true
                        restoreState = false
                    }
                }
            )
        }
    }
    
    // Post Detail Modal
    if (showPostDetail && selectedPost != null) {
        ModalBottomSheet(
            onDismissRequest = { showPostDetail = false },
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ) {
            PostDetailView(
                post = selectedPost!!,
                onDismiss = { showPostDetail = false }
            )
        }
    }
}
