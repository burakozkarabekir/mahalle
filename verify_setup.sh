#!/bin/bash

echo "🔍 Verifying Mahalle project setup..."
echo ""

# Check for required files
echo "Checking required files..."

REQUIRED_FILES=(
    "MahalleApp.swift"
    "AppState.swift"
    "ContentView.swift"
    "Models/Post.swift"
    "Models/Comment.swift"
    "Models/User.swift"
    "Models/Category.swift"
    "Services/LocationService.swift"
    "Services/CloudKitService.swift"
    "Services/ImageService.swift"
    "Services/NotificationService.swift"
    "Services/KeychainService.swift"
    "Repositories/PostRepository.swift"
    "Repositories/CommentRepository.swift"
    "Repositories/UserRepository.swift"
    "Persistence/CoreDataStack.swift"
    "Info.plist"
)

MISSING_FILES=()

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file (MISSING)"
        MISSING_FILES+=("$file")
    fi
done

echo ""
if [ ${#MISSING_FILES[@]} -eq 0 ]; then
    echo "✅ All required files are present!"
else
    echo "❌ Missing ${#MISSING_FILES[@]} file(s)"
fi

echo ""
echo "📋 Next Steps:"
echo "1. Open Xcode"
echo "2. Create a new iOS App project named 'Mahalle'"
echo "3. Add all Swift files to the project"
echo "4. Follow QUICK_START.md for detailed instructions"
echo ""
echo "Or use XcodeGen (if installed):"
echo "  brew install xcodegen"
echo "  xcodegen generate"
echo "  open Mahalle.xcodeproj"

