# Android Studio Emülatörde Çalıştırma Talimatları

## ✅ Build Başarılı!

Android uygulaması başarıyla build edildi. Artık emülatörde çalıştırabilirsiniz.

## 🚀 Adımlar:

### 1. Android Studio'yu Açın
```bash
open -a "Android Studio"
```

### 2. Projeyi Açın
- Android Studio'da: `File` → `Open`
- Şu klasörü seçin: `/Users/bozkarabekir/Mahalle/android`

### 3. Emülatörü Başlatın

**Yöntem 1: Android Studio içinden**
1. Android Studio'da sağ üstteki cihaz seçicisini tıklayın
2. `Create Device` veya mevcut bir emülatörü seçin
3. `Play` butonuna tıklayarak emülatörü başlatın

**Yöntem 2: Komut satırından**
```bash
# Mevcut AVD'leri listeleyin
emulator -list-avds

# Bir emülatör başlatın (ilk listedeki ismi kullanın)
emulator -avd <emulator_name> &
```

### 4. Uygulamayı Çalıştırın

**Yöntem 1: Android Studio'dan**
- Emülatör başladıktan sonra (boot olana kadar bekleyin)
- Android Studio'da yeşil `Run` butonuna tıklayın veya `Shift+F10` tuşlarına basın

**Yöntem 2: Gradle ile**
```bash
cd /Users/bozkarabekir/Mahalle/android
./gradlew installDebug
adb shell am start -n com.mahalle.app/.MainActivity
```

### 5. Uygulama Açıldığında

Artık yeni UI'yi göreceksiniz:
- ✅ iOS ile eşleşen modern kart tasarımları
- ✅ Kategori filtreleri
- ✅ Şehir/Mahalle seçicisi
- ✅ Floating action button
- ✅ Düzgün boşluklar ve renkler

## 📱 İlk Çalıştırma

Uygulama ilk açıldığında:
- Konum izni isteyecek (kabul edin)
- Harita ekranı görünecek
- Tab navigasyonu ile ekranlar arasında gezinebilirsiniz

## 🐛 Sorun Giderme

**"No connected devices" hatası alırsanız:**
- Emülatörün tamamen başlamasını bekleyin (birkaç dakika sürebilir)
- Android Studio'da Device Manager'dan emülatörün durumunu kontrol edin

**Build hatası alırsanız:**
```bash
cd /Users/bozkarabekir/Mahalle/android
./gradlew clean
./gradlew assembleDebug
```

## 🎨 Yeni UI Özellikleri

- ✅ **FeedScreen**: iOS ile tam uyumlu
- ✅ **PostCard**: Modern kart tasarımı
- ✅ **CategoryFilter**: Yatay kaydırılabilir filtreler
- ✅ **ChannelSelector**: Şehir/Mahalle seçimi
- ✅ **iOS-like renkler**: Mavi tonlar (#007AFF)

Uygulama hazır! 🚀

