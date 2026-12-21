package com.absyllute.flutter_app_block

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent

/**
 * The service the user switches on in Settings > Accessibility.
 * Later it will watch which app is open and show the block screen.
 * For now it does nothing, it only needs to exist.
 */
class BlockerAccessibilityService : AccessibilityService() {
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // TODO: blocking logic comes in a later commit.
    }

    override fun onInterrupt() {}
}