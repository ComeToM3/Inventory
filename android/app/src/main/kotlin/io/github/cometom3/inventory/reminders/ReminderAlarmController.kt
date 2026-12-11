package io.github.cometom3.inventory.reminders

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.AlarmManagerCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Arms / cancels inexact while-idle alarms and shows reminder notifications.
 * One PendingIntent per active reminder (no finite occurrence horizon).
 */
class ReminderAlarmController(private val context: Context) {
    private val appContext = context.applicationContext
    private val store = ReminderScheduleStore(appContext)

    fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = appContext.getSystemService(NotificationManager::class.java) ?: return
        // V4-12: heads-up requires HIGH. Existing installs already have the legacy
        // DEFAULT channel frozen — create a new id and drop the obsolete one.
        if (manager.getNotificationChannel(LEGACY_CHANNEL_ID) != null) {
            manager.deleteNotificationChannel(LEGACY_CHANNEL_ID)
        }
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = CHANNEL_DESCRIPTION
            },
        )
    }

    fun upsertAndSchedule(entry: ReminderScheduleEntry) {
        ensureChannel()
        cancelAlarm(entry.notificationId)
        store.upsert(entry)
        scheduleAlarm(entry)
    }

    fun cancelReminder(reminderId: String) {
        val existing = store.getByReminderId(reminderId) ?: return
        // Drop store entry first so an in-flight alarm cannot reschedule.
        store.removeByReminderId(reminderId)
        cancelAlarm(existing.notificationId)
        NotificationManagerCompat.from(appContext)
            .cancel(existing.tag, existing.notificationId)
    }

    fun cancelNotificationId(notificationId: Int) {
        val existing = store.getByNotificationId(notificationId)
        store.removeByNotificationId(notificationId)
        cancelAlarm(notificationId)
        NotificationManagerCompat.from(appContext).cancel(existing?.tag, notificationId)
    }

    fun cancelAll() {
        val entries = store.list()
        store.clear()
        for (entry in entries) {
            cancelAlarm(entry.notificationId)
            NotificationManagerCompat.from(appContext).cancel(entry.tag, entry.notificationId)
        }
    }

    fun rescheduleAllFromStore() {
        ensureChannel()
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        for (entry in store.list()) {
            val advanced = advanceAfterDelivery(entry, now, zone, delivered = false)
            store.upsert(advanced)
            scheduleAlarm(advanced)
        }
    }

    /**
     * Called by [ReminderAlarmReceiver] when an alarm fires.
     * @return true if a notification was shown
     */
    fun onAlarmFired(notificationId: Int): Boolean {
        ensureChannel()
        val entry = store.getByNotificationId(notificationId) ?: return false
        showNotification(entry)
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        val next = advanceAfterDelivery(entry, now, zone, delivered = true)
        store.upsert(next)
        scheduleAlarm(next)
        return true
    }

    fun advanceAfterDelivery(
        entry: ReminderScheduleEntry,
        now: LocalDateTime,
        zone: ZoneId = ZoneId.systemDefault(),
        delivered: Boolean,
    ): ReminderScheduleEntry {
        val period = entry.periodMillis
        if (period != null && period > 0L) {
            var nextEpoch =
                if (delivered) {
                    maxOf(entry.nextFireEpochMillis + period, ReminderPolicyClock.toEpochMillis(now, zone) + 1)
                } else {
                    entry.nextFireEpochMillis
                }
            val nowEpoch = ReminderPolicyClock.toEpochMillis(now, zone)
            while (nextEpoch <= nowEpoch) {
                nextEpoch += period
            }
            return entry.copy(nextFireEpochMillis = nextEpoch, snoozeUntilEpochMillis = null)
        }

        val firstDue = ReminderPolicyClock.fromEpochMillis(entry.firstDueEpochMillis, zone)
        val snooze =
            entry.snoozeUntilEpochMillis?.let {
                ReminderPolicyClock.fromEpochMillis(it, zone)
            }
        // After a delivery, skip the slot we just fired; on boot rebuild, keep ≥ now.
        val from =
            if (delivered) {
                now.plusSeconds(1)
            } else {
                now
            }
        val nextLocal =
            ReminderPolicyClock.nextDueOnGrid(
                firstDue = firstDue,
                intervalDays = entry.intervalDays,
                from = from,
                snoozeUntil = snooze,
                hour = entry.morningHour,
                minute = entry.morningMinute,
            )
        val clearSnooze =
            snooze == null || !snooze.isAfter(now)
        return entry.copy(
            nextFireEpochMillis = ReminderPolicyClock.toEpochMillis(nextLocal, zone),
            snoozeUntilEpochMillis = if (clearSnooze) null else entry.snoozeUntilEpochMillis,
        )
    }

    private fun scheduleAlarm(entry: ReminderScheduleEntry) {
        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = pendingIntent(entry.notificationId)
        AlarmManagerCompat.setAndAllowWhileIdle(
            alarmManager,
            AlarmManager.RTC_WAKEUP,
            entry.nextFireEpochMillis,
            pending,
        )
    }

    private fun cancelAlarm(notificationId: Int) {
        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(pendingIntent(notificationId))
    }

    private fun pendingIntent(notificationId: Int): PendingIntent {
        val intent =
            Intent(appContext, ReminderAlarmReceiver::class.java).apply {
                action = ACTION_FIRE
                putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getBroadcast(appContext, notificationId, intent, flags)
    }

    private fun showNotification(entry: ReminderScheduleEntry) {
        val launch =
            appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("payload", entry.payload)
                putExtra("reminder_id", entry.reminderId)
            }
        var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            piFlags = piFlags or PendingIntent.FLAG_IMMUTABLE
        }
        val contentIntent =
            if (launch != null) {
                PendingIntent.getActivity(appContext, entry.notificationId, launch, piFlags)
            } else {
                null
            }

        val channelId =
            if (entry.channelId == LEGACY_CHANNEL_ID) CHANNEL_ID else entry.channelId
        val notification =
            NotificationCompat.Builder(appContext, channelId)
                .setSmallIcon(appContext.applicationInfo.icon)
                .setContentTitle(entry.title)
                .setContentText(entry.body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(entry.body))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
                .setOnlyAlertOnce(true)
                .build()

        NotificationManagerCompat.from(appContext).notify(entry.tag, entry.notificationId, notification)
    }

    companion object {
        /** V4-12 heads-up capable channel (IMPORTANCE_HIGH). */
        const val CHANNEL_ID = "inventory_reminders_v2"

        /** Pre-V4-12 channel (IMPORTANCE_DEFAULT); deleted on ensureChannel. */
        const val LEGACY_CHANNEL_ID = "inventory_reminders"

        const val CHANNEL_NAME = "Rappels"
        const val CHANNEL_DESCRIPTION =
            "Rappels périodiques Inventory (livraison approximative)."
        const val ACTION_FIRE = "io.github.cometom3.inventory.reminders.ACTION_FIRE"
        const val EXTRA_NOTIFICATION_ID = "notification_id"

        /** Stable debug demo id (not derived from a business reminder UUID). */
        const val DEMO_NOTIFICATION_ID = 0x7157C201
        const val DEMO_REMINDER_ID = "dev-recurrence-demo"
    }
}
