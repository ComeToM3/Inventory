package io.github.cometom3.inventory.reminders

import org.json.JSONObject

/**
 * Technical OS projection of one schedulable reminder.
 *
 * Not a second business source of truth: rebuilt from SQLite via Dart reconcile.
 * Native only advances [nextFireEpochMillis] along the same temporal contract.
 */
data class ReminderScheduleEntry(
    val reminderId: String,
    val notificationId: Int,
    val title: String,
    val body: String,
    val payload: String,
    val channelId: String,
    /** Grid anchor morning (calendar mode). Ignored when [periodMillis] is set. */
    val firstDueEpochMillis: Long,
    val intervalDays: Int,
    val morningHour: Int,
    val morningMinute: Int,
    val snoozeUntilEpochMillis: Long?,
    val nextFireEpochMillis: Long,
    /**
     * Debug / accelerated recurrence only. When non-null, next fire advances by
     * this period using the same alarm→show→reschedule path as calendar mode.
     */
    val periodMillis: Long? = null,
    val tag: String? = null,
) {
    fun toJson(): JSONObject =
        JSONObject()
            .put("reminderId", reminderId)
            .put("notificationId", notificationId)
            .put("title", title)
            .put("body", body)
            .put("payload", payload)
            .put("channelId", channelId)
            .put("firstDueEpochMillis", firstDueEpochMillis)
            .put("intervalDays", intervalDays)
            .put("morningHour", morningHour)
            .put("morningMinute", morningMinute)
            .put("snoozeUntilEpochMillis", snoozeUntilEpochMillis)
            .put("nextFireEpochMillis", nextFireEpochMillis)
            .put("periodMillis", periodMillis)
            .put("tag", tag)

    companion object {
        fun fromJson(json: JSONObject): ReminderScheduleEntry =
            ReminderScheduleEntry(
                reminderId = json.getString("reminderId"),
                notificationId = json.getInt("notificationId"),
                title = json.optString("title", "Inventory"),
                body = json.optString("body", "Un rappel demande votre attention."),
                payload = json.optString("payload", ""),
                channelId =
                    json.optString("channelId", ReminderAlarmController.CHANNEL_ID).let { id ->
                        if (id == ReminderAlarmController.LEGACY_CHANNEL_ID) {
                            ReminderAlarmController.CHANNEL_ID
                        } else {
                            id
                        }
                    },
                firstDueEpochMillis = json.getLong("firstDueEpochMillis"),
                intervalDays = json.optInt("intervalDays", 1),
                morningHour = json.optInt("morningHour", ReminderPolicyClock.DEFAULT_MORNING_HOUR),
                morningMinute =
                    json.optInt("morningMinute", ReminderPolicyClock.DEFAULT_MORNING_MINUTE),
                snoozeUntilEpochMillis =
                    if (json.isNull("snoozeUntilEpochMillis")) {
                        null
                    } else {
                        json.getLong("snoozeUntilEpochMillis")
                    },
                nextFireEpochMillis = json.getLong("nextFireEpochMillis"),
                periodMillis =
                    if (json.isNull("periodMillis")) {
                        null
                    } else {
                        json.getLong("periodMillis")
                    },
                tag = if (json.isNull("tag")) null else json.optString("tag"),
            )
    }
}
