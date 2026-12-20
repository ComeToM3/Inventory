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

    /** Profile whose base holds the legacy file and unscoped keys. */
    private const val DEFAULT_PROFILE = "domestic"
    private val profileToken = Regex("^[a-z]+$")

    /**
     * Native keys are `<profileId>:<reminderId>` (V4.1 profiles); a key
     * without prefix predates profiles and belongs to [DEFAULT_PROFILE].
     * Returns the profile base and the row id, or null for a malformed key.
     */
    fun resolve(
        context: Context,
        nativeKey: String,
    ): Pair<File, String>? = resolve(context.filesDir, nativeKey)

    internal fun resolve(
        filesDir: File,
        nativeKey: String,
    ): Pair<File, String>? {
        val separator = nativeKey.indexOf(':')
        val profile = if (separator < 0) DEFAULT_PROFILE else nativeKey.substring(0, separator)
        val rowId = if (separator < 0) nativeKey else nativeKey.substring(separator + 1)
        if (rowId.isEmpty() || !profileToken.matches(profile)) return null
        val directory =
            if (profile == DEFAULT_PROFILE) {
                filesDir
            } else {
                File(File(filesDir, "profiles"), profile)
            }
        return File(directory, "inventory.sqlite") to rowId
    }

    fun readReminder(
        context: Context,
        reminderId: String,
    ): ReminderRow? {
        val (file, rowId) = resolve(context, reminderId) ?: return null
        if (!file.isFile) return null
        return try {
            SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READONLY).use { db ->
                db.rawQuery(
                    """
                    SELECT id, enabled, interval_days, anchor_at, snooze_until,
                           acknowledged_occurrence_at, reminder_hour, reminder_minute
                    FROM reminders WHERE id = ?
                    """.trimIndent(),
                    arrayOf(rowId),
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
            reminderId,
            """
            UPDATE reminders
            SET acknowledged_occurrence_at = ?, updated_at = ?
            WHERE id = ?
            """.trimIndent(),
        ) { rowId -> arrayOf(occurrenceIso, stamp, rowId) }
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
            reminderId,
            """
            UPDATE reminders
            SET snooze_until = ?, updated_at = ?
            WHERE id = ?
            """.trimIndent(),
        ) { rowId -> arrayOf(untilIso, stamp, rowId) }
    }

    private fun update(
        context: Context,
        nativeKey: String,
        sql: String,
        argsFor: (String) -> Array<String>,
    ): Boolean {
        val (file, rowId) = resolve(context, nativeKey) ?: return false
        if (!file.isFile) return false
        val args = argsFor(rowId)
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
