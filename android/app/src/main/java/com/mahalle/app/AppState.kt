// AppState.kt
package com.mahalle.app

import android.content.Context
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue

class AppState(private val context: Context) {
    private val prefs = context.getSharedPreferences("app_state", Context.MODE_PRIVATE)
    
    var hasCompletedOnboarding by mutableStateOf(
        prefs.getBoolean("hasCompletedOnboarding", false)
    )
        private set
    
    var hasAcceptedContentRules by mutableStateOf(
        prefs.getBoolean("hasAcceptedContentRules", false)
    )
        private set
    
    fun completeOnboarding() {
        hasCompletedOnboarding = true
        prefs.edit().putBoolean("hasCompletedOnboarding", true).apply()
    }
    
    fun acceptContentRules() {
        hasAcceptedContentRules = true
        prefs.edit().putBoolean("hasAcceptedContentRules", true).apply()
    }

    fun resetOnboarding() {
        hasCompletedOnboarding = false
        hasAcceptedContentRules = false
        prefs.edit()
            .putBoolean("hasCompletedOnboarding", false)
            .putBoolean("hasAcceptedContentRules", false)
            .apply()
    }
}

