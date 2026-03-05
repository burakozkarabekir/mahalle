# 🎯 iOS SwiftUI → Android Jetpack Compose Dönüşüm Rehberi

## Tam Uygulama Örneği ile Adım Adım Kılavuz

Bu rehber, gerçek Mahalle uygulamasından örneklerle iOS SwiftUI'ı Android Jetpack Compose'a nasıl dönüştüreceğinizi gösterir.

---

## 📋 İçindekiler

1. [Temel Kavramlar](#temel-kavramlar)
2. [Bileşen Eşleştirme Tablosu](#bileşen-eşleştirme)
3. [Örnek: FeedView → FeedScreen](#örnek-feedview)
4. [ViewModel Dönüşümü](#viewmodel-dönüşümü)
5. [Navigation Yapısı](#navigation-yapısı)
6. [Stil ve Tasarım Eşleştirme](#stil-tasarım)
7. [State Yönetimi](#state-yönetimi)
8. [En İyi Pratikler](#en-iyi-pratikler)

---

## 1. Temel Kavramlar {#temel-kavramlar}

### iOS SwiftUI
- **Declarative**: Ne istediğinizi söylersiniz
- **@State/@StateObject**: Yerel state yönetimi
- **ObservableObject**: ViewModel pattern
- **@Published**: Reactive properties

### Android Jetpack Compose
- **Declarative**: Aynı şekilde ne istediğinizi söylersiniz
- **remember/mutableStateOf**: Yerel state
- **ViewModel**: ViewModel pattern (aynı!)
- **StateFlow**: Reactive properties

---

## 2. Bileşen Eşleştirme Tablosu {#bileşen-eşleştirme}

| iOS SwiftUI | Android Jetpack Compose | Açıklama |
|------------|-------------------------|----------|
| `VStack` | `Column` | Dikey yerleşim |
| `HStack` | `Row` | Yatay yerleşim |
| `ZStack` | `Box` | Üst üste yerleşim |
| `List` | `LazyColumn` | Scroll edilebilir liste |
| `ScrollView` | `LazyColumn` veya `verticalScroll()` | Scroll edilebilir içerik |
| `Text` | `Text` | Metin |
| `Button` | `Button`, `TextButton` | Buton |
| `Image` | `Image`, `AsyncImage` | Resim |
| `TextField` | `TextField`, `OutlinedTextField` | Metin girişi |
| `NavigationView` | `NavHost` + `NavController` | Navigasyon |
| `NavigationLink` | `navController.navigate()` | Navigasyon linki |
| `TabView` | `NavigationBar` + `NavBarItem` | Tab navigasyonu |
| `.sheet()` | `ModalBottomSheet`, `AlertDialog` | Modal gösterim |
| `Spacer()` | `Spacer()` | Boşluk |
| `Divider()` | `Divider()` | Ayırıcı çizgi |

### Modifier Eşleştirme

| iOS | Android |
|-----|---------|
| `.padding()` | `.padding()` |
| `.padding(.horizontal, 16)` | `.padding(horizontal = 16.dp)` |
| `.padding(.vertical, 8)` | `.padding(vertical = 8.dp)` |
| `.background()` | `.background()` |
| `.cornerRadius(12)` | `.clip(RoundedCornerShape(12.dp))` |
| `.shadow()` | `.shadow()` |
| `.frame(width: 100)` | `.width(100.dp)` |
| `.frame(height: 50)` | `.height(50.dp)` |
| `.foregroundColor()` | `color = ...` parametresi |
| `.font(.headline)` | `style = MaterialTheme.typography.titleMedium` |
| `.fontWeight(.bold)` | `fontWeight = FontWeight.Bold` |
| `.opacity(0.5)` | `.alpha(0.5f)` veya `copy(alpha = 0.5f)` |

---

## 3. Örnek: FeedView → FeedScreen {#örnek-feedview}

### iOS SwiftUI Kodu

```swift
struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedPost: Post?
    @State private var showPostDetail = false
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.posts.isEmpty && !viewModel.isLoading {
                    EmptyStateView(
                        icon: "📭",
                        title: "Henüz paylaşım yok",
                        message: "Bu kanalda henüz paylaşım bulunmuyor"
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ChannelSelector(
                                selectedCity: $viewModel.selectedCity,
                                selectedNeighborhood: $viewModel.selectedNeighborhood
                            )
                            .padding(.horizontal)
                            .padding(.top)
                            
                            CategoryFilter(
                                selectedCategory: Binding(
                                    get: { viewModel.selectedCategory },
                                    set: { viewModel.selectCategory($0) }
                                )
                            )
                            .padding(.top, 8)
                            
                            ForEach(viewModel.posts) { post in
                                PostCard(
                                    post: post,
                                    location: post.locationDisplay,
                                    onUpvote: {
                                        Task {
                                            await viewModel.upvote(postId: post.id)
                                        }
                                    },
                                    onTap: {
                                        selectedPost = post
                                        showPostDetail = true
                                    }
                                )
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showCreatePost = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Akış")
        }
        .sheet(isPresented: $showCreatePost) {
            CreatePostView()
        }
        .sheet(item: $selectedPost) { post in
            PostDetailView(post: post)
        }
    }
}
```

### Android Jetpack Compose Kodu

```kotlin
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

    Box(modifier = Modifier.fillMaxSize()) {
        // Ana içerik
        if (posts.isEmpty() && !isLoading) {
            EmptyStateView(
                icon = "📭",
                title = "Henüz paylaşım yok",
                message = "Bu kanalda henüz paylaşım bulunmuyor"
            )
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(vertical = 16.dp),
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
                        location = post.locationDisplay,
                        onUpvote = { viewModel.upvote(post.id) },
                        onTap = { onPostClick(post) }
                    )
                }
            }
        }
        
        // FAB - Sağ altta
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            contentAlignment = Alignment.BottomEnd
        ) {
            FloatingActionButton(
                onClick = onCreatePostClick,
                containerColor = Color(0xFF007AFF), // iOS blue
                contentColor = Color.White,
                modifier = Modifier.size(56.dp)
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
```

### 🔑 Ana Farklar

1. **State Yönetimi**
   - iOS: `@StateObject`, `@State`
   - Android: `viewModel()`, `collectAsState()`

2. **Liste Yapısı**
   - iOS: `ScrollView` + `LazyVStack` + `ForEach`
   - Android: `LazyColumn` + `items()`

3. **FAB Pozisyonu**
   - iOS: `ZStack` + `VStack` + `Spacer()`
   - Android: `Box` + `contentAlignment = Alignment.BottomEnd`

4. **Sheet/Navigation**
   - iOS: `.sheet(isPresented:)`
   - Android: Parent'ta `ModalBottomSheet` kullanılır

---

## 4. ViewModel Dönüşümü {#viewmodel-dönüşümü}

### iOS ViewModel

```swift
@MainActor
class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var selectedCategory: PostCategory?
    @Published var selectedCity: String = "İstanbul"
    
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
    
    func selectCategory(_ category: PostCategory?) {
        selectedCategory = category
        loadPosts()
    }
    
    func upvote(postId: String) async {
        await postRepository.upvote(postId)
        await loadPosts()
    }
}
```

### Android ViewModel

```kotlin
class FeedViewModel(application: Application) : AndroidViewModel(application) {
    private val postRepository = PostRepository.getInstance(application)
    
    private val _posts = MutableStateFlow<List<Post>>(emptyList())
    val posts: StateFlow<List<Post>> = _posts.asStateFlow()
    
    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()
    
    private val _selectedCategory = MutableStateFlow<PostCategory?>(null)
    val selectedCategory: StateFlow<PostCategory?> = _selectedCategory.asStateFlow()
    
    private val _selectedCity = MutableStateFlow("İstanbul")
    val selectedCity: StateFlow<String> = _selectedCity.asStateFlow()
    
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
    
    fun selectCategory(category: PostCategory?) {
        _selectedCategory.value = category
        loadPosts()
    }
    
    fun upvote(postId: String) {
        viewModelScope.launch {
            postRepository.upvote(postId)
            loadPosts()
        }
    }
}
```

### 🔑 Önemli Noktalar

| iOS | Android |
|-----|---------|
| `@Published var posts` | `private val _posts = MutableStateFlow()` + `val posts: StateFlow` |
| `Task { }` | `viewModelScope.launch { }` |
| `await` | suspend fonksiyonlar doğrudan çağrılabilir |
| `ObservableObject` | `AndroidViewModel` |
| `@MainActor` | ViewModel otomatik olarak main thread'de çalışır |

---

## 5. Navigation Yapısı {#navigation-yapısı}

### iOS Navigation

```swift
struct ContentView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingView(isComplete: Binding(
                    get: { appState.hasCompletedOnboarding },
                    set: { appState.hasCompletedOnboarding = $0 }
                ))
            } else if !appState.hasAcceptedContentRules {
                ContentRulesView(isAccepted: Binding(
                    get: { appState.hasAcceptedContentRules },
                    set: { appState.hasAcceptedContentRules = $0 }
                ))
            } else {
                MainTabView()
            }
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MapView()
                .tabItem {
                    Label("Harita", systemImage: "map")
                }
            
            FeedView()
                .tabItem {
                    Label("Akış", systemImage: "list.bullet")
                }
            
            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person")
                }
        }
    }
}
```

### Android Navigation

```kotlin
@Composable
fun MainActivity() {
    val appState = remember { AppState(context) }
    var hasCompletedOnboarding by remember { mutableStateOf(appState.hasCompletedOnboarding) }
    var hasAcceptedRules by remember { mutableStateOf(appState.hasAcceptedContentRules) }
    
    when {
        !hasCompletedOnboarding -> {
            OnboardingView {
                appState.completeOnboarding()
                hasCompletedOnboarding = true
            }
        }
        !hasAcceptedRules -> {
            ContentRulesView {
                appState.acceptContentRules()
                hasAcceptedRules = true
            }
        }
        else -> {
            ContentView()
        }
    }
}

@Composable
fun ContentView() {
    val navController = rememberNavController()
    var showCreatePost by remember { mutableStateOf(false) }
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
            composable(Screen.Feed.route) {
                FeedScreen(
                    onPostClick = { selectedPost = it },
                    onCreatePostClick = { showCreatePost = true }
                )
            }
            composable(Screen.Map.route) { MapScreen() }
            composable(Screen.Profile.route) { ProfileScreen() }
        }
    }
    
    // Modal Sheets
    if (showCreatePost) {
        ModalBottomSheet(
            onDismissRequest = { showCreatePost = false },
            sheetState = rememberModalBottomSheetState()
        ) {
            CreatePostView(onDismiss = { showCreatePost = false })
        }
    }
    
    if (selectedPost != null) {
        ModalBottomSheet(
            onDismissRequest = { selectedPost = null },
            sheetState = rememberModalBottomSheetState()
        ) {
            PostDetailView(post = selectedPost!!)
        }
    }
}

sealed class Screen(val route: String, val label: String, val icon: ImageVector) {
    object Map : Screen("map", "Harita", Icons.Filled.LocationOn)
    object Feed : Screen("feed", "Akış", Icons.Filled.List)
    object Profile : Screen("profile", "Profil", Icons.Filled.Person)
}
```

### 🔑 Navigation Karşılaştırması

| iOS | Android |
|-----|---------|
| `TabView` | `NavigationBar` + `NavHost` |
| `.tabItem { }` | `NavigationBarItem` |
| `.sheet(isPresented:)` | `ModalBottomSheet` |
| `NavigationLink` | `navController.navigate()` |
| `@State` | `remember { mutableStateOf() }` |

---

## 6. Stil ve Tasarım Eşleştirme {#stil-tasarım}

### Renkler

#### iOS
```swift
Color.blue           // #007AFF
Color(.systemBackground) // #FFFFFF (light) / #000000 (dark)
Color(.systemGray6)  // #F2F2F7
Color.secondary      // #8E8E93
```

#### Android
```kotlin
// Color.kt
val Primary = Color(0xFF007AFF)        // iOS blue
val Background = Color(0xFFF2F2F7)     // iOS systemGray6
val Surface = Color(0xFFFFFFFF)        // iOS systemBackground
val OnSurface = Color(0xFF000000)
val Secondary = Color(0xFF8E8E93)      // iOS secondary

// Theme.kt
@Composable
fun MahalleTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = lightColorScheme(
            primary = Primary,
            background = Background,
            surface = Surface,
            onSurface = OnSurface
        ),
        content = content
    )
}
```

### Typography

#### iOS Font Boyutları
```swift
.largeTitle   // 34pt
.title        // 28pt
.title2       // 22pt
.title3       // 20pt
.headline     // 17pt, bold
.body         // 17pt
.callout      // 16pt
.subheadline  // 15pt
.footnote     // 13pt
.caption      // 12pt
```

#### Android Typography
```kotlin
// Theme.kt
val Typography = Typography(
    displayLarge = TextStyle(fontSize = 34.sp, fontWeight = FontWeight.Bold),     // largeTitle
    headlineLarge = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold),     // title
    headlineMedium = TextStyle(fontSize = 22.sp, fontWeight = FontWeight.Bold),    // title2
    titleLarge = TextStyle(fontSize = 20.sp, fontWeight = FontWeight.Bold),        // title3
    titleMedium = TextStyle(fontSize = 17.sp, fontWeight = FontWeight.Bold),       // headline
    bodyLarge = TextStyle(fontSize = 17.sp),                                       // body
    bodyMedium = TextStyle(fontSize = 16.sp),                                      // callout
    bodySmall = TextStyle(fontSize = 15.sp),                                       // subheadline
    labelMedium = TextStyle(fontSize = 13.sp),                                     // footnote
    labelSmall = TextStyle(fontSize = 12.sp)                                       // caption
)
```

### Spacing

#### iOS Spacing Değerleri
```swift
// Genelde kullanılan değerler
8   // Küçük spacing
12  // Orta spacing
16  // Standart spacing (en çok kullanılan)
20  // Büyük spacing
24  // Çok büyük spacing
32  // Ekstra büyük spacing
```

#### Android Spacing
```kotlin
// 1pt = 1dp (yaklaşık)
8.dp   // Küçük spacing
12.dp  // Orta spacing
16.dp  // Standart spacing
20.dp  // Büyük spacing
24.dp  // Çok büyük spacing
32.dp  // Ekstra büyük spacing
```

### Shadow

#### iOS
```swift
.shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
.shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
```

#### Android
```kotlin
.shadow(
    elevation = 4.dp,
    shape = RoundedCornerShape(12.dp),
    spotColor = Color.Black.copy(alpha = 0.1f),
    ambientColor = Color.Black.copy(alpha = 0.1f)
)

// Veya Card kullanırken
Card(
    elevation = CardDefaults.cardElevation(defaultElevation = 4.dp)
)
```

---

## 7. State Yönetimi {#state-yönetimi}

### iOS State Türleri

```swift
@State private var count = 0              // Yerel state
@StateObject private var viewModel = ...  // ViewModel
@Binding var isVisible: Bool              // Two-way binding
@Published var items: [Item]              // Observable property
@EnvironmentObject var appState: AppState // Global state
```

### Android State Türleri

```kotlin
var count by remember { mutableStateOf(0) }              // Yerel state
val viewModel: MyViewModel = viewModel()                  // ViewModel
val isVisible by viewModel.isVisible.collectAsState()    // StateFlow
val items by viewModel.items.collectAsState()            // StateFlow
val appState = remember { AppState(context) }            // Global state
```

### StateFlow Pattern

```kotlin
class MyViewModel : ViewModel() {
    // Private mutable state
    private val _isVisible = MutableStateFlow(false)
    
    // Public immutable state
    val isVisible: StateFlow<Boolean> = _isVisible.asStateFlow()
    
    // Update function
    fun show() {
        _isVisible.value = true
    }
}

// Kullanım
@Composable
fun MyScreen(viewModel: MyViewModel) {
    val isVisible by viewModel.isVisible.collectAsState()
    
    if (isVisible) {
        Text("Visible!")
    }
}
```

---

## 8. En İyi Pratikler {#en-iyi-pratikler}

### ✅ Doğru Yaklaşımlar

1. **Explicit Spacing**
   ```kotlin
   // ✅ DOĞRU
   Column(verticalArrangement = Arrangement.spacedBy(16.dp))
   
   // ❌ YANLIŞ - Default spacing'e güvenme
   Column() // Farklı default değerler olabilir
   ```

2. **StateFlow Pattern**
   ```kotlin
   // ✅ DOĞRU
   private val _items = MutableStateFlow<List<Item>>(emptyList())
   val items: StateFlow<List<Item>> = _items.asStateFlow()
   
   // ❌ YANLIŞ - Public mutable state
   val items = MutableStateFlow<List<Item>>(emptyList())
   ```

3. **LazyColumn for Lists**
   ```kotlin
   // ✅ DOĞRU - Performanslı
   LazyColumn {
       items(posts) { post ->
           PostCard(post)
       }
   }
   
   // ❌ YANLIŞ - Performans sorunu
   Column {
       posts.forEach { post ->
           PostCard(post)
       }
   }
   ```

4. **Color Values from iOS**
   ```kotlin
   // ✅ DOĞRU - Exact hex values
   Color(0xFF007AFF) // iOS blue
   
   // ❌ YANLIŞ - Yaklaşık renkler
   MaterialTheme.colorScheme.primary // Farklı olabilir
   ```

### ⚠️ Dikkat Edilmesi Gerekenler

1. **pt → dp Dönüşümü**: 1pt ≈ 1dp (yaklaşık)
2. **iOS 17sp = Android 17.sp** (aynı!)
3. **Font Weights**: iOS `.bold` = Android `FontWeight.Bold`
4. **Async Operations**: iOS `Task` = Android `viewModelScope.launch`

---

## 📝 Özet Checklist

### Bir Ekranı Dönüştürürken:

- [ ] Bileşenleri eşleştir (VStack → Column, vs.)
- [ ] Renkleri exact hex olarak al (Color Picker ile)
- [ ] Font boyutlarını 1:1 eşleştir (17pt → 17.sp)
- [ ] Spacing değerlerini exact eşleştir (16pt → 16.dp)
- [ ] ViewModel'i StateFlow pattern'e çevir
- [ ] Navigation yapısını ayarla
- [ ] Shadow/elevation değerlerini eşleştir
- [ ] Test et - side-by-side karşılaştır

### ViewModel Dönüştürürken:

- [ ] `@Published` → `StateFlow` pattern
- [ ] `Task { }` → `viewModelScope.launch { }`
- [ ] `await` → suspend functions
- [ ] `ObservableObject` → `AndroidViewModel`
- [ ] Public state'i immutable yap

---

## 🎯 Gerçek Dönüşüm Örneği

Bu rehberdeki tüm örnekler gerçek **Mahalle** uygulamasından alınmıştır:
- ✅ FeedView → FeedScreen
- ✅ PostDetailView → PostDetailView
- ✅ CreatePostView → CreatePostView
- ✅ OnboardingView → OnboardingView
- ✅ ContentRulesView → ContentRulesView

Tüm bu dönüşümler bu rehberdeki prensipleri kullanarak yapıldı!

---

## 📚 Kaynaklar

- [Jetpack Compose Docs](https://developer.android.com/jetpack/compose)
- [Material Design 3](https://m3.material.io/)
- [Compose Navigation](https://developer.android.com/jetpack/compose/navigation)
- [StateFlow Guide](https://developer.android.com/kotlin/flow/stateflow-and-sharedflow)

---

**Sonuç**: Bu rehberi takip ederek iOS SwiftUI ekranlarınızı Android Jetpack Compose'a başarıyla dönüştürebilirsiniz! 🚀

