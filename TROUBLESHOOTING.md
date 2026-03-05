# Troubleshooting Guide

## App Not Working - Common Issues

### 1. CoreData Model Not Found

**Symptoms:** App crashes on launch with "Core Data store failed to load"

**Fix:**
1. Open Xcode
2. Check if `MahalleModel.xcdatamodeld` exists in `Persistence/` folder
3. If missing:
   - Right-click `Persistence` folder
   - New File → Data Model
   - Name: `MahalleModel`
   - Add entities (see SETUP.md)

4. Verify the model is in the target:
   - Select `MahalleModel.xcdatamodeld`
   - Check "Target Membership" → Mahalle is checked

### 2. CloudKit Errors

**Symptoms:** App crashes with CloudKit container error

**Fix:**
- The app now uses default container (should work)
- If still issues:
  1. Open Xcode
  2. Target → Signing & Capabilities
  3. Remove CloudKit capability
  4. Add it back
  5. Or disable CloudKit temporarily

### 3. App Crashes on Launch

**Check:**
1. Open Console in Xcode (⌘⇧Y)
2. Look for error messages
3. Common issues:
   - CoreData model missing
   - Missing permissions in Info.plist
   - CloudKit container error

### 4. Location Not Working

**Fix:**
1. Simulator → Features → Location
2. Choose "Custom Location"
3. Set: Lat `41.0082`, Lon `28.9784` (Istanbul)
4. Or grant permission in Settings

### 5. Build Errors

**Fix:**
1. Clean build folder: `⌘ShiftK`
2. Delete DerivedData:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData/Mahalle-*
   ```
3. Rebuild: `⌘B`

### 6. App Shows Blank Screen

**Check:**
1. Onboarding might be stuck
2. Reset UserDefaults:
   - Delete app from simulator
   - Reinstall
   - Or add this to reset:
   ```swift
   UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
   UserDefaults.standard.removeObject(forKey: "hasAcceptedContentRules")
   ```

### 7. Posts Not Showing

**Check:**
1. Location permission granted?
2. CoreData has posts? (check in Profile → Debug → Seed data)
3. CloudKit sync working? (check console logs)

### Quick Fixes

**Reset Everything:**
```bash
# Delete app data
xcrun simctl uninstall booted com.mahalle.app

# Clean build
rm -rf ~/Library/Developer/Xcode/DerivedData/Mahalle-*

# Rebuild in Xcode
```

**Test Without CloudKit:**
- App works offline with CoreData only
- CloudKit is optional

**Test Without CoreData Model:**
- App now uses in-memory store if model missing
- Won't crash, but data won't persist

## Still Not Working?

1. Check Xcode Console for specific errors
2. Verify all files are in the target
3. Check Info.plist has all required keys
4. Make sure iOS 17+ simulator is selected
5. Try a different simulator

## Get Help

Share:
- Xcode console errors
- Build log errors
- What happens when you run the app
- Which step fails (launch, onboarding, etc.)

