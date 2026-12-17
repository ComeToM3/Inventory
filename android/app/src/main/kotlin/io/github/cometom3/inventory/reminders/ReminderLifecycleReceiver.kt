package io.github.cometom3.inventory.reminders

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Rebuilds alarms after boot / package replace / time or timezone change /
 * exact-alarm permission change. Does not start Flutter; uses the technical
 * schedule store only. Silent attention restore is handled by the controller.
 */
class ReminderLifecycleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        when (action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON",
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> {
                try {
                    ReminderAlarmController(context).rescheduleAllFromStore()
                    Log.i(TAG, "rescheduled after $action")
                } catch (error: Exception) {
                    Log.e(TAG, "Failed to reschedule reminders after $action", error)
                }
            }
        }
    }

    companion object {
        private const val TAG = "ReminderLifecycleRx"
    }
}
