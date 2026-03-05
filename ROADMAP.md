## Solo Roadmap to App Store (Mahalle)

Goal: Submit Mahalle to App Store with TestFlight in 5–7 days of focused solo work.

Assumptions: iOS 17+, SwiftUI, CloudKit Public DB, Push Notifications, no 3rd‑party SDKs.

---

### Day 0 — Accounts, IDs, and CloudKit
- Apple Developer: confirm active membership
- App ID: ensure `com.mahalle.app` has:
  - iCloud (CloudKit) enabled
  - Push Notifications enabled
- Provisioning Profiles:
  - Development (iCloud+Push)
  - Distribution (App Store, iCloud+Push)
- App Store Connect:
  - Create app record with bundle ID `com.mahalle.app`
  - Enable iCloud container: `iCloud.com.mahalle.app`
- CloudKit Dashboard:
  - Verify Public DB; don’t deploy schema until after TestFlight

Definition of Done:
- You can select both Dev and Distribution profiles in Xcode without errors.

---

### Day 1 — App polish and compliance
- Permissions copy (already in `Info.plist`) validated in TR
- Check UI flows for:
  - First-run location permission request timing
  - Photo picking (PhotosUI) happy path + failure handling
  - Basic moderation/report flows visible
- Background Modes:
  - Enable “Remote notifications” (UI step in Xcode)
- Notifications:
  - Ensure `UNUserNotificationCenter` delegate set at launch and request auth once
- Privacy:
  - Finalize Privacy Policy URL (add to `AppStoreConnect_Metadata.md`)

Definition of Done:
- App runs clean on device; critical flows work; no obvious blockers.

---

### Day 2 — Assets and metadata
- App Icons:
  - Export all iPhone icons from a 1024×1024 source
  - Drop into `Assets.xcassets/AppIcon.appiconset` (files referenced by Contents.json)
  - Ensure asset catalog is added to the Xcode project (Resources) and build setting `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`
- Screenshots:
  - Produce TR screenshots (6.7", 6.5", 5.5", light/dark) per `Screenshots.md`
- Metadata:
  - Fill `AppStoreConnect_Metadata.md` and paste into App Store Connect
  - Confirm `ITSAppUsesNonExemptEncryption=false` (set)

Definition of Done:
- Icons present in build; screenshots and metadata ready in App Store Connect.

---

### Day 3 — TestFlight build
- Versioning:
  - Set `CFBundleShortVersionString` (e.g., 1.0.0)
  - Increment `CFBundleVersion`
- Signing:
  - Select Distribution team & profiles; ensure no signing errors
- Push entitlements:
  - Rely on Distribution profile to issue “aps-environment: production” at archive time
- Archive and Upload:
  - Xcode Organizer → Distribute App → App Store Connect
- TestFlight setup:
  - Internal testing group; add notes

Definition of Done:
- Build is “Processing” then “Ready to Test” in App Store Connect.

---

### Day 4 — QA and fixes
- Devices: test on iOS 17/18 (one Pro Max, one standard)
- Scenarios:
  - First launch + location request
  - Create post with/without image (size limit/downsizing)
  - Map + Feed + Post detail + Comments
  - Notifications (local and CloudKit-triggered if configured)
  - Offline read / re-open
- Crash/bug fixes; re-upload if necessary

Definition of Done:
- No crashers; blockers resolved; acceptable polish for review.

---

### Day 5 — Submit for review
- CloudKit:
  - Deploy schema to Production in CloudKit Dashboard (once you’re confident)
- App Store Connect:
  - App Privacy (see `PrivacyNutritionLabel.md`)
  - Age rating questionnaire
  - Reviewer notes: explain location/photo usage; anonymous; CloudKit Public DB
- Submit; monitor review inbox

Definition of Done:
- Build submitted; waiting for review.

---

## Post-approval
- Schedule release (manual or automatic)
- Monitor metrics, reviews, crashes; prepare 1.0.1 hotfix if needed

---

## Quick checklists

Signing & Capabilities (Xcode)
- iCloud (CloudKit) with `iCloud.com.mahalle.app`
- Push Notifications
- Background Modes → Remote notifications

Info.plist (present)
- NSLocationWhenInUseUsageDescription
- NSPhotoLibraryUsageDescription
- NSPhotoLibraryAddUsageDescription
- ITSAppUsesNonExemptEncryption = false

Assets
- `Assets.xcassets/AppIcon.appiconset` populated with all iPhone sizes
- Ensure asset catalog is part of the target (Resources build phase)

Metadata
- Fill `AppStoreConnect_Metadata.md` and paste into ASC
- Provide Privacy Policy URL, Support URL, Marketing URL

TestFlight
- Internal testers added
- Notes included

Reviewer Notes (example)
- “Uygulama giriş gerektirmez. CloudKit Public Database kullanır. Konum izni yakın çevredeki içerikleri göstermek içindir. Fotoğraf izni gönderilere görsel eklemek içindir.”


