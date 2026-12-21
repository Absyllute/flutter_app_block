package com.absyllute.flutter_app_block

import android.content.pm.ApplicationInfo
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class AppClassifierTest {
    @Test
    fun `a normal installed app is not a system app`() {
        assertFalse(AppClassifier.isSystemApp(0))
    }

    @Test
    fun `a preinstalled app is a system app`() {
        assertTrue(AppClassifier.isSystemApp(ApplicationInfo.FLAG_SYSTEM))
    }

    @Test
    fun `a preinstalled app that was updated counts as a normal app`() {
        val flags = ApplicationInfo.FLAG_SYSTEM or ApplicationInfo.FLAG_UPDATED_SYSTEM_APP
        assertFalse(AppClassifier.isSystemApp(flags))
    }

    @Test
    fun `unrelated flags are ignored`() {
        assertFalse(AppClassifier.isSystemApp(ApplicationInfo.FLAG_DEBUGGABLE))
    }
}