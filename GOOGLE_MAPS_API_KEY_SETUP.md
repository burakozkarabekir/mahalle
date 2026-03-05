# Google Maps API Key Kurulumu

## ❌ Sorun
Uygulama crash ediyor çünkü Google Maps API key eksik!

**Hata:**
```
API key not found. Check that <meta-data android:name="com.google.android.geo.API_KEY" android:value="your API key"/> is in the <application> element of AndroidManifest.xml
```

## ✅ Geçici Çözüm (Uygulandı)

1. ✅ Başlangıç ekranı FeedScreen olarak değiştirildi
2. ✅ MapScreen geçici olarak devre dışı bırakıldı (placeholder mesajı gösteriyor)

Artık uygulama FeedScreen ile başlayacak ve crash etmeyecek!

## 🔑 Google Maps API Key Nasıl Alınır?

### Adım 1: Google Cloud Console'a Gidin
1. https://console.cloud.google.com/ adresine gidin
2. Yeni bir proje oluşturun veya mevcut bir projeyi seçin

### Adım 2: Maps SDK for Android'i Etkinleştirin
1. **APIs & Services** → **Library** bölümüne gidin
2. "Maps SDK for Android" arayın
3. **Enable** butonuna tıklayın

### Adım 3: API Key Oluşturun
1. **APIs & Services** → **Credentials** bölümüne gidin
2. **+ CREATE CREDENTIALS** → **API Key** seçin
3. Oluşturulan API key'i kopyalayın

### Adım 4: API Key'i Sınırlayın (Güvenlik için)
1. Oluşturulan API key'e tıklayın
2. **Application restrictions** → **Android apps** seçin
3. **+ ADD AN ITEM** butonuna tıklayın
4. **Package name**: `com.mahalle.app`
5. **SHA-1 certificate fingerprint**: Terminal'de şu komutu çalıştırın:
   ```bash
   cd android
   ./gradlew signingReport
   ```
   Debug key fingerprint'ini kopyalayın (debug.keystore için)

### Adım 5: API Key'i Uygulamaya Ekleyin
1. `android/app/src/main/res/values/strings.xml` dosyasını açın
2. `YOUR_GOOGLE_MAPS_API_KEY` yerine gerçek API key'inizi yazın:
   ```xml
   <string name="google_maps_key" translatable="false">BURAYA_API_KEY_YAZIN</string>
   ```

### Adım 6: Başlangıç Ekranını Map'e Çevirin
`android/app/src/main/java/com/mahalle/app/ui/screens/ContentView.kt` dosyasında:
```kotlin
NavHost(navController, startDestination = Screen.Map.route, ...)
```

## 🚀 Şimdilik

Uygulama artık FeedScreen ile başlıyor ve crash etmiyor! Map ekranına gittiğinizde placeholder mesajı göreceksiniz.

API key ekledikten sonra MapScreen'i tekrar aktif edebiliriz!

