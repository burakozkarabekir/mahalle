#!/bin/bash

# Bundle ID Güncelleme Scripti
# Kullanım: ./update_bundle_id.sh com.bozkarabekir.mahalle

set -e

NEW_BUNDLE_ID=${1:-"com.bozkarabekir.mahalle"}

if [ -z "$NEW_BUNDLE_ID" ]; then
    echo "❌ Bundle ID gerekli!"
    echo "Kullanım: ./update_bundle_id.sh com.bozkarabekir.mahalle"
    exit 1
fi

echo "🔄 Bundle ID güncelleniyor: $NEW_BUNDLE_ID"

PROJECT_DIR="/Users/bozkarabekir/Mahalle/ios"
cd "$PROJECT_DIR" || exit 1

# CloudKit container ID oluştur (iCloud. prefix ekle)
CLOUDKIT_CONTAINER="iCloud.$NEW_BUNDLE_ID"

echo "📦 Bundle ID: $NEW_BUNDLE_ID"
echo "☁️  CloudKit Container: $CLOUDKIT_CONTAINER"

# Xcode projesi Bundle ID güncelle
if [ -f "Mahalle.xcodeproj/project.pbxproj" ]; then
    echo "📝 Xcode projesi güncelleniyor..."
    
    # Bundle ID'yi değiştir (sadece app için, test için değil)
    sed -i '' "s/PRODUCT_BUNDLE_IDENTIFIER = mahalle;/PRODUCT_BUNDLE_IDENTIFIER = $NEW_BUNDLE_ID;/g" \
        Mahalle.xcodeproj/project.pbxproj
    
    echo "✅ Xcode projesi güncellendi"
fi

# CloudKit container güncelle
if [ -f "Mahalle.entitlements" ]; then
    echo "☁️  CloudKit container güncelleniyor..."
    
    # Eski container ID'yi yeni ile değiştir
    sed -i '' "s|iCloud.com.mahalle.app|$CLOUDKIT_CONTAINER|g" \
        Mahalle.entitlements
    
    echo "✅ CloudKit container güncellendi"
fi

echo ""
echo "✅ Güncelleme tamamlandı!"
echo ""
echo "📋 Yapılacaklar:"
echo "1. Xcode'u aç: open Mahalle.xcodeproj"
echo "2. Bundle Identifier'ı kontrol et: $NEW_BUNDLE_ID"
echo "3. Team'i seç (Apple Developer hesabın)"
echo "4. CloudKit container'ı kontrol et: $CLOUDKIT_CONTAINER"
echo "5. App Store Connect'te yeni Bundle ID ile uygulama oluştur"
echo ""
echo "🚀 TestFlight rehberi: TESTFLIGHT_YUKLEME_REHBERI.md"

