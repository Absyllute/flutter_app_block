package com.absyllute.flutter_app_block

import android.content.Context
import org.json.JSONArray

/** Saves the blocked list on the phone, so it survives the app being closed. */
internal class BlockedStore(context: Context) {
    private val prefs =
        context.getSharedPreferences("flutter_app_block_blocked", Context.MODE_PRIVATE)

    /** The blocks that are still running. */
    fun load(): Map<String, Long> {
        val saved = prefs.all.mapNotNull { (name, until) ->
            if (until is Long) name to until else null
        }.toMap()
        return BlockList.active(saved, System.currentTimeMillis())
    }

    fun save(blocked: Map<String, Long>) {
        val editor = prefs.edit().clear()
        blocked.forEach { (name, until) -> editor.putLong(name, until) }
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