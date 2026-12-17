package io.github.cometom3.inventory.reminders

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.service.notification.StatusBarNotification
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Native attention ensemble presentation (V4-RAP-04-C5).
 *
 * Presentation-only: does not change programmation or acknowledgement.
 * Children keep identity + Consulter / Reporter / Vu; summary aggregates
 * currently posted shade entries. Ready for later contextual surfaces.
 */
object ReminderAttentionGroup {
    const val GROUP_KEY = "inventory_attention"
    const val SUMMARY_TAG = "inventory_attention_summary"
    const val SUMMARY_ID = 0x7157A771

    data class ChildSnapshot(
        val reminderId: String?,
        val notificationId: Int,
        val tag: String?,
        val title: String,
        val body: String,
        val attentionOccurrenceEpochMillis: Long?,
    )

    fun listActiveChildren(context: Context): List<ChildSnapshot> {
        val nm = context.getSystemService(NotificationManager::class.java) ?: return emptyList()
        return nm.activeNotifications
            .asSequence()
            .filter { isAttentionChild(it) }
            .map { sbn ->
                val extras = sbn.notification.extras
                val title =
                    extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
                        ?: "Inventory"
                val body =
                    extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
                        ?: ""
                val reminderId = extras.getString(EXTRA_REMINDER_ID)
                val occurrence =
                    extras.getLong(EXTRA_OCCURRENCE_EPOCH, Long.MIN_VALUE).let { value ->
                        if (value == Long.MIN_VALUE) null else value
                    }
                ChildSnapshot(
                    reminderId = reminderId,
                    notificationId = sbn.id,
                    tag = sbn.tag,
                    title = title,
                    body = body,
                    attentionOccurrenceEpochMillis = occurrence,
                )
            }
            .sortedBy { it.title.lowercase() }
            .toList()
    }

    fun refreshSummary(context: Context, channelId: String) {
        val app = context.applicationContext
        val children = listActiveChildren(app)
        val manager = NotificationManagerCompat.from(app)
        if (children.size < 2) {
            manager.cancel(SUMMARY_TAG, SUMMARY_ID)
            return
        }

        var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            piFlags = piFlags or PendingIntent.FLAG_IMMUTABLE
        }
        val openApp =
            PendingIntent.getActivity(
                app,
                SUMMARY_ID,
                Intent(app, io.github.cometom3.inventory.MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP
                },
                piFlags,
            )

        val countTitle =
            app.getString(
                io.github.cometom3.inventory.R.string.reminder_attention_group_title,
                children.size,
            )
        val preview =
            children.joinToString(" · ") { it.title }.let { text ->
                if (text.length <= 120) text else text.take(117) + "…"
            }
        val inbox =
            NotificationCompat.InboxStyle().also { style ->
                style.setBigContentTitle(countTitle)
                children.take(8).forEach { style.addLine(it.title) }
                if (children.size > 8) {
                    style.addLine(
                        app.getString(
                            io.github.cometom3.inventory.R.string.reminder_attention_group_more,
                            children.size - 8,
                        ),
                    )
                }
            }

        val summary =
            NotificationCompat.Builder(app, channelId)
                .setSmallIcon(app.applicationInfo.icon)
                .setContentTitle(countTitle)
                .setContentText(preview)
                .setStyle(inbox)
                .setGroup(GROUP_KEY)
                .setGroupSummary(true)
                .setGroupAlertBehavior(NotificationCompat.GROUP_ALERT_CHILDREN)
                .setOngoing(true)
                .setAutoCancel(false)
                .setOnlyAlertOnce(true)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setContentIntent(openApp)
                .setSilent(true)

        manager.notify(SUMMARY_TAG, SUMMARY_ID, summary.build())
    }

    fun cancelSummary(context: Context) {
        NotificationManagerCompat.from(context.applicationContext)
            .cancel(SUMMARY_TAG, SUMMARY_ID)
    }

    fun attachChildExtras(
        builder: NotificationCompat.Builder,
        reminderId: String,
        occurrenceEpochMillis: Long?,
    ): NotificationCompat.Builder =
        builder
            .setGroup(GROUP_KEY)
            .setGroupAlertBehavior(NotificationCompat.GROUP_ALERT_CHILDREN)
            .setSortKey(reminderId)
            .apply {
                extras.putString(EXTRA_REMINDER_ID, reminderId)
                if (occurrenceEpochMillis != null && occurrenceEpochMillis > 0L) {
                    extras.putLong(EXTRA_OCCURRENCE_EPOCH, occurrenceEpochMillis)
                }
            }

    private fun isAttentionChild(sbn: StatusBarNotification): Boolean {
        if (sbn.id == SUMMARY_ID && sbn.tag == SUMMARY_TAG) return false
        return sbn.notification.group == GROUP_KEY
    }

    const val EXTRA_REMINDER_ID = "inventory_attention_reminder_id"
    const val EXTRA_OCCURRENCE_EPOCH = "inventory_attention_occurrence_epoch"
}
