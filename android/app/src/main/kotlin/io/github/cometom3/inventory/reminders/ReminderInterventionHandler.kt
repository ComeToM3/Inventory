package io.github.cometom3.inventory.reminders

import android.content.Context
import android.content.Intent
import android.util.Log
import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Applies Consulter / Reporter / Vu from notification actions (V4-RAP-04-C4/C5).
 *
 * Order: enqueue durable pending → SQLite when possible → update native
 * schedule / cancel shade (+ attention group summary). Flutter drains the
 * queue on boot / live event. Stale occurrence tokens are ignored.
 */
object ReminderInterventionHandler {
    private const val TAG = "ReminderIntervention"

    fun handleVu(
        context: Context,
        reminderId: String,
        occurrenceEpochMillis: Long?,
    ) {
        if (ReminderAlarmController.isNonMetierReminderId(reminderId)) {
            ReminderAlarmController(context).cancelReminder(reminderId)
            Log.i(TAG, "vu non-métier dismissed reminderId=$reminderId")
            return
        }
        val app = context.applicationContext
        val store = ReminderScheduleStore(app)
        val entry = store.getByReminderId(reminderId)
        val controller = ReminderAlarmController(app)
        if (isStale(entry, occurrenceEpochMillis)) {
            Log.i(TAG, "vu stale reminderId=$reminderId")
            entry?.let {
                ReminderScheduleStore(app).upsert(it.copy(attentionOccurrenceEpochMillis = null))
                controller.dismissAttentionPresentation(it, syncSurfaces = true)
            }
            return
        }

        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        val row = ReminderSqliteBridge.readReminder(app, reminderId)
        val occurrence =
            if (row != null) {
                ReminderPolicyClock.latestDueOccurrenceAt(
                    anchorAt = row.anchorAt,
                    intervalDays = row.intervalDays,
                    enabled = row.enabled,
                    effectivelySchedulable = true,
                    snoozeUntil = row.snoozeUntil,
                    now = now,
                    hour = row.reminderHour,
                    minute = row.reminderMinute,
                )
            } else {
                occurrenceEpochMillis?.let { ReminderPolicyClock.fromEpochMillis(it, zone) }
            }

        var sqliteOk = false
        if (occurrence != null) {
            val already =
                row?.acknowledgedOccurrenceAt != null &&
                    !occurrence.isAfter(row.acknowledgedOccurrenceAt)
            sqliteOk = already || ReminderSqliteBridge.acknowledgeOccurrence(app, reminderId, occurrence)
        }

        ReminderPendingInterventions(app).enqueue(
            ReminderPendingInterventions.Entry(
                kind = ReminderPendingInterventions.Entry.KIND_VU,
                reminderId = reminderId,
                occurrenceEpochMillis =
                    occurrence?.let { ReminderPolicyClock.toEpochMillis(it, zone) }
                        ?: occurrenceEpochMillis,
                snoozeMinutes = null,
                snoozeUntilEpochMillis = null,
                sqliteApplied = sqliteOk,
                createdAtEpochMillis = System.currentTimeMillis(),
            ),
        )

        if (entry != null) {
            // Clear attention membership before surface sync (C6).
            val cleared =
                entry.copy(
                    snoozeUntilEpochMillis = null,
                    attentionOccurrenceEpochMillis = null,
                )
            ReminderScheduleStore(app).upsert(cleared)
            controller.dismissAttentionPresentation(cleared, syncSurfaces = false)
            // Keep schedule armed at next grid morning (récurrence permanente).
            val advanced =
                controller.advanceAfterDelivery(
                    cleared,
                    now,
                    zone,
                    delivered = true,
                )
            controller.upsertAndSchedule(advanced, presentSilently = false)
            ReminderPresentationOrchestrator.sync(
                app,
                PresentationTrigger.ATTENTION_CHANGED,
            )
        } else {
            controller.cancelReminder(reminderId)
        }

        notifyFlutter(app, ReminderPendingInterventions.Entry.KIND_VU, reminderId)
        Log.i(TAG, "vu reminderId=$reminderId sqliteOk=$sqliteOk")
    }

    fun handleSnooze(
        context: Context,
        reminderId: String,
        snoozeMinutes: Int,
        occurrenceEpochMillis: Long?,
    ) {
        if (ReminderAlarmController.isNonMetierReminderId(reminderId)) {
            // Trial / demo: Reporter ends the presentation (no métier snooze).
            ReminderAlarmController(context).cancelReminder(reminderId)
            Log.i(TAG, "snooze non-métier dismissed reminderId=$reminderId")
            return
        }
        val app = context.applicationContext
        val zone = ZoneId.systemDefault()
        val now = LocalDateTime.now(zone)
        if (!ReminderPolicyClock.isSnoozeMinutesAllowed(now, snoozeMinutes)) {
            Log.i(TAG, "snooze refused overnight reminderId=$reminderId minutes=$snoozeMinutes")
            return
        }
        val store = ReminderScheduleStore(app)
        val entry = store.getByReminderId(reminderId)
        val controller = ReminderAlarmController(app)
        if (isStale(entry, occurrenceEpochMillis)) {
            Log.i(TAG, "snooze stale reminderId=$reminderId")
            return
        }

        val until = now.plusMinutes(snoozeMinutes.toLong())
        val untilEpoch = ReminderPolicyClock.toEpochMillis(until, zone)
        val sqliteOk = ReminderSqliteBridge.applySnooze(app, reminderId, until)

        ReminderPendingInterventions(app).enqueue(
            ReminderPendingInterventions.Entry(
                kind = ReminderPendingInterventions.Entry.KIND_SNOOZE,
                reminderId = reminderId,
                occurrenceEpochMillis = occurrenceEpochMillis,
                snoozeMinutes = snoozeMinutes,
                snoozeUntilEpochMillis = untilEpoch,
                sqliteApplied = sqliteOk,
                createdAtEpochMillis = System.currentTimeMillis(),
            ),
        )

        if (entry != null) {
            val snoozed =
                entry.copy(
                    snoozeUntilEpochMillis = untilEpoch,
                    nextFireEpochMillis = untilEpoch,
                    attentionOccurrenceEpochMillis = null,
                )
            ReminderScheduleStore(app).upsert(snoozed)
            controller.dismissAttentionPresentation(snoozed, syncSurfaces = false)
            controller.upsertAndSchedule(snoozed, presentSilently = false)
            ReminderPresentationOrchestrator.sync(
                app,
                PresentationTrigger.ATTENTION_CHANGED,
            )
        }

        notifyFlutter(app, ReminderPendingInterventions.Entry.KIND_SNOOZE, reminderId)
        Log.i(TAG, "snooze reminderId=$reminderId minutes=$snoozeMinutes sqliteOk=$sqliteOk")
    }

    fun handleConsult(
        context: Context,
        reminderId: String,
        occurrenceEpochMillis: Long?,
    ) {
        if (ReminderAlarmController.isNonMetierReminderId(reminderId)) {
            ReminderAlarmController(context).cancelReminder(reminderId)
            if (reminderId == ReminderAlarmController.TRIAL_REMINDER_ID) {
                val launch =
                    Intent(context, io.github.cometom3.inventory.MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP
                    }
                context.applicationContext.startActivity(launch)
            }
            Log.i(TAG, "consult non-métier dismissed reminderId=$reminderId")
            return
        }
        val app = context.applicationContext
        enqueueConsult(app, reminderId, occurrenceEpochMillis)
        val launch =
            Intent(app, io.github.cometom3.inventory.MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("reminder_id", reminderId)
            }
        app.startActivity(launch)
        Log.i(TAG, "consult reminderId=$reminderId")
    }

    /**
     * Consulter delivered straight to MainActivity by the notification action
     * (V4-REF-12). Opening the fiche, not this call, acknowledges.
     */
    fun onConsultOpened(
        context: Context,
        reminderId: String,
        occurrenceEpochMillis: Long?,
    ) {
        if (ReminderAlarmController.isNonMetierReminderId(reminderId)) {
            ReminderAlarmController(context).cancelReminder(reminderId)
            Log.i(TAG, "consult non-métier dismissed reminderId=$reminderId")
            return
        }
        enqueueConsult(context.applicationContext, reminderId, occurrenceEpochMillis)
        Log.i(TAG, "consult opened reminderId=$reminderId")
    }

    private fun enqueueConsult(
        app: Context,
        reminderId: String,
        occurrenceEpochMillis: Long?,
    ) {
        ReminderPendingInterventions(app).enqueue(
            ReminderPendingInterventions.Entry(
                kind = ReminderPendingInterventions.Entry.KIND_CONSULT,
                reminderId = reminderId,
                occurrenceEpochMillis = occurrenceEpochMillis,
                snoozeMinutes = null,
                snoozeUntilEpochMillis = null,
                sqliteApplied = false,
                createdAtEpochMillis = System.currentTimeMillis(),
            ),
        )
    }

    private fun isStale(
        entry: ReminderScheduleEntry?,
        occurrenceEpochMillis: Long?,
    ): Boolean {
        if (entry == null || occurrenceEpochMillis == null || occurrenceEpochMillis <= 0L) {
            return false
        }
        val posted = entry.attentionOccurrenceEpochMillis ?: return false
        return posted != occurrenceEpochMillis
    }

    private fun notifyFlutter(
        context: Context,
        kind: String,
        reminderId: String,
    ) {
        // Best-effort live signal; cold start uses drainPendingInterventions.
        try {
            val intent =
                Intent(ACTION_INTERVENTION_APPLIED).apply {
                    setPackage(context.packageName)
                    putExtra(EXTRA_KIND, kind)
                    putExtra(EXTRA_REMINDER_ID, reminderId)
                }
            context.sendBroadcast(intent)
        } catch (error: Exception) {
            Log.w(TAG, "notifyFlutter failed: ${error.message}")
        }
    }

    const val ACTION_INTERVENTION_APPLIED =
        "io.github.cometom3.inventory.reminders.INTERVENTION_APPLIED"
    const val EXTRA_KIND = "kind"
    const val EXTRA_REMINDER_ID = "reminder_id"
}
