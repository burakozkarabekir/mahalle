package com.mahalle.app.services;

@kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000`\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0012\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010 \n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u0006\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0002\b\u0006\u0018\u0000 (2\u00020\u0001:\u0001(B\u0005\u00a2\u0006\u0002\u0010\u0002J\u0016\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\tH\u0086@\u00a2\u0006\u0002\u0010\u000bJ \u0010\f\u001a\u00020\r2\u0006\u0010\u000e\u001a\u00020\r2\b\u0010\u000f\u001a\u0004\u0018\u00010\u0010H\u0086@\u00a2\u0006\u0002\u0010\u0011J\u0012\u0010\u0012\u001a\u0004\u0018\u00010\t2\u0006\u0010\u0013\u001a\u00020\u0014H\u0002J\u0012\u0010\u0015\u001a\u0004\u0018\u00010\r2\u0006\u0010\u0013\u001a\u00020\u0014H\u0002J\u001c\u0010\u0016\u001a\b\u0012\u0004\u0012\u00020\t0\u00172\u0006\u0010\u0018\u001a\u00020\u0019H\u0086@\u00a2\u0006\u0002\u0010\u001aJ,\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\r0\u00172\u0006\u0010\u001c\u001a\u00020\u001d2\u0006\u0010\u001e\u001a\u00020\u001d2\u0006\u0010\u001f\u001a\u00020 H\u0086@\u00a2\u0006\u0002\u0010!J\u001e\u0010\"\u001a\u00020#2\u0006\u0010\u0018\u001a\u00020\u00192\u0006\u0010$\u001a\u00020 H\u0086@\u00a2\u0006\u0002\u0010%J\u001e\u0010&\u001a\u00020\u00192\u0006\u0010\u0018\u001a\u00020\u00192\u0006\u0010\u000f\u001a\u00020\u0010H\u0082@\u00a2\u0006\u0002\u0010\'R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006)"}, d2 = {"Lcom/mahalle/app/services/CloudKitService;", "", "()V", "commentsCollection", "Lcom/google/firebase/firestore/CollectionReference;", "db", "Lcom/google/firebase/firestore/FirebaseFirestore;", "postsCollection", "createComment", "Lcom/mahalle/app/data/models/Comment;", "comment", "(Lcom/mahalle/app/data/models/Comment;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "createPost", "Lcom/mahalle/app/data/models/Post;", "post", "imageData", "", "(Lcom/mahalle/app/data/models/Post;[BLkotlin/coroutines/Continuation;)Ljava/lang/Object;", "documentToComment", "document", "Lcom/google/firebase/firestore/DocumentSnapshot;", "documentToPost", "fetchComments", "", "postId", "", "(Ljava/lang/String;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "fetchPosts", "latitude", "", "longitude", "radiusMeters", "", "(DDILkotlin/coroutines/Continuation;)Ljava/lang/Object;", "updatePostUpvotes", "", "upvotes", "(Ljava/lang/String;ILkotlin/coroutines/Continuation;)Ljava/lang/Object;", "uploadImage", "(Ljava/lang/String;[BLkotlin/coroutines/Continuation;)Ljava/lang/Object;", "Companion", "app_release"})
public final class CloudKitService {
    @org.jetbrains.annotations.NotNull()
    private final com.google.firebase.firestore.FirebaseFirestore db = null;
    @org.jetbrains.annotations.NotNull()
    private final com.google.firebase.firestore.CollectionReference postsCollection = null;
    @org.jetbrains.annotations.NotNull()
    private final com.google.firebase.firestore.CollectionReference commentsCollection = null;
    @kotlin.jvm.Volatile()
    @org.jetbrains.annotations.Nullable()
    private static volatile com.mahalle.app.services.CloudKitService INSTANCE;
    @org.jetbrains.annotations.NotNull()
    public static final com.mahalle.app.services.CloudKitService.Companion Companion = null;
    
    public CloudKitService() {
        super();
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object createPost(@org.jetbrains.annotations.NotNull()
    com.mahalle.app.data.models.Post post, @org.jetbrains.annotations.Nullable()
    byte[] imageData, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super com.mahalle.app.data.models.Post> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object fetchPosts(double latitude, double longitude, int radiusMeters, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Post>> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object createComment(@org.jetbrains.annotations.NotNull()
    com.mahalle.app.data.models.Comment comment, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super com.mahalle.app.data.models.Comment> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object fetchComments(@org.jetbrains.annotations.NotNull()
    java.lang.String postId, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Comment>> $completion) {
        return null;
    }
    
    private final java.lang.Object uploadImage(java.lang.String postId, byte[] imageData, kotlin.coroutines.Continuation<? super java.lang.String> $completion) {
        return null;
    }
    
    private final com.mahalle.app.data.models.Post documentToPost(com.google.firebase.firestore.DocumentSnapshot document) {
        return null;
    }
    
    private final com.mahalle.app.data.models.Comment documentToComment(com.google.firebase.firestore.DocumentSnapshot document) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object updatePostUpvotes(@org.jetbrains.annotations.NotNull()
    java.lang.String postId, int upvotes, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super kotlin.Unit> $completion) {
        return null;
    }
    
    @kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\b\u0086\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002\u00a2\u0006\u0002\u0010\u0002J\u0006\u0010\u0005\u001a\u00020\u0004R\u0010\u0010\u0003\u001a\u0004\u0018\u00010\u0004X\u0082\u000e\u00a2\u0006\u0002\n\u0000\u00a8\u0006\u0006"}, d2 = {"Lcom/mahalle/app/services/CloudKitService$Companion;", "", "()V", "INSTANCE", "Lcom/mahalle/app/services/CloudKitService;", "getInstance", "app_release"})
    public static final class Companion {
        
        private Companion() {
            super();
        }
        
        @org.jetbrains.annotations.NotNull()
        public final com.mahalle.app.services.CloudKitService getInstance() {
            return null;
        }
    }
}