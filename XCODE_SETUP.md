# Xcode Setup Guide - Mahalle App

## ✅ Current Status

- ✅ Xcode project created: `Mahalle.xcodeproj`
- ✅ CoreData model created: `MahalleModel.xcdatamodeld`
- ✅ All Swift files included
- ✅ Info.plist configured
- ✅ Build settings configured

## 🚀 Quick Start

### 1. Open Project in Xcode

The project should already be open. If not:
```bash
open Mahalle.xcodeproj
```

### 2. Configure Signing & Capabilities

**Required Steps:**

1. **Select Target:**
   - Click on "Mahalle" project in Navigator
   - Select "Mahalle" target
   - Go to "Signing & Capabilities" tab

2. **Add Development Team:**
   - Select your Apple Developer team
   - Or enable "Automatically manage signing"

3. **Add CloudKit Capability:**
   - Click "+ Capability"
   - Search for "CloudKit"
   - Add it
   - Container: `iCloud.com.mahalle.app` (create if needed)

4. **Add Push Notifications:**
   - Click "+ Capability"
   - Add "Push Notifications"

5. **Add Background Modes:**
   - Click "+ Capability"
   - Add "Background Modes"
   - Check "Remote notifications"

### 3. Verify CoreData Model

1. In Project Navigator, find `Persistence/MahalleModel.xcdatamodeld`
2. Click to open it
3. Verify entities exist:
   - PostEntity
   - CommentEntity
   - VoteEntity
   - UserEntity

### 4. Build and Run

1. **Select Simulator:**
   - Choose iPhone 15 Pro (or any iOS 17+ device)
   - Top toolbar → Device selector

2. **Build:**
   - Press `⌘B` or Product → Build

3. **Run:**
   - Press `⌘R` or click Play button

## 📱 First Run

When you run the app for the first time:

1. **Onboarding:** You'll see 3 onboarding screens
2. **Content Rules:** Accept the community rules
3. **Location Permission:** Grant "When In Use" location access
4. **Photo Permission:** Grant photo library access (when creating posts)

## 🔧 Troubleshooting

### Build Errors

**"Cannot find type 'X' in scope"**
- Clean build folder: `⌘ShiftK`
- Build again: `⌘B`

**"CoreData model not found"**
- Verify `MahalleModel.xcdatamodeld` exists in `Persistence/` folder
- Check it's added to the target (should be automatic)

**"CloudKit errors"**
- Verify CloudKit capability is added
- Check you're signed in to iCloud on simulator
- Verify container identifier: `iCloud.com.mahalle.app`

### Runtime Errors

**"Failed to load model named MahalleModel"**
- Clean build folder
- Delete app from simulator
- Rebuild and run

**Location not working**
- Settings → Privacy → Location Services → Enable
- Simulator → Features → Location → Custom Location
- Set: Lat `41.0082`, Lon `28.9784` (Istanbul)

## 📋 Project Structure

```
Mahalle/
├── MahalleApp.swift          # App entry point
├── AppState.swift            # App state management
├── ContentView.swift         # Root view
├── Models/                   # Data models
├── Services/                 # Business logic services
├── Repositories/             # Data repositories
├── ViewModels/               # MVVM view models
├── Views/                    # SwiftUI views
├── Persistence/              # CoreData stack & model
├── Utilities/                # Helper utilities
├── Resources/                # Localization
└── Info.plist               # App configuration
```

## 🎯 Next Steps

1. ✅ Configure CloudKit (see above)
2. ✅ Select development team
3. ✅ Build and run
4. ✅ Test features:
   - Create a post
   - View on map
   - Add comments
   - Upvote posts
   - Test offline mode

## 💡 Tips

- Use Debug menu in Profile tab to seed sample data
- Test with different locations using Simulator's location feature
- Check Console for CloudKit sync status
- Use Network Link Conditioner to test offline mode

## 📚 Documentation

- `README.md` - Full project documentation
- `SETUP.md` - Detailed setup instructions
- `QUICK_START.md` - Quick start guide

