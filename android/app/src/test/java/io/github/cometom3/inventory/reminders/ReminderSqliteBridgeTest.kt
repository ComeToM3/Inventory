package io.github.cometom3.inventory.reminders

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.io.File

/** ENV-01 / RAP-05 — a native key designates exactly one profile base. */
class ReminderSqliteBridgeTest {
    private val filesDir = File("files")

    @Test
    fun unscopedKeyBelongsToDomesticBase() {
        val (file, rowId) = ReminderSqliteBridge.resolve(filesDir, "abc")!!
        assertEquals(File(filesDir, "inventory.sqlite"), file)
        assertEquals("abc", rowId)
    }

    @Test
    fun scopedKeysWithSameIdResolveToDistinctBases() {
        val domestic = ReminderSqliteBridge.resolve(filesDir, "domestic:r1")!!
        val business = ReminderSqliteBridge.resolve(filesDir, "business:r1")!!
        assertEquals(File(filesDir, "inventory.sqlite"), domestic.first)
        assertEquals(
            File(File(File(filesDir, "profiles"), "business"), "inventory.sqlite"),
            business.first,
        )
        assertEquals("r1", domestic.second)
        assertEquals("r1", business.second)
    }

    @Test
    fun malformedKeysAreRejected() {
        assertNull(ReminderSqliteBridge.resolve(filesDir, "business:"))
        assertNull(ReminderSqliteBridge.resolve(filesDir, "../x:r1"))
        assertNull(ReminderSqliteBridge.resolve(filesDir, ":r1"))
    }
}
