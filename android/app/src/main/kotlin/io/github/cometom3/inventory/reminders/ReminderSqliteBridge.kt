package io.github.cometom3.inventory.reminders

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.util.Log
import java.io.File
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter

/**
 * Minimal read/write bridge to Drift's `inventory.sqlite` for notification
 * interventions when Flutter may be dead (V4-RAP-04-C4).
 *
 * Not a second métier engine: short UPDATEs only; Flutter reconcile remains
 * authoritative for OS projection rebuild.
 */
object ReminderSqliteBridge {
    private const val TAG = "ReminderSqliteBridge"
    private val isoLocal: DateTimeFormatter = DateTimeFormatter.ISO_LOCAL_DATE_TIME

    data class ReminderRow(
        val id: String,
        val enabled: Boolean,
        val intervalDays: Int,
        val anchorAt: LocalDateTime,
        val snoozeUntil: LocalDateTime?,
        val acknowledgedOccurrenceAt: LocalDateTime?,
        val reminderHour: Int,
        val reminderMinute: Int,
    )

    fun databaseFile(context: Context): File = File(context.filesDir, "inventory.sqlite")

    fun readReminder(
        context: Context,
        reminderId: String,
    ): ReminderRow? {
        val file = databaseFile(context)
        if (!file.isFile) return null
        return try {
            SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READONLY).use { db ->
                db.rawQuery(
                    """
                    SELECT id, enabled, interval_days, anchor_at, snooze_until,
                           acknowledged_occurrence_at, reminder_hour, reminder_minute
                    FROM reminders WHERE id = ?
                    """.trimIndent(),
                    arrayOf(reminderId),
                ).use { c ->
                    if (!c.moveToFirst()) return null
                    ReminderRow(
                        id = c.getString(0),
                        enabled = c.getInt(1) != 0,
                        intervalDays = c.getInt(2),
                        anchorAt = parseLocal(c.getString(3)) ?: return null,
                        snoozeUntil = c.getString(4)?.let { parseLocal(it) },
                        acknowledgedOccurrenceAt = c.getString(5)?.let { parseLocal(it) },
                        reminderHour = c.getInt(6),
                        reminderMinute = c.getInt(7),
                    )
                }
            }
        } catch (error: Exception) {
            Log.w(TAG, "readReminder failed: ${error.message}")
            null
        }
    }

    fun acknowledgeOccurrence(
        context: Context,
        reminderId: String,
        occurrence: LocalDateTime,
    ): Boolean {
        val stamp = LocalDateTime.now().format(isoLocal)
        val occurrenceIso = occurrence.format(isoLocal)
        return update(
            context,
            """
            UPDATE reminders
            SET acknowledged_occurrence_at = ?, updated_at = ?
            WHERE id = ?
            """.trimIndent(),
            arrayOf(occurrenceIso, stamp, reminderId),
        )
    }

    fun applySnooze(
        context: Context,
        reminderId: String,
        snoozeUntil: LocalDateTime,
    ): Boolean {
        val stamp = LocalDateTime.now().format(isoLocal)
        val untilIso = snoozeUntil.format(isoLocal)
        return update(
            context,
            """
            UPDATE reminders
            SET snooze_until = ?, updated_at = ?
            WHERE id = ?
            """.trimIndent(),
            arrayOf(untilIso, stamp, reminderId),
        )
    }

    private fun update(
        context: Context,
        sql: String,
        args: Array<String>,
    ): Boolean {
        val file = databaseFile(context)
        if (!file.isFile) return false
        return try {
            SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READWRITE).use { db ->
                db.beginTransaction()
                try {
                    db.execSQL(sql, args)
                    db.setTransactionSuccessful()
                    true
                } finally {
                    db.endTransaction()
                }
            }
        } catch (error: Exception) {
            Log.w(TAG, "update failed: ${error.message}")
            false
        }
    }

    private fun parseLocal(raw: String): LocalDateTime? {
        val cleaned = raw.trim().removeSuffix("Z")
        return try {
            LocalDateTime.parse(cleaned, isoLocal)
        } catch (_: Exception) {
            try {
                val base = cleaned.substringBefore('.')
                val normalized =
                    when {
                        base.length == 16 -> "$base:00"
                        else -> base.take(19)
                    }
                LocalDateTime.parse(normalized)
            } catch (_: Exception) {
                null
            }
        }
    }
}
