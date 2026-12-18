package io.github.cometom3.inventory.reminders

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Arms / cancels alarms and shows reminder notifications.
 * One PendingIntent per active reminder (no finite occurrence horizon).
 *
 * V4-RAP-04-C3: HIGH channel with sound/vibration/lockscreen defaults at creation,
 * ongoing presentation until métier intervention, sensory alert only on alarm fire
 * (new due or snooze resume) — not on silent restore / reconcile refresh.
 *
 * V4-RAP-04-C5: children share [ReminderAttentionGroup.GROUP_KEY]; a summary
 * aggregates the posted attention set (presentation only).
 *
 * V4-RAP-04-C8: exact-when-allowed scheduling with inexact fallback; no FSI.
 */
class ReminderAlarmController(private val context: Context) {
    private val appContext = context.applicationContext
    private val store = ReminderScheduleStore(appContext)

    fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = appContext.getSystemService(NotificationManager::class.java) ?: return
        // Retire frozen predecessors so new installs and upgrades use v3 defaults.
        for (legacyId in LEGACY_CHANNEL_IDS) {
            if (manager.getNotificationChannel(legacyId) != null) {
                manager.deleteNotificationChannel(legacyId)
            }
        }
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = CHANNEL_DESCRIPTION
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 220, 120, 220)
                enableLights(false)
                setShowBadge(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                setSound(
                    Settings.System.DEFAULT_NOTIFICATION_URI,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                // Default bypassDnd=false — respect user system preferences.
            },
        )
    }

    fun upsertAndSchedule(
        entry: ReminderScheduleEntry,
        presentSilently: Boolean = false,
    ) {
        ensureChannel()
        cancelAlarm(entry.notificationId)
        val normalized = entry.copy(channelId = normalizeChannelId(entry.channelId))
        store.upsert(normalized)
        scheduleAlarm(normalized)
        if (presentSilently) {
            val zone = ZoneId.systemDefault()
            val withOccurrence =
                normalized.withCurrentAttentionOccurrence(LocalDateTime.now(zone), zone)
            store.upsert(withOccurrence)
            presentSilently(withOccurrence)
        }
    }

    /**
     * Restores shade presentation without sensory alert (continuity after clear /
     * reconcile while attention remains unacknowledged — contrat F / C3).
     */
    fun presentSilently(
        entry: ReminderScheduleEntry,
        orchestrate: Boolean = true,
    ) {
        ensureChannel()
        val zone = ZoneId.systemDefault()
        val withOccurrence = entry.withCurrentAttentionOccurrence(LocalDateTime.now(zone), zone)
        store.upsert(withOccurrence)
        showNotification(
            withOccurrence,
            alertSensory = false,
            useFullScreenIntent = false,
            orchestrate = orchestrate,
        )
    }

    fun cancelReminder(reminderId: String) {
        val existing = store.getByReminderId(reminderId) ?: return
        // Drop store entry first so an in-flight alarm cannot reschedule.
        store.removeByReminderId(reminderId)
        cancelAlarm(existing.notificationId)
        NotificationManagerCompat.from(appContext)
            .cancel(existing.tag, existing.notificationId)
        ReminderAttentionGroup.refreshSummary(appContext, CHANNEL_ID)
        ReminderPresentationOrchestrator.sync(
            appContext,
            PresentationTrigger.ATTENTION_CHANGED,
        )
    }

    fun cancelNotificationId(notificationId: Int) {
        val existing = store.getByNotificationId(notificationId)
        store.removeByNotificationId(notificationId)
        cancelAlarm(notificationId)
        NotificationManagerCompat.from(appContext).cancel(existing?.tag, notificationId)
        ReminderAttentionGroup.refreshSummary(appContext, CHANNEL_ID)
        ReminderPresentationOrchestrator.sync(
            appContext,
            PresentationTrigger.ATTENTION_CHANGED,
        )
    }

    fun cancelAll() {
        val entries = store.list()
        store.clear()
        for (entry in entries) {
            cancelAlarm(entry.notificationId)
            NotificationManagerCompat.from(appContext).cancel(entry.tag, entry.notificationId)
        }
        ReminderAttentionGroup.cancelSummary(appContext)
        ReminderOverlayBanner.hide(appContext)
        ReminderContextWatch.unregister(appContext)
    }

    /**
     * Removes one shade child after Vu / Reporter without dropping the schedule row.
     * Caller should clear [ReminderScheduleEntry.attentionOccurrenceEpochMillis] then
     * [ReminderPresentationOrchestrator.sync] so membership matches SQLite.
     */
    fun dismissAttentionPresentation(
        entry: ReminderScheduleEntry,
        syncSurfaces: Boolean = true,
    ) {
        NotificationManagerCompat.from(appContext).cancel(entry.tag, entry.notificationId)
        ReminderAttentionGroup.refreshSummary(appContext, CHANNEL_ID)
        if (syncSurfaces) {
            ReminderPresentationOrchestrator.sync(
                appContext,
                PresentationTrigger.ATTENTION_CHANGED,
            )
        }
    }

    fun refreshAttentionGroupSummary() {
        ReminderAttentionGroup.refreshSummary(appContext, CHANNEL_ID)
    }

    /** Snapshot of currently posted attention children (for later contextual surfaces). */
    fun listActiveAttentionPresentations(): List<ReminderAttentionGroup.ChildSnapshot> =
        ReminderAttentionGroup.listActiveChildren(appContext)

    /**
     * Immediate non-métier presentation trial (V4-RAP-04-C7).
     * Uses the same notification / group / orchestrator path as real attention.
     */
    fun startPresentationTrial(): Map<String, Any?> {
        ensureChannel()
        cancelReminder(TRIAL_REMINDER_ID)
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        val nowEpoch = ReminderPolicyClock.toEpochMillis(now, zone)
        val entry =
            ReminderScheduleEntry(
                reminderId = TRIAL_REMINDER_ID,
                notificationId = TRIAL_NOTIFICATION_ID,
                title = appContext.getString(
                    io.github.cometom3.inventory.R.string.reminder_trial_title,
                ),
                body = appContext.getString(
                    io.github.cometom3.inventory.R.string.reminder_trial_body,
                ),
                payload = "settings_presentation_trial=1",
                channelId = CHANNEL_ID,
                firstDueEpochMillis = nowEpoch,
                intervalDays = 1,
                morningHour = ReminderPolicyClock.DEFAULT_MORNING_HOUR,
                morningMinute = ReminderPolicyClock.DEFAULT_MORNING_MINUTE,
                snoozeUntilEpochMillis = null,
                // Far future — trial is immediate show only, not a recurring métier alarm.
                nextFireEpochMillis = nowEpoch + 86_400_000L * 365,
                periodMillis = null,
                tag = "settings-presentation-trial",
                attentionOccurrenceEpochMillis = nowEpoch,
            )
        store.upsert(entry)
        val signals = ReminderContextSignals.snapshot(appContext)
        val caps = ReminderContextSignals.toCapabilities(signals)
        val plan =
            ReminderAdaptivePresenter.plan(
                pending =
                    listOf(
                        AttentionItem(
                            reminderId = entry.reminderId,
                            title = entry.title,
                            body = entry.body,
                            notificationId = entry.notificationId,
                            tag = entry.tag,
                            attentionOccurrenceEpochMillis = entry.attentionOccurrenceEpochMillis,
                        ),
                    ),
                context = signals.phoneContext,
                caps = caps,
                trigger = PresentationTrigger.DUE,
                inventoryInForeground = ReminderPresentationOrchestrator.inventoryInForeground,
            )
        showNotification(
            entry,
            alertSensory = plan.alertSensory,
            useFullScreenIntent = false,
            orchestrate = true,
            trigger = PresentationTrigger.DUE,
        )
        return mapOf(
            "reminderId" to entry.reminderId,
            "notificationId" to entry.notificationId,
            "alertSensory" to plan.alertSensory,
            "usedFullScreenIntentHint" to false,
            "deferred" to false,
            "planReason" to plan.reason,
            "perceptionNotGuaranteed" to true,
            "usedExactAlarm" to ReminderExactAlarmScheduler.lastScheduleUsedExact(appContext),
        )
    }

    /**
     * Deferred non-métier trial (V4-RAP-04-C8): arms a real alarm (~delay) so the
     * user can lock the phone or leave Inventory before the presentation fires.
     */
    fun startDeferredPresentationTrial(delaySeconds: Int = 75): Map<String, Any?> {
        ensureChannel()
        cancelReminder(TRIAL_REMINDER_ID)
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        val nowEpoch = ReminderPolicyClock.toEpochMillis(now, zone)
        val delayMs = delaySeconds.coerceIn(30, 300) * 1000L
        val fireAt = nowEpoch + delayMs
        val entry =
            ReminderScheduleEntry(
                reminderId = TRIAL_REMINDER_ID,
                notificationId = TRIAL_NOTIFICATION_ID,
                title = appContext.getString(
                    io.github.cometom3.inventory.R.string.reminder_trial_title,
                ),
                body = appContext.getString(
                    io.github.cometom3.inventory.R.string.reminder_trial_deferred_body,
                ),
                payload = "settings_presentation_trial=1",
                channelId = CHANNEL_ID,
                firstDueEpochMillis = fireAt,
                intervalDays = 1,
                morningHour = ReminderPolicyClock.DEFAULT_MORNING_HOUR,
                morningMinute = ReminderPolicyClock.DEFAULT_MORNING_MINUTE,
                snoozeUntilEpochMillis = null,
                nextFireEpochMillis = fireAt,
                periodMillis = null,
                tag = "settings-presentation-trial",
                attentionOccurrenceEpochMillis = null,
            )
        store.upsert(entry)
        val usedExact = ReminderExactAlarmScheduler.arm(
            appContext,
            triggerAtEpochMillis = fireAt,
            pending = pendingIntent(entry.notificationId),
        )
        return mapOf(
            "reminderId" to entry.reminderId,
            "notificationId" to entry.notificationId,
            "deferred" to true,
            "delaySeconds" to (delayMs / 1000L).toInt(),
            "nextFireEpochMillis" to fireAt,
            "usedExactAlarm" to usedExact,
            "perceptionNotGuaranteed" to true,
        )
    }

    fun cancelPresentationTrial() {
        cancelReminder(TRIAL_REMINDER_ID)
    }

    fun rescheduleAllFromStore() {
        ensureChannel()
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        for (entry in store.list()) {
            val advanced = advanceAfterDelivery(entry, now, zone, delivered = false)
            // Preserve attention membership across boot / time change.
            val withAttention =
                advanced.copy(
                    attentionOccurrenceEpochMillis = entry.attentionOccurrenceEpochMillis,
                )
            store.upsert(withAttention)
            scheduleAlarm(withAttention)
        }
        ReminderPresentationOrchestrator.restoreAfterProcessInterrupt(appContext)
    }

    /**
     * Called by [ReminderAlarmReceiver] when an alarm fires.
     * @return true if a notification was shown
     */
    fun onAlarmFired(notificationId: Int): Boolean {
        ensureChannel()
        val entry = store.getByNotificationId(notificationId) ?: return false
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        val withOccurrence = entry.withCurrentAttentionOccurrence(now, zone)
        store.upsert(withOccurrence)
        val signals = ReminderContextSignals.snapshot(appContext)
        val caps = ReminderContextSignals.toCapabilities(signals)
        val duePlan =
            ReminderAdaptivePresenter.plan(
                pending =
                    ReminderPresentationOrchestrator.attentionItems(appContext).ifEmpty {
                        listOf(
                            AttentionItem(
                                reminderId = withOccurrence.reminderId,
                                title = withOccurrence.title,
                                body = withOccurrence.body,
                                notificationId = withOccurrence.notificationId,
                                tag = withOccurrence.tag,
                                attentionOccurrenceEpochMillis =
                                    withOccurrence.attentionOccurrenceEpochMillis,
                            ),
                        )
                    },
                context = signals.phoneContext,
                caps = caps,
                trigger = PresentationTrigger.DUE,
                inventoryInForeground = ReminderPresentationOrchestrator.inventoryInForeground,
            )
        // Cancel+notify so a new due / snooze resume can alert even if an
        // ongoing shade entry already exists for the same id (onlyAlertOnce).
        NotificationManagerCompat.from(appContext)
            .cancel(withOccurrence.tag, withOccurrence.notificationId)
        showNotification(
            withOccurrence,
            alertSensory = duePlan.alertSensory,
            useFullScreenIntent = duePlan.useFullScreenIntentHint,
            orchestrate = true,
            trigger = PresentationTrigger.DUE,
        )
        val next = advanceAfterDelivery(withOccurrence, now, zone, delivered = true)
        // Keep attention token on the armed row so membership survives advance.
        store.upsert(
            next.copy(
                attentionOccurrenceEpochMillis = withOccurrence.attentionOccurrenceEpochMillis,
            ),
        )
        scheduleAlarm(next.copy(attentionOccurrenceEpochMillis = withOccurrence.attentionOccurrenceEpochMillis))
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
        // Prefer absolute snooze resume when still in the future (V4-RAP-04-C2).
        val nextLocal =
            if (snooze != null && snooze.isAfter(from)) {
                snooze
            } else {
                ReminderPolicyClock.nextDueOnGrid(
                    firstDue = firstDue,
                    intervalDays = entry.intervalDays,
                    from = from,
                    hour = entry.morningHour,
                    minute = entry.morningMinute,
                )
            }
        val clearSnooze =
            snooze == null || !snooze.isAfter(now)
        return entry.copy(
            nextFireEpochMillis = ReminderPolicyClock.toEpochMillis(nextLocal, zone),
            snoozeUntilEpochMillis = if (clearSnooze) null else entry.snoozeUntilEpochMillis,
        )
    }

    private fun scheduleAlarm(entry: ReminderScheduleEntry) {
        val pending = pendingIntent(entry.notificationId)
        ReminderExactAlarmScheduler.arm(
            appContext,
            triggerAtEpochMillis = entry.nextFireEpochMillis,
            pending = pending,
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

    private fun showNotification(
        entry: ReminderScheduleEntry,
        alertSensory: Boolean,
        useFullScreenIntent: Boolean = false,
        orchestrate: Boolean = true,
        trigger: PresentationTrigger = PresentationTrigger.CONTEXT_CHANGE,
    ) {
        var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            piFlags = piFlags or PendingIntent.FLAG_IMMUTABLE
        }
        val occurrence = entry.attentionOccurrenceEpochMillis ?: -1L
        val launchIntent =
            Intent(appContext, io.github.cometom3.inventory.MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("payload", entry.payload)
                putExtra("reminder_id", entry.reminderId)
            }
        val contentIntent =
            PendingIntent.getActivity(
                appContext,
                entry.notificationId,
                launchIntent,
                piFlags,
            )

        val channelId = normalizeChannelId(entry.channelId)
        val builder =
            NotificationCompat.Builder(appContext, channelId)
                .setSmallIcon(appContext.applicationInfo.icon)
                .setContentTitle(entry.title)
                .setContentText(entry.body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(entry.body))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                // Persist until Consulter / Vu / Reporter / disable / delete (C3).
                .setOngoing(true)
                .setAutoCancel(false)
                .setContentIntent(contentIntent)
                .setOnlyAlertOnce(!alertSensory)
                .addAction(
                    0,
                    appContext.getString(io.github.cometom3.inventory.R.string.reminder_action_consult),
                    consultPending(entry, occurrence, piFlags),
                )
                .addAction(
                    0,
                    appContext.getString(io.github.cometom3.inventory.R.string.reminder_action_snooze),
                    snoozeMenuPending(entry, occurrence, piFlags),
                )
                .addAction(
                    0,
                    appContext.getString(io.github.cometom3.inventory.R.string.reminder_action_seen),
                    actionPending(
                        entry.notificationId,
                        3,
                        ReminderActionReceiver.ACTION_VU,
                        entry.reminderId,
                        occurrence,
                        piFlags,
                    ),
                )

        ReminderAttentionGroup.attachChildExtras(
            builder,
            reminderId = entry.reminderId,
            occurrenceEpochMillis = entry.attentionOccurrenceEpochMillis,
        )

        if (alertSensory) {
            builder.setDefaults(
                NotificationCompat.DEFAULT_SOUND or NotificationCompat.DEFAULT_VIBRATE,
            )
        } else {
            builder.setSilent(true)
        }

        // Full-screen intents are not used for Inventory reminders (C8).

        NotificationManagerCompat.from(appContext)
            .notify(entry.tag, entry.notificationId, builder.build())
        ReminderAttentionGroup.refreshSummary(appContext, channelId)
        if (orchestrate) {
            ReminderPresentationOrchestrator.sync(
                appContext,
                trigger,
                dueReminderId = entry.reminderId,
                applyFsiOnDue = useFullScreenIntent,
            )
        }
    }

    private fun actionPending(
        notificationId: Int,
        actionSlot: Int,
        action: String,
        reminderId: String,
        occurrenceEpochMillis: Long,
        flags: Int,
    ): PendingIntent {
        val intent =
            Intent(appContext, ReminderActionReceiver::class.java).apply {
                this.action = action
                putExtra(ReminderActionReceiver.EXTRA_REMINDER_ID, reminderId)
                putExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, occurrenceEpochMillis)
                putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            }
        return PendingIntent.getBroadcast(appContext, actionRequestCode(notificationId, actionSlot), intent, flags)
    }

    // Android 12+ blocks activity starts from a receiver reached through a
    // notification (trampoline): activity actions must target the activity.
    private fun consultPending(
        entry: ReminderScheduleEntry,
        occurrenceEpochMillis: Long,
        flags: Int,
    ): PendingIntent {
        val intent =
            Intent(appContext, io.github.cometom3.inventory.MainActivity::class.java).apply {
                this.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra(ReminderActionReceiver.EXTRA_REMINDER_ID, entry.reminderId)
                putExtra(EXTRA_REMINDER_ACTION, ReminderPendingInterventions.Entry.KIND_CONSULT)
                putExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, occurrenceEpochMillis)
            }
        return PendingIntent.getActivity(
            appContext,
            actionRequestCode(entry.notificationId, 1),
            intent,
            flags,
        )
    }

    private fun snoozeMenuPending(
        entry: ReminderScheduleEntry,
        occurrenceEpochMillis: Long,
        flags: Int,
    ): PendingIntent {
        val intent =
            Intent(appContext, ReminderSnoozeActivity::class.java).apply {
                this.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                putExtra(ReminderActionReceiver.EXTRA_REMINDER_ID, entry.reminderId)
                putExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, occurrenceEpochMillis)
            }
        return PendingIntent.getActivity(
            appContext,
            actionRequestCode(entry.notificationId, 2),
            intent,
            flags,
        )
    }

    private fun actionRequestCode(
        notificationId: Int,
        actionSlot: Int,
    ): Int = notificationId xor (actionSlot * 9973)

    companion object {
        /** V4-RAP-04-C3: HIGH + vibration + default sound + lockscreen public. */
        const val CHANNEL_ID = "inventory_reminders_v3"

        /** Pre-C3 channels (frozen settings) — deleted on [ensureChannel]. */
        const val CHANNEL_ID_V2 = "inventory_reminders_v2"
        const val LEGACY_CHANNEL_ID = "inventory_reminders"

        val LEGACY_CHANNEL_IDS = listOf(LEGACY_CHANNEL_ID, CHANNEL_ID_V2)

        const val CHANNEL_NAME = "Rappels"
        const val CHANNEL_DESCRIPTION =
            "Rappels périodiques Inventory (bannière, son et vibration selon réglages système)."
        const val ACTION_FIRE = "io.github.cometom3.inventory.reminders.ACTION_FIRE"
        const val EXTRA_NOTIFICATION_ID = "notification_id"
        const val EXTRA_REMINDER_ACTION = "reminder_action"

        /** Stable debug demo id (not derived from a business reminder UUID). */
        const val DEMO_NOTIFICATION_ID = 0x7157C201
        const val DEMO_REMINDER_ID = "dev-recurrence-demo"

        /** Settings presentation trial — never written to SQLite métier (C7). */
        const val TRIAL_NOTIFICATION_ID = 0x7157C301
        const val TRIAL_REMINDER_ID = "settings-presentation-trial"

        fun isNonMetierReminderId(reminderId: String): Boolean =
            reminderId == DEMO_REMINDER_ID || reminderId == TRIAL_REMINDER_ID

        fun normalizeChannelId(channelId: String): String =
            if (channelId == LEGACY_CHANNEL_ID || channelId == CHANNEL_ID_V2) {
                CHANNEL_ID
            } else {
                channelId
            }
    }
}

private fun ReminderScheduleEntry.withCurrentAttentionOccurrence(
    now: LocalDateTime,
    zone: ZoneId,
): ReminderScheduleEntry {
    if (periodMillis != null && periodMillis > 0L) {
        return copy(attentionOccurrenceEpochMillis = ReminderPolicyClock.toEpochMillis(now, zone))
    }
    val snooze =
        snoozeUntilEpochMillis?.let { ReminderPolicyClock.fromEpochMillis(it, zone) }
    // After a snooze resume fire, snooze is cleared in advanceAfterDelivery; at
    // show time the firing instant is the attention moment.
    if (snooze != null && !snooze.isAfter(now) &&
        kotlin.math.abs(nextFireEpochMillis - ReminderPolicyClock.toEpochMillis(snooze, zone)) < 2_000
    ) {
        return copy(attentionOccurrenceEpochMillis = snoozeUntilEpochMillis)
    }
    val firstDue = ReminderPolicyClock.fromEpochMillis(firstDueEpochMillis, zone)
    if (firstDue.isAfter(now)) {
        return copy(attentionOccurrenceEpochMillis = null)
    }
    var cursor = firstDue
    while (true) {
        val next =
            ReminderPolicyClock.addCalendarDays(
                cursor,
                intervalDays,
                morningHour,
                morningMinute,
            )
        if (next.isAfter(now)) {
            return copy(
                attentionOccurrenceEpochMillis = ReminderPolicyClock.toEpochMillis(cursor, zone),
            )
        }
        cursor = next
    }
}
