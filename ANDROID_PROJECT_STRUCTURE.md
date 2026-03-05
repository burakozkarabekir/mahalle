# Android Project Structure for Mahalle App

## Project Layout
```
MahalleAndroid/
├── app/
│   ├── src/main/
│   │   ├── java/com/mahalle/app/
│   │   │   ├── MainActivity.kt
│   │   │   ├── MahalleApplication.kt
│   │   │   ├── data/
│   │   │   │   ├── models/
│   │   │   │   ├── repositories/
│   │   │   │   ├── local/
│   │   │   │   │   ├── database/
│   │   │   │   │   └── entities/
│   │   │   │   └── remote/
│   │   │   ├── ui/
│   │   │   │   ├── theme/
│   │   │   │   ├── screens/
│   │   │   │   └── components/
│   │   │   ├── viewmodels/
│   │   │   ├── services/
│   │   │   └── utils/
│   │   ├── res/
│   │   │   ├── values/
│   │   │   │   ├── strings.xml
│   │   │   │   └── colors.xml
│   │   │   └── drawable/
│   │   └── AndroidManifest.xml
│   └── build.gradle.kts
├── build.gradle.kts
└── settings.gradle.kts
```

