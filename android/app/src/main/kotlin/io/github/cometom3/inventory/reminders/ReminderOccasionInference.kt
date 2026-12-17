package io.github.cometom3.inventory.reminders

/**
 * Occasions favorables à une restitution silencieuse (V4-RAP-04-C8).
 *
 * Une occasion n'est jamais une preuve de prise de connaissance et ne
 * modifie jamais l'échéance métier.
 */
enum class OccasionConfidence {
    CERTAIN,
    PROBABLE,
}

enum class OccasionKind {
    NONE,
    SCHEDULED_DUE,
    SCREEN_BECAME_INTERACTIVE,
    USER_PRESENT_OR_UNLOCK,
    CURRENTLY_INTERACTIVE_UNLOCKED,
    CURRENTLY_LOCKED,
    CURRENTLY_SCREEN_OFF,
}

data class OccasionInference(
    val kind: OccasionKind,
    val confidence: OccasionConfidence,
    val favorableSilentRefresh: Boolean,
    val note: String,
)

object ReminderOccasionInference {
    fun infer(
        phoneContext: PhoneContext,
        trigger: PresentationTrigger,
        recentKinds: List<CoarseUsageTransition.Kind> = emptyList(),
        runtimeAction: String? = null,
    ): OccasionInference {
        if (trigger == PresentationTrigger.DUE) {
            return OccasionInference(
                kind = OccasionKind.SCHEDULED_DUE,
                confidence = OccasionConfidence.CERTAIN,
                favorableSilentRefresh = true,
                note = "scheduled_due_not_ack",
            )
        }

        when (runtimeAction) {
            ACTION_USER_PRESENT ->
                return OccasionInference(
                    kind = OccasionKind.USER_PRESENT_OR_UNLOCK,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = "runtime_user_present",
                )
            ACTION_SCREEN_ON ->
                return OccasionInference(
                    kind = OccasionKind.SCREEN_BECAME_INTERACTIVE,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = phoneContext != PhoneContext.SCREEN_OFF,
                    note = "runtime_screen_on",
                )
            ACTION_SCREEN_OFF ->
                return OccasionInference(
                    kind = OccasionKind.CURRENTLY_SCREEN_OFF,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = "runtime_screen_off",
                )
            "process_restore",
            "exact_alarm_permission_changed",
            ->
                return OccasionInference(
                    kind = OccasionKind.NONE,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = runtimeAction ?: "process_restore",
                )
        }

        val recentUnlock =
            recentKinds.any {
                it == CoarseUsageTransition.Kind.KEYGUARD_HIDDEN ||
                    it == CoarseUsageTransition.Kind.SCREEN_INTERACTIVE
            }
        if (recentUnlock && phoneContext == PhoneContext.INTERACTIVE) {
            return OccasionInference(
                kind = OccasionKind.USER_PRESENT_OR_UNLOCK,
                confidence = OccasionConfidence.PROBABLE,
                favorableSilentRefresh = true,
                note = "usage_recent_unlock_probable_not_ack",
            )
        }

        return when (phoneContext) {
            PhoneContext.INTERACTIVE ->
                OccasionInference(
                    kind = OccasionKind.CURRENTLY_INTERACTIVE_UNLOCKED,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = "snapshot_interactive",
                )
            PhoneContext.LOCKED ->
                OccasionInference(
                    kind = OccasionKind.CURRENTLY_LOCKED,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = "snapshot_locked",
                )
            PhoneContext.SCREEN_OFF ->
                OccasionInference(
                    kind = OccasionKind.CURRENTLY_SCREEN_OFF,
                    confidence = OccasionConfidence.CERTAIN,
                    favorableSilentRefresh = true,
                    note = "snapshot_screen_off",
                )
        }
    }

    const val ACTION_USER_PRESENT = "android.intent.action.USER_PRESENT"
    const val ACTION_SCREEN_ON = "android.intent.action.SCREEN_ON"
    const val ACTION_SCREEN_OFF = "android.intent.action.SCREEN_OFF"
}
