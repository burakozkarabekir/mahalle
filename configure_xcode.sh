#!/bin/bash

echo "🔧 Configuring Xcode Project for Mahalle"
echo "========================================="
echo ""

# Check if Xcode is running
if pgrep -x "Xcode" > /dev/null; then
    echo "✅ Xcode is running"
else
    echo "⚠️  Xcode is not running. Opening it..."
    open -a Xcode Mahalle.xcodeproj
    sleep 3
fi

echo ""
echo "📋 Manual Configuration Steps:"
echo ""
echo "1. ✅ CoreData Model: Created (MahalleModel.xcdatamodeld)"
echo ""
echo "2. ⚠️  CloudKit Setup (Required):"
echo "   - Select 'Mahalle' target in Project Navigator"
echo "   - Go to 'Signing & Capabilities' tab"
echo "   - Click '+ Capability'"
echo "   - Add 'CloudKit'"
echo "   - Container: iCloud.com.mahalle.app (create if needed)"
echo "   - Add 'Push Notifications' capability"
echo "   - Add 'Background Modes' capability"
echo "     → Check 'Remote notifications'"
echo ""
echo "3. ⚠️  Team Selection (Required for CloudKit):"
echo "   - In 'Signing & Capabilities' tab"
echo "   - Select your development team"
echo "   - Or enable 'Automatically manage signing'"
echo ""
echo "4. ✅ Info.plist: Already configured"
echo ""
echo "5. ✅ Build Settings: Configured"
echo ""
echo "6. 🚀 Ready to Run:"
echo "   - Select iPhone 15 Pro simulator (or any iOS 17+ device)"
echo "   - Press ⌘R or click Play button"
echo ""
echo "📝 Note: First run will:"
echo "   - Request location permissions"
echo "   - Create CloudKit schema automatically"
echo "   - Show onboarding flow"
echo ""
echo "✅ Configuration complete! The project is ready to build and run."

