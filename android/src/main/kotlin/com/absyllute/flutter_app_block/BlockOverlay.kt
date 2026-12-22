package com.absyllute.flutter_app_block

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.PixelFormat
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import android.view.KeyEvent
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.FlutterCallbackInformation
import java.io.ByteArrayOutputStream

/** Draws the Flutter block screen on top of a blocked app. */
internal class BlockOverlay(private val service: AccessibilityService) {
    private val windows = service.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    // The engine and view are made once and reused, so later blocks are quick.
    private var engine: FlutterEngine? = null
    private var view: FlutterView? = null
    private var channel: MethodChannel? = null
    private var engineHandle = 0L

    private var showing = false

    // Backup for "Close app": Android doesn't always tell us that home opened.
    private val handler = Handler(Looper.getMainLooper())
    private val hideLater = Runnable { hide() }

    // Some apps only start playing a moment after opening, so we pause twice.
    private val pauseLater = Runnable { pauseMedia() }
    private var current: String? = null

    /** An app the user was let into, until they leave it. */
    var allowed: String? = null

    fun show(packageName: String) {
        handler.removeCallbacks(hideLater) // a new block cancels the timer
        if (showing && current == packageName) return
        current = packageName

        if (!prepareEngine()) {
            // No screen to show, so just send the user home.
            service.performGlobalAction(AccessibilityService.GLOBAL_ACTION_HOME)
            return
        }

        if (!showing) {
            val params =
                WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
                    PixelFormat.OPAQUE,
                )
            windows.addView(view, params)
            view?.attachToFlutterEngine(engine!!)
            engine?.lifecycleChannel?.appIsResumed() // start drawing
            showing = true
            pauseMedia()
            handler.postDelayed(pauseLater, 1000L)
        }
        channel?.invokeMethod("show", appInfo())
    }

    fun hide() {
        handler.removeCallbacks(hideLater)
        handler.removeCallbacks(pauseLater)
        if (!showing) return
        channel?.invokeMethod("show", null)
        engine?.lifecycleChannel?.appIsPaused()
        // Must happen before removing the view, or Flutter crashes the app.
        view?.detachFromFlutterEngine()
        windows.removeView(view)
        showing = false
    }

    fun destroy() {
        hide()
        engine?.destroy()
        view = null
        engine = null
        channel = null
    }

    /** Starts Flutter early, so the first block is quicker. */
    fun warmUp() {
        prepareEngine()
    }

    private fun prepareEngine(): Boolean {
        val handle =
            service
                .getSharedPreferences("flutter_app_block_screen", Context.MODE_PRIVATE)
                .getLong("handle", 0L)
        if (engine != null && handle == engineHandle) return true
        destroy() // the developer changed the screen

        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(service.applicationContext)
        loader.ensureInitializationComplete(service.applicationContext, null)
        val callback = FlutterCallbackInformation.lookupCallbackInformation(handle) ?: return false

        val newEngine = FlutterEngine(service.applicationContext)
        channel =
            MethodChannel(newEngine.dartExecutor.binaryMessenger, "flutter_app_block/blocker")
                .apply {
                    setMethodCallHandler { call, result ->
                        when (call.method) {
                            "ready" -> result.success(if (showing) appInfo() else null)
                            "closeBlockedApp" -> {
                                service.performGlobalAction(AccessibilityService.GLOBAL_ACTION_HOME)
                                // Give home a moment to appear, then uncover.
                                handler.postDelayed(hideLater, 800L)
                                result.success(null)
                            }
                            "openBlocker" -> {
                                openBlocker()
                                result.success(null)
                            }
                            "removeOverlay" -> {
                                allowed = current
                                hide()
                                result.success(null)
                            }
                            "stopBlocking" -> {
                                val store = BlockedStore(service)
                                store.save(store.load() - setOfNotNull(current))
                                hide()
                                result.success(null)
                            }
                            else -> result.notImplemented()
                        }
                    }
                }
        newEngine.dartExecutor.executeDartCallback(
            DartExecutor.DartCallback(service.assets, loader.findAppBundlePath(), callback),
        )
        view = FlutterView(service, FlutterTextureView(service))
        engine = newEngine
        engineHandle = handle
        return true
    }

    /** Like pressing "pause" on a headset. It never starts anything playing. */
    private fun pauseMedia() {
        val audio = service.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        for (action in listOf(KeyEvent.ACTION_DOWN, KeyEvent.ACTION_UP)) {
            audio.dispatchMediaKeyEvent(KeyEvent(action, KeyEvent.KEYCODE_MEDIA_PAUSE))
        }
    }

    private fun openBlocker() {
        val intent = service.packageManager.getLaunchIntentForPackage(service.packageName) ?: return
        // TASK_ON_HOME: "back" from our app goes home, not to the blocked app.
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_TASK_ON_HOME)

        // Leave the blocked app first, so backing out early can't get back into it.
        service.performGlobalAction(AccessibilityService.GLOBAL_ACTION_HOME)
        handler.postDelayed(
            {
                hide()
                service.startActivity(intent)
            },
            300L,
        )
    }

    /** The name and icon of the blocked app, for the Flutter screen. */
    private fun appInfo(): Map<String, Any?>? {
        val packageName = current ?: return null
        val manager = service.packageManager
        val name =
            runCatching {
                manager.getApplicationLabel(manager.getApplicationInfo(packageName, 0)).toString()
            }.getOrDefault(packageName)
        val icon =
            runCatching {
                val drawable = manager.getApplicationIcon(packageName)
                val bitmap = Bitmap.createBitmap(192, 192, Bitmap.Config.ARGB_8888)
                drawable.setBounds(0, 0, 192, 192)
                drawable.draw(Canvas(bitmap))
                val bytes = ByteArrayOutputStream()
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, bytes)
                bitmap.recycle()
                bytes.toByteArray()
            }.getOrNull()
        return mapOf("name" to name, "packageName" to packageName, "icon" to icon)
    }
}