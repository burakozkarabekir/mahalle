#!/bin/bash

# Script to verify app icon setup is correct

echo "🔍 App Icon Setup Verification"
echo "================================"
echo ""

ERRORS=0
WARNINGS=0

# Check 1: Required icon files exist
echo "1️⃣ Checking required icon files..."
REQUIRED_ICONS=("icon-120.png" "icon-152.png" "icon-1024.png")
ICON_DIR="ios/Assets.xcassets/AppIcon.appiconset"

for icon in "${REQUIRED_ICONS[@]}"; do
    if [ -f "$ICON_DIR/$icon" ]; then
        SIZE=$(file "$ICON_DIR/$icon" | grep -oE '[0-9]+ x [0-9]+' | head -1)
        echo "   ✅ $icon exists ($SIZE)"
    else
        echo "   ❌ $icon MISSING"
        ((ERRORS++))
    fi
done

# Check 2: Contents.json exists and is valid
echo ""
echo "2️⃣ Checking Contents.json..."
if [ -f "$ICON_DIR/Contents.json" ]; then
    echo "   ✅ Contents.json exists"
    
    # Check for required concrete filenames in JSON
    if grep -q '"filename" : "icon-120.png"' "$ICON_DIR/Contents.json"; then
        echo "   ✅ 120x120 (iPhone) configured"
    else
        echo "   ⚠️  120x120 (iPhone) not found in Contents.json"
        ((WARNINGS++))
    fi
    
    if grep -q '"filename" : "icon-152.png"' "$ICON_DIR/Contents.json"; then
        echo "   ✅ 152x152 (iPad) configured"
    else
        echo "   ⚠️  152x152 (iPad) not found in Contents.json"
        ((WARNINGS++))
    fi
    
    if grep -q '"filename" : "icon-1024.png"' "$ICON_DIR/Contents.json"; then
        echo "   ✅ 1024x1024 (App Store) configured"
    else
        echo "   ⚠️  1024x1024 (App Store) not found in Contents.json"
        ((WARNINGS++))
    fi
else
    echo "   ❌ Contents.json MISSING"
    ((ERRORS++))
fi

# Check 3: Info.plist has CFBundleIconName
echo ""
echo "3️⃣ Checking Info.plist..."
if grep -q "CFBundleIconName" "ios/Info.plist"; then
    VALUE=$(grep -A1 "CFBundleIconName" "ios/Info.plist" | tail -1 | sed 's/.*<string>\(.*\)<\/string>.*/\1/')
    if [ "$VALUE" = "AppIcon" ]; then
        echo "   ✅ CFBundleIconName = AppIcon"
    else
        echo "   ⚠️  CFBundleIconName = $VALUE (should be 'AppIcon')"
        ((WARNINGS++))
    fi
else
    echo "   ❌ CFBundleIconName MISSING in Info.plist"
    ((ERRORS++))
fi

# Check 4: Build settings
echo ""
echo "4️⃣ Checking Build Settings..."
if grep -q "ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon" "ios/Mahalle.xcodeproj/project.pbxproj"; then
    echo "   ✅ ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon"
else
    echo "   ❌ ASSETCATALOG_COMPILER_APPICON_NAME not set correctly"
    ((ERRORS++))
fi

if grep -q "INFOPLIST_KEY_CFBundleIconName = AppIcon" "ios/Mahalle.xcodeproj/project.pbxproj"; then
    echo "   ✅ INFOPLIST_KEY_CFBundleIconName = AppIcon"
else
    echo "   ⚠️  INFOPLIST_KEY_CFBundleIconName not set (will use Info.plist value)"
    ((WARNINGS++))
fi

# Check 5: Assets.xcassets in project (basic check)
echo ""
echo "5️⃣ Checking Assets.xcassets reference..."
if [ -d "ios/Assets.xcassets" ]; then
    echo "   ✅ Assets.xcassets directory exists"
    if grep -q "Assets.xcassets" "ios/Mahalle.xcodeproj/project.pbxproj"; then
        echo "   ✅ Assets.xcassets referenced in Xcode project"
    else
        echo "   ⚠️  Assets.xcassets may not be referenced in Xcode project"
        ((WARNINGS++))
    fi
else
    echo "   ❌ Assets.xcassets directory MISSING"
    ((ERRORS++))
fi

# Summary
echo ""
echo "================================"
echo "📊 Summary:"
echo "   Errors: $ERRORS"
echo "   Warnings: $WARNINGS"
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo "✅ All checks passed! Icons are properly configured."
    echo ""
    echo "Next steps:"
    echo "1. Open Xcode: open ios/Mahalle.xcodeproj"
    echo "2. Verify App Icons Source in General tab = AppIcon"
    echo "3. Clean Build Folder (⌘ShiftK)"
    echo "4. Archive (Product → Archive)"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo "⚠️  Some warnings found. Review above."
    echo ""
    echo "Most important: Add Assets.xcassets to Xcode project!"
    echo "See XCODE_ICON_SETUP.md for detailed instructions."
    exit 0
else
    echo "❌ Errors found! Please fix them before archiving."
    exit 1
fi
