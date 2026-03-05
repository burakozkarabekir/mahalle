// ui/screens/onboarding/ContentRulesView.kt
package com.mahalle.app.ui.screens.onboarding

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ContentRulesView(onAccepted: () -> Unit) {
    var hasScrolled by remember { mutableStateOf(false) }
    val scrollState = rememberScrollState()
    
    // iOS'taki gibi onAppear'da direkt aktif et
    LaunchedEffect(Unit) {
        hasScrolled = true
    }
    
    // Ayrıca scroll yapıldığında da aktif et
    LaunchedEffect(scrollState.value) {
        if (scrollState.canScrollForward || scrollState.value > 0) {
            hasScrolled = true
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        Spacer(modifier = Modifier.height(40.dp))
        
        Text(
            text = "📋",
            fontSize = 64.sp
        )
        
        Text(
            text = "Topluluk Kuralları",
            style = MaterialTheme.typography.headlineLarge.copy(
                fontWeight = FontWeight.Bold
            ),
            textAlign = TextAlign.Center
        )
        
        Column(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .verticalScroll(scrollState)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            RuleItem(icon = "✅", text = "Saygılı ve nazik olun")
            RuleItem(icon = "✅", text = "Gerçek bilgiler paylaşın")
            RuleItem(icon = "✅", text = "Kişisel bilgileri paylaşmayın")
            RuleItem(icon = "❌", text = "Uygunsuz içerik paylaşmayın")
            RuleItem(icon = "❌", text = "Spam veya reklam yapmayın")
            RuleItem(icon = "❌", text = "Başkalarını rahatsız etmeyin")
        }
        
        Button(
            onClick = onAccepted,
            enabled = hasScrolled,
            modifier = Modifier
                .fillMaxWidth()
                .height(50.dp),
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(
                containerColor = if (hasScrolled) Color(0xFF007AFF) else Color.Gray,
                disabledContainerColor = Color.Gray
            )
        ) {
            Text(
                text = "Kuralları Kabul Ediyorum",
                style = MaterialTheme.typography.titleMedium.copy(
                    fontWeight = FontWeight.SemiBold,
                    color = Color.White
                )
            )
        }
    }
}

@Composable
fun RuleItem(icon: String, text: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        verticalAlignment = Alignment.Top
    ) {
        Text(
            text = icon,
            style = MaterialTheme.typography.titleLarge
        )
        Text(
            text = text,
            style = MaterialTheme.typography.bodyLarge
        )
    }
}

