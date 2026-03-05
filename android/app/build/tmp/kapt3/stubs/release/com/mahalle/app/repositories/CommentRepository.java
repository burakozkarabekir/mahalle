package com.mahalle.app.repositories;

@kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000:\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010 \n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\u0018\u0000 \u00142\u00020\u0001:\u0001\u0014B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u00a2\u0006\u0002\u0010\u0004J\u0016\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\fH\u0086@\u00a2\u0006\u0002\u0010\u000eJ\u001c\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\f0\u00102\u0006\u0010\u0011\u001a\u00020\u0012H\u0086@\u00a2\u0006\u0002\u0010\u0013R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\bX\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u000e\u0010\t\u001a\u00020\nX\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006\u0015"}, d2 = {"Lcom/mahalle/app/repositories/CommentRepository;", "", "context", "Landroid/content/Context;", "(Landroid/content/Context;)V", "cloudKitService", "Lcom/mahalle/app/services/CloudKitService;", "commentDao", "Lcom/mahalle/app/data/local/database/CommentDao;", "database", "Lcom/mahalle/app/data/local/database/MahalleDatabase;", "createComment", "Lcom/mahalle/app/data/models/Comment;", "comment", "(Lcom/mahalle/app/data/models/Comment;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "fetchComments", "", "postId", "", "(Ljava/lang/String;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;", "Companion", "app_release"})
public final class CommentRepository {
    @org.jetbrains.annotations.NotNull()
    private final com.mahalle.app.data.local.database.MahalleDatabase database = null;
    @org.jetbrains.annotations.NotNull()
    private final com.mahalle.app.data.local.database.CommentDao commentDao = null;
    @org.jetbrains.annotations.NotNull()
    private final com.mahalle.app.services.CloudKitService cloudKitService = null;
    @kotlin.jvm.Volatile()
    @org.jetbrains.annotations.Nullable()
    private static volatile com.mahalle.app.repositories.CommentRepository INSTANCE;
    @org.jetbrains.annotations.NotNull()
    public static final com.mahalle.app.repositories.CommentRepository.Companion Companion = null;
    
    public CommentRepository(@org.jetbrains.annotations.NotNull()
    android.content.Context context) {
        super();
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object fetchComments(@org.jetbrains.annotations.NotNull()
    java.lang.String postId, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super java.util.List<com.mahalle.app.data.models.Comment>> $completion) {
        return null;
    }
    
    @org.jetbrains.annotations.Nullable()
    public final java.lang.Object createComment(@org.jetbrains.annotations.NotNull()
    com.mahalle.app.data.models.Comment comment, @org.jetbrains.annotations.NotNull()
    kotlin.coroutines.Continuation<? super com.mahalle.app.data.models.Comment> $completion) {
        return null;
    }
    
    @kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000\u001a\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\b\u0086\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002\u00a2\u0006\u0002\u0010\u0002J\u000e\u0010\u0005\u001a\u00020\u00042\u0006\u0010\u0006\u001a\u00020\u0007R\u0010\u0010\u0003\u001a\u0004\u0018\u00010\u0004X\u0082\u000e\u00a2\u0006\u0002\n\u0000\u00a8\u0006\b"}, d2 = {"Lcom/mahalle/app/repositories/CommentRepository$Companion;", "", "()V", "INSTANCE", "Lcom/mahalle/app/repositories/CommentRepository;", "getInstance", "context", "Landroid/content/Context;", "app_release"})
    public static final class Companion {
        
        private Companion() {
            super();
        }
        
        @org.jetbrains.annotations.NotNull()
        public final com.mahalle.app.repositories.CommentRepository getInstance(@org.jetbrains.annotations.NotNull()
        android.content.Context context) {
            return null;
        }
    }
}