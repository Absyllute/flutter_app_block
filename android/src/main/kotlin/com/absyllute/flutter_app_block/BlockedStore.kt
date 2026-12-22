package com.absyllute.flutter_app_block

import android.content.Context
import org.json.JSONArray

/** Saves the blocked list on the phone, so it survives the app being closed. */
internal class BlockedStore(context: Context) {
    private val prefs =
        context.getSharedPreferences("flutter_app_block_blocked", Context.MODE_PRIVATE)

    /** The package names of the blocked apps. */
    // Each name is a key. The value doesn't matter, so older saves still load.
    fun load(): Set<String> = prefs.all.keys.toSet()

    fun save(blocked: Set<String>) {
        val editor = prefs.edit().clear()
        blocked.forEach { name -> editor.putBoolean(name, true) }
        editor.apply()
    }

    companion object {
        /** Reads the names out of an Android selection: android:["a","b"] */
        fun packagesIn(encoded: String): List<String> {
            val json = JSONArray(encoded.removePrefix("android:"))
            return List(json.length()) { json.getString(it) }
        }
    }
}