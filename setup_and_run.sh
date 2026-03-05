#!/bin/bash
# Complete Xcode Setup and Run Script for Mahalle App
# This will configure everything needed to run the app

set -e

echo "🚀 MAHALLE APP - COMPLETE SETUP & RUN"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}❌ ERROR: Xcode is not installed or xcodebuild not found${NC}"
    echo "Please install Xcode from the App Store first."
    exit 1
fi

echo -e "${GREEN}✅ Xcode found${NC}"

# Check if project exists
if [ ! -f "Mahalle.xcodeproj/project.pbxproj" ]; then
    echo -e "${RED}❌ ERROR: Xcode project not found${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Project found${NC}"

# Get Xcode version
XCODE_VERSION=$(xcodebuild -version | head -n 1)
echo "📱 Xcode: $XCODE_VERSION"

# Check for required files
echo ""
echo "📋 Checking required files..."

REQUIRED_FILES=(
    "MahalleApp.swift"
    "AppState.swift"
    "ContentView.swift"
    "Info.plist"
    "Mahalle.entitlements"
)

MISSING=0
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "  ${GREEN}✅${NC} $file"
    else
        echo -e "  ${RED}❌${NC} $file (MISSING)"
        MISSING=1
    fi
done

if [ $MISSING -eq 1 ]; then
    echo -e "${RED}❌ Missing required files. Cannot proceed.${NC}"
    exit 1
fi

# Check for simulator
echo ""
echo "📱 Checking available simulators..."
SIMULATORS=$(xcrun simctl list devices available | grep "iPhone" | head -n 1)

if [ -z "$SIMULATORS" ]; then
    echo -e "${YELLOW}⚠️  No iPhone simulators found${NC}"
    echo "Opening Xcode to create one..."
    open Mahalle.xcodeproj
    exit 0
fi

echo -e "${GREEN}✅ Simulators available${NC}"

# Get the first available iPhone simulator
DEVICE_ID=$(xcrun simctl list devices available | grep "iPhone" | head -n 1 | grep -oE '\([A-F0-9-]+\)' | tr -d '()' | head -n 1)
DEVICE_NAME=$(xcrun simctl list devices available | grep "iPhone" | head -n 1 | sed 's/.*iPhone \([^)]*\).*/\1/')

if [ -z "$DEVICE_ID" ]; then
    echo -e "${YELLOW}⚠️  Could not determine simulator device${NC}"
    echo "Will use default..."
    DEVICE_NAME="iPhone 15 Pro"
fi

echo "📱 Using: $DEVICE_NAME"

# Clean previous builds
echo ""
echo "🧹 Cleaning previous builds..."
rm -rf build/
rm -rf ~/Library/Developer/Xcode/DerivedData/Mahalle-* 2>/dev/null || true
echo -e "${GREEN}✅ Clean complete${NC}"

# Open Xcode
echo ""
echo "🔧 Opening Xcode..."
open Mahalle.xcodeproj

echo ""
echo "======================================"
echo "✅ SETUP COMPLETE!"
echo "======================================"
echo ""
echo "📝 NEXT STEPS IN XCODE:"
echo ""
echo "1. SIGNING & CAPABILITIES:"
echo "   • Click on 'Mahalle' project (blue icon) in left sidebar"
echo "   • Select 'Mahalle' target"
echo "   • Go to 'Signing & Capabilities' tab"
echo "   • Check 'Automatically manage signing'"
echo "   • Select your Apple Developer Team"
echo ""
echo "2. ADD CLOUDKIT (IMPORTANT):"
echo "   • In 'Signing & Capabilities' tab"
echo "   • Click '+ Capability' button"
echo "   • Search for 'CloudKit' and add it"
echo "   • Container should be: iCloud.com.mahalle.app"
echo ""
echo "3. ADD PUSH NOTIFICATIONS:"
echo "   • Click '+ Capability'"
echo "   • Add 'Push Notifications'"
echo ""
echo "4. SELECT SIMULATOR:"
echo "   • At top toolbar, select: $DEVICE_NAME"
echo ""
echo "5. BUILD & RUN:"
echo "   • Press ⌘R (Command + R) or click Play button"
echo ""
echo "======================================"
echo ""
echo "⏳ Waiting 5 seconds, then attempting build..."
sleep 5

# Try to build (this will show errors if any)
echo ""
echo "🔨 Attempting build..."
if xcodebuild -project Mahalle.xcodeproj \
    -scheme Mahalle \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,name=$DEVICE_NAME" \
    clean build \
    2>&1 | tee /tmp/mahalle_build.log; then
    echo ""
    echo -e "${GREEN}✅ BUILD SUCCESSFUL!${NC}"
    echo ""
    echo "🚀 You can now run the app by pressing ⌘R in Xcode"
else
    echo ""
    echo -e "${YELLOW}⚠️  Build encountered issues. Check the log above.${NC}"
    echo ""
    echo "Common fixes:"
    echo "  • Make sure you've selected your Team in Signing & Capabilities"
    echo "  • Check that CloudKit container is configured"
    echo "  • Try: Product → Clean Build Folder (⌘ShiftK)"
    echo ""
    echo "Full build log saved to: /tmp/mahalle_build.log"
fi

echo ""
echo "======================================"
echo "🎉 READY TO RUN!"
echo "======================================"

