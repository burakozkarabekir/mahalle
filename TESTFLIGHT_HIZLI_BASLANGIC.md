# 🚀 TestFlight - Hızlı Başlangıç

## ⚡ 5 ADIMDA TESTFLIGHT

### 1️⃣ App Store Connect'te Uygulama Oluştur
```
https://appstoreconnect.apple.com
→ My Apps → + → New App
→ Platform: iOS
→ Name: Mahalle
→ Bundle ID: com.mahalle.app (yeni oluştur)
```

### 2️⃣ Xcode'da Bundle ID Güncelle
```bash
cd /Users/bozkarabekir/Mahalle/ios
open Mahalle.xcodeproj
```
- Project > TARGETS > Mahalle
- Signing & Capabilities
- Bundle Identifier: `com.mahalle.app`
- Team: Apple Developer hesabını seç

### 3️⃣ Archive Oluştur
Xcode'da:
- Product > Destination > Any iOS Device
- Product > Archive (Cmd+B sonra Cmd+Shift+B)

### 4️⃣ App Store Connect'e Yükle
- Organizer penceresi açılacak
- "Distribute App" tıkla
- "App Store Connect" seç
- "Upload" seç
- Yükleme tamamlanana kadar bekle (5-10 dakika)

### 5️⃣ TestFlight'ta Test Et
- App Store Connect > My Apps > Mahalle > TestFlight
- Build işlenene kadar bekle (10-30 dakika)
- "Internal Testing" veya "External Testing" ekle
- Test kullanıcılarına email gönder

---

## 🎯 HIZLI KOMUTLAR

```bash
# Xcode'u aç
cd /Users/bozkarabekir/Mahalle/ios
open Mahalle.xcodeproj

# Script çalıştır (kontrol için)
./upload_to_testflight.sh
```

---

## ⚠️ ÖNEMLİ NOTLAR

1. **Bundle ID**: `com.mahalle.app` formatında olmalı
2. **Signing**: Apple Developer hesabın Xcode'da ekli olmalı
3. **İlk Build**: 10-30 dakika işleme süresi
4. **CloudKit**: App Store Connect'te Bundle ID'de aktif olmalı

---

## 📚 DETAYLI REHBER

Tam detaylı rehber için: `TESTFLIGHT_YUKLEME_REHBERI.md`

**Başarılar! 🚀**

