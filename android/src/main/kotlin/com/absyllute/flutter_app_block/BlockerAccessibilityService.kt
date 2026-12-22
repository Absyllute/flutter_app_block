package com.absyllute.flutter_app_block

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.util.Log
import android.view.accessibility.AccessibilityEvent

/** Watches which app opens and covers it if it's blocked. */
class BlockerAccessibilityService : AccessibilityService() {
    private var overlay: BlockOverlay? = null

    override fun onServiceConnected() {
        overlay = BlockOverlay(this).also { it.warmUp() }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val packageName = event.packageName?.toString() ?: return
        val className = event.className?.toString() ?: return
        val screen = overlay ?: return

        // Only react to real app screens, not keyboards or our own cover.
        val isActivity =
            runCatching {
                packageManager.getActivityInfo(ComponentName(packageName, className), 0)
            }.isSuccess
        if (!isActivity) return

        if (packageName != screen.allowed) screen.allowed = null
        val blocked = packageName in BlockedStore(this).load() && packageName != screen.allowed
        Log.d("flutter_app_block", "Opened $packageName (blocked: $blocked)")
        if (blocked) screen.show(packageName) else screen.hide()
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        overlay?.destroy()
        overlay = null
        super.onDestroy()
    }
}