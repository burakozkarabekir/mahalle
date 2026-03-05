// data/models/Comment.kt
package com.mahalle.app.data.models

import java.util.Date

data class Comment(
    val id: String = "",
    val postId: String = "",
    val userId: String = "",
    val body: String = "",
    val createdAt: Date = Date()
)
