package io.github.cometom3.inventory.reminders

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/** Delivers one occurrence and arms the next (autonomous recurrence). */
class ReminderAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != ReminderAlarmController.ACTION_FIRE) return
        val notificationId =
            intent.getIntExtra(ReminderAlarmController.EXTRA_NOTIFICATION_ID, -1)
        if (notificationId < 0) return
        try {
            ReminderAlarmController(context).onAlarmFired(notificationId)
        } catch (error: Exception) {
            Log.e(TAG, "Failed to handle reminder alarm $notificationId", error)
        }
    }

    companion object {
        private const val TAG = "ReminderAlarmReceiver"
    }
}
