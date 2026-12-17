package io.github.cometom3.inventory.reminders

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * Durable queue of notification interventions (V4-RAP-04-C4).
 *
 * Survives process death until Flutter drains it after applying / confirming
 * SQLite state, then reconciles OS schedules.
 */
class ReminderPendingInterventions(context: Context) {
    private val prefs =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun enqueue(entry: Entry) {
        val current = list().toMutableList()
        // Collapse duplicates for the same reminder: keep the latest intent.
        current.removeAll { it.reminderId == entry.reminderId }
        current.add(entry)
        save(current)
    }

    fun list(): List<Entry> {
        val raw = prefs.getString(KEY_ENTRIES, null) ?: return emptyList()
        val array = JSONArray(raw)
        val out = ArrayList<Entry>(array.length())
        for (i in 0 until array.length()) {
            out.add(Entry.fromJson(array.getJSONObject(i)))
        }
        return out
    }

    fun drain(): List<Entry> {
        val entries = list()
        prefs.edit().remove(KEY_ENTRIES).apply()
        return entries
    }

    private fun save(entries: List<Entry>) {
        val array = JSONArray()
        for (entry in entries) {
            array.put(entry.toJson())
        }
        prefs.edit().putString(KEY_ENTRIES, array.toString()).apply()
    }

    data class Entry(
        val kind: String,
        val reminderId: String,
        val occurrenceEpochMillis: Long?,
        val snoozeMinutes: Int?,
        val snoozeUntilEpochMillis: Long?,
        val sqliteApplied: Boolean,
        val createdAtEpochMillis: Long,
    ) {
        fun toJson(): JSONObject =
            JSONObject()
                .put("kind", kind)
                .put("reminderId", reminderId)
                .put("occurrenceEpochMillis", occurrenceEpochMillis)
                .put("snoozeMinutes", snoozeMinutes)
                .put("snoozeUntilEpochMillis", snoozeUntilEpochMillis)
                .put("sqliteApplied", sqliteApplied)
                .put("createdAtEpochMillis", createdAtEpochMillis)

        companion object {
            const val KIND_VU = "vu"
            const val KIND_SNOOZE = "snooze"
            const val KIND_CONSULT = "consult"

            fun fromJson(json: JSONObject): Entry =
                Entry(
                    kind = json.getString("kind"),
                    reminderId = json.getString("reminderId"),
                    occurrenceEpochMillis =
                        if (json.isNull("occurrenceEpochMillis")) {
                            null
                        } else {
                            json.getLong("occurrenceEpochMillis")
                        },
                    snoozeMinutes =
                        if (json.isNull("snoozeMinutes")) null else json.getInt("snoozeMinutes"),
                    snoozeUntilEpochMillis =
                        if (json.isNull("snoozeUntilEpochMillis")) {
                            null
                        } else {
                            json.getLong("snoozeUntilEpochMillis")
                        },
                    sqliteApplied = json.optBoolean("sqliteApplied", false),
                    createdAtEpochMillis = json.optLong("createdAtEpochMillis", 0L),
                )
        }
    }

    companion object {
        private const val PREFS_NAME = "inventory_reminder_pending_interventions"
        private const val KEY_ENTRIES = "entries"
    }
}
