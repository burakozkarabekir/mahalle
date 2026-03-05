# Quick Start - Run on Xcode Simulator

## Option 1: Create Project in Xcode (Recommended)

1. **Open Xcode**
   ```bash
   open -a Xcode
   ```

2. **Create New Project**
   - File → New → Project
   - Choose **iOS** → **App**
   - Click **Next**

3. **Configure Project**
   - Product Name: `Mahalle`
   - Team: Select your development team
   - Organization Identifier: `com.mahalle`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - **Uncheck** "Use Core Data" (we'll add it manually)
   - **Uncheck** "Include Tests" (we have our own)
   - Click **Next**
   - Save to: `/Users/bozkarabekir/Mahalle` (or choose a different location)

4. **Add Existing Files**
   - Delete the default `ContentView.swift` and `MahalleApp.swift` if Xcode created them
   - Right-click on the project in Navigator
   - Select "Add Files to Mahalle..."
   - Select ALL the Swift files and folders:
     - `MahalleApp.swift`
     - `AppState.swift`
     - `ContentView.swift`
     - `Models/` folder
     - `Services/` folder
     - `Repositories/` folder
     - `ViewModels/` folder
     - `Views/` folder
     - `Persistence/` folder (except `.md` files)
     - `Utilities/` folder
     - `Resources/` folder
     - `Debug/` folder
   - Make sure "Copy items if needed" is **unchecked**
   - Make sure "Create groups" is selected
   - Click **Add**

5. **Add Info.plist**
   - The `Info.plist` is already in the directory
   - In Xcode, select the project in Navigator
   - Select the **Mahalle** target
   - Go to **Info** tab
   - Set "Info.plist File" to `Info.plist`

6. **Configure Capabilities**
   - Select the **Mahalle** target
   - Go to **Signing & Capabilities** tab
   - Click **+ Capability**
   - Add **CloudKit**
     - Container: `iCloud.com.mahalle.app` (create new if needed)
   - Add **Push Notifications**
   - Add **Background Modes**
     - Check **Remote notifications**

7. **Create CoreData Model**
   - Right-click on `Persistence` folder
   - New File → Data Model
   - Name it `MahalleModel.xcdatamodeld`
   - Follow instructions in `SETUP.md` to add entities

8. **Build and Run**
   - Select a simulator (iPhone 15 Pro recommended)
   - Press **⌘R** or click the Play button
   - Grant location permissions when prompted

## Option 2: Use XcodeGen (If Installed)

If you have XcodeGen installed:

```bash
# Install XcodeGen (if not installed)
brew install xcodegen

# Generate Xcode project
cd /Users/bozkarabekir/Mahalle
xcodegen generate

# Open the project
open Mahalle.xcodeproj
```

Then follow steps 6-8 from Option 1.

## Troubleshooting

### Build Errors

- **Missing CoreData model**: Create `MahalleModel.xcdatamodeld` following `SETUP.md`
- **CloudKit errors**: Make sure CloudKit capability is enabled and container is created
- **Import errors**: Make sure all files are added to the target

### Runtime Errors

- **Location permission**: Grant location access in Settings → Privacy → Location Services
- **CloudKit errors**: Sign in to iCloud on simulator (Settings → Sign in to your iPhone)
- **CoreData errors**: Verify the model file is included in the target

### Simulator Setup

1. Open Simulator
2. Device → Location → Custom Location
3. Set coordinates: Latitude `41.0082`, Longitude `28.9784` (Istanbul)
4. This helps test location-based features

## Next Steps

After the app runs:
1. Complete onboarding flow
2. Accept content rules
3. Grant location permission
4. Try creating a post
5. Use Debug menu in Profile to seed sample data

