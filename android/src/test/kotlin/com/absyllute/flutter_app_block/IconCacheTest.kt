package com.absyllute.flutter_app_block

import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertNull

class IconCacheTest {
    @BeforeTest
    fun start() {
        IconCache.clear()
    }

    @Test
    fun `nothing is saved at first`() {
        assertNull(IconCache.find("com.test.app", 96, 1L))
    }

    @Test
    fun `finds a saved icon`() {
        IconCache.save("com.test.app", 96, 1L, byteArrayOf(1, 2, 3))

        assertContentEquals(byteArrayOf(1, 2, 3), IconCache.find("com.test.app", 96, 1L))
    }

    @Test
    fun `an updated app gets a new icon`() {
        IconCache.save("com.test.app", 96, 1L, byteArrayOf(1))

        assertNull(IconCache.find("com.test.app", 96, 2L))
    }

    @Test
    fun `different sizes are saved separately`() {
        IconCache.save("com.test.app", 96, 1L, byteArrayOf(1))

        assertNull(IconCache.find("com.test.app", 64, 1L))
    }

    @Test
    fun `different apps do not mix`() {
        IconCache.save("com.test.one", 96, 1L, byteArrayOf(1))

        assertNull(IconCache.find("com.test.two", 96, 1L))
    }

    @Test
    fun `saving again replaces the old icon`() {
        IconCache.save("com.test.app", 96, 1L, byteArrayOf(1))
        IconCache.save("com.test.app", 96, 2L, byteArrayOf(2))

        assertNull(IconCache.find("com.test.app", 96, 1L))
        assertContentEquals(byteArrayOf(2), IconCache.find("com.test.app", 96, 2L))
    }

    @Test
    fun `clear forgets everything`() {
        IconCache.save("com.test.app", 96, 1L, byteArrayOf(1))

        IconCache.clear()

        assertNull(IconCache.find("com.test.app", 96, 1L))
    }
}