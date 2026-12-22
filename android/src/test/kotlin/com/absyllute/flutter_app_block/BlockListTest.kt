package com.absyllute.flutter_app_block

import kotlin.test.Test
import kotlin.test.assertEquals

internal class BlockListTest {
    @Test
    fun addKeepsEarlierBlocks() {
        val result = BlockList.add(mapOf("a" to 0L), listOf("b"), 50L)
        assertEquals(mapOf("a" to 0L, "b" to 50L), result)
    }

    @Test
    fun addingAgainReplacesTheEndTime() {
        assertEquals(mapOf("a" to 90L), BlockList.add(mapOf("a" to 50L), listOf("a"), 90L))
    }

    @Test
    fun removeOnlyRemovesThoseApps() {
        val result = BlockList.remove(mapOf("a" to 0L, "b" to 0L), listOf("a"))
        assertEquals(mapOf("b" to 0L), result)
    }

    @Test
    fun expiredBlocksAreDropped() {
        val current = mapOf("forever" to BlockList.FOREVER, "old" to 10L, "new" to 30L)
        assertEquals(setOf("forever", "new"), BlockList.active(current, 20L).keys)
    }
}