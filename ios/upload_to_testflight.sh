#!/bin/bash

# TestFlight'a Uygulama Yükleme Scripti
# Kullanım: ./upload_to_testflight.sh

set -e  # Hata durumunda dur

echo "🚀 TestFlight'a yükleme başlıyor..."

# Renkler
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Proje dizinine git
PROJECT_DIR="/Users/bozkarabekir/Mahalle/ios"
cd "$PROJECT_DIR" || exit 1

echo -e "${YELLOW}📂 Proje dizini: $PROJECT_DIR${NC}"

# Xcode projesi var mı kontrol et
if [ ! -f "Mahalle.xcodeproj/project.pbxproj" ]; then
    echo -e "${RED}❌ Xcode projesi bulunamadı!${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Xcode projesi bulundu${NC}"

# Bundle ID kontrolü
BUNDLE_ID=$(grep -A 1 "PRODUCT_BUNDLE_IDENTIFIER" Mahalle.xcodeproj/project.pbxproj | grep -v "PRODUCT_BUNDLE_IDENTIFIER" | head -1 | sed 's/.*= //;s/;//')
echo -e "${YELLOW}📦 Bundle ID: $BUNDLE_ID${NC}"

if [ "$BUNDLE_ID" == "mahalle" ]; then
    echo -e "${YELLOW}⚠️  Bundle ID 'mahalle' bulundu. Önerilen: 'com.mahalle.app'${NC}"
    echo -e "${YELLOW}   Xcode'da Bundle ID'yi değiştirmeyi unutma!${NC}"
fi

# Xcode'un yüklü olup olmadığını kontrol et
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}❌ Xcode bulunamadı! Xcode'u yükle.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Xcode bulundu${NC}"

# Xcode Command Line Tools kontrolü
if ! xcode-select -p &> /dev/null; then
    echo -e "${YELLOW}⚠️  Xcode Command Line Tools yüklü değil. Yükleniyor...${NC}"
    xcode-select --install
    echo -e "${YELLOW}   Lütfen kurulumu tamamla ve tekrar dene.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Xcode Command Line Tools yüklü${NC}"

# Clean build
echo -e "${YELLOW}🧹 Clean build yapılıyor...${NC}"
xcodebuild clean -project Mahalle.xcodeproj -scheme Mahalle -configuration Release

echo -e "${GREEN}✅ Clean build tamamlandı${NC}"

# Build kontrolü
echo -e "${YELLOW}🔨 Build kontrol ediliyor...${NC}"
xcodebuild -project Mahalle.xcodeproj \
    -scheme Mahalle \
    -configuration Release \
    -sdk iphoneos \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGNING_REQUIRED=NO \
    -showBuildSettings | grep -q "PRODUCT_BUNDLE_IDENTIFIER" || {
    echo -e "${RED}❌ Build ayarları okunamadı!${NC}"
    exit 1
}

echo -e "${GREEN}✅ Build ayarları OK${NC}"

# Kullanıcıya bilgi ver
echo ""
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Hazır! Şimdi Xcode'da şunları yap:${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo ""
echo "1. Xcode'da projeyi aç:"
echo "   open Mahalle.xcodeproj"
echo ""
echo "2. Bundle ID'yi kontrol et/güncelle:"
echo "   - Project > TARGETS > Mahalle"
echo "   - Signing & Capabilities"
echo "   - Bundle Identifier: com.mahalle.app"
echo ""
echo "3. Team'i seç:"
echo "   - Signing & Capabilities > Team"
echo "   - Apple Developer hesabını seç"
echo ""
echo "4. Archive oluştur:"
echo "   - Product > Destination > Any iOS Device"
echo "   - Product > Archive"
echo ""
echo "5. App Store Connect'e yükle:"
echo "   - Organizer açılacak"
echo "   - 'Distribute App' > 'App Store Connect'"
echo "   - 'Upload' seçeneğini seç"
echo ""
echo -e "${YELLOW}📝 Detaylı rehber için: TESTFLIGHT_YUKLEME_REHBERI.md${NC}"
echo ""

# Xcode'u aç
read -p "Xcode'u şimdi açmak ister misin? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open Mahalle.xcodeproj
    echo -e "${GREEN}✅ Xcode açıldı${NC}"
fi

echo ""
echo -e "${GREEN}🎉 Hazır! TestFlight yükleme adımlarını takip et.${NC}"

