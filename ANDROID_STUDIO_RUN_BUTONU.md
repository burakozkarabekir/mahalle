# Android Studio Run Butonu İnaktif - Çözüm

## 🔍 Sorun
Android Studio'da Run butonu (yeşil play butonu) inaktif/gri görünüyor.

## ✅ Çözüm Adımları

### 1. **Gradle Sync Yapın**
Android Studio'da:
- **File → Sync Project with Gradle Files** (veya toolbar'daki sync ikonu)
- Veya: **File → Invalidate Caches → Invalidate and Restart**

### 2. **Build Yapın**
- **Build → Make Project** (veya `Cmd+B` / `Ctrl+B`)
- Build başarılı olmalı (✅ BUILD SUCCESSFUL)

### 3. **Cihaz/Emülatör Seçin**
Android Studio'nun üst kısmında:
- Cihaz seçici dropdown'ını açın
- Bir emülatör seçin veya fiziksel cihaz bağlayın
- "No devices" görünüyorsa → Device Manager'dan emülatör başlatın

### 4. **Run Configuration Kontrolü**
- Run butonunun yanındaki dropdown'ı kontrol edin
- "app" seçili olmalı
- Eğer yoksa: **Run → Edit Configurations** → "+" → "Android App" → "app" seçin

### 5. **Projeyi Yeniden Açın**
- **File → Close Project**
- Sonra: **Open** → `~/Mahalle/android` klasörünü tekrar açın

## 🚀 Hızlı Komut Satırı Çözümü

Terminal'de şu komutları çalıştırın:

```bash
cd ~/Mahalle/android
./gradlew clean
./gradlew assembleDebug
```

Build başarılı olursa, Android Studio'da:
1. **File → Sync Project with Gradle Files**
2. Cihaz seçin
3. Run butonuna basın

## ⚠️ Yaygın Sorunlar

### "No target device found"
→ Device Manager'dan bir emülatör başlatın veya USB ile cihaz bağlayın

### "Gradle sync failed"
→ **File → Invalidate Caches → Invalidate and Restart**

### "Cannot resolve symbol"
→ **Build → Clean Project** → **Build → Rebuild Project**

## ✅ Kontrol Listesi

- [ ] Gradle sync yapıldı
- [ ] Build başarılı (Build > Make Project)
- [ ] Cihaz/emülatör seçili
- [ ] Run configuration "app" olarak ayarlı
- [ ] Proje düzgün açıldı (`~/Mahalle/android`)

Bu adımları izledikten sonra Run butonu aktif olmalı!

