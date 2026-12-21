package com.absyllute.flutter_app_block

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.os.Build
import android.util.Log
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger

/** Reads the list of apps from Android. This is slow, so call it off the main thread. */
internal class InstalledAppsLoader(private val context: Context) {
    // How many icons we really had to draw in this load (the rest came from the cache).
    private val drawnIcons = AtomicInteger(0)

    // One load at a time. A second call waits here, and then finds the icons
    // the first one already drew.
    fun load(
        includeSystemApps: Boolean,
        includeIcons: Boolean,
        iconSizePx: Int,
    ): List<InstalledAppDto> =
        synchronized(lock) { loadNow(includeSystemApps, includeIcons, iconSizePx) }

    private fun loadNow(
        includeSystemApps: Boolean,
        includeIcons: Boolean,
        iconSizePx: Int,
    ): List<InstalledAppDto> {
        val startedAt = System.nanoTime()
        val pm = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)

        val found =
            if (Build.VERSION.SDK_INT >= 33) {
                pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(0L))
            } else {
                @Suppress("DEPRECATION")
                pm.queryIntentActivities(launcherIntent, 0)
            }

        val wanted =
            found
                .filter { it.activityInfo.packageName != context.packageName } // never list ourselves
                .distinctBy { it.activityInfo.packageName } // an app can have several launcher entries
                .filter {
                    includeSystemApps || !AppClassifier.isSystemApp(it.activityInfo.applicationInfo.flags)
                }

        val apps =
            buildAll(wanted, pm, if (includeIcons) iconSizePx else null)
                .sortedBy { it.name.lowercase() }

        val millis = (System.nanoTime() - startedAt) / 1_000_000
        Log.d(TAG, "Loaded ${apps.size} apps (icons: $includeIcons, drawn: ${drawnIcons.get()}) in $millis ms")
        return apps
    }

    /** Builds every app entry. With icons it uses a few threads, because drawing them is the slow part. */
    private fun buildAll(
        wanted: List<ResolveInfo>,
        pm: PackageManager,
        iconSizePx: Int?,
    ): List<InstalledAppDto> {
        if (iconSizePx == null || wanted.size < MIN_APPS_FOR_THREADS) {
            return wanted.map { toDto(it, pm, iconSizePx) }
        }

        val workers = Runtime.getRuntime().availableProcessors().coerceIn(2, 4)
        val pool = Executors.newFixedThreadPool(workers)
        try {
            // Start all the jobs first, then collect the answers in the original order.
            val jobs = wanted.map { info -> pool.submit(Callable { toDto(info, pm, iconSizePx) }) }
            return jobs.map { it.get() }
        } finally {
            pool.shutdown()
        }
    }

    private fun toDto(
        info: ResolveInfo,
        pm: PackageManager,
        iconSizePx: Int?,
    ): InstalledAppDto {
        val flags = info.activityInfo.applicationInfo.flags
        return InstalledAppDto(
            name = info.loadLabel(pm).toString(),
            packageName = info.activityInfo.packageName,
            isSystemApp = AppClassifier.isSystemApp(flags),
            icon = iconSizePx?.let { size -> iconFor(info, pm, size) },
        )
    }

    /** The icon from the cache if the app hasn't changed, otherwise a freshly drawn one. */
    private fun iconFor(
        info: ResolveInfo,
        pm: PackageManager,
        sizePx: Int,
    ): ByteArray? {
        val packageName = info.activityInfo.packageName
        val stamp = File(info.activityInfo.applicationInfo.sourceDir ?: "").lastModified()

        IconCache.find(packageName, sizePx, stamp)?.let { return it }

        // One broken icon shouldn't break the whole list.
        val png = runCatching { drawableToPng(info.loadIcon(pm), sizePx) }.getOrNull() ?: return null
        drawnIcons.incrementAndGet()
        IconCache.save(packageName, sizePx, stamp, png)
        return png
    }

    private fun drawableToPng(
        drawable: Drawable,
        sizePx: Int,
    ): ByteArray {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, sizePx, sizePx)
        drawable.draw(canvas)

        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        bitmap.recycle()
        return out.toByteArray()
    }

    private companion object {
        const val TAG = "flutter_app_block"
        const val MIN_APPS_FOR_THREADS = 8
        val lock = Any()
    }
}