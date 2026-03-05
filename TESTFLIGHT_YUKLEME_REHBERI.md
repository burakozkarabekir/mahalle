# 🚀 TestFlight'a Uygulama Yükleme Rehberi

## 📋 ÖN HAZIRLIK

### 1. Bundle Identifier Kontrolü
Şu anki bundle identifier: `mahalle` 
**ÖNERİLEN:** `com.mahalle.app` formatına çevir (App Store Connect'te yeni bir uygulama oluştururken belirleyeceksin)

### 2. Gerekli Bilgiler
- ✅ Apple Developer hesabı (Aldın)
- ✅ Xcode yüklü
- ✅ Uygulama adı: **Mahalle**
- ✅ Versiyon: 1.0.0 (1)

---

## 📱 ADIM ADIM TESTFLIGHT YÜKLEME

### ADIM 1: App Store Connect'te Uygulama Oluştur

1. **App Store Connect'e Git**
   - https://appstoreconnect.apple.com adresine git
   - Apple ID ile giriş yap

2. **Yeni Uygulama Oluştur**
   - "My Apps" > "+" butonuna tıkla
   - "New App" seçeneğini seç
   
3. **Uygulama Bilgilerini Doldur**
   ```
   Platform: iOS
   Name: Mahalle
   Primary Language: Turkish (Türkçe)
   Bundle ID: com.mahalle.app (yeni oluştur)
   SKU: mahalle-app-001 (benzersiz bir kod)
   ```
   
4. **Bundle ID Oluşturma**
   - Eğer Bundle ID yoksa:
   - "Certificates, Identifiers & Profiles" > "Identifiers" > "+"
   - "App IDs" > "App"
   - Bundle ID: `com.mahalle.app`
   - Capabilities: 
     - ✅ CloudKit
     - ✅ Push Notifications
     - ✅ Location Services
     - ✅ Background Modes

### ADIM 2: Xcode'da Bundle ID'yi Güncelle

1. **Xcode'da Projeyi Aç**
   ```bash
   cd /Users/bozkarabekir/Mahalle/ios
   open Mahalle.xcodeprojfsaafsfasafs
   ```

2. **Bundle Identifier'ı Değiştir**
   - Sol panelde "Mahalle" projesini seç
   - "TARGETS" > "Mahalle" seç
   - "Signing & Capabilities" sekmesine git
   - "Bundle Identifier" kısmını `com.mahalle.app` yap
   - "Team" kısmında Apple Developer hesabını seç

3. **Signing Ayarları**
   - ✅ "Automatically manage signing" işaretli olsun
   - Team: Apple Developer hesabın seçili olsun

### ADIM 3: Archive Oluştur

1. **Release Build**
   - Xcode üst menüden "Product" > "Scheme" > "Mahalle" seç
   - "Product" > "Destination" > "Any iOS Device" seç
   - VEYA gerçek iPhone'unu bağla ve seç

2. **Archive Oluştur**
   - Xcode menü: "Product" > "Archive"
   - İlk kez yapıyorsan, birkaç dakika sürebilir
   - Build başarılı olunca "Organizer" penceresi açılacak

3. **Archive Kontrol**
   - Archive başarılı oldu mu kontrol et
   - Sol panelde "Archives" sekmesinde görünecek

### ADIM 4: App Store Connect'e Yükle

1. **Organizer'da Archive Seç**
   - Organizer penceresinde en son archive'ı seç
   - "Distribute App" butonuna tıkla

2. **Dağıtım Yöntemi Seç**
   - ✅ "App Store Connect" seçeneğini seç
   - "Next" tıkla

3. **Dağıtım Seçenekleri**
   - ✅ "Upload" seçeneğini seç
   - "Next" tıkla

4. **Otomatik İmzalama**
   - ✅ "Automatically manage signing" seçili olsun
   - "Next" tıkla

5. **Kontroller**
   - "Upload" butonuna tıkla
   - Yükleme işlemi başlayacak (5-10 dakika sürebilir)

### ADIM 5: TestFlight'ta Yapılandırma

1. **App Store Connect'te Kontrol**
   - App Store Connect > "My Apps" > "Mahalle"
   - "TestFlight" sekmesine git
   - Yüklenen build görünecek (işlem 10-30 dakika sürebilir)

2. **Build İşleme**
   - Build durumu "Processing" olarak görünecek
   - İşlem tamamlanınca "Ready to Test" olacak

3. **Test Kullanıcıları Ekle**
   - "TestFlight" sekmesinde "Internal Testing" veya "External Testing"
   - "Internal Testing" için:
     - Team üyelerini otomatik ekler
     - Hemen test edebilirsin
   - "External Testing" için:
     - Beta App Review gerektirir (1-2 gün)
     - Herkesi ekleyebilirsin (100 test kullanıcısı)

4. **Test Kullanıcıları Ekleme**
   - "+" butonuna tıkla
   - Email adresleri ekle
   - Test kullanıcılarına email gidecek

---

## 🔧 SCRIPT İLE HIZLI YÜKLEME

TestFlight'a hızlı yüklemek için script hazırladım:

### `upload_to_testflight.sh`

Bu script:
- ✅ Archive oluşturur
- ✅ App Store Connect'e yükler
- ✅ Otomatik signing yapar

```bash
cd /Users/bozkarabekir/Mahalle/ios
./upload_to_testflight.sh
```

---

## ⚠️ ÖNEMLİ NOTLAR

### 1. Bundle ID Değişikliği
Bundle ID'yi `mahalle`'den `com.mahalle.app`'e değiştirdikten sonra:
- Xcode'da Clean Build yap: `Product` > `Clean Build Folder` (Shift+Cmd+K)
- Tekrar build et

### 2. Signing Sorunları
Eğer signing hatası alırsan:
- Apple Developer hesabına giriş yap
- Xcode > Preferences > Accounts > Apple ID ekle
- Team'i seç

### 3. CloudKit Container
CloudKit container: `iCloud.com.mahalle.app`
- App Store Connect'te Bundle ID oluştururken CloudKit'i aktif et
- Xcode'da entitlements dosyasını kontrol et

### 4. İlk Yükleme Süresi
- İlk build: 10-30 dakika işleme süresi
- Sonraki buildler: 5-15 dakika

---

## 📝 METADATA HAZIRLIĞI

TestFlight için gerekli bilgiler:
- ✅ Uygulama adı: Mahalle
- ✅ Versiyon: 1.0.0
- ✅ Build: 1
- ✅ Açıklama (isteğe bağlı)
- ✅ Screenshots (isteğe bağlı - test için gerekli değil)

---

## 🎯 HIZLI BAŞLANGIÇ

1. **App Store Connect'te uygulama oluştur** (5 dakika)
2. **Bundle ID'yi Xcode'da güncelle** (2 dakika)
3. **Archive oluştur** (5-10 dakika)
4. **Upload et** (5-10 dakika)
5. **TestFlight'ta test kullanıcıları ekle** (2 dakika)

**TOPLAM SÜRE: ~30 dakika**

---

## ❓ YARDIM

Sorun yaşarsan:
- Xcode Console loglarını kontrol et
- App Store Connect'te build durumunu kontrol et
- Apple Developer Support'a başvur

**Başarılar! 🚀**

