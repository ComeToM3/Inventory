package io.github.cometom3.inventory.reminders

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReminderOccasionInferenceTest {
    @Test
    fun dueIsCertainAndNotAck() {
        val occasion =
            ReminderOccasionInference.infer(
                phoneContext = PhoneContext.INTERACTIVE,
                trigger = PresentationTrigger.DUE,
            )
        assertEquals(OccasionKind.SCHEDULED_DUE, occasion.kind)
        assertEquals(OccasionConfidence.CERTAIN, occasion.confidence)
        assertTrue(occasion.favorableSilentRefresh)
    }

    @Test
    fun userPresentSilentOnly() {
        val occasion =
            ReminderOccasionInference.infer(
                phoneContext = PhoneContext.INTERACTIVE,
                trigger = PresentationTrigger.CONTEXT_CHANGE,
                runtimeAction = ReminderOccasionInference.ACTION_USER_PRESENT,
            )
        assertEquals(OccasionKind.USER_PRESENT_OR_UNLOCK, occasion.kind)
        assertTrue(occasion.favorableSilentRefresh)
    }

    @Test
    fun usageUnlockIsProbableNotAck() {
        val occasion =
            ReminderOccasionInference.infer(
                phoneContext = PhoneContext.INTERACTIVE,
                trigger = PresentationTrigger.CONTEXT_CHANGE,
                recentKinds = listOf(CoarseUsageTransition.Kind.KEYGUARD_HIDDEN),
            )
        assertEquals(OccasionConfidence.PROBABLE, occasion.confidence)
        assertEquals(OccasionKind.USER_PRESENT_OR_UNLOCK, occasion.kind)
        assertFalse(occasion.note.contains("ack") && occasion.note.startsWith("confirmed"))
    }
}
