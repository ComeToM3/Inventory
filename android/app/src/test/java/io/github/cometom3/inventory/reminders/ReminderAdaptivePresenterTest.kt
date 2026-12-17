package io.github.cometom3.inventory.reminders

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReminderAdaptivePresenterTest {
    private val item =
        AttentionItem(
            reminderId = "r1",
            title = "Action",
            body = "Bien",
            notificationId = 1,
            tag = null,
            attentionOccurrenceEpochMillis = 1L,
        )

    @Test
    fun emptyMeansNone() {
        val plan =
            ReminderAdaptivePresenter.plan(
                pending = emptyList(),
                context = PhoneContext.INTERACTIVE,
                caps = ReminderCapabilities(canDrawOverlays = true),
                trigger = PresentationTrigger.DUE,
                inventoryInForeground = false,
            )
        assertEquals(SurfaceKind.NONE, plan.surface)
        assertFalse(plan.alertSensory)
    }

    @Test
    fun contextChangeNeverSensory() {
        for (ctx in PhoneContext.entries) {
            val plan =
                ReminderAdaptivePresenter.plan(
                    pending = listOf(item),
                    context = ctx,
                    caps = ReminderCapabilities(),
                    trigger = PresentationTrigger.CONTEXT_CHANGE,
                    inventoryInForeground = false,
                )
            assertFalse(plan.alertSensory)
        }
    }

    @Test
    fun interactiveOverlayWhenPermittedAndBackground() {
        val plan =
            ReminderAdaptivePresenter.plan(
                pending = listOf(item),
                context = PhoneContext.INTERACTIVE,
                caps = ReminderCapabilities(canDrawOverlays = true, canUseFullScreenIntent = true),
                trigger = PresentationTrigger.CONTEXT_CHANGE,
                inventoryInForeground = false,
            )
        assertTrue(plan.useOverlayBanner)
        assertFalse(plan.useFullScreenIntentHint)
        assertEquals(SurfaceKind.FLOATING_UNIFIED, plan.surface)
    }

    @Test
    fun dueNeverRequestsFullScreenIntent() {
        val plan =
            ReminderAdaptivePresenter.plan(
                pending = listOf(item),
                context = PhoneContext.INTERACTIVE,
                caps = ReminderCapabilities(canUseFullScreenIntent = true, canDrawOverlays = true),
                trigger = PresentationTrigger.DUE,
                inventoryInForeground = false,
            )
        assertFalse(plan.useFullScreenIntentHint)
        assertTrue(plan.alertSensory)
    }

    @Test
    fun overlayHiddenWhileInventoryForeground() {
        val plan =
            ReminderAdaptivePresenter.plan(
                pending = listOf(item),
                context = PhoneContext.INTERACTIVE,
                caps = ReminderCapabilities(canDrawOverlays = true),
                trigger = PresentationTrigger.CONTEXT_CHANGE,
                inventoryInForeground = true,
            )
        assertFalse(plan.useOverlayBanner)
    }

    @Test
    fun screenOffNoOverlay() {
        val plan =
            ReminderAdaptivePresenter.plan(
                pending = listOf(item),
                context = PhoneContext.SCREEN_OFF,
                caps = ReminderCapabilities(canDrawOverlays = true),
                trigger = PresentationTrigger.DUE,
                inventoryInForeground = false,
            )
        assertFalse(plan.useOverlayBanner)
        assertTrue(plan.alertSensory)
    }

    @Test
    fun inferContextMapping() {
        assertEquals(PhoneContext.SCREEN_OFF, ReminderAdaptivePresenter.inferContext(false, true))
        assertEquals(PhoneContext.LOCKED, ReminderAdaptivePresenter.inferContext(true, true))
        assertEquals(PhoneContext.INTERACTIVE, ReminderAdaptivePresenter.inferContext(true, false))
    }
}
