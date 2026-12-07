package io.github.cometom3.inventory.reminders

import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Kotlin mirror of Dart [ReminderPolicy] temporal rules (V4-04-C2).
 *
 * Calendar mornings, not fixed 24h durations. Keep fixtures aligned with
 * `test/core/domain/reminder_policy_test.dart` / `reminder_policy_clock_test`.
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
        if (snoozeUntil != null && cursor.isBefore(snoozeUntil)) {
            while (cursor.isBefore(snoozeUntil)) {
                cursor = addCalendarDays(cursor, intervalDays, hour, minute)
            }
            if (!snoozeUntil.isBefore(threshold) && !snoozeUntil.isAfter(cursor)) {
                return snoozeUntil
            }
        }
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
            snoozeUntil = snoozeUntil,
            hour = hour,
            minute = minute,
        )
    }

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
