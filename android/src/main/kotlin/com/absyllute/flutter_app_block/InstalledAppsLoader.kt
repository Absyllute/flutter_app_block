package com.absyllute.flutter_app_block

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.os.Build
import java.io.ByteArrayOutputStream

/** Reads the list of apps from Android. This is slow, so call it off the main thread. */
internal class InstalledAppsLoader(private val context: Context) {
    fun load(
        includeSystemApps: Boolean,
        includeIcons: Boolean,
        iconSizePx: Int,
    ): List<InstalledAppDto> {
        val pm = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)

        val found =
            if (Build.VERSION.SDK_INT >= 33) {
                pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(0L))
            } else {
                @Suppress("DEPRECATION")
                pm.queryIntentActivities(launcherIntent, 0)
            }

        return found
            .filter { it.activityInfo.packageName != context.packageName } // never list ourselves
            .distinctBy { it.activityInfo.packageName } // an app can have several launcher entries
            .filter {
                includeSystemApps || !AppClassifier.isSystemApp(it.activityInfo.applicationInfo.flags)
            }
            .map { info ->
                InstalledAppDto(
                    name = info.loadLabel(pm).toString(),
                    packageName = info.activityInfo.packageName,
                    isSystemApp = AppClassifier.isSystemApp(info.activityInfo.applicationInfo.flags),
                    icon =
                        if (includeIcons) {
                            // One broken icon shouldn't break the whole list.
                            runCatching { drawableToPng(info.loadIcon(pm), iconSizePx) }.getOrNull()
                        } else {
                            null
                        },
                )
            }.sortedBy { it.name.lowercase() }
    }

    private fun drawableToPng(drawable: Drawable, sizePx: Int): ByteArray {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, sizePx, sizePx)
        drawable.draw(canvas)

        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        bitmap.recycle()
        return out.toByteArray()
    }
}