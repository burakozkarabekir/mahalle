#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/ios" ]; then
    IOS_DIR="$SCRIPT_DIR/ios"
else
    IOS_DIR="$SCRIPT_DIR"
fi

echo "🚀 Checking App Store Readiness..."
echo "-----------------------------------"

# 1. Check Assets
echo "Checking App Icons..."
ICON_DIR="$IOS_DIR/Assets.xcassets/AppIcon.appiconset"
REQUIRED_ICONS=("20x20" "29x29" "40x40" "60x60" "1024x1024")
MISSING_ICONS=0

if [ ! -d "$ICON_DIR" ]; then
    echo "❌ Error: AppIcon directory not found at $ICON_DIR"
    MISSING_ICONS=1
else
    # Check if directory is empty (ignoring Contents.json)
    FILE_COUNT=$(ls "$ICON_DIR" | grep -v "Contents.json" | wc -l)
    if [ "$FILE_COUNT" -eq 0 ]; then
        echo "❌ Error: No icon files found in $ICON_DIR. You must add PNG files matching Contents.json."
        MISSING_ICONS=1
    else
        echo "✅ Icon files present (verification of sizes is skipped)."
    fi
fi

# 2. Check Entitlements
echo "Checking Entitlements..."
if grep -q "com.apple.developer.icloud-container-identifiers" "$IOS_DIR/Mahalle.entitlements"; then
    echo "✅ iCloud container entitlement configured."
else
    echo "❌ Warning: iCloud container entitlement might be missing in $IOS_DIR/Mahalle.entitlements."
fi

# 3. Check Info.plist
echo "Checking Info.plist..."
if grep -q "ITSAppUsesNonExemptEncryption" "$IOS_DIR/Info.plist"; then
    echo "✅ Export compliance (ITSAppUsesNonExemptEncryption) handled."
else
    echo "❌ Warning: ITSAppUsesNonExemptEncryption missing from $IOS_DIR/Info.plist. You may be asked about encryption on upload."
fi

# 4. CloudKit Readiness
echo "Checking CloudKit Code..."
if grep -q "CKContainer.default()" "$IOS_DIR/Services/CloudKitService.swift"; then
    echo "✅ CloudKit initialization enabled in code."
else
    echo "⚠️ Warning: CloudKit might still be disabled in $IOS_DIR/Services/CloudKitService.swift. Check 'ensureInitialized()'."
fi

echo "-----------------------------------"
echo "📋 MANUAL CHECKLIST FOR PUBLISHING"
echo "-----------------------------------"
echo "1. [CRITICAL] App Icons: Ensure you have added actual PNG files to Assets.xcassets/AppIcon.appiconset"
echo "2. [CRITICAL] Signing: In Xcode, ensure 'Team' is selected and 'Signing Certificate' is valid."
echo "3. [CRITICAL] CloudKit: Ensure your configured iCloud container in Mahalle.entitlements exists in Apple Developer Portal."
echo "4. [CRITICAL] CloudKit Schema: Run the app once on a device to create the schema, then deploy to Production in CloudKit Dashboard."
echo "5. Metadata: Fill out App Store Connect using contents of 'AppStoreConnect_Metadata.md'."
echo "6. Archive: In Xcode, go to Product -> Archive to build for the App Store."
echo ""
echo "Done."
