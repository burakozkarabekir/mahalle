// data/models/User.kt
package com.mahalle.app.data.models

import java.util.Date

data class User(
    val id: String = "",
    val nickname: String = "Komşu",
    val createdAt: Date = Date()
)
