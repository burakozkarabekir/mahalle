# CloudKit Setup Guide

## ⚠️ Error: EXC_BREAKPOINT with CloudKit Container

If you're seeing a crash with `CKContainer(identifier: "iCloud.com.mahalle.app")`, it means the CloudKit container hasn't been properly configured.

## 🔧 Fix Steps

### Option 1: Use Default Container (Quick Fix)

1. **Update CloudKitService.swift:**
   ```swift
   // Change from:
   container = CKContainer(identifier: "iCloud.com.mahalle.app")
   
   // To:
   container = CKContainer.default()
   ```

2. **This uses your app's default container** (automatically created)

### Option 2: Properly Configure Custom Container (Recommended)

1. **In Xcode:**
   - Select "Mahalle" project → "Mahalle" target
   - Go to "Signing & Capabilities" tab
   - Click "+ Capability"
   - Add "CloudKit"

2. **Configure Container:**
   - In CloudKit section, you'll see "Containers"
   - Click "+" to add a container
   - Enter: `iCloud.com.mahalle.app`
   - Or use the default: `iCloud.$(CFBundleIdentifier)`

3. **Select the Container:**
   - Make sure your custom container is selected
   - The container will be created automatically

4. **Add Push Notifications:**
   - Click "+ Capability"
   - Add "Push Notifications"

5. **Add Background Modes:**
   - Click "+ Capability"
   - Add "Background Modes"
   - Check "Remote notifications"

6. **Sign In to iCloud (Simulator):**
   - Open Settings app in simulator
   - Sign in to your Apple ID
   - Enable iCloud Drive

### Option 3: Update Container Identifier

If you want to use a different identifier:

1. **In Xcode:**
   - Change container identifier in CloudKit capability
   - Update `CloudKitService.swift` to match:
   ```swift
   container = CKContainer(identifier: "iCloud.com.yourcompany.mahalle")
   ```

## 🧪 Testing CloudKit

### Check Account Status

Add this to test CloudKit availability:

```swift
Task {
    do {
        let status = try await CloudKitService.shared.checkAccountStatus()
        print("CloudKit status: \(status)")
    } catch {
        print("CloudKit error: \(error)")
    }
}
```

### Common Issues

1. **"Container not found"**
   - Container must be created in Xcode first
   - Or use `CKContainer.default()`

2. **"Not signed in to iCloud"**
   - Sign in to iCloud in Simulator Settings
   - Or use a physical device with iCloud account

3. **"Permission denied"**
   - Check CloudKit capability is enabled
   - Verify team is selected in Signing

## 🚀 Quick Fix for Development

For quick testing, update `CloudKitService.swift`:

```swift
private init() {
    // Use default container for development
    container = CKContainer.default()
    publicDatabase = container.publicCloudDatabase
}
```

This will work immediately without additional setup.

## 📝 Notes

- CloudKit containers are created automatically when you add the capability
- The container identifier format: `iCloud.com.yourcompany.appname`
- Default container uses: `iCloud.$(CFBundleIdentifier)`
- For production, use a custom container identifier
- Simulator works with CloudKit, but you need to be signed in to iCloud

