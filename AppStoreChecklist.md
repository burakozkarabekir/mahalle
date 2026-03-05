## App Store submission checklist (Mahalle)

### Required accounts and access
- **Apple Developer Program**: Active membership for your team
- **App Store Connect**: Access with Admin/Account Holder for creating app records
- **Certificates, Identifiers & Profiles**: Access to enable iCloud and Push Notifications

### App identifiers and signing
- **Bundle ID**: `com.mahalle.app` (matches project)
- **iCloud container**: `iCloud.com.mahalle.app`
- **Capabilities** (Xcode > Signing & Capabilities)
  - iCloud (Services: CloudKit; Container: `iCloud.com.mahalle.app`)
  - Push Notifications
  - Background Modes (Remote notifications; optional Background fetch)
- **Provisioning profiles**:
  - Development profile with iCloud+Push enabled
  - Distribution (App Store) profile with iCloud+Push enabled

### Build and versioning
- `CFBundleShortVersionString` (Marketing version): e.g. 1.0.0
- `CFBundleVersion` (Build number): increment per submission
- Xcode: Archive with a Release scheme on Xcode 15+, iOS deployment target 17.0+

### App assets
- **App icon**: Provide all iPhone sizes in `Assets.xcassets/AppIcon.appiconset`
- **Launch screen**: Present (using modern iOS launch screen)
- **Screenshots**: 6.7", 6.5", 5.5" (min recommended); dark/light recommended

### Info.plist keys (present)
- `NSLocationWhenInUseUsageDescription`
- `NSPhotoLibraryUsageDescription`
- `NSPhotoLibraryAddUsageDescription`
- `ITSAppUsesNonExemptEncryption` = false (added)

### App Store Connect metadata
- App Name, Subtitle, Keywords, Description (TR + EN if targeting multiple locales)
- Support URL, Marketing URL, Privacy Policy URL
- Age Rating questionnaire
- App Privacy “Privacy Nutrition Labels” (see `PrivacyNutritionLabel.md`)
- Encryption export compliance (uses only Apple crypto → “No” to non-exempt)

### CloudKit setup (Production)
- In App Store Connect > Features > iCloud: enable container
- In CloudKit Dashboard: deploy schema to Production
- Subscriptions (if used) configured to send notifications

### TestFlight
- Create internal testers group
- Upload build via Xcode Organizer
- Add test details and start testing

### Release
- Resolve App Review guidelines issues (location, UGC moderation, safety)
- Submit for review with notes (e.g., sign-in not required; CloudKit public DB)

---

## Role-based task board

### Product Owner
- Define store listing (name, subtitle, description, keywords)
- Approve age rating, territories, price (Free)
- Provide Privacy Policy URL and support/marketing URLs

### iOS Developer
- Ensure bundle ID, versioning, signing match
- Enable iCloud (CloudKit) and Push; set container `iCloud.com.mahalle.app`
- Confirm Info.plist keys and background modes
- Prepare `Assets.xcassets` app icons
- Archive and upload build

### Designer
- Deliver app icon set (1024×1024 source) and icon exports for iPhone
- Prepare screenshots (6.7", 6.5", 5.5"; light/dark; localized TR)

### Legal/Compliance
- Finalize Privacy Policy page
- Validate privacy labels and encryption answers

### ASO/Marketing
- Localize metadata to TR (and EN if needed)
- Select keywords; validate against competitors

### QA
- Smoke test TestFlight build on iOS 17/18 devices
- Test location permissions, photo picker, CloudKit flows, notifications

---

## What I’ve set up in this repo
- Added `Assets.xcassets` scaffold with `AppIcon.appiconset/Contents.json` (place icons)
- Updated `Mahalle.entitlements` for iCloud (CloudKit) and Push (development)
- Added export compliance key to `Info.plist` (`ITSAppUsesNonExemptEncryption=false`)
- Added templates:
  - `AppStoreConnect_Metadata.md`
  - `PrivacyNutritionLabel.md`
  - `Screenshots.md`

See the templates for exact fields to copy into App Store Connect.


---

## Step-by-step guide (solo, end-to-end)

1) Prepare accounts and tools
1. Ensure Apple Developer Program membership is active.
2. Sign in on:
   - developer.apple.com (Certificates, Identifiers & Profiles)
   - appstoreconnect.apple.com (App creation, TestFlight, submission)
3. Install Xcode 15+ on macOS; connect an iOS 17/18 test device if possible.

2) Configure App ID and services (Developer portal)
1. In Certificates, Identifiers & Profiles → Identifiers, create/select App ID `com.mahalle.app`.
2. Enable capabilities on the App ID:
   - iCloud → CloudKit
   - Push Notifications
3. Save changes.

3) Provisioning profiles
1. In Profiles:
   - Create a Development profile for `com.mahalle.app` with iCloud + Push enabled. Add your device(s).
   - Create a Distribution (App Store) profile for `com.mahalle.app` with iCloud + Push enabled.
2. Download and double‑click to install both profiles (Xcode picks them up).

4) iCloud container
1. In the Developer portal → Identifiers → your App ID:
   - Add/confirm iCloud container `iCloud.com.mahalle.app`.
2. Open CloudKit Dashboard:
   - Confirm the container exists and Public Database is available.
   - Do NOT deploy schema to Production until you have a stable build (post‑QA).

5) Create App Store Connect app record
1. App Store Connect → Apps → New App:
   - Name: Mahalle
   - Primary language: Turkish (or as desired)
   - Bundle ID: `com.mahalle.app` (must match)
   - SKU: any unique string (e.g., MAH-001)
   - User access: Full Access
2. Save.

6) Configure the Xcode project
1. Open the project in Xcode.
2. Signing & Capabilities (target: Mahalle):
   - Team: your team
   - Bundle Identifier: `com.mahalle.app`
   - Add iCloud capability:
     - Services: CloudKit
     - Containers: select `iCloud.com.mahalle.app`
   - Add Push Notifications capability.
   - Add Background Modes → enable “Remote notifications”.
3. Ensure build settings:
   - Deployment target: iOS 17.0
   - App Icon: `AppIcon` (already configured)

7) App icons
1. Prepare a 1024×1024 source icon.
2. Export all iPhone sizes; drop the PNGs into `Assets.xcassets/AppIcon.appiconset`.
3. Verify the target includes `Assets.xcassets` in Build Phases → Resources.

8) Metadata and privacy
1. Fill `AppStoreConnect_Metadata.md` and paste into App Store Connect:
   - Name, Subtitle, Description, Keywords (TR; add EN if needed)
   - Support URL, Marketing URL, Privacy Policy URL
2. Complete App Privacy (see `PrivacyNutritionLabel.md`).
3. Complete Age Rating questionnaire.
4. Confirm `ITSAppUsesNonExemptEncryption=false` (already added in `Info.plist`).

9) Versioning and archive
1. Set version/build:
   - General → Version (e.g., 1.0.0)
   - Build (increment, e.g., 1 → 2 next time)
2. Scheme: Release.
3. Product → Archive. Wait for Organizer.

10) Upload to App Store Connect
1. In Organizer → Distribute App → App Store Connect → Upload.
2. Ensure code signing uses your Distribution profile (APS will be production at archive).
3. Finish upload; status becomes “Processing” in App Store Connect.

11) TestFlight setup
1. App Store Connect → TestFlight:
   - When build is “Ready to Test”, add internal testers (your Apple IDs).
   - Add testing notes and what to verify.
2. Install via TestFlight on devices; run smoke tests.

12) QA scenarios to verify
1. First launch: location permission request appears once and is understandable (TR).
2. Create post:
   - With image (auto‑downscales ≤ 3MB)
   - Without image
3. Feed and Map: show nearby posts; category filter works.
4. Post detail: comments, upvotes.
5. Notifications: local notification flow; CloudKit subscription if configured.
6. Offline: open and view cached content; recover gracefully.

13) CloudKit schema to Production
1. In CloudKit Dashboard:
   - Review record types (Post, Comment, User) and fields.
   - Deploy schema to Production.

14) Submit for review
1. App Store Connect → App Information / Pricing and Availability:
   - Complete territories/pricing (Free).
2. App Privacy and Age Rating: ensure completed.
3. Add Reviewer Notes:
   - No sign‑in required; uses CloudKit Public DB.
   - Location for nearby content; Photos for attaching images.
4. Submit for review.

15) Release
1. Upon approval, choose release option:
   - Manual, or automatic after approval.
2. Monitor:
   - Crashes, reviews, CloudKit dashboard, and analytics.
3. Plan 1.0.1 hotfix if needed.

Validation checklist (quick)
- Xcode build signs and archives without errors.
- App icons present; screenshots uploaded for 6.7", 6.5", 5.5".
- Info.plist permissions present (Location/Photo); export compliance set to false.
- iCloud container `iCloud.com.mahalle.app` and Push enabled at App ID; profiles updated.
- CloudKit schema deployed to Production before submission.
- App Privacy and Age Rating completed; Reviewer Notes added.


