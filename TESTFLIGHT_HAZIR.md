# 🎉 TestFlight Rehberi Hazır!

## 📚 Hazırlanan Dosyalar

1. **TESTFLIGHT_YUKLEME_REHBERI.md** - Detaylı adım adım rehber
2. **TESTFLIGHT_HIZLI_BASLANGIC.md** - Hızlı başlangıç (5 adım)
3. **ios/upload_to_testflight.sh** - Yardımcı kontrol scripti

---

## ⚡ HIZLI BAŞLANGIÇ (5 Adım)

### 1. App Store Connect'te Uygulama Oluştur
- https://appstoreconnect.apple.com
- My Apps → + → New App
- Bundle ID: `com.mahalle.app` (yeni oluştur)

### 2. Xcode'da Bundle ID Güncelle
```bash
cd /Users/bozkarabekir/Mahalle/ios
open Mahalle.xcodeproj
```
- Bundle Identifier: `com.mahalle.app` yap
- Team: Apple Developer hesabını seç

### 3. Archive Oluştur
- Xcode: Product > Archive

### 4. App Store Connect'e Yükle
- Organizer'da "Distribute App" tıkla
- "App Store Connect" seç ve yükle

### 5. TestFlight'ta Test Kullanıcıları Ekle
- App Store Connect > TestFlight
- Test kullanıcıları ekle

---

## 📋 ÖNEMLİ KONTROLLER

### Bundle Identifier
- **Şu anki:** `mahalle`
- **Olması gereken:** `com.mahalle.app`
- Xcode'da değiştir!

### Signing
- Apple Developer hesabın Xcode'da ekli olmalı
- Xcode > Preferences > Accounts

### CloudKit
- App Store Connect'te Bundle ID'de CloudKit aktif olmalı

---

## 🚀 Başlamak İçin

```bash
# Rehberleri oku
cat TESTFLIGHT_HIZLI_BASLANGIC.md
cat TESTFLIGHT_YUKLEME_REHBERI.md

# Xcode'u aç
cd ios && open Mahalle.xcodeproj
```

---

## ❓ Yardım

Sorun yaşarsan:
1. `TESTFLIGHT_YUKLEME_REHBERI.md` dosyasını oku
2. Xcode Console loglarını kontrol et
3. App Store Connect'te build durumunu kontrol et

**Başarılar! TestFlight'a yüklemeye hazırsın! 🚀**

