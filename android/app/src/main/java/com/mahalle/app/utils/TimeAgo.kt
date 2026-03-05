// utils/TimeAgo.kt
package com.mahalle.app.utils

import java.text.SimpleDateFormat
import java.util.*

object TimeAgo {
    fun format(date: Date): String {
        val now = Date()
        val timeInterval = (now.time - date.time) / 1000.0 // seconds
        
        return when {
            timeInterval < 60 -> "Az önce"
            timeInterval < 3600 -> {
                val minutes = (timeInterval / 60).toInt()
                "$minutes dakika önce"
            }
            timeInterval < 86400 -> {
                val hours = (timeInterval / 3600).toInt()
                "$hours saat önce"
            }
            timeInterval < 604800 -> {
                val days = (timeInterval / 86400).toInt()
                "$days gün önce"
            }
            else -> {
                val formatter = SimpleDateFormat("d MMM yyyy", Locale("tr", "TR"))
                formatter.format(date)
            }
        }
    }
}

