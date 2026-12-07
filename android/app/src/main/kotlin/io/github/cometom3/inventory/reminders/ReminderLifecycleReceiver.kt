package io.github.cometom3.inventory.reminders

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Rebuilds inexact alarms after boot / package replace / time or timezone change.
 * Does not start Flutter; uses the technical schedule store only.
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
            -> {
                try {
                    ReminderAlarmController(context).rescheduleAllFromStore()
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
