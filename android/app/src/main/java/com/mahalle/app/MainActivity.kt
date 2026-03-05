// MainActivity.kt
package com.mahalle.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import com.mahalle.app.ui.screens.ContentView
import com.mahalle.app.ui.screens.onboarding.ContentRulesView
import com.mahalle.app.ui.screens.onboarding.OnboardingView
import com.mahalle.app.ui.theme.MahalleTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            val appState = remember { AppState(applicationContext) }
            var hasCompletedOnboarding by remember { mutableStateOf(appState.hasCompletedOnboarding) }
            var hasAcceptedRules by remember { mutableStateOf(appState.hasAcceptedContentRules) }
            
            MahalleTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = MaterialTheme.colorScheme.background
                ) {
                    when {
                        !hasCompletedOnboarding -> {
                            OnboardingView {
                                appState.completeOnboarding()
                                hasCompletedOnboarding = true
                            }
                        }
                        !hasAcceptedRules -> {
                            ContentRulesView {
                                appState.acceptContentRules()
                                hasAcceptedRules = true
                            }
                        }
                        else -> {
                            ContentView()
                        }
                    }
                }
            }
        }
    }
}
