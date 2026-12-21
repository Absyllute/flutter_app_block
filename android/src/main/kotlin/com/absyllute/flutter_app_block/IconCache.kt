package com.absyllute.flutter_app_block

import java.util.concurrent.ConcurrentHashMap

/**
 * Remembers the app icons we already drew, so a new load only has to draw
 * the icons of apps that are new or were updated.
 *
 * The "stamp" says whether the app changed. We use the time its APK file was
 * last modified, which changes whenever the app is updated.
 */
internal object IconCache {
    private class Saved(
        val stamp: Long,
        val png: ByteArray,
    )

    private val icons = ConcurrentHashMap<String, Saved>()

    private fun key(
        packageName: String,
        sizePx: Int,
    ) = "$packageName|$sizePx"

    /** The saved icon, or null if there is none or the app changed since. */
    fun find(
        packageName: String,
        sizePx: Int,
        stamp: Long,
    ): ByteArray? {
        val saved = icons[key(packageName, sizePx)] ?: return null
        return if (saved.stamp == stamp) saved.png else null
    }

    fun save(
        packageName: String,
        sizePx: Int,
        stamp: Long,
        png: ByteArray,
    ) {
        icons[key(packageName, sizePx)] = Saved(stamp, png)
    }

    fun clear() = icons.clear()
}