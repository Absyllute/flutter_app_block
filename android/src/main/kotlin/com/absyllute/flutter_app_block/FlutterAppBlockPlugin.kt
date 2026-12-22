package com.absyllute.flutter_app_block

import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlin.coroutines.Continuation
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine
import android.os.Handler
import android.os.Looper

/** FlutterAppBlockPlugin */
class FlutterAppBlockPlugin :
    FlutterPlugin,
    ActivityAware,
    FlutterAppBlockPluginApi {
    private var context: Context? = null
    private var activity: Activity? = null

    // Set while we wait for the user to come back from the Settings screen.
    private var waiting: Continuation<Unit>? = null

    // "by lazy" means it's only created the first time it's used, so
    // creating the plugin in a unit test doesn't need a real Android looper.
    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }

    // Tells us when the user returns to the app.
    private val lifecycleCallbacks =
        object : Application.ActivityLifecycleCallbacks {
            override fun onActivityResumed(activity: Activity) {
                if (activity === this@FlutterAppBlockPlugin.activity) resumeWaiting()
            }

            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        }

    // ---- plugin attach / detach ----

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        (context as? Application)?.registerActivityLifecycleCallbacks(lifecycleCallbacks)
        FlutterAppBlockPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FlutterAppBlockPluginApi.setUp(binding.binaryMessenger, null)
        (context as? Application)?.unregisterActivityLifecycleCallbacks(lifecycleCallbacks)
        resumeWaiting()
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
        resumeWaiting() // don't leave the caller hanging
    }

    // ---- API ----

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    override fun checkPermission(): PermissionStateDto {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)

        val enabledServices =
            Settings.Secure.getString(ctx.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)

        val accessibilityOn =
            AccessibilityCheck.isServiceEnabled(
                enabledServices = enabledServices,
                packageName = ctx.packageName,
                serviceClassName = BlockerAccessibilityService::class.java.name,
            )

        return if (accessibilityOn) {
            PermissionStateDto(status = PermissionStatusDto.GRANTED, missing = emptyList())
        } else {
            PermissionStateDto(
                status = PermissionStatusDto.DENIED,
                missing = listOf(PermissionRequirementDto.ACCESSIBILITY),
            )
        }
    }

    // "suspend" is how Kotlin writes a function that can wait. Here it waits
    // while the user flips the switch in Settings and comes back.
    override suspend fun requestPermission(): PermissionStateDto {
        val current = checkPermission()
        if (current.status == PermissionStatusDto.GRANTED) return current

        val currentActivity =
            activity
                ?: throw FlutterError("no-activity", "No visible screen to open Settings from.", null)

        resumeWaiting() // if an older request is still waiting, let it finish
        suspendCoroutine { continuation ->
            waiting = continuation
            currentActivity.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }

        return checkPermission()
    }

    // Reading the app list and drawing icons is slow, so it runs on its own
    // thread. The answer is sent back on the main thread, which is where
    // Flutter expects replies.
    override suspend fun getInstalledApps(
        includeSystemApps: Boolean,
        includeIcons: Boolean,
        iconSizePx: Long,
    ): List<InstalledAppDto?> {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)

        return suspendCoroutine { continuation ->
            Thread {
                val result =
                    runCatching {
                        InstalledAppsLoader(ctx).load(includeSystemApps, includeIcons, iconSizePx.toInt())
                    }
                mainHandler.post { continuation.resumeWith(result) }
            }.start()
        }
    }

    // Android uses the Flutter picker, so this is never called here.
    override suspend fun pickAppsNative(initial: AppSelectionDto?): AppSelectionDto? =
        throw FlutterError("unsupported", "Android uses the Flutter app picker.", null)

    override fun block(selection: AppSelectionDto, durationMillis: Long?) {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)
        val store = BlockedStore(ctx)
        // Never block the app that's doing the blocking, or you can't unblock.
        val packages = BlockedStore.packagesIn(selection.encoded).filter { it != ctx.packageName }
        val until =
            if (durationMillis == null) BlockList.FOREVER
            else System.currentTimeMillis() + durationMillis
        store.save(BlockList.add(store.load(), packages, until))
    }

    override fun unblock(selection: AppSelectionDto?) {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)
        val store = BlockedStore(ctx)
        if (selection == null) {
            store.save(emptyMap())
        } else {
            store.save(BlockList.remove(store.load(), BlockedStore.packagesIn(selection.encoded)))
        }
    }

    override fun isBlocking(): Boolean {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)
        return BlockedStore(ctx).load().isNotEmpty()
    }

    override fun setBlockerScreen(callbackHandle: Long) {
        val ctx = context ?: throw FlutterError("no-context", "Plugin is not attached.", null)
        ctx.getSharedPreferences("flutter_app_block_screen", Context.MODE_PRIVATE)
            .edit()
            .putLong("handle", callbackHandle)
            .apply()
    }

    private fun resumeWaiting() {
        val continuation = waiting
        waiting = null
        continuation?.resume(Unit)
    }
}