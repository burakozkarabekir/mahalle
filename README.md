# Mahalle - Hyper-Local Neighborhood App

A production-ready hyper-local neighborhood app for Türkiye built with SwiftUI, MapKit, CoreLocation, CloudKit, and CoreData.

## Features

- 📍 **Location-Based Posts**: Discover and share posts within a 3km radius
- 🗺️ **Interactive Map**: View posts on a map with category-based pins
- 📱 **Offline-First**: Works offline with CoreData caching and background sync
- 🔒 **Anonymous**: No sign-in required, device-scoped user IDs
- 🛡️ **Moderation**: Report and block users, automatic content filtering
- 🇹🇷 **Turkish Localization**: Fully localized UI in Turkish
- 📸 **Image Support**: Upload and view images (max 3MB, auto-downscaled)
- 💬 **Comments**: Comment on posts and engage with neighbors
- ⬆️ **Upvotes**: Support posts you like
- 🔔 **Notifications**: Get notified about new posts nearby

## Architecture

- **MVVM + Repository Pattern**
- **Layers**: Models, Services, Repositories, ViewModels, Views, Persistence, Utilities
- **Offline-First**: CoreData for local cache, CloudKit for cloud sync
- **No 3rd-Party Dependencies**: Pure Swift/SwiftUI implementation

## Setup

### 1. Xcode Project Configuration

1. Open the project in Xcode
2. Enable CloudKit capability:
   - Go to Signing & Capabilities
   - Add CloudKit capability
   - Set container identifier to: `iCloud.com.mahalle.app`
3. Enable Push Notifications capability
4. Configure Background Modes:
   - Remote notifications
   - Background fetch (optional)

### 2. Info.plist

Add the following keys to your `Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Yakınınızdaki paylaşımları göstermek için konumunuza ihtiyaç duyuyoruz.</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>
```

### 3. CoreData Model

1. Create a new CoreData model file named `MahalleModel.xcdatamodeld`
2. Follow the schema described in `Persistence/CoreDataModel.md`
3. Set Codegen to "Manual/None" for all entities
4. Use the entity classes provided in `Persistence/*Entity+CoreDataClass.swift`

### 4. CloudKit Schema

The app will automatically create the CloudKit schema on first run. Make sure:
- CloudKit container is properly configured
- Public database is accessible
- Record types: `Post`, `Comment`, `User`

## Project Structure

```
Mahalle/
├── Models/              # Data models (Post, Comment, User, Category)
├── Services/            # LocationService, CloudKitService, ImageService, etc.
├── Repositories/        # PostRepository, CommentRepository, UserRepository
├── ViewModels/          # MVVM view models
├── Views/               # SwiftUI views
│   ├── Components/      # Reusable components
│   ├── Map/             # Map view
│   ├── Feed/            # Feed view
│   ├── PostDetail/      # Post detail view
│   ├── CreatePost/      # Create post view
│   ├── Profile/         # Profile view
│   └── Onboarding/      # Onboarding flow
├── Persistence/         # CoreData stack and entities
├── Utilities/           # Distance, RateLimiter, Profanity, TimeAgo
├── Resources/           # Localization strings
├── Tests/               # Unit tests
└── Debug/               # Debug utilities (seed data)
```

## Key Components

### Services

- **LocationService**: Manages location updates and authorization
- **CloudKitService**: Handles CloudKit operations (CRUD, subscriptions)
- **ImageService**: Image downscaling and CloudKit asset management
- **NotificationService**: Local and push notifications
- **KeychainService**: Secure storage for user ID and blocked users

### Repositories

- **PostRepository**: Manages posts with offline-first sync
- **CommentRepository**: Handles comments
- **UserRepository**: User management and blocking

### Utilities

- **Distance**: Haversine distance calculation and formatting
- **RateLimiter**: Enforces 3 posts per 24 hours limit
- **Profanity**: Basic profanity filtering
- **TimeAgo**: Turkish time-ago formatting

## Usage

### Creating a Post

1. Tap the "+" button
2. Select category, enter title and body
3. Optionally add an image
4. Set radius (1-5 km)
5. Tap "Yayınla"

### Viewing Posts

- **Map Tab**: See posts on a map, filter by category and radius
- **Feed Tab**: Chronological list of nearby posts

### Interacting

- **Upvote**: Tap the thumbs-up button
- **Comment**: Scroll to comments section and add a comment
- **Report**: Use the menu to report inappropriate content
- **Block**: Block a user to hide all their posts and comments

## Testing

### Unit Tests

Run unit tests for:
- Distance calculations
- Rate limiting
- Profanity filtering

### Seed Data

In Debug builds, use the Profile view to seed 10 sample posts around your current location.

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- CloudKit account (for cloud sync)

## License

This project is provided as-is for educational and development purposes.

## Notes

- The app uses anonymous user IDs stored in Keychain
- Posts are filtered by distance using Haversine formula
- Images are automatically downscaled to max 3MB
- Rate limiting: 3 posts per 24 hours per device
- Posts with 3+ reports are automatically hidden
- All UI text is in Turkish

