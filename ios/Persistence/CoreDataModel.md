# CoreData Model Schema

This file describes the CoreData model structure. Create a `.xcdatamodeld` file named `MahalleModel.xcdatamodeld` with the following entities:

## PostEntity
- id: String (required)
- userId: String (required)
- title: String (required)
- body: String (required)
- category: String (required)
- city: String (required)
- neighborhood: String (required)
- latitude: Double (required)
- longitude: Double (required)
- radiusMeters: Int32 (required, default: 3000)
- imageAssetId: String (optional)
- upvotes: Int32 (required, default: 0)
- reports: Int32 (required, default: 0)
- createdAt: Date (required)
- lastSyncedAt: Date (optional)
- isDirty: Bool (required, default: false)

Indexes: id (unique), city, neighborhood

## CommentEntity
- id: String (required)
- postId: String (required)
- userId: String (required)
- body: String (required)
- createdAt: Date (required)
- lastSyncedAt: Date (optional)
- isDirty: Bool (required, default: false)

Indexes: id (unique), postId

## VoteEntity
- postId: String (required)
- userId: String (required)
- createdAt: Date (required)

Indexes: postId, userId (composite unique)

## UserEntity
- id: String (required)
- nickname: String (required, default: "Komşu")
- createdAt: Date (required)
- blockedUserIds: Transformable (Array<String>)
- lastSyncedAt: Date (optional)

Indexes: id (unique)

