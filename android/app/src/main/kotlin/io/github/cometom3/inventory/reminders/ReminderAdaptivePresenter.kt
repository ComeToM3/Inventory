package io.github.cometom3.inventory.reminders

/**
 * Internal adaptive presentation decisions (V4-RAP-04-C6).
 *
 * Ported from lab R01/R02 AdaptivePresenter — without force modes, UsageStats
 * or experimental UI. Sensory alert only on [PresentationTrigger.DUE].
 */
enum class PhoneContext {
    SCREEN_OFF,
    LOCKED,
    INTERACTIVE,
}

enum class PresentationTrigger {
    /** New due or snooze resume — only trigger allowed to request sensory alert. */
    DUE,

    /** Unlock / screen-on / Inventory background — silent refresh. */
    CONTEXT_CHANGE,

    /** Attention membership changed (Vu / Reporter / cancel). */
    ATTENTION_CHANGED,
}

enum class SurfaceKind {
    SENSORY_ONLY,
    LOCKSCREEN_OR_SHADE,
    FLOATING_UNIFIED,
    NONE,
}

data class ReminderCapabilities(
    val notificationsEnabled: Boolean = true,
    val channelHigh: Boolean = true,
    val lockscreenNotificationsLikely: Boolean = true,
    val canUseFullScreenIntent: Boolean = false,
    val canDrawOverlays: Boolean = false,
    val dndSuppressing: Boolean = false,
)

data class AttentionItem(
    val reminderId: String,
    val title: String,
    val body: String,
    val notificationId: Int,
    val tag: String?,
    val attentionOccurrenceEpochMillis: Long?,
)

data class PresentationPlan(
    val surface: SurfaceKind,
    val alertSensory: Boolean,
    val useFullScreenIntentHint: Boolean,
    val useOverlayBanner: Boolean,
    val reason: String,
)

object ReminderAdaptivePresenter {
    fun plan(
        pending: List<AttentionItem>,
        context: PhoneContext,
        caps: ReminderCapabilities,
        trigger: PresentationTrigger,
        inventoryInForeground: Boolean,
    ): PresentationPlan {
        if (pending.isEmpty()) {
            return PresentationPlan(
                surface = SurfaceKind.NONE,
                alertSensory = false,
                useFullScreenIntentHint = false,
                useOverlayBanner = false,
                reason = "no_pending_attention",
            )
        }

        val alert =
            trigger == PresentationTrigger.DUE &&
                caps.notificationsEnabled &&
                !caps.dndSuppressing

        return when (context) {
            PhoneContext.SCREEN_OFF ->
                PresentationPlan(
                    surface = SurfaceKind.SENSORY_ONLY,
                    alertSensory = alert,
                    useFullScreenIntentHint = false,
                    useOverlayBanner = false,
                    reason = "screen_off_sensory_at_due_only",
                )
            PhoneContext.LOCKED ->
                PresentationPlan(
                    surface =
                        if (caps.notificationsEnabled) {
                            SurfaceKind.LOCKSCREEN_OR_SHADE
                        } else {
                            SurfaceKind.NONE
                        },
                    alertSensory = alert,
                    useFullScreenIntentHint = false,
                    useOverlayBanner = false,
                    reason =
                        if (caps.lockscreenNotificationsLikely) {
                            "locked_native_notification"
                        } else {
                            "locked_lockscreen_uncertain"
                        },
                )
            PhoneContext.INTERACTIVE -> {
                // Overlay = persistent cross-app banner when SAW granted and
                // Inventory is not already in the foreground (cloche covers that).
                // FSI intentionally unused for Inventory reminders (C8 conformity):
                // notifications + overlay + cloche are the appropriate surfaces.
                val useOverlay = caps.canDrawOverlays && !inventoryInForeground
                PresentationPlan(
                    surface = SurfaceKind.FLOATING_UNIFIED,
                    alertSensory = alert,
                    useFullScreenIntentHint = false,
                    useOverlayBanner = useOverlay,
                    reason =
                        if (useOverlay) {
                            "interactive_overlay_banner"
                        } else {
                            "interactive_heads_up_then_ongoing_group"
                        },
                )
            }
        }
    }

    fun inferContext(
        interactive: Boolean,
        keyguardLocked: Boolean,
    ): PhoneContext =
        when {
            !interactive -> PhoneContext.SCREEN_OFF
            keyguardLocked -> PhoneContext.LOCKED
            else -> PhoneContext.INTERACTIVE
        }
}
