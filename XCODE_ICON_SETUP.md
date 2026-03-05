# Xcode'da App Icon Setup - Adım Adım

## ⚠️ Kritik: Assets.xcassets Xcode Projesine Eklenmeli

Ikonlar oluşturuldu ama Xcode projesine eklenmesi gerekiyor. İşte adım adım:

## Adım 1: Xcode'da Assets.xcassets'i Ekle

1. **Xcode'u aç:**
   ```bash
   open ios/Mahalle.xcodeproj
   ```

2. **Project Navigator'da:**
   - Sol panelde `Mahalle` projesine sağ tıkla
   - **"Add Files to Mahalle..."** seç

3. **Dosyayı seç:**
   - `ios/Assets.xcassets` klasörünü seç
   - ✅ **"Create groups"** seçili olsun
   - ✅ **"Add to targets: Mahalle"** işaretli olsun
   - **"Add"** tıkla

## Adım 2: AppIcon Set'ini Kontrol Et

1. **Project Navigator'da:**
   - `Assets.xcassets` → `AppIcon` aç

2. **İkon slotlarını kontrol et:**
   - iPhone App (60pt) → **120x120** olmalı ✅
   - iPad App (76pt) → **152x152** olmalı ✅
   - App Store → **1024x1024** olmalı ✅

3. **Eğer boş görünüyorsa:**
   - İkon dosyalarını (`icon-120.png`, `icon-152.png`, vb.) Finder'dan sürükle-bırak yap
   - Veya her slot'a çift tıklayıp dosyayı seç

## Adım 3: General Ayarlarını Kontrol Et

1. **Target seç:**
   - Sol panelde `Mahalle` projesine tıkla
   - **"Mahalle"** target'ını seç
   - **"General"** tab'ına git

2. **App Icons Source:**
   - **"App Icons and Launch Images"** bölümünde
   - **"App Icons Source"** = **"AppIcon"** olmalı ✅
   - Eğer boşsa, dropdown'dan **"AppIcon"** seç

## Adım 4: Build Settings Kontrolü

1. **Build Settings tab'ına git**
2. **"Asset Catalog"** yaz ve filtrele
3. Şunlar olmalı:
   - ✅ `ASSETCATALOG_COMPILER_APPICON_NAME` = `AppIcon`
   - ✅ `INFOPLIST_KEY_CFBundleIconName` = `AppIcon` (yeni eklendi)

## Adım 5: Info.plist Kontrolü

`Info.plist` dosyasında şu satır olmalı:
```xml
<key>CFBundleIconName</key>
<string>AppIcon</string>
```

✅ Bu zaten ekli.

## Adım 6: Clean & Build

1. **Clean:**
   - `Product` → `Clean Build Folder` (⌘ShiftK)

2. **Build:**
   - `Product` → `Build` (⌘B)
   - Hata olmamalı

3. **Archive:**
   - Device seçici: **"Any iOS Device"** (Simulator değil!)
   - `Product` → `Archive` (⌘B sonra ⌘R değil!)

## Sorun Giderme

### "AppIcon not found" hatası
- Assets.xcassets projeye eklendi mi kontrol et (Adım 1)
- Build Settings'te `ASSETCATALOG_COMPILER_APPICON_NAME` kontrol et

### "CFBundleIconName missing" hatası
- Info.plist'te `CFBundleIconName` var mı kontrol et
- Build Settings'te `INFOPLIST_KEY_CFBundleIconName` = `AppIcon` olmalı

### İkonlar görünmüyor
- AppIcon.appiconset içinde dosyalar var mı kontrol et
- Xcode'da AppIcon set'ini aç, slotlar dolu mu bak
- İkon dosyalarını manuel olarak slotlara sürükle

## Doğrulama

Archive yaptıktan sonra:
1. **Organizer** açılır
2. Archive'ı seç
3. **"Validate App"** tıkla
4. İkon hataları olmamalı ✅

## Özet Checklist

- [ ] Assets.xcassets Xcode projesine eklendi
- [ ] AppIcon set'i içinde ikonlar var
- [ ] General → App Icons Source = AppIcon
- [ ] Build Settings → ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon
- [ ] Build Settings → INFOPLIST_KEY_CFBundleIconName = AppIcon
- [ ] Info.plist → CFBundleIconName = AppIcon
- [ ] Clean Build Folder yapıldı
- [ ] Archive başarılı
- [ ] Validate App geçti
