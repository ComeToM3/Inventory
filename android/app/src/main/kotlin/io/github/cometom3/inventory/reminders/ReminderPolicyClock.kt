package io.github.cometom3.inventory.reminders

import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Kotlin mirror of Dart [ReminderPolicy] temporal rules (V4-RAP-04-C2).
 *
 * Calendar mornings for the recurrence grid; [snoozeUntil] is an absolute
 * same-day resume instant that does not skip grid slots.
 */
object ReminderPolicyClock {
    const val DEFAULT_MORNING_HOUR = 8
    const val DEFAULT_MORNING_MINUTE = 0

    fun nextMorningAfter(
        instant: LocalDateTime,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime {
        val sameDayMorning = instant.toLocalDate().atTime(hour, minute)
        if (instant.isBefore(sameDayMorning)) {
            return sameDayMorning
        }
        return instant.toLocalDate().plusDays(1).atTime(hour, minute)
    }

    fun firstDueAfterActivation(
        anchorAt: LocalDateTime,
        intervalDays: Int,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime {
        require(intervalDays >= 1) { "intervalDays must be >= 1" }
        val afterInterval = anchorAt.plusDays(intervalDays.toLong())
        return nextMorningAfter(afterInterval, hour, minute)
    }

    fun nextDueOnGrid(
        firstDue: LocalDateTime,
        intervalDays: Int,
        from: LocalDateTime,
        snoozeUntil: LocalDateTime? = null,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime {
        require(intervalDays >= 1) { "intervalDays must be >= 1" }
        var cursor = firstDue
        val threshold = from
        while (cursor.isBefore(threshold)) {
            cursor = addCalendarDays(cursor, intervalDays, hour, minute)
        }
        // [snoozeUntil] ignored for grid arithmetic (presentation deferral is
        // handled in [nextDue]).
        return cursor
    }

    fun nextDue(
        anchorAt: LocalDateTime,
        intervalDays: Int,
        enabled: Boolean,
        effectivelySchedulable: Boolean,
        snoozeUntil: LocalDateTime?,
        now: LocalDateTime,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime? {
        if (!effectivelySchedulable || !enabled) return null
        if (snoozeUntil != null && snoozeUntil.isAfter(now)) {
            return snoozeUntil
        }
        val first =
            firstDueAfterActivation(
                anchorAt = anchorAt,
                intervalDays = intervalDays,
                hour = hour,
                minute = minute,
            )
        return nextDueOnGrid(
            firstDue = first,
            intervalDays = intervalDays,
            from = now,
            hour = hour,
            minute = minute,
        )
    }

    /** Most recent grid due ≤ [now], or null if snoozed / not yet due / disabled. */
    fun latestDueOccurrenceAt(
        anchorAt: LocalDateTime,
        intervalDays: Int,
        enabled: Boolean,
        effectivelySchedulable: Boolean,
        snoozeUntil: LocalDateTime?,
        now: LocalDateTime,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime? {
        if (!enabled || !effectivelySchedulable) return null
        if (snoozeUntil != null && now.isBefore(snoozeUntil)) return null
        val first =
            firstDueAfterActivation(
                anchorAt = anchorAt,
                intervalDays = intervalDays,
                hour = hour,
                minute = minute,
            )
        if (first.isAfter(now)) return null
        var cursor = first
        while (true) {
            val next = addCalendarDays(cursor, intervalDays, hour, minute)
            if (next.isAfter(now)) return cursor
            cursor = next
        }
    }

    fun isSnoozeMinutesAllowed(
        now: LocalDateTime,
        snoozeMinutes: Int,
    ): Boolean {
        if (snoozeMinutes < 1) return false
        val until = now.plusMinutes(snoozeMinutes.toLong())
        return until.toLocalDate() == now.toLocalDate()
    }

    val snoozePresetMinutes: IntArray = intArrayOf(5, 10, 15, 30, 60)

    fun addCalendarDays(
        morning: LocalDateTime,
        days: Int,
        hour: Int = DEFAULT_MORNING_HOUR,
        minute: Int = DEFAULT_MORNING_MINUTE,
    ): LocalDateTime = morning.toLocalDate().plusDays(days.toLong()).atTime(hour, minute)

    fun toEpochMillis(local: LocalDateTime, zone: ZoneId = ZoneId.systemDefault()): Long =
        local.atZone(zone).toInstant().toEpochMilli()

    fun fromEpochMillis(epochMillis: Long, zone: ZoneId = ZoneId.systemDefault()): LocalDateTime =
        java.time.Instant.ofEpochMilli(epochMillis).atZone(zone).toLocalDateTime()

    fun notificationIdFor(reminderId: String): Int {
        // Match Dart ReminderPolicy.notificationIdFor (31-bit FNV-style).
        var hash = 0x811c9dc5L
        for (unit in reminderId) {
            hash = hash xor unit.code.toLong()
            hash = (hash * 0x01000193L) and 0x7fffffffL
        }
        val id = hash.toInt()
        return if (id == 0) 1 else id
    }
}
