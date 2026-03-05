# Converting iOS SwiftUI to Android Jetpack Compose

## Complete Guide with Real Examples from Mahalle App

This guide shows how to convert iOS SwiftUI screens to Android Jetpack Compose, matching layout, styling, and behavior exactly.

---

## 1. Component Mapping: SwiftUI → Jetpack Compose

### Basic UI Components

| iOS SwiftUI | Android Jetpack Compose | Notes |
|------------|-------------------------|-------|
| `VStack` | `Column` | Vertical layout |
| `HStack` | `Row` | Horizontal layout |
| `ZStack` | `Box` | Overlay layout |
| `List` | `LazyColumn` | Scrollable list |
| `ScrollView` | `LazyColumn` or `verticalScroll()` | Scrollable content |
| `Text` | `Text` | Text display |
| `Button` | `Button` or `TextButton` | Clickable button |
| `Image` | `Image` | Image display |
| `TextField` | `TextField` or `OutlinedTextField` | Text input |
| `Spacer()` | `Spacer()` | Empty space |
| `Divider()` | `Divider()` | Separator line |

### Navigation Components

| iOS SwiftUI | Android Jetpack Compose |
|------------|-------------------------|
| `NavigationView` | `NavHost` + `NavController` |
| `NavigationLink` | `navController.navigate()` |
| `TabView` | `Scaffold` + `NavigationBar` + `NavigationBarItem` |
| `.sheet()` | `ModalBottomSheet` or `AlertDialog` |
| `.navigationBarTitle()` | `TopAppBar` in `Scaffold` |

### Modifiers

| iOS SwiftUI | Android Jetpack Compose |
|------------|-------------------------|
| `.padding()` | `.padding()` |
| `.background()` | `.background()` |
| `.cornerRadius()` | `.clip(RoundedCornerShape())` |
| `.shadow()` | `.shadow()` |
| `.frame()` | `.size()` or `.width()`/`.height()` |
| `.foregroundColor()` | `color = ...` parameter |
| `.font()` | `style = MaterialTheme.typography...` |
| `.fontWeight()` | `fontWeight = FontWeight...` |
| `.opacity()` | `.alpha()` or `copy(alpha = ...)` |

---

## 2. Real Example: FeedView (iOS) → FeedScreen (Android)

### iOS SwiftUI Code (FeedView.swift)

```swift
struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Channel Selector
                ChannelSelector(
                    selectedCity: viewModel.selectedCity,
                    selectedNeighborhood: viewModel.selectedNeighborhood
                )
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Category Filter
                CategoryFilter(
                    selectedCategory: viewModel.selectedCategory,
                    onCategorySelected: { category in
                        viewModel.selectCategory(category)
                    }
                )
                
                // Posts List
                if viewModel.posts.isEmpty {
                    EmptyStateView(
                        icon: "📭",
                        title: "Henüz paylaşım yok",
                        message: "Bu kanalda henüz paylaşım bulunmuyor"
                    )
                } else {
                    List(viewModel.posts) { post in
                        PostCard(post: post)
                            .onTapGesture {
                                // Navigate to detail
                            }
                    }
                }
            }
            .navigationTitle("Akış")
        }
    }
}
```

### Android Jetpack Compose Code (FeedScreen.kt)

```kotlin
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FeedScreen(
    onPostClick: (Post) -> Unit = {},
    onCreatePostClick: () -> Unit = {}
) {
    val context = LocalContext.current
    val application = context.applicationContext as Application
    val viewModel: FeedViewModel = viewModel(
        factory = object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: Class<T>): T {
                if (modelClass.isAssignableFrom(FeedViewModel::class.java)) {
                    return FeedViewModel(application) as T
                }
                throw IllegalArgumentException("Unknown ViewModel class")
            }
        }
    )

    val posts by viewModel.posts.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val selectedCategory by viewModel.selectedCategory.collectAsState()
    val selectedCity by viewModel.selectedCity.collectAsState()
    val selectedNeighborhood by viewModel.selectedNeighborhood.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Akış") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.surfaceContainer
                )
            )
        },
        floatingActionButton = {
            FloatingActionButton(
                onClick = onCreatePostClick,
                containerColor = MaterialTheme.colorScheme.primary
            ) {
                Icon(Icons.Default.Add, contentDescription = "Yeni Paylaşım")
            }
        }
    ) { padding ->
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
                contentPadding = PaddingValues(horizontal = 16.dp, vertical = 16.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                item {
                    ChannelSelector(
                        selectedCity = selectedCity,
                        selectedNeighborhood = selectedNeighborhood,
                        onCitySelected = { city -> viewModel.updateCity(city) },
                        onNeighborhoodSelected = { neighborhood ->
                            viewModel.updateNeighborhood(neighborhood)
                        }
                    )
                }

                item {
                    CategoryFilter(
                        selectedCategory = selectedCategory,
                        onCategorySelected = { category ->
                            viewModel.selectCategory(category)
                        }
                    )
                }

                items(posts) { post ->
                    PostCard(
                        post = post,
                        onTap = { onPostClick(post) }
                    )
                }
            }
        }
    }
}
```

---

## 3. Matching Colors Exactly

### iOS (SwiftUI)

```swift
// iOS uses system colors
Color.primary           // Blue accent
Color.secondary         // Gray
Color(.systemBackground) // White/Dark background
Color(.systemGray6)     // Light gray background
```

### Android (Jetpack Compose)

```kotlin
// Color.kt
val Primary = Color(0xFF007AFF)        // iOS blue
val OnPrimary = Color(0xFFFFFFFF)
val Background = Color(0xFFF2F2F7)     // iOS systemGray6
val Surface = Color(0xFFFFFFFF)        // iOS systemBackground
val OnSurface = Color(0xFF000000)
val OnSurfaceVariant = Color(0xFF8E8E93) // iOS systemGray

// Use Material Theme Builder colors for consistency
@Composable
fun MahalleTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = lightColorScheme(
            primary = Primary,
            onPrimary = OnPrimary,
            background = Background,
            surface = Surface,
            onSurface = OnSurface
        ),
        content = content
    )
}
```

---

## 4. Matching Typography

### iOS (SwiftUI)

```swift
Text("Title")
    .font(.title)           // Large title
    .fontWeight(.bold)

Text("Body")
    .font(.body)            // Body text
```

### Android (Jetpack Compose)

```kotlin
// Theme.kt
val Typography = Typography(
    titleLarge = TextStyle(
        fontSize = 34.sp,    // iOS .largeTitle
        fontWeight = FontWeight.Bold
    ),
    titleMedium = TextStyle(
        fontSize = 20.sp,    // iOS .title
        fontWeight = FontWeight.SemiBold
    ),
    bodyLarge = TextStyle(
        fontSize = 17.sp,    // iOS .body
        fontWeight = FontWeight.Normal
    ),
    bodyMedium = TextStyle(
        fontSize = 15.sp,    // iOS .subheadline
        fontWeight = FontWeight.Normal
    )
)

// Usage
Text(
    text = "Title",
    style = MaterialTheme.typography.titleMedium
)
```

---

## 5. Matching Spacing & Padding

### iOS (SwiftUI)

```swift
VStack(spacing: 16) {
    // ...
}
.padding(.horizontal, 16)
.padding(.vertical, 8)
```

### Android (Jetpack Compose)

```kotlin
Column(
    verticalArrangement = Arrangement.spacedBy(16.dp)
) {
    // ...
}
    .padding(horizontal = 16.dp, vertical = 8.dp)
```

**Key iOS Spacing Values:**
- 4.dp - Tiny spacing
- 8.dp - Small spacing
- 12.dp - Medium spacing
- 16.dp - Standard spacing (most common)
- 24.dp - Large spacing
- 32.dp - Extra large spacing

---

## 6. Matching Shadows & Elevation

### iOS (SwiftUI)

```swift
.shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
```

### Android (Jetpack Compose)

```kotlin
.shadow(
    elevation = 4.dp,
    shape = RoundedCornerShape(12.dp),
    spotColor = Color.Black.copy(alpha = 0.1f),
    ambientColor = Color.Black.copy(alpha = 0.1f)
)
```

---

## 7. ViewModel Structure

### iOS (SwiftUI)

```swift
class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var selectedCategory: PostCategory?
    
    private let postRepository = PostRepository.shared
    
    init() {
        loadPosts()
    }
    
    func loadPosts() {
        Task {
            isLoading = true
            posts = await postRepository.fetchPosts()
            isLoading = false
        }
    }
}
```

### Android (Kotlin)

```kotlin
class FeedViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    
    private val _posts = MutableStateFlow<List<Post>>(emptyList())
    val posts: StateFlow<List<Post>> = _posts.asStateFlow()
    
    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()
    
    private val _selectedCategory = MutableStateFlow<PostCategory?>(null)
    val selectedCategory: StateFlow<PostCategory?> = _selectedCategory.asStateFlow()
    
    init {
        loadPosts()
    }
    
    fun loadPosts() {
        viewModelScope.launch {
            _isLoading.value = true
            _posts.value = postRepository.fetchPosts()
            _isLoading.value = false
        }
    }
}
```

**Key Differences:**
- iOS: `@Published` properties → Android: `StateFlow`
- iOS: `Task { }` → Android: `viewModelScope.launch { }`
- iOS: `ObservableObject` → Android: `AndroidViewModel`

---

## 8. Navigation Structure

### iOS (SwiftUI)

```swift
// MainTabView.swift
TabView {
    FeedView()
        .tabItem {
            Label("Akış", systemImage: "list.bullet")
        }
    
    MapView()
        .tabItem {
            Label("Harita", systemImage: "map")
        }
    
    ProfileView()
        .tabItem {
            Label("Profil", systemImage: "person")
        }
}
```

### Android (Jetpack Compose)

```kotlin
// ContentView.kt
@Composable
fun ContentView() {
    val navController = rememberNavController()
    
    Scaffold(
        bottomBar = {
            NavigationBar {
                val navBackStackEntry by navController.currentBackStackEntryAsState()
                val currentDestination = navBackStackEntry?.destination
                
                items.forEach { screen ->
                    NavigationBarItem(
                        icon = { Icon(screen.icon, contentDescription = null) },
                        label = { Text(screen.label) },
                        selected = currentDestination?.hierarchy?.any {
                            it.route == screen.route
                        } == true,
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
        NavHost(
            navController,
            startDestination = Screen.Feed.route,
            Modifier.padding(innerPadding)
        ) {
            composable(Screen.Feed.route) { FeedScreen() }
            composable(Screen.Map.route) { MapScreen() }
            composable(Screen.Profile.route) { ProfileScreen() }
        }
    }
}

sealed class Screen(val route: String, val label: String, val icon: ImageVector) {
    object Feed : Screen("feed", "Akış", Icons.Filled.List)
    object Map : Screen("map", "Harita", Icons.Filled.LocationOn)
    object Profile : Screen("profile", "Profil", Icons.Filled.Person)
}
```

---

## 9. Checklist for Exact Matching

### ✅ Layout
- [ ] Use same component hierarchy (VStack → Column, HStack → Row)
- [ ] Match spacing values exactly (8.dp, 16.dp, etc.)
- [ ] Use same padding on all sides

### ✅ Typography
- [ ] Match font sizes (iOS 17sp → Android 17.sp)
- [ ] Match font weights (.bold → FontWeight.Bold)
- [ ] Use same text colors

### ✅ Colors
- [ ] Extract iOS color values (use Color Picker or print hex)
- [ ] Define in Color.kt
- [ ] Use MaterialTheme.colorScheme consistently

### ✅ Spacing
- [ ] Match vertical/horizontal spacing
- [ ] Match content padding
- [ ] Match item spacing in lists

### ✅ Shadows & Borders
- [ ] Match shadow radius and offset
- [ ] Match border radius (cornerRadius)
- [ ] Match border width and color

### ✅ Behavior
- [ ] Match animation durations
- [ ] Match interaction feedback
- [ ] Match loading states

---

## 10. Common Pitfalls & Solutions

### Pitfall 1: Different Default Spacing
**iOS:** Default spacing is often 8-16pt
**Android:** Default spacing varies, be explicit

**Solution:** Always specify spacing explicitly
```kotlin
verticalArrangement = Arrangement.spacedBy(16.dp)
```

### Pitfall 2: Shadow Rendering Differences
**iOS:** Uses `.shadow()` with radius
**Android:** Uses elevation or manual shadow

**Solution:** Use custom shadow with spotColor and ambientColor
```kotlin
.shadow(
    elevation = 4.dp,
    shape = RoundedCornerShape(12.dp),
    spotColor = Color.Black.copy(alpha = 0.1f)
)
```

### Pitfall 3: List Performance
**iOS:** `List` is lazy by default
**Android:** Use `LazyColumn`, not `Column` with scroll

**Solution:** Always use `LazyColumn` for scrollable lists
```kotlin
LazyColumn {
    items(posts) { post ->
        PostCard(post)
    }
}
```

---

## 11. Tools & Resources

### For Color Matching
1. Use Xcode Color Picker to get hex values from iOS
2. Use Material Theme Builder for Android colors
3. Test on both light and dark themes

### For Spacing Measurement
1. Use Xcode View Hierarchy Debugger
2. Use Android Layout Inspector
3. Compare screenshots side-by-side

### For Typography
1. Reference Apple Human Interface Guidelines
2. Reference Material Design Typography
3. Use same sp/pt values (1:1 mapping)

---

## Summary

To convert an iOS screen to Android:

1. **Map components**: VStack → Column, List → LazyColumn
2. **Extract colors**: Get hex values from iOS, define in Color.kt
3. **Match typography**: Use same font sizes and weights
4. **Copy spacing**: Use exact padding and spacing values
5. **Implement ViewModel**: Convert @Published to StateFlow
6. **Set up navigation**: Use NavController for iOS NavigationLink
7. **Test side-by-side**: Compare iOS and Android simulators

The key is to be **explicit** about every value - don't rely on defaults!

