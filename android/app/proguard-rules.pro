# Mahalle ProGuard Rules

# Firebase / Firestore
-keep class com.mahalle.app.data.models.** { *; }
-keepclassmembers class com.mahalle.app.data.models.** { *; }

# Room Database Entities
-keep class com.mahalle.app.data.local.database.entities.** { *; }

# Firebase Firestore
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Google Maps
-keep class com.google.android.gms.maps.** { *; }
-keep class com.google.maps.android.** { *; }

# Coil
-dontwarn coil.**

# Kotlin Coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}

# Compose
-dontwarn androidx.compose.**

# Keep default constructors for Firebase deserialization
-keepclassmembers class * {
    public <init>();
}
