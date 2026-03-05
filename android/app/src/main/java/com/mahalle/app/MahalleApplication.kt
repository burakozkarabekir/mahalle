// MahalleApplication.kt
package com.mahalle.app

import android.app.Application
import com.mahalle.app.data.local.database.MahalleDatabase

class MahalleApplication : Application() {
    val database: MahalleDatabase by lazy {
        MahalleDatabase.getDatabase(this)
    }
}

