# Setup Guide

## Step 1: Create CoreData Model

1. In Xcode, right-click on the `Persistence` folder
2. Select "New File" → "Data Model"
3. Name it `MahalleModel.xcdatamodeld`
4. Open the model file

### Add PostEntity

1. Click "+" to add an entity, name it `PostEntity`
2. Add the following attributes:
   - `id`: String (required)
   - `userId`: String (required)
   - `title`: String (required)
   - `body`: String (required)
   - `category`: String (required)
   - `latitude`: Double (required)
   - `longitude`: Double (required)
   - `radiusMeters`: Integer 32 (required, default: 3000)
   - `imageAssetId`: String (optional)
   - `upvotes`: Integer 32 (required, default: 0)
   - `reports`: Integer 32 (required, default: 0)
   - `createdAt`: Date (required)
   - `lastSyncedAt`: Date (optional)
   - `isDirty`: Boolean (required, default: NO)

3. Set Codegen to "Manual/None"
4. Set Class to `PostEntity`

### Add CommentEntity

1. Add entity `CommentEntity`
2. Add attributes:
   - `id`: String (required)
   - `postId`: String (required)
   - `userId`: String (required)
   - `body`: String (required)
   - `createdAt`: Date (required)
   - `lastSyncedAt`: Date (optional)
   - `isDirty`: Boolean (required, default: NO)

3. Set Codegen to "Manual/None"
4. Set Class to `CommentEntity`

### Add VoteEntity

1. Add entity `VoteEntity`
2. Add attributes:
   - `postId`: String (required)
   - `userId`: String (required)
   - `createdAt`: Date (required)

3. Set Codegen to "Manual/None"
4. Set Class to `VoteEntity`

### Add UserEntity

1. Add entity `UserEntity`
2. Add attributes:
   - `id`: String (required)
   - `nickname`: String (required, default: "Komşu")
   - `createdAt`: Date (required)
   - `blockedUserIds`: Transformable (optional)
   - `lastSyncedAt`: Date (optional)

3. Set Codegen to "Manual/None"
4. Set Class to `UserEntity`
5. For `blockedUserIds`, set Custom Class to `NSArray` in Data Model Inspector

## Step 2: Configure CloudKit

1. Go to Signing & Capabilities
2. Click "+ Capability"
3. Add "CloudKit"
4. Set Container Identifier to: `iCloud.com.mahalle.app`
5. Add "Push Notifications" capability
6. Add "Background Modes" capability
   - Check "Remote notifications"
   - Optionally check "Background fetch"

## Step 3: Configure Info.plist

Add these keys to your `Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Yakınınızdaki paylaşımları göstermek için konumunuza ihtiyaç duyuyoruz.</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>
```

## Step 4: Build and Run

1. Build the project (⌘B)
2. Run on simulator or device (⌘R)
3. Grant location permissions when prompted
4. The app will create CloudKit schema on first run

## Step 5: Test with Seed Data (Debug Only)

1. Run the app in Debug mode
2. Go to Profile tab
3. Tap "10 Örnek Paylaşım Ekle"
4. This will create sample posts around your current location

## Troubleshooting

### CoreData Errors

- Make sure all entity classes are set to "Manual/None" codegen
- Verify entity names match exactly: `PostEntity`, `CommentEntity`, `VoteEntity`, `UserEntity`
- Check that attribute types match the Swift code

### CloudKit Errors

- Verify CloudKit container identifier matches: `iCloud.com.mahalle.app`
- Check that you're signed in to iCloud on the simulator/device
- Ensure CloudKit is enabled in your Apple Developer account

### Location Issues

- Make sure location permissions are granted
- For simulator, use Debug → Location → Custom Location to set coordinates
- Test with Istanbul coordinates: 41.0082, 28.9784

### Image Upload Issues

- Check that photo library permissions are granted
- Verify images are under 3MB (they'll be auto-downscaled)
- Check CloudKit asset upload limits

## Next Steps

- Customize the CloudKit container identifier if needed
- Add more profanity words to `Profanity.swift`
- Adjust rate limits in `RateLimiter.swift`
- Customize UI colors and styling
- Add more unit tests

