# Info.plist Configuration

Add the following keys to your Info.plist file:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Yakınınızdaki paylaşımları göstermek için konumunuza ihtiyaç duyuyoruz.</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Paylaşımlarınıza görsel eklemek için fotoğraf kütüphanenize erişim gerekiyor.</string>
```

## CloudKit Configuration

1. Enable CloudKit capability in Xcode
2. Set CloudKit container identifier to: `iCloud.com.mahalle.app`
3. Enable Push Notifications capability
4. Configure Background Modes:
   - Remote notifications
   - Background fetch (optional)

## CoreData Model Setup

1. Create a new CoreData model file named `MahalleModel.xcdatamodeld`
2. Follow the schema described in `Persistence/CoreDataModel.md`
3. Set Codegen to "Manual/None" for all entities
4. Use the entity classes provided in `Persistence/*Entity+CoreDataClass.swift`

