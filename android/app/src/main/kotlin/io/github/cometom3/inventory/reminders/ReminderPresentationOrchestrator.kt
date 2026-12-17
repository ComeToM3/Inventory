package io.github.cometom3.inventory.reminders

import android.util.Log

/**
 * Coordinates native attention surfaces (V4-RAP-04-C6 / C8).
 *
 * Notifications (C3–C5) remain the process-dead filet. This orchestrator
 * adapts overlay and silent restitution from phone context (+ optional coarse
 * usage transitions when access is granted). Favorable presentation never
 * implies acknowledgement. Full-screen intents are not used.
 */
object ReminderPresentationOrchestrator {
    private const val TAG = "ReminderPresentation"

    @Volatile
    var inventoryInForeground: Boolean = false

    /** Last plan reason — diagnostics via MethodChannel. */
    @Volatile
    var lastPlanReason: String = "idle"
        private set

    @Volatile
    var lastOccasionNote: String = "idle"
        private set

    fun hasAttentionMembership(context: android.content.Context): Boolean =
        attentionItems(context).isNotEmpty()

    fun attentionItems(context: android.content.Context): List<AttentionItem> {
        val app = context.applicationContext
        return ReminderScheduleStore(app)
            .list()
            .filter {
                // Include settings trial (C7); exclude accelerated debug demo only.
                it.reminderId != ReminderAlarmController.DEMO_REMINDER_ID &&
                    it.attentionOccurrenceEpochMillis != null
            }
            .map {
                AttentionItem(
                    reminderId = it.reminderId,
                    title = it.title,
                    body = it.body,
                    notificationId = it.notificationId,
                    tag = it.tag,
                    attentionOccurrenceEpochMillis = it.attentionOccurrenceEpochMillis,
                )
            }
            .sortedBy { it.title.lowercase() }
    }

    /**
     * Silent restore after boot / process death while attention membership remains.
     * Never requests a sensory alert.
     */
    fun restoreAfterProcessInterrupt(context: android.content.Context) {
        val app = context.applicationContext
        if (!hasAttentionMembership(app)) {
            ReminderOverlayBanner.hide(app)
            ReminderContextWatch.unregister(app)
            return
        }
        val controller = ReminderAlarmController(app)
        for (entry in ReminderScheduleStore(app).list()) {
            if (entry.attentionOccurrenceEpochMillis == null) continue
            if (entry.reminderId == ReminderAlarmController.DEMO_REMINDER_ID) continue
            controller.presentSilently(entry, orchestrate = false)
        }
        sync(
            app,
            PresentationTrigger.CONTEXT_CHANGE,
            runtimeAction = "process_restore",
        )
    }

    /**
     * After a notification child was posted or an intervention changed membership.
     * Sensory alerts are never requested here — only [PresentationTrigger.DUE]
     * posts may alert, via [ReminderAlarmController].
     */
    fun sync(
        context: android.content.Context,
        trigger: PresentationTrigger,
        runtimeAction: String? = null,
        dueReminderId: String? = null,
        applyFsiOnDue: Boolean = false,
    ) {
        val app = context.applicationContext
        val items = attentionItems(app)
        if (items.isEmpty()) {
            lastPlanReason = "no_pending_attention"
            lastOccasionNote = "no_pending_attention"
            ReminderOverlayBanner.hide(app)
            ReminderContextWatch.unregister(app)
            ReminderAttentionGroup.cancelSummary(app)
            Log.i(TAG, "sync trigger=$trigger empty")
            return
        }

        val signals = ReminderContextSignals.snapshot(app)
        val caps = ReminderContextSignals.toCapabilities(signals)

        // Optional coarse usage — only while attention is pending; no app identities.
        var recentKinds = emptyList<CoarseUsageTransition.Kind>()
        if (trigger == PresentationTrigger.CONTEXT_CHANGE &&
            ReminderCoarseUsageProbe.hasUsageAccess(app)
        ) {
            val probe = ReminderCoarseUsageProbe.queryCoarseTransitions(app)
            if (probe.querySucceeded) {
                recentKinds = probe.transitions.takeLast(30).map { it.kind }
            }
        }
        val occasion =
            ReminderOccasionInference.infer(
                phoneContext = signals.phoneContext,
                trigger = trigger,
                recentKinds = recentKinds,
                runtimeAction = runtimeAction,
            )
        lastOccasionNote = "${occasion.kind}/${occasion.confidence}:${occasion.note}"

        val plan =
            ReminderAdaptivePresenter.plan(
                pending = items,
                context = signals.phoneContext,
                caps = caps,
                trigger = trigger,
                inventoryInForeground = inventoryInForeground,
            )
        lastPlanReason = plan.reason

        ReminderContextWatch.register(app)

        // Silent shade restore after clear — only when occasion favors it, never
        // immediately after a manual clear (contrat F).
        if (trigger == PresentationTrigger.CONTEXT_CHANGE &&
            occasion.favorableSilentRefresh
        ) {
            val posted = ReminderAttentionGroup.listActiveChildren(app)
            if (posted.isEmpty() && caps.notificationsEnabled) {
                val controller = ReminderAlarmController(app)
                for (entry in ReminderScheduleStore(app).list()) {
                    if (entry.attentionOccurrenceEpochMillis == null) continue
                    if (ReminderAlarmController.isNonMetierReminderId(entry.reminderId) &&
                        entry.reminderId != ReminderAlarmController.TRIAL_REMINDER_ID
                    ) {
                        continue
                    }
                    controller.presentSilently(entry, orchestrate = false)
                }
            }
        }

        when {
            plan.useOverlayBanner &&
                signals.phoneContext == PhoneContext.INTERACTIVE &&
                !inventoryInForeground -> {
                ReminderOverlayBanner.show(app, items)
            }
            else -> ReminderOverlayBanner.hide(app)
        }

        Log.i(
            TAG,
            "sync trigger=$trigger ctx=${signals.phoneContext} action=$runtimeAction " +
                "n=${items.size} overlay=${plan.useOverlayBanner} " +
                "showing=${ReminderOverlayBanner.isShowing()} reason=${plan.reason} " +
                "occasion=$lastOccasionNote fsiUnused=true applyFsiIgnored=$applyFsiOnDue " +
                "due=$dueReminderId",
        )
    }

    fun onInventoryForegroundChanged(
        context: android.content.Context,
        foreground: Boolean,
    ) {
        inventoryInForeground = foreground
        if (foreground) {
            ReminderOverlayBanner.hide(context)
            if (hasAttentionMembership(context)) {
                ReminderContextWatch.register(context)
            }
        } else if (hasAttentionMembership(context)) {
            sync(context, PresentationTrigger.CONTEXT_CHANGE, runtimeAction = "inventory_background")
        }
    }
}
