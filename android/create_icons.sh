#!/bin/bash
# Create placeholder launcher icons
# This creates simple XML drawable icons that work without images

echo "Creating placeholder launcher icons..."

# Create ic_launcher_foreground.xml (simple icon)
cat > android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_foreground.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#2196F3"
        android:pathData="M54,54m-48,0a48,48 0,1 1,96 0a48,48 0,1 1,-96 0"/>
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M54,30 L54,54 L78,54 Z"/>
</vector>
EOF

# Create placeholder PNG files (Android Studio will generate these automatically)
# For now, we'll use a workaround - create simple drawable icons

echo "✅ Placeholder icons created"
echo "Note: You can replace these with actual icon images later"

