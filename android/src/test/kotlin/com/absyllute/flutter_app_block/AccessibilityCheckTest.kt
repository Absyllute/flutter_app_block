package com.absyllute.flutter_app_block

import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class AccessibilityCheckTest {
    private val app = "com.example.myapp"
    private val service = "com.absyllute.flutter_app_block.BlockerAccessibilityService"

    @Test
    fun `null or empty list means disabled`() {
        assertFalse(AccessibilityCheck.isServiceEnabled(null, app, service))
        assertFalse(AccessibilityCheck.isServiceEnabled("", app, service))
        assertFalse(AccessibilityCheck.isServiceEnabled("   ", app, service))
    }

    @Test
    fun `finds our service in a single entry`() {
        assertTrue(AccessibilityCheck.isServiceEnabled("$app/$service", app, service))
    }

    @Test
    fun `finds our service among several`() {
        val list = "com.other/com.other.Service:$app/$service:com.third/.Thing"
        assertTrue(AccessibilityCheck.isServiceEnabled(list, app, service))
    }

    @Test
    fun `ignores other apps services`() {
        val list = "com.other/com.other.Service:com.third/.Thing"
        assertFalse(AccessibilityCheck.isServiceEnabled(list, app, service))
    }

    @Test
    fun `same class name in a different app does not count`() {
        assertFalse(AccessibilityCheck.isServiceEnabled("com.other/$service", app, service))
    }

    @Test
    fun `handles the short form with a leading dot`() {
        assertTrue(
            AccessibilityCheck.isServiceEnabled(
                "com.absyllute.flutter_app_block/.BlockerAccessibilityService",
                "com.absyllute.flutter_app_block",
                "com.absyllute.flutter_app_block.BlockerAccessibilityService",
            ),
        )
    }

    @Test
    fun `ignores entries without a slash`() {
        assertFalse(AccessibilityCheck.isServiceEnabled("garbage:more-garbage", app, service))
    }
}