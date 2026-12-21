package com.absyllute.flutter_app_block

internal object AccessibilityCheck {
    /**
     * Android keeps the enabled services as one string like
     * "com.app/com.app.ServiceA:com.other/.ServiceB".
     * This says whether our service is in that list.
     *
     * [packageName] is the package of the app using the plugin,
     * [serviceClassName] is the full class name of our service.
     */
    fun isServiceEnabled(
        enabledServices: String?,
        packageName: String,
        serviceClassName: String,
    ): Boolean {
        if (enabledServices.isNullOrBlank()) return false

        return enabledServices.split(':').any { entry ->
            val parts = entry.trim().split('/', limit = 2)
            if (parts.size != 2) {
                false
            } else {
                val entryPackage = parts[0]
                // A leading dot means "inside the entry's own package".
                val entryClass =
                    if (parts[1].startsWith(".")) entryPackage + parts[1] else parts[1]
                entryPackage == packageName && entryClass == serviceClassName
            }
        }
    }
}