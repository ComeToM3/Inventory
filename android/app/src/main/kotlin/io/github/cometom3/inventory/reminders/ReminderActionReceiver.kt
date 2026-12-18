package io.github.cometom3.inventory.reminders

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Notification action callbacks. Vu is handled here; Consulter and Reporter
 * target their activity directly since V4-REF-12 (Android 12+ trampoline
 * block). ACTION_CONSULT / ACTION_SNOOZE_MENU only serve notifications posted
 * by an earlier build; remove them once no such notification can remain
 * displayed (every attention is re-posted on alarm fire and on resume).
 * exported=false — only our app may send these intents.
 */
class ReminderActionReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent?,
    ) {
        if (intent == null) return
        val reminderId = intent.getStringExtra(EXTRA_REMINDER_ID)?.takeIf { it.isNotBlank() } ?: return
        val occurrence =
            intent.getLongExtra(EXTRA_OCCURRENCE_EPOCH, -1L).takeIf { it > 0L }
        when (intent.action) {
            ACTION_VU -> {
                ReminderInterventionHandler.handleVu(context, reminderId, occurrence)
            }
            ACTION_CONSULT -> {
                ReminderInterventionHandler.handleConsult(context, reminderId, occurrence)
            }
            ACTION_SNOOZE_MENU -> {
                val launch =
                    Intent(context, ReminderSnoozeActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        putExtra(EXTRA_REMINDER_ID, reminderId)
                        if (occurrence != null) {
                            putExtra(EXTRA_OCCURRENCE_EPOCH, occurrence)
                        }
                    }
                context.startActivity(launch)
            }
            else -> Log.w(TAG, "unknown action=${intent.action}")
        }
    }

    companion object {
        private const val TAG = "ReminderActionReceiver"
        const val ACTION_VU = "io.github.cometom3.inventory.reminders.ACTION_VU"
        const val ACTION_CONSULT = "io.github.cometom3.inventory.reminders.ACTION_CONSULT"
        const val ACTION_SNOOZE_MENU = "io.github.cometom3.inventory.reminders.ACTION_SNOOZE_MENU"
        const val EXTRA_REMINDER_ID = "reminder_id"
        const val EXTRA_OCCURRENCE_EPOCH = "occurrence_epoch"
    }
}
