package com.mahalle.app;

@kotlin.Metadata(mv = {1, 9, 0}, k = 1, xi = 48, d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\f\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u00a2\u0006\u0002\u0010\u0004J\u0006\u0010\u0015\u001a\u00020\u0016J\u0006\u0010\u0017\u001a\u00020\u0016R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004\u00a2\u0006\u0002\n\u0000R+\u0010\u0007\u001a\u00020\u00062\u0006\u0010\u0005\u001a\u00020\u00068F@BX\u0086\u008e\u0002\u00a2\u0006\u0012\n\u0004\b\f\u0010\r\u001a\u0004\b\b\u0010\t\"\u0004\b\n\u0010\u000bR+\u0010\u000e\u001a\u00020\u00062\u0006\u0010\u0005\u001a\u00020\u00068F@BX\u0086\u008e\u0002\u00a2\u0006\u0012\n\u0004\b\u0011\u0010\r\u001a\u0004\b\u000f\u0010\t\"\u0004\b\u0010\u0010\u000bR\u0016\u0010\u0012\u001a\n \u0014*\u0004\u0018\u00010\u00130\u0013X\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006\u0018"}, d2 = {"Lcom/mahalle/app/AppState;", "", "context", "Landroid/content/Context;", "(Landroid/content/Context;)V", "<set-?>", "", "hasAcceptedContentRules", "getHasAcceptedContentRules", "()Z", "setHasAcceptedContentRules", "(Z)V", "hasAcceptedContentRules$delegate", "Landroidx/compose/runtime/MutableState;", "hasCompletedOnboarding", "getHasCompletedOnboarding", "setHasCompletedOnboarding", "hasCompletedOnboarding$delegate", "prefs", "Landroid/content/SharedPreferences;", "kotlin.jvm.PlatformType", "acceptContentRules", "", "completeOnboarding", "app_release"})
public final class AppState {
    @org.jetbrains.annotations.NotNull()
    private final android.content.Context context = null;
    private final android.content.SharedPreferences prefs = null;
    @org.jetbrains.annotations.NotNull()
    private final androidx.compose.runtime.MutableState hasCompletedOnboarding$delegate = null;
    @org.jetbrains.annotations.NotNull()
    private final androidx.compose.runtime.MutableState hasAcceptedContentRules$delegate = null;
    
    public AppState(@org.jetbrains.annotations.NotNull()
    android.content.Context context) {
        super();
    }
    
    public final boolean getHasCompletedOnboarding() {
        return false;
    }
    
    private final void setHasCompletedOnboarding(boolean p0) {
    }
    
    public final boolean getHasAcceptedContentRules() {
        return false;
    }
    
    private final void setHasAcceptedContentRules(boolean p0) {
    }
    
    public final void completeOnboarding() {
    }
    
    public final void acceptContentRules() {
    }
}