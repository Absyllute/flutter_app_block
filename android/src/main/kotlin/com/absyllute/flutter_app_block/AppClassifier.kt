package com.absyllute.flutter_app_block

import android.content.pm.ApplicationInfo

internal object AppClassifier {
    /**
     * A "system app" came with the phone and was never updated by the user.
     *
     * Preinstalled apps that got an update from the Play Store (YouTube, Chrome,
     * Gmail on most phones) count as normal apps, because those are the apps
     * people actually want to block.
     */
    fun isSystemApp(flags: Int): Boolean {
        val isSystem = (flags and ApplicationInfo.FLAG_SYSTEM) != 0
        val wasUpdated = (flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0
        return isSystem && !wasUpdated
    }
}