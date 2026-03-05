package com.mahalle.app.services

import android.annotation.SuppressLint
import android.content.Context
import android.content.SharedPreferences
import java.util.UUID

class UserIdentityService private constructor(
    private val prefs: SharedPreferences
) {
    fun getOrCreateUserId(): String {
        val cached = prefs.getString(KEY_USER_ID, null)
        if (!cached.isNullOrBlank()) {
            return cached
        }

        val generated = "user_${UUID.randomUUID()}"
        prefs.edit().putString(KEY_USER_ID, generated).apply()
        return generated
    }

    companion object {
        private const val PREFS_NAME = "user_identity"
        private const val KEY_USER_ID = "anonymous_user_id"

        @SuppressLint("StaticFieldLeak")
        @Volatile
        private var INSTANCE: UserIdentityService? = null

        fun getInstance(context: Context): UserIdentityService {
            return INSTANCE ?: synchronized(this) {
                val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val instance = UserIdentityService(prefs)
                INSTANCE = instance
                instance
            }
        }
    }
}
