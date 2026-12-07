package io.github.cometom3.inventory.reminders

import android.content.Context
import org.json.JSONArray

/** SharedPreferences-backed technical schedule index (reconstructible). */
class ReminderScheduleStore(context: Context) {
    private val prefs =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun list(): List<ReminderScheduleEntry> {
        val raw = prefs.getString(KEY_ENTRIES, null) ?: return emptyList()
        val array = JSONArray(raw)
        val out = ArrayList<ReminderScheduleEntry>(array.length())
        for (i in 0 until array.length()) {
            out.add(ReminderScheduleEntry.fromJson(array.getJSONObject(i)))
        }
        return out
    }

    fun getByReminderId(reminderId: String): ReminderScheduleEntry? =
        list().firstOrNull { it.reminderId == reminderId }

    fun getByNotificationId(notificationId: Int): ReminderScheduleEntry? =
        list().firstOrNull { it.notificationId == notificationId }

    fun upsert(entry: ReminderScheduleEntry) {
        val current = list().toMutableList()
        current.removeAll {
            it.reminderId == entry.reminderId || it.notificationId == entry.notificationId
        }
        current.add(entry)
        save(current)
    }

    fun removeByReminderId(reminderId: String) {
        save(list().filterNot { it.reminderId == reminderId })
    }

    fun removeByNotificationId(notificationId: Int) {
        save(list().filterNot { it.notificationId == notificationId })
    }

    fun clear() {
        prefs.edit().remove(KEY_ENTRIES).apply()
    }

    private fun save(entries: List<ReminderScheduleEntry>) {
        val array = JSONArray()
        for (entry in entries) {
            array.put(entry.toJson())
        }
        prefs.edit().putString(KEY_ENTRIES, array.toString()).apply()
    }

    companion object {
        private const val PREFS_NAME = "inventory_reminder_schedules"
        private const val KEY_ENTRIES = "entries"
    }
}
