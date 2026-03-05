package com.mahalle.app.data.remote;

@kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000X\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010\u0006\n\u0002\b\u0005\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u0012\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\u0002\b\u00c6\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002\u00a2\u0006\u0002\u0010\u0002J(\u0010\u0011\u001a\u00020\u00122\u0006\u0010\u0013\u001a\u00020\u00122\u0006\u0010\u0014\u001a\u00020\u00122\u0006\u0010\u0015\u001a\u00020\u00122\u0006\u0010\u0016\u001a\u00020\u0012H\u0002J$\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00190\u00182\u0006\u0010\u001a\u001a\u00020\u00042\u0006\u0010\u001b\u001a\u00020\u0004H\u0086@\u00a2\u0006\u0002\u0010\u001cJ\u001c\u0010\u001d\u001a\b\u0012\u0004\u0012\u00020\u00190\u00182\u0006\u0010\u001a\u001a\u00020\u0004H\u0086@\u00a2\u0006\u0002\u0010\u001eJ\u001c\u0010\u001f\u001a\b\u0012\u0004\u0012\u00020\u00190\u00182\u0006\u0010 \u001a\u00020\u0004H\u0086@\u00a2\u0006\u0002\u0010\u001eJ,\u0010!\u001a\b\u0012\u0004\u0012\u00020\u00190\u00182\u0006\u0010\"\u001a\u00020\u00122\u0006\u0010#\u001a\u00020\u00122\u0006\u0010$\u001a\u00020%H\u0086@\u00a2\u0006\u0002\u0010&J\u0018\u0010\'\u001a\u0004\u0018\u00010(2\u0006\u0010 \u001a\u00020\u0004H\u0086@\u00a2\u0006\u0002\u0010\u001eJ\"\u0010)\u001a\u00020\u00192\u0006\u0010*\u001a\u00020\u00192\n\b\u0002\u0010+\u001a\u0004\u0018\u00010,H\u0086@\u00a2\u0006\u0002\u0010-J\u001e\u0010.\u001a\u00020/2\u0006\u00100\u001a\u00020\u00042\u0006\u0010 \u001a\u00020\u0004H\u0086@\u00a2\u0006\u0002\u0010\u001cR\u000e\u0010\u0003\u001a\u00020\u0004X\u0082T\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0082T\u00a2\u0006\u0002\n\u0000R\u001b\u0010\u0006\u001a\u00020\u00078BX\u0082\u0084\u0002\u00a2\u0006\f\n\u0004\b\n\u0010\u000b\u001a\u0004\b\b\u0010\tR\u001b\u0010\f\u001a\u00020\r8BX\u0082\u0084\u0002\u00a2\u0006\f\n\u0004\b\u0010\u0010\u000b\u001a\u0004\b\u000e\u0010\u000f\u00a8\u00061"}, d2 = {"Lcom/mahalle/app/data/remote/FirebaseManager;", "", "()V", "POSTS_COLLECTION", "", "USERS_COLLECTION", "db", "Lcom/google/firebase/firestore/FirebaseFirestore;", "getDb", "()Lcom/google/firebase/firestore/FirebaseFirestore;", "db$delegate", "Lkotlin/Lazy;", "storage", "Lcom/google/firebase/storage/FirebaseStorage;", "getStorage", "()Lcom/google/firebase/storage/FirebaseStorage;", "storage$delegate", "distanceBetween", "", "lat1", "lng1", "lat2", "lng2", "getPostsByChannel", "", "Lcom/mahalle/app/data/models/Post;", "city", "neighborhood", "(Ljava/lang/String;Ljava/lang/String;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "getPostsByCity", "(Ljava/lang/String;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "getPostsByUser", "userId", "getPostsNearby", "centerLat", "centerLng", "radiusMeters", "", "(DDILkotlin/coroutines/Continuation;)Ljava/lang/Object;", "getUser", "Lcom/mahalle/app/data/models/User;", "savePost", "post", "imageData", "", "(Lcom/mahalle/app/data/models/Post;[BLkotlin/coroutines/Continuation;)Ljava/lang/Object;", "upvotePost", "", "postId", "app_debug"})
public final class FirebaseManager {
    @org.jetbrains.annotations.NotNull()
    private static final kotlin.Lazy db$delegate = null;
    @org.jetbrains.annotations.NotNull()
    private static final kotlin.Lazy storage$delegate = null;
    @org.jetbrains.annotations.NotNull()
    private static final java.lang.String POSTS_COLLECTION = "posts";
    @org.jetbrains.annotations.NotNull()
    private static final java.lang.String USERS_COLLECTION = "users";
    @org.jetbrains.annotations.NotNull()
    public static final com.mahalle.app.data.remote.FirebaseManager INSTANCE = null;
    
    private FirebaseManager() {
        super();
    }
    
    private final com.google.firebase.firestore.FirebaseFirestore getDb() {
        return null;
    }
    
    private final com.google.firebase.storage.FirebaseStorage getStorage() {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object savePost(@org.jetbrains.annotations.NotNull()
    com.mahalle.app.data.models.Post post, @org.jetbrains.annotations.Nullable()
    byte[] imageData, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super com.mahalle.app.data.models.Post> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object getPostsByChannel(@org.jetbrains.annotations.NotNull()
    java.lang.String city, @org.jetbrains.annotations.NotNull()
    java.lang.String neighborhood, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Post>> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object getPostsByCity(@org.jetbrains.annotations.NotNull()
    java.lang.String city, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Post>> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object getPostsByUser(@org.jetbrains.annotations.NotNull()
    java.lang.String userId, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Post>> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object getPostsNearby(double centerLat, double centerLng, int radiusMeters, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Post>> $completion) {
        return null;
    }
    
    private final double distanceBetween(double lat1, double lng1, double lat2, double lng2) {
        return 0.0;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object upvotePost(@org.jetbrains.annotations.NotNull()
    java.lang.String postId, @org.jetbrains.annotations.NotNull()
    java.lang.String userId, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.lang.Boolean> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object getUser(@org.jetbrains.annotations.NotNull()
    java.lang.String userId, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super com.mahalle.app.data.models.User> $completion) {
        return null;
    }
}