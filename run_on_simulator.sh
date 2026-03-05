#!/bin/bash

# Device to use - switching to iPhone 16 as it has iOS 18.0
DEVICE_NAME="iPhone 16"

echo "🚀 Preparing to run on $DEVICE_NAME..."

# 1. Boot the simulator if not already booted
echo "📱 Booting simulator..."
xcrun simctl boot "$DEVICE_NAME" 2>/dev/null || true
open -a Simulator

# 2. Build the app
echo "🛠 Building app..."
# Using a more specific destination and removing silent pipe to see errors
xcodebuild -project ios/Mahalle.xcodeproj \
           -scheme Mahalle \
           -destination "platform=iOS Simulator,name=$DEVICE_NAME" \
           -configuration Debug \
           -derivedDataPath build \
           clean build

if [ $? -ne 0 ]; then
    echo "❌ Build failed. See output above."
    exit 1
fi

# 3. Find the app bundle
APP_PATH=$(find build -name "Mahalle.app" | head -n 1)

if [ -z "$APP_PATH" ]; then
    echo "❌ Could not find built app bundle."
    exit 1
fi

# 4. Install and Launch
echo "⬇️ Installing..."
xcrun simctl install booted "$APP_PATH"

echo "▶️ Launching..."
xcrun simctl launch booted com.mahalle.app

echo "✅ App launched on $DEVICE_NAME!"
