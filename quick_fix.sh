#!/bin/bash
echo "🔧 Quick Fix Script"
echo "=================="
echo ""
echo "1. Cleaning build..."
rm -rf ~/Library/Developer/Xcode/DerivedData/Mahalle-*
echo "✅ Cleaned"
echo ""
echo "2. Checking CoreData model..."
if [ -f "Persistence/MahalleModel.xcdatamodeld/contents" ]; then
    echo "✅ CoreData model exists"
else
    echo "❌ CoreData model missing - create it in Xcode"
fi
echo ""
echo "3. Checking Info.plist..."
if [ -f "Info.plist" ]; then
    echo "✅ Info.plist exists"
else
    echo "❌ Info.plist missing"
fi
echo ""
echo "4. Build status..."
xcodebuild -project Mahalle.xcodeproj -scheme Mahalle -sdk iphonesimulator -destination 'platform=iOS Simulator,id=A642DEF9-131A-4A48-AB0F-D43A8B1679AA' build 2>&1 | tail -3
echo ""
echo "✅ Done! Try running the app now."
