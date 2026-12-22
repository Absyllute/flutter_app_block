package com.absyllute.flutter_app_block

/**
 * The rules for the blocked list. It maps a package name to the time its block
 * ends (milliseconds since 1970). FOREVER means "until unblocked".
 * No Android code here, so it's easy to test.
 */
internal object BlockList {
    const val FOREVER = 0L

    fun add(current: Map<String, Long>, packages: List<String>, until: Long): Map<String, Long> =
        current + packages.associateWith { until }

    fun remove(current: Map<String, Long>, packages: List<String>): Map<String, Long> =
        current - packages.toSet()

    /** Only the blocks that haven't run out yet. */
    fun active(current: Map<String, Long>, now: Long): Map<String, Long> =
        current.filterValues { it == FOREVER || it > now }
}