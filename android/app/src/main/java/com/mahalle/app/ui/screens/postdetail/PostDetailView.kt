// ui/screens/postdetail/PostDetailView.kt
package com.mahalle.app.ui.screens.postdetail

import androidx.compose.foundation.layout.*
import androidx.compose.ui.Alignment
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import android.app.Application
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.platform.LocalContext
import com.mahalle.app.data.models.Post
import com.mahalle.app.utils.Distance
import com.mahalle.app.utils.TimeAgo
import com.mahalle.app.viewmodels.PostDetailViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PostDetailView(
    post: Post,
    onDismiss: () -> Unit = {}
) {
    val context = LocalContext.current
    val application = context.applicationContext as Application
    
    val viewModel: PostDetailViewModel = viewModel(
        factory = object : androidx.lifecycle.ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : androidx.lifecycle.ViewModel> create(modelClass: Class<T>): T {
                if (modelClass.isAssignableFrom(PostDetailViewModel::class.java)) {
                    return PostDetailViewModel(application, post) as T
                }
                throw IllegalArgumentException("Unknown ViewModel class")
            }
        }
    )
    
    val postState by viewModel.post.collectAsState()
    val comments by viewModel.comments.collectAsState()
    val newCommentText by viewModel.newCommentText.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val distance by viewModel.distance.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    
    var showReportAlert by rememberSaveable { mutableStateOf(false) }
    var selectedReportReason by rememberSaveable { mutableStateOf("Uygunsuz içerik") }
    var showBlockAlert by rememberSaveable { mutableStateOf(false) }
    var showMenu by rememberSaveable { mutableStateOf(false) }
    
    LaunchedEffect(Unit) {
        viewModel.loadComments()
    }
    
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Gönderi") },
                navigationIcon = {
                    IconButton(onClick = onDismiss) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Geri")
                    }
                },
                actions = {
                    IconButton(onClick = { showMenu = true }) {
                        Icon(Icons.Filled.MoreVert, contentDescription = "Daha fazla")
                    }
                    DropdownMenu(
                        expanded = showMenu,
                        onDismissRequest = { showMenu = false }
                    ) {
                        DropdownMenuItem(
                            text = { Text("Şikayet Et", color = MaterialTheme.colorScheme.error) },
                            onClick = {
                                showReportAlert = true
                                showMenu = false
                            }
                        )
                        DropdownMenuItem(
                            text = { Text("Kullanıcıyı Engelle", color = MaterialTheme.colorScheme.error) },
                            onClick = {
                                showBlockAlert = true
                                showMenu = false
                            }
                        )
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
        ) {
            // Category and location
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text(
                        text = postState.category.emoji,
                        style = MaterialTheme.typography.titleLarge
                    )
                    Text(
                        text = postState.category.displayName,
                        style = MaterialTheme.typography.titleMedium
                    )
                }
                
                Column(
                    horizontalAlignment = Alignment.End
                ) {
                    distance?.let {
                        Text(
                            text = Distance.formatDistance(it),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                        )
                    }
                    Text(
                        text = postState.locationDisplay,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                    )
                }
            }
            
            // Title
            Text(
                text = postState.title,
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
            
            Spacer(modifier = Modifier.height(8.dp))
            
            // Body
            Text(
                text = postState.body,
                style = MaterialTheme.typography.bodyLarge,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
            
            Spacer(modifier = Modifier.height(16.dp))
            
            // Actions
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
            ) {
                TextButton(
                    onClick = { viewModel.upvote() },
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = MaterialTheme.colorScheme.primary
                    )
                ) {
                    Row(
                        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Text("👍")
                        Text("${postState.upvotes}")
                    }
                }
                
                Text(
                    text = TimeAgo.format(postState.createdAt),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                )
            }

            errorMessage?.let { message ->
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = message,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.error,
                    modifier = Modifier.padding(horizontal = 16.dp)
                )
            }
            
            HorizontalDivider(modifier = Modifier.padding(vertical = 16.dp))
            
            // Comments section
            Text(
                text = "Yorumlar",
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
            
            Spacer(modifier = Modifier.height(8.dp))
            
            // Comment composer
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                OutlinedTextField(
                    value = newCommentText,
                    onValueChange = { viewModel.updateCommentText(it) },
                    modifier = Modifier.weight(1f),
                    placeholder = { Text("Yorum yaz...") },
                    maxLines = 3
                )
                
                IconButton(
                    onClick = { viewModel.addComment() },
                    enabled = newCommentText.trim().isNotEmpty() && !isLoading
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.Send,
                        contentDescription = "Gönder",
                        tint = if (newCommentText.trim().isNotEmpty() && !isLoading)
                            MaterialTheme.colorScheme.primary
                        else
                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.3f)
                    )
                }
            }
            
            // Comments list
            if (isLoading && comments.isEmpty()) {
                CircularProgressIndicator(
                    modifier = Modifier
                        .align(Alignment.CenterHorizontally)
                        .padding(16.dp)
                )
            } else if (comments.isEmpty()) {
                Text(
                    text = "Henüz yorum yok",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(16.dp)
                )
            } else {
                comments.forEach { comment ->
                    CommentRow(comment = comment)
                    Spacer(modifier = Modifier.height(8.dp))
                }
            }
        }
    }
    
    // Alerts
    if (showReportAlert) {
        val reportReasons = listOf(
            "Spam",
            "Uygunsuz içerik",
            "Nefret söylemi",
            "Yanlış bilgi",
            "Taciz"
        )
        AlertDialog(
            onDismissRequest = { showReportAlert = false },
            title = { Text("Gönderiyi Şikayet Et") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text("Şikayet nedenini seçin:", style = MaterialTheme.typography.bodyMedium)
                    Spacer(modifier = Modifier.height(8.dp))
                    reportReasons.forEach { reason ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 4.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            RadioButton(
                                selected = selectedReportReason == reason,
                                onClick = { selectedReportReason = reason }
                            )
                            Text(
                                text = reason,
                                modifier = Modifier.padding(start = 8.dp),
                                style = MaterialTheme.typography.bodyMedium
                            )
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        viewModel.report(selectedReportReason)
                        showReportAlert = false
                    },
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = MaterialTheme.colorScheme.error
                    )
                ) {
                    Text("Şikayet Et")
                }
            },
            dismissButton = {
                TextButton(onClick = { showReportAlert = false }) {
                    Text("İptal")
                }
            }
        )
    }
    
    if (showBlockAlert) {
        AlertDialog(
            onDismissRequest = { showBlockAlert = false },
            title = { Text("Kullanıcıyı Engelle") },
            text = { Text("Bu kullanıcının tüm paylaşımlarını gizlemek istediğinize emin misiniz?") },
            confirmButton = {
                TextButton(
                    onClick = {
                        viewModel.blockUser()
                        showBlockAlert = false
                        onDismiss()
                    },
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = MaterialTheme.colorScheme.error
                    )
                ) {
                    Text("Engelle")
                }
            },
            dismissButton = {
                TextButton(onClick = { showBlockAlert = false }) {
                    Text("İptal")
                }
            }
        )
    }
}

@Composable
fun CommentRow(comment: com.mahalle.app.data.models.Comment) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp),
        shape = RoundedCornerShape(8.dp),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f)
        )
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = comment.body,
                style = MaterialTheme.typography.bodyMedium
            )
            Text(
                text = TimeAgo.format(comment.createdAt),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
            )
        }
    }
}
